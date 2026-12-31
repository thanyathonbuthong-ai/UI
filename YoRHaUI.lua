--!nocheck
--[[
    YoRHa UI Library v1.0.0 (Bundled Single-File Release)
    Inspired by NieR: Automata // POD-042 Tactical Interface
    Works on Roblox Executors (loadstring) & Roblox Studio (ModuleScript).
]]

local __modules = {}
local __cache = {}

local function __require(id: string): any
	if __cache[id] ~= nil then
		return __cache[id]
	end
	local loader = __modules[id]
	assert(loader, "[YoRHaUI] Missing bundled module: " .. tostring(id))
	local result = loader()
	__cache[id] = result
	return result
end

__modules["Core/Compatibility"] = function()
	--[[
		YoRHa UI Library :: Core/Compatibility
		Provides unified, safe shims for both Roblox Executors and Roblox Studio.
	]]

	local Compatibility = {}

	local rawCloneRef = (typeof(cloneref) == "function" and cloneref) or function(instance: Instance): Instance
		return instance
	end

	Compatibility.CloneRef = rawCloneRef

	function Compatibility.GetService(serviceName: string): any
		local ok, svc = pcall(function()
			return rawCloneRef(game:GetService(serviceName))
		end)
		if ok and svc then
			return svc
		end
		return game:GetService(serviceName)
	end

	Compatibility.Services = {
		Players = Compatibility.GetService("Players"),
		TweenService = Compatibility.GetService("TweenService"),
		UserInputService = Compatibility.GetService("UserInputService"),
		RunService = Compatibility.GetService("RunService"),
		HttpService = Compatibility.GetService("HttpService"),
		SoundService = Compatibility.GetService("SoundService"),
		TextService = Compatibility.GetService("TextService"),
		Stats = Compatibility.GetService("Stats"),
	}

	function Compatibility.IsStudio(): boolean
		return Compatibility.Services.RunService:IsStudio()
	end

	function Compatibility.ProtectGui(gui: ScreenGui)
		if typeof(syn) == "table" and typeof((syn :: any).protect_gui) == "function" then
			pcall((syn :: any).protect_gui, gui)
		elseif typeof(protectgui) == "function" then
			pcall(protectgui, gui)
		elseif typeof(protect_gui) == "function" then
			pcall(protect_gui, gui)
		end
	end

	function Compatibility.MountGui(gui: ScreenGui): Instance
		Compatibility.ProtectGui(gui)

		-- 1) Prefer gethui() on executors
		if typeof(gethui) == "function" then
			local ok, hiddenUi = pcall(gethui)
			if ok and typeof(hiddenUi) == "Instance" then
				local parentOk = pcall(function()
					gui.Parent = hiddenUi
				end)
				if parentOk and gui.Parent == hiddenUi then
					return hiddenUi
				end
			end
		end

		-- 2) Try CoreGui (works on most executors, fails cleanly in Studio identity 2)
		if not Compatibility.IsStudio() then
			local cgOk, coreGui = pcall(function()
				return Compatibility.GetService("CoreGui")
			end)
			if cgOk and typeof(coreGui) == "Instance" then
				local parentOk = pcall(function()
					gui.Parent = coreGui
				end)
				if parentOk and gui.Parent == coreGui then
					return coreGui
				end
			end
		end

		-- 3) Fallback to LocalPlayer.PlayerGui (Studio & low-privilege environments)
		local localPlayer = Compatibility.Services.Players.LocalPlayer
		if not localPlayer then
			localPlayer = Compatibility.Services.Players.PlayerAdded:Wait()
		end
		local playerGui = localPlayer:WaitForChild("PlayerGui")
		gui.Parent = playerGui
		return playerGui
	end

	function Compatibility.FindExistingGui(guiName: string): ScreenGui?
		local roots: { Instance } = {}

		if typeof(gethui) == "function" then
			local ok, h = pcall(gethui)
			if ok and typeof(h) == "Instance" then
				table.insert(roots, h)
			end
		end

		if not Compatibility.IsStudio() then
			local ok, cg = pcall(function()
				return Compatibility.GetService("CoreGui")
			end)
			if ok and typeof(cg) == "Instance" then
				table.insert(roots, cg)
			end
		end

		local lp = Compatibility.Services.Players.LocalPlayer
		if lp then
			local pg = lp:FindFirstChildOfClass("PlayerGui")
			if pg then
				table.insert(roots, pg)
			end
		end

		for _, root in ipairs(roots) do
			local ok, found = pcall(function()
				return root:FindFirstChild(guiName)
			end)
			if ok and found and found:IsA("ScreenGui") then
				return found
			end
		end

		return nil
	end

	-- Executor Filesystem Capabilities (with Studio in-memory fallback)
	Compatibility.FS = {
		Available = (typeof(writefile) == "function" and typeof(readfile) == "function" and typeof(isfile) == "function"),
		HasFolders = (typeof(isfolder) == "function" and typeof(makefolder) == "function"),
		HasList = (typeof(listfiles) == "function"),
		HasDelete = (typeof(delfile) == "function"),
		MemoryStore = {} :: { [string]: string },
	}

	function Compatibility.FS.EnsureFolder(path: string)
		if Compatibility.FS.HasFolders then
			pcall(function()
				if not isfolder(path) then
					makefolder(path)
				end
			end)
		end
	end

	function Compatibility.FS.Write(path: string, content: string): boolean
		if Compatibility.FS.Available then
			local ok = pcall(writefile, path, content)
			if ok then
				return true
			end
		end
		Compatibility.FS.MemoryStore[path] = content
		return true
	end

	function Compatibility.FS.Read(path: string): string?
		if Compatibility.FS.Available then
			local ok, exists = pcall(isfile, path)
			if ok and exists then
				local rOk, data = pcall(readfile, path)
				if rOk and typeof(data) == "string" then
					return data
				end
			end
		end
		return Compatibility.FS.MemoryStore[path]
	end

	function Compatibility.FS.Exists(path: string): boolean
		if Compatibility.FS.Available then
			local ok, exists = pcall(isfile, path)
			if ok and exists then
				return true
			end
		end
		return Compatibility.FS.MemoryStore[path] ~= nil
	end

	function Compatibility.FS.Delete(path: string): boolean
		Compatibility.FS.MemoryStore[path] = nil
		if Compatibility.FS.HasDelete and Compatibility.FS.Available then
			local ok, exists = pcall(isfile, path)
			if ok and exists then
				return pcall(delfile, path)
			end
		end
		return true
	end

	function Compatibility.FS.ListFiles(folder: string): { string }
		local results: { string } = {}
		if Compatibility.FS.HasList and Compatibility.FS.HasFolders then
			local ok, isDir = pcall(isfolder, folder)
			if ok and isDir then
				local lOk, files = pcall(listfiles, folder)
				if lOk and typeof(files) == "table" then
					for _, f in ipairs(files) do
						table.insert(results, tostring(f))
					end
					return results
				end
			end
		end

		local prefix = folder .. "/"
		for k in pairs(Compatibility.FS.MemoryStore) do
			if string.sub(k, 1, #prefix) == prefix then
				table.insert(results, k)
			end
		end
		return results
	end

	-- Executor Custom Asset Support (for local .ogg / .mp3 female alert voice & NieR SFX)
	function Compatibility.GetCustomAsset(path: string): string?
		local fn = (typeof(getcustomasset) == "function" and getcustomasset)
			or (typeof(getsynasset) == "function" and getsynasset)
		if not fn then
			return nil
		end
		local ok, assetId = pcall(fn, path)
		if ok and typeof(assetId) == "string" and #assetId > 0 then
			return assetId
		end
		return nil
	end

	function Compatibility.HttpGet(url: string): string?
		local ok, result = pcall(function()
			return game:HttpGet(url)
		end)
		if ok and typeof(result) == "string" then
			return result
		end
		local req = (typeof(request) == "function" and request)
			or (typeof(http_request) == "function" and http_request)
			or (typeof(syn) == "table" and typeof((syn :: any).request) == "function" and (syn :: any).request)
		if req then
			local rOk, res = pcall(req, { Url = url, Method = "GET" })
			if rOk and typeof(res) == "table" and res.Body then
				return tostring(res.Body)
			end
		end
		return nil
	end

	function Compatibility.SetClipboard(text: string): boolean
		local fn = (typeof(setclipboard) == "function" and setclipboard)
			or (typeof(toclipboard) == "function" and toclipboard)
		if fn then
			return pcall(fn, text)
		end
		return false
	end

	-- Connection Registry for clean Unload
	export type Janitor = {
		Connections: { RBXScriptConnection },
		Instances: { Instance },
		AddConnection: (self: Janitor, conn: RBXScriptConnection) -> RBXScriptConnection,
		AddInstance: <T>(self: Janitor, inst: T) -> T,
		Clean: (self: Janitor) -> (),
	}

	function Compatibility.CreateJanitor(): Janitor
		local janitor = {
			Connections = {},
			Instances = {},
		}

		function janitor:AddConnection(conn: RBXScriptConnection): RBXScriptConnection
			table.insert(self.Connections, conn)
			return conn
		end

		function janitor:AddInstance<T>(inst: T): T
			table.insert(self.Instances, inst :: any)
			return inst
		end

		function janitor:Clean()
			for _, conn in ipairs(self.Connections) do
				if conn.Connected then
					pcall(function()
						conn:Disconnect()
					end)
				end
			end
			table.clear(self.Connections)

			for _, inst in ipairs(self.Instances) do
				pcall(function()
					inst:Destroy()
				end)
			end
			table.clear(self.Instances)
		end

		return janitor :: any
	end

	return Compatibility
end

__modules["Core/Theme"] = function()
	--[[
		YoRHa UI Library :: Core/Theme
		NieR: Automata inspired palettes (YoRHa Dark, YoRHa Classic Light, Bunker Crimson)
		with live theme binding & property updates.
	]]

	export type ThemePalette = {
		Name: string,
		-- Surfaces
		Background: Color3,
		Surface: Color3,
		SurfaceAlt: Color3,
		Sidebar: Color3,
		Header: Color3,
		Element: Color3,
		ElementHover: Color3,
		ElementActive: Color3,
		-- Borders & Grid
		Border: Color3,
		BorderFocus: Color3,
		GridLine: Color3,
		Scanline: Color3,
		-- Typography
		Text: Color3,
		TextMuted: Color3,
		TextInverted: Color3,
		-- Accents
		Accent: Color3,
		AccentSoft: Color3,
		Danger: Color3,
		Warning: Color3,
		Success: Color3,
		Info: Color3,
		-- Fonts
		FontPrimary: Enum.Font,
		FontMono: Enum.Font,
	}

	local Theme = {}

	Theme.Presets = {
		YoRHaDark = {
			Name = "YoRHaDark",
			Background = Color3.fromRGB(24, 23, 20),
			Surface = Color3.fromRGB(32, 30, 26),
			SurfaceAlt = Color3.fromRGB(40, 38, 33),
			Sidebar = Color3.fromRGB(28, 27, 23),
			Header = Color3.fromRGB(20, 19, 16),
			Element = Color3.fromRGB(38, 36, 31),
			ElementHover = Color3.fromRGB(52, 49, 42),
			ElementActive = Color3.fromRGB(218, 212, 187),
			Border = Color3.fromRGB(82, 78, 67),
			BorderFocus = Color3.fromRGB(218, 212, 187),
			GridLine = Color3.fromRGB(46, 44, 38),
			Scanline = Color3.fromRGB(218, 212, 187),
			Text = Color3.fromRGB(224, 218, 195),
			TextMuted = Color3.fromRGB(152, 146, 128),
			TextInverted = Color3.fromRGB(24, 23, 20),
			Accent = Color3.fromRGB(218, 212, 187),
			AccentSoft = Color3.fromRGB(168, 162, 140),
			Danger = Color3.fromRGB(205, 92, 76),
			Warning = Color3.fromRGB(216, 174, 88),
			Success = Color3.fromRGB(142, 186, 128),
			Info = Color3.fromRGB(196, 190, 164),
			FontPrimary = Enum.Font.RobotoMono,
			FontMono = Enum.Font.Code,
		},
		YoRHaClassic = {
			Name = "YoRHaClassic",
			Background = Color3.fromRGB(218, 212, 187),
			Surface = Color3.fromRGB(207, 201, 176),
			SurfaceAlt = Color3.fromRGB(195, 188, 164),
			Sidebar = Color3.fromRGB(212, 206, 181),
			Header = Color3.fromRGB(69, 65, 56),
			Element = Color3.fromRGB(198, 192, 167),
			ElementHover = Color3.fromRGB(182, 176, 152),
			ElementActive = Color3.fromRGB(69, 65, 56),
			Border = Color3.fromRGB(122, 117, 101),
			BorderFocus = Color3.fromRGB(58, 54, 46),
			GridLine = Color3.fromRGB(190, 184, 160),
			Scanline = Color3.fromRGB(69, 65, 56),
			Text = Color3.fromRGB(60, 56, 48),
			TextMuted = Color3.fromRGB(112, 106, 92),
			TextInverted = Color3.fromRGB(224, 218, 195),
			Accent = Color3.fromRGB(69, 65, 56),
			AccentSoft = Color3.fromRGB(108, 102, 88),
			Danger = Color3.fromRGB(182, 68, 54),
			Warning = Color3.fromRGB(178, 126, 38),
			Success = Color3.fromRGB(78, 128, 72),
			Info = Color3.fromRGB(82, 78, 66),
			FontPrimary = Enum.Font.RobotoMono,
			FontMono = Enum.Font.Code,
		},
		BunkerCrimson = {
			Name = "BunkerCrimson",
			Background = Color3.fromRGB(18, 16, 16),
			Surface = Color3.fromRGB(26, 23, 23),
			SurfaceAlt = Color3.fromRGB(34, 30, 30),
			Sidebar = Color3.fromRGB(22, 19, 19),
			Header = Color3.fromRGB(15, 13, 13),
			Element = Color3.fromRGB(32, 28, 28),
			ElementHover = Color3.fromRGB(48, 40, 40),
			ElementActive = Color3.fromRGB(205, 84, 72),
			Border = Color3.fromRGB(96, 62, 58),
			BorderFocus = Color3.fromRGB(220, 102, 88),
			GridLine = Color3.fromRGB(42, 32, 32),
			Scanline = Color3.fromRGB(205, 84, 72),
			Text = Color3.fromRGB(232, 224, 214),
			TextMuted = Color3.fromRGB(154, 136, 130),
			TextInverted = Color3.fromRGB(18, 16, 16),
			Accent = Color3.fromRGB(205, 84, 72),
			AccentSoft = Color3.fromRGB(156, 68, 60),
			Danger = Color3.fromRGB(232, 82, 72),
			Warning = Color3.fromRGB(224, 172, 76),
			Success = Color3.fromRGB(132, 192, 128),
			Info = Color3.fromRGB(214, 196, 184),
			FontPrimary = Enum.Font.RobotoMono,
			FontMono = Enum.Font.Code,
		},
	}

	function Theme.CreateManager(initialTheme: string | ThemePalette?)
		local current: ThemePalette = table.clone(Theme.Presets.YoRHaDark)
		if typeof(initialTheme) == "string" and Theme.Presets[initialTheme] then
			current = table.clone(Theme.Presets[initialTheme])
		elseif typeof(initialTheme) == "table" then
			for k, v in pairs(initialTheme) do
				(current :: any)[k] = v
			end
		end

		type Binding = {
			Instance: Instance,
			Props: { [string]: string | () -> any },
		}

		local bindings: { Binding } = {}
		local listeners: { (ThemePalette) -> () } = {}

		local manager = {}
		manager.Current = current

		function manager:Bind(instance: Instance, propMap: { [string]: string | () -> any })
			local entry: Binding = {
				Instance = instance,
				Props = propMap,
			}
			table.insert(bindings, entry)
			for prop, keyOrFn in pairs(propMap) do
				local val = if typeof(keyOrFn) == "function" then keyOrFn() else (self.Current :: any)[keyOrFn]
				if val ~= nil then
					pcall(function()
						(instance :: any)[prop] = val
					end)
				end
			end
			return instance
		end

		function manager:OnChanged(cb: (ThemePalette) -> ())
			table.insert(listeners, cb)
		end

		function manager:Apply()
			for i = #bindings, 1, -1 do
				local b = bindings[i]
				if not b.Instance or not b.Instance.Parent then
					-- Keep bindings attached to hidden/inactive tabs unless destroyed
					local ok = pcall(function()
						return b.Instance.Name
					end)
					if not ok then
						table.remove(bindings, i)
						continue
					end
				end
				for prop, keyOrFn in pairs(b.Props) do
					local val = if typeof(keyOrFn) == "function" then keyOrFn() else (self.Current :: any)[keyOrFn]
					if val ~= nil then
						pcall(function()
							(b.Instance :: any)[prop] = val
						end)
					end
				end
			end

			for _, cb in ipairs(listeners) do
				task.spawn(cb, self.Current)
			end
		end

		function manager:SetTheme(themeNameOrTable: string | ThemePalette)
			if typeof(themeNameOrTable) == "string" then
				local preset = Theme.Presets[themeNameOrTable]
				if not preset then
					return
				end
				self.Current = table.clone(preset)
			elseif typeof(themeNameOrTable) == "table" then
				local merged = table.clone(self.Current)
				for k, v in pairs(themeNameOrTable) do
					(merged :: any)[k] = v
				end
				self.Current = merged
			end
			self:Apply()
		end

		function manager:SetColor(key: string, color: Color3)
			(self.Current :: any)[key] = color
			self:Apply()
		end

		function manager:GetPresetNames(): { string }
			local names: { string } = {}
			for name in pairs(Theme.Presets) do
				table.insert(names, name)
			end
			table.sort(names)
			return names
		end

		function manager:Destroy()
			table.clear(bindings)
			table.clear(listeners)
		end

		return manager
	end

	return Theme
end

__modules["Core/SoundManager"] = function()
	--[[
		YoRHa UI Library :: Core/SoundManager
		Audio feedback system supporting:
		  - Standard Roblox SoundIds ("rbxassetid://...")
		  - Executor local files via getcustomasset ("YoRHaUI/sounds/alert.ogg")
		  - Optional auto-cached URL downloads on executors
		  - Throttled slider ticks, separate Female Voice Alert channel, Mute & Master Volume
	]]

	local Compatibility = __require("Core/Compatibility")

	export type SoundEntry = {
		Id: string?,
		CustomFile: string?,
		Url: string?,
		Volume: number?,
		Pitch: number?,
		MinInterval: number?,
		IsVoice: boolean?,
	}

	export type SoundMap = { [string]: SoundEntry | string }

	local DEFAULT_SOUNDS: { [string]: SoundEntry } = {
		OpenUI = { Id = "", Volume = 0.55, Pitch = 1.0, MinInterval = 0.15 },
		CloseUI = { Id = "", Volume = 0.50, Pitch = 0.95, MinInterval = 0.15 },
		TabSwitch = { Id = "", Volume = 0.45, Pitch = 1.05, MinInterval = 0.06 },
		ButtonHover = { Id = "", Volume = 0.25, Pitch = 1.15, MinInterval = 0.04 },
		ButtonClick = { Id = "", Volume = 0.50, Pitch = 1.0, MinInterval = 0.04 },
		ToggleOn = { Id = "", Volume = 0.50, Pitch = 1.1, MinInterval = 0.04 },
		ToggleOff = { Id = "", Volume = 0.45, Pitch = 0.9, MinInterval = 0.04 },
		SliderTick = { Id = "", Volume = 0.22, Pitch = 1.25, MinInterval = 0.045 },
		DropdownOpen = { Id = "", Volume = 0.40, Pitch = 1.05, MinInterval = 0.06 },
		DropdownClose = { Id = "", Volume = 0.35, Pitch = 0.92, MinInterval = 0.06 },
		NotifyInfo = { Id = "", Volume = 0.55, Pitch = 1.0, MinInterval = 0.15 },
		NotifySuccess = { Id = "", Volume = 0.55, Pitch = 1.08, MinInterval = 0.15 },
		NotifyWarning = { Id = "", Volume = 0.65, Pitch = 1.0, MinInterval = 0.25, IsVoice = true },
		AlertVoice = { Id = "", Volume = 0.75, Pitch = 1.0, MinInterval = 0.4, IsVoice = true },
	}

	local SoundManager = {}

	function SoundManager.Create(parentContainer: Instance, initialSounds: SoundMap?)
		local soundFolder = Instance.new("Folder")
		soundFolder.Name = "YoRHa_SoundBank"

		local mountedOk = pcall(function()
			soundFolder.Parent = Compatibility.Services.SoundService
		end)
		if not mountedOk then
			soundFolder.Parent = parentContainer
		end

		local manager = {
			Enabled = true,
			VoiceEnabled = true,
			MasterVolume = 0.8,
			Entries = {} :: { [string]: SoundEntry },
			Pool = {} :: { [string]: Sound },
			LastPlayed = {} :: { [string]: number },
			Folder = soundFolder,
		}

		for key, entry in pairs(DEFAULT_SOUNDS) do
			manager.Entries[key] = table.clone(entry)
		end

		local function resolveAssetId(key: string, entry: SoundEntry): string?
			if entry.CustomFile and #entry.CustomFile > 0 then
				if Compatibility.FS.Exists(entry.CustomFile) then
					local custom = Compatibility.GetCustomAsset(entry.CustomFile)
					if custom then
						return custom
					end
				elseif entry.Url and #entry.Url > 0 then
					local body = Compatibility.HttpGet(entry.Url)
					if body then
						Compatibility.FS.EnsureFolder("YoRHaUI")
						Compatibility.FS.EnsureFolder("YoRHaUI/sounds")
						Compatibility.FS.Write(entry.CustomFile, body)
						local custom = Compatibility.GetCustomAsset(entry.CustomFile)
						if custom then
							return custom
						end
					end
				end
			end

			if entry.Id and #entry.Id > 0 then
				if string.match(entry.Id, "^%d+$") then
					return "rbxassetid://" .. entry.Id
				end
				return entry.Id
			end

			return nil
		end

		local function getOrCreateSound(key: string): Sound?
			local existing = manager.Pool[key]
			if existing and existing.Parent then
				return existing
			end
			local entry = manager.Entries[key]
			if not entry then
				return nil
			end
			local assetId = resolveAssetId(key, entry)
			if not assetId then
				return nil
			end

			local sound = Instance.new("Sound")
			sound.Name = "SFX_" .. key
			sound.SoundId = assetId
			sound.Volume = (entry.Volume or 0.5) * manager.MasterVolume
			sound.PlaybackSpeed = entry.Pitch or 1.0
			sound.Parent = manager.Folder
			manager.Pool[key] = sound
			return sound
		end

		function manager:Configure(sounds: SoundMap)
			for key, val in pairs(sounds) do
				local base = self.Entries[key] or {}
				if typeof(val) == "string" then
					base.Id = val
				elseif typeof(val) == "table" then
					for k, v in pairs(val) do
						(base :: any)[k] = v
					end
				end
				self.Entries[key] = base

				if self.Pool[key] then
					pcall(function()
						self.Pool[key]:Destroy()
					end)
					self.Pool[key] = nil
				end
			end
		end

		function manager:SetSound(key: string, idOrConfig: string | SoundEntry)
			self:Configure({ [key] = idOrConfig })
		end

		function manager:Play(key: string, pitchOverride: number?)
			if not self.Enabled then
				return
			end
			local entry = self.Entries[key]
			if not entry then
				return
			end
			if entry.IsVoice and not self.VoiceEnabled then
				return
			end

			local now = os.clock()
			local minInterval = entry.MinInterval or 0.03
			local last = self.LastPlayed[key] or 0
			if now - last < minInterval then
				return
			end

			local sound = getOrCreateSound(key)
			if not sound then
				return
			end

			self.LastPlayed[key] = now
			sound.Volume = math.clamp((entry.Volume or 0.5) * self.MasterVolume, 0, 2)
			sound.PlaybackSpeed = pitchOverride or entry.Pitch or 1.0

			pcall(function()
				sound.TimePosition = 0
				sound:Play()
			end)
		end

		function manager:SetEnabled(enabled: boolean)
			self.Enabled = enabled
		end

		function manager:SetVoiceEnabled(enabled: boolean)
			self.VoiceEnabled = enabled
		end

		function manager:SetMasterVolume(volume: number)
			self.MasterVolume = math.clamp(volume, 0, 1.5)
		end

		function manager:Destroy()
			for _, sound in pairs(self.Pool) do
				pcall(function()
					sound:Stop()
					sound:Destroy()
				end)
			end
			table.clear(self.Pool)
			pcall(function()
				self.Folder:Destroy()
			end)
		end

		if initialSounds then
			manager:Configure(initialSounds)
		end

		return manager
	end

	return SoundManager
end

__modules["Core/Animator"] = function()
	--[[
		YoRHa UI Library :: Core/Animator
		NieR: Automata inspired motion choreography via TweenService:
		  - Slit-expand & horizontal scanline window reveal
		  - Left-to-right hover sweep fills
		  - Diamond (◆) rotations & micro-pulses
		  - Smooth slide + fade tab transitions
	]]

	local Compatibility = __require("Core/Compatibility")
	local TweenService = Compatibility.Services.TweenService

	local Animator = {}

	Animator.Infos = {
		Fast = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		Smooth = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		Sweep = TweenInfo.new(0.20, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
		Spring = TweenInfo.new(0.30, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		WindowOpen = TweenInfo.new(0.36, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		WindowClose = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
		Scanline = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	}

	function Animator.Tween(instance: Instance, info: TweenInfo, props: { [string]: any }): Tween
		local tween = TweenService:Create(instance, info, props)
		tween:Play()
		return tween
	end

	function Animator.Sweep(fillFrame: Frame, active: boolean)
		local targetSize = if active then UDim2.fromScale(1, 1) else UDim2.fromScale(0, 1)
		local targetTrans = if active then 0 else 0.25
		Animator.Tween(fillFrame, Animator.Infos.Sweep, {
			Size = targetSize,
			BackgroundTransparency = targetTrans,
		})
	end

	function Animator.RotateDiamond(diamond: GuiObject, angle: number)
		Animator.Tween(diamond, Animator.Infos.Smooth, {
			Rotation = angle,
		})
	end

	function Animator.PulseCorner(stroke: UIStroke, flashColor: Color3, baseColor: Color3)
		stroke.Color = flashColor
		Animator.Tween(stroke, Animator.Infos.Smooth, {
			Color = baseColor,
		})
	end

	function Animator.OpenWindow(container: Frame, targetSize: UDim2, scanBar: Frame?, scaleObj: UIScale?)
		container.Visible = true

		if scaleObj then
			scaleObj.Scale = 0.94
			Animator.Tween(scaleObj, Animator.Infos.WindowOpen, { Scale = 1 })
		end

		-- Vertical slit unfold effect (from thin tactical bar to full height)
		local startSize = UDim2.new(targetSize.X.Scale, targetSize.X.Offset, 0, 6)
		container.Size = startSize
		Animator.Tween(container, Animator.Infos.WindowOpen, {
			Size = targetSize,
		})

		if scanBar then
			scanBar.Visible = true
			scanBar.Position = UDim2.fromScale(0, 0)
			scanBar.BackgroundTransparency = 0.35
			local tween = Animator.Tween(scanBar, Animator.Infos.Scanline, {
				Position = UDim2.fromScale(0, 1),
				BackgroundTransparency = 1,
			})
			tween.Completed:Connect(function()
				if scanBar and scanBar.Parent then
					scanBar.Visible = false
				end
			end)
		end
	end

	function Animator.CloseWindow(container: Frame, currentSize: UDim2, scaleObj: UIScale?, onComplete: (() -> ())?)
		if scaleObj then
			Animator.Tween(scaleObj, Animator.Infos.WindowClose, { Scale = 0.95 })
		end

		local collapseSize = UDim2.new(currentSize.X.Scale, currentSize.X.Offset, 0, 4)
		local tween = Animator.Tween(container, Animator.Infos.WindowClose, {
			Size = collapseSize,
		})
		tween.Completed:Connect(function(state)
			if state == Enum.PlaybackState.Completed then
				container.Visible = false
				container.Size = currentSize
				if scaleObj then
					scaleObj.Scale = 1
				end
				if onComplete then
					onComplete()
				end
			end
		end)
	end

	function Animator.SlideTabIn(page: ScrollingFrame)
		page.Visible = true
		page.Position = UDim2.new(0, 18, 0, 0)
		Animator.Tween(page, Animator.Infos.Smooth, {
			Position = UDim2.new(0, 0, 0, 0),
		})
	end

	return Animator
end

__modules["Components/Notifications"] = function()
	--[[
		YoRHa UI Library :: Components/Notifications
		NieR: Automata tactical alert banners with severity styling,
		draining timeline bar, auto-stacking, and optional female voice alert trigger.
	]]

	local Animator = __require("Core/Animator")

	export type NotifyOptions = {
		Title: string,
		Content: string?,
		Duration: number?,
		Type: ("Info" | "Success" | "Warning" | "Alert")?,
		Tag: string?,
		SoundKey: string?,
		Silent: boolean?,
	}

	local Notifications = {}

	function Notifications.Create(screenGui: ScreenGui, themeMgr: any, soundMgr: any, janitor: any)
		local holder = Instance.new("Frame")
		holder.Name = "YoRHa_Notifications"
		holder.AnchorPoint = Vector2.new(1, 1)
		holder.Position = UDim2.new(1, -20, 1, -20)
		holder.Size = UDim2.new(0, 340, 1, -40)
		holder.BackgroundTransparency = 1
		holder.ZIndex = 100
		holder.Parent = screenGui

		local layout = Instance.new("UIListLayout")
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		layout.Padding = UDim.new(0, 8)
		layout.Parent = holder

		local counter = 0
		local controller = {}

		local function getAccentKey(notifyType: string?): string
			if notifyType == "Success" then
				return "Success"
			elseif notifyType == "Warning" then
				return "Warning"
			elseif notifyType == "Alert" then
				return "Danger"
			end
			return "Accent"
		end

		local function getDefaultSoundKey(notifyType: string?): string
			if notifyType == "Alert" then
				return "AlertVoice"
			elseif notifyType == "Warning" then
				return "NotifyWarning"
			elseif notifyType == "Success" then
				return "NotifySuccess"
			end
			return "NotifyInfo"
		end

		function controller:Notify(opts: NotifyOptions)
			counter += 1
			local notifyType = opts.Type or "Info"
			local duration = opts.Duration or 4.5
			local accentKey = getAccentKey(notifyType)

			local cardWrapper = Instance.new("Frame")
			cardWrapper.Name = "Notify_" .. tostring(counter)
			cardWrapper.Size = UDim2.new(1, 0, 0, 0)
			cardWrapper.AutomaticSize = Enum.AutomaticSize.Y
			cardWrapper.BackgroundTransparency = 1
			cardWrapper.LayoutOrder = counter
			cardWrapper.ZIndex = 101
			cardWrapper.Parent = holder

			local card = Instance.new("Frame")
			card.Name = "Card"
			card.Size = UDim2.new(1, 0, 0, 0)
			card.AutomaticSize = Enum.AutomaticSize.Y
			card.Position = UDim2.new(0, 60, 0, 0)
			card.ClipsDescendants = true
			card.ZIndex = 102
			card.Parent = cardWrapper
			themeMgr:Bind(card, { BackgroundColor3 = "Surface" })

			local stroke = Instance.new("UIStroke")
			stroke.Thickness = 1
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Parent = card
			themeMgr:Bind(stroke, { Color = accentKey })

			-- Left severity stripe
			local stripe = Instance.new("Frame")
			stripe.Size = UDim2.new(0, 4, 1, 0)
			stripe.BorderSizePixel = 0
			stripe.ZIndex = 103
			stripe.Parent = card
			themeMgr:Bind(stripe, { BackgroundColor3 = accentKey })

			-- Inner padding container
			local body = Instance.new("Frame")
			body.Size = UDim2.new(1, -12, 0, 0)
			body.Position = UDim2.new(0, 12, 0, 0)
			body.AutomaticSize = Enum.AutomaticSize.Y
			body.BackgroundTransparency = 1
			body.ZIndex = 103
			body.Parent = card

			local pad = Instance.new("UIPadding")
			pad.PaddingTop = UDim.new(0, 9)
			pad.PaddingBottom = UDim.new(0, 11)
			pad.PaddingLeft = UDim.new(0, 4)
			pad.PaddingRight = UDim.new(0, 10)
			pad.Parent = body

			local bodyLayout = Instance.new("UIListLayout")
			bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
			bodyLayout.Padding = UDim.new(0, 4)
			bodyLayout.Parent = body

			-- Top header row: Diamond + Tag + Title + Close
			local topRow = Instance.new("Frame")
			topRow.Size = UDim2.new(1, 0, 0, 18)
			topRow.BackgroundTransparency = 1
			topRow.LayoutOrder = 1
			topRow.ZIndex = 104
			topRow.Parent = body

			local diamond = Instance.new("Frame")
			diamond.Size = UDim2.new(0, 8, 0, 8)
			diamond.AnchorPoint = Vector2.new(0.5, 0.5)
			diamond.Position = UDim2.new(0, 6, 0.5, 0)
			diamond.Rotation = 45
			diamond.BorderSizePixel = 0
			diamond.ZIndex = 105
			diamond.Parent = topRow
			themeMgr:Bind(diamond, { BackgroundColor3 = accentKey })

			local tagPrefix = opts.Tag or string.upper(notifyType)
			local titleLabel = Instance.new("TextLabel")
			titleLabel.Size = UDim2.new(1, -42, 1, 0)
			titleLabel.Position = UDim2.new(0, 18, 0, 0)
			titleLabel.BackgroundTransparency = 1
			titleLabel.Text = string.format("[%s] %s", tagPrefix, opts.Title)
			titleLabel.TextSize = 13
			titleLabel.TextXAlignment = Enum.TextXAlignment.Left
			titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
			titleLabel.ZIndex = 105
			titleLabel.Parent = topRow
			themeMgr:Bind(titleLabel, { TextColor3 = "Text", Font = "FontPrimary" })

			local closeBtn = Instance.new("TextButton")
			closeBtn.Size = UDim2.new(0, 20, 0, 18)
			closeBtn.AnchorPoint = Vector2.new(1, 0.5)
			closeBtn.Position = UDim2.new(1, 0, 0.5, 0)
			closeBtn.BackgroundTransparency = 1
			closeBtn.Text = "×"
			closeBtn.TextSize = 16
			closeBtn.ZIndex = 106
			closeBtn.Parent = topRow
			themeMgr:Bind(closeBtn, { TextColor3 = "TextMuted", Font = "FontMono" })

			if opts.Content and #opts.Content > 0 then
				local contentLabel = Instance.new("TextLabel")
				contentLabel.Size = UDim2.new(1, -6, 0, 0)
				contentLabel.AutomaticSize = Enum.AutomaticSize.Y
				contentLabel.BackgroundTransparency = 1
				contentLabel.Text = opts.Content
				contentLabel.TextSize = 12
				contentLabel.TextWrapped = true
				contentLabel.TextXAlignment = Enum.TextXAlignment.Left
				contentLabel.LayoutOrder = 2
				contentLabel.ZIndex = 104
				contentLabel.Parent = body
				themeMgr:Bind(contentLabel, { TextColor3 = "TextMuted", Font = "FontMono" })
			end

			-- Bottom draining progress bar
			local timerTrack = Instance.new("Frame")
			timerTrack.AnchorPoint = Vector2.new(0, 1)
			timerTrack.Position = UDim2.new(0, 4, 1, 0)
			timerTrack.Size = UDim2.new(1, -4, 0, 2)
			timerTrack.BorderSizePixel = 0
			timerTrack.BackgroundTransparency = 0.7
			timerTrack.ZIndex = 105
			timerTrack.Parent = card
			themeMgr:Bind(timerTrack, { BackgroundColor3 = "Border" })

			local timerFill = Instance.new("Frame")
			timerFill.Size = UDim2.new(1, 0, 1, 0)
			timerFill.BorderSizePixel = 0
			timerFill.ZIndex = 106
			timerFill.Parent = timerTrack
			themeMgr:Bind(timerFill, { BackgroundColor3 = accentKey })

			-- Sound cue
			if not opts.Silent then
				soundMgr:Play(opts.SoundKey or getDefaultSoundKey(notifyType))
			end

			-- Entrance animation
			card.BackgroundTransparency = 1
			Animator.Tween(card, Animator.Infos.Smooth, {
				Position = UDim2.new(0, 0, 0, 0),
				BackgroundTransparency = 0.04,
			})
			Animator.RotateDiamond(diamond, 225)

			local dismissed = false
			local function dismiss()
				if dismissed then
					return
				end
				dismissed = true
				local outTween = Animator.Tween(card, Animator.Infos.Fast, {
					Position = UDim2.new(0, 80, 0, 0),
					BackgroundTransparency = 1,
				})
				Animator.Tween(stroke, Animator.Infos.Fast, { Transparency = 1 })
				outTween.Completed:Connect(function()
					if cardWrapper and cardWrapper.Parent then
						cardWrapper:Destroy()
					end
				end)
			end

			janitor:AddConnection(closeBtn.MouseButton1Click:Connect(function()
				soundMgr:Play("ButtonClick")
				dismiss()
			end))

			if duration > 0 then
				local barTween = Animator.Tween(
					timerFill,
					TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
					{ Size = UDim2.new(0, 0, 1, 0) }
				)
				janitor:AddConnection(barTween.Completed:Connect(function(state)
					if state == Enum.PlaybackState.Completed then
						dismiss()
					end
				end))
			end

			return {
				Dismiss = dismiss,
			}
		end

		function controller:SetCorner(corner: "BottomRight" | "TopRight")
			if corner == "TopRight" then
				holder.AnchorPoint = Vector2.new(1, 0)
				holder.Position = UDim2.new(1, -20, 0, 20)
				layout.VerticalAlignment = Enum.VerticalAlignment.Top
			else
				holder.AnchorPoint = Vector2.new(1, 1)
				holder.Position = UDim2.new(1, -20, 1, -20)
				layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
			end
		end

		return controller
	end

	return Notifications
end

__modules["Components/Elements"] = function()
	--[[
		YoRHa UI Library :: Components/Elements
		All interactive controls with NieR: Automata visual identity,
		smooth TweenService animations, sound cues, and Flag registration.
	]]

	local Compatibility = __require("Core/Compatibility")
	local Animator = __require("Core/Animator")
	local UserInputService = Compatibility.Services.UserInputService

	local Elements = {}

	local function safeCall(fn: ((...any) -> ...any)?, ...: any)
		if not fn then
			return
		end
		local ok, err = pcall(fn, ...)
		if not ok then
			warn("[YoRHaUI Callback Error]", err)
		end
	end

	local function roundNumber(value: number, decimals: number): number
		if decimals <= 0 then
			return math.floor(value + 0.5)
		end
		local mult = 10 ^ decimals
		return math.floor(value * mult + 0.5) / mult
	end

	local function formatNumber(value: number, decimals: number): string
		if decimals <= 0 then
			return tostring(math.floor(value + 0.5))
		end
		return string.format("%." .. tostring(decimals) .. "f", value)
	end

	local function colorToHex(c: Color3): string
		return string.format("#%02X%02X%02X", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
	end

	local function hexToColor(hex: string): Color3?
		local clean = string.gsub(hex, "#", "")
		if #clean ~= 6 then
			return nil
		end
		local r = tonumber(string.sub(clean, 1, 2), 16)
		local g = tonumber(string.sub(clean, 3, 4), 16)
		local b = tonumber(string.sub(clean, 5, 6), 16)
		if r and g and b then
			return Color3.fromRGB(r, g, b)
		end
		return nil
	end

	local KEY_BLACKLIST: { [Enum.KeyCode]: boolean } = {
		[Enum.KeyCode.Unknown] = true,
		[Enum.KeyCode.Escape] = true,
		[Enum.KeyCode.W] = true,
		[Enum.KeyCode.A] = true,
		[Enum.KeyCode.S] = true,
		[Enum.KeyCode.D] = true,
	}

	local function formatInputName(inputObj: Enum.KeyCode | Enum.UserInputType): string
		if inputObj == Enum.UserInputType.MouseButton1 then
			return "MB1"
		elseif inputObj == Enum.UserInputType.MouseButton2 then
			return "MB2"
		elseif inputObj == Enum.UserInputType.MouseButton3 then
			return "MB3"
		end
		return (inputObj :: Enum.KeyCode).Name
	end

	function Elements.AttachSectionAPI(sectionContainer: Frame, ctx: any)
		local themeMgr = ctx.Theme
		local soundMgr = ctx.Sound
		local janitor = ctx.Janitor
		local flags = ctx.Flags
		local flagControls = ctx.FlagControls
		local searchEntries = ctx.SearchEntries

		local elementOrder = 0
		local sectionApi = {}

		local function registerSearch(root: GuiObject, text: string)
			table.insert(searchEntries, {
				Root = root,
				Text = string.lower(text or ""),
				Section = ctx.SectionRoot,
			})
		end

		local function nextOrder(): number
			elementOrder += 1
			return elementOrder
		end

		--// LABEL
		function sectionApi:AddLabel(optsOrText: string | { Text: string, Badge: string?, ColorKey: string? })
			local opts = if typeof(optsOrText) == "string" then { Text = optsOrText } else optsOrText
			local row = Instance.new("Frame")
			row.Name = "Label"
			row.Size = UDim2.new(1, 0, 0, 24)
			row.AutomaticSize = Enum.AutomaticSize.Y
			row.BackgroundTransparency = 1
			row.LayoutOrder = nextOrder()
			row.Parent = sectionContainer

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(if opts.Badge then 0.72 else 1, 0, 0, 20)
			lbl.AutomaticSize = Enum.AutomaticSize.Y
			lbl.BackgroundTransparency = 1
			lbl.Text = opts.Text or ""
			lbl.TextSize = 13
			lbl.TextWrapped = true
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = row
			themeMgr:Bind(lbl, {
				TextColor3 = opts.ColorKey or "Text",
				Font = "FontPrimary",
			})

			local badgeLbl: TextLabel? = nil
			if opts.Badge then
				local b = Instance.new("TextLabel")
				b.Size = UDim2.new(0.28, -4, 0, 20)
				b.Position = UDim2.new(0.72, 4, 0, 0)
				b.BackgroundTransparency = 1
				b.Text = "[" .. opts.Badge .. "]"
				b.TextSize = 12
				b.TextXAlignment = Enum.TextXAlignment.Right
				b.Parent = row
				themeMgr:Bind(b, { TextColor3 = "TextMuted", Font = "FontMono" })
				badgeLbl = b
			end

			registerSearch(row, (opts.Text or "") .. " " .. (opts.Badge or ""))

			return {
				Root = row,
				SetText = function(_, newText: string, newBadge: string?)
					lbl.Text = newText
					if badgeLbl and newBadge ~= nil then
						badgeLbl.Text = "[" .. newBadge .. "]"
					end
				end,
				SetVisible = function(_, v: boolean)
					row.Visible = v
				end,
			}
		end

		--// PARAGRAPH
		function sectionApi:AddParagraph(opts: { Title: string, Content: string })
			local box = Instance.new("Frame")
			box.Name = "Paragraph"
			box.Size = UDim2.new(1, 0, 0, 0)
			box.AutomaticSize = Enum.AutomaticSize.Y
			box.LayoutOrder = nextOrder()
			box.Parent = sectionContainer
			themeMgr:Bind(box, { BackgroundColor3 = "SurfaceAlt" })

			local stroke = Instance.new("UIStroke")
			stroke.Thickness = 1
			stroke.Parent = box
			themeMgr:Bind(stroke, { Color = "Border" })

			local pad = Instance.new("UIPadding")
			pad.PaddingTop = UDim.new(0, 8)
			pad.PaddingBottom = UDim.new(0, 8)
			pad.PaddingLeft = UDim.new(0, 10)
			pad.PaddingRight = UDim.new(0, 10)
			pad.Parent = box

			local list = Instance.new("UIListLayout")
			list.SortOrder = Enum.SortOrder.LayoutOrder
			list.Padding = UDim.new(0, 4)
			list.Parent = box

			local title = Instance.new("TextLabel")
			title.Size = UDim2.new(1, 0, 0, 16)
			title.BackgroundTransparency = 1
			title.Text = "◆ " .. (opts.Title or "NOTE")
			title.TextSize = 13
			title.TextXAlignment = Enum.TextXAlignment.Left
			title.LayoutOrder = 1
			title.Parent = box
			themeMgr:Bind(title, { TextColor3 = "Accent", Font = "FontPrimary" })

			local body = Instance.new("TextLabel")
			body.Size = UDim2.new(1, 0, 0, 0)
			body.AutomaticSize = Enum.AutomaticSize.Y
			body.BackgroundTransparency = 1
			body.Text = opts.Content or ""
			body.TextSize = 12
			body.TextWrapped = true
			body.TextXAlignment = Enum.TextXAlignment.Left
			body.LayoutOrder = 2
			body.Parent = box
			themeMgr:Bind(body, { TextColor3 = "TextMuted", Font = "FontMono" })

			registerSearch(box, (opts.Title or "") .. " " .. (opts.Content or ""))

			return {
				Root = box,
				SetTitle = function(_, t: string)
					title.Text = "◆ " .. t
				end,
				SetContent = function(_, c: string)
					body.Text = c
				end,
				SetVisible = function(_, v: boolean)
					box.Visible = v
				end,
			}
		end

		--// DIVIDER
		function sectionApi:AddDivider(labelText: string?)
			local holder = Instance.new("Frame")
			holder.Name = "Divider"
			holder.Size = UDim2.new(1, 0, 0, if labelText then 18 else 10)
			holder.BackgroundTransparency = 1
			holder.LayoutOrder = nextOrder()
			holder.Parent = sectionContainer

			local line = Instance.new("Frame")
			line.AnchorPoint = Vector2.new(0, 0.5)
			line.Position = UDim2.new(0, 0, 0.5, 0)
			line.Size = UDim2.new(1, 0, 0, 1)
			line.BorderSizePixel = 0
			line.Parent = holder
			themeMgr:Bind(line, { BackgroundColor3 = "Border" })

			if labelText and #labelText > 0 then
				local tag = Instance.new("TextLabel")
				tag.AnchorPoint = Vector2.new(0.5, 0.5)
				tag.Position = UDim2.new(0.5, 0, 0.5, 0)
				tag.Size = UDim2.new(0, 0, 1, 0)
				tag.AutomaticSize = Enum.AutomaticSize.X
				tag.Text = "  [" .. string.upper(labelText) .. "]  "
				tag.TextSize = 11
				tag.BorderSizePixel = 0
				tag.Parent = holder
				themeMgr:Bind(tag, {
					BackgroundColor3 = "Surface",
					TextColor3 = "TextMuted",
					Font = "FontMono",
				})
			end

			return {
				Root = holder,
			}
		end

		--// BUTTON
		function sectionApi:AddButton(opts: {
			Title: string,
			Description: string?,
			Style: ("Default" | "Danger")?,
			Confirm: boolean?,
			Callback: (() -> ())?,
		})
			local isDanger = opts.Style == "Danger"
			local hasDesc = opts.Description ~= nil and #opts.Description > 0
			local height = if hasDesc then 48 else 34

			local btn = Instance.new("TextButton")
			btn.Name = "Button_" .. (opts.Title or "Btn")
			btn.Size = UDim2.new(1, 0, 0, height)
			btn.AutoButtonColor = false
			btn.Text = ""
			btn.ClipsDescendants = true
			btn.LayoutOrder = nextOrder()
			btn.Parent = sectionContainer
			themeMgr:Bind(btn, { BackgroundColor3 = "Element" })

			local stroke = Instance.new("UIStroke")
			stroke.Thickness = 1
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Parent = btn
			themeMgr:Bind(stroke, { Color = if isDanger then "Danger" else "Border" })

			-- NieR left-to-right sweep overlay
			local sweep = Instance.new("Frame")
			sweep.Size = UDim2.fromScale(0, 1)
			sweep.BorderSizePixel = 0
			sweep.ZIndex = 1
			sweep.Parent = btn
			themeMgr:Bind(sweep, { BackgroundColor3 = if isDanger then "Danger" else "Accent" })

			-- Left diamond marker
			local diamond = Instance.new("Frame")
			diamond.Size = UDim2.new(0, 8, 0, 8)
			diamond.AnchorPoint = Vector2.new(0.5, 0.5)
			diamond.Position = UDim2.new(0, 16, 0.5, 0)
			diamond.Rotation = 45
			diamond.BorderSizePixel = 0
			diamond.ZIndex = 3
			diamond.Parent = btn
			themeMgr:Bind(diamond, { BackgroundColor3 = if isDanger then "Danger" else "Accent" })

			local title = Instance.new("TextLabel")
			title.Size = UDim2.new(1, -90, 0, 18)
			title.Position = UDim2.new(0, 32, 0, if hasDesc then 7 else 8)
			title.BackgroundTransparency = 1
			title.Text = opts.Title or "Button"
			title.TextSize = 13
			title.TextXAlignment = Enum.TextXAlignment.Left
			title.ZIndex = 3
			title.Parent = btn
			themeMgr:Bind(title, {
				TextColor3 = if isDanger then "Danger" else "Text",
				Font = "FontPrimary",
			})

			if hasDesc then
				local desc = Instance.new("TextLabel")
				desc.Size = UDim2.new(1, -90, 0, 14)
				desc.Position = UDim2.new(0, 32, 0, 26)
				desc.BackgroundTransparency = 1
				desc.Text = opts.Description :: string
				desc.TextSize = 11
				desc.TextXAlignment = Enum.TextXAlignment.Left
				desc.ZIndex = 3
				desc.Parent = btn
				themeMgr:Bind(desc, { TextColor3 = "TextMuted", Font = "FontMono" })
			end

			local actionTag = Instance.new("TextLabel")
			actionTag.AnchorPoint = Vector2.new(1, 0.5)
			actionTag.Position = UDim2.new(1, -10, 0.5, 0)
			actionTag.Size = UDim2.new(0, 68, 0, 18)
			actionTag.BackgroundTransparency = 1
			actionTag.Text = if opts.Confirm then "[EXEC?]" else "[RUN]"
			actionTag.TextSize = 11
			actionTag.TextXAlignment = Enum.TextXAlignment.Right
			actionTag.ZIndex = 3
			actionTag.Parent = btn
			themeMgr:Bind(actionTag, { TextColor3 = "TextMuted", Font = "FontMono" })

			local disabled = false
			local armed = false
			local isHover = false

			local function updateHoverVisual(hovering: boolean)
				isHover = hovering
				if disabled then
					return
				end
				Animator.Sweep(sweep, hovering)
				Animator.RotateDiamond(diamond, if hovering then 135 else 45)
				Animator.Tween(title, Animator.Infos.Fast, {
					TextColor3 = if hovering then themeMgr.Current.TextInverted elseif isDanger then themeMgr.Current.Danger else themeMgr.Current.Text,
				})
				Animator.Tween(diamond, Animator.Infos.Fast, {
					BackgroundColor3 = if hovering then themeMgr.Current.TextInverted elseif isDanger then themeMgr.Current.Danger else themeMgr.Current.Accent,
				})
				Animator.Tween(actionTag, Animator.Infos.Fast, {
					TextColor3 = if hovering then themeMgr.Current.TextInverted else themeMgr.Current.TextMuted,
				})
			end

			janitor:AddConnection(btn.MouseEnter:Connect(function()
				if not disabled then
					soundMgr:Play("ButtonHover")
				end
				updateHoverVisual(true)
			end))

			janitor:AddConnection(btn.MouseLeave:Connect(function()
				updateHoverVisual(false)
			end))

			janitor:AddConnection(btn.MouseButton1Click:Connect(function()
				if disabled then
					return
				end
				if opts.Confirm and not armed then
					armed = true
					actionTag.Text = "[CONFIRM]"
					soundMgr:Play("ButtonHover", 1.25)
					task.delay(2.5, function()
						if armed and actionTag.Parent then
							armed = false
							actionTag.Text = "[EXEC?]"
						end
					end)
					return
				end
				armed = false
				if opts.Confirm then
					actionTag.Text = "[EXEC?]"
				end
				soundMgr:Play("ButtonClick")
				Animator.PulseCorner(stroke, themeMgr.Current.Accent, if isDanger then themeMgr.Current.Danger else themeMgr.Current.Border)
				safeCall(opts.Callback)
			end))

			themeMgr:OnChanged(function()
				updateHoverVisual(isHover)
			end)

			registerSearch(btn, (opts.Title or "") .. " " .. (opts.Description or ""))

			return {
				Root = btn,
				SetTitle = function(_, newTitle: string)
					title.Text = newTitle
				end,
				SetDisabled = function(_, state: boolean)
					disabled = state
					btn.BackgroundTransparency = if state then 0.5 else 0
				end,
				SetVisible = function(_, v: boolean)
					btn.Visible = v
				end,
			}
		end

		--// TOGGLE
		function sectionApi:AddToggle(opts: {
			Title: string,
			Description: string?,
			Default: boolean?,
			Flag: string?,
			Callback: ((boolean) -> ())?,
		})
			local value = opts.Default == true
			local hasDesc = opts.Description ~= nil and #opts.Description > 0
			local height = if hasDesc then 48 else 34

			local row = Instance.new("TextButton")
			row.Name = "Toggle_" .. (opts.Title or "Toggle")
			row.Size = UDim2.new(1, 0, 0, height)
			row.AutoButtonColor = false
			row.Text = ""
			row.LayoutOrder = nextOrder()
			row.Parent = sectionContainer
			themeMgr:Bind(row, { BackgroundColor3 = "Element" })

			local stroke = Instance.new("UIStroke")
			stroke.Thickness = 1
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Parent = row
			themeMgr:Bind(stroke, { Color = "Border" })

			-- Left indicator bar
			local leftBar = Instance.new("Frame")
			leftBar.Size = UDim2.new(0, 3, 1, 0)
			leftBar.BorderSizePixel = 0
			leftBar.Parent = row

			local title = Instance.new("TextLabel")
			title.Size = UDim2.new(1, -110, 0, 18)
			title.Position = UDim2.new(0, 12, 0, if hasDesc then 7 else 8)
			title.BackgroundTransparency = 1
			title.Text = opts.Title or "Toggle"
			title.TextSize = 13
			title.TextXAlignment = Enum.TextXAlignment.Left
			title.Parent = row
			themeMgr:Bind(title, { TextColor3 = "Text", Font = "FontPrimary" })

			if hasDesc then
				local desc = Instance.new("TextLabel")
				desc.Size = UDim2.new(1, -110, 0, 14)
				desc.Position = UDim2.new(0, 12, 0, 26)
				desc.BackgroundTransparency = 1
				desc.Text = opts.Description :: string
				desc.TextSize = 11
				desc.TextXAlignment = Enum.TextXAlignment.Left
				desc.Parent = row
				themeMgr:Bind(desc, { TextColor3 = "TextMuted", Font = "FontMono" })
			end

			local stateTag = Instance.new("TextLabel")
			stateTag.AnchorPoint = Vector2.new(1, 0.5)
			stateTag.Position = UDim2.new(1, -56, 0.5, 0)
			stateTag.Size = UDim2.new(0, 40, 0, 16)
			stateTag.BackgroundTransparency = 1
			stateTag.TextSize = 11
			stateTag.TextXAlignment = Enum.TextXAlignment.Right
			stateTag.Parent = row
			themeMgr:Bind(stateTag, { Font = "FontMono" })

			-- NieR Switch Track
			local track = Instance.new("Frame")
			track.AnchorPoint = Vector2.new(1, 0.5)
			track.Position = UDim2.new(1, -10, 0.5, 0)
			track.Size = UDim2.new(0, 38, 0, 18)
			track.BorderSizePixel = 0
			track.Parent = row

			local trackStroke = Instance.new("UIStroke")
			trackStroke.Thickness = 1
			trackStroke.Parent = track
			themeMgr:Bind(trackStroke, { Color = "Border" })

			local knob = Instance.new("Frame")
			knob.AnchorPoint = Vector2.new(0, 0.5)
			knob.Size = UDim2.new(0, 12, 0, 12)
			knob.BorderSizePixel = 0
			knob.Parent = track

			local function applyVisual(animate: boolean)
				local t = themeMgr.Current
				local knobPos = if value then UDim2.new(1, -15, 0.5, 0) else UDim2.new(0, 3, 0.5, 0)
				local knobRot = if value then 45 else 0
				local trackCol = if value then t.Accent else t.Surface
				local knobCol = if value then t.TextInverted else t.TextMuted
				local barCol = if value then t.Accent else t.Border
				stateTag.Text = if value then "[ON]" else "[OFF]"

				if animate then
					Animator.Tween(knob, Animator.Infos.Spring, {
						Position = knobPos,
						Rotation = knobRot,
						BackgroundColor3 = knobCol,
					})
					Animator.Tween(track, Animator.Infos.Smooth, { BackgroundColor3 = trackCol })
					Animator.Tween(leftBar, Animator.Infos.Smooth, { BackgroundColor3 = barCol })
					Animator.Tween(stateTag, Animator.Infos.Fast, {
						TextColor3 = if value then t.Accent else t.TextMuted,
					})
				else
					knob.Position = knobPos
					knob.Rotation = knobRot
					knob.BackgroundColor3 = knobCol
					track.BackgroundColor3 = trackCol
					leftBar.BackgroundColor3 = barCol
					stateTag.TextColor3 = if value then t.Accent else t.TextMuted
				end
			end

			local function setValue(newVal: boolean, silent: boolean?)
				value = newVal == true
				if opts.Flag then
					flags[opts.Flag] = value
				end
				applyVisual(true)
				if not silent then
					soundMgr:Play(if value then "ToggleOn" else "ToggleOff")
				end
				safeCall(opts.Callback, value)
			end

			if opts.Flag then
				flags[opts.Flag] = value
			end
			applyVisual(false)

			janitor:AddConnection(row.MouseEnter:Connect(function()
				Animator.Tween(row, Animator.Infos.Fast, { BackgroundColor3 = themeMgr.Current.ElementHover })
				Animator.Tween(stroke, Animator.Infos.Fast, { Color = themeMgr.Current.BorderFocus })
			end))

			janitor:AddConnection(row.MouseLeave:Connect(function()
				Animator.Tween(row, Animator.Infos.Fast, { BackgroundColor3 = themeMgr.Current.Element })
				Animator.Tween(stroke, Animator.Infos.Fast, { Color = themeMgr.Current.Border })
			end))

			janitor:AddConnection(row.MouseButton1Click:Connect(function()
				setValue(not value)
			end))

			themeMgr:OnChanged(function()
				applyVisual(false)
			end)

			local control = {
				Type = "Toggle",
				Root = row,
				Set = function(_, v: boolean, silent: boolean?)
					setValue(v, silent)
				end,
				Get = function(): boolean
					return value
				end,
				SetVisible = function(_, v: boolean)
					row.Visible = v
				end,
			}

			if opts.Flag then
				flagControls[opts.Flag] = control
			end

			registerSearch(row, (opts.Title or "") .. " " .. (opts.Description or ""))
			return control
		end

		--// SLIDER
		function sectionApi:AddSlider(opts: {
			Title: string,
			Min: number,
			Max: number,
			Default: number?,
			Rounding: number?,
			Suffix: string?,
			Flag: string?,
			Callback: ((number) -> ())?,
		})
			local minVal = opts.Min or 0
			local maxVal = opts.Max or 100
			local rounding = opts.Rounding or 0
			local suffix = opts.Suffix or ""
			local value = math.clamp(roundNumber(opts.Default or minVal, rounding), minVal, maxVal)

			local card = Instance.new("Frame")
			card.Name = "Slider_" .. (opts.Title or "Slider")
			card.Size = UDim2.new(1, 0, 0, 52)
			card.LayoutOrder = nextOrder()
			card.Parent = sectionContainer
			themeMgr:Bind(card, { BackgroundColor3 = "Element" })

			local stroke = Instance.new("UIStroke")
			stroke.Thickness = 1
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Parent = card
			themeMgr:Bind(stroke, { Color = "Border" })

			local title = Instance.new("TextLabel")
			title.Size = UDim2.new(1, -100, 0, 18)
			title.Position = UDim2.new(0, 12, 0, 7)
			title.BackgroundTransparency = 1
			title.Text = opts.Title or "Slider"
			title.TextSize = 13
			title.TextXAlignment = Enum.TextXAlignment.Left
			title.Parent = card
			themeMgr:Bind(title, { TextColor3 = "Text", Font = "FontPrimary" })

			-- Clickable numeric input box for exact value entry
			local valBox = Instance.new("TextBox")
			valBox.AnchorPoint = Vector2.new(1, 0)
			valBox.Position = UDim2.new(1, -10, 0, 6)
			valBox.Size = UDim2.new(0, 78, 0, 20)
			valBox.ClearTextOnFocus = true
			valBox.TextSize = 12
			valBox.TextXAlignment = Enum.TextXAlignment.Right
			valBox.BorderSizePixel = 0
			valBox.Parent = card
			themeMgr:Bind(valBox, {
				BackgroundColor3 = "SurfaceAlt",
				TextColor3 = "Accent",
				Font = "FontMono",
			})

			local valPad = Instance.new("UIPadding")
			valPad.PaddingRight = UDim.new(0, 6)
			valPad.Parent = valBox

			local track = Instance.new("TextButton")
			track.Name = "Track"
			track.AutoButtonColor = false
			track.Text = ""
			track.Position = UDim2.new(0, 12, 0, 34)
			track.Size = UDim2.new(1, -24, 0, 8)
			track.BorderSizePixel = 0
			track.Parent = card
			themeMgr:Bind(track, { BackgroundColor3 = "Surface" })

			local trackStroke = Instance.new("UIStroke")
			trackStroke.Thickness = 1
			trackStroke.Parent = track
			themeMgr:Bind(trackStroke, { Color = "Border" })

			local fill = Instance.new("Frame")
			fill.Size = UDim2.new(0, 0, 1, 0)
			fill.BorderSizePixel = 0
			fill.Parent = track
			themeMgr:Bind(fill, { BackgroundColor3 = "Accent" })

			local thumb = Instance.new("Frame")
			thumb.AnchorPoint = Vector2.new(0.5, 0.5)
			thumb.Position = UDim2.new(0, 0, 0.5, 0)
			thumb.Size = UDim2.new(0, 10, 0, 10)
			thumb.Rotation = 45
			thumb.BorderSizePixel = 0
			thumb.ZIndex = 3
			thumb.Parent = track
			themeMgr:Bind(thumb, { BackgroundColor3 = "Accent" })

			local function updateText()
				valBox.Text = formatNumber(value, rounding) .. suffix
			end

			local function applyBar(animate: boolean)
				local alpha = if maxVal == minVal then 0 else (value - minVal) / (maxVal - minVal)
				alpha = math.clamp(alpha, 0, 1)
				updateText()
				if animate then
					Animator.Tween(fill, Animator.Infos.Fast, { Size = UDim2.new(alpha, 0, 1, 0) })
					Animator.Tween(thumb, Animator.Infos.Fast, { Position = UDim2.new(alpha, 0, 0.5, 0) })
				else
					fill.Size = UDim2.new(alpha, 0, 1, 0)
					thumb.Position = UDim2.new(alpha, 0, 0.5, 0)
				end
			end

			local function setValue(newVal: number, silent: boolean?)
				local clamped = math.clamp(roundNumber(newVal, rounding), minVal, maxVal)
				local changed = clamped ~= value
				value = clamped
				if opts.Flag then
					flags[opts.Flag] = value
				end
				applyBar(true)
				if changed then
					if not silent then
						soundMgr:Play("SliderTick")
					end
					safeCall(opts.Callback, value)
				end
			end

			if opts.Flag then
				flags[opts.Flag] = value
			end
			applyBar(false)

			local dragging = false
			local function updateFromX(inputX: number)
				local rel = (inputX - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
				rel = math.clamp(rel, 0, 1)
				local raw = minVal + (maxVal - minVal) * rel
				setValue(raw)
			end

			janitor:AddConnection(track.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = true
					Animator.Tween(thumb, Animator.Infos.Fast, { Size = UDim2.new(0, 13, 0, 13) })
					Animator.Tween(stroke, Animator.Infos.Fast, { Color = themeMgr.Current.BorderFocus })
					updateFromX(input.Position.X)
				end
			end))

			janitor:AddConnection(UserInputService.InputChanged:Connect(function(input)
				if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					updateFromX(input.Position.X)
				end
			end))

			janitor:AddConnection(UserInputService.InputEnded:Connect(function(input)
				if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
					dragging = false
					Animator.Tween(thumb, Animator.Infos.Fast, { Size = UDim2.new(0, 10, 0, 10) })
					Animator.Tween(stroke, Animator.Infos.Fast, { Color = themeMgr.Current.Border })
				end
			end))

			janitor:AddConnection(valBox.FocusLost:Connect(function()
				local num = tonumber((string.gsub(valBox.Text, "[^%d%.%-]", "")))
				if num then
					setValue(num)
				else
					updateText()
				end
			end))

			registerSearch(card, opts.Title or "")

			local control = {
				Type = "Slider",
				Root = card,
				Set = function(_, v: number, silent: boolean?)
					setValue(v, silent)
				end,
				Get = function(): number
					return value
				end,
				SetVisible = function(_, v: boolean)
					card.Visible = v
				end,
			}
			if opts.Flag then
				flagControls[opts.Flag] = control
			end
			return control
		end

		--// INPUT / TEXTBOX
		function sectionApi:AddInput(opts: {
			Title: string,
			Placeholder: string?,
			Default: string?,
			Numeric: boolean?,
			Finished: boolean?,
			ClearOnFocus: boolean?,
			Flag: string?,
			Callback: ((string) -> ())?,
		})
			local value = opts.Default or ""

			local card = Instance.new("Frame")
			card.Name = "Input_" .. (opts.Title or "Input")
			card.Size = UDim2.new(1, 0, 0, 56)
			card.LayoutOrder = nextOrder()
			card.Parent = sectionContainer
			themeMgr:Bind(card, { BackgroundColor3 = "Element" })

			local stroke = Instance.new("UIStroke")
			stroke.Thickness = 1
			stroke.Parent = card
			themeMgr:Bind(stroke, { Color = "Border" })

			local title = Instance.new("TextLabel")
			title.Size = UDim2.new(1, -24, 0, 16)
			title.Position = UDim2.new(0, 12, 0, 6)
			title.BackgroundTransparency = 1
			title.Text = opts.Title or "Input"
			title.TextSize = 12
			title.TextXAlignment = Enum.TextXAlignment.Left
			title.Parent = card
			themeMgr:Bind(title, { TextColor3 = "Text", Font = "FontPrimary" })

			local boxWrap = Instance.new("Frame")
			boxWrap.Position = UDim2.new(0, 10, 0, 25)
			boxWrap.Size = UDim2.new(1, -20, 0, 24)
			boxWrap.Parent = card
			themeMgr:Bind(boxWrap, { BackgroundColor3 = "Surface" })

			local boxStroke = Instance.new("UIStroke")
			boxStroke.Thickness = 1
			boxStroke.Parent = boxWrap
			themeMgr:Bind(boxStroke, { Color = "Border" })

			local prompt = Instance.new("TextLabel")
			prompt.Size = UDim2.new(0, 22, 1, 0)
			prompt.Position = UDim2.new(0, 6, 0, 0)
			prompt.BackgroundTransparency = 1
			prompt.Text = ">_"
			prompt.TextSize = 12
			prompt.Parent = boxWrap
			themeMgr:Bind(prompt, { TextColor3 = "Accent", Font = "FontMono" })

			local tb = Instance.new("TextBox")
			tb.Position = UDim2.new(0, 28, 0, 0)
			tb.Size = UDim2.new(1, -34, 1, 0)
			tb.BackgroundTransparency = 1
			tb.Text = value
			tb.PlaceholderText = opts.Placeholder or "Enter value..."
			tb.TextSize = 12
			tb.TextXAlignment = Enum.TextXAlignment.Left
			tb.ClearTextOnFocus = opts.ClearOnFocus == true
			tb.ClipsDescendants = true
			tb.Parent = boxWrap
			themeMgr:Bind(tb, {
				TextColor3 = "Text",
				PlaceholderColor3 = "TextMuted",
				Font = "FontMono",
			})

			local function commit(text: string, silent: boolean?)
				if opts.Numeric then
					text = string.gsub(text, "[^%d%.%-]", "")
				end
				value = text
				tb.Text = text
				if opts.Flag then
					flags[opts.Flag] = value
				end
				if not silent then
					soundMgr:Play("ButtonClick", 1.1)
				end
				safeCall(opts.Callback, value)
			end

			if opts.Flag then
				flags[opts.Flag] = value
			end

			janitor:AddConnection(tb.Focused:Connect(function()
				Animator.Tween(boxStroke, Animator.Infos.Fast, { Color = themeMgr.Current.BorderFocus })
			end))

			janitor:AddConnection(tb.FocusLost:Connect(function()
				Animator.Tween(boxStroke, Animator.Infos.Fast, { Color = themeMgr.Current.Border })
				commit(tb.Text)
			end))

			if not opts.Finished then
				janitor:AddConnection(tb:GetPropertyChangedSignal("Text"):Connect(function()
					if opts.Numeric then
						local filtered = string.gsub(tb.Text, "[^%d%.%-]", "")
						if filtered ~= tb.Text then
							tb.Text = filtered
							return
						end
					end
					value = tb.Text
					if opts.Flag then
						flags[opts.Flag] = value
					end
					safeCall(opts.Callback, value)
				end))
			end

			registerSearch(card, opts.Title or "")

			local control = {
				Type = "Input",
				Root = card,
				Set = function(_, v: string, silent: boolean?)
					commit(tostring(v), silent)
				end,
				Get = function(): string
					return value
				end,
				SetVisible = function(_, v: boolean)
					card.Visible = v
				end,
			}
			if opts.Flag then
				flagControls[opts.Flag] = control
			end
			return control
		end

		--// DROPDOWN (Single, Multi, Searchable)
		function sectionApi:AddDropdown(opts: {
			Title: string,
			Values: { string },
			Default: (string | { [string]: boolean } | { string })?,
			Multi: boolean?,
			Searchable: boolean?,
			Flag: string?,
			Callback: ((any) -> ())?,
		})
			local isMulti = opts.Multi == true
			local items: { string } = table.clone(opts.Values or {})
			local isOpen = false

			local selectedSingle: string? = nil
			local selectedMulti: { [string]: boolean } = {}

			if isMulti then
				if typeof(opts.Default) == "table" then
					for k, v in pairs(opts.Default :: any) do
						if typeof(k) == "number" and typeof(v) == "string" then
							selectedMulti[v] = true
						elseif typeof(k) == "string" and v == true then
							selectedMulti[k] = true
						end
					end
				end
			else
				if typeof(opts.Default) == "string" then
					selectedSingle = opts.Default
				elseif #items > 0 then
					selectedSingle = items[1]
				end
			end

			local container = Instance.new("Frame")
			container.Name = "Dropdown_" .. (opts.Title or "Dropdown")
			container.Size = UDim2.new(1, 0, 0, 44)
			container.ClipsDescendants = true
			container.LayoutOrder = nextOrder()
			container.Parent = sectionContainer
			themeMgr:Bind(container, { BackgroundColor3 = "Element" })

			local stroke = Instance.new("UIStroke")
			stroke.Thickness = 1
			stroke.Parent = container
			themeMgr:Bind(stroke, { Color = "Border" })

			local headerBtn = Instance.new("TextButton")
			headerBtn.Size = UDim2.new(1, 0, 0, 44)
			headerBtn.BackgroundTransparency = 1
			headerBtn.AutoButtonColor = false
			headerBtn.Text = ""
			headerBtn.Parent = container

			local title = Instance.new("TextLabel")
			title.Position = UDim2.new(0, 12, 0, 6)
			title.Size = UDim2.new(1, -44, 0, 15)
			title.BackgroundTransparency = 1
			title.Text = opts.Title or "Dropdown"
			title.TextSize = 12
			title.TextXAlignment = Enum.TextXAlignment.Left
			title.Parent = headerBtn
			themeMgr:Bind(title, { TextColor3 = "Text", Font = "FontPrimary" })

			local previewLbl = Instance.new("TextLabel")
			previewLbl.Position = UDim2.new(0, 12, 0, 22)
			previewLbl.Size = UDim2.new(1, -44, 0, 16)
			previewLbl.BackgroundTransparency = 1
			previewLbl.TextSize = 12
			previewLbl.TextTruncate = Enum.TextTruncate.AtEnd
			previewLbl.TextXAlignment = Enum.TextXAlignment.Left
			previewLbl.Parent = headerBtn
			themeMgr:Bind(previewLbl, { TextColor3 = "Accent", Font = "FontMono" })

			local arrow = Instance.new("TextLabel")
			arrow.AnchorPoint = Vector2.new(1, 0.5)
			arrow.Position = UDim2.new(1, -12, 0.5, 0)
			arrow.Size = UDim2.new(0, 16, 0, 16)
			arrow.BackgroundTransparency = 1
			arrow.Text = "▸"
			arrow.TextSize = 14
			arrow.Parent = headerBtn
			themeMgr:Bind(arrow, { TextColor3 = "TextMuted", Font = "FontMono" })

			local listHolder = Instance.new("Frame")
			listHolder.Position = UDim2.new(0, 8, 0, 46)
			listHolder.Size = UDim2.new(1, -16, 0, 0)
			listHolder.BackgroundTransparency = 1
			listHolder.Parent = container

			local searchBox: TextBox? = nil
			local searchHeight = 0
			if opts.Searchable then
				searchHeight = 28
				local sb = Instance.new("TextBox")
				sb.Size = UDim2.new(1, 0, 0, 24)
				sb.Position = UDim2.new(0, 0, 0, 0)
				sb.PlaceholderText = "Filter options..."
				sb.Text = ""
				sb.TextSize = 12
				sb.TextXAlignment = Enum.TextXAlignment.Left
				sb.ClearTextOnFocus = false
				sb.Parent = listHolder
				themeMgr:Bind(sb, {
					BackgroundColor3 = "Surface",
					TextColor3 = "Text",
					PlaceholderColor3 = "TextMuted",
					Font = "FontMono",
				})
				local sbPad = Instance.new("UIPadding")
				sbPad.PaddingLeft = UDim.new(0, 8)
				sbPad.Parent = sb
				local sbStroke = Instance.new("UIStroke")
				sbStroke.Thickness = 1
				sbStroke.Parent = sb
				themeMgr:Bind(sbStroke, { Color = "Border" })
				searchBox = sb
			end

			local scroll = Instance.new("ScrollingFrame")
			scroll.Position = UDim2.new(0, 0, 0, searchHeight)
			scroll.Size = UDim2.new(1, 0, 0, 120)
			scroll.BackgroundTransparency = 1
			scroll.BorderSizePixel = 0
			scroll.ScrollBarThickness = 3
			scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
			scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
			scroll.Parent = listHolder
			themeMgr:Bind(scroll, { ScrollBarImageColor3 = "Accent" })

			local scrollLayout = Instance.new("UIListLayout")
			scrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
			scrollLayout.Padding = UDim.new(0, 3)
			scrollLayout.Parent = scroll

			local function getCurrentValue(): any
				if isMulti then
					local out: { string } = {}
					for _, optName in ipairs(items) do
						if selectedMulti[optName] then
							table.insert(out, optName)
						end
					end
					return out
				end
				return selectedSingle
			end

			local function syncFlag()
				if opts.Flag then
					if isMulti then
						flags[opts.Flag] = table.clone(selectedMulti)
					else
						flags[opts.Flag] = selectedSingle
					end
				end
			end

			local function updatePreview()
				if isMulti then
					local chosen = getCurrentValue() :: { string }
					if #chosen == 0 then
						previewLbl.Text = "— None —"
					elseif #chosen <= 3 then
						previewLbl.Text = table.concat(chosen, ", ")
					else
						previewLbl.Text = string.format("%s, %s (+%d)", chosen[1], chosen[2], #chosen - 2)
					end
				else
					previewLbl.Text = selectedSingle or "— None —"
				end
			end

			local optionButtons: { { Btn: TextButton, Label: TextLabel, Dot: Frame, Value: string } } = {}

			local function refreshOptionVisuals()
				local t = themeMgr.Current
				for _, entry in ipairs(optionButtons) do
					local active = if isMulti then selectedMulti[entry.Value] == true else selectedSingle == entry.Value
					entry.Dot.BackgroundColor3 = if active then t.Accent else t.Border
					entry.Dot.Rotation = if active then 45 else 0
					entry.Label.TextColor3 = if active then t.Accent else t.Text
					entry.Btn.BackgroundColor3 = if active then t.SurfaceAlt else t.Surface
				end
				updatePreview()
			end

			local function getExpandedHeight(): number
				local visibleCount = 0
				for _, entry in ipairs(optionButtons) do
					if entry.Btn.Visible then
						visibleCount += 1
					end
				end
				local listPx = math.min(math.max(visibleCount, 1) * 27, 138)
				scroll.Size = UDim2.new(1, 0, 0, listPx)
				return 52 + searchHeight + listPx
			end

			local function setOpen(open: boolean, silent: boolean?)
				isOpen = open
				if not silent then
					soundMgr:Play(if open then "DropdownOpen" else "DropdownClose")
				end
				Animator.Tween(arrow, Animator.Infos.Fast, { Rotation = if open then 90 else 0 })
				Animator.Tween(stroke, Animator.Infos.Fast, {
					Color = if open then themeMgr.Current.BorderFocus else themeMgr.Current.Border,
				})
				local targetH = if open then getExpandedHeight() else 44
				Animator.Tween(container, Animator.Infos.Smooth, {
					Size = UDim2.new(1, 0, 0, targetH),
				})
			end

			local function buildOptions(newValues: { string })
				for _, child in ipairs(scroll:GetChildren()) do
					if child:IsA("TextButton") then
						child:Destroy()
					end
				end
				table.clear(optionButtons)
				items = table.clone(newValues)

				for idx, optVal in ipairs(items) do
					local ob = Instance.new("TextButton")
					ob.Name = "Opt_" .. optVal
					ob.Size = UDim2.new(1, -4, 0, 24)
					ob.AutoButtonColor = false
					ob.Text = ""
					ob.LayoutOrder = idx
					ob.Parent = scroll

					local obStroke = Instance.new("UIStroke")
					obStroke.Thickness = 1
					obStroke.Transparency = 0.5
					obStroke.Parent = ob
					themeMgr:Bind(obStroke, { Color = "Border" })

					local dot = Instance.new("Frame")
					dot.AnchorPoint = Vector2.new(0, 0.5)
					dot.Position = UDim2.new(0, 8, 0.5, 0)
					dot.Size = UDim2.new(0, 6, 0, 6)
					dot.BorderSizePixel = 0
					dot.Parent = ob

					local lbl = Instance.new("TextLabel")
					lbl.Position = UDim2.new(0, 22, 0, 0)
					lbl.Size = UDim2.new(1, -28, 1, 0)
					lbl.BackgroundTransparency = 1
					lbl.Text = optVal
					lbl.TextSize = 12
					lbl.TextXAlignment = Enum.TextXAlignment.Left
					lbl.Parent = ob
					themeMgr:Bind(lbl, { Font = "FontMono" })

					table.insert(optionButtons, {
						Btn = ob,
						Label = lbl,
						Dot = dot,
						Value = optVal,
					})

					ob.MouseEnter:Connect(function()
						soundMgr:Play("ButtonHover", 1.2)
						Animator.Tween(ob, Animator.Infos.Fast, { BackgroundColor3 = themeMgr.Current.ElementHover })
					end)
					ob.MouseLeave:Connect(function()
						refreshOptionVisuals()
					end)

					ob.MouseButton1Click:Connect(function()
						soundMgr:Play("ButtonClick")
						if isMulti then
							selectedMulti[optVal] = not selectedMulti[optVal]
							syncFlag()
							refreshOptionVisuals()
							safeCall(opts.Callback, table.clone(selectedMulti))
						else
							selectedSingle = optVal
							syncFlag()
							refreshOptionVisuals()
							setOpen(false, true)
							safeCall(opts.Callback, selectedSingle)
						end
					end)
				end

				refreshOptionVisuals()
				if isOpen then
					container.Size = UDim2.new(1, 0, 0, getExpandedHeight())
				end
			end

			if searchBox then
				janitor:AddConnection(searchBox:GetPropertyChangedSignal("Text"):Connect(function()
					local q = string.lower(searchBox.Text)
					for _, entry in ipairs(optionButtons) do
						entry.Btn.Visible = (q == "" or string.find(string.lower(entry.Value), q, 1, true) ~= nil)
					end
					if isOpen then
						container.Size = UDim2.new(1, 0, 0, getExpandedHeight())
					end
				end))
			end

			janitor:AddConnection(headerBtn.MouseButton1Click:Connect(function()
				setOpen(not isOpen)
			end))

			themeMgr:OnChanged(function()
				refreshOptionVisuals()
			end)

			syncFlag()
			buildOptions(items)
			registerSearch(container, opts.Title or "")

			local control = {
				Type = "Dropdown",
				Root = container,
				Set = function(_, val: any, silent: boolean?)
					if isMulti and typeof(val) == "table" then
						table.clear(selectedMulti)
						for k, v in pairs(val) do
							if typeof(k) == "number" and typeof(v) == "string" then
								selectedMulti[v] = true
							elseif typeof(k) == "string" and v == true then
								selectedMulti[k] = true
							end
						end
						syncFlag()
						refreshOptionVisuals()
						if not silent then
							safeCall(opts.Callback, table.clone(selectedMulti))
						end
					elseif not isMulti then
						selectedSingle = val
						syncFlag()
						refreshOptionVisuals()
						if not silent then
							safeCall(opts.Callback, selectedSingle)
						end
					end
				end,
				Get = function()
					return if isMulti then table.clone(selectedMulti) else selectedSingle
				end,
				Refresh = function(_, newValues: { string }, keepSelection: boolean?)
					if not keepSelection then
						selectedSingle = newValues[1]
						table.clear(selectedMulti)
					end
					buildOptions(newValues)
					syncFlag()
				end,
				SetVisible = function(_, v: boolean)
					container.Visible = v
				end,
			}
			if opts.Flag then
				flagControls[opts.Flag] = control
			end
			return control
		end

		--// KEYBIND
		function sectionApi:AddKeybind(opts: {
			Title: string,
			Default: (Enum.KeyCode | Enum.UserInputType | string)?,
			Mode: ("Toggle" | "Hold" | "Always")?,
			Flag: string?,
			Callback: ((boolean) -> ())?,
			ChangedCallback: ((Enum.KeyCode | Enum.UserInputType) -> ())?,
		})
			local currentKey: Enum.KeyCode | Enum.UserInputType = Enum.KeyCode.F
			if typeof(opts.Default) == "EnumItem" then
				currentKey = opts.Default :: any
			elseif typeof(opts.Default) == "string" then
				local kc = (Enum.KeyCode :: any)[opts.Default]
				if kc then
					currentKey = kc
				end
			end

			local mode: string = opts.Mode or "Toggle"
			local active = (mode == "Always")
			local listening = false

			local row = Instance.new("Frame")
			row.Name = "Keybind_" .. (opts.Title or "Keybind")
			row.Size = UDim2.new(1, 0, 0, 34)
			row.LayoutOrder = nextOrder()
			row.Parent = sectionContainer
			themeMgr:Bind(row, { BackgroundColor3 = "Element" })

			local stroke = Instance.new("UIStroke")
			stroke.Thickness = 1
			stroke.Parent = row
			themeMgr:Bind(stroke, { Color = "Border" })

			local title = Instance.new("TextLabel")
			title.Position = UDim2.new(0, 12, 0, 0)
			title.Size = UDim2.new(1, -130, 1, 0)
			title.BackgroundTransparency = 1
			title.Text = opts.Title or "Keybind"
			title.TextSize = 13
			title.TextXAlignment = Enum.TextXAlignment.Left
			title.Parent = row
			themeMgr:Bind(title, { TextColor3 = "Text", Font = "FontPrimary" })

			local modeBtn = Instance.new("TextButton")
			modeBtn.AnchorPoint = Vector2.new(1, 0.5)
			modeBtn.Position = UDim2.new(1, -82, 0.5, 0)
			modeBtn.Size = UDim2.new(0, 56, 0, 20)
			modeBtn.BackgroundTransparency = 1
			modeBtn.Text = "[" .. string.upper(mode) .. "]"
			modeBtn.TextSize = 10
			modeBtn.Parent = row
			themeMgr:Bind(modeBtn, { TextColor3 = "TextMuted", Font = "FontMono" })

			local keyBtn = Instance.new("TextButton")
			keyBtn.AnchorPoint = Vector2.new(1, 0.5)
			keyBtn.Position = UDim2.new(1, -8, 0.5, 0)
			keyBtn.Size = UDim2.new(0, 68, 0, 22)
			keyBtn.AutoButtonColor = false
			keyBtn.Text = "[" .. formatInputName(currentKey) .. "]"
			keyBtn.TextSize = 11
			keyBtn.Parent = row
			themeMgr:Bind(keyBtn, {
				BackgroundColor3 = "Surface",
				TextColor3 = "Accent",
				Font = "FontMono",
			})

			local kbStroke = Instance.new("UIStroke")
			kbStroke.Thickness = 1
			kbStroke.Parent = keyBtn
			themeMgr:Bind(kbStroke, { Color = "Border" })

			local function syncFlag()
				if opts.Flag then
					flags[opts.Flag] = formatInputName(currentKey)
				end
			end
			syncFlag()

			janitor:AddConnection(keyBtn.MouseButton1Click:Connect(function()
				listening = true
				keyBtn.Text = "[ ... ]"
				soundMgr:Play("ButtonHover", 1.2)
				Animator.Tween(kbStroke, Animator.Infos.Fast, { Color = themeMgr.Current.Accent })
			end))

			janitor:AddConnection(modeBtn.MouseButton1Click:Connect(function()
				if mode == "Toggle" then
					mode = "Hold"
				elseif mode == "Hold" then
					mode = "Always"
				else
					mode = "Toggle"
				end
				active = (mode == "Always")
				modeBtn.Text = "[" .. string.upper(mode) .. "]"
				soundMgr:Play("ButtonClick")
			end))

			janitor:AddConnection(UserInputService.InputBegan:Connect(function(input, gameProcessed)
				if listening then
					if input.UserInputType == Enum.UserInputType.Keyboard then
						if input.KeyCode == Enum.KeyCode.Escape then
							listening = false
							keyBtn.Text = "[" .. formatInputName(currentKey) .. "]"
							Animator.Tween(kbStroke, Animator.Infos.Fast, { Color = themeMgr.Current.Border })
							return
						elseif not KEY_BLACKLIST[input.KeyCode] then
							currentKey = input.KeyCode
							listening = false
							keyBtn.Text = "[" .. formatInputName(currentKey) .. "]"
							Animator.Tween(kbStroke, Animator.Infos.Fast, { Color = themeMgr.Current.Border })
							syncFlag()
							soundMgr:Play("ButtonClick")
							safeCall(opts.ChangedCallback, currentKey)
							return
						end
					elseif input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.MouseButton2
						or input.UserInputType == Enum.UserInputType.MouseButton3
					then
						currentKey = input.UserInputType
						listening = false
						keyBtn.Text = "[" .. formatInputName(currentKey) .. "]"
						Animator.Tween(kbStroke, Animator.Infos.Fast, { Color = themeMgr.Current.Border })
						syncFlag()
						soundMgr:Play("ButtonClick")
						safeCall(opts.ChangedCallback, currentKey)
						return
					end
				end

				if gameProcessed then
					return
				end

				local matched = (input.KeyCode == currentKey) or (input.UserInputType == currentKey)
				if matched then
					if mode == "Toggle" then
						active = not active
						safeCall(opts.Callback, active)
					elseif mode == "Hold" then
						active = true
						safeCall(opts.Callback, true)
					end
				end
			end))

			janitor:AddConnection(UserInputService.InputEnded:Connect(function(input)
				if mode == "Hold" and ((input.KeyCode == currentKey) or (input.UserInputType == currentKey)) then
					active = false
					safeCall(opts.Callback, false)
				end
			end))

			registerSearch(row, opts.Title or "")

			local control = {
				Type = "Keybind",
				Root = row,
				GetState = function(): boolean
					if mode == "Always" then
						return true
					end
					return active
				end,
				Get = function(): string
					return formatInputName(currentKey)
				end,
				Set = function(_, keyName: string)
					local kc = (Enum.KeyCode :: any)[keyName]
					if kc then
						currentKey = kc
					elseif keyName == "MB1" then
						currentKey = Enum.UserInputType.MouseButton1
					elseif keyName == "MB2" then
						currentKey = Enum.UserInputType.MouseButton2
					elseif keyName == "MB3" then
						currentKey = Enum.UserInputType.MouseButton3
					end
					keyBtn.Text = "[" .. formatInputName(currentKey) .. "]"
					syncFlag()
				end,
				SetVisible = function(_, v: boolean)
					row.Visible = v
				end,
			}
			if opts.Flag then
				flagControls[opts.Flag] = control
			end
			return control
		end

		--// COLOR PICKER (Inline smooth HSV + Hex expansion)
		function sectionApi:AddColorPicker(opts: {
			Title: string,
			Default: Color3?,
			Flag: string?,
			Callback: ((Color3) -> ())?,
		})
			local color = opts.Default or Color3.fromRGB(218, 212, 187)
			local h, s, v = color:ToHSV()
			local isOpen = false

			local container = Instance.new("Frame")
			container.Name = "ColorPicker_" .. (opts.Title or "Color")
			container.Size = UDim2.new(1, 0, 0, 34)
			container.ClipsDescendants = true
			container.LayoutOrder = nextOrder()
			container.Parent = sectionContainer
			themeMgr:Bind(container, { BackgroundColor3 = "Element" })

			local stroke = Instance.new("UIStroke")
			stroke.Thickness = 1
			stroke.Parent = container
			themeMgr:Bind(stroke, { Color = "Border" })

			local headerBtn = Instance.new("TextButton")
			headerBtn.Size = UDim2.new(1, 0, 0, 34)
			headerBtn.BackgroundTransparency = 1
			headerBtn.AutoButtonColor = false
			headerBtn.Text = ""
			headerBtn.Parent = container

			local title = Instance.new("TextLabel")
			title.Position = UDim2.new(0, 12, 0, 0)
			title.Size = UDim2.new(1, -120, 1, 0)
			title.BackgroundTransparency = 1
			title.Text = opts.Title or "Color"
			title.TextSize = 13
			title.TextXAlignment = Enum.TextXAlignment.Left
			title.Parent = headerBtn
			themeMgr:Bind(title, { TextColor3 = "Text", Font = "FontPrimary" })

			local hexPreview = Instance.new("TextLabel")
			hexPreview.AnchorPoint = Vector2.new(1, 0.5)
			hexPreview.Position = UDim2.new(1, -48, 0.5, 0)
			hexPreview.Size = UDim2.new(0, 64, 0, 16)
			hexPreview.BackgroundTransparency = 1
			hexPreview.Text = colorToHex(color)
			hexPreview.TextSize = 11
			hexPreview.TextXAlignment = Enum.TextXAlignment.Right
			hexPreview.Parent = headerBtn
			themeMgr:Bind(hexPreview, { TextColor3 = "TextMuted", Font = "FontMono" })

			local swatch = Instance.new("Frame")
			swatch.AnchorPoint = Vector2.new(1, 0.5)
			swatch.Position = UDim2.new(1, -10, 0.5, 0)
			swatch.Size = UDim2.new(0, 28, 0, 16)
			swatch.BackgroundColor3 = color
			swatch.BorderSizePixel = 0
			swatch.Parent = headerBtn

			local swatchStroke = Instance.new("UIStroke")
			swatchStroke.Thickness = 1
			swatchStroke.Parent = swatch
			themeMgr:Bind(swatchStroke, { Color = "Border" })

			-- Picker Body
			local body = Instance.new("Frame")
			body.Position = UDim2.new(0, 10, 0, 38)
			body.Size = UDim2.new(1, -20, 0, 146)
			body.BackgroundTransparency = 1
			body.Parent = container

			-- 2D Saturation/Value Square
			local svCanvas = Instance.new("TextButton")
			svCanvas.AutoButtonColor = false
			svCanvas.Text = ""
			svCanvas.Size = UDim2.new(1, -30, 0, 110)
			svCanvas.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
			svCanvas.BorderSizePixel = 0
			svCanvas.Parent = body

			local satGrad = Instance.new("UIGradient")
			satGrad.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(1, 1, 1))
			satGrad.Transparency = NumberSequence.new(0, 1)
			satGrad.Parent = svCanvas

			local valOverlay = Instance.new("Frame")
			valOverlay.Size = UDim2.fromScale(1, 1)
			valOverlay.BackgroundColor3 = Color3.new(0, 0, 0)
			valOverlay.BorderSizePixel = 0
			valOverlay.ZIndex = 2
			valOverlay.Parent = svCanvas

			local valGrad = Instance.new("UIGradient")
			valGrad.Rotation = 90
			valGrad.Transparency = NumberSequence.new(1, 0)
			valGrad.Parent = valOverlay

			local svCursor = Instance.new("Frame")
			svCursor.AnchorPoint = Vector2.new(0.5, 0.5)
			svCursor.Size = UDim2.new(0, 8, 0, 8)
			svCursor.Rotation = 45
			svCursor.BackgroundColor3 = Color3.new(1, 1, 1)
			svCursor.ZIndex = 4
			svCursor.Parent = svCanvas
			local svCurStroke = Instance.new("UIStroke")
			svCurStroke.Thickness = 1
			svCurStroke.Color = Color3.new(0, 0, 0)
			svCurStroke.Parent = svCursor

			-- Hue Bar
			local hueBar = Instance.new("TextButton")
			hueBar.AutoButtonColor = false
			hueBar.Text = ""
			hueBar.AnchorPoint = Vector2.new(1, 0)
			hueBar.Position = UDim2.new(1, 0, 0, 0)
			hueBar.Size = UDim2.new(0, 20, 0, 110)
			hueBar.BackgroundColor3 = Color3.new(1, 1, 1)
			hueBar.BorderSizePixel = 0
			hueBar.Parent = body

			local hueGrad = Instance.new("UIGradient")
			hueGrad.Rotation = 90
			hueGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
				ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
				ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
				ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
				ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
				ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
				ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
			})
			hueGrad.Parent = hueBar

			local hueCursor = Instance.new("Frame")
			hueCursor.AnchorPoint = Vector2.new(0.5, 0.5)
			hueCursor.Position = UDim2.new(0.5, 0, h, 0)
			hueCursor.Size = UDim2.new(1, 4, 0, 4)
			hueCursor.BackgroundColor3 = Color3.new(1, 1, 1)
			hueCursor.BorderSizePixel = 0
			hueCursor.ZIndex = 3
			hueCursor.Parent = hueBar

			local hexInput = Instance.new("TextBox")
			hexInput.Position = UDim2.new(0, 0, 0, 118)
			hexInput.Size = UDim2.new(1, 0, 0, 22)
			hexInput.Text = colorToHex(color)
			hexInput.PlaceholderText = "#RRGGBB"
			hexInput.TextSize = 12
			hexInput.ClearTextOnFocus = false
			hexInput.Parent = body
			themeMgr:Bind(hexInput, {
				BackgroundColor3 = "Surface",
				TextColor3 = "Text",
				Font = "FontMono",
			})
			local hexStroke = Instance.new("UIStroke")
			hexStroke.Thickness = 1
			hexStroke.Parent = hexInput
			themeMgr:Bind(hexStroke, { Color = "Border" })

			local function applyColor(silent: boolean?)
				color = Color3.fromHSV(h, s, v)
				svCanvas.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
				svCursor.Position = UDim2.new(s, 0, 1 - v, 0)
				hueCursor.Position = UDim2.new(0.5, 0, h, 0)
				swatch.BackgroundColor3 = color
				local hex = colorToHex(color)
				hexPreview.Text = hex
				if not hexInput:IsFocused() then
					hexInput.Text = hex
				end
				if opts.Flag then
					flags[opts.Flag] = hex
				end
				if not silent then
					safeCall(opts.Callback, color)
				end
			end

			applyColor(true)

			local dragSV = false
			local dragHue = false

			local function updateSV(x: number, y: number)
				s = math.clamp((x - svCanvas.AbsolutePosition.X) / math.max(svCanvas.AbsoluteSize.X, 1), 0, 1)
				v = 1 - math.clamp((y - svCanvas.AbsolutePosition.Y) / math.max(svCanvas.AbsoluteSize.Y, 1), 0, 1)
				applyColor()
			end

			local function updateHue(y: number)
				h = math.clamp((y - hueBar.AbsolutePosition.Y) / math.max(hueBar.AbsoluteSize.Y, 1), 0, 1)
				applyColor()
			end

			janitor:AddConnection(svCanvas.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragSV = true
					updateSV(input.Position.X, input.Position.Y)
				end
			end))

			janitor:AddConnection(hueBar.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragHue = true
					updateHue(input.Position.Y)
				end
			end))

			janitor:AddConnection(UserInputService.InputChanged:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
					if dragSV then
						updateSV(input.Position.X, input.Position.Y)
					elseif dragHue then
						updateHue(input.Position.Y)
					end
				end
			end))

			janitor:AddConnection(UserInputService.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragSV = false
					dragHue = false
				end
			end))

			janitor:AddConnection(hexInput.FocusLost:Connect(function()
				local parsed = hexToColor(hexInput.Text)
				if parsed then
					h, s, v = parsed:ToHSV()
					applyColor()
				else
					hexInput.Text = colorToHex(color)
				end
			end))

			janitor:AddConnection(headerBtn.MouseButton1Click:Connect(function()
				isOpen = not isOpen
				soundMgr:Play(if isOpen then "DropdownOpen" else "DropdownClose")
				Animator.Tween(container, Animator.Infos.Smooth, {
					Size = UDim2.new(1, 0, 0, if isOpen then 192 else 34),
				})
			end))

			registerSearch(container, opts.Title or "")

			local control = {
				Type = "ColorPicker",
				Root = container,
				Set = function(_, newColor: Color3 | string, silent: boolean?)
					if typeof(newColor) == "string" then
						local parsed = hexToColor(newColor)
						if parsed then
							h, s, v = parsed:ToHSV()
							applyColor(silent)
						end
					elseif typeof(newColor) == "Color3" then
						h, s, v = newColor:ToHSV()
						applyColor(silent)
					end
				end,
				Get = function(): Color3
					return color
				end,
				SetVisible = function(_, vis: boolean)
					container.Visible = vis
				end,
			}
			if opts.Flag then
				flagControls[opts.Flag] = control
			end
			return control
		end

		return sectionApi
	end

	return Elements
