--[[
	VELLUM UI 1.0
	An automata-styled interface library for Roblox script hubs, written from scratch.

	local Vellum = loadstring(game:HttpGet("RAW_URL_TO_Vellum.lua"))()
	local Window = Vellum:Window({ Title = "My Hub" })
	local Main = Window:Tab("Main")
	Main:Toggle({ Name = "Example", Callback = function(on) print(on) end })

	Full API in README.md, every control in Example.lua.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local HttpService = game:GetService("HttpService")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local env = (type(getgenv) == "function" and getgenv()) or _G

-- Running the hub twice must not stack two copies.
if env.__VELLUM then
	pcall(function() env.__VELLUM:Destroy() end)
end

local Vellum = {
	Version = "1.0",
	Theme = "Parchment",
	Flags = {},
	Options = {},
	ConfigFolder = "Vellum/configs",
	_connections = {},
	_keybinds = {},
	_windows = {},
	_unload = {},
	_alive = true,
}
env.__VELLUM = Vellum

----------------------------------------------------------------------
-- Theme
----------------------------------------------------------------------
local rgb = Color3.fromRGB

Vellum.Themes = {
	Parchment = {
		Paper = rgb(209, 205, 183), Panel = rgb(187, 182, 158), Ink = rgb(70, 66, 56),
		Soft = rgb(99, 94, 79), Light = rgb(228, 224, 204), Accent = rgb(163, 72, 54), Shade = rgb(40, 37, 30),
	},
	Dusk = {
		Paper = rgb(43, 41, 35), Panel = rgb(66, 63, 53), Ink = rgb(209, 205, 183),
		Soft = rgb(166, 161, 140), Light = rgb(36, 34, 29), Accent = rgb(214, 116, 90), Shade = rgb(0, 0, 0),
	},
	Ash = {
		Paper = rgb(202, 202, 199), Panel = rgb(174, 174, 170), Ink = rgb(46, 46, 46),
		Soft = rgb(86, 86, 84), Light = rgb(234, 234, 231), Accent = rgb(146, 48, 48), Shade = rgb(20, 20, 20),
	},
}

local theme = Vellum.Themes.Parchment
local painted = {} -- [instance] = { property = themeKey }, so themes can swap live

----------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------
local function clamp(v, lo, hi)
	if v < lo then return lo end
	if v > hi then return hi end
	return v
end

local function indexOf(list, value)
	for i, item in ipairs(list) do
		if item == value then return i end
	end
	return nil
end

local function tween(inst, time, goal, style, direction)
	local t = TweenService:Create(inst, TweenInfo.new(time, style or Enum.EasingStyle.Quint,
		direction or Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

local function paint(inst, property, key, time)
	local record = painted[inst]
	if not record then
		record = {}
		painted[inst] = record
	end
	record[property] = key
	if time then
		tween(inst, time, { [property] = theme[key] })
	else
		inst[property] = theme[key]
	end
end

local function destroy(inst)
	if not inst then return end
	painted[inst] = nil
	for _, child in ipairs(inst:GetDescendants()) do
		painted[child] = nil
	end
	inst:Destroy()
end

local function connect(signal, fn)
	local connection = signal:Connect(fn)
	table.insert(Vellum._connections, connection)
	return connection
end

local function new(class, props)
	local inst = Instance.new(class)
	local parent
	if props then
		for key, value in pairs(props) do
			if key == "Parent" then
				parent = value
			else
				inst[key] = value
			end
		end
	end
	if parent then inst.Parent = parent end
	return inst
end

local function frame(parent, props)
	props = props or {}
	props.Parent = parent
	props.BorderSizePixel = 0
	if props.BackgroundTransparency == nil then props.BackgroundTransparency = 1 end
	return new("Frame", props)
end

local function box(parent, key, props)
	props = props or {}
	if props.BackgroundTransparency == nil then props.BackgroundTransparency = 0 end
	local f = frame(parent, props)
	paint(f, "BackgroundColor3", key)
	return f
end

local function outline(parent, key, transparency, thickness)
	local stroke = new("UIStroke", {
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent,
	})
	paint(stroke, "Color", key)
	return stroke
end

local faces = {}
local function setFont(inst, weight)
	weight = weight or "Medium"
	local face = faces[weight]
	if face == nil then
		local ok, result = pcall(function()
			return Font.new("rbxasset://fonts/families/Jura.json", Enum.FontWeight[weight])
		end)
		face = ok and result or false
		faces[weight] = face
	end
	if face then
		inst.FontFace = face
	else
		inst.Font = Enum.Font.Jura
	end
end

local function label(parent, text, size, key, props, weight)
	props = props or {}
	props.Parent = parent
	props.Text = text
	props.TextSize = size
	props.BackgroundTransparency = 1
	props.BorderSizePixel = 0
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	props.Size = props.Size or UDim2.new(1, 0, 1, 0)
	local l = new("TextLabel", props)
	setFont(l, weight)
	paint(l, "TextColor3", key)
	return l
end

local function hitbox(parent, props)
	props = props or {}
	props.Parent = parent
	props.Text = ""
	props.AutoButtonColor = false
	props.BackgroundTransparency = 1
	props.BorderSizePixel = 0
	props.Size = props.Size or UDim2.new(1, 0, 1, 0)
	return new("TextButton", props)
end

local function measure(text, size, width)
	local ok, result = pcall(function()
		return TextService:GetTextSize(text, size, Enum.Font.Jura, Vector2.new(width or 10000, 10000))
	end)
	if ok and result then
		return result.X, result.Y
	end
	local w = #text * size * 0.55
	local lines = width and math.max(1, math.ceil(w / width)) or 1
	return math.min(w, width or w), lines * (size + 2)
end

local function spaced(text)
	local out = {}
	for _, code in utf8.codes(string.upper(text)) do
		out[#out + 1] = utf8.char(code)
	end
	return table.concat(out, " ")
end

-- Pixel triangle made of bars. Unlike rotated frames it clips inside scroll areas.
local function triangle(parent, key, position, size, pointing)
	local long = size * 2 - 1
	local holder = frame(parent, {
		Position = position,
		Size = pointing == "right" and UDim2.fromOffset(size, long) or UDim2.fromOffset(long, size),
	})
	local bars = {}
	for i = 0, size - 1 do
		local length = (size - i) * 2 - 1
		local props
		if pointing == "right" then
			props = { Position = UDim2.fromOffset(i, i), Size = UDim2.fromOffset(1, length) }
		else
			props = { Position = UDim2.fromOffset(i, i), Size = UDim2.fromOffset(length, 1) }
		end
		bars[#bars + 1] = box(holder, key, props)
	end
	return holder, bars
end

----------------------------------------------------------------------
-- Audio: effects are synthesised here, so there is nothing to upload
----------------------------------------------------------------------
local Audio = {
	Enabled = true,
	Volume = 0.5,
	VoiceEnabled = true,
	VoiceId = "4",
	Custom = {},
	_sounds = {},
	_voices = {},
	_last = {},
}

-- Roblox text-to-speech voice ids
Vellum.Voices = {
	["US female"] = "4",
	["US female 2"] = "6",
	["British female"] = "2",
	["Australian female"] = "8",
}

local RATE = 22050
local SFX_TAG = "v1" -- change this if you edit SOUNDS, so cached files are rebuilt
-- note = { start, length, fromHz, toHz, volume, wave, decay }
local SOUNDS = {
	hover = { { 0, 0.035, 2100, 2100, 0.16, "sine", 5 } },
	click = { { 0, 0.012, 0, 0, 0.22, "noise", 6 }, { 0, 0.035, 880, 880, 0.45, "tri" }, { 0.03, 0.09, 1320, 1320, 0.4, "sine" } },
	tab = { { 0, 0.018, 0, 0, 0.28, "noise", 6 }, { 0.006, 0.08, 1480, 1240, 0.34, "sine" } },
	toggleon = { { 0, 0.05, 740, 740, 0.42, "tri" }, { 0.055, 0.11, 1110, 1110, 0.42, "sine" } },
	toggleoff = { { 0, 0.05, 1110, 1110, 0.36, "tri" }, { 0.055, 0.11, 740, 740, 0.4, "sine" } },
	slider = { { 0, 0.02, 2600, 2300, 0.24, "sine", 4 } },
	open = { { 0, 0.2, 260, 1040, 0.22, "tri", 1.2 }, { 0.14, 0.22, 988, 988, 0.28, "sine" }, { 0.2, 0.28, 1480, 1480, 0.22, "sine" } },
	close = { { 0, 0.2, 1040, 240, 0.26, "tri", 1.5 }, { 0.12, 0.18, 494, 494, 0.24, "sine" } },
	notify = { { 0, 0.3, 1047, 1047, 0.3, "sine", 4 }, { 0.09, 0.36, 1568, 1568, 0.24, "sine", 4 } },
	success = { { 0, 0.16, 784, 784, 0.28, "sine" }, { 0.09, 0.16, 988, 988, 0.28, "sine" }, { 0.18, 0.34, 1175, 1175, 0.3, "sine" } },
	error = { { 0, 0.14, 196, 180, 0.4, "reed", 1 }, { 0.17, 0.2, 165, 150, 0.4, "reed", 1.5 } },
	alert = { { 0, 0.16, 932, 932, 0.34, "reed", 0.8 }, { 0.18, 0.16, 698, 698, 0.34, "reed", 0.8 },
		{ 0.36, 0.16, 932, 932, 0.34, "reed", 0.8 }, { 0.54, 0.22, 698, 698, 0.34, "reed", 1.4 } },
}

local function littleEndian(value, bytes)
	local out = {}
	for i = 1, bytes do
		out[i] = string.char(value % 256)
		value = math.floor(value / 256)
	end
	return table.concat(out)
end

local function synth(notes)
	local total = 0
	for _, n in ipairs(notes) do
		total = math.max(total, n[1] + n[2])
	end
	local count = math.floor(total * RATE)
	local mix = {}
	for i = 1, count do mix[i] = 0 end

	for _, n in ipairs(notes) do
		local start, length = math.floor(n[1] * RATE), math.floor(n[2] * RATE)
		local from, to, volume, wave, decay = n[3], n[4], n[5], n[6], n[7] or 3
		local phase = 0
		for i = 0, length - 1 do
			local at = start + i + 1
			if at > count then break end
			local p = i / length
			phase = (phase + (from + (to - from) * p) / RATE) % 1
			local angle = phase * math.pi * 2
			local s
			if wave == "sine" then
				s = math.sin(angle)
			elseif wave == "tri" then
				s = 1 - 4 * math.abs(phase - 0.5)
			elseif wave == "reed" then
				s = (math.sin(angle) + math.sin(angle * 3) / 3 + math.sin(angle * 5) / 5) * 0.8
			else
				s = math.random() * 2 - 1
			end
			local envelope = math.min(1, i / 90, (length - i) / 180) * math.exp(-decay * p)
			mix[at] = mix[at] + s * volume * envelope
		end
	end

	local data = {}
	for i = 1, count do
		local v = math.floor(clamp(mix[i], -1, 1) * 32767) % 65536
		data[i] = string.char(v % 256, math.floor(v / 256))
	end
	local pcm = table.concat(data)
	return "RIFF" .. littleEndian(36 + #pcm, 4) .. "WAVEfmt " .. littleEndian(16, 4)
		.. littleEndian(1, 2) .. littleEndian(1, 2) .. littleEndian(RATE, 4) .. littleEndian(RATE * 2, 4)
		.. littleEndian(2, 2) .. littleEndian(16, 2) .. "data" .. littleEndian(#pcm, 4) .. pcm
end

local getAsset = getcustomasset or getsynasset

local function canWrite()
	return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end

local function ensureFolder(path)
	if type(makefolder) ~= "function" or type(isfolder) ~= "function" then return end
	local built = ""
	for part in string.gmatch(path, "[^/]+") do
		built = built == "" and part or (built .. "/" .. part)
		if not isfolder(built) then makefolder(built) end
	end
end

-- Accepts an asset id, an rbxasset string, or a direct https link to mp3 / ogg / wav.
local function resolveAsset(source)
	if type(source) == "number" then return "rbxassetid://" .. source end
	if type(source) ~= "string" then return nil end
	if string.sub(source, 1, 4) ~= "http" then return source end
	if not (canWrite() and getAsset) then return nil end
	local name = string.gsub(source, "[^%w]", "")
	name = string.sub(name, -48)
	local lower = string.lower(source)
	local extension = string.match(lower, "%.(ogg)") or string.match(lower, "%.(wav)") or "mp3"
	local path = "Vellum/custom/" .. name .. "." .. extension
	if not isfile(path) then
		ensureFolder("Vellum/custom")
		writefile(path, game:HttpGet(source))
	end
	return getAsset(path)
end

function Audio.folder()
	if not Audio._folder or not Audio._folder.Parent then
		Audio._folder = new("Folder", { Name = "VellumAudio", Parent = SoundService })
	end
	return Audio._folder
end

function Audio.load(name)
	local cached = Audio._sounds[name]
	if cached ~= nil then return cached end
	Audio._sounds[name] = false -- stops two loads racing while a download yields
	local ok, result = pcall(function()
		local id
		if Audio.Custom[name] then
			id = resolveAsset(Audio.Custom[name])
		elseif SOUNDS[name] and canWrite() and getAsset then
			local path = "Vellum/sfx/" .. SFX_TAG .. "_" .. name .. ".wav"
			if not isfile(path) then
				ensureFolder("Vellum/sfx")
				writefile(path, synth(SOUNDS[name]))
			end
			id = getAsset(path)
		end
		if not id then return false end
		return new("Sound", { Name = name, SoundId = id, Parent = Audio.folder() })
	end)
	Audio._sounds[name] = ok and result or false
	return Audio._sounds[name]
end

function Audio.play(name, gap, force)
	if not Vellum._alive then return end
	if not force and (not Audio.Enabled or Audio.Volume <= 0) then return end
	local now = os.clock()
	if gap and Audio._last[name] and now - Audio._last[name] < gap then return end
	Audio._last[name] = now
	local sound = Audio.load(name)
	if sound then
		sound.Volume = Audio.Volume
		sound:Play()
	end
end

-- Speaks a line with Roblox text-to-speech. A link or asset id plays your own recording.
function Audio.speak(line)
	if not (Vellum._alive and Audio.VoiceEnabled and type(line) == "string" and line ~= "") then return end
	task.spawn(function()
		pcall(function()
			if string.match(line, "^rbxasset") or string.match(line, "^http") then
				Audio.Custom["voice:" .. line] = line
				Audio.play("voice:" .. line, nil, true)
				return
			end
			local key = Audio.VoiceId .. "|" .. line
			local speech = Audio._voices[key]
			if not speech then
				local folder = Audio.folder()
				if not Audio._output or not Audio._output.Parent then
					Audio._output = new("AudioDeviceOutput", { Parent = folder })
				end
				local cut = utf8.offset(line, 301) -- Roblox accepts at most 300 characters
				local text = cut and string.sub(line, 1, cut - 1) or line
				speech = new("AudioTextToSpeech", { Text = text, VoiceId = Audio.VoiceId, Parent = folder })
				pcall(function() speech.AutoLocalize = false end) -- keep the chosen voice and wording
				new("Wire", { SourceInstance = speech, TargetInstance = Audio._output, Parent = speech })
				Audio._voices[key] = speech -- reused, so repeats do not use up the speech quota
				local ok, status = pcall(function() return speech:LoadAsync() end) -- yields
				if ok and status == Enum.AssetFetchStatus.Failure then
					Audio._voices[key] = nil -- try again next time
					speech:Destroy()
					return
				end
			end
			speech.Volume = clamp(Audio.Volume * 2, 0, 3)
			speech.TimePosition = 0
			speech:Play()
		end)
	end)
end

function Vellum:PlaySound(name) Audio.play(name) end
function Vellum:Speak(line) Audio.speak(line) end
function Vellum:SetSounds(on) Audio.Enabled = on == true end
function Vellum:SetVolume(v) Audio.Volume = clamp(v, 0, 1) end

function Vellum:SetSound(name, source)
	Audio.Custom[name] = source
	if Audio._sounds[name] then Audio._sounds[name]:Destroy() end
	Audio._sounds[name] = nil
end

function Vellum:SetVoice(on, voice)
	Audio.VoiceEnabled = on == true
	if voice then Audio.VoiceId = self.Voices[voice] or tostring(voice) end
end

----------------------------------------------------------------------
-- Screen, input and callbacks
----------------------------------------------------------------------
local function guiParent()
	if type(gethui) == "function" then
		local ok, container = pcall(gethui)
		if ok and container then return container end
	end
	local ok, core = pcall(function()
		local coreGui = game:GetService("CoreGui")
		local probe = Instance.new("ScreenGui")
		probe.Parent = coreGui
		probe:Destroy()
		return coreGui
	end)
	if ok and core then return core end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local function screen()
	if not Vellum._gui then
		local gui = new("ScreenGui", {
			Name = "VellumUI",
			ResetOnSpawn = false,
			DisplayOrder = 999,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		})
		gui.Parent = guiParent()
		Vellum._gui = gui
	end
	return Vellum._gui
end

local function viewport()
	local camera = workspace.CurrentCamera
	return camera and camera.ViewportSize or Vector2.new(1280, 720)
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function typing()
	local ok, focused = pcall(function() return UserInputService:GetFocusedTextBox() end)
	return ok and focused ~= nil
end

-- Follows a press until it is released. move(position) runs for every step.
local function scrub(handle, move, began, ended)
	local active
	handle.InputBegan:Connect(function(input)
		if isPress(input) then
			active = input
			if began then began() end
			move(input.Position)
		end
	end)
	connect(UserInputService.InputChanged, function(input)
		if active and (input == active or (active.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseMovement)) then
			move(input.Position)
		end
	end)
	connect(UserInputService.InputEnded, function(input)
		if active and (input == active or (active.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseButton1)) then
			active = nil
			if ended then ended() end
		end
	end)
end

local function fire(callback, ...)
	if not callback then return end
	local args = table.pack(...)
	task.spawn(function()
		local ok, problem = pcall(callback, table.unpack(args, 1, args.n))
		if not ok then
			warn("[Vellum] callback error: " .. tostring(problem))
		end
	end)
end

----------------------------------------------------------------------
-- Notifications
----------------------------------------------------------------------
local toastOrder = 0

local function toastHolder()
	if not Vellum._toasts then
		local holder = frame(screen(), {
			Name = "Notifications",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -16, 1, -16),
			Size = UDim2.new(0, 290, 1, -32),
			ZIndex = 100,
		})
		new("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			Padding = UDim.new(0, 10),
			Parent = holder,
		})
		new("UIScale", { Scale = clamp(viewport().X / 900, 0.7, 1), Parent = holder })
		Vellum._toasts = holder
	end
	return Vellum._toasts
end

local KINDS = {
	info = { sound = "notify", strip = "Ink", title = "Notice" },
	success = { sound = "success", strip = "Ink", title = "Complete" },
	warning = { sound = "notify", strip = "Soft", title = "Caution" },
	error = { sound = "error", strip = "Accent", title = "Error" },
	alert = { sound = "alert", strip = "Accent", title = "Warning" },
}

-- options = { Title, Content, Type, Duration, Voice, Silent }
function Vellum:Notify(options)
	if not self._alive then return end
	options = options or {}
	local kindName = KINDS[options.Type] and options.Type or "info"
	local kind = KINDS[kindName]
	local isAlert = kindName == "alert"
	local content = tostring(options.Content or "")
	local duration = options.Duration or 4
	local _, textHeight = measure(content, 14, 262)
	textHeight = math.max(16, textHeight)

	toastOrder = toastOrder + 1
	local slotFrame = frame(toastHolder(), { Size = UDim2.new(1, 0, 0, textHeight + 52), LayoutOrder = toastOrder })
	local card = box(slotFrame, "Paper", { Size = UDim2.new(1, 0, 1, 0), Position = UDim2.fromOffset(340, 0) })
	outline(card, "Ink", 0.25)
	local strip = box(card, kind.strip, { Size = UDim2.new(1, 0, 0, 26) })
	local mark = box(strip, "Light", { Position = UDim2.fromOffset(9, 9), Size = UDim2.fromOffset(8, 8) })
	label(strip, tostring(options.Title or kind.title), 15, "Light", {
		Position = UDim2.fromOffset(26, 0), Size = UDim2.new(1, -34, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, "Bold")
	label(card, content, 14, "Ink", {
		Position = UDim2.fromOffset(12, 33), Size = UDim2.new(1, -24, 0, textHeight),
		TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
	})
	local timer = box(card, kind.strip, { Position = UDim2.new(0, 8, 1, -9), Size = UDim2.new(1, -16, 0, 3) })

	local closed = false
	local function close()
		if closed or not self._alive then return end
		closed = true
		tween(card, 0.25, { Position = UDim2.fromOffset(340, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		task.delay(0.26, function()
			tween(slotFrame, 0.2, { Size = UDim2.new(1, 0, 0, 0) })
			task.delay(0.22, function() destroy(slotFrame) end)
		end)
	end
	hitbox(card, { ZIndex = 10 }).Activated:Connect(close)

	tween(card, 0.4, { Position = UDim2.fromOffset(0, 0) })
	tween(timer, duration, { Size = UDim2.new(0, 0, 0, 3) }, Enum.EasingStyle.Linear)
	task.spawn(function()
		for _ = 1, isAlert and 10 or 3 do
			mark.Visible = not mark.Visible
			task.wait(isAlert and 0.2 or 0.09)
		end
		mark.Visible = true
	end)

	if not options.Silent then Audio.play(kind.sound) end
	-- Alerts speak by default; other kinds speak only when asked to.
	if options.Voice ~= false and (isAlert or options.Voice) then
		task.delay(isAlert and 0.8 or 0.35, function()
			Audio.speak(type(options.Voice) == "string" and options.Voice or "Warning.")
		end)
	end
	task.delay(duration, close)
	return { Close = close }
end

function Vellum:Alert(content, voice)
	return self:Notify({ Type = "alert", Content = content, Duration = 6, Voice = voice })
end

----------------------------------------------------------------------
-- Rows: every control sits on one, and they share the ink-sweep hover
----------------------------------------------------------------------
local function slot(tab, height)
	tab._order = tab._order + 1
	local holder = frame(tab.Page, { Size = UDim2.new(1, 0, 0, height + 6), LayoutOrder = tab._order })
	local body = frame(holder, { Position = UDim2.fromOffset(0, 3), Size = UDim2.new(1, 0, 0, height) })
	local row = { Holder = holder, Body = body }
	tab._rows[#tab._rows + 1] = row
	return row
end

local function echo(body)
	local ring = frame(body, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 1, 0), ZIndex = 8 })
	local stroke = outline(ring, "Ink", 0.1)
	tween(ring, 0.4, { Size = UDim2.new(1, 14, 1, 10) })
	tween(stroke, 0.4, { Transparency = 1 })
	task.delay(0.42, function() destroy(ring) end)
end

local function makeRow(tab, options, reserve)
	local row = slot(tab, 32)
	local body = row.Body
	box(body, "Panel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 0.5, ZIndex = 1 })
	local fill = box(body, "Ink", { Size = UDim2.new(0, 0, 1, 0), ZIndex = 2 })
	local top = box(body, "Ink", { Position = UDim2.fromOffset(0, -3), Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 1 })
	local bottom = box(body, "Ink", { Position = UDim2.new(0, 0, 1, 2), Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 1 })
	local cursor = triangle(body, "Ink", UDim2.new(0, -16, 0.5, -5), 6, "right")
	cursor.Visible = false
	local bullet = box(body, "Ink", { Position = UDim2.new(0, 11, 0.5, -3), Size = UDim2.fromOffset(7, 7), ZIndex = 3 })
	local content = frame(body, { Size = UDim2.new(1, 0, 1, 0), ZIndex = 3 })
	local title = label(content, tostring(options.Name or ""), 15, "Ink", {
		Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -(28 + reserve), 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	row.Content, row.Title, row.Bullet = content, title, bullet
	row.Painters, row.Hovered = {}, false

	function row:Repaint(time)
		local fg = self.Hovered and "Light" or "Ink"
		local bg = self.Hovered and "Ink" or "Paper"
		paint(title, "TextColor3", fg, time)
		paint(bullet, "BackgroundColor3", fg, time)
		for _, painter in ipairs(self.Painters) do painter(fg, bg, time) end
	end

	local bob
	function row:Hover(on)
		if self.Hovered == on then return end
		local window = tab.Window
		if on then
			if window._hot and window._hot ~= self then window._hot:Hover(false) end
			window._hot = self
		end
		self.Hovered = on
		tween(fill, on and 0.22 or 0.16, { Size = UDim2.new(on and 1 or 0, 0, 1, 0) })
		tween(top, 0.2, { BackgroundTransparency = on and 0.35 or 1 })
		tween(bottom, 0.2, { BackgroundTransparency = on and 0.35 or 1 })
		if bob then bob:Cancel() bob = nil end
		cursor.Visible = on
		if on then
			cursor.Position = UDim2.new(0, -16, 0.5, -5)
			bob = TweenService:Create(cursor,
				TweenInfo.new(0.42, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{ Position = UDim2.new(0, -10, 0.5, -5) })
			bob:Play()
			Audio.play("hover", 0.06)
			window:_describe(options.Description or options.Name)
		end
		self:Repaint(0.16)
	end

	function row:Flash()
		paint(fill, "BackgroundColor3", "Accent")
		paint(fill, "BackgroundColor3", "Ink", 0.35)
	end

	-- A transparent button over part of the row; touch also highlights the row.
	function row:Hit(props)
		props = props or {}
		props.ZIndex = 6
		local button = hitbox(body, props)
		button.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch then self:Hover(true) end
		end)
		return button
	end

	body.MouseEnter:Connect(function() row:Hover(true) end)
	body.MouseLeave:Connect(function() row:Hover(false) end)
	return row
end

local function register(element, row, options)
	element.Row = row
	function element:Get() return self.Value end
	function element:SetName(name) row.Title.Text = tostring(name) end
	function element:SetVisible(on) row.Holder.Visible = on == true end
	if options.Flag then
		element.Flag = options.Flag
		Vellum.Options[options.Flag] = element
		Vellum.Flags[options.Flag] = element.Value
	end
	return element
end

local function commit(element, value, silent, callback)
	element.Value = value
	if element.Flag then Vellum.Flags[element.Flag] = value end
	if not silent then fire(callback, value) end
end

----------------------------------------------------------------------
-- Controls
----------------------------------------------------------------------
local Tab = {}
Tab.__index = Tab

function Tab:Section(title)
	local row = slot(self, 24)
	local text = spaced(tostring(title))
	local width = math.floor(measure(text, 15) * 1.15) + 8
	label(row.Body, text, 15, "Ink", { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(0, width, 1, 0) }, "Bold")
	box(row.Body, "Ink", { Position = UDim2.new(0, width + 8, 0.5, 0), Size = UDim2.new(1, -(width + 40), 0, 1), BackgroundTransparency = 0.45 })
	for i = 0, 2 do
		box(row.Body, "Ink", { Position = UDim2.new(1, -26 + i * 9, 0.5, -2), Size = UDim2.fromOffset(5, 5), BackgroundTransparency = i * 0.25 })
	end
	return { SetVisible = function(_, on) row.Holder.Visible = on end }
end

function Tab:Label(text)
	local row = slot(self, 20)
	local line = label(row.Body, tostring(text), 14, "Soft", {
		Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	return {
		Set = function(_, value) line.Text = tostring(value) end,
		SetVisible = function(_, on) row.Holder.Visible = on end,
	}
end

function Tab:Paragraph(title, content)
	if type(title) == "table" then title, content = title.Title, title.Content end
	title, content = tostring(title or ""), tostring(content or "")
	local width = self.Window._rowWidth - 28
	local _, textHeight = measure(content, 14, width)
	local row = slot(self, textHeight + 34)
	box(row.Body, "Panel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 0.55 })
	box(row.Body, "Ink", { Size = UDim2.new(0, 3, 1, 0), ZIndex = 2 })
	local head = label(row.Body, title, 15, "Ink", { Position = UDim2.fromOffset(14, 6), Size = UDim2.new(1, -24, 0, 18), ZIndex = 2 }, "Bold")
	local text = label(row.Body, content, 14, "Soft", {
		Position = UDim2.fromOffset(14, 26), Size = UDim2.new(1, -24, 0, textHeight + 2),
		TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 2,
	})
	return {
		Set = function(_, newTitle, newContent)
			local _, height = measure(tostring(newContent), 14, width)
			head.Text, text.Text = tostring(newTitle), tostring(newContent)
			text.Size = UDim2.new(1, -24, 0, height + 2)
			row.Body.Size = UDim2.new(1, 0, 0, height + 34)
			row.Holder.Size = UDim2.new(1, 0, 0, height + 40)
		end,
		SetVisible = function(_, on) row.Holder.Visible = on end,
	}
end

function Tab:Divider()
	local row = slot(self, 8)
	box(row.Body, "Ink", { Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 0.55 })
	box(row.Body, "Ink", { Position = UDim2.new(0.5, -3, 0.5, -3), Size = UDim2.fromOffset(7, 7) })
end

-- { Name, Description, Callback }
function Tab:Button(options)
	local row = makeRow(self, options, 44)
	local arrow, bars = triangle(row.Content, "Ink", UDim2.new(1, -22, 0.5, -4), 5, "right")
	table.insert(row.Painters, function(fg, _, time)
		for _, bar in ipairs(bars) do paint(bar, "BackgroundColor3", fg, time) end
	end)
	row:Hit().Activated:Connect(function()
		Audio.play("click")
		echo(row.Body)
		row:Flash()
		arrow.Position = UDim2.new(1, -32, 0.5, -4)
		tween(arrow, 0.3, { Position = UDim2.new(1, -22, 0.5, -4) })
		fire(options.Callback)
	end)
	return register({}, row, options)
end

-- { Name, Flag, Default, Description, Callback(boolean) }
function Tab:Toggle(options)
	local row = makeRow(self, options, 106)
	local switch = frame(row.Content, { Position = UDim2.new(1, -94, 0.5, -10), Size = UDim2.fromOffset(84, 20) })
	local edge = outline(switch, "Ink", 0.2)
	local knob = box(switch, "Ink", { Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(40, 16) })
	local off = label(switch, "OFF", 12, "Light", { Size = UDim2.new(0.5, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 2 }, "Bold")
	local on = label(switch, "ON", 12, "Ink", { Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.new(0.5, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 2 }, "Bold")
	local ring = outline(row.Bullet, "Ink")
	local element = { Value = options.Default == true }

	local function render(fg, bg, time)
		fg = fg or (row.Hovered and "Light" or "Ink")
		bg = bg or (row.Hovered and "Ink" or "Paper")
		paint(edge, "Color", fg, time)
		paint(ring, "Color", fg, time)
		paint(knob, "BackgroundColor3", fg, time)
		paint(off, "TextColor3", element.Value and fg or bg, time)
		paint(on, "TextColor3", element.Value and bg or fg, time)
		row.Bullet.BackgroundTransparency = element.Value and 0 or 1
		local goal = UDim2.fromOffset(element.Value and 42 or 2, 2)
		if time then
			tween(knob, time, { Position = goal }, Enum.EasingStyle.Back)
		else
			knob.Position = goal
		end
	end
	table.insert(row.Painters, render)

	function element:Set(value, silent)
		commit(self, value == true, silent, options.Callback)
		render(nil, nil, 0.22)
	end
	row:Hit().Activated:Connect(function()
		element:Set(not element.Value)
		Audio.play(element.Value and "toggleon" or "toggleoff")
		echo(row.Body)
	end)
	render()
	return register(element, row, options)
end

local function decimalsOf(step)
	for d = 0, 4 do
		local scaled = step * 10 ^ d
		if math.abs(scaled - math.floor(scaled + 0.5)) < 1e-6 then return d end
	end
	return 4
end

-- { Name, Flag, Min, Max, Increment, Default, Suffix, Description, Callback(number) }
function Tab:Slider(options)
	local min, max = options.Min or 0, options.Max or 100
	local step = options.Increment or 1
	local suffix = options.Suffix or ""
	local format = "%." .. math.max(decimalsOf(step), decimalsOf(min)) .. "f"
	local row = makeRow(self, options, 262)
	local track = frame(row.Content, { Position = UDim2.new(1, -252, 0.5, -8), Size = UDim2.fromOffset(174, 16) })
	local segments = {}
	for i = 1, 22 do
		segments[i] = box(track, "Ink", { Position = UDim2.fromOffset((i - 1) * 8, 3), Size = UDim2.fromOffset(6, 10) })
	end
	local marker = box(track, "Ink", { Position = UDim2.fromOffset(0, -1), Size = UDim2.fromOffset(2, 18), ZIndex = 2 })
	local input = new("TextBox", { BorderSizePixel = 0,
		Parent = row.Content, Position = UDim2.new(1, -68, 0, 0), Size = UDim2.new(0, 58, 1, 0),
		BackgroundTransparency = 1, TextSize = 15, ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 8,
	})
	setFont(input, "Bold")
	paint(input, "TextColor3", "Ink")

	local function snap(v)
		v = clamp(v, min, max)
		v = min + math.floor((v - min) / step + 0.5) * step
		return tonumber(string.format(format, clamp(v, min, max)))
	end
	local element = { Value = snap(options.Default or min) }

	local function render(time)
		local fraction = max > min and (element.Value - min) / (max - min) or 0
		for i, segment in ipairs(segments) do
			local goal = fraction > (i - 0.5) / #segments and 0 or 0.78
			if time then
				tween(segment, time, { BackgroundTransparency = goal })
			else
				segment.BackgroundTransparency = goal
			end
		end
		local position = UDim2.fromOffset(math.floor(fraction * 172 + 0.5), -1)
		if time then tween(marker, time, { Position = position }) else marker.Position = position end
		input.Text = string.format(format, element.Value) .. suffix
	end
	table.insert(row.Painters, function(fg, _, time)
		for _, segment in ipairs(segments) do paint(segment, "BackgroundColor3", fg, time) end
		paint(marker, "BackgroundColor3", fg, time)
		paint(input, "TextColor3", fg, time)
	end)

	function element:Set(value, silent)
		value = tonumber(value)
		if value then commit(self, snap(value), silent, options.Callback) end
		render(0.1)
	end

	local function follow(position)
		local fraction = clamp((position.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
		local value = snap(min + (max - min) * fraction)
		if value ~= element.Value then
			element:Set(value)
			Audio.play("slider", 0.045)
		end
	end
	local grip = row:Hit({ Position = UDim2.new(1, -260, 0, 0), Size = UDim2.new(0, 190, 1, 0) })
	scrub(grip, follow,
		function() self.Page.ScrollingEnabled = false end,
		function() self.Page.ScrollingEnabled = true end)

	input.FocusLost:Connect(function()
		local typed = tonumber(string.match(input.Text, "-?%d*%.?%d+"))
		if typed and snap(typed) ~= element.Value then
			element:Set(typed)
			Audio.play("click")
		else
			render()
		end
	end)
	render()
	return register(element, row, options)
end

-- { Name, Flag, Options, Default, Multi, Description, Callback(value or array) }
function Tab:Dropdown(options)
	local multi = options.Multi == true
	local items = options.Options or {}
	local row = makeRow(self, options, 252)
	local readout = label(row.Content, "", 14, "Ink", {
		Position = UDim2.new(1, -244, 0, 0), Size = UDim2.new(0, 214, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd,
	}, "Bold")
	local _, bars = triangle(row.Content, "Ink", UDim2.new(1, -20, 0.5, -2), 5, "down")

	local drawer = frame(row.Holder, { Position = UDim2.fromOffset(0, 37), Size = UDim2.new(1, 0, 0, 0), ClipsDescendants = true })
	box(drawer, "Panel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 0.35 })
	local search = new("TextBox", { BorderSizePixel = 0,
		Parent = drawer, Position = UDim2.fromOffset(28, 4), Size = UDim2.new(1, -40, 0, 22),
		BackgroundTransparency = 1, TextSize = 14, ClearTextOnFocus = false, Text = "",
		PlaceholderText = "Search", TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2,
	})
	setFont(search)
	paint(search, "TextColor3", "Ink")
	paint(search, "PlaceholderColor3", "Soft")
	local searchLine = box(drawer, "Ink", { Position = UDim2.fromOffset(28, 27), Size = UDim2.new(1, -40, 0, 1), BackgroundTransparency = 0.5, ZIndex = 2 })
	local list = new("ScrollingFrame", {
		Parent = drawer, BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
		ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 2,
	})
	paint(list, "ScrollBarImageColor3", "Ink")
	new("UIListLayout", { Parent = list, SortOrder = Enum.SortOrder.LayoutOrder })

	local element = { Open = false }
	if multi then
		element.Value = {}
		for _, item in ipairs(items) do
			if type(options.Default) == "table" and indexOf(options.Default, item) then
				element.Value[#element.Value + 1] = item
			end
		end
	else
		element.Value = options.Default
	end

	local entries, shown = {}, 0

	local function isSelected(item)
		if multi then return indexOf(element.Value, item) ~= nil end
		return element.Value == item
	end

	local function refresh()
		if multi then
			local names = {}
			for i, item in ipairs(element.Value) do names[i] = tostring(item) end
			readout.Text = #names == 0 and "None" or table.concat(names, ", ")
		else
			readout.Text = element.Value == nil and "Select" or tostring(element.Value)
		end
		for _, style in ipairs(entries) do style(0.12) end
	end

	local function resize()
		local searchable = #items > 8
		local listHeight = math.min(shown, 6) * 24
		local height = element.Open and (listHeight + 8 + (searchable and 28 or 0)) or 0
		search.Visible, searchLine.Visible = searchable, searchable
		list.Position = UDim2.fromOffset(8, searchable and 32 or 4)
		list.Size = UDim2.new(1, -16, 0, listHeight)
		tween(drawer, 0.25, { Size = UDim2.new(1, 0, 0, height) })
		tween(row.Holder, 0.25, { Size = UDim2.new(1, 0, 0, 38 + (element.Open and height + 2 or 0)) })
	end

	local function rebuild()
		for _, child in ipairs(list:GetChildren()) do
			if child:IsA("GuiButton") then destroy(child) end
		end
		entries, shown = {}, 0
		local filter = string.lower(search.Text)
		for index, item in ipairs(items) do
			local name = tostring(item)
			if filter == "" or string.find(string.lower(name), filter, 1, true) then
				shown = shown + 1
				local entry = hitbox(list, { Size = UDim2.new(1, -6, 0, 24), LayoutOrder = index })
				local sweep = box(entry, "Ink", { Size = UDim2.new(0, 0, 1, 0) })
				local check = box(entry, "Ink", { Position = UDim2.new(0, 10, 0.5, -3), Size = UDim2.fromOffset(7, 7), ZIndex = 2 })
				local ring = outline(check, "Ink")
				local text = label(entry, name, 14, "Ink", {
					Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -34, 1, 0),
					ZIndex = 2, TextTruncate = Enum.TextTruncate.AtEnd,
				})
				local hot = false
				local function style(time)
					local fg = hot and "Light" or "Ink"
					paint(text, "TextColor3", fg, time)
					paint(check, "BackgroundColor3", fg, time)
					paint(ring, "Color", fg, time)
					check.BackgroundTransparency = isSelected(item) and 0 or 1
				end
				entries[#entries + 1] = style
				entry.MouseEnter:Connect(function()
					hot = true
					tween(sweep, 0.18, { Size = UDim2.new(1, 0, 1, 0) })
					style(0.12)
					Audio.play("hover", 0.06)
				end)
				entry.MouseLeave:Connect(function()
					hot = false
					tween(sweep, 0.14, { Size = UDim2.new(0, 0, 1, 0) })
					style(0.12)
				end)
				entry.Activated:Connect(function()
					Audio.play("click")
					if multi then
						local chosen = {}
						for _, other in ipairs(items) do
							local selected = isSelected(other)
							if other == item then selected = not selected end
							if selected then chosen[#chosen + 1] = other end
						end
						element:Set(chosen)
					else
						element:Set(item)
						element:SetOpen(false)
					end
				end)
				style()
			end
		end
	end

	function element:SetOpen(open)
		self.Open = open == true
		if self.Open then
			search.Text = ""
			rebuild()
		end
		for i, bar in ipairs(bars) do -- the chevron flips when open
			bar.Position = UDim2.fromOffset(i - 1, self.Open and 5 - i or i - 1)
		end
		resize()
	end

	function element:Set(value, silent)
		if multi then
			local wanted = type(value) == "table" and value or { value }
			local chosen = {}
			for _, item in ipairs(items) do
				if indexOf(wanted, item) then chosen[#chosen + 1] = item end
			end
			value = chosen
		end
		commit(self, value, silent, options.Callback)
		refresh()
	end

	function element:SetOptions(newItems)
		items = newItems or {}
		if multi then
			self:Set(self.Value, true)
		elseif self.Value ~= nil and not indexOf(items, self.Value) then
			commit(self, nil, true)
		end
		rebuild()
		refresh()
		if self.Open then resize() end
	end

	search:GetPropertyChangedSignal("Text"):Connect(function()
		if element.Open then
			rebuild()
			resize()
		end
	end)
	row:Hit().Activated:Connect(function()
		Audio.play("click")
		element:SetOpen(not element.Open)
	end)
	table.insert(row.Painters, function(fg, _, time)
		paint(readout, "TextColor3", fg, time)
		for _, bar in ipairs(bars) do paint(bar, "BackgroundColor3", fg, time) end
	end)
	rebuild()
	refresh()
	return register(element, row, options)
end

-- { Name, Flag, Default, Placeholder, Numeric, Description, Callback(string) }
function Tab:Textbox(options)
	local row = makeRow(self, options, 224)
	local field = new("TextBox", { BorderSizePixel = 0,
		Parent = row.Content, Position = UDim2.new(1, -214, 0.5, -11), Size = UDim2.fromOffset(204, 22),
		BackgroundTransparency = 1, TextSize = 14, ClearTextOnFocus = false,
		Text = tostring(options.Default or ""), PlaceholderText = options.Placeholder or "Type here",
		TextXAlignment = Enum.TextXAlignment.Left, ClipsDescendants = true, ZIndex = 8,
	})
	setFont(field)
	paint(field, "TextColor3", "Ink")
	paint(field, "PlaceholderColor3", "Soft")
	local line = box(row.Content, "Ink", { Position = UDim2.new(1, -214, 0.5, 11), Size = UDim2.fromOffset(204, 1), BackgroundTransparency = 0.4 })
	table.insert(row.Painters, function(fg, _, time)
		paint(field, "TextColor3", fg, time)
		paint(field, "PlaceholderColor3", row.Hovered and "Panel" or "Soft", time)
		paint(line, "BackgroundColor3", fg, time)
	end)

	local element = { Value = field.Text }
	function element:Set(value, silent)
		field.Text = tostring(value or "")
		commit(self, field.Text, silent, options.Callback)
	end
	row:Hit({ Size = UDim2.new(1, -224, 1, 0) }).Activated:Connect(function()
		pcall(function() field:CaptureFocus() end)
	end)
	field.Focused:Connect(function()
		Audio.play("click")
		tween(line, 0.2, { Size = UDim2.fromOffset(204, 3), BackgroundTransparency = 0 })
	end)
	field.FocusLost:Connect(function(enterPressed)
		tween(line, 0.2, { Size = UDim2.fromOffset(204, 1), BackgroundTransparency = 0.4 })
		if options.Numeric and field.Text ~= "" and not tonumber(field.Text) then
			field.Text = element.Value
		elseif enterPressed or field.Text ~= element.Value then
			element:Set(field.Text)
		end
	end)
	return register(element, row, options)
end

-- { Name, Flag, Default (Enum.KeyCode), Description, Callback(key) on press, OnChanged(key) on rebind }
function Tab:Keybind(options)
	local row = makeRow(self, options, 140)
	local keyBox = frame(row.Content, { Position = UDim2.new(1, -130, 0.5, -10), Size = UDim2.fromOffset(120, 20) })
	local edge = outline(keyBox, "Ink", 0.2)
	local keyText = label(keyBox, "", 13, "Ink", { TextXAlignment = Enum.TextXAlignment.Center }, "Bold")
	local element = { Value = options.Default or Enum.KeyCode.Unknown }
	local capturing = false

	local function refresh()
		if capturing then
			keyText.Text = "PRESS A KEY"
		else
			keyText.Text = element.Value == Enum.KeyCode.Unknown and "NONE" or element.Value.Name
		end
	end
	function element:Set(key, silent)
		if type(key) == "string" then
			local ok, found = pcall(function() return Enum.KeyCode[key] end)
			key = ok and found or Enum.KeyCode.Unknown
		end
		if not key then return end
		self.Value = key
		if self.Flag then Vellum.Flags[self.Flag] = key end
		refresh()
		if not silent then fire(options.OnChanged, key) end
	end
	function element._cancel()
		capturing = false
		refresh()
	end
	function element._capture(key)
		capturing = false
		if key == Enum.KeyCode.Escape or key == Enum.KeyCode.Backspace then key = Enum.KeyCode.Unknown end
		element:Set(key)
		Audio.play("toggleon")
	end
	function element._press()
		fire(options.Callback, element.Value)
	end
	row:Hit().Activated:Connect(function()
		local previous = Vellum._capturing
		if previous and previous ~= element then previous._cancel() end
		capturing = true
		Vellum._capturing = element
		Audio.play("click")
		refresh()
	end)
	table.insert(row.Painters, function(fg, _, time)
		paint(edge, "Color", fg, time)
		paint(keyText, "TextColor3", fg, time)
	end)
	table.insert(Vellum._keybinds, element)
	refresh()
	return register(element, row, options)
end

local function toHex(color)
	return string.format("#%02X%02X%02X", math.floor(color.R * 255 + 0.5),
		math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5))
end

local function fromHex(text)
	local r, g, b = string.match(text, "^%s*#?(%x%x)(%x%x)(%x%x)%s*$")
	if not r then return nil end
	return Color3.fromRGB(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16))
end

-- { Name, Flag, Default (Color3), Description, Callback(Color3) }
function Tab:ColorPicker(options)
	local row = makeRow(self, options, 140)
	local swatch = frame(row.Content, { Position = UDim2.new(1, -52, 0.5, -9), Size = UDim2.fromOffset(42, 18), BackgroundTransparency = 0 })
	local edge = outline(swatch, "Ink")
	local readout = label(row.Content, "", 13, "Ink", {
		Position = UDim2.new(1, -134, 0, 0), Size = UDim2.new(0, 74, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Right,
	}, "Bold")

	local drawer = frame(row.Holder, { Position = UDim2.fromOffset(0, 37), Size = UDim2.new(1, 0, 0, 0), ClipsDescendants = true })
	box(drawer, "Panel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 0.35 })
	local square = frame(drawer, { Position = UDim2.new(1, -244, 0, 8), Size = UDim2.fromOffset(200, 104), BackgroundTransparency = 0, ZIndex = 2 })
	local white = frame(square, { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 0, BackgroundColor3 = Color3.new(1, 1, 1) })
	new("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = white })
	local black = frame(square, { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 0, BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 2 })
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = black })
	local pin = frame(square, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(9, 9), ZIndex = 3 })
	new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = pin })

	local hueBar = frame(drawer, { Position = UDim2.new(1, -32, 0, 8), Size = UDim2.fromOffset(18, 104), BackgroundTransparency = 0, BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 2 })
	local stops = {}
	for i = 0, 6 do
		stops[#stops + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i / 6) % 1, 1, 1))
	end
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(stops), Parent = hueBar })
	local huePin = box(hueBar, "Ink", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(1, 8, 0, 3), ZIndex = 2 })

	label(drawer, "Hex", 14, "Soft", { Position = UDim2.fromOffset(28, 10), Size = UDim2.fromOffset(36, 22), ZIndex = 2 })
	local hexField = new("TextBox", { BorderSizePixel = 0,
		Parent = drawer, Position = UDim2.fromOffset(68, 10), Size = UDim2.fromOffset(96, 22),
		BackgroundTransparency = 1, TextSize = 14, ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2,
	})
	setFont(hexField, "Bold")
	paint(hexField, "TextColor3", "Ink")
	box(drawer, "Ink", { Position = UDim2.fromOffset(68, 32), Size = UDim2.fromOffset(96, 1), BackgroundTransparency = 0.5, ZIndex = 2 })

	local element = { Value = options.Default or Color3.fromRGB(255, 255, 255), Open = false }
	local h, s, v = element.Value:ToHSV()

	local function refresh()
		swatch.BackgroundColor3 = element.Value
		square.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		pin.Position = UDim2.new(s, 0, 1 - v, 0)
		huePin.Position = UDim2.new(0.5, 0, h, 0)
		readout.Text = toHex(element.Value)
		hexField.Text = toHex(element.Value)
	end
	function element:Set(color, silent)
		if typeof(color) ~= "Color3" then return end
		h, s, v = color:ToHSV()
		commit(self, color, silent, options.Callback)
		refresh()
	end
	local function apply()
		commit(element, Color3.fromHSV(h, s, v), false, options.Callback)
		refresh()
	end
	local function lock() self.Page.ScrollingEnabled = false end
	local function unlock() self.Page.ScrollingEnabled = true end
	scrub(hitbox(square, { ZIndex = 4 }), function(position)
		s = clamp((position.X - square.AbsolutePosition.X) / math.max(1, square.AbsoluteSize.X), 0, 1)
		v = 1 - clamp((position.Y - square.AbsolutePosition.Y) / math.max(1, square.AbsoluteSize.Y), 0, 1)
		apply()
	end, lock, unlock)
	scrub(hitbox(hueBar, { ZIndex = 4 }), function(position)
		h = clamp((position.Y - hueBar.AbsolutePosition.Y) / math.max(1, hueBar.AbsoluteSize.Y), 0, 0.999)
		apply()
	end, lock, unlock)
	hexField.FocusLost:Connect(function()
		local color = fromHex(hexField.Text)
		if color then element:Set(color) else refresh() end
	end)
	row:Hit().Activated:Connect(function()
		Audio.play("click")
		element.Open = not element.Open
		tween(drawer, 0.25, { Size = UDim2.new(1, 0, 0, element.Open and 120 or 0) })
		tween(row.Holder, 0.25, { Size = UDim2.new(1, 0, 0, element.Open and 160 or 38) })
	end)
	table.insert(row.Painters, function(fg, _, time)
		paint(edge, "Color", fg, time)
		paint(readout, "TextColor3", fg, time)
	end)
	refresh()
	return register(element, row, options)
end

----------------------------------------------------------------------
-- Window
----------------------------------------------------------------------
local Window = {}
Window.__index = Window

local function brackets(parent, inset, length)
	for sx = 0, 1 do
		for sy = 0, 1 do
			local position = UDim2.new(sx, sx == 0 and inset or -inset, sy, sy == 0 and inset or -inset)
			box(parent, "Ink", { AnchorPoint = Vector2.new(sx, sy), Position = position, Size = UDim2.fromOffset(length, 2) })
			box(parent, "Ink", { AnchorPoint = Vector2.new(sx, sy), Position = position, Size = UDim2.fromOffset(2, length) })
		end
	end
end

-- A hairline with a repeating square-and-dots pattern.
local function ornament(parent, y, width, flip)
	local holder = frame(parent, { Position = UDim2.fromOffset(16, y), Size = UDim2.fromOffset(width, 8) })
	box(holder, "Ink", { Position = UDim2.fromOffset(0, flip and 7 or 0), Size = UDim2.fromOffset(width, 1), BackgroundTransparency = 0.35 })
	for x = 0, width - 28, 48 do
		box(holder, "Ink", { Position = UDim2.fromOffset(x, flip and 1 or 2), Size = UDim2.fromOffset(5, 5), BackgroundTransparency = 0.35 })
		for i = 1, 3 do
			box(holder, "Ink", { Position = UDim2.fromOffset(x + 6 + i * 6, 3), Size = UDim2.fromOffset(2, 2), BackgroundTransparency = 0.45 })
		end
	end
end

local function onKey(input, processed)
	if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
	local capturing = Vellum._capturing
	if capturing then
		Vellum._capturing = nil
		capturing._capture(input.KeyCode)
		return
	end
	if typing() then return end
	-- The show / hide key ignores "processed" so shift-lock and similar cannot eat it.
	for _, window in ipairs(Vellum._windows) do
		if window.Keybind == input.KeyCode then window:Toggle() end
	end
	if processed then return end
	for _, bind in ipairs(Vellum._keybinds) do
		if bind.Value == input.KeyCode and bind.Value ~= Enum.KeyCode.Unknown then bind._press() end
	end
end

-- options = { Title, Subtitle, Keybind, Theme, ConfigFolder, Footer, Boot, BootLines, Greeting, ToggleButton }
function Vellum:Window(options)
	options = options or {}
	local width, height = 620, 420
	local window = setmetatable({
		Tabs = {}, Visible = false, Minimized = false, Width = width, Height = height,
		Keybind = options.Keybind or Enum.KeyCode.RightControl,
		_anim = 0, _typing = 0, _tabWidth = 0, _rowWidth = width - 68,
	}, Window)
	if options.ConfigFolder then self.ConfigFolder = options.ConfigFolder end
	if options.Theme then self:SetTheme(options.Theme, true) end

	local gui = screen()
	local root = frame(gui, { Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(width, height), Visible = false })
	local scale = new("UIScale", { Parent = root })
	local shadow = box(root, "Shade", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 0.72 })
	local clip = box(root, "Paper", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(0, 0), ClipsDescendants = true, ZIndex = 2, Active = true })
	outline(clip, "Ink", 0.15)
	local content = frame(clip, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(width, height) })
	window._root, window._shadow, window._clip, window._content = root, shadow, clip, content

	-- faint survey grid
	for x = 16, width - 1, 16 do
		box(content, "Ink", { Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(1, height), BackgroundTransparency = 0.94 })
	end
	for y = 16, height - 1, 16 do
		box(content, "Ink", { Position = UDim2.fromOffset(0, y), Size = UDim2.fromOffset(width, 1), BackgroundTransparency = 0.94 })
	end

	-- header
	local header = frame(content, { Size = UDim2.new(1, 0, 0, 50), Active = true, ZIndex = 2 })
	local title = tostring(options.Title or "Vellum")
	local heading = (utf8.len(title) or #title) <= 18 and spaced(title) or string.upper(title)
	local function titleProps(x, y, transparency)
		return { Position = UDim2.fromOffset(x, y), Size = UDim2.new(1, -100, 0, 24),
			TextTransparency = transparency, TextTruncate = Enum.TextTruncate.AtEnd }
	end
	label(header, heading, 22, "Ink", titleProps(19, 10, 0.78), "Bold")
	label(header, heading, 22, "Ink", titleProps(16, 7, 0), "Bold")
	label(header, tostring(options.Subtitle or ""), 12, "Soft", { Position = UDim2.fromOffset(17, 32), Size = UDim2.new(1, -100, 0, 16) })

	local function windowButton(offset, glyph, action)
		local button = hitbox(header, { Position = UDim2.new(1, offset, 0, 13), Size = UDim2.fromOffset(24, 24), ZIndex = 4 })
		local base = box(button, "Panel", { Size = UDim2.new(1, 0, 1, 0) })
		outline(base, "Ink", 0.4)
		local text = label(button, glyph, 18, "Ink", { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 2 }, "Bold")
		button.MouseEnter:Connect(function()
			paint(base, "BackgroundColor3", "Ink", 0.15)
			paint(text, "TextColor3", "Light", 0.15)
			Audio.play("hover", 0.06)
		end)
		button.MouseLeave:Connect(function()
			paint(base, "BackgroundColor3", "Panel", 0.15)
			paint(text, "TextColor3", "Ink", 0.15)
		end)
		button.Activated:Connect(action)
	end
	windowButton(-66, "–", function() Audio.play("click") window:Minimize() end)
	windowButton(-36, "×", function() window:Hide() window:_remind() end)

	-- tab strip
	local strip = new("ScrollingFrame", {
		Parent = content, Position = UDim2.fromOffset(16, 52), Size = UDim2.fromOffset(width - 32, 30),
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, ZIndex = 2,
		ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = UDim2.new(0, 0, 0, 0),
	})
	window._strip = strip
	window._selector = box(strip, "Ink", { Size = UDim2.fromOffset(0, 28), ZIndex = 1 })
	window._tabRow = frame(strip, { Size = UDim2.fromOffset(4000, 30), ZIndex = 2 })
	new("UIListLayout", { Parent = window._tabRow, FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })

	ornament(content, 86, width - 32, false)
	box(content, "Ink", { Position = UDim2.fromOffset(16, 100), Size = UDim2.fromOffset(3, height - 142), BackgroundTransparency = 0.35 })
	box(content, "Ink", { Position = UDim2.fromOffset(22, 100), Size = UDim2.fromOffset(1, height - 142), BackgroundTransparency = 0.5 })
	ornament(content, height - 38, width - 32, true)
	window._scan = box(content, "Ink", { Position = UDim2.fromOffset(28, 98), Size = UDim2.fromOffset(width - 40, 1), BackgroundTransparency = 1, ZIndex = 6 })

	-- footer: description of whatever is hovered
	box(content, "Ink", { Position = UDim2.new(0, 16, 1, -19), Size = UDim2.fromOffset(7, 7) })
	window._desc = label(content, options.Footer or "Select an option.", 13, "Ink", {
		Position = UDim2.new(0, 30, 1, -27), Size = UDim2.new(1, -230, 0, 22), TextTruncate = Enum.TextTruncate.AtEnd })
	window._hintLabel = label(content, "", 12, "Soft", {
		Position = UDim2.new(1, -196, 1, -27), Size = UDim2.fromOffset(180, 22), TextXAlignment = Enum.TextXAlignment.Right })
	brackets(content, 4, 9)

	-- frees the mouse in first-person games while the window is open
	new("TextButton", { Parent = content, Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", Modal = true })

	local dragFrom, dragStart
	scrub(header, function(position)
		if not dragFrom then
			dragFrom, dragStart = position, root.Position
			return
		end
		local dx, dy = position.X - dragFrom.X, position.Y - dragFrom.Y
		tween(root, 0.08, { Position = UDim2.new(dragStart.X.Scale, dragStart.X.Offset + dx,
			dragStart.Y.Scale, dragStart.Y.Offset + dy) }, Enum.EasingStyle.Quad)
	end, function() dragFrom = nil end)

	local function fit()
		local size = viewport()
		scale.Scale = clamp(math.min((size.X - 24) / width, (size.Y - 24) / height), 0.4, 1)
	end
	fit()
	local camera = workspace.CurrentCamera
	if camera then connect(camera:GetPropertyChangedSignal("ViewportSize"), fit) end

	-- floating open / close button for phones
	local wantButton = options.ToggleButton
	if wantButton == nil then wantButton = UserInputService.TouchEnabled end
	window._hasButton = wantButton == true
	if wantButton then
		local orb = box(gui, "Paper", { Name = "OpenButton", Position = UDim2.new(0, 12, 0.35, 0), Size = UDim2.fromOffset(44, 44), ZIndex = 90, Active = true })
		outline(orb, "Ink", 0.1, 2)
		box(orb, "Ink", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(17, 17), Rotation = 45 })
		local from, start, moved
		scrub(hitbox(orb, { ZIndex = 3 }), function(position)
			if not from then
				from, start = position, orb.Position
				return
			end
			local dx, dy = position.X - from.X, position.Y - from.Y
			if moved or math.abs(dx) + math.abs(dy) > 6 then
				moved = true
				orb.Position = UDim2.new(start.X.Scale, start.X.Offset + dx, start.Y.Scale, start.Y.Offset + dy)
			end
		end, function() from, moved = nil, false end, function()
			if not moved then window:Toggle() end
		end)
	end

	if not self._keyHooked then
		self._keyHooked = true
		connect(UserInputService.InputBegan, onKey)
	end
	table.insert(self._windows, window)
	window:_hint()

	task.spawn(function() -- build the sound files in the background
		for name in pairs(SOUNDS) do
			if not self._alive then return end
			Audio.load(name)
			task.wait()
		end
	end)

	if options.Boot == false then
		task.defer(function() window:Show() end)
	else
		window:_boot(options)
	end
	return window
end

function Window:_hint()
	if self._hasButton or UserInputService.KeyboardEnabled == false then
		self._hintLabel.Text = ""
	else
		self._hintLabel.Text = self.Keybind.Name .. " to hide"
	end
end

function Window:_remind()
	if self._reminded or self._hasButton then return end
	self._reminded = true
	Vellum:Notify({ Title = "Hidden", Content = "Press " .. self.Keybind.Name .. " to bring the window back.", Silent = true })
end

-- Typewriter text in the footer.
function Window:_describe(text)
	if not text then return end
	text = tostring(text)
	self._typing = self._typing + 1
	local token = self._typing
	local target = self._desc
	target.Text = text
	target.MaxVisibleGraphemes = 0
	task.spawn(function()
		local total = utf8.len(text) or #text
		for count = 2, total + 1, 2 do
			if token ~= self._typing then return end
			target.MaxVisibleGraphemes = count
			task.wait(0.012)
		end
		if token == self._typing then target.MaxVisibleGraphemes = -1 end
	end)
end

function Window:_height()
	return self.Minimized and 50 or self.Height
end

-- Sizes the visible part of the window. A minimised window folds up into its header.
function Window:_place(width, height, time, direction)
	local shift = self.Minimized and -(self.Height - 50) / 2 or 0
	local goals = {
		{ self._clip, { Size = UDim2.fromOffset(width, height), Position = UDim2.new(0.5, 0, 0.5, shift) } },
		{ self._shadow, { Size = UDim2.fromOffset(width, height), Position = UDim2.new(0.5, 7, 0.5, shift + 7) } },
		{ self._content, { Position = UDim2.new(0.5, 0, 0.5, -shift) } },
	}
	for _, goal in ipairs(goals) do
		if time then
			tween(goal[1], time, goal[2], Enum.EasingStyle.Quint, direction)
		else
			for property, value in pairs(goal[2]) do goal[1][property] = value end
		end
	end
end

-- Rows of a page arrive one after another.
function Window:_cascade(delay)
	local tab = self.Current
	if not tab then return end
	for i, row in ipairs(tab._rows) do
		if i > 10 then break end
		row.Body.Visible = false
		row.Body.Position = UDim2.fromOffset(-30, 3)
		task.delay((delay or 0) + i * 0.028, function()
			row.Body.Visible = true
			tween(row.Body, 0.32, { Position = UDim2.fromOffset(0, 3) })
		end)
	end
end

function Window:Show()
	if self.Visible or not Vellum._alive then return end
	self.Visible = true
	self._anim = self._anim + 1
	local token = self._anim
	self:_place(0, 2)
	self._root.Visible = true
	self:_cascade(0.2)
	Audio.play("open")
	self:_place(self.Width, 2, 0.2)
	task.delay(0.19, function()
		if token == self._anim then self:_place(self.Width, self:_height(), 0.36) end
	end)
end

function Window:Hide()
	if not self.Visible then return end
	self.Visible = false
	self._anim = self._anim + 1
	local token = self._anim
	Audio.play("close")
	self:_place(self.Width, 2, 0.22, Enum.EasingDirection.In)
	task.delay(0.23, function()
		if token ~= self._anim then return end
		self:_place(0, 2, 0.16, Enum.EasingDirection.In)
		task.delay(0.17, function()
			if token == self._anim then self._root.Visible = false end
		end)
	end)
end

function Window:Toggle()
	if self.Visible then self:Hide() else self:Show() end
end

function Window:Minimize(state)
	if state == nil then state = not self.Minimized end
	if state == self.Minimized then return end
	self.Minimized = state
	if self.Visible then self:_place(self.Width, self:_height(), 0.35) end
end

function Window:Destroy()
	Vellum:Destroy()
end

-- A short start-up check before the window unfolds.
function Window:_boot(options)
	local panel = box(screen(), "Paper", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(0, 2), ClipsDescendants = true })
	outline(panel, "Ink", 0.15)
	local inner = frame(panel, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(300, 104) })
	local bar = box(inner, "Ink", { Size = UDim2.new(1, 0, 0, 26) })
	box(bar, "Light", { Position = UDim2.fromOffset(12, 9), Size = UDim2.fromOffset(8, 8) })
	label(bar, "SYSTEM CHECK", 14, "Light", { Position = UDim2.fromOffset(28, 0) }, "Bold")
	local line = label(inner, "", 14, "Ink", { Position = UDim2.fromOffset(18, 38), Size = UDim2.new(1, -36, 0, 20) })
	local blocks = {}
	for i = 1, 24 do
		blocks[i] = box(inner, "Ink", { Position = UDim2.fromOffset(19 + (i - 1) * 11, 72), Size = UDim2.fromOffset(9, 12), BackgroundTransparency = 0.82 })
	end

	task.spawn(function()
		tween(panel, 0.18, { Size = UDim2.fromOffset(300, 2) })
		task.wait(0.18)
		tween(panel, 0.26, { Size = UDim2.fromOffset(300, 104) })
		Audio.play("notify")
		task.wait(0.2)
		local steps = options.BootLines or { "Loading interface", "Preparing audio", "Linking controls" }
		local filled = 0
		for index, step in ipairs(steps) do
			if not Vellum._alive then return end
			line.Text = "> " .. step
			local length = utf8.len(line.Text) or #line.Text
			for count = 2, length + 1, 2 do
				line.MaxVisibleGraphemes = count
				task.wait(0.012)
			end
			line.MaxVisibleGraphemes = -1
			while filled < math.floor(#blocks * index / #steps) do
				filled = filled + 1
				blocks[filled].BackgroundTransparency = 0
				Audio.play("slider", 0.04)
				task.wait(0.02)
			end
			task.wait(0.08)
		end
		tween(panel, 0.2, { Size = UDim2.fromOffset(300, 2) }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		task.wait(0.2)
		tween(panel, 0.14, { Size = UDim2.fromOffset(0, 2) }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		task.wait(0.15)
		destroy(panel)
		if not Vellum._alive then return end
		self:Show()
		if options.Greeting ~= false then
			task.delay(0.55, function() Audio.speak(options.Greeting or "Interface online.") end)
		end
	end)
end

function Window:Tab(name)
	name = tostring(name)
	local tab = setmetatable({ Window = self, Name = name, _rows = {}, _order = 0 }, Tab)
	local caption = string.upper(name)
	local width = math.floor(measure(caption, 14) * 1.12) + 40
	local button = hitbox(self._tabRow, { Size = UDim2.fromOffset(width, 28), LayoutOrder = #self.Tabs + 1 })
	tab._base = box(button, "Panel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 0.3 })
	tab._icon = box(button, "Ink", { Position = UDim2.fromOffset(11, 10), Size = UDim2.fromOffset(8, 8), ZIndex = 2 })
	tab._text = label(button, caption, 14, "Ink", { Position = UDim2.fromOffset(27, 0), Size = UDim2.new(1, -28, 1, 0), ZIndex = 2 }, "Bold")
	local underline = box(button, "Ink", { Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(0, 0, 0, 2), ZIndex = 2 })
	tab._x, tab._width = self._tabWidth, width
	self._tabWidth = self._tabWidth + width + 6
	self._strip.CanvasSize = UDim2.fromOffset(self._tabWidth - 6, 0)

	local page = new("ScrollingFrame", {
		Parent = self._content, Position = UDim2.fromOffset(26, 98),
		Size = UDim2.fromOffset(self.Width - 36, self.Height - 138),
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, Visible = false,
		ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
	})
	paint(page, "ScrollBarImageColor3", "Ink")
	new("UIListLayout", { Parent = page, SortOrder = Enum.SortOrder.LayoutOrder })
	new("UIPadding", { Parent = page, PaddingLeft = UDim.new(0, 20), PaddingRight = UDim.new(0, 12),
		PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 6) })
	tab.Page = page

	button.MouseEnter:Connect(function()
		if self.Current ~= tab then
			tween(underline, 0.2, { Size = UDim2.new(1, 0, 0, 2) })
			Audio.play("hover", 0.06)
		end
	end)
	button.MouseLeave:Connect(function() tween(underline, 0.15, { Size = UDim2.new(0, 0, 0, 2) }) end)
	button.Activated:Connect(function() self:Select(tab) end)

	table.insert(self.Tabs, tab)
	if not self.Current then self:Select(tab, true) end
	return tab
end

-- target can be a tab object, its index, or its name
function Window:Select(target, quiet)
	local tab = type(target) == "number" and self.Tabs[target] or target
	if type(target) == "string" then
		for _, candidate in ipairs(self.Tabs) do
			if candidate.Name == target then tab = candidate end
		end
	end
	if type(tab) ~= "table" or self.Current == tab then return end
	local previous = self.Current
	self.Current = tab

	local function style(item, selected)
		paint(item._text, "TextColor3", selected and "Light" or "Ink", 0.2)
		paint(item._icon, "BackgroundColor3", selected and "Light" or "Ink", 0.2)
		tween(item._base, 0.2, { BackgroundTransparency = selected and 1 or 0.3 })
	end
	if previous then
		previous.Page.Visible = false
		style(previous, false)
	end
	style(tab, true)
	tab.Page.Visible = true

	local position, size = UDim2.fromOffset(tab._x, 0), UDim2.fromOffset(tab._width, 28)
	if previous then
		tween(self._selector, 0.3, { Position = position, Size = size })
	else
		self._selector.Position, self._selector.Size = position, size
	end
	local view = self.Width - 32
	local offset = clamp(tab._x + tab._width / 2 - view / 2, 0, math.max(0, self._tabWidth - 6 - view))
	tween(self._strip, 0.3, { CanvasPosition = Vector2.new(offset, 0) })
	if quiet then return end
	Audio.play("tab")
	self:_cascade()
	self._scan.Position = UDim2.fromOffset(28, 98)
	self._scan.BackgroundTransparency = 0.25
	tween(self._scan, 0.45, { Position = UDim2.fromOffset(28, self.Height - 42), BackgroundTransparency = 1 })
end

-- options = { Title, Content, Buttons = { { Text, Callback }, ... } }
function Window:Dialog(options)
	options = options or {}
	if self._dialogOpen or not Vellum._alive then return end
	self._dialogOpen = true
	self:Minimize(false)
	self:Show()
	local buttons = options.Buttons or { { Text = "OK" } }
	local content = tostring(options.Content or "")
	local _, textHeight = measure(content, 15, 308)
	local height = textHeight + 96

	local veil = hitbox(self._content, { ZIndex = 50 })
	paint(veil, "BackgroundColor3", "Shade")
	tween(veil, 0.2, { BackgroundTransparency = 0.5 })
	local panel = box(veil, "Paper", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(0, 2), ClipsDescendants = true })
	outline(panel, "Ink")
	local inner = frame(panel, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(340, height) })
	local bar = box(inner, "Ink", { Size = UDim2.new(1, 0, 0, 30) })
	box(bar, "Light", { Position = UDim2.fromOffset(12, 11), Size = UDim2.fromOffset(8, 8) })
	label(bar, tostring(options.Title or "Confirm"), 16, "Light", { Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -40, 1, 0) }, "Bold")
	label(inner, content, 15, "Ink", { Position = UDim2.fromOffset(16, 40), Size = UDim2.new(1, -32, 0, textHeight), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })

	local closing = false
	local function close(callback)
		if closing then return end
		closing = true
		Audio.play("click")
		tween(panel, 0.16, { Size = UDim2.fromOffset(340, 2) }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		tween(veil, 0.28, { BackgroundTransparency = 1 })
		task.delay(0.17, function()
			tween(panel, 0.1, { Size = UDim2.fromOffset(0, 2) })
			task.delay(0.12, function()
				destroy(veil)
				self._dialogOpen = false
				fire(callback)
			end)
		end)
	end

	local each = math.floor((340 - 24 - (#buttons - 1) * 8) / #buttons)
	for i, spec in ipairs(buttons) do
		local button = hitbox(inner, { Position = UDim2.fromOffset(12 + (i - 1) * (each + 8), height - 42), Size = UDim2.fromOffset(each, 30) })
		box(button, "Panel", { Size = UDim2.new(1, 0, 1, 0) })
		local sweep = box(button, "Ink", { Size = UDim2.new(0, 0, 1, 0), ZIndex = 2 })
		local text = label(button, tostring(spec.Text or "OK"), 15, "Ink", { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3 }, "Bold")
		button.MouseEnter:Connect(function()
			tween(sweep, 0.2, { Size = UDim2.new(1, 0, 1, 0) })
			paint(text, "TextColor3", "Light", 0.15)
			Audio.play("hover", 0.06)
		end)
		button.MouseLeave:Connect(function()
			tween(sweep, 0.15, { Size = UDim2.new(0, 0, 1, 0) })
			paint(text, "TextColor3", "Ink", 0.15)
		end)
		button.Activated:Connect(function() close(spec.Callback) end)
	end

	Audio.play("notify")
	tween(panel, 0.18, { Size = UDim2.fromOffset(340, 2) })
	task.delay(0.17, function() tween(panel, 0.26, { Size = UDim2.fromOffset(340, height) }) end)
end

-- A ready-made page: theme, sound, voice, keybind, configs and unload.
function Window:SettingsTab(name)
	local tab = self:Tab(name or "System")
	local window = self

	tab:Section("Interface")
	tab:Dropdown({ Name = "Theme", Flag = "vellum_theme", Options = { "Parchment", "Dusk", "Ash" },
		Default = Vellum.Theme, Description = "Change the colour scheme.",
		Callback = function(value) Vellum:SetTheme(value) end })
	local keybind
	keybind = tab:Keybind({ Name = "Show / hide key", Flag = "vellum_key", Default = self.Keybind,
		Description = "Click, then press the new key.",
		OnChanged = function(key)
			if key == Enum.KeyCode.Unknown then
				keybind:Set(window.Keybind, true)
			else
				window.Keybind = key
				window:_hint()
			end
		end })
	tab:Toggle({ Name = "Sound effects", Flag = "vellum_sfx", Default = Audio.Enabled,
		Callback = function(on) Audio.Enabled = on end })
	tab:Slider({ Name = "Effects volume", Flag = "vellum_volume", Min = 0, Max = 100, Increment = 5, Suffix = "%",
		Default = math.floor(Audio.Volume * 100 + 0.5), Callback = function(v) Audio.Volume = v / 100 end })
	tab:Toggle({ Name = "Voice announcements", Flag = "vellum_voice", Default = Audio.VoiceEnabled,
		Callback = function(on) Audio.VoiceEnabled = on end })
	local voiceName = "US female"
	for voice, id in pairs(Vellum.Voices) do
		if id == Audio.VoiceId then voiceName = voice end
	end
	tab:Dropdown({ Name = "Voice", Flag = "vellum_voiceid",
		Options = { "US female", "US female 2", "British female", "Australian female" }, Default = voiceName,
		Callback = function(v) Audio.VoiceId = Vellum.Voices[v] or Audio.VoiceId end })
	tab:Button({ Name = "Test alert", Description = "Play the alert sound and voice line.",
		Callback = function() Vellum:Alert("This is a test of the alert system.", "Warning. This is a test.") end })

	tab:Section("Configs")
	if not canWrite() then
		tab:Label("Saving needs an executor with file access.")
	else
		local nameBox = tab:Textbox({ Name = "Config name", Placeholder = "default" })
		local saved = tab:Dropdown({ Name = "Saved configs", Options = Vellum:ListConfigs() })
		local function chosen(preferTyped)
			local typed = nameBox.Value ~= "" and nameBox.Value or nil
			if preferTyped then return typed or saved.Value or "default" end
			return saved.Value or typed or "default"
		end
		local function report(ok, done, failed)
			Vellum:Notify({ Type = ok and "success" or "error", Content = ok and done or failed })
		end
		tab:Button({ Name = "Save config", Callback = function()
			local file = chosen(true)
			local ok = Vellum:SaveConfig(file)
			saved:SetOptions(Vellum:ListConfigs())
			report(ok, "Saved " .. file .. ".", "Could not save " .. file .. ".")
		end })
		tab:Button({ Name = "Load config", Callback = function()
			local file = chosen()
			report(Vellum:LoadConfig(file), "Loaded " .. file .. ".", "No config named " .. file .. ".")
		end })
		tab:Button({ Name = "Delete config", Callback = function()
			local file = chosen()
			window:Dialog({ Title = "Delete config", Content = "Delete " .. file .. "? This cannot be undone.", Buttons = {
				{ Text = "Delete", Callback = function()
					local ok = Vellum:DeleteConfig(file)
					saved:SetOptions(Vellum:ListConfigs())
					report(ok, "Deleted " .. file .. ".", "Could not delete " .. file .. ".")
				end },
				{ Text = "Cancel" },
			} })
		end })
		tab:Button({ Name = "Load this config on start", Callback = function()
			local file = chosen()
			report(Vellum:SetAutoload(file), file .. " will load on start.", "Could not set it.")
		end })
	end

	tab:Section("Session")
	tab:Button({ Name = "Unload hub", Description = "Close the interface and disconnect everything.", Callback = function()
		window:Dialog({ Title = "Unload", Content = "Close the hub and remove its interface?", Buttons = {
			{ Text = "Unload", Callback = function() Vellum:Destroy() end },
			{ Text = "Cancel" },
		} })
	end })
	return tab
end

----------------------------------------------------------------------
-- Themes, configs, unload
----------------------------------------------------------------------
function Vellum:SetTheme(name, instant)
	local nextTheme = self.Themes[name]
	if not nextTheme then return end
	theme = nextTheme
	self.Theme = name
	for inst, record in pairs(painted) do
		for property, key in pairs(record) do
			if instant then
				inst[property] = theme[key]
			else
				tween(inst, 0.35, { [property] = theme[key] })
			end
		end
	end
end

local function encode(value)
	if typeof(value) == "Color3" then
		return { __type = "color", r = value.R, g = value.G, b = value.B }
	elseif typeof(value) == "EnumItem" then
		return { __type = "key", name = value.Name }
	end
	return value
end

local function decode(value)
	if type(value) == "table" and value.__type == "color" then
		return Color3.new(value.r, value.g, value.b)
	elseif type(value) == "table" and value.__type == "key" then
		return value.name -- Keybind:Set accepts the name
	end
	return value
end

local function safeName(name)
	local cleaned = string.gsub(tostring(name or ""), "[^%w %-_]", "")
	if cleaned == "" then return nil end
	return cleaned
end

function Vellum:_configPath(name)
	return self.ConfigFolder .. "/" .. name .. ".json"
end

function Vellum:SaveConfig(name)
	name = safeName(name)
	if not name or not canWrite() then return false end
	local data = {}
	for flag, option in pairs(self.Options) do
		data[flag] = encode(option.Value)
	end
	return (pcall(function()
		ensureFolder(self.ConfigFolder)
		writefile(self:_configPath(name), HttpService:JSONEncode(data))
	end))
end

function Vellum:LoadConfig(name)
	name = safeName(name)
	if not name or not canWrite() then return false end
	local ok, data = pcall(function()
		return HttpService:JSONDecode(readfile(self:_configPath(name)))
	end)
	if not ok or type(data) ~= "table" then return false end
	for flag, value in pairs(data) do
		local option = self.Options[flag]
		if option and option.Set then
			pcall(option.Set, option, decode(value))
		end
	end
	return true
end

function Vellum:ListConfigs()
	local names = {}
	if type(listfiles) ~= "function" then return names end
	pcall(function()
		for _, path in ipairs(listfiles(self.ConfigFolder)) do
			local name = string.match(path, "([^/\\]+)%.json$")
			if name then names[#names + 1] = name end
		end
	end)
	table.sort(names)
	return names
end

function Vellum:DeleteConfig(name)
	name = safeName(name)
	if not name or type(delfile) ~= "function" then return false end
	return (pcall(delfile, self:_configPath(name)))
end

function Vellum:SetAutoload(name)
	if not canWrite() then return false end
	return (pcall(function()
		ensureFolder(self.ConfigFolder)
		writefile(self.ConfigFolder .. "/autoload.txt", safeName(name) or "")
	end))
end

-- Call this after all your controls exist.
function Vellum:LoadAutoload()
	if not canWrite() then return false end
	local path = self.ConfigFolder .. "/autoload.txt"
	local ok, name = pcall(function() return isfile(path) and readfile(path) end)
	if ok and name and name ~= "" then return self:LoadConfig(name) end
	return false
end

-- Runs before the interface is removed, so features can switch themselves off.
function Vellum:OnUnload(fn)
	table.insert(self._unload, fn)
end

function Vellum:Destroy()
	if not self._alive then return end
	self._alive = false
	for _, fn in ipairs(self._unload) do pcall(fn) end
	for _, connection in ipairs(self._connections) do
		pcall(function() connection:Disconnect() end)
	end
	self._connections, self._keybinds, self._windows, self._unload = {}, {}, {}, {}
	self._capturing = nil
	if self._gui then self._gui:Destroy() end
	if Audio._folder then Audio._folder:Destroy() end
	painted = {}
	if env.__VELLUM == self then env.__VELLUM = nil end
end

return Vellum
