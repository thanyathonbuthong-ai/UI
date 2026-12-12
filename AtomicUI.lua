--[[
	AtomicUI v2  -  "Ion" design language
	=====================================================================
	Library UI สำหรับ Roblox (Luau): หน้าต่างแบบ island + sidebar, อนิเมชันลื่น,
	เปลี่ยนธีมสด, รองรับเมาส์และทัช (มีโหมดกะทัดรัดสำหรับจอเล็ก), ระบบ Config /
	Search / Dialog / Notify / Tooltip ในตัว  (ไอคอนวาดจาก Frame ไม่ต้องใช้ asset)

	Quick start
	---------------------------------------------------------------------
	local Atomic = loadstring(readfile("AtomicUI.lua"))()

	local Window = Atomic:CreateWindow({
		Title = "Atomic", Subtitle = "v2.0", Theme = "Midnight",
		ToggleKey = Enum.KeyCode.RightShift,
	})

	local Main = Window:Tab({ Title = "Main", Icon = "home", Desc = "Primary features" })
	local Sec  = Main:Section({ Title = "General" })
	Sec:Toggle({ Title = "Enabled", Flag = "enabled", Callback = function(v) print(v) end })
	Sec:Slider({ Title = "Power", Min = 0, Max = 100, Default = 40, Suffix = "%" })

	Window:BuildSettingsTab()           -- ธีม / คีย์ลัด / config ในแท็บเดียว
	Atomic:Notify({ Title = "Loaded", Content = "AtomicUI is ready", Type = "success" })

	API
	---------------------------------------------------------------------
	Atomic:CreateWindow(opts) -> Window
	  opts: Title, Subtitle, Icon, Theme, Size (UDim2.fromOffset), Position, ToggleKey,
	        Resizable, Draggable, ConfirmClose, Aura, AuraAnimated, Blur, AutoOpen,
	        MinSize (Vector2), ConfigFolder, User = { Enabled, Anonymous, Callback },
	        OpenButton = { Enabled, Title, Icon, AlwaysVisible, Position }

	Window  :Tab{ Title, Icon, Desc, Locked, Badge }   :Section(title) (หัวข้อใน sidebar)
	        :Divider()  :Tag{ Title, Color }  :SelectTab(tab|index)  :Open() :Close() :Toggle()
	        :Dialog{ Title, Content, Type, Buttons = { {Title, Style, Callback} } }
	        :Notify{...}  :SetTheme(name)  :SetToggleKey(key)  :SetAura(b)  :SetBlur(b)
	        :BuildSettingsTab()  :GetFlag(name)  :Destroy()
	        .Flags  .Config (:Save :Load :Delete :List :SetAutoLoad :AutoLoad :Export :Import)
	        .OnOpen .OnClose .OnDestroy .TabChanged   (Signal: :Connect)

	Tab / Section (ใช้เมธอดชุดเดียวกัน)
	        :Section{ Title, Opened, Collapsible }
	        :Paragraph  :Label  :Divider  :Space  :Button  :Toggle  :Slider  :Dropdown
	        :Input  :Keybind  :Colorpicker  :Code

	ตัวเลือกร่วมของ element: Title, Desc, Icon, Flag, Callback, Default, Locked,
	  LockedText, Tooltip, Visible, NoInit (ไม่เรียก Callback ตอนสร้าง)
	เมธอดร่วม: :Set(v) :Get() :SetTitle :SetDesc :SetVisible :Lock :Unlock :OnChanged :Destroy
	  Dropdown: Options, Multi, Searchable, :Refresh(list)     Slider: Min Max Increment Suffix
	  Toggle: Type = "Switch" | "Checkbox"   Keybind: Mode = Toggle|Hold|Always|Press|None
	  Colorpicker: Alpha = true, :Get() -> Color3, opacity     Input: Numeric Multiline Live

	Atomic:Notify{ Title, Content, Type = info|success|warning|error, Duration, Position, Buttons }
	Atomic:AddTheme(name, tbl)  :SetTheme(name)  :SetAccent(c1, c2)  :RegisterIcon(name, asset)
	Atomic:DestroyAll()

	ธีมในตัว: Midnight  Nebula  Ocean  Emerald  Ember  Mono  Daylight

	ชุด HUD เดิม (v1): Atomic.Hud / Display / Bar / Label / Nameplate / Scope / Container
	---------------------------------------------------------------------
]]

local Atomic = {}
Atomic.__index = Atomic
Atomic.Version = "2.0.0"
Atomic.Windows = {}
Atomic.NotifyPosition = "BottomRight"

--// Services ---------------------------------------------------------------
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local GuiService = game:GetService("GuiService")

local LocalPlayer = Players.LocalPlayer

--// Environment helpers ----------------------------------------------------
local Env = {}
Env.Mobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