end

__modules["Components/Window"] = function()
	--[[
		YoRHa UI Library :: Components/Window
		Main NieR: Automata HUD Window:
		  - Slit-expand open/close animations & scanline sweep
		  - Draggable header + bottom-right resize handle
		  - Left sidebar Tabs with sweep highlights & rotating diamonds
		  - Dual-column balanced Sections inside each Tab
		  - Live element Search bar
		  - Minimized floating Pod Pill & ToggleKey (default RightShift)
		  - Optional YoRHa Key System gate & live Watermark
	]]

	local Compatibility = __require("Core/Compatibility")
	local Animator = __require("Core/Animator")
	local Elements = __require("Components/Elements")

	local UserInputService = Compatibility.Services.UserInputService
	local RunService = Compatibility.Services.RunService
	local StatsService = Compatibility.Services.Stats
	local Players = Compatibility.Services.Players

	local Window = {}

	export type WindowOptions = {
		Title: string?,
		Subtitle: string?,
		Version: string?,
		Size: UDim2?,
		ToggleKey: Enum.KeyCode?,
		ShowWatermark: boolean?,
		KeySystem: {
			Enabled: boolean?,
			Title: string?,
			Subtitle: string?,
			Note: string?,
			Keys: { string }?,
			KeyUrl: string?,
			SaveKey: boolean?,
			FileName: string?,
			Validator: ((string) -> boolean)?,
		}?,
	}

	function Window.Create(
		screenGui: ScreenGui,
		themeMgr: any,
		soundMgr: any,
		notifyCtrl: any,
		janitor: any,
		flags: { [string]: any },
		flagControls: { [string]: any },
		opts: WindowOptions
	)
		local toggleKey = opts.ToggleKey or Enum.KeyCode.RightShift
		local targetSize = opts.Size or UDim2.fromOffset(720, 480)
		local minSize = Vector2.new(540, 360)
		local maxSize = Vector2.new(1080, 760)
		local isOpen = true
		local isMinimized = false
		local searchEntries: { { Root: GuiObject, Text: string, Section: GuiObject } } = {}

		-- Main Window Container
		local main = Instance.new("Frame")
		main.Name = "YoRHa_MainWindow"
		main.AnchorPoint = Vector2.new(0.5, 0.5)
		main.Position = UDim2.fromScale(0.5, 0.5)
		main.Size = targetSize
		main.ClipsDescendants = true
		main.Visible = false
		main.Parent = screenGui
		themeMgr:Bind(main, { BackgroundColor3 = "Background" })

		local uiScale = Instance.new("UIScale")
		uiScale.Scale = 1
		uiScale.Parent = main

		local mainStroke = Instance.new("UIStroke")
		mainStroke.Thickness = 1
		mainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		mainStroke.Parent = main
		themeMgr:Bind(mainStroke, { Color = "Border" })

		-- Tactical horizontal grid accents (subtle YoRHa HUD texture)
		for i = 1, 6 do
			local gridLine = Instance.new("Frame")
			gridLine.Name = "GridH_" .. i
			gridLine.Position = UDim2.fromScale(0, i / 7)
			gridLine.Size = UDim2.new(1, 0, 0, 1)
			gridLine.BorderSizePixel = 0
			gridLine.BackgroundTransparency = 0.65
			gridLine.ZIndex = 1
			gridLine.Parent = main
			themeMgr:Bind(gridLine, { BackgroundColor3 = "GridLine" })
		end

		-- 4 Corner Accent Ticks
		local cornerPositions = {
			{ Anchor = Vector2.new(0, 0), Pos = UDim2.new(0, 0, 0, 0) },
			{ Anchor = Vector2.new(1, 0), Pos = UDim2.new(1, 0, 0, 0) },
			{ Anchor = Vector2.new(0, 1), Pos = UDim2.new(0, 0, 1, 0) },
			{ Anchor = Vector2.new(1, 1), Pos = UDim2.new(1, 0, 1, 0) },
		}
		for _, c in ipairs(cornerPositions) do
			local tick = Instance.new("Frame")
			tick.AnchorPoint = c.Anchor
			tick.Position = c.Pos
			tick.Size = UDim2.new(0, 6, 0, 6)
			tick.BorderSizePixel = 0
			tick.ZIndex = 12
			tick.Parent = main
			themeMgr:Bind(tick, { BackgroundColor3 = "Accent" })
		end

		-- Animated Scanline Sweep Bar (plays on Open)
		local scanBar = Instance.new("Frame")
		scanBar.Name = "ScanBar"
		scanBar.Size = UDim2.new(1, 0, 0, 3)
		scanBar.BorderSizePixel = 0
		scanBar.Visible = false
		scanBar.ZIndex = 50
		scanBar.Parent = main
		themeMgr:Bind(scanBar, { BackgroundColor3 = "Scanline" })

		--// HEADER
		local header = Instance.new("Frame")
		header.Name = "Header"
		header.Size = UDim2.new(1, 0, 0, 42)
		header.BorderSizePixel = 0
		header.ZIndex = 4
		header.Parent = main
		themeMgr:Bind(header, { BackgroundColor3 = "Header" })

		local headerLine = Instance.new("Frame")
		headerLine.AnchorPoint = Vector2.new(0, 1)
		headerLine.Position = UDim2.new(0, 0, 1, 0)
		headerLine.Size = UDim2.new(1, 0, 0, 1)
		headerLine.BorderSizePixel = 0
		headerLine.ZIndex = 5
		headerLine.Parent = header
		themeMgr:Bind(headerLine, { BackgroundColor3 = "Border" })

		local headerDiamond = Instance.new("Frame")
		headerDiamond.AnchorPoint = Vector2.new(0.5, 0.5)
		headerDiamond.Position = UDim2.new(0, 20, 0.5, 0)
		headerDiamond.Size = UDim2.new(0, 10, 0, 10)
		headerDiamond.Rotation = 45
		headerDiamond.BorderSizePixel = 0
		headerDiamond.ZIndex = 5
		headerDiamond.Parent = header
		themeMgr:Bind(headerDiamond, { BackgroundColor3 = "Accent" })

		local titleLbl = Instance.new("TextLabel")
		titleLbl.Position = UDim2.new(0, 36, 0, 6)
		titleLbl.Size = UDim2.new(0, 240, 0, 16)
		titleLbl.BackgroundTransparency = 1
		titleLbl.Text = opts.Title or "YoRHa // SCRIPT HUB"
		titleLbl.TextSize = 14
		titleLbl.TextXAlignment = Enum.TextXAlignment.Left
		titleLbl.ZIndex = 5
		titleLbl.Parent = header
		themeMgr:Bind(titleLbl, { TextColor3 = "Text", Font = "FontPrimary" })

		local subLbl = Instance.new("TextLabel")
		subLbl.Position = UDim2.new(0, 36, 0, 23)
		subLbl.Size = UDim2.new(0, 240, 0, 13)
		subLbl.BackgroundTransparency = 1
		subLbl.Text = opts.Subtitle or "POD-042 TACTICAL INTERFACE"
		subLbl.TextSize = 10
		subLbl.TextXAlignment = Enum.TextXAlignment.Left
		subLbl.ZIndex = 5
		subLbl.Parent = header
		themeMgr:Bind(subLbl, { TextColor3 = "TextMuted", Font = "FontMono" })

		-- Search Box in Header
		local searchWrap = Instance.new("Frame")
		searchWrap.AnchorPoint = Vector2.new(1, 0.5)
		searchWrap.Position = UDim2.new(1, -76, 0.5, 0)
		searchWrap.Size = UDim2.new(0, 180, 0, 24)
		searchWrap.ZIndex = 5
		searchWrap.Parent = header
		themeMgr:Bind(searchWrap, { BackgroundColor3 = "Surface" })

		local searchStroke = Instance.new("UIStroke")
		searchStroke.Thickness = 1
		searchStroke.Parent = searchWrap
		themeMgr:Bind(searchStroke, { Color = "Border" })

		local searchBox = Instance.new("TextBox")
		searchBox.Position = UDim2.new(0, 8, 0, 0)
		searchBox.Size = UDim2.new(1, -16, 1, 0)
		searchBox.BackgroundTransparency = 1
		searchBox.Text = ""
		searchBox.PlaceholderText = "Search modules..."
		searchBox.TextSize = 11
		searchBox.TextXAlignment = Enum.TextXAlignment.Left
		searchBox.ClearTextOnFocus = false
		searchBox.ZIndex = 6
		searchBox.Parent = searchWrap
		themeMgr:Bind(searchBox, {
			TextColor3 = "Text",
			PlaceholderColor3 = "TextMuted",
			Font = "FontMono",
		})

		-- Minimize & Close Buttons
		local minBtn = Instance.new("TextButton")
		minBtn.AnchorPoint = Vector2.new(1, 0.5)
		minBtn.Position = UDim2.new(1, -40, 0.5, 0)
		minBtn.Size = UDim2.new(0, 24, 0, 24)
		minBtn.AutoButtonColor = false
		minBtn.Text = "_"
		minBtn.TextSize = 14
		minBtn.ZIndex = 6
		minBtn.Parent = header
		themeMgr:Bind(minBtn, {
			BackgroundColor3 = "Surface",
			TextColor3 = "Text",
			Font = "FontMono",
		})
		local minStroke = Instance.new("UIStroke")
		minStroke.Thickness = 1
		minStroke.Parent = minBtn
		themeMgr:Bind(minStroke, { Color = "Border" })

		local closeBtn = Instance.new("TextButton")
		closeBtn.AnchorPoint = Vector2.new(1, 0.5)
		closeBtn.Position = UDim2.new(1, -10, 0.5, 0)
		closeBtn.Size = UDim2.new(0, 24, 0, 24)
		closeBtn.AutoButtonColor = false
		closeBtn.Text = "×"
		closeBtn.TextSize = 16
		closeBtn.ZIndex = 6
		closeBtn.Parent = header
		themeMgr:Bind(closeBtn, {
			BackgroundColor3 = "Surface",
			TextColor3 = "Danger",
			Font = "FontMono",
		})
		local closeStroke = Instance.new("UIStroke")
		closeStroke.Thickness = 1
		closeStroke.Parent = closeBtn
		themeMgr:Bind(closeStroke, { Color = "Border" })

		--// SIDEBAR
		local sidebar = Instance.new("Frame")
		sidebar.Name = "Sidebar"
		sidebar.Position = UDim2.new(0, 0, 0, 42)
		sidebar.Size = UDim2.new(0, 178, 1, -68)
		sidebar.BorderSizePixel = 0
		sidebar.ZIndex = 3
		sidebar.Parent = main
		themeMgr:Bind(sidebar, { BackgroundColor3 = "Sidebar" })

		local sideDivider = Instance.new("Frame")
		sideDivider.AnchorPoint = Vector2.new(1, 0)
		sideDivider.Position = UDim2.new(1, 0, 0, 0)
		sideDivider.Size = UDim2.new(0, 1, 1, 0)
		sideDivider.BorderSizePixel = 0
		sideDivider.ZIndex = 4
		sideDivider.Parent = sidebar
		themeMgr:Bind(sideDivider, { BackgroundColor3 = "Border" })

		local tabScroll = Instance.new("ScrollingFrame")
		tabScroll.Position = UDim2.new(0, 0, 0, 8)
		tabScroll.Size = UDim2.new(1, -1, 1, -46)
		tabScroll.BackgroundTransparency = 1
		tabScroll.BorderSizePixel = 0
		tabScroll.ScrollBarThickness = 2
		tabScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		tabScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
		tabScroll.ZIndex = 4
		tabScroll.Parent = sidebar
		themeMgr:Bind(tabScroll, { ScrollBarImageColor3 = "Accent" })

		local tabPad = Instance.new("UIPadding")
		tabPad.PaddingLeft = UDim.new(0, 8)
		tabPad.PaddingRight = UDim.new(0, 8)
		tabPad.PaddingTop = UDim.new(0, 4)
		tabPad.Parent = tabScroll

		local tabListLayout = Instance.new("UIListLayout")
		tabListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		tabListLayout.Padding = UDim.new(0, 5)
		tabListLayout.Parent = tabScroll

		local sideHint = Instance.new("TextLabel")
		sideHint.AnchorPoint = Vector2.new(0, 1)
		sideHint.Position = UDim2.new(0, 10, 1, -8)
		sideHint.Size = UDim2.new(1, -20, 0, 24)
		sideHint.BackgroundTransparency = 1
		sideHint.Text = string.format("[%s] TOGGLE UI", toggleKey.Name)
		sideHint.TextSize = 10
		sideHint.TextXAlignment = Enum.TextXAlignment.Left
		sideHint.ZIndex = 4
		sideHint.Parent = sidebar
		themeMgr:Bind(sideHint, { TextColor3 = "TextMuted", Font = "FontMono" })

		--// CONTENT AREA
		local contentArea = Instance.new("Frame")
		contentArea.Name = "ContentArea"
		contentArea.Position = UDim2.new(0, 178, 0, 42)
		contentArea.Size = UDim2.new(1, -178, 1, -68)
		contentArea.BackgroundTransparency = 1
		contentArea.ClipsDescendants = true
		contentArea.ZIndex = 3
		contentArea.Parent = main

		--// FOOTER
		local footer = Instance.new("Frame")
		footer.Name = "Footer"
		footer.AnchorPoint = Vector2.new(0, 1)
		footer.Position = UDim2.new(0, 0, 1, 0)
		footer.Size = UDim2.new(1, 0, 0, 26)
		footer.BorderSizePixel = 0
		footer.ZIndex = 4
		footer.Parent = main
		themeMgr:Bind(footer, { BackgroundColor3 = "Header" })

		local footerLine = Instance.new("Frame")
		footerLine.Size = UDim2.new(1, 0, 0, 1)
		footerLine.BorderSizePixel = 0
		footerLine.ZIndex = 5
		footerLine.Parent = footer
		themeMgr:Bind(footerLine, { BackgroundColor3 = "Border" })

		local statusLbl = Instance.new("TextLabel")
		statusLbl.Position = UDim2.new(0, 12, 0, 0)
		statusLbl.Size = UDim2.new(0.55, 0, 1, 0)
		statusLbl.BackgroundTransparency = 1
		statusLbl.Text = "◆ STATUS: OPERATIONAL"
		statusLbl.TextSize = 10
		statusLbl.TextXAlignment = Enum.TextXAlignment.Left
		statusLbl.ZIndex = 5
		statusLbl.Parent = footer
		themeMgr:Bind(statusLbl, { TextColor3 = "TextMuted", Font = "FontMono" })

		local perfLbl = Instance.new("TextLabel")
		perfLbl.AnchorPoint = Vector2.new(1, 0)
		perfLbl.Position = UDim2.new(1, -24, 0, 0)
		perfLbl.Size = UDim2.new(0.4, 0, 1, 0)
		perfLbl.BackgroundTransparency = 1
		perfLbl.Text = (opts.Version or "v1.0.0") .. " | 60 FPS"
		perfLbl.TextSize = 10
		perfLbl.TextXAlignment = Enum.TextXAlignment.Right
		perfLbl.ZIndex = 5
		perfLbl.Parent = footer
		themeMgr:Bind(perfLbl, { TextColor3 = "TextMuted", Font = "FontMono" })

		-- Bottom-Right Resize Handle
		local resizeHandle = Instance.new("TextButton")
		resizeHandle.AnchorPoint = Vector2.new(1, 1)
		resizeHandle.Position = UDim2.new(1, -2, 1, -2)
		resizeHandle.Size = UDim2.new(0, 16, 0, 16)
		resizeHandle.BackgroundTransparency = 1
		resizeHandle.Text = "◢"
		resizeHandle.TextSize = 11
		resizeHandle.ZIndex = 8
		resizeHandle.Parent = main
		themeMgr:Bind(resizeHandle, { TextColor3 = "Accent", Font = "FontMono" })

		--// MINIMIZED POD PILL
		local podPill = Instance.new("TextButton")
		podPill.Name = "YoRHa_MinimizedPod"
		podPill.AnchorPoint = Vector2.new(0.5, 0)
		podPill.Position = UDim2.new(0.5, 0, 0, 16)
		podPill.Size = UDim2.new(0, 210, 0, 32)
		podPill.AutoButtonColor = false
		podPill.Text = "◆  RESTORE " .. (opts.Title or "YoRHa UI")
		podPill.TextSize = 12
		podPill.Visible = false
		podPill.ZIndex = 80
		podPill.Parent = screenGui
		themeMgr:Bind(podPill, {
			BackgroundColor3 = "Header",
			TextColor3 = "Accent",
			Font = "FontPrimary",
		})
		local pillStroke = Instance.new("UIStroke")
		pillStroke.Thickness = 1
		pillStroke.Parent = podPill
		themeMgr:Bind(pillStroke, { Color = "Accent" })

		--// OPTIONAL WATERMARK PILL
		local watermark = Instance.new("Frame")
		watermark.Name = "YoRHa_Watermark"
		watermark.Position = UDim2.new(0, 16, 0, 16)
		watermark.Size = UDim2.new(0, 260, 0, 26)
		watermark.Visible = opts.ShowWatermark == true
		watermark.ZIndex = 70
		watermark.Parent = screenGui
		themeMgr:Bind(watermark, { BackgroundColor3 = "Header" })

		local wmStroke = Instance.new("UIStroke")
		wmStroke.Thickness = 1
		wmStroke.Parent = watermark
		themeMgr:Bind(wmStroke, { Color = "Border" })

		local wmLabel = Instance.new("TextLabel")
		wmLabel.Size = UDim2.new(1, -16, 1, 0)
		wmLabel.Position = UDim2.new(0, 8, 0, 0)
		wmLabel.BackgroundTransparency = 1
		wmLabel.Text = (opts.Title or "YoRHa") .. " // INITIALIZING"
		wmLabel.TextSize = 11
		wmLabel.TextXAlignment = Enum.TextXAlignment.Left
		wmLabel.ZIndex = 71
		wmLabel.Parent = watermark
		themeMgr:Bind(wmLabel, { TextColor3 = "Text", Font = "FontMono" })

		--// DRAGGING & RESIZING
		local dragging = false
		local dragStart = Vector2.zero
		local startPos = main.Position

		janitor:AddConnection(header.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = Vector2.new(input.Position.X, input.Position.Y)
				startPos = main.Position
			end
		end))

		local resizing = false
		local resizeStart = Vector2.zero
		local startSizePx = Vector2.new(targetSize.X.Offset, targetSize.Y.Offset)

		janitor:AddConnection(resizeHandle.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				resizing = true
				resizeStart = Vector2.new(input.Position.X, input.Position.Y)
				startSizePx = main.AbsoluteSize
			end
		end))

		janitor:AddConnection(UserInputService.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				if dragging then
					local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
					main.Position = UDim2.new(
						startPos.X.Scale,
						startPos.X.Offset + delta.X,
						startPos.Y.Scale,
						startPos.Y.Offset + delta.Y
					)
				elseif resizing then
					local delta = Vector2.new(input.Position.X, input.Position.Y) - resizeStart
					local nx = math.clamp(startSizePx.X + delta.X, minSize.X, maxSize.X)
					local ny = math.clamp(startSizePx.Y + delta.Y, minSize.Y, maxSize.Y)
					targetSize = UDim2.fromOffset(nx, ny)
					main.Size = targetSize
				end
			end
		end))

		janitor:AddConnection(UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
				resizing = false
			end
		end))

		--// LIVE FPS + PING UPDATER
		local frameCount = 0
		local lastClock = os.clock()
		local customWmText: string? = nil

		janitor:AddConnection(RunService.Heartbeat:Connect(function()
			frameCount += 1
			local now = os.clock()
			if now - lastClock >= 0.5 then
				local fps = math.round(frameCount / (now - lastClock))
				frameCount = 0
				lastClock = now

				local ping = 0
				pcall(function()
					ping = math.round(StatsService.Network.ServerStatsItem["Data Ping"]:GetValue())
				end)

				local ver = opts.Version or "v1.0.0"
				perfLbl.Text = string.format("%s | %d FPS | %dms", ver, fps, ping)
				if watermark.Visible then
					local prefix = customWmText or (opts.Title or "YoRHa")
					local playerName = if Players.LocalPlayer then Players.LocalPlayer.Name else "OPERATOR"
					wmLabel.Text = string.format("◆ %s | %s | %d FPS | %dms", prefix, playerName, fps, ping)
					watermark.Size = UDim2.new(0, math.max(220, #wmLabel.Text * 7 + 20), 0, 26)
				end
			end
		end))

		--// SEARCH FILTER
		janitor:AddConnection(searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			local query = string.lower(searchBox.Text)
			local sectionVis: { [GuiObject]: boolean } = {}

			for _, entry in ipairs(searchEntries) do
				local match = (query == "" or string.find(entry.Text, query, 1, true) ~= nil)
				entry.Root.Visible = match
				if match then
					sectionVis[entry.Section] = true
				end
			end

			for _, entry in ipairs(searchEntries) do
				if query == "" then
					entry.Section.Visible = true
				else
					entry.Section.Visible = sectionVis[entry.Section] == true
				end
			end
		end))

		--// OPEN / CLOSE / MINIMIZE
		local function openWindow(silent: boolean?)
			isOpen = true
			isMinimized = false
			podPill.Visible = false
			if not silent then
				soundMgr:Play("OpenUI")
			end
			Animator.OpenWindow(main, targetSize, scanBar, uiScale)
			Animator.RotateDiamond(headerDiamond, 225)
		end

		local function closeWindow(minimizeToPill: boolean?, silent: boolean?)
			if not isOpen then
				return
			end
			isOpen = false
			isMinimized = minimizeToPill == true
			if not silent then
				soundMgr:Play("CloseUI")
			end
			Animator.CloseWindow(main, targetSize, uiScale, function()
				if isMinimized then
					podPill.Visible = true
				end
			end)
		end

		janitor:AddConnection(minBtn.MouseButton1Click:Connect(function()
			soundMgr:Play("ButtonClick")
			closeWindow(true, true)
		end))

		janitor:AddConnection(closeBtn.MouseButton1Click:Connect(function()
			closeWindow(false)
		end))

		janitor:AddConnection(podPill.MouseButton1Click:Connect(function()
			openWindow()
		end))

		janitor:AddConnection(UserInputService.InputBegan:Connect(function(input, gp)
			if gp then
				return
			end
			if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == toggleKey then
				if isOpen then
					closeWindow(false)
				else
					openWindow()
				end
			end
		end))

		--// TABS REGISTRY
		local tabs: { any } = {}
		local activeTab: any = nil
		local tabOrder = 0

		local windowApi = {}

		function windowApi:AddTab(tabOpts: string | { Title: string, Icon: string? })
			local cfg = if typeof(tabOpts) == "string" then { Title = tabOpts } else tabOpts
			tabOrder += 1

			-- Tab Button in Sidebar
			local tabBtn = Instance.new("TextButton")
			tabBtn.Name = "Tab_" .. (cfg.Title or "Tab")
			tabBtn.Size = UDim2.new(1, 0, 0, 34)
			tabBtn.AutoButtonColor = false
			tabBtn.Text = ""
			tabBtn.ClipsDescendants = true
			tabBtn.LayoutOrder = tabOrder
			tabBtn.ZIndex = 5
			tabBtn.Parent = tabScroll
			themeMgr:Bind(tabBtn, { BackgroundColor3 = "Element" })

			local tabStroke = Instance.new("UIStroke")
			tabStroke.Thickness = 1
			tabStroke.Parent = tabBtn
			themeMgr:Bind(tabStroke, { Color = "Border" })

			local sweep = Instance.new("Frame")
			sweep.Size = UDim2.fromScale(0, 1)
			sweep.BorderSizePixel = 0
			sweep.ZIndex = 5
			sweep.Parent = tabBtn
			themeMgr:Bind(sweep, { BackgroundColor3 = "Accent" })

			local diamond = Instance.new("Frame")
			diamond.AnchorPoint = Vector2.new(0.5, 0.5)
			diamond.Position = UDim2.new(0, 14, 0.5, 0)
			diamond.Size = UDim2.new(0, 7, 0, 7)
			diamond.Rotation = 45
			diamond.BorderSizePixel = 0
			diamond.ZIndex = 7
			diamond.Parent = tabBtn
			themeMgr:Bind(diamond, { BackgroundColor3 = "TextMuted" })

			local tabLbl = Instance.new("TextLabel")
			tabLbl.Position = UDim2.new(0, 26, 0, 0)
			tabLbl.Size = UDim2.new(1, -34, 1, 0)
			tabLbl.BackgroundTransparency = 1
			tabLbl.Text = if cfg.Icon then string.format("%s %s", cfg.Icon, cfg.Title) else cfg.Title
			tabLbl.TextSize = 12
			tabLbl.TextXAlignment = Enum.TextXAlignment.Left
			tabLbl.TextTruncate = Enum.TextTruncate.AtEnd
			tabLbl.ZIndex = 7
			tabLbl.Parent = tabBtn
			themeMgr:Bind(tabLbl, { Font = "FontPrimary" })

			-- Tab Page (2-Column Container)
			local page = Instance.new("ScrollingFrame")
			page.Name = "Page_" .. (cfg.Title or "Tab")
			page.Size = UDim2.fromScale(1, 1)
			page.BackgroundTransparency = 1
			page.BorderSizePixel = 0
			page.ScrollBarThickness = 3
			page.AutomaticCanvasSize = Enum.AutomaticSize.Y
			page.CanvasSize = UDim2.new(0, 0, 0, 0)
			page.Visible = false
			page.ZIndex = 4
			page.Parent = contentArea
			themeMgr:Bind(page, { ScrollBarImageColor3 = "Accent" })

			local pagePad = Instance.new("UIPadding")
			pagePad.PaddingTop = UDim.new(0, 12)
			pagePad.PaddingBottom = UDim.new(0, 14)
			pagePad.PaddingLeft = UDim.new(0, 12)
			pagePad.PaddingRight = UDim.new(0, 14)
			pagePad.Parent = page

			local columnsWrap = Instance.new("Frame")
			columnsWrap.Size = UDim2.new(1, 0, 0, 0)
			columnsWrap.AutomaticSize = Enum.AutomaticSize.Y
			columnsWrap.BackgroundTransparency = 1
			columnsWrap.Parent = page

			local leftCol = Instance.new("Frame")
			leftCol.Name = "LeftColumn"
			leftCol.Position = UDim2.new(0, 0, 0, 0)
			leftCol.Size = UDim2.new(0.5, -5, 0, 0)
			leftCol.AutomaticSize = Enum.AutomaticSize.Y
			leftCol.BackgroundTransparency = 1
			leftCol.Parent = columnsWrap

			local leftLayout = Instance.new("UIListLayout")
			leftLayout.SortOrder = Enum.SortOrder.LayoutOrder
			leftLayout.Padding = UDim.new(0, 10)
			leftLayout.Parent = leftCol

			local rightCol = Instance.new("Frame")
			rightCol.Name = "RightColumn"
			rightCol.Position = UDim2.new(0.5, 5, 0, 0)
			rightCol.Size = UDim2.new(0.5, -5, 0, 0)
			rightCol.AutomaticSize = Enum.AutomaticSize.Y
			rightCol.BackgroundTransparency = 1
			rightCol.Parent = columnsWrap

			local rightLayout = Instance.new("UIListLayout")
			rightLayout.SortOrder = Enum.SortOrder.LayoutOrder
			rightLayout.Padding = UDim.new(0, 10)
			rightLayout.Parent = rightCol

			local tabObj = {
				Btn = tabBtn,
				Page = page,
				Sweep = sweep,
				Diamond = diamond,
				Label = tabLbl,
				Stroke = tabStroke,
				Active = false,
			}

			local function refreshTabVisual(hovering: boolean)
				local t = themeMgr.Current
				if tabObj.Active then
					Animator.Sweep(sweep, true)
					Animator.RotateDiamond(diamond, 135)
					tabLbl.TextColor3 = t.TextInverted
					diamond.BackgroundColor3 = t.TextInverted
					tabStroke.Color = t.Accent
				elseif hovering then
					Animator.Sweep(sweep, false)
					tabBtn.BackgroundColor3 = t.ElementHover
					Animator.RotateDiamond(diamond, 90)
					tabLbl.TextColor3 = t.Text
					diamond.BackgroundColor3 = t.Accent
					tabStroke.Color = t.BorderFocus
				else
					Animator.Sweep(sweep, false)
					tabBtn.BackgroundColor3 = t.Element
					Animator.RotateDiamond(diamond, 45)
					tabLbl.TextColor3 = t.TextMuted
					diamond.BackgroundColor3 = t.TextMuted
					tabStroke.Color = t.Border
				end
			end

			local function selectTab(silent: boolean?)
				if activeTab == tabObj then
					return
				end
				for _, other in ipairs(tabs) do
					other.Active = false
					other.Page.Visible = false
					other.Refresh(false)
				end
				tabObj.Active = true
				activeTab = tabObj
				refreshTabVisual(false)
				Animator.SlideTabIn(page)
				if not silent then
					soundMgr:Play("TabSwitch")
				end
			end

			tabObj.Refresh = refreshTabVisual
			tabObj.Select = selectTab

			janitor:AddConnection(tabBtn.MouseEnter:Connect(function()
				if not tabObj.Active then
					soundMgr:Play("ButtonHover", 1.1)
					refreshTabVisual(true)
				end
			end))

			janitor:AddConnection(tabBtn.MouseLeave:Connect(function()
				if not tabObj.Active then
					refreshTabVisual(false)
				end
			end))

			janitor:AddConnection(tabBtn.MouseButton1Click:Connect(function()
				selectTab(false)
			end))

			themeMgr:OnChanged(function()
				refreshTabVisual(false)
			end)

			table.insert(tabs, tabObj)
			if #tabs == 1 then
				selectTab(true)
			else
				refreshTabVisual(false)
			end

			local sectionCounter = 0
			local tabApi = {}

			function tabApi:AddSection(secOpts: string | { Title: string, Side: ("Left" | "Right")? })
				local scfg = if typeof(secOpts) == "string" then { Title = secOpts } else secOpts
				sectionCounter += 1
				local side = scfg.Side or (if sectionCounter % 2 == 1 then "Left" else "Right")
				local targetCol = if side == "Right" then rightCol else leftCol

				local section = Instance.new("Frame")
				section.Name = "Section_" .. (scfg.Title or "Section")
				section.Size = UDim2.new(1, 0, 0, 0)
				section.AutomaticSize = Enum.AutomaticSize.Y
				section.LayoutOrder = sectionCounter
				section.Parent = targetCol
				themeMgr:Bind(section, { BackgroundColor3 = "Surface" })

				local secStroke = Instance.new("UIStroke")
				secStroke.Thickness = 1
				secStroke.Parent = section
				themeMgr:Bind(secStroke, { Color = "Border" })

				local secHeader = Instance.new("Frame")
				secHeader.Size = UDim2.new(1, 0, 0, 26)
				secHeader.BorderSizePixel = 0
				secHeader.Parent = section
				themeMgr:Bind(secHeader, { BackgroundColor3 = "SurfaceAlt" })

				local secHeaderLine = Instance.new("Frame")
				secHeaderLine.AnchorPoint = Vector2.new(0, 1)
				secHeaderLine.Position = UDim2.new(0, 0, 1, 0)
				secHeaderLine.Size = UDim2.new(1, 0, 0, 1)
				secHeaderLine.BorderSizePixel = 0
				secHeaderLine.Parent = secHeader
				themeMgr:Bind(secHeaderLine, { BackgroundColor3 = "Border" })

				local secTitle = Instance.new("TextLabel")
				secTitle.Position = UDim2.new(0, 10, 0, 0)
				secTitle.Size = UDim2.new(1, -20, 1, 0)
				secTitle.BackgroundTransparency = 1
				secTitle.Text = "◆ " .. string.upper(scfg.Title or "SECTION")
				secTitle.TextSize = 11
				secTitle.TextXAlignment = Enum.TextXAlignment.Left
				secTitle.Parent = secHeader
				themeMgr:Bind(secTitle, { TextColor3 = "Accent", Font = "FontMono" })

				local secBody = Instance.new("Frame")
				secBody.Position = UDim2.new(0, 0, 0, 26)
				secBody.Size = UDim2.new(1, 0, 0, 0)
				secBody.AutomaticSize = Enum.AutomaticSize.Y
				secBody.BackgroundTransparency = 1
				secBody.Parent = section

				local bodyPad = Instance.new("UIPadding")
				bodyPad.PaddingTop = UDim.new(0, 8)
				bodyPad.PaddingBottom = UDim.new(0, 8)
				bodyPad.PaddingLeft = UDim.new(0, 8)
				bodyPad.PaddingRight = UDim.new(0, 8)
				bodyPad.Parent = secBody

				local bodyLayout = Instance.new("UIListLayout")
				bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
				bodyLayout.Padding = UDim.new(0, 6)
				bodyLayout.Parent = secBody

				return Elements.AttachSectionAPI(secBody, {
					Theme = themeMgr,
					Sound = soundMgr,
					Janitor = janitor,
					Flags = flags,
					FlagControls = flagControls,
					SearchEntries = searchEntries,
					SectionRoot = section,
				})
			end

			function tabApi:Select()
				selectTab(false)
			end

			return tabApi
		end

		function windowApi:Toggle()
			if isOpen then
				closeWindow(false)
			else
				openWindow()
			end
		end

		function windowApi:Open()
			if not isOpen then
				openWindow()
			end
		end

		function windowApi:Close()
			if isOpen then
				closeWindow(false)
			end
		end

		function windowApi:SetToggleKey(newKey: Enum.KeyCode)
			toggleKey = newKey
			sideHint.Text = string.format("[%s] TOGGLE UI", toggleKey.Name)
		end

		function windowApi:SetStatus(text: string)
			statusLbl.Text = "◆ STATUS: " .. string.upper(text)
		end

		function windowApi:SetWatermark(visible: boolean, text: string?)
			watermark.Visible = visible
			if text then
				customWmText = text
			end
		end

		--// KEY SYSTEM GATE (Optional)
		local ks = opts.KeySystem
		if ks and ks.Enabled then
			local keyFile = ks.FileName or "YoRHaUI/saved_key.txt"

			local function verifyKey(inputKey: string): boolean
				if ks.Validator then
					local ok, valid = pcall(ks.Validator, inputKey)
					return ok and valid == true
				end
				if ks.Keys then
					for _, k in ipairs(ks.Keys) do
						if k == inputKey then
							return true
						end
					end
				end
				return false
			end

			local alreadyValid = false
			if ks.SaveKey ~= false and Compatibility.FS.Exists(keyFile) then
				local saved = Compatibility.FS.Read(keyFile)
				if saved and verifyKey(saved) then
					alreadyValid = true
				end
			end

			if alreadyValid then
				openWindow(false)
			else
				-- Render YoRHa Authentication Modal
				local authFrame = Instance.new("Frame")
				authFrame.Name = "YoRHa_KeyAuth"
				authFrame.AnchorPoint = Vector2.new(0.5, 0.5)
				authFrame.Position = UDim2.fromScale(0.5, 0.5)
				authFrame.Size = UDim2.fromOffset(390, 210)
				authFrame.ZIndex = 90
				authFrame.Parent = screenGui
				themeMgr:Bind(authFrame, { BackgroundColor3 = "Background" })

				local authStroke = Instance.new("UIStroke")
				authStroke.Thickness = 1
				authStroke.Parent = authFrame
				themeMgr:Bind(authStroke, { Color = "Accent" })

				local authHeader = Instance.new("Frame")
				authHeader.Size = UDim2.new(1, 0, 0, 34)
				authHeader.BorderSizePixel = 0
				authHeader.ZIndex = 91
				authHeader.Parent = authFrame
				themeMgr:Bind(authHeader, { BackgroundColor3 = "Header" })

				local authTitle = Instance.new("TextLabel")
				authTitle.Position = UDim2.new(0, 12, 0, 0)
				authTitle.Size = UDim2.new(1, -24, 1, 0)
				authTitle.BackgroundTransparency = 1
				authTitle.Text = "◆ " .. (ks.Title or "YoRHa // ACCESS VERIFICATION")
				authTitle.TextSize = 12
				authTitle.TextXAlignment = Enum.TextXAlignment.Left
				authTitle.ZIndex = 92
				authTitle.Parent = authHeader
				themeMgr:Bind(authTitle, { TextColor3 = "Accent", Font = "FontPrimary" })

				local authNote = Instance.new("TextLabel")
				authNote.Position = UDim2.new(0, 16, 0, 46)
				authNote.Size = UDim2.new(1, -32, 0, 38)
				authNote.BackgroundTransparency = 1
				authNote.Text = ks.Note or "Enter authorization key to initialize POD-042 tactical hub."
				authNote.TextSize = 12
				authNote.TextWrapped = true
				authNote.TextXAlignment = Enum.TextXAlignment.Left
				authNote.ZIndex = 91
				authNote.Parent = authFrame
				themeMgr:Bind(authNote, { TextColor3 = "TextMuted", Font = "FontMono" })

				local keyInput = Instance.new("TextBox")
				keyInput.Position = UDim2.new(0, 16, 0, 96)
				keyInput.Size = UDim2.new(1, -32, 0, 32)
				keyInput.Text = ""
				keyInput.PlaceholderText = "ENTER AUTHORIZATION KEY..."
				keyInput.TextSize = 12
				keyInput.ClearTextOnFocus = false
				keyInput.ZIndex = 91
				keyInput.Parent = authFrame
				themeMgr:Bind(keyInput, {
					BackgroundColor3 = "Surface",
					TextColor3 = "Text",
					PlaceholderColor3 = "TextMuted",
					Font = "FontMono",
				})
				local kiStroke = Instance.new("UIStroke")
				kiStroke.Thickness = 1
				kiStroke.Parent = keyInput
				themeMgr:Bind(kiStroke, { Color = "Border" })

				local verifyBtn = Instance.new("TextButton")
				verifyBtn.Position = UDim2.new(0, 16, 0, 144)
				verifyBtn.Size = UDim2.new(if ks.KeyUrl then 0.5 else 1, if ks.KeyUrl then -20 else -32, 0, 34)
				verifyBtn.AutoButtonColor = false
				verifyBtn.Text = "[ AUTHENTICATE ]"
				verifyBtn.TextSize = 12
				verifyBtn.ZIndex = 91
				verifyBtn.Parent = authFrame
				themeMgr:Bind(verifyBtn, {
					BackgroundColor3 = "Accent",
					TextColor3 = "TextInverted",
					Font = "FontPrimary",
				})

				if ks.KeyUrl then
					local getKeyBtn = Instance.new("TextButton")
					getKeyBtn.Position = UDim2.new(0.5, 4, 0, 144)
					getKeyBtn.Size = UDim2.new(0.5, -20, 0, 34)
					getKeyBtn.AutoButtonColor = false
					getKeyBtn.Text = "[ COPY KEY LINK ]"
					getKeyBtn.TextSize = 12
					getKeyBtn.ZIndex = 91
					getKeyBtn.Parent = authFrame
					themeMgr:Bind(getKeyBtn, {
						BackgroundColor3 = "Element",
						TextColor3 = "Text",
						Font = "FontPrimary",
					})
					local gkStroke = Instance.new("UIStroke")
					gkStroke.Thickness = 1
					gkStroke.Parent = getKeyBtn
					themeMgr:Bind(gkStroke, { Color = "Border" })

					janitor:AddConnection(getKeyBtn.MouseButton1Click:Connect(function()
						soundMgr:Play("ButtonClick")
						Compatibility.SetClipboard(ks.KeyUrl :: string)
						notifyCtrl:Notify({
							Title = "Key Link Copied",
							Content = "Authorization URL copied to clipboard.",
							Type = "Info",
							Duration = 3,
						})
					end))
				end

				janitor:AddConnection(verifyBtn.MouseButton1Click:Connect(function()
					local entered = (string.gsub(keyInput.Text, "^%s*(.-)%s*$", "%1"))
					if verifyKey(entered) then
						soundMgr:Play("NotifySuccess")
						if ks.SaveKey ~= false then
							Compatibility.FS.EnsureFolder("YoRHaUI")
							Compatibility.FS.Write(keyFile, entered)
						end
						authFrame:Destroy()
						openWindow(false)
						notifyCtrl:Notify({
							Title = "Authentication Accepted",
							Content = "Welcome back, Operator.",
							Type = "Success",
							Duration = 3.5,
						})
					else
						soundMgr:Play("AlertVoice")
						notifyCtrl:Notify({
							Title = "Access Denied",
							Content = "Invalid authorization key.",
							Type = "Alert",
							Duration = 3.5,
						})
						Animator.PulseCorner(kiStroke, themeMgr.Current.Danger, themeMgr.Current.Border)
					end
				end))
			end
		else
			openWindow(false)
		end

		return windowApi
	end

	return Window
end

__modules["Managers/ConfigManager"] = function()
	--[[
		YoRHa UI Library :: Managers/ConfigManager
		Save/Load/Delete/AutoLoad JSON profiles across both Executors (writefile/readfile)
		and Roblox Studio (in-memory fallback), plus a built-in Settings tab builder.
	]]

	local Compatibility = __require("Core/Compatibility")
	local HttpService = Compatibility.Services.HttpService

	local ConfigManager = {}

	function ConfigManager.Create(library: any, folderName: string?)
		local rootFolder = folderName or "YoRHaUI"
		local configFolder = rootFolder .. "/configs"
		local autoLoadFile = rootFolder .. "/autoload.txt"

		Compatibility.FS.EnsureFolder(rootFolder)
		Compatibility.FS.EnsureFolder(configFolder)

		local mgr = {
			Folder = configFolder,
		}

		local function getPath(name: string): string
			local safe = string.gsub(name, "[^%w_%-]", "_")
			return configFolder .. "/" .. safe .. ".json"
		end

		function mgr:List(): { string }
			local files = Compatibility.FS.ListFiles(configFolder)
			local names: { string } = {}
			for _, fullPath in ipairs(files) do
				local base = string.match(fullPath, "([^/\\]+)%.json$")
				if base then
					table.insert(names, base)
				end
			end
			table.sort(names)
			return names
		end

		function mgr:Save(name: string): boolean
			if #name == 0 then
				return false
			end
			local payload = {}
			for flag, control in pairs(library.FlagControls) do
				if control and control.Get then
					local val = control:Get()
					if typeof(val) == "Color3" then
						payload[flag] = {
							__type = "Color3",
							r = math.round(val.R * 255),
							g = math.round(val.G * 255),
							b = math.round(val.B * 255),
						}
					else
						payload[flag] = val
					end
				end
			end

			local ok, encoded = pcall(function()
				return HttpService:JSONEncode(payload)
			end)
			if not ok then
				return false
			end

			Compatibility.FS.EnsureFolder(rootFolder)
			Compatibility.FS.EnsureFolder(configFolder)
			return Compatibility.FS.Write(getPath(name), encoded)
		end

		function mgr:Load(name: string): boolean
			local raw = Compatibility.FS.Read(getPath(name))
			if not raw then
				return false
			end

			local ok, decoded = pcall(function()
				return HttpService:JSONDecode(raw)
			end)
			if not ok or typeof(decoded) ~= "table" then
				return false
			end

			for flag, val in pairs(decoded) do
				local control = library.FlagControls[flag]
				if control and control.Set then
					if typeof(val) == "table" and val.__type == "Color3" then
						control:Set(Color3.fromRGB(val.r or 255, val.g or 255, val.b or 255))
					else
						control:Set(val)
					end
				end
			end
			return true
		end

		function mgr:Delete(name: string): boolean
			return Compatibility.FS.Delete(getPath(name))
		end

		function mgr:SetAutoLoad(name: string)
			Compatibility.FS.EnsureFolder(rootFolder)
			Compatibility.FS.Write(autoLoadFile, name)
		end

		function mgr:LoadAutoLoad(): string?
			local name = Compatibility.FS.Read(autoLoadFile)
			if name and #name > 0 then
				if self:Load(name) then
					return name
				end
			end
			return nil
		end

		function mgr:BuildSettingsTab(window: any, tabTitle: string?)
			local tab = window:AddTab({ Title = tabTitle or "Settings", Icon = "⚙" })

			-- Left: Interface & Theme
			local uiSec = tab:AddSection({ Title = "Interface & Theme", Side = "Left" })
			uiSec:AddDropdown({
				Title = "Theme Preset",
				Values = library.Theme:GetPresetNames(),
				Default = library.Theme.Current.Name,
				Flag = "_YoRHa_Theme",
				Callback = function(selected)
					library:SetTheme(selected)
				end,
			})

			uiSec:AddKeybind({
				Title = "Menu Toggle Key",
				Default = Enum.KeyCode.RightShift,
				Mode = "Toggle",
				Flag = "_YoRHa_ToggleKey",
				ChangedCallback = function(newKey)
					if typeof(newKey) == "EnumItem" and newKey.EnumType == Enum.KeyCode then
						window:SetToggleKey(newKey :: Enum.KeyCode)
					end
				end,
			})

			uiSec:AddToggle({
				Title = "HUD Watermark",
				Default = false,
				Flag = "_YoRHa_Watermark",
				Callback = function(v)
					window:SetWatermark(v)
				end,
			})

			uiSec:AddButton({
				Title = "Unload Interface",
				Description = "Cleanly disconnects all hooks & destroys UI",
				Style = "Danger",
				Confirm = true,
				Callback = function()
					library:Unload()
				end,
			})

			-- Left: Audio System
			local audioSec = tab:AddSection({ Title = "Pod Audio System", Side = "Left" })
			audioSec:AddToggle({
				Title = "UI Sound Effects",
				Default = true,
				Flag = "_YoRHa_SfxEnabled",
				Callback = function(v)
					library.Sound:SetEnabled(v)
				end,
			})
			audioSec:AddToggle({
				Title = "Female Voice Alerts",
				Default = true,
				Flag = "_YoRHa_VoiceEnabled",
				Callback = function(v)
					library.Sound:SetVoiceEnabled(v)
				end,
			})
			audioSec:AddSlider({
				Title = "Master Volume",
				Min = 0,
				Max = 100,
				Default = 80,
				Rounding = 0,
				Suffix = "%",
				Flag = "_YoRHa_Volume",
				Callback = function(v)
					library.Sound:SetMasterVolume(v / 100)
				end,
			})

			-- Right: Config Profiles
			local cfgSec = tab:AddSection({ Title = "Configuration Profiles", Side = "Right" })
			local cfgName = ""
			local selectedCfg: string? = nil

			cfgSec:AddInput({
				Title = "New Config Name",
				Placeholder = "e.g. default_legit",
				Callback = function(txt)
					cfgName = txt
				end,
			})

			local cfgDropdown = cfgSec:AddDropdown({
				Title = "Saved Profiles",
				Values = self:List(),
				Callback = function(val)
					selectedCfg = val
				end,
			})

			cfgSec:AddButton({
				Title = "Save Profile",
				Callback = function()
					local target = if #cfgName > 0 then cfgName else (selectedCfg or "")
					if #target == 0 then
						library:Notify({ Title = "Config Error", Content = "Enter a config name first.", Type = "Warning" })
						return
					end
					if self:Save(target) then
						cfgDropdown:Refresh(self:List(), true)
						library:Notify({ Title = "Config Saved", Content = "Saved profile: " .. target, Type = "Success" })
					end
				end,
			})

			cfgSec:AddButton({
				Title = "Load Selected",
				Callback = function()
					if not selectedCfg then
						return
					end
					if self:Load(selectedCfg) then
						library:Notify({ Title = "Config Loaded", Content = "Loaded profile: " .. selectedCfg, Type = "Info" })
					else
						library:Notify({ Title = "Load Failed", Content = "Profile not found.", Type = "Alert" })
					end
				end,
			})

			cfgSec:AddButton({
				Title = "Set Auto-Load",
				Callback = function()
					if not selectedCfg then
						return
					end
					self:SetAutoLoad(selectedCfg)
					library:Notify({ Title = "Auto-Load Set", Content = selectedCfg .. " will load on startup.", Type = "Info" })
				end,
			})

			cfgSec:AddButton({
				Title = "Delete Selected",
				Style = "Danger",
				Confirm = true,
				Callback = function()
					if not selectedCfg then
						return
					end
					self:Delete(selectedCfg)
					cfgDropdown:Refresh(self:List(), false)
					library:Notify({ Title = "Profile Deleted", Content = "Removed: " .. selectedCfg, Type = "Warning" })
				end,
			})

			return tab
		end

		return mgr
	end

	return ConfigManager
end

__modules["init"] = function()
	--[[
		YoRHa UI Library :: Entry Point
		NieR: Automata inspired Roblox UI Library for Script Hubs & Studios.
		Supports both Roblox Executors (loadstring / gethui / getcustomasset)
		and Roblox Studio (LocalScript / ModuleScript).
	]]

	local Compatibility = __require("Core/Compatibility")
	local Theme = __require("Core/Theme")
	local SoundManager = __require("Core/SoundManager")
	local Notifications = __require("Components/Notifications")
	local Window = __require("Components/Window")
	local ConfigManager = __require("Managers/ConfigManager")

	export type LibraryOptions = Window.WindowOptions & {
		GuiName: string?,
		Theme: (string | Theme.ThemePalette)?,
		Sounds: SoundManager.SoundMap?,
		ConfigFolder: string?,
		NotificationCorner: ("BottomRight" | "TopRight")?,
	}

	local YoRHaUI = {
		Version = "1.0.0",
		Flags = {} :: { [string]: any },
		FlagControls = {} :: { [string]: any },
	}

	local activeInstance: any = nil

	function YoRHaUI:CreateWindow(opts: LibraryOptions?)
		local cfg: LibraryOptions = opts or {}
		local guiName = cfg.GuiName or "YoRHa_ScriptHub_UI"

		-- Cleanup previous hub instance on re-execution
		if activeInstance and activeInstance.Unload then
			pcall(function()
				activeInstance:Unload()
			end)
		end
		local stale = Compatibility.FindExistingGui(guiName)
		if stale then
			pcall(function()
				stale:Destroy()
			end)
		end

		table.clear(self.Flags)
		table.clear(self.FlagControls)

		local janitor = Compatibility.CreateJanitor()

		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = guiName
		screenGui.ResetOnSpawn = false
		screenGui.IgnoreGuiInset = true
		screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		Compatibility.MountGui(screenGui)
		janitor:AddInstance(screenGui)

		local themeMgr = Theme.CreateManager(cfg.Theme or "YoRHaDark")
		local soundMgr = SoundManager.Create(screenGui, cfg.Sounds)
		local notifyCtrl = Notifications.Create(screenGui, themeMgr, soundMgr, janitor)
		if cfg.NotificationCorner then
			notifyCtrl:SetCorner(cfg.NotificationCorner)
		end

		self.Theme = themeMgr
		self.Sound = soundMgr
		self.Janitor = janitor
		self.ScreenGui = screenGui
		self.Notifications = notifyCtrl
		self.Compatibility = Compatibility

		local win = Window.Create(
			screenGui,
			themeMgr,
			soundMgr,
			notifyCtrl,
			janitor,
			self.Flags,
			self.FlagControls,
			cfg
		)

		self.Config = ConfigManager.Create(self, cfg.ConfigFolder)
		self.ActiveWindow = win
		activeInstance = self

		return win
	end

	function YoRHaUI:Notify(opts: Notifications.NotifyOptions)
		if self.Notifications then
			return self.Notifications:Notify(opts)
		end
		return nil
	end

	function YoRHaUI:SetTheme(themeNameOrTable: string | Theme.ThemePalette)
		if self.Theme then
			self.Theme:SetTheme(themeNameOrTable)
		end
	end

	function YoRHaUI:SetSounds(sounds: SoundManager.SoundMap)
		if self.Sound then
			self.Sound:Configure(sounds)
		end
	end

	function YoRHaUI:SetSound(key: string, idOrConfig: string | SoundManager.SoundEntry)
		if self.Sound then
			self.Sound:SetSound(key, idOrConfig)
		end
	end

	function YoRHaUI:PlaySound(key: string, pitchOverride: number?)
		if self.Sound then
			self.Sound:Play(key, pitchOverride)
		end
	end

	function YoRHaUI:BuildSettingsTab(window: any, tabTitle: string?)
		if self.Config then
			return self.Config:BuildSettingsTab(window or self.ActiveWindow, tabTitle)
		end
		return nil
	end

	function YoRHaUI:Unload()
		if self.Sound then
			self.Sound:Destroy()
		end
		if self.Theme then
			self.Theme:Destroy()
		end
		if self.Janitor then
			self.Janitor:Clean()
		end
		table.clear(self.Flags)
		table.clear(self.FlagControls)
		self.ActiveWindow = nil
		if activeInstance == self then
			activeInstance = nil
		end
	end

	return YoRHaUI
end

return __require("init")