-- วาง ScreenGui ในที่ที่ปลอดภัยที่สุดที่หาได้ (gethui -> CoreGui -> PlayerGui)
function Env.Mount(gui)
	local sources = {}
	if type(gethui) == "function" then
		sources[#sources + 1] = function()
			return gethui()
		end
	end
	sources[#sources + 1] = function()
		return game:GetService("CoreGui")
	end
	sources[#sources + 1] = function()
		return LocalPlayer:WaitForChild("PlayerGui")
	end

	if type(syn) == "table" and type(syn.protect_gui) == "function" then
		pcall(syn.protect_gui, gui)
	end

	for _, source in ipairs(sources) do
		local ok, parent = pcall(source)
		if ok and parent then
			local assigned = pcall(function()
				gui.Parent = parent
			end)
			if assigned and gui.Parent == parent then
				return parent
			end
		end
	end
	return nil
end

function Env.SetClipboard(text)
	local fn = nil
	if type(setclipboard) == "function" then
		fn = setclipboard
	elseif type(toclipboard) == "function" then
		fn = toclipboard
	elseif type(syn) == "table" and type(syn.write_clipboard) == "function" then
		fn = syn.write_clipboard
	end
	if fn then
		local ok = pcall(fn, text)
		return ok
	end
	return false
end

-- ระบบไฟล์ของ executor (ใช้กับ Config)
local FS = {}
function FS.Supported()
	return type(writefile) == "function"
		and type(readfile) == "function"
		and type(isfile) == "function"
		and type(isfolder) == "function"
		and type(makefolder) == "function"
end

function FS.Ensure(path)
	local acc = ""
	for part in string.gmatch(path, "[^/\\]+") do
		if acc == "" then
			acc = part
		else
			acc = acc .. "/" .. part
		end
		if not isfolder(acc) then
			makefolder(acc)
		end
	end
end

--// Util -------------------------------------------------------------------
local Util = {}

local atan2 = math.atan2
if not atan2 then
	atan2 = function(y, x)
		return math.atan(y, x)
	end
end

function Util.Clamp(n, lo, hi)
	if n < lo then
		return lo
	elseif n > hi then
		return hi
	end
	return n
end

function Util.Lerp(a, b, t)
	return a + (b - a) * t
end

function Util.Snap(n, inc)
	if not inc or inc <= 0 then
		return n
	end
	return math.floor(n / inc + 0.5) * inc
end

-- จำนวนทศนิยมของค่า increment (0.25 -> 2)
function Util.Decimals(inc)
	local s = string.format("%.8f", inc)
	s = s:gsub("0+$", "")
	local dot = s:find(".", 1, true)
	if not dot then
		return 0
	end
	return #s - dot
end

function Util.Num(n, decimals)
	decimals = decimals or 0
	local s = string.format("%." .. tostring(decimals) .. "f", n)
	if tonumber(s) == 0 then
		s = string.format("%." .. tostring(decimals) .. "f", 0)
	end
	return s
end

function Util.Copy(t)
	local out = {}
	for k, v in pairs(t) do
		out[k] = v
	end
	return out
end

function Util.Merge(base, over)
	local out = Util.Copy(base)
	if over then
		for k, v in pairs(over) do
			out[k] = v
		end
	end
	return out
end

function Util.Find(list, value)
	for i, v in ipairs(list) do
		if v == value then
			return i
		end
	end
	return nil
end

-- คืนค่าตัวแรกที่ไม่ใช่ nil จากชื่อ key หลายแบบ (alias)
function Util.Opt(o, ...)
	local keys = { ... }
	for _, k in ipairs(keys) do
		if o[k] ~= nil then
			return o[k]
		end
	end
	return nil
end

-- ตัวอักษรแรก (รองรับ UTF-8 / emoji)
function Util.FirstChar(text)
	text = tostring(text or "")
	if text == "" then
		return "?"
	end
	local ok, ch = pcall(function()
		return utf8.char(utf8.codepoint(text, 1))
	end)
	if ok and ch then
		return ch
	end
	return text:sub(1, 1)
end

function Util.Random(len)
	local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
	local out = {}
	for i = 1, len or 10 do
		local n = math.random(1, #chars)
		out[i] = chars:sub(n, n)
	end
	return table.concat(out)
end

function Util.ToHex(c)
	return string.format(
		"%02X%02X%02X",
		math.floor(c.R * 255 + 0.5),
		math.floor(c.G * 255 + 0.5),
		math.floor(c.B * 255 + 0.5)
	)
end

function Util.FromHex(str)
	if type(str) ~= "string" then
		return nil
	end
	str = str:gsub("#", ""):gsub("%s", "")
	if #str == 3 then
		str = str:sub(1, 1):rep(2) .. str:sub(2, 2):rep(2) .. str:sub(3, 3):rep(2)
	end
	if #str ~= 6 then
		return nil
	end
	local r = tonumber(str:sub(1, 2), 16)
	local g = tonumber(str:sub(3, 4), 16)
	local b = tonumber(str:sub(5, 6), 16)
	if not (r and g and b) then
		return nil
	end
	return Color3.fromRGB(r, g, b)
end

-- เรียก callback แบบปลอดภัย (error ไม่ทำให้ UI พัง)
function Util.Fire(fn, ...)
	if type(fn) ~= "function" then
		return
	end
	local ok, err = xpcall(fn, function(e)
		return debug.traceback(tostring(e), 2)
	end, ...)
	if not ok then
		warn("[AtomicUI] callback error:\n" .. tostring(err))
	end
end

local InfoCache = {}
local function getInfo(time, style, dir)
	local key = tostring(time) .. "|" .. tostring(style) .. "|" .. tostring(dir)
	local info = InfoCache[key]
	if not info then
		info = TweenInfo.new(time, style, dir)
		InfoCache[key] = info
	end
	return info
end

function Util.Tween(obj, goal, time, style, dir)
	if not obj then
		return nil
	end
	local tween = TweenService:Create(
		obj,
		getInfo(time or 0.25, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
		goal
	)
	tween:Play()
	return tween
end

-- ตั้งค่าทันทีหรือ tween ตามค่า animate
function Util.Apply(obj, goal, animate, time, style, dir)
	if animate then
		return Util.Tween(obj, goal, time, style, dir)
	end
	for k, v in pairs(goal) do
		obj[k] = v
	end
	return nil
end

-- ค้นหา EnumItem ตามชื่อแบบไม่ error (Roblox จะ error ถ้าชื่อไม่มีใน Enum)
function Util.EnumItem(enum, name)
	local ok, item = pcall(function()
		return enum[name]
	end)
	if ok then
		return item
	end
	return nil
end

local FontCache = {}
local FONT_FAMILY = "rbxasset://fonts/families/GothamSSm.json"

-- weight: Regular / Medium / SemiBold / Bold / Heavy
function Util.Font(weight)
	weight = weight or "Regular"
	local f = FontCache[weight]
	if not f then
		local w = Util.EnumItem(Enum.FontWeight, weight) or Enum.FontWeight.Regular
		f = Font.new(FONT_FAMILY, w, Enum.FontStyle.Normal)
		FontCache[weight] = f
	end
	return f
end

function Util.Mono()
	local f = FontCache.__mono
	if not f then
		local ok, made = pcall(function()
			return Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
		end)
		if ok and made then
			f = made
		else
			f = Font.fromEnum(Enum.Font.Code)
		end
		FontCache.__mono = f
	end
	return f
end

function Util.IsPress(input)
	local t = input.UserInputType
	return t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch
end

function Util.IsMove(input)
	local t = input.UserInputType
	return t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch
end

function Util.Pointer(input)
	return Vector2.new(input.Position.X, input.Position.Y)
end

--[[
	ติดตามการกด/ลากบน GuiObject (รองรับเมาส์ + ทัช)
	cb.Begin(pos, input)  cb.Move(pos, input)  cb.End()
]]
function Util.Track(obj, cb, maid)
	local active = false
	maid:Add(obj.InputBegan:Connect(function(input)
		if Util.IsPress(input) then
			active = true
			if cb.Begin then
				cb.Begin(Util.Pointer(input), input)
			end
		end
	end))
	maid:Add(UserInputService.InputChanged:Connect(function(input)
		if active and Util.IsMove(input) then
			if cb.Move then
				cb.Move(Util.Pointer(input), input)
			end
		end
	end))
	maid:Add(UserInputService.InputEnded:Connect(function(input)
		if active and Util.IsPress(input) then
			active = false
			if cb.End then
				cb.End()
			end
		end
	end))
	return function()
		return active
	end
end

-- ลาก target ด้วย handle (จำกัดไม่ให้หลุดจอ)
function Util.Draggable(handle, target, maid, canDrag)
	local dragging = false
	local startPointer = Vector2.new()
	local startPos = target.Position

	maid:Add(handle.InputBegan:Connect(function(input)
		if not Util.IsPress(input) then
			return
		end
		if canDrag and not canDrag() then
			return
		end
		dragging = true
		startPointer = Util.Pointer(input)
		startPos = target.Position
	end))

	maid:Add(UserInputService.InputChanged:Connect(function(input)
		if not dragging or not Util.IsMove(input) then
			return
		end
		local delta = Util.Pointer(input) - startPointer
		local ox = startPos.X.Offset + delta.X
		local oy = startPos.Y.Offset + delta.Y

		local parent = target.Parent
		if parent and parent.AbsoluteSize.X > 0 then
			local ps = parent.AbsoluteSize
			local size = target.AbsoluteSize
			local anchor = target.AnchorPoint
			local left = ps.X * startPos.X.Scale + ox - size.X * anchor.X
			local top = ps.Y * startPos.Y.Scale + oy - size.Y * anchor.Y
			local cl = Util.Clamp(left, -(size.X - 96), ps.X - 96)
			local ct = Util.Clamp(top, 0, ps.Y - 48)
			ox = ox + (cl - left)
			oy = oy + (ct - top)
		end

		target.Position = UDim2.new(startPos.X.Scale, ox, startPos.Y.Scale, oy)
	end))

	maid:Add(UserInputService.InputEnded:Connect(function(input)
		if dragging and Util.IsPress(input) then
			dragging = false
		end
	end))
end

local KeyAlias = {
	LeftShift = "LShift",
	RightShift = "RShift",
	LeftControl = "LCtrl",
	RightControl = "RCtrl",
	LeftAlt = "LAlt",
	RightAlt = "RAlt",
	Return = "Enter",
	Backspace = "Bksp",
	Escape = "Esc",
	Insert = "Ins",
	Delete = "Del",
	PageUp = "PgUp",
	PageDown = "PgDn",
	CapsLock = "Caps",
	Backquote = "`",
	Minus = "-",
	Equals = "=",
	LeftBracket = "[",
	RightBracket = "]",
	Semicolon = ";",
	Quote = "'",
	Comma = ",",
	Period = ".",
	Slash = "/",
	BackSlash = "\\",
	One = "1",
	Two = "2",
	Three = "3",
	Four = "4",
	Five = "5",
	Six = "6",
	Seven = "7",
	Eight = "8",
	Nine = "9",
	Zero = "0",
	MouseButton1 = "MB1",
	MouseButton2 = "MB2",
	MouseButton3 = "MB3",
}

function Util.KeyName(key)
	if key == nil then
		return "None"
	end
	local name
	if typeof(key) == "EnumItem" then
		name = key.Name
	else
		name = tostring(key)
	end
	if name == "Unknown" or name == "" or name == "None" then
		return "None"
	end
	return KeyAlias[name] or name
end

-- แปลงชื่อคีย์ (string) กลับเป็น Enum
function Util.ParseKey(name)
	if name == nil or name == "None" then
		return nil
	end
	if typeof(name) == "EnumItem" then
		return name
	end
	local kc = Util.EnumItem(Enum.KeyCode, name)
	if kc then
		return kc
	end
	local ut = Util.EnumItem(Enum.UserInputType, name)
	if ut then
		return ut
	end
	for full, short in pairs(KeyAlias) do
		if short == name then
			return Util.EnumItem(Enum.KeyCode, full) or Util.EnumItem(Enum.UserInputType, full)
		end
	end
	return nil
end

--// Signal -----------------------------------------------------------------
local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({ _list = {} }, Signal)
end

function Signal:Connect(fn)
	local conn = { Connected = true }
	local entry = { fn = fn, conn = conn }
	local signal = self
	table.insert(self._list, entry)
	function conn:Disconnect()
		if not self.Connected then
			return
		end
		self.Connected = false
		for i, e in ipairs(signal._list) do
			if e == entry then
				table.remove(signal._list, i)
				break
			end
		end
	end
	conn.disconnect = conn.Disconnect
	return conn
end

function Signal:Once(fn)
	local conn
	conn = self:Connect(function(...)
		conn:Disconnect()
		fn(...)
	end)
	return conn
end

function Signal:Fire(...)
	local snapshot = {}
	for i, e in ipairs(self._list) do
		snapshot[i] = e
	end
	for _, e in ipairs(snapshot) do
		if e.conn.Connected then
			Util.Fire(e.fn, ...)
		end
	end
end

function Signal:Destroy()
	for _, e in ipairs(self._list) do
		e.conn.Connected = false
	end
	self._list = {}
end

--// Maid (ตัวจัดการ cleanup) ----------------------------------------------
local Maid = {}
Maid.__index = Maid

function Maid.new()
	return setmetatable({ _items = {} }, Maid)
end

function Maid:Add(item)
	self._items[#self._items + 1] = item
	return item
end

function Maid:Clean()
	local items = self._items
	self._items = {}
	for i = #items, 1, -1 do
		local x = items[i]
		local kind = typeof(x)
		if kind == "RBXScriptConnection" then
			pcall(function()
				x:Disconnect()
			end)
		elseif kind == "Instance" then
			pcall(function()
				x:Destroy()
			end)
		elseif kind == "function" then
			pcall(x)
		elseif kind == "thread" then
			pcall(task.cancel, x)
		elseif kind == "table" then
			if type(x.Disconnect) == "function" then
				pcall(x.Disconnect, x)
			elseif type(x.Destroy) == "function" then
				pcall(x.Destroy, x)
			end
		end
	end
end
Maid.Destroy = Maid.Clean

--// Theme ------------------------------------------------------------------
--[[
	คีย์สีที่ใช้ทั้งระบบ
	Background  พื้นหน้าต่าง       Surface   พื้นเกาะ (sidebar / content)
	Elevated    การ์ด element      ElevatedHover  การ์ดตอน hover
	Input       ช่องกรอก / ราง     Overlay   เมนูลอย / popup / notification
	Stroke      สีเส้นขอบ          StrokeAlpha / StrokeStrong  ความโปร่งของเส้นขอบ
	Text / SubText / Muted         Accent / Accent2 (ไล่สี)   OnAccent
	Success / Warning / Danger     Scrim  สีฉากมืดของ dialog
	IslandAlpha  ความโปร่งของเกาะ  GlowAlpha  ความโปร่งของแสง aura
]]
local Theme = {}
Theme.Themes = {}
Theme.Order = {}
Theme.Overrides = {}
Theme.Name = "Midnight"
Theme.Colors = {}
Theme.Changed = Signal.new()
Theme._b = setmetatable({}, { __mode = "k" })
Theme._g = setmetatable({}, { __mode = "k" })
Theme._w = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local MidnightBase = {
	Background = rgb(10, 11, 20),
	Surface = rgb(17, 18, 31),
	Elevated = rgb(25, 27, 45),
	ElevatedHover = rgb(33, 36, 59),
	Input = rgb(14, 15, 27),
	Overlay = rgb(23, 25, 42),
	Stroke = rgb(255, 255, 255),
	StrokeAlpha = 0.92,
	StrokeStrong = 0.83,
	Text = rgb(240, 242, 255),
	SubText = rgb(160, 166, 195),
	Muted = rgb(98, 104, 140),
	Accent = rgb(124, 92, 255),
	Accent2 = rgb(53, 214, 255),
	OnAccent = rgb(255, 255, 255),
	Success = rgb(61, 220, 151),
	Warning = rgb(255, 184, 77),
	Danger = rgb(255, 92, 122),
	Scrim = rgb(4, 5, 12),
	IslandAlpha = 0.16,
	GlowAlpha = 0.965,
}

function Theme.Add(name, def)
	local full = {}
	for k, v in pairs(MidnightBase) do
		full[k] = v
	end
	for k, v in pairs(def or {}) do
		full[k] = v
	end
	if not Theme.Themes[name] then
		table.insert(Theme.Order, name)
	end
	Theme.Themes[name] = full
	return full
end

Theme.Add("Midnight", {})

Theme.Add("Nebula", {
	Background = rgb(14, 9, 22),
	Surface = rgb(23, 14, 35),
	Elevated = rgb(34, 22, 51),
	ElevatedHover = rgb(45, 30, 66),
	Input = rgb(18, 11, 29),
	Overlay = rgb(31, 20, 47),
	Text = rgb(251, 240, 255),
	SubText = rgb(188, 162, 208),
	Muted = rgb(122, 96, 142),
	Accent = rgb(255, 92, 190),
	Accent2 = rgb(255, 156, 92),
	Scrim = rgb(8, 3, 14),
})

Theme.Add("Ocean", {
	Background = rgb(7, 14, 25),
	Surface = rgb(12, 22, 37),
	Elevated = rgb(19, 34, 55),
	ElevatedHover = rgb(26, 45, 70),
	Input = rgb(9, 18, 31),
	Overlay = rgb(17, 30, 49),
	Text = rgb(234, 247, 255),
	SubText = rgb(142, 176, 202),
	Muted = rgb(84, 114, 142),
	Accent = rgb(45, 140, 255),
	Accent2 = rgb(41, 227, 193),
	Scrim = rgb(2, 8, 16),
})

Theme.Add("Emerald", {
	Background = rgb(7, 16, 14),
	Surface = rgb(12, 25, 22),
	Elevated = rgb(18, 38, 33),
	ElevatedHover = rgb(25, 50, 43),
	Input = rgb(9, 20, 18),
	Overlay = rgb(16, 34, 30),
	Text = rgb(232, 255, 246),
	SubText = rgb(142, 198, 178),
	Muted = rgb(84, 128, 112),
	Accent = rgb(46, 229, 157),
	Accent2 = rgb(168, 255, 92),
	OnAccent = rgb(4, 24, 16),
	Scrim = rgb(2, 10, 8),
})

Theme.Add("Ember", {
	Background = rgb(18, 11, 8),
	Surface = rgb(28, 18, 13),
	Elevated = rgb(42, 27, 19),
	ElevatedHover = rgb(55, 36, 26),
	Input = rgb(22, 14, 10),
	Overlay = rgb(38, 25, 18),
	Text = rgb(255, 244, 233),
	SubText = rgb(208, 176, 152),
	Muted = rgb(142, 110, 90),
	Accent = rgb(255, 107, 61),
	Accent2 = rgb(255, 193, 77),
	OnAccent = rgb(40, 14, 4),
	Scrim = rgb(10, 4, 2),
})

Theme.Add("Mono", {
	Background = rgb(10, 10, 12),
	Surface = rgb(18, 18, 21),
	Elevated = rgb(27, 27, 32),
	ElevatedHover = rgb(36, 36, 42),
	Input = rgb(14, 14, 17),
	Overlay = rgb(24, 24, 29),
	Text = rgb(244, 244, 248),
	SubText = rgb(160, 160, 172),
	Muted = rgb(100, 100, 112),
	Accent = rgb(236, 238, 248),
	Accent2 = rgb(150, 156, 184),
	OnAccent = rgb(14, 15, 24),
	Scrim = rgb(3, 3, 5),
})

Theme.Add("Daylight", {
	Background = rgb(226, 230, 244),
	Surface = rgb(244, 246, 252),
	Elevated = rgb(255, 255, 255),
	ElevatedHover = rgb(241, 243, 252),
	Input = rgb(233, 236, 247),
	Overlay = rgb(255, 255, 255),
	Stroke = rgb(28, 32, 70),
	StrokeAlpha = 0.9,
	StrokeStrong = 0.78,
	Text = rgb(24, 27, 48),
	SubText = rgb(92, 98, 130),
	Muted = rgb(142, 148, 176),
	Accent = rgb(106, 76, 255),
	Accent2 = rgb(43, 160, 255),
	Scrim = rgb(20, 22, 44),
	IslandAlpha = 0.04,
	GlowAlpha = 0.985,
})

function Theme.Build(name)
	local def = Theme.Themes[name] or Theme.Themes.Midnight
	local out = {}
	for k, v in pairs(def) do
		out[k] = v
	end
	for k, v in pairs(Theme.Overrides) do
		out[k] = v
	end
	return out
end

Theme.Colors = Theme.Build("Midnight")

function Theme.Resolve(key)
	local kind = type(key)
	if kind == "string" then
		return Theme.Colors[key]
	elseif kind == "function" then
		return key(Theme.Colors)
	end
	return key
end

-- ผูก property ของ instance กับคีย์สี  (map = { BackgroundColor3 = "Surface" })
function Theme.Bind(inst, map)
	local rec = Theme._b[inst]
	if not rec then
		rec = {}
		Theme._b[inst] = rec
	end
	for prop, key in pairs(map) do
		rec[prop] = key
		local value = Theme.Resolve(key)
		if value ~= nil then
			inst[prop] = value
		end
	end
	return inst
end

-- ล้าง binding ของ instance ทั้งต้น (เรียกตอนทำลายหน้าต่าง เพื่อไม่ให้ tween วัตถุที่ตายแล้ว)
function Theme.Purge(root)
	local list = root:GetDescendants()
	list[#list + 1] = root
	for _, d in ipairs(list) do
		Theme._b[d] = nil
		Theme._g[d] = nil
	end
end

function Theme.BindGradient(grad, a, b)
	Theme._g[grad] = { a = a, b = b }
	grad.Color = ColorSequence.new(Theme.Colors[a], Theme.Colors[b])
	return grad
end

-- ฟังก์ชันที่ถูกเรียกเมื่อเปลี่ยนธีม (สำหรับสถานะที่ผูกสีตรง ๆ ไม่ได้)
function Theme.Watch(fn)
	table.insert(Theme._w, fn)
	return function()
		for i, f in ipairs(Theme._w) do
			if f == fn then
				table.remove(Theme._w, i)
				break
			end
		end
	end
end

function Theme.Apply(name, instant)
	local def = Theme.Themes[name]
	if not def then
		return false
	end
	if name ~= Theme.Name then
		Theme.Overrides = {}
	end

	local prev = Theme.Colors
	Theme.Name = name
	Theme.Colors = Theme.Build(name)
	local colors = Theme.Colors

	local info = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	for inst, rec in pairs(Theme._b) do
		local goal = nil
		for prop, key in pairs(rec) do
			local value = Theme.Resolve(key)
			if value ~= nil then
				if instant then
					inst[prop] = value
				else
					goal = goal or {}
					goal[prop] = value
				end
			end
		end
		if goal then
			TweenService:Create(inst, info, goal):Play()
		end
	end

	if Theme._gconn then
		Theme._gconn:Disconnect()
		Theme._gconn = nil
	end
	local list = {}
	for g, rec in pairs(Theme._g) do
		list[#list + 1] = { g, rec }
	end
	local function setAll(t)
		for _, item in ipairs(list) do
			local g, rec = item[1], item[2]
			local a0 = prev[rec.a] or colors[rec.a]
			local b0 = prev[rec.b] or colors[rec.b]
			g.Color = ColorSequence.new(a0:Lerp(colors[rec.a], t), b0:Lerp(colors[rec.b], t))
		end
	end
	if instant or #list == 0 then
		setAll(1)
	else
		local t0 = os.clock()
		Theme._gconn = RunService.Heartbeat:Connect(function()
			local t = Util.Clamp((os.clock() - t0) / 0.35, 0, 1)
			setAll(1 - (1 - t) ^ 3)
			if t >= 1 and Theme._gconn then
				Theme._gconn:Disconnect()
				Theme._gconn = nil
			end
		end)
	end

	local watchers = {}
	for i, f in ipairs(Theme._w) do
		watchers[i] = f
	end
	for _, f in ipairs(watchers) do
		Util.Fire(f, name, instant)
	end
	Theme.Changed:Fire(name)
	return true
end

-- เปลี่ยนสีหลัก (ทับธีมปัจจุบัน)
function Theme.SetAccent(a, b)
	if a then
		Theme.Overrides.Accent = a
	end
	if b then
		Theme.Overrides.Accent2 = b
	end
	Theme.Apply(Theme.Name, false)
end

function Theme.ClearOverrides()
	Theme.Overrides = {}
	Theme.Apply(Theme.Name, false)
end

--// Icons ------------------------------------------------------------------
--[[
	ไอคอนวาดจาก Frame (ไม่ต้องพึ่ง asset) ใช้ได้ทันที:
	check x minus plus chevron-down/up/left/right arrow-right search maximize restore dots
	home sliders settings user eye target bolt shield folder star info alert palette code
	copy lock keyboard globe list grid flag trash download power play crown sun

	นอกจากนี้ยังรองรับ:
	  "rbxassetid://123" / 123 / "rbxthumb://..."  -> ภาพ
	  Atomic:RegisterIcon("name", "rbxassetid://123")  -> ลงทะเบียนชื่อเอง
	  ข้อความสั้น ๆ / emoji -> แสดงเป็นตัวอักษร
]]
local Icons = {}
Icons.Defs = {}
Icons.Custom = {}
Icons.Aliases = {
	cog = "settings",
	gear = "settings",
	tick = "check",
	close = "x",
	cross = "x",
	magnify = "search",
	person = "user",
	profile = "user",
	flash = "bolt",
	lightning = "bolt",
	zap = "bolt",
	crosshair = "target",
	aim = "target",
	visuals = "eye",
	view = "eye",
	world = "globe",
	misc = "dots",
	more = "dots",
	config = "folder",
	theme = "palette",
	colors = "palette",
	warning = "alert",
	copy2 = "copy",
	key = "keyboard",
	keybind = "keyboard",
	save = "download",
	delete = "trash",
	menu = "list",
	layout = "grid",
	vip = "crown",
	light = "sun",
}

local function poly(points, closed)
	local ops = {}
	for i = 1, #points - 1 do
		ops[#ops + 1] = { "l", points[i][1], points[i][2], points[i + 1][1], points[i + 1][2] }
	end
	if closed then
		local last = points[#points]
		local first = points[1]
		ops[#ops + 1] = { "l", last[1], last[2], first[1], first[2] }
	end
	return ops
end

local function join(...)
	local out = {}
	for _, list in ipairs({ ... }) do
		for _, op in ipairs(list) do
			out[#out + 1] = op
		end
	end
	return out
end

local D = Icons.Defs

D["check"] = poly({ { 0.22, 0.53 }, { 0.42, 0.73 }, { 0.79, 0.31 } })
D["x"] = { { "l", 0.28, 0.28, 0.72, 0.72 }, { "l", 0.72, 0.28, 0.28, 0.72 } }
D["minus"] = { { "l", 0.24, 0.5, 0.76, 0.5 } }
D["plus"] = { { "l", 0.24, 0.5, 0.76, 0.5 }, { "l", 0.5, 0.24, 0.5, 0.76 } }
D["chevron-down"] = poly({ { 0.27, 0.4 }, { 0.5, 0.63 }, { 0.73, 0.4 } })
D["chevron-up"] = poly({ { 0.27, 0.62 }, { 0.5, 0.39 }, { 0.73, 0.62 } })
D["chevron-right"] = poly({ { 0.4, 0.27 }, { 0.63, 0.5 }, { 0.4, 0.73 } })
D["chevron-left"] = poly({ { 0.6, 0.27 }, { 0.37, 0.5 }, { 0.6, 0.73 } })
D["arrow-right"] = join({ { "l", 0.2, 0.5, 0.8, 0.5 } }, poly({ { 0.56, 0.26 }, { 0.8, 0.5 }, { 0.56, 0.74 } }))
D["search"] = { { "c", 0.45, 0.45, 0.25 }, { "l", 0.64, 0.64, 0.82, 0.82 } }
D["maximize"] = { { "r", 0.2, 0.2, 0.6, 0.6, 0.12 } }
D["restore"] = join(
	poly({ { 0.36, 0.3 }, { 0.36, 0.2 }, { 0.8, 0.2 }, { 0.8, 0.64 }, { 0.7, 0.64 } }),
	{ { "r", 0.2, 0.34, 0.46, 0.46, 0.1 } }
)
D["dots"] = { { "d", 0.24, 0.5, 0.06 }, { "d", 0.5, 0.5, 0.06 }, { "d", 0.76, 0.5, 0.06 } }
D["home"] = join(
	poly({ { 0.14, 0.5 }, { 0.5, 0.18 }, { 0.86, 0.5 } }),
	poly({ { 0.25, 0.43 }, { 0.25, 0.82 }, { 0.75, 0.82 }, { 0.75, 0.43 } }),
	poly({ { 0.43, 0.82 }, { 0.43, 0.61 }, { 0.57, 0.61 }, { 0.57, 0.82 } })
)
D["sliders"] = {
	{ "l", 0.18, 0.3, 0.82, 0.3 },
	{ "l", 0.18, 0.5, 0.82, 0.5 },
	{ "l", 0.18, 0.7, 0.82, 0.7 },
	{ "d", 0.62, 0.3, 0.085 },
	{ "d", 0.34, 0.5, 0.085 },
	{ "d", 0.66, 0.7, 0.085 },
}

do
	local gear = { { "c", 0.5, 0.5, 0.3 }, { "c", 0.5, 0.5, 0.12 } }
	for k = 0, 7 do
		local a = math.rad(k * 45)
		gear[#gear + 1] = {
			"l",
			0.5 + math.cos(a) * 0.3,
			0.5 + math.sin(a) * 0.3,
			0.5 + math.cos(a) * 0.42,
			0.5 + math.sin(a) * 0.42,
		}
	end
	D["settings"] = gear

	local sun = { { "c", 0.5, 0.5, 0.17 } }
	for k = 0, 7 do
		local a = math.rad(k * 45)
		sun[#sun + 1] = {
			"l",
			0.5 + math.cos(a) * 0.29,
			0.5 + math.sin(a) * 0.29,
			0.5 + math.cos(a) * 0.4,
			0.5 + math.sin(a) * 0.4,
		}
	end
	D["sun"] = sun

	local star = {}
	for k = 0, 9 do
		local a = math.rad(-90 + k * 36)
		local r = (k % 2 == 0) and 0.41 or 0.18
		star[#star + 1] = { 0.5 + math.cos(a) * r, 0.53 + math.sin(a) * r }
	end
	D["star"] = poly(star, true)
end

do
	local user = { { "c", 0.5, 0.33, 0.16 }, { "c", 0.5, 0.98, 0.3 } }
	user.clip = true
	D["user"] = user
end

D["eye"] = { { "e", 0.5, 0.5, 0.8, 0.46 }, { "d", 0.5, 0.5, 0.12 } }
D["target"] = { { "c", 0.5, 0.5, 0.36 }, { "c", 0.5, 0.5, 0.17 }, { "d", 0.5, 0.5, 0.05 } }
D["bolt"] = poly({ { 0.56, 0.14 }, { 0.28, 0.55 }, { 0.48, 0.55 }, { 0.42, 0.86 }, { 0.72, 0.43 }, { 0.52, 0.43 } }, true)
D["shield"] = poly({ { 0.5, 0.14 }, { 0.8, 0.26 }, { 0.8, 0.5 }, { 0.5, 0.86 }, { 0.2, 0.5 }, { 0.2, 0.26 } }, true)
D["folder"] = poly({ { 0.14, 0.28 }, { 0.4, 0.28 }, { 0.48, 0.38 }, { 0.86, 0.38 }, { 0.86, 0.78 }, { 0.14, 0.78 } }, true)
D["info"] = { { "c", 0.5, 0.5, 0.38 }, { "l", 0.5, 0.46, 0.5, 0.7 }, { "d", 0.5, 0.31, 0.045 } }
D["alert"] = { { "c", 0.5, 0.5, 0.38 }, { "l", 0.5, 0.28, 0.5, 0.55 }, { "d", 0.5, 0.71, 0.045 } }
D["palette"] = {
	{ "c", 0.5, 0.5, 0.38 },
	{ "d", 0.36, 0.42, 0.055 },
	{ "d", 0.5, 0.31, 0.055 },
	{ "d", 0.65, 0.42, 0.055 },
	{ "d", 0.36, 0.6, 0.055 },
}
D["code"] = join(
	poly({ { 0.36, 0.3 }, { 0.16, 0.5 }, { 0.36, 0.7 } }),
	poly({ { 0.64, 0.3 }, { 0.84, 0.5 }, { 0.64, 0.7 } }),
	{ { "l", 0.56, 0.24, 0.44, 0.76 } }
)
D["copy"] = {
	{ "l", 0.18, 0.16, 0.62, 0.16 },
	{ "l", 0.18, 0.16, 0.18, 0.6 },
	{ "l", 0.18, 0.6, 0.38, 0.6 },
	{ "l", 0.62, 0.16, 0.62, 0.36 },
	{ "r", 0.38, 0.36, 0.44, 0.48, 0.08 },
}
D["lock"] = { { "r", 0.32, 0.14, 0.36, 0.44, 0.18 }, { "R", 0.24, 0.46, 0.52, 0.4, 0.09 } }
D["keyboard"] = {
	{ "r", 0.1, 0.26, 0.8, 0.48, 0.1 },
	{ "d", 0.3, 0.42, 0.04 },
	{ "d", 0.5, 0.42, 0.04 },
	{ "d", 0.7, 0.42, 0.04 },
	{ "l", 0.32, 0.6, 0.68, 0.6 },
}
D["globe"] = { { "c", 0.5, 0.5, 0.38 }, { "e", 0.5, 0.5, 0.22, 0.76 }, { "l", 0.12, 0.5, 0.88, 0.5 } }
D["list"] = {
	{ "l", 0.34, 0.3, 0.84, 0.3 },
	{ "l", 0.34, 0.5, 0.84, 0.5 },
	{ "l", 0.34, 0.7, 0.84, 0.7 },
	{ "d", 0.18, 0.3, 0.045 },
	{ "d", 0.18, 0.5, 0.045 },
	{ "d", 0.18, 0.7, 0.045 },
}
D["grid"] = {
	{ "r", 0.16, 0.16, 0.28, 0.28, 0.07 },
	{ "r", 0.56, 0.16, 0.28, 0.28, 0.07 },
	{ "r", 0.16, 0.56, 0.28, 0.28, 0.07 },
	{ "r", 0.56, 0.56, 0.28, 0.28, 0.07 },
}
D["flag"] = join(
	{ { "l", 0.26, 0.86, 0.26, 0.16 } },
	poly({ { 0.26, 0.2 }, { 0.78, 0.2 }, { 0.64, 0.38 }, { 0.78, 0.56 }, { 0.26, 0.56 } })
)
D["trash"] = {
	{ "r", 0.26, 0.3, 0.48, 0.54, 0.06 },
	{ "l", 0.18, 0.3, 0.82, 0.3 },
	{ "l", 0.4, 0.3, 0.4, 0.18 },
	{ "l", 0.4, 0.18, 0.6, 0.18 },
	{ "l", 0.6, 0.18, 0.6, 0.3 },
	{ "l", 0.42, 0.44, 0.42, 0.7 },
	{ "l", 0.58, 0.44, 0.58, 0.7 },
}
D["download"] = join(
	{ { "l", 0.5, 0.16, 0.5, 0.62 } },
	poly({ { 0.3, 0.44 }, { 0.5, 0.64 }, { 0.7, 0.44 } }),
	poly({ { 0.2, 0.7 }, { 0.2, 0.84 }, { 0.8, 0.84 }, { 0.8, 0.7 } })
)
D["power"] = { { "c", 0.5, 0.56, 0.3 }, { "l", 0.5, 0.12, 0.5, 0.48 } }
D["play"] = poly({ { 0.33, 0.2 }, { 0.8, 0.5 }, { 0.33, 0.8 } }, true)
D["crown"] = poly({ { 0.14, 0.78 }, { 0.18, 0.3 }, { 0.36, 0.5 }, { 0.5, 0.24 }, { 0.64, 0.5 }, { 0.82, 0.3 }, { 0.86, 0.78 } }, true)

--// Icon object ------------------------------------------------------------
local Icon = {}
Icon.__index = Icon

local function fullCorner(inst)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	c.Parent = inst
	return c
end

local function cornerPx(inst, px)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, math.max(0, px))
	c.Parent = inst
	return c
end

local function applyPart(part, color)
	local kind = part.kind
	if kind == "fill" then
		part.inst.BackgroundColor3 = color
	elseif kind == "stroke" then
		part.stroke.Color = color
	elseif kind == "image" then
		part.inst.ImageColor3 = color
	elseif kind == "text" then
		part.inst.TextColor3 = color
	end
end

function Icon:SetColor(color)
	self._color = color
	for _, part in ipairs(self._parts) do
		applyPart(part, color)
	end
end

function Icon:TweenColor(color, time)
	self._color = color
	for _, part in ipairs(self._parts) do
		local kind = part.kind
		if kind == "fill" then
			Util.Tween(part.inst, { BackgroundColor3 = color }, time or 0.2)
		elseif kind == "stroke" then
			Util.Tween(part.stroke, { Color = color }, time or 0.2)
		elseif kind == "image" then
			Util.Tween(part.inst, { ImageColor3 = color }, time or 0.2)
		elseif kind == "text" then
			Util.Tween(part.inst, { TextColor3 = color }, time or 0.2)
		end
	end
end

function Icon:SetTransparency(alpha, animate, time)
	for _, part in ipairs(self._parts) do
		local kind = part.kind
		local obj, prop
		if kind == "fill" then
			obj, prop = part.inst, "BackgroundTransparency"
		elseif kind == "stroke" then
			obj, prop = part.stroke, "Transparency"
		elseif kind == "image" then
			obj, prop = part.inst, "ImageTransparency"
		elseif kind == "text" then
			obj, prop = part.inst, "TextTransparency"
		end
		if obj then
			if animate then
				Util.Tween(obj, { [prop] = alpha }, time or 0.2)
			else
				obj[prop] = alpha
			end
		end
	end
end

-- ผูกสีไอคอนกับคีย์ธีม (เปลี่ยนธีมแล้วสีตามอัตโนมัติ)
function Icon:Bind(key)
	for _, part in ipairs(self._parts) do
		local kind = part.kind
		if kind == "fill" then
			Theme.Bind(part.inst, { BackgroundColor3 = key })
		elseif kind == "stroke" then
			Theme.Bind(part.stroke, { Color = key })
		elseif kind == "image" then
			Theme.Bind(part.inst, { ImageColor3 = key })
		elseif kind == "text" then
			Theme.Bind(part.inst, { TextColor3 = key })
		end
	end
	return self
end

function Icon:Destroy()
	if self.Root then
		self.Root:Destroy()
	end
end

local function rnd(v)
	return math.floor(v + 0.5)
end

local function drawOps(icon, ops, S, color)
	-- Offset ของ UDim เป็นจำนวนเต็ม จึงปัดค่าทุกอย่างให้เป็น px เต็ม
	local t = 1
	if S >= 25 then
		t = 3
	elseif S >= 13 then
		t = 2
	end
	local root = Instance.new("Frame")
	root.Name = "Icon"
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.Size = UDim2.fromOffset(S, S)
	if ops.clip then
		root.ClipsDescendants = true
	end
	icon.Root = root
	local parts = icon._parts

	for _, op in ipairs(ops) do
		local kind = op[1]
		if kind == "l" then
			local x1, y1, x2, y2 = op[2] * S, op[3] * S, op[4] * S, op[5] * S
			local dx, dy = x2 - x1, y2 - y1
			local len = math.sqrt(dx * dx + dy * dy)
			local f = Instance.new("Frame")
			f.BorderSizePixel = 0
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			f.Position = UDim2.fromOffset(rnd((x1 + x2) / 2), rnd((y1 + y2) / 2))
			f.Size = UDim2.fromOffset(rnd(len), t)
			f.Rotation = math.deg(atan2(dy, dx))
			f.BackgroundColor3 = color
			fullCorner(f)
			f.Parent = root
			parts[#parts + 1] = { kind = "fill", inst = f }
		elseif kind == "d" then
			local r = op[4] * S
			local f = Instance.new("Frame")
			f.BorderSizePixel = 0
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			f.Position = UDim2.fromOffset(rnd(op[2] * S), rnd(op[3] * S))
			f.Size = UDim2.fromOffset(math.max(2, rnd(r * 2)), math.max(2, rnd(r * 2)))
			f.BackgroundColor3 = color
			fullCorner(f)
			f.Parent = root
			parts[#parts + 1] = { kind = "fill", inst = f }
		elseif kind == "R" then
			local f = Instance.new("Frame")
			f.BorderSizePixel = 0
			f.Position = UDim2.fromOffset(rnd(op[2] * S), rnd(op[3] * S))
			f.Size = UDim2.fromOffset(rnd(op[4] * S), rnd(op[5] * S))
			f.BackgroundColor3 = color
			cornerPx(f, rnd((op[6] or 0) * S))
			f.Parent = root
			parts[#parts + 1] = { kind = "fill", inst = f }
		else
			-- รูปทรงเส้นขอบ: c = วงกลม, e = วงรี, r = สี่เหลี่ยมมน
			local f = Instance.new("Frame")
			f.BorderSizePixel = 0
			f.BackgroundTransparency = 1
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			if kind == "c" then
				local d = math.max(2, rnd(op[4] * S * 2 - t))
				f.Position = UDim2.fromOffset(rnd(op[2] * S), rnd(op[3] * S))
				f.Size = UDim2.fromOffset(d, d)
				fullCorner(f)
			elseif kind == "e" then
				f.Position = UDim2.fromOffset(rnd(op[2] * S), rnd(op[3] * S))
				f.Size = UDim2.fromOffset(math.max(2, rnd(op[4] * S - t)), math.max(2, rnd(op[5] * S - t)))
				fullCorner(f)
			else
				f.Position = UDim2.fromOffset(rnd((op[2] + op[4] / 2) * S), rnd((op[3] + op[5] / 2) * S))
				f.Size = UDim2.fromOffset(math.max(2, rnd(op[4] * S - t)), math.max(2, rnd(op[5] * S - t)))
				cornerPx(f, rnd((op[6] or 0) * S - t / 2))
			end
			local stroke = Instance.new("UIStroke")
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Thickness = t
			stroke.Color = color
			stroke.Parent = f
			f.Parent = root
			parts[#parts + 1] = { kind = "stroke", inst = f, stroke = stroke }
		end
	end
end

local function normalize(name)
	name = string.lower(name)
	name = name:gsub("_", "-")
	name = name:gsub("%s+", "-")
	return name
end

local function isImageString(s)
	return s:find("rbxasset", 1, true) ~= nil
		or s:find("rbxthumb", 1, true) ~= nil
		or s:find("rbxgameasset", 1, true) ~= nil
		or s:match("^%d+$") ~= nil
end

-- สร้างไอคอน: คืน object ที่มี .Root (GuiObject) และเมธอด SetColor / TweenColor / Bind
function Icons.Create(spec, S, color)
	if spec == nil or spec == false or spec == "" then
		return nil
	end
	S = S or 18
	color = color or Color3.new(1, 1, 1)
	local icon = setmetatable({ _parts = {}, Size = S, _color = color }, Icon)

	if type(spec) == "number" then
		spec = "rbxassetid://" .. tostring(spec)
	end

	local function makeImage(image, rectOffset, rectSize)
		local img = Instance.new("ImageLabel")
		img.Name = "Icon"
		img.BackgroundTransparency = 1
		img.BorderSizePixel = 0
		img.Size = UDim2.fromOffset(S, S)
		img.Image = image
		img.ImageColor3 = color
		if rectOffset then
			img.ImageRectOffset = rectOffset
		end
		if rectSize then
			img.ImageRectSize = rectSize
		end
		icon.Root = img
		icon._parts[1] = { kind = "image", inst = img }
	end

	if type(spec) == "table" then
		makeImage(spec.Image or spec[1] or "", spec.RectOffset, spec.RectSize)
		return icon
	end

	spec = tostring(spec)
	local key = normalize(spec)
	key = Icons.Aliases[key] or key

	local custom = Icons.Custom[key]
	if custom then
		if type(custom) == "table" then
			makeImage(custom.Image or custom[1] or "", custom.RectOffset, custom.RectSize)
		else
			makeImage(tostring(custom))
		end
		return icon
	end

	local ops = Icons.Defs[key]
	if ops then
		drawOps(icon, ops, S, color)
		return icon
	end

	if isImageString(spec) then
		if spec:match("^%d+$") then
			spec = "rbxassetid://" .. spec
		end
		makeImage(spec)
		return icon
	end

	-- fallback: ตัวอักษร / emoji
	local text = spec
	if #spec > 4 then
		local ok, first = pcall(function()
			return utf8.char(utf8.codepoint(spec, 1))
		end)
		text = ok and first or spec:sub(1, 1)
	end
	local label = Instance.new("TextLabel")
	label.Name = "Icon"
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Size = UDim2.fromOffset(S, S)
	label.Text = string.upper(text)
	label.TextSize = math.max(8, math.floor(S * 0.82))
	label.FontFace = Util.Font("Bold")
	label.TextColor3 = color
	icon.Root = label
	icon._parts[1] = { kind = "text", inst = label }
	return icon
end

function Icons.Register(name, spec)
	Icons.Custom[normalize(name)] = spec
end

function Icons.Has(name)
	local key = normalize(tostring(name))
	key = Icons.Aliases[key] or key
	return Icons.Defs[key] ~= nil or Icons.Custom[key] ~= nil
end

--// UI builders -------------------------------------------------------------
local UI = {}
UI.White = Color3.new(1, 1, 1)

local ClassDefaults = {
	Frame = { BorderSizePixel = 0 },
	CanvasGroup = { BorderSizePixel = 0 },
	TextLabel = { BorderSizePixel = 0, BackgroundTransparency = 1 },
	TextButton = { BorderSizePixel = 0, BackgroundTransparency = 1, AutoButtonColor = false, Text = "" },
	TextBox = { BorderSizePixel = 0, BackgroundTransparency = 1, ClearTextOnFocus = false, Text = "" },
	ImageLabel = { BorderSizePixel = 0, BackgroundTransparency = 1 },
	ImageButton = { BorderSizePixel = 0, BackgroundTransparency = 1, AutoButtonColor = false },
	ScrollingFrame = {
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		ScrollBarThickness = 3,
		ScrollBarImageTransparency = 0.45,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		VerticalScrollBarInset = Enum.ScrollBarInset.None,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
	},
}

function UI.Corner(inst, r)
	local c = Instance.new("UICorner")
	if r == "full" then
		c.CornerRadius = UDim.new(1, 0)
	else
		c.CornerRadius = UDim.new(0, r)
	end
	c.Parent = inst
	return c
end

function UI.Stroke(inst, spec)
	if spec == true then
		spec = {}
	end
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.Thickness = spec.Thickness or 1
	local ck = spec.Color or "Stroke"
	local ak = spec.Alpha or "StrokeAlpha"
	if type(ck) == "string" then
		Theme.Bind(s, { Color = ck })
	else
		s.Color = ck
	end
	if type(ak) == "string" then
		Theme.Bind(s, { Transparency = ak })
	else
		s.Transparency = ak
	end
	s.Parent = inst
	return s
end

function UI.Pad(inst, p)
	local pad = Instance.new("UIPadding")
	local l, r, t, b
	if type(p) == "number" then
		l, r, t, b = p, p, p, p
	else
		l, r, t, b = p[1] or 0, p[2] or 0, p[3] or 0, p[4] or 0
	end
	pad.PaddingLeft = UDim.new(0, l)
	pad.PaddingRight = UDim.new(0, r)
	pad.PaddingTop = UDim.new(0, t)
	pad.PaddingBottom = UDim.new(0, b)
	pad.Parent = inst
	return pad
end

function UI.List(inst, s)
	local l = Instance.new("UIListLayout")
	l.SortOrder = Enum.SortOrder.LayoutOrder
	if s.Dir == "H" then
		l.FillDirection = Enum.FillDirection.Horizontal
	else
		l.FillDirection = Enum.FillDirection.Vertical
	end
	l.Padding = UDim.new(0, s.Gap or 0)
	if s.H then
		l.HorizontalAlignment = Util.EnumItem(Enum.HorizontalAlignment, s.H) or Enum.HorizontalAlignment.Left
	end
	if s.V then
		l.VerticalAlignment = Util.EnumItem(Enum.VerticalAlignment, s.V) or Enum.VerticalAlignment.Top
	end
	l.Parent = inst
	return l
end

function UI.Grad(inst, spec)
	local g = Instance.new("UIGradient")
	g.Rotation = spec.Rotation or 0
	Theme.BindGradient(g, spec.A or "Accent", spec.B or "Accent2")
	g.Parent = inst
	return g
end

local function bindOrSet(inst, prop, v)
	if type(v) == "string" then
		Theme.Bind(inst, { [prop] = v })
	elseif v ~= nil then
		inst[prop] = v
	end
end

--[[
	UI.Make(class, props)
	คีย์พิเศษ:
	  Color / Alpha            BackgroundColor3 / BackgroundTransparency (ใส่ชื่อคีย์ธีมเป็น string ได้)
	  TextColor / TextAlpha    TextColor3 / TextTransparency
	  ImageColor / ImageAlpha  ImageColor3 / ImageTransparency
	  Weight                   น้ำหนักฟอนต์ Gotham
	  Radius                   UICorner (ตัวเลข px หรือ "full")
	  Stroke                   UIStroke  { Color, Alpha, Thickness }
	  Pad                      UIPadding (ตัวเลข หรือ {L, R, T, B})
	  List                     UIListLayout { Dir = "V"|"H", Gap, H, V }
	  Grad                     UIGradient ผูกกับ Accent -> Accent2
	  Children                 รายการลูก
]]
function UI.Make(class, p)
	p = p or {}
	local inst = Instance.new(class)

	local defaults = ClassDefaults[class]
	if defaults then
		for k, v in pairs(defaults) do
			inst[k] = v
		end
	end
	if class == "TextLabel" or class == "TextButton" or class == "TextBox" then
		inst.FontFace = Util.Font("Regular")
		inst.TextSize = 13
	end
	if p.Grad and p.Color == nil then
		inst.BackgroundColor3 = UI.White
	end

	for k, v in pairs(p) do
		if k == "Color" then
			bindOrSet(inst, "BackgroundColor3", v)
		elseif k == "Alpha" then
			bindOrSet(inst, "BackgroundTransparency", v)
		elseif k == "TextColor" then
			bindOrSet(inst, "TextColor3", v)
		elseif k == "TextAlpha" then
			bindOrSet(inst, "TextTransparency", v)
		elseif k == "ImageColor" then
			bindOrSet(inst, "ImageColor3", v)
		elseif k == "ImageAlpha" then
			bindOrSet(inst, "ImageTransparency", v)
		elseif k == "PlaceholderColor" then
			bindOrSet(inst, "PlaceholderColor3", v)
		elseif k == "Weight" then
			inst.FontFace = Util.Font(v)
		elseif k == "Radius" or k == "Stroke" or k == "Pad" or k == "List" or k == "Grad" or k == "Parent" or k == "Children" then
			-- จัดการด้านล่าง
		else
			inst[k] = v
		end
	end

	if p.Radius ~= nil and p.Radius ~= 0 then
		UI.Corner(inst, p.Radius)
	end
	if p.Stroke then
		UI.Stroke(inst, p.Stroke)
	end
	if p.Pad then
		UI.Pad(inst, p.Pad)
	end
	if p.List then
		UI.List(inst, p.List)
	end
	if p.Grad then
		UI.Grad(inst, p.Grad)
	end
	if p.Children then
		for _, child in ipairs(p.Children) do
			child.Parent = inst
		end
	end
	if p.Parent then
		inst.Parent = p.Parent
	end
	return inst
end

function UI.Text(parent, text, size, weight, colorKey, extra)
	local p = {
		Parent = parent,
		Text = text,
		TextSize = size,
		Weight = weight or "Regular",
		TextColor = colorKey or "Text",
		TextXAlignment = Enum.TextXAlignment.Left,
	}
	if extra then
		for k, v in pairs(extra) do
			p[k] = v
		end
	end
	return UI.Make("TextLabel", p)
end

-- คลื่นกดแบบ ripple (px, py = พิกัดภายใน layer)
function UI.Ripple(layer, px, py)
	local abs = layer.AbsoluteSize
	local size = math.floor(math.max(abs.X, abs.Y, 40) * 2.4)
	local dot = UI.Make("Frame", {
		Parent = layer,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(math.floor(px), math.floor(py)),
		Size = UDim2.fromOffset(0, 0),
		Color = "Text",
		Alpha = 0.86,
		Radius = "full",
	})
	Util.Tween(
		dot,
		{ Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 },
		0.6,
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.Out
	)
	task.delay(0.65, function()
		dot:Destroy()
	end)
end

-- ไฮไลต์การ์ดสั้น ๆ (ใช้ตอนกระโดดจากการค้นหา)
function UI.Pulse(card)
	local stroke = card.Stroke
	if not stroke then
		return
	end
	local c = Theme.Colors
	Util.Tween(stroke, { Color = c.Accent, Transparency = 0.1, Thickness = 2 }, 0.25)
	task.delay(0.9, function()
		if stroke.Parent then
			local now = Theme.Colors
			Util.Tween(stroke, { Color = now.Stroke, Transparency = now.StrokeAlpha, Thickness = 1 }, 0.5)
		end
	end)
end

--[[
	ปุ่มแบบ pill: Style = Default | Primary | Danger | Ghost
	o: Text, Icon, Style, Callback, Height, Width, LayoutOrder
	คืน { Root, Label, SetText }
]]
function UI.PillButton(parent, o, maid)
	local style = o.Style or "Default"
	local h = o.Height or 30
	local root = UI.Make("Frame", {
		Name = "Button",
		Parent = parent,
		Size = UDim2.new(0, o.Width or 0, 0, h),
		AutomaticSize = o.Width and Enum.AutomaticSize.None or Enum.AutomaticSize.X,
		LayoutOrder = o.LayoutOrder or 0,
		Radius = 8,
	})

	local labelColor = "Text"
	if style == "Primary" then
		root.BackgroundColor3 = UI.White
		UI.Grad(root, { Rotation = 20 })
		labelColor = "OnAccent"
	elseif style == "Danger" then
		Theme.Bind(root, {
			BackgroundColor3 = "Danger",
			BackgroundTransparency = function()
				return 0.86
			end,
		})
		UI.Stroke(root, { Color = "Danger", Alpha = 0.6 })
		labelColor = "Danger"
	elseif style == "Ghost" then
		root.BackgroundTransparency = 1
		labelColor = "SubText"
	else
		Theme.Bind(root, { BackgroundColor3 = "Input" })
		UI.Stroke(root, {})
	end

	local tint = UI.Make("Frame", {
		Name = "Tint",
		Parent = root,
		Size = UDim2.fromScale(1, 1),
		Color = "Text",
		Alpha = 1,
		Radius = 8,
	})

	local row = UI.Make("Frame", {
		Name = "Row",
		Parent = root,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Pad = { 14, 14, 0, 0 },
		List = { Dir = "H", Gap = 7, H = "Center", V = "Center" },
	})

	local icon = nil
	if o.Icon then
		icon = Icons.Create(o.Icon, 15, Theme.Colors[labelColor])
		if icon then
			icon:Bind(labelColor)
			icon.Root.LayoutOrder = 1
			icon.Root.Parent = row
		end
	end

	local label = UI.Make("TextLabel", {
		Name = "Label",
		Parent = row,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = o.Text or "",
		TextSize = 13,
		Weight = "SemiBold",
		TextColor = labelColor,
		LayoutOrder = 2,
	})

	local hit = UI.Make("TextButton", {
		Name = "Hit",
		Parent = root,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 5,
	})

	local obj = { Root = root, Label = label, Hit = hit }

	function obj:SetText(text)
		label.Text = text
	end

	local hovering = false
	maid:Add(hit.MouseEnter:Connect(function()
		hovering = true
		Util.Tween(tint, { BackgroundTransparency = 0.93 }, 0.15)
	end))
	maid:Add(hit.MouseLeave:Connect(function()
		hovering = false
		Util.Tween(tint, { BackgroundTransparency = 1 }, 0.2)
	end))
	maid:Add(hit.MouseButton1Down:Connect(function()
		Util.Tween(tint, { BackgroundTransparency = 0.86 }, 0.08)
	end))
	maid:Add(hit.InputEnded:Connect(function(input)
		if Util.IsPress(input) then
			Util.Tween(tint, { BackgroundTransparency = hovering and 0.93 or 1 }, 0.15)
		end
	end))
	maid:Add(hit.MouseButton1Click:Connect(function()
		Util.Fire(o.Callback)
	end))

	return obj
end

--[[
	ปุ่มไอคอนสี่เหลี่ยมมน (ปุ่มควบคุมหน้าต่าง ฯลฯ)
	คืน { Root, Icon, SetIcon }
]]
function UI.IconButton(parent, iconName, size, maid, o)
	o = o or {}
	local root = UI.Make("TextButton", {
		Name = "IconButton",
		Parent = parent,
		Size = UDim2.fromOffset(size, size),
		Color = o.HoverColor or "Elevated",
		Alpha = 1,
		Radius = 8,
		LayoutOrder = o.LayoutOrder or 0,
	})
	local icon = Icons.Create(iconName, o.IconSize or 16, Theme.Colors.SubText)
	icon:Bind("SubText")
	icon.Root.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Root.Position = UDim2.fromScale(0.5, 0.5)
	icon.Root.Parent = root

	local obj = { Root = root, Icon = icon }

	function obj:SetIcon(name)
		local old = self.Icon
		local new = Icons.Create(name, o.IconSize or 16, old._color)
		if new then
			new.Root.AnchorPoint = Vector2.new(0.5, 0.5)
			new.Root.Position = UDim2.fromScale(0.5, 0.5)
			new.Root.Parent = root
			old:Destroy()
			self.Icon = new
		end
	end

	local hoverIcon = o.HoverIconColor or "Text"
	maid:Add(root.MouseEnter:Connect(function()
		Util.Tween(root, { BackgroundTransparency = 0.25 }, 0.15)
		obj.Icon:TweenColor(Theme.Colors[hoverIcon], 0.15)
	end))
	maid:Add(root.MouseLeave:Connect(function()
		Util.Tween(root, { BackgroundTransparency = 1 }, 0.2)
		obj.Icon:TweenColor(Theme.Colors.SubText, 0.2)
	end))
	maid:Add(root.MouseButton1Click:Connect(function()
		Util.Fire(o.Callback)
	end))

	return obj
end

--// Card (กรอบพื้นฐานของ element ทุกตัว) ---------------------------------------
local Card = {}
Card.__index = Card

--[[
	UI.Card(host, o)
	o: Title, Desc, Icon, RightWidth, RightHeight, RichText, Style, MinHeight
	host: { Window, Parent, _Next() }
]]
function UI.Card(host, o)
	o = o or {}
	local W = host.Window
	local maid = W._maid
	local gap = 12
	local rw = o.RightWidth or 0
	local hasIcon = o.Icon ~= nil and o.Icon ~= false
	local style = o.Style or "Default"

	local rootProps = {
		Name = "Card",
		Parent = host.Parent,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = host:_Next(),
		Radius = 10,
	}
	local titleColor, descColor, descAlpha = "Text", "SubText", 0
	if style == "Primary" then
		rootProps.Color = UI.White
		rootProps.Grad = { Rotation = 12 }
		titleColor, descColor, descAlpha = "OnAccent", "OnAccent", 0.25
	elseif style == "Danger" then
		rootProps.Color = "Danger"
		rootProps.Alpha = 0.88
		rootProps.Stroke = { Color = "Danger", Alpha = 0.6 }
		titleColor, descColor = "Danger", "Danger"
		descAlpha = 0.25
	else
		rootProps.Color = o.Color or "Elevated"
		rootProps.Stroke = {}
	end
	local root = UI.Make("Frame", rootProps)

	local minSize = Instance.new("UISizeConstraint")
	minSize.MinSize = Vector2.new(0, o.MinHeight or 46)
	minSize.Parent = root

	local ripple = UI.Make("Frame", {
		Name = "Ripple",
		Parent = root,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 1,
	})
	local tint = UI.Make("Frame", {
		Name = "Tint",
		Parent = ripple,
		Size = UDim2.fromScale(1, 1),
		Color = "Text",
		Alpha = 1,
		Radius = 10,
	})

	local content = UI.Make("Frame", {
		Name = "Content",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 3,
		Pad = { 14, 14, 11, 11 },
		List = { Dir = "V", Gap = 10 },
	})
	local row = UI.Make("Frame", {
		Name = "Row",
		Parent = content,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		List = { Dir = "H", Gap = gap, V = "Center" },
	})

	local iconObj = nil
	if hasIcon then
		local box = UI.Make("Frame", {
			Name = "IconBox",
			Parent = row,
			Size = UDim2.fromOffset(30, 30),
			Color = "Input",
			Radius = 8,
			LayoutOrder = 1,
			Stroke = {},
		})
		iconObj = Icons.Create(o.Icon, 16, Theme.Colors.Accent)
		if iconObj then
			iconObj:Bind("Accent")
			iconObj.Root.AnchorPoint = Vector2.new(0.5, 0.5)
			iconObj.Root.Position = UDim2.fromScale(0.5, 0.5)
			iconObj.Root.Parent = box
		end
	end

	local reserved = 0
	if hasIcon then
		reserved = reserved + 30 + gap
	end
	if rw > 0 then
		reserved = reserved + rw + gap
	end

	local left = UI.Make("Frame", {
		Name = "Left",
		Parent = row,
		Size = UDim2.new(1, -reserved, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		List = { Dir = "V", Gap = 2 },
	})
	local titleText = o.Title or ""
	local descText = o.Desc or ""
	local title = UI.Make("TextLabel", {
		Name = "Title",
		Parent = left,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = titleText,
		TextSize = 14,
		Weight = "SemiBold",
		TextColor = titleColor,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		RichText = o.RichText == true,
		LayoutOrder = 1,
		Visible = titleText ~= "",
	})
	local desc = UI.Make("TextLabel", {
		Name = "Desc",
		Parent = left,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = descText,
		TextSize = 12,
		Weight = "Regular",
		TextColor = descColor,
		TextAlpha = descAlpha,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		RichText = o.RichText == true,
		LayoutOrder = 2,
		Visible = descText ~= "",
	})

	local right = nil
	if rw > 0 then
		right = UI.Make("Frame", {
			Name = "Right",
			Parent = row,
			Size = UDim2.fromOffset(rw, o.RightHeight or 28),
			BackgroundTransparency = 1,
			LayoutOrder = 3,
		})
	end

	local card = setmetatable({
		Root = root,
		Ripple = ripple,
		Tint = tint,
		Content = content,
		Row = row,
		Left = left,
		TitleLabel = title,
		DescLabel = desc,
		Right = right,
		Icon = iconObj,
		Stroke = root:FindFirstChildOfClass("UIStroke"),
		Style = style,
		Window = W,
		_maid = maid,
	}, Card)

	-- hover
	maid:Add(root.MouseEnter:Connect(function()
		card:SetHover(true)
	end))
	maid:Add(root.MouseLeave:Connect(function()
		card:SetHover(false)
	end))

	return card
end

function Card:SetHover(state)
	if self.Locked then
		return
	end
	Util.Tween(self.Tint, { BackgroundTransparency = state and 0.955 or 1 }, 0.18)
	if self.Stroke and self.Style ~= "Primary" then
		local c = Theme.Colors
		Util.Tween(self.Stroke, { Transparency = state and c.StrokeStrong or c.StrokeAlpha }, 0.18)
	end
end

function Card:SetTitle(text)
	self.TitleLabel.Text = text or ""
	self.TitleLabel.Visible = (text or "") ~= ""
end

function Card:SetDesc(text)
	self.DescLabel.Text = text or ""
	self.DescLabel.Visible = (text or "") ~= ""
end

-- พื้นที่เสริมใต้แถวหลัก (เช่น ราง slider, ช่องกรอกหลายบรรทัด)
function Card:Extra(height)
	if self._extra then
		return self._extra
	end
	local extra = UI.Make("Frame", {
		Name = "Extra",
		Parent = self.Content,
		Size = UDim2.new(1, 0, 0, height or 0),
		AutomaticSize = height and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
	})
	self._extra = extra
	return extra
end

-- ปุ่มโปร่งใสคลุมทั้งการ์ด (คลิกได้ทั้งใบ) อยู่ใต้ content
function Card:AddHit(onClick)
	if self.Hit then
		return self.Hit
	end
	local hit = UI.Make("TextButton", {
		Name = "Hit",
		Parent = self.Root,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
	})
	local root = self.Root
	local maid = self._maid
	maid:Add(hit.InputBegan:Connect(function(input)
		if self.Locked then
			return
		end
		if Util.IsPress(input) then
			local p = Util.Pointer(input)
			local abs = root.AbsolutePosition
			UI.Ripple(self.Ripple, p.X - abs.X, p.Y - abs.Y)
			Util.Tween(self.Tint, { BackgroundTransparency = 0.92 }, 0.08)
		end
	end))
	maid:Add(hit.InputEnded:Connect(function(input)
		if Util.IsPress(input) then
			Util.Tween(self.Tint, { BackgroundTransparency = 0.955 }, 0.15)
		end
	end))
	if onClick then
		maid:Add(hit.MouseButton1Click:Connect(function()
			if not self.Locked then
				onClick()
			end
		end))
	end
	self.Hit = hit
	return hit
end

function Card:Lock(message)
	self.Locked = true
	if not self._lock then
		local layer = UI.Make("TextButton", {
			Name = "Lock",
			Parent = self.Root,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 6,
			Color = "Background",
			Alpha = 0.4,
			Radius = 10,
		})
		local icon = Icons.Create("lock", 16, Theme.Colors.SubText)
		icon:Bind("SubText")
		icon.Root.AnchorPoint = Vector2.new(1, 0.5)
		icon.Root.Position = UDim2.new(1, -14, 0.5, 0)
		icon.Root.Parent = layer
		self._lock = layer
		self._lockText = message
		self.Window._maid:Add(layer.MouseButton1Click:Connect(function()
			if self._lockText then
				Atomic:Notify({ Title = "Locked", Content = self._lockText, Type = "warning", Duration = 3 })
			end
		end))
	end
	self._lockText = message or self._lockText
	self._lock.Visible = true
end

function Card:Unlock()
	self.Locked = false
	if self._lock then
		self._lock.Visible = false
	end
end

--// Element base -----------------------------------------------------------
local ElementBase = {}
ElementBase.__index = ElementBase

function ElementBase:SetTitle(text)
	self.Card:SetTitle(text)
	if self._entry then
		self._entry.Title = text
	end
end

function ElementBase:SetDesc(text)
	self.Card:SetDesc(text)
	if self._entry then
		self._entry.Desc = text
	end
end

function ElementBase:SetVisible(v)
	self.Card.Root.Visible = v and true or false
end

function ElementBase:Lock(message)
	self.Card:Lock(message)
end

function ElementBase:Unlock()
	self.Card:Unlock()
end

function ElementBase:OnChanged(fn)
	return self.Changed:Connect(fn)
end

function ElementBase:Destroy()
	self._destroyed = true
	if self.Flag and self.Window.Flags[self.Flag] == self then
		self.Window.Flags[self.Flag] = nil
	end
	if self._entry then
		self.Window:_RemoveEntry(self._entry)
	end
	if self._cleanup then
		self._cleanup()
	end
	self.Card.Root:Destroy()
end

-- ตกแต่งท้าย: flag, tooltip, lock, entry สำหรับค้นหา
function UI.Finish(host, el, o)
	local W = host.Window
	el.Window = W
	el.Host = host
	el.Changed = el.Changed or Signal.new()
	if o.Flag then
		el.Flag = o.Flag
		W.Flags[o.Flag] = el
	end
	if o.Locked then
		el:Lock(o.LockedText)
	end
	if o.Tooltip then
		W:_AttachTooltip(el.Card.Root, o.Tooltip)
	end
	if o.Visible == false then
		el:SetVisible(false)
	end
	W:_AddEntry(host, el, o)
	return el
end

local Elements = {}

--// Elements A --------------------------------------------------------------
-- ทุก builder รับ (host, o)  host = Tab หรือ Section (มี Window, Parent, _Next)

local function initialFire(o, el, value)
	if o.NoInit then
		return
	end
	task.defer(function()
		if el._destroyed then
			return
		end
		Util.Fire(o.Callback, value)
		el.Changed:Fire(value)
	end)
end

-- Paragraph: หัวข้อ + คำอธิบาย (+ ปุ่มด้านล่างได้)
function Elements.Paragraph(host, o)
	local card = UI.Card(host, {
		Title = o.Title,
		Desc = Util.Opt(o, "Desc", "Content", "Description"),
		Icon = o.Icon,
		RichText = o.RichText,
	})
	local el = setmetatable({ Card = card, Type = "Paragraph" }, ElementBase)

	if o.Buttons and #o.Buttons > 0 then
		local extra = card:Extra()
		UI.List(extra, { Dir = "H", Gap = 8 })
		for i, b in ipairs(o.Buttons) do
			UI.PillButton(extra, {
				Text = b.Title or b.Text,
				Icon = b.Icon,
				Style = b.Style,
				Callback = b.Callback,
				LayoutOrder = i,
			}, host.Window._maid)
		end
	end
	return UI.Finish(host, el, o)
end

-- Label: ข้อความบาง ๆ ไม่มีกรอบ
function Elements.Label(host, o)
	local text = Util.Opt(o, "Text", "Title") or ""
	local root = UI.Make("TextLabel", {
		Name = "Label",
		Parent = host.Parent,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = text,
		TextSize = o.TextSize or 13,
		Weight = o.Weight or "Medium",
		TextColor = o.Color or "SubText",
		TextWrapped = true,
		RichText = o.RichText == true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		LayoutOrder = host:_Next(),
		Pad = { 4, 4, 2, 2 },
	})
	local card = {
		Root = root,
		SetTitle = function(_, t)
			root.Text = t
		end,
		SetDesc = function() end,
		Lock = function() end,
		Unlock = function() end,
	}
	local el = setmetatable({ Card = card, Type = "Label", NoSearch = true }, ElementBase)
	function el:SetText(t)
		root.Text = t
	end
	return UI.Finish(host, el, o)
end

-- Divider: เส้นคั่น (ใส่ Title ได้)
function Elements.Divider(host, o)
	local title = o.Title
	local root = UI.Make("Frame", {
		Name = "Divider",
		Parent = host.Parent,
		Size = UDim2.new(1, 0, 0, title and 18 or 9),
		BackgroundTransparency = 1,
		LayoutOrder = host:_Next(),
	})
	if title then
		local width = 40
		local ok, bounds = pcall(function()
			return game:GetService("TextService"):GetTextSize(title, 11, Enum.Font.GothamSemibold, Vector2.new(1000, 40))
		end)
		if ok and bounds then
			width = math.floor(bounds.X)
		end
		UI.Make("TextLabel", {
			Parent = root,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(width + 2, 16),
			Text = title,
			TextSize = 11,
			Weight = "SemiBold",
			TextColor = "Muted",
		})
		for _, side in ipairs({ 0, 1 }) do
			UI.Make("Frame", {
				Parent = root,
				AnchorPoint = Vector2.new(side, 0.5),
				Position = UDim2.new(side, 0, 0.5, 0),
				Size = UDim2.new(0.5, -(math.floor(width / 2) + 10), 0, 1),
				Color = "Stroke",
				Alpha = "StrokeStrong",
			})
		end
	else
		UI.Make("Frame", {
			Parent = root,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.new(1, 0, 0, 1),
			Color = "Stroke",
			Alpha = "StrokeStrong",
		})
	end
	local el = setmetatable({
		Card = {
			Root = root,
			SetTitle = function() end,
			SetDesc = function() end,
			Lock = function() end,
			Unlock = function() end,
		},
		Type = "Divider",
		NoSearch = true,
	}, ElementBase)
	return UI.Finish(host, el, o)
end

function Elements.Space(host, o)
	local root = UI.Make("Frame", {
		Name = "Space",
		Parent = host.Parent,
		Size = UDim2.new(1, 0, 0, o.Size or o.Height or 8),
		BackgroundTransparency = 1,
		LayoutOrder = host:_Next(),
	})
	local el = setmetatable({
		Card = {
			Root = root,
			SetTitle = function() end,
			SetDesc = function() end,
			Lock = function() end,
			Unlock = function() end,
		},
		Type = "Space",
		NoSearch = true,
	}, ElementBase)
	return UI.Finish(host, el, o)
end

-- Button: คลิกได้ทั้งการ์ด  Style = Default | Primary | Danger
function Elements.Button(host, o)
	local style = o.Style or "Default"
	local card = UI.Card(host, {
		Title = o.Title,
		Desc = Util.Opt(o, "Desc", "Content", "Description"),
		Icon = o.Icon,
		RightWidth = 20,
		RightHeight = 20,
		Style = style,
		RichText = o.RichText,
	})
	local el = setmetatable({ Card = card, Type = "Button" }, ElementBase)

	local arrowKey = "Muted"
	if style == "Primary" then
		arrowKey = "OnAccent"
	elseif style == "Danger" then
		arrowKey = "Danger"
	end
	local arrow = Icons.Create(o.ButtonIcon or "chevron-right", 18, Theme.Colors[arrowKey])
	arrow:Bind(arrowKey)
	arrow.Root.AnchorPoint = Vector2.new(1, 0.5)
	arrow.Root.Position = UDim2.new(1, 0, 0.5, 0)
	arrow.Root.Parent = card.Right

	function el:Click()
		Util.Fire(o.Callback)
		self.Changed:Fire()
	end

	local hit = card:AddHit(function()
		el:Click()
	end)
	local maid = host.Window._maid
	maid:Add(hit.MouseEnter:Connect(function()
		Util.Tween(arrow.Root, { Position = UDim2.new(1, 3, 0.5, 0) }, 0.2)
	end))
	maid:Add(hit.MouseLeave:Connect(function()
		Util.Tween(arrow.Root, { Position = UDim2.new(1, 0, 0.5, 0) }, 0.25)
	end))

	return UI.Finish(host, el, o)
end

-- Toggle: Type = "Switch" (ค่าเริ่มต้น) หรือ "Checkbox"
function Elements.Toggle(host, o)
	local W = host.Window
	local maid = W._maid
	local checkbox = (o.Type == "Checkbox" or o.Style == "Checkbox")
	local card = UI.Card(host, {
		Title = o.Title,
		Desc = Util.Opt(o, "Desc", "Content", "Description"),
		Icon = o.Icon,
		RightWidth = checkbox and 24 or 48,
		RightHeight = 26,
		RichText = o.RichText,
	})
	local el = setmetatable({ Card = card, Type = "Toggle" }, ElementBase)

	local state = (o.Default == true) or (o.Value == true)
	local pressed = false
	local holder = card.Right

	local track, fill, knob, glow, check, trackStroke

	if checkbox then
		track = UI.Make("Frame", {
			Name = "Box",
			Parent = holder,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(22, 22),
			Color = "Input",
			Radius = 7,
			Stroke = { Alpha = "StrokeStrong" },
		})
		fill = UI.Make("Frame", {
			Name = "Fill",
			Parent = track,
			Size = UDim2.fromScale(1, 1),
			Color = UI.White,
			Alpha = 1,
			Radius = 7,
			Grad = { Rotation = 45 },
		})
		check = Icons.Create("check", 14, Theme.Colors.OnAccent)
		check:Bind("OnAccent")
		check.Root.AnchorPoint = Vector2.new(0.5, 0.5)
		check.Root.Position = UDim2.fromScale(0.5, 0.5)
		check.Root.Parent = track
		check:SetTransparency(1)
	else
		glow = UI.Make("Frame", {
			Name = "Glow",
			Parent = holder,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 3, 0.5, 0),
			Size = UDim2.fromOffset(50, 30),
			Color = "Accent",
			Alpha = 1,
			Radius = "full",
		})
		track = UI.Make("Frame", {
			Name = "Track",
			Parent = holder,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(44, 24),
			Color = "Input",
			Radius = "full",
			Stroke = { Alpha = "StrokeStrong" },
		})
		fill = UI.Make("Frame", {
			Name = "Fill",
			Parent = track,
			Size = UDim2.fromScale(1, 1),
			Color = UI.White,
			Alpha = 1,
			Radius = "full",
			Grad = { Rotation = 0 },
		})
		knob = UI.Make("Frame", {
			Name = "Knob",
			Parent = track,
			Size = UDim2.fromOffset(18, 18),
			Position = UDim2.fromOffset(3, 3),
			Color = UI.White,
			Radius = "full",
		})
	end
	trackStroke = track:FindFirstChildOfClass("UIStroke")

	local function render(animate)
		local c = Theme.Colors
		Util.Apply(fill, { BackgroundTransparency = state and 0 or 1 }, animate, 0.25)
		if checkbox then
			check:SetTransparency(state and 0 or 1, animate, 0.2)
			if trackStroke then
				Util.Apply(trackStroke, { Transparency = state and 1 or c.StrokeStrong }, animate, 0.2)
			end
		else
			local w = pressed and 22 or 18
			local x = state and (44 - 3 - w) or 3
			Util.Apply(knob, {
				Position = UDim2.fromOffset(x, 3),
				Size = UDim2.fromOffset(w, 18),
				BackgroundColor3 = state and c.OnAccent or c.SubText,
			}, animate, 0.28, Enum.EasingStyle.Quint)
			Util.Apply(glow, { BackgroundTransparency = state and 0.84 or 1 }, animate, 0.3)
			if trackStroke then
				Util.Apply(trackStroke, { Transparency = state and 1 or c.StrokeStrong }, animate, 0.2)
			end
		end
	end
	render(false)
	maid:Add(Theme.Watch(function()
		render(true)
	end))

	function el:Set(v, silent)
		v = v and true or false
		if v == state then
			return
		end
		state = v
		render(true)
		if not silent then
			Util.Fire(o.Callback, state)
			self.Changed:Fire(state)
		end
	end
	function el:Get()
		return state
	end
	function el:Toggle()
		self:Set(not state)
	end
	function el:_ToConfig()
		return state
	end
	function el:_FromConfig(data)
		self:Set(data == true)
	end

	local hit = card:AddHit(function()
		el:Set(not state)
	end)
	maid:Add(hit.InputBegan:Connect(function(input)
		if not checkbox and not card.Locked and Util.IsPress(input) then
			pressed = true
			render(true)
		end
	end))
	maid:Add(hit.InputEnded:Connect(function(input)
		if not checkbox and Util.IsPress(input) then
			pressed = false
			render(true)
		end
	end))

	UI.Finish(host, el, o)
	if state then
		initialFire(o, el, state)
	end
	return el
end

-- Slider: Min / Max / Default / Increment / Suffix / Prefix
function Elements.Slider(host, o)
	local W = host.Window
	local maid = W._maid
	local min = o.Min or 0
	local max = o.Max or 100
	if max <= min then
		max = min + 1
	end
	local inc = Util.Opt(o, "Increment", "Step", "Rounding") or 1
	if inc <= 0 then
		inc = 1
	end
	local decimals = Util.Decimals(inc)
	local suffix = o.Suffix or ""
	local prefix = o.Prefix or ""

	local card = UI.Card(host, {
		Title = o.Title,
		Desc = Util.Opt(o, "Desc", "Content", "Description"),
		Icon = o.Icon,
		RightWidth = 76,
		RightHeight = 26,
		RichText = o.RichText,
	})
	local el = setmetatable({ Card = card, Type = "Slider" }, ElementBase)

	local extra = card:Extra(26)

	-- กล่องค่าตัวเลข (กดแล้วพิมพ์ได้)
	local box = UI.Make("Frame", {
		Name = "ValueBox",
		Parent = card.Right,
		Size = UDim2.fromScale(1, 1),
		Color = "Input",
		Radius = 7,
		Stroke = { Alpha = "StrokeStrong" },
	})
	local boxStroke = box:FindFirstChildOfClass("UIStroke")
	local input = UI.Make("TextBox", {
		Name = "Input",
		Parent = box,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 13,
		Weight = "SemiBold",
		TextColor = "Text",
		TextXAlignment = Enum.TextXAlignment.Center,
		ClearTextOnFocus = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Pad = { 4, 4, 0, 0 },
	})

	local area = UI.Make("Frame", {
		Name = "TrackArea",
		Parent = extra,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Pad = { 8, 8, 0, 0 },
	})
	local track = UI.Make("Frame", {
		Name = "Track",
		Parent = area,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 6),
		Color = "Input",
		Radius = "full",
		Stroke = { Alpha = "StrokeStrong" },
	})
	local fill = UI.Make("Frame", {
		Name = "Fill",
		Parent = track,
		Size = UDim2.fromScale(0, 1),
		Color = UI.White,
		Radius = "full",
		Grad = { Rotation = 0 },
	})
	local knob = UI.Make("Frame", {
		Name = "Knob",
		Parent = track,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(16, 16),
		Color = UI.White,
		Radius = "full",
		Stroke = { Color = "Accent", Alpha = 0, Thickness = 2 },
	})
	local knobStroke = knob:FindFirstChildOfClass("UIStroke")

	local bubble = UI.Make("Frame", {
		Name = "Bubble",
		Parent = knob,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -10),
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		Color = "Overlay",
		Alpha = 1,
		Radius = 6,
		Pad = { 8, 8, 0, 0 },
	})
	local bubbleText = UI.Make("TextLabel", {
		Parent = bubble,
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = "",
		TextSize = 12,
		Weight = "SemiBold",
		TextColor = "Text",
		TextAlpha = 1,
	})

	local value = min
	local function fmt(v)
		return prefix .. Util.Num(v, decimals) .. suffix
	end
	local function alphaOf(v)
		return Util.Clamp((v - min) / (max - min), 0, 1)
	end
	local function visual(animate)
		local a = alphaOf(value)
		Util.Apply(fill, { Size = UDim2.fromScale(a, 1) }, animate, 0.1, Enum.EasingStyle.Quad)
		Util.Apply(knob, { Position = UDim2.fromScale(a, 0.5) }, animate, 0.1, Enum.EasingStyle.Quad)
		if not input:IsFocused() then
			input.Text = fmt(value)
		end
		bubbleText.Text = Util.Num(value, decimals) .. suffix
	end

	local function normalize(v)
		v = tonumber(v)
		if not v then
			return nil
		end
		v = Util.Clamp(Util.Snap(v - min, inc) + min, min, max)
		return tonumber(Util.Num(v, decimals))
	end

	value = normalize(Util.Opt(o, "Default", "Value") or min) or min
	visual(false)

	function el:Set(v, silent)
		local n = normalize(v)
		if n == nil then
			return
		end
		if n == value then
			visual(false)
			return
		end
		value = n
		visual(true)
		if not silent then
			Util.Fire(o.Callback, value)
			self.Changed:Fire(value)
		end
	end
	function el:Get()
		return value
	end
	function el:SetRange(newMin, newMax)
		min = newMin or min
		max = newMax or max
		if max <= min then
			max = min + 1
		end
		value = normalize(value) or min
		visual(true)
	end
	function el:_ToConfig()
		return value
	end
	function el:_FromConfig(data)
		self:Set(data)
	end

	local function setHot(active)
		Util.Tween(knob, { Size = active and UDim2.fromOffset(20, 20) or UDim2.fromOffset(16, 16) }, 0.18)
		Util.Tween(knobStroke, { Thickness = active and 3 or 2 }, 0.18)
		Util.Tween(bubble, { BackgroundTransparency = active and 0 or 1 }, 0.15)
		Util.Tween(bubbleText, { TextTransparency = active and 0 or 1 }, 0.15)
	end

	local function update(x)
		local abs = track.AbsolutePosition.X
		local w = math.max(track.AbsoluteSize.X, 1)
		local a = Util.Clamp((x - abs) / w, 0, 1)
		el:Set(min + a * (max - min))
	end

	Util.Track(area, {
		Begin = function(pos)
			if card.Locked then
				return
			end
			el._dragging = true
			W:_LockScroll(true)
			setHot(true)
			update(pos.X)
		end,
		Move = function(pos)
			if el._dragging then
				update(pos.X)
			end
		end,
		End = function()
			if el._dragging then
				el._dragging = false
				W:_LockScroll(false)
				setHot(false)
			end
		end,
	}, maid)

	maid:Add(input.Focused:Connect(function()
		input.Text = Util.Num(value, decimals)
		Util.Tween(boxStroke, { Color = Theme.Colors.Accent, Transparency = 0.2 }, 0.15)
	end))
	maid:Add(input.FocusLost:Connect(function()
		local n = tonumber(string.match(input.Text, "-?%d+%.?%d*"))
		if n then
			el:Set(n)
		end
		input.Text = fmt(value)
		local c = Theme.Colors
		Util.Tween(boxStroke, { Color = c.Stroke, Transparency = c.StrokeStrong }, 0.2)
	end))

	UI.Finish(host, el, o)
	initialFire(o, el, value)
	return el
end

--// Elements B --------------------------------------------------------------

local function normalizeItems(list)
	local out = {}
	for _, it in ipairs(list or {}) do
		if type(it) == "table" then
			local title = it.Title or it.Name or tostring(it.Value)
			local value = it.Value
			if value == nil then
				value = title
			end
			out[#out + 1] = { Title = tostring(title), Value = value, Desc = it.Desc, Icon = it.Icon }
		else
			out[#out + 1] = { Title = tostring(it), Value = it }
		end
	end
	return out
end

-- Dropdown: เลือกอย่างเดียว หรือ Multi = true, ค้นหาได้
function Elements.Dropdown(host, o)
	local W = host.Window
	local maid = W._maid
	local multi = o.Multi == true
	local items = normalizeItems(Util.Opt(o, "Options", "Values", "Items"))

	local card = UI.Card(host, {
		Title = o.Title,
		Desc = Util.Opt(o, "Desc", "Content", "Description"),
		Icon = o.Icon,
		RightWidth = o.Width or 158,
		RightHeight = 30,
		RichText = o.RichText,
	})
	local el = setmetatable({ Card = card, Type = "Dropdown" }, ElementBase)

	local btn = UI.Make("TextButton", {
		Name = "Select",
		Parent = card.Right,
		Size = UDim2.fromScale(1, 1),
		Color = "Input",
		Alpha = 0,
		Radius = 8,
		Stroke = { Alpha = "StrokeStrong" },
	})
	local btnStroke = btn:FindFirstChildOfClass("UIStroke")
	local label = UI.Make("TextLabel", {
		Name = "Value",
		Parent = btn,
		Position = UDim2.fromOffset(11, 0),
		Size = UDim2.new(1, -34, 1, 0),
		Text = "",
		TextSize = 13,
		Weight = "Medium",
		TextColor = "Muted",
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local chevron = Icons.Create("chevron-down", 14, Theme.Colors.SubText)
	chevron:Bind("SubText")
	chevron.Root.AnchorPoint = Vector2.new(0.5, 0.5)
	chevron.Root.Position = UDim2.new(1, -15, 0.5, 0)
	chevron.Root.Parent = btn

	local selValue = nil
	local selSet = {}
	local menu = nil

	local function findItem(value)
		for _, it in ipairs(items) do
			if it.Value == value or it.Title == value then
				return it
			end
		end
		return nil
	end

	local function selectedList()
		local list = {}
		for _, it in ipairs(items) do
			if selSet[it.Value] then
				list[#list + 1] = it.Value
			end
		end
		return list
	end

	local function currentValue()
		if multi then
			return selectedList()
		end
		return selValue
	end

	local function refreshText()
		local text = nil
		if multi then
			local titles = {}
			for _, it in ipairs(items) do
				if selSet[it.Value] then
					titles[#titles + 1] = it.Title
				end
			end
			if #titles == 1 or #titles == 2 then
				text = table.concat(titles, ", ")
			elseif #titles > 2 then
				text = tostring(#titles) .. " selected"
			end
		else
			local it = (selValue ~= nil) and findItem(selValue) or nil
			text = it and it.Title or nil
		end
		label.Text = text or o.Placeholder or "Select..."
		Theme.Bind(label, { TextColor3 = text and "Text" or "Muted" })
	end

	local function fire()
		local v = currentValue()
		Util.Fire(o.Callback, v)
		el.Changed:Fire(v)
	end

	local function isSelected(value)
		if multi then
			return selSet[value] == true
		end
		return selValue ~= nil and selValue == value
	end

	local function pick(item)
		if multi then
			if selSet[item.Value] then
				selSet[item.Value] = nil
			else
				selSet[item.Value] = true
			end
		else
			selValue = item.Value
		end
		refreshText()
		fire()
	end

	local function closed()
		menu = nil
		Util.Tween(chevron.Root, { Rotation = 0 }, 0.25)
		local c = Theme.Colors
		Util.Tween(btnStroke, { Color = c.Stroke, Transparency = c.StrokeStrong }, 0.2)
	end

	local function open()
		if menu or card.Locked then
			return
		end
		Util.Tween(chevron.Root, { Rotation = 180 }, 0.25)
		Util.Tween(btnStroke, { Color = Theme.Colors.Accent, Transparency = 0.3 }, 0.2)
		menu = W:_OpenMenu({
			Anchor = btn,
			Width = math.max(btn.AbsoluteSize.X, o.MenuWidth or 0),
			Items = items,
			Multi = multi,
			Searchable = o.Searchable,
			MaxHeight = o.MaxHeight,
			Selected = isSelected,
			OnPick = pick,
			OnClose = closed,
		})
	end

	maid:Add(btn.MouseButton1Click:Connect(function()
		if menu then
			menu:Close()
		else
			open()
		end
	end))

	function el:Set(value, silent)
		if multi then
			selSet = {}
			if type(value) == "table" then
				for _, v in ipairs(value) do
					local it = findItem(v)
					if it then
						selSet[it.Value] = true
					end
				end
			elseif value ~= nil then
				local it = findItem(value)
				if it then
					selSet[it.Value] = true
				end
			end
		else
			local it = (value ~= nil) and findItem(value) or nil
			selValue = it and it.Value or nil
		end
		refreshText()
		if menu then
			menu:Refresh()
		end
		if not silent then
			fire()
		end
	end
	function el:Get()
		return currentValue()
	end
	function el:Refresh(list, keep)
		if menu then
			menu:Close()
		end
		items = normalizeItems(list)
		if keep == false then
			selSet = {}
			selValue = nil
		elseif multi then
			local kept = {}
			for _, it in ipairs(items) do
				if selSet[it.Value] then
					kept[it.Value] = true
				end
			end
			selSet = kept
		elseif selValue ~= nil and not findItem(selValue) then
			selValue = nil
		end
		refreshText()
	end
	function el:_ToConfig()
		return currentValue()
	end
	function el:_FromConfig(data)
		self:Set(data)
	end
	el._cleanup = function()
		if menu then
			menu:Close()
		end
	end

	local default = Util.Opt(o, "Default", "Value")
	if default ~= nil then
		el:Set(default, true)
	else
		refreshText()
	end

	UI.Finish(host, el, o)
	if default ~= nil then
		initialFire(o, el, currentValue())
	end
	return el
end

-- Input: ช่องกรอกข้อความ (Multiline / Numeric / Live ได้)
function Elements.Input(host, o)
	local W = host.Window
	local maid = W._maid
	local multiline = o.Multiline == true

	local card = UI.Card(host, {
		Title = o.Title,
		Desc = Util.Opt(o, "Desc", "Content", "Description"),
		Icon = o.Icon,
		RightWidth = multiline and 0 or (o.Width or 172),
		RightHeight = 30,
		RichText = o.RichText,
	})
	local el = setmetatable({ Card = card, Type = "Input" }, ElementBase)

	local parent = card.Right
	local frameProps = {
		Name = "Field",
		Color = "Input",
		Radius = 8,
		Stroke = { Alpha = "StrokeStrong" },
	}
	if multiline then
		local rows = o.Rows or 4
		parent = card:Extra(rows * 17 + 18)
	end
	frameProps.Size = UDim2.fromScale(1, 1)
	frameProps.Parent = parent
	local field = UI.Make("Frame", frameProps)
	local stroke = field:FindFirstChildOfClass("UIStroke")

	local box = UI.Make("TextBox", {
		Name = "Box",
		Parent = field,
		Size = UDim2.fromScale(1, 1),
		Text = tostring(Util.Opt(o, "Default", "Value") or ""),
		PlaceholderText = o.Placeholder or "",
		PlaceholderColor = "Muted",
		TextSize = 13,
		Weight = "Medium",
		TextColor = "Text",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = multiline and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
		ClearTextOnFocus = false,
		MultiLine = multiline,
		TextWrapped = multiline,
		TextTruncate = multiline and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd,
		Pad = { 10, 10, multiline and 9 or 0, multiline and 9 or 0 },
	})

	local underline = UI.Make("Frame", {
		Name = "Underline",
		Parent = field,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, 0),
		Size = UDim2.new(0, 0, 0, 2),
		Color = UI.White,
		Radius = 1,
		Grad = { Rotation = 0 },
	})

	local value = box.Text
	local guard = false

	local function filter()
		if guard then
			return
		end
		local text = box.Text
		local changed = false
		if o.Numeric then
			local f = text:gsub("[^%d%.%-]", "")
			if f ~= text then
				text = f
				changed = true
			end
		end
		if o.MaxLength and #text > o.MaxLength then
			text = text:sub(1, o.MaxLength)
			changed = true
		end
		if changed then
			guard = true
			box.Text = text
			guard = false
		end
	end

	local function commit(enter)
		value = box.Text
		Util.Fire(o.Callback, value, enter)
		el.Changed:Fire(value)
	end

	maid:Add(box:GetPropertyChangedSignal("Text"):Connect(function()
		filter()
		if o.Live and not guard then
			value = box.Text
			Util.Fire(o.Callback, value, false)
			el.Changed:Fire(value)
		end
	end))
	maid:Add(box.Focused:Connect(function()
		Util.Tween(stroke, { Color = Theme.Colors.Accent, Transparency = 0.25 }, 0.18)
		Util.Tween(underline, { Size = UDim2.new(1, -16, 0, 2) }, 0.3)
	end))
	maid:Add(box.FocusLost:Connect(function(enter)
		local c = Theme.Colors
		Util.Tween(stroke, { Color = c.Stroke, Transparency = c.StrokeStrong }, 0.2)
		Util.Tween(underline, { Size = UDim2.new(0, 0, 0, 2) }, 0.25)
		if not o.Live or box.Text ~= value then
			commit(enter)
		end
		if o.ClearOnSubmit and enter then
			box.Text = ""
		end
	end))

	function el:Set(text, silent)
		text = tostring(text or "")
		guard = true
		box.Text = text
		guard = false
		value = box.Text
		if not silent then
			Util.Fire(o.Callback, value, false)
			self.Changed:Fire(value)
		end
	end
	function el:Get()
		return box.Text
	end
	function el:SetPlaceholder(text)
		box.PlaceholderText = text
	end
	function el:Focus()
		box:CaptureFocus()
	end
	function el:_ToConfig()
		return box.Text
	end
	function el:_FromConfig(data)
		self:Set(data)
	end

	UI.Finish(host, el, o)
	local default = Util.Opt(o, "Default", "Value")
	if default ~= nil and default ~= "" then
		initialFire(o, el, value)
	end
	return el
end

-- Keybind: Mode = Toggle | Hold | Always | Press | None (ผูกปุ่มเฉย ๆ)
function Elements.Keybind(host, o)
	local W = host.Window
	local maid = W._maid
	local card = UI.Card(host, {
		Title = o.Title,
		Desc = Util.Opt(o, "Desc", "Content", "Description"),
		Icon = o.Icon,
		RightWidth = 84,
		RightHeight = 28,
		RichText = o.RichText,
	})
	local el = setmetatable({ Card = card, Type = "Keybind" }, ElementBase)

	local key = Util.ParseKey(Util.Opt(o, "Default", "Value", "Key"))
	local mode = o.Mode or "Toggle"
	local active = false
	local listening = false

	local pill = UI.Make("TextButton", {
		Name = "Pill",
		Parent = card.Right,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(0, 28),
		AutomaticSize = Enum.AutomaticSize.X,
		Color = "Input",
		Alpha = 0,
		Radius = 8,
		Stroke = { Alpha = "StrokeStrong" },
	})
	local sizeLimit = Instance.new("UISizeConstraint")
	sizeLimit.MinSize = Vector2.new(54, 28)
	sizeLimit.Parent = pill
	local pillStroke = pill:FindFirstChildOfClass("UIStroke")
	local text = UI.Make("TextLabel", {
		Name = "Key",
		Parent = pill,
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = "",
		TextSize = 12,
		Weight = "SemiBold",
		TextColor = "Text",
		TextXAlignment = Enum.TextXAlignment.Center,
		Pad = { 12, 12, 0, 0 },
	})

	local function render()
		if listening then
			text.Text = "..."
			Theme.Bind(text, { TextColor3 = "Accent" })
			Util.Tween(pillStroke, { Color = Theme.Colors.Accent, Transparency = 0.15 }, 0.15)
		else
			text.Text = Util.KeyName(key)
			Theme.Bind(text, { TextColor3 = key and "Text" or "Muted" })
			local c = Theme.Colors
			Util.Tween(pillStroke, { Color = c.Stroke, Transparency = c.StrokeStrong }, 0.2)
		end
	end
	render()

	local function matches(input)
		if not key then
			return false
		end
		if key.EnumType == Enum.KeyCode then
			return input.KeyCode == key
		end
		return input.UserInputType == key
	end

	local function emit(state)
		if mode == "Press" then
			Util.Fire(o.Callback, key)
		else
			Util.Fire(o.Callback, state)
		end
		el.Changed:Fire(state)
	end

	local listenConn = nil
	local function stopListening()
		listening = false
		if listenConn then
			listenConn:Disconnect()
			listenConn = nil
		end
		render()
	end

	local function startListening()
		if listening or card.Locked then
			return
		end
		listening = true
		render()
		task.defer(function()
			if not listening then
				return
			end
			listenConn = UserInputService.InputBegan:Connect(function(input)
				local t = input.UserInputType
				if t == Enum.UserInputType.Keyboard then
					local kc = input.KeyCode
					if kc == Enum.KeyCode.Escape then
						stopListening()
					elseif kc == Enum.KeyCode.Backspace or kc == Enum.KeyCode.Delete then
						key = nil
						stopListening()
						Util.Fire(o.OnChange, nil)
					else
						key = kc
						stopListening()
						Util.Fire(o.OnChange, key)
					end
				elseif t == Enum.UserInputType.MouseButton2 or t == Enum.UserInputType.MouseButton3 then
					key = t
					stopListening()
					Util.Fire(o.OnChange, key)
				end
			end)
		end)
	end

	maid:Add(pill.MouseButton1Click:Connect(startListening))
	maid:Add(Theme.Watch(function()
		render()
	end))
	maid:Add(function()
		if listenConn then
			listenConn:Disconnect()
		end
	end)

	-- คลิกขวาเพื่อเลือกโหมด (เมื่อ ShowModes = true)
	if o.ShowModes then
		maid:Add(pill.MouseButton2Click:Connect(function()
			if listening then
				return
			end
			local modeItems = {
				{ Title = "Toggle", Value = "Toggle", Desc = "Press to switch on/off" },
				{ Title = "Hold", Value = "Hold", Desc = "Active while held" },
				{ Title = "Always", Value = "Always", Desc = "Always on" },
			}
			W:_OpenMenu({
				Anchor = pill,
				Width = 170,
				Items = modeItems,
				Selected = function(v)
					return v == mode
				end,
				OnPick = function(item)
					el:SetMode(item.Value)
				end,
			})
		end))
	end

	maid:Add(UserInputService.InputBegan:Connect(function(input)
		if listening or card.Locked or mode == "None" or mode == "Always" then
			return
		end
		if not matches(input) then
			return
		end
		if UserInputService:GetFocusedTextBox() then
			return
		end
		if mode == "Toggle" then
			active = not active
			emit(active)
		elseif mode == "Hold" then
			active = true
			emit(true)
		else
			emit(true)
		end
	end))
	maid:Add(UserInputService.InputEnded:Connect(function(input)
		if mode == "Hold" and active and matches(input) then
			active = false
			emit(false)
		end
	end))

	function el:Set(newKey, silent)
		key = Util.ParseKey(newKey)
		render()
		if not silent then
			Util.Fire(o.OnChange, key)
		end
	end
	function el:Get()
		return Util.KeyName(key)
	end
	function el:GetKey()
		return key
	end
	function el:GetState()
		if mode == "Always" then
			return true
		end
		return active
	end
	function el:SetMode(newMode)
		mode = newMode
		active = false
		if mode == "Always" then
			emit(true)
		end
	end
	function el:_ToConfig()
		return { Key = key and Util.KeyName(key) or "None", Mode = mode }
	end
	function el:_FromConfig(data)
		if type(data) == "table" then
			if data.Mode then
				mode = data.Mode
			end
			self:Set(data.Key, true)
			Util.Fire(o.OnChange, key)
		end
	end

	return UI.Finish(host, el, o)
end

-- Colorpicker: Default = Color3, Alpha = true เพื่อเปิดแถบความโปร่งใส
function Elements.Colorpicker(host, o)
	local W = host.Window
	local maid = W._maid
	local alphaOn = (o.Alpha == true) or (o.Transparency == true)

	local card = UI.Card(host, {
		Title = o.Title,
		Desc = Util.Opt(o, "Desc", "Content", "Description"),
		Icon = o.Icon,
		RightWidth = 46,
		RightHeight = 26,
		RichText = o.RichText,
	})
	local el = setmetatable({ Card = card, Type = "Colorpicker" }, ElementBase)

	local start = Util.Opt(o, "Default", "Value") or Color3.fromRGB(124, 92, 255)
	local h, s, v = start:ToHSV()
	local a = o.DefaultAlpha or 1
	local color = start

	local swatch = UI.Make("TextButton", {
		Name = "Swatch",
		Parent = card.Right,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(46, 26),
		Color = "Input",
		Alpha = 0,
		Radius = 8,
		Stroke = { Alpha = "StrokeStrong" },
	})
	local swatchStroke = swatch:FindFirstChildOfClass("UIStroke")

	if alphaOn then
		-- พื้นลายหมากรุกเล็ก ๆ ใต้สี
		for col = 0, 3 do
			for row = 0, 1 do
				local shade = ((col + row) % 2 == 0) and Color3.fromRGB(205, 205, 212) or Color3.fromRGB(140, 140, 150)
				UI.Make("Frame", {
					Parent = swatch,
					Position = UDim2.new(col * 0.25, 0, row * 0.5, 0),
					Size = UDim2.fromScale(0.25, 0.5),
					Color = shade,
				})
			end
		end
	end
	local fillColor = UI.Make("Frame", {
		Name = "Color",
		Parent = swatch,
		Size = UDim2.fromScale(1, 1),
		Color = color,
		Alpha = 1 - a,
		Radius = 8,
	})
	local popup = nil
	local ui = nil

	local function paintSwatch()
		fillColor.BackgroundColor3 = color
		fillColor.BackgroundTransparency = alphaOn and (1 - a) or 0
	end
	paintSwatch()

	local function emit()
		Util.Fire(o.Callback, color, a)
		el.Changed:Fire(color, a)
	end

	-- อัปเดตทุกองค์ประกอบของ popup ตาม h s v a
	local function syncPanel()
		if not ui then
			return
		end
		ui.svBase.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		ui.svKnob.Position = UDim2.fromScale(s, 1 - v)
		ui.hueKnob.Position = UDim2.fromScale(h, 0.5)
		ui.svKnobFill.BackgroundColor3 = color
		if ui.alphaOverlay then
			ui.alphaOverlay.BackgroundColor3 = color
			ui.alphaKnob.Position = UDim2.fromScale(a, 0.5)
		end
		if not ui.hex:IsFocused() then
			ui.hex.Text = "#" .. Util.ToHex(color)
		end
		local r, g, b = math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5)
		if not ui.r:IsFocused() then
			ui.r.Text = tostring(r)
		end
		if not ui.g:IsFocused() then
			ui.g.Text = tostring(g)
		end
		if not ui.b:IsFocused() then
			ui.b.Text = tostring(b)
		end
	end

	local function setHSV(nh, ns, nv, na, silent)
		h = Util.Clamp(nh, 0, 1)
		s = Util.Clamp(ns, 0, 1)
		v = Util.Clamp(nv, 0, 1)
		if na ~= nil then
			a = Util.Clamp(na, 0, 1)
		end
		color = Color3.fromHSV(h, s, v)
		paintSwatch()
		syncPanel()
		if not silent then
			emit()
		end
	end

	local function setColor(c, na, silent)
		local nh, ns, nv = c:ToHSV()
		-- คงค่า hue เดิมไว้เมื่อสีเป็นเทา (กัน hue กระโดด)
		if ns < 0.001 or nv < 0.001 then
			nh = h
		end
		if nv < 0.001 then
			ns = s
		end
		setHSV(nh, ns, nv, na, silent)
		color = c
		paintSwatch()
	end

	local function closePopup()
		if popup then
			popup:Close()
		end
	end

	local function buildPanel(panel, pmaid)
		local PW = 236
		local inner = PW - 24
		ui = {}

		-- SV square
		local sv = UI.Make("Frame", {
			Name = "SV",
			Parent = panel,
			Position = UDim2.fromOffset(12, 12),
			Size = UDim2.fromOffset(inner, 128),
			Color = Color3.fromHSV(h, 1, 1),
			Radius = 8,
		})
		ui.svBase = sv
		local white = UI.Make("Frame", {
			Parent = sv,
			Size = UDim2.fromScale(1, 1),
			Color = UI.White,
			Radius = 8,
		})
		local wg = Instance.new("UIGradient")
		wg.Transparency = NumberSequence.new(0, 1)
		wg.Parent = white
		local black = UI.Make("Frame", {
			Parent = sv,
			Size = UDim2.fromScale(1, 1),
			Color = Color3.new(0, 0, 0),
			Radius = 8,
		})
		local bg = Instance.new("UIGradient")
		bg.Rotation = 90
		bg.Transparency = NumberSequence.new(1, 0)
		bg.Parent = black

		local svKnob = UI.Make("Frame", {
			Name = "Knob",
			Parent = sv,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(s, 1 - v),
			Size = UDim2.fromOffset(16, 16),
			Color = UI.White,
			Radius = "full",
		})
		ui.svKnob = svKnob
		ui.svKnobFill = UI.Make("Frame", {
			Parent = svKnob,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(10, 10),
			Color = color,
			Radius = "full",
		})
		local ring = Instance.new("UIStroke")
		ring.Color = Color3.new(0, 0, 0)
		ring.Transparency = 0.55
		ring.Thickness = 1
		ring.Parent = svKnob

		Util.Track(sv, {
			Begin = function(pos)
				W:_LockScroll(true)
				local ap, asz = sv.AbsolutePosition, sv.AbsoluteSize
				setHSV(h, Util.Clamp((pos.X - ap.X) / math.max(asz.X, 1), 0, 1), 1 - Util.Clamp((pos.Y - ap.Y) / math.max(asz.Y, 1), 0, 1), nil)
			end,
			Move = function(pos)
				local ap, asz = sv.AbsolutePosition, sv.AbsoluteSize
				setHSV(h, Util.Clamp((pos.X - ap.X) / math.max(asz.X, 1), 0, 1), 1 - Util.Clamp((pos.Y - ap.Y) / math.max(asz.Y, 1), 0, 1), nil)
			end,
			End = function()
				W:_LockScroll(false)
			end,
		}, pmaid)

		-- Hue slider
		local hue = UI.Make("Frame", {
			Name = "Hue",
			Parent = panel,
			Position = UDim2.fromOffset(12, 150),
			Size = UDim2.fromOffset(inner, 12),
			Color = UI.White,
			Radius = "full",
		})
		local keys = {}
		for i = 0, 6 do
			keys[#keys + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i % 6) / 6, 1, 1))
		end
		local hg = Instance.new("UIGradient")
		hg.Color = ColorSequence.new(keys)
		hg.Parent = hue
		local hueKnob = UI.Make("Frame", {
			Name = "Knob",
			Parent = hue,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(h, 0.5),
			Size = UDim2.fromOffset(8, 18),
			Color = UI.White,
			Radius = 4,
		})
		local hring = Instance.new("UIStroke")
		hring.Color = Color3.new(0, 0, 0)
		hring.Transparency = 0.6
		hring.Parent = hueKnob
		ui.hueKnob = hueKnob
		Util.Track(hue, {
			Begin = function(pos)
				W:_LockScroll(true)
				local ap, asz = hue.AbsolutePosition, hue.AbsoluteSize
				setHSV(Util.Clamp((pos.X - ap.X) / math.max(asz.X, 1), 0, 0.9999), s, v, nil)
			end,
			Move = function(pos)
				local ap, asz = hue.AbsolutePosition, hue.AbsoluteSize
				setHSV(Util.Clamp((pos.X - ap.X) / math.max(asz.X, 1), 0, 0.9999), s, v, nil)
			end,
			End = function()
				W:_LockScroll(false)
			end,
		}, pmaid)

		local y = 172
		if alphaOn then
			local bar = UI.Make("Frame", {
				Name = "Alpha",
				Parent = panel,
				Position = UDim2.fromOffset(12, 170),
				Size = UDim2.fromOffset(inner, 12),
				Color = Color3.fromRGB(150, 150, 160),
				Radius = "full",
			})
			local cols = 26
			local cw = inner / cols
			for col = 0, cols - 1 do
				for row = 0, 1 do
					if (col + row) % 2 == 0 then
						UI.Make("Frame", {
							Parent = bar,
							Position = UDim2.fromOffset(math.floor(col * cw), row * 6),
							Size = UDim2.fromOffset(math.ceil(cw), 6),
							Color = Color3.fromRGB(210, 210, 218),
						})
					end
				end
			end
			local overlay = UI.Make("Frame", {
				Parent = bar,
				Size = UDim2.fromScale(1, 1),
				Color = color,
				Radius = "full",
			})
			local ag = Instance.new("UIGradient")
			ag.Transparency = NumberSequence.new(1, 0)
			ag.Parent = overlay
			ui.alphaOverlay = overlay
			local aKnob = UI.Make("Frame", {
				Name = "Knob",
				Parent = bar,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(a, 0.5),
				Size = UDim2.fromOffset(8, 18),
				Color = UI.White,
				Radius = 4,
			})
			local aring = Instance.new("UIStroke")
			aring.Color = Color3.new(0, 0, 0)
			aring.Transparency = 0.6
			aring.Parent = aKnob
			ui.alphaKnob = aKnob
			Util.Track(bar, {
				Begin = function(pos)
					W:_LockScroll(true)
					local ap, asz = bar.AbsolutePosition, bar.AbsoluteSize
					setHSV(h, s, v, Util.Clamp((pos.X - ap.X) / math.max(asz.X, 1), 0, 1))
				end,
				Move = function(pos)
					local ap, asz = bar.AbsolutePosition, bar.AbsoluteSize
					setHSV(h, s, v, Util.Clamp((pos.X - ap.X) / math.max(asz.X, 1), 0, 1))
				end,
				End = function()
					W:_LockScroll(false)
				end,
			}, pmaid)
			y = 192
		end

		-- แถว hex + RGB
		local function field(x, width, placeholder, align)
			local f = UI.Make("Frame", {
				Parent = panel,
				Position = UDim2.fromOffset(x, y),
				Size = UDim2.fromOffset(width, 28),
				Color = "Input",
				Radius = 7,
				Stroke = { Alpha = "StrokeStrong" },
			})
			local tb = UI.Make("TextBox", {
				Parent = f,
				Size = UDim2.fromScale(1, 1),
				Text = "",
				PlaceholderText = placeholder,
				PlaceholderColor = "Muted",
				TextSize = 12,
				Weight = "SemiBold",
				TextColor = "Text",
				TextXAlignment = align or Enum.TextXAlignment.Center,
				ClearTextOnFocus = false,
			})
			return tb
		end
		ui.hex = field(12, 86, "#HEX")
		ui.r = field(104, 38, "R")
		ui.g = field(146, 38, "G")
		ui.b = field(188, 36, "B")

		pmaid:Add(ui.hex.FocusLost:Connect(function()
			local c = Util.FromHex(ui.hex.Text)
			if c then
				setColor(c, nil)
			end
			syncPanel()
		end))
		local function rgbCommit()
			local rr = tonumber(ui.r.Text) or 0
			local gg = tonumber(ui.g.Text) or 0
			local bb = tonumber(ui.b.Text) or 0
			setColor(Color3.fromRGB(Util.Clamp(rr, 0, 255), Util.Clamp(gg, 0, 255), Util.Clamp(bb, 0, 255)), nil)
			syncPanel()
		end
		pmaid:Add(ui.r.FocusLost:Connect(rgbCommit))
		pmaid:Add(ui.g.FocusLost:Connect(rgbCommit))
		pmaid:Add(ui.b.FocusLost:Connect(rgbCommit))

		-- presets
		local presets = o.Presets
			or {
				Color3.fromRGB(255, 82, 82),
				Color3.fromRGB(255, 159, 67),
				Color3.fromRGB(254, 202, 87),
				Color3.fromRGB(46, 213, 115),
				Color3.fromRGB(29, 209, 229),
				Color3.fromRGB(72, 130, 255),
				Color3.fromRGB(155, 89, 255),
				Color3.fromRGB(255, 107, 190),
			}
		local py = y + 38
		local count = #presets
		local sw = 22
		local gap = count > 1 and (inner - count * sw) / (count - 1) or 0
		for i, pc in ipairs(presets) do
			local b = UI.Make("TextButton", {
				Parent = panel,
				Position = UDim2.fromOffset(math.floor(12 + (i - 1) * (sw + gap)), py),
				Size = UDim2.fromOffset(sw, sw),
				Color = pc,
				Alpha = 0,
				Radius = 6,
				Stroke = { Alpha = "StrokeStrong" },
			})
			pmaid:Add(b.MouseButton1Click:Connect(function()
				setColor(pc, nil)
			end))
		end

		syncPanel()
		return py + sw + 12
	end

	local function open()
		if popup or card.Locked then
			return
		end
		Util.Tween(swatchStroke, { Color = Theme.Colors.Accent, Transparency = 0.2 }, 0.2)
		local pmaid = Maid.new()
		local height = alphaOn and 290 or 270
		popup = W:_OpenPopup({
			Anchor = swatch,
			Width = 236,
			Height = height,
			OnClose = function()
				popup = nil
				ui = nil
				pmaid:Clean()
				local c = Theme.Colors
				Util.Tween(swatchStroke, { Color = c.Stroke, Transparency = c.StrokeStrong }, 0.2)
			end,
		})
		local realHeight = buildPanel(popup.Panel, pmaid)
		popup:SetHeight(realHeight)
	end

	maid:Add(swatch.MouseButton1Click:Connect(function()
		if popup then
			closePopup()
		else
			open()
		end
	end))

	function el:Set(c, na, silent)
		if typeof(c) ~= "Color3" then
			return
		end
		setColor(c, na, silent)
	end
	function el:Get()
		return color, a
	end
	function el:_ToConfig()
		return { R = color.R, G = color.G, B = color.B, A = a }
	end
	function el:_FromConfig(data)
		if type(data) == "table" and data.R then
			self:Set(Color3.new(data.R, data.G, data.B), data.A or 1)
		end
	end
	el._cleanup = closePopup

	UI.Finish(host, el, o)
	initialFire(o, el, color)
	return el
end

-- Code: กล่องโค้ดพร้อมปุ่มคัดลอก
function Elements.Code(host, o)
	local W = host.Window
	local maid = W._maid
	local card = UI.Card(host, {
		Title = o.Title,
		Desc = Util.Opt(o, "Desc", "Content", "Description"),
		Icon = o.Icon or "code",
		RightWidth = 30,
		RightHeight = 30,
	})
	local el = setmetatable({ Card = card, Type = "Code" }, ElementBase)

	local code = tostring(Util.Opt(o, "Code", "Text") or "")
	local copyBtn
	copyBtn = UI.IconButton(card.Right, "copy", 30, maid, {
		IconSize = 15,
		Callback = function()
			if Env.SetClipboard(code) then
				copyBtn:SetIcon("check")
				Atomic:Notify({ Title = "Copied", Content = "Code copied to clipboard", Type = "success", Duration = 2 })
			else
				Atomic:Notify({ Title = "Copy unavailable", Content = "Your executor has no clipboard function", Type = "warning", Duration = 3 })
			end
			task.delay(1.2, function()
				if copyBtn.Root.Parent then
					copyBtn:SetIcon("copy")
				end
			end)
		end,
	})

	local extra = card:Extra()
	local box = UI.Make("Frame", {
		Name = "CodeBox",
		Parent = extra,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Color = "Input",
		Radius = 8,
		Stroke = { Alpha = "StrokeStrong" },
		Pad = 10,
	})
	local label = UI.Make("TextLabel", {
		Name = "Code",
		Parent = box,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = code,
		TextSize = 12,
		TextColor = "SubText",
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		FontFace = Util.Mono(),
	})

	function el:Set(text)
		code = tostring(text or "")
		label.Text = code
	end
	function el:Get()
		return code
	end

	return UI.Finish(host, el, o)
end

--// Section (กลุ่มที่ยุบ/ขยายได้) ---------------------------------------------
local Section = {}
Section.__index = Section

function Section.new(host, o)
	o = o or {}
	local W = host.Window
	local maid = W._maid
	local self = setmetatable({
		Window = W,
		Tab = host.Tab or host,
		Title = o.Title or "Section",
		_order = 0,
	}, Section)

	local root = UI.Make("Frame", {
		Name = "Section",
		Parent = host.Parent,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = host:_Next(),
		List = { Dir = "V", Gap = 8 },
	})
	self.Root = root

	local collapsible = o.Collapsible ~= false
	local header = UI.Make("TextButton", {
		Name = "Header",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 24),
		LayoutOrder = 1,
	})

	UI.Make("Frame", {
		Parent = header,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 2, 0.5, 0),
		Size = UDim2.fromOffset(6, 6),
		Color = UI.White,
		Radius = "full",
		Grad = { Rotation = 45 },
	})
	local titleText = string.upper(self.Title)
	local titleLabel = UI.Make("TextLabel", {
		Name = "Title",
		Parent = header,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.5, 0),
		Size = UDim2.fromOffset(0, 18),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = titleText,
		TextSize = 12,
		Weight = "Bold",
		TextColor = "SubText",
	})

	local width = math.floor(#titleText * 7.4)
	local okMeasure, bounds = pcall(function()
		return game:GetService("TextService"):GetTextSize(titleText, 12, Enum.Font.GothamBold, Vector2.new(1000, 40))
	end)
	if okMeasure and bounds then
		width = math.floor(bounds.X)
	end
	UI.Make("Frame", {
		Name = "Line",
		Parent = header,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16 + width + 12, 0.5, 0),
		Size = UDim2.new(1, -(16 + width + 12 + (collapsible and 26 or 0)), 0, 1),
		Color = "Stroke",
		Alpha = "StrokeStrong",
	})

	local chevron = nil
	if collapsible then
		chevron = Icons.Create("chevron-down", 14, Theme.Colors.Muted)
		chevron:Bind("Muted")
		chevron.Root.AnchorPoint = Vector2.new(1, 0.5)
		chevron.Root.Position = UDim2.new(1, -2, 0.5, 0)
		chevron.Root.Parent = header
	end

	local holder = UI.Make("Frame", {
		Name = "Body",
		Parent = root,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		LayoutOrder = 2,
	})
	local inner = UI.Make("Frame", {
		Name = "Inner",
		Parent = holder,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		List = { Dir = "V", Gap = 8 },
	})
	self.Parent = inner
	self.Header = header
	self.TitleLabel = titleLabel

	local opened = o.Opened ~= false
	local animating = false

	local function fullHeight()
		return inner.AbsoluteSize.Y
	end
	local function sync()
		if opened and not animating then
			holder.Size = UDim2.new(1, 0, 0, fullHeight())
		end
	end
	maid:Add(inner:GetPropertyChangedSignal("AbsoluteSize"):Connect(sync))
	task.defer(sync)

	function self:Set(state, animate)
		state = state and true or false
		if state == opened then
			return
		end
		opened = state
		animating = true
		if chevron then
			Util.Tween(chevron.Root, { Rotation = opened and 0 or -90 }, 0.3)
		end
		local goal = opened and fullHeight() or 0
		local tw = Util.Tween(holder, { Size = UDim2.new(1, 0, 0, goal) }, animate == false and 0 or 0.32, Enum.EasingStyle.Quint)
		local function done()
			animating = false
			sync()
		end
		if tw then
			tw.Completed:Once(done)
		else
			done()
		end
	end
	-- หมายเหตุ: ไม่ใช้ชื่อ Toggle เพราะชนกับ Section:Toggle (สร้างสวิตช์)
	function self:ToggleOpen()
		self:Set(not opened)
	end
	function self:Expand()
		self:Set(true)
	end
	function self:Collapse()
		self:Set(false)
	end
	function self:IsOpen()
		return opened
	end
	function self:SetTitle(text)
		self.Title = text
		titleLabel.Text = string.upper(text)
	end
	function self:Destroy()
		root:Destroy()
	end
	function self:_Next()
		self._order = self._order + 1
		return self._order
	end

	if not opened then
		if chevron then
			chevron.Root.Rotation = -90
		end
		holder.Size = UDim2.new(1, 0, 0, 0)
	end

	if collapsible then
		maid:Add(header.MouseButton1Click:Connect(function()
			self:ToggleOpen()
		end))
		maid:Add(header.MouseEnter:Connect(function()
			Theme.Bind(titleLabel, { TextColor3 = "Text" })
		end))
		maid:Add(header.MouseLeave:Connect(function()
			Theme.Bind(titleLabel, { TextColor3 = "SubText" })
		end))
	end

	return self
end

--// Window ------------------------------------------------------------------
local Window = {}
Window.__index = Window

local Tab = {}
Tab.__index = Tab

do
	local aliases = { ColorPicker = "Colorpicker", TextBox = "Input", Textbox = "Input", Bind = "Keybind" }
	for name, builder in pairs(Elements) do
		local fn = function(self, o)
			return builder(self, o or {})
		end
		Tab[name] = fn
		Section[name] = fn
	end
	for alias, target in pairs(aliases) do
		Tab[alias] = Tab[target]
		Section[alias] = Section[target]
	end
	local function newSection(self, o)
		return Section.new(self, o)
	end
	Tab.Section = newSection
	Section.Section = newSection
end

local SIDEBAR_WIDE = 200
local SIDEBAR_COMPACT = 58
local TOPBAR_HEIGHT = 56
local COMPACT_BELOW = 560

--// Tab ----------------------------------------------------------------------
function Tab:_Next()
	self._order = self._order + 1
	return self._order
end

function Tab:Select()
	self.Window:SelectTab(self)
end

function Tab:SetTitle(text)
	self.Title = text
	self._label.Text = text
	if self.Window._tab == self then
		self.Window:_SetHeading(self.Title, self.Desc, false)
	end
end

function Tab:SetDesc(text)
	self.Desc = text or ""
	if self.Window._tab == self then
		self.Window:_SetHeading(self.Title, self.Desc, false)
	end
end

function Tab:Lock()
	self.Locked = true
	self._lockIcon.Root.Visible = true
	self:_Render(true)
end

function Tab:Unlock()
	self.Locked = false
	self._lockIcon.Root.Visible = false
	self:_Render(true)
end

function Tab:ScrollTo(gui, animate)
	if not gui or not gui.Parent then
		return
	end
	local scroll = self.Scroll
	local y = gui.AbsolutePosition.Y - scroll.AbsolutePosition.Y + scroll.CanvasPosition.Y - 12
	y = math.max(0, y)
	if animate == false then
		scroll.CanvasPosition = Vector2.new(0, y)
	else
		Util.Tween(scroll, { CanvasPosition = Vector2.new(0, y) }, 0.4)
	end
end

function Tab:Clear()
	for _, child in ipairs(self.Parent:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	self._order = 0
end

-- สีของปุ่มใน sidebar ตามสถานะ (เลือก / hover / ปกติ / ล็อก)
function Tab:_Render(animate)
	local c = Theme.Colors
	local textColor = c.SubText
	local iconColor = c.SubText
	if self._selected then
		textColor = c.Text
		iconColor = c.Accent
	elseif self._hover then
		textColor = c.Text
		iconColor = c.Text
	end
	if self.Locked then
		textColor = c.Muted
		iconColor = c.Muted
	end
	Util.Apply(self._label, { TextColor3 = textColor }, animate, 0.2)
	if animate then
		self._icon:TweenColor(iconColor, 0.2)
	else
		self._icon:SetColor(iconColor)
	end
	local bgAlpha = 1
	if self._hover and not self._selected then
		bgAlpha = 0.55
	end
	Util.Apply(self.SideButton, { BackgroundTransparency = bgAlpha }, animate, 0.2)
end

function Tab:_SetSelected(state, animate)
	self._selected = state
	self:_Render(animate)
end

--// Construction -------------------------------------------------------------
function Atomic:CreateWindow(o)
	o = o or {}
	local W = setmetatable({}, Window)

	W.Options = o
	W.Title = o.Title or "Atomic"
	W.Subtitle = Util.Opt(o, "Subtitle", "Author") or ""
	W.Flags = {}
	W.Tabs = {}
	W.ConfigFolder = o.ConfigFolder or "AtomicUI"
	W.ToggleKey = o.ToggleKey and Util.ParseKey(o.ToggleKey) or nil
	W.MinSize = o.MinSize or Vector2.new(420, 300)
	W.Resizable = o.Resizable ~= false
	W.Draggable = o.Draggable ~= false
	W.ConfirmClose = o.ConfirmClose ~= false

	W.OnOpen = Signal.new()
	W.OnClose = Signal.new()
	W.OnDestroy = Signal.new()
	W.TabChanged = Signal.new()

	W._maid = Maid.new()
	W._searchMaid = Maid.new()
	W._maid:Add(function()
		W._searchMaid:Clean()
	end)
	W._entries = {}
	W._sideItems = {}
	W._open = false
	W._destroyed = false
	W._compact = false
	W._maximized = false
	W._searching = false
	W._tipToken = 0
	W._tabToken = 0
	W._scrollLocks = 0
	W._dialogQueue = {}
	W._shadowLayers = {}
	W._auraOn = o.Aura ~= false
	W._blurOn = o.Blur == true

	if o.Theme then
		Theme.Apply(o.Theme, true)
	end

	W:_BuildGui(o)
	W:_BuildShell(o)
	W:_BuildSidebar(o)
	W:_BuildContent(o)
	W:_BuildOverlay()
	W:_BuildOpenButton()
	W:_BindWindow()

	W.Config = Atomic._NewConfig(W)

	table.insert(Atomic.Windows, W)
	W:_ApplyLayout(false)

	if o.AutoOpen ~= false then
		task.defer(function()
			if not W._destroyed then
				W:Open()
			end
		end)
	else
		W:_ShowOpenButton(true)
	end
	return W
end

function Window:_BuildGui(o)
	local gui = Instance.new("ScreenGui")
	gui.Name = "AtomicUI_" .. Util.Random(8)
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.IgnoreGuiInset = false
	gui.DisplayOrder = 1000
	local parent = Env.Mount(gui)
	if not parent then
		warn("[AtomicUI] could not mount ScreenGui; UI will not be visible")
	end
	self.Gui = gui
	self._maid:Add(gui)

	local vp = gui.AbsoluteSize
	local size = o.Size or UDim2.fromOffset(720, 480)
	local w, h = size.X.Offset, size.Y.Offset
	if vp.X > 0 and vp.Y > 0 then
		w = math.min(w, vp.X - 24)
		h = math.min(h, vp.Y - 24)
	end
	w = math.max(w, 320)
	h = math.max(h, 240)
	self._initialSize = Vector2.new(w, h)

	local root = UI.Make("Frame", {
		Name = "Window",
		Parent = gui,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = o.Position or UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(w, h),
		BackgroundTransparency = 1,
		Visible = false,
	})
	local scale = Instance.new("UIScale")
	scale.Scale = 1
	scale.Parent = root
	self.Root = root
	self.Scale = scale
end

function Window:_BuildShell(o)
	local root = self.Root

	-- เงาแบบหลายชั้น (ไม่ต้องใช้ asset)
	local shadow = UI.Make("Frame", {
		Name = "Shadow",
		Parent = root,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 0,
	})
	for i = 1, 7 do
		local grow = i * 8
		self._shadowLayers[i] = UI.Make("Frame", {
			Parent = shadow,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 8),
			Size = UDim2.new(1, grow, 1, grow),
			Color = Color3.new(0, 0, 0),
			Alpha = 0.955,
			Radius = 16 + math.floor(grow / 2),
		})
	end

	local shell = UI.Make("CanvasGroup", {
		Name = "Shell",
		Parent = root,
		Size = UDim2.fromScale(1, 1),
		Color = "Background",
		Radius = 16,
		ZIndex = 1,
		GroupTransparency = 1,
		Active = true,
		Stroke = { Alpha = "StrokeAlpha" },
	})
	self.Shell = shell

	if self._auraOn then
		self:_BuildAura(shell)
	end

	-- เส้นไฮไลต์บาง ๆ ด้านบนสุด
	local topLine = UI.Make("Frame", {
		Name = "TopLine",
		Parent = shell,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.new(1, -48, 0, 1),
		Color = UI.White,
		Grad = { Rotation = 0 },
		ZIndex = 4,
	})
	local topGrad = topLine:FindFirstChildOfClass("UIGradient")
	if topGrad then
		topGrad.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.2),
			NumberSequenceKeypoint.new(1, 1),
		})
	end

	self._body = UI.Make("Frame", {
		Name = "Body",
		Parent = shell,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Pad = 8,
		ZIndex = 2,
	})
end

function Window:_BuildAura(shell)
	local aura = UI.Make("Frame", {
		Name = "Aura",
		Parent = shell,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 1,
	})
	local function glow(key, x, y, radius)
		local holder = UI.Make("Frame", {
			Parent = aura,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(x, y),
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
		})
		for i = 1, 10 do
			local d = math.floor(radius * 2 * (1 - (i - 1) / 11))
			UI.Make("Frame", {
				Parent = holder,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(d, d),
				Color = key,
				Alpha = "GlowAlpha",
				Radius = "full",
			})
		end
		return holder
	end
	local a = glow("Accent", 0.06, 0.04, 250)
	local b = glow("Accent2", 0.96, 0.98, 250)
	self._aura = aura

	local function drift(holder, x, y, dx, dy, time)
		local info = TweenInfo.new(time, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
		local tw = TweenService:Create(holder, info, { Position = UDim2.fromScale(x + dx, y + dy) })
		tw:Play()
		self._maid:Add(function()
			tw:Cancel()
		end)
	end
	if self.Options.AuraAnimated ~= false then
		drift(a, 0.06, 0.04, 0.1, 0.12, 9)
		drift(b, 0.96, 0.98, -0.1, -0.12, 11)
	end
end

function Window:_BuildSidebar(o)
	local body = self._body

	local sidebar = UI.Make("Frame", {
		Name = "Sidebar",
		Parent = body,
		Size = UDim2.new(0, SIDEBAR_WIDE, 1, 0),
		Color = "Surface",
		Alpha = "IslandAlpha",
		Radius = 12,
		Stroke = {},
		ClipsDescendants = true,
	})
	self._sidebar = sidebar

	-- header: โลโก้ + ชื่อ + แท็ก
	local header = UI.Make("Frame", {
		Name = "Header",
		Parent = sidebar,
		Size = UDim2.new(1, 0, 0, 66),
		BackgroundTransparency = 1,
	})
	self._header = header

	local logo = UI.Make("Frame", {
		Name = "Logo",
		Parent = header,
		Position = UDim2.fromOffset(12, 14),
		Size = UDim2.fromOffset(38, 38),
		Color = UI.White,
		Radius = 11,
		Grad = { Rotation = 40 },
	})
	local logoSpec = o.Icon
	if logoSpec == nil or logoSpec == "" then
		logoSpec = Util.FirstChar(self.Title)
	end
	local logoIcon = Icons.Create(logoSpec, 20, Theme.Colors.OnAccent)
	if logoIcon then
		logoIcon:Bind("OnAccent")
		logoIcon.Root.AnchorPoint = Vector2.new(0.5, 0.5)
		logoIcon.Root.Position = UDim2.fromScale(0.5, 0.5)
		logoIcon.Root.Parent = logo
	end
	self._logo = logo

	local titleRow = UI.Make("Frame", {
		Name = "TitleRow",
		Parent = header,
		Position = UDim2.fromOffset(60, 14),
		Size = UDim2.new(1, -68, 0, 20),
		BackgroundTransparency = 1,
		List = { Dir = "H", Gap = 6, V = "Center" },
	})
	self._titleLabel = UI.Make("TextLabel", {
		Name = "Title",
		Parent = titleRow,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = self.Title,
		TextSize = 15,
		Weight = "Bold",
		TextColor = "Text",
		LayoutOrder = 1,
	})
	self._tagHolder = UI.Make("Frame", {
		Name = "Tags",
		Parent = titleRow,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		List = { Dir = "H", Gap = 4, V = "Center" },
	})
	self._subtitleLabel = UI.Make("TextLabel", {
		Name = "Subtitle",
		Parent = header,
		Position = UDim2.fromOffset(60, 35),
		Size = UDim2.new(1, -68, 0, 14),
		Text = self.Subtitle,
		TextSize = 12,
		Weight = "Medium",
		TextColor = "SubText",
		TextTruncate = Enum.TextTruncate.AtEnd,
		Visible = self.Subtitle ~= "",
	})
	self._titleRow = titleRow

	UI.Make("Frame", {
		Name = "Rule",
		Parent = sidebar,
		Position = UDim2.fromOffset(12, 66),
		Size = UDim2.new(1, -24, 0, 1),
		Color = "Stroke",
		Alpha = "StrokeAlpha",
	})

	-- ส่วนท้าย: การ์ดผู้ใช้
	local footerH = 8
	local userOpt = o.User or {}
	local hasUser = userOpt.Enabled ~= false and LocalPlayer ~= nil
	if hasUser then
		footerH = 64
		self:_BuildUserCard(sidebar, userOpt)
	end
	self._footerH = footerH

	-- รายการแท็บ (จัดตำแหน่งเอง เพื่อให้ pill เลื่อนลื่น)
	local scroll = UI.Make("ScrollingFrame", {
		Name = "Tabs",
		Parent = sidebar,
		Position = UDim2.fromOffset(0, 74),
		Size = UDim2.new(1, 0, 1, -(74 + footerH)),
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		ScrollBarThickness = 2,
	})
	Theme.Bind(scroll, { ScrollBarImageColor3 = "Accent" })
	local canvas = UI.Make("Frame", {
		Name = "Canvas",
		Parent = scroll,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		Pad = { 8, 8, 0, 0 },
	})
	local pill = UI.Make("Frame", {
		Name = "Pill",
		Parent = canvas,
		Size = UDim2.new(1, 0, 0, 38),
		Position = UDim2.fromOffset(0, 4),
		Color = UI.White,
		Alpha = 0.86,
		Radius = 10,
		Visible = false,
		Grad = { Rotation = 0 },
		Stroke = { Color = "Accent", Alpha = 0.72 },
	})
	local bar = UI.Make("Frame", {
		Name = "Bar",
		Parent = pill,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(3, 18),
		Color = UI.White,
		Radius = "full",
		Grad = { Rotation = 90 },
	})
	self._tabScroll = scroll
	self._tabCanvas = canvas
	self._pill = pill
	self._pillBar = bar
end

function Window:_BuildUserCard(sidebar, userOpt)
	local maid = self._maid
	local anonymous = userOpt.Anonymous == true
	local display = anonymous and "Guest" or LocalPlayer.DisplayName
	local uname = anonymous and "@anonymous" or ("@" .. LocalPlayer.Name)

	local card = UI.Make("TextButton", {
		Name = "User",
		Parent = sidebar,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 8, 1, -8),
		Size = UDim2.new(1, -16, 0, 48),
		Color = "Elevated",
		Alpha = 0.35,
		Radius = 10,
		Stroke = {},
	})
	local avatar = UI.Make("ImageLabel", {
		Name = "Avatar",
		Parent = card,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 9, 0.5, 0),
		Size = UDim2.fromOffset(32, 32),
		Image = anonymous and "" or ("rbxthumb://type=AvatarHeadShot&id=" .. tostring(LocalPlayer.UserId) .. "&w=150&h=150"),
		Color = "Input",
		Alpha = 0,
		Radius = "full",
		Stroke = { Color = "Accent", Alpha = 0.5 },
	})
	local dot = UI.Make("Frame", {
		Name = "Status",
		Parent = card,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 38, 0.5, 11),
		Size = UDim2.fromOffset(10, 10),
		Color = "Success",
		Radius = "full",
		Stroke = { Color = "Surface", Alpha = 0, Thickness = 2 },
	})
	local name = UI.Make("TextLabel", {
		Name = "Name",
		Parent = card,
		Position = UDim2.fromOffset(50, 8),
		Size = UDim2.new(1, -58, 0, 16),
		Text = display,
		TextSize = 13,
		Weight = "SemiBold",
		TextColor = "Text",
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local sub = UI.Make("TextLabel", {
		Name = "Username",
		Parent = card,
		Position = UDim2.fromOffset(50, 25),
		Size = UDim2.new(1, -58, 0, 14),
		Text = uname,
		TextSize = 11,
		Weight = "Regular",
		TextColor = "Muted",
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	self._userCard = { Root = card, Avatar = avatar, Name = name, Sub = sub, Dot = dot }

	maid:Add(card.MouseEnter:Connect(function()
		Util.Tween(card, { BackgroundTransparency = 0.1 }, 0.15)
	end))
	maid:Add(card.MouseLeave:Connect(function()
		Util.Tween(card, { BackgroundTransparency = 0.35 }, 0.2)
	end))
	maid:Add(card.MouseButton1Click:Connect(function()
		Util.Fire(userOpt.Callback)
	end))
end

function Window:_BuildContent(o)
	local body = self._body
	local maid = self._maid

	local content = UI.Make("Frame", {
		Name = "Content",
		Parent = body,
		Position = UDim2.fromOffset(SIDEBAR_WIDE + 8, 0),
		Size = UDim2.new(1, -(SIDEBAR_WIDE + 8), 1, 0),
		Color = "Surface",
		Alpha = "IslandAlpha",
		Radius = 12,
		Stroke = {},
		ClipsDescendants = true,
	})
	self._content = content

	local top = UI.Make("Frame", {
		Name = "Topbar",
		Parent = content,
		Size = UDim2.new(1, 0, 0, TOPBAR_HEIGHT),
		BackgroundTransparency = 1,
	})
	self._topbar = top

	self._headTitle = UI.Make("TextLabel", {
		Name = "Heading",
		Parent = top,
		Position = UDim2.fromOffset(18, 9),
		Size = UDim2.new(1, -230, 0, 20),
		Text = "",
		TextSize = 16,
		Weight = "Bold",
		TextColor = "Text",
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	self._headDesc = UI.Make("TextLabel", {
		Name = "HeadingDesc",
		Parent = top,
		Position = UDim2.fromOffset(18, 30),
		Size = UDim2.new(1, -230, 0, 15),
		Text = "",
		TextSize = 12,
		Weight = "Regular",
		TextColor = "SubText",
		TextTruncate = Enum.TextTruncate.AtEnd,
	})

	UI.Make("Frame", {
		Name = "Rule",
		Parent = content,
		Position = UDim2.fromOffset(0, TOPBAR_HEIGHT),
		Size = UDim2.new(1, 0, 0, 1),
		Color = "Stroke",
		Alpha = "StrokeAlpha",
	})

	-- ปุ่มควบคุมหน้าต่าง
	local controls = UI.Make("Frame", {
		Name = "Controls",
		Parent = top,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 13),
		Size = UDim2.fromOffset(138, 30),
		BackgroundTransparency = 1,
		List = { Dir = "H", Gap = 6, H = "Right" },
	})
	self._searchBtn = UI.IconButton(controls, "search", 30, maid, {
		LayoutOrder = 1,
		Callback = function()
			self:_ToggleSearchBox()
		end,
	})
	self._minBtn = UI.IconButton(controls, "minus", 30, maid, {
		LayoutOrder = 2,
		Callback = function()
			self:Close()
		end,
	})
	self._maxBtn = UI.IconButton(controls, "maximize", 30, maid, {
		LayoutOrder = 3,
		Callback = function()
			self:ToggleMaximize()
		end,
	})
	self._closeBtn = UI.IconButton(controls, "x", 30, maid, {
		LayoutOrder = 4,
		HoverColor = "Danger",
		HoverIconColor = "Danger",
		Callback = function()
			self:RequestClose()
		end,
	})
	self._controls = controls

	-- ช่องค้นหา (ขยายออกจากไอคอน)
	local searchHolder = UI.Make("Frame", {
		Name = "SearchHolder",
		Parent = top,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -(12 + 138 + 8), 0, 13),
		Size = UDim2.fromOffset(0, 30),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Visible = false,
	})
	local searchField = UI.Make("Frame", {
		Parent = searchHolder,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(200, 30),
		Color = "Input",
		Radius = 8,
		Stroke = { Color = "Accent", Alpha = 0.4 },
	})
	local sIcon = Icons.Create("search", 14, Theme.Colors.Muted)
	sIcon:Bind("Muted")
	sIcon.Root.AnchorPoint = Vector2.new(0, 0.5)
	sIcon.Root.Position = UDim2.new(0, 10, 0.5, 0)
	sIcon.Root.Parent = searchField
	self._searchBox = UI.Make("TextBox", {
		Name = "SearchBox",
		Parent = searchField,
		Position = UDim2.fromOffset(30, 0),
		Size = UDim2.new(1, -38, 1, 0),
		Text = "",
		PlaceholderText = "Search settings...",
		PlaceholderColor = "Muted",
		TextSize = 13,
		Weight = "Medium",
		TextColor = "Text",
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
	})
	self._searchHolder = searchHolder
	self._searchOpen = false

	maid:Add(self._searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		self:_RunSearch(self._searchBox.Text)
	end))

	-- พื้นที่หน้า (แต่ละแท็บเป็น CanvasGroup)
	self._pages = UI.Make("Frame", {
		Name = "Pages",
		Parent = content,
		Position = UDim2.fromOffset(0, TOPBAR_HEIGHT + 1),
		Size = UDim2.new(1, 0, 1, -(TOPBAR_HEIGHT + 1)),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	})

	-- หน้าผลการค้นหา
	local sPage = UI.Make("CanvasGroup", {
		Name = "SearchPage",
		Parent = self._pages,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		Visible = false,
	})
	local sScroll = UI.Make("ScrollingFrame", {
		Name = "Results",
		Parent = sPage,
		Size = UDim2.fromScale(1, 1),
	})
	Theme.Bind(sScroll, { ScrollBarImageColor3 = "Accent" })
	local sContent = UI.Make("Frame", {
		Parent = sScroll,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Pad = { 14, 14, 8, 16 },
		List = { Dir = "V", Gap = 6 },
	})
	local empty = UI.Make("TextLabel", {
		Name = "Empty",
		Parent = sPage,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.45),
		Size = UDim2.fromOffset(260, 40),
		Text = "No results",
		TextSize = 13,
		Weight = "Medium",
		TextColor = "Muted",
		TextXAlignment = Enum.TextXAlignment.Center,
		Visible = false,
	})
	self._searchPage = sPage
	self._searchContent = sContent
	self._searchEmpty = empty

	-- resize grip
	local grip = UI.Make("TextButton", {
		Name = "Grip",
		Parent = self.Shell,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromOffset(20, 20),
		ZIndex = 8,
		Visible = self.Resizable,
	})
	for _, spec in ipairs({ { 15, 15, 5 }, { 10, 10, 11 } }) do
		UI.Make("Frame", {
			Parent = grip,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(spec[1], spec[2]),
			Size = UDim2.fromOffset(spec[3], 2),
			Rotation = -45,
			Color = "Muted",
			Radius = 1,
		})
	end
	self._grip = grip
end

function Window:_BuildOverlay()
	self._overlay = UI.Make("Frame", {
		Name = "Overlay",
		Parent = self.Gui,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 50,
	})

	-- ชั้น dialog: อยู่ในหน้าต่าง ทับ shell
	self._dialogLayer = UI.Make("Frame", {
		Name = "DialogLayer",
		Parent = self.Root,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 20,
	})
end

function Window:_BindWindow()
	local maid = self._maid

	if self.Draggable then
		local function canDrag()
			return not self._maximized
		end
		Util.Draggable(self._topbar, self.Root, maid, canDrag)
		Util.Draggable(self._header, self.Root, maid, canDrag)
	end

	-- resize
	local resizing = false
	local startPtr = Vector2.new()
	local startSize = Vector2.new()
	local startPos = UDim2.new()
	maid:Add(self._grip.InputBegan:Connect(function(input)
		if Util.IsPress(input) and not self._maximized then
			resizing = true
			startPtr = Util.Pointer(input)
			startSize = Vector2.new(self.Root.AbsoluteSize.X, self.Root.AbsoluteSize.Y)
			startPos = self.Root.Position
		end
	end))
	maid:Add(UserInputService.InputChanged:Connect(function(input)
		if not resizing or not Util.IsMove(input) then
			return
		end
		local delta = Util.Pointer(input) - startPtr
		local vp = self.Gui.AbsoluteSize
		local maxW = math.max(self.MinSize.X, vp.X - 16)
		local maxH = math.max(self.MinSize.Y, vp.Y - 16)
		local newW = Util.Clamp(startSize.X + delta.X, self.MinSize.X, maxW)
		local newH = Util.Clamp(startSize.Y + delta.Y, self.MinSize.Y, maxH)
		local ax, ay = newW - startSize.X, newH - startSize.Y
		self.Root.Size = UDim2.fromOffset(math.floor(newW), math.floor(newH))
		self.Root.Position = UDim2.new(startPos.X.Scale, math.floor(startPos.X.Offset + ax / 2), startPos.Y.Scale, math.floor(startPos.Y.Offset + ay / 2))
	end))
	maid:Add(UserInputService.InputEnded:Connect(function(input)
		if resizing and Util.IsPress(input) then
			resizing = false
		end
	end))

	maid:Add(self.Root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		self:_ApplyLayout(true)
	end))
	maid:Add(self.Gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if self._maximized then
			return
		end
		local vp = self.Gui.AbsoluteSize
		local size = self.Root.AbsoluteSize
		if vp.X > 0 and (size.X > vp.X - 8 or size.Y > vp.Y - 8) then
			self.Root.Size = UDim2.fromOffset(math.floor(math.min(size.X, vp.X - 16)), math.floor(math.min(size.Y, vp.Y - 16)))
		end
	end))

	-- ปุ่มลัดเปิด/ปิด
	maid:Add(UserInputService.InputBegan:Connect(function(input)
		if self._destroyed or not self.ToggleKey then
			return
		end
		if UserInputService:GetFocusedTextBox() then
			return
		end
		local key = self.ToggleKey
		local hit = false
		if key.EnumType == Enum.KeyCode then
			hit = input.KeyCode == key
		else
			hit = input.UserInputType == key
		end
		if hit then
			self:Toggle()
		end
	end))

	maid:Add(Theme.Watch(function()
		for _, tab in ipairs(self.Tabs) do
			tab:_Render(true)
		end
	end))
end

--// Layout -------------------------------------------------------------------
function Window:_ApplyLayout(animate)
	local scale = 1
	if self.Scale then
		scale = math.max(self.Scale.Scale, 0.01)
	end
	local width = self.Root.AbsoluteSize.X / scale
	if width <= 0 then
		width = self._initialSize and self._initialSize.X or 720
	end
	local compact
	if self._compact then
		compact = width < COMPACT_BELOW + 24
	else
		compact = width < COMPACT_BELOW
	end
	local sbw = compact and SIDEBAR_COMPACT or SIDEBAR_WIDE
	if compact ~= self._compact or not self._laidOut then
		self._compact = compact
		self._laidOut = true
		local dur = animate and 0.28 or 0
		Util.Apply(self._sidebar, { Size = UDim2.new(0, sbw, 1, 0) }, animate, dur)
		Util.Apply(self._content, {
			Position = UDim2.fromOffset(sbw + 8, 0),
			Size = UDim2.new(1, -(sbw + 8), 1, 0),
		}, animate, dur)
		self:_SetCompactVisuals(compact)
	end
end

function Window:_SetCompactVisuals(compact)
	self._titleRow.Visible = not compact
	self._subtitleLabel.Visible = (not compact) and self.Subtitle ~= ""
	if compact then
		self._logo.AnchorPoint = Vector2.new(0.5, 0)
		self._logo.Position = UDim2.new(0.5, 0, 0, 14)
	else
		self._logo.AnchorPoint = Vector2.new(0, 0)
		self._logo.Position = UDim2.fromOffset(12, 14)
	end
	if self._userCard then
		local u = self._userCard
		u.Name.Visible = not compact
		u.Sub.Visible = not compact
		if compact then
			u.Avatar.AnchorPoint = Vector2.new(0.5, 0.5)
			u.Avatar.Position = UDim2.fromScale(0.5, 0.5)
			u.Dot.Position = UDim2.new(0.5, 11, 0.5, 11)
		else
			u.Avatar.AnchorPoint = Vector2.new(0, 0.5)
			u.Avatar.Position = UDim2.new(0, 9, 0.5, 0)
			u.Dot.Position = UDim2.new(0, 38, 0.5, 11)
		end
	end
	for _, item in ipairs(self._sideItems) do
		if item.Compact then
			item.Compact(compact)
		end
	end
	self:_RelayoutSidebar(false)
end

function Window:_AddSideItem(item)
	table.insert(self._sideItems, item)
	if item.Compact then
		item.Compact(self._compact)
	end
	self:_RelayoutSidebar(false)
end

function Window:_RelayoutSidebar(animate)
	local y = 4
	for _, item in ipairs(self._sideItems) do
		local visible = true
		if item.IsVisible then
			visible = item.IsVisible()
		end
		item.Root.Visible = visible
		if visible then
			item.Root.Position = UDim2.fromOffset(0, y)
			item.Y = y
			y = y + item.Height + (item.Gap or 4)
		end
	end
	self._tabCanvas.Size = UDim2.new(1, 0, 0, y + 4)
	self._tabScroll.CanvasSize = UDim2.new(0, 0, 0, y + 4)
	self:_MovePill(animate)
end

function Window:_MovePill(animate)
	local tab = self._tab
	if not tab or not tab._sideItem or not tab._sideItem.Y then
		self._pill.Visible = false
		return
	end
	self._pill.Visible = true
	Util.Apply(self._pill, { Position = UDim2.fromOffset(0, tab._sideItem.Y) }, animate, 0.38, Enum.EasingStyle.Quint)
end

--// Sidebar items --------------------------------------------------------------
function Window:Section(o)
	if type(o) == "string" then
		o = { Title = o }
	end
	o = o or {}
	local label = UI.Make("TextLabel", {
		Name = "Group",
		Parent = self._tabCanvas,
		Size = UDim2.new(1, 0, 0, 26),
		Text = string.upper(o.Title or ""),
		TextSize = 11,
		Weight = "Bold",
		TextColor = "Muted",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Bottom,
		Pad = { 8, 0, 0, 4 },
	})
	local item = { Kind = "group", Root = label, Height = 26, Gap = 2 }
	item.Compact = function(compact)
		label.Text = compact and "" or string.upper(o.Title or "")
	end
	self:_AddSideItem(item)
	return item
end

function Window:Divider()
	local root = UI.Make("Frame", {
		Name = "Divider",
		Parent = self._tabCanvas,
		Size = UDim2.new(1, 0, 0, 9),
		BackgroundTransparency = 1,
	})
	UI.Make("Frame", {
		Parent = root,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 1),
		Color = "Stroke",
		Alpha = "StrokeAlpha",
	})
	local item = { Kind = "divider", Root = root, Height = 9, Gap = 2 }
	self:_AddSideItem(item)
	return item
end

function Window:Tag(o)
	o = o or {}
	local color = o.Color
	local tag = UI.Make("Frame", {
		Name = "Tag",
		Parent = self._tagHolder,
		Size = UDim2.fromOffset(0, 16),
		AutomaticSize = Enum.AutomaticSize.X,
		Color = color or "Accent2",
		Alpha = 0.82,
		Radius = 5,
		Pad = { 6, 6, 0, 0 },
		LayoutOrder = #self._tagHolder:GetChildren(),
	})
	local label = UI.Make("TextLabel", {
		Parent = tag,
		Size = UDim2.fromOffset(0, 16),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = o.Title or "TAG",
		TextSize = 10,
		Weight = "Bold",
		TextColor = color or "Accent2",
	})
	local obj = {}
	function obj:SetTitle(t)
		label.Text = t
	end
	function obj:SetColor(c)
		tag.BackgroundColor3 = c
		label.TextColor3 = c
	end
	function obj:Destroy()
		tag:Destroy()
	end
	return obj
end

--// Tabs -----------------------------------------------------------------------
function Window:Tab(o)
	if type(o) == "string" then
		o = { Title = o }
	end
	o = o or {}
	local maid = self._maid

	local tab = setmetatable({
		Window = self,
		Title = o.Title or ("Tab " .. tostring(#self.Tabs + 1)),
		Icon = o.Icon,
		Desc = Util.Opt(o, "Desc", "Description") or "",
		Locked = o.Locked == true,
		_order = 0,
		_selected = false,
		_hover = false,
	}, Tab)

	-- หน้าเนื้อหา
	local page = UI.Make("CanvasGroup", {
		Name = "Page_" .. tab.Title,
		Parent = self._pages,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		Visible = false,
	})
	local scroll = UI.Make("ScrollingFrame", {
		Name = "Scroll",
		Parent = page,
		Size = UDim2.fromScale(1, 1),
	})
	Theme.Bind(scroll, { ScrollBarImageColor3 = "Accent" })
	local content = UI.Make("Frame", {
		Name = "Content",
		Parent = scroll,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Pad = { 14, 14, 10, 16 },
		List = { Dir = "V", Gap = 8 },
	})
	tab.Page = page
	tab.Scroll = scroll
	tab.Parent = content

	-- ปุ่มใน sidebar
	local btn = UI.Make("TextButton", {
		Name = "Tab_" .. tab.Title,
		Parent = self._tabCanvas,
		Size = UDim2.new(1, 0, 0, 38),
		Color = "Elevated",
		Alpha = 1,
		Radius = 10,
		ZIndex = 2,
	})
	local iconSpec = o.Icon
	if iconSpec == nil or iconSpec == "" then
		iconSpec = Util.FirstChar(tab.Title)
	end
	tab.IconSpec = iconSpec
	local icon = Icons.Create(iconSpec, 18, Theme.Colors.SubText)
	icon.Root.AnchorPoint = Vector2.new(0, 0.5)
	icon.Root.Position = UDim2.new(0, 13, 0.5, 0)
	icon.Root.Parent = btn
	local label = UI.Make("TextLabel", {
		Name = "Label",
		Parent = btn,
		Position = UDim2.fromOffset(42, 0),
		Size = UDim2.new(1, -50, 1, 0),
		Text = tab.Title,
		TextSize = 14,
		Weight = "SemiBold",
		TextColor = "SubText",
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local lock = Icons.Create("lock", 13, Theme.Colors.Muted)
	lock:Bind("Muted")
	lock.Root.AnchorPoint = Vector2.new(1, 0.5)
	lock.Root.Position = UDim2.new(1, -10, 0.5, 0)
	lock.Root.Visible = tab.Locked
	lock.Root.Parent = btn

	local badge = nil
	if o.Badge then
		badge = UI.Make("TextLabel", {
			Name = "Badge",
			Parent = btn,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(0, 16),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = tostring(o.Badge),
			TextSize = 10,
			Weight = "Bold",
			TextColor = "OnAccent",
			Color = UI.White,
			Alpha = 0,
			Radius = 5,
			Pad = { 6, 6, 0, 0 },
			Grad = { Rotation = 0 },
			TextXAlignment = Enum.TextXAlignment.Center,
		})
	end

	tab.SideButton = btn
	tab._icon = icon
	tab._label = label
	tab._lockIcon = lock

	local item = { Kind = "tab", Root = btn, Height = 38, Gap = 4 }
	item.Compact = function(compact)
		label.Visible = not compact
		if badge then
			badge.Visible = not compact
		end
		lock.Root.Visible = tab.Locked and not compact
		if compact then
			icon.Root.AnchorPoint = Vector2.new(0.5, 0.5)
			icon.Root.Position = UDim2.fromScale(0.5, 0.5)
		else
			icon.Root.AnchorPoint = Vector2.new(0, 0.5)
			icon.Root.Position = UDim2.new(0, 13, 0.5, 0)
		end
	end
	tab._sideItem = item

	maid:Add(btn.MouseEnter:Connect(function()
		tab._hover = true
		tab:_Render(true)
	end))
	maid:Add(btn.MouseLeave:Connect(function()
		tab._hover = false
		tab:_Render(true)
	end))
	maid:Add(btn.MouseButton1Click:Connect(function()
		if tab.Locked then
			Atomic:Notify({ Title = tab.Title, Content = "This tab is locked.", Type = "warning", Duration = 3 })
			return
		end
		self:SelectTab(tab)
	end))

	table.insert(self.Tabs, tab)
	tab:_Render(false)
	self:_AddSideItem(item)

	if #self.Tabs == 1 and not tab.Locked then
		self:SelectTab(tab, true)
	end
	return tab
end

function Window:SelectTab(tab, instant)
	if type(tab) == "number" then
		tab = self.Tabs[tab]
	end
	if not tab or tab == self._tab then
		if self._searching then
			self:_CloseSearch(true)
		end
		return
	end
	if tab.Locked then
		return
	end
	if self._searching then
		self:_CloseSearch(false)
	end
	self:_ClosePopup()

	local old = self._tab
	self._tab = tab
	self._tabToken = self._tabToken + 1
	self._scrollLocks = 0

	for _, t in ipairs(self.Tabs) do
		t:_SetSelected(t == tab, not instant)
	end

	if old and old ~= tab then
		local oldPage = old.Page
		Util.Tween(oldPage, { GroupTransparency = 1, Position = UDim2.fromOffset(0, -10) }, 0.2, Enum.EasingStyle.Quad)
		task.delay(0.22, function()
			if self._tab ~= old then
				oldPage.Visible = false
			end
		end)
	end

	local page = tab.Page
	page.Visible = true
	if instant or not old then
		page.Position = UDim2.fromOffset(0, 0)
		page.GroupTransparency = instant and 0 or 1
	else
		page.Position = UDim2.fromOffset(0, 14)
		page.GroupTransparency = 1
	end
	Util.Tween(page, { GroupTransparency = 0, Position = UDim2.fromOffset(0, 0) }, instant and 0 or 0.38, Enum.EasingStyle.Quint)

	self:_SetHeading(tab.Title, tab.Desc, not instant)
	self:_MovePill(not instant and old ~= nil)
	self.TabChanged:Fire(tab)
end

function Window:_SetHeading(title, desc, animate)
	local t, d = self._headTitle, self._headDesc
	desc = desc or ""
	t.Text = title or ""
	d.Text = desc
	d.Visible = desc ~= ""
	local ty = desc ~= "" and 9 or 18
	if animate then
		t.Position = UDim2.fromOffset(8, ty)
		t.TextTransparency = 1
		d.Position = UDim2.fromOffset(8, 30)
		d.TextTransparency = 1
		Util.Tween(t, { Position = UDim2.fromOffset(18, ty), TextTransparency = 0 }, 0.4)
		Util.Tween(d, { Position = UDim2.fromOffset(18, 30), TextTransparency = 0 }, 0.45)
	else
		t.Position = UDim2.fromOffset(18, ty)
		t.TextTransparency = 0
		d.Position = UDim2.fromOffset(18, 30)
		d.TextTransparency = 0
	end
end

function Window:_LockScroll(lock)
	local tab = self._tab
	if not tab then
		return
	end
	if lock then
		self._scrollLocks = self._scrollLocks + 1
	else
		self._scrollLocks = math.max(0, self._scrollLocks - 1)
	end
	tab.Scroll.ScrollingEnabled = self._scrollLocks == 0
end

--// Search ---------------------------------------------------------------------
function Window:_AddEntry(host, el, o)
	if el.NoSearch or not o.Title then
		return
	end
	local tab = host.Tab or host
	local entry = {
		Title = tostring(o.Title),
		Desc = tostring(Util.Opt(o, "Desc", "Content", "Description") or ""),
		Tab = tab,
		Section = (host.Tab ~= nil) and host.Title or nil,
		Element = el,
	}
	table.insert(self._entries, entry)
	el._entry = entry
end

function Window:_RemoveEntry(entry)
	local i = Util.Find(self._entries, entry)
	if i then
		table.remove(self._entries, i)
	end
end

function Window:_ToggleSearchBox()
	self:_SetSearchBox(not self._searchOpen)
end

function Window:_SetSearchBox(open)
	if open == self._searchOpen then
		return
	end
	self._searchOpen = open
	local holder = self._searchHolder
	if open then
		holder.Visible = true
		Util.Tween(holder, { Size = UDim2.fromOffset(200, 30) }, 0.35, Enum.EasingStyle.Quint)
		task.delay(0.1, function()
			if self._searchOpen then
				self._searchBox:CaptureFocus()
			end
		end)
	else
		if self._searchBox:IsFocused() then
			self._searchBox:ReleaseFocus()
		end
		self._searchBox.Text = ""
		Util.Tween(holder, { Size = UDim2.fromOffset(0, 30) }, 0.25, Enum.EasingStyle.Quint)
		task.delay(0.27, function()
			if not self._searchOpen then
				holder.Visible = false
			end
		end)
		if self._searching then
			self:_CloseSearch(true)
		end
	end
end

function Window:_RunSearch(query)
	query = string.lower(query or "")
	if query == "" then
		if self._searching then
			self:_CloseSearch(true)
		end
		return
	end

	local page = self._searchPage
	if not self._searching then
		self._searching = true
		self:_ClosePopup()
		local cur = self._tab
		if cur then
			Util.Tween(cur.Page, { GroupTransparency = 1 }, 0.18, Enum.EasingStyle.Quad)
			task.delay(0.2, function()
				if self._searching then
					cur.Page.Visible = false
				end
			end)
		end
		page.Visible = true
		page.Position = UDim2.fromOffset(0, 10)
		Util.Tween(page, { GroupTransparency = 0, Position = UDim2.fromOffset(0, 0) }, 0.3)
		self:_SetHeading("Search", "Results for \"" .. query .. "\"", true)
	else
		self._headDesc.Text = "Results for \"" .. query .. "\""
	end

	-- สร้างรายการผลลัพธ์ใหม่
	self._searchMaid:Clean()
	for _, child in ipairs(self._searchContent:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end

	local results = {}
	for _, entry in ipairs(self._entries) do
		local hay = string.lower(entry.Title)
		local pos = string.find(hay, query, 1, true)
		local score = nil
		if pos then
			score = pos
		else
			local d = string.find(string.lower(entry.Desc), query, 1, true)
			local t = string.find(string.lower(entry.Tab.Title), query, 1, true)
			if d then
				score = 100 + d
			elseif t then
				score = 200 + t
			end
		end
		if score then
			results[#results + 1] = { entry = entry, score = score }
		end
	end
	table.sort(results, function(a, b)
		return a.score < b.score
	end)

	self._searchEmpty.Visible = #results == 0
	local maxRows = math.min(#results, 40)
	for i = 1, maxRows do
		self:_MakeResultRow(results[i].entry, i, self._searchMaid)
	end
end

function Window:_MakeResultRow(entry, order, maid)
	local row = UI.Make("TextButton", {
		Name = "Result",
		Parent = self._searchContent,
		Size = UDim2.new(1, 0, 0, 52),
		Color = "Elevated",
		Alpha = 0,
		Radius = 10,
		LayoutOrder = order,
		Stroke = {},
	})
	local box = UI.Make("Frame", {
		Parent = row,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Size = UDim2.fromOffset(30, 30),
		Color = "Input",
		Radius = 8,
	})
	local icon = Icons.Create(entry.Tab.IconSpec, 16, Theme.Colors.Accent)
	if icon then
		icon:Bind("Accent")
		icon.Root.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Root.Position = UDim2.fromScale(0.5, 0.5)
		icon.Root.Parent = box
	end
	UI.Make("TextLabel", {
		Parent = row,
		Position = UDim2.fromOffset(54, 9),
		Size = UDim2.new(1, -90, 0, 18),
		Text = entry.Title,
		TextSize = 14,
		Weight = "SemiBold",
		TextColor = "Text",
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local crumb = entry.Tab.Title
	if entry.Section then
		crumb = crumb .. "  >  " .. entry.Section
	end
	UI.Make("TextLabel", {
		Parent = row,
		Position = UDim2.fromOffset(54, 28),
		Size = UDim2.new(1, -90, 0, 14),
		Text = crumb,
		TextSize = 12,
		Weight = "Regular",
		TextColor = "Muted",
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local arrow = Icons.Create("chevron-right", 14, Theme.Colors.Muted)
	arrow:Bind("Muted")
	arrow.Root.AnchorPoint = Vector2.new(1, 0.5)
	arrow.Root.Position = UDim2.new(1, -12, 0.5, 0)
	arrow.Root.Parent = row

	maid:Add(row.MouseEnter:Connect(function()
		Util.Tween(row, { BackgroundColor3 = Theme.Colors.ElevatedHover }, 0.15)
	end))
	maid:Add(row.MouseLeave:Connect(function()
		Util.Tween(row, { BackgroundColor3 = Theme.Colors.Elevated }, 0.2)
	end))
	maid:Add(row.MouseButton1Click:Connect(function()
		self:_SetSearchBox(false)
		self:SelectTab(entry.Tab)
		task.delay(0.42, function()
			if self._destroyed then
				return
			end
			local root = entry.Element.Card.Root
			entry.Tab:ScrollTo(root)
			UI.Pulse(entry.Element.Card)
		end)
	end))
end

function Window:_CloseSearch(restore)
	if not self._searching then
		return
	end
	self._searching = false
	local page = self._searchPage
	Util.Tween(page, { GroupTransparency = 1 }, 0.18, Enum.EasingStyle.Quad)
	task.delay(0.2, function()
		if not self._searching then
			page.Visible = false
		end
	end)
	if restore and self._tab then
		local cur = self._tab
		cur.Page.Visible = true
		Util.Tween(cur.Page, { GroupTransparency = 0 }, 0.3)
		self:_SetHeading(cur.Title, cur.Desc, true)
	end
	if self._searchOpen and restore then
		self._searchBox.Text = ""
	end
end

--// Open / close ---------------------------------------------------------------
function Window:Open(instant)
	if self._destroyed or self._open then
		return
	end
	self._open = true
	local root, shell = self.Root, self.Shell
	root.Visible = true
	self:_ApplyLayout(false)

	if instant then
		self.Scale.Scale = 1
		shell.GroupTransparency = 0
		for _, layer in ipairs(self._shadowLayers) do
			layer.BackgroundTransparency = 0.955
		end
	else
		self.Scale.Scale = 0.92
		shell.GroupTransparency = 1
		Util.Tween(self.Scale, { Scale = 1 }, 0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		Util.Tween(shell, { GroupTransparency = 0 }, 0.3, Enum.EasingStyle.Quad)
		for _, layer in ipairs(self._shadowLayers) do
			layer.BackgroundTransparency = 1
			Util.Tween(layer, { BackgroundTransparency = 0.955 }, 0.4)
		end
	end
	self:_ShowOpenButton(false)
	self:_UpdateBlur()
	self.OnOpen:Fire()
end

function Window:Close(instant)
	if self._destroyed or not self._open then
		return
	end
	self._open = false
	self:_ClosePopup()
	self._openToken = (self._openToken or 0) + 1
	local token = self._openToken
	local root = self.Root

	if instant then
		root.Visible = false
	else
		Util.Tween(self.Scale, { Scale = 0.95 }, 0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
		Util.Tween(self.Shell, { GroupTransparency = 1 }, 0.2, Enum.EasingStyle.Quad)
		for _, layer in ipairs(self._shadowLayers) do
			Util.Tween(layer, { BackgroundTransparency = 1 }, 0.2)
		end
		task.delay(0.24, function()
			if token == self._openToken and not self._open then
				root.Visible = false
			end
		end)
	end
	self:_ShowOpenButton(true)
	self:_UpdateBlur()
	self.OnClose:Fire()
end

function Window:Toggle()
	if self._open then
		self:Close()
	else
		self:Open()
	end
end

function Window:IsOpen()
	return self._open
end

function Window:ToggleMaximize()
	local root = self.Root
	if self._maximized then
		self._maximized = false
		local saved = self._saved
		if saved then
			Util.Tween(root, { Size = saved.Size, Position = saved.Position }, 0.4, Enum.EasingStyle.Quint)
		end
		self._maxBtn:SetIcon("maximize")
	else
		self._saved = { Size = root.Size, Position = root.Position }
		self._maximized = true
		Util.Tween(root, { Size = UDim2.new(1, -24, 1, -24), Position = UDim2.fromScale(0.5, 0.5) }, 0.4, Enum.EasingStyle.Quint)
		self._maxBtn:SetIcon("restore")
	end
	self._grip.Visible = self.Resizable and not self._maximized
end

function Window:RequestClose()
	if self.ConfirmClose then
		self:Dialog({
			Title = "Close " .. self.Title .. "?",
			Content = "This will unload the interface. You can hide it instead and reopen it with the toggle key.",
			Type = "warning",
			Buttons = {
				{ Title = "Cancel", Style = "Default" },
				{
					Title = "Hide",
					Style = "Default",
					Callback = function()
						self:Close()
					end,
				},
				{
					Title = "Unload",
					Style = "Danger",
					Callback = function()
						self:Destroy()
					end,
				},
			},
		})
	else
		self:Destroy()
	end
end

function Window:SetToggleKey(key)
	self.ToggleKey = Util.ParseKey(key)
end

function Window:SetTitle(text)
	self.Title = text
	self._titleLabel.Text = text
end

function Window:SetSubtitle(text)
	self.Subtitle = text or ""
	self._subtitleLabel.Text = self.Subtitle
	self._subtitleLabel.Visible = self.Subtitle ~= "" and not self._compact
end

function Window:SetTheme(name)
	return Theme.Apply(name, false)
end

function Window:GetFlag(name)
	local el = self.Flags[name]
	if el and el.Get then
		return el:Get()
	end
	return nil
end

function Window:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	self._open = false
	self.OnDestroy:Fire()
	self:_ClosePopup()
	if self._blur then
		self._blur:Destroy()
		self._blur = nil
	end
	for _, el in pairs(self.Flags) do
		if el._cleanup then
			pcall(el._cleanup)
		end
	end
	if self.Gui then
		Theme.Purge(self.Gui)
	end
	self._maid:Clean()
	local i = Util.Find(Atomic.Windows, self)
	if i then
		table.remove(Atomic.Windows, i)
	end
end
Window.Unload = Window.Destroy

--// Window extras: popup / menu / tooltip / dialog ---------------------------

function Window:_PointerPos()
	local m = UserInputService:GetMouseLocation()
	local inset = GuiService:GetGuiInset()
	return Vector2.new(m.X - inset.X, m.Y - inset.Y)
end

-- คำนวณตำแหน่ง popup ให้อยู่ใต้ (หรือเหนือถ้าไม่พอ) anchor และไม่หลุดจอ
function Window:_Place(anchor, width, height)
	local overlay = self._overlay
	local ov = overlay.AbsoluteSize
	local origin = overlay.AbsolutePosition
	local ap, asz = anchor.AbsolutePosition, anchor.AbsoluteSize
	local ax, ay = ap.X - origin.X, ap.Y - origin.Y

	local x = ax + asz.X - width
	if x < 8 then
		x = ax
	end
	x = Util.Clamp(x, 8, math.max(8, ov.X - width - 8))

	local below = ay + asz.Y + 6
	local y = below
	local flipped = false
	if below + height > ov.Y - 8 then
		local above = ay - 6 - height
		if above >= 8 then
			y = above
			flipped = true
		else
			y = math.max(8, ov.Y - height - 8)
		end
	end
	return UDim2.fromOffset(math.floor(x), math.floor(y)), flipped
end

function Window:_ClosePopup()
	local p = self._popup
	if p then
		p:Close()
	end
end

--[[
	_OpenPopup{ Anchor, Width, Height, OnClose } -> popup { Panel, Close, SetHeight }
	แผงลอยหนึ่งอันต่อหน้าต่าง มี catcher ปิดเมื่อกดข้างนอก
]]
function Window:_OpenPopup(o)
	self:_ClosePopup()
	local W = self
	local overlay = self._overlay
	local anchor = o.Anchor
	local width = o.Width or 220
	local height = o.Height or 200

	local catcher = UI.Make("TextButton", {
		Name = "Catcher",
		Parent = overlay,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 1,
	})
	local panel = UI.Make("CanvasGroup", {
		Name = "Popup",
		Parent = overlay,
		ZIndex = 2,
		Size = UDim2.fromOffset(width, height),
		Color = "Overlay",
		Radius = 12,
		GroupTransparency = 1,
		Active = true,
		Stroke = { Alpha = "StrokeStrong" },
	})

	local popup = { Panel = panel, Closed = false, Width = width, Height = height, _shown = false }
	local flipped = false

	local function place()
		local pos, flip = W:_Place(anchor, popup.Width, popup.Height)
		flipped = flip
		return pos
	end

	function popup:SetHeight(h)
		self.Height = h
		panel.Size = UDim2.fromOffset(self.Width, h)
		if self._shown and not self.Closed then
			panel.Position = place()
		end
	end

	function popup:Close()
		if self.Closed then
			return
		end
		self.Closed = true
		if W._popup == self then
			W._popup = nil
		end
		catcher:Destroy()
		pcall(function()
			panel.Interactable = false
		end)
		local p = panel.Position
		Util.Tween(
			panel,
			{ GroupTransparency = 1, Position = UDim2.new(p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset + (flipped and 6 or -6)) },
			0.16,
			Enum.EasingStyle.Quad
		)
		task.delay(0.18, function()
			panel:Destroy()
		end)
		Util.Fire(o.OnClose)
	end

	catcher.InputBegan:Connect(function(input)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.MouseButton2 or t == Enum.UserInputType.Touch then
			popup:Close()
		end
	end)

	task.defer(function()
		if popup.Closed then
			return
		end
		popup._shown = true
		local target = place()
		local shift = flipped and 8 or -8
		panel.Position = UDim2.new(target.X.Scale, target.X.Offset, target.Y.Scale, target.Y.Offset + shift)
		Util.Tween(panel, { GroupTransparency = 0, Position = target }, 0.26, Enum.EasingStyle.Quint)
	end)

	self._popup = popup
	return popup
end

--[[
	_OpenMenu{ Anchor, Width, Items, Multi, Searchable, MaxHeight, Selected(value), OnPick(item), OnClose }
	Items = { { Title, Value, Desc?, Icon? } }
]]
function Window:_OpenMenu(o)
	local mmaid = Maid.new()
	local items = o.Items or {}
	local multi = o.Multi == true
	local PAD, GAP = 6, 2
	local searchable = o.Searchable
	if searchable == nil then
		searchable = #items > 8
	end
	local maxH = o.MaxHeight or 232
	local width = math.max(o.Width or 160, 150)
	local searchH = searchable and 46 or 0

	local popup = self:_OpenPopup({
		Anchor = o.Anchor,
		Width = width,
		Height = 80,
		OnClose = function()
			mmaid:Clean()
			Util.Fire(o.OnClose)
		end,
	})
	local panel = popup.Panel

	local searchBox = nil
	if searchable then
		local f = UI.Make("Frame", {
			Name = "Search",
			Parent = panel,
			Position = UDim2.fromOffset(8, 8),
			Size = UDim2.new(1, -16, 0, 30),
			Color = "Input",
			Radius = 8,
			Stroke = { Alpha = "StrokeStrong" },
		})
		local si = Icons.Create("search", 13, Theme.Colors.Muted)
		si:Bind("Muted")
		si.Root.AnchorPoint = Vector2.new(0, 0.5)
		si.Root.Position = UDim2.new(0, 10, 0.5, 0)
		si.Root.Parent = f
		searchBox = UI.Make("TextBox", {
			Name = "Query",
			Parent = f,
			Position = UDim2.fromOffset(30, 0),
			Size = UDim2.new(1, -36, 1, 0),
			Text = "",
			PlaceholderText = "Search...",
			PlaceholderColor = "Muted",
			TextSize = 13,
			Weight = "Medium",
			TextColor = "Text",
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
		})
	end

	local list = UI.Make("ScrollingFrame", {
		Name = "List",
		Parent = panel,
		Position = UDim2.fromOffset(0, searchH),
		Size = UDim2.new(1, 0, 1, -searchH),
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		ScrollBarThickness = 2,
	})
	Theme.Bind(list, { ScrollBarImageColor3 = "Accent" })

	local empty = UI.Make("TextLabel", {
		Name = "Empty",
		Parent = panel,
		Position = UDim2.fromOffset(0, searchH),
		Size = UDim2.new(1, 0, 0, 40),
		Text = "No results",
		TextSize = 13,
		Weight = "Medium",
		TextColor = "Muted",
		TextXAlignment = Enum.TextXAlignment.Center,
		Visible = false,
	})

	local rows = {}
	local function styleRow(r, animate)
		local sel = false
		if o.Selected then
			sel = o.Selected(r.item.Value) and true or false
		end
		r.selected = sel
		local c = Theme.Colors
		if sel then
			r.btn.BackgroundColor3 = c.Accent
			Util.Apply(r.btn, { BackgroundTransparency = 0.86 }, animate, 0.15)
		else
			r.btn.BackgroundColor3 = c.Text
			Util.Apply(r.btn, { BackgroundTransparency = r.hover and 0.94 or 1 }, animate, 0.15)
		end
		Util.Apply(r.title, { TextColor3 = sel and c.Accent or c.Text }, animate, 0.15)
		r.check:SetTransparency(sel and 0 or 1, animate, 0.15)
	end

	for i, item in ipairs(items) do
		local h = item.Desc and 46 or 34
		local btn = UI.Make("TextButton", {
			Name = "Item",
			Parent = list,
			Size = UDim2.new(1, -PAD * 2, 0, h),
			Color = "Text",
			Alpha = 1,
			Radius = 7,
		})
		local textX = 12
		if item.Icon then
			local ic = Icons.Create(item.Icon, 16, Theme.Colors.SubText)
			if ic then
				ic:Bind("SubText")
				ic.Root.AnchorPoint = Vector2.new(0, 0.5)
				ic.Root.Position = UDim2.new(0, 11, 0.5, 0)
				ic.Root.Parent = btn
				textX = 36
			end
		end
		local title = UI.Make("TextLabel", {
			Name = "Title",
			Parent = btn,
			Position = UDim2.fromOffset(textX, item.Desc and 6 or 0),
			Size = UDim2.new(1, -(textX + 32), 0, item.Desc and 18 or h),
			Text = item.Title,
			TextSize = 13,
			Weight = "Medium",
			TextColor = "Text",
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		if item.Desc then
			UI.Make("TextLabel", {
				Name = "Desc",
				Parent = btn,
				Position = UDim2.fromOffset(textX, 24),
				Size = UDim2.new(1, -(textX + 32), 0, 14),
				Text = item.Desc,
				TextSize = 11,
				Weight = "Regular",
				TextColor = "Muted",
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
		end
		local check = Icons.Create("check", 14, Theme.Colors.Accent)
		check:Bind("Accent")
		check.Root.AnchorPoint = Vector2.new(1, 0.5)
		check.Root.Position = UDim2.new(1, -11, 0.5, 0)
		check.Root.Parent = btn

		local r = { item = item, btn = btn, title = title, check = check, h = h, hover = false, selected = false }
		rows[i] = r
		styleRow(r, false)

		mmaid:Add(btn.MouseEnter:Connect(function()
			r.hover = true
			if not r.selected then
				Util.Tween(btn, { BackgroundTransparency = 0.94 }, 0.12)
			end
		end))
		mmaid:Add(btn.MouseLeave:Connect(function()
			r.hover = false
			if not r.selected then
				Util.Tween(btn, { BackgroundTransparency = 1 }, 0.15)
			end
		end))
		mmaid:Add(btn.MouseButton1Click:Connect(function()
			Util.Fire(o.OnPick, item)
			if multi then
				for _, other in ipairs(rows) do
					styleRow(other, true)
				end
			else
				popup:Close()
			end
		end))
	end

	local function layout()
		local q = searchBox and string.lower(searchBox.Text) or ""
		local y = PAD
		local count = 0
		for _, r in ipairs(rows) do
			local match = q == "" or string.find(string.lower(r.item.Title), q, 1, true) ~= nil
			r.btn.Visible = match
			if match then
				r.btn.Position = UDim2.fromOffset(PAD, y)
				y = y + r.h + GAP
				count = count + 1
			end
		end
		local contentH = (count > 0) and (y - GAP + PAD) or 0
		list.CanvasSize = UDim2.new(0, 0, 0, contentH)
		empty.Visible = count == 0
		local viewH = (count > 0) and math.min(contentH, maxH) or 44
		popup:SetHeight(searchH + viewH)
		return viewH
	end

	local viewH = layout()
	if searchBox then
		mmaid:Add(searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			layout()
			list.CanvasPosition = Vector2.new(0, 0)
		end))
	end

	-- เลื่อนไปที่ตัวเลือกที่เลือกอยู่ (โหมดเลือกเดียว)
	if not multi then
		for _, r in ipairs(rows) do
			if r.selected then
				local y = r.btn.Position.Y.Offset
				list.CanvasPosition = Vector2.new(0, math.max(0, y - viewH / 2 + r.h / 2))
				break
			end
		end
	end

	local menu = { Popup = popup }
	function menu:Close()
		popup:Close()
	end
	function menu:Refresh()
		for _, r in ipairs(rows) do
			styleRow(r, true)
		end
	end
	return menu
end

--// Tooltip ------------------------------------------------------------------
function Window:_AttachTooltip(gui, text)
	local maid = self._maid
	local hovering = false
	maid:Add(gui.MouseEnter:Connect(function()
		hovering = true
		self._tipToken = self._tipToken + 1
		local token = self._tipToken
		task.delay(0.5, function()
			if hovering and token == self._tipToken and not self._destroyed and self._open then
				self:_ShowTip(text)
			end
		end)
	end))
	maid:Add(gui.MouseLeave:Connect(function()
		hovering = false
		self._tipToken = self._tipToken + 1
		self:_HideTip()
	end))
end

function Window:_BuildTip()
	local tip = UI.Make("CanvasGroup", {
		Name = "Tooltip",
		Parent = self._overlay,
		Size = UDim2.fromOffset(0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		Color = "Overlay",
		Radius = 8,
		GroupTransparency = 1,
		Visible = false,
		ZIndex = 30,
		Stroke = { Alpha = "StrokeStrong" },
		Pad = { 10, 10, 7, 7 },
	})
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(280, 400)
	limit.Parent = tip
	local label = UI.Make("TextLabel", {
		Parent = tip,
		Size = UDim2.fromOffset(0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		Text = "",
		TextSize = 12,
		Weight = "Medium",
		TextColor = "Text",
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	self._tip = tip
	self._tipLabel = label

	self._maid:Add(UserInputService.InputChanged:Connect(function(input)
		if tip.Visible and input.UserInputType == Enum.UserInputType.MouseMovement then
			self:_PlaceTip()
		end
	end))
end

function Window:_PlaceTip()
	local tip = self._tip
	local p = self:_PointerPos()
	local ov = self._overlay.AbsoluteSize
	local size = tip.AbsoluteSize
	local x = Util.Clamp(p.X + 14, 6, math.max(6, ov.X - size.X - 6))
	local y = p.Y + 20
	if y + size.Y > ov.Y - 6 then
		y = p.Y - size.Y - 10
	end
	tip.Position = UDim2.fromOffset(math.floor(x), math.floor(y))
end

function Window:_ShowTip(text)
	if not self._tip then
		self:_BuildTip()
	end
	self._tipLabel.Text = text
	self._tip.Visible = true
	self:_PlaceTip()
	Util.Tween(self._tip, { GroupTransparency = 0 }, 0.15)
end

function Window:_HideTip()
	local tip = self._tip
	if not tip or not tip.Visible then
		return
	end
	Util.Tween(tip, { GroupTransparency = 1 }, 0.12)
	local token = self._tipToken
	task.delay(0.14, function()
		if token == self._tipToken and tip.Parent then
			tip.Visible = false
		end
	end)
end

--// Dialog -------------------------------------------------------------------
local DialogTypes = {
	info = { Key = "Accent2", Icon = "info" },
	success = { Key = "Success", Icon = "check" },
	warning = { Key = "Warning", Icon = "alert" },
	error = { Key = "Danger", Icon = "x" },
}

--[[
	Window:Dialog{ Title, Content, Type = info|success|warning|error,
		Buttons = { { Title, Style, Callback, KeepOpen } }, Dismissable }
]]
function Window:Dialog(o)
	o = o or {}
	if self._destroyed then
		return nil
	end
	if self._dialog then
		table.insert(self._dialogQueue, o)
		return nil
	end

	local layer = self._dialogLayer
	local dmaid = Maid.new()
	local kind = DialogTypes[string.lower(o.Type or "info")] or DialogTypes.info
	local width = Util.Clamp(self.Root.AbsoluteSize.X - 40, 260, 380)

	layer.Visible = true
	local scrim = UI.Make("TextButton", {
		Name = "Scrim",
		Parent = layer,
		Size = UDim2.fromScale(1, 1),
		Color = "Scrim",
		Alpha = 1,
		Radius = 16,
	})
	local card = UI.Make("CanvasGroup", {
		Name = "Dialog",
		Parent = layer,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 18),
		Size = UDim2.fromOffset(width, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Color = "Overlay",
		Radius = 14,
		GroupTransparency = 1,
		ZIndex = 2,
		Active = true,
		Stroke = { Alpha = "StrokeStrong" },
	})
	local body = UI.Make("Frame", {
		Parent = card,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Pad = 20,
		List = { Dir = "V", Gap = 14 },
	})

	local head = UI.Make("Frame", {
		Parent = body,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		List = { Dir = "H", Gap = 12, V = "Center" },
	})
	local badge = UI.Make("Frame", {
		Parent = head,
		Size = UDim2.fromOffset(38, 38),
		Color = kind.Key,
		Alpha = 0.84,
		Radius = "full",
		LayoutOrder = 1,
	})
	local bi = Icons.Create(o.Icon or kind.Icon, 18, Theme.Colors[kind.Key])
	if bi then
		bi:Bind(kind.Key)
		bi.Root.AnchorPoint = Vector2.new(0.5, 0.5)
		bi.Root.Position = UDim2.fromScale(0.5, 0.5)
		bi.Root.Parent = badge
	end
	UI.Make("TextLabel", {
		Parent = head,
		Size = UDim2.new(1, -50, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = o.Title or "Notice",
		TextSize = 16,
		Weight = "Bold",
		TextColor = "Text",
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Center,
		LayoutOrder = 2,
	})

	local message = Util.Opt(o, "Content", "Message", "Desc")
	if message and message ~= "" then
		UI.Make("TextLabel", {
			Parent = body,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = message,
			TextSize = 13,
			Weight = "Regular",
			TextColor = "SubText",
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			RichText = o.RichText == true,
			LayoutOrder = 2,
		})
	end

	local buttons = o.Buttons
	if not buttons or #buttons == 0 then
		buttons = { { Title = "OK", Style = "Primary" } }
	end
	local row = UI.Make("Frame", {
		Parent = body,
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		LayoutOrder = 3,
		List = { Dir = "H", Gap = 8, H = "Right", V = "Center" },
	})

	local closed = false
	local handle = {}
	local function close()
		if closed then
			return
		end
		closed = true
		Util.Tween(scrim, { BackgroundTransparency = 1 }, 0.2)
		Util.Tween(card, { GroupTransparency = 1, Position = UDim2.new(0.5, 0, 0.5, 12) }, 0.2, Enum.EasingStyle.Quad)
		task.delay(0.22, function()
			dmaid:Clean()
			scrim:Destroy()
			card:Destroy()
			self._dialog = nil
			local nextOptions = table.remove(self._dialogQueue, 1)
			if nextOptions and not self._destroyed then
				self:Dialog(nextOptions)
			elseif not self._destroyed then
				layer.Visible = false
			end
		end)
	end
	handle.Close = close
	self._dialog = handle

	for i, b in ipairs(buttons) do
		UI.PillButton(row, {
			Text = b.Title or b.Text or "OK",
			Icon = b.Icon,
			Style = b.Style or ((i == #buttons) and "Primary" or "Default"),
			Height = 32,
			LayoutOrder = i,
			Callback = function()
				if not b.KeepOpen then
					close()
				end
				Util.Fire(b.Callback)
			end,
		}, dmaid)
	end

	if o.Dismissable ~= false then
		dmaid:Add(scrim.MouseButton1Click:Connect(close))
	end

	Util.Tween(scrim, { BackgroundTransparency = 0.45 }, 0.25)
	Util.Tween(card, { GroupTransparency = 0, Position = UDim2.fromScale(0.5, 0.5) }, 0.4, Enum.EasingStyle.Quint)
	return handle
end

function Window:Notify(o)
	return Atomic:Notify(o)
end

--// Open button (ปุ่มลอยสำหรับเปิดหน้าต่าง - สำคัญบนมือถือ) -----------------------
function Window:_BuildOpenButton()
	local ob = self.Options.OpenButton or {}
	self._openBtnOpts = ob
	if ob.Enabled == false then
		return
	end
	local maid = self._maid

	local btn = UI.Make("CanvasGroup", {
		Name = "OpenButton",
		Parent = self.Gui,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = ob.Position or UDim2.new(0.5, 0, 0, 16),
		Size = UDim2.fromOffset(0, 44),
		AutomaticSize = Enum.AutomaticSize.X,
		Color = "Surface",
		Alpha = 0.04,
		Radius = "full",
		GroupTransparency = 1,
		Visible = false,
		ZIndex = 10,
	})
	local scale = Instance.new("UIScale")
	scale.Scale = 0.85
	scale.Parent = btn

	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = UI.White
	stroke.Thickness = 1.5
	stroke.Transparency = 0.1
	stroke.Parent = btn
	local grad = Instance.new("UIGradient")
	Theme.BindGradient(grad, "Accent", "Accent2")
	grad.Parent = stroke
	local spin = TweenService:Create(
		grad,
		TweenInfo.new(3.5, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1),
		{ Rotation = 360 }
	)
	spin:Play()
	maid:Add(function()
		spin:Cancel()
	end)

	local row = UI.Make("Frame", {
		Name = "Row",
		Parent = btn,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Pad = { 9, 16, 0, 0 },
		List = { Dir = "H", Gap = 10, V = "Center" },
	})
	local logo = UI.Make("Frame", {
		Parent = row,
		Size = UDim2.fromOffset(28, 28),
		Color = UI.White,
		Radius = "full",
		LayoutOrder = 1,
		Grad = { Rotation = 40 },
	})
	local spec = ob.Icon or self.Options.Icon
	if spec == nil or spec == "" then
		spec = Util.FirstChar(self.Title)
	end
	local li = Icons.Create(spec, 15, Theme.Colors.OnAccent)
	if li then
		li:Bind("OnAccent")
		li.Root.AnchorPoint = Vector2.new(0.5, 0.5)
		li.Root.Position = UDim2.fromScale(0.5, 0.5)
		li.Root.Parent = logo
	end
	UI.Make("TextLabel", {
		Parent = row,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = ob.Title or self.Title,
		TextSize = 14,
		Weight = "SemiBold",
		TextColor = "Text",
		LayoutOrder = 2,
	})
	if self.ToggleKey then
		local cap = UI.Make("Frame", {
			Parent = row,
			Size = UDim2.fromOffset(0, 20),
			AutomaticSize = Enum.AutomaticSize.X,
			Color = "Input",
			Radius = 6,
			LayoutOrder = 3,
			Pad = { 7, 7, 0, 0 },
			Stroke = {},
		})
		UI.Make("TextLabel", {
			Parent = cap,
			Size = UDim2.fromOffset(0, 20),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = Util.KeyName(self.ToggleKey),
			TextSize = 11,
			Weight = "SemiBold",
			TextColor = "SubText",
		})
	end

	local hit = UI.Make("TextButton", {
		Name = "Hit",
		Parent = btn,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 5,
	})

	local dragging, moved = false, false
	local startPtr = Vector2.new()
	local startPos = btn.Position
	maid:Add(hit.InputBegan:Connect(function(input)
		if Util.IsPress(input) then
			dragging = true
			moved = false
			startPtr = Util.Pointer(input)
			startPos = btn.Position
		end
	end))
	maid:Add(UserInputService.InputChanged:Connect(function(input)
		if dragging and Util.IsMove(input) then
			local delta = Util.Pointer(input) - startPtr
			if delta.Magnitude > 6 then
				moved = true
			end
			if moved then
				btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			end
		end
	end))
	maid:Add(UserInputService.InputEnded:Connect(function(input)
		if dragging and Util.IsPress(input) then
			dragging = false
			if not moved then
				self:Open()
			end
		end
	end))
	maid:Add(hit.MouseEnter:Connect(function()
		Util.Tween(scale, { Scale = 1.05 }, 0.2)
	end))
	maid:Add(hit.MouseLeave:Connect(function()
		Util.Tween(scale, { Scale = 1 }, 0.2)
	end))

	self._openBtn = btn
	self._openBtnScale = scale
end

function Window:_ShowOpenButton(show)
	local btn = self._openBtn
	if not btn then
		return
	end
	local always = self._openBtnOpts and self._openBtnOpts.AlwaysVisible
	show = show or always
	if show then
		btn.Visible = true
		Util.Tween(btn, { GroupTransparency = 0 }, 0.3)
		Util.Tween(self._openBtnScale, { Scale = 1 }, 0.45, Enum.EasingStyle.Back)
	else
		Util.Tween(btn, { GroupTransparency = 1 }, 0.2)
		Util.Tween(self._openBtnScale, { Scale = 0.85 }, 0.2)
		task.delay(0.22, function()
			if not (self._openBtnOpts and self._openBtnOpts.AlwaysVisible) and self._open then
				btn.Visible = false
			end
		end)
	end
end

--// Aura / Blur -------------------------------------------------------------
function Window:SetAura(on)
	self._auraOn = on and true or false
	if on and not self._aura then
		self:_BuildAura(self.Shell)
	end
	if self._aura then
		self._aura.Visible = self._auraOn
	end
end

function Window:SetBlur(on)
	self._blurOn = on and true or false
	self:_UpdateBlur()
end

function Window:_UpdateBlur()
	local want = self._blurOn and self._open
	if want then
		if not self._blur then
			local b = Instance.new("BlurEffect")
			b.Name = "AtomicUIBlur"
			b.Size = 0
			b.Parent = Lighting
			self._blur = b
		end
		Util.Tween(self._blur, { Size = 14 }, 0.4)
	elseif self._blur then
		Util.Tween(self._blur, { Size = 0 }, 0.3)
	end
end

--// Config manager -----------------------------------------------------------
local Config = {}
Config.__index = Config

function Atomic._NewConfig(window)
	return setmetatable({ Window = window, Supported = FS.Supported() }, Config)
end

function Config:_Dir()
	return self.Window.ConfigFolder .. "/configs"
end

function Config:_Clean(name)
	local s = tostring(name or "")
	s = s:gsub("[^%w%-_ ]", "")
	s = s:gsub("^%s+", "")
	s = s:gsub("%s+$", "")
	return s
end

function Config:_Path(name)
	return self:_Dir() .. "/" .. name .. ".json"
end

-- รวมค่าทุก element ที่มี Flag
function Config:Collect()
	local data = {}
	for flag, el in pairs(self.Window.Flags) do
		if type(el._ToConfig) == "function" then
			local ok, value = pcall(el._ToConfig, el)
			if ok then
				data[flag] = value
			end
		end
	end
	return data
end

function Config:Apply(flags)
	for flag, value in pairs(flags or {}) do
		local el = self.Window.Flags[flag]
		if el and type(el._FromConfig) == "function" then
			pcall(el._FromConfig, el, value)
		end
	end
end

function Config:Export()
	return HttpService:JSONEncode({ Version = 1, Flags = self:Collect() })
end

function Config:Import(json)
	local ok, data = pcall(function()
		return HttpService:JSONDecode(json)
	end)
	if not ok or type(data) ~= "table" then
		return false, "Invalid config data"
	end
	self:Apply(data.Flags or data)
	return true
end

function Config:Save(name)
	if not self.Supported then
		return false, "File functions are not available in this executor"
	end
	name = self:_Clean(name)
	if name == "" then
		return false, "Please enter a valid config name"
	end
	local ok, err = pcall(function()
		FS.Ensure(self:_Dir())
		writefile(self:_Path(name), self:Export())
	end)
	if not ok then
		return false, tostring(err)
	end
	return true
end

function Config:Load(name)
	if not self.Supported then
		return false, "File functions are not available in this executor"
	end
	name = self:_Clean(name)
	local path = self:_Path(name)
	if name == "" or not isfile(path) then
		return false, "Config not found"
	end
	local okRead, raw = pcall(readfile, path)
	if not okRead then
		return false, tostring(raw)
	end
	return self:Import(raw)
end

function Config:Delete(name)
	if not self.Supported or type(delfile) ~= "function" then
		return false, "File functions are not available in this executor"
	end
	name = self:_Clean(name)
	local path = self:_Path(name)
	if not isfile(path) then
		return false, "Config not found"
	end
	local ok, err = pcall(delfile, path)
	if not ok then
		return false, tostring(err)
	end
	return true
end

function Config:List()
	local out = {}
	if not self.Supported or type(listfiles) ~= "function" then
		return out
	end
	local dir = self:_Dir()
	local ok, files = pcall(function()
		if not isfolder(dir) then
			return {}
		end
		return listfiles(dir)
	end)
	if ok and type(files) == "table" then
		for _, path in ipairs(files) do
			local name = tostring(path):match("([^/\\]+)%.json$")
			if name then
				out[#out + 1] = name
			end
		end
	end
	table.sort(out)
	return out
end

function Config:_AutoPath()
	return self.Window.ConfigFolder .. "/autoload.txt"
end

function Config:SetAutoLoad(name)
	if not self.Supported then
		return false
	end
	local ok = pcall(function()
		FS.Ensure(self.Window.ConfigFolder)
		writefile(self:_AutoPath(), name and self:_Clean(name) or "")
	end)
	return ok
end

function Config:GetAutoLoad()
	if not self.Supported then
		return nil
	end
	local ok, value = pcall(function()
		if isfile(self:_AutoPath()) then
			return readfile(self:_AutoPath())
		end
		return nil
	end)
	if ok and type(value) == "string" and value ~= "" then
		return value
	end
	return nil
end

-- เรียกหลังสร้าง UI เสร็จ เพื่อโหลด config ที่ตั้ง autoload ไว้
function Config:AutoLoad()
	local name = self:GetAutoLoad()
	if name then
		return self:Load(name), name
	end
	return false, nil
end

--// Settings tab (ธีม / คีย์ลัด / config ในแท็บเดียว) ----------------------------
function Window:BuildSettingsTab(o)
	o = o or {}
	local W = self
	local tab = self:Tab({
		Title = o.Title or "Settings",
		Icon = o.Icon or "settings",
		Desc = o.Desc or "Interface and configuration",
	})

	local ui = tab:Section({ Title = "Interface" })
	ui:Dropdown({
		Title = "Theme",
		Desc = "Change the look of the whole interface",
		Icon = "palette",
		Options = Theme.Order,
		Default = Theme.Name,
		NoInit = true,
		Callback = function(v)
			W:SetTheme(v)
		end,
	})
	local accent1 = ui:Colorpicker({
		Title = "Accent color",
		Desc = "Primary accent",
		Default = Theme.Colors.Accent,
		NoInit = true,
		Callback = function(c)
			Theme.SetAccent(c, nil)
		end,
	})
	local accent2 = ui:Colorpicker({
		Title = "Accent gradient",
		Desc = "Secondary accent used in gradients",
		Default = Theme.Colors.Accent2,
		NoInit = true,
		Callback = function(c)
			Theme.SetAccent(nil, c)
		end,
	})
	self._maid:Add(Theme.Changed:Connect(function()
		accent1:Set(Theme.Colors.Accent, nil, true)
		accent2:Set(Theme.Colors.Accent2, nil, true)
	end))
	ui:Toggle({
		Title = "Aura glow",
		Desc = "Soft animated light behind the window",
		Default = self._auraOn,
		NoInit = true,
		Callback = function(v)
			W:SetAura(v)
		end,
	})
	ui:Toggle({
		Title = "Background blur",
		Desc = "Blur the game while the window is open",
		Default = self._blurOn,
		NoInit = true,
		Callback = function(v)
			W:SetBlur(v)
		end,
	})
	ui:Keybind({
		Title = "Toggle key",
		Desc = "Show or hide this window",
		Mode = "None",
		Default = self.ToggleKey,
		Icon = "keyboard",
		OnChange = function(key)
			W:SetToggleKey(key)
		end,
	})
	ui:Dropdown({
		Title = "Notification position",
		Options = { "TopRight", "TopLeft", "BottomRight", "BottomLeft", "TopCenter", "BottomCenter" },
		Default = Atomic.NotifyPosition,
		NoInit = true,
		Callback = function(v)
			Atomic.NotifyPosition = v
			Atomic:Notify({ Title = "Notifications", Content = "New notifications will appear here.", Duration = 3 })
		end,
	})

	local cfg = tab:Section({ Title = "Configuration" })
	if not self.Config.Supported then
		cfg:Paragraph({
			Title = "Config storage unavailable",
			Desc = "Your executor does not expose file functions (writefile / readfile), so configs cannot be saved.",
			Icon = "alert",
		})
	else
		local nameInput = cfg:Input({
			Title = "Config name",
			Desc = "Letters, numbers, dashes and spaces",
			Placeholder = "my-config",
			NoInit = true,
		})
		local selected = nil
		local autoToggle
		local dropdown = cfg:Dropdown({
			Title = "Saved configs",
			Options = self.Config:List(),
			Placeholder = "Select a config",
			NoInit = true,
			Callback = function(v)
				selected = v
				if autoToggle then
					autoToggle:Set(v ~= nil and W.Config:GetAutoLoad() == v, true)
				end
			end,
		})
		local function refresh()
			dropdown:Refresh(W.Config:List(), true)
		end
		local function report(ok, err, okText)
			if ok then
				Atomic:Notify({ Title = "Config", Content = okText, Type = "success", Duration = 3 })
			else
				Atomic:Notify({ Title = "Config error", Content = tostring(err), Type = "error", Duration = 4 })
			end
		end
		cfg:Button({
			Title = "Save config",
			Desc = "Saves under the typed name (or overwrites the selected one)",
			Icon = "download",
			Style = "Primary",
			Callback = function()
				local name = nameInput:Get()
				if name == "" then
					name = selected or ""
				end
				local ok, err = W.Config:Save(name)
				report(ok, err, "Saved \"" .. W.Config:_Clean(name) .. "\"")
				if ok then
					refresh()
					dropdown:Set(W.Config:_Clean(name), true)
					selected = W.Config:_Clean(name)
				end
			end,
		})
		cfg:Button({
			Title = "Load config",
			Desc = "Apply the selected config",
			Icon = "folder",
			Callback = function()
				if not selected then
					report(false, "Select a config first")
					return
				end
				local ok, err = W.Config:Load(selected)
				report(ok, err, "Loaded \"" .. selected .. "\"")
			end,
		})
		cfg:Button({
			Title = "Delete config",
			Desc = "Permanently remove the selected config",
			Icon = "trash",
			Style = "Danger",
			Callback = function()
				if not selected then
					report(false, "Select a config first")
					return
				end
				local name = selected
				W:Dialog({
					Title = "Delete config?",
					Content = "\"" .. name .. "\" will be removed permanently.",
					Type = "warning",
					Buttons = {
						{ Title = "Cancel" },
						{
							Title = "Delete",
							Style = "Danger",
							Callback = function()
								local ok, err = W.Config:Delete(name)
								report(ok, err, "Deleted \"" .. name .. "\"")
								if ok then
									selected = nil
									dropdown:Set(nil, true)
									refresh()
								end
							end,
						},
					},
				})
			end,
		})
		autoToggle = cfg:Toggle({
			Title = "Autoload selected",
			Desc = "Load the selected config automatically next time",
			NoInit = true,
			Callback = function(v)
				if v then
					if not selected then
						report(false, "Select a config first")
						autoToggle:Set(false, true)
						return
					end
					W.Config:SetAutoLoad(selected)
					report(true, nil, "\"" .. selected .. "\" will load on start")
				else
					W.Config:SetAutoLoad(nil)
				end
			end,
		})
		cfg:Button({
			Title = "Refresh list",
			Icon = "list",
			Callback = refresh,
		})
	end

	local danger = tab:Section({ Title = "Danger zone", Opened = false })
	danger:Button({
		Title = "Unload interface",
		Desc = "Remove this window and stop all its connections",
		Icon = "power",
		Style = "Danger",
		Callback = function()
			W:Dialog({
				Title = "Unload interface?",
				Content = "The window will be destroyed. You will have to execute the script again to bring it back.",
				Type = "error",
				Buttons = {
					{ Title = "Cancel" },
					{
						Title = "Unload",
						Style = "Danger",
						Callback = function()
							W:Destroy()
						end,
					},
				},
			})
		end,
	})

	return tab
end

--// Notifications -----------------------------------------------------------
local Notify = { _gui = nil, _hosts = {}, _active = {}, _counter = 0 }

local NotifyTypes = {
	info = { Key = "Accent2", Icon = "info" },
	success = { Key = "Success", Icon = "check" },
	warning = { Key = "Warning", Icon = "alert" },
	error = { Key = "Danger", Icon = "x" },
}

local NotifyPositions = {
	TopRight = { ax = 1, ay = 0, v = "Top", h = "Right", sx = 380, sy = 0, mx = -16, my = 16 },
	TopLeft = { ax = 0, ay = 0, v = "Top", h = "Left", sx = -380, sy = 0, mx = 16, my = 16 },
	BottomRight = { ax = 1, ay = 1, v = "Bottom", h = "Right", sx = 380, sy = 0, mx = -16, my = -16 },
	BottomLeft = { ax = 0, ay = 1, v = "Bottom", h = "Left", sx = -380, sy = 0, mx = 16, my = -16 },
	TopCenter = { ax = 0.5, ay = 0, v = "Top", h = "Center", sx = 0, sy = -90, mx = 0, my = 16 },
	BottomCenter = { ax = 0.5, ay = 1, v = "Bottom", h = "Center", sx = 0, sy = 90, mx = 0, my = -16 },
}

function Notify._Gui()
	if Notify._gui and Notify._gui.Parent then
		return Notify._gui
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "AtomicUI_Notify_" .. Util.Random(6)
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.IgnoreGuiInset = false
	gui.DisplayOrder = 1100
	Env.Mount(gui)
	Notify._gui = gui
	Notify._hosts = {}
	return gui
end

function Notify._Host(name)
	local spec = NotifyPositions[name] or NotifyPositions.BottomRight
	local existing = Notify._hosts[name]
	if existing and existing.Parent then
		return existing, spec
	end
	local gui = Notify._Gui()
	local vp = gui.AbsoluteSize
	local width = 340
	if vp.X > 0 then
		width = math.min(340, vp.X - 24)
	end
	local host = UI.Make("Frame", {
		Name = "Host_" .. name,
		Parent = gui,
		AnchorPoint = Vector2.new(spec.ax, spec.ay),
		Position = UDim2.new(spec.ax, spec.mx, spec.ay, spec.my),
		Size = UDim2.new(0, width, 1, -32),
		BackgroundTransparency = 1,
		List = { Dir = "V", Gap = 8, H = spec.h, V = spec.v },
	})
	Notify._hosts[name] = host
	Notify._active[name] = Notify._active[name] or {}
	return host, spec
end

--[[
	Atomic:Notify{ Title, Content, Type = info|success|warning|error, Duration, Icon,
		Position, Buttons = { { Title, Style, Callback } }, Callback (คลิกการ์ด), OnClose }
	คืน handle { Close, SetTitle, SetContent }
]]
function Atomic:Notify(o)
	if type(o) == "string" then
		o = { Content = o }
	end
	o = o or {}

	local posName = o.Position or Atomic.NotifyPosition
	local host, spec = Notify._Host(posName)
	local kind = NotifyTypes[string.lower(o.Type or "info")] or NotifyTypes.info
	local duration = o.Duration
	if duration == nil then
		duration = 4.5
	end
	local nmaid = Maid.new()
	Notify._counter = Notify._counter + 1
	local order = Notify._counter

	-- จำกัดจำนวนที่ค้างบนจอ
	local active = Notify._active[posName]
	if #active >= 6 then
		local oldest = table.remove(active, 1)
		if oldest and oldest.Close then
			oldest.Close()
		end
	end

	local width = math.min(320, math.max(host.AbsoluteSize.X, 200))
	if host.AbsoluteSize.X <= 0 then
		width = 320
	end

	local wrapper = UI.Make("Frame", {
		Name = "Notice",
		Parent = host,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
		LayoutOrder = order,
	})
	local card = UI.Make("CanvasGroup", {
		Name = "Card",
		Parent = wrapper,
		AnchorPoint = Vector2.new(spec.ax, 0),
		Position = UDim2.new(spec.ax, spec.sx, 0, spec.sy),
		Size = UDim2.fromOffset(width, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Color = "Overlay",
		Radius = 12,
		GroupTransparency = 1,
		Stroke = { Alpha = "StrokeStrong" },
	})

	UI.Make("Frame", {
		Name = "Stripe",
		Parent = card,
		Size = UDim2.new(0, 3, 1, 0),
		Color = kind.Key,
		ZIndex = 3,
	})

	local hit = UI.Make("TextButton", {
		Name = "Hit",
		Parent = card,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 1,
	})

	local body = UI.Make("Frame", {
		Name = "Body",
		Parent = card,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Pad = { 18, 14, 13, 15 },
		List = { Dir = "V", Gap = 6 },
		ZIndex = 2,
	})

	local head = UI.Make("Frame", {
		Name = "Head",
		Parent = body,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		List = { Dir = "H", Gap = 10, V = "Center" },
	})
	local bubble = UI.Make("Frame", {
		Name = "Bubble",
		Parent = head,
		Size = UDim2.fromOffset(24, 24),
		Color = kind.Key,
		Alpha = 0.82,
		Radius = "full",
		LayoutOrder = 1,
	})
	local bi = Icons.Create(o.Icon or kind.Icon, 14, Theme.Colors[kind.Key])
	if bi then
		bi:Bind(kind.Key)
		bi.Root.AnchorPoint = Vector2.new(0.5, 0.5)
		bi.Root.Position = UDim2.fromScale(0.5, 0.5)
		bi.Root.Parent = bubble
	end
	local titleLabel = UI.Make("TextLabel", {
		Name = "Title",
		Parent = head,
		Size = UDim2.new(1, -34, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = o.Title or "Notice",
		TextSize = 14,
		Weight = "SemiBold",
		TextColor = "Text",
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Center,
		LayoutOrder = 2,
	})
	local msgLabel = nil
	if o.Content and o.Content ~= "" then
		msgLabel = UI.Make("TextLabel", {
			Name = "Message",
			Parent = body,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = tostring(o.Content),
			TextSize = 13,
			Weight = "Regular",
			TextColor = "SubText",
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			RichText = o.RichText == true,
			LayoutOrder = 2,
			Pad = { 34, 0, 0, 0 },
		})
	end

	if o.Buttons and #o.Buttons > 0 then
		local row = UI.Make("Frame", {
			Name = "Buttons",
			Parent = body,
			Size = UDim2.new(1, 0, 0, 30),
			BackgroundTransparency = 1,
			LayoutOrder = 3,
			Pad = { 34, 0, 4, 0 },
			List = { Dir = "H", Gap = 6, V = "Center" },
		})
		for i, b in ipairs(o.Buttons) do
			UI.PillButton(row, {
				Text = b.Title or b.Text or "OK",
				Icon = b.Icon,
				Style = b.Style,
				Height = 28,
				LayoutOrder = i,
				Callback = function()
					Util.Fire(b.Callback)
					if not b.KeepOpen then
						nmaid.__dismiss()
					end
				end,
			}, nmaid)
		end
	end

	local progress = nil
	if duration > 0 then
		progress = UI.Make("Frame", {
			Name = "Progress",
			Parent = card,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 2),
			Color = kind.Key,
			Alpha = 0.25,
			ZIndex = 3,
		})
	end

	local closed = false
	local hovering = false
	local handle = {}

	local function dismiss()
		if closed then
			return
		end
		closed = true
		local i = Util.Find(active, handle)
		if i then
			table.remove(active, i)
		end
		Util.Tween(
			card,
			{ Position = UDim2.new(spec.ax, spec.sx, 0, spec.sy), GroupTransparency = 1 },
			0.32,
			Enum.EasingStyle.Quint,
			Enum.EasingDirection.In
		)
		task.delay(0.2, function()
			if wrapper.Parent then
				Util.Tween(wrapper, { Size = UDim2.new(1, 0, 0, 0) }, 0.3, Enum.EasingStyle.Quint)
			end
		end)
		task.delay(0.55, function()
			nmaid:Clean()
			wrapper:Destroy()
		end)
		Util.Fire(o.OnClose)
	end
	nmaid.__dismiss = dismiss
	handle.Close = dismiss
	table.insert(active, handle)

	function handle:SetTitle(text)
		titleLabel.Text = tostring(text)
	end
	function handle:SetContent(text)
		if msgLabel then
			msgLabel.Text = tostring(text)
		end
	end

	nmaid:Add(hit.MouseEnter:Connect(function()
		hovering = true
	end))
	nmaid:Add(hit.MouseLeave:Connect(function()
		hovering = false
	end))
	nmaid:Add(hit.MouseButton1Click:Connect(function()
		if o.Buttons and #o.Buttons > 0 then
			return
		end
		Util.Fire(o.Callback)
		dismiss()
	end))

	-- วัดความสูงจริง แล้วค่อยเลื่อนเข้า
	task.spawn(function()
		local h = 0
		for _ = 1, 30 do
			RunService.Heartbeat:Wait()
			h = card.AbsoluteSize.Y
			if h > 0 or closed then
				break
			end
		end
		if closed then
			return
		end
		if h <= 0 then
			h = 64
		end
		Util.Tween(wrapper, { Size = UDim2.new(1, 0, 0, h) }, 0.4, Enum.EasingStyle.Quint)
		Util.Tween(card, { Position = UDim2.new(spec.ax, 0, 0, 0), GroupTransparency = 0 }, 0.5, Enum.EasingStyle.Quint)

		if duration > 0 then
			local remaining = duration
			local last = os.clock()
			while remaining > 0 and not closed do
				RunService.Heartbeat:Wait()
				local now = os.clock()
				if not hovering then
					remaining = remaining - (now - last)
				end
				last = now
				if progress and progress.Parent then
					progress.Size = UDim2.new(Util.Clamp(remaining / duration, 0, 1), 0, 0, 2)
				end
			end
			dismiss()
		end
	end)

	return handle
end

-- ปิด notification ทั้งหมด
function Atomic:ClearNotifications()
	for _, list in pairs(Notify._active) do
		local copy = {}
		for i, h in ipairs(list) do
			copy[i] = h
		end
		for _, h in ipairs(copy) do
			h.Close()
		end
	end
end

--// Library-level API --------------------------------------------------------
function Atomic:AddTheme(name, def)
	Theme.Add(name, def)
	return self
end

function Atomic:SetTheme(name)
	return Theme.Apply(name, false)
end

function Atomic:GetTheme()
	return Theme.Name
end

function Atomic:SetAccent(a, b)
	Theme.SetAccent(a, b)
end

function Atomic:GetThemes()
	return Util.Copy(Theme.Order)
end

function Atomic:RegisterIcon(name, spec)
	Icons.Register(name, spec)
end

-- ทำลายทุกหน้าต่าง + notification
function Atomic:DestroyAll()
	local copy = {}
	for i, w in ipairs(Atomic.Windows) do
		copy[i] = w
	end
	for _, w in ipairs(copy) do
		pcall(function()
			w:Destroy()
		end)
	end
	pcall(function()
		Atomic:ClearNotifications()
	end)
	if Notify._gui then
		pcall(function()
			Notify._gui:Destroy()
		end)
		Notify._gui = nil
		Notify._hosts = {}
	end
end

Atomic.Util = Util
Atomic.Theme = Theme
Atomic.Icons = Icons
Atomic.Signal = Signal
Atomic.Maid = Maid
Atomic.Env = Env

--// Legacy HUD kit (v1) ------------------------------------------------------
-- ชุดเดิมที่สกัดจากสคริปต์ต้นฉบับ (Display / Hud / Bar / Label / Nameplate / Scope / Container)
-- ยังใช้งานได้เหมือนเดิม 100% - ห่อใน do-block เพื่อไม่ให้ชื่อชนกับส่วนใหม่
do
----------------------------------------------------------------------
-- Scope
----------------------------------------------------------------------
local Scope = {}
Scope.__index = Scope

local function formatCleanupError(err)
	local ok, text = pcall(tostring, err)
	if ok then
		return text
	end
	return "Cleanup failed with an unprintable error"
end

local function dispose(resource)
	local kind = typeof(resource)
	if kind == "RBXScriptConnection" then
		resource:Disconnect()
	elseif kind == "Instance" then
		resource:Destroy()
	elseif kind == "thread" then
		if coroutine.running() ~= resource then
			pcall(task.cancel, resource)
		end
	elseif kind == "function" then
		resource()
	elseif type(resource.disconnect) == "function" then
		resource:disconnect()
	elseif type(resource.Disconnect) == "function" then
		resource:Disconnect()
	elseif type(resource.destroy) == "function" then
		resource:destroy()
	else
		resource:Destroy()
	end
end

function Scope.new()
	return setmetatable({ _tasks = {}, _isDestroyed = false }, Scope)
end

-- เพิ่มสิ่งที่ต้อง cleanup (ถ้า scope ถูกทำลายไปแล้ว จะ cleanup ทันที)
function Scope:add(item)
	if self._isDestroyed then
		dispose(item)
	else
		table.insert(self._tasks, item)
	end
	return item
end

function Scope:child()
	local scope = Scope.new()
	self:add(scope)
	return scope
end

function Scope:forget(item)
	for index, entry in ipairs(self._tasks) do
		if entry == item then
			table.remove(self._tasks, index)
			return true
		end
	end
	return false
end

function Scope:isDestroyed()
	return self._isDestroyed
end

-- cleanup แบบย้อนลำดับ (ตัวหลังสุดก่อน) ถ้ามี error จะเก็บตัวแรกแล้ว throw หลังทำครบ
function Scope:destroy()
	self._isDestroyed = true
	local tasks = self._tasks
	self._tasks = {}
	local cleanupError = nil
	for index = #tasks, 1, -1 do
		local ok, err = pcall(dispose, tasks[index])
		if not ok and cleanupError == nil then
			cleanupError = formatCleanupError(err)
		end
	end
	if cleanupError then
		error(cleanupError, 0)
	end
end
Scope.Destroy = Scope.destroy

Atomic.Scope = Scope

----------------------------------------------------------------------
-- Container
----------------------------------------------------------------------
local Container = {}

-- ใช้ gethui() ถ้ามี ไม่งั้นใช้ PlayerGui
function Container.get()
	local ok, container = pcall(function()
		return gethui()
	end)
	if ok and typeof(container) == "Instance" then
		return container
	end
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

Atomic.Container = Container

----------------------------------------------------------------------
-- Display (HUD ดิบ: ScreenGui + title + features)
----------------------------------------------------------------------
local Display = {}

local DISPLAY_TITLE_COLOR = Color3.fromRGB(240, 240, 240)
local DISPLAY_STROKE_COLOR = Color3.new(0, 0, 0)
local DISPLAY_FONT = Font.new(
	"rbxasset://fonts/families/SourceSansPro.json",
	Enum.FontWeight.Bold,
	Enum.FontStyle.Normal
)

local function createDisplayLabel(parent, textSize, layoutOrder)
	local label = Instance.new("TextLabel")
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.Size = UDim2.fromScale(1, 0)
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.FontFace = DISPLAY_FONT
	label.TextSize = textSize
	label.TextColor3 = DISPLAY_TITLE_COLOR
	label.TextStrokeTransparency = 0.55
	label.TextStrokeColor3 = DISPLAY_STROKE_COLOR
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextYAlignment = Enum.TextYAlignment.Top
	label.LineHeight = 1.05
	label.Text = ""
	label.LayoutOrder = layoutOrder
	label.Parent = parent
	return label
end

local function addDisplayListLayout(parent)
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 2)
	layout.Parent = parent
end

--[[
    Display.new(parent?) -> display
    display:Update({
        isEnabled  = boolean,
        title      = string,
        titleColor = Color3,
        features   = string (รองรับ RichText),
        position   = UDim2,
    })
    display:Destroy()
]]
function Display.new(parent)
	local uiScope = Scope.new()

	local screenGui = Instance.new("ScreenGui")
	screenGui.IgnoreGuiInset = true
	screenGui.ResetOnSpawn = false
	screenGui.DisplayOrder = 9999
	screenGui.Enabled = false
	uiScope:add(screenGui)

	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Size = UDim2.fromOffset(460, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.BackgroundTransparency = 1
	frame.Parent = screenGui

	addDisplayListLayout(frame)

	local title = createDisplayLabel(frame, 15, 1)
	local features = createDisplayLabel(frame, 13, 2)
	features.RichText = true

	screenGui.Parent = parent or Container.get()

	local self = {
		ScreenGui = screenGui,
		Frame = frame,
		Title = title,
		Features = features,
	}

	function self:Update(state)
		if screenGui.Enabled ~= state.isEnabled then
			screenGui.Enabled = state.isEnabled
		end
		if not state.isEnabled then
			return
		end
		if frame.Position ~= state.position then
			frame.Position = state.position
		end
		if title.Text ~= state.title then
			title.Text = state.title
		end
		if title.TextColor3 ~= state.titleColor then
			title.TextColor3 = state.titleColor
		end
		if features.Text ~= state.features then
			features.Text = state.features
		end
	end

	function self:Destroy()
		uiScope:destroy()
	end

	self.update = self.Update
	self.destroy = self.Destroy

	return self
end

Atomic.Display = Display

----------------------------------------------------------------------
-- Hud (title + target + รายการฟีเจอร์ on/off)
----------------------------------------------------------------------
local Hud = {}
Hud.__index = Hud

local HUD_DEFAULT_POSITION = UDim2.new(0.5, 0, 0.5, 300)
local HUD_WHITE = Color3.new(1, 1, 1)
local HUD_GRAY = Color3.fromRGB(150, 150, 150)

local function colored(text, color)
	return string.format('<font color="#%s">%s</font>', color:ToHex(), text)
end

local function formatTarget(target, distance, color)
	if not target then
		return string.format("target %s", tostring(colored("nil", color)))
	end
	local text = string.format("target %s", tostring(colored(target, color)))
	if not distance then
		return text
	end
	return text .. " " .. colored(string.format("(distance: %s)", tostring(math.floor(distance + 0.5))), color)
end

-- แปลงเปอร์เซ็นต์ 0-100 -> scale 0-1 (ค่าที่ไม่ใช่ตัวเลข / NaN จะคืน nil)
local function readPosition(value)
	if type(value) ~= "number" then
		return nil
	end
	if value ~= value then
		return nil
	end
	return math.clamp(value, 0, 100) / 100
end

--[[
    Hud.new(options?) -> hud
      options:
        Parent        Instance        (ค่าเริ่มต้น: Container.get())
        Enabled       boolean         (true)
        Title         string          ("atomic")
        PrimaryColor  Color3          (ขาว)  สีของ title และสถานะ "on"
        TargetColor   Color3          (ขาว)  สีของบรรทัด target
        Position      {X=,Y=}         เปอร์เซ็นต์ 0-100 (ไม่ใส่ = กลางจอ + 300px)
        Interval      number          (0.1)  ความถี่อัปเดต (วินาที)
        AutoUpdate    boolean         (true) ผูก Heartbeat อัตโนมัติ
]]
function Hud.new(options)
	options = options or {}

	local self = setmetatable({}, Hud)
	self._scope = Scope.new()
	self._features = {}
	self._elapsed = options.Interval or 0.1
	self._interval = options.Interval or 0.1

	self.Enabled = options.Enabled ~= false
	self.Title = options.Title or "atomic"
	self.PrimaryColor = options.PrimaryColor or HUD_WHITE
	self.TargetColor = options.TargetColor or HUD_WHITE
	self.Position = options.Position
	self.Target = nil
	self.Distance = nil

	self.Display = Display.new(options.Parent)
	self._scope:add(function()
		self.Display:Destroy()
	end)

	if options.AutoUpdate ~= false then
		self._scope:add(RunService.Heartbeat:Connect(function(delta)
			self._elapsed = self._elapsed + delta
			if self._elapsed < self._interval then
				return
			end
			self._elapsed = 0
			self:Render()
		end))
	end

	return self
end

-- เพิ่มฟีเจอร์ในลิสต์ (เช่น "silent aim") -> คืน feature object
function Hud:AddFeature(label, options)
	options = options or {}
	local feature = {
		Label = label,
		Listed = options.Listed ~= false, -- แสดงในลิสต์หรือไม่
		Active = options.Active == true,  -- on / off
	}
	function feature:SetActive(value)
		self.Active = value and true or false
	end
	function feature:SetListed(value)
		self.Listed = value and true or false
	end
	function feature:IsActive()
		return self.Active
	end
	table.insert(self._features, feature)
	return feature
end

function Hud:RemoveFeature(feature)
	for index, entry in ipairs(self._features) do
		if entry == feature then
			table.remove(self._features, index)
			return true
		end
	end
	return false
end

-- ตั้ง target ที่จะโชว์บรรทัดแรก (name = nil -> "target nil")
function Hud:SetTarget(name, distance)
	self.Target = name
	self.Distance = distance
end

function Hud:SetTitle(text)
	self.Title = text
end

function Hud:SetPrimaryColor(color)
	self.PrimaryColor = color
end

function Hud:SetTargetColor(color)
	self.TargetColor = color
end

-- percent 0-100
function Hud:SetPosition(x, y)
	self.Position = { X = x, Y = y }
end

function Hud:SetEnabled(value)
	self.Enabled = value and true or false
end

function Hud:_position()
	local pos = self.Position
	if type(pos) == "table" then
		local x = readPosition(pos.X)
		local y = readPosition(pos.Y)
		if x and y then
			return UDim2.fromScale(x, y)
		end
	end
	return HUD_DEFAULT_POSITION
end

function Hud:_formatFeatures()
	local lines = {}
	table.insert(lines, formatTarget(self.Target, self.Distance, self.TargetColor))
	for _, feature in ipairs(self._features) do
		if feature.Listed then
			local status = colored("off", HUD_GRAY)
			if feature.Active then
				status = colored("on", self.PrimaryColor)
			end
			table.insert(lines, string.format("%s %s", tostring(feature.Label), tostring(status)))
		end
	end
	return table.concat(lines, "\n")
end

-- วาดใหม่ 1 ครั้ง (เรียกเองได้ถ้าปิด AutoUpdate)
function Hud:Render()
	self.Display:Update({
		isEnabled = self.Enabled,
		title = self.Title,
		titleColor = self.PrimaryColor,
		features = self:_formatFeatures(),
		position = self:_position(),
	})
end

function Hud:Destroy()
	self._scope:destroy()
end
Hud.destroy = Hud.Destroy

Atomic.Hud = Hud

----------------------------------------------------------------------
-- Bar (health / armor / progress)
----------------------------------------------------------------------
local Bar = {}
Bar.__index = Bar

local BAR_BACKGROUND_COLOR = Color3.new(0, 0, 0)
local BAR_STROKE_COLOR = Color3.new(0, 0, 0)
local BAR_TWEEN_INFO = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

--[[
    Bar.new(parent, size, layoutOrder, withStroke) -> bar
    bar:Set(fraction)        0-1 (tween 0.15s Quad Out)
    bar:Paint(low, high)     ไล่สี low -> high ตามสัดส่วนปัจจุบัน
]]
function Bar.new(parent, size, layoutOrder, withStroke)
	local frame = Instance.new("Frame")
	frame.Size = size
	frame.BackgroundColor3 = BAR_BACKGROUND_COLOR
	frame.BackgroundTransparency = 0.35
	frame.BorderSizePixel = 0
	frame.LayoutOrder = layoutOrder or 0

	if withStroke then
		local stroke = Instance.new("UIStroke")
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.LineJoinMode = Enum.LineJoinMode.Miter
		stroke.Color = BAR_STROKE_COLOR
		stroke.Thickness = 1
		stroke.Parent = frame
	end

	frame.Parent = parent

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BorderSizePixel = 0
	fill.Parent = frame

	return setmetatable({ frame = frame, fill = fill, fraction = 1 }, Bar)
end

function Bar:Set(newValue)
	local fraction = 0
	if newValue == newValue then
		fraction = math.clamp(newValue, 0, 1)
	end
	if fraction == self.fraction then
		return
	end
	self.fraction = fraction
	TweenService:Create(self.fill, BAR_TWEEN_INFO, { Size = UDim2.fromScale(fraction, 1) }):Play()
end

function Bar:Paint(lowColor, highColor)
	local color = lowColor:Lerp(highColor, self.fraction)
	if self.fill.BackgroundColor3 ~= color then
		self.fill.BackgroundColor3 = color
	end
end

function Bar:SetVisible(value)
	self.frame.Visible = value
end

function Bar:Destroy()
	self.frame:Destroy()
end

-- รองรับรูปแบบเรียกแบบฟังก์ชัน (เหมือนต้นฉบับ): Bar.set(bar, v) / Bar.paint(bar, low, high)
Bar.set = function(bar, value)
	return Bar.Set(bar, value)
end
Bar.paint = function(bar, low, high)
	return Bar.Paint(bar, low, high)
end

Atomic.Bar = Bar

----------------------------------------------------------------------
-- Label (TextLabel สไตล์ billboard)
----------------------------------------------------------------------
local Label = {}

Label.WIDTH = 110
Label.HEIGHT = 14
Label.GAP = 3
Label.OFFSET = Vector3.new(0, -3.5, 0)

local LABEL_FONT = Font.new(
	"rbxasset://fonts/families/SourceSansPro.json",
	Enum.FontWeight.Heavy,
	Enum.FontStyle.Normal
)

function Label.new(parent, layoutOrder)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, Label.HEIGHT)
	label.BackgroundTransparency = 1
	label.FontFace = LABEL_FONT
	label.TextSize = 13
	label.TextStrokeTransparency = 0
	label.TextStrokeColor3 = Color3.new(0, 0, 0)
	label.RichText = false
	label.Text = ""
	label.LayoutOrder = layoutOrder or 0
	label.Parent = parent
	return label
end

Atomic.Label = Label

----------------------------------------------------------------------
-- Nameplate (Billboard: ชื่อ + health bar + armor bar + detail)
----------------------------------------------------------------------
local Nameplate = {}
Nameplate.__index = Nameplate

--[[
    Nameplate.new(options) -> nameplate
      options:
        Parent      Instance   (ค่าเริ่มต้น: Container.get())
        Adornee     Instance   BasePart / Attachment ที่จะให้ billboard ติด
        Text        string     ข้อความชื่อ
        Detailed    boolean    สร้าง label รายละเอียดหลายบรรทัดด้วย (false)
        ShowName    boolean    (true)
        ShowHealth  boolean    (true)
        ShowArmor   boolean    (true)
        NameColor   Color3     (ขาว)
        HighlightColor Color3  สีชื่อตอน highlight (ขาว)
        HealthColors {Low=Color3, High=Color3}
        ArmorColors  {Low=Color3, High=Color3}
]]
function Nameplate.new(options)
	options = options or {}

	local width, height, gap = Label.WIDTH, Label.HEIGHT, Label.GAP

	local self = setmetatable({}, Nameplate)
	self._scope = Scope.new()
	self._visible = false
	self._highlight = false

	self.ShowName = options.ShowName ~= false
	self.ShowHealth = options.ShowHealth ~= false
	self.ShowArmor = options.ShowArmor ~= false
	self.NameColor = options.NameColor or Color3.new(1, 1, 1)
	self.HighlightColor = options.HighlightColor or Color3.new(1, 1, 1)
	self.HealthColors = options.HealthColors
		or { Low = Color3.fromRGB(255, 60, 60), High = Color3.fromRGB(60, 255, 60) }
	self.ArmorColors = options.ArmorColors
		or { Low = Color3.fromRGB(60, 60, 255), High = Color3.fromRGB(60, 200, 255) }

	local billboardGui = Instance.new("BillboardGui")
	billboardGui.AlwaysOnTop = true
	billboardGui.LightInfluence = 0
	billboardGui.ResetOnSpawn = false
	billboardGui.MaxDistance = math.huge
	billboardGui.Size = UDim2.fromOffset(width, height + (gap + 4) * 2 + 1)
	billboardGui.StudsOffset = Label.OFFSET
	billboardGui.Enabled = false
	self._scope:add(billboardGui)

	local listLayout = Instance.new("UIListLayout")
	listLayout.FillDirection = Enum.FillDirection.Vertical
	listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Padding = UDim.new(0, gap)
	listLayout.Parent = billboardGui

	local nameLabel = Label.new(billboardGui, 1)
	nameLabel.Text = options.Text or ""
	nameLabel.TextColor3 = self.NameColor

	local detailLabel = nil
	if options.Detailed then
		detailLabel = Label.new(billboardGui, 4)
		detailLabel.Visible = false
	end

	local barSize = UDim2.new(1, -2, 0, 4)
	local healthBar = Bar.new(billboardGui, barSize, 2, true)
	local armorBar = Bar.new(billboardGui, barSize, 3, true)

	billboardGui.Parent = options.Parent or Container.get()
	if options.Adornee then
		billboardGui.Adornee = options.Adornee
	end

	self.Gui = billboardGui
	self.NameLabel = nameLabel
	self.DetailLabel = detailLabel
	self.HealthBar = healthBar
	self.ArmorBar = armorBar
	self._hasDetail = false

	nameLabel.Visible = self.ShowName
	healthBar.frame.Visible = self.ShowHealth
	armorBar.frame.Visible = self.ShowArmor
	self:_repaint()

	return self
end

function Nameplate:_repaint()
	self.HealthBar:Paint(self.HealthColors.Low, self.HealthColors.High)
	self.ArmorBar:Paint(self.ArmorColors.Low, self.ArmorColors.High)
end

function Nameplate:SetAdornee(adornee)
	self.Gui.Adornee = adornee
end

function Nameplate:SetText(text)
	if self.NameLabel.Text ~= text then
		self.NameLabel.Text = text
	end
end

-- detail หลายบรรทัด (ใช้ได้เมื่อสร้างด้วย Detailed = true)
function Nameplate:SetDetail(text)
	local detailLabel = self.DetailLabel
	if not detailLabel then
		return
	end
	local width, height, gap = Label.WIDTH, Label.HEIGHT, Label.GAP
	local hasDetail = text ~= ""
	self._hasDetail = hasDetail
	detailLabel.Text = text
	detailLabel.Visible = hasDetail
	local _, lineCount = string.gsub(text, "\n", "")
	detailLabel.Size = UDim2.new(1, 0, 0, (lineCount + 1) * height)
	local guiHeight = height + (gap + 4) * 2 + 1
	if hasDetail then
		guiHeight = guiHeight + ((lineCount + 1) * height + gap)
	end
	self.Gui.Size = UDim2.fromOffset(width, guiHeight)
	detailLabel.TextColor3 = self.NameLabel.TextColor3
end

function Nameplate:SetHealth(fraction)
	self.HealthBar:Set(fraction)
	self:_repaint()
end

function Nameplate:SetArmor(fraction)
	self.ArmorBar:Set(fraction)
	self:_repaint()
end

function Nameplate:SetHealthColors(low, high)
	self.HealthColors = { Low = low, High = high }
	self:_repaint()
end

function Nameplate:SetArmorColors(low, high)
	self.ArmorColors = { Low = low, High = high }
	self:_repaint()
end

function Nameplate:SetNameColor(color)
	self.NameColor = color
	self:_applyNameColor()
end

function Nameplate:SetHighlightColor(color)
	self.HighlightColor = color
	self:_applyNameColor()
end

-- เปลี่ยนสีชื่อเป็น HighlightColor (เช่นตอนเป็นเป้าหมาย)
function Nameplate:SetHighlighted(value)
	self._highlight = value and true or false
	self:_applyNameColor()
end

function Nameplate:_applyNameColor()
	local color = self._highlight and self.HighlightColor or self.NameColor
	self.NameLabel.TextColor3 = color
	if self.DetailLabel then
		self.DetailLabel.TextColor3 = color
	end
end

-- เลือกว่าจะโชว์ส่วนไหน
function Nameplate:SetElements(showName, showHealth, showArmor)
	self.ShowName = showName
	self.ShowHealth = showHealth
	self.ShowArmor = showArmor
	self.NameLabel.Visible = showName
	self.HealthBar.frame.Visible = showHealth
	self.ArmorBar.frame.Visible = showArmor
	self:_repaint()
end

-- โชว์/ซ่อนทั้ง billboard (โชว์ได้ก็ต่อเมื่อมี element อย่างน้อย 1 อย่าง และมี Adornee)
function Nameplate:SetVisible(value)
	local shouldShow = value
		and self.Gui.Adornee ~= nil
		and (self.ShowName or self.ShowHealth or self.ShowArmor or self._hasDetail)
	shouldShow = shouldShow and true or false
	if shouldShow ~= self._visible then
		self._visible = shouldShow
		self.Gui.Enabled = shouldShow
	end
end

function Nameplate:Destroy()
	self._scope:destroy()
end
Nameplate.destroy = Nameplate.Destroy

Atomic.Nameplate = Nameplate

----------------------------------------------------------------------
end

--// Export -------------------------------------------------------------------
if type(getgenv) == "function" then
	local genv = getgenv()
	local previous = genv.AtomicUI
	if previous and previous ~= Atomic and type(previous.DestroyAll) == "function" then
		pcall(previous.DestroyAll, previous)
	end
	genv.AtomicUI = Atomic
end

return Atomic
