if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local Stats = game:GetService("Stats")
local TextService = game:GetService("TextService")
local GuiService = game:GetService("GuiService")
local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	LocalPlayer = Players.LocalPlayer
end

local env = (getgenv and getgenv()) or _G
if env.__MystrixUI then
	pcall(function() env.__MystrixUI:Unload() end)
end
if env.__NexoUI then
	pcall(function() env.__NexoUI:Unload() end)
end

local BASE_W, BASE_H = 700, 420
local Win = { W = BASE_W, H = BASE_H, MinW = 460, MinH = 300, MaxW = 1200, MaxH = 800 }
local HEADER_H, SIDEBAR_W, SEC_H = 46, 176, 36
local SIDE_GAP = 10
local CTRL_BTN, CTRL_SLOT = 36, 42
local CTRL_W = CTRL_SLOT * 4
local TITLE_X = 14
local TOG_SIZE = 40
local FONT, FONT_BOLD = Enum.Font.GothamMedium, Enum.Font.GothamBold
local FontActive = { Regular = FONT, Bold = FONT_BOLD }
local TextObjs = {}
local FontHooks = {}
local FontSets, FontList = {}, {}
do
local FontDefs = {
	{ "Gotham", "GothamMedium", "GothamBold" },
	{ "Builder Sans", "BuilderSansMedium", "BuilderSansBold" },
	{ "Source Sans", "SourceSansSemibold", "SourceSansBold" },
	{ "Arimo", "Arimo", "ArimoBold" },
	{ "Ubuntu", "Ubuntu", "Ubuntu" },
	{ "Nunito", "Nunito", "Nunito" },
	{ "Roboto", "Roboto", "Roboto" },
	{ "Roboto Mono", "RobotoMono", "RobotoMono" },
	{ "Oswald", "Oswald", "Oswald" },
	{ "Titillium", "TitilliumWeb", "TitilliumWeb" },
	{ "Jura", "Jura", "Jura" },
	{ "Josefin Sans", "JosefinSans", "JosefinSans" },
	{ "Sci-Fi", "SciFi", "SciFi" },
	{ "Michroma", "Michroma", "Michroma" },
	{ "Fredoka", "FredokaOne", "FredokaOne" },
	{ "Patrick Hand", "PatrickHand", "PatrickHand" },
	{ "Merriweather", "Merriweather", "Merriweather" },
	{ "Garamond", "Garamond", "Garamond" },
	{ "Arcade", "Arcade", "Arcade" },
}
for _, d in ipairs(FontDefs) do
	local okR, reg = pcall(function() return Enum.Font[d[2]] end)
	local okB, bold = pcall(function() return Enum.Font[d[3]] end)
	if okR and okB and reg and bold then
		FontSets[d[1]] = { reg, bold }
		FontList[#FontList + 1] = d[1]
	end
end
end

local function resolveFont(font)
	if font == nil or font == FONT then return FontActive.Regular end
	if font == FONT_BOLD then return FontActive.Bold end
	return font
end
local ROOT = "NexoUI"

local HasFS = (writefile and readfile and isfile and isfolder and makefolder) and true or false

local AutoY, AutoX, AutoNone = Enum.AutomaticSize.Y, Enum.AutomaticSize.X, Enum.AutomaticSize.None

local IS_TOUCH = UserInputService.TouchEnabled and not UserInputService.MouseEnabled

local USE_CANVAS_HIT = false
local HIT_W = 120
local TAP_SLOP = 18
local onClick
local DRAG_SLOP = IS_TOUCH and 16 or 6

local Themes = {
	Nexo = {
		Background = Color3.fromRGB(14, 8, 27), Sidebar = Color3.fromRGB(20, 12, 38),
		Card = Color3.fromRGB(27, 17, 50), Element = Color3.fromRGB(36, 23, 66),
		Hover = Color3.fromRGB(52, 34, 94), Stroke = Color3.fromRGB(76, 52, 128),
		Text = Color3.fromRGB(244, 240, 255), SubText = Color3.fromRGB(150, 134, 190),
		Accent = Color3.fromRGB(126, 72, 228), AccentText = Color3.fromRGB(255, 255, 255),
	},
	Aurora = {
		Background = Color3.fromRGB(9, 10, 9), Sidebar = Color3.fromRGB(13, 14, 13),
		Card = Color3.fromRGB(17, 18, 17), Element = Color3.fromRGB(23, 25, 23),
		Hover = Color3.fromRGB(33, 36, 33), Stroke = Color3.fromRGB(40, 44, 40),
		Text = Color3.fromRGB(240, 245, 240), SubText = Color3.fromRGB(125, 134, 125),
		Accent = Color3.fromRGB(108, 220, 82), AccentText = Color3.fromRGB(8, 20, 6),
	},
	Daylight = {
		Background = Color3.fromRGB(244, 246, 244), Sidebar = Color3.fromRGB(236, 239, 236),
		Card = Color3.fromRGB(255, 255, 255), Element = Color3.fromRGB(240, 243, 240),
		Hover = Color3.fromRGB(228, 232, 228), Stroke = Color3.fromRGB(214, 219, 214),
		Text = Color3.fromRGB(20, 24, 20), SubText = Color3.fromRGB(108, 116, 108),
		Accent = Color3.fromRGB(46, 170, 72), AccentText = Color3.fromRGB(255, 255, 255),
	},
	Monochrome = {
		Background = Color3.fromRGB(10, 10, 10), Sidebar = Color3.fromRGB(15, 15, 15),
		Card = Color3.fromRGB(21, 21, 21), Element = Color3.fromRGB(28, 28, 28),
		Hover = Color3.fromRGB(38, 38, 38), Stroke = Color3.fromRGB(46, 46, 46),
		Text = Color3.fromRGB(245, 245, 245), SubText = Color3.fromRGB(140, 140, 140),
		Accent = Color3.fromRGB(236, 236, 236), AccentText = Color3.fromRGB(10, 10, 10),
	},
	Crimson = {
		Background = Color3.fromRGB(14, 9, 9), Sidebar = Color3.fromRGB(19, 12, 12),
		Card = Color3.fromRGB(26, 17, 17), Element = Color3.fromRGB(34, 23, 23),
		Hover = Color3.fromRGB(46, 32, 32), Stroke = Color3.fromRGB(60, 41, 41),
		Text = Color3.fromRGB(246, 240, 240), SubText = Color3.fromRGB(155, 132, 132),
		Accent = Color3.fromRGB(214, 40, 57), AccentText = Color3.fromRGB(255, 255, 255),
	},
	Ocean = {
		Background = Color3.fromRGB(8, 12, 18), Sidebar = Color3.fromRGB(11, 16, 24),
		Card = Color3.fromRGB(16, 23, 34), Element = Color3.fromRGB(22, 31, 45),
		Hover = Color3.fromRGB(30, 42, 60), Stroke = Color3.fromRGB(38, 52, 74),
		Text = Color3.fromRGB(238, 244, 252), SubText = Color3.fromRGB(128, 146, 170),
		Accent = Color3.fromRGB(59, 130, 246), AccentText = Color3.fromRGB(255, 255, 255),
	},
	Emerald = {
		Background = Color3.fromRGB(8, 13, 11), Sidebar = Color3.fromRGB(11, 18, 15),
		Card = Color3.fromRGB(16, 25, 21), Element = Color3.fromRGB(22, 34, 29),
		Hover = Color3.fromRGB(30, 46, 39), Stroke = Color3.fromRGB(39, 60, 51),
		Text = Color3.fromRGB(238, 248, 243), SubText = Color3.fromRGB(128, 160, 145),
		Accent = Color3.fromRGB(16, 185, 129), AccentText = Color3.fromRGB(4, 20, 14),
	},
	Violet = {
		Background = Color3.fromRGB(12, 9, 18), Sidebar = Color3.fromRGB(16, 12, 25),
		Card = Color3.fromRGB(23, 18, 36), Element = Color3.fromRGB(31, 25, 48),
		Hover = Color3.fromRGB(42, 34, 64), Stroke = Color3.fromRGB(55, 45, 82),
		Text = Color3.fromRGB(243, 240, 252), SubText = Color3.fromRGB(145, 135, 170),
		Accent = Color3.fromRGB(139, 92, 246), AccentText = Color3.fromRGB(255, 255, 255),
	},
	Amber = {
		Background = Color3.fromRGB(15, 12, 8), Sidebar = Color3.fromRGB(20, 16, 10),
		Card = Color3.fromRGB(28, 22, 14), Element = Color3.fromRGB(37, 30, 19),
		Hover = Color3.fromRGB(50, 40, 25), Stroke = Color3.fromRGB(66, 53, 33),
		Text = Color3.fromRGB(250, 245, 236), SubText = Color3.fromRGB(165, 148, 120),
		Accent = Color3.fromRGB(245, 158, 11), AccentText = Color3.fromRGB(24, 14, 0),
	},
	Prism = {
		Background = Color3.fromRGB(9, 9, 12), Sidebar = Color3.fromRGB(13, 13, 18),
		Card = Color3.fromRGB(18, 18, 25), Element = Color3.fromRGB(25, 25, 35),
		Hover = Color3.fromRGB(35, 35, 49), Stroke = Color3.fromRGB(46, 46, 64),
		Text = Color3.fromRGB(245, 245, 252), SubText = Color3.fromRGB(136, 136, 164),
		Accent = Color3.fromRGB(120, 220, 255), AccentText = Color3.fromRGB(10, 10, 14),
	},
	Synthwave = {
		Background = Color3.fromRGB(14, 8, 28), Sidebar = Color3.fromRGB(19, 11, 36),
		Card = Color3.fromRGB(27, 16, 48), Element = Color3.fromRGB(37, 22, 64),
		Hover = Color3.fromRGB(52, 31, 88), Stroke = Color3.fromRGB(72, 44, 118),
		Text = Color3.fromRGB(250, 240, 255), SubText = Color3.fromRGB(160, 140, 196),
		Accent = Color3.fromRGB(255, 64, 170), AccentText = Color3.fromRGB(255, 255, 255),
	},
	Cyberpunk = {
		Background = Color3.fromRGB(10, 10, 8), Sidebar = Color3.fromRGB(15, 15, 11),
		Card = Color3.fromRGB(22, 22, 15), Element = Color3.fromRGB(31, 30, 19),
		Hover = Color3.fromRGB(45, 43, 25), Stroke = Color3.fromRGB(66, 62, 30),
		Text = Color3.fromRGB(252, 250, 230), SubText = Color3.fromRGB(160, 156, 120),
		Accent = Color3.fromRGB(252, 238, 10), AccentText = Color3.fromRGB(14, 12, 0),
	},
	Midnight = {
		Background = Color3.fromRGB(7, 9, 20), Sidebar = Color3.fromRGB(10, 13, 28),
		Card = Color3.fromRGB(15, 19, 40), Element = Color3.fromRGB(21, 27, 55),
		Hover = Color3.fromRGB(30, 38, 76), Stroke = Color3.fromRGB(40, 51, 98),
		Text = Color3.fromRGB(232, 237, 255), SubText = Color3.fromRGB(124, 136, 184),
		Accent = Color3.fromRGB(99, 102, 241), AccentText = Color3.fromRGB(255, 255, 255),
	},
	Abyss = {
		Background = Color3.fromRGB(5, 13, 16), Sidebar = Color3.fromRGB(7, 18, 22),
		Card = Color3.fromRGB(11, 26, 32), Element = Color3.fromRGB(15, 36, 44),
		Hover = Color3.fromRGB(21, 50, 60), Stroke = Color3.fromRGB(28, 66, 78),
		Text = Color3.fromRGB(230, 250, 252), SubText = Color3.fromRGB(112, 160, 168),
		Accent = Color3.fromRGB(34, 211, 238), AccentText = Color3.fromRGB(2, 20, 24),
	},
	Nord = {
		Background = Color3.fromRGB(35, 40, 50), Sidebar = Color3.fromRGB(40, 46, 58),
		Card = Color3.fromRGB(46, 52, 64), Element = Color3.fromRGB(59, 66, 82),
		Hover = Color3.fromRGB(67, 76, 94), Stroke = Color3.fromRGB(76, 86, 106),
		Text = Color3.fromRGB(236, 239, 244), SubText = Color3.fromRGB(150, 162, 182),
		Accent = Color3.fromRGB(136, 192, 208), AccentText = Color3.fromRGB(30, 38, 48),
	},
	Dracula = {
		Background = Color3.fromRGB(30, 31, 41), Sidebar = Color3.fromRGB(36, 37, 50),
		Card = Color3.fromRGB(40, 42, 54), Element = Color3.fromRGB(52, 55, 70),
		Hover = Color3.fromRGB(68, 71, 90), Stroke = Color3.fromRGB(84, 88, 112),
		Text = Color3.fromRGB(248, 248, 242), SubText = Color3.fromRGB(150, 155, 190),
		Accent = Color3.fromRGB(189, 147, 249), AccentText = Color3.fromRGB(30, 20, 50),
	},
	Mocha = {
		Background = Color3.fromRGB(18, 13, 10), Sidebar = Color3.fromRGB(24, 18, 14),
		Card = Color3.fromRGB(33, 25, 19), Element = Color3.fromRGB(44, 34, 26),
		Hover = Color3.fromRGB(60, 47, 36), Stroke = Color3.fromRGB(80, 63, 48),
		Text = Color3.fromRGB(245, 236, 226), SubText = Color3.fromRGB(170, 150, 130),
		Accent = Color3.fromRGB(217, 159, 108), AccentText = Color3.fromRGB(30, 18, 8),
	},
	["Rose Gold"] = {
		Background = Color3.fromRGB(20, 12, 13), Sidebar = Color3.fromRGB(27, 17, 18),
		Card = Color3.fromRGB(37, 24, 25), Element = Color3.fromRGB(49, 32, 33),
		Hover = Color3.fromRGB(66, 44, 45), Stroke = Color3.fromRGB(88, 60, 60),
		Text = Color3.fromRGB(252, 238, 234), SubText = Color3.fromRGB(190, 150, 146),
		Accent = Color3.fromRGB(232, 160, 150), AccentText = Color3.fromRGB(40, 14, 10),
	},
	Sunset = {
		Background = Color3.fromRGB(20, 10, 14), Sidebar = Color3.fromRGB(28, 14, 18),
		Card = Color3.fromRGB(38, 19, 24), Element = Color3.fromRGB(50, 26, 31),
		Hover = Color3.fromRGB(68, 36, 40), Stroke = Color3.fromRGB(92, 50, 52),
		Text = Color3.fromRGB(255, 242, 232), SubText = Color3.fromRGB(198, 152, 140),
		Accent = Color3.fromRGB(255, 112, 67), AccentText = Color3.fromRGB(40, 10, 0),
	},
	Matrix = {
		Background = Color3.fromRGB(2, 10, 4), Sidebar = Color3.fromRGB(3, 15, 6),
		Card = Color3.fromRGB(5, 22, 9), Element = Color3.fromRGB(8, 32, 13),
		Hover = Color3.fromRGB(12, 46, 19), Stroke = Color3.fromRGB(18, 66, 28),
		Text = Color3.fromRGB(200, 255, 210), SubText = Color3.fromRGB(90, 160, 104),
		Accent = Color3.fromRGB(0, 255, 70), AccentText = Color3.fromRGB(0, 20, 6),
	},
	["Royal Gold"] = {
		Background = Color3.fromRGB(11, 10, 8), Sidebar = Color3.fromRGB(16, 14, 10),
		Card = Color3.fromRGB(24, 21, 15), Element = Color3.fromRGB(33, 29, 20),
		Hover = Color3.fromRGB(46, 41, 28), Stroke = Color3.fromRGB(64, 56, 36),
		Text = Color3.fromRGB(250, 244, 226), SubText = Color3.fromRGB(168, 156, 122),
		Accent = Color3.fromRGB(212, 175, 55), AccentText = Color3.fromRGB(20, 14, 0),
	},
	Sakura = {
		Background = Color3.fromRGB(253, 244, 247), Sidebar = Color3.fromRGB(248, 234, 240),
		Card = Color3.fromRGB(255, 255, 255), Element = Color3.fromRGB(250, 238, 243),
		Hover = Color3.fromRGB(243, 224, 233), Stroke = Color3.fromRGB(234, 208, 220),
		Text = Color3.fromRGB(60, 28, 42), SubText = Color3.fromRGB(150, 108, 128),
		Accent = Color3.fromRGB(219, 39, 119), AccentText = Color3.fromRGB(255, 255, 255),
	},
	Ice = {
		Background = Color3.fromRGB(238, 246, 252), Sidebar = Color3.fromRGB(228, 239, 248),
		Card = Color3.fromRGB(255, 255, 255), Element = Color3.fromRGB(234, 243, 250),
		Hover = Color3.fromRGB(219, 232, 244), Stroke = Color3.fromRGB(200, 218, 235),
		Text = Color3.fromRGB(16, 32, 52), SubText = Color3.fromRGB(96, 120, 148),
		Accent = Color3.fromRGB(14, 165, 233), AccentText = Color3.fromRGB(255, 255, 255),
	},
	Lavender = {
		Background = Color3.fromRGB(246, 243, 254), Sidebar = Color3.fromRGB(238, 233, 251),
		Card = Color3.fromRGB(255, 255, 255), Element = Color3.fromRGB(242, 238, 252),
		Hover = Color3.fromRGB(230, 223, 248), Stroke = Color3.fromRGB(214, 205, 240),
		Text = Color3.fromRGB(32, 24, 56), SubText = Color3.fromRGB(116, 104, 156),
		Accent = Color3.fromRGB(124, 92, 230), AccentText = Color3.fromRGB(255, 255, 255),
	},
}

for _, t in pairs(Themes) do
	t.Soft = t.Element:Lerp(t.Accent, 0.16)
end

local Theme = {}
for k, v in pairs(Themes.Aurora) do Theme[k] = v end

local Library = {
	Flags = {}, Options = {}, Connections = {}, Windows = {},
	Version = "1.0.0", ThemeName = "Aurora", FontName = "Gotham", FontList = FontList,
	ThemeList = {
		"Aurora", "Nexo", "Monochrome", "Prism", "Crimson", "Ocean", "Emerald", "Violet", "Amber", "Synthwave", "Cyberpunk",
		"Midnight", "Abyss", "Nord", "Dracula", "Mocha", "Rose Gold", "Sunset", "Matrix", "Royal Gold",
		"Daylight", "Sakura", "Ice", "Lavender",
	},
	Transparency = 0, ConfigFolder = ROOT, Listening = false,
	Background = { Name = "Aurora", Intensity = 0.7, Speed = 1, Color = nil },
	BackgroundList = { "Aurora", "None" },
	AccentOverride = nil, _dirty = false,
	Prefs = {
		AnimSpeed = 1, ScaleMul = 1, LockWindow = false, ConfirmClose = true, Grip = true, FadeIdle = false, FadeLevel = 0.5,
		NotifyDND = false, NotifyDur = 1, NotifyMax = 5,
		AutoRejoin = false, RejoinDelay = 3, AutoSave = false, AutoSaveEvery = 60,
	},
}

local SliderLock = { Active = nil }

local Bound, Hooks, TransFrames = {}, {}, {}

local function connect(signal, fn)
	local c = signal:Connect(fn)
	local sink = Library._sink
	if sink then
		sink[#sink + 1] = c
	else
		Library.Connections[#Library.Connections + 1] = c
	end
	return c
end

local function tween(obj, props, time, style, dir)
	local t = TweenService:Create(obj, TweenInfo.new((time or 0.2) / Library.Prefs.AnimSpeed, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local function snap(v, step)
	return math.floor(v / step + 0.5) * step
end

local function toScreen(p)
	return Vector2.new(p.X, p.Y + GuiService:GetGuiInset().Y)
end

local function bind(obj, prop, key)
	obj[prop] = Theme[key]
	Bound[#Bound + 1] = { obj, prop, key }
end

local function prune()
	local j = 0
	local n = #Bound
	for i = 1, n do
		local b = Bound[i]
		if b[1].Parent then
			j += 1
			Bound[j] = b
		end
	end
	for i = n, j + 1, -1 do Bound[i] = nil end
end

local function new(class, props)
	props = props or {}
	local o = Instance.new(class)
	local isGui = o:IsA("GuiObject")
	if isGui then o.BorderSizePixel = 0 end
	if o:IsA("TextButton") or o:IsA("ImageButton") then o.AutoButtonColor = false end
	if o:IsA("TextButton") then o.Text = "" end
	if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
		o.Font = FONT
		o.TextSize = 13
		o.TextXAlignment = Enum.TextXAlignment.Left
	end
	if o:IsA("TextBox") then
		o.ClearTextOnFocus = false
		pcall(function() o.ShowNativeInput = false end)
	end
	if isGui and props.Bg == nil and props.BackgroundColor3 == nil and props.BackgroundTransparency == nil then
		o.BackgroundTransparency = 1
	end
	local parent
	for k, v in pairs(props) do
		if k == "Parent" then parent = v
		elseif k == "Bg" then bind(o, "BackgroundColor3", v)
		elseif k == "Fg" then bind(o, "TextColor3", v)
		elseif k == "Img" then bind(o, "ImageColor3", v)
		elseif k == "Sb" then bind(o, "ScrollBarImageColor3", v)
		elseif k == "Ph" then bind(o, "PlaceholderColor3", v)
		elseif k == "Stk" then bind(o, "Color", v)
		else o[k] = v end
	end
	if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
		local bold = o.Font == FONT_BOLD
		TextObjs[o] = bold
		o.Font = bold and FontActive.Bold or FontActive.Regular
	end
	if parent then o.Parent = parent end
	return o
end

local function corner(p, r)
	return new("UICorner", { CornerRadius = UDim.new(0, r), Parent = p })
end

local function round(p)
	return new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = p })
end

local function hitZone(parent, props)
	props = props or {}
	local zone = new(USE_CANVAS_HIT and "CanvasGroup" or "Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0), Position = props.Position or UDim2.new(),
		Size = props.Size or UDim2.fromScale(1, 1), LayoutOrder = props.LayoutOrder or 0,
		ZIndex = props.ZIndex or 1, Parent = parent,
	})
	local btn = new("TextButton", { Size = UDim2.fromScale(1, 1), Parent = zone })
	return btn, zone
end

local function stroke(p, key, thick)
	return new("UIStroke", { Stk = key or "Stroke", Thickness = thick or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = p })
end

local function padding(p, l, t, r, b)
	return new("UIPadding", {
		PaddingLeft = UDim.new(0, l or 0), PaddingTop = UDim.new(0, t or 0),
		PaddingRight = UDim.new(0, r or l or 0), PaddingBottom = UDim.new(0, b or t or 0), Parent = p,
	})
end

local function listLayout(p, pad, dir)
	return new("UIListLayout", {
		Padding = UDim.new(0, pad or 0), SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = dir or Enum.FillDirection.Vertical, Parent = p,
	})
end

local function gradient(p, dark, rot)
	local d = dark or 190
	return new("UIGradient", {
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(d, d, d)),
		Rotation = rot or 90, Parent = p,
	})
end

local function applyTheme(name, instant)
	local t = Themes[name]
	if not t then return end
	prune()
	for k, v in pairs(t) do Theme[k] = v end
	local ac = Library.AccentOverride
	if ac then
		Theme.Accent = ac
		Theme.AccentText = (ac.R * 0.299 + ac.G * 0.587 + ac.B * 0.114) > 0.55 and Color3.fromRGB(12, 12, 12) or Color3.new(1, 1, 1)
		Theme.Soft = Theme.Element:Lerp(ac, 0.16)
	end
	Library.ThemeName = name
	for _, b in ipairs(Bound) do
		local o, prop, key = b[1], b[2], b[3]
		if instant then
			pcall(function() o[prop] = Theme[key] end)
		else
			pcall(tween, o, { [prop] = Theme[key] }, 0.35)
		end
	end
	for _, h in ipairs(Hooks) do pcall(h, instant) end
end

local function ensureFolder(path)
	if HasFS and not isfolder(path) then pcall(makefolder, path) end
end

local function httpGet(url)
	local req = (syn and syn.request) or (http and http.request) or http_request or request
	if req then
		local ok, res = pcall(req, { Url = url, Method = "GET" })
		if ok and res and (res.StatusCode == 200 or res.Success) and res.Body then return res.Body end
	end
	local ok, body = pcall(function() return game:HttpGet(url) end)
	if ok then return body end
	return nil
end

local Icons = {
	crown = { "rbxassetid://112811567558696", "N" },
	nexo = { "rbxassetid://112811567558696", "N" },
	home = { "rbxassetid://98755624629571", "H" },
	main = { "rbxassetid://72664649203050", "M" },
	farm = { "rbxassetid://100091687832508", "~" },
	settings = { "rbxassetid://80758916183665", "S" },
	search = { "rbxassetid://121018724060431", "?" },
	close = { "rbxassetid://110786993356448", "x" },
	minimize = { "rbxassetid://118026365011536", "-" },
	maximize = { "rbxassetid://76045941763188", "+" },
	chevron = { "rbxassetid://134243273101015", "v" },
	palette = { "rbxassetid://86350350950064", "P" },
	keyboard = { "rbxassetid://121474456068237", "K" },
	save = { "rbxassetid://126116963775616", "S" },
	refresh = { "rbxassetid://138133190015277", "R" },
	folder = { "rbxassetid://76018996254888", "F" },
	trash = { "rbxassetid://109843431391323", "X" },
	user = { "rbxassetid://81589895647169", "U" },
	key = { "rbxassetid://83619031955390", "K" },
	info = { "rbxassetid://124560466474914", "i" },
	link = { "rbxassetid://131607023382430", "@" },
	bike = { "rbxassetid://102930322246035", "B" },
	eye = { "rbxassetid://100033680381365", "o" },
	globe = { "rbxassetid://114238209622913", "O" },
	toggle = { "rbxassetid://90411952142550", "T" },
	slider = { "rbxassetid://85538382643347", "=" },
	list = { "rbxassetid://113179976918783", "-" },
	input = { "rbxassetid://107551944047171", "I" },
	click = { "rbxassetid://107150227368485", "o" },
	grid = { "rbxassetid://81344910161871", "#" },
	columns = { "rbxassetid://113004100221850", "|" },
	pulse = { "rbxassetid://94212016861936", "~" },
	signal = { "rbxassetid://78424889355261", "l" },
	contrast = { "rbxassetid://112796643981497", "o" },
	edit = { "rbxassetid://137986121120732", "/" },
	hash = { "rbxassetid://82890331678520", "#" },
	up = { "rbxassetid://89282378235317", "^" },
	down = { "rbxassetid://98764963621439", "v" },
	sun = { "rbxassetid://110150589884127", "*" },
	percent = { "rbxassetid://130155041032013", "%" },
	bolt = { "rbxassetid://130551565616516", "!" },
	check = { "rbxassetid://93898873302694", "+" },
	clock = { "rbxassetid://121808839832144", "o" },
	plus = { "rbxassetid://111774323017047", "+" },
	server = { "rbxassetid://92188766517878", "=" },
	users = { "rbxassetid://115398113982385", "U" },
	chat = { "rbxassetid://83881670383280", "C" },
	cpu = { "rbxassetid://77549309870247", "#" },
	copy = { "rbxassetid://78979572434545", "c" },
	shield = { "rbxassetid://87354736164608", "S" },
	hop = { "rbxassetid://103768533135201", ">" },
	bell = { "rbxassetid://97392696311902", "N" },
	warning = { "rbxassetid://125920361880643", "!" },
	play = { "rbxassetid://135609604299893", ">" },
	shuffle = { "rbxassetid://132382786975101", "~" },
	compass = { "rbxassetid://115123411028382", "O" },
	resize = { "rbxassetid://101433481954184", "/" },
	ghost = { "rbxassetid://113822048130017", "g" },
	droplet = { "rbxassetid://100597455015098", "o" },
	megaphone = { "rbxassetid://118759541854879", "!" },
	filepen = { "rbxassetid://79556179730240", "e" },
	fileinput = { "rbxassetid://124728604166044", "v" },
	anchor = { "rbxassetid://92181172123618", "a" },
	lock = { "rbxassetid://134724289526879", "L" },
	eyeoff = { "rbxassetid://135928786788378", "o" },
	bellOff = { "rbxassetid://78560046118930", "N" },
	gauge = { "rbxassetid://110273524101447", "G" },
	timer = { "rbxassetid://85473888890506", "T" },
	hourglass = { "rbxassetid://86160434939203", "H" },
	bulb = { "rbxassetid://103871245626488", "*" },
	sparkles = { "rbxassetid://138635884129147", "*" },
	wand = { "rbxassetid://82546429942392", "*" },
	power = { "rbxassetid://96479131758775", "O" },
	scaling = { "rbxassetid://122360365318466", "+" },
	pipette = { "rbxassetid://133167932934404", "P" },
	brush = { "rbxassetid://127035535799640", "B" },
	image = { "rbxassetid://112751259236831", "I" },
	pointer = { "rbxassetid://72322454962935", "^" },
	window = { "rbxassetid://93142176757189", "W" },
	locate = { "rbxassetid://84467676590391", "+" },
	siren = { "rbxassetid://134210267818039", "!" },
	pin = { "rbxassetid://84279202219901", "." },
	layers = { "rbxassetid://81973586053257", "=" },
	rocket = { "rbxassetid://87412317685854", "^" },
	loop = { "rbxassetid://121886242955173", "~" },
	saveall = { "rbxassetid://116946975799440", "S" },
	upload = { "rbxassetid://138212042425501", "^" },
	download = { "rbxassetid://134814648082393", "v" },
	undo = { "rbxassetid://110116685948665", "<" },
	stethoscope = { "rbxassetid://122331031702148", "+" },
	history = { "rbxassetid://123980022019922", "H" },
	filedown = { "rbxassetid://118044108459225", "v" },
	clipcopy = { "rbxassetid://125851897718493", "c" },
	clippaste = { "rbxassetid://74382068849983", "p" },
	rotate = { "rbxassetid://84183336178654", "R" },
	moon = { "rbxassetid://83380517901735", "C" },
	pause = { "rbxassetid://74873705394436", "|" },
	wifi = { "rbxassetid://104669375183960", "l" },
	tractor = { "rbxassetid://103376704722051", "t" },
	monitoroff = { "rbxassetid://74395526657953", "x" },
}
Library.Icons = Icons

local IconCache, Pending = {}, {}

local function fetchAsset(source)
	if source:find("^rbxassetid://") or source:find("^rbxasset://") then return source end
	if tonumber(source) then return "rbxassetid://" .. source end
	return nil
end

local function loadIcon(spec, cb)
	if not spec or spec == "" then return end
	local entry = Icons[spec]
	local source = entry and entry[1] or spec
	if IconCache[source] then cb(IconCache[source]) return end
	if IconCache[source] == false then return end
	if Pending[source] then table.insert(Pending[source], cb) return end
	Pending[source] = { cb }
	task.spawn(function()
		local asset = fetchAsset(source)
		IconCache[source] = asset or false
		local list = Pending[source]
		Pending[source] = nil
		if asset then
			for _, f in ipairs(list) do pcall(f, asset) end
		end
	end)
end

function Library:RegisterIcon(name, source, glyph)
	Icons[name] = { source, glyph or "*" }
end

local function makeIcon(parent, spec, size, key, props)
	local p = { Size = UDim2.fromOffset(size, size), ImageTransparency = 1, ScaleType = Enum.ScaleType.Fit, Parent = parent }
	if props then for k, v in pairs(props) do p[k] = v end end
	local img = new("ImageLabel", p)
	local entry = Icons[spec or ""]
	local glyph = new("TextLabel", {
		Name = "Glyph", Size = UDim2.fromScale(1, 1), Text = entry and entry[2] or "*", Font = FONT_BOLD,
		TextSize = math.max(8, size - 4), TextXAlignment = Enum.TextXAlignment.Center, Parent = img,
	})
	if key then
		bind(img, "ImageColor3", key)
		bind(glyph, "TextColor3", key)
	else
		img.ImageColor3 = Theme.SubText
		glyph.TextColor3 = Theme.SubText
	end
	loadIcon(spec, function(asset)
		if img.Parent then
			img.Image = asset
			glyph.Visible = false
			tween(img, { ImageTransparency = 0 }, 0.3)
		end
	end)
	return img
end

local function tintIcon(img, color, t)
	if img:GetAttribute("Raw") then return end
	tween(img, { ImageColor3 = color }, t or 0.2)
	local g = img:FindFirstChild("Glyph")
	if g then tween(g, { TextColor3 = color }, t or 0.2) end
end

local SHADOW_STEPS, SHADOW_STEP, SHADOW_ALPHA = IS_TOUCH and 3 or 6, IS_TOUCH and 8 or 4, IS_TOUCH and 0.075 or 0.045

local function makeShadow(parent, radius, o)
	o = o or {}
	local steps = o.Steps or SHADOW_STEPS
	local step = o.Step or SHADOW_STEP
	local alpha = o.Alpha or SHADOW_ALPHA
	local dy = o.Offset or 0

	local holder = Instance.new("Frame")
	holder.Name = "Shadow"
	holder.BackgroundTransparency = 1
	holder.BorderSizePixel = 0
	holder.Active = false
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.new(0.5, 0, 0.5, dy)
	holder.Size = UDim2.fromScale(1, 1)
	holder.ZIndex = 0
	holder.Parent = parent

	local layers = {}
	for i = steps, 1, -1 do
		local grow = i * step
		local layer = Instance.new("Frame")
		layer.Name = "Layer" .. i
		layer.BackgroundColor3 = Color3.new(0, 0, 0)
		layer.BackgroundTransparency = 1 - alpha
		layer.BorderSizePixel = 0
		layer.Active = false
		layer.AnchorPoint = Vector2.new(0.5, 0.5)
		layer.Position = UDim2.fromScale(0.5, 0.5)
		layer.Size = UDim2.new(1, grow * 2, 1, grow * 2)
		layer.ZIndex = 0
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, radius + grow)
		c.Parent = layer
		layer.Parent = holder
		layers[#layers + 1] = layer
	end

	local obj = { Holder = holder }
	function obj:Set(visible)
		for _, l in ipairs(layers) do
			l.BackgroundTransparency = visible and (1 - alpha) or 1
		end
	end
	function obj:Fade(visible, time, style)
		for _, l in ipairs(layers) do
			tween(l, { BackgroundTransparency = visible and (1 - alpha) or 1 }, time or 0.3, style or Enum.EasingStyle.Quad)
		end
	end
	return obj
end
local TileSet = {}
Hooks[#Hooks + 1] = function(instant)
	for box in pairs(TileSet) do
		if not box.Parent then
			TileSet[box] = nil
		elseif not box:GetAttribute("Act") then
			tween(box, { BackgroundColor3 = Theme.Hover:Lerp(Theme.Accent, 0.32) }, instant and 0 or 0.25)
		end
	end
end

local function iconTile(parent, spec, tile, size, props, static)
	local p = { Size = UDim2.fromOffset(tile, tile), Parent = parent, BackgroundColor3 = Theme.Hover:Lerp(Theme.Accent, 0.32) }
	if props then for k, v in pairs(props) do p[k] = v end end
	local box = new("Frame", p)
	local r = math.max(6, math.floor(tile * 0.3))
	corner(box, r)
	local st = stroke(box)
	gradient(box, 168)
	local gl = new("Frame", {
		Size = UDim2.new(1, 0, 0.55, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.88, Active = false, Parent = box,
	})
	corner(gl, r)
	new("UIGradient", {
		Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }), Parent = gl,
	})
	local lipFrame = new("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0, Active = false, Parent = box,
	})
	corner(lipFrame, r)
	new("UIGradient", {
		Rotation = 90, Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.55, 1), NumberSequenceKeypoint.new(1, 0.82),
		}), Parent = lipFrame,
	})
	local img = makeIcon(box, spec, size, (not static) and "Accent" or nil, {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	})
	TileSet[box] = true
	return box, img, st
end

local function topLight(parent, o)
	o = o or {}
	local inset = o.Inset or 12
	local line = new("Frame", {
		Name = "TopLight", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, o.Y or 0),
		Size = UDim2.new(1, -inset * 2, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = o.Alpha or 0.86, Parent = parent,
	})
	new("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.1, 0),
			NumberSequenceKeypoint.new(0.9, 0), NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = line,
	})
	return line
end

local pill3D
do
local PillSet = {}
local PW_WHITE, PW_BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local CSK = ColorSequenceKeypoint.new

local function pillPalette(gold, tone)
	if gold then
		local a = tone or Theme.Accent
		local light = (a.R * 0.299 + a.G * 0.587 + a.B * 0.114) > 0.55
		return {
			top = a:Lerp(PW_WHITE, light and 0.46 or 0.3), mid = a:Lerp(PW_WHITE, light and 0.1 or 0.04),
			bot = a:Lerp(PW_BLACK, light and 0.12 or 0.24), edge = a:Lerp(PW_BLACK, light and 0.52 or 0.6),
			sTop = a:Lerp(PW_WHITE, light and 0.7 or 0.55), sBot = a:Lerp(PW_BLACK, light and 0.34 or 0.45),
		}
	end
	return {
		top = Theme.Hover:Lerp(PW_WHITE, 0.09), mid = Theme.Hover, bot = Theme.Element:Lerp(Theme.Hover, 0.4),
		edge = Theme.Background:Lerp(PW_BLACK, 0.35), sTop = Theme.Stroke:Lerp(PW_WHITE, 0.14), sBot = Theme.Stroke:Lerp(PW_BLACK, 0.3),
	}
end

local function onAccent(c)
	return (c.R * 0.299 + c.G * 0.587 + c.B * 0.114) > 0.55 and Color3.fromRGB(28, 18, 4) or PW_WHITE
end

function pill3D(parent, o)
	o = o or {}
	local lip = o.Lip or 3
	local P = { Lip = lip, Tone = o.Tone, Labels = {}, Icons = {}, Hover = false, Down = false, Lift = o.Fade and 0 or 1 }
	local host = new(o.Fade and "CanvasGroup" or "Frame", {
		Name = o.Name or "Pill", AnchorPoint = o.AnchorPoint or Vector2.new(0, 0), Position = o.Position or UDim2.new(),
		Size = o.Size or UDim2.fromOffset(100, 30), ZIndex = o.ZIndex or 1, LayoutOrder = o.LayoutOrder or 0,
		Visible = not o.Hidden, Parent = parent,
	})
	P.Host = host
	if o.Fade then P.Scale = new("UIScale", { Parent = host }) end

	P.Edge = new("Frame", {
		Name = "Edge", Position = UDim2.fromOffset(0, lip), Size = UDim2.new(1, 0, 1, -lip),
		BackgroundColor3 = PW_WHITE, BackgroundTransparency = 0, Parent = host,
	})
	round(P.Edge)
	P.Edge.Visible = false -- the dark lip under 3D buttons is gone; the lift on press stays
	P.Top = new("Frame", { Name = "Top", Size = UDim2.new(1, 0, 1, -lip), Parent = host })
	P.Face = new("Frame", {
		Name = "Face", Size = UDim2.fromScale(1, 1), BackgroundColor3 = PW_WHITE, BackgroundTransparency = 0, Parent = P.Top,
	})
	round(P.Face)
	P.Grad = new("UIGradient", { Rotation = 90, Parent = P.Face })
	local st = new("UIStroke", { Thickness = 1, Color = PW_WHITE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = P.Face })
	P.SGrad = new("UIGradient", { Rotation = 90, Parent = st })

	P.Gloss = new("Frame", {
		Name = "Gloss", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 1), Size = UDim2.new(1, -8, 0.5, -1),
		BackgroundColor3 = PW_WHITE, BackgroundTransparency = 0, ZIndex = 2, Parent = P.Top,
	})
	round(P.Gloss)
	new("UIGradient", {
		Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.72), NumberSequenceKeypoint.new(1, 1) }),
		Parent = P.Gloss,
	})
	P.Over = new("Frame", { Name = "Over", Size = UDim2.fromScale(1, 1), BackgroundColor3 = PW_WHITE, BackgroundTransparency = 1, ZIndex = 3, Parent = P.Top })
	round(P.Over)
	P.Dark = new("Frame", { Name = "Dark", Size = UDim2.fromScale(1, 1), BackgroundColor3 = PW_BLACK, BackgroundTransparency = 1, ZIndex = 4, Parent = P.Top })
	round(P.Dark)
	P.Content = new("Frame", { Name = "Content", Size = UDim2.fromScale(1, 1), ZIndex = 5, Parent = P.Top })

	P.Mix = Instance.new("NumberValue")
	P.Mix.Value = o.Mix or 1
	P.Mix.Parent = host

	function P:Paint()
		if not self.Host.Parent then return end
		local m = self.Mix.Value
		local g, n = pillPalette(true, self.Tone), pillPalette(false)
		local function c(k) return n[k]:Lerp(g[k], m) end
		self.Grad.Color = ColorSequence.new({ CSK(0, c("top")), CSK(0.5, c("mid")), CSK(1, c("bot")) })
		self.SGrad.Color = ColorSequence.new(c("sTop"), c("sBot"))
		self.Edge.BackgroundColor3 = c("edge")
		local goldText = self.Tone and onAccent(self.Tone) or Theme.AccentText
		local tc = Theme.Text:Lerp(goldText, m)
		for i = #self.Labels, 1, -1 do
			local l = self.Labels[i]
			if l.Parent then l.TextColor3 = tc else table.remove(self.Labels, i) end
		end
		for i = #self.Icons, 1, -1 do
			local img = self.Icons[i]
			if img.Parent then
				img.ImageColor3 = tc
				local gl = img:FindFirstChild("Glyph")
				if gl then gl.TextColor3 = tc end
			else
				table.remove(self.Icons, i)
			end
		end
	end
	function P:BindLabel(l)
		table.insert(self.Labels, l)
		self:Paint()
		return l
	end
	function P:BindIcon(img)
		if not img:GetAttribute("Raw") then table.insert(self.Icons, img) end
		self:Paint()
		return img
	end
	function P:_pose()
		local y = self.Down and (self.Lip - 1) or (self.Hover and -self.Lift or 0)
		tween(self.Top, { Position = UDim2.fromOffset(0, y) }, self.Down and 0.05 or 0.16, self.Down and Enum.EasingStyle.Quad or Enum.EasingStyle.Quint)
		tween(self.Over, { BackgroundTransparency = (self.Hover and not self.Down) and 0.9 or 1 }, 0.14)
		tween(self.Dark, { BackgroundTransparency = self.Down and 0.88 or 1 }, 0.08)
	end
	function P:SetHover(v)
		self.Hover = v and true or false
		self:_pose()
	end
	function P:SetDown(v)
		self.Down = v and true or false
		self:_pose()
	end
	function P:Flash()
		self.Over.BackgroundTransparency = 0.6
		tween(self.Over, { BackgroundTransparency = self.Hover and 0.9 or 1 }, 0.5, Enum.EasingStyle.Quad)
	end
	function P:SetMix(m, t)
		if not t or t <= 0 then
			self.Mix.Value = m
			return
		end
		tween(self.Mix, { Value = m }, t, Enum.EasingStyle.Quad)
	end
	function P:SetShown(v, instant)
		self._tok = (self._tok or 0) + 1
		local my = self._tok
		local h = self.Host
		if v then
			h.Visible = true
			if instant then
				h.GroupTransparency = 0
				if self.Scale then self.Scale.Scale = 1 end
			else
				h.GroupTransparency = 1
				if self.Scale then self.Scale.Scale = 0.92 end
				tween(h, { GroupTransparency = 0 }, 0.18)
				if self.Scale then tween(self.Scale, { Scale = 1 }, 0.3, Enum.EasingStyle.Back) end
			end
		elseif instant then
			h.GroupTransparency = 1
			h.Visible = false
		else
			tween(h, { GroupTransparency = 1 }, 0.12)
			if self.Scale then tween(self.Scale, { Scale = 0.94 }, 0.14) end
			task.delay(0.15, function()
				if self._tok == my and h.Parent then h.Visible = false end
			end)
		end
	end
	function P:Attach(hit, raw)
		local link = raw and function(sig, fn) return sig:Connect(fn) end or connect
		if not IS_TOUCH then
			link(hit.MouseEnter, function() self:SetHover(true) end)
			link(hit.MouseLeave, function()
				self.Hover = false
				self.Down = false
				self:_pose()
			end)
		end
		link(hit.MouseButton1Down, function() self:SetDown(true) end)
		link(hit.InputEnded, function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				if self.Down then self:SetDown(false) end
			end
		end)
	end

	P.Mix.Changed:Connect(function() P:Paint() end)
	PillSet[P] = true
	P:Paint()
	return P
end

Hooks[#Hooks + 1] = function()
	for p in pairs(PillSet) do
		if p.Host and p.Host.Parent then p:Paint() else PillSet[p] = nil end
	end
end
end

local Gui = new("ScreenGui", {
	Name = "NexoUI_" .. HttpService:GenerateGUID(false):sub(1, 6), ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true, DisplayOrder = 1000,
})
if syn and syn.protect_gui then pcall(syn.protect_gui, Gui) end
local okParent = pcall(function() Gui.Parent = (gethui and gethui()) or CoreGui end)
if not okParent or not Gui.Parent then Gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
Library.Gui = Gui

local ScaleObj, MainFrame

local function getScale()
	if MainFrame and MainFrame.AbsoluteSize.X > 0 then
		return MainFrame.AbsoluteSize.X / Win.W
	end
	return ScaleObj and ScaleObj.Scale or 1
end

local function grabFree()
	local g = Library._grab
	if g and (g.UserInputState == Enum.UserInputState.End or g.UserInputState == Enum.UserInputState.Cancel) then
		Library._grab = nil
		g = nil
	end
	return g == nil
end

local function grab(i)
	Library._grab = i
	local con
	con = i.Changed:Connect(function()
		if i.UserInputState == Enum.UserInputState.End or i.UserInputState == Enum.UserInputState.Cancel then
			con:Disconnect()
			if Library._grab == i then Library._grab = nil end
		end
	end)
end

local function closePopup()
	local c = Library.OpenPopup
	if c then Library.OpenPopup = nil c() end
end

local FX = {
	Assets = {
		glow = "rbxassetid://88172507927269",
		tick = "rbxassetid://93898873302694",
	},
	Ready = true,
}
Library.FX = FX

function FX.whenReady(fn)
	pcall(fn)
end

local function uiScale(obj)
	local s, o = 1, obj
	while o and o ~= Gui do
		for _, c in ipairs(o:GetChildren()) do
			if c:IsA("UIScale") then s *= c.Scale end
		end
		o = o.Parent
	end
	return s
end

local function fxScale(obj)
	local u = obj:FindFirstChild("FxScale")
	if not u then
		u = Instance.new("UIScale")
		u.Name = "FxScale"
		u.Parent = obj
	end
	return u
end

function FX.scaleTo(obj, v, time, style, dir)
	return tween(fxScale(obj), { Scale = v }, time or 0.2, style or Enum.EasingStyle.Quint, dir)
end

function FX.pop(obj, from, time)
	local u = fxScale(obj)
	u.Scale = from
	tween(u, { Scale = 1 }, time or 0.45, Enum.EasingStyle.Back)
end

local function pressTrack(hit, onDown, onUp)
	local st = { Pos = nil, Down = false }
	connect(hit.InputBegan, function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
		if not grabFree() then return end
		st.Pos = Vector2.new(i.Position.X, i.Position.Y)
		st.Down = true
		if onDown then onDown(st.Pos) end
		local con
		con = i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End or i.UserInputState == Enum.UserInputState.Cancel then
				con:Disconnect()
				st.Down = false
				if onUp then onUp() end
			end
		end)
	end)
	return st
end

local function clampCenter(target, nx, ny, startPos)
	local vp = Gui.AbsoluteSize
	local w, h = target.AbsoluteSize.X, target.AbsoluteSize.Y
	local visX, visY = math.min(80, w), math.min(40, h)
	local bx, by = startPos.X.Scale * vp.X, startPos.Y.Scale * vp.Y
	local loX, hiX = visX - w / 2 - bx, vp.X + w / 2 - visX - bx
	local loY, hiY = h / 2 - by, vp.Y - visY + h / 2 - by
	if loX > hiX then loX = (loX + hiX) / 2 hiX = loX end
	if loY > hiY then loY = (loY + hiY) / 2 hiY = loY end
	return math.clamp(nx, loX, hiX), math.clamp(ny, loY, hiY)
end

local function draggable(handle, target, onTap, opt)
	opt = opt or {}
	local dragging, moved, startIn, startPos = false, false, nil, nil
	connect(handle.InputBegan, function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
		if opt.canDrag and not opt.canDrag() then return end
		if not grabFree() then return end
		if opt.deadRight then
			local right = handle.AbsolutePosition.X + handle.AbsoluteSize.X
			if i.Position.X > right - opt.deadRight * getScale() then return end
		end
		dragging, moved = true, false
		grab(i)
		startIn, startPos = i.Position, target.Position
		local con
		con = i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End then
				dragging = false
				con:Disconnect()
				if onTap and not moved then onTap() end
			end
		end)
	end)
	connect(UserInputService.InputChanged, function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - startIn
			if not moved and d.Magnitude > DRAG_SLOP then
				moved = true
				closePopup()
			end
			if moved or not onTap then
				local nx, ny = clampCenter(target, startPos.X.Offset + d.X, startPos.Y.Offset + d.Y, startPos)
				target.Position = UDim2.new(startPos.X.Scale, nx, startPos.Y.Scale, ny)
			end
		end
	end)
end

function Library:SetTheme(name) applyTheme(name, false) end

function Library:SetFont(name)
	local set = FontSets[name]
	if not set then return end
	Library.FontName = name
	FontActive.Regular, FontActive.Bold = set[1], set[2]
	for o, bold in pairs(TextObjs) do
		if o.Parent then
			pcall(function() o.Font = bold and set[2] or set[1] end)
		else
			TextObjs[o] = nil
		end
	end
	for _, h in ipairs(FontHooks) do pcall(h) end
end

do
	local hue, clock = 0, 0
	connect(RunService.Heartbeat, function(dt)
		if Library.ThemeName ~= "Prism" or Library.AccentOverride then return end
		clock += dt
		if clock < 0.5 then return end
		clock = 0
		hue = (hue + 0.01) % 1
		local c = Color3.fromHSV(hue, 0.58, 1)
		Theme.Accent = c
		Theme.AccentText = Color3.fromRGB(10, 10, 14)
		Theme.Soft = Theme.Element:Lerp(c, 0.16)
		for _, b in ipairs(Bound) do
			local key = b[3]
			if key == "Accent" or key == "Soft" or key == "AccentText" then
				local o = b[1]
				if o.Parent then o[b[2]] = Theme[key] end
			end
		end
		for _, h in ipairs(Hooks) do pcall(h, true) end
	end)
end

function Library:SetAccent(color)
	Library.AccentOverride = typeof(color) == "Color3" and color or nil
	applyTheme(Library.ThemeName, true)
end

function Library:Copy(text)
	local fn = setclipboard or toclipboard or (syn and syn.write_clipboard)
	return fn ~= nil and (pcall(fn, text))
end

function Library:SetTransparency(v)
	Library.Transparency = v
	for _, f in ipairs(TransFrames) do tween(f, { BackgroundTransparency = v }, 0.25) end
end

local function textWidth(text, size, font)
	local ok, sz = pcall(function()
		return TextService:GetTextSize(tostring(text), size, resolveFont(font), Vector2.new(10000, 100))
	end)
	if ok and sz then return sz.X end
	return #tostring(text) * size * 0.6
end

local function fitLine(lbl, maxSize, minSize, inset, fixedW)
	lbl.TextWrapped = false
	lbl.TextYAlignment = Enum.TextYAlignment.Center
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	local function refit()
		local w = fixedW or (lbl.AbsoluteSize.X / math.max(getScale(), 0.01))
		w = w - (inset or 0) - 2
		if w <= 4 then return end
		local size = maxSize
		while size > minSize and textWidth(lbl.Text, size, lbl.Font) > w do
			size -= 1
		end
		if lbl.TextSize ~= size then lbl.TextSize = size end
	end
	connect(lbl:GetPropertyChangedSignal("AbsoluteSize"), refit)
	connect(lbl:GetPropertyChangedSignal("Text"), refit)
	connect(lbl:GetPropertyChangedSignal("Font"), refit)
	task.defer(refit)
	return refit
end

do
	local KP = NumberSequenceKeypoint.new
	local NOTIFY_W, NOTIFY_MAX, NOTIFY_OFF, GAP = 288, 5, 324, 6
	local RADIUS, BADGE, PADX, TEXT_X, LIP = 12, 26, 10, 46, 3
	local TEXT_W = NOTIFY_W - TEXT_X - 40

	local holder = new("Frame", {
		Name = "Notifications", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -12),
		Size = UDim2.fromOffset(NOTIFY_W, 560), ZIndex = 300, Parent = Gui,
	})
	local holderList = new("UIListLayout", {
		Padding = UDim.new(0, 0), SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right, Parent = holder,
	})

	local toasts, serial, sgn = {}, 0, 1
	Library.NotifySides = { "Bottom Right", "Bottom Left", "Top Right", "Top Left" }

	function Library:SetNotifySide(name)
		local text = tostring(name or "")
		local right, top = text:find("Right") ~= nil, text:find("Top") ~= nil
		sgn = right and 1 or -1
		holder.AnchorPoint = Vector2.new(right and 1 or 0, top and 0 or 1)
		holder.Position = UDim2.new(right and 1 or 0, right and -16 or 16, top and 0 or 1, top and 56 or -12)
		holderList.HorizontalAlignment = right and Enum.HorizontalAlignment.Right or Enum.HorizontalAlignment.Left
		holderList.VerticalAlignment = top and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Bottom
	end

	local TONES = {
		info = { Icon = "info", Name = "Info" },
		success = { Color = Color3.fromRGB(64, 196, 108), Icon = "check", Name = "Success" },
		warning = { Color = Color3.fromRGB(242, 178, 44), Icon = "warning", Name = "Warning" },
		error = { Color = Color3.fromRGB(228, 70, 80), Icon = "close", Name = "Error" },
		["continue"] = { Color = Color3.fromRGB(56, 189, 200), Icon = "play", Name = "Continue" },
		loading = { Icon = "refresh", Name = "Loading" },
	}
	local ALIAS = {
		warn = "warning", danger = "error", fail = "error", failed = "error", ok = "success",
		notice = "info", proceed = "continue", ["next"] = "continue", wait = "loading",
	}

	local function onTone(c)
		local l = 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
		return l > 0.55 and Color3.fromRGB(12, 12, 12) or Color3.new(1, 1, 1)
	end

	local function makeRing(parent, tone, size, thick, center)
		local root = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = center, Size = UDim2.fromOffset(size, size), ZIndex = 4, Parent = parent,
		})
		local track = new("Frame", { Size = UDim2.fromScale(1, 1), ZIndex = 4, Parent = root })
		round(track)
		new("UIStroke", { Stk = "Hover", Thickness = thick, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = track })
		local m = thick + 2
		local seq = NumberSequence.new({ KP(0, 0), KP(0.499, 0), KP(0.5, 1), KP(1, 1) })
		local function half(right)
			local clip = new("Frame", {
				Position = right and UDim2.fromOffset(size / 2, -m) or UDim2.fromOffset(-m, -m),
				Size = UDim2.fromOffset(size / 2 + m, size + m * 2), ClipsDescendants = true, ZIndex = 5, Parent = root,
			})
			local disc = new("Frame", {
				Position = right and UDim2.fromOffset(-size / 2, m) or UDim2.fromOffset(m, m),
				Size = UDim2.fromOffset(size, size), ZIndex = 5, Parent = clip,
			})
			round(disc)
			local props = { Thickness = thick, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = disc }
			if tone then props.Color = tone else props.Stk = "Accent" end
			local st = new("UIStroke", props)
			return new("UIGradient", { Transparency = seq, Rotation = right and 180 or 360, Parent = st })
		end
		local rightG, leftG = half(true), half(false)
		local ring = { Root = root }
		function ring.Set(frac)
			local a = math.clamp(frac, 0, 1) * 360
			rightG.Rotation = math.clamp(a, 0, 180)
			leftG.Rotation = 180 + math.clamp(a - 180, 0, 180)
		end
		function ring.Hide()
			rightG.Rotation = 0
			leftG.Rotation = 180
		end
		ring.Set(1)
		return ring
	end

	function Library:Notify(o)
		o = o or {}
		local rawKey = string.lower(tostring(o.Type or "info"))
		local key = ALIAS[rawKey] or rawKey
		local def = TONES[key] or TONES.info
		if not TONES[key] then key = "info" end
		local tone = typeof(o.Color) == "Color3" and o.Color or def.Color
		local dur = tonumber(o.Duration)
		if Library.Prefs.NotifyDND and key ~= "error" and key ~= "warning" then
			local quietHandle = { Dismiss = function() end }
			function quietHandle:Close() end
			return quietHandle
		end
		if dur == nil then dur = (key == "loading") and 0 or 4 end
		if dur > 0 then dur = dur * Library.Prefs.NotifyDur end
		while #toasts >= math.max(1, Library.Prefs.NotifyMax) do toasts[1].Dismiss() end
		serial += 1
		local sg = sgn

		local icon = o.Icon or def.Icon
		local title = tostring(o.Title or def.Name)
		local body = tostring(o.Content or "")
		local actions = type(o.Actions) == "table" and o.Actions or {}

		local bodyH = 0
		if body ~= "" then
			local okS, sz = pcall(function()
				return TextService:GetTextSize(body, 12, resolveFont(FONT), Vector2.new(TEXT_W, 10000))
			end)
			bodyH = (okS and sz) and (math.ceil(sz.Y) + 2) or (math.ceil(#body / 32) * 15 + 2)
		end
		local plain = bodyH == 0 and #actions == 0
		local textBottom = bodyH > 0 and (27 + bodyH) or 26
		local actY = textBottom + 6
		local cardH = (#actions > 0) and (actY + 24 + 10) or (textBottom + 10)
		cardH = math.max(BADGE + PADX * 2, cardH)
		local H = cardH + LIP
		local titleY = plain and math.floor((cardH - 18) / 2) or 8
		local tileY = plain and math.floor((cardH - BADGE) / 2) or PADX
		local edgeCol = tone or Theme.Accent
		local tsize = 13
		while tsize > 11 and textWidth(title, tsize, FONT_BOLD) > TEXT_W - 2 do tsize -= 1 end

		local slot = new("Frame", { Size = UDim2.new(1, 0, 0, 0), LayoutOrder = serial, Parent = holder })
		local mover = new("Frame", { Position = UDim2.fromOffset(NOTIFY_OFF * sg, 0), Size = UDim2.new(1, 0, 0, H), Parent = slot })
		local shadow = makeShadow(mover, RADIUS, { Steps = 4, Step = 4, Alpha = 0.06, Offset = 6 })
		shadow:Set(false)

		local lip = new("Frame", {
			Name = "Lip", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Card:Lerp(edgeCol, 0.22):Lerp(Color3.new(0, 0, 0), 0.55),
			BackgroundTransparency = 1, ZIndex = 1, Parent = mover,
		})
		corner(lip, RADIUS)
		local card = new("CanvasGroup", {
			Name = "Card", Size = UDim2.new(1, 0, 1, -LIP), Bg = "Card", GroupTransparency = 1, ZIndex = 1, Parent = mover,
		})
		corner(card, RADIUS)

		local wash = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = edgeCol, ZIndex = 1, Active = false, Parent = card })
		new("UIGradient", { Transparency = NumberSequence.new({ KP(0, 0.8), KP(0.6, 0.95), KP(1, 1) }), Parent = wash })
		local gloss = new("Frame", { Size = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 1, Active = false, Parent = card })
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ KP(0, 0.9), KP(1, 1) }), Parent = gloss })
		local shade = new("Frame", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0.5, 0),
			BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 1, Active = false, Parent = card,
		})
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ KP(0, 1), KP(1, 0.78) }), Parent = shade })
		local hl = new("Frame", { Position = UDim2.fromOffset(RADIUS, 0), Size = UDim2.new(1, -RADIUS * 2, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 2, Active = false, Parent = card })
		new("UIGradient", { Transparency = NumberSequence.new({ KP(0, 1), KP(0.5, 0.5), KP(1, 1) }), Parent = hl })

		local hit = new("TextButton", { Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = card })
		local tile, tIcon, tStroke = iconTile(card, icon, BADGE, 16, { Position = UDim2.fromOffset(PADX, tileY), ZIndex = 3 }, tone ~= nil)
		if tone ~= nil then TileSet[tile] = nil end
		if tone then
			tile.BackgroundColor3 = Theme.Card:Lerp(tone, 0.2)
			tStroke.Color = tone:Lerp(Theme.Card, 0.55)
			tintIcon(tIcon, tone, 0.01)
		end
		local spin
		if key == "loading" then
			spin = TweenService:Create(tIcon, TweenInfo.new(0.9, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = 360 })
			spin:Play()
		end

		new("TextLabel", {
			Text = title, Font = FONT_BOLD, TextSize = tsize, Fg = "Text", Position = UDim2.fromOffset(TEXT_X, titleY),
			Size = UDim2.fromOffset(TEXT_W, 18), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3, Parent = card,
		})
		if bodyH > 0 then
			new("TextLabel", {
				Text = body, Fg = "SubText", TextSize = 12, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
				Position = UDim2.fromOffset(TEXT_X, 27), Size = UDim2.fromOffset(TEXT_W, bodyH), ZIndex = 3, Parent = card,
			})
		end

		local ring
		local cx, cy = NOTIFY_W - PADX - 11, cardH / 2
		if dur > 0 then ring = makeRing(card, tone, 22, 2, UDim2.fromOffset(cx, cy)) end
		local xIcon = makeIcon(card, "close", 9, "SubText", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx, cy), ZIndex = 6,
		})

		local outline = new("Frame", { Name = "Outline", Size = UDim2.new(1, 0, 1, -LIP), ZIndex = 3, Active = false, Parent = mover })
		corner(outline, RADIUS)
		local ost = stroke(outline)
		ost.Transparency = 1
		local entry = { dead = false, hover = false, held = false }
		local timerCon

		local function dismiss()
			if entry.dead then return end
			entry.dead = true
			if timerCon then timerCon:Disconnect() end
			if spin then pcall(function() spin:Cancel() end) end
			hit.Active = false
			hit.Visible = false
			for i = #toasts, 1, -1 do
				if toasts[i] == entry then table.remove(toasts, i) end
			end
			tween(mover, { Position = UDim2.fromOffset(NOTIFY_OFF * sg, 0) }, 0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			tween(card, { GroupTransparency = 1 }, 0.26)
			tween(lip, { BackgroundTransparency = 1 }, 0.26)
			tween(ost, { Transparency = 1 }, 0.2)
			shadow:Fade(false, 0.2)
			task.delay(0.28, function()
				if not slot.Parent then return end
				tween(slot, { Size = UDim2.new(1, 0, 0, 0) }, 0.22, Enum.EasingStyle.Quint)
				task.delay(0.24, function()
					if slot.Parent then slot:Destroy() end
					prune()
				end)
			end)
		end
		entry.Dismiss = dismiss

		local actX = TEXT_X
		for idx, a in ipairs(actions) do
			if type(a) == "table" then
				local label = tostring(a.Text or "OK")
				local bw = math.max(52, math.ceil(textWidth(label, 11, FONT_BOLD)) + 22)
				local primary = a.Primary == true or (a.Primary == nil and idx == 1)
				local AP = pill3D(card, {
					Position = UDim2.fromOffset(actX, actY), Size = UDim2.fromOffset(bw, 24), Lip = 2,
					Mix = primary and 1 or 0, Tone = primary and tone or nil, ZIndex = 6,
				})
				local al = new("TextLabel", {
					Text = label, Font = FONT_BOLD, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center,
					Size = UDim2.fromScale(1, 1), Parent = AP.Content,
				})
				AP:BindLabel(al)
				local b = new("TextButton", { Position = UDim2.fromOffset(actX, actY), Size = UDim2.fromOffset(bw, 24), ZIndex = 8, Parent = card })
				AP:Attach(b, true)
				onClick(b, function()
					AP:Flash()
					if type(a.Callback) == "function" then task.spawn(a.Callback) end
					if a.Dismiss ~= false then dismiss() end
				end, true)
				actX += bw + 6
			end
		end

		if not IS_TOUCH then
			hit.MouseEnter:Connect(function()
				if entry.dead then return end
				entry.hover = true
				tween(ost, { Color = edgeCol }, 0.15)
				tintIcon(xIcon, Theme.Text, 0.15)
			end)
			hit.MouseLeave:Connect(function()
				if entry.dead then return end
				entry.hover = false
				tween(ost, { Color = Theme.Stroke }, 0.2)
				tintIcon(xIcon, Theme.SubText, 0.2)
			end)
		end

		hit.InputBegan:Connect(function(i)
			local ty = i.UserInputType
			if ty ~= Enum.UserInputType.MouseButton1 and ty ~= Enum.UserInputType.Touch then return end
			if entry.dead then return end
			entry.held = true
			local function cursor()
				if ty == Enum.UserInputType.Touch then return Vector2.new(i.Position.X, i.Position.Y) end
				return UserInputService:GetMouseLocation()
			end
			local start = cursor()
			local moved, dragging = 0, false
			local loop = RunService.RenderStepped:Connect(function()
				if entry.dead then return end
				moved = (cursor().X - start.X) * sg
				if math.abs(moved) > TAP_SLOP then dragging = true end
				if dragging then
					local d = math.max(0, moved)
					mover.Position = UDim2.fromOffset(d * sg, 0)
					card.GroupTransparency = math.clamp(d / (NOTIFY_W * 0.9), 0, 0.85)
					lip.BackgroundTransparency = card.GroupTransparency
				end
			end)
			local con
			con = i.Changed:Connect(function()
				local s = i.UserInputState
				if s ~= Enum.UserInputState.End and s ~= Enum.UserInputState.Cancel then return end
				con:Disconnect()
				loop:Disconnect()
				entry.held = false
				if entry.dead then return end
				if s == Enum.UserInputState.End and (not dragging or moved > 70) then
					dismiss()
				else
					tween(mover, { Position = UDim2.fromOffset(0, 0) }, 0.32, Enum.EasingStyle.Back)
					tween(card, { GroupTransparency = 0 }, 0.2)
					tween(lip, { BackgroundTransparency = 0 }, 0.2)
					end
					end)
					end)

		table.insert(toasts, entry)

		tween(slot, { Size = UDim2.new(1, 0, 0, H + GAP) }, 0.36, Enum.EasingStyle.Quint)
		tween(mover, { Position = UDim2.fromOffset(0, 0) }, 0.5, Enum.EasingStyle.Quint)
		tween(card, { GroupTransparency = 0 }, 0.3)
		tween(lip, { BackgroundTransparency = 0 }, 0.3)
		shadow:Fade(true, 0.4)
		tween(ost, { Transparency = 0 }, 0.25)
		FX.pop(tile, 0.6, 0.55)

		if dur > 0 then
			local left = dur
			timerCon = RunService.Heartbeat:Connect(function(dt)
				if entry.dead then return end
				if not card.Parent then
					entry.dead = true
					if timerCon then timerCon:Disconnect() end
					return
				end
				if entry.hover or entry.held then return end
				left -= dt
				if ring then ring.Set(math.clamp(left / dur, 0, 1)) end
				if left <= 0 then dismiss() end
			end)
		end

		local handle = { Dismiss = dismiss }
		function handle:Close() dismiss() end
		return handle
	end

	function Library:Info(title, content, dur)
		return Library:Notify({ Type = "info", Title = title, Content = content, Duration = dur })
	end
	function Library:Success(title, content, dur)
		return Library:Notify({ Type = "success", Title = title, Content = content, Duration = dur })
	end
	function Library:Warn(title, content, dur)
		return Library:Notify({ Type = "warning", Title = title, Content = content, Duration = dur })
	end
	function Library:Error(title, content, dur)
		return Library:Notify({ Type = "error", Title = title, Content = content, Duration = dur })
	end
end

function Library:ListConfigs()
	local list = {}
	if not (HasFS and listfiles) then return list end
	local dir = Library.ConfigFolder .. "/configs"
	if not isfolder(dir) then return list end
	for _, p in ipairs(listfiles(dir)) do
		local n = tostring(p):match("([^/\\]+)%.json$")
		if n then list[#list + 1] = n end
	end
	table.sort(list)
	return list
end

local function encodeValue(v)
	if typeof(v) == "EnumItem" then
		return { __enum = tostring(v.EnumType), __key = v.Name }
	elseif typeof(v) == "Color3" then
		return { __c3 = v:ToHex() }
	end
	return v
end

local function decodeValue(v)
	if type(v) == "table" then
		if v.__c3 then return Color3.fromHex(v.__c3) end
		if v.__key then return Enum[v.__enum or "KeyCode"][v.__key] end
	end
	return v
end

local function sameValue(a, b)
	if type(a) ~= type(b) then return false end
	if type(a) == "number" then return math.abs(a - b) < 1e-6 end
	if type(a) ~= "table" then return a == b end
	for k, v in pairs(a) do
		if not sameValue(v, b[k]) then return false end
	end
	for k in pairs(b) do
		if a[k] == nil then return false end
	end
	return true
end

local function configFlags(data)
	if type(data) ~= "table" then return nil end
	if type(data.flags) == "table" then return data.flags end
	return data
end

function Library:SnapshotConfig()
	local data = {}
	for flag, obj in pairs(Library.Options) do
		local v = obj.Value
		if v ~= nil then
			local e = encodeValue(v)
			if pcall(HttpService.JSONEncode, HttpService, { e }) then data[flag] = e end
		end
	end
	return data
end

function Library:ExportConfig()
	return HttpService:JSONEncode({ _zystrix = 1, flags = Library:SnapshotConfig() })
end

local IMPORT_FIRST = { "UI_Theme", "UI_Accent", "UI_AccentOn" }

function Library:ImportConfig(text)
	text = tostring(text or "")
	local from, to = text:find("{"), text:match(".*()}")
	if not from or not to then return false, 0 end
	local ok, data = pcall(function() return HttpService:JSONDecode(text:sub(from, to)) end)
	data = ok and configFlags(data)
	if not data then return false, 0 end
	local applied = 0
	local function apply(flag, v)
		local obj = Library.Options[flag]
		if obj and pcall(function() obj:Set(decodeValue(v)) end) then applied += 1 end
	end
	for _, flag in ipairs(IMPORT_FIRST) do
		if data[flag] ~= nil then apply(flag, data[flag]) end
	end
	for flag, v in pairs(data) do
		if not table.find(IMPORT_FIRST, flag) then apply(flag, v) end
	end
	return applied > 0, applied
end

function Library:ResetAll()
	for _, obj in pairs(Library.Options) do
		pcall(function() obj:Set(obj.Initial) end)
	end
end

function Library:ConfigPath(name)
	return Library.ConfigFolder .. "/configs/" .. name .. ".json"
end

function Library:ConfigDiff(name)
	if not (HasFS and name and isfile(Library:ConfigPath(name))) then return nil end
	local ok, data = pcall(function() return configFlags(HttpService:JSONDecode(readfile(Library:ConfigPath(name)))) end)
	if not ok or not data then return nil end
	local now, changed = Library:SnapshotConfig(), 0
	for flag, v in pairs(now) do
		if not sameValue(data[flag], v) then changed += 1 end
	end
	for flag in pairs(data) do
		if now[flag] == nil and Library.Options[flag] then changed += 1 end
	end
	return changed
end

function Library:SaveConfig(name)
	if not HasFS then return false end
	name = tostring(name or ""):gsub("[^%w_%- ]", "")
	name = name:match("^%s*(.-)%s*$")
	if name == "" then return false end
	ensureFolder(ROOT)
	ensureFolder(Library.ConfigFolder)
	ensureFolder(Library.ConfigFolder .. "/configs")
	local ok = pcall(function()
		writefile(Library:ConfigPath(name), Library:ExportConfig())
		writefile(Library.ConfigFolder .. "/last.txt", name)
	end)
	return ok, name
end

function Library:LoadConfig(name)
	if not HasFS or not name then return false, 0 end
	local path = Library:ConfigPath(name)
	if not isfile(path) then return false, 0 end
	local okR, text = pcall(readfile, path)
	if not okR then return false, 0 end
	local ok, n = Library:ImportConfig(text)
	if not ok then return false, 0 end
	pcall(writefile, Library.ConfigFolder .. "/last.txt", name)
	return true, n
end

function Library:Unload()
	if SliderLock.Active then pcall(SliderLock.Active) end
	if Library._noRender then pcall(function() RunService:Set3dRenderingEnabled(true) end) end
	if Library._prevCap ~= nil and setfpscap then pcall(setfpscap, Library._prevCap) end
	if Library._blur then pcall(function() Library._blur:Destroy() end) end
	for _, c in ipairs(Library.Connections) do pcall(function() c:Disconnect() end) end
	Library.Connections = {}
	pcall(function() Gui:Destroy() end)
	env.__NexoUI = nil
end

local Section = {}
Section.__index = Section

function Section:_next()
	self.Order += 1
	return self.Order
end

local function register(obj, o)
	obj.Flag = o.Flag
	obj.Initial = obj.Value
	if o.Flag then
		Library.Options[o.Flag] = obj
		Library.Flags[o.Flag] = obj.Value
	end
end

local function fire(obj, o)
	if obj.Flag then
		Library.Flags[obj.Flag] = obj.Value
		Library._dirty = true
	end
	if o.Callback then task.spawn(o.Callback, obj.Value) end
	if obj._listeners then
		for _, f in ipairs(obj._listeners) do task.spawn(f, obj.Value) end
	end
	if obj.Flag and Library.OnFlagChanged then task.spawn(Library.OnFlagChanged, obj.Flag, obj.Value) end
end

local function quiet(obj)
	if obj.Flag then Library.Flags[obj.Flag] = obj.Value end
end

local function makeRow(sec, height, bgKey)
	local row = new("Frame", { Size = UDim2.new(1, 0, 0, height or 36), Bg = bgKey or "Element", LayoutOrder = sec:_next(), Parent = sec.Content })
	corner(row, 8)
	topLight(row, { Inset = 12 })
	return row
end

local function indexItem(sec, name, kind, row, icon)
	local tab = sec.Tab
	local win = tab and tab.Window
	if win and win._register then
		win:_register({ Name = name, Kind = kind, Tab = tab, Section = sec, Row = row, Icon = icon })
	end
end

local function fitLabel(lbl, size, height)
	lbl.TextSize = size
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.TextWrapped = height >= 30
end

local function rowLabel(row, text, width, shift)
	shift = shift or 0
	width = width or UDim2.new(1, -24, 1, 0)
	local lbl = new("TextLabel", {
		Text = text or "", Fg = "Text", Position = UDim2.fromOffset(12 + shift, 0),
		Size = UDim2.new(width.X.Scale, width.X.Offset - shift - 12, width.Y.Scale, width.Y.Offset),
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = row,
	})
	fitLine(lbl, 12, 9)
	return lbl
end

local function rowIcon(row, spec, cy)
	if not spec then return 0 end
	local pos = cy and UDim2.new(0, 12, 0, cy) or UDim2.new(0, 12, 0.5, 0)
	makeIcon(row, spec, 16, "SubText", { AnchorPoint = Vector2.new(0, 0.5), Position = pos })
	return 26
end

local function onHover(gui, enter, leave)
	if IS_TOUCH then return end
	connect(gui.MouseEnter, enter)
	connect(gui.MouseLeave, leave)
end

function onClick(btn, fn, eager)
	local last = 0
	local function fire(pos)
		if not grabFree() then return end
		local now = os.clock()
		if now - last < 0.06 then return end
		last = now
		fn(pos)
	end
	connect(btn.InputBegan, function(i)
		local t = i.UserInputType
		local p0 = Vector2.new(i.Position.X, i.Position.Y)
		if t == Enum.UserInputType.MouseButton1 then
			fire(p0)
		elseif t == Enum.UserInputType.Touch then
			if eager then
				fire(p0)
				return
			end
			local start = i.Position
			local con
			con = i.Changed:Connect(function()
				local st = i.UserInputState
				if st == Enum.UserInputState.End then
					con:Disconnect()
					if (i.Position - start).Magnitude <= TAP_SLOP then fire(p0) end
				elseif st == Enum.UserInputState.Cancel then
					con:Disconnect()
				end
			end)
		end
	end)
end
local function hoverRow(row, hit, key)
	onHover(hit,
		function() tween(row, { BackgroundColor3 = Theme.Hover }, 0.15) end,
		function() tween(row, { BackgroundColor3 = Theme[key or "Element"] }, 0.2) end)
end

local function sideControl(box)
	new("UISizeConstraint", { MinSize = Vector2.new(92, 22), MaxSize = Vector2.new(150, 22), Parent = box })
end
local SIDE_LABEL = UDim2.new(0.55, -14, 1, 0)
local SIDE_BOX = UDim2.new(0.45, -6, 0, 22)

local function restElement() return Theme.Element end
local function restHover() return Theme.Hover end

function Section:AddToggle(o)
	local row = makeRow(self, 34)
	indexItem(self, o.Name, "Toggle", row, o.Icon)
	local hasGear = type(o.Options) == "function"
	rowLabel(row, o.Name, UDim2.new(1, hasGear and -102 or -68, 1, 0), rowIcon(row, o.Icon))

	local PW, PH, KS, PAD = 40, 20, 14, 3
	local P = pill3D(row, {
		Name = "Switch", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, -1),
		Size = UDim2.fromOffset(PW, PH + 3), Lip = 3, Mix = o.Default and 1 or 0,
	})
	local pill = P.Host
	local knob = new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, PAD, 0.5, 0), Size = UDim2.fromOffset(KS, KS),
		BackgroundColor3 = Theme.SubText, ZIndex = 2, Parent = P.Content,
	})
	round(knob)
	gradient(knob, 190)
	new("UIStroke", { Color = Color3.new(0, 0, 0), Transparency = 0.7, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = knob })
	local tick = new("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 0),
		ImageTransparency = 1, Img = "Accent", Parent = knob,
	})
	local dash = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(6, 2), Bg = "Hover", Parent = knob })
	round(dash)

	local hit = hitZone(row, {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(hasGear and 64 or HIT_W, 40),
	})

	local obj = { Type = "Toggle", Value = o.Default and true or false }
	local tok = 0
	local function kx(on) return on and (PW - PAD - KS) or PAD end
	local function render(instant)
		local on = obj.Value
		local kc = on and Theme.AccentText or Theme.SubText
		local kp = UDim2.new(0, kx(on), 0.5, 0)
		tok += 1
		local my = tok
		P:SetMix(on and 1 or 0, instant and 0 or 0.16)
		if instant then
			knob.BackgroundColor3 = kc
			knob.Position = kp
			knob.Size = UDim2.fromOffset(KS, KS)
			tick.Size = on and UDim2.fromOffset(9, 9) or UDim2.fromOffset(0, 0)
			tick.ImageTransparency = on and 0 or 1
			dash.BackgroundTransparency = on and 1 or 0
			return
		end
		tween(dash, { BackgroundTransparency = on and 1 or 0 }, 0.14, Enum.EasingStyle.Quad)
		tween(knob, { BackgroundColor3 = kc }, 0.14, Enum.EasingStyle.Quad)
		tween(knob, { Position = kp }, 0.32, Enum.EasingStyle.Back)
		tween(knob, { Size = UDim2.fromOffset(KS + 4, KS - 2) }, 0.08, Enum.EasingStyle.Quad)
		task.delay(0.08, function()
			if my == tok then tween(knob, { Size = UDim2.fromOffset(KS, KS) }, 0.3, Enum.EasingStyle.Back) end
		end)
		if on then
			tick.Rotation = -60
			tween(tick, { Size = UDim2.fromOffset(9, 9), ImageTransparency = 0, Rotation = 0 }, 0.4, Enum.EasingStyle.Back)
		else
			tween(tick, { Size = UDim2.fromOffset(0, 0), ImageTransparency = 1, Rotation = 40 }, 0.16, Enum.EasingStyle.Quad)
		end
	end
	render(true)
	FX.whenReady(function()
		if FX.Assets.tick then tick.Image = FX.Assets.tick end
	end)
	Hooks[#Hooks + 1] = function(instant)
		if knob.Parent then tween(knob, { BackgroundColor3 = obj.Value and Theme.AccentText or Theme.SubText }, instant and 0 or 0.3) end
	end

	local function play() end

	onHover(hit,
		function() FX.scaleTo(pill, 1.06, 0.18, Enum.EasingStyle.Back) end,
		function() FX.scaleTo(pill, 1, 0.2) end)
	connect(hit.MouseButton1Down, function() FX.scaleTo(pill, 0.92, 0.07) end)
	connect(hit.MouseButton1Up, function() FX.scaleTo(pill, IS_TOUCH and 1 or 1.06, 0.4, Enum.EasingStyle.Back) end)

	function obj:Set(v, silent, click)
		v = v and true or false
		local changed = v ~= self.Value
		self.Value = v
		if changed then
			render(false)
			play(v, click)
		end
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Get() return self.Value end
	onClick(hit, function(pos) obj:Set(not obj.Value, false, pos or true) end)

	if hasGear then
		local gear = new("Frame", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -68, 0.5, 0), Size = UDim2.fromOffset(26, 26), Bg = "Hover", Parent = row,
		})
		corner(gear, 8)
		local gst = stroke(gear)
		local gsc = new("UIScale", { Parent = gear })
		local gicon = makeIcon(gear, "settings", 14, "SubText", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
		local gz = hitZone(row, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -64, 0.5, 0), Size = UDim2.fromOffset(34, 40), ZIndex = 3 })

		local drawer = new("Frame", { Size = UDim2.new(1, 0, 0, 0), Visible = false, ClipsDescendants = true, LayoutOrder = self:_next(), Parent = self.Content })
		local inner = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, Bg = "Card", Parent = drawer })
		corner(inner, 8)
		stroke(inner)
		padding(inner, 6, 6, 6, 6)
		local il = listLayout(inner, 5)
		local sub = setmetatable({
			Tab = self.Tab, Name = o.Name, Content = inner, Scroll = self.Scroll, Order = 0, Collapsed = true, _tok = 0,
		}, Section)
		local okb, errb = pcall(o.Options, sub, obj)
		if not okb then warn("NexoUI gear options failed: " .. tostring(errb)) end

		local tok = 0
		local function setOpen(v)
			v = v and true or false
			if sub.Collapsed == not v then return end
			sub.Collapsed = not v
			tok += 1
			local my = tok
			tween(gicon, { Rotation = v and 90 or 0 }, 0.35, Enum.EasingStyle.Back)
			tween(gst, { Color = v and Theme.Accent or Theme.Stroke }, 0.18)
			tween(gear, { BackgroundColor3 = v and Theme.Accent or Theme.Hover }, 0.18)
			tintIcon(gicon, v and Theme.AccentText or Theme.SubText, 0.18)
			local sc = math.max(getScale(), 0.05)
			if v then
				drawer.AutomaticSize = AutoNone
				drawer.Size = UDim2.new(1, 0, 0, 0)
				drawer.Visible = true
				local target = il.AbsoluteContentSize.Y / sc + 12
				local tw = tween(drawer, { Size = UDim2.new(1, 0, 0, target) }, 0.3, Enum.EasingStyle.Back)
				tw.Completed:Connect(function()
					if tok == my and not sub.Collapsed then drawer.AutomaticSize = AutoY end
				end)
			else
				local cur = drawer.AbsoluteSize.Y / sc
				drawer.AutomaticSize = AutoNone
				drawer.Size = UDim2.new(1, 0, 0, cur)
				tween(drawer, { Size = UDim2.new(1, 0, 0, 0) }, 0.22)
				task.delay(0.24, function()
					if tok == my and sub.Collapsed then drawer.Visible = false end
				end)
			end
		end
		function sub:SetCollapsed(v) setOpen(not v) end
		obj.Drawer = sub
		Hooks[#Hooks + 1] = function(instant)
			local v = not sub.Collapsed
			tween(gst, { Color = v and Theme.Accent or Theme.Stroke }, instant and 0 or 0.2)
			tween(gear, { BackgroundColor3 = v and Theme.Accent or Theme.Hover }, instant and 0 or 0.2)
			tintIcon(gicon, v and Theme.AccentText or Theme.SubText, instant and 0 or 0.2)
		end
		onHover(gz,
			function()
				tween(gsc, { Scale = 1.1 }, 0.15, Enum.EasingStyle.Back)
				if sub.Collapsed then
					tween(gear, { BackgroundColor3 = Theme.Stroke }, 0.12)
					tintIcon(gicon, Theme.Text, 0.12)
				end
			end,
			function()
				tween(gsc, { Scale = 1 }, 0.2)
				if sub.Collapsed then
					tween(gear, { BackgroundColor3 = Theme.Hover }, 0.18)
					tintIcon(gicon, Theme.SubText, 0.18)
				end
			end)
		connect(gz.MouseButton1Down, function() tween(gsc, { Scale = 0.88 }, 0.06) end)
		connect(gz.MouseButton1Up, function() tween(gsc, { Scale = 1 }, 0.25, Enum.EasingStyle.Back) end)
		onClick(gz, function()
			closePopup()
			setOpen(sub.Collapsed)
		end, true)
	end

	register(obj, o)
	return obj
end

function Section:AddSlider(o)
	local min, max, inc = o.Min or 0, o.Max or 100, o.Increment or 1
	local decimals = 0
	local frac = tostring(inc):match("%.(%d+)")
	if frac then decimals = #frac end

	local row = makeRow(self, 42)
	indexItem(self, o.Name, "Slider", row, o.Icon)
	local sh = rowIcon(row, o.Icon, 17)
	rowLabel(row, o.Name, UDim2.new(1, -80, 0, 22), sh).Position = UDim2.fromOffset(12 + sh, 3)
	local valueLbl
	local vst
	if o.Input == false then
		valueLbl = new("TextLabel", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 3), Size = UDim2.fromOffset(66, 22),
			TextXAlignment = Enum.TextXAlignment.Right, Fg = "SubText", TextSize = 12, Parent = row,
		})
	else
		valueLbl = new("TextBox", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 3), Size = UDim2.fromOffset(58, 20),
			Bg = "Hover", Fg = "Text", Ph = "SubText", TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center,
			ClipsDescendants = true, Parent = row,
		})
		round(valueLbl)
		vst = stroke(valueLbl)
	end
	local track = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 1, -11), Size = UDim2.new(1, -24, 0, 4), Bg = "Stroke", Parent = row })
	round(track)
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), Bg = "Accent", Parent = track })
	round(fill)
	gradient(fill, 176)
	local knob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(12, 12), Bg = "Text", Parent = fill })
	round(knob)
	gradient(knob, 190)
	local hit = hitZone(row, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 22) })

	local obj = { Type = "Slider", Value = min, Min = min, Max = max, Step = inc }
	local fillTime, fillStyle = 0.08, Enum.EasingStyle.Quad
	local halo
	local function render()
		local pct = (obj.Value - min) / math.max(max - min, 1e-9)
		tween(fill, { Size = UDim2.fromScale(pct, 1) }, fillTime, fillStyle)
		valueLbl.Text = string.format("%." .. decimals .. "f", obj.Value) .. (o.Suffix or "")
	end
	function obj:Set(v, silent)
		v = math.clamp(tonumber(v) or min, min, max)
		v = math.floor((v - min) / inc + 0.5) * inc + min
		v = math.clamp(tonumber(string.format("%." .. decimals .. "f", v)), min, max)
		self.Value = v
		render()
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Get() return self.Value end

	local dragging, dragInput, stateCon = false, nil, nil
	local scroll = self.Scroll
	local scrollCon, lockPos = nil, nil

	local function fromX(x)
		local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		local before = obj.Value
		obj:Set(min + (max - min) * rel)
		return before ~= obj.Value
	end

	local function knobCenter()
		return Vector2.new(knob.AbsolutePosition.X + knob.AbsoluteSize.X / 2, knob.AbsolutePosition.Y + knob.AbsoluteSize.Y / 2)
	end

	local function ensureHalo()
		if halo or not FX.Assets.glow then return halo end
		halo = new("ImageLabel", {
			Image = FX.Assets.glow, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromOffset(44, 44), ImageTransparency = 1, ZIndex = 0, Parent = fill,
		})
		return halo
	end

	local function stop()
		if not dragging then return end
		dragging = false
		dragInput = nil
		if stateCon then
			stateCon:Disconnect()
			stateCon = nil
		end
		if SliderLock.Active == stop then SliderLock.Active = nil end
		if scrollCon then
			scrollCon:Disconnect()
			scrollCon = nil
		end
		lockPos = nil
		if scroll then scroll.ScrollingEnabled = true end
		tween(knob, { Size = UDim2.fromOffset(14, 14) }, 0.3, Enum.EasingStyle.Back)
		tween(track, { Size = UDim2.new(1, -24, 0, 6) }, 0.3, Enum.EasingStyle.Back)
		if vst then tween(vst, { Color = Theme.Stroke }, 0.25) end
		if halo then tween(halo, { ImageTransparency = 1 }, 0.3) end
		local s = uiScale(knob)
	end

	onHover(hit,
		function()
			if dragging then return end
			tween(knob, { Size = UDim2.fromOffset(16, 16) }, 0.16, Enum.EasingStyle.Back)
		end,
		function()
			if dragging then return end
			tween(knob, { Size = UDim2.fromOffset(14, 14) }, 0.2)
		end)
	connect(hit.InputBegan, function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
		if not grabFree() then return end
		if SliderLock.Active and SliderLock.Active ~= stop then SliderLock.Active() end
		if dragging then stop() end
		dragging = true
		dragInput = i
		grab(i)
		SliderLock.Active = stop
		stateCon = i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End or i.UserInputState == Enum.UserInputState.Cancel then stop() end
		end)
		if scroll then
			lockPos = scroll.CanvasPosition
			scroll.ScrollingEnabled = false
			scrollCon = scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
				if dragging and lockPos and scroll.CanvasPosition ~= lockPos then
					scroll.CanvasPosition = lockPos
				end
			end)
		end
		tween(knob, { Size = UDim2.fromOffset(18, 18) }, 0.2, Enum.EasingStyle.Back)
		tween(track, { Size = UDim2.new(1, -24, 0, 8) }, 0.25, Enum.EasingStyle.Back)
		if vst then tween(vst, { Color = Theme.Accent }, 0.15) end
		local h = ensureHalo()
		if h then
			h.ImageColor3 = Theme.Accent:Lerp(Theme.Text, 0.4)
			tween(h, { ImageTransparency = 0.55 }, 0.2)
		end
		fillTime, fillStyle = 0.28, Enum.EasingStyle.Quint
		fromX(i.Position.X)
		fillTime, fillStyle = 0.07, Enum.EasingStyle.Quad
		local s = uiScale(knob)
	end)

	connect(UserInputService.InputChanged, function(i)
		if not dragging or SliderLock.Active ~= stop or not dragInput then return end
		if dragInput.UserInputType == Enum.UserInputType.Touch then
			if i ~= dragInput then return end
		else
			if i.UserInputType ~= Enum.UserInputType.MouseMovement then return end
			if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
				stop()
				return
			end
		end
		fromX(i.Position.X)
	end)

	connect(UserInputService.InputEnded, function(i)
		if not dragging or not dragInput then return end
		if i == dragInput then
			stop()
		elseif dragInput.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseButton1 then
			stop()
		end
	end)

	if o.Input ~= false then
		connect(valueLbl.Focused, function()
			tween(vst, { Color = Theme.Accent }, 0.15)
			valueLbl.Text = string.format("%." .. decimals .. "f", obj.Value)
		end)
		connect(valueLbl.FocusLost, function()
			tween(vst, { Color = Theme.Stroke }, 0.2)
			local n = tonumber((valueLbl.Text:gsub("[^%d%.%-]", "")))
			if n then
				local before = obj.Value
				obj:Set(n, true)
				if obj.Value ~= before then fire(obj, o) end
			end
			render()
		end)
	end
	obj:Set(o.Default or min, true)
	fillTime, fillStyle = 0.08, Enum.EasingStyle.Quad

	register(obj, o)
	return obj
end

function Section:AddDropdown(o)
	local row = makeRow(self, 31)
	indexItem(self, o.Name, "Dropdown", row, o.Icon)
	rowLabel(row, o.Name, SIDE_LABEL, rowIcon(row, o.Icon))
	local box = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = SIDE_BOX, Bg = "Hover", Parent = row })
	round(box)
	gradient(box, 192)
	sideControl(box)
	local bstroke = stroke(box)
	local txt = new("TextLabel", { Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -36, 1, 0), Fg = "Text", TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Parent = box })
	new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -25, 0.5, 0), Size = UDim2.fromOffset(1, 12), Bg = "Stroke", Parent = box })
	local arrow = makeIcon(box, "chevron", 12, "SubText", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -7, 0.5, 0) })
	local hit = hitZone(row, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0.5, 0, 1, 0) })
	hoverRow(row, hit)

	local allowNone = o.AllowNone ~= false
	local NONE_ITEM = {}
	local obj = { Type = "Dropdown", Options = o.Options or {}, Value = nil }
	local function render(animate)
		if obj.Value ~= nil then
			txt.Text = tostring(obj.Value)
		elseif #obj.Options == 0 then
			txt.Text = o.Placeholder or "None"
		else
			txt.Text = "None"
		end
		local tr = obj.Value ~= nil and 0 or 0.45
		if animate then
			txt.TextTransparency = 1
			txt.Position = UDim2.fromOffset(8, 8)
			tween(txt, { TextTransparency = tr, Position = UDim2.fromOffset(8, 0) }, 0.3, Enum.EasingStyle.Quint)
		else
			tween(txt, { TextTransparency = tr }, 0.15)
		end
	end
	function obj:Set(v, silent)
		if v == nil then
			if not allowNone then return end
		elseif not table.find(self.Options, v) then
			return
		end
		local changed = v ~= self.Value
		self.Value = v
		render(changed)
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Get() return self.Value end
	function obj:Refresh(list)
		self.Options = list or {}
		if self.Value ~= nil and not table.find(self.Options, self.Value) then
			self.Value = allowNone and nil or self.Options[1]
		end
		quiet(self)
		render()
	end

	local isOpen = false
	local function open()
		closePopup()
		if #obj.Options == 0 then return end
		local entries = {}
		if allowNone then entries[1] = NONE_ITEM end
		for _, opt in ipairs(obj.Options) do entries[#entries + 1] = opt end
		local n = #entries
		isOpen = true
		local scale = getScale()
		local abs, size = box.AbsolutePosition, box.AbsoluteSize
		local w = size.X / scale
		local h = math.min(n, 6) * 28 + 8

		local blocker = new("TextButton", { Size = UDim2.fromScale(1, 1), ZIndex = 50, Parent = Gui })
		local popup = new("Frame", {
			Size = UDim2.fromOffset(w, 0), Bg = "Card", ClipsDescendants = true, ZIndex = 51, Parent = Gui,
		})
		local function place()
			if not box.Parent or not popup.Parent then return end
			local a, z = box.AbsolutePosition, box.AbsoluteSize
			local ph = h * scale
			local below = Gui.AbsoluteSize.Y - (a.Y + z.Y + 4)
			local above = a.Y - 4
			local goUp = below < ph and above > below
			popup.AnchorPoint = Vector2.new(0, goUp and 1 or 0)
			popup.Position = UDim2.fromOffset(a.X, goUp and a.Y - 4 or a.Y + z.Y + 4)
		end
		place()
		local placeCon = box:GetPropertyChangedSignal("AbsolutePosition"):Connect(place)
		corner(popup, 10)
		stroke(popup)
		new("UIScale", { Scale = scale, Parent = popup })
		local sc = new("ScrollingFrame", {
			Size = UDim2.fromOffset(w, h), CanvasSize = UDim2.new(), AutomaticCanvasSize = AutoY,
			ScrollBarThickness = 2, Sb = "Stroke", Parent = popup,
		})
		padding(sc, 4, 4, 4, 4)
		listLayout(sc, 2)
		for idx, opt in ipairs(entries) do
			local isNone = opt == NONE_ITEM
			local selected = (isNone and obj.Value == nil) or (not isNone and opt == obj.Value)
			local item = new("TextButton", {
				Size = UDim2.new(1, 0, 0, 26), Bg = "Hover", BackgroundTransparency = 1, LayoutOrder = idx,
				Text = isNone and "None" or tostring(opt), TextSize = 12, Fg = selected and "Accent" or "Text", Font = selected and FONT_BOLD or FONT,
				TextTruncate = Enum.TextTruncate.AtEnd, Parent = sc,
			})
			corner(item, 6)
			padding(item, selected and 16 or 8, 0, 8, 0)
			if selected then
				local mark = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -11, 0.5, 0), Size = UDim2.fromOffset(3, 12), Bg = "Accent", Parent = item })
				round(mark)
			end
			onHover(item,
				function() tween(item, { BackgroundTransparency = 0 }, 0.1) end,
				function() tween(item, { BackgroundTransparency = 1 }, 0.14) end)
			onClick(item, function()
				if isNone then obj:Set(nil) else obj:Set(opt) end
				closePopup()
			end)
		end
		tween(popup, { Size = UDim2.fromOffset(w, h) }, 0.2, Enum.EasingStyle.Quint)
		tween(arrow, { Rotation = 180 }, 0.25, Enum.EasingStyle.Quint)
		tween(bstroke, { Color = Theme.Accent }, 0.2)

		local scrollCon
		if self.Scroll then
			scrollCon = self.Scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(closePopup)
		end
		local function close()
			isOpen = false
			if scrollCon then scrollCon:Disconnect() end
			placeCon:Disconnect()
			tween(arrow, { Rotation = 0 }, 0.2, Enum.EasingStyle.Quint)
			tween(bstroke, { Color = Theme.Stroke }, 0.2)
			tween(popup, { Size = UDim2.fromOffset(w, 0) }, 0.14)
			blocker:Destroy()
			task.delay(0.16, function()
				popup:Destroy()
				prune()
			end)
		end
		Library.OpenPopup = close
		onClick(blocker, closePopup)
	end
	onClick(hit, function(pos)
		if isOpen then closePopup() else open() end
	end)

	local startValue = o.Default
	if startValue == nil and not allowNone then startValue = obj.Options[1] end
	obj:Set(startValue, true)
	render()
	register(obj, o)
	return obj
end

function Section:AddButton(o)
	local primary = o.Style == "Primary"
	local ghost = o.Style == "Ghost" or o.Style == "Secondary"
	local row = makeRow(self, primary and 36 or 33, "Element")
	indexItem(self, o.Name, "Button", row, o.Icon)
	local hit, P, lbl, iconImg

	if primary then
		row.BackgroundTransparency = 1
		local tl = row:FindFirstChild("TopLight")
		if tl then tl:Destroy() end
		P = pill3D(row, {
			Name = "PrimaryPill", Position = UDim2.fromOffset(0, 1), Size = UDim2.new(1, 0, 1, -2), Lip = 3, Mix = 1,
		})
		lbl = new("TextLabel", {
			Text = o.Name or "Button", Font = FONT_BOLD, TextSize = 13, AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(1, o.Icon and -76 or -28, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Center, Parent = P.Content,
		})
		P:BindLabel(lbl)
		fitLine(lbl, 13, 10)
		if o.Icon then
			iconImg = makeIcon(P.Content, o.Icon, 16, nil, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.5, 0) })
			P:BindIcon(iconImg)
		end
		hit = hitZone(row, { Size = UDim2.fromScale(1, 1) })
	else
		local hasIcon = o.Icon ~= nil
		local hasText = o.ButtonText ~= nil or not hasIcon
		local btnText = o.ButtonText or "Run"
		local want = math.ceil(textWidth(btnText, 12, FONT_BOLD)) + (hasIcon and 44 or 32)
		local pw = hasText and math.clamp(math.max(want, hasIcon and 86 or 62), 62, 176) or 40
		lbl = rowLabel(row, o.Name, UDim2.new(1, -(pw + 24), 1, 0))
		fitLine(lbl, 12, 10)
		P = pill3D(row, {
			Name = "ActionPill", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, -1),
			Size = UDim2.fromOffset(pw, 26), Lip = 3, Mix = ghost and 0 or 1,
		})
		if hasIcon then
			if hasText then
				iconImg = makeIcon(P.Content, o.Icon, 14, nil, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0) })
			else
				iconImg = makeIcon(P.Content, o.Icon, 16, nil, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
			end
			P:BindIcon(iconImg)
		end
		if hasText then
			local pillLbl = new("TextLabel", {
				Text = btnText, TextSize = 12, Font = FONT_BOLD, TextXAlignment = Enum.TextXAlignment.Center,
				Position = UDim2.fromOffset(hasIcon and 16 or 0, 0), Size = UDim2.new(1, hasIcon and -16 or 0, 1, 0),
				Parent = P.Content,
			})
			P:BindLabel(pillLbl)
			fitLine(pillLbl, 12, 9, 8, pw - (hasIcon and 16 or 0))
		end
		hit = hitZone(row, {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(math.max(pw + 24, HIT_W), 40),
		})
	end

	P:Attach(hit)
	onClick(hit, function(pos)
		P:Flash()
		if iconImg and iconImg.Parent then FX.pop(iconImg, 1.35, 0.4) end
		if o.Callback then task.spawn(o.Callback) end
	end)
	local obj = { Type = "Button", Pill = P }
	function obj:SetText(t)
		if lbl.Text == t then return end
		lbl.Text = t
		lbl.TextTransparency = 0.7
		tween(lbl, { TextTransparency = 0 }, 0.3)
	end
	return obj
end

function Section:AddTextbox(o)
	local row = makeRow(self, 31)
	indexItem(self, o.Name, "Textbox", row, o.Icon)
	rowLabel(row, o.Name, SIDE_LABEL, rowIcon(row, o.Icon))
	local zone = hitZone(row, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0.5, 0, 1, 0) })
	hoverRow(row, zone)
	local tb = new("TextBox", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = SIDE_BOX,
		Bg = "Hover", Fg = "Text", Ph = "SubText", PlaceholderText = o.Placeholder or "", Text = o.Default or "",
		TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, ClipsDescendants = true, Parent = row,
	})
	round(tb)
	sideControl(tb)
	padding(tb, 12, 0, 12, 0)
	local st = stroke(tb)
	local line = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.new(0, 0, 0, 2), Bg = "Accent", Parent = tb,
	})
	local obj = { Type = "Textbox", Value = o.Default or "", Input = tb }
	onClick(zone, function(pos)
		tb:CaptureFocus()
	end, true)
	connect(tb:GetPropertyChangedSignal("Text"), function()
		obj.Value = tb.Text
		if Library.Flags and obj.Flag then Library.Flags[obj.Flag] = tb.Text end
		if o.OnChanged then task.spawn(o.OnChanged, tb.Text) end
	end)
	connect(tb.Focused, function()
		tb.TextTruncate = Enum.TextTruncate.None
		tween(st, { Color = Theme.Accent }, 0.2)
		tween(line, { Size = UDim2.new(1, -12, 0, 2) }, 0.35, Enum.EasingStyle.Back)
	end)
	connect(tb.FocusLost, function()
		tb.TextTruncate = Enum.TextTruncate.AtEnd
		tween(st, { Color = Theme.Stroke }, 0.2)
		tween(line, { Size = UDim2.new(0, 0, 0, 2) }, 0.25, Enum.EasingStyle.Quint)
		obj.Value = tb.Text
		fire(obj, o)
	end)
	function obj:Set(v, silent)
		self.Value = tostring(v or "")
		tb.Text = self.Value
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Get() return tb.Text end
	register(obj, o)
	return obj
end

function Section:AddKeybind(o)
	local row = makeRow(self, 31)
	indexItem(self, o.Name, "Keybind", row, o.Icon)
	local kshift = rowIcon(row, o.Icon)
	local klbl = rowLabel(row, o.Name, UDim2.new(1, -126, 1, 0), kshift)
	local zone = hitZone(row, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(HIT_W, 36) })
	hoverRow(row, zone)
	local btn = new("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(0, 24),
		AutomaticSize = AutoX, Bg = "Hover", Fg = "Text", TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = row,
	})
	round(btn)
	padding(btn, 12, 0, 12, 0)
	new("UISizeConstraint", { MinSize = Vector2.new(34, 24), MaxSize = Vector2.new(108, 24), Parent = btn })
	local lastKW = -1
	local function fitKeyLabel()
		local sc = math.max(getScale(), 0.05)
		local w = btn.AbsoluteSize.X / sc
		if math.abs(w - lastKW) < 1 then return end
		lastKW = w
		klbl.Size = UDim2.new(1, -(12 + kshift + w + 20), 1, 0)
	end
	connect(btn:GetPropertyChangedSignal("AbsoluteSize"), fitKeyLabel)
	task.defer(fitKeyLabel)
	local st = stroke(btn)

	local obj = { Type = "Keybind", Value = nil }
	local listening = false
	local pulse
	local function render(animate)
		btn.Text = listening and "..." or (obj.Value and obj.Value.Name or "None")
		tween(st, { Color = listening and Theme.Accent or Theme.Stroke }, 0.15)
		if animate then
			btn.TextTransparency = 1
			tween(btn, { TextTransparency = 0 }, 0.3)
		end
	end
	local function setListening(v)
		listening = v
		Library.Listening = v
		if pulse then
			pulse:Cancel()
			pulse = nil
		end
		st.Transparency = 0
		if v then
			pulse = TweenService:Create(st, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.75 })
			pulse:Play()
		end
		render()
	end
	function obj:Set(v, silent)
		if type(v) == "string" then
			local ok, kc = pcall(function() return Enum.KeyCode[v] end)
			v = ok and kc or nil
		end
		local was = listening
		self.Value = v
		setListening(false)
		if self.Flag then Library.Flags[self.Flag] = self.Value end
		if not silent then
			render(true)
			if was then
				local s = uiScale(btn)
				local c = Vector2.new(btn.AbsolutePosition.X + btn.AbsoluteSize.X / 2, btn.AbsolutePosition.Y + btn.AbsoluteSize.Y / 2)
			end
		end
		if not silent and o.Changed then task.spawn(o.Changed, self.Value) end
	end
	function obj:Get() return self.Value end
	onClick(btn, function() setListening(true) end)
	onClick(zone, function(pos)
		setListening(true)
	end)
	connect(UserInputService.InputBegan, function(i, gp)
		if listening then
			if i.UserInputType == Enum.UserInputType.Keyboard then
				if i.KeyCode == Enum.KeyCode.Escape then
					setListening(false)
				elseif i.KeyCode == Enum.KeyCode.Backspace then
					obj:Set(nil)
				else
					obj:Set(i.KeyCode)
				end
			end
			return
		end
		if not gp and obj.Value and i.KeyCode == obj.Value and o.Callback then
			task.spawn(o.Callback, obj.Value)
		end
	end)
	obj:Set(o.Default, true)
	register(obj, o)
	return obj
end

function Section:AddLabel(o)
	if type(o) == "string" then o = { Title = o } end
	local row = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, Bg = "Element", LayoutOrder = self:_next(), Parent = self.Content })
	corner(row, 8)
	topLight(row, { Inset = 12 })
	local body = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, Parent = row })
	padding(body, 12, 9, 12, 9)
	listLayout(body, 3)
	local title = new("TextLabel", { Text = o.Title or "", Font = FONT_BOLD, Fg = "Text", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, TextWrapped = true, LayoutOrder = 1, Parent = body })
	local sub = new("TextLabel", { Text = o.Text or "", Fg = "SubText", TextSize = 11, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, TextWrapped = true, LayoutOrder = 2, Visible = (o.Text ~= nil and o.Text ~= ""), Parent = body })
	local obj = { Type = "Label" }
	function obj:Set(t, s)
		if t ~= nil and title.Text ~= t then
			title.Text = t
			title.TextTransparency = 0.65
			tween(title, { TextTransparency = 0 }, 0.35)
		end
		if s ~= nil then
			if sub.Text ~= s then
				sub.Text = s
				sub.TextTransparency = 0.65
				tween(sub, { TextTransparency = 0 }, 0.35)
			end
			sub.Visible = s ~= ""
		end
	end
	function obj:SetLive(t, s)
		if t ~= nil and title.Text ~= t then title.Text = t end
		if s ~= nil then
			if sub.Text ~= s then sub.Text = s end
			sub.Visible = s ~= ""
		end
	end
	return obj
end
Section.AddParagraph = Section.AddLabel

function Section:AddDivider(text)
	local row = new("Frame", { Size = UDim2.new(1, 0, 0, 18), LayoutOrder = self:_next(), Parent = self.Content })
	new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 1), Bg = "Stroke", Parent = row })
	if text and text ~= "" then
		local l = new("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 14),
			AutomaticSize = AutoX, Bg = "Card", Text = text, Fg = "SubText", TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Center, Parent = row,
		})
		padding(l, 8, 0, 8, 0)
	end
end

local LOG_COLORS = {
	info = Color3.fromRGB(96, 165, 250),
	ok = Color3.fromRGB(74, 190, 120),
	warn = Color3.fromRGB(235, 170, 60),
	err = Color3.fromRGB(226, 72, 80),
}

local function logEscape(s)
	return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

function Section:AddCheckbox(o)
	local row = makeRow(self, 34)
	indexItem(self, o.Name, "Checkbox", row, o.Icon)
	rowLabel(row, o.Name, UDim2.new(1, -56, 1, 0), rowIcon(row, o.Icon))

	local BS = 20
	local box = new("Frame", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(BS, BS),
		BackgroundColor3 = Theme.Hover, BackgroundTransparency = 0, Parent = row,
	})
	corner(box, 6)
	local bst = new("UIStroke", { Color = Theme.Stroke, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = box })
	gradient(box, 200)
	local tick = new("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 0),
		Image = FX.Assets.tick, ImageTransparency = 1, Img = "AccentText", Parent = box,
	})
	local hit = hitZone(row)
	hoverRow(row, hit)

	local obj = { Type = "Checkbox", Value = o.Default and true or false }

	local function paint(instant)
		local on = obj.Value
		local t = instant and 0 or 0.16
		tween(box, { BackgroundColor3 = on and Theme.Accent or Theme.Hover }, t, Enum.EasingStyle.Quad)
		tween(bst, { Color = on and Theme.Accent or Theme.Stroke }, t, Enum.EasingStyle.Quad)
	end

	local function render(instant)
		local on = obj.Value
		paint(instant)
		if instant then
			tick.Rotation = 0
			tick.Size = on and UDim2.fromOffset(14, 14) or UDim2.fromOffset(0, 0)
			tick.ImageTransparency = on and 0 or 1
			return
		end
		if on then
			tick.Rotation = -70
			tween(tick, { Size = UDim2.fromOffset(14, 14), ImageTransparency = 0, Rotation = 0 }, 0.42, Enum.EasingStyle.Back)
			FX.pop(box, 0.8, 0.5)
		else
			tween(tick, { Size = UDim2.fromOffset(0, 0), ImageTransparency = 1, Rotation = 50 }, 0.18, Enum.EasingStyle.Quad)
			FX.pop(box, 0.9, 0.35)
		end
	end

	Hooks[#Hooks + 1] = function(instant) paint(instant) end

	local function play(on, click)
		if not click then return end
		if on then
			local s = box.AbsoluteSize.X / BS
			if s <= 0 then return end
			local c = Vector2.new(box.AbsolutePosition.X + box.AbsoluteSize.X / 2, box.AbsolutePosition.Y + box.AbsoluteSize.Y / 2)
		end
	end

	onHover(hit,
		function() FX.scaleTo(box, 1.1, 0.18, Enum.EasingStyle.Back) end,
		function() FX.scaleTo(box, 1, 0.2) end)
	connect(hit.MouseButton1Down, function() FX.scaleTo(box, 0.86, 0.07) end)
	connect(hit.MouseButton1Up, function() FX.scaleTo(box, IS_TOUCH and 1 or 1.1, 0.35, Enum.EasingStyle.Back) end)

	function obj:Set(v, silent, click)
		v = v and true or false
		local changed = v ~= self.Value
		self.Value = v
		if changed then
			render(false)
			play(v, click)
		end
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Get() return self.Value end
	onClick(hit, function(pos) obj:Set(not obj.Value, false, pos or true) end)
	render(true)
	register(obj, o)
	return obj
end

function Section:AddRadio(o)
	local opts = o.Options or {}
	local row = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, Bg = "Element", LayoutOrder = self:_next(), Parent = self.Content })
	corner(row, 8)
	topLight(row, { Inset = 12 })
	local body = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, Parent = row })
	padding(body, 0, 4, 0, 6)
	local rl = listLayout(body, 2)
	rl.HorizontalAlignment = Enum.HorizontalAlignment.Center
	indexItem(self, o.Name, "Radio", row, o.Icon)

	local head = new("Frame", { Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 0, Parent = body })
	rowLabel(head, o.Name, UDim2.new(1, -24, 1, 0), rowIcon(head, o.Icon))

	local items = {}
	local obj = { Type = "Radio", Options = opts, Value = nil }

	local function paintColors(t)
		for i, it in ipairs(items) do
			local on = opts[i] == obj.Value
			tween(it.Stroke, { Color = on and Theme.Accent or Theme.Stroke }, t)
			tween(it.Label, { TextColor3 = on and Theme.Text or Theme.SubText }, t)
		end
	end

	local function paint(instant)
		for i, it in ipairs(items) do
			local on = opts[i] == obj.Value
			tween(it.Dot, { Size = on and UDim2.fromOffset(8, 8) or UDim2.fromOffset(0, 0) }, instant and 0 or (on and 0.38 or 0.16), on and Enum.EasingStyle.Back or Enum.EasingStyle.Quad)
		end
		paintColors(instant and 0 or 0.2)
	end

	Hooks[#Hooks + 1] = function(instant) paintColors(instant and 0 or 0.3) end

	for i, name in ipairs(opts) do
		local it = new("Frame", { Size = UDim2.new(1, -12, 0, 28), Bg = "Hover", BackgroundTransparency = 1, LayoutOrder = i, Parent = body })
		corner(it, 7)
		local ring = new("Frame", {
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(16, 16), Bg = "Element", Parent = it,
		})
		round(ring)
		local rst = new("UIStroke", { Color = Theme.Stroke, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = ring })
		local dot = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 0), Bg = "Accent", Parent = ring,
		})
		round(dot)
		local lbl = new("TextLabel", {
			Text = tostring(name), TextColor3 = Theme.SubText, Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -44, 1, 0),
			TextTruncate = Enum.TextTruncate.AtEnd, Parent = it,
		})
		local hit = hitZone(it, { ZIndex = 3 })
		items[i] = { Frame = it, Ring = ring, Stroke = rst, Dot = dot, Label = lbl }
		onHover(hit,
			function()
				tween(it, { BackgroundTransparency = 0.5 }, 0.14)
				FX.scaleTo(ring, 1.14, 0.18, Enum.EasingStyle.Back)
			end,
			function()
				tween(it, { BackgroundTransparency = 1 }, 0.2)
				FX.scaleTo(ring, 1, 0.2)
			end)
		onClick(hit, function(pos) obj:Set(name, false, pos or true) end)
	end

	function obj:Set(v, silent, click)
		local idx = v ~= nil and table.find(opts, v) or nil
		if v ~= nil and not idx then return end
		local changed = v ~= self.Value
		self.Value = v
		if changed then
			paint(false)
			if idx and click then
				local it = items[idx]
				local s = it.Ring.AbsoluteSize.X / 16
				if s > 0 then
					local c = Vector2.new(it.Ring.AbsolutePosition.X + it.Ring.AbsoluteSize.X / 2, it.Ring.AbsolutePosition.Y + it.Ring.AbsoluteSize.Y / 2)
				end
			end
		end
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Get() return self.Value end

	if o.Default ~= nil and table.find(opts, o.Default) then obj.Value = o.Default end
	paint(true)
	register(obj, o)
	return obj
end

function Section:AddSegmented(o)
	local opts = o.Options or {}
	local n = math.max(#opts, 1)
	local row = makeRow(self, 58)
	indexItem(self, o.Name, "Segmented", row, o.Icon)
	local sh = rowIcon(row, o.Icon, 17)
	rowLabel(row, o.Name, UDim2.new(1, -24, 0, 26), sh).Position = UDim2.fromOffset(12 + sh, 4)

	local track = new("Frame", { Position = UDim2.fromOffset(10, 34), Size = UDim2.new(1, -20, 0, 26), Bg = "Hover", Parent = row })
	corner(track, 8)
	stroke(track)
	local ind = new("Frame", { Position = UDim2.new(0, 2, 0, 2), Size = UDim2.new(1 / n, -4, 1, -4), Bg = "Accent", Parent = track })
	corner(ind, 6)
	gradient(ind, 200)

	local obj = { Type = "Segmented", Options = opts, Value = nil }
	local labels = {}

	local function paintLabels(instant)
		local t = instant and 0 or 0.22
		for i, l in ipairs(labels) do
			local on = opts[i] == obj.Value
			tween(l, { TextColor3 = on and Theme.AccentText or Theme.SubText }, t)
		end
	end

	local function place(i, instant)
		local pos = UDim2.new((i - 1) / n, 2, 0, 2)
		if instant then
			ind.Position = pos
			return
		end
		tween(ind, { Position = pos }, 0.4, Enum.EasingStyle.Back)
		tween(ind, { Size = UDim2.new(1 / n, 4, 1, -4) }, 0.1, Enum.EasingStyle.Quad)
		task.delay(0.1, function()
			if ind.Parent then tween(ind, { Size = UDim2.new(1 / n, -4, 1, -4) }, 0.3, Enum.EasingStyle.Back) end
		end)
	end

	Hooks[#Hooks + 1] = function(instant) paintLabels(instant) end

	for i, name in ipairs(opts) do
		local lbl = new("TextLabel", {
			Text = tostring(name), Font = FONT_BOLD, TextSize = 11, TextColor3 = Theme.SubText, Position = UDim2.fromScale((i - 1) / n, 0),
			Size = UDim2.fromScale(1 / n, 1), TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 2, Parent = track,
		})
		labels[i] = lbl
		local hit = hitZone(track, { Position = UDim2.fromScale((i - 1) / n, 0), Size = UDim2.fromScale(1 / n, 1), ZIndex = 4 })
		onHover(hit,
			function() if opts[i] ~= obj.Value then tween(lbl, { TextColor3 = Theme.Text }, 0.12) end end,
			function() paintLabels(false) end)
		onClick(hit, function(pos) obj:Set(name, false, pos or true) end)
	end

	function obj:Set(v, silent, click)
		local idx = v ~= nil and table.find(opts, v) or nil
		if not idx then return end
		local changed = v ~= self.Value
		self.Value = v
		if changed then
			place(idx, false)
			paintLabels(false)
		end
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Get() return self.Value end

	local d = o.Default
	if d == nil or not table.find(opts, d) then d = opts[1] end
	obj.Value = d
	place(d ~= nil and table.find(opts, d) or 1, true)
	paintLabels(true)
	register(obj, o)
	return obj
end

function Section:AddChips(o)
	local opts = o.Options or {}
	local textService = game:GetService("TextService")
	local row = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, Bg = "Element", LayoutOrder = self:_next(), Parent = self.Content })
	corner(row, 8)
	topLight(row, { Inset = 12 })
	local body = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, Parent = row })
	padding(body, 12, 9, 12, 11)
	listLayout(body, 8)
	indexItem(self, o.Name, "Chips", row, o.Icon)

	local head = new("Frame", { Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 1, Parent = body })
	local sh = 0
	if o.Icon then
		makeIcon(head, o.Icon, 16, "SubText", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0) })
		sh = 24
	end
	new("TextLabel", {
		Text = o.Name or "Chips", Fg = "Text", Position = UDim2.fromOffset(sh, 0), Size = UDim2.new(1, -(sh + 50), 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = head,
	})
	local counter = new("TextLabel", {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(46, 18), Fg = "SubText", TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Right, Parent = head,
	})

	local wrap = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = 2, Parent = body })
	local wl = listLayout(wrap, 6, Enum.FillDirection.Horizontal)
	wl.Wraps = true

	local sel, chips = {}, {}
	local obj = { Type = "Chips", Options = opts, Value = {} }

	local function collect()
		local out = {}
		for _, name in ipairs(opts) do
			if sel[name] then out[#out + 1] = name end
		end
		return out
	end

	local function paintChip(c, on, instant)
		local t = instant and 0 or 0.2
		tween(c.Frame, { BackgroundColor3 = on and Theme.Accent or Theme.Hover, TextColor3 = on and Theme.AccentText or Theme.SubText }, t)
		tween(c.Stroke, { Color = on and Theme.Accent or Theme.Stroke }, t)
	end

	local function refreshCount()
		counter.Text = tostring(#obj.Value) .. "/" .. tostring(#opts)
	end

	Hooks[#Hooks + 1] = function(instant)
		for _, name in ipairs(opts) do
			paintChip(chips[name], sel[name] and true or false, instant)
		end
	end

	local function flip(name, pos)
		sel[name] = (not sel[name]) or nil
		local on = sel[name] and true or false
		obj.Value = collect()
		paintChip(chips[name], on, false)
		refreshCount()
		local f = chips[name].Frame
		fire(obj, o)
	end

	for i, name in ipairs(opts) do
		local text = tostring(name)
		local function chipW()
			return textService:GetTextSize(text, 11, resolveFont(FONT_BOLD), Vector2.new(1000, 26)).X + 26
		end
		local w = chipW()
		local f = new("TextLabel", {
			Text = text, Font = FONT_BOLD, TextSize = 11, TextColor3 = Theme.SubText, BackgroundColor3 = Theme.Hover, BackgroundTransparency = 0,
			Size = UDim2.fromOffset(w, 26), TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = i, Parent = wrap,
		})
		round(f)
		local st = new("UIStroke", { Color = Theme.Stroke, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = f })
		local hit = hitZone(f, { ZIndex = 3 })
		chips[name] = { Frame = f, Stroke = st }
		FontHooks[#FontHooks + 1] = function()
			if f.Parent then f.Size = UDim2.fromOffset(chipW(), 26) end
		end
		onHover(hit,
				function() if not sel[name] then tween(f, { BackgroundColor3 = Theme.Stroke }, 0.12) end end,
				function() paintChip(chips[name], sel[name] and true or false, false) end)
		onClick(hit, function(pos) flip(name, pos) end)
	end

	function obj:Set(v, silent)
		sel = {}
		if type(v) == "table" then
			for _, name in ipairs(v) do
				if chips[name] then sel[name] = true end
			end
		end
		self.Value = collect()
		for _, name in ipairs(opts) do
			paintChip(chips[name], sel[name] and true or false, false)
		end
		refreshCount()
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Get() return self.Value end

	obj:Set(o.Default or {}, true)
	register(obj, o)
	return obj
end

function Section:AddStepper(o)
	local min, max, step = o.Min or 0, o.Max or 100, o.Step or o.Increment or 1
	local decimals = 0
	local frac = tostring(step):match("%.(%d+)")
	if frac then decimals = #frac end

	local row = makeRow(self, 34)
	indexItem(self, o.Name, "Stepper", row, o.Icon)
	rowLabel(row, o.Name, UDim2.new(1, -114, 1, 0), rowIcon(row, o.Icon))

	local grp = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(96, 28), Bg = "Hover", Parent = row })
	corner(grp, 8)
	stroke(grp)
	local valBox = new("Frame", { Position = UDim2.fromOffset(26, 0), Size = UDim2.fromOffset(44, 28), ClipsDescendants = true, Parent = grp })
	local valLbl = new("TextLabel", { Font = FONT_BOLD, Fg = "Text", Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Parent = valBox })

	local function mini(x, glyph)
		local b = new("Frame", { Position = UDim2.fromOffset(x, 2), Size = UDim2.fromOffset(24, 24), Bg = "Element", Parent = grp })
		corner(b, 6)
		local l = new("TextLabel", {
			Text = glyph, Font = FONT_BOLD, TextSize = 16, Fg = "Text", Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Parent = b,
		})
		local hit = hitZone(b, { ZIndex = 3 })
		return b, l, nil, hit
	end
	local minus, minusLbl, minusSc, minusHit = mini(2, "-")
	local plus, plusLbl, plusSc, plusHit = mini(70, "+")

	local obj = { Type = "Stepper", Value = min, Min = min, Max = max, Step = step }
	local ready = false

	local function limits()
		tween(minusLbl, { TextTransparency = obj.Value <= min and 0.65 or 0 }, 0.15)
		tween(plusLbl, { TextTransparency = obj.Value >= max and 0.65 or 0 }, 0.15)
	end

	function obj:Set(v, silent)
		v = math.clamp(tonumber(v) or min, min, max)
		v = math.floor((v - min) / step + 0.5) * step + min
		v = math.clamp(tonumber(string.format("%." .. decimals .. "f", v)), min, max)
		local old = self.Value
		self.Value = v
		valLbl.Text = string.format("%." .. decimals .. "f", v) .. (o.Suffix or "")
		if ready and v ~= old then
			local dir = v > old and 1 or -1
			valLbl.Position = UDim2.fromOffset(0, dir * 10)
			valLbl.TextTransparency = 0.7
			tween(valLbl, { Position = UDim2.fromOffset(0, 0), TextTransparency = 0 }, 0.3, Enum.EasingStyle.Back)
		end
		limits()
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Get() return self.Value end

	local function hold(hit, dir, btn, sc)
		local token = 0
		local st
		st = pressTrack(hit, function(pos)
			token += 1
			local my = token
			tween(btn, { BackgroundColor3 = Theme.Accent:Lerp(Theme.Element, 0.7) }, 0.06)
			obj:Set(obj.Value + dir * step)
			task.spawn(function()
				task.wait(0.42)
				local d = 0.14
				while token == my and st.Down do
					obj:Set(obj.Value + dir * step)
					d = math.max(0.035, d * 0.88)
					task.wait(d)
				end
			end)
		end, function()
			token += 1
			tween(btn, { BackgroundColor3 = Theme.Element }, 0.2)
		end)
		onHover(hit,
			function() tween(btn, { BackgroundColor3 = Theme.Stroke }, 0.12) end,
			function() tween(btn, { BackgroundColor3 = Theme.Element }, 0.18) end)
	end
	hold(minusHit, -1, minus, minusSc)
	hold(plusHit, 1, plus, plusSc)

	obj:Set(o.Default or min, true)
	ready = true
	register(obj, o)
	return obj
end

function Section:AddProgress(o)
	local min, max = o.Min or 0, o.Max or 100
	local row = makeRow(self, 46)
	indexItem(self, o.Name, "Progress", row, o.Icon)
	local sh = rowIcon(row, o.Icon, 17)
	rowLabel(row, o.Name, UDim2.new(1, -84, 0, 26), sh).Position = UDim2.fromOffset(12 + sh, 4)
	local pct = new("TextLabel", {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 4), Size = UDim2.fromOffset(60, 26),
		TextXAlignment = Enum.TextXAlignment.Right, Fg = "SubText", TextSize = 12, Parent = row,
	})
	local track = new("Frame", { Position = UDim2.new(0, 12, 1, -20), Size = UDim2.new(1, -24, 0, 8), Bg = "Stroke", Parent = row })
	round(track)
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), Bg = "Accent", ClipsDescendants = true, Parent = track })
	round(fill)
	gradient(fill, 175)
	local shine = new("Frame", { Position = UDim2.fromScale(-0.6, 0), Size = UDim2.fromScale(0.5, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = fill })
	new("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.65), NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = shine,
	})
	TweenService:Create(shine, TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, -1, false, 0.3), { Position = UDim2.fromScale(1.1, 0) }):Play()

	local obj = { Type = "Progress", Value = min }
	local nv = Instance.new("NumberValue")
	local tw
	connect(nv.Changed, function(x)
		pct.Text = string.format("%d%%", math.floor(x * 100 + 0.5))
	end)

	function obj:Set(v, instant)
		v = math.clamp(tonumber(v) or min, min, max)
		local old = self.Value
		self.Value = v
		local f = (v - min) / math.max(max - min, 1e-9)
		if tw then tw:Cancel() end
		if instant then
			fill.Size = UDim2.fromScale(f, 1)
			nv.Value = f
			return
		end
		tw = TweenService:Create(nv, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Value = f })
		tw:Play()
		tween(fill, { Size = UDim2.fromScale(f, 1) }, 0.5, Enum.EasingStyle.Quint)
		if v >= max and old < max then
			local s = math.max(getScale(), 0.05)
			local c = Vector2.new(track.AbsolutePosition.X + track.AbsoluteSize.X, track.AbsolutePosition.Y + track.AbsoluteSize.Y / 2)
			if o.OnComplete then task.spawn(o.OnComplete) end
		end
	end
	function obj:Get() return self.Value end

	obj:Set(o.Default or min, true)
	return obj
end

function Section:AddColorPicker(o)
	local row = makeRow(self, 34)
	indexItem(self, o.Name, "Color", row, o.Icon)
	rowLabel(row, o.Name, UDim2.new(1, -120, 1, 0), rowIcon(row, o.Icon))

	local sw = new("Frame", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(90, 26),
		BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, Parent = row,
	})
	corner(sw, 8)
	local sst = stroke(sw)
	local hexLbl = new("TextLabel", {
		Font = FONT_BOLD, TextSize = 11, Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = Color3.new(0, 0, 0), Parent = sw,
	})
	local hit = hitZone(row)
	hoverRow(row, hit)

	local obj = { Type = "Color", Value = Color3.new(1, 1, 1) }
	local h, s, v = 0, 0, 1
	local refreshPopup

	local function paint()
		local c = obj.Value
		tween(sw, { BackgroundColor3 = c }, 0.08, Enum.EasingStyle.Quad)
		hexLbl.Text = "#" .. c:ToHex():upper()
		hexLbl.TextColor3 = (c.R * 0.299 + c.G * 0.587 + c.B * 0.114) > 0.55 and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)
	end

	local function apply(nh, ns, nv)
		h, s, v = nh, ns, nv
		obj.Value = Color3.fromHSV(h, s, v)
		paint()
		if refreshPopup then refreshPopup() end
		fire(obj, o)
	end

	function obj:Set(c, silent)
		if type(c) == "string" then
			local hx = c:gsub("#", "")
			if #hx ~= 6 or not hx:match("^%x+$") then return end
			c = Color3.fromHex(hx)
		end
		if typeof(c) ~= "Color3" then return end
		self.Value = c
		h, s, v = c:ToHSV()
		paint()
		if refreshPopup then refreshPopup() end
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Get() return self.Value end

	local isOpen = false
	local function open()
		closePopup()
		prune()
		isOpen = true
		local scale = getScale()
		local PW, PH = 208, 178
		local abs, size = sw.AbsolutePosition, sw.AbsoluteSize
		local up = (abs.Y + size.Y + 6 + PH * scale) > Gui.AbsoluteSize.Y
		local px = math.max(abs.X + size.X, PW * scale + 8)

		local blocker = new("TextButton", { Size = UDim2.fromScale(1, 1), ZIndex = 50, Parent = Gui })
		local popup = new("Frame", {
			AnchorPoint = Vector2.new(1, up and 1 or 0), Position = UDim2.fromOffset(px, up and abs.Y - 6 or abs.Y + size.Y + 6),
			Size = UDim2.fromOffset(PW, 0), Bg = "Card", ClipsDescendants = true, ZIndex = 51, Parent = Gui,
		})
		corner(popup, 10)
		stroke(popup)
		new("UIScale", { Scale = scale, Parent = popup })

		local svBox = new("Frame", { Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(PW - 20, 100), BackgroundColor3 = Color3.fromHSV(h, 1, 1), Parent = popup })
		corner(svBox, 6)
		local white = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = svBox })
		corner(white, 6)
		new("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = white })
		local black = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), Parent = svBox })
		corner(black, 6)
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = black })
		local cur = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(s, 1 - v), Size = UDim2.fromOffset(14, 14),
			BackgroundColor3 = obj.Value, BackgroundTransparency = 0, ZIndex = 3, Parent = svBox,
		})
		round(cur)
		new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = cur })

		local hueBar = new("Frame", { Position = UDim2.fromOffset(10, 118), Size = UDim2.fromOffset(PW - 20, 12), BackgroundColor3 = Color3.new(1, 1, 1), Parent = popup })
		round(hueBar)
		local kps = {}
		for k = 0, 6 do
			kps[#kps + 1] = ColorSequenceKeypoint.new(k / 6, Color3.fromHSV((k % 6) / 6, 1, 1))
		end
		new("UIGradient", { Color = ColorSequence.new(kps), Parent = hueBar })
		local hueKnob = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(h, 0.5), Size = UDim2.fromOffset(8, 18),
			BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, ZIndex = 3, Parent = hueBar,
		})
		corner(hueKnob, 4)
		new("UIStroke", { Color = Color3.new(0, 0, 0), Transparency = 0.4, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = hueKnob })

		local prev = new("Frame", { Position = UDim2.fromOffset(10, 142), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = obj.Value, Parent = popup })
		corner(prev, 7)
		stroke(prev)
		local hexBox = new("TextBox", {
			Position = UDim2.fromOffset(44, 142), Size = UDim2.fromOffset(PW - 54, 26), Bg = "Hover", Fg = "Text", Ph = "SubText",
			PlaceholderText = "#FFFFFF", Text = "#" .. obj.Value:ToHex():upper(), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center,
			ClipsDescendants = true, Parent = popup,
		})
		corner(hexBox, 7)
		local hst = stroke(hexBox)

		local conns = {}
		local function drag(area, fn)
			local active = false
			conns[#conns + 1] = area.InputBegan:Connect(function(i)
				if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
				active = true
				fn(i.Position.X, i.Position.Y)
				local c
				c = i.Changed:Connect(function()
					if i.UserInputState == Enum.UserInputState.End or i.UserInputState == Enum.UserInputState.Cancel then
						active = false
						c:Disconnect()
					end
				end)
			end)
			conns[#conns + 1] = UserInputService.InputChanged:Connect(function(i)
				if active and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
					fn(i.Position.X, i.Position.Y)
				end
			end)
		end

		drag(hitZone(svBox, { ZIndex = 4 }), function(x, y)
			local rx = math.clamp((x - svBox.AbsolutePosition.X) / math.max(svBox.AbsoluteSize.X, 1), 0, 1)
			local ry = math.clamp((y - svBox.AbsolutePosition.Y) / math.max(svBox.AbsoluteSize.Y, 1), 0, 1)
			apply(h, rx, 1 - ry)
		end)
		drag(hitZone(hueBar, { ZIndex = 4 }), function(x)
			local rx = math.clamp((x - hueBar.AbsolutePosition.X) / math.max(hueBar.AbsoluteSize.X, 1), 0, 0.999)
			apply(rx, s, v)
		end)

		conns[#conns + 1] = hexBox.Focused:Connect(function() tween(hst, { Color = Theme.Accent }, 0.2) end)
		conns[#conns + 1] = hexBox.FocusLost:Connect(function()
			tween(hst, { Color = Theme.Stroke }, 0.2)
			local hx = hexBox.Text:gsub("#", "")
			if #hx == 6 and hx:match("^%x+$") then
				local nh, ns, nv = Color3.fromHex(hx):ToHSV()
				apply(nh, ns, nv)
			else
				hexBox.Text = "#" .. obj.Value:ToHex():upper()
			end
		end)

		refreshPopup = function()
			svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
			cur.Position = UDim2.fromScale(s, 1 - v)
			cur.BackgroundColor3 = obj.Value
			hueKnob.Position = UDim2.fromScale(h, 0.5)
			prev.BackgroundColor3 = obj.Value
			if not hexBox:IsFocused() then hexBox.Text = "#" .. obj.Value:ToHex():upper() end
		end

		tween(popup, { Size = UDim2.fromOffset(PW, PH) }, 0.28, Enum.EasingStyle.Quint)
		tween(sst, { Color = Theme.Accent }, 0.2)
		FX.pop(cur, 0.3, 0.5)

		local scrollCon
		if self.Scroll then
			scrollCon = self.Scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(closePopup)
		end
		local function close()
			isOpen = false
			refreshPopup = nil
			if scrollCon then scrollCon:Disconnect() end
			for _, c in ipairs(conns) do c:Disconnect() end
			tween(sst, { Color = Theme.Stroke }, 0.2)
			tween(popup, { Size = UDim2.fromOffset(PW, 0) }, 0.15)
			blocker:Destroy()
			task.delay(0.18, function() popup:Destroy() end)
		end
		Library.OpenPopup = close
		onClick(blocker, closePopup)
	end

	onClick(hit, function(pos)
		if isOpen then closePopup() else open() end
	end)

	obj:Set(o.Default or Color3.fromRGB(255, 255, 255), true)
	register(obj, o)
	return obj
end

function Section:AddLog(o)
	o = o or {}
	local H = o.Height or 140
	local maxLines = o.MaxLines or 80
	local title = o.Name or "Console"
	local row = makeRow(self, H + 36)
	indexItem(self, title, "Log", row, o.Icon or "chat")
	local sh = rowIcon(row, o.Icon or "chat", 17)
	rowLabel(row, title, UDim2.new(1, -52, 0, 26), sh).Position = UDim2.fromOffset(12 + sh, 4)

	local clr = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 6), Size = UDim2.fromOffset(28, 22), Bg = "Hover", Parent = row })
	corner(clr, 6)
	stroke(clr)
	makeIcon(clr, "trash", 12, "SubText", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
	local clrHit = hitZone(clr, { ZIndex = 4 })
	onHover(clrHit,
		function() tween(clr, { BackgroundColor3 = Theme.Accent }, 0.12) end,
		function() tween(clr, { BackgroundColor3 = Theme.Hover }, 0.18) end)

	local box = new("Frame", { Position = UDim2.fromOffset(8, 32), Size = UDim2.new(1, -16, 0, H), Bg = "Card", Parent = row })
	corner(box, 7)
	stroke(box)
	local sc = new("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(), AutomaticCanvasSize = AutoY, ScrollBarThickness = 2, Sb = "Stroke", Parent = box,
	})
	padding(sc, 8, 6, 8, 6)
	listLayout(sc, 3)

	local lines, serial = {}, 0
	local obj = { Type = "Log" }

	function obj:Log(text, kind)
		kind = LOG_COLORS[kind or "info"] and (kind or "info") or "info"
		serial += 1
		local wrap = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = serial, Parent = sc })
		local lbl = new("TextLabel", {
			RichText = true, Fg = "Text", TextSize = 11, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
			Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, TextTransparency = 1, Parent = wrap,
			Text = string.format(
				'<font color="#%s">%s</font>  <font color="#%s"><b>%s</b></font>  %s',
				Theme.SubText:ToHex(), os.date("%H:%M:%S"), LOG_COLORS[kind]:ToHex(), string.upper(kind), logEscape(text)
			),
		})
		tween(lbl, { Position = UDim2.fromOffset(0, 0), TextTransparency = 0 }, 0.35, Enum.EasingStyle.Quint)
		lines[#lines + 1] = wrap
		while #lines > maxLines do
			local old = table.remove(lines, 1)
			pcall(function() old:Destroy() end)
		end
		task.delay(0.06, function()
			if not sc.Parent then return end
			local s = math.max(getScale(), 0.05)
			local maxY = math.max(0, (sc.AbsoluteCanvasSize.Y - sc.AbsoluteWindowSize.Y) / s)
			tween(sc, { CanvasPosition = Vector2.new(0, maxY) }, 0.25, Enum.EasingStyle.Quad)
		end)
	end

	function obj:Clear()
		for _, l in ipairs(lines) do pcall(function() l:Destroy() end) end
		lines = {}
	end

	onHover(clrHit,
		function() tween(clr, { BackgroundColor3 = Theme.Stroke }, 0.12) end,
		function() tween(clr, { BackgroundColor3 = Theme.Hover }, 0.18) end)
	onClick(clrHit, function(pos)
		obj:Clear()
	end, true)

	return obj
end

local Tab = {}
Tab.__index = Tab

function Tab:_next()
	self.Order += 1
	return self.Order
end

function Tab:AddSection(o)
	o = o or {}
	local right = o.Side == "Right"
	if right and not self.RightUsed then
		self.RightUsed = true
		self.Right.Size = UDim2.new(0.5, -4, 0, 0)
		self.Right.Visible = true
		tween(self.Left, { Size = UDim2.new(0.5, -4, 0, 0) }, 0.3)
	end
	local col = right and self.Right or self.Left

	local card = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, Bg = "Card", BackgroundTransparency = 0.18, LayoutOrder = self:_next(),
		ClipsDescendants = true, Parent = col,
	})
	corner(card, 14)
	stroke(card)
	gradient(card, 225)
	listLayout(card, 0)

	local hasDesc = type(o.Description) == "string" and o.Description ~= ""
	local HH = hasDesc and 46 or SEC_H
	local header = new("Frame", { Size = UDim2.new(1, 0, 0, HH), LayoutOrder = 1, Parent = card })
	topLight(header, { Y = 1, Inset = 16 })
	local hasIcon = o.Icon ~= nil
	local lx = hasIcon and 44 or 14
	local tail = 38 + (o.Toggle and 52 or 0)
	local secBox
	if hasIcon then
		secBox = iconTile(header, o.Icon, 24, 13, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0) })
	end
	local secTitle = new("TextLabel", {
		Text = o.Name or "Section", Font = FONT_BOLD, TextSize = 13, Fg = "Text", Position = UDim2.fromOffset(lx, hasDesc and 7 or 0),
		Size = UDim2.new(1, -(lx + tail), 0, hasDesc and 18 or HH), TextTruncate = Enum.TextTruncate.AtEnd, Parent = header,
	})
	if hasDesc then
		new("TextLabel", {
			Text = o.Description, TextSize = 10, Fg = "SubText", Position = UDim2.fromOffset(lx, 25),
			Size = UDim2.new(1, -(lx + tail), 0, 14), TextTruncate = Enum.TextTruncate.AtEnd, Parent = header,
		})
	end
	local chev = makeIcon(header, "chevron", 14, "SubText", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Rotation = o.Collapsed and 0 or 180 })
	local hz, hzone = hitZone(header, { Size = UDim2.fromScale(1, 1), ZIndex = 0 })
	bind(hzone, "BackgroundColor3", "Hover")
	hzone.BackgroundTransparency = 1
	onHover(hz,
		function() tween(hzone, { BackgroundTransparency = 0.6 }, 0.15) end,
		function() tween(hzone, { BackgroundTransparency = 1 }, 0.2) end)

	local wrap
	if o.Toggle then
		wrap = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = 2, Parent = card })
	end
	local content = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = 2, ClipsDescendants = true, Parent = wrap or card })
	padding(content, 8, 0, 8, 8)
	local layout = listLayout(content, 4)

	local sec = setmetatable({
		Tab = self, Name = o.Name or "Section", Content = content, Scroll = self.Scroll, Order = 0,
		Collapsed = o.Collapsed and true or false, _tok = 0,
	}, Section)
	sec.Card, sec.TitleLabel = card, secTitle

	if sec.Collapsed then
		content.AutomaticSize = AutoNone
		content.Size = UDim2.new(1, 0, 0, 0)
	end

	if o.Toggle then
		local cfg = type(o.Toggle) == "table" and o.Toggle or {}
		local MW, MH, MK, MPAD = 40, 20, 14, 3
		local MP = pill3D(header, {
			Name = "MasterSwitch", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -36, 0.5, -1), Size = UDim2.fromOffset(MW, MH + 2),
			Lip = 2, Mix = cfg.Default ~= false and 1 or 0, ZIndex = 3,
		})
		local mt = MP.Host
		local mk = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(MK, MK), BackgroundColor3 = Theme.SubText, ZIndex = 2, Parent = MP.Content })
		round(mk)
		gradient(mk, 190)
		local mtick = new("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 0), ImageTransparency = 1, Img = "Accent", Parent = mk,
		})
		local mdash = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(6, 2), Bg = "Hover", Parent = mk })
		round(mdash)
		FX.whenReady(function()
			if FX.Assets.tick then mtick.Image = FX.Assets.tick end
		end)
		local function mkPos(on) return UDim2.new(0, on and (MW - MPAD - MK / 2) or (MPAD + MK / 2), 0.5, 0) end
		local function mkCol(on) return on and Theme.AccentText or Theme.SubText end
		local dim = new("TextButton", { Size = UDim2.fromScale(1, 1), Bg = "Card", BackgroundTransparency = 0.35, ZIndex = 30, Visible = false, Parent = wrap })
		local master = { Type = "Toggle", Value = cfg.Default ~= false }
		sec.Master = master
		local function paintMaster(instant)
			local on = master.Value
			local t = instant and 0 or 0.16
			MP:SetMix(on and 1 or 0, instant and 0 or 0.18)
			if instant then
				mk.Position, mk.BackgroundColor3 = mkPos(on), mkCol(on)
				mtick.Size = on and UDim2.fromOffset(9, 9) or UDim2.fromOffset(0, 0)
				mtick.ImageTransparency = on and 0 or 1
				mdash.BackgroundTransparency = on and 1 or 0
			else
				tween(mk, { Position = mkPos(on), BackgroundColor3 = mkCol(on) }, 0.28, Enum.EasingStyle.Back)
				tween(mtick, { Size = on and UDim2.fromOffset(9, 9) or UDim2.fromOffset(0, 0), ImageTransparency = on and 0 or 1 }, 0.25, Enum.EasingStyle.Back)
				tween(mdash, { BackgroundTransparency = on and 1 or 0 }, 0.14)
			end
			dim.Visible = not on
		end
		Hooks[#Hooks + 1] = function(instant) paintMaster(instant) end
		function master:Set(v, silent)
			v = v and true or false
			local changed = v ~= self.Value
			self.Value = v
			if changed then paintMaster(false) end
			if silent then quiet(self) else fire(self, cfg) end
		end
		function master:Get() return self.Value end
		paintMaster(true)
		register(master, cfg)
		local mz = hitZone(header, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -30, 0.5, 0), Size = UDim2.fromOffset(54, 36), ZIndex = 3 })
		onHover(mz,
			function() FX.scaleTo(mt, 1.08, 0.18, Enum.EasingStyle.Back) end,
			function() FX.scaleTo(mt, 1, 0.2) end)
		onClick(mz, function() master:Set(not master.Value) end)
	end

	local function apply()
		sec._tok += 1
		local tok = sec._tok
		local s = math.max(getScale(), 0.05)
		if sec.Collapsed then
			local cur = content.AbsoluteSize.Y / s
			content.AutomaticSize = AutoNone
			content.Size = UDim2.new(1, 0, 0, cur)
			tween(content, { Size = UDim2.new(1, 0, 0, 0) }, 0.22)
		else
			local target = layout.AbsoluteContentSize.Y / s + 8
			content.AutomaticSize = AutoNone
			local t = tween(content, { Size = UDim2.new(1, 0, 0, target) }, 0.3, Enum.EasingStyle.Back)
			t.Completed:Connect(function()
				if sec._tok == tok and not sec.Collapsed then
					content.AutomaticSize = AutoY
				end
			end)
		end
	end
	function sec:SetCollapsed(v)
		v = v and true or false
		if self.Collapsed == v then return end
		self.Collapsed = v
		tween(chev, { Rotation = v and 0 or 180 }, 0.4, Enum.EasingStyle.Back)
		apply()
	end
	onClick(hz, function(pos)
		closePopup()
		sec:SetCollapsed(not sec.Collapsed)
	end)
	if self.Window and self.Window._register then
		self.Window:_register({ Name = sec.Name, Kind = "Section", Tab = self, Section = sec, Row = card, Icon = o.Icon })
	end
	return sec
end

local Window = {}
Window.__index = Window

local function viewport()
	local cam = workspace.CurrentCamera
	return cam and cam.ViewportSize or Vector2.new(1280, 720)
end

local function fitScale()
	local vp = viewport()
	local fit = math.min(1, vp.X * 0.85 / BASE_W, vp.Y * 0.88 / BASE_H) * (Library.Prefs.ScaleMul or 1)
	local cap = math.min(2, vp.X * 0.97 / Win.W, vp.Y * 0.95 / Win.H)
	return math.clamp(fit, math.min(0.4, cap), cap)
end

local function maxScale()
	local vp = viewport()
	return math.min(2, vp.X * 0.97 / Win.W, vp.Y * 0.95 / Win.H)
end

local PAGE_REST = UDim2.fromScale(0.5, 0.5)
local TABCLIP_Y = 106

local function relayoutSub(tab)
	if not tab.SubFrame then return end
	local n = 0
	for _, c in ipairs(tab.Children) do
		if c.Button.Visible then n += 1 end
	end
	local open = tab.Expanded or tab.Window.Searching
	local h = (n > 0 and open) and (n * 28 + (n - 1) * 3 + 6) or 0
	local sf = tab.SubFrame
	tab.SubTok = (tab.SubTok or 0) + 1
	local tok = tab.SubTok
	if h > 0 then sf.Visible = true end
	tween(sf, { Size = UDim2.new(1, 0, 0, h) }, 0.2, Enum.EasingStyle.Quint)
	if h == 0 then
		task.delay(0.22, function()
			if tab.SubTok == tok and sf.Parent then sf.Visible = false end
		end)
	end
end

function Library._toggleSub(tab)
	if #tab.Children == 0 then return end
	tab.Expanded = not tab.Expanded
	if tab.Chevron then tween(tab.Chevron, { Rotation = tab.Expanded and 180 or 0 }, 0.2, Enum.EasingStyle.Quint) end
	relayoutSub(tab)
end

local function paintTab(tab, instant)
	local t = instant and 0 or 0.1
	local on = tab.Active
	tween(tab.Button, { BackgroundTransparency = 1 }, t)
	if tab.Pill and tab.PillOn ~= on then
		tab.PillOn = on
		tab.Pill:SetShown(on, instant)
	end
	tween(tab.Bar, { Size = UDim2.fromOffset(3, 0) }, t, Enum.EasingStyle.Quint)
	if tab.Stk then tween(tab.Stk, { Transparency = 1 }, t) end
	tween(tab.Label, { TextColor3 = on and Theme.AccentText or Theme.SubText }, t)
	if tab.Icon then
		tween(tab.IconTile, { BackgroundColor3 = on and Theme.AccentText:Lerp(Theme.Accent, 0.1) or Theme.Accent:Lerp(Color3.new(0, 0, 0), 0.06) }, t)
		tintIcon(tab.Icon, on and Theme.Accent or Theme.AccentText, t)
	end
end

function Window:_sub(parentTab)
	if parentTab.SubFrame then return parentTab.SubFrame end
	local sf = new("Frame", { Size = UDim2.new(1, 0, 0, 0), Visible = false, LayoutOrder = 2, ClipsDescendants = true, Parent = parentTab.Holder })
	listLayout(sf, 3)
	padding(sf, 14, 3, 0, 0)
	parentTab.SubFrame = sf
	parentTab.Chevron = makeIcon(parentTab.Button, "chevron", 12, "SubText", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0) })
	local zh = hitZone(parentTab.Button, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(40, 34) })
	onHover(zh,
		function() tintIcon(parentTab.Chevron, Theme.Text, 0.12) end,
		function() tintIcon(parentTab.Chevron, Theme.SubText, 0.18) end)
	onClick(zh, function() Library._toggleSub(parentTab) end)
	return sf
end

function Window:AddTab(opts)
	opts = opts or {}
	local parentTab = opts.Parent
	local isSub = parentTab ~= nil

	if not isSub and opts.Group and opts.Group ~= self.LastGroup then
		self.LastGroup = opts.Group
		self.TabOrder += 1
		local gl = new("TextLabel", { Text = string.upper(opts.Group), Font = FONT_BOLD, TextSize = 10, Fg = "SubText", Size = UDim2.new(1, 0, 0, 24), LayoutOrder = self.TabOrder, Parent = self.TabList })
		padding(gl, 6, 8, 0, 0)
		table.insert(self.GroupLabels, gl)
	end

	local tab = setmetatable({
		Window = self, Name = opts.Name or "Tab", Children = {}, ParentTab = parentTab, Active = false, Order = 0,
		Expanded = false, Index = #self.Tabs + 1,
	}, Tab)
	local container, layoutOrder
	if isSub then
		container = self:_sub(parentTab)
		table.insert(parentTab.Children, tab)
		layoutOrder = #parentTab.Children
	else
		self.TabOrder += 1
		tab.Holder = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = self.TabOrder, Parent = self.TabList })
		listLayout(tab.Holder, 3)
		container, layoutOrder = tab.Holder, 1
	end

	local h = isSub and 28 or 34
	local btn = new("TextButton", { Size = UDim2.new(1, 0, 0, h), Bg = "Soft", BackgroundTransparency = 1, LayoutOrder = layoutOrder, Parent = container })
	corner(btn, 17)
	tab.Pill = pill3D(btn, { Name = "TabPill", Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, -4, 1, 0), Lip = 2, Mix = 1, Fade = true, Hidden = true })
	tab.PillOn = false
	local bar = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(3, 0), Bg = "Accent", Parent = btn })
	corner(bar, 2)
	tab.Stk = new("UIStroke", { Color = Theme.Accent, Thickness = 1, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = btn })
	local hasIcon = opts.Icon ~= nil
	if hasIcon then
		local ts = isSub and 20 or 24
		local is = isSub and 12 or 14
		tab.IconTile, tab.Icon = iconTile(btn, opts.Icon, ts, is, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0) }, true)
		TileSet[tab.IconTile] = nil
	end
	local lblX = hasIcon and (isSub and 36 or 42) or 12
	tab.LabelX = lblX
	local hasBadge = (not isSub) and opts.Badge ~= nil and tostring(opts.Badge) ~= ""
	local hasChevSpace = hasBadge and 46 or 26
	if hasBadge then
		tab.Badge = new("TextLabel", {
			Text = tostring(opts.Badge), Font = FONT_BOLD, TextSize = 9, Bg = "Accent", Fg = "AccentText",
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(0, 14), AutomaticSize = AutoX, TextXAlignment = Enum.TextXAlignment.Center, Parent = btn,
		})
		round(tab.Badge)
		padding(tab.Badge, 6, 0, 6, 0)
	end
	tab.Label = new("TextLabel", {
		Text = tab.Name, TextColor3 = Theme.SubText, TextSize = isSub and 12 or 13,
		Position = UDim2.fromOffset(lblX, 0), Size = UDim2.new(1, -(lblX + hasChevSpace), 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = btn,
	})
	tab.Button, tab.Bar = btn, bar
	Hooks[#Hooks + 1] = function() paintTab(tab, false) end
	paintTab(tab, true)

	onHover(btn,
		function()
			if tab.Active then return end
			tween(btn, { BackgroundTransparency = 0.55 }, 0.1)
			tween(tab.Label, { TextColor3 = Theme.Text }, 0.1)
			if tab.IconTile then tween(tab.IconTile, { BackgroundColor3 = Theme.Accent:Lerp(Color3.new(1, 1, 1), 0.22) }, 0.12) end
			tween(bar, { Size = UDim2.fromOffset(3, 8) }, 0.15, Enum.EasingStyle.Quint)
		end,
		function()
			if tab.Active then return end
			tween(btn, { BackgroundTransparency = 1 }, 0.12)
			tween(tab.Label, { TextColor3 = Theme.SubText }, 0.12)
			if tab.IconTile then tween(tab.IconTile, { BackgroundColor3 = Theme.Accent:Lerp(Color3.new(0, 0, 0), 0.06) }, 0.15) end
			tween(bar, { Size = UDim2.fromOffset(3, 0) }, 0.15, Enum.EasingStyle.Quint)
		end)
	connect(btn.InputBegan, function(i)
		if i.UserInputType ~= Enum.UserInputType.Touch then return end
		if not tab.Active then tween(btn, { BackgroundTransparency = 0.55 }, 0.04) end
		local con
		con = i.Changed:Connect(function()
			local stt = i.UserInputState
			if stt == Enum.UserInputState.End or stt == Enum.UserInputState.Cancel then
				con:Disconnect()
				task.delay(0.05, function()
					if btn.Parent and not tab.Active then tween(btn, { BackgroundTransparency = 1 }, 0.12) end
				end)
			end
		end)
	end)

	if opts.NoPage ~= true then
		local holder = new("CanvasGroup", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = PAGE_REST, Size = UDim2.fromScale(1, 1),
			Visible = false, GroupTransparency = 1, Parent = self.Content,
		})
		tab.PageScale = new("UIScale", { Parent = holder })
		local scroll = new("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(), AutomaticCanvasSize = AutoY,
			ScrollBarThickness = 3, ScrollingDirection = Enum.ScrollingDirection.Y, Sb = "Stroke", Parent = holder,
		})
		padding(scroll, 10, 10, 12, 10)
		listLayout(scroll, 10)
		if opts.Description then
			local hdr = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = 0, Parent = scroll })
			listLayout(hdr, 2)
			new("TextLabel", { Text = tab.Name, Font = FONT_BOLD, TextSize = 20, Fg = "Text", Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 1, Parent = hdr })
			new("TextLabel", { Text = opts.Description, TextSize = 12, Fg = "SubText", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, TextWrapped = true, LayoutOrder = 2, Parent = hdr })
		end
		local cols = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = 1, Parent = scroll })
		listLayout(cols, 8, Enum.FillDirection.Horizontal)
		local left = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = 1, Parent = cols })
		listLayout(left, 8)
		local right = new("Frame", { Size = UDim2.new(0, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = 2, Visible = false, Parent = cols })
		listLayout(right, 8)
		tab.Page, tab.Scroll, tab.Left, tab.Right = holder, scroll, left, right
	end

	onClick(btn, function(pos)
		if tab.Page then
			self:SelectTab(tab)
		else
			Library._toggleSub(tab)
		end
	end)

	self:_register({ Name = tab.Name, Kind = "Tab", Tab = tab, Icon = opts.Icon })
	if isSub then relayoutSub(parentTab) end
	table.insert(self.Tabs, tab)
	if not self.Current and tab.Page then self:SelectTab(tab, true) end
	return tab
end

function Tab:AddSubTab(opts)
	opts = opts or {}
	opts.Parent = self
	return self.Window:AddTab(opts)
end

function Tab:AddPage(o)
	if type(o) == "string" then o = { Name = o } end
	o = o or {}
	if not self.Page or self.IsPage then return nil end
	local win = self.Window
	if not self.Pages then
		self.Pages = {}
		if #self.Left:GetChildren() <= 1 and #self.Right:GetChildren() <= 1 then self.Left.Parent.Visible = false end
	end
	local idx = #self.Pages + 1
	local cols = new("CanvasGroup", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = 10 + idx, Visible = false, BackgroundTransparency = 1, Parent = self.Scroll })
	listLayout(cols, 8, Enum.FillDirection.Horizontal)
	local left = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = 1, Parent = cols })
	listLayout(left, 8)
	local right = new("Frame", { Size = UDim2.new(0, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = 2, Visible = false, Parent = cols })
	listLayout(right, 8)
	local page = setmetatable({
		IsPage = true, Real = self, PageName = o.Name or ("Page " .. idx), Cols = cols, Left = left, Right = right, Order = 0, RightUsed = false,
	}, { __index = self })

	local row = self.PageRow
	if not row then
		row = new("Frame", { Size = UDim2.fromScale(1, 1), Visible = false, Parent = win.TitleBlock })
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder, Parent = row,
		})
		self.PageRow = row
	end
	local btn = new("TextButton", { Size = UDim2.fromOffset(0, 28), AutomaticSize = AutoX, BackgroundTransparency = 1, LayoutOrder = idx, Parent = row })
	corner(btn, 14)
	page.PPill = pill3D(btn, { Name = "PagePill", Size = UDim2.fromScale(1, 1), Lip = 2, Mix = 0, Fade = true, Hidden = true })
	page.PLabel = new("TextLabel", {
		Text = page.PageName, Font = FONT_BOLD, TextSize = 12, TextColor3 = Theme.SubText, Size = UDim2.fromOffset(0, 28), AutomaticSize = AutoX,
		TextXAlignment = Enum.TextXAlignment.Center, Parent = btn,
	})
	padding(page.PLabel, 15, 0, 15, 0)
	page.PBtn = btn
	onHover(btn,
		function() if self.CurPage ~= page then tween(page.PLabel, { TextColor3 = Theme.Text }, 0.1) end end,
		function() if self.CurPage ~= page then tween(page.PLabel, { TextColor3 = Theme.SubText }, 0.14) end end)
	onClick(btn, function() closePopup() self:SelectPage(page) end)
	Hooks[#Hooks + 1] = function()
		if page.PLabel.Parent then page.PLabel.TextColor3 = (self.CurPage == page) and Theme.Text or Theme.SubText end
	end
	table.insert(self.Pages, page)
	if idx == 1 then self:SelectPage(page, true) end
	if win.Current == self then win:_syncTopBar(self) end
	return page
end

function Tab:SelectPage(page, instant)
	if not self.Pages then return end
	if type(page) == "number" then page = self.Pages[page] end
	if not page or page.Real ~= self then return end
	if self.CurPage == page and not instant then return end
	self.CurPage = page
	for _, pg in ipairs(self.Pages) do
		local on = pg == page
		pg.PPill:SetShown(on, instant)
		tween(pg.PLabel, { TextColor3 = on and Theme.Text or Theme.SubText }, instant and 0 or 0.12)
		if on then
			pg.Cols.Visible = true
			if instant then
				pg.Cols.GroupTransparency = 0
			else
				pg.Cols.GroupTransparency = 0.8
				tween(pg.Cols, { GroupTransparency = 0 }, 0.22, Enum.EasingStyle.Quint)
			end
		else
			pg.Cols.Visible = false
		end
	end
	if self.Scroll and not instant then self.Scroll.CanvasPosition = Vector2.new(0, 0) end
end

function Window:_syncTopBar(tab)
	if not self.TitleLabel then return end
	for _, t in ipairs(self.Tabs) do
		if t.PageRow then t.PageRow.Visible = (t == tab and t.Pages ~= nil) end
	end
	local hasPages = tab ~= nil and tab.Pages ~= nil
	self.TitleLabel.Visible = not hasPages
	if tab and not hasPages then
		self.TitleLabel.Text = tab.ParentTab and (tab.ParentTab.Name .. "  /  " .. tab.Name) or tab.Name
	end
end

function Window:SelectTab(tab, instant)
	local want
	if tab.IsPage then want, tab = tab, tab.Real end
	if not tab.Page then return end
	if want then tab:SelectPage(want, true) end
	if self.SearchOpen then
		self:ClearSearch(true)
		if self.Current == tab then self:_restorePage() end
	end
	if self.Current == tab then return end
	closePopup()
	if SliderLock.Active then pcall(SliderLock.Active) end
	local old = self.Current
	self.Current = tab
	local dir = (old and old.Index and tab.Index < old.Index) and -1 or 1
	if old then
		old.Active = false
		paintTab(old, false)
		local pg = old.Page
		tween(pg, { GroupTransparency = 1 }, 0.09, Enum.EasingStyle.Linear)
		task.delay(0.1, function()
			if not old.Active then
				pg.Visible = false
				pg.Position = PAGE_REST
				old.PageScale.Scale = 1
			end
		end)
	end
	tab.Active = true
	paintTab(tab, instant)
	self:_syncTopBar(tab)
	local pg = tab.Page
	pg.Visible = true
	if instant then
		pg.GroupTransparency = 0
		pg.Position = PAGE_REST
		tab.PageScale.Scale = 1
	else
		pg.GroupTransparency = 0.85
		pg.Position = UDim2.new(0.5, 0, 0.5, 6)
		tween(pg, { GroupTransparency = 0, Position = PAGE_REST }, 0.18, Enum.EasingStyle.Quint)
		if tab.Scroll then tab.Scroll.CanvasPosition = Vector2.new(0, 0) end
	end
end

local KIND_LABEL = {
	Toggle = "Switch", Slider = "Slider", Dropdown = "Dropdown", Button = "Button", Textbox = "Input",
	Keybind = "Keybind", Tab = "Tab", Section = "Section", Action = "Action", Card = "Card",
	Checkbox = "Checkbox", Radio = "Radio", Segmented = "Segmented", Chips = "Chips", Stepper = "Stepper",
	Progress = "Progress", Color = "Color", Log = "Console",
}
local KIND_ICON = {
	Toggle = "toggle", Slider = "slider", Dropdown = "list", Button = "click", Textbox = "input",
	Keybind = "keyboard", Tab = "grid", Section = "columns", Action = "bolt", Card = "grid",
	Checkbox = "check", Radio = "list", Segmented = "columns", Chips = "hash", Stepper = "plus",
	Progress = "pulse", Color = "palette", Log = "chat",
}
local KIND_RANK = { Tab = 1, Section = 2, Card = 2, Action = 3 }
local MAX_RESULTS = 40

local function esc(s)
	return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function markMatch(name, token)
	if not token or token == "" then return esc(name) end
	local s, e = name:lower():find(token, 1, true)
	if not s then return esc(name) end
	return esc(name:sub(1, s - 1))
		.. '<font color="#' .. Theme.Accent:ToHex() .. '"><b>' .. esc(name:sub(s, e)) .. "</b></font>"
		.. esc(name:sub(e + 1))
end

local function pathOf(it)
	local parts = {}
	local t = it.Tab
	if t and t.ParentTab then parts[#parts + 1] = t.ParentTab.Name end
	if t and it.Kind ~= "Tab" then parts[#parts + 1] = t.Name end
	if it.Extra then
		parts[#parts + 1] = it.Extra
	elseif it.Section and it.Kind ~= "Section" and it.Section.Name then
		parts[#parts + 1] = it.Section.Name
	end
	if #parts == 0 then return "Page" end
	return table.concat(parts, "  /  ")
end

local function flashRow(obj)
	if not obj or not obj.Parent then return end
	local rest = obj.BackgroundColor3
	local hot = rest:Lerp(Theme.Accent, 0.3)
	for k = 0, 1 do
		task.delay(k * 0.45, function()
			if not obj.Parent then return end
			tween(obj, { BackgroundColor3 = hot }, 0.12, Enum.EasingStyle.Quad)
			task.delay(0.14, function()
				if obj.Parent then tween(obj, { BackgroundColor3 = rest }, 0.3, Enum.EasingStyle.Quad) end
			end)
		end)
	end
end

function Window:_register(it)
	if not it or not it.Name or tostring(it.Name) == "" then return end
	it.Name = tostring(it.Name)
	it.Lower = it.Name:lower()
	self.Index[#self.Index + 1] = it
end

function Window:_search(q)
	local tokens = {}
	for w in q:gmatch("%S+") do tokens[#tokens + 1] = w end
	local out = {}
	if #tokens == 0 then return out end
	for _, it in ipairs(self.Index) do
		if not it.Row or it.Row.Parent then
			local name = it.Lower
			local kind = (KIND_LABEL[it.Kind] or it.Kind):lower()
			local score, ok = 0, true
			for _, tk in ipairs(tokens) do
				local p = name:find(tk, 1, true)
				if p then
					local s = 40
					if name == tk then
						s = 100
					elseif p == 1 then
						s = 80
					elseif name:sub(p - 1, p - 1):match("[%s%p]") then
						s = 60
					end
					score += s
				elseif kind:find(tk, 1, true) == 1 then
					score += 10
				else
					ok = false
					break
				end
			end
			if ok then
				out[#out + 1] = {
					Name = it.Name, Kind = it.Kind, Tab = it.Tab, Section = it.Section, Row = it.Row,
					Icon = it.Icon, Extra = it.Extra, Score = score, Mark = tokens[1],
				}
			end
		end
	end
	table.sort(out, function(a, b)
		if a.Score ~= b.Score then return a.Score > b.Score end
		local ra, rb = KIND_RANK[a.Kind] or 9, KIND_RANK[b.Kind] or 9
		if ra ~= rb then return ra < rb end
		return a.Name:lower() < b.Name:lower()
	end)
	while #out > MAX_RESULTS do table.remove(out) end
	return out
end

function Window:_paintSel(scrollTo)
	if not IS_TOUCH then
		for i, row in ipairs(self._srRows) do
			local on = i == self._sel
			tween(row.Frame, { BackgroundColor3 = on and Theme.Hover or Theme.Element }, 0.12)
			tween(row.Stroke, { Color = on and Theme.Accent or Theme.Stroke }, 0.12)
		end
	end
	local row, sc = self._srRows[self._sel], self.SearchScroll
	if scrollTo and row and sc then
		local s = math.max(getScale(), 0.05)
		local top = (row.Frame.AbsolutePosition.Y - sc.AbsolutePosition.Y) / s
		local h = row.Frame.AbsoluteSize.Y / s
		local view = sc.AbsoluteWindowSize.Y / s
		local cp = sc.CanvasPosition.Y
		if top < 12 then
			cp = cp + top - 12
		elseif top + h > view - 12 then
			cp = cp + top + h - view + 12
		end
		tween(sc, { CanvasPosition = Vector2.new(0, math.max(cp, 0)) }, 0.15, Enum.EasingStyle.Quad)
	end
end

function Window:_moveSel(d)
	local n = #self._srRows
	if n == 0 then return end
	self._sel = ((self._sel - 1 + d) % n) + 1
	self:_paintSel(true)
end

function Window:_renderResults(q, results)
	local scroll = self.SearchScroll
	if not scroll then return end
	self._rrTok = (self._rrTok or 0) + 1
	for _, c in ipairs(self._srConns) do pcall(function() c:Disconnect() end) end
	self._srConns = {}
	for _, r in ipairs(self._srRows) do pcall(function() r.Frame:Destroy() end) end
	if self._srEmpty then
		pcall(function() self._srEmpty:Destroy() end)
		self._srEmpty = nil
	end
	self._srRows = {}
	prune()
	self._sel = 1

	local n = #results
	self.SearchInfo.Text = n == 0 and ('Nothing found for "' .. q .. '"')
		or string.format('%d result%s for "%s"', n, n == 1 and "" or "s", q)

	Library._sink = self._srConns
	local ok, err = pcall(function()
		if n == 0 then
			local empty = new("Frame", { Size = UDim2.new(1, 0, 0, 150), LayoutOrder = 1, Parent = scroll })
			local box = iconTile(empty, "search", 44, 24, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 26) })
			new("TextLabel", {
				Text = "No matches", Font = FONT_BOLD, TextSize = 14, Fg = "Text", AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 82), Size = UDim2.new(1, 0, 0, 18), TextXAlignment = Enum.TextXAlignment.Center, Parent = empty,
			})
			new("TextLabel", {
				Text = "Try another word: a tab, a section or a setting name.", Fg = "SubText", TextSize = 11, TextWrapped = true,
				AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 102), Size = UDim2.new(1, -40, 0, 30),
				TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Top, Parent = empty,
			})
			FX.pop(box, 0.6, 0.5)
			self._srEmpty = empty
			return
		end
		local function build(i, r)
			local f = new("Frame", { Size = UDim2.new(1, 0, 0, 46), Bg = "Element", LayoutOrder = i, Parent = scroll })
			corner(f, 10)
			local st = stroke(f)
			gradient(f, 205)
			iconTile(f, r.Icon or KIND_ICON[r.Kind] or "info", 28, 15, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 9, 0.5, 0) })
			new("TextLabel", {
				RichText = true, Text = markMatch(r.Name, r.Mark), Fg = "Text", TextSize = 13, Position = UDim2.fromOffset(46, 6),
				Size = UDim2.new(1, -(46 + 96), 0, 17), TextTruncate = Enum.TextTruncate.AtEnd, Parent = f,
			})
			new("TextLabel", {
				Text = pathOf(r), Fg = "SubText", TextSize = 10, Position = UDim2.fromOffset(46, 24),
				Size = UDim2.new(1, -(46 + 96), 0, 14), TextTruncate = Enum.TextTruncate.AtEnd, Parent = f,
			})
			local badge = new("TextLabel", {
				Text = KIND_LABEL[r.Kind] or r.Kind, Font = FONT_BOLD, TextSize = 9, Fg = "SubText", Bg = "Hover",
				AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(0, 18),
				AutomaticSize = AutoX, TextXAlignment = Enum.TextXAlignment.Center, Parent = f,
			})
			round(badge)
			padding(badge, 8, 0, 8, 0)
			local hit = hitZone(f, { ZIndex = 6 })
			onHover(hit,
				function()
					self._sel = i
					self:_paintSel(false)
				end,
				function() end)
			onClick(hit, function(pos)
				self:_goto(r)
			end)
			self._srRows[i] = { Frame = f, Stroke = st }
		end
		local FIRST, CHUNK = 8, 6
		for i = 1, math.min(FIRST, n) do build(i, results[i]) end
		self:_paintSel(false)
		if n > FIRST then
			local myTok = self._rrTok
			task.spawn(function()
				local nextI = FIRST + 1
				while nextI <= n do
					task.wait()
					if self._rrTok ~= myTok or not self.SearchOpen or not scroll.Parent then return end
					Library._sink = self._srConns
					local ok2, err2 = pcall(function()
						for i = nextI, math.min(nextI + CHUNK - 1, n) do build(i, results[i]) end
					end)
					Library._sink = nil
					if not ok2 then
						warn("[NexoUI] search render: " .. tostring(err2))
						return
					end
					nextI += CHUNK
				end
				if self._rrTok == myTok then self:_paintSel(false) end
			end)
		end
	end)
	Library._sink = nil
	if not ok then warn("[NexoUI] search render: " .. tostring(err)) end
end

function Window:_restorePage()
	local cur = self.Current
	if cur and cur.Page then
		cur.Page.Visible = true
		tween(cur.Page, { GroupTransparency = 0 }, 0.14, Enum.EasingStyle.Quad)
	end
end

function Window:_openSearchPage()
	local sp = self.SearchPage
	if not sp or self.SearchOpen then return end
	self.SearchOpen = true
	self._srTok += 1
	local tok = self._srTok
	local cur = self.Current
	if cur and cur.Page then
		tween(cur.Page, { GroupTransparency = 1 }, 0.09, Enum.EasingStyle.Quad)
		task.delay(0.1, function()
			if self._srTok == tok and self.SearchOpen and self.Current == cur then cur.Page.Visible = false end
		end)
	end
	closePopup()
	sp.Visible = true
	sp.Position = UDim2.new(0.5, 0, 0.5, 6)
	tween(sp, { GroupTransparency = 0, Position = PAGE_REST }, 0.18, Enum.EasingStyle.Quint)
end

function Window:_closeSearchPage(restore)
	local sp = self.SearchPage
	if not sp or not self.SearchOpen then return end
	self.SearchOpen = false
	self._srTok += 1
	local tok = self._srTok
	tween(sp, { GroupTransparency = 1 }, 0.1, Enum.EasingStyle.Quad)
	task.delay(0.12, function()
		if self._srTok == tok and not self.SearchOpen then
			sp.Visible = false
			sp.Position = PAGE_REST
		end
	end)
	if restore then self:_restorePage() end
end

function Window:_queueFilter(q)
	self._qTok = (self._qTok or 0) + 1
	local tok = self._qTok
	if q == "" then
		self._pendingQ = nil
		self:_filter("")
		return
	end
	self._pendingQ = q
	task.delay(0.07, function()
		if self._qTok == tok and self._pendingQ ~= nil then
			local p = self._pendingQ
			self._pendingQ = nil
			self:_filter(p)
		end
	end)
end

function Window:_flushFilter()
	if self._pendingQ ~= nil then
		local p = self._pendingQ
		self._pendingQ = nil
		self._qTok = (self._qTok or 0) + 1
		self:_filter(p)
	end
end

function Window:ClearSearch(noRestore)
	self._pendingQ = nil
	self._qTok = (self._qTok or 0) + 1
	if self.SearchOpen then self:_closeSearchPage(not noRestore) end
	if self.SearchBox and self.SearchBox.Text ~= "" then self.SearchBox.Text = "" end
	self:_filter("")
end

function Window:_reveal(r)
	local tab, target, sec = r.Tab, r.Row, r.Section
	if not tab or not target or not target.Parent then return end
	local wait = 0.45
	if sec and sec.Collapsed and sec.SetCollapsed then
		sec:SetCollapsed(false)
		wait = 0.75
	end
	task.delay(wait, function()
		local scroll = tab.Scroll
		if not (scroll and target.Parent and tab.Active) then return end
		local s = math.max(getScale(), 0.05)
		local dy = (target.AbsolutePosition.Y - scroll.AbsolutePosition.Y) / s
		local ny = math.max(0, scroll.CanvasPosition.Y + dy - 14)
		tween(scroll, { CanvasPosition = Vector2.new(0, ny) }, 0.4, Enum.EasingStyle.Quint)
		task.delay(0.3, function() flashRow(target) end)
	end)
end

function Window:_goto(r)
	local tab = r.Tab
	if not tab then return end
	local want
	if tab.IsPage then want, tab = tab, tab.Real end
	if want then tab:SelectPage(want, true) end
	if self.SearchBox then pcall(function() self.SearchBox:ReleaseFocus() end) end
	self:ClearSearch(true)
	if self.Minimized then self:SetMinimized(false) end
	if not tab.Page then
		tab = tab.Children[1]
		if not tab then return end
	end
	if tab.ParentTab and not tab.ParentTab.Expanded then Library._toggleSub(tab.ParentTab) end
	if self.Current == tab then
		self:_restorePage()
	else
		self:SelectTab(tab)
	end
	if r.Row then
		self:_reveal({ Tab = tab, Row = r.Row, Section = r.Section })
	end
end

function Window:_filter(q)
	q = (tostring(q or ""):lower():gsub("^%s+", ""):gsub("%s+$", ""))
	if q == self._lastQ then return end
	self._lastQ = q
	local searching = q ~= ""
	self.Searching = searching
	for _, gl in ipairs(self.GroupLabels) do gl.Visible = not searching end

	if not searching then
		for _, t in ipairs(self.Tabs) do
			if not t.ParentTab then
				t.Holder.Visible = true
				for _, c in ipairs(t.Children) do c.Button.Visible = true end
				relayoutSub(t)
			end
		end
		self.SearchResults = {}
		self:_closeSearchPage(true)
		return
	end

	local results = self:_search(q)
	self.SearchResults = results
	local anyHit, nameHit = {}, {}
	for _, r in ipairs(results) do
		if r.Tab then
			anyHit[r.Tab] = true
			if r.Kind == "Tab" then nameHit[r.Tab] = true end
		end
	end
	for _, t in ipairs(self.Tabs) do
		if not t.ParentTab then
			local childAny = false
			for _, c in ipairs(t.Children) do
				local show = (anyHit[c] or nameHit[t]) and true or false
				c.Button.Visible = show
				if anyHit[c] then childAny = true end
			end
			t.Holder.Visible = (anyHit[t] or nameHit[t] or childAny) and true or false
		end
	end
	for _, t in ipairs(self.Tabs) do
		if not t.ParentTab then relayoutSub(t) end
	end
	self:_openSearchPage()
	self:_renderResults(q, results)
end

function Window:SetMinimized(state)
	state = state and true or false
	self:Toggle(not state)
end

Library.DockList = { "Center", "Top Left", "Top", "Top Right", "Left", "Right", "Bottom Left", "Bottom", "Bottom Right" }
local DOCKS = {
	Center = { 0.5, 0.5 }, ["Top Left"] = { 0, 0 }, Top = { 0.5, 0 }, ["Top Right"] = { 1, 0 }, Left = { 0, 0.5 },
	Right = { 1, 0.5 }, ["Bottom Left"] = { 0, 1 }, Bottom = { 0.5, 1 }, ["Bottom Right"] = { 1, 1 },
}

function Window:Dock(where)
	local d = DOCKS[where] or DOCKS.Center
	closePopup()
	self._restPos = nil
	local w, h = Win.W * ScaleObj.Scale, Win.H * ScaleObj.Scale
	local ox = d[1] == 0 and (14 + w / 2) or d[1] == 1 and -(28 + w / 2) or 0
	local oy = d[2] == 0 and (46 + h / 2) or d[2] == 1 and -(30 + h / 2) or 0
	tween(self.Main, { Position = UDim2.new(d[1], ox, d[2], oy) }, 0.45, Enum.EasingStyle.Quint)
end

function Window:ResetPosition()
	self:Dock("Center")
end

function Window:SetSize(w, h)
	local vp = viewport()
	local s = ScaleObj and ScaleObj.Scale or 1
	w = math.clamp(tonumber(w) or BASE_W, Win.MinW, math.max(Win.MinW, math.min(Win.MaxW, vp.X * 0.97 / s)))
	h = math.clamp(tonumber(h) or BASE_H, Win.MinH, math.max(Win.MinH, math.min(Win.MaxH, vp.Y * 0.95 / s)))
	Win.W, Win.H = math.floor(w + 0.5), math.floor(h + 0.5)
	self.Main.Size = UDim2.fromOffset(Win.W, Win.H)
	if self._syncPill then self._syncPill() end
	if self._sizeSync then self._sizeSync() end
end

function Window:_initLayout()
	local main, win = self.Main, self
	local opt = { Type = "Layout" }
	setmetatable(opt, {
		__index = function(_, k)
			if k ~= "Value" then return nil end
			local vp = viewport()
			local p = main.Position
			return {
				x = math.floor(((p.X.Scale - 0.5) * vp.X + p.X.Offset) / vp.X * 1000 + 0.5) / 1000,
				y = math.floor(((p.Y.Scale - 0.5) * vp.Y + p.Y.Offset) / vp.Y * 1000 + 0.5) / 1000,
				w = Win.W, h = Win.H,
			}
		end,
	})
	function opt:Set(v)
		local vp = viewport()
		local t = type(v) == "table" and v or {}
		win:SetSize(t.w, t.h)
		local x = math.clamp((tonumber(t.x) or 0) * vp.X, -vp.X / 2 + 60, vp.X / 2 - 60)
		local y = math.clamp((tonumber(t.y) or 0) * vp.Y, -vp.Y / 2 + 40, vp.Y / 2 - 40)
		closePopup()
		win._restPos = nil
		tween(main, { Position = UDim2.new(0.5, x, 0.5, y) }, 0.4, Enum.EasingStyle.Quint)
	end
	Library.Options.UI_WindowLayout = opt
end

function Window:ResetSize()
	local main = self.Main
	local ow, oh, p = Win.W, Win.H, main.Position
	self:SetSize(BASE_W, BASE_H)
	local k = ScaleObj.Scale / 2
	main.Position = UDim2.new(p.X.Scale, p.X.Offset + (Win.W - ow) * k, p.Y.Scale, p.Y.Offset + (Win.H - oh) * k)
	Library._dirty = true
end

function Window:_syncGrip()
	if self.GripLayer then
		self.GripLayer.Visible = Library.Prefs.Grip ~= false and not self.Maximized and not self._gripHide
	end
end

function Window:_initResize()
	local main = self.Main
	local layer = new("Frame", { Name = "Grips", Size = UDim2.fromScale(1, 1), ZIndex = 40, Parent = main })
	self.GripLayer = layer

	local badge = new("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14), Size = UDim2.fromOffset(0, 20), AutomaticSize = AutoX,
		Bg = "Card", Fg = "Text", Font = FONT_BOLD, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center, Visible = false, ZIndex = 42, Parent = layer,
	})
	corner(badge, 6)
	padding(badge, 8, 0, 8, 0)
	stroke(badge)

	local WHITE = Color3.fromRGB(255, 255, 255)
	local GRIP_TRANS = 0.6
	local TH, GAP = 3, 3.5
	local CHIP = 17

	local handle = new("Frame", {
		Name = "ResizeHandle", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -7, 1, -9),
		Size = UDim2.fromOffset(CHIP, CHIP), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 41, Parent = layer,
	})
	local under = new("Frame", {
		Position = UDim2.fromOffset(0, 1.7), Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(6, 6, 6),
		BorderSizePixel = 0, ZIndex = 41, Parent = handle,
	})
	corner(under, 4)
	local chip = new("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(20, 20, 20), BorderSizePixel = 0, ZIndex = 42, Parent = handle,
	})
	corner(chip, 4)
	new("UIStroke", {
		Color = Color3.fromRGB(48, 48, 48), Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = chip,
	})
	for _, d in ipairs({ { 3, 1 }, { 2, 2 }, { 3, 2 }, { 1, 3 }, { 2, 3 }, { 3, 3 } }) do
		local dot = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(CHIP / 2 + (d[1] - 2) * 4, CHIP / 2 + (d[2] - 2) * 4),
			Size = UDim2.fromOffset(2, 2), BackgroundColor3 = WHITE, BackgroundTransparency = GRIP_TRANS, BorderSizePixel = 0, ZIndex = 43, Parent = chip,
		})
		round(dot)
	end

	local pill = new("Frame", {
		Name = "BottomGrip", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, GAP), Size = UDim2.fromOffset(120, TH),
		BackgroundColor3 = WHITE, BackgroundTransparency = GRIP_TRANS, BorderSizePixel = 0, ZIndex = 41, Parent = layer,
	})
	round(pill)

	local function syncPill()
		pill.AnchorPoint = Vector2.new(0.5, 0)
		pill.Position = UDim2.new(0.5, 0, 1, GAP)
		pill.Size = UDim2.fromOffset(math.clamp(math.floor(Win.W * 0.1875 + 0.5), 56, 180), TH)
	end
	self._syncPill = syncPill
	syncPill()
	connect(main:GetPropertyChangedSignal("Size"), syncPill)

	local cornerHit = hitZone(layer, {
		AnchorPoint = Vector2.new(0, 0), Position = UDim2.new(1, -32, 1, -34), Size = UDim2.fromOffset(32, 34), ZIndex = 45,
	})

	local pillHit = hitZone(layer, {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.fromOffset(IS_TOUCH and 240 or 200, 28), ZIndex = 45,
	})
	local function pillCan() return not self.Maximized and not Library.Prefs.LockWindow end
	draggable(pillHit, main, nil, { canDrag = pillCan })
	connect(pillHit.InputBegan, function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
		if not pillCan() then return end
		local con
		con = i.Changed:Connect(function()
			if i.UserInputState ~= Enum.UserInputState.End and i.UserInputState ~= Enum.UserInputState.Cancel then return end
			con:Disconnect()
			Library._dirty = true
		end)
	end)

	local drag, lastTap = nil, 0
	local function label() badge.Text = Win.W .. " x " .. Win.H end

	local function attach(hit, mode)
		connect(hit.InputBegan, function(i)
			if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
			if self.Maximized or not grabFree() then return end
			closePopup()
			local now = os.clock()
			if now - lastTap < 0.3 then
				lastTap = 0
				self:ResetSize()
				label()
				return
			end
			lastTap = now
			grab(i)
			drag = { input = i, p = i.Position, w = Win.W, h = Win.H, tl = main.AbsolutePosition, pos = main.Position, mode = mode }
			label()
			badge.Visible = true
			local con
			con = i.Changed:Connect(function()
				if i.UserInputState ~= Enum.UserInputState.End and i.UserInputState ~= Enum.UserInputState.Cancel then return end
				con:Disconnect()
				drag = nil
				badge.Visible = false
				Library._dirty = true
			end)
		end)
	end
	attach(cornerHit, "both")

	connect(UserInputService.InputChanged, function(i)
		if not drag or (i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch) then return end
		if drag.input.UserInputType == Enum.UserInputType.Touch and i ~= drag.input then return end
		local s = ScaleObj.Scale
		local vp = viewport()
		local d = i.Position - drag.p
		local nw = drag.w
		if drag.mode ~= "h" then
			nw = math.min(drag.w + d.X / s, math.max(Win.MinW, (vp.X - drag.tl.X) / s))
		end
		local nh = math.min(drag.h + d.Y / s, math.max(Win.MinH, (vp.Y - drag.tl.Y) / s))
		self:SetSize(nw, nh)
		local p = drag.pos
		main.Position = UDim2.new(p.X.Scale, p.X.Offset + (Win.W - drag.w) * s / 2, p.Y.Scale, p.Y.Offset + (Win.H - drag.h) * s / 2)
		label()
	end)
	self:_syncGrip()
end

function Window:_initFade()
	local main, canvas, P = self.Main, self.Canvas, Library.Prefs
	local cur, acc, outside = 0, 0, 0
	self._fxLast = os.clock()
	connect(RunService.Heartbeat, function(dt)
		acc += dt
		if acc < 0.05 then return end
		dt, acc = acc, 0
		if not self.Visible or not main.Visible or os.clock() - self._fxLast < 0.8 then
			cur = 0
			outside = 0
			return
		end
		local goal = 0
		if P.FadeIdle and not IS_TOUCH and not self.Maximized then
			local p = UserInputService:GetMouseLocation()
			local ap, as = main.AbsolutePosition, main.AbsoluteSize
			local inside = p.X >= ap.X and p.X <= ap.X + as.X and p.Y >= ap.Y and p.Y <= ap.Y + as.Y
			local busy = inside or Library._confirm or Library.OpenPopup or UserInputService:GetFocusedTextBox()
			outside = busy and 0 or outside + dt
			if outside > 1.2 then goal = P.FadeLevel end
		end
		if math.abs(goal - cur) < 0.004 and cur == goal then return end
		cur += (goal - cur) * math.min(1, dt * 7)
		if math.abs(goal - cur) < 0.004 then cur = goal end
		canvas.GroupTransparency = cur
	end)
end

function Window:SetMaximized(state)
	state = state and true or false
	if state == self.Maximized then return end
	closePopup()
	if SliderLock.Active then pcall(SliderLock.Active) end
	self.Maximized = state
	self:_syncGrip()
	self._minBusy = false
	if self.Minimized then
		self.Minimized = false
		self:_setLoops(self.Visible)
		self._minTok = (self._minTok or 0) + 1
		self.Body.Visible = true
		tween(self.Main, { Size = UDim2.fromOffset(Win.W, Win.H) }, 0.35)
	end
	tween(ScaleObj, { Scale = state and maxScale() or fitScale() }, 0.32, Enum.EasingStyle.Quint)
	tween(self.Main, { Position = UDim2.fromScale(0.5, 0.5) }, 0.4)
end

function Window:_setLoops(on)
	for _, tw in ipairs(self._loops or {}) do
		pcall(function()
			if on then tw:Play() else tw:Pause() end
		end)
	end
end

function Window:Toggle(state)
	if state == nil then state = not self.Visible end
	if state == self.Visible then return end
	self.Visible = state
	self._fxLast = os.clock()
	self.FxShow = state
	self:_setLoops(state and not self.Minimized)
	if self.OnToggle then pcall(self.OnToggle, state) end
	if self._pillSync then pcall(self._pillSync, state) end
	closePopup()
	if SliderLock.Active then pcall(SliderLock.Active) end
	self._tgTok = (self._tgTok or 0) + 1
	local tok = self._tgTok
	local target = self.Maximized and maxScale() or fitScale()
	local main, canvas, rim, shadow, ctrls = self.Main, self.Canvas, self.OutlineStroke, self.Shadow, self.Ctrls
	if not self._restPos then self._restPos = (self._minBusy and self._posGoal) or main.Position end
	local rest = self._restPos
	local lowered = UDim2.new(rest.X.Scale, rest.X.Offset, rest.Y.Scale, rest.Y.Offset + 22)
	if state then
		main.Visible = true
		main.Position = lowered
		ScaleObj.Scale = target
		canvas.GroupTransparency = 1
		if rim then rim.Transparency = 1 end
		if shadow then shadow:Set(false) end
		if ctrls then ctrls.Visible = false end
		self._gripHide = true
		self:_syncGrip()
		tween(main, { Position = rest }, 0.5, Enum.EasingStyle.Quint)
		tween(canvas, { GroupTransparency = 0 }, 0.26, Enum.EasingStyle.Quad)
		if rim then tween(rim, { Transparency = 0 }, 0.35, Enum.EasingStyle.Quad) end
		if shadow then shadow:Fade(true, 0.4) end
		task.delay(0.12, function()
			if self._tgTok == tok then
				if ctrls then ctrls.Visible = true end
				self._gripHide = false
				self:_syncGrip()
			end
		end)
		task.delay(0.55, function()
			if self._tgTok == tok then self._restPos = nil end
		end)
	else
		if ctrls then ctrls.Visible = false end
		self._gripHide = true
		self:_syncGrip()
		tween(main, { Position = lowered }, 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		tween(canvas, { GroupTransparency = 1 }, 0.2, Enum.EasingStyle.Quad)
		if rim then tween(rim, { Transparency = 1 }, 0.2, Enum.EasingStyle.Quad) end
		if shadow then shadow:Fade(false, 0.2) end
		task.delay(0.23, function()
			if self._tgTok == tok and not self.Visible then
				main.Visible = false
				main.Position = rest
				self._restPos = nil
			end
		end)
	end
end

function Window:SetUserVisible(v)
	self.UserCard.Visible = v
	tween(self.TabClip, { Size = UDim2.new(1, 0, 1, -(TABCLIP_Y + (v and 60 or 8) + (self._discExtra or 0))) }, 0.25)
	if self.DiscordBtn then
		tween(self.DiscordBtn, { Position = UDim2.new(0, 8, 1, v and -58 or -8) }, 0.25)
	end
end

function Window:_statsRefresh()
	local parts = {}
	if self.ShowFPS then parts[#parts + 1] = string.format("%d FPS", math.floor(self.Fps + 0.5)) end
	if self.ShowPing then parts[#parts + 1] = string.format("%d ms", math.floor(self.Ping + 0.5)) end
	local show = #parts > 0
	self.StatsLabel.Visible = show
	self.StatsLabel.Text = table.concat(parts, "  |  ")
	self.TitleBlock.Size = UDim2.new(1, -(TITLE_X + CTRL_W + 20 + (show and 124 or 0)), 1, 0)
end

function Window:LoadAutoConfig()
	if not HasFS then return end
	local f = Library.ConfigFolder
	if isfile(f .. "/autoload.txt") and readfile(f .. "/autoload.txt") == "1" and isfile(f .. "/last.txt") then
		local name = readfile(f .. "/last.txt")
		if Library:LoadConfig(name) then
			Library:Notify({ Title = "Config", Content = "Auto load: " .. name, Icon = "folder" })
			if Library.Flags.UI_StartHidden then self:Toggle(false) end
		end
	end
	Library._dirty = false
end

function Window:CreateSettingsTab(opts)
	opts = opts or {}
	local P = Library.Prefs
	local tab = self:AddTab({
		Name = "Settings", Icon = "settings", Group = opts.Group,
		Description = opts.Description or "Appearance, lighting, window, notifications, performance and config tools.",
	})
	self.SettingsTab = tab

	local ap = tab:AddSection({ Name = "Appearance", Icon = "palette", Side = "Left", Description = "Theme, font and colors" })
	local accent
	local function syncAccent()
		if accent and not Library.AccentOverride then accent:Set(Theme.Accent, true) end
	end
	local themeDD = ap:AddDropdown({ Name = "Theme", Icon = "moon", Options = Library.ThemeList, Default = Library.ThemeName, AllowNone = false, Flag = "UI_Theme", Callback = function(v)
		Library:SetTheme(v)
		syncAccent()
	end })
	local darkTheme = Library.ThemeName ~= "Daylight" and Library.ThemeName or "Aurora"
	ap:AddToggle({ Name = "Light Mode", Icon = "sun", Default = Library.ThemeName == "Daylight", Flag = "UI_LightMode", Callback = function(v)
		local goal
		if v then
			if Library.ThemeName ~= "Daylight" then darkTheme = Library.ThemeName end
			goal = "Daylight"
		else
			goal = darkTheme
		end
		if Library.ThemeName == goal then return end
		Library:SetTheme(goal)
		syncAccent()
		themeDD:Set(goal, true)
	end })
	ap:AddDropdown({ Name = "Font", Icon = "edit", Options = Library.FontList, Default = Library.FontName, AllowNone = false, Flag = "UI_Font", Callback = function(v)
		Library:SetFont(v)
	end })
	ap:AddToggle({ Name = "Custom Accent", Icon = "pipette", Default = false, Flag = "UI_AccentOn", Callback = function(v)
		Library:SetAccent(v and accent and accent.Value or nil)
		syncAccent()
	end })
	accent = ap:AddColorPicker({ Name = "Accent Color", Icon = "brush", Default = Theme.Accent, Flag = "UI_Accent", Callback = function(c)
		if Library.Flags.UI_AccentOn then Library:SetAccent(c) end
	end })
	ap:AddSlider({ Name = "Transparency", Icon = "contrast", Min = 0, Max = 0.8, Increment = 0.01, Default = Library.Transparency, Flag = "UI_Transparency", Callback = function(v) Library:SetTransparency(v) end })
	ap:AddDropdown({ Name = "Background", Icon = "image", Options = Library.BackgroundList, Default = Library.Background.Name, AllowNone = false, Flag = "UI_Background", Callback = function(v) Library:SetBackground(v) end })
	ap:AddSlider({ Name = "Background Glow", Icon = "sparkles", Min = 0.2, Max = 2.5, Increment = 0.05, Default = Library.Background.Intensity, Suffix = "x", Flag = "UI_BackgroundGlow", Callback = function(v) Library:SetBackgroundIntensity(v) end })
	ap:AddSlider({ Name = "Background Speed", Icon = "gauge", Min = 0.3, Max = 3, Increment = 0.1, Default = 1, Suffix = "x", Flag = "UI_BackgroundSpeed", Callback = function(v) Library:SetBackgroundSpeed(v) end })
	local bgCol
	ap:AddToggle({ Name = "Custom Background Color", Icon = "pipette", Default = false, Flag = "UI_BgColorOn", Callback = function(v)
		Library:SetBackgroundColor(v and bgCol and bgCol.Value or nil)
	end })
	bgCol = ap:AddColorPicker({ Name = "Background Color", Icon = "brush", Default = Theme.Accent, Flag = "UI_BgColor", Callback = function(c)
		if Library.Flags.UI_BgColorOn then Library:SetBackgroundColor(c) end
	end })
	ap:AddSlider({ Name = "Animation Speed", Icon = "bolt", Min = 0.5, Max = 3, Increment = 0.1, Default = P.AnimSpeed, Suffix = "x", Flag = "UI_AnimSpeed", Callback = function(v) P.AnimSpeed = v end })
	ap:AddToggle({ Name = "Show User", Icon = "user", Default = self.UserShown ~= false, Flag = "UI_ShowUser", Callback = function(v) self:SetUserVisible(v) end })
	ap:AddToggle({ Name = "Show FPS", Icon = "pulse", Default = false, Flag = "UI_ShowFPS", Callback = function(v) self.ShowFPS = v self:_statsRefresh() end })
	ap:AddToggle({ Name = "Show Ping", Icon = "wifi", Default = false, Flag = "UI_ShowPing", Callback = function(v) self.ShowPing = v self:_statsRefresh() end })

	local lt = tab:AddSection({ Name = "Lighting", Icon = "sun", Side = "Left", Description = "Edge sheen, cursor light" })
	lt:AddToggle({ Name = "Edge Sheen", Icon = "wand", Default = true, Flag = "UI_Sheen", Callback = function(v) Library.Light.Glare = v end })
	lt:AddToggle({ Name = "Cursor Light", Icon = "pointer", Default = true, Flag = "UI_CursorLight", Callback = function(v) Library.Light.Follow = v end, Options = function(g)
		g:AddSlider({ Name = "Light Intensity", Icon = "bulb", Min = 0.2, Max = 2.5, Increment = 0.05, Default = 1, Suffix = "x", Flag = "UI_LightPower", Callback = function(v) Library.Light.Strength = v end })
	end })

	local wn = tab:AddSection({ Name = "Window", Icon = "window", Side = "Left", Description = "Position, size, idle" })
	local levi
	local function paintPin()
		local grip = self.Main:FindFirstChild("BottomGrip", true)
		if not grip then return end
		local on = P.LockWindow and Library.Flags.UI_PinBar ~= false
		tween(grip, { BackgroundColor3 = on and Theme.Accent or Color3.new(1, 1, 1), BackgroundTransparency = on and 0.1 or 0.6 }, 0.25)
	end
	local function paintLevi()
		if levi then
			levi:Cancel()
			levi = nil
		end
		local cv = self.Canvas
		if P.LockWindow and Library.Flags.UI_Levitate then
			levi = TweenService:Create(cv, TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Position = UDim2.fromOffset(0, -4) })
			levi:Play()
		else
			tween(cv, { Position = UDim2.fromOffset(0, 0) }, 0.3)
		end
	end
	wn:AddToggle({ Name = "Pin Window", Icon = "pin", Default = false, Flag = "UI_LockWindow", Callback = function(v)
		P.LockWindow = v
		paintPin()
		paintLevi()
	end, Options = function(g)
		g:AddToggle({ Name = "Pin Bar", Icon = "minimize", Default = true, Flag = "UI_PinBar", Callback = function() paintPin() end })
		g:AddToggle({ Name = "Levitate", Icon = "ghost", Default = false, Flag = "UI_Levitate", Callback = function() paintLevi() end })
	end })
	wn:AddDropdown({ Name = "Dock Position", Icon = "anchor", Options = Library.DockList, Default = "Center", AllowNone = false, Callback = function(v) self:Dock(v) end })
	wn:AddToggle({ Name = "Resize Handle", Icon = "resize", Default = true, Flag = "UI_Grip", Callback = function(v)
		P.Grip = v
		self:_syncGrip()
	end })
	wn:AddButton({ Name = "Reset Size", Icon = "minimize", ButtonText = "Default", Callback = function() self:ResetSize() end })
	local wSl, hSl
	wSl = wn:AddSlider({ Name = "Menu Width", Icon = "resize", Min = Win.MinW, Max = Win.MaxW, Increment = 10, Default = Win.W, Callback = function(v) self:SetSize(v, Win.H) end })
	hSl = wn:AddSlider({ Name = "Menu Height", Icon = "resize", Min = Win.MinH, Max = Win.MaxH, Increment = 10, Default = Win.H, Callback = function(v) self:SetSize(Win.W, v) end })
	self._sizeSync = function()
		wSl:Set(Win.W, true)
		hSl:Set(Win.H, true)
	end
	wn:AddSlider({ Name = "UI Scale", Icon = "resize", Min = 0.6, Max = 1.5, Increment = 0.05, Default = 1, Suffix = "x", Flag = "UI_Scale", Callback = function(v)
		P.ScaleMul = v
		if ScaleObj and self.Visible and not self.Maximized then tween(ScaleObj, { Scale = fitScale() }, 0.2) end
	end })
	wn:AddToggle({ Name = "Fade When Idle", Icon = "ghost", Default = false, Flag = "UI_FadeIdle", Callback = function(v) P.FadeIdle = v end, Options = function(g)
		g:AddSlider({ Name = "Fade Strength", Icon = "droplet", Min = 0.1, Max = 0.8, Increment = 0.05, Default = P.FadeLevel, Flag = "UI_FadeLevel", Callback = function(v) P.FadeLevel = v end })
	end })
	wn:AddToggle({ Name = "Start Hidden", Icon = "eyeoff", Default = false, Flag = "UI_StartHidden" })
	wn:AddToggle({ Name = "Confirm On Close", Icon = "warning", Default = true, Flag = "UI_ConfirmClose", Callback = function(v) P.ConfirmClose = v end })

	local sc = tab:AddSection({ Name = "Screen", Icon = "moon", Side = "Left", Description = "Dim and blur the game" })
	local dim = new("Frame", {
		Name = "Dim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1,
		BorderSizePixel = 0, Active = false, ZIndex = 0, Parent = Gui,
	})
	local lighting = game:GetService("Lighting")
	local dimOn, dimAmt, blurOn, blurAmt = false, 0.4, false, 12
	local function applyScreen()
		local open = self.Visible
		tween(dim, { BackgroundTransparency = (dimOn and open) and (1 - dimAmt) or 1 }, 0.3)
		if blurOn and not (Library._blur and Library._blur.Parent) then
			local ok, fx = pcall(function()
				local b = Instance.new("BlurEffect")
				b.Name = "NexoBlur"
				b.Size = 0
				b.Parent = lighting
				return b
			end)
			Library._blur = ok and fx or nil
		end
		local b = Library._blur
		if b and b.Parent then tween(b, { Size = (blurOn and open) and blurAmt or 0 }, 0.3) end
	end
	sc:AddToggle({ Name = "Dim Game", Icon = "moon", Default = false, Flag = "UI_Dim", Callback = function(v) dimOn = v applyScreen() end })
	sc:AddSlider({ Name = "Dim Strength", Icon = "contrast", Min = 0.1, Max = 0.8, Increment = 0.05, Default = dimAmt, Flag = "UI_DimAmount", Callback = function(v) dimAmt = v applyScreen() end })
	sc:AddToggle({ Name = "Blur Game", Icon = "droplet", Default = false, Flag = "UI_Blur", Callback = function(v) blurOn = v applyScreen() end })
	sc:AddSlider({ Name = "Blur Strength", Icon = "sparkles", Min = 2, Max = 24, Increment = 1, Default = blurAmt, Flag = "UI_BlurAmount", Callback = function(v) blurAmt = v applyScreen() end })
	local lastOpen = self.Visible
	connect(RunService.Heartbeat, function()
		if self.Visible ~= lastOpen then
			lastOpen = self.Visible
			applyScreen()
		end
	end)

	local kb = tab:AddSection({ Name = "Keybinds", Icon = "keyboard", Side = "Left", Description = "Interface shortcuts" })
	kb:AddKeybind({ Name = "Toggle UI", Icon = "key", Default = self.ToggleKey, Flag = "UI_ToggleKey", Changed = function(k) if k then self.ToggleKey = k end end })
	kb:AddKeybind({ Name = "Panic Key", Icon = "siren", Flag = "UI_PanicKey", Callback = function() Library:Unload() end })
	kb:AddKeybind({ Name = "Maximize Key", Icon = "maximize", Flag = "UI_MaximizeKey", Callback = function()
		if self.Visible then self:SetMaximized(not self.Maximized) end
	end })
	kb:AddKeybind({ Name = "Search Key", Icon = "search", Flag = "UI_SearchKey", Callback = function()
		local wasHidden = not self.Visible
		if wasHidden then self:Toggle(true) end
		task.delay(wasHidden and 0.4 or 0.05, function()
			local box = self.SearchBox
			if box and box.Parent then pcall(function() box:CaptureFocus() end) end
		end)
	end })
	kb:AddButton({ Name = "Unload UI", Icon = "power", Callback = function() self:RequestClose() end })

	local nf = tab:AddSection({ Name = "Notifications", Icon = "bell", Side = "Right", Description = "Placement and limits" })
	nf:AddToggle({ Name = "Do Not Disturb", Icon = "bellOff", Default = false, Flag = "UI_DND", Callback = function(v) P.NotifyDND = v end })
	nf:AddDropdown({ Name = "Position", Icon = "pin", Options = Library.NotifySides, Default = "Bottom Right", AllowNone = false, Flag = "UI_NotifySide", Callback = function(v) Library:SetNotifySide(v) end })
	nf:AddSlider({ Name = "Duration Scale", Icon = "timer", Min = 0.5, Max = 3, Increment = 0.1, Default = P.NotifyDur, Suffix = "x", Flag = "UI_NotifyDur", Callback = function(v) P.NotifyDur = v end })
	nf:AddStepper({ Name = "Max Visible", Icon = "layers", Min = 1, Max = 8, Step = 1, Default = P.NotifyMax, Flag = "UI_NotifyMax", Callback = function(v) P.NotifyMax = v end })
	nf:AddButton({ Name = "Preview Notification", Icon = "megaphone", ButtonText = "Send", Callback = function()
		Library:Notify({ Type = "success", Title = "Preview", Content = "This is how notifications look with your settings.", Duration = 3 })
	end })

	local pf = tab:AddSection({ Name = "Performance", Icon = "cpu", Side = "Right", Description = "FPS and auto rejoin" })
	if setfpscap then
		pf:AddDropdown({ Name = "FPS Limit", Icon = "gauge", Options = { "Default", "30", "60", "90", "120", "144", "240", "Unlimited" }, Default = "Default", AllowNone = false, Flag = "UI_FpsCap", Callback = function(v)
			if Library._prevCap == nil then
				local ok, cur = pcall(function() return getfpscap and getfpscap() end)
				Library._prevCap = ok and tonumber(cur) or 60
			end
			local cap = v == "Default" and Library._prevCap or v == "Unlimited" and 0 or tonumber(v)
			Library._curCap = cap
			pcall(setfpscap, cap)
		end })
		pf:AddDropdown({ Name = "Unfocused FPS", Icon = "gauge", Options = { "Off", "5", "10", "15", "30" }, Default = "Off", AllowNone = false, Flag = "UI_UnfocusedFps", Callback = function(v)
			Library._unfocusedCap = tonumber(v)
		end })
		local unfocused = false
		connect(UserInputService.WindowFocusReleased, function()
			local n = Library._unfocusedCap
			if not n or unfocused then return end
			unfocused = true
			local ok, cur = pcall(function() return getfpscap and getfpscap() end)
			Library._focusPrev = Library._curCap or (ok and tonumber(cur)) or Library._prevCap or 60
			pcall(setfpscap, n)
		end)
		connect(UserInputService.WindowFocused, function()
			if not unfocused then return end
			unfocused = false
			pcall(setfpscap, Library._focusPrev or 60)
		end)
	end
	pf:AddToggle({ Name = "Pause 3D Rendering", Icon = "pause", Default = false, Flag = "UI_NoRender", Callback = function(v)
		Library._noRender = v
		pcall(function() RunService:Set3dRenderingEnabled(not v) end)
	end })
	pf:AddToggle({ Name = "Auto Rejoin", Icon = "loop", Default = false, Flag = "UI_AutoRejoin", Callback = function(v) P.AutoRejoin = v end })
	pf:AddStepper({ Name = "Rejoin Delay", Icon = "hourglass", Min = 1, Max = 30, Step = 1, Default = P.RejoinDelay, Suffix = "s", Flag = "UI_RejoinDelay", Callback = function(v) P.RejoinDelay = v end })

	local rejoining = false
	connect(GuiService.ErrorMessageChanged, function(msg)
		if not P.AutoRejoin or rejoining or msg == "" then return end
		rejoining = true
		Library:Notify({ Title = "Auto Rejoin", Content = "Disconnected. Rejoining in " .. P.RejoinDelay .. "s.", Type = "warning", Duration = P.RejoinDelay })
		task.delay(P.RejoinDelay, function()
			if P.AutoRejoin then pcall(function() game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer) end) end
			rejoining = false
		end)
	end)

	local cf = tab:AddSection({ Name = "Config", Icon = "folder", Side = "Right", Description = "Save and load profiles" })
	local nameBox = cf:AddTextbox({ Name = "Config Name", Icon = "edit", Placeholder = "MyConfig" })
	local sel
	local function notify(text, kind) Library:Notify({ Title = "Config", Content = text, Type = kind or "info", Icon = "save" }) end
	local function refreshList(pick)
		local list = Library:ListConfigs()
		sel:Refresh(list)
		if pick and table.find(list, pick) then sel:Set(pick, true) end
	end
	local function write(name, verb)
		local changed = Library:ConfigDiff(name)
		local ok, saved = Library:SaveConfig(name)
		if not ok then return notify("Could not write the config file.", "error") end
		refreshList(saved)
		nameBox:Set(saved, true)
		notify(verb .. ": " .. saved .. (changed and (" (" .. changed .. " changed)") or ""), "success")
	end
	cf:AddButton({ Name = "Save Config", Icon = "save", Callback = function()
		if not HasFS then return notify("Your executor does not support writefile.", "error") end
		local name = tostring(nameBox:Get() or ""):gsub("[^%w_%- ]", "")
		name = name:match("^%s*(.-)%s*$")
		if name == "" then return notify("Type a config name first.") end
		if table.find(Library:ListConfigs(), name) then
			Library:Confirm({
				Type = "warning", Title = "Overwrite config?", Content = '"' .. name .. '" already exists and will be replaced with your current settings.',
				ConfirmText = "Overwrite", Callback = function() write(name, "Updated") end,
			})
		else
			write(name, "Saved")
		end
	end })
	sel = cf:AddDropdown({ Name = "Select Config", Icon = "list", Options = Library:ListConfigs(), Placeholder = "No configs...", Callback = function(v)
		if v then nameBox:Set(v, true) end
	end })
	cf:AddButton({ Name = "Load Selected Config", Icon = "filedown", ButtonText = "Load", Callback = function()
		if not sel.Value then return notify("Select a config first.") end
		local ok, n = Library:LoadConfig(sel.Value)
		notify(ok and ("Loaded: " .. sel.Value .. " (" .. n .. " settings)") or "That config could not be read.", ok and "success" or "error")
	end })
	cf:AddButton({ Name = "Update Selected Config", Icon = "filepen", ButtonText = "Update", Callback = function()
		local name = sel.Value
		if not name then return notify("Select a config first.") end
		local changed = Library:ConfigDiff(name)
		if changed == 0 then return notify('"' .. name .. '" is already up to date.') end
		Library:Confirm({
			Type = "warning", Title = "Update config?",
			Content = '"' .. name .. '" will be overwritten with your current settings' .. (changed and (" (" .. changed .. " changes).") or "."),
			ConfirmText = "Update", Callback = function() write(name, "Updated") end,
		})
	end })
	cf:AddButton({ Name = "Delete Selected Config", Icon = "trash", ButtonText = "Delete", Callback = function()
		local name = sel.Value
		if not name then return notify("Select a config first.") end
		if not (HasFS and delfile) then return notify("Your executor cannot delete files.", "error") end
		Library:Confirm({
			Type = "danger", Title = "Delete config?", Content = '"' .. name .. '" will be removed permanently.', ConfirmText = "Delete",
			Callback = function()
				pcall(delfile, Library:ConfigPath(name))
				sel:Set(nil, true)
				refreshList()
				notify("Deleted: " .. name)
			end,
		})
	end })
	cf:AddButton({ Name = "Refresh Config List", Icon = "refresh", ButtonText = "Refresh", Callback = function() refreshList() end })
	cf:AddDivider("Startup")
	local autoOn = HasFS and isfile(Library.ConfigFolder .. "/autoload.txt") and readfile(Library.ConfigFolder .. "/autoload.txt") == "1"
	cf:AddToggle({ Name = "Enable Auto Load", Icon = "rocket", Default = autoOn, Callback = function(v)
		if HasFS then
			ensureFolder(ROOT)
			ensureFolder(Library.ConfigFolder)
			pcall(writefile, Library.ConfigFolder .. "/autoload.txt", v and "1" or "0")
		end
	end })
	cf:AddButton({ Name = "Load Last Config", Icon = "history", ButtonText = "Load", Callback = function()
		if HasFS and isfile(Library.ConfigFolder .. "/last.txt") then
			local name = readfile(Library.ConfigFolder .. "/last.txt")
			local ok, n = Library:LoadConfig(name)
			notify(ok and ("Loaded: " .. name .. " (" .. n .. " settings)") or "No last config found.", ok and "success" or "error")
		else
			notify("No last config found.")
		end
	end })
	cf:AddDivider("Auto Save")
	cf:AddToggle({ Name = "Auto Save Changes", Icon = "saveall", Default = false, Flag = "UI_AutoSave", Callback = function(v) P.AutoSave = v end })
	cf:AddStepper({ Name = "Save Every", Icon = "clock", Min = 10, Max = 300, Step = 10, Default = P.AutoSaveEvery, Suffix = "s", Flag = "UI_AutoSaveEvery", Callback = function(v) P.AutoSaveEvery = v end })
	local saveClock = 0
	connect(RunService.Heartbeat, function(dt)
		if not P.AutoSave or not HasFS then
			saveClock = 0
			return
		end
		saveClock += dt
		if saveClock < P.AutoSaveEvery then return end
		saveClock = 0
		if not Library._dirty then return end
		Library._dirty = false
		local f = Library.ConfigFolder .. "/last.txt"
		local name = isfile(f) and readfile(f) or ""
		Library:SaveConfig(name ~= "" and name or "AutoSave")
	end)
	cf:AddDivider("Share and Reset")
	cf:AddButton({ Name = "Export To Clipboard", Icon = "clipcopy", ButtonText = "Copy", Callback = function()
		local text = Library:ExportConfig()
		if Library:Copy(text) then
			return notify("Config copied (" .. #text .. " characters).", "success")
		end
		if HasFS then pcall(writefile, Library.ConfigFolder .. "/export.txt", text) end
		Library:Confirm({
			Type = "info", Title = "Copy config", ShowCancel = false, ConfirmText = "Done", Input = { Default = text, Focus = false },
			Content = "Your executor has no clipboard. Select the text below and copy it" .. (HasFS and ", or open export.txt in the config folder." or "."),
		})
	end })
	local function imported(ok, n)
		notify(ok and ("Config imported (" .. n .. " settings).") or "That text is not a valid config.", ok and "success" or "error")
	end
	cf:AddButton({ Name = "Import From Text", Icon = "fileinput", ButtonText = "Paste", Callback = function()
		Library:Confirm({
			Type = "question", Title = "Import config", Content = "Paste the config text you exported earlier.",
			Input = { Placeholder = "{ ... }" }, ConfirmText = "Import",
			Callback = function(text) imported(Library:ImportConfig(text)) end,
		})
	end })
	local readClip = getclipboard or fromclipboard
	if readClip then
		cf:AddButton({ Name = "Import Clipboard", Icon = "clippaste", ButtonText = "Import", Callback = function()
			local okC, text = pcall(readClip)
			imported(Library:ImportConfig(okC and text or ""))
		end })
	end
	cf:AddButton({ Name = "Reset All Settings", Icon = "undo", ButtonText = "Reset", Callback = function()
		Library:Confirm({
			Type = "danger", Title = "Reset everything?", Content = "Every switch, slider and option goes back to its starting value.",
			ConfirmText = "Reset", CancelText = "Cancel",
			Callback = function()
				Library:ResetAll()
				syncAccent()
				Library:Notify({ Title = "Settings", Content = "All settings were reset.", Type = "success", Duration = 3 })
			end,
		})
	end })

	local dg = tab:AddSection({ Name = "Diagnostics", Icon = "stethoscope", Side = "Right", Collapsed = true })
	local function report()
		local flags = 0
		for _ in pairs(Library.Options) do flags += 1 end
		local okE, exec = pcall(function() return identifyexecutor and identifyexecutor() or "Unknown" end)
		return table.concat({
			"NexoUI " .. Library.Version .. "  |  " .. tostring(okE and exec or "Unknown"),
			string.format("Theme %s  |  Size %dx%d  |  Anim %.1fx", Library.ThemeName, Win.W, Win.H, P.AnimSpeed),
			string.format("FPS %d  |  Ping %d ms", math.floor(self.Fps + 0.5), math.floor(self.Ping + 0.5)),
			string.format("Flags %d  |  Themed %d  |  Connections %d", flags, #Bound, #Library.Connections),
			string.format("Tabs %d  |  Search index %d", #self.Tabs, #self.Index),
		}, "\n")
	end
	local info = dg:AddLabel({ Title = "UI Report", Text = report() })
	dg:AddButton({ Name = "Refresh Report", Icon = "rotate", ButtonText = "Refresh", Callback = function() info:Set(nil, report()) end })
	dg:AddButton({ Name = "Copy Report", Icon = "copy", ButtonText = "Copy", Callback = function()
		local ok = Library:Copy(report())
		Library:Notify({ Title = "Diagnostics", Content = ok and "Report copied." or "Your executor has no clipboard.", Icon = "copy" })
	end })
	return tab
end

-- Reads the Discord setup from window/dashboard options.
-- Discord = false | "discord.gg/x" | { Enabled = true, Invite = "...", Title = "...", Color = Color3 }
function FX.DiscordCfg(opts)
	local d = opts.Discord
	if opts.DiscordEnabled == false or d == false then return nil end
	local inv, title, color = d, opts.DiscordTitle, opts.DiscordColor
	if type(d) == "table" then
		if d.Enabled == false then return nil end
		inv = d.Invite or d.Link or d.Url
		title = d.Title or title
		color = d.Color or color
	end
	if type(inv) ~= "string" or inv == "" then return nil end
	return { Invite = inv, Title = title, Color = color }
end

function Window:CreateDashboard(opts)
	opts = opts or {}
	local win = self
	local tab = self:AddTab({ Name = opts.Name or "Home", Icon = opts.Icon or "home", Group = opts.Group })
	tab.Left.Parent.Visible = false
	local scroll = tab.Scroll
	local D = { Tab = tab }
	tab.Dashboard = D

	local GOOD, WARN, BAD = Color3.fromRGB(74, 190, 120), Color3.fromRGB(235, 170, 60), Color3.fromRGB(226, 72, 80)
	local TILE_H, GAP, SAMPLES = 46, 6, 36
	local slides, glows = {}, {}
	local born = os.clock()
	local ts = game:GetService("TeleportService")

	local function copy(text)
		local fn = setclipboard or toclipboard or (syn and syn.write_clipboard)
		if not fn then return false end
		return (pcall(fn, text))
	end

	local function clock(sec)
		sec = math.max(0, math.floor(sec))
		return string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor(sec / 60) % 60, sec % 60)
	end

	local lips = {}
	local function lipColor(key)
		return Theme[key]:Lerp(Theme.Accent, 0.1):Lerp(Color3.new(0, 0, 0), 0.5)
	end
	Hooks[#Hooks + 1] = function()
		for edge, key in pairs(lips) do
			if edge.Parent then edge.BackgroundColor3 = lipColor(key) else lips[edge] = nil end
		end
	end

	local function slab(parent, size, pos, key, radius, lipH)
		local host = new("Frame", { Size = size, Position = pos or UDim2.new(), Parent = parent })
		local edge = new("Frame", { Name = "Lip", Size = UDim2.fromScale(1, 1), BackgroundColor3 = lipColor(key), Parent = host })
		corner(edge, radius)
		lips[edge] = key
		local face = new("Frame", { Name = "Face", Bg = key, Size = UDim2.new(1, 0, 1, -lipH), ClipsDescendants = true, Parent = host })
		corner(face, radius)
		stroke(face)
		gradient(face, 225)
		local gl = new("Frame", { Size = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), Active = false, Parent = face })
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.95), NumberSequenceKeypoint.new(1, 1) }), Parent = gl })
		topLight(face, { Y = 1, Inset = math.max(8, radius + 2) })
		return face, host
	end

	local function panel(parent, size, pos)
		local f, host = slab(parent, size, pos, "Card", 12, 3)
		slides[#slides + 1] = { host, host.Position }
		return f
	end

	local function head(card, icon, text, rightW)
		local h = new("Frame", { Size = UDim2.new(1, 0, 0, 36), Parent = card })
		iconTile(h, icon, 22, 13, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0) })
		new("TextLabel", {
			Text = text, Font = FONT_BOLD, Fg = "Text", Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -(46 + (rightW or 24)), 1, 0),
			TextTruncate = Enum.TextTruncate.AtEnd, Parent = h,
		})
		return h
	end

	local function glow(parent, fade, rot)
		local g = new("Frame", { Bg = "Accent", BackgroundTransparency = 0.84, Size = UDim2.fromScale(1, 1), Parent = parent })
		corner(g, 12)
		local gr = new("UIGradient", { Transparency = fade, Rotation = rot, Parent = g })
		glows[#glows + 1] = gr
		return g
	end

	local function press(gui)
		local rest = gui.BackgroundColor3
	end

	local function clickable(gui, fn, key, popObj)
		local hit = hitZone(gui, { ZIndex = 6 })
		onHover(hit,
			function() tween(gui, { BackgroundColor3 = Theme.Hover }, 0.15) end,
			function() tween(gui, { BackgroundColor3 = Theme[key or "Element"] }, 0.2) end)
		onClick(hit, function(pos)
			press(gui)
			fn()
		end)
		return hit
	end

	local function tile(parent, title, value, order)
		local f, tileHost = slab(parent, UDim2.fromScale(1, 1), nil, "Element", 9, 3)
		tileHost.LayoutOrder = order or 0
		new("TextLabel", {
			Text = title, Fg = "SubText", TextSize = 10, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -26, 0, 12),
			TextTruncate = Enum.TextTruncate.AtEnd, Parent = f,
		})
		local val = new("TextLabel", {
			Text = value or "-", Font = FONT_BOLD, Fg = "Text", TextSize = 14, Position = UDim2.fromOffset(10, 17),
			Size = UDim2.new(1, -20, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd, Parent = f,
		})
		local dot = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -9, 0, 8), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = GOOD, Visible = false, Parent = f })
		round(dot)
		local track = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -5), Size = UDim2.new(1, -20, 0, 3), Bg = "Stroke", Visible = false, Parent = f })
		round(track)
		local fill = new("Frame", { Size = UDim2.fromScale(0, 1), Bg = "Accent", Parent = track })
		round(fill)
		local obj = { Frame = f }
		function obj:Set(text, color, calm)
			if val.Text ~= text then
				val.Text = text
				if not calm then
					val.TextTransparency = 0.6
					tween(val, { TextTransparency = 0 }, 0.3)
				end
			end
			if color then
				dot.Visible = true
				tween(dot, { BackgroundColor3 = color }, 0.3)
			end
		end
		function obj:Fill(frac)
			track.Visible = true
			tween(fill, { Size = UDim2.fromScale(math.clamp(frac, 0, 1), 1) }, 0.4)
		end
		function obj:Click(fn) return clickable(f, fn) end
		return obj
	end

	local function grid(parent, cols, cellH, pos, size)
		local g = new("Frame", { Position = pos, Size = size, Parent = parent })
		new("UIGridLayout", {
			CellSize = UDim2.new(1 / cols, -(GAP * (cols - 1)) / cols, 0, cellH), CellPadding = UDim2.fromOffset(GAP, GAP),
			SortOrder = Enum.SortOrder.LayoutOrder, Parent = g,
		})
		return g
	end

	local function row(h, order)
		return new("Frame", { Size = UDim2.new(1, 0, 0, h), LayoutOrder = order, Parent = scroll })
	end

	local function pulse(obj, prop, to, t)
		TweenService:Create(obj, TweenInfo.new(t or 1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { [prop] = to }):Play()
	end

	local hour = tonumber(os.date("%H")) or 12
	local hello = opts.Greeting or (hour < 5 and "Good night" or hour < 11 and "Good morning" or hour < 15 and "Good afternoon" or hour < 19 and "Good evening" or "Good night")
	local gameName = opts.GameName or tostring(game.Name)
	local age = LocalPlayer.AccountAge or 0
	local ageText = age >= 365 and string.format("%.1f years", age / 365) or (age .. " days")

	local hero = panel(row(84, 1), UDim2.fromScale(1, 1))
	glow(hero, NumberSequence.new(0, 1), 20)
	local avBox = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0), Size = UDim2.fromOffset(58, 58), Bg = "Hover", Parent = hero })
	round(avBox)
	local ring = stroke(avBox, "Accent", 2.5)
	local ringG = new("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(110, 110, 110)),
			ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.55, 0.88),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Parent = ring,
	})
	local halo = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(43, 42), Size = UDim2.fromOffset(64, 64), BackgroundTransparency = 1, Parent = hero })
	round(halo)
	local haloStroke = stroke(halo, "Accent", 1.5)
	haloStroke.Transparency = 0.85
	pulse(haloStroke, "Transparency", 0.45, 1.3)
	pulse(halo, "Size", UDim2.fromOffset(72, 72), 1.3)
	local av = new("ImageLabel", { Size = UDim2.fromScale(1, 1), Parent = avBox })
	round(av)
	task.spawn(function()
		local ok, img = pcall(function()
			return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
		end)
		if ok and av.Parent then av.Image = img end
	end)
	new("TextLabel", { Text = hello, Fg = "SubText", TextSize = 11, Position = UDim2.fromOffset(84, 14), Size = UDim2.new(1, -250, 0, 14), Parent = hero })
	new("TextLabel", {
		Text = LocalPlayer.DisplayName, Font = FONT_BOLD, TextSize = 18, Fg = "Text", Position = UDim2.fromOffset(84, 28),
		Size = UDim2.new(1, -250, 0, 24), TextTruncate = Enum.TextTruncate.AtEnd, Parent = hero,
	})
	local sub = new("TextLabel", {
		Text = "@" .. LocalPlayer.Name .. "  |  " .. gameName, Fg = "SubText", TextSize = 11, Position = UDim2.fromOffset(84, 54),
		Size = UDim2.new(1, -250, 0, 14), TextTruncate = Enum.TextTruncate.AtEnd, Parent = hero,
	})
	task.spawn(function()
		if opts.GameName then return end
		local ok, info = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId) end)
		if ok and info and info.Name and sub.Parent then
			sub.Text = "@" .. LocalPlayer.Name .. "  |  " .. info.Name
		end
	end)

	local facts = new("Frame", { Bg = "Element", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(150, 62), Parent = hero })
	corner(facts, 9)
	stroke(facts)
	local function fact(y, label, value)
		new("TextLabel", { Text = label, Fg = "SubText", TextSize = 10, Position = UDim2.fromOffset(10, y), Size = UDim2.fromOffset(52, 16), Parent = facts })
		return new("TextLabel", {
			Text = value, Fg = "Text", TextSize = 11, Font = FONT_BOLD, Position = UDim2.fromOffset(60, y), Size = UDim2.new(1, -70, 0, 16),
			TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, Parent = facts,
		})
	end
	fact(6, "Account", ageText)
	fact(23, "User ID", tostring(LocalPlayer.UserId))
	local sessionLbl = fact(40, "Session", "00:00:00")

	local rowB = row(202, 2)
	local serverCard = panel(rowB, UDim2.new(0.56, -4, 1, 0))
	win:_register({ Name = "Server", Kind = "Card", Tab = tab, Row = serverCard, Icon = "server", Extra = "Dashboard" })
	head(serverCard, "server", "Server")

	local sg = grid(serverCard, 2, TILE_H, UDim2.fromOffset(10, 40), UDim2.new(1, -20, 0, TILE_H * 3 + GAP * 2))
	local tPlayers = tile(sg, "Players", "-", 1)
	local tPing = tile(sg, "Latency", "-", 2)
	local tFps = tile(sg, "Frame Rate", "-", 3)
	local tRegion = tile(sg, "Region", "...", 4)
	local tUp = tile(sg, "Server Uptime", "00:00:00", 5)
	local tJoin = tile(sg, "Join Script", "Tap to copy", 6)

	local joinCode = string.format('game:GetService("TeleportService"):TeleportToPlaceInstance(%s, "%s", game.Players.LocalPlayer)', tostring(game.PlaceId), tostring(game.JobId))
	tJoin:Click(function()
		local ok = copy(joinCode)
		tJoin:Set(ok and "Copied!" or "Not supported")
		task.delay(1.6, function() tJoin:Set("Tap to copy") end)
		Library:Notify({ Title = "Join Script", Content = ok and "Copied to clipboard." or "Your executor has no clipboard.", Icon = "copy" })
	end)

	task.spawn(function()
		local ok, code = pcall(function()
			return game:GetService("LocalizationService"):GetCountryRegionForPlayerAsync(LocalPlayer)
		end)
		tRegion:Set(ok and code and tostring(code) or "N/A")
	end)

	local dcfg
	if opts.Discord ~= nil or opts.DiscordEnabled ~= nil then dcfg = FX.DiscordCfg(opts) else dcfg = win.DiscordCfg end
	local hasDisc = dcfg ~= nil
	local rc = new("Frame", { Position = UDim2.new(0.56, 4, 0, 0), Size = UDim2.new(0.44, -4, 1, 0), Parent = rowB })
	local exCard = panel(rc, UDim2.new(1, 0, 0, 97))
	win:_register({ Name = "Executor", Kind = "Card", Tab = tab, Row = exCard, Icon = "cpu", Extra = "Dashboard" })

	local exName, exVer = "Unknown", "Executor"
	if identifyexecutor then
		local ok, n, v = pcall(identifyexecutor)
		if ok and n then
			exName = tostring(n)
			exVer = v and tostring(v) or "Executor"
		end
	end
	local caps = {
		{ "FS", HasFS },
		{ "HTTP", ((syn and syn.request) or (http and http.request) or http_request or request) ~= nil },
		{ "Clip", (setclipboard or toclipboard or (syn and syn.write_clipboard)) ~= nil },
		{ "Draw", Drawing ~= nil }, { "Hooks", hookfunction ~= nil }, { "Env", getgenv ~= nil }, { "UI", gethui ~= nil },
	}
	local passed = 0
	for _, c in ipairs(caps) do
		if c[2] then passed += 1 end
	end
	iconTile(exCard, "cpu", 28, 15, { Position = UDim2.fromOffset(10, 9) })
	new("TextLabel", {
		Text = exName, Font = FONT_BOLD, Fg = "Text", Position = UDim2.fromOffset(46, 8), Size = UDim2.new(1, -104, 0, 16),
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = exCard,
	})
	new("TextLabel", {
		Text = exVer, Fg = "SubText", TextSize = 10, Position = UDim2.fromOffset(46, 24), Size = UDim2.new(1, -104, 0, 12),
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = exCard,
	})
	local badge = new("TextLabel", {
		Text = passed .. "/" .. #caps, Font = FONT_BOLD, TextSize = 11, Fg = "Text", Bg = "Element", AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 12), Size = UDim2.fromOffset(42, 22), TextXAlignment = Enum.TextXAlignment.Center, Parent = exCard,
	})
	round(badge)
	stroke(badge)
	local chips = new("Frame", { Position = UDim2.fromOffset(10, 47), Size = UDim2.new(1, -20, 0, 44), Parent = exCard })
	local chipList = listLayout(chips, 4, Enum.FillDirection.Horizontal)
	chipList.Wraps = true
	for i, c in ipairs(caps) do
		local chip = new("TextLabel", {
			Text = c[1], TextSize = 10, Font = FONT_BOLD, Fg = c[2] and "Text" or "SubText", Bg = "Element",
			BackgroundTransparency = c[2] and 0 or 0.5, Size = UDim2.fromOffset(0, 18), AutomaticSize = AutoX,
			TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = i, Parent = chips,
		})
		round(chip)
		padding(chip, 6, 0, 6, 0)
		local cs = stroke(chip, c[2] and "Accent" or "Stroke")
		if c[2] then cs.Transparency = 0.55 end
	end

	if hasDisc then
		local disc = panel(rc, UDim2.new(1, 0, 0, 97), UDim2.fromOffset(0, 105))
		glow(disc, NumberSequence.new(1, 0), 0).BackgroundTransparency = 0.76
		iconTile(disc, "chat", 34, 18, { Position = UDim2.fromOffset(12, 12) })
		new("TextLabel", { Text = dcfg.Title or "Join the Discord", Font = FONT_BOLD, TextSize = 14, Fg = "Text", Position = UDim2.fromOffset(54, 13), Size = UDim2.new(1, -64, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd, Parent = disc })
		local discSub = new("TextLabel", { Text = "Tap to copy the invite", Fg = "SubText", TextSize = 10, Position = UDim2.fromOffset(54, 31), Size = UDim2.new(1, -64, 0, 14), Parent = disc })
		local invite = new("Frame", { Bg = "Element", Position = UDim2.fromOffset(12, 61), Size = UDim2.new(1, -24, 0, 26), Parent = disc })
		corner(invite, 8)
		stroke(invite)
		new("TextLabel", { Text = dcfg.Invite, Fg = "Text", TextSize = 11, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -34, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = invite })
		makeIcon(invite, "copy", 13, "SubText", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -9, 0.5, 0) })
		local hz = hitZone(disc, { ZIndex = 6 })
		local invStroke = invite:FindFirstChildOfClass("UIStroke")
		onHover(hz,
			function()
				tween(invite, { BackgroundColor3 = Theme.Hover }, 0.14)
				if invStroke then tween(invStroke, { Color = Theme.Accent }, 0.14) end
			end,
			function()
				tween(invite, { BackgroundColor3 = Theme.Element }, 0.2)
				if invStroke then tween(invStroke, { Color = Theme.Stroke }, 0.2) end
			end)
		onClick(hz, function(pos)
			local ok = copy(dcfg.Invite)
			discSub.Text = ok and "Invite copied!" or "Clipboard not supported"
			task.delay(1.8, function()
				if discSub.Parent then discSub.Text = "Tap to copy the invite" end
			end)
			Library:Notify({ Title = "Discord", Content = ok and "Invite copied to clipboard." or "Your executor has no clipboard.", Icon = "chat" })
			local req = (syn and syn.request) or (http and http.request) or http_request or request
			local code = dcfg.Invite:match("discord%.gg/([%w%-_]+)") or dcfg.Invite:match("discord%.com/invite/([%w%-_]+)")
			if req and code then
				task.spawn(function()
					pcall(req, {
						Url = "http://127.0.0.1:6463/rpc?v=1", Method = "POST",
						Headers = { ["Content-Type"] = "application/json", Origin = "https://discord.com" },
						Body = HttpService:JSONEncode({ cmd = "INVITE_BROWSER", args = { code = code }, nonce = HttpService:GenerateGUID(false) }),
					})
				end)
			end
		end)
	end

	if not hasDisc then
		-- Discord off: this slot shows a small "Quick Info" card instead.
		local qi = panel(rc, UDim2.new(1, 0, 0, 97), UDim2.fromOffset(0, 105))
		win:_register({ Name = "Quick Info", Kind = "Card", Tab = tab, Row = qi, Icon = "keyboard", Extra = "Dashboard" })
		head(qi, "keyboard", "Quick Info")
		local qg = grid(qi, 2, TILE_H, UDim2.fromOffset(10, 40), UDim2.new(1, -20, 0, TILE_H))
		D.KeyTile = tile(qg, "UI Key", win.ToggleKey and win.ToggleKey.Name or "-", 1)
		local tPlace = tile(qg, "Place ID", tostring(game.PlaceId), 2)
		tPlace:Click(function()
			local ok = copy(tostring(game.PlaceId))
			tPlace:Set(ok and "Copied!" or "Not supported")
			task.delay(1.6, function() tPlace:Set(tostring(game.PlaceId)) end)
			Library:Notify({ Title = "Place ID", Content = ok and "Copied to clipboard." or "Your executor has no clipboard.", Icon = "copy" })
		end)
	end

	local rowC = row(152, 3)
	local frCard = panel(rowC, UDim2.new(0.5, -4, 1, 0))
	win:_register({ Name = "Friends", Kind = "Card", Tab = tab, Row = frCard, Icon = "users", Extra = "Dashboard" })
	local fh = head(frCard, "users", "Friends", 40)
	local refreshBtn = hitZone(fh, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(34, 30) })
	local refreshIcon = makeIcon(fh, "refresh", 14, "SubText", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0) })
	onHover(refreshBtn,
		function() tintIcon(refreshIcon, Theme.Text, 0.12) end,
		function() tintIcon(refreshIcon, Theme.SubText, 0.18) end)
	local fg = grid(frCard, 2, TILE_H, UDim2.fromOffset(10, 40), UDim2.new(1, -20, 0, TILE_H * 2 + GAP))
	local tIn = tile(fg, "In Server", "...", 1)
	local tOn = tile(fg, "Online", "...", 2)
	local tOff = tile(fg, "Offline", "...", 3)
	local tAll = tile(fg, "All Friends", "...", 4)

	local loading = false
	local function loadFriends()
		if loading then return end
		loading = true
		refreshIcon.Rotation = 0
		tween(refreshIcon, { Rotation = 360 }, 0.8)
		task.spawn(function()
			local inServer, online, all
			pcall(function()
				local n = 0
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= LocalPlayer then
						local ok, f = pcall(LocalPlayer.IsFriendsWith, LocalPlayer, p.UserId)
						if ok and f then n += 1 end
					end
				end
				inServer = n
			end)
			pcall(function() online = #LocalPlayer:GetFriendsOnline(200) end)
			pcall(function()
				local n = 0
				local pages = Players:GetFriendsAsync(LocalPlayer.UserId)
				for _ = 1, 30 do
					n = n + #pages:GetCurrentPage()
					if pages.IsFinished then break end
					pages:AdvanceToNextPageAsync()
				end
				all = n
			end)
			local function show(t, v) t:Set(v ~= nil and tostring(v) or "N/A") end
			show(tIn, inServer)
			show(tOn, online)
			show(tAll, all)
			show(tOff, (all and online) and math.max(all - online, 0) or nil)
			loading = false
		end)
	end
	onClick(refreshBtn, function()
		loadFriends()
	end)

	local perfCard = panel(rowC, UDim2.new(0.5, -4, 1, 0), UDim2.new(0.5, 4, 0, 0))
	win:_register({ Name = "Monitor", Kind = "Card", Tab = tab, Row = perfCard, Icon = "pulse", Extra = "Dashboard" })
	local ph = head(perfCard, "pulse", "Monitor", 100)
	local modes = {
		{ key = "fps", label = "FPS" }, { key = "ping", label = "PING" }, { key = "mem", label = "MEM" },
	}
	local mode = 1
	local pills = {}
	local function paintPills()
		for i, p in ipairs(pills) do
			local on = i == mode
			tween(p.box, { BackgroundColor3 = on and Theme.Accent or Theme.Element }, 0.2)
			tween(p.lbl, { TextColor3 = on and Theme.AccentText or Theme.SubText }, 0.2)
		end
	end
	for i, m in ipairs(modes) do
		local box = new("Frame", { Bg = "Element", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10 - (#modes - i) * 33, 0.5, 0), Size = UDim2.fromOffset(30, 20), Parent = ph })
		round(box)
		stroke(box)
		local lbl = new("TextLabel", { Text = m.label, Font = FONT_BOLD, TextSize = 9, Fg = "SubText", Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Parent = box })
		pills[i] = { box = box, lbl = lbl }
		local hz = hitZone(box, { ZIndex = 6 })
		onHover(hz,
			function() if mode ~= i then tween(box, { BackgroundColor3 = Theme.Hover }, 0.12) end end,
			function() if mode ~= i then tween(box, { BackgroundColor3 = Theme.Element }, 0.16) end end)
		onClick(hz, function()
			mode = i
			paintPills()
			D.render()
		end, true)
	end
	Hooks[#Hooks + 1] = function() paintPills() end
	local big = new("TextLabel", { Text = "-", Font = FONT_BOLD, TextSize = 20, Fg = "Text", Position = UDim2.fromOffset(12, 38), Size = UDim2.new(0.5, -12, 0, 26), Parent = perfCard })
	local range = new("TextLabel", {
		Text = "", Fg = "SubText", TextSize = 10, Position = UDim2.new(0.4, 0, 0, 44), Size = UDim2.new(0.6, -12, 0, 14),
		TextXAlignment = Enum.TextXAlignment.Right, Parent = perfCard,
	})
	local spark = new("Frame", { Position = UDim2.fromOffset(12, 70), Size = UDim2.new(1, -24, 0, 54), Parent = perfCard })
	local bars = {}
	for i = 1, SAMPLES do
		local b = new("Frame", {
			Bg = "Accent", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new((i - 1) / SAMPLES, 1, 1, 0),
			Size = UDim2.new(1 / SAMPLES, -2, 0, 2), BackgroundTransparency = 0.78 - 0.78 * (i / SAMPLES) + 0.06, Parent = spark,
		})
		corner(b, 2)
		bars[i] = b
	end
	local foot = new("TextLabel", { Text = "", Fg = "SubText", TextSize = 10, Position = UDim2.fromOffset(12, 130), Size = UDim2.new(1, -24, 0, 14), Parent = perfCard })

	local hist = { fps = {}, ping = {}, mem = {} }
	local function push(list, v)
		list[#list + 1] = v
		if #list > SAMPLES then table.remove(list, 1) end
	end
	local function sample()
		push(hist.fps, win.Fps or 0)
		push(hist.ping, win.Ping or 0)
		local ok, mem = pcall(function() return Stats:GetTotalMemoryUsageMb() end)
		push(hist.mem, ok and mem or 0)
	end

	function D.render()
		local m = modes[mode].key
		local list = hist[m]
		local n = #list
		local peak, low, sum = 0, math.huge, 0
		for _, v in ipairs(list) do
			peak = math.max(peak, v)
			low = math.min(low, v)
			sum += v
		end
		if n == 0 then low = 0 end
		local top = m == "fps" and math.max(60, peak) or m == "ping" and math.max(120, peak * 1.15) or math.max(peak * 1.1, 1)
		for i = 1, SAMPLES do
			local v = list[i - (SAMPLES - n)]
			local frac = v and math.clamp(v / top, 0.04, 1) or 0.03
			bars[i].Size = UDim2.new(1 / SAMPLES, -2, frac, 0)
		end
		local cur = list[n] or 0
		if m == "fps" then
			big.Text = string.format("%d FPS", math.floor(cur + 0.5))
		elseif m == "ping" then
			big.Text = string.format("%d ms", math.floor(cur + 0.5))
		else
			big.Text = string.format("%d MB", math.floor(cur + 0.5))
		end
		range.Text = n > 0 and string.format("%d avg  %d-%d", math.floor(sum / n + 0.5), math.floor(low + 0.5), math.floor(peak + 0.5)) or ""
		foot.Text = string.format("Ping %d ms  |  Memory %d MB  |  %d players", math.floor(win.Ping or 0), math.floor(hist.mem[#hist.mem] or 0), #Players:GetPlayers())
	end

	local label = new("TextLabel", {
		Text = "QUICK ACTIONS", Font = FONT_BOLD, TextSize = 10, Fg = "SubText", Size = UDim2.new(1, 0, 0, 14), LayoutOrder = 4, Parent = scroll,
	})
	padding(label, 4, 0, 0, 0)

	local function confirmThen(title, text, fn)
		Library:Confirm({ Title = title, Content = text, ConfirmText = "Continue", CancelText = "Cancel", Icon = "info", Callback = fn })
	end

	local antiConn, savedGfx
	local actions = {
		{ Name = "Rejoin", Sub = "Same server", Icon = "refresh", Callback = function()
			confirmThen("Rejoin?", "You will be teleported back into this server.", function()
				if #Players:GetPlayers() <= 1 then
					pcall(function() ts:Teleport(game.PlaceId, LocalPlayer) end)
				else
					pcall(function() ts:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end)
				end
			end)
		end },
		{ Name = "Server Hop", Sub = "Random public", Icon = "hop", Callback = function()
			confirmThen("Server Hop?", "You will be moved to another public server of this game.", function()
				Library:Notify({ Title = "Server Hop", Content = "Searching for a server...", Icon = "hop" })
				task.spawn(function()
					local ok = pcall(function()
						local body = httpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")
						local data = body and HttpService:JSONDecode(body)
						local list = {}
						for _, s in ipairs(data and data.data or {}) do
							if s.id ~= game.JobId and s.playing and s.maxPlayers and s.playing < s.maxPlayers - 1 then list[#list + 1] = s.id end
						end
						if #list == 0 then
							Library:Notify({ Title = "Server Hop", Content = "No other server found.", Icon = "info" })
							return
						end
						ts:TeleportToPlaceInstance(game.PlaceId, list[math.random(#list)], LocalPlayer)
					end)
					if not ok then Library:Notify({ Title = "Server Hop", Content = "Failed to search for servers.", Icon = "info" }) end
				end)
			end)
		end },
		{ Name = "Copy Job ID", Sub = "To clipboard", Icon = "copy", Callback = function()
			local ok = copy(game.JobId)
			Library:Notify({ Title = "Job ID", Content = ok and "Copied to clipboard." or "Your executor has no clipboard.", Icon = "copy" })
		end },
		{ Name = "Reset", Sub = "Respawn", Icon = "user", Callback = function()
			local ch = LocalPlayer.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if hum then hum.Health = 0 end
		end },
		{ Name = "Anti AFK", Icon = "shield", Toggle = true, Callback = function(on)
			if antiConn then
				antiConn:Disconnect()
				antiConn = nil
			end
			if on then
				antiConn = connect(LocalPlayer.Idled, function()
					pcall(function()
						local vu = game:GetService("VirtualUser")
						vu:CaptureController()
						vu:ClickButton2(Vector2.new())
					end)
				end)
			end
		end },
		{ Name = "Low GFX", Sub = "Boost FPS", Icon = "bolt", Toggle = true, Callback = function(on)
			pcall(function()
				local lighting = game:GetService("Lighting")
				if on then
					savedGfx = { shadows = lighting.GlobalShadows, quality = settings().Rendering.QualityLevel }
					lighting.GlobalShadows = false
					settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
				elseif savedGfx then
					lighting.GlobalShadows = savedGfx.shadows
					settings().Rendering.QualityLevel = savedGfx.quality
				end
			end)
		end },
	}
	for _, a in ipairs(opts.Actions or {}) do actions[#actions + 1] = a end

	local rows = math.ceil(#actions / 3)
	local ag = grid(scroll, 3, 52, UDim2.new(), UDim2.new(1, 0, 0, rows * 52 + (rows - 1) * GAP))
	ag.LayoutOrder = 5
	D.Actions = {}
	for i, a in ipairs(actions) do
		local f, host = slab(ag, UDim2.fromScale(1, 1), nil, "Element", 10, 2)
		host.LayoutOrder = i
		win:_register({ Name = a.Name, Kind = "Action", Tab = tab, Row = host, Icon = a.Icon or "click", Extra = "Quick Actions" })
		local ibox = iconTile(f, a.Icon or "click", 30, 16, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0) })
		new("TextLabel", { Text = a.Name, Font = FONT_BOLD, TextSize = 12, Fg = "Text", Position = UDim2.fromOffset(48, 8), Size = UDim2.new(1, -72, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd, Parent = f })
		local subLbl = new("TextLabel", { Text = a.Toggle and "Off" or (a.Sub or ""), Fg = "SubText", TextSize = 10, Position = UDim2.fromOffset(48, 25), Size = UDim2.new(1, -72, 0, 14), TextTruncate = Enum.TextTruncate.AtEnd, Parent = f })
		local dot
		if a.Toggle then
			dot = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, -1), Size = UDim2.fromOffset(8, 8), Bg = "Stroke", Parent = f })
			round(dot)
		end
		local state = { On = false }
		if a.Toggle then
			function state:Set(v, silent)
				state.On = v and true or false
				subLbl.Text = state.On and "On" or "Off"
				tween(subLbl, { TextColor3 = state.On and Theme.Text or Theme.SubText }, 0.2)
				tween(dot, { BackgroundColor3 = state.On and Theme.Accent or Theme.Stroke }, 0.2)
				if not silent and a.Callback then a.Callback(state.On) end
			end
			clickable(f, function() state:Set(not state.On) end, nil, ibox)
			if a.Default then state:Set(true) end
		else
			clickable(f, function() if a.Callback then a.Callback() end end, nil, ibox)
		end
		D.Actions[a.Name] = state
	end

	local function updateTiles()
		local players, maxP = #Players:GetPlayers(), Players.MaxPlayers or 0
		tPlayers:Set(maxP > 0 and (players .. " / " .. maxP) or tostring(players), nil, true)
		if maxP > 0 then tPlayers:Fill(players / maxP) end
		local ping = win.Ping or 0
		tPing:Set(string.format("%d ms", math.floor(ping + 0.5)), ping < 100 and GOOD or ping < 200 and WARN or BAD, true)
		local fps = win.Fps or 0
		tFps:Set(string.format("%d FPS", math.floor(fps + 0.5)), fps >= 55 and GOOD or fps >= 30 and WARN or BAD, true)
		tUp:Set(clock(workspace.DistributedGameTime), nil, true)
		sessionLbl.Text = clock(os.clock() - born)
		if D.KeyTile then D.KeyTile:Set(win.ToggleKey and win.ToggleKey.Name or "-", nil, true) end
	end

	local acc, accSec, accFr, accRot = 0, 0, 0, 0
	connect(RunService.Heartbeat, function(dt)
		acc += dt
		if acc >= 0.5 then
			acc = 0
			sample()
			if tab.Active and win.Visible then
				D.render()
				updateTiles()
			end
		end
		if tab.Active and win.Visible then
			accSec += dt
			accFr += dt
			accRot += dt
			if accRot >= (IS_TOUCH and 1 / 20 or 1 / 30) then
				ringG.Rotation = (ringG.Rotation + accRot * 110) % 360
				for _, g in ipairs(glows) do g.Rotation = (g.Rotation + accRot * 14) % 360 end
				accRot = 0
			end
			if accSec >= 1 then
				accSec = 0
				sessionLbl.Text = clock(os.clock() - born)
				tUp:Set(clock(workspace.DistributedGameTime), nil, true)
			end
			if accFr >= 60 then
				accFr = 0
				loadFriends()
			end
		end
	end)

	function D.intro()
		for i, sl in ipairs(slides) do
			local f, base = sl[1], sl[2]
			f.Position = base + UDim2.fromOffset(0, 12)
			task.delay((i - 1) * 0.04, function()
				if f.Parent then tween(f, { Position = base }, 0.4, Enum.EasingStyle.Quint) end
			end)
		end
	end
	connect(tab.Page:GetPropertyChangedSignal("Visible"), function()
		if tab.Page.Visible then D.intro() end
	end)

	function D.Refresh()
		loadFriends()
		D.render()
	end

	sample()
	sample()
	D.render()
	updateTiles()
	loadFriends()
	paintPills()
	D.intro()
	return tab
end

do
	local KP = NumberSequenceKeypoint.new
	local W, PAD, RADIUS, BADGE, BTN_H, BTN_GAP, LIP = 292, 14, 12, 28, 28, 8, 3
	local RED = Color3.fromRGB(226, 62, 72)

	local TYPES = {
		info = { Icon = "info", Name = "Info", Confirm = "OK" },
		question = { Icon = "chat", Name = "Question", Confirm = "Yes", Cancel = "No" },
		success = { Icon = "check", Name = "Success", Color = Color3.fromRGB(64, 196, 108), Confirm = "Done" },
		warning = { Icon = "warning", Name = "Warning", Color = Color3.fromRGB(242, 178, 44), Confirm = "Proceed" },
		danger = { Icon = "trash", Name = "Danger", Color = RED, Confirm = "Delete" },
		error = { Icon = "close", Name = "Error", Color = RED, Confirm = "OK" },
		["continue"] = { Icon = "play", Name = "Continue", Color = Color3.fromRGB(56, 189, 200), Confirm = "Continue" },
	}
	local ALIAS = { warn = "warning", destructive = "danger", fail = "error", proceed = "continue", confirm = "question" }

	local function onTone(c)
		local l = 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
		return l > 0.55 and Color3.fromRGB(12, 12, 12) or Color3.new(1, 1, 1)
	end

	local queue = {}

	local function present(o)
		Library._confirm = true
		closePopup()

		local rawKey = o.Type and string.lower(tostring(o.Type)) or nil
		if not rawKey then
			if o.Danger == true or (o.Danger == nil and (o.Icon == "close" or o.Icon == "trash")) then rawKey = "danger" else rawKey = "info" end
		end
		local key = ALIAS[rawKey] or rawKey
		local def = TYPES[key] or TYPES.info
		local tone = typeof(o.Color) == "Color3" and o.Color or def.Color
		if o.Themed == true then tone = nil end
		local danger = key == "danger" or key == "error"
		local BLACK, WHITE = Color3.new(0, 0, 0), Color3.new(1, 1, 1)

		local title = tostring(o.Title or def.Name)
		local body = tostring(o.Content or "")
		local textW = W - PAD * 2
		local textH = 0
		if body ~= "" then
			local okS, sz = pcall(function()
				return TextService:GetTextSize(body, 12, resolveFont(FONT), Vector2.new(textW, 10000))
			end)
			textH = (okS and sz) and (math.ceil(sz.Y) + 3) or (math.ceil(#body / 44) * 15 + 3)
		end

		local specs = {}
		if type(o.Buttons) == "table" and #o.Buttons > 0 then
			for _, b in ipairs(o.Buttons) do
				if type(b) == "table" then
					specs[#specs + 1] = { Text = tostring(b.Text or "OK"), Style = b.Style or "secondary", Callback = b.Callback, Keep = b.KeepOpen, Cancel = b.Cancel }
				end
			end
		else
			local showCancel = o.ShowCancel ~= false and o.CancelText ~= false
			if showCancel then
				specs[#specs + 1] = { Text = tostring(o.CancelText or def.Cancel or "Cancel"), Style = "secondary", Callback = o.OnCancel, Cancel = true }
			end
			specs[#specs + 1] = {
				Text = tostring(o.ConfirmText or def.Confirm), Style = danger and "danger" or "primary", Callback = o.Callback, Main = true,
			}
		end

		local wantsInput = o.Input ~= nil and o.Input ~= false
		local inputCfg = type(o.Input) == "table" and o.Input or {}

		local y = PAD + BADGE + 8
		local bodyY = y
		if textH > 0 then y += textH + 12 end
		local inputY = y
		if wantsInput then y += 28 + 10 end
		local btnY = y + (textH > 0 and 0 or 2)
		local H = btnY + BTN_H + PAD + LIP

		local n = #specs
		local widths, total = {}, 0
		for k, sp in ipairs(specs) do
			widths[k] = math.max(72, math.ceil(textWidth(sp.Text, 12, FONT_BOLD)) + 28)
			total += widths[k]
		end
		total += BTN_GAP * (n - 1)
		if total > textW then
			local each = (textW - BTN_GAP * (n - 1)) / n
			for k = 1, n do widths[k] = each end
			total = textW
		end

		local vp = viewport()
		local s = math.min(1, vp.X * 0.92 / W, vp.Y * 0.9 / (H + 24))

		local blocker = new("TextButton", {
			Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 1, ZIndex = 100, Parent = Gui,
		})
		local root = new("Frame", {
			Name = "Confirm", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(W, H), ZIndex = 101, Parent = Gui,
		})
		local rootScale = new("UIScale", { Scale = s * 0.94, Parent = root })

		local shadow = makeShadow(root, RADIUS, { Steps = 5, Step = 5, Alpha = 0.05, Offset = 10 })
		shadow:Set(false)

		local edgeCol = tone or Theme.Accent
		local lip = new("Frame", {
			Name = "Lip", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Card:Lerp(edgeCol, 0.22):Lerp(BLACK, 0.55),
			BackgroundTransparency = 1, ZIndex = 1, Parent = root,
		})
		corner(lip, RADIUS)
		local card = new("CanvasGroup", {
			Name = "Card", Size = UDim2.new(1, 0, 1, -LIP), Bg = "Card", GroupTransparency = 1, Active = true, ZIndex = 1, Parent = root,
		})
		corner(card, RADIUS)

		local wash = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = edgeCol, ZIndex = 1, Active = false, Parent = card })
		new("UIGradient", { Rotation = 35, Transparency = NumberSequence.new({ KP(0, 0.78), KP(0.55, 0.94), KP(1, 1) }), Parent = wash })
		local gloss = new("Frame", { Size = UDim2.new(1, 0, 0.45, 0), BackgroundColor3 = WHITE, ZIndex = 1, Active = false, Parent = card })
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ KP(0, 0.9), KP(1, 1) }), Parent = gloss })
		local shade = new("Frame", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0.5, 0),
			BackgroundColor3 = BLACK, ZIndex = 1, Active = false, Parent = card,
		})
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ KP(0, 1), KP(1, 0.78) }), Parent = shade })
		local hl = new("Frame", { Position = UDim2.fromOffset(RADIUS, 0), Size = UDim2.new(1, -RADIUS * 2, 0, 1), BackgroundColor3 = WHITE, ZIndex = 2, Active = false, Parent = card })
		new("UIGradient", { Transparency = NumberSequence.new({ KP(0, 1), KP(0.5, 0.5), KP(1, 1) }), Parent = hl })

		local tile, tIcon, tStroke = iconTile(card, o.Icon or def.Icon, BADGE, 16, { Position = UDim2.fromOffset(PAD, PAD), ZIndex = 3 }, tone ~= nil)
		if tone ~= nil then TileSet[tile] = nil end
		if tone then
			tile.BackgroundColor3 = Theme.Card:Lerp(tone, 0.2)
			tStroke.Color = tone:Lerp(Theme.Card, 0.55)
			tintIcon(tIcon, tone, 0.01)
		end

		local titleX = PAD + BADGE + 10
		local tsize = 14
		while tsize > 11 and textWidth(title, tsize, FONT_BOLD) > W - titleX - PAD - 2 do tsize -= 1 end
		new("TextLabel", {
			Text = title, Font = FONT_BOLD, TextSize = tsize, Fg = "Text", Position = UDim2.fromOffset(titleX, PAD),
			Size = UDim2.fromOffset(W - titleX - PAD, BADGE), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3, Parent = card,
		})

				if textH > 0 then
		new("TextLabel", {
		Text = body, TextSize = 12, Fg = "SubText", Position = UDim2.fromOffset(PAD, bodyY),
				Size = UDim2.fromOffset(textW, textH), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 3, Parent = card,
			})
		end

		local box
		if wantsInput then
			local field = new("Frame", {
				Position = UDim2.fromOffset(PAD, inputY), Size = UDim2.fromOffset(textW, 28), Bg = "Element", ZIndex = 3, Parent = card,
			})
			corner(field, 8)
			local fst = stroke(field)
			box = new("TextBox", {
				Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), Text = tostring(inputCfg.Default or ""),
				PlaceholderText = tostring(inputCfg.Placeholder or "Type here..."), Fg = "Text", Ph = "SubText", TextSize = 12,
				ClipsDescendants = true, ZIndex = 4, Parent = field,
			})
			box.Focused:Connect(function() tween(fst, { Color = Theme.Accent }, 0.15) end)
			box.FocusLost:Connect(function() tween(fst, { Color = Theme.Stroke }, 0.2) end)
		end

		local outline = new("Frame", { Name = "Outline", Size = UDim2.new(1, 0, 1, -LIP), ZIndex = 5, Active = false, Parent = root })
		corner(outline, RADIUS)
		local outStroke = stroke(outline)
		outStroke.Transparency = 1

		local closed, escCon = false, nil

		local function close(cb, withText)
			if closed then return end
			closed = true
			Library._confirm = nil
			if escCon then escCon:Disconnect() end
			blocker.Active = false
			card.Active = false
			tween(blocker, { BackgroundTransparency = 1 }, 0.2)
			tween(card, { GroupTransparency = 1 }, 0.16)
			tween(lip, { BackgroundTransparency = 1 }, 0.16)
			tween(outStroke, { Transparency = 1 }, 0.14)
			tween(rootScale, { Scale = s * 0.95 }, 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			shadow:Fade(false, 0.16)
			local text = box and box.Text or nil
			task.delay(0.24, function()
				pcall(function() blocker:Destroy() end)
				pcall(function() root:Destroy() end)
				prune()
				local nextO = table.remove(queue, 1)
				if nextO then present(nextO) end
			end)
			if cb then task.spawn(cb, withText and text or nil) end
		end

		local x = PAD + (textW - total)
		local cancelSpec, mainSpec
		for k, sp in ipairs(specs) do
			local w = widths[k]
			local style = sp.Style
			local btn, DP
			if style == "ghost" then
				btn = new("TextButton", {
					Position = UDim2.fromOffset(x, btnY), Size = UDim2.fromOffset(w, BTN_H), Font = FONT_BOLD, TextSize = 12,
					Text = sp.Text, TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3,
					BackgroundTransparency = 1, Fg = "SubText", Parent = card,
				})
				if not IS_TOUCH then
					btn.MouseEnter:Connect(function() tween(btn, { TextColor3 = Theme.Text }, 0.12) end)
					btn.MouseLeave:Connect(function() tween(btn, { TextColor3 = Theme.SubText }, 0.15) end)
				end
			else
				local gold = style == "primary" or style == "danger"
				local pTone = nil
				if style == "danger" then
					if o.Themed ~= true then pTone = RED end
				elseif style == "primary" then
					pTone = tone
				end
				DP = pill3D(card, {
					Name = "DialogPill", Position = UDim2.fromOffset(x, btnY), Size = UDim2.fromOffset(w, BTN_H), Lip = 3,
					Mix = gold and 1 or 0, Tone = pTone, ZIndex = 3,
				})
				local pl = new("TextLabel", {
					Text = sp.Text, Font = FONT_BOLD, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center,
					TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.fromScale(1, 1), Parent = DP.Content,
				})
				DP:BindLabel(pl)
				btn = new("TextButton", {
					Position = UDim2.fromOffset(x, btnY), Size = UDim2.fromOffset(w, BTN_H), ZIndex = 4, Parent = card,
				})
				DP:Attach(btn, true)
			end
			onClick(btn, function()
				if DP then DP:Flash() end
				if sp.Keep then
					if sp.Callback then task.spawn(sp.Callback, box and box.Text or nil) end
				else
					close(sp.Callback, sp.Main == true)
				end
			end, true)
			if sp.Cancel and not cancelSpec then cancelSpec = sp end
			if sp.Main and not mainSpec then mainSpec = sp end
			x += w + BTN_GAP
		end

		escCon = UserInputService.InputBegan:Connect(function(i)
			if closed then return end
			if not root.Parent then
				escCon:Disconnect()
				return
			end
			local kc = i.KeyCode
			if kc == Enum.KeyCode.Escape then
				close(cancelSpec and cancelSpec.Callback or o.OnCancel)
			elseif (kc == Enum.KeyCode.Return or kc == Enum.KeyCode.KeypadEnter) and mainSpec and (wantsInput or not danger) then
				if wantsInput or not UserInputService:GetFocusedTextBox() then close(mainSpec.Callback, true) end
			end
		end)

		onClick(blocker, function()
			if o.Dismissable == false then return end
			close(cancelSpec and cancelSpec.Callback or o.OnCancel)
		end)

		tween(blocker, { BackgroundTransparency = 0.55 }, 0.25)
		tween(rootScale, { Scale = s }, 0.32, Enum.EasingStyle.Quint)
		tween(card, { GroupTransparency = 0 }, 0.2)
		tween(lip, { BackgroundTransparency = 0 }, 0.2)
		tween(outStroke, { Transparency = 0 }, 0.25)
		shadow:Fade(true, 0.4)
		FX.pop(tile, 0.6, 0.55)

		if box and inputCfg.Focus ~= false and not IS_TOUCH then
			task.delay(0.3, function()
				if not closed and box.Parent then box:CaptureFocus() end
			end)
		end

		local handle = {}
		function handle:Close() close(o.OnCancel) end
		return handle
	end

	function Library:Confirm(o)
		o = o or {}
		if Library._confirm then
			queue[#queue + 1] = o
			return
		end
		return present(o)
	end
end

function Window:RequestClose()
	if not Library.Prefs.ConfirmClose then
		Library:Unload()
		return
	end
	Library:Confirm({
		Type = "danger",
		Themed = true,
		Title = "Close UI?",
		Content = "Are you sure you want to close the UI? Press " .. self.ToggleKey.Name .. " to hide it instead.",
		ConfirmText = "Close UI",
		CancelText = "Cancel",
		Icon = "close",
		Callback = function() Library:Unload() end,
	})
end

function Window:Destroy() Library:Unload() end

function Window:_clearBackground()
	if self._bgLayer then
		pcall(function() self._bgLayer:Destroy() end)
		self._bgLayer = nil
	end
	local dead = {}
	for _, tw in ipairs(self._bgTweens or {}) do
		dead[tw] = true
		pcall(function() tw:Cancel() end)
	end
	for i = #self._loops, 1, -1 do
		if dead[self._loops[i]] then table.remove(self._loops, i) end
	end
	self._bgTweens, self._bgItems = {}, {}
end

function Window:_bgTrack(tw)
	self._bgTweens[#self._bgTweens + 1] = tw
	self._loops[#self._loops + 1] = tw
	if not self.Visible or self.Minimized then pcall(function() tw:Pause() end) end
	return tw
end

function Window:_bgLoop(obj, props, time, style, dir, reverses)
	time = time / (Library.Background.Speed or 1)
	local tw = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Sine, dir or Enum.EasingDirection.InOut, -1, reverses ~= false), props)
	tw:Play()
	return self:_bgTrack(tw)
end

function Window:_bgDrop(tw)
	for i = #self._loops, 1, -1 do
		if self._loops[i] == tw then table.remove(self._loops, i) break end
	end
	for i = #self._bgTweens, 1, -1 do
		if self._bgTweens[i] == tw then table.remove(self._bgTweens, i) break end
	end
end

function Window:_bgFlow(obj, from, to, dur, phase)
	dur = dur / (Library.Background.Speed or 1)
	phase = phase or 0
	local function loop()
		if not obj.Parent then return end
		obj.Position = from
		local tw = TweenService:Create(obj, TweenInfo.new(dur, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Position = to })
		tw:Play()
		self:_bgTrack(tw)
	end
	if phase <= 0.01 then
		loop()
		return
	end
	obj.Position = from:Lerp(to, phase)
	local first = TweenService:Create(obj, TweenInfo.new(dur * (1 - phase), Enum.EasingStyle.Linear), { Position = to })
	first:Play()
	self:_bgTrack(first)
	first.Completed:Connect(function(state)
		self:_bgDrop(first)
		if state == Enum.PlaybackState.Completed then loop() end
	end)
end

function Window:_bgAdd(inst, prop, base, col)
	local it = { inst = inst, prop = prop, base = base, col = col }
	self._bgItems[#self._bgItems + 1] = it
	inst[prop] = 1 - math.clamp(base * (Library.Background.Intensity or 1), 0, 1)
	if col then
		local cp
		if prop == "ImageTransparency" then cp = "ImageColor3"
		elseif prop == "TextTransparency" then cp = "TextColor3"
		elseif inst:IsA("UIStroke") then cp = "Color"
		else cp = "BackgroundColor3" end
		it.colorProp = cp
		inst[cp] = col()
	end
	return it
end

function Window:_bgIntensity()
	local k = Library.Background.Intensity or 1
	for _, it in ipairs(self._bgItems or {}) do
		if it.inst.Parent then
			it.inst[it.prop] = 1 - math.clamp(it.base * k, 0, 1)
		end
	end
end

function Window:_bgRecolor()
	for _, it in ipairs(self._bgItems or {}) do
		if it.col and it.inst.Parent then
			pcall(function() it.inst[it.colorProp] = it.col() end)
		end
	end
end

do
local function bgAcc() return Library.Background.Color or Theme.Accent end

function Window:_applyBackground()
	if not self.Body then return end
	self:_clearBackground()
	if Library.Background.Name ~= "Aurora" then return end
	local layer = new("Frame", { Name = "Backdrop", Size = UDim2.fromScale(1, 1), ClipsDescendants = true, ZIndex = 0, Active = false, Parent = self.Canvas or self.Body })
	self._bgLayer = layer
	local glow = FX.Assets.glow
	local function blob(w, h, x0, y0, x1, y1, base, col, time)
		local b
		if glow then
			b = new("ImageLabel", { Image = glow, ScaleType = Enum.ScaleType.Stretch })
		else
			b = new("Frame")
			round(b)
		end
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Size = UDim2.fromOffset(w, h)
		b.Position = UDim2.fromScale(x0, y0)
		b.ZIndex = 0
		b.Parent = layer
		self:_bgAdd(b, glow and "ImageTransparency" or "BackgroundTransparency", base, col)
		self:_bgLoop(b, { Position = UDim2.fromScale(x1, y1) }, time)
	end
	local function teal() return bgAcc():Lerp(Color3.fromRGB(40, 200, 190), 0.55) end
	local function lime() return bgAcc():Lerp(Color3.fromRGB(190, 255, 90), 0.4) end
	local function acc() return bgAcc() end
	blob(460, 320, 0.30, 0.15, 0.55, 0.40, 0.34, acc, 9)
	blob(400, 300, 0.85, 0.90, 0.60, 0.62, 0.30, teal, 12)
	blob(320, 240, 0.65, 0.05, 0.92, 0.30, 0.26, lime, 15)
end
end

function Library:SetBackground(name)
	if not table.find(Library.BackgroundList, name) then return end
	Library.Background.Name = name
	for _, w in ipairs(Library.Windows) do
		if w._applyBackground then pcall(w._applyBackground, w) end
	end
end

function Library:_rebuildBackground()
	Library._bgTok = (Library._bgTok or 0) + 1
	local my = Library._bgTok
	task.delay(0.3, function()
		if my ~= Library._bgTok then return end
		for _, w in ipairs(Library.Windows) do
			if w._applyBackground then pcall(w._applyBackground, w) end
		end
	end)
end

function Library:SetBackgroundSpeed(v)
	Library.Background.Speed = math.clamp(tonumber(v) or 1, 0.25, 4)
	Library:_rebuildBackground()
end

function Library:SetBackgroundColor(c)
	Library.Background.Color = typeof(c) == "Color3" and c or nil
	for _, w in ipairs(Library.Windows) do
		if w._bgRecolor then pcall(w._bgRecolor, w) end
	end
end

function Library:SetBackgroundIntensity(v)
	Library.Background.Intensity = math.clamp(tonumber(v) or 1, 0, 3)
	for _, w in ipairs(Library.Windows) do
		if w._bgIntensity then pcall(w._bgIntensity, w) end
	end
end

function Library:CreateWindow(opts)
	opts = opts or {}
	local self = setmetatable({
		Tabs = {}, GroupLabels = {}, TabOrder = 0, Visible = true, Minimized = false, Maximized = false,
		Index = {}, SearchOpen = false, SearchResults = {}, _srRows = {}, _srConns = {}, _srTok = 0, _sel = 1, _lastQ = "", _loops = {},
		ToggleKey = opts.ToggleKey or Enum.KeyCode.J, Searching = false, Fps = 60, Ping = 0,
	}, Window)
	Library.ConfigFolder = ROOT .. "/" .. (opts.ConfigFolder or "Default")
	ensureFolder(ROOT)
	ensureFolder(Library.ConfigFolder)

	local Main = new("Frame", {
		Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(Win.W, Win.H), Parent = Gui,
	})
	ScaleObj = new("UIScale", { Scale = fitScale(), Parent = Main })
	MainFrame = Main
	self.Main = Main

	self.Shadow = makeShadow(Main, 12)

	local Canvas = new("CanvasGroup", {
		Name = "Canvas", Size = UDim2.fromScale(1, 1), Bg = "Background", BackgroundTransparency = Library.Transparency, Parent = Main,
	})
	corner(Canvas, 12)
	TransFrames[#TransFrames + 1] = Canvas
	self.Canvas = Canvas

	local Outline = new("Frame", { Name = "Outline", Size = UDim2.fromScale(1, 1), ZIndex = 20, Active = false, Parent = Main })
	corner(Outline, 12)
	self.OutlineStroke = stroke(Outline)

	local Body = new("Frame", { Name = "Body", Position = UDim2.fromOffset(0, HEADER_H + 1), Size = UDim2.new(1, 0, 1, -(HEADER_H + 1)), Parent = Canvas })
	self.Body = Body
	self._bgItems, self._bgTweens = {}, {}
	Hooks[#Hooks + 1] = function() self:_bgRecolor() end
	self:_applyBackground()

	local Header = new("Frame", {
		Position = UDim2.fromOffset(SIDEBAR_W + SIDE_GAP * 2, 0), Size = UDim2.new(1, -(SIDEBAR_W + SIDE_GAP * 2), 0, HEADER_H),
		BackgroundTransparency = 1, Parent = Canvas,
	})

	local TitleBlock = new("Frame", {
		Position = UDim2.fromOffset(TITLE_X, 0), Size = UDim2.new(1, -(TITLE_X + CTRL_W + 20), 1, 0), ClipsDescendants = true, Parent = Header,
	})
	self.TitleBlock = TitleBlock
	self.TitleLabel = new("TextLabel", {
		Text = opts.Title or "NexoUI", Font = FONT_BOLD, TextSize = 15, Fg = "Text", Size = UDim2.fromScale(1, 1),
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = TitleBlock,
	})

	local ctrls = new("Frame", {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 0), Size = UDim2.fromOffset(CTRL_W, HEADER_H), ZIndex = 30, Parent = Main,
	})
	self.Ctrls = ctrls
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 0), SortOrder = Enum.SortOrder.LayoutOrder, Parent = ctrls,
	})

	self.StatsLabel = new("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -(CTRL_W + 20), 0.5, 0), Size = UDim2.fromOffset(118, 14),
		TextXAlignment = Enum.TextXAlignment.Right, TextSize = 11, Fg = "SubText", Visible = false, Parent = Header,
	})

	local function ctrl(order, iconName, hoverColor, fn)
		local slot = new("Frame", { Size = UDim2.fromOffset(CTRL_SLOT, HEADER_H), LayoutOrder = order, Parent = ctrls })
		local b = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(CTRL_BTN, CTRL_BTN), Parent = slot,
		})
		local bsc = new("UIScale", { Parent = b })
		local ic
		if iconName then
			ic = makeIcon(b, iconName, 20, "SubText", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
		else
			ic = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(16, 2), Bg = "SubText", Parent = b })
			round(ic)
		end
		local function tint(color, t)
			if ic:IsA("ImageLabel") then tintIcon(ic, color, t) else tween(ic, { BackgroundColor3 = color }, t) end
		end
		corner(b, 10)
		b.BackgroundTransparency = 1
		b.BackgroundColor3 = Theme.Hover
		local hit = hitZone(slot, { Size = UDim2.fromScale(1, 1) })
		onHover(hit,
			function()
				tween(bsc, { Scale = 1.1 }, 0.12, Enum.EasingStyle.Quad)
				tween(b, { BackgroundTransparency = 0, BackgroundColor3 = iconName == "close" and Color3.fromRGB(70, 22, 28) or Theme.Hover }, 0.14)
				tint(hoverColor or Theme.Text, 0.15)
				if iconName == "close" then tween(ic, { Rotation = 90 }, 0.35, Enum.EasingStyle.Back) end
			end,
			function()
				tween(bsc, { Scale = 1 }, 0.2)
				tween(b, { BackgroundTransparency = 1 }, 0.2)
				tint(Theme.SubText, 0.2)
				if iconName == "close" then tween(ic, { Rotation = 0 }, 0.35, Enum.EasingStyle.Back) end
			end)
		connect(hit.MouseButton1Down, function() tween(bsc, { Scale = 0.9 }, 0.06) end)
		connect(hit.MouseButton1Up, function() tween(bsc, { Scale = 1 }, 0.25, Enum.EasingStyle.Back) end)
		onClick(hit, function(pos)
			local s = math.max(getScale(), 0.05)
			local c = Vector2.new(ic.AbsolutePosition.X + ic.AbsoluteSize.X / 2, ic.AbsolutePosition.Y + ic.AbsoluteSize.Y / 2)
			fn()
		end, true)
		return slot
	end
	ctrl(0, "settings", nil, function()
		if self.SettingsTab then self:_goto({ Tab = self.SettingsTab }) end
	end)
	ctrl(1, nil, nil, function()
		self:Toggle(false)
		if not self._pillSync then
			Library:Notify({ Title = "UI hidden", Content = "Press " .. self.ToggleKey.Name .. " to open it again.", Icon = "info" })
		end
	end)
	ctrl(2, "maximize", nil, function() self:SetMaximized(not self.Maximized) end)
	ctrl(3, "close", Color3.fromRGB(220, 50, 60), function() self:RequestClose() end)
	draggable(Header, Main, nil, {
		deadRight = CTRL_W + 14,
		canDrag = function() return not self.Maximized and not Library.Prefs.LockWindow end,
	})

	new("Frame", { Position = UDim2.fromOffset(SIDEBAR_W + SIDE_GAP * 2, -1), Size = UDim2.new(1, -(SIDEBAR_W + SIDE_GAP * 2), 0, 1), Bg = "Stroke", ZIndex = 2, Parent = Body })

	local SideWrap = new("Frame", { Position = UDim2.fromOffset(SIDE_GAP, SIDE_GAP), Size = UDim2.new(0, SIDEBAR_W, 1, -SIDE_GAP * 2), ZIndex = 2, Parent = Canvas })
	makeShadow(SideWrap, 14, { Steps = 3, Step = 3, Alpha = 0.08, Offset = 3 })
	local Sidebar = new("Frame", { Size = UDim2.fromScale(1, 1), Bg = "Sidebar", BackgroundTransparency = Library.Transparency, ClipsDescendants = true, Parent = SideWrap })
	TransFrames[#TransFrames + 1] = Sidebar
	corner(Sidebar, 14)
	stroke(Sidebar)
	gradient(Sidebar, 200)
	topLight(Sidebar, { Y = 1, Inset = 18 })
	self.SideWrap = SideWrap

	local LOGO_H = 62
	local logoBlock = new("Frame", { Name = "LogoBlock", Size = UDim2.new(1, 0, 0, LOGO_H), ZIndex = 3, Parent = Sidebar })
	FX.Orb(logoBlock, 44, UDim2.fromOffset(34, 31), 2, 36)
	local titleRow = new("Frame", { Position = UDim2.fromOffset(66, 14), Size = UDim2.fromOffset(0, 18), AutomaticSize = AutoX, Parent = logoBlock })
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Parent = titleRow })
	new("TextLabel", { Text = opts.Name or opts.Title or "NexoUI", Font = FONT_BOLD, TextSize = 15, Fg = "Text", Size = UDim2.fromOffset(0, 18), AutomaticSize = AutoX, LayoutOrder = 1, Parent = titleRow })
	if opts.Version then
		local vp = new("TextLabel", {
			Text = opts.Version, Font = FONT_BOLD, TextSize = 9, Bg = "Hover", Fg = "SubText", Size = UDim2.fromOffset(0, 14),
			AutomaticSize = AutoX, TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = 2, Parent = titleRow,
		})
		corner(vp, 7)
		padding(vp, 6, 0, 6, 0)
	end
	new("TextLabel", {
		Text = opts.Subtitle or "", TextSize = 10, Fg = "SubText", Position = UDim2.fromOffset(66, 34),
		Size = UDim2.new(1, -74, 0, 13), TextTruncate = Enum.TextTruncate.AtEnd, Parent = logoBlock,
	})
	draggable(logoBlock, Main, nil, { canDrag = function() return not self.Maximized and not Library.Prefs.LockWindow end })

	local SEARCH_H = 34
	local searchHit, searchHitZone = hitZone(Sidebar, {
		Position = UDim2.fromOffset(0, LOGO_H - 2), Size = UDim2.new(1, 0, 0, SEARCH_H + 10), ZIndex = 49,
	})
	local search = new("Frame", { Position = UDim2.fromOffset(8, LOGO_H + 2), Size = UDim2.new(1, -16, 0, SEARCH_H), Bg = "Element", ZIndex = 50, Parent = Sidebar })
	corner(search, 11)
	local sst = stroke(search)
	gradient(search, 200)
	topLight(search, { Y = 1, Inset = 14 })
	local searchIcon = makeIcon(search, "search", 16, "SubText", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), ZIndex = 51 })
	local sbox = new("TextBox", { Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -(34 + (UserInputService.TouchEnabled and 32 or 50)), 1, 0), PlaceholderText = "Search...", Text = "", Fg = "Text", Ph = "SubText", TextSize = 13, ClipsDescendants = true, ZIndex = 52, Parent = search })
	self.SearchBox = sbox
	local kbdBadge
	if not UserInputService.TouchEnabled then
		kbdBadge = new("TextLabel", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(0, 18), AutomaticSize = AutoX, Bg = "Hover", Text = "Ctrl K", TextSize = 9, Fg = "SubText", TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 51, Parent = search })
		corner(kbdBadge, 4)
		padding(kbdBadge, 5, 0, 5, 0)
	end
	onHover(searchHit,
		function() if not sbox:IsFocused() then tween(sst, { Color = Theme.SubText }, 0.14) tween(search, { BackgroundColor3 = Theme.Hover }, 0.14) end end,
		function() if not sbox:IsFocused() then tween(sst, { Color = Theme.Stroke }, 0.2) end tween(search, { BackgroundColor3 = Theme.Element }, 0.2) end)
	onClick(searchHit, function() sbox:CaptureFocus() end, true)
	local clearBtn = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(24, 24), Bg = "Hover", Visible = false, ZIndex = 53, Parent = search })
	round(clearBtn)
	makeIcon(clearBtn, "close", 11, "SubText", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 54 })
	local clearHit = hitZone(clearBtn, { ZIndex = 56 })
	onHover(clearHit,
		function() tween(clearBtn, { BackgroundColor3 = Theme.Accent }, 0.12) end,
		function() tween(clearBtn, { BackgroundColor3 = Theme.Hover }, 0.18) end)
	onClick(clearHit, function()
		self:ClearSearch()
	end, true)
	connect(sbox.Focused, function()
		tween(sst, { Color = Theme.Accent }, 0.2)
		FX.pop(searchIcon, 1.4, 0.5)
	end)
	connect(sbox.FocusLost, function(enter)
		tween(sst, { Color = Theme.Stroke }, 0.2)
		if enter then
			self:_flushFilter()
			local r = self.SearchResults[self._sel] or self.SearchResults[1]
			if r then self:_goto(r) end
		end
	end)
	connect(sbox:GetPropertyChangedSignal("Text"), function()
		local has = sbox.Text ~= ""
		if clearBtn.Visible ~= has then
			clearBtn.Visible = has
			if has then FX.pop(clearBtn, 0.6, 0.35) end
		end
		if kbdBadge then kbdBadge.Visible = not has end
		self:_queueFilter(sbox.Text)
	end)

	local dcfg = FX.DiscordCfg(opts)
	self.DiscordCfg = dcfg
	local hasDisc = dcfg ~= nil
	self._discExtra = hasDisc and 38 or 0
	self.TabClip = new("Frame", {
		Name = "TabClip", Position = UDim2.fromOffset(0, TABCLIP_Y), Size = UDim2.new(1, 0, 1, -(TABCLIP_Y + 60 + self._discExtra)), ClipsDescendants = true, Parent = Sidebar,
	})
	self.TabList = new("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(),
		AutomaticCanvasSize = AutoY, ScrollBarThickness = 2, Sb = "Stroke", Parent = self.TabClip,
	})
	padding(self.TabList, 8, 2, 8, 6)
	listLayout(self.TabList, 3)

	self.UserCard = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -8), Size = UDim2.new(1, -16, 0, 44), Bg = "Element", ZIndex = 5, Parent = Sidebar })
	corner(self.UserCard, 11)
	stroke(self.UserCard)
	gradient(self.UserCard, 200)
	topLight(self.UserCard, { Y = 1, Inset = 14 })
	local av = new("ImageLabel", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.fromOffset(28, 28), Bg = "Hover", Parent = self.UserCard })
	corner(av, 14)
	task.spawn(function()
		local ok, img = pcall(function()
			return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok and av.Parent then av.Image = img end
	end)
	new("TextLabel", { Text = LocalPlayer.DisplayName, Font = FONT_BOLD, TextSize = 12, Fg = "Text", Position = UDim2.fromOffset(44, 6), Size = UDim2.new(1, -86, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd, Parent = self.UserCard })
	new("TextLabel", { Text = "@" .. LocalPlayer.Name, TextSize = 10, Fg = "SubText", Position = UDim2.fromOffset(44, 22), Size = UDim2.new(1, -86, 0, 14), TextTruncate = Enum.TextTruncate.AtEnd, Parent = self.UserCard })
	local goBtn = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(26, 26), Bg = "Hover", ZIndex = 6, Parent = self.UserCard })
	round(goBtn)
	local goStk = stroke(goBtn)
	local goIcon = makeIcon(goBtn, "chevron", 12, "SubText", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Rotation = -90, ZIndex = 7 })
	local goHit = hitZone(self.UserCard, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(36, 40), ZIndex = 8 })
	onHover(goHit,
		function()
			tween(goBtn, { BackgroundColor3 = Theme.Stroke }, 0.12)
			tween(goIcon, { Position = UDim2.new(0.5, 2, 0.5, 0) }, 0.15, Enum.EasingStyle.Quint)
			tintIcon(goIcon, Theme.Text, 0.12)
		end,
		function()
			tween(goBtn, { BackgroundColor3 = Theme.Hover }, 0.18)
			tween(goIcon, { Position = UDim2.fromScale(0.5, 0.5) }, 0.2, Enum.EasingStyle.Quint)
			tintIcon(goIcon, Theme.SubText, 0.18)
		end)
	onClick(goHit, function()
		if self.SettingsTab then self:_goto({ Tab = self.SettingsTab }) end
	end, true)

	if hasDisc then
		local DP = pill3D(Sidebar, {
			Name = "DiscordButton", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -58),
			Size = UDim2.new(1, -16, 0, 35), Lip = 3, Mix = 1, Tone = (typeof(dcfg.Color) == "Color3") and dcfg.Color or Color3.fromRGB(88, 101, 242), ZIndex = 5,
		})
		local dbtn = DP.Host
		self.DiscordBtn = dbtn
		local dic = makeIcon(DP.Content, "chat", 14, nil, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0) })
		DP:BindIcon(dic)
		DP:BindLabel(new("TextLabel", {
			Text = dcfg.Title or "Join the Discord", Font = FONT_BOLD, TextSize = 12,
			Position = UDim2.fromOffset(36, 0), Size = UDim2.new(1, -44, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = DP.Content,
		}))
		local dhit = hitZone(dbtn, { ZIndex = 7 })
		DP:Attach(dhit)
		onClick(dhit, function(pos)
			DP:Flash()
			local clip = setclipboard or toclipboard or (syn and syn.write_clipboard)
			local ok = clip and pcall(clip, dcfg.Invite) or false
			Library:Notify({ Title = "Discord", Content = ok and "Invite copied to clipboard." or "Your executor has no clipboard.", Icon = "chat" })
		end)
	end

	self.UserShown = opts.Profile ~= false
	if not self.UserShown then self:SetUserVisible(false) end

	self.Content = new("Frame", { Position = UDim2.fromOffset(SIDEBAR_W + SIDE_GAP * 2, 0), Size = UDim2.new(1, -(SIDEBAR_W + SIDE_GAP * 2), 1, 0), ClipsDescendants = true, Parent = Body })

	self.SearchPage = new("CanvasGroup", {
		Name = "SearchPage", AnchorPoint = Vector2.new(0.5, 0.5), Position = PAGE_REST, Size = UDim2.fromScale(1, 1),
		Visible = false, GroupTransparency = 1, ZIndex = 5, Parent = self.Content,
	})
	self.SearchScroll = new("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(), AutomaticCanvasSize = AutoY,
		ScrollBarThickness = 3, ScrollingDirection = Enum.ScrollingDirection.Y, Sb = "Stroke", Parent = self.SearchPage,
	})
	padding(self.SearchScroll, 10, 10, 12, 10)
	listLayout(self.SearchScroll, 6)
	local sHead = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = 0, Parent = self.SearchScroll })
	listLayout(sHead, 2)
	new("TextLabel", { Text = "Search", Font = FONT_BOLD, TextSize = 20, Fg = "Text", Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 1, Parent = sHead })
	self.SearchInfo = new("TextLabel", { Text = "", TextSize = 12, Fg = "SubText", Size = UDim2.new(1, 0, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 2, Parent = sHead })

	if opts.ToggleButton ~= false then
		local PH, THK, MARGIN = 38, 4, 16
		local KP = NumberSequenceKeypoint.new
		local BLACK, WHITE = Color3.new(0, 0, 0), Color3.new(1, 1, 1)
		local ttl = tostring(opts.Title or "NexoUI")
		local keyW = IS_TOUCH and 0 or (math.ceil(textWidth(self.ToggleKey.Name, 10, FONT_BOLD)) + 14)
		local PW = math.clamp(math.ceil(textWidth(ttl, 12, FONT_BOLD)) + 82 + (keyW > 0 and keyW + 8 or 0), 176, 290)
		local PHT = PH + THK
		local HW, HH = PW + MARGIN * 2, PHT + MARGIN * 2
		local CAP = PH / 2

		local holder = new("Frame", {
			Name = "ToggleButton", AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, 8 + HH / 2),
			Size = UDim2.fromOffset(HW, HH), Visible = not self.Visible, Parent = Gui,
		})
		local shAnchor = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(PW, PHT), Parent = holder,
		})
		local shScale = new("UIScale", { Parent = shAnchor })
		local sh = makeShadow(shAnchor, CAP, { Steps = 5, Step = 2, Alpha = 0.04, Offset = 4 })
		local stage = new("CanvasGroup", { Size = UDim2.fromScale(1, 1), Parent = holder })
		local stScale = new("UIScale", { Parent = stage })

		local glow = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(PW + 8, PHT + 8), Bg = "Accent", BackgroundTransparency = 0.93, ZIndex = 1, Parent = stage,
		})
		corner(glow, CAP + 4)

		local root = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(PW, PHT), ZIndex = 2, Parent = stage,
		})

		local function shade(a) return Theme.Accent:Lerp(BLACK, a) end
		local base = new("Frame", {
			Position = UDim2.fromOffset(0, THK), Size = UDim2.new(1, 0, 0, PH), BackgroundColor3 = shade(0.5), ZIndex = 2, Parent = root,
		})
		corner(base, CAP)

		local face = new("Frame", { Size = UDim2.new(1, 0, 0, PH), Bg = "Card", ZIndex = 3, Parent = root })
		corner(face, CAP)
		stroke(face)
		local faceGrad = gradient(face, 222)

		Hooks[#Hooks + 1] = function(instant)
			tween(base, { BackgroundColor3 = shade(0.5) }, instant and 0 or 0.35)
		end

		local badge, crown = FX.Orb(face, 34, UDim2.new(0, 23, 0.5, -1), 4, 26)

		local textW = -(52 + (keyW > 0 and keyW + 18 or 14))
		new("TextLabel", {
			Text = ttl, Font = FONT_BOLD, TextSize = 12, Fg = "Text", Position = UDim2.fromOffset(52, 5),
			Size = UDim2.new(1, textW, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4, Parent = face,
		})
		new("TextLabel", {
			Text = IS_TOUCH and "Tap to open" or "Click to open", TextSize = 10, Fg = "SubText", Position = UDim2.fromOffset(52, 21),
			Size = UDim2.new(1, textW, 0, 12), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4, Parent = face,
		})
		if keyW > 0 then
			local cap = new("Frame", {
				AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(keyW, 20), Bg = "Element", ZIndex = 4, Parent = face,
			})
			corner(cap, 6)
			stroke(cap)
			new("TextLabel", {
				Text = self.ToggleKey.Name, Font = FONT_BOLD, TextSize = 10, Fg = "SubText",
				TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), ZIndex = 5, Parent = cap,
			})
		end

		local shine = new("Frame", {
			Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0.82, Active = false, ZIndex = 7, Parent = face,
		})
		corner(shine, CAP)
		local shineGrad = new("UIGradient", {
			Transparency = NumberSequence.new({ KP(0, 1), KP(0.42, 1), KP(0.5, 0), KP(0.58, 1), KP(1, 1) }),
			Rotation = 18, Offset = Vector2.new(-1, 0), Parent = shine,
		})

		local loops = {
			TweenService:Create(shineGrad, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, -1, false, 2.6), { Offset = Vector2.new(1, 0) }),
		}
		local function runLoops(on)
			for _, tw in ipairs(loops) do
				pcall(function()
					if on then tw:Play() else tw:Pause() end
				end)
			end
		end
		runLoops(not self.Visible)

		local hov, pressed = false, false
		local function settle()
			local y = pressed and (THK - 1) or (hov and -2 or 0)
			tween(face, { Position = UDim2.fromOffset(0, y) }, pressed and 0.07 or 0.2, pressed and Enum.EasingStyle.Quad or Enum.EasingStyle.Back)
			tween(faceGrad, { Rotation = hov and 205 or 222 }, 0.25)
		end

		local appearTok = 0
		local function sync(open, instant)
			appearTok += 1
			local my = appearTok
			if open then
				runLoops(false)
				if instant then
					holder.Visible = false
					return
				end
				tween(stage, { GroupTransparency = 1 }, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				tween(stScale, { Scale = 0.6 }, 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
				tween(shScale, { Scale = 0.6 }, 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
				tween(stage, { Position = UDim2.fromOffset(0, -18) }, 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
				sh:Fade(false, 0.18)
				task.delay(0.25, function()
					if appearTok == my then
						holder.Visible = false
						stage.Position = UDim2.new()
					end
				end)
				return
			end
			holder.Visible = true
			hov, pressed = false, false
			face.Position = UDim2.new()
			runLoops(true)
			if instant then
				stage.GroupTransparency, stScale.Scale, shScale.Scale = 0, 1, 1
				stage.Position = UDim2.new()
				sh:Set(true)
				return
			end
			stage.GroupTransparency = 1
			stScale.Scale, shScale.Scale = 0.5, 0.5
			stage.Position = UDim2.fromOffset(0, -40)
			sh:Set(false)
			tween(stage, { GroupTransparency = 0 }, 0.28, Enum.EasingStyle.Quad)
			tween(stage, { Position = UDim2.new() }, 0.6, Enum.EasingStyle.Back)
			tween(stScale, { Scale = 1 }, 0.55, Enum.EasingStyle.Back)
			tween(shScale, { Scale = 1 }, 0.55, Enum.EasingStyle.Back)
			sh:Fade(true, 0.5)
			crown.Rotation = -180
			tween(crown, { Rotation = 0 }, 0.6, Enum.EasingStyle.Back)
		end
		sync(self.Visible, true)
		self._pillSync = function(open) sync(open) end

		local hit = hitZone(holder, {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(PW, PHT), ZIndex = 6,
		})
		onHover(hit,
			function() hov = true settle() end,
			function() hov = false settle() end)
		connect(hit.MouseButton1Down, function()
			pressed = true
			settle()
		end)
		connect(hit.MouseButton1Up, function()
			pressed = false
			settle()
		end)
		connect(hit.MouseLeave, function()
			if pressed then
				pressed = false
				settle()
			end
		end)
		draggable(hit, holder, function()
			pressed = false
			settle()
			tween(crown, { Rotation = 360 }, 0.5, Enum.EasingStyle.Quint)
			task.delay(0.55, function()
				if crown.Parent then crown.Rotation = 0 end
			end)
			if self.Minimized then self:SetMinimized(false) end
			self:Toggle(true)
		end)
	end

	connect(UserInputService.InputBegan, function(i, gp)
		if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
		if Library.Listening then return end
		if i.KeyCode == Enum.KeyCode.K and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
			if not self.Visible then self:Toggle(true) end
			if self.Minimized then self:SetMinimized(false) end
			task.defer(function()
				sbox:CaptureFocus()
				task.wait()
				sbox.Text = ""
			end)
			return
		end
		if sbox:IsFocused() then
			local kc = i.KeyCode
			if kc == Enum.KeyCode.Down then
				self:_moveSel(1)
			elseif kc == Enum.KeyCode.Up then
				self:_moveSel(-1)
			elseif kc == Enum.KeyCode.Escape then
				self:ClearSearch()
				sbox:ReleaseFocus()
			end
			return
		end
		if not gp and i.KeyCode == self.ToggleKey then self:Toggle() end
	end)

	local cam = workspace.CurrentCamera
	if cam then
		local rtok = 0
		local function rescale()
			rtok += 1
			local my = rtok
			task.delay(0.35, function()
				if my ~= rtok or not Main.Parent or not self.Visible then return end
				if UserInputService:GetFocusedTextBox() then return end
				local goal = self.Maximized and maxScale() or fitScale()
				if math.abs(ScaleObj.Scale - goal) > 0.004 then
					tween(ScaleObj, { Scale = goal }, 0.25, Enum.EasingStyle.Quint)
				end
			end)
		end
		connect(cam:GetPropertyChangedSignal("ViewportSize"), rescale)
		connect(UserInputService.TextBoxFocusReleased, rescale)
	end

	local acc, frames = 0, 0
	connect(RunService.Heartbeat, function(dt)
		acc += dt
		frames += 1
		if acc >= 0.5 then
			self.Fps = frames / acc
			acc, frames = 0, 0
			local ok, ping = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
			self.Ping = ok and ping or 0
			if self.ShowFPS or self.ShowPing then self:_statsRefresh() end
		end
	end)

	self:_initLayout()
	self:_initResize()
	self:_initFade()
	self:_initLight()

	Canvas.GroupTransparency = 1
	tween(Canvas, { GroupTransparency = 0 }, 0.3, Enum.EasingStyle.Quad)

	table.insert(Library.Windows, self)
	return self
end

do
	local KP = NumberSequenceKeypoint.new
	local STEP = IS_TOUCH and 1 / 20 or 1 / 30
	local Light = { Glare = true, Follow = true, Strength = 1 }
	Library.Light = Light

	local function sat(x)
		return math.clamp(x, -1, 1)
	end

	local function ease(cur, target, dt, rate)
		return cur + (target - cur) * (1 - math.exp(-dt * rate))
	end

	function Window:_initLight()
		local main = self.Main
		local outline = main:FindFirstChild("Outline")
		self.FxShow = self.Visible ~= false
		if not outline then return end

		local glare = new("Frame", {
			Name = "Glare", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1, Active = false, Parent = outline,
		})
		corner(glare, 12)
		local glareGrad = new("UIGradient", {
			Rotation = 28,
			Transparency = NumberSequence.new({ KP(0, 1), KP(0.25, 0.97), KP(0.5, 0.88), KP(0.75, 0.97), KP(1, 1) }),
			Parent = glare,
		})
		local rim = new("Frame", { Name = "Rim", Size = UDim2.fromScale(1, 1), Active = false, Parent = outline })
		corner(rim, 12)
		local rimStroke = stroke(rim, "Accent", 1)
		rimStroke.Transparency = 1
		local rimGrad = new("UIGradient", {
			Transparency = NumberSequence.new({ KP(0, 1), KP(0.5, 1), KP(0.8, 0.4), KP(0.95, 0.05), KP(1, 0.05) }),
			Parent = rimStroke,
		})

		local st = { x = 0, y = 0, near = 0, show = 0, acc = 0, t0 = os.clock(), touch = nil }
		local L = {}
		local function chg(k, v, eps)
			local o = L[k]
			if o == nil or math.abs(v - o) >= eps then
				L[k] = v
				return true
			end
			return false
		end

		local function inside(p)
			local ap, as = main.AbsolutePosition, main.AbsoluteSize
			return p.X >= ap.X and p.X <= ap.X + as.X and p.Y >= ap.Y and p.Y <= ap.Y + as.Y
		end

		connect(UserInputService.InputBegan, function(i)
			if i.UserInputType == Enum.UserInputType.Touch and self.FxShow and inside(toScreen(i.Position)) then
				st.touch = i
			end
		end)
		connect(UserInputService.InputEnded, function(i)
			if i == st.touch then st.touch = nil end
		end)

		connect(RunService.RenderStepped, function(rawDt)
			local goal = (self.FxShow and Light.Glare) and 1 or 0
			if not main.Visible or (goal == 0 and st.show < 0.01) then return end

			st.acc += rawDt
			if st.acc < STEP then return end
			local dt = math.min(st.acc, 1 / 20)
			st.acc = 0

			local touch = st.touch
			if touch and (touch.UserInputState == Enum.UserInputState.End or touch.UserInputState == Enum.UserInputState.Cancel) then
				st.touch = nil
				touch = nil
			end

			local tx, ty, near = 0, 0, 0
			local ap, as = main.AbsolutePosition, main.AbsoluteSize
			if Light.Follow and as.X > 0 and as.Y > 0 then
				local p
				if touch then
					p = toScreen(touch.Position)
				elseif not IS_TOUCH then
					p = UserInputService:GetMouseLocation()
				end
				if p and inside(p) then
					tx = sat((p.X - (ap.X + as.X / 2)) / (as.X * 0.6) * 1.2)
					ty = sat((p.Y - (ap.Y + as.Y / 2)) / (as.Y * 0.6) * 1.2)
					near = 1
				end
			end

			st.x = ease(st.x, tx, dt, 9)
			st.y = ease(st.y, ty, dt, 9)
			st.near = ease(st.near, near, dt, 8)
			st.show += (goal - st.show) * math.min(1, dt * 10)

			local t = os.clock() - st.t0
			local qx = st.x + (math.sin(t * 0.9) + 0.45 * math.sin(t * 1.9 + 1.3)) * 0.21
			local qy = st.y + (math.cos(t * 0.75 + 0.6) + 0.45 * math.sin(t * 1.5 + 2.1)) * 0.21
			local S, show = Light.Strength, st.show

			local go = math.clamp(qx * 0.7 + qy * 0.25, -0.9, 0.9)
			if chg("go", go, 0.004) then glareGrad.Offset = Vector2.new(go, 0) end
			local gt = 1 - math.clamp(show * (0.5 + 0.5 * st.near) * S, 0, 1)
			if chg("gt", gt, 0.003) then glare.BackgroundTransparency = gt end
			local rr = math.deg(math.atan2(qy, qx))
			if chg("rr", rr, 0.5) then rimGrad.Rotation = rr end
			local mag = math.min(1, math.sqrt(qx * qx + qy * qy))
			local rt = 1 - math.clamp((0.12 + mag * 0.7) * show * S, 0, 1)
			if chg("rt", rt, 0.004) then rimStroke.Transparency = rt end
		end)
	end
end

do
	local KP = NumberSequenceKeypoint.new
	local W, PAD, RADIUS, LIP = 300, 16, 14, 4
	local BAD = Color3.fromRGB(226, 62, 72)
	local BLACK, WHITE = Color3.new(0, 0, 0), Color3.new(1, 1, 1)

	-- Nexo mark: an "N" built from frames, so it needs no image and follows the theme accent.
FX.OrbList = {}
function FX.NexoMark(parent, S, z)
	local box = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(S, S), ZIndex = z, Parent = parent,
	})
	local H, Wd, T = S * 0.64, S * 0.56, S * 0.18
	local dx, dy = Wd - T, H - T
	local L = math.sqrt(dx * dx + dy * dy) + T * 0.1
	local ang = -math.deg(math.atan2(dx, dy))
	local function part(cx, cy, w, h, rot, ox, oy, shadow, zi)
		local f = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, cx + ox, 0.5, cy + oy), Size = UDim2.fromOffset(w, h),
			Rotation = rot, ZIndex = zi, Parent = box,
			BackgroundColor3 = shadow and BLACK or nil, BackgroundTransparency = shadow and 0.5 or 0, Bg = (not shadow) and "Accent" or nil,
		})
		corner(f, math.max(2, math.floor(T * 0.42)))
		if not shadow then
			local sheen = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, ZIndex = zi + 1, Parent = f })
			corner(sheen, math.max(2, math.floor(T * 0.42)))
			new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ KP(0, 0.35), KP(0.5, 0.85), KP(1, 1) }), Parent = sheen })
			local under = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, ZIndex = zi + 1, Parent = f })
			corner(under, math.max(2, math.floor(T * 0.42)))
			new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ KP(0, 1), KP(0.6, 0.9), KP(1, 0.6) }), Parent = under })
		end
		return f
	end
	local function draw(ox, oy, shadow, zi)
		part(-dx / 2, 0, T, H, 0, ox, oy, shadow, zi)
		part(dx / 2, 0, T, H, 0, ox, oy, shadow, zi)
		part(0, 0, T, L, ang, ox, oy, shadow, zi + 1)
	end
	draw(0, S * 0.07, true, z)
	draw(0, 0, false, z + 2)
	return box
end

-- Round 3D badge behind the Nexo mark: ground shadow, accent lip, shaded sphere face, rim light, bounce glow and specular.
function FX.Orb(parent, d, center, z, iconSize)
	local root = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = center, Size = UDim2.fromOffset(d, d), ZIndex = z, Parent = parent,
	})
	local cast = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 5), Size = UDim2.fromScale(0.84, 0.84),
		BackgroundColor3 = BLACK, BackgroundTransparency = 0.7, ZIndex = z, Parent = root,
	})
	round(cast)
	local lipC = function() return Theme.Accent:Lerp(BLACK, 0.6) end
	local lip = new("Frame", {
		Position = UDim2.fromOffset(0, 3), Size = UDim2.fromScale(1, 1), BackgroundColor3 = lipC(), ZIndex = z, Parent = root,
	})
	round(lip)
	local face = new("Frame", { Size = UDim2.fromScale(1, 1), Bg = "Element", ZIndex = z + 1, Parent = root })
	round(face)
	new("UIStroke", { Stk = "Accent", Thickness = 1.5, Transparency = 0.3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = face })
	gradient(face, 215)

	local function layer(zi, props, grad)
		props.Size = props.Size or UDim2.fromScale(1, 1)
		props.ZIndex = z + zi
		props.Parent = face
		local f = new("Frame", props)
		round(f)
		if grad then
			local gp = grad(f)
			gp.Parent = f
			new("UIGradient", gp)
		end
		return f
	end
	-- light from the top left tints the face with the accent
	layer(1, { Bg = "Accent", BackgroundTransparency = 0.8 }, function() return {
		Rotation = 45, Transparency = NumberSequence.new({ KP(0, 0.3), KP(0.5, 0.82), KP(1, 1) }),
	} end)
	-- core shadow on the lower right gives the roundness
	layer(1, { BackgroundColor3 = BLACK, BackgroundTransparency = 0.5 }, function() return {
		Rotation = 45, Transparency = NumberSequence.new({ KP(0, 1), KP(0.55, 0.88), KP(1, 0.35) }),
	} end)
	-- bounce light from the surface below
	layer(2, {
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -2), Size = UDim2.fromScale(0.72, 0.34), Bg = "Accent", BackgroundTransparency = 0.5,
	}, function() return { Rotation = 90, Transparency = NumberSequence.new({ KP(0, 1), KP(1, 0.5) }) } end)
	-- rim light: bright along the top edge, gone by the bottom
	local rim = layer(3, { Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -4), BackgroundTransparency = 1 })
	local rs = new("UIStroke", { Color = WHITE, Thickness = 1.2, Transparency = 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = rim })
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ KP(0, 0.35), KP(0.45, 0.85), KP(1, 1) }), Parent = rs })
	-- soft gloss cap and a small specular dot
	layer(4, {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 3), Size = UDim2.fromScale(0.66, 0.36), BackgroundColor3 = WHITE, BackgroundTransparency = 0.8,
	}, function() return { Rotation = 90, Transparency = NumberSequence.new({ KP(0, 0.35), KP(1, 1) }) } end)
	layer(5, {
		Position = UDim2.fromScale(0.2, 0.17), Size = UDim2.fromScale(0.13, 0.13), BackgroundColor3 = WHITE, BackgroundTransparency = 0.35,
	})

	local icon = FX.NexoMark(face, iconSize or math.floor(d * 0.78), z + 6)
	FX.OrbList[#FX.OrbList + 1] = { lip = lip, c = lipC }
	if #FX.OrbList == 1 then
		Hooks[#Hooks + 1] = function(instant)
			for i = #FX.OrbList, 1, -1 do
				local o = FX.OrbList[i]
				if o.lip.Parent then
					tween(o.lip, { BackgroundColor3 = o.c() }, instant and 0 or 0.35)
				else
					table.remove(FX.OrbList, i)
				end
			end
		end
	end
	return root, icon
end

function Library:KeySystem(o)
		o = o or {}
		local want = tostring(o.Key or "")
		local file = tostring(o.File or "NexoKey.txt")
		local remember = o.Save ~= false and HasFS
		if remember then
			local okR, saved = pcall(function()
				if isfile(file) then return readfile(file) end
				return nil
			end)
			if okR and saved and tostring(saved):match("^%s*(.-)%s*$") == want then
				Library.Key = want
				return true
			end
		end
		closePopup()

		local title = tostring(o.Title or "Key Required")
		local subtitle = tostring(o.Subtitle or "Enter your key to continue.")
		local hasLink = type(o.Link) == "string" and o.Link ~= ""
		local H = 182 + 32 + PAD + LIP
		local vp = viewport()
		local sc = math.min(1, vp.X * 0.92 / W, vp.Y * 0.9 / H)

		local blocker = new("TextButton", {
			Name = "KeyBlocker", Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 1, ZIndex = 100, Parent = Gui,
		})
		local root = new("Frame", {
			Name = "KeySystem", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(W, H), ZIndex = 101, Parent = Gui,
		})
		local rootScale = new("UIScale", { Scale = sc * 0.94, Parent = root })
		local shadow = makeShadow(root, RADIUS, { Steps = 5, Step = 5, Alpha = 0.05, Offset = 10 })
		shadow:Set(false)

		local edgeCol = Theme.Accent
		local lip = new("Frame", {
			Name = "Lip", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Card:Lerp(edgeCol, 0.22):Lerp(BLACK, 0.55),
			BackgroundTransparency = 1, ZIndex = 1, Parent = root,
		})
		corner(lip, RADIUS)
		local card = new("CanvasGroup", {
			Name = "Card", Size = UDim2.new(1, 0, 1, -LIP), Bg = "Card", GroupTransparency = 1, Active = true, ZIndex = 1, Parent = root,
		})
		corner(card, RADIUS)

		local wash = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = edgeCol, ZIndex = 1, Active = false, Parent = card })
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ KP(0, 0.8), KP(0.6, 0.95), KP(1, 1) }), Parent = wash })
		local gloss = new("Frame", { Size = UDim2.new(1, 0, 0.45, 0), BackgroundColor3 = WHITE, ZIndex = 1, Active = false, Parent = card })
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ KP(0, 0.9), KP(1, 1) }), Parent = gloss })
		local shade = new("Frame", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0.5, 0),
			BackgroundColor3 = BLACK, ZIndex = 1, Active = false, Parent = card,
		})
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ KP(0, 1), KP(1, 0.78) }), Parent = shade })
		local hl = new("Frame", { Position = UDim2.fromOffset(RADIUS, 0), Size = UDim2.new(1, -RADIUS * 2, 0, 1), BackgroundColor3 = WHITE, ZIndex = 2, Active = false, Parent = card })
		new("UIGradient", { Transparency = NumberSequence.new({ KP(0, 1), KP(0.5, 0.5), KP(1, 1) }), Parent = hl })

		local tile = iconTile(card, "key", 44, 22, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, PAD + 2), ZIndex = 3 })
		new("TextLabel", {
			Text = title, Font = FONT_BOLD, TextSize = 16, Fg = "Text", Position = UDim2.fromOffset(PAD, 70), Size = UDim2.new(1, -PAD * 2, 0, 20),
			TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3, Parent = card,
		})
		new("TextLabel", {
			Text = subtitle, Fg = "SubText", TextSize = 12, Position = UDim2.fromOffset(PAD, 92), Size = UDim2.new(1, -PAD * 2, 0, 16),
			TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3, Parent = card,
		})

		local field = new("Frame", { Position = UDim2.fromOffset(PAD, 120), Size = UDim2.fromOffset(W - PAD * 2, 34), Bg = "Element", ZIndex = 3, Parent = card })
		corner(field, 9)
		local fst = stroke(field)
		makeIcon(field, "key", 14, "SubText", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 11, 0.5, 0), ZIndex = 4 })
		local box = new("TextBox", {
			Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -44, 1, 0), Text = "", ClearTextOnFocus = false,
			PlaceholderText = "Enter your key...", Fg = "Text", Ph = "SubText", TextSize = 13, ClipsDescendants = true, ZIndex = 4, Parent = field,
		})
		box.Focused:Connect(function() tween(fst, { Color = Theme.Accent }, 0.15) end)
		box.FocusLost:Connect(function() tween(fst, { Color = Theme.Stroke }, 0.2) end)

		local status = new("TextLabel", {
			Text = "", Fg = "SubText", TextSize = 11, Position = UDim2.fromOffset(PAD, 160), Size = UDim2.new(1, -PAD * 2, 0, 14),
			TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3, Parent = card,
		})
		local xIcon = makeIcon(card, "close", 10, "SubText", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(W - 18, 18), ZIndex = 6 })
		local xHit = new("TextButton", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(W - 18, 18), Size = UDim2.fromOffset(26, 26), ZIndex = 7, Parent = card })

		local outline = new("Frame", { Name = "Outline", Size = UDim2.new(1, 0, 1, -LIP), ZIndex = 5, Active = false, Parent = root })
		corner(outline, RADIUS)
		local outStroke = stroke(outline)
		outStroke.Transparency = 1

		local done, result, busy = false, false, false
		local escCon

		local function finish(ok)
			if done then return end
			done, result = true, ok
			if escCon then escCon:Disconnect() end
			blocker.Active = false
			card.Active = false
			tween(blocker, { BackgroundTransparency = 1 }, 0.2)
			tween(card, { GroupTransparency = 1 }, 0.18)
			tween(lip, { BackgroundTransparency = 1 }, 0.18)
			tween(outStroke, { Transparency = 1 }, 0.14)
			tween(rootScale, { Scale = sc * 0.95 }, 0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			shadow:Fade(false, 0.16)
			task.delay(0.26, function()
				pcall(function() blocker:Destroy() end)
				pcall(function() root:Destroy() end)
				prune()
			end)
		end

		local function mkPill(text, x, w, mix)
			local DP = pill3D(card, { Name = "KeyPill", Position = UDim2.fromOffset(x, 182), Size = UDim2.fromOffset(w, 32), Lip = 3, Mix = mix, ZIndex = 3 })
			local lb = new("TextLabel", {
				Text = text, Font = FONT_BOLD, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center,
				Size = UDim2.fromScale(1, 1), Parent = DP.Content,
			})
			DP:BindLabel(lb)
			local btn = new("TextButton", { Position = UDim2.fromOffset(x, 182), Size = UDim2.fromOffset(w, 32), ZIndex = 4, Parent = card })
			DP:Attach(btn, true)
			return DP, btn
		end

		local function verify()
			if done or busy then return end
			local typed = tostring(box.Text or ""):match("^%s*(.-)%s*$")
			if typed == "" then
				status.Text = "Please enter your key."
				status.TextColor3 = Theme.SubText
				return
			end
			if typed == want then
				busy = true
				status.Text = "Key accepted"
				tween(status, { TextColor3 = Theme.Accent }, 0.15)
				tween(fst, { Color = Theme.Accent }, 0.15)
				FX.pop(tile, 0.8, 0.35)
				Library.Key = typed
				if remember then pcall(writefile, file, typed) end
				task.delay(0.45, function() finish(true) end)
			else
				status.Text = "Invalid key. Please try again."
				status.TextColor3 = BAD
				fst.Color = BAD
				tween(fst, { Color = Theme.Stroke }, 0.8)
				task.spawn(function()
					for _, dx in ipairs({ -6, 6, -4, 4, 0 }) do
						if done then return end
						tween(root, { Position = UDim2.new(0.5, dx, 0.5, 0) }, 0.05)
						task.wait(0.05)
					end
				end)
			end
		end

		local gap = 8
		local full = W - PAD * 2
		local vDP, vBtn
		if hasLink then
			local half = (full - gap) / 2
			local gDP, gBtn = mkPill("Get Key", PAD, half, 0)
			onClick(gBtn, function()
				gDP:Flash()
				local fn = setclipboard or toclipboard or (syn and syn.write_clipboard)
				local ok = fn and pcall(fn, o.Link) or false
				Library:Notify({ Title = "Get Key", Content = ok and "Link copied to clipboard." or tostring(o.Link), Icon = "link" })
			end, true)
			vDP, vBtn = mkPill("Verify", PAD + half + gap, half, 1)
		else
			vDP, vBtn = mkPill("Verify", PAD, full, 1)
		end
		onClick(vBtn, function()
			vDP:Flash()
			verify()
		end, true)
		onClick(xHit, function() finish(false) end, true)
		box.FocusLost:Connect(function(enter)
			if enter then verify() end
		end)

		escCon = UserInputService.InputBegan:Connect(function(i)
			if done then return end
			if i.KeyCode == Enum.KeyCode.Escape then finish(false) end
		end)

		tween(blocker, { BackgroundTransparency = 0.45 }, 0.25)
		tween(rootScale, { Scale = sc }, 0.32, Enum.EasingStyle.Quint)
		tween(card, { GroupTransparency = 0 }, 0.22)
		tween(lip, { BackgroundTransparency = 0 }, 0.22)
		tween(outStroke, { Transparency = 0 }, 0.25)
		shadow:Fade(true, 0.4)
		FX.pop(tile, 0.6, 0.55)

		while not done do task.wait(0.05) end
		return result
	end
end

-- ============================================================================
-- OasisUI API layer: every element / method of OasisUI that NexoUI did not have.
-- Element tables take Oasis-style definitions (Title, Description, Default, Values,
-- Callback, Flag ...) and Section:Add<Kind> / Section:<Kind> both work, also (flag, def) and (text).
-- ============================================================================
do
local function _oasisLayer()

local MB1, TOUCH = Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch
local V2 = Vector2.new
local U2 = UDim2.new
local CENTER = Enum.TextXAlignment.Center
local RIGHT = Enum.TextXAlignment.Right

local STATUS = {
	Success = Color3.fromRGB(74, 190, 120), Warning = Color3.fromRGB(235, 170, 60),
	Danger = Color3.fromRGB(226, 72, 80), Error = Color3.fromRGB(226, 72, 80), Info = Color3.fromRGB(96, 165, 250),
}

local function toColor(c, default)
	if typeof(c) == "Color3" then return c end
	if type(c) == "string" then
		if STATUS[c] then return STATUS[c] end
		if c == "TextDim" or c == "TextMuted" then return Theme.SubText end
		if c:sub(1, 1) == "#" then
			local ok, v = pcall(Color3.fromHex, c)
			if ok then return v end
		end
		local v = Theme[c]
		if typeof(v) == "Color3" then return v end
	end
	return default or Theme.Accent
end

local function colorHex(c) return "#" .. toColor(c):ToHex() end

-- runs fn now and again whenever the theme changes
local function paint(fn)
	pcall(fn)
	Hooks[#Hooks + 1] = function() pcall(fn) end
end

local function deepCopy(v)
	if type(v) ~= "table" then return v end
	local t = {}
	for k, x in pairs(v) do t[k] = deepCopy(x) end
	return t
end

local function alive(gui)
	return gui and gui.Parent and gui:IsDescendantOf(Gui) and Gui.Parent ~= nil
end

local function labelOf(v)
	if type(v) == "table" then return tostring(v.Title or v.Name or v.Text or v.Value or "") end
	if typeof(v) == "Instance" then return v.Name end
	return tostring(v)
end

local function valueOf(v)
	if type(v) == "table" then
		if v.Value ~= nil then return v.Value end
		return v.Title or v.Name or v.Text
	end
	return v
end

-- (flag, def) | (text) | (def)
local function normalize(a, b)
	if type(a) == "string" then
		if type(b) == "table" then
			b.Flag = b.Flag or a
			return b
		end
		return { Title = a, Text = a }
	end
	return a or {}
end

local function lastRow(sec, nth)
	local list = {}
	for _, c in ipairs(sec.Content:GetChildren()) do
		if c:IsA("GuiObject") and c.Name ~= "Lock" then list[#list + 1] = c end
	end
	table.sort(list, function(a, b) return a.LayoutOrder > b.LayoutOrder end)
	return list[nth or 1]
end

-- ---------------------------------------------------------------- value plumbing
local function commit(obj, o, silent, ...)
	if obj.Flag then Library.Flags[obj.Flag] = obj.Value end
	if silent then return end
	if obj.Flag then Library._dirty = true end
	local cb = o and o.Callback
	if cb then
		if select("#", ...) == 0 then task.spawn(cb, obj.Value) else task.spawn(cb, ...) end
	end
	if obj._listeners then
		for _, f in ipairs(obj._listeners) do task.spawn(f, obj.Value) end
	end
	if obj.Flag and Library.OnFlagChanged then task.spawn(Library.OnFlagChanged, obj.Flag, obj.Value) end
end

local function reg(obj, o)
	register(obj, o)
	obj.Initial = deepCopy(obj.Value)
end

-- ---------------------------------------------------------------- element base (Oasis Base)
local Elem = {}
Elem.__index = Elem

function Elem:Get() return self.Value end

function Elem:Set(value, silent)
	self.Value = value
	commit(self, self.Def, silent)
end

function Elem:Reset()
	if self.Initial ~= nil then self:Set(deepCopy(self.Initial)) end
end

function Elem:OnChanged(fn)
	self._listeners = self._listeners or {}
	table.insert(self._listeners, fn)
	return self
end

function Elem:SetTitle(text)
	text = tostring(text or "")
	self.Title, self.Name = text, text
	if self._title then self._title.Text = text end
end

local DESC = setmetatable({}, { __mode = "k" })

function Elem:SetDescription(text)
	text = tostring(text or "")
	self.Description = text
	local row = self._row
	if not row then return end
	local d = DESC[row]
	if d then
		d.Text = text
		d.Visible = text ~= ""
		return
	end
	if not self._desc then
		self._desc = new("TextLabel", {
			Text = "", Fg = "SubText", TextSize = 10, Size = U2(1, -24, 0, 12), Position = U2(0, 12, 1, -14),
			TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 2, Parent = row,
		})
		if row.AutomaticSize == AutoNone then
			row.Size = U2(row.Size.X.Scale, row.Size.X.Offset, row.Size.Y.Scale, row.Size.Y.Offset + 12)
		end
	end
	self._desc.Text = text
	self._desc.Visible = text ~= ""
end

function Elem:SetLocked(locked, reason)
	locked = locked and true or false
	self.Locked = locked
	self.LockReason = reason or self.LockReason
	local row = self._row
	if not row then return end
	if locked and not self._lock then
		local l = new("TextButton", {
			Name = "Lock", Size = UDim2.fromScale(1, 1), Bg = "Card", BackgroundTransparency = 0.35, ZIndex = 60, Parent = row,
		})
		corner(l, 8)
		local t = new("TextLabel", {
			Text = "", Fg = "SubText", TextSize = 10, Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER,
			TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 61, Parent = l,
		})
		self._lock, self._lockText = l, t
	end
	if self._lock then
		self._lock.Visible = locked
		self._lockText.Text = (locked and self.LockReason) and ("🔒 " .. tostring(self.LockReason)) or ""
	end
end

function Elem:Lock(reason) self:SetLocked(true, reason) end
function Elem:Unlock() self:SetLocked(false) end

function Elem:SetVisible(visible)
	self.Visible = visible ~= false
	if self._row then self._row.Visible = self.Visible end
end

-- keeps this element locked (or hidden with mode "Hide") while predicate(source value) is false
function Elem:DependsOn(source, predicate, mode)
	if type(source) == "string" then source = Library.Options[source] end
	if not source then return self end
	predicate = predicate or function(v) return v and true or false end
	local function update()
		local ok = predicate(source:Get()) and true or false
		if mode == "Hide" then
			self:SetVisible(ok)
		else
			self:SetLocked(not ok, (self.Def and (self.Def.LockedReason or self.Def.LockReason)) or ("Requires " .. tostring(source.Title or source.Name or "another option")))
		end
	end
	if source.OnChanged then source:OnChanged(update) end
	update()
	return self
end

function Elem:Matches(query)
	query = tostring(query or ""):lower()
	local text = (tostring(self.Title or self.Name or "") .. " " .. tostring(self.Description or "")):lower()
	return text:find(query, 1, true) ~= nil
end

function Elem:Save() return self.Value end
function Elem:Load(value) self:Set(value, true) end

function Elem:Highlight(pulses)
	local row = self._row
	if not (row and row.Parent) then return end
	pulses = math.max(math.floor(pulses or 2), 1)
	local base = row.BackgroundColor3
	task.spawn(function()
		for _ = 1, pulses do
			if not row.Parent then return end
			row.BackgroundColor3 = Theme.Accent
			tween(row, { BackgroundColor3 = Theme.Element }, 0.55)
			task.wait(0.6)
		end
	end)
end

function Elem:Destroy()
	if self._cleanup then pcall(self._cleanup) end
	if self.Flag then
		if Library.Options[self.Flag] == self then Library.Options[self.Flag] = nil end
		Library.Flags[self.Flag] = nil
	end
	if self._row then pcall(function() self._row:Destroy() end) end
	prune()
end

-- attaches the base methods to an element table and applies the common def keys
local function decorate(obj, sec, o, row)
	if type(obj) ~= "table" then return obj end
	if getmetatable(obj) == nil then setmetatable(obj, Elem) end
	obj.Section = obj.Section or sec
	obj.Def = obj.Def or o
	obj._row = obj._row or row
	obj.Kind = obj.Kind or obj.Type
	obj.Title = obj.Title or o.Name or o.Title or o.Text
	obj.Name = obj.Name or obj.Title
	obj.Description = obj.Description or o.Description or o.Desc
	obj._listeners = obj._listeners or {}
	if not obj._title and obj._row then
		for _, c in ipairs(obj._row:GetDescendants()) do
			if c:IsA("TextLabel") and c.Text == tostring(obj.Title) and c.Text ~= "" then obj._title = c break end
		end
	end
	if obj.Changed == nil then
		obj.Changed = {
			Connect = function(_, fn)
				table.insert(obj._listeners, fn)
				return { Disconnect = function()
					local i = table.find(obj._listeners, fn)
					if i then table.remove(obj._listeners, i) end
				end }
			end,
		}
	end
	if obj.Flag == nil and o.Flag then obj.Flag = o.Flag end
	local desc = o.Description or o.Desc
	if desc and desc ~= "" and obj._row and not obj._desc then pcall(obj.SetDescription, obj, desc) end
	if o.Locked then obj:SetLocked(true, o.LockedReason or o.LockReason or o.LockedTitle) end
	if o.Visible == false then obj:SetVisible(false) end
	return obj
end

-- ---------------------------------------------------------------- layout helpers
local function lineRow(sec, o, kind, h)
	local row = makeRow(sec, h or 32)
	indexItem(sec, o.Name or kind, kind, row, o.Icon)
	local sh = rowIcon(row, o.Icon)
	local title = rowLabel(row, o.Name or "", U2(0.5, 0, 1, 0), sh)
	return row, title
end

-- growing row: title line on top, content stacked below. returns row, body, title, nextOrder
local function autoRow(sec, o, kind, noTitle)
	local row = makeRow(sec, 0)
	row.AutomaticSize = AutoY
	row.Size = U2(1, 0, 0, 0)
	indexItem(sec, o.Name or kind, kind, row, o.Icon)
	local body = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, Parent = row })
	padding(body, 12, 9, 12, 9)
	listLayout(body, 6)
	local n = 0
	local function nx() n += 1 return n end
	local title
	if not noTitle and o.Name and o.Name ~= "" then
		local holder = new("Frame", { Size = U2(1, 0, 0, 16), LayoutOrder = nx(), Parent = body })
		local sh = 0
		if o.Icon then
			makeIcon(holder, o.Icon, 15, "SubText", { AnchorPoint = V2(0, 0.5), Position = U2(0, 0, 0.5, 0) })
			sh = 22
		end
		title = new("TextLabel", {
			Text = o.Name, Fg = "Text", TextSize = 12, Position = U2(0, sh, 0, 0), Size = U2(1, -sh, 1, 0),
			TextTruncate = Enum.TextTruncate.AtEnd, Parent = holder,
		})
		local d = new("TextLabel", {
			Text = "", Fg = "SubText", TextSize = 10, Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = nx(), Visible = false, Parent = body,
		})
		DESC[row] = d
	end
	return row, body, title, nx
end

local function inline(body, nx, h, props)
	local p = { Size = U2(1, 0, 0, h), LayoutOrder = nx(), Parent = body }
	if props then for k, v in pairs(props) do p[k] = v end end
	return new("Frame", p)
end

-- text shown at the right end of the title line
local function rightText(row, text, color)
	local l = new("TextLabel", {
		AnchorPoint = V2(1, 0), Position = U2(1, -12, 0, 9), Size = UDim2.fromOffset(130, 16), TextXAlignment = RIGHT,
		Fg = color or "SubText", TextSize = 12, Text = text or "", TextTruncate = Enum.TextTruncate.AtEnd, Parent = row,
	})
	return l
end

local function smallBtn(parent, text, w, h, fn, props)
	props = props or {}
	local bgKey = props.BgKey or "Hover"
	local f = new("Frame", { Size = UDim2.fromOffset(w, h), Bg = bgKey, Parent = parent })
	for k, v in pairs(props) do
		if k ~= "BgKey" and k ~= "FgKey" and k ~= "Radius" then f[k] = v end
	end
	corner(f, props.Radius or 6)
	stroke(f)
	local lbl = new("TextLabel", {
		Size = UDim2.fromScale(1, 1), Text = text or "", Fg = props.FgKey or "Text", Font = FONT_BOLD, TextSize = 11,
		TextXAlignment = CENTER, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f,
	})
	local hit = hitZone(f, { ZIndex = 4 })
	onHover(hit,
		function() tween(f, { BackgroundColor3 = Theme.Stroke }, 0.12) end,
		function() tween(f, { BackgroundColor3 = Theme[bgKey] }, 0.18) end)
	if fn then onClick(hit, fn, true) end
	return f, lbl, hit
end

local function pill(parent, text, color, h)
	h = h or 18
	local w = math.ceil(textWidth(text, 10, FONT_BOLD)) + 14
	local f = new("Frame", { Size = UDim2.fromOffset(w, h), BackgroundColor3 = Theme.Element, Parent = parent })
	round(f)
	local l = new("TextLabel", {
		Size = UDim2.fromScale(1, 1), Text = text, Font = FONT_BOLD, TextSize = 10, TextXAlignment = CENTER, Parent = f,
	})
	paint(function()
		local c = toColor(color)
		f.BackgroundColor3 = Theme.Element:Lerp(c, 0.25)
		l.TextColor3 = c
	end)
	return f, l
end

local function textLabel(parent, text, size, key, props)
	local p = {
		Text = text or "", TextSize = size or 12, Fg = key or "Text", Size = U2(1, 0, 0, 0), AutomaticSize = AutoY,
		TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = parent,
	}
	if props then for k, v in pairs(props) do p[k] = v end end
	return new("TextLabel", p)
end

-- periodic task that stops when the row is gone
local function ticker(row, interval, fn)
	task.spawn(function()
		while row.Parent and alive(row) do
			if row.AbsoluteSize.X > 0 then pcall(fn) end
			task.wait(interval)
		end
	end)
end

-- drag helper: onPos(position, began) while a finger / mouse button holds the area
local function dragArea(hit, sec, onPos, onEnd)
	local dragging, dragInput, stateCon, scrollCon, lockPos = false, nil, nil, nil, nil
	local scroll = sec and sec.Scroll
	local function stop()
		if not dragging then return end
		dragging, dragInput = false, nil
		if stateCon then stateCon:Disconnect() stateCon = nil end
		if SliderLock.Active == stop then SliderLock.Active = nil end
		if scrollCon then scrollCon:Disconnect() scrollCon = nil end
		lockPos = nil
		if scroll then scroll.ScrollingEnabled = true end
		if onEnd then pcall(onEnd) end
	end
	connect(hit.InputBegan, function(i)
		if i.UserInputType ~= MB1 and i.UserInputType ~= TOUCH then return end
		if not grabFree() then return end
		if SliderLock.Active and SliderLock.Active ~= stop then SliderLock.Active() end
		if dragging then stop() end
		dragging, dragInput = true, i
		grab(i)
		SliderLock.Active = stop
		stateCon = i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End or i.UserInputState == Enum.UserInputState.Cancel then stop() end
		end)
		if scroll then
			lockPos = scroll.CanvasPosition
			scroll.ScrollingEnabled = false
			scrollCon = scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
				if dragging and lockPos and scroll.CanvasPosition ~= lockPos then scroll.CanvasPosition = lockPos end
			end)
		end
		onPos(i.Position, true)
	end)
	connect(UserInputService.InputChanged, function(i)
		if not dragging or SliderLock.Active ~= stop or not dragInput then return end
		if dragInput.UserInputType == TOUCH then
			if i ~= dragInput then return end
		else
			if i.UserInputType ~= Enum.UserInputType.MouseMovement then return end
			if not UserInputService:IsMouseButtonPressed(MB1) then stop() return end
		end
		onPos(i.Position, false)
	end)
	connect(UserInputService.InputEnded, function(i)
		if not dragging or not dragInput then return end
		if i == dragInput then stop()
		elseif dragInput.UserInputType == MB1 and i.UserInputType == MB1 then stop() end
	end)
	return stop
end

local function relX(gui, x) return math.clamp((x - gui.AbsolutePosition.X) / math.max(gui.AbsoluteSize.X, 1), 0, 1) end
local function relY(gui, y) return math.clamp((y - gui.AbsolutePosition.Y) / math.max(gui.AbsoluteSize.Y, 1), 0, 1) end

local function fmtNum(v, decimals)
	if decimals and decimals > 0 then return string.format("%." .. decimals .. "f", v) end
	return tostring(math.floor(v + 0.5))
end

local function decimalsOf(step)
	local frac = tostring(step):match("%.(%d+)")
	return frac and #frac or 0
end

local function snapTo(v, min, max, step)
	v = math.clamp(tonumber(v) or min, min, max)
	if step and step > 0 then v = math.floor((v - min) / step + 0.5) * step + min end
	return math.clamp(tonumber(string.format("%." .. decimalsOf(step or 1) .. "f", v)) or v, min, max)
end

local function toList(v)
	if v == nil then return {} end
	if type(v) ~= "table" then return { v } end
	return v
end

local function indexOfValue(list, value)
	for i, v in ipairs(list) do
		if v == value or valueOf(v) == value then return i end
	end
end

local function hexColor(v)
	if typeof(v) == "Color3" then return v end
	if type(v) == "string" then
		local h = v:gsub("#", "")
		local ok, c = pcall(Color3.fromHex, h)
		if ok then return c end
	end
	return nil
end

-- ---------------------------------------------------------------- pictures (Util.ResolveImage / Thumb / Preload)
local Util = {}
Library.Util = Library.Util or Util

function Util.Thumb(kind, id, size)
	size = size or 150
	return string.format("rbxthumb://type=%s&id=%d&w=%d&h=%d", kind or "Asset", tonumber(id) or 0, size, size)
end

-- returns { Image = string, RectOffset?, RectSize? } or nil
function Util.ResolveImage(spec)
	if spec == nil or spec == false then return nil end
	if type(spec) == "function" then
		local ok, v = pcall(spec)
		if not ok then return nil end
		return Util.ResolveImage(v)
	end
	local t = typeof(spec)
	if t == "number" then return { Image = "rbxassetid://" .. math.floor(spec) } end
	if t == "string" then
		if spec:find("^rbx") or spec:find("^https?://") then return { Image = spec } end
		if tonumber(spec) then return { Image = "rbxassetid://" .. spec } end
		return { Icon = spec }
	end
	if t == "Instance" then
		if spec:IsA("Player") then return { Image = Util.Thumb("AvatarHeadShot", spec.UserId, 150) } end
		if spec:IsA("Tool") then
			local tex = spec.TextureId
			if tex and tex ~= "" then return { Image = tex } end
			return nil
		end
		if spec:IsA("ImageLabel") or spec:IsA("ImageButton") then
			return { Image = spec.Image, RectOffset = spec.ImageRectOffset, RectSize = spec.ImageRectSize }
		end
		if spec:IsA("Decal") or spec:IsA("Texture") then return { Image = spec.Texture } end
		if spec:IsA("MeshPart") and spec.TextureID ~= "" then return { Image = spec.TextureID } end
		if spec:IsA("Shirt") then return { Image = spec.ShirtTemplate } end
		if spec:IsA("Pants") then return { Image = spec.PantsTemplate } end
		if spec:IsA("Accessory") then
			local h = spec:FindFirstChild("Handle")
			local mesh = h and h:FindFirstChildWhichIsA("SpecialMesh")
			if mesh and mesh.TextureId ~= "" then return { Image = mesh.TextureId } end
		end
		return nil
	end
	if t == "table" then
		if spec.Thumb then return { Image = Util.Thumb(spec.Thumb, spec.Id, spec.Size) } end
		if spec.Image then
			local r = Util.ResolveImage(spec.Image)
			if r then
				r.RectOffset = spec.RectOffset or r.RectOffset
				r.RectSize = spec.RectSize or r.RectSize
			end
			return r
		end
	end
	return nil
end

function Util.Preload(list)
	local assets = {}
	for _, v in ipairs(list or {}) do
		local r = Util.ResolveImage(v)
		if r and r.Image then assets[#assets + 1] = r.Image end
	end
	if #assets > 0 then
		task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync(assets) end) end)
	end
end

function Util.Marker(parent, spec, size, round)
	local r = Util.ResolveImage(spec)
	if not r then return nil end
	if r.Icon then
		return makeIcon(parent, r.Icon, size, "SubText")
	end
	local img = new("ImageLabel", { Size = UDim2.fromOffset(size, size), Image = r.Image, ScaleType = Enum.ScaleType.Crop, Parent = parent })
	if r.RectSize then
		img.ImageRectOffset = r.RectOffset or Vector2.new()
		img.ImageRectSize = r.RectSize
	end
	if round then new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = img }) else corner(img, 4) end
	return img
end
Util.Color = toColor
Util.Hex = colorHex

-- a picture or colour dot for an option: { Image, Color, Round, ImageSize } | Instance | string
local function optionMarker(parent, item, size, roundAll)
	local img, color, round_
	if type(item) == "table" and typeof(item) == "table" then
		img, color, round_ = item.Image, item.Color, item.Round
		if size == nil then size = item.ImageSize end
		if item.ImageSize then size = item.ImageSize end
	elseif typeof(item) == "Instance" then
		img = item
	end
	size = size or 16
	if img ~= nil then
		local m = Util.Marker(parent, img, size, round_ or roundAll)
		if m then return m, size end
	end
	if color then
		local d = new("Frame", { Size = UDim2.fromOffset(size * 0.6, size * 0.6), BackgroundColor3 = toColor(color), Parent = parent })
		round(d)
		return d, size
	end
	return nil, 0
end

-- ============================================================================
-- Wrappers for the elements NexoUI already had: Oasis keys (Title, Description, Values, Style ...) on top
-- ============================================================================
local ORIG = {
	Toggle = Section.AddToggle, Slider = Section.AddSlider, Dropdown = Section.AddDropdown, Button = Section.AddButton,
	Textbox = Section.AddTextbox, Keybind = Section.AddKeybind, Label = Section.AddLabel, Divider = Section.AddDivider,
	Checkbox = Section.AddCheckbox, Radio = Section.AddRadio, Segmented = Section.AddSegmented, Chips = Section.AddChips,
	Stepper = Section.AddStepper, Progress = Section.AddProgress, ColorPicker = Section.AddColorPicker, Log = Section.AddLog,
}
local IMPL = {}

local function keyFrom(k)
	if typeof(k) == "EnumItem" then return k end
	if type(k) == "string" and k ~= "" then
		local ok, kc = pcall(function() return Enum.KeyCode[k] end)
		if ok then return kc end
	end
	return nil
end

local function plainList(list)
	local out = {}
	for _, v in ipairs(toList(list)) do
		if type(v) == "table" then
			if v.Type ~= "Divider" then out[#out + 1] = v.Title or v.Name or v.Value end
		elseif typeof(v) == "Instance" then
			out[#out + 1] = v.Name
		else
			out[#out + 1] = v
		end
	end
	return out
end

-- keyboard trigger shared by Toggle / Button keybinds: spec = true | key | { Key, Mode }
local function attachKey(obj, spec, onPress, onRelease)
	local info = type(spec) == "table" and spec or { Key = spec }
	local key = keyFrom(info.Key or info.Default)
	local mode = info.Mode or "Toggle"
	obj.KeyCode, obj.KeyMode = key, mode
	function obj:GetKey() return self.KeyCode end
	function obj:SetKey(k) self.KeyCode = keyFrom(k) end
	function obj:SetMode(m) self.KeyMode = m end
	connect(UserInputService.InputBegan, function(i, gp)
		if gp or Library.Listening or not obj.KeyCode or i.KeyCode ~= obj.KeyCode then return end
		onPress(obj.KeyMode)
	end)
	if onRelease then
		connect(UserInputService.InputEnded, function(i)
			if obj.KeyCode and i.KeyCode == obj.KeyCode then onRelease(obj.KeyMode) end
		end)
	end
end

-- ------------------------------------------------------------------ Toggle / Checkbox
IMPL.Toggle = function(sec, o)
	local obj
	if o.Style == "Checkbox" or o.Type == "Checkbox" then obj = ORIG.Checkbox(sec, o) else obj = ORIG.Toggle(sec, o) end
	obj._row = lastRow(sec, o.Options and 2 or 1)
	if o.Keybind and o.Keybind ~= false then
		attachKey(obj, o.Keybind, function(mode)
			if mode == "Hold" then obj:Set(true) else obj:Set(not obj.Value) end
		end, function(mode)
			if mode == "Hold" then obj:Set(false) end
		end)
	end
	return obj
end
IMPL.Checkbox = function(sec, o)
	o.Style = "Checkbox"
	return IMPL.Toggle(sec, o)
end

-- ------------------------------------------------------------------ Button
local BTN_PRIMARY = { primary = true, gradient = true, neon = true, success = true, warning = true, destructive = true, danger = true }
local BTN_GHOST = { ghost = true, secondary = true, soft = true, outline = true, tertiary = true, link = true }

IMPL.Button = function(sec, o)
	local style = tostring(o.Style or o.Variant or "Default"):lower()
	if BTN_PRIMARY[style] then o.Style = "Primary" elseif BTN_GHOST[style] then o.Style = "Ghost" else o.Style = "Default" end
	local obj
	local userCb = o.Callback
	local confirmText = o.Confirm
	local armed, armTok = false, 0
	local function run()
		if obj and obj._loading then return end
		local done = false
		task.delay(0.15, function()
			if not done and obj then obj:SetLoading(true) end
		end)
		local ok, err = pcall(userCb or function() end)
		done = true
		if obj then obj:SetLoading(false) end
		if not ok then
			warn("[NexoUI] button callback error: " .. tostring(err))
			if obj and obj._row then
				local row = obj._row
				row.BackgroundColor3 = STATUS.Danger
				tween(row, { BackgroundColor3 = Theme.Element }, 0.6)
			end
		end
	end
	local function press(skipConfirm)
		if confirmText and not skipConfirm then
			if not armed then
				armed = true
				armTok += 1
				local my = armTok
				local old = obj and obj._title and obj._title.Text
				if obj and obj._title then obj._title.Text = type(confirmText) == "string" and confirmText or "Press again to confirm" end
				task.delay(2.5, function()
					if armTok == my then
						armed = false
						if obj and obj._title and old then obj._title.Text = old end
					end
				end)
				return
			end
			armed = false
			armTok += 1
			if obj and obj._title and obj.Title then obj._title.Text = obj.Title end
		end
		run()
	end
	o.Callback = function() press(false) end
	obj = ORIG.Button(sec, o)
	obj.Callback = userCb
	local row = lastRow(sec)
	obj._row = row
	obj.Title = o.Name or o.Title
	local bar
	function obj:SetLoading(on)
		on = on and true or false
		self._loading = on
		if on and not bar then
			bar = new("Frame", { Size = UDim2.new(0.3, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2), Bg = "Accent", ZIndex = 5, Parent = row })
			round(bar)
			bar:SetAttribute("Anim", true)
			task.spawn(function()
				while bar and bar.Parent and obj._loading do
					bar.Position = UDim2.new(-0.3, 0, 1, -2)
					local t = tween(bar, { Position = UDim2.new(1, 0, 1, -2) }, 0.7, Enum.EasingStyle.Quad)
					t.Completed:Wait()
				end
			end)
		end
		if bar then bar.Visible = on end
	end
	function obj:IsLoading() return self._loading == true end
	function obj:SetBadge(text)
		if self._badge then self._badge:Destroy() self._badge = nil end
		if text == nil or text == "" then return end
		local b = pill(row, tostring(text), "Accent", 16)
		b.AnchorPoint = V2(1, 0.5)
		b.Position = U2(1, -102, 0.5, 0)
		b.ZIndex = 4
		self._badge = b
	end
	function obj:Press(skipConfirm) press(skipConfirm) end
	function obj:Save() return nil end
	if o.Badge then obj:SetBadge(o.Badge) end
	if o.Loading then obj:SetLoading(true) end
	if o.Keybind and o.Keybind ~= false then
		attachKey(obj, o.Keybind, function() press(false) end)
	end
	return obj
end

-- ------------------------------------------------------------------ Slider / Stepper / Progress
IMPL.Slider = function(sec, o)
	if type(o.Value) == "table" then
		o.Min, o.Max, o.Default = o.Min or o.Value.Min, o.Max or o.Value.Max, o.Default or o.Value.Default
	end
	o.Increment = o.Increment or o.Step or o.Rounding
	if o.IsTextbox == false then o.Input = false end
	local obj = ORIG.Slider(sec, o)
	function obj:SetMin(v) self.Min = v end
	function obj:SetMax(v) self.Max = v end
	return obj
end

IMPL.Stepper = function(sec, o)
	if o.Default == nil then o.Default = o.Value end
	return ORIG.Stepper(sec, o)
end

IMPL.Progress = function(sec, o)
	if o.Default == nil then o.Default = o.Value end
	local obj = ORIG.Progress(sec, o)
	function obj:SetMax() end
	function obj:Text() return string.format("%d%%", math.floor(((self.Value or 0) / math.max(o.Max or 100, 1)) * 100 + 0.5)) end
	return obj
end

IMPL.ColorPicker = function(sec, o)
	if o.Default == nil then o.Default = o.Value end
	if type(o.Default) == "string" then o.Default = hexColor(o.Default) end
	return ORIG.ColorPicker(sec, o)
end

-- ------------------------------------------------------------------ choice lists
IMPL.Radio = function(sec, o)
	o.Options = o.Options or plainList(o.Values)
	if type(o.Default) == "number" and o.Options[o.Default] ~= nil then o.Default = o.Options[o.Default] end
	return ORIG.Radio(sec, o)
end

IMPL.Segmented = function(sec, o)
	o.Options = o.Options or plainList(o.Values)
	if type(o.Default) == "number" and o.Options[o.Default] ~= nil and not o.Multi then o.Default = o.Options[o.Default] end
	if o.Multi then return ORIG.Chips(sec, o) end
	return ORIG.Segmented(sec, o)
end

IMPL.Chips = function(sec, o)
	o.Options = o.Options or plainList(o.Values)
	local obj = ORIG.Chips(sec, o)
	function obj:Toggle(option)
		local cur = {}
		for _, v in ipairs(toList(self.Value)) do cur[#cur + 1] = v end
		local i = table.find(cur, option)
		if i then table.remove(cur, i) else cur[#cur + 1] = option end
		self:Set(cur)
	end
	function obj:IsSelected(option) return table.find(toList(self.Value), option) ~= nil end
	function obj:SelectAll() self:Set(table.clone(o.Options)) end
	function obj:Clear() self:Set({}) end
	return obj
end

-- ------------------------------------------------------------------ Keybind (Mode, Pressed, ChangedCallback)
IMPL.Keybind = function(sec, o)
	o.Default = keyFrom(o.Default) or o.Default
	o.Changed = o.Changed or o.ChangedCallback
	local userCb = o.Callback
	local mode = o.Mode or "Toggle"
	local state = false
	local obj
	o.Callback = function(key)
		if o.Pressed then task.spawn(o.Pressed) end
		if not userCb then return end
		if mode == "Hold" then
			state = true
			task.spawn(userCb, true)
		elseif mode == "Always" then
			task.spawn(userCb, true)
		else
			state = not state
			task.spawn(userCb, state)
		end
	end
	obj = ORIG.Keybind(sec, o)
	local setKey = obj.Set
	function obj:Set(v, silent)
		if type(v) == "boolean" then
			state = v
			if not silent and userCb then task.spawn(userCb, v) end
			return
		end
		return setKey(self, v, silent)
	end
	function obj:GetKey() return self.Value end
	function obj:SetKey(k, silent) setKey(self, keyFrom(k) or k, silent) end
	function obj:SetMode(m) mode = m end
	function obj:IsDown() return state end
	function obj:BindInfo() return { Key = self.Value, Mode = mode } end
	if userCb and mode == "Hold" then
		connect(UserInputService.InputEnded, function(i)
			if obj.Value and i.KeyCode == obj.Value and state then
				state = false
				task.spawn(userCb, false)
			end
		end)
	end
	return obj
end

-- ------------------------------------------------------------------ Label / Heading / Paragraph / Divider / Spacer
IMPL.Label = function(sec, o)
	if o.Title ~= nil and o.Title == o.Text then o.Text = nil end
	local text = o.Title
	if text == nil and o.Text ~= nil and (o.Value ~= nil or o.Color or o.Size or o.RichText) then
		-- Oasis label: one line of text, optional value on the right
		local row = makeRow(sec, 30)
		indexItem(sec, tostring(o.Text), "Label", row, o.Icon)
		local sh = rowIcon(row, o.Icon)
		local hasVal = o.Value ~= nil
		local lbl = new("TextLabel", {
			Text = tostring(o.Text), Fg = "Text", TextSize = o.Size or 12, RichText = o.RichText == true,
			Position = U2(0, 12 + sh, 0, 0), Size = U2(hasVal and 0.55 or 1, -(24 + sh), 1, 0),
			TextTruncate = Enum.TextTruncate.AtEnd, Parent = row,
		})
		paint(function()
			if o.Color then lbl.TextColor3 = toColor(o.Color, Theme.Text) else lbl.TextColor3 = Theme.Text end
		end)
		local val = new("TextLabel", {
			Text = hasVal and tostring(o.Value) or "", Fg = "SubText", TextSize = 12, AnchorPoint = V2(1, 0), TextXAlignment = RIGHT,
			Position = U2(1, -12, 0, 0), Size = U2(0.45, -12, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = row,
		})
		local vcol = o.ValueColor
		local function paintVal()
			if vcol then val.TextColor3 = toColor(vcol, Theme.SubText) else val.TextColor3 = Theme.SubText end
		end
		paint(paintVal)
		local obj = { Type = "Label", _row = row, _title = lbl, Value = tostring(o.Text) }
		function obj:Set(t) lbl.Text = tostring(t) self.Value = tostring(t) end
		function obj:SetValue(t) val.Text = tostring(t) val.Visible = true end
		function obj:SetValueColor(c) vcol = c paintVal() end
		function obj:SetLive(t, s) lbl.Text = tostring(t) end
		return obj
	end
	if text == nil then o.Title, o.Text = o.Text, nil end
	local obj = ORIG.Label(sec, o)
	return obj
end

IMPL.Heading = function(sec, o)
	local row = makeRow(sec, 28)
	row.BackgroundTransparency = 1
	local tl = row:FindFirstChild("TopLight")
	if tl then tl:Destroy() end
	local lbl = new("TextLabel", {
		Text = tostring(o.Text or o.Title or o.Name or ""), Font = FONT_BOLD, Fg = o.Color and "Text" or "Text", TextSize = o.Size or 15,
		Position = U2(0, 4, 0, 0), Size = U2(1, -8, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = row,
	})
	indexItem(sec, lbl.Text, "Heading", row)
	local obj = { Type = "Heading", _row = row, _title = lbl, Value = lbl.Text }
	function obj:Set(t) lbl.Text = tostring(t) self.Value = lbl.Text end
	function obj:SetTitle(t) lbl.Text = tostring(t) end
	return obj
end

IMPL.Paragraph = function(sec, o)
	local title = o.Title or o.Name
	local row, body, tl, nx = autoRow(sec, { Name = title, Icon = o.Icon }, "Paragraph", title == nil)
	if o.Thumbnail then
		local box = inline(body, nx, o.ThumbnailSize or 90)
		local img = Util.Marker(box, o.Thumbnail, o.ThumbnailSize or 90, false)
		if img then
			img.Size = UDim2.fromScale(1, 1)
			if img:IsA("ImageLabel") then img.ScaleType = Enum.ScaleType.Crop end
		end
	end
	local content = o.Content or o.Text or ""
	local textHolder = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = nx(), Parent = body })
	local px = 0
	if o.Image then
		local sz = o.ImageSize or 28
		Util.Marker(textHolder, o.Image, sz, false)
		px = sz + 8
	end
	local lbl = textLabel(textHolder, tostring(content), 11, "SubText", { Position = U2(0, px, 0, 0), Size = U2(1, -px, 0, 0) })
	if o.Buttons then
		local wrap = inline(body, nx, 26)
		new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = wrap })
		for i, b in ipairs(o.Buttons) do
			local w = math.ceil(textWidth(b.Title or "Button", 11, FONT_BOLD)) + 24
			local f = smallBtn(wrap, b.Title or "Button", w, 26, function()
				if b.Callback then task.spawn(b.Callback) end
			end, { LayoutOrder = i, BgKey = (tostring(b.Style):lower() == "primary") and "Accent" or "Hover", FgKey = (tostring(b.Style):lower() == "primary") and "AccentText" or "Text" })
		end
	end
	local obj = { Type = "Paragraph", _row = row, _title = tl, Value = content }
	function obj:SetContent(t) lbl.Text = tostring(t) self.Value = tostring(t) end
	function obj:Set(d)
		if type(d) == "table" then
			if d.Title and tl then tl.Text = d.Title end
			if d.Content or d.Text then self:SetContent(d.Content or d.Text) end
		else
			self:SetContent(d)
		end
	end
	function obj:Matches(q) return (tostring(title or "") .. " " .. lbl.Text):lower():find(tostring(q):lower(), 1, true) ~= nil end
	return obj
end

IMPL.Divider = function(sec, o)
	ORIG.Divider(sec, type(o) == "table" and (o.Text or o.Title or o.Name) or o)
	local row = lastRow(sec)
	return { Type = "Divider", _row = row, Matches = function() return false end }
end

IMPL.Spacer = function(sec, o)
	local row = new("Frame", { Size = U2(1, 0, 0, o.Height or 6), LayoutOrder = sec:_next(), Parent = sec.Content })
	return { Type = "Spacer", _row = row, Matches = function() return false end }
end

-- ------------------------------------------------------------------ Log
IMPL.Log = function(sec, o)
	if o.Name == nil and o.Title then o.Name = o.Title end
	local obj = ORIG.Log(sec, o)
	local MAP = { Success = "ok", Warning = "warn", Danger = "err", Error = "err", Accent = "info", Info = "info", ok = "ok", warn = "warn", err = "err", info = "info" }
	function obj:Add(text, color) self:Log(text, MAP[color or "Info"] or "info") end
	function obj:Set(lines)
		self:Clear()
		for _, l in ipairs(toList(lines)) do self:Add(type(l) == "table" and l[1] or l, type(l) == "table" and l[2] or nil) end
	end
	return obj
end

-- ============================================================================
-- Shared option list popup + choice elements (Dropdown, Cycle, ListBox, Autocomplete, Rating ...)
-- ============================================================================
local function mkItem(v)
	if typeof(v) == "Instance" then
		return { Title = v.Name, Value = v, Image = v }
	elseif type(v) == "table" then
		if v.Type == "Divider" then return { Divider = true, Title = v.Title or v.Text } end
		local val = v.Value
		if val == nil then val = v.Title or v.Name end
		return {
			Title = tostring(v.Title or v.Name or val), Value = val, Description = v.Description or v.Desc, Icon = v.Icon,
			Locked = v.Locked, Image = v.Image, Color = v.Color, Round = v.Round, ImageSize = v.ImageSize, Callback = v.Callback,
		}
	end
	return { Title = tostring(v), Value = v }
end

local function mkItems(list)
	local out = {}
	for _, v in ipairs(toList(list)) do out[#out + 1] = mkItem(v) end
	return out
end

local function sameVal(a, b) return a == b end

local function playerTitle(p)
	if p.DisplayName ~= p.Name then return p.DisplayName .. " (@" .. p.Name .. ")" end
	return p.Name
end

-- builds the option list of a Source / SpecialType dropdown
local function dynamicItems(o)
	if o.SpecialType then
		local kind = tostring(o.SpecialType):lower()
		local out = {}
		if kind == "player" or kind == "players" then
			for _, p in ipairs(Players:GetPlayers()) do
				if not (o.ExcludeLocalPlayer and p == LocalPlayer) then
					out[#out + 1] = { Value = p.Name, Title = playerTitle(p), Image = (o.Images ~= false) and p or nil, Round = true }
				end
			end
		elseif kind == "tool" or kind == "tools" or kind == "backpack" then
			local seen = {}
			local function add(c)
				if not c then return end
				for _, ch in ipairs(c:GetChildren()) do
					if ch:IsA("Tool") and not seen[ch.Name] then
						seen[ch.Name] = true
						out[#out + 1] = { Value = ch.Name, Title = ch.Name, Image = (o.Images ~= false) and ch or nil }
					end
				end
			end
			add(LocalPlayer:FindFirstChildOfClass("Backpack"))
			add(LocalPlayer.Character)
		elseif kind == "team" or kind == "teams" then
			for _, t in ipairs(game:GetService("Teams"):GetTeams()) do
				out[#out + 1] = { Value = t.Name, Title = t.Name, Color = t.TeamColor.Color }
			end
		end
		table.sort(out, function(a, b) return a.Title:lower() < b.Title:lower() end)
		return out
	end
	local source = o.Source
	if type(source) == "function" then
		local ok, r = pcall(source)
		source = ok and r or nil
	end
	local list = {}
	if typeof(source) == "Instance" then
		for _, ch in ipairs(o.Deep and source:GetDescendants() or source:GetChildren()) do
			if (not o.Class or ch:IsA(o.Class)) and (not o.Filter or o.Filter(ch)) then list[#list + 1] = ch end
		end
	elseif type(source) == "table" then
		for _, ch in ipairs(source) do
			if typeof(ch) ~= "Instance" or ((not o.Class or ch:IsA(o.Class)) and (not o.Filter or o.Filter(ch))) then list[#list + 1] = ch end
		end
	end
	table.sort(list, function(a, b) return labelOf(a):lower() < labelOf(b):lower() end)
	return list
end

-- keeps a dynamic list in step with the game; calls refresh() (debounced)
local function watchDynamic(o, refresh, dead)
	local scheduled = false
	local function soon(d)
		if scheduled then return end
		scheduled = true
		task.delay(d, function()
			scheduled = false
			if not dead() then refresh() end
		end)
	end
	if not o.SpecialType then
		local source = o.Source
		if type(source) == "function" then
			local ok, r = pcall(source)
			source = ok and r or nil
		end
		if typeof(source) == "Instance" then
			connect(o.Deep and source.DescendantAdded or source.ChildAdded, function() soon(0.2) end)
			connect(o.Deep and source.DescendantRemoving or source.ChildRemoved, function() soon(0.3) end)
		end
		return
	end
	local kind = tostring(o.SpecialType):lower()
	if kind == "player" or kind == "players" then
		connect(Players.PlayerAdded, function() soon(0.1) end)
		connect(Players.PlayerRemoving, function() soon(0.2) end)
	elseif kind == "team" or kind == "teams" then
		local teams = game:GetService("Teams")
		connect(teams.ChildAdded, function() soon(0.05) end)
		connect(teams.ChildRemoved, function() soon(0.05) end)
	else
		local function hook(c)
			if not c then return end
			connect(c.ChildAdded, function() soon(0.1) end)
			connect(c.ChildRemoved, function() soon(0.1) end)
		end
		hook(LocalPlayer:FindFirstChildOfClass("Backpack"))
		hook(LocalPlayer.Character)
		connect(LocalPlayer.CharacterAdded, function(ch) hook(ch) soon(0.3) end)
	end
end

-- list popup under an anchor. entries: { Title, Description, Image, Color, Round, Divider, Locked, Selected }
-- o: Width, MaxVisible, Search, Multi (stays open), OnPick(entry), RoundImages, ImageSize
local function popupList(sec, anchor, entries, o)
	closePopup()
	o = o or {}
	local scale = getScale()
	local w = math.max(o.Width or (anchor.AbsoluteSize.X / scale), 130)
	local rowsMax = o.MaxVisible or 6
	local searchH = o.Search and 32 or 0
	local current = entries
	local blocker = new("TextButton", { Size = UDim2.fromScale(1, 1), ZIndex = 50, Parent = Gui })
	local popup = new("Frame", { Size = UDim2.fromOffset(w, 0), Bg = "Card", ClipsDescendants = true, ZIndex = 51, Parent = Gui })
	corner(popup, 10)
	stroke(popup)
	new("UIScale", { Scale = scale, Parent = popup })
	local tb
	if o.Search then
		tb = new("TextBox", {
			Position = UDim2.fromOffset(6, 5), Size = UDim2.new(1, -12, 0, 22), Bg = "Hover", Fg = "Text", Ph = "SubText",
			PlaceholderText = "Search...", TextSize = 12, ClipsDescendants = true, Parent = popup,
		})
		corner(tb, 6)
		padding(tb, 8, 0, 8, 0)
	end
	local sc = new("ScrollingFrame", {
		Position = UDim2.fromOffset(0, searchH), Size = UDim2.fromOffset(w, 0), CanvasSize = UDim2.new(), AutomaticCanvasSize = AutoY,
		ScrollBarThickness = 2, Sb = "Stroke", Parent = popup,
	})
	padding(sc, 4, 4, 4, 4)
	listLayout(sc, 2)
	local ph
	local function place()
		if not anchor.Parent or not popup.Parent then return end
		local a, z = anchor.AbsolutePosition, anchor.AbsoluteSize
		local pxh = (ph or 60) * scale
		local below = Gui.AbsoluteSize.Y - (a.Y + z.Y + 4)
		local above = a.Y - 4
		local goUp = below < pxh and above > below
		popup.AnchorPoint = V2(0, goUp and 1 or 0)
		popup.Position = UDim2.fromOffset(a.X, goUp and a.Y - 4 or a.Y + z.Y + 4)
	end
	local ctl = {}
	local function build(list, resize)
		for _, c in ipairs(sc:GetChildren()) do
			if c:IsA("GuiObject") then c:Destroy() end
		end
		local total = 0
		for idx, e in ipairs(list) do
			if e.Divider then
				local d = new("Frame", { Size = UDim2.new(1, 0, 0, 10), LayoutOrder = idx, Parent = sc })
				new("Frame", { AnchorPoint = V2(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 1), Bg = "Stroke", Parent = d })
				total += 12
			else
				local h = e.Description and 38 or 26
				total += h + 2
				local item = new("TextButton", { Size = UDim2.new(1, 0, 0, h), Bg = "Hover", BackgroundTransparency = 1, LayoutOrder = idx, Parent = sc })
				corner(item, 6)
				local x = 8
				local m, msz = optionMarker(item, e, e.ImageSize or o.ImageSize or 18, o.RoundImages)
				if m then
					m.AnchorPoint = V2(0, 0.5)
					m.Position = UDim2.new(0, x + (msz - m.AbsoluteSize.X) * 0, 0.5, 0)
					x += msz + 6
				end
				local sel = e.Selected
				local t = new("TextLabel", {
					Text = e.Title, Fg = sel and "Accent" or "Text", Font = sel and FONT_BOLD or FONT, TextSize = 12,
					Position = UDim2.new(0, x, 0, e.Description and 4 or 0), Size = UDim2.new(1, -(x + (o.Multi and 28 or 10)), 0, e.Description and 16 or h),
					TextTruncate = Enum.TextTruncate.AtEnd, Parent = item,
				})
				if e.Danger then t.TextColor3 = STATUS.Danger end
				if e.Description then
					new("TextLabel", {
						Text = e.Description, Fg = "SubText", TextSize = 10, Position = UDim2.new(0, x, 0, 20), Size = UDim2.new(1, -(x + 10), 0, 14),
						TextTruncate = Enum.TextTruncate.AtEnd, Parent = item,
					})
				end
				if o.Multi then
					local box = new("Frame", { AnchorPoint = V2(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(14, 14), Bg = sel and "Accent" or "Hover", Parent = item })
					corner(box, 4)
					stroke(box)
					if sel and FX.Assets.tick then
						new("ImageLabel", { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(9, 9), Image = FX.Assets.tick, Img = "AccentText", Parent = box })
					end
				elseif sel then
					local mark = new("Frame", { AnchorPoint = V2(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(3, 12), Bg = "Accent", Parent = item })
					round(mark)
				end
				if e.Locked then
					item.AutoButtonColor = false
					t.TextTransparency = 0.6
				else
					onHover(item,
						function() tween(item, { BackgroundTransparency = 0 }, 0.1) end,
						function() tween(item, { BackgroundTransparency = 1 }, 0.14) end)
					onClick(item, function()
						if o.OnPick then o.OnPick(e) end
						if not o.Multi then closePopup() end
					end)
				end
			end
		end
		local listH = math.min(total, rowsMax * 28) + 8
		ph = listH + searchH
		sc.Size = UDim2.fromOffset(w, listH)
		sc.Size = UDim2.new(0, w, 0, listH)
		if resize then tween(popup, { Size = UDim2.fromOffset(w, ph) }, 0.12) end
		place()
	end
	ctl.Rebuild = function(list)
		current = list
		build(list, true)
	end
	if tb then
		connect(tb:GetPropertyChangedSignal("Text"), function()
			local q = tb.Text:lower()
			if q == "" then build(current, true) return end
			local f = {}
			for _, e in ipairs(current) do
				if not e.Divider and (e.Title:lower():find(q, 1, true) or (e.Description and e.Description:lower():find(q, 1, true))) then f[#f + 1] = e end
			end
			build(f, true)
		end)
	end
	build(current, false)
	place()
	local placeCon = anchor:GetPropertyChangedSignal("AbsolutePosition"):Connect(place)
	tween(popup, { Size = UDim2.fromOffset(w, ph) }, 0.2, Enum.EasingStyle.Quint)
	local scrollCon
	if sec and sec.Scroll then scrollCon = sec.Scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(closePopup) end
	local function close()
		if scrollCon then scrollCon:Disconnect() end
		placeCon:Disconnect()
		tween(popup, { Size = UDim2.fromOffset(w, 0) }, 0.14)
		blocker:Destroy()
		if o.OnClose then pcall(o.OnClose) end
		task.delay(0.16, function()
			popup:Destroy()
			prune()
		end)
	end
	Library.OpenPopup = close
	onClick(blocker, closePopup)
	ctl.Close = closePopup
	return ctl
end

-- ------------------------------------------------------------------ Dropdown (Multi, pictures, Source, SpecialType)
local function advDropdown(sec, o)
	local multi = o.Multi == true
	local dynamic = o.SpecialType ~= nil or o.Source ~= nil
	local row = makeRow(sec, 31)
	indexItem(sec, o.Name, "Dropdown", row, o.Icon)
	local title = rowLabel(row, o.Name, SIDE_LABEL, rowIcon(row, o.Icon))
	local box = new("Frame", { AnchorPoint = V2(1, 0.5), Position = U2(1, -10, 0.5, 0), Size = SIDE_BOX, Bg = "Hover", Parent = row })
	round(box)
	gradient(box, 192)
	sideControl(box)
	local bstroke = stroke(box)
	local markHolder = new("Frame", { Position = UDim2.fromOffset(6, 0), Size = UDim2.new(0, 0, 1, 0), Parent = box })
	local txt = new("TextLabel", { Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -36, 1, 0), Fg = "Text", TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Parent = box })
	new("Frame", { AnchorPoint = V2(1, 0.5), Position = UDim2.new(1, -25, 0.5, 0), Size = UDim2.fromOffset(1, 12), Bg = "Stroke", Parent = box })
	local arrow = makeIcon(box, "chevron", 12, "SubText", { AnchorPoint = V2(1, 0.5), Position = UDim2.new(1, -7, 0.5, 0) })
	local hit = hitZone(row, { AnchorPoint = V2(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0.5, 0, 1, 0) })
	hoverRow(row, hit)

	local allowNone = o.AllowNone
	if allowNone == nil then allowNone = true end
	local obj = { Type = "Dropdown", Multi = multi, Items = {}, Options = {}, Value = multi and {} or nil, _row = row, _title = title }
	local dead = false
	obj._cleanup = function() dead = true end

	local function rebuildOptions()
		obj.Options = {}
		for _, it in ipairs(obj.Items) do
			if not it.Divider then obj.Options[#obj.Options + 1] = it.Value end
		end
	end
	local function find(value)
		for _, it in ipairs(obj.Items) do
			if not it.Divider and (it.Value == value or (type(value) == "string" and tostring(it.Value) == value)) then return it end
		end
	end
	local function order(list)
		local out = {}
		for _, it in ipairs(obj.Items) do
			if not it.Divider and table.find(list, it.Value) then out[#out + 1] = it.Value end
		end
		return out
	end
	local function selected(value)
		if multi then return table.find(obj.Value, value) ~= nil end
		return obj.Value == value
	end

	local function render(animate)
		for _, c in ipairs(markHolder:GetChildren()) do c:Destroy() end
		markHolder.Size = UDim2.new(0, 0, 1, 0)
		local shift = 0
		local text
		if multi then
			local n = #obj.Value
			if n == 0 then text = o.Placeholder or "None"
			elseif n == 1 then
				local it = find(obj.Value[1])
				text = it and it.Title or tostring(obj.Value[1])
			else
				local names = {}
				for _, v in ipairs(obj.Value) do
					local it = find(v)
					names[#names + 1] = it and it.Title or tostring(v)
				end
				text = table.concat(names, ", ")
				if #text > 28 then text = n .. " selected" end
			end
		else
			local it = obj.Value ~= nil and find(obj.Value)
			if it then
				text = it.Title
				local m, sz = optionMarker(markHolder, it, 14, o.RoundImages)
				if m then
					m.AnchorPoint = V2(0, 0.5)
					m.Position = UDim2.new(0, 0, 0.5, 0)
					shift = sz + 4
				end
			elseif obj.Value ~= nil then
				text = tostring(obj.Value)
			else
				text = (#obj.Options == 0 and o.Placeholder) or "None"
			end
		end
		markHolder.Size = UDim2.new(0, shift, 1, 0)
		txt.Position = UDim2.fromOffset(8 + shift, 0)
		txt.Size = UDim2.new(1, -(36 + shift), 1, 0)
		txt.Text = text
		local has = multi and #obj.Value > 0 or (not multi and obj.Value ~= nil)
		local tr = has and 0 or 0.45
		if animate then
			txt.TextTransparency = 1
			tween(txt, { TextTransparency = tr }, 0.25)
		else
			txt.TextTransparency = tr
		end
	end
	function obj:DisplayText() return txt.Text end
	function obj:IsSelected(v) return selected(v) end
	function obj:GetValues() return table.clone(self.Options) end
	function obj:Get() return self.Value end

	function obj:Set(v, silent)
		local before = deepCopy(self.Value)
		if multi then
			local list = {}
			if type(v) == "table" then
				for _, x in ipairs(v) do list[#list + 1] = valueOf(x) end
			elseif v ~= nil then
				list[1] = v
			end
			local ok = {}
			for _, x in ipairs(list) do if find(x) then ok[#ok + 1] = x end end
			self.Value = order(ok)
		else
			if type(v) == "number" and not find(v) and self.Options[v] ~= nil then v = self.Options[v] end
			if v == nil then
				if not allowNone then return end
			elseif not find(v) then
				return
			end
			self.Value = v
		end
		render(true)
		if silent then quiet(self) else
			fire(self, o)
			local it = (not multi) and find(self.Value)
			if it and it.Callback then task.spawn(it.Callback, true, it.Value) end
		end
	end
	function obj:Toggle(v)
		if not multi then self:Set(v) return end
		local list = table.clone(self.Value)
		local i = table.find(list, v)
		if i then table.remove(list, i) else list[#list + 1] = v end
		self:Set(list)
	end
	function obj:Refresh(values, keep)
		if values ~= nil then
			local items = {}
			for _, v in ipairs(toList(values)) do items[#items + 1] = mkItem(v) end
			self.Items = items
		end
		rebuildOptions()
		if multi then
			local kept = {}
			for _, v in ipairs(self.Value) do if find(v) then kept[#kept + 1] = v end end
			self.Value = kept
		elseif self.Value ~= nil and not find(self.Value) then
			self.Value = (allowNone and nil) or self.Options[1]
		end
		quiet(self)
		render()
	end
	function obj:Add(v)
		local it = mkItem(v)
		if find(it.Value) then return end
		table.insert(self.Items, it)
		self:Refresh()
	end
	function obj:Remove(v)
		for i, it in ipairs(self.Items) do
			if not it.Divider and (it.Value == v or it.Title == tostring(v)) then table.remove(self.Items, i) break end
		end
		self:Refresh()
	end
	function obj:GetPlayers()
		if multi then
			local out = {}
			for _, name in ipairs(self.Value) do
				local p = Players:FindFirstChild(name)
				if p then out[#out + 1] = p end
			end
			return out
		end
		return self.Value and Players:FindFirstChild(self.Value) or nil
	end
	function obj:Save() return self.Value end
	function obj:Load(v) self:Set(v, true) end

	local isOpen = false
	local function entries()
		local list = {}
		if allowNone and not multi then list[#list + 1] = { Title = "None", Value = nil, None = true, Selected = obj.Value == nil } end
		for _, it in ipairs(obj.Items) do
			local e = table.clone(it)
			e.Selected = (not it.Divider) and selected(it.Value) or false
			list[#list + 1] = e
		end
		return list
	end
	local ctl
	local function open()
		closePopup()
		if #obj.Items == 0 then return end
		isOpen = true
		local searchable = o.Search
		if searchable == nil then searchable = #obj.Items > 8 end
		ctl = popupList(sec, box, entries(), {
			Search = searchable, Multi = multi, MaxVisible = o.MaxVisible, ImageSize = o.ImageSize, RoundImages = o.RoundImages,
			OnPick = function(e)
				if e.None then obj:Set(nil) return end
				if multi then
					obj:Toggle(e.Value)
					if ctl then ctl.Rebuild(entries()) end
				else
					obj:Set(e.Value)
				end
			end,
			OnClose = function()
				isOpen = false
				tween(arrow, { Rotation = 0 }, 0.2, Enum.EasingStyle.Quint)
				tween(bstroke, { Color = Theme.Stroke }, 0.2)
			end,
		})
		tween(arrow, { Rotation = 180 }, 0.25, Enum.EasingStyle.Quint)
		tween(bstroke, { Color = Theme.Accent }, 0.2)
	end
	onClick(hit, function()
		if isOpen then closePopup() else open() end
	end)

	local start = dynamic and dynamicItems(o) or o.Values or o.Options
	obj.Items = mkItems(start)
	rebuildOptions()
	if dynamic then
		watchDynamic(o, function() obj:Refresh(dynamicItems(o)) if ctl and isOpen then ctl.Rebuild(entries()) end end, function() return dead end)
	end
	local def = o.Default
	if multi then
		obj:Set(type(def) == "table" and def or (def ~= nil and { def } or {}), true)
	else
		if type(def) == "number" and obj.Options[def] ~= nil then def = obj.Options[def] end
		if def == nil and not allowNone then def = obj.Options[1] end
		obj:Set(def, true)
	end
	render()
	reg(obj, o)
	return obj
end

local function simpleValues(list)
	for _, v in ipairs(toList(list)) do
		if type(v) == "table" or typeof(v) == "Instance" then return false end
	end
	return true
end

IMPL.Dropdown = function(sec, o)
	local values = o.Values or o.Options
	local advanced = o.Multi or o.SpecialType or o.Source or o.Image or o.RoundImages or o.ImageSize or not simpleValues(values)
	if not advanced then
		o.Options = values
		if type(o.Default) == "number" and values and values[o.Default] ~= nil then o.Default = values[o.Default] end
		local obj = ORIG.Dropdown(sec, o)
		function obj:IsSelected(v) return self.Value == v end
		function obj:GetValues() return table.clone(self.Options) end
		function obj:Toggle(v) self:Set(v) end
		function obj:Add(v) local l = table.clone(self.Options) l[#l + 1] = v self:Refresh(l) end
		function obj:Remove(v) local l = {} for _, x in ipairs(self.Options) do if x ~= v then l[#l + 1] = x end end self:Refresh(l) end
		function obj:DisplayText() return tostring(self.Value or "None") end
		return obj
	end
	return advDropdown(sec, o)
end

-- ------------------------------------------------------------------ Cycle
IMPL.Cycle = function(sec, o)
	local items = mkItems(o.Values or o.Options)
	local wrap = o.Wrap ~= false
	local row, title = lineRow(sec, o, "Cycle", 32)
	local box = new("Frame", { AnchorPoint = V2(1, 0.5), Position = U2(1, -10, 0.5, 0), Size = UDim2.fromOffset(150, 24), Bg = "Hover", Parent = row })
	round(box)
	stroke(box)
	local mark = new("Frame", { Position = UDim2.fromOffset(28, 0), Size = UDim2.new(0, 0, 1, 0), Parent = box })
	local txt = new("TextLabel", { Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -56, 1, 0), Fg = "Text", TextSize = 12, TextXAlignment = CENTER, TextTruncate = Enum.TextTruncate.AtEnd, Parent = box })
	local obj = { Type = "Cycle", Items = items, Index = 1, Value = nil, _row = row, _title = title }
	local function arrow(dir)
		local b = new("Frame", { AnchorPoint = V2(dir < 0 and 0 or 1, 0.5), Position = U2(dir < 0 and 0 or 1, dir < 0 and 2 or -2, 0.5, 0), Size = UDim2.fromOffset(22, 20), Bg = "Hover", Parent = box })
		corner(b, 5)
		local ic = makeIcon(b, "chevron", 11, "SubText", { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Rotation = dir < 0 and 90 or -90 })
		local h = hitZone(b, { ZIndex = 4 })
		onHover(h, function() tween(b, { BackgroundColor3 = Theme.Stroke }, 0.1) end, function() tween(b, { BackgroundColor3 = Theme.Hover }, 0.15) end)
		onClick(h, function() obj:Move(dir) end, true)
	end
	arrow(-1)
	arrow(1)
	local function render()
		local it = items[obj.Index]
		for _, c in ipairs(mark:GetChildren()) do c:Destroy() end
		local shift = 0
		if it then
			txt.Text = it.Title
			local m, sz = optionMarker(mark, it, o.ImageSize or 14, o.RoundImages)
			if m then
				m.AnchorPoint = V2(0, 0.5)
				m.Position = UDim2.new(0, 0, 0.5, 0)
				shift = sz + 4
			end
		else
			txt.Text = "-"
		end
		txt.TextXAlignment = shift > 0 and Enum.TextXAlignment.Left or CENTER
		txt.Position = UDim2.fromOffset(28 + shift, 0)
		txt.Size = UDim2.new(1, -(56 + shift), 1, 0)
		mark.Position = UDim2.fromOffset(28, 0)
	end
	function obj:Set(v, silent)
		local i
		if type(v) == "number" and items[v] and not indexOfValue(items, v) then i = v else i = indexOfValue(items, v) end
		if not i then return end
		self.Index = i
		self.Value = items[i].Value
		render()
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Move(dir)
		if #items == 0 then return end
		local i = self.Index + dir
		if i < 1 then i = wrap and #items or 1 elseif i > #items then i = wrap and 1 or #items end
		self:Set(items[i].Value)
	end
	function obj:Matches(q)
		q = tostring(q):lower()
		if tostring(self.Title or ""):lower():find(q, 1, true) then return true end
		for _, it in ipairs(items) do if it.Title:lower():find(q, 1, true) then return true end end
		return false
	end
	local def = o.Default
	if def == nil then def = items[1] and items[1].Value end
	obj:Set(def, true)
	if obj.Value == nil and items[1] then obj:Set(items[1].Value, true) end
	reg(obj, o)
	return obj
end

-- ------------------------------------------------------------------ Rating
IMPL.Rating = function(sec, o)
	local max = o.Max or 5
	local allowZero = o.AllowZero ~= false
	local row, title = lineRow(sec, o, "Rating", 32)
	local holder = new("Frame", { AnchorPoint = V2(1, 0.5), Position = U2(1, -10, 0.5, 0), Size = UDim2.fromOffset(max * 22, 24), Parent = row })
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, Parent = holder })
	local obj = { Type = "Rating", Value = 0, _row = row, _title = title }
	local stars = {}
	local function render()
		for i, s in ipairs(stars) do
			s.TextColor3 = i <= obj.Value and STATUS.Warning or Theme.Stroke
		end
	end
	paint(render)
	for i = 1, max do
		local f = new("Frame", { Size = UDim2.fromOffset(22, 24), LayoutOrder = i, Parent = holder })
		local s = new("TextLabel", { Size = UDim2.fromScale(1, 1), Text = "★", TextSize = 18, TextXAlignment = CENTER, Font = FONT_BOLD, Parent = f })
		stars[i] = s
		local h = hitZone(f, { ZIndex = 4 })
		onClick(h, function()
			if obj.Value == i and allowZero then obj:Set(0) else obj:Set(i) end
			FX.pop(s, 1.3, 0.3)
		end, true)
	end
	function obj:Set(v, silent)
		v = math.clamp(math.floor((tonumber(v) or 0) + 0.5), 0, max)
		self.Value = v
		render()
		if silent then quiet(self) else fire(self, o) end
	end
	obj:Set(o.Default or o.Value or 0, true)
	reg(obj, o)
	return obj
end

-- ------------------------------------------------------------------ ListBox (always open list)
IMPL.ListBox = function(sec, o)
	local multi = o.Multi == true
	local allowNone = o.AllowNone ~= false
	local row, body, title, nx = autoRow(sec, o, "ListBox")
	local obj = { Type = "ListBox", Multi = multi, Items = mkItems(o.Values or o.Options), Value = multi and {} or nil, _row = row, _title = title }
	local searchOn = o.Search
	if searchOn == nil then searchOn = #obj.Items > 6 end
	local tb
	if searchOn then
		tb = new("TextBox", { Size = U2(1, 0, 0, 24), Bg = "Hover", Fg = "Text", Ph = "SubText", PlaceholderText = "Search...", TextSize = 12, ClipsDescendants = true, LayoutOrder = nx(), Parent = body })
		corner(tb, 6)
		padding(tb, 8, 0, 8, 0)
		stroke(tb)
	end
	local H = o.Height or 140
	local box = new("Frame", { Size = U2(1, 0, 0, H), Bg = "Card", LayoutOrder = nx(), ClipsDescendants = true, Parent = body })
	corner(box, 7)
	stroke(box)
	local sc = new("ScrollingFrame", { Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(), AutomaticCanvasSize = AutoY, ScrollBarThickness = 2, Sb = "Stroke", Parent = box })
	padding(sc, 4, 4, 4, 4)
	listLayout(sc, 2)
	local function find(v)
		for _, it in ipairs(obj.Items) do if not it.Divider and it.Value == v then return it end end
	end
	local function has(v)
		if multi then return table.find(obj.Value, v) ~= nil end
		return obj.Value == v
	end
	local function order(list)
		local out = {}
		for _, it in ipairs(obj.Items) do if not it.Divider and table.find(list, it.Value) then out[#out + 1] = it.Value end end
		return out
	end
	local function build()
		for _, c in ipairs(sc:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		local q = tb and tb.Text:lower() or ""
		for idx, it in ipairs(obj.Items) do
			if it.Divider then
				if q == "" then
					local d = new("Frame", { Size = UDim2.new(1, 0, 0, 8), LayoutOrder = idx, Parent = sc })
					new("Frame", { AnchorPoint = V2(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 1), Bg = "Stroke", Parent = d })
				end
			elseif q == "" or it.Title:lower():find(q, 1, true) then
				local sel = has(it.Value)
				local item = new("TextButton", { Size = UDim2.new(1, 0, 0, 26), Bg = sel and "Soft" or "Hover", BackgroundTransparency = sel and 0 or 1, LayoutOrder = idx, Parent = sc })
				corner(item, 6)
				local x = 8
				local m, sz = optionMarker(item, it, o.ImageSize or 16, o.RoundImages)
				if m then
					m.AnchorPoint = V2(0, 0.5)
					m.Position = UDim2.new(0, x, 0.5, 0)
					x += sz + 6
				end
				new("TextLabel", {
					Text = it.Title, Fg = sel and "Accent" or "Text", Font = sel and FONT_BOLD or FONT, TextSize = 12,
					Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -(x + 8), 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = item,
				})
				if not sel then
					onHover(item, function() tween(item, { BackgroundTransparency = 0 }, 0.1) end, function() tween(item, { BackgroundTransparency = 1 }, 0.14) end)
				end
				if not it.Locked then
					onClick(item, function() obj:Toggle(it.Value) end)
				end
			end
		end
	end
	function obj:IsSelected(v) return has(v) end
	function obj:GetValues() local l = {} for _, it in ipairs(self.Items) do if not it.Divider then l[#l + 1] = it.Value end end return l end
	function obj:Set(v, silent)
		if multi then
			local list = {}
			for _, x in ipairs(toList(v)) do if find(valueOf(x)) then list[#list + 1] = valueOf(x) end end
			self.Value = order(list)
		else
			if v == nil then
				if not allowNone then return end
			elseif not find(v) then
				return
			end
			self.Value = v
		end
		build()
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Toggle(v)
		if multi then
			local list = table.clone(self.Value)
			local i = table.find(list, v)
			if i then table.remove(list, i) else list[#list + 1] = v end
			self:Set(list)
		elseif self.Value == v then
			if allowNone then self:Set(nil) end
		else
			self:Set(v)
		end
	end
	function obj:Refresh(values)
		if values ~= nil then self.Items = mkItems(values) end
		if multi then
			local k = {}
			for _, v in ipairs(self.Value) do if find(v) then k[#k + 1] = v end end
			self.Value = k
		elseif self.Value ~= nil and not find(self.Value) then
			self.Value = nil
		end
		quiet(self)
		build()
	end
	function obj:Matches(q)
		q = tostring(q):lower()
		if tostring(self.Title or ""):lower():find(q, 1, true) then return true end
		for _, it in ipairs(self.Items) do if not it.Divider and it.Title:lower():find(q, 1, true) then return true end end
		return false
	end
	if tb then connect(tb:GetPropertyChangedSignal("Text"), build) end
	local def = o.Default
	if multi then obj.Value = {} obj:Set(def or {}, true) else obj:Set(def, true) end
	build()
	reg(obj, o)
	return obj
end

-- ------------------------------------------------------------------ Autocomplete
IMPL.Autocomplete = function(sec, o)
	local row, body, title, nx = autoRow(sec, o, "Autocomplete")
	local items = mkItems(o.Values)
	local maxShow = o.Max or 5
	local tb = new("TextBox", {
		Size = U2(1, 0, 0, 26), Bg = "Hover", Fg = "Text", Ph = "SubText", PlaceholderText = o.Placeholder or "", Text = o.Default or "",
		TextSize = 12, ClipsDescendants = true, LayoutOrder = nx(), Parent = body,
	})
	corner(tb, 7)
	padding(tb, 10, 0, 10, 0)
	local st = stroke(tb)
	local list = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = nx(), Visible = false, Parent = body })
	listLayout(list, 2)
	local obj = { Type = "Autocomplete", Value = o.Default or "", Items = items, _row = row, _title = title, Input = tb }
	local function suggestions()
		local q = tb.Text:lower()
		local out = {}
		for _, it in ipairs(obj.Items) do
			if not it.Divider and (q == "" or it.Title:lower():find(q, 1, true)) then
				out[#out + 1] = it
				if #out >= maxShow then break end
			end
		end
		return out
	end
	local function showList()
		for _, c in ipairs(list:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		if not tb:IsFocused() then list.Visible = false return end
		local sugg = suggestions()
		list.Visible = #sugg > 0
		for i, it in ipairs(sugg) do
			local b = new("TextButton", { Size = U2(1, 0, 0, 24), Bg = "Card", LayoutOrder = i, Parent = list })
			corner(b, 6)
			local x = 8
			local m, sz = optionMarker(b, it, o.ImageSize or 16, o.RoundImages)
			if m then
				m.AnchorPoint = V2(0, 0.5)
				m.Position = UDim2.new(0, x, 0.5, 0)
				x += sz + 6
			end
			new("TextLabel", { Text = it.Title, Fg = "Text", TextSize = 12, Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -(x + 8), 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = b })
			onHover(b, function() tween(b, { BackgroundColor3 = Theme.Hover }, 0.1) end, function() tween(b, { BackgroundColor3 = Theme.Card }, 0.14) end)
			b.MouseButton1Down:Connect(function()
				obj.Value = it.Title
				tb.Text = it.Title
				tb:ReleaseFocus()
			end)
		end
	end
	function obj:Set(text, silent)
		text = tostring(text or "")
		if o.Strict and text ~= "" then
			local ok = false
			for _, it in ipairs(self.Items) do if it.Title == text or tostring(it.Value) == text then ok = true text = it.Title break end end
			if not ok then return end
		end
		self.Value = text
		tb.Text = text
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:SetValues(l) self.Items = mkItems(l) showList() end
	connect(tb:GetPropertyChangedSignal("Text"), showList)
	connect(tb.Focused, function() tween(st, { Color = Theme.Accent }, 0.15) showList() end)
	connect(tb.FocusLost, function()
		tween(st, { Color = Theme.Stroke }, 0.2)
		local text = tb.Text
		list.Visible = false
		task.defer(function() obj:Set(text) end)
	end)
	obj.Value = o.Default or ""
	reg(obj, o)
	return obj
end

-- ============================================================================
-- List-like elements: CheckList, SortList, ImageList, Swatches, StepSlider, TagList, Tree, TodoList
-- ============================================================================
local function checkBox(parent, on, size)
	size = size or 16
	local b = new("Frame", { Size = UDim2.fromOffset(size, size), Bg = on and "Accent" or "Hover", Parent = parent })
	corner(b, 4)
	stroke(b)
	if on and FX.Assets.tick then
		new("ImageLabel", { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size - 6, size - 6), Image = FX.Assets.tick, Img = "AccentText", Parent = b })
	end
	return b
end

-- ------------------------------------------------------------------ CheckList
IMPL.CheckList = function(sec, o)
	local row, body, title, nx = autoRow(sec, o, "CheckList")
	local items = mkItems(o.Values or o.Options)
	local box = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = nx(), Parent = body })
	listLayout(box, 2)
	local obj = { Type = "CheckList", Items = items, Value = {}, _row = row, _title = title }
	local function has(v) return table.find(obj.Value, v) ~= nil end
	local function build()
		for _, c in ipairs(box:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		for i, it in ipairs(items) do
			local on = has(it.Value)
			local r = new("TextButton", { Size = U2(1, 0, 0, it.Description and 34 or 24), Bg = "Hover", BackgroundTransparency = 1, LayoutOrder = i, Parent = box })
			corner(r, 6)
			local cb = checkBox(r, on, 16)
			cb.AnchorPoint = V2(0, 0.5)
			cb.Position = U2(0, 4, 0.5, 0)
			new("TextLabel", { Text = it.Title, Fg = "Text", TextSize = 12, Position = UDim2.new(0, 28, 0, it.Description and 3 or 0), Size = UDim2.new(1, -34, 0, it.Description and 16 or 24), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
			if it.Description then
				new("TextLabel", { Text = it.Description, Fg = "SubText", TextSize = 10, Position = UDim2.new(0, 28, 0, 19), Size = UDim2.new(1, -34, 0, 12), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
			end
			onHover(r, function() tween(r, { BackgroundTransparency = 0 }, 0.1) end, function() tween(r, { BackgroundTransparency = 1 }, 0.14) end)
			onClick(r, function() obj:Toggle(it.Value) end)
		end
	end
	function obj:Set(list, silent)
		local out = {}
		for _, it in ipairs(items) do
			if table.find(toList(list), it.Value) then out[#out + 1] = it.Value end
		end
		self.Value = out
		build()
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Toggle(v)
		local l = table.clone(self.Value)
		local i = table.find(l, v)
		if i then table.remove(l, i) else l[#l + 1] = v end
		self:Set(l)
	end
	function obj:SelectAll() local l = {} for _, it in ipairs(items) do l[#l + 1] = it.Value end self:Set(l) end
	function obj:Clear() self:Set({}) end
	function obj:Matches(q)
		q = tostring(q):lower()
		if tostring(self.Title or ""):lower():find(q, 1, true) then return true end
		for _, it in ipairs(items) do if it.Title:lower():find(q, 1, true) then return true end end
		return false
	end
	obj:Set(o.Default or {}, true)
	reg(obj, o)
	return obj
end

-- ------------------------------------------------------------------ SortList
IMPL.SortList = function(sec, o)
	local row, body, title, nx = autoRow(sec, o, "SortList")
	local items = mkItems(o.Values or o.Options)
	local box = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = nx(), Parent = body })
	listLayout(box, 3)
	local obj = { Type = "SortList", Value = {}, _row = row, _title = title }
	local function titleOf(v)
		for _, it in ipairs(items) do if it.Value == v then return it.Title end end
		return tostring(v)
	end
	local function build()
		for _, c in ipairs(box:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		for i, v in ipairs(obj.Value) do
			local r = new("Frame", { Size = U2(1, 0, 0, 26), Bg = "Card", LayoutOrder = i, Parent = box })
			corner(r, 6)
			new("TextLabel", { Text = tostring(i), Fg = "SubText", TextSize = 11, Size = UDim2.fromOffset(24, 26), TextXAlignment = CENTER, Parent = r })
			new("TextLabel", { Text = titleOf(v), Fg = "Text", TextSize = 12, Position = UDim2.fromOffset(26, 0), Size = UDim2.new(1, -86, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
			local up = smallBtn(r, "▲", 24, 20, function() obj:Move(v, -1) end, { AnchorPoint = V2(1, 0.5), Position = U2(1, -34, 0.5, 0) })
			local dn = smallBtn(r, "▼", 24, 20, function() obj:Move(v, 1) end, { AnchorPoint = V2(1, 0.5), Position = U2(1, -6, 0.5, 0) })
		end
	end
	function obj:Set(list, silent)
		local out, seen = {}, {}
		for _, v in ipairs(toList(list)) do
			v = valueOf(v)
			for _, it in ipairs(items) do
				if it.Value == v and not seen[v] then seen[v] = true out[#out + 1] = v end
			end
		end
		for _, it in ipairs(items) do
			if not seen[it.Value] then out[#out + 1] = it.Value end
		end
		self.Value = out
		build()
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Move(value, dir)
		local l = table.clone(self.Value)
		local i = table.find(l, value)
		if not i then return end
		local j = i + (dir < 0 and -1 or 1)
		if j < 1 or j > #l then return end
		l[i], l[j] = l[j], l[i]
		self:Set(l)
	end
	obj:Set(o.Default or {}, true)
	reg(obj, o)
	return obj
end

-- ------------------------------------------------------------------ ImageList
IMPL.ImageList = function(sec, o)
	local row, body, title, nx = autoRow(sec, o, "ImageList")
	local items = {}
	for _, v in ipairs(toList(o.Items or o.Values)) do
		local it = mkItem(v)
		if typeof(v) == "Instance" then it.Image = v end
		items[#items + 1] = it
	end
	local box = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = nx(), Parent = body })
	listLayout(box, 3)
	local obj = { Type = "ImageList", Items = items, Value = nil, _row = row, _title = title }
	local function build()
		for _, c in ipairs(box:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		for i, it in ipairs(items) do
			local sel = obj.Value == it.Value
			local r = new("TextButton", { Size = U2(1, 0, 0, 44), Bg = sel and "Soft" or "Card", LayoutOrder = i, Parent = box })
			corner(r, 7)
			if sel then stroke(r, "Accent") end
			local m = Util.Marker(r, it.Image, 34, it.Round)
			local x = 8
			if m then
				m.AnchorPoint = V2(0, 0.5)
				m.Position = U2(0, 6, 0.5, 0)
				x = 48
			end
			new("TextLabel", { Text = it.Title, Fg = sel and "Accent" or "Text", Font = FONT_BOLD, TextSize = 12, Position = UDim2.new(0, x, 0, it.Description and 5 or 0), Size = UDim2.new(1, -(x + 8), 0, it.Description and 18 or 44), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
			if it.Description then
				new("TextLabel", { Text = it.Description, Fg = "SubText", TextSize = 10, Position = UDim2.new(0, x, 0, 23), Size = UDim2.new(1, -(x + 8), 0, 16), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
			end
			onClick(r, function() obj:Set(it.Value) end)
		end
	end
	function obj:Set(v, silent)
		local found = false
		for _, it in ipairs(items) do if it.Value == v then found = true end end
		if not found then return end
		self.Value = v
		build()
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Matches(q)
		q = tostring(q):lower()
		if tostring(self.Title or ""):lower():find(q, 1, true) then return true end
		for _, it in ipairs(items) do if it.Title:lower():find(q, 1, true) then return true end end
		return false
	end
	local imgs = {}
	for _, it in ipairs(items) do imgs[#imgs + 1] = it.Image end
	Util.Preload(imgs)
	if o.Default ~= nil then obj.Value = o.Default end
	build()
	reg(obj, o)
	return obj
end

-- ------------------------------------------------------------------ Swatches
IMPL.Swatches = function(sec, o)
	local row, body, title, nx = autoRow(sec, o, "Swatches")
	local colors = {}
	for _, c in ipairs(toList(o.Colors)) do colors[#colors + 1] = hexColor(c) or Color3.new(1, 1, 1) end
	local size = o.Size or 22
	local box = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = nx(), Parent = body })
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Wraps = true, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = box })
	local obj = { Type = "Swatches", Value = colors[1], _row = row, _title = title }
	local cells = {}
	local function render()
		for i, cell in ipairs(cells) do
			local sel = obj.Value and (colors[i] == obj.Value or colors[i]:ToHex() == obj.Value:ToHex())
			cell.stroke.Color = sel and Theme.Text or Theme.Stroke
			cell.stroke.Thickness = sel and 2 or 1
		end
	end
	paint(render)
	for i, c in ipairs(colors) do
		local f = new("Frame", { Size = UDim2.fromOffset(size, size), BackgroundColor3 = c, LayoutOrder = i, Parent = box })
		corner(f, 6)
		local st = stroke(f)
		cells[i] = { stroke = st }
		local h = hitZone(f, { ZIndex = 4 })
		onClick(h, function() obj:Set(c) end, true)
	end
	function obj:Set(v, silent)
		if type(v) == "number" and colors[v] then v = colors[v] else v = hexColor(v) end
		if not v then return end
		self.Value = v
		render()
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Save() return self.Value end
	local d = o.Default
	if d == nil then d = 1 end
	obj:Set(d, true)
	reg(obj, o)
	return obj
end

-- ------------------------------------------------------------------ StepSlider
IMPL.StepSlider = function(sec, o)
	local stops = mkItems(o.Steps or o.Values)
	local n = #stops
	local row, body, title, nx = autoRow(sec, o, "StepSlider")
	local vlbl = rightText(row, "", "SubText")
	local area = inline(body, nx, 30)
	local track = new("Frame", { Position = UDim2.new(0, 6, 0, 8), Size = UDim2.new(1, -12, 0, 4), Bg = "Stroke", Parent = area })
	round(track)
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), Bg = "Accent", Parent = track })
	round(fill)
	local knob = new("Frame", { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(14, 14), Bg = "Text", ZIndex = 3, Parent = track })
	round(knob)
	for i = 1, n do
		local x = n == 1 and 0 or (i - 1) / (n - 1)
		local dot = new("Frame", { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(x, 0.5), Size = UDim2.fromOffset(8, 8), Bg = "Hover", ZIndex = 2, Parent = track })
		round(dot)
		new("TextLabel", {
			AnchorPoint = V2(0.5, 0), Position = UDim2.new(x, 0, 0, 14), Size = UDim2.fromOffset(70, 12), Text = stops[i].Title,
			TextSize = 10, Fg = "SubText", TextXAlignment = CENTER, TextTruncate = Enum.TextTruncate.AtEnd, Parent = track,
		})
	end
	local obj = { Type = "StepSlider", Index = 1, Value = stops[1] and stops[1].Value, _row = row, _title = title }
	local function render(instant)
		local f = n <= 1 and 0 or (obj.Index - 1) / (n - 1)
		if instant then
			fill.Size = UDim2.fromScale(f, 1)
			knob.Position = UDim2.fromScale(f, 0.5)
		else
			tween(fill, { Size = UDim2.fromScale(f, 1) }, 0.18)
			tween(knob, { Position = UDim2.fromScale(f, 0.5) }, 0.18, Enum.EasingStyle.Back)
		end
		vlbl.Text = stops[obj.Index] and stops[obj.Index].Title or ""
	end
	function obj:GetIndex() return self.Index end
	function obj:Set(v, silent)
		local i = (type(v) == "number" and stops[v] and not indexOfValue(stops, v)) and v or indexOfValue(stops, v)
		if not i then return end
		local changed = i ~= self.Index
		self.Index, self.Value = i, stops[i].Value
		render(false)
		if silent then quiet(self) elseif changed then commit(self, o, false, self.Value, i) end
	end
	local hit = hitZone(area, { Size = UDim2.new(1, 0, 0, 24) })
	dragArea(hit, sec, function(pos)
		local rel = relX(track, pos.X)
		local i = n <= 1 and 1 or math.floor(rel * (n - 1) + 0.5) + 1
		obj:Set(stops[i].Value)
	end)
	obj:Set(o.Default or 1, true)
	render(true)
	reg(obj, o)
	return obj
end

-- ------------------------------------------------------------------ TagList
IMPL.TagList = function(sec, o)
	local row, body, title, nx = autoRow(sec, o, "TagList")
	local tb = new("TextBox", {
		Size = U2(1, 0, 0, 26), Bg = "Hover", Fg = "Text", Ph = "SubText", PlaceholderText = o.Placeholder or "Type and press Enter",
		TextSize = 12, ClipsDescendants = true, LayoutOrder = nx(), Parent = body,
	})
	corner(tb, 7)
	padding(tb, 10, 0, 10, 0)
	stroke(tb)
	local box = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = nx(), Parent = body })
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Wraps = true, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, Parent = box })
	local obj = { Type = "TagList", Value = {}, _row = row, _title = title, Input = tb }
	local unique = o.Unique ~= false
	local function build()
		for _, c in ipairs(box:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		for i, t in ipairs(obj.Value) do
			local w = math.ceil(textWidth(t, 11, FONT)) + 30
			local f = new("TextButton", { Size = UDim2.fromOffset(w, 22), Bg = "Soft", LayoutOrder = i, Parent = box })
			round(f)
			new("TextLabel", { Text = t, Fg = "Accent", TextSize = 11, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -28, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = f })
			new("TextLabel", { Text = "×", Fg = "SubText", TextSize = 14, AnchorPoint = V2(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(12, 16), TextXAlignment = CENTER, Parent = f })
			onClick(f, function() obj:Remove(t) end)
		end
	end
	function obj:Set(list, silent)
		local out = {}
		for _, v in ipairs(toList(list)) do
			v = tostring(v)
			if v ~= "" and not (unique and table.find(out, v)) and not (o.MaxItems and #out >= o.MaxItems) then out[#out + 1] = v end
		end
		self.Value = out
		build()
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Add(text)
		text = tostring(text or ""):match("^%s*(.-)%s*$")
		if text == "" then return false end
		if unique and table.find(self.Value, text) then return false end
		if o.MaxItems and #self.Value >= o.MaxItems then return false end
		local l = table.clone(self.Value)
		l[#l + 1] = text
		self:Set(l)
		return true
	end
	function obj:Remove(text)
		local l = table.clone(self.Value)
		local i = table.find(l, text)
		if i then table.remove(l, i) self:Set(l) end
	end
	function obj:Clear() self:Set({}) end
	function obj:Matches(q)
		q = tostring(q):lower()
		if tostring(self.Title or ""):lower():find(q, 1, true) then return true end
		for _, t in ipairs(self.Value) do if t:lower():find(q, 1, true) then return true end end
		return false
	end
	connect(tb.FocusLost, function(enter)
		if enter and obj:Add(tb.Text) then tb.Text = "" end
	end)
	obj:Set(o.Default or {}, true)
	reg(obj, o)
	return obj
end

-- ------------------------------------------------------------------ Tree
IMPL.Tree = function(sec, o)
	local row, body, title, nx = autoRow(sec, o, "Tree")
	local box = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = nx(), Parent = body })
	listLayout(box, 1)
	local obj = { Type = "Tree", Nodes = o.Nodes or {}, Value = nil, Open = {}, _row = row, _title = title }
	local function render()
		for _, c in ipairs(box:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		local order = 0
		local function walk(nodes, depth, path)
			for _, nd in ipairs(nodes) do
				order += 1
				local p = path == "" and nd.Title or (path .. "/" .. nd.Title)
				local isFolder = nd.Children ~= nil
				local sel = obj.Value == p
				local r = new("TextButton", { Size = U2(1, 0, 0, 24), Bg = sel and "Soft" or "Hover", BackgroundTransparency = sel and 0 or 1, LayoutOrder = order, Parent = box })
				corner(r, 6)
				local x = 6 + depth * 16
				if isFolder then
					makeIcon(r, "chevron", 11, "SubText", { AnchorPoint = V2(0, 0.5), Position = UDim2.new(0, x, 0.5, 0), Rotation = obj.Open[p] and 0 or -90 })
				end
				new("TextLabel", {
					Text = (isFolder and "" or "• ") .. nd.Title, Fg = sel and "Accent" or "Text", Font = isFolder and FONT_BOLD or FONT, TextSize = 12,
					Position = UDim2.fromOffset(x + 16, 0), Size = UDim2.new(1, -(x + 22), 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r,
				})
				if not sel then onHover(r, function() tween(r, { BackgroundTransparency = 0 }, 0.1) end, function() tween(r, { BackgroundTransparency = 1 }, 0.14) end) end
				onClick(r, function()
					if isFolder then
						obj.Open[p] = not obj.Open[p]
						if o.SelectFolders then obj:Set(p) else render() end
					else
						obj:Set(p)
					end
				end)
				if isFolder and obj.Open[p] then walk(nd.Children, depth + 1, p) end
			end
		end
		walk(obj.Nodes, 0, "")
	end
	local function eachFolder(nodes, path, fn)
		for _, nd in ipairs(nodes) do
			local p = path == "" and nd.Title or (path .. "/" .. nd.Title)
			if nd.Children then fn(p) eachFolder(nd.Children, p, fn) end
		end
	end
	function obj:Set(path, silent)
		self.Value = path
		if path then
			local acc = ""
			for part in tostring(path):gmatch("[^/]+") do
				acc = acc == "" and part or (acc .. "/" .. part)
				self.Open[acc] = self.Open[acc] or nil
			end
		end
		render()
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Expand(p) self.Open[p] = true render() end
	function obj:Collapse(p) self.Open[p] = nil render() end
	function obj:ExpandAll() eachFolder(self.Nodes, "", function(p) self.Open[p] = true end) render() end
	function obj:CollapseAll() self.Open = {} render() end
	function obj:SetNodes(nodes) self.Nodes = nodes or {} render() end
	if o.Expanded == true then eachFolder(obj.Nodes, "", function(p) obj.Open[p] = true end)
	elseif type(o.Expanded) == "table" then for _, p in ipairs(o.Expanded) do obj.Open[p] = true end end
	obj.Value = o.Default
	render()
	reg(obj, o)
	return obj
end

-- ------------------------------------------------------------------ TodoList
IMPL.TodoList = function(sec, o)
	local row, body, title, nx = autoRow(sec, o, "TodoList")
	local tb = new("TextBox", {
		Size = U2(1, 0, 0, 26), Bg = "Hover", Fg = "Text", Ph = "SubText", PlaceholderText = o.Placeholder or "Add a task",
		TextSize = 12, ClipsDescendants = true, LayoutOrder = nx(), Parent = body,
	})
	corner(tb, 7)
	padding(tb, 10, 0, 10, 0)
	stroke(tb)
	local box = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = nx(), Parent = body })
	listLayout(box, 2)
	local obj = { Type = "TodoList", Value = {}, _row = row, _title = title, Input = tb }
	local function build()
		for _, c in ipairs(box:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		for i, t in ipairs(obj.Value) do
			local r = new("Frame", { Size = U2(1, 0, 0, 24), LayoutOrder = i, Parent = box })
			local cb = checkBox(r, t.Done, 16)
			cb.AnchorPoint = V2(0, 0.5)
			cb.Position = U2(0, 2, 0.5, 0)
			local h = hitZone(cb, { ZIndex = 4 })
			onClick(h, function() obj:Toggle(i) end, true)
			local l = new("TextLabel", { Text = t.Text, Fg = t.Done and "SubText" or "Text", TextSize = 12, Position = UDim2.fromOffset(26, 0), Size = UDim2.new(1, -52, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
			if t.Done then l.RichText = true l.Text = "<s>" .. logEscape(t.Text) .. "</s>" end
			smallBtn(r, "×", 20, 20, function() obj:Remove(i) end, { AnchorPoint = V2(1, 0.5), Position = U2(1, -2, 0.5, 0) })
		end
	end
	function obj:Set(list, silent)
		local out = {}
		for _, v in ipairs(toList(list)) do
			if type(v) == "table" then out[#out + 1] = { Text = tostring(v.Text or v.Title or ""), Done = v.Done == true }
			else out[#out + 1] = { Text = tostring(v), Done = false } end
		end
		self.Value = out
		build()
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Add(text)
		text = tostring(text or ""):match("^%s*(.-)%s*$")
		if text == "" then return false end
		local l = deepCopy(self.Value)
		l[#l + 1] = { Text = text, Done = false }
		self:Set(l)
		return true
	end
	function obj:Toggle(i)
		local l = deepCopy(self.Value)
		if l[i] then l[i].Done = not l[i].Done self:Set(l) end
	end
	function obj:Remove(i)
		local l = deepCopy(self.Value)
		if l[i] then table.remove(l, i) self:Set(l) end
	end
	function obj:ClearDone()
		local l = {}
		for _, t in ipairs(self.Value) do if not t.Done then l[#l + 1] = deepCopy(t) end end
		self:Set(l)
	end
	connect(tb.FocusLost, function(enter)
		if enter and obj:Add(tb.Text) then tb.Text = "" end
	end)
	obj:Set(o.Default or {}, true)
	reg(obj, o)
	return obj
end

-- ============================================================================
-- Numeric / input controls and action buttons
-- ============================================================================
local function fmtTime(sec, ms)
	sec = math.max(sec, 0)
	local h, m, s = math.floor(sec / 3600), math.floor(sec / 60) % 60, math.floor(sec) % 60
	local str = h > 0 and string.format("%d:%02d:%02d", h, m, s) or string.format("%02d:%02d", m, s)
	if ms then str ..= string.format(".%d", math.floor((sec % 1) * 10)) end
	return str
end

local function boxStyle(tb)
	corner(tb, 6)
	padding(tb, 8, 0, 8, 0)
	return stroke(tb)
end

-- ------------------------------------------------------------------ RangeSlider
IMPL.RangeSlider = function(sec, o)
	local min, max, step = o.Min or 0, o.Max or 100, o.Step or o.Increment or 1
	local gap = o.MinGap or 0
	local row, body, title, nx = autoRow(sec, o, "RangeSlider")
	local vlbl = rightText(row, "", "SubText")
	local area = inline(body, nx, 22)
	local track = new("Frame", { AnchorPoint = V2(0, 0.5), Position = UDim2.new(0, 7, 0.5, 0), Size = UDim2.new(1, -14, 0, 4), Bg = "Stroke", Parent = area })
	round(track)
	local fill = new("Frame", { Size = UDim2.fromScale(1, 1), Bg = "Accent", Parent = track })
	round(fill)
	local function handle()
		local k = new("Frame", { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(14, 14), Bg = "Text", ZIndex = 3, Parent = track })
		round(k)
		return k
	end
	local k1, k2 = handle(), handle()
	local obj = { Type = "RangeSlider", Value = { min, max }, Lo = min, Hi = max, _row = row, _title = title }
	local decimals = decimalsOf(step)
	local function fmt(v)
		local t = o.Format and o.Format(v) or fmtNum(v, decimals)
		return (o.Prefix or "") .. t .. (o.Suffix or "")
	end
	local function render()
		local a = (obj.Lo - min) / math.max(max - min, 1e-9)
		local b = (obj.Hi - min) / math.max(max - min, 1e-9)
		fill.Position = UDim2.fromScale(a, 0)
		fill.Size = UDim2.fromScale(b - a, 1)
		k1.Position = UDim2.fromScale(a, 0.5)
		k2.Position = UDim2.fromScale(b, 0.5)
		vlbl.Text = fmt(obj.Lo) .. " – " .. fmt(obj.Hi)
	end
	function obj:Set(lo, hi, silent, moving)
		if type(lo) == "table" then
			lo, hi, silent = lo[1] or lo.Min, lo[2] or lo.Max, hi
		end
		lo = snapTo(lo or min, min, max, step)
		hi = snapTo(hi or max, min, max, step)
		if lo > hi then lo, hi = hi, lo end
		if hi - lo < gap then
			if moving == 1 then lo = math.max(min, hi - gap) elseif moving == 2 then hi = math.min(max, lo + gap) end
		end
		local changed = lo ~= self.Lo or hi ~= self.Hi
		self.Lo, self.Hi = lo, hi
		self.Value = { lo, hi }
		render()
		if silent then quiet(self) elseif changed then commit(self, o, false, lo, hi) end
	end
	local which = 1
	local hit = hitZone(area, { Size = UDim2.fromScale(1, 1) })
	dragArea(hit, sec, function(pos, began)
		local v = min + (max - min) * relX(track, pos.X)
		if began then which = math.abs(v - obj.Lo) <= math.abs(v - obj.Hi) and 1 or 2 end
		if which == 1 then obj:Set(math.min(v, obj.Hi), obj.Hi, false, 1) else obj:Set(obj.Lo, math.max(v, obj.Lo), false, 2) end
	end)
	local d = o.Default
	if type(d) == "table" then obj:Set(d[1] or d.Min, d[2] or d.Max, true) else obj:Set(min, max, true) end
	reg(obj, o)
	return obj
end

-- ------------------------------------------------------------------ Knob
IMPL.Knob = function(sec, o)
	local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
	local row = makeRow(sec, 56)
	indexItem(sec, o.Name or "Knob", "Knob", row, o.Icon)
	local sh = rowIcon(row, o.Icon, 18)
	local title = rowLabel(row, o.Name, U2(1, -80, 0, 22), sh)
	title.Position = UDim2.fromOffset(12 + sh, 8)
	local vlbl = new("TextLabel", { Text = "", Fg = "SubText", TextSize = 11, Position = UDim2.fromOffset(12 + sh, 30), Size = U2(1, -80, 0, 16), Parent = row })
	local dial = new("Frame", { AnchorPoint = V2(1, 0.5), Position = U2(1, -14, 0.5, 0), Size = UDim2.fromOffset(38, 38), Bg = "Hover", Parent = row })
	round(dial)
	stroke(dial)
	local rot = new("Frame", { Size = UDim2.fromScale(1, 1), Parent = dial })
	new("Frame", { AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, 3), Size = UDim2.fromOffset(3, 12), Bg = "Accent", Parent = rot }).Name = "Pointer"
	round(rot.Pointer)
	local obj = { Type = "Knob", Value = min, _row = row, _title = title }
	local decimals = decimalsOf(step)
	local function render()
		local f = (obj.Value - min) / math.max(max - min, 1e-9)
		rot.Rotation = -135 + 270 * f
		local t = o.Format and o.Format(obj.Value) or fmtNum(obj.Value, decimals)
		vlbl.Text = (o.Prefix or "") .. t .. (o.Suffix or "")
	end
	function obj:Set(v, silent)
		self.Value = snapTo(v, min, max, step)
		render()
		if silent then quiet(self) else fire(self, o) end
	end
	local startY, startV = 0, min
	local hit = hitZone(row, { AnchorPoint = V2(1, 0.5), Position = U2(1, 0, 0.5, 0), Size = UDim2.fromOffset(80, 56) })
	dragArea(hit, sec, function(pos, began)
		if began then startY, startV = pos.Y, obj.Value return end
		obj:Set(startV + (startY - pos.Y) / 140 * (max - min))
	end)
	obj:Set(o.Default or o.Value or min, true)
	reg(obj, o)
	return obj
end

-- ------------------------------------------------------------------ Pad (XY)
IMPL.Pad = function(sec, o)
	local minX, maxX, minY, maxY = o.MinX or 0, o.MaxX or 1, o.MinY or 0, o.MaxY or 1
	local step = o.Step or 0.01
	local row, body, title, nx = autoRow(sec, o, "Pad")
	local vlbl = rightText(row, "", "SubText")
	local area = new("Frame", { Size = U2(1, 0, 0, o.Height or 120), Bg = "Card", LayoutOrder = nx(), Parent = body })
	corner(area, 8)
	stroke(area)
	new("Frame", { AnchorPoint = V2(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0, 1, 1, 0), Bg = "Stroke", Parent = area })
	new("Frame", { AnchorPoint = V2(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 1), Bg = "Stroke", Parent = area })
	local dot = new("Frame", { AnchorPoint = V2(0.5, 0.5), Size = UDim2.fromOffset(14, 14), Bg = "Accent", ZIndex = 3, Parent = area })
	round(dot)
	stroke(dot, "Text")
	local obj = { Type = "Pad", Value = { X = minX, Y = minY }, _row = row, _title = title }
	local function render()
		local fx = (obj.Value.X - minX) / math.max(maxX - minX, 1e-9)
		local fy = (obj.Value.Y - minY) / math.max(maxY - minY, 1e-9)
		dot.Position = UDim2.fromScale(fx, 1 - fy)
		vlbl.Text = string.format("%.2f, %.2f", obj.Value.X, obj.Value.Y)
	end
	function obj:Set(x, y, silent)
		if type(x) == "table" then x, y, silent = x.X or x[1], x.Y or x[2], y
		elseif typeof(x) == "Vector2" then x, y, silent = x.X, x.Y, y end
		self.Value = { X = snapTo(x or minX, minX, maxX, step), Y = snapTo(y or minY, minY, maxY, step) }
		render()
		if silent then quiet(self) else fire(self, o) end
	end
	local hit = hitZone(area, { Size = UDim2.fromScale(1, 1) })
	dragArea(hit, sec, function(pos)
		obj:Set(minX + (maxX - minX) * relX(area, pos.X), minY + (maxY - minY) * (1 - relY(area, pos.Y)))
	end)
	local d = o.Default
	if d then obj:Set(d, nil, true) else obj:Set((minX + maxX) / 2, (minY + maxY) / 2, true) end
	reg(obj, o)
	return obj
end

-- ------------------------------------------------------------------ Vector3
IMPL.Vector3 = function(sec, o)
	local dims = o.Dims or 3
	local keys = dims == 2 and { "X", "Y" } or { "X", "Y", "Z" }
	local row, body, title, nx = autoRow(sec, o, "Vector3")
	local line = inline(body, nx, 26)
	local here = o.Here ~= false
	local gapN = #keys + (here and 1 or 0)
	local boxes = {}
	local obj = { Type = "Vector3", Value = { X = 0, Y = 0, Z = 0 }, _row = row, _title = title }
	local function fieldW() return UDim2.new(1 / gapN, -6 + 6 / gapN, 1, 0) end
	local function pos(i) return UDim2.new((i - 1) / gapN, (i - 1) * (-6 + 6 / gapN) + (i - 1) * 6, 0, 0) end
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = line })
	for i, k in ipairs(keys) do
		local tb = new("TextBox", {
			Size = fieldW(), Bg = "Hover", Fg = "Text", Ph = "SubText", PlaceholderText = k, TextSize = 12, Text = "0",
			TextXAlignment = CENTER, ClipsDescendants = true, LayoutOrder = i, Parent = line,
		})
		boxStyle(tb)
		boxes[k] = tb
		connect(tb.FocusLost, function()
			local n = tonumber(tb.Text)
			local v = table.clone(obj.Value)
			if n then v[k] = n end
			obj:Set(v)
		end)
	end
	if here then
		smallBtn(line, "Here", 10, 26, function()
			local ch = LocalPlayer.Character
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			if hrp then obj:Set(hrp.Position) end
		end, { LayoutOrder = 9, Size = fieldW() })
	end
	local function render()
		for _, k in ipairs(keys) do boxes[k].Text = tostring(math.floor(obj.Value[k] * 100 + 0.5) / 100) end
	end
	function obj:Set(v, silent)
		local t
		if typeof(v) == "Vector3" then t = { X = v.X, Y = v.Y, Z = v.Z }
		elseif typeof(v) == "Vector2" then t = { X = v.X, Y = v.Y, Z = 0 }
		elseif type(v) == "table" then t = { X = tonumber(v.X or v[1]) or 0, Y = tonumber(v.Y or v[2]) or 0, Z = tonumber(v.Z or v[3]) or 0 }
		else return end
		self.Value = t
		render()
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:GetVector() return Vector3.new(self.Value.X, self.Value.Y, self.Value.Z) end
	obj:Set(o.Default or Vector3.zero, true)
	reg(obj, o)
	return obj
end

-- ------------------------------------------------------------------ DateTime (Date | Time)
IMPL.DateTime = function(sec, o)
	local mode = o.Mode == "Time" and "Time" or "Date"
	local keys = mode == "Date" and { "Year", "Month", "Day" } or { "Hour", "Minute", "Second" }
	local limits = {
		Year = { 1970, 2100 }, Month = { 1, 12 }, Day = { 1, 31 }, Hour = { 0, 23 }, Minute = { 0, 59 }, Second = { 0, 59 },
	}
	local row, body, title, nx = autoRow(sec, o, "DateTime")
	local vlbl = rightText(row, "", "SubText")
	local line = inline(body, nx, 62)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center, Parent = line })
	local obj = { Type = "DateTime", Mode = mode, Value = {}, _row = row, _title = title }
	local labels = {}
	local function daysIn(y, m) return os.date("*t", os.time({ year = y, month = m + 1, day = 0, hour = 12 })).day end
	local function text()
		local v = obj.Value
		if mode == "Date" then return string.format("%04d-%02d-%02d", v.Year, v.Month, v.Day) end
		return string.format("%02d:%02d:%02d", v.Hour, v.Minute, v.Second)
	end
	local function render()
		for k, l in pairs(labels) do l.Text = string.format(k == "Year" and "%04d" or "%02d", obj.Value[k]) end
		vlbl.Text = text()
	end
	function obj:Text() return text() end
	function obj:GetTable() return deepCopy(self.Value) end
	function obj:Set(v, silent)
		local t = {}
		if type(v) == "number" then
			local d = os.date("*t", v)
			t = mode == "Date" and { Year = d.year, Month = d.month, Day = d.day } or { Hour = d.hour, Minute = d.min, Second = d.sec }
		elseif type(v) == "table" then
			for _, k in ipairs(keys) do t[k] = tonumber(v[k] or v[k:lower()]) or self.Value[k] end
		else
			return
		end
		for _, k in ipairs(keys) do
			local lim = limits[k]
			t[k] = math.clamp(math.floor(t[k] or lim[1]), lim[1], lim[2])
		end
		if mode == "Date" then t.Day = math.min(t.Day, daysIn(t.Year, t.Month)) end
		self.Value = t
		render()
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Nudge(key, dir)
		local t = table.clone(self.Value)
		local lim = limits[key]
		if not lim then return end
		local hi = (key == "Day") and daysIn(t.Year, t.Month) or lim[2]
		local v = t[key] + (dir < 0 and -1 or 1)
		if v > hi then v = lim[1] elseif v < lim[1] then v = hi end
		t[key] = v
		self:Set(t)
	end
	for i, k in ipairs(keys) do
		local col = new("Frame", { Size = UDim2.fromOffset(k == "Year" and 56 or 44, 60), LayoutOrder = i, Parent = line })
		smallBtn(col, "▲", k == "Year" and 56 or 44, 16, function() obj:Nudge(k, 1) end, { Position = UDim2.fromOffset(0, 0) })
		local l = new("TextLabel", { Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 24), Fg = "Text", Font = FONT_BOLD, TextSize = 14, TextXAlignment = CENTER, Parent = col })
		labels[k] = l
		smallBtn(col, "▼", k == "Year" and 56 or 44, 16, function() obj:Nudge(k, -1) end, { Position = UDim2.fromOffset(0, 44) })
	end
	local d = o.Default
	obj.Value = mode == "Date" and { Year = 2000, Month = 1, Day = 1 } or { Hour = 0, Minute = 0, Second = 0 }
	obj:Set(d or os.time(), true)
	reg(obj, o)
	return obj
end

-- ------------------------------------------------------------------ Pin
IMPL.Pin = function(sec, o)
	local len = o.Length or 4
	local numeric = o.Numeric ~= false
	local row, body, title, nx = autoRow(sec, o, "Pin")
	local area = inline(body, nx, 36)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center, Parent = area })
	local cells = {}
	for i = 1, len do
		local c = new("Frame", { Size = UDim2.fromOffset(30, 36), Bg = "Hover", LayoutOrder = i, Parent = area })
		corner(c, 7)
		local st = stroke(c)
		local l = new("TextLabel", { Size = UDim2.fromScale(1, 1), Fg = "Text", Font = FONT_BOLD, TextSize = 16, TextXAlignment = CENTER, Parent = c })
		cells[i] = { frame = c, label = l, stroke = st }
	end
	local cap = new("TextBox", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, TextTransparency = 1, Text = "", ZIndex = 5, ClearTextOnFocus = false, Parent = area,
	})
	cap.TextXAlignment = CENTER
	local obj = { Type = "Pin", Value = "", _row = row, _title = title, Input = cap }
	local function clean(t)
		t = tostring(t or "")
		t = numeric and t:gsub("%D", "") or t:gsub("[^%w]", "")
		return t:sub(1, len)
	end
	local function render()
		local focus = cap:IsFocused()
		for i, c in ipairs(cells) do
			local ch = obj.Value:sub(i, i)
			c.label.Text = (ch ~= "" and o.Mask) and "•" or ch
			c.stroke.Color = (focus and i == math.min(#obj.Value + 1, len)) and Theme.Accent or Theme.Stroke
		end
	end
	function obj:Get() return self.Value end
	function obj:Set(t, silent)
		self.Value = clean(t)
		cap.Text = self.Value
		render()
		if silent then quiet(self) else
			fire(self, o)
			if #self.Value == len and o.OnComplete then task.spawn(o.OnComplete, self.Value) end
		end
	end
	connect(cap:GetPropertyChangedSignal("Text"), function()
		local c = clean(cap.Text)
		if c ~= cap.Text then cap.Text = c return end
		if c ~= obj.Value then obj:Set(c) end
	end)
	connect(cap.Focused, render)
	connect(cap.FocusLost, render)
	obj:Set(o.Default or "", true)
	reg(obj, o)
	return obj
end

-- ------------------------------------------------------------------ Input
IMPL.Input = function(sec, o)
	local numeric = o.Numeric == true
	local multi = o.Multiline == true or o.Type == "Textarea"
	local finished = o.Finished ~= false
	local row, body, title, nx, tb
	local st
	if multi then
		row, body, title, nx = autoRow(sec, o, "Input")
		tb = new("TextBox", {
			Size = U2(1, 0, 0, o.Height or 80), Bg = "Hover", Fg = "Text", Ph = "SubText", PlaceholderText = o.Placeholder or "", Text = "",
			TextSize = 12, MultiLine = true, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, ClipsDescendants = true,
			LayoutOrder = nx(), Parent = body,
		})
		corner(tb, 7)
		padding(tb, 10, 8, 10, 8)
		st = stroke(tb)
	else
		row = makeRow(sec, 31)
		indexItem(sec, o.Name, "Input", row, o.Icon)
		title = rowLabel(row, o.Name, SIDE_LABEL, rowIcon(row, o.Icon))
		tb = new("TextBox", {
			AnchorPoint = V2(1, 0.5), Position = U2(1, -10, 0.5, 0), Size = SIDE_BOX, Bg = "Hover", Fg = "Text", Ph = "SubText",
			PlaceholderText = o.Placeholder or "", Text = "", TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, ClipsDescendants = true, Parent = row,
		})
		round(tb)
		sideControl(tb)
		padding(tb, 12, 0, 12, 0)
		st = stroke(tb)
	end
	if o.ClearOnFocus or o.ClearTextOnFocus then tb.ClearTextOnFocus = true end
	local obj = { Type = "Input", Value = numeric and (o.Min or 0) or "", _row = row, _title = title, Input = tb }
	local function coerce(v)
		if numeric then
			local n = tonumber(v)
			if not n then return nil end
			n = math.clamp(n, o.Min or -math.huge, o.Max or math.huge)
			if o.Step then n = snapTo(n, o.Min or 0, o.Max or math.huge, o.Step) end
			return n
		end
		v = tostring(v or "")
		if o.MaxLength then v = v:sub(1, o.MaxLength) end
		return v
	end
	function obj:Text() return tb.Text end
	function obj:Set(v, silent)
		local c = coerce(v)
		if c == nil then tb.Text = tostring(self.Value) return end
		if o.Validate then
			local ok, msg = o.Validate(tostring(c))
			if ok == false then
				if msg then Library:Notify({ Title = self.Title or "Input", Content = tostring(msg), Icon = "info" }) end
				tb.Text = tostring(self.Value)
				return
			end
		end
		self.Value = c
		tb.Text = tostring(c)
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Submit(text) self:Set(text == nil and tb.Text or text) end
	connect(tb.Focused, function() tween(st, { Color = Theme.Accent }, 0.2) end)
	connect(tb.FocusLost, function()
		tween(st, { Color = Theme.Stroke }, 0.2)
		if finished then obj:Set(tb.Text) end
	end)
	if o.MaxLength then
		connect(tb:GetPropertyChangedSignal("Text"), function()
			if #tb.Text > o.MaxLength then tb.Text = tb.Text:sub(1, o.MaxLength) end
		end)
	end
	if not finished then
		connect(tb:GetPropertyChangedSignal("Text"), function() if tb:IsFocused() then obj:Set(tb.Text) end end)
	end
	obj:Set(o.Default ~= nil and o.Default or o.Value or (numeric and (o.Min or 0) or ""), true)
	reg(obj, o)
	return obj
end

IMPL.Textbox = function(sec, o)
	if o.Numeric or o.Validate or o.MaxLength or o.Multiline or o.Type == "Textarea" or o.Min or o.Max or o.Finished == false or o.Step then
		return IMPL.Input(sec, o)
	end
	local obj = ORIG.Textbox(sec, o)
	function obj:Text() return self.Input.Text end
	function obj:Submit(t) self:Set(t == nil and self.Input.Text or t) end
	return obj
end

-- ------------------------------------------------------------------ Timer
IMPL.Timer = function(sec, o)
	local mode = o.Mode == "Countdown" and "Countdown" or "Stopwatch"
	local duration = o.Duration or 60
	local row, body, title, nx = autoRow(sec, o, "Timer")
	local line = inline(body, nx, 34)
	local big = new("TextLabel", { Font = FONT_BOLD, TextSize = 22, Fg = "Text", Size = UDim2.new(1, -150, 1, 0), Parent = line })
	local obj = { Type = "Timer", Mode = mode, Value = mode == "Countdown" and duration or 0, _row = row, _title = title }
	local running, startedAt, base = false, 0, mode == "Countdown" and duration or 0
	local function now()
		if not running then return base end
		local dt = os.clock() - startedAt
		if mode == "Countdown" then return math.max(base - dt, 0) end
		return base + dt
	end
	local function render() big.Text = fmtTime(now(), true) end
	local function event(name)
		if o.Callback then task.spawn(o.Callback, name, now()) end
	end
	local playBtn, playLbl
	local function setPlayLabel() playLbl.Text = running and "Pause" or "Start" end
	function obj:GetTime() return now() end
	function obj:IsRunning() return running end
	function obj:Start()
		if running then return end
		if mode == "Countdown" and base <= 0 then base = duration end
		running, startedAt = true, os.clock()
		setPlayLabel()
		event("start")
	end
	function obj:Pause()
		if not running then return end
		base = now()
		running = false
		setPlayLabel()
		event("pause")
	end
	function obj:Toggle() if running then self:Pause() else self:Start() end end
	function obj:Reset()
		running = false
		base = mode == "Countdown" and duration or 0
		setPlayLabel()
		render()
		event("reset")
	end
	function obj:Set(sec_)
		base = math.max(tonumber(sec_) or 0, 0)
		if running then startedAt = os.clock() end
		render()
	end
	playBtn, playLbl = smallBtn(line, "Start", 64, 26, function() obj:Toggle() end, { AnchorPoint = V2(1, 0.5), Position = U2(1, -70, 0.5, 0) })
	smallBtn(line, "Reset", 64, 26, function() obj:Reset() end, { AnchorPoint = V2(1, 0.5), Position = U2(1, 0, 0.5, 0) })
	ticker(row, 0.1, function()
		render()
		obj.Value = now()
		if running and mode == "Countdown" and now() <= 0 then
			running, base = false, 0
			setPlayLabel()
			event("finish")
			if o.OnFinish then task.spawn(o.OnFinish) end
		end
	end)
	render()
	if o.AutoStart then obj:Start() end
	return obj
end

-- ------------------------------------------------------------------ Clock
IMPL.Clock = function(sec, o)
	local row, title = lineRow(sec, o, "Clock", 30)
	local mode = o.Mode == "Uptime" and "Uptime" or "Clock"
	local t0 = os.clock()
	local val = new("TextLabel", { AnchorPoint = V2(1, 0), Position = U2(1, -12, 0, 0), Size = UDim2.new(0.5, -12, 1, 0), TextXAlignment = RIGHT, Fg = "SubText", TextSize = 12, Parent = row })
	local obj = { Type = "Clock", _row = row, _title = title }
	function obj:Text()
		if mode == "Uptime" then return fmtTime(os.clock() - t0) end
		return os.date((o.UTC and "!" or "") .. (o.Format or "%H:%M:%S"))
	end
	ticker(row, 0.5, function() val.Text = obj:Text() end)
	val.Text = obj:Text()
	return obj
end

-- ------------------------------------------------------------------ ColorMixer
IMPL.ColorMixer = function(sec, o)
	local row, body, title, nx = autoRow(sec, o, "ColorMixer")
	local preview = new("Frame", { AnchorPoint = V2(1, 0), Position = U2(1, -12, 0, 8), Size = UDim2.fromOffset(34, 20), Parent = row })
	corner(preview, 5)
	stroke(preview)
	local obj = { Type = "ColorMixer", Value = Color3.new(1, 1, 1), _row = row, _title = title }
	local bars = {}
	local chans = { { "R", Color3.fromRGB(226, 72, 80) }, { "G", Color3.fromRGB(74, 190, 120) }, { "B", Color3.fromRGB(96, 165, 250) } }
	for i, ch in ipairs(chans) do
		local line = inline(body, nx, 20)
		new("TextLabel", { Text = ch[1], Fg = "SubText", Font = FONT_BOLD, TextSize = 11, Size = UDim2.fromOffset(14, 20), Parent = line })
		local num = new("TextLabel", { Text = "0", Fg = "SubText", TextSize = 11, AnchorPoint = V2(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(28, 20), TextXAlignment = RIGHT, Parent = line })
		local track = new("Frame", { AnchorPoint = V2(0, 0.5), Position = UDim2.new(0, 20, 0.5, 0), Size = UDim2.new(1, -56, 0, 4), Bg = "Stroke", Parent = line })
		round(track)
		local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = ch[2], Parent = track })
		round(fill)
		local k = new("Frame", { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(12, 12), Bg = "Text", ZIndex = 3, Parent = track })
		round(k)
		bars[i] = { fill = fill, knob = k, num = num }
		local hit = hitZone(line, { Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -48, 1, 0) })
		dragArea(hit, sec, function(pos)
			local v = relX(track, pos.X)
			local c = obj.Value
			local r, g, b = c.R, c.G, c.B
			if i == 1 then r = v elseif i == 2 then g = v else b = v end
			obj:Set(Color3.new(r, g, b))
		end)
	end
	local function render()
		local c = obj.Value
		preview.BackgroundColor3 = c
		local vals = { c.R, c.G, c.B }
		for i, b in ipairs(bars) do
			b.fill.Size = UDim2.fromScale(vals[i], 1)
			b.knob.Position = UDim2.fromScale(vals[i], 0.5)
			b.num.Text = tostring(math.floor(vals[i] * 255 + 0.5))
		end
	end
	function obj:Set(v, silent)
		v = hexColor(v)
		if not v then return end
		self.Value = v
		render()
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Save() return self.Value end
	obj:Set(o.Default or Theme.Accent, true)
	reg(obj, o)
	return obj
end

-- ------------------------------------------------------------------ full-width action buttons
local function actionRow(sec, o, kind, h)
	local row = makeRow(sec, h or 34)
	indexItem(sec, o.Name or kind, kind, row, o.Icon)
	return row
end

local function btnColor(style)
	style = tostring(style or ""):lower()
	if style == "danger" or style == "destructive" then return STATUS.Danger end
	if style == "success" then return STATUS.Success end
	if style == "warning" then return STATUS.Warning end
	return Theme.Accent
end

-- HoldButton: hold to fire
IMPL.HoldButton = function(sec, o)
	local row = actionRow(sec, o, "HoldButton")
	local dur = o.Duration or 1
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.55, Parent = row })
	corner(fill, 8)
	paint(function() fill.BackgroundColor3 = btnColor(o.Style) end)
	local lbl = new("TextLabel", { Text = o.Name or "Hold", Font = FONT_BOLD, Fg = "Text", TextSize = 12, Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, Parent = row })
	new("TextLabel", { Text = string.format("hold %.1fs", dur), Fg = "SubText", TextSize = 10, AnchorPoint = V2(1, 0.5), Position = U2(1, -10, 0.5, 0), Size = UDim2.fromOffset(60, 14), TextXAlignment = RIGHT, Parent = row })
	local hit = hitZone(row, { Size = UDim2.fromScale(1, 1), ZIndex = 5 })
	local obj = { Type = "HoldButton", _row = row, _title = lbl }
	local holding, tok = false, 0
	connect(hit.InputBegan, function(i)
		if i.UserInputType ~= MB1 and i.UserInputType ~= TOUCH then return end
		if not grabFree() or holding then return end
		holding = true
		tok += 1
		local my = tok
		local t0 = os.clock()
		local con
		con = i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End or i.UserInputState == Enum.UserInputState.Cancel then
				holding = false
				con:Disconnect()
			end
		end)
		task.spawn(function()
			while holding and tok == my do
				local f = math.clamp((os.clock() - t0) / dur, 0, 1)
				fill.Size = UDim2.fromScale(f, 1)
				if f >= 1 then
					holding = false
					con:Disconnect()
					if o.Callback then task.spawn(o.Callback) end
					break
				end
				task.wait()
			end
			if tok == my then tween(fill, { Size = UDim2.fromScale(0, 1) }, 0.25) end
		end)
	end)
	function obj:Press() if o.Callback then task.spawn(o.Callback) end end
	return obj
end

-- SlideConfirm: drag the handle to the end
IMPL.SlideConfirm = function(sec, o)
	local row = actionRow(sec, o, "SlideConfirm", 38)
	local H = 28
	local track = new("Frame", { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -16, 0, H), Bg = "Hover", Parent = row })
	round(track)
	stroke(track)
	local fill = new("Frame", { Size = UDim2.fromOffset(H, H), Bg = "Accent", BackgroundTransparency = 0.6, Parent = track })
	round(fill)
	local lbl = new("TextLabel", { Text = (o.Name or "Slide to confirm"), Fg = "SubText", TextSize = 12, Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, Parent = track })
	local knob = new("Frame", { Size = UDim2.fromOffset(H, H), Bg = "Accent", ZIndex = 3, Parent = track })
	round(knob)
	new("TextLabel", { Text = "»", Fg = "AccentText", Font = FONT_BOLD, TextSize = 16, Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, ZIndex = 4, Parent = knob })
	local hit = hitZone(track, { Size = UDim2.fromScale(1, 1), ZIndex = 5 })
	local obj = { Type = "SlideConfirm", _row = row, _title = lbl }
	local function setF(f)
		local w = math.max(track.AbsoluteSize.X / math.max(getScale(), 0.05) - H, 1)
		knob.Position = UDim2.fromOffset(f * w, 0)
		fill.Size = UDim2.fromOffset(f * w + H, H)
	end
	local frac = 0
	dragArea(hit, sec, function(pos)
		local sc = math.max(getScale(), 0.05)
		local hpx = H * sc
		frac = math.clamp((pos.X - track.AbsolutePosition.X - hpx / 2) / math.max(track.AbsoluteSize.X - hpx, 1), 0, 1)
		setF(frac)
	end, function()
		if frac >= 0.95 and o.Callback then task.spawn(o.Callback) end
		frac = 0
		local w = math.max(track.AbsoluteSize.X / math.max(getScale(), 0.05) - H, 1)
		tween(knob, { Position = UDim2.fromOffset(0, 0) }, 0.3, Enum.EasingStyle.Back)
		tween(fill, { Size = UDim2.fromOffset(H, H) }, 0.3)
	end)
	function obj:Press() if o.Callback then task.spawn(o.Callback) end end
	return obj
end

-- CooldownButton: locks itself after every press
IMPL.CooldownButton = function(sec, o)
	local row = actionRow(sec, o, "CooldownButton")
	local cd = o.Cooldown or 5
	local bar = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.6, Parent = row })
	corner(bar, 8)
	paint(function() bar.BackgroundColor3 = btnColor(o.Style) end)
	local lbl = new("TextLabel", { Text = o.Name or "Run", Font = FONT_BOLD, Fg = "Text", TextSize = 12, Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, Parent = row })
	local hit = hitZone(row, { Size = UDim2.fromScale(1, 1), ZIndex = 5 })
	local obj = { Type = "CooldownButton", _row = row, _title = lbl }
	local readyAt = 0
	local tok = 0
	function obj:Remaining() return math.max(readyAt - os.clock(), 0) end
	function obj:IsReady() return os.clock() >= readyAt end
	function obj:Reset()
		readyAt = 0
		tok += 1
		lbl.Text = o.Name or "Run"
		bar.Size = UDim2.fromScale(0, 1)
	end
	function obj:Press()
		if not self:IsReady() then return false end
		readyAt = os.clock() + cd
		tok += 1
		local my = tok
		if o.Callback then task.spawn(o.Callback) end
		task.spawn(function()
			while tok == my and os.clock() < readyAt do
				local left = readyAt - os.clock()
				bar.Size = UDim2.fromScale(left / cd, 1)
				lbl.Text = string.format("%s  (%.1fs)", o.Name or "Run", left)
				task.wait(0.05)
			end
			if tok == my then self:Reset() end
		end)
		return true
	end
	onClick(hit, function() obj:Press() end, true)
	onHover(hit, function() tween(row, { BackgroundColor3 = Theme.Hover }, 0.12) end, function() tween(row, { BackgroundColor3 = Theme.Element }, 0.18) end)
	return obj
end

-- MenuButton: a button that opens a menu of actions
IMPL.MenuButton = function(sec, o)
	local row = actionRow(sec, o, "MenuButton")
	local lbl = new("TextLabel", { Text = o.Name or "Menu", Font = FONT_BOLD, Fg = "Text", TextSize = 12, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -40, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
	makeIcon(row, "chevron", 12, "SubText", { AnchorPoint = V2(1, 0.5), Position = U2(1, -12, 0.5, 0) })
	local hit = hitZone(row, { Size = UDim2.fromScale(1, 1), ZIndex = 5 })
	local obj = { Type = "MenuButton", Items = o.Items or {}, _row = row, _title = lbl }
	function obj:SetItems(items) self.Items = items or {} end
	onHover(hit, function() tween(row, { BackgroundColor3 = Theme.Hover }, 0.12) end, function() tween(row, { BackgroundColor3 = Theme.Element }, 0.18) end)
	onClick(hit, function()
		local entries = {}
		for _, it in ipairs(obj.Items) do
			if it.Type == "Divider" then entries[#entries + 1] = { Divider = true }
			else entries[#entries + 1] = { Title = tostring(it.Title or "Item"), Icon = it.Icon, Danger = it.Danger, Item = it, Description = it.Description } end
		end
		popupList(sec, row, entries, {
			MaxVisible = 8,
			OnPick = function(e)
				if e.Item.Callback then task.spawn(e.Item.Callback) end
				if o.Callback then task.spawn(o.Callback, e.Title) end
			end,
		})
	end)
	return obj
end

-- IconButtons: row of small icon buttons
IMPL.IconButtons = function(sec, o)
	local size = o.Size or 30
	local row = makeRow(sec, size + 12)
	indexItem(sec, o.Name or "IconButtons", "IconButtons", row)
	local title
	if o.Name then title = rowLabel(row, o.Name, U2(0.4, 0, 1, 0)) end
	local holder = new("Frame", { AnchorPoint = V2(1, 0.5), Position = U2(1, -10, 0.5, 0), Size = UDim2.fromOffset(0, size), AutomaticSize = AutoX, Parent = row })
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = holder })
	local obj = { Type = "IconButtons", _row = row, _title = title, Buttons = {} }
	for i, b in ipairs(toList(o.Buttons)) do
		local f = new("Frame", { Size = UDim2.fromOffset(size, size), Bg = "Hover", LayoutOrder = i, Parent = holder })
		corner(f, 7)
		stroke(f)
		makeIcon(f, b.Icon, math.floor(size * 0.5), "SubText", { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
		local h = hitZone(f, { ZIndex = 4 })
		onHover(h, function() tween(f, { BackgroundColor3 = Theme.Stroke }, 0.1) end, function() tween(f, { BackgroundColor3 = Theme.Hover }, 0.15) end)
		onClick(h, function() if b.Callback then task.spawn(b.Callback) end end, true)
		obj.Buttons[i] = f
	end
	return obj
end

-- ButtonRow: several buttons sharing one line
IMPL.ButtonRow = function(sec, o)
	local defs = o.Buttons or o
	local row = makeRow(sec, 34)
	row.BackgroundTransparency = 1
	local tl = row:FindFirstChild("TopLight")
	if tl then tl:Destroy() end
	indexItem(sec, defs[1] and (defs[1].Title or defs[1].Name) or "Buttons", "ButtonRow", row)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = row })
	local n = #defs
	local obj = { Type = "ButtonRow", _row = row, Buttons = {} }
	for i, d in ipairs(defs) do
		local primary = tostring(d.Style or d.Variant or ""):lower()
		local isP = BTN_PRIMARY[primary]
		local f = new("Frame", { Size = UDim2.new(1 / n, -6 * (n - 1) / n, 1, 0), Bg = isP and "Accent" or "Element", LayoutOrder = i, Parent = row })
		corner(f, 8)
		stroke(f)
		local color = isP and (primary == "primary" and nil or btnColor(primary)) or nil
		if color then paint(function() f.BackgroundColor3 = btnColor(primary) end) end
		local x = 0
		local lbl = new("TextLabel", {
			Text = tostring(d.Title or d.Name or "Button"), Font = FONT_BOLD, Fg = isP and "AccentText" or "Text", TextSize = 12,
			Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, TextTruncate = Enum.TextTruncate.AtEnd, Parent = f,
		})
		if d.Icon then
			lbl.Position = UDim2.fromOffset(12, 0)
			lbl.Size = UDim2.new(1, -12, 1, 0)
			makeIcon(f, d.Icon, 14, isP and "AccentText" or "SubText", { AnchorPoint = V2(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0) })
		end
		local hit = hitZone(f, { ZIndex = 4 })
		local b = { Frame = f, Label = lbl, Def = d }
		obj.Buttons[i] = b
		local armed = false
		onHover(hit, function() tween(f, { BackgroundTransparency = 0.15 }, 0.1) end, function() tween(f, { BackgroundTransparency = 0 }, 0.15) end)
		onClick(hit, function()
			if b.Locked or b.Loading then return end
			if d.Confirm and not armed then
				armed = true
				local old = lbl.Text
				lbl.Text = type(d.Confirm) == "string" and d.Confirm or "Sure?"
				task.delay(2.5, function() armed = false lbl.Text = d.Title or old end)
				return
			end
			armed = false
			if d.Callback then task.spawn(d.Callback) end
		end, true)
	end
	function obj:Press(i) local d = defs[i] if d and d.Callback then task.spawn(d.Callback) end end
	function obj:SetButtonTitle(i, t) local b = self.Buttons[i] if b then b.Label.Text = tostring(t) end end
	function obj:SetButtonLocked(i, l) local b = self.Buttons[i] if b then b.Locked = l b.Frame.BackgroundTransparency = l and 0.6 or 0 end end
	function obj:SetButtonLoading(i, on) local b = self.Buttons[i] if b then b.Loading = on b.Label.TextTransparency = on and 0.6 or 0 end end
	function obj:SetButtonBadge(i, t)
		local b = self.Buttons[i]
		if not b then return end
		if b.Badge then b.Badge:Destroy() b.Badge = nil end
		if t and t ~= "" then
			local p = pill(b.Frame, tostring(t), "Accent", 14)
			p.AnchorPoint = V2(1, 0)
			p.Position = U2(1, -4, 0, 3)
			p.ZIndex = 5
			b.Badge = p
		end
	end
	function obj:Matches(q)
		q = tostring(q):lower()
		for _, d in ipairs(defs) do if tostring(d.Title or d.Name or ""):lower():find(q, 1, true) then return true end end
		return false
	end
	return obj
end

-- ============================================================================
-- Display elements: Hero, Banner, Callout, Marquee, Badges, Stats, Loader, Code, Table, charts, Steps ...
-- ============================================================================
local function flowBox(parent, order, gap)
	local box = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = order, Parent = parent })
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Wraps = true, Padding = UDim.new(0, gap or 5), SortOrder = Enum.SortOrder.LayoutOrder, Parent = box })
	return box
end

local function levelColor(f)
	if f < 0.5 then return STATUS.Success:Lerp(STATUS.Warning, f * 2) end
	return STATUS.Warning:Lerp(STATUS.Danger, (f - 0.5) * 2)
end

-- ------------------------------------------------------------------ Callout
IMPL.Callout = function(sec, o)
	local kinds = { info = "Info", success = "Success", warning = "Warning", error = "Error" }
	local kind = kinds[tostring(o.Type or "Info"):lower()] or "Info"
	local row, body, _, nx = autoRow(sec, { Name = o.Title }, "Callout", true)
	local bar = new("Frame", { Size = UDim2.new(0, 3, 1, -12), Position = UDim2.fromOffset(6, 6), Parent = row })
	round(bar)
	local tl = new("TextLabel", { Font = FONT_BOLD, TextSize = 12, Text = o.Title or "", Size = U2(1, 0, 0, 16), LayoutOrder = nx(), Visible = (o.Title ~= nil and o.Title ~= ""), Parent = body })
	local tx = textLabel(body, tostring(o.Text or o.Content or o.Description or ""), 11, "SubText", { LayoutOrder = nx() })
	local obj = { Type = "Callout", _row = row, _title = tl, Value = tx.Text, Kind = kind }
	local function paintK()
		local c = toColor(obj.Kind == "Info" and "Info" or obj.Kind)
		bar.BackgroundColor3 = c
		tl.TextColor3 = c
		row.BackgroundColor3 = Theme.Element:Lerp(c, 0.1)
	end
	paint(paintK)
	function obj:SetTitle(t) tl.Text = tostring(t) tl.Visible = t ~= "" end
	function obj:SetText(t) tx.Text = tostring(t) self.Value = tx.Text end
	function obj:SetType(k) self.Kind = kinds[tostring(k):lower()] or "Info" paintK() end
	function obj:Matches(q) return (tl.Text .. " " .. tx.Text):lower():find(tostring(q):lower(), 1, true) ~= nil end
	return obj
end

-- ------------------------------------------------------------------ Hero
IMPL.Hero = function(sec, o)
	local H = o.Height or 132
	local row = makeRow(sec, H)
	indexItem(sec, o.Title or "Hero", "Hero", row)
	row.ClipsDescendants = true
	local glow = new("Frame", { AnchorPoint = V2(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(180, 120), Bg = "Accent", BackgroundTransparency = 0.8, Parent = row })
	new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1) }), Rotation = 45, Parent = glow })
	local dot = new("Frame", { Position = UDim2.fromOffset(16, 18), Size = UDim2.fromOffset(8, 8), Parent = row })
	round(dot)
	local colorKey = o.Color or "Success"
	paint(function() dot.BackgroundColor3 = toColor(colorKey) end)
	local eyebrow = new("TextLabel", { Text = string.upper(o.Eyebrow or ""), Fg = "SubText", Font = FONT_BOLD, TextSize = 10, Position = UDim2.fromOffset(30, 14), Size = UDim2.new(1, -46, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
	local tl = new("TextLabel", { Text = o.Title or "", Fg = "Text", Font = FONT_BOLD, TextSize = 22, Position = UDim2.fromOffset(16, 36), Size = UDim2.new(1, -32, 0, 30), TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
	local tx = new("TextLabel", { Text = o.Text or "", Fg = "SubText", TextSize = 12, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(16, 70), Size = UDim2.new(1, -32, 1, -78), Parent = row })
	task.spawn(function()
		while alive(dot) do
			tween(dot, { BackgroundTransparency = 0.6 }, 0.9, Enum.EasingStyle.Sine)
			task.wait(0.9)
			tween(dot, { BackgroundTransparency = 0 }, 0.9, Enum.EasingStyle.Sine)
			task.wait(0.9)
		end
	end)
	local obj = { Type = "Hero", _row = row, _title = tl }
	function obj:SetEyebrow(t) eyebrow.Text = string.upper(tostring(t)) end
	function obj:SetTitle(t) tl.Text = tostring(t) end
	function obj:SetText(t) tx.Text = tostring(t) end
	return obj
end

-- ------------------------------------------------------------------ Banner
IMPL.Banner = function(sec, o)
	local row, body, _, nx = autoRow(sec, { Name = o.Title }, "Banner", true)
	local colorKey = o.Color or "Accent"
	paint(function() row.BackgroundColor3 = Theme.Element:Lerp(toColor(colorKey), 0.14) end)
	stroke(row)
	local holder = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = nx(), Parent = body })
	local px = 0
	if o.Image then
		local m = Util.Marker(holder, o.Image, 48, false)
		if m then px = 58 end
	end
	local tl = new("TextLabel", { Text = o.Title or "", Fg = "Text", Font = FONT_BOLD, TextSize = 15, Position = UDim2.fromOffset(px, 0), Size = UDim2.new(1, -px, 0, 20), TextTruncate = Enum.TextTruncate.AtEnd, Parent = holder })
	local tx = textLabel(holder, tostring(o.Text or ""), 11, "SubText", { Position = UDim2.fromOffset(px, 22), Size = UDim2.new(1, -px, 0, 0) })
	if o.Button then
		local w = math.ceil(textWidth(o.Button, 11, FONT_BOLD)) + 28
		local wrap = inline(body, nx, 26)
		local f = smallBtn(wrap, o.Button, w, 26, function() if o.Callback then task.spawn(o.Callback) end end, { BgKey = "Accent", FgKey = "AccentText" })
		paint(function() f.BackgroundColor3 = toColor(colorKey) end)
	end
	local obj = { Type = "Banner", _row = row, _title = tl }
	function obj:SetTitle(t) tl.Text = tostring(t) end
	function obj:SetText(t) tx.Text = tostring(t) end
	return obj
end

-- ------------------------------------------------------------------ Marquee
IMPL.Marquee = function(sec, o)
	local H = o.Height or 24
	local row = makeRow(sec, H)
	indexItem(sec, tostring(o.Text or "Marquee"), "Marquee", row)
	row.ClipsDescendants = true
	local lbl = new("TextLabel", { Text = tostring(o.Text or ""), TextSize = 12, Size = UDim2.new(0, 10, 1, 0), AutomaticSize = AutoX, Parent = row })
	local colorKey = o.Color or "TextDim"
	paint(function() lbl.TextColor3 = toColor(colorKey, Theme.SubText) end)
	local speed = o.Speed or 40
	local obj = { Type = "Marquee", _row = row, Value = lbl.Text }
	local tok = 0
	local function run()
		tok += 1
		local my = tok
		task.spawn(function()
			while alive(row) and tok == my do
				local cw = row.AbsoluteSize.X / math.max(getScale(), 0.05)
				local tw = math.max(textWidth(lbl.Text, 12, FONT), 4)
				lbl.Position = UDim2.fromOffset(cw, 0)
				local t = tween(lbl, { Position = UDim2.fromOffset(-tw, 0) }, (cw + tw) / speed, Enum.EasingStyle.Linear)
				t.Completed:Wait()
			end
		end)
	end
	function obj:SetText(t) lbl.Text = tostring(t) self.Value = lbl.Text run() end
	function obj:Matches(q) return lbl.Text:lower():find(tostring(q):lower(), 1, true) ~= nil end
	task.defer(run)
	return obj
end

-- ------------------------------------------------------------------ Badges
IMPL.Badges = function(sec, o)
	local row, body, title, nx = autoRow(sec, o, "Badges", o.Name == nil)
	local box = flowBox(body, nx(), 5)
	local obj = { Type = "Badges", Value = {}, _row = row, _title = title }
	local function build()
		for _, c in ipairs(box:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		for i, it in ipairs(obj.Value) do
			local f = pill(box, tostring(it.Text), it.Color or "Accent", 20)
			f.LayoutOrder = i
		end
	end
	local function norm(it)
		if type(it) == "table" then return { Text = it.Text or it.Title, Color = it.Color } end
		return { Text = tostring(it) }
	end
	function obj:Set(items) self.Value = {} for _, it in ipairs(toList(items)) do self.Value[#self.Value + 1] = norm(it) end build() end
	function obj:Add(it) self.Value[#self.Value + 1] = norm(it) build() end
	obj:Set(o.Items)
	return obj
end

-- ------------------------------------------------------------------ Stats / LiveStats
local function statTiles(body, order, cols, items)
	local box = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = order, Parent = body })
	new("UIGridLayout", { CellSize = UDim2.new(1 / cols, -6 + 6 / cols, 0, 46), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = box })
	local tiles = {}
	for i, it in ipairs(items) do
		local f = new("Frame", { Bg = "Card", LayoutOrder = i, Parent = box })
		corner(f, 8)
		stroke(f)
		local v = new("TextLabel", { Text = "-", Font = FONT_BOLD, TextSize = 15, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -20, 0, 20), TextTruncate = Enum.TextTruncate.AtEnd, Parent = f })
		local t = new("TextLabel", { Text = tostring(it.Title or ""), Fg = "SubText", TextSize = 10, Position = UDim2.fromOffset(10, 26), Size = UDim2.new(1, -20, 0, 14), TextTruncate = Enum.TextTruncate.AtEnd, Parent = f })
		tiles[i] = { Frame = f, Value = v, Title = t, Item = it }
		paint(function() v.TextColor3 = toColor(it.Color or "Text", Theme.Text) end)
	end
	return box, tiles
end

IMPL.Stats = function(sec, o)
	local row, body, title, nx = autoRow(sec, o, "Stats", o.Name == nil)
	local obj = { Type = "Stats", Value = {}, _row = row, _title = title }
	local box
	local tiles
	local function show(t, it) t.Value.Text = tostring(it.Value or "-") .. (it.Suffix or "") end
	function obj:Set(items)
		if box then box:Destroy() end
		items = toList(items)
		self.Value = deepCopy(items)
		box, tiles = statTiles(body, 50, o.Columns or 2, items)
		for i, t in ipairs(tiles) do show(t, items[i]) end
	end
	function obj:SetStat(name, value)
		for i, it in ipairs(self.Value) do
			if it.Title == name then
				it.Value = value
				show(tiles[i], it)
			end
		end
	end
	obj:Set(o.Items)
	return obj
end

IMPL.LiveStats = function(sec, o)
	local items = toList(o.Items)
	local row, body, _, nx = autoRow(sec, { Name = o.Name }, "LiveStats", o.Name == nil)
	local cols = o.Columns or math.min(math.max(#items, 1), 4)
	local box, tiles = statTiles(body, 50, cols, items)
	local obj = { Type = "LiveStats", _row = row }
	ticker(row, o.Interval or 0.5, function()
		for _, t in ipairs(tiles) do
			if t.Item.Read then
				local ok, v = pcall(t.Item.Read)
				t.Value.Text = ok and tostring(v) or "-"
			end
		end
	end)
	return obj
end

-- ------------------------------------------------------------------ Loader
IMPL.Loader = function(sec, o)
	local row = makeRow(sec, 32)
	indexItem(sec, o.Text or "Loader", "Loader", row)
	local ic = new("TextLabel", { Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(12, 6), TextSize = 16, Font = FONT_BOLD, TextXAlignment = CENTER, Parent = row })
	local lbl = new("TextLabel", { Text = o.Text or "", Fg = "Text", TextSize = 12, Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -52, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
	local obj = { Type = "Loader", _row = row, _title = lbl, State = "loading" }
	local spin
	local function apply()
		if spin then spin:Cancel() spin = nil end
		ic.Rotation = 0
		if obj.State == "loading" then
			ic.Text = "◌"
			ic.TextColor3 = Theme.Accent
			spin = TweenService:Create(ic, TweenInfo.new(0.9, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = 360 })
			spin:Play()
		elseif obj.State == "done" then
			ic.Text, ic.TextColor3 = "✓", STATUS.Success
		else
			ic.Text, ic.TextColor3 = "✕", STATUS.Danger
		end
	end
	paint(apply)
	function obj:SetText(t) lbl.Text = tostring(t) end
	function obj:SetStatus(state, text)
		self.State = state or "loading"
		if text then lbl.Text = tostring(text) end
		apply()
	end
	function obj:Loading(t) self:SetStatus("loading", t) end
	function obj:Done(t) self:SetStatus("done", t) end
	function obj:Fail(t) self:SetStatus("error", t) end
	obj.State = o.State or "loading"
	apply()
	return obj
end

-- ------------------------------------------------------------------ Code
IMPL.Code = function(sec, o)
	local row, body, title, nx = autoRow(sec, o, "Code")
	local lines = o.Lines or 6
	local box = new("Frame", { Size = U2(1, 0, 0, lines * 14 + 12), Bg = "Card", LayoutOrder = nx(), ClipsDescendants = true, Parent = body })
	corner(box, 7)
	stroke(box)
	local obj = { Type = "Code", Value = tostring(o.Code or ""), _row = row, _title = title }
	local sc, tb
	if o.Editable then
		sc = new("ScrollingFrame", { Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(), AutomaticCanvasSize = AutoY, ScrollBarThickness = 2, Sb = "Stroke", Parent = box })
		tb = new("TextBox", {
			Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, Fg = "Text", TextSize = 11, Font = Enum.Font.Code, MultiLine = true, TextWrapped = false,
			TextYAlignment = Enum.TextYAlignment.Top, Text = obj.Value, ClearTextOnFocus = false, Parent = sc,
		})
		padding(tb, 8, 6, 8, 6)
	else
		sc = new("ScrollingFrame", { Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.XY, ScrollBarThickness = 2, Sb = "Stroke", Parent = box })
		tb = new("TextLabel", {
			Size = U2(0, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.XY, Fg = "Text", TextSize = 11, Font = Enum.Font.Code, TextWrapped = false,
			TextYAlignment = Enum.TextYAlignment.Top, Text = obj.Value, Parent = sc,
		})
		padding(tb, 8, 6, 8, 6)
	end
	tb.Font = Enum.Font.Code
	TextObjs[tb] = nil
	local line = inline(body, nx, 24)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Right, Parent = line })
	smallBtn(line, "Copy", 56, 22, function()
		Library:Copy(obj.Value)
		if o.OnCopy then task.spawn(o.OnCopy) end
	end)
	if o.Editable and o.OnSave then
		smallBtn(line, "Save", 56, 22, function()
			obj.Value = tb.Text
			local ok, msg = o.OnSave(tb.Text)
			Library:Notify({ Title = ok == false and "Not saved" or "Saved", Content = tostring(msg or ""), Icon = "info" })
		end)
	end
	function obj:Set(code) self.Value = tostring(code) tb.Text = self.Value end
	function obj:Open() end
	return obj
end

-- ------------------------------------------------------------------ Table
IMPL.Table = function(sec, o)
	local row, body, title, nx = autoRow(sec, o, "Table")
	local cols = toList(o.Columns)
	local widths = o.Widths or {}
	local total = 0
	for i = 1, #cols do total += widths[i] or 1 end
	local box = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, Bg = "Card", LayoutOrder = nx(), Parent = body })
	corner(box, 7)
	stroke(box)
	listLayout(box, 0)
	local obj = { Type = "Table", Value = {}, _row = row, _title = title }
	local function line(cells, i, header)
		local r = new("Frame", { Size = U2(1, 0, 0, 24), LayoutOrder = i, BackgroundTransparency = 1, Parent = box })
		if not header and i % 2 == 0 then
			r.BackgroundTransparency = 0.6
			bind(r, "BackgroundColor3", "Hover")
		end
		local x = 0
		for c = 1, #cols do
			local w = (widths[c] or 1) / total
			new("TextLabel", {
				Text = tostring(cells[c] == nil and "" or cells[c]), Fg = header and "SubText" or "Text", Font = header and FONT_BOLD or FONT, TextSize = 11,
				Position = UDim2.new(x, 8, 0, 0), Size = UDim2.new(w, -10, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r,
			})
			x += w
		end
	end
	local function build()
		for _, c in ipairs(box:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		line(cols, 0, true)
		for i, r in ipairs(obj.Value) do line(r, i, false) end
	end
	function obj:SetRows(rows) self.Value = deepCopy(toList(rows)) build() end
	function obj:AddRow(r) self.Value[#self.Value + 1] = deepCopy(r) build() end
	function obj:Clear() self.Value = {} build() end
	obj:SetRows(o.Rows)
	return obj
end

-- ------------------------------------------------------------------ Graph (live bars)
IMPL.Graph = function(sec, o)
	local points = o.Points or 40
	local H = o.Height or 70
	local row, body, title, nx = autoRow(sec, o, "Graph")
	local vlbl = rightText(row, "", "SubText")
	local area = new("Frame", { Size = U2(1, 0, 0, H), Bg = "Card", LayoutOrder = nx(), ClipsDescendants = true, Parent = body })
	corner(area, 7)
	stroke(area)
	local obj = { Type = "Graph", Value = {}, _row = row, _title = title }
	local colorKey = o.Color or "Accent"
	local bars = {}
	local function text(v)
		if o.Format then return tostring(o.Format(v)) end
		return (o.Prefix or "") .. string.format("%." .. (o.Step or 1) .. "f", v) .. (o.Suffix or "")
	end
	local function build()
		for _, b in ipairs(bars) do b:Destroy() end
		bars = {}
		local data = obj.Value
		local lo, hi = o.Min or 0, o.Max
		if not hi then
			hi = 0
			for _, v in ipairs(data) do hi = math.max(hi, v) end
			if hi <= lo then hi = lo + 1 end
		end
		local w = 1 / points
		for i, v in ipairs(data) do
			local f = math.clamp((v - lo) / math.max(hi - lo, 1e-9), 0, 1)
			local b = new("Frame", { AnchorPoint = V2(0, 1), Position = UDim2.new((i - 1 + (points - #data)) * w, 1, 1, -2), Size = UDim2.new(w, -2, f, -2), Parent = area })
			paint(function() b.BackgroundColor3 = toColor(colorKey) end)
			bars[#bars + 1] = b
		end
		vlbl.Text = #data > 0 and text(data[#data]) or ""
	end
	function obj:Text(v) return text(v or self.Value[#self.Value] or 0) end
	function obj:_trim() while #self.Value > points do table.remove(self.Value, 1) end end
	function obj:Push(v) self.Value[#self.Value + 1] = tonumber(v) or 0 self:_trim() build() end
	function obj:SetData(list) self.Value = {} for _, v in ipairs(toList(list)) do self.Value[#self.Value + 1] = tonumber(v) or 0 end self:_trim() build() end
	function obj:Clear() self.Value = {} build() end
	function obj:Get() return self.Value end
	obj:SetData(o.Values)
	return obj
end

-- ------------------------------------------------------------------ BarChart
IMPL.BarChart = function(sec, o)
	local row, body, title, nx = autoRow(sec, o, "BarChart")
	local box = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = nx(), Parent = body })
	listLayout(box, 5)
	local obj = { Type = "BarChart", Value = {}, _row = row, _title = title }
	local function text(v) return o.Format and tostring(o.Format(v)) or (tostring(math.floor(v * 100 + 0.5) / 100) .. (o.Suffix or "")) end
	local function build()
		for _, c in ipairs(box:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		local max = o.Max
		if not max then
			max = 0
			for _, it in ipairs(obj.Value) do max = math.max(max, it.Value) end
			if max <= 0 then max = 1 end
		end
		for i, it in ipairs(obj.Value) do
			local r = new("Frame", { Size = U2(1, 0, 0, 18), LayoutOrder = i, Parent = box })
			new("TextLabel", { Text = tostring(it.Title), Fg = "SubText", TextSize = 11, Size = UDim2.fromOffset(70, 18), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
			local tr = new("Frame", { Position = UDim2.fromOffset(76, 5), Size = UDim2.new(1, -140, 0, 8), Bg = "Stroke", Parent = r })
			round(tr)
			local f = new("Frame", { Size = UDim2.fromScale(math.clamp(it.Value / max, 0, 1), 1), Parent = tr })
			round(f)
			paint(function() f.BackgroundColor3 = toColor(it.Color or "Accent") end)
			new("TextLabel", { Text = text(it.Value), Fg = "Text", TextSize = 11, AnchorPoint = V2(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(60, 18), TextXAlignment = RIGHT, Parent = r })
		end
	end
	function obj:Set(items) self.Value = deepCopy(toList(items)) build() end
	function obj:SetValue(name, v)
		for _, it in ipairs(self.Value) do if it.Title == name then it.Value = v end end
		build()
	end
	obj:Set(o.Items)
	return obj
end

-- ------------------------------------------------------------------ Ring / Gauge / Donut (circle of small bars)
local function ringBars(parent, size, count, sweep)
	local bars = {}
	local r = size / 2 - 6
	for i = 1, count do
		local a
		if sweep >= 360 then a = (i - 1) / count * 360 else a = -sweep / 2 + (i - 1) / math.max(count - 1, 1) * sweep end
		local rad = math.rad(a)
		local b = new("Frame", {
			AnchorPoint = V2(0.5, 0.5), Position = UDim2.new(0.5, r * math.sin(rad), 0.5, -r * math.cos(rad)), Size = UDim2.fromOffset(3, 8),
			Rotation = a, BackgroundColor3 = Theme.Stroke, Parent = parent,
		})
		bars[i] = b
	end
	return bars
end

IMPL.Ring = function(sec, o)
	local size = o.Size or 84
	local count = o.Segments or 40
	local sweep = o.Sweep or 360
	local max = o.Max or 100
	local row, body, title, nx = autoRow(sec, o, "Ring")
	local holder = inline(body, nx, size)
	local ring = new("Frame", { AnchorPoint = V2(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(size, size), Parent = holder })
	local bars = ringBars(ring, size, count, sweep)
	local center = new("TextLabel", { Size = UDim2.fromScale(1, 1), Font = FONT_BOLD, Fg = "Text", TextSize = 14, TextXAlignment = CENTER, Parent = ring })
	local obj = { Type = o.Sweep and o.Sweep < 360 and "Gauge" or "Ring", Value = 0, _row = row, _title = title }
	local function render()
		local f = obj.Value / math.max(max, 1e-9)
		local lit = math.floor(f * count + 0.5)
		for i, b in ipairs(bars) do
			if i <= lit then
				b.BackgroundColor3 = o.Colors and levelColor(i / count) or toColor(o.Color or "Accent")
			else
				b.BackgroundColor3 = Theme.Stroke
			end
		end
		if o.Format then center.Text = tostring(o.Format(obj.Value, max))
		elseif o.Text then center.Text = tostring(o.Text)
		else center.Text = string.format("%d", math.floor(f * 100 + 0.5)) .. (o.Suffix or "%") end
	end
	paint(render)
	function obj:Set(v, silent)
		self.Value = math.clamp(tonumber(v) or 0, 0, max)
		render()
		if silent then quiet(self) else fire(self, o) end
	end
	obj:Set(o.Default or o.Value or 0, true)
	return obj
end

IMPL.Donut = function(sec, o)
	local size = o.Size or 96
	local count = 48
	local row, body, title, nx = autoRow(sec, o, "Donut")
	local holder = inline(body, nx, size)
	local ring = new("Frame", { Size = UDim2.fromOffset(size, size), Parent = holder })
	local bars = ringBars(ring, size, count, 360)
	local legend = new("Frame", { Position = UDim2.fromOffset(size + 14, 0), Size = UDim2.new(1, -(size + 14), 1, 0), Parent = holder })
	listLayout(legend, 3)
	local obj = { Type = "Donut", Value = {}, _row = row, _title = title }
	local function build()
		for _, c in ipairs(legend:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		local total = 0
		for _, it in ipairs(obj.Value) do total += math.max(it.Value, 0) end
		local idx = 0
		for i, it in ipairs(obj.Value) do
			local n = total > 0 and math.floor(math.max(it.Value, 0) / total * count + 0.5) or 0
			local col = hexColor(it.Color) or toColor(it.Color or "Accent")
			for _ = 1, n do
				idx += 1
				if bars[idx] then bars[idx].BackgroundColor3 = col end
			end
			local l = new("Frame", { Size = UDim2.new(1, 0, 0, 16), LayoutOrder = i, Parent = legend })
			local d = new("Frame", { Position = UDim2.fromOffset(0, 4), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = col, Parent = l })
			round(d)
			new("TextLabel", { Text = tostring(it.Title), Fg = "Text", TextSize = 11, Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -60, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = l })
			local pct = total > 0 and math.floor(it.Value / total * 100 + 0.5) or 0
			new("TextLabel", { Text = pct .. (o.Suffix or "%"), Fg = "SubText", TextSize = 11, AnchorPoint = V2(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(44, 16), TextXAlignment = RIGHT, Parent = l })
		end
		for i = idx + 1, count do bars[i].BackgroundColor3 = Theme.Stroke end
	end
	function obj:Set(items) self.Value = deepCopy(toList(items)) build() end
	function obj:SetValue(name, v)
		for _, it in ipairs(self.Value) do if it.Title == name then it.Value = v end end
		build()
	end
	obj:Set(o.Items)
	return obj
end

-- ------------------------------------------------------------------ Meter
IMPL.Meter = function(sec, o)
	local max, segs = o.Max or 100, o.Segments or 10
	local row, body, title, nx = autoRow(sec, o, "Meter")
	local vlbl = rightText(row, "", "SubText")
	local line = inline(body, nx, 10)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, Parent = line })
	local cells = {}
	for i = 1, segs do
		local c = new("Frame", { Size = UDim2.new(1 / segs, -3 * (segs - 1) / segs, 1, 0), BackgroundColor3 = Theme.Stroke, LayoutOrder = i, Parent = line })
		corner(c, 2)
		cells[i] = c
	end
	local obj = { Type = "Meter", Value = 0, _row = row, _title = title }
	local function render()
		local lit = math.floor(obj.Value / max * segs + 0.5)
		for i, c in ipairs(cells) do
			if i <= lit then c.BackgroundColor3 = o.Colors == false and Theme.Accent or levelColor((i - 1) / math.max(segs - 1, 1))
			else c.BackgroundColor3 = Theme.Stroke end
		end
		vlbl.Text = tostring(math.floor(obj.Value / max * 100 + 0.5)) .. (o.Suffix or "%")
	end
	paint(render)
	function obj:Set(v, silent)
		self.Value = math.clamp(tonumber(v) or 0, 0, max)
		render()
		if silent then quiet(self) else fire(self, o) end
	end
	obj:Set(o.Default or o.Value or 0, true)
	return obj
end

-- ------------------------------------------------------------------ Heatmap
IMPL.Heatmap = function(sec, o)
	local cols, rows_ = o.Columns or 12, o.Rows or 7
	local cell = o.Cell or 14
	local max = o.Max or 1
	local row, body, title, nx = autoRow(sec, o, "Heatmap")
	local grid = new("Frame", { Size = U2(1, 0, 0, rows_ * (cell + 3)), LayoutOrder = nx(), Parent = body })
	local cells = {}
	local obj = { Type = "Heatmap", Value = {}, _row = row, _title = title }
	for c = 1, cols do
		for r = 1, rows_ do
			local f = new("Frame", { Position = UDim2.fromOffset((c - 1) * (cell + 3), (r - 1) * (cell + 3)), Size = UDim2.fromOffset(cell, cell), BackgroundColor3 = Theme.Element, Parent = grid })
			corner(f, 3)
			cells[(c - 1) * rows_ + r] = f
		end
	end
	local colorKey = o.Color or "Accent"
	local function render()
		for i, f in ipairs(cells) do
			local v = math.clamp((obj.Value[i] or 0) / max, 0, 1)
			f.BackgroundColor3 = Theme.Hover:Lerp(toColor(colorKey), v)
		end
	end
	paint(render)
	function obj:Set(values) self.Value = {} for i, v in ipairs(toList(values)) do self.Value[i] = tonumber(v) or 0 end render() end
	function obj:SetCell(i, v) self.Value[i] = tonumber(v) or 0 render() end
	obj:Set(o.Values)
	return obj
end

-- ------------------------------------------------------------------ Shortcuts
IMPL.Shortcuts = function(sec, o)
	local row, body, title, nx = autoRow(sec, o, "Shortcuts")
	local box = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = nx(), Parent = body })
	listLayout(box, 4)
	local obj = { Type = "Shortcuts", Items = {}, _row = row, _title = title }
	local function build()
		for _, c in ipairs(box:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		for i, it in ipairs(obj.Items) do
			local r = new("Frame", { Size = U2(1, 0, 0, 24), LayoutOrder = i, Parent = box })
			local keys = new("Frame", { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AutoX, Parent = r })
			new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), VerticalAlignment = Enum.VerticalAlignment.Center, Parent = keys })
			for _, k in ipairs(toList(it.Keys)) do
				local w = math.ceil(textWidth(k, 10, FONT_BOLD)) + 12
				local cap = new("Frame", { Size = UDim2.fromOffset(w, 20), Bg = "Hover", Parent = keys })
				corner(cap, 5)
				stroke(cap)
				new("TextLabel", { Text = tostring(k), Fg = "Text", Font = FONT_BOLD, TextSize = 10, Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, Parent = cap })
			end
			new("TextLabel", { Text = tostring(it.Text or ""), Fg = "SubText", TextSize = 11, AnchorPoint = V2(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0.5, 0, 1, 0), TextXAlignment = RIGHT, TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
		end
	end
	function obj:SetItems(items) self.Items = toList(items) build() end
	function obj:Matches(q)
		q = tostring(q):lower()
		for _, it in ipairs(self.Items) do if tostring(it.Text or ""):lower():find(q, 1, true) then return true end end
		return tostring(self.Title or ""):lower():find(q, 1, true) ~= nil
	end
	obj:SetItems(o.Items)
	return obj
end

-- ------------------------------------------------------------------ Changelog
IMPL.Changelog = function(sec, o)
	local row, body, title, nx = autoRow(sec, o, "Changelog")
	local box = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = nx(), Parent = body })
	listLayout(box, 8)
	local obj = { Type = "Changelog", Value = {}, _row = row, _title = title }
	local function build()
		for _, c in ipairs(box:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		for i, e in ipairs(obj.Value) do
			local f = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = i, Parent = box })
			listLayout(f, 3)
			local head = new("Frame", { Size = U2(1, 0, 0, 18), LayoutOrder = 0, Parent = f })
			local vl = new("TextLabel", { Text = tostring(e.Version or ""), Fg = "Text", Font = FONT_BOLD, TextSize = 13, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AutoX, Parent = head })
			local x = math.ceil(textWidth(vl.Text, 13, FONT_BOLD)) + 8
			if e.Tag then
				local p = pill(head, tostring(e.Tag), e.TagColor or "Accent", 16)
				p.Position = UDim2.fromOffset(x, 1)
				x += p.Size.X.Offset + 6
			end
			new("TextLabel", { Text = tostring(e.Date or ""), Fg = "SubText", TextSize = 10, Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -x, 1, 0), Parent = head })
			for j, it in ipairs(toList(e.Items)) do
				textLabel(f, "• " .. tostring(it), 11, "SubText", { LayoutOrder = j })
			end
		end
	end
	function obj:SetEntries(list) self.Value = deepCopy(toList(list)) build() end
	function obj:AddEntry(e) table.insert(self.Value, 1, deepCopy(e)) build() end
	obj:SetEntries(o.Entries)
	return obj
end

-- ------------------------------------------------------------------ Accordion
IMPL.Accordion = function(sec, o)
	local row, body, title, nx = autoRow(sec, o, "Accordion", o.Name == nil)
	local box = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = nx(), Parent = body })
	listLayout(box, 3)
	local obj = { Type = "Accordion", Items = {}, Opened = {}, _row = row, _title = title }
	local function build()
		for _, c in ipairs(box:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		for i, it in ipairs(obj.Items) do
			local open = obj.Opened[i]
			local f = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, Bg = "Card", LayoutOrder = i, Parent = box })
			corner(f, 7)
			listLayout(f, 0)
			local head = new("TextButton", { Size = U2(1, 0, 0, 28), LayoutOrder = 1, Parent = f })
			new("TextLabel", { Text = tostring(it.Title), Fg = "Text", Font = FONT_BOLD, TextSize = 12, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -34, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = head })
			makeIcon(head, "chevron", 12, "SubText", { AnchorPoint = V2(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Rotation = open and 180 or 0 })
			if open then
				local t = textLabel(f, tostring(it.Text or ""), 11, "SubText", { LayoutOrder = 2 })
				padding(t, 10, 0, 10, 8)
			end
			onClick(head, function() obj:Toggle(i) end)
		end
	end
	function obj:Open(i) if not self.Opened[i] then self:Toggle(i) end end
	function obj:Close(i) if self.Opened[i] then self:Toggle(i) end end
	function obj:Toggle(i)
		local was = self.Opened[i]
		if not o.Multiple then self.Opened = {} end
		self.Opened[i] = not was or nil
		build()
	end
	function obj:SetItems(items) self.Items = toList(items) self.Opened = {} build() end
	obj:SetItems(o.Items)
	local d = o.Default
	if type(d) == "number" then obj.Opened[d] = true elseif type(d) == "table" then for _, i in ipairs(d) do obj.Opened[i] = true end end
	build()
	return obj
end

-- ------------------------------------------------------------------ Steps
IMPL.Steps = function(sec, o)
	local items = toList(o.Items)
	local n = #items
	local row, body, title, nx = autoRow(sec, o, "Steps")
	local area = inline(body, nx, 48)
	local obj = { Type = "Steps", Value = o.Current or 1, _row = row, _title = title }
	local nodes = {}
	for i, it in ipairs(items) do
		local cx = n == 1 and 0.5 or (i - 0.5) / n
		if i < n then
			local ln = new("Frame", { Position = UDim2.new(cx, 14, 0, 13), Size = UDim2.new(1 / n, -28, 0, 2), Bg = "Stroke", Parent = area })
			nodes[i] = { line = ln }
		else
			nodes[i] = {}
		end
		local c = new("Frame", { AnchorPoint = V2(0.5, 0), Position = UDim2.new(cx, 0, 0, 0), Size = UDim2.fromOffset(26, 26), Bg = "Hover", Parent = area })
		round(c)
		local st = stroke(c)
		local num = new("TextLabel", { Text = tostring(i), Font = FONT_BOLD, TextSize = 11, Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, Parent = c })
		local t = new("TextLabel", { Text = tostring(type(it) == "table" and (it.Title or it.Name) or it), TextSize = 10, AnchorPoint = V2(0.5, 0), Position = UDim2.new(cx, 0, 0, 30), Size = UDim2.new(1 / n, -4, 0, 14), TextXAlignment = CENTER, TextTruncate = Enum.TextTruncate.AtEnd, Parent = area })
		nodes[i].circle, nodes[i].num, nodes[i].stroke, nodes[i].title = c, num, st, t
		if o.Clickable then
			local h = hitZone(c, { ZIndex = 4 })
			onClick(h, function() obj:Set(i) end, true)
		end
	end
	local function render()
		for i, nd in ipairs(nodes) do
			local done, cur = i < obj.Value, i == obj.Value
			nd.circle.BackgroundColor3 = (done or cur) and Theme.Accent or Theme.Hover
			nd.num.TextColor3 = (done or cur) and Theme.AccentText or Theme.SubText
			nd.num.Text = done and "✓" or tostring(i)
			nd.title.TextColor3 = cur and Theme.Text or Theme.SubText
			if nd.line then nd.line.BackgroundColor3 = done and Theme.Accent or Theme.Stroke end
		end
	end
	paint(render)
	function obj:Set(i, silent)
		self.Value = math.clamp(math.floor(tonumber(i) or 1), 1, math.max(n, 1))
		render()
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Next() self:Set(self.Value + 1) end
	function obj:Prev() self:Set(self.Value - 1) end
	obj:Set(o.Current or 1, true)
	return obj
end

-- ------------------------------------------------------------------ Pager
IMPL.Pager = function(sec, o)
	local pages = o.Pages or 1
	local row, title = lineRow(sec, o, "Pager", 34)
	local box = new("Frame", { AnchorPoint = V2(1, 0.5), Position = U2(1, -10, 0.5, 0), Size = UDim2.fromOffset(0, 24), AutomaticSize = AutoX, Parent = row })
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = box })
	local obj = { Type = "Pager", Value = 1, Pages = pages, _row = row, _title = title }
	local function build()
		for _, c in ipairs(box:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		local order = 0
		local function btn(text, fn, active)
			order += 1
			local f = smallBtn(box, text, math.max(24, math.ceil(textWidth(text, 11, FONT_BOLD)) + 12), 24, fn, { LayoutOrder = order, BgKey = active and "Accent" or "Hover", FgKey = active and "AccentText" or "Text" })
		end
		btn("‹", function() obj:Prev() end)
		local from = math.max(1, math.min(obj.Value - 2, obj.Pages - 4))
		local to = math.min(obj.Pages, from + 4)
		for p = from, to do btn(tostring(p), function() obj:Set(p) end, p == obj.Value) end
		btn("›", function() obj:Next() end)
	end
	function obj:Set(p, silent)
		self.Value = math.clamp(math.floor(tonumber(p) or 1), 1, math.max(self.Pages, 1))
		build()
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Next() self:Set(self.Value + 1) end
	function obj:Prev() self:Set(self.Value - 1) end
	function obj:SetPages(n) self.Pages = math.max(1, math.floor(n)) self:Set(self.Value, true) end
	obj:Set(o.Default or 1, true)
	reg(obj, o)
	return obj
end

-- ------------------------------------------------------------------ Leaderboard
IMPL.Leaderboard = function(sec, o)
	local max = o.Max or 10
	local sort = o.Sort ~= false
	local row, body, title, nx = autoRow(sec, o, "Leaderboard")
	local box = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = nx(), Parent = body })
	listLayout(box, 2)
	local obj = { Type = "Leaderboard", Value = {}, _row = row, _title = title }
	local function fmt(v) return o.Format and tostring(o.Format(v)) or (tostring(v) .. (o.Suffix or "")) end
	local function build()
		for _, c in ipairs(box:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		for i, e in ipairs(obj.Value) do
			if i > max then break end
			local me = e.Name == LocalPlayer.Name or e.Name == LocalPlayer.DisplayName
			local r = new("Frame", { Size = U2(1, 0, 0, 24), Bg = me and "Soft" or "Card", LayoutOrder = i, Parent = box })
			corner(r, 6)
			local medal = i == 1 and STATUS.Warning or (i == 2 and Color3.fromRGB(190, 195, 205) or (i == 3 and Color3.fromRGB(205, 127, 80) or nil))
			local n = new("TextLabel", { Text = tostring(i), Font = FONT_BOLD, TextSize = 11, Size = UDim2.fromOffset(26, 24), TextXAlignment = CENTER, Fg = "SubText", Parent = r })
			if medal then n.TextColor3 = medal end
			new("TextLabel", { Text = tostring(e.Name), Fg = me and "Accent" or "Text", Font = me and FONT_BOLD or FONT, TextSize = 12, Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -100, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
			new("TextLabel", { Text = fmt(e.Value), Fg = "SubText", TextSize = 11, AnchorPoint = V2(1, 0), Position = UDim2.new(1, -8, 0, 0), Size = UDim2.fromOffset(70, 24), TextXAlignment = RIGHT, Parent = r })
		end
	end
	local function resort()
		if sort then table.sort(obj.Value, function(a, b) return (tonumber(a.Value) or 0) > (tonumber(b.Value) or 0) end) end
		build()
	end
	function obj:Set(entries) self.Value = deepCopy(toList(entries)) resort() end
	function obj:SetScore(name, v)
		for _, e in ipairs(self.Value) do if e.Name == name then e.Value = v resort() return end end
		self.Value[#self.Value + 1] = { Name = name, Value = v }
		resort()
	end
	function obj:Remove(name)
		for i, e in ipairs(self.Value) do if e.Name == name then table.remove(self.Value, i) break end end
		resort()
	end
	function obj:Clear() self.Value = {} build() end
	obj:Set(o.Entries)
	return obj
end

-- ============================================================================
-- Media and social elements: Image, Gallery, Video, Viewport, Embed, Discord, PlayerCard, Avatars
-- ============================================================================
local function setImage(img, spec)
	local r = Util.ResolveImage(spec)
	if not r then img.Image = "" return end
	if r.Icon then
		local entry = Icons[r.Icon]
		img.Image = (entry and tostring(entry[1]):find("^rbxasset")) and entry[1] or ""
	else
		img.Image = r.Image or ""
	end
	if r.RectSize then
		img.ImageRectOffset = r.RectOffset or Vector2.new()
		img.ImageRectSize = r.RectSize
	else
		img.ImageRectOffset, img.ImageRectSize = Vector2.new(), Vector2.new()
	end
end

IMPL.Image = function(sec, o)
	local row, body, title, nx = autoRow(sec, o, "Image", o.Name == nil)
	local holder = new("Frame", { Size = U2(1, 0, 0, o.Height or 120), Bg = "Card", LayoutOrder = nx(), ClipsDescendants = true, Parent = body })
	corner(holder, o.Radius or 8)
	if o.AspectRatio then
		local ratio = o.AspectRatio
		if type(ratio) == "string" then
			local a, b = ratio:match("(%d+%.?%d*):(%d+%.?%d*)")
			ratio = (tonumber(a) or 16) / (tonumber(b) or 9)
		end
		holder.Size = U2(1, 0, 0, 0)
		new("UIAspectRatioConstraint", { AspectRatio = ratio, DominantAxis = Enum.DominantAxis.Width, Parent = holder })
	end
	local img = new("ImageLabel", { Size = UDim2.fromScale(1, 1), ScaleType = o.ScaleType or Enum.ScaleType.Crop, Parent = holder })
	setImage(img, o.Image)
	local obj = { Type = "Image", Value = o.Image, _row = row, _title = title }
	function obj:Set(image) self.Value = image setImage(img, image) end
	function obj:Matches() return false end
	return obj
end

IMPL.Gallery = function(sec, o)
	local row, body, title, nx = autoRow(sec, o, "Gallery")
	local H = o.Height or 140
	local holder = new("Frame", { Size = U2(1, 0, 0, H), Bg = "Card", LayoutOrder = nx(), ClipsDescendants = true, Parent = body })
	corner(holder, 8)
	local img = new("ImageLabel", { Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, Parent = holder })
	local cap = new("TextLabel", { Text = "", Fg = "Text", TextSize = 11, AnchorPoint = V2(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 0.4, BackgroundColor3 = Color3.new(0, 0, 0), TextColor3 = Color3.new(1, 1, 1), Visible = false, Parent = holder })
	padding(cap, 8, 0, 8, 0)
	local dots = new("Frame", { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.fromOffset(0, 8), AutomaticSize = AutoX, Parent = holder })
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), Parent = dots })
	local obj = { Type = "Gallery", Images = {}, Value = 1, _row = row, _title = title }
	local loop = o.Loop ~= false
	local function build()
		for _, c in ipairs(dots:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		for i = 1, #obj.Images do
			local d = new("Frame", { Size = UDim2.fromOffset(6, 6), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = i == obj.Value and 0 or 0.6, Parent = dots })
			round(d)
		end
		local it = obj.Images[obj.Value]
		if it then
			setImage(img, it.Image)
			cap.Text = it.Caption or ""
			cap.Visible = it.Caption ~= nil and it.Caption ~= ""
		end
	end
	function obj:SetImages(list)
		self.Images = {}
		for _, v in ipairs(toList(list)) do
			if type(v) == "table" and (v.Image ~= nil or v.Caption ~= nil) then self.Images[#self.Images + 1] = { Image = v.Image, Caption = v.Caption }
			else self.Images[#self.Images + 1] = { Image = v } end
		end
		local imgs = {}
		for _, it in ipairs(self.Images) do imgs[#imgs + 1] = it.Image end
		Util.Preload(imgs)
		self.Value = math.clamp(self.Value, 1, math.max(#self.Images, 1))
		build()
	end
	function obj:Set(i, silent)
		if #self.Images == 0 then return end
		self.Value = math.clamp(math.floor(tonumber(i) or 1), 1, #self.Images)
		build()
		if silent then quiet(self) else fire(self, o) end
	end
	function obj:Move(dir)
		local n = #self.Images
		if n == 0 then return end
		local i = self.Value + (dir < 0 and -1 or 1)
		if i < 1 then i = loop and n or 1 elseif i > n then i = loop and 1 or n end
		self:Set(i)
	end
	local function arrow(dir)
		local b = new("Frame", { AnchorPoint = V2(dir < 0 and 0 or 1, 0.5), Position = U2(dir < 0 and 0 or 1, dir < 0 and 6 or -6, 0.5, 0), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, ZIndex = 3, Parent = holder })
		round(b)
		new("TextLabel", { Text = dir < 0 and "‹" or "›", TextColor3 = Color3.new(1, 1, 1), TextSize = 18, Font = FONT_BOLD, Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, ZIndex = 4, Parent = b })
		local h = hitZone(b, { ZIndex = 5 })
		onClick(h, function() obj:Move(dir) end, true)
	end
	arrow(-1)
	arrow(1)
	obj:SetImages(o.Images)
	if o.Default then obj.Value = o.Default build() end
	if o.Interval then
		ticker(row, o.Interval, function() obj:Move(1) end)
	end
	reg(obj, o)
	return obj
end

IMPL.Video = function(sec, o)
	local row, body, title, nx = autoRow(sec, o, "Video")
	local frame = new("VideoFrame", { Size = U2(1, 0, 0, o.Height or 160), BackgroundColor3 = Color3.new(0, 0, 0), LayoutOrder = nx(), Looped = o.Looped == true, Volume = o.Volume or 0.5, Parent = body })
	corner(frame, 8)
	local obj = { Type = "Video", Value = o.Playing == true, _row = row, _title = title, Frame = frame }
	local function src(s)
		s = tostring(s or "")
		if tonumber(s) then s = "rbxassetid://" .. s end
		frame.Video = s
	end
	src(o.Video)
	local btn, lbl
	local bar
	if o.Controls ~= false then
		local line = inline(body, nx, 24)
		btn, lbl = smallBtn(line, "Play", 56, 22, function() obj:SetPlaying(not frame.Playing) end)
		local track = new("Frame", { Position = UDim2.fromOffset(64, 9), Size = UDim2.new(1, -64, 0, 4), Bg = "Stroke", Parent = line })
		round(track)
		bar = new("Frame", { Size = UDim2.fromScale(0, 1), Bg = "Accent", Parent = track })
		round(bar)
		local hit = hitZone(line, { Position = UDim2.fromOffset(64, 0), Size = UDim2.new(1, -64, 1, 0) })
		dragArea(hit, sec, function(pos)
			if frame.TimeLength > 0 then frame.TimePosition = relX(track, pos.X) * frame.TimeLength end
		end)
		ticker(row, 0.2, function()
			if frame.TimeLength > 0 then bar.Size = UDim2.fromScale(frame.TimePosition / frame.TimeLength, 1) end
			lbl.Text = frame.Playing and "Pause" or "Play"
		end)
	end
	function obj:SetVideo(s) src(s) end
	function obj:SetLooped(l) frame.Looped = l and true or false end
	function obj:SetVolume(v) frame.Volume = math.clamp(v, 0, 1) end
	function obj:SetHeight(h) frame.Size = U2(1, 0, 0, h) end
	function obj:SetPlaying(p)
		self.Value = p and true or false
		if p then frame:Play() else frame:Pause() end
		if lbl then lbl.Text = p and "Pause" or "Play" end
		if o.Callback then task.spawn(o.Callback, self.Value) end
	end
	function obj:Play() self:SetPlaying(true) end
	function obj:Pause() self:SetPlaying(false) end
	if o.Playing then task.defer(function() obj:SetPlaying(true) end) end
	return obj
end

IMPL.Viewport = function(sec, o)
	local row, body, title, nx = autoRow(sec, o, "Viewport")
	local vp = new("ViewportFrame", { Size = U2(1, 0, 0, o.Height or 160), BackgroundTransparency = 0, LayoutOrder = nx(), Parent = body })
	vp.BackgroundColor3 = Theme.Card
	paint(function() vp.BackgroundColor3 = Theme.Card end)
	corner(vp, 8)
	local world = Instance.new("WorldModel")
	world.Parent = vp
	local cam = Instance.new("Camera")
	cam.Parent = vp
	vp.CurrentCamera = cam
	local obj = { Type = "Viewport", Interactive = o.Interactive == true, _row = row, _title = title }
	local yaw, pitch, dist, center = 0.6, 0.3, 8, Vector3.zero
	local own = o.Camera
	local function place()
		if own then return end
		local dir = Vector3.new(math.sin(yaw) * math.cos(pitch), math.sin(pitch), math.cos(yaw) * math.cos(pitch))
		cam.CFrame = CFrame.lookAt(center + dir * dist, center)
	end
	function obj:Focus()
		local model = world:FindFirstChildWhichIsA("Model") or world:FindFirstChildWhichIsA("BasePart")
		if not model then return end
		local cf, size
		if model:IsA("Model") then cf, size = model:GetBoundingBox() else cf, size = model.CFrame, model.Size end
		center = cf.Position
		dist = math.max(size.Magnitude * 0.9, 2)
		place()
	end
	function obj:SetObject(inst)
		for _, c in ipairs(world:GetChildren()) do c:Destroy() end
		if typeof(inst) ~= "Instance" then return end
		local ok, clone = pcall(function()
			local wasArchivable = inst.Archivable
			inst.Archivable = true
			local c = inst:Clone()
			inst.Archivable = wasArchivable
			return c
		end)
		if not ok or not clone then return end
		if clone:IsA("BasePart") or clone:IsA("Model") then
			clone.Parent = world
		else
			local m = Instance.new("Model")
			for _, ch in ipairs(clone:GetChildren()) do ch.Parent = m end
			m.Parent = world
		end
		if o.AutoFocus ~= false then self:Focus() end
	end
	function obj:SetCamera(c) own = c if c then vp.CurrentCamera = c else vp.CurrentCamera = cam place() end end
	function obj:SetInteractive(i) self.Interactive = i and true or false end
	function obj:SetHeight(h) vp.Size = U2(1, 0, 0, h) end
	local hit = hitZone(vp, { Size = UDim2.fromScale(1, 1), ZIndex = 3 })
	local lx, ly = 0, 0
	dragArea(hit, sec, function(pos, began)
		if not obj.Interactive or own then return end
		if began then lx, ly = pos.X, pos.Y return end
		yaw -= (pos.X - lx) * 0.01
		pitch = math.clamp(pitch + (pos.Y - ly) * 0.01, -1.4, 1.4)
		lx, ly = pos.X, pos.Y
		place()
	end)
	if own then vp.CurrentCamera = own end
	obj:SetObject(o.Object)
	place()
	return obj
end

IMPL.Embed = function(sec, o)
	local row, body, _, nx = autoRow(sec, { Name = o.Name }, "Embed", o.Name == nil)
	local holder = new("Frame", { Size = U2(1, 0, 0, o.Height or 120), LayoutOrder = nx(), Parent = body })
	local obj = { Type = "Embed", _row = row, Instance = nil }
	function obj:SetInstance(g)
		self.Instance = g
		if typeof(g) == "Instance" and g:IsA("GuiObject") then
			g.Parent = holder
			if o.Resize ~= false then
				g.Position = UDim2.new()
				g.Size = UDim2.fromScale(1, 1)
			end
		end
	end
	function obj:SetHeight(h) holder.Size = U2(1, 0, 0, h) end
	function obj:Matches() return false end
	obj:SetInstance(o.Instance)
	return obj
end

local function inviteLink(inv)
	inv = tostring(inv or "")
	if inv:find("^https?://") then return inv end
	return "https://discord.gg/" .. inv
end

IMPL.Discord = function(sec, o)
	local row = makeRow(sec, 56)
	indexItem(sec, o.Name or "Discord", "Discord", row)
	local tile = new("Frame", { Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(36, 36), BackgroundColor3 = Color3.fromRGB(88, 101, 242), Parent = row })
	corner(tile, 9)
	if o.Icon then makeIcon(tile, o.Icon, 20, nil, { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = Color3.new(1, 1, 1) }) else
		new("TextLabel", { Text = "D", TextColor3 = Color3.new(1, 1, 1), Font = FONT_BOLD, TextSize = 18, Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, Parent = tile })
	end
	local nameL = new("TextLabel", { Text = o.Name or "Discord", Fg = "Text", Font = FONT_BOLD, TextSize = 13, Position = UDim2.fromOffset(56, 9), Size = UDim2.new(1, -150, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
	new("TextLabel", { Text = o.Description or "Join our community", Fg = "SubText", TextSize = 11, Position = UDim2.fromOffset(56, 28), Size = UDim2.new(1, -150, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
	local obj = { Type = "Discord", Invite = o.Invite, _row = row, _title = nameL }
	function obj:SetInvite(i) self.Invite = i end
	function obj:Link() return inviteLink(self.Invite) end
	function obj:Join()
		local link = self:Link()
		Library:Copy(link)
		Library:Notify({ Title = o.Name or "Discord", Content = "Invite link copied", Icon = "link" })
		if o.Callback then task.spawn(o.Callback, link) end
	end
	local bw = math.ceil(textWidth(o.Button or "Join", 11, FONT_BOLD)) + 28
	smallBtn(row, o.Button or "Join", bw, 26, function() obj:Join() end, { AnchorPoint = V2(1, 0.5), Position = U2(1, -10, 0.5, 0), BgKey = "Accent", FgKey = "AccentText" })
	return obj
end

local function userInfo(target)
	if typeof(target) == "Instance" and target:IsA("Player") then return target.UserId, target.Name, target.DisplayName end
	if type(target) == "number" then return target, nil, nil end
	if type(target) == "string" then
		local p = Players:FindFirstChild(target)
		if p then return p.UserId, p.Name, p.DisplayName end
		if tonumber(target) then return tonumber(target) end
		local ok, id = pcall(Players.GetUserIdFromNameAsync, Players, target)
		if ok then return id, target, target end
	end
	return LocalPlayer.UserId, LocalPlayer.Name, LocalPlayer.DisplayName
end

IMPL.PlayerCard = function(sec, o)
	local row = makeRow(sec, 56)
	indexItem(sec, o.Name or "Player", "PlayerCard", row)
	local img = new("ImageLabel", { Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(40, 40), Bg = "Hover", Parent = row })
	round(img)
	local dn = new("TextLabel", { Fg = "Text", Font = FONT_BOLD, TextSize = 13, Position = UDim2.fromOffset(60, 8), Size = UDim2.new(1, -72, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
	local un = new("TextLabel", { Fg = "SubText", TextSize = 11, Position = UDim2.fromOffset(60, 27), Size = UDim2.new(1, -72, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
	local obj = { Type = "PlayerCard", _row = row, _title = dn }
	function obj:SetPlayer(target)
		local id, name, display = userInfo(target)
		self.UserId = id
		img.Image = Util.Thumb("AvatarHeadShot", id, 150)
		dn.Text = o.Name or display or name or "Player"
		un.Text = string.format("@%s  ·  %d", name or "…", id)
		if not name then
			task.spawn(function()
				local ok, n = pcall(Players.GetNameFromUserIdAsync, Players, id)
				if ok and un.Parent then
					un.Text = string.format("@%s  ·  %d", n, id)
					if not o.Name then dn.Text = n end
				end
			end)
		end
	end
	obj:SetPlayer(o.Player)
	return obj
end

IMPL.Avatars = function(sec, o)
	local size = o.Size or 32
	local maxShow = o.Max or 6
	local row, body, title, nx = autoRow(sec, o, "Avatars", o.Name == nil)
	local line = inline(body, nx, size)
	local obj = { Type = "Avatars", Value = {}, _row = row, _title = title }
	local function build()
		for _, c in ipairs(line:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		local list = obj.Value
		for i, p in ipairs(list) do
			if i > maxShow then break end
			local f = new("ImageLabel", { Position = UDim2.fromOffset((i - 1) * (size * 0.7), 0), Size = UDim2.fromOffset(size, size), Bg = "Hover", Image = Util.Thumb("AvatarHeadShot", (userInfo(p)), 150), ZIndex = i, Parent = line })
			round(f)
			stroke(f, "Element", 2)
		end
		if #list > maxShow then
			local f = new("Frame", { Position = UDim2.fromOffset(maxShow * (size * 0.7), 0), Size = UDim2.fromOffset(size, size), Bg = "Soft", ZIndex = maxShow + 1, Parent = line })
			round(f)
			new("TextLabel", { Text = "+" .. (#list - maxShow), Fg = "Accent", Font = FONT_BOLD, TextSize = 11, Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, Parent = f })
		end
	end
	function obj:SetPlayers(list) self.Value = toList(list) build() end
	obj:SetPlayers(o.Players)
	return obj
end

-- ============================================================================
-- Containers (Group, Columns), the Oasis kind registry and Section / Tab / Window / Library API
-- ============================================================================
IMPL.ProgressBar = IMPL.Progress

local function subSection(sec, name, content, card)
	return setmetatable({
		Tab = sec.Tab, Name = name, Content = content, Scroll = sec.Scroll, Order = 0, Window = sec.Window, Card = card,
	}, Section)
end

IMPL.Group = function(sec, o)
	local title = o.Name or o.Title or "Group"
	local open = o.Opened == true or o.Open == true
	local card = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, Bg = "Card", LayoutOrder = sec:_next(), ClipsDescendants = true, Parent = sec.Content })
	corner(card, 9)
	stroke(card)
	listLayout(card, 0)
	indexItem(sec, title, "Group", card, o.Icon)
	local head = new("Frame", { Size = U2(1, 0, 0, o.Description and 40 or 30), LayoutOrder = 1, Parent = card })
	local lx = 12
	if o.Icon then
		makeIcon(head, o.Icon, 15, "SubText", { AnchorPoint = V2(0, 0.5), Position = U2(0, 12, 0.5, 0) })
		lx = 34
	end
	local tl = new("TextLabel", {
		Text = title, Font = FONT_BOLD, Fg = "Text", TextSize = 12, Position = UDim2.fromOffset(lx, o.Description and 5 or 0),
		Size = UDim2.new(1, -(lx + 34), 0, o.Description and 18 or 30), TextTruncate = Enum.TextTruncate.AtEnd, Parent = head,
	})
	if o.Description then
		new("TextLabel", { Text = o.Description, Fg = "SubText", TextSize = 10, Position = UDim2.fromOffset(lx, 22), Size = UDim2.new(1, -(lx + 34), 0, 14), TextTruncate = Enum.TextTruncate.AtEnd, Parent = head })
	end
	local chev = makeIcon(head, "chevron", 13, "SubText", { AnchorPoint = V2(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Rotation = open and 180 or 0 })
	local inner = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, LayoutOrder = 2, Visible = open, Parent = card })
	padding(inner, 6, 2, 6, 6)
	listLayout(inner, 4)
	local g = subSection(sec, title, inner, card)
	g.Opened = open
	g._title = tl
	function g:SetExpanded(v)
		v = v and true or false
		self.Opened = v
		inner.Visible = v
		tween(chev, { Rotation = v and 180 or 0 }, 0.25, Enum.EasingStyle.Back)
	end
	function g:ToggleExpanded() self:SetExpanded(not self.Opened) end
	function g:IsExpanded() return self.Opened end
	function g:SetTitle(t) tl.Text = tostring(t) self.Name = tostring(t) end
	function g:SetVisible(v) card.Visible = v ~= false end
	function g:Destroy() card:Destroy() end
	local hz = hitZone(head, { Size = UDim2.fromScale(1, 1) })
	onClick(hz, function() g:SetExpanded(not g.Opened) end)
	return g
end

IMPL.Columns = function(sec, o)
	local frame = new("Frame", { Size = U2(1, 0, 0, 0), AutomaticSize = AutoY, BackgroundTransparency = 1, LayoutOrder = sec:_next(), Parent = sec.Content })
	local l = listLayout(frame, o.Gap or 6, Enum.FillDirection.Horizontal)
	l.VerticalAlignment = Enum.VerticalAlignment.Top
	connect(frame.ChildAdded, function(c)
		if c:IsA("GuiObject") and not c:FindFirstChildOfClass("UIFlexItem") then
			local ok = pcall(function() new("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill, Parent = c }) end)
			if not ok then c.Size = UDim2.new(0.5, -3, c.Size.Y.Scale, c.Size.Y.Offset) end
		end
	end)
	local g = subSection(sec, "Columns", frame, frame)
	function g:SetVisible(v) frame.Visible = v ~= false end
	function g:Destroy() frame:Destroy() end
	return g
end

-- ------------------------------------------------------------------ kind registry (same names as OasisUI)
local KINDS = {
	Toggle = { "Toggle" }, Checkbox = { "Toggle", { Style = "Checkbox" } }, Button = { "Button" }, Buttons = { "ButtonRow" },
	ButtonRow = { "ButtonRow" }, Slider = { "Slider" }, Range = { "RangeSlider" }, RangeSlider = { "RangeSlider" },
	Dropdown = { "Dropdown" }, Input = { "Input" }, Textbox = { "Textbox" }, TextBox = { "Textbox" }, Keybind = { "Keybind" },
	ColorPicker = { "ColorPicker" }, Colorpicker = { "ColorPicker" }, Label = { "Label" }, Heading = { "Heading" },
	Paragraph = { "Paragraph" }, Divider = { "Divider" }, Spacer = { "Spacer" }, Space = { "Spacer" },
	ProgressBar = { "ProgressBar" }, Progress = { "ProgressBar" }, Segmented = { "Segmented" }, Group = { "Group" },
	Columns = { "Columns" }, Inline = { "Columns" }, Viewport = { "Viewport" }, Video = { "Video" }, Embed = { "Embed" },
	Passthrough = { "Embed" }, UIPassthrough = { "Embed" }, Callout = { "Callout" }, Alert = { "Callout" },
	WarningBox = { "Callout", { Type = "Warning" } }, PlayerDropdown = { "Dropdown", { SpecialType = "Player" } },
	TeamDropdown = { "Dropdown", { SpecialType = "Team" } }, Stepper = { "Stepper" }, NumberInput = { "Stepper" },
	Cycle = { "Cycle" }, Radio = { "Radio" }, Rating = { "Rating" }, TagList = { "TagList" }, TextList = { "TagList" },
	Discord = { "Discord" }, PlayerCard = { "PlayerCard" }, Graph = { "Graph" }, Chart = { "Graph" }, Table = { "Table" },
	ListBox = { "ListBox" }, Pad = { "Pad" }, XYPad = { "Pad" }, Knob = { "Knob" }, Timer = { "Timer" },
	Stopwatch = { "Timer", { Mode = "Stopwatch" } }, Countdown = { "Timer", { Mode = "Countdown" } }, Stats = { "Stats" },
	Loader = { "Loader" }, Swatches = { "Swatches" }, Gallery = { "Gallery" }, Carousel = { "Gallery" }, Badges = { "Badges" },
	CheckList = { "CheckList" }, Steps = { "Steps" }, Pager = { "Pager" }, Pagination = { "Pager" }, Accordion = { "Accordion" },
	Changelog = { "Changelog" }, Leaderboard = { "Leaderboard" }, SortList = { "SortList" }, HoldButton = { "HoldButton" },
	SlideConfirm = { "SlideConfirm" }, Vector3 = { "Vector3" }, Clock = { "Clock" }, Tree = { "Tree" }, Meter = { "Meter" },
	IconButtons = { "IconButtons" }, Pin = { "Pin" }, Date = { "DateTime", { Mode = "Date" } }, Time = { "DateTime", { Mode = "Time" } },
	StepSlider = { "StepSlider" }, ColorMixer = { "ColorMixer" }, CooldownButton = { "CooldownButton" }, MenuButton = { "MenuButton" },
	Ring = { "Ring" }, Gauge = { "Ring", { Sweep = 240 } }, Donut = { "Donut" }, BarChart = { "BarChart" }, Heatmap = { "Heatmap" },
	TodoList = { "TodoList" }, Marquee = { "Marquee" }, Banner = { "Banner" }, Shortcuts = { "Shortcuts" }, Avatars = { "Avatars" },
	Autocomplete = { "Autocomplete" }, ImageList = { "ImageList" }, Section = { "Group", { Opened = true } },
	Chips = { "Segmented", { Multi = true } }, MultiSegmented = { "Segmented", { Multi = true } },
	MultiSelect = { "Segmented", { Multi = true } }, Select = { "Segmented" }, Image = { "Image" }, Code = { "Code" },
	Log = { "Log" }, Hero = { "Hero" }, LiveStats = { "LiveStats" },
}
Library.Kinds = KINDS

local PLAIN_TEXT = { Paragraph = true, Callout = true, Alert = true, WarningBox = true, Marquee = true, Banner = true, Loader = true }

local function buildKind(self, kind, a, b)
	local spec = KINDS[kind]
	local o = normalize(a, b)
	if type(a) == "string" and b == nil and PLAIN_TEXT[kind] then o.Title = nil end
	if spec[2] then
		for k, v in pairs(spec[2]) do if o[k] == nil then o[k] = v end end
	end
	if o.Name == nil then o.Name = o.Title end
	local impl = IMPL[spec[1]]
	if not impl then error("NexoUI: no implementation for " .. kind) end
	local obj = impl(self, o)
	if type(obj) == "table" and getmetatable(obj) ~= Section then
		local row = obj._row or lastRow(self)
		decorate(obj, self, o, row)
	end
	return obj
end

for kind in pairs(KINDS) do
	local fn = function(self, a, b) return buildKind(self, kind, a, b) end
	Section["Add" .. kind] = fn
	if rawget(Section, kind) == nil then Section[kind] = fn end
end
Section.AddTitle = Section.AddHeading
Section.Title = nil -- stays free: sections keep their text in .Name

-- ------------------------------------------------------------------ module-like Section methods
function Section:SetEnabled(v, silent) if self.Master then self.Master:Set(v, silent) end end
function Section:IsEnabled() return self.Master == nil or self.Master.Value == true end
function Section:ToggleEnabled() if self.Master then self.Master:Set(not self.Master.Value) end end
function Section:SetExpanded(v) if self.SetCollapsed then self:SetCollapsed(not v) end end
function Section:IsExpanded() return not self.Collapsed end
function Section:ToggleExpanded() self:SetExpanded(self.Collapsed) end
function Section:SetTitle(t)
	self.Name = tostring(t)
	if self.TitleLabel then self.TitleLabel.Text = self.Name end
	if self._title and self._title:IsA("TextLabel") then self._title.Text = self.Name end
end
function Section:SetVisible(v) if self.Card then self.Card.Visible = v ~= false end end
function Section:SetLocked(locked, reason)
	if not self.Card then return end
	self._locked = locked and true or false
	if locked and not self._lockFrame then
		local l = new("TextButton", { Name = "Lock", Size = UDim2.fromScale(1, 1), Bg = "Card", BackgroundTransparency = 0.35, ZIndex = 60, Parent = self.Card })
		local t = new("TextLabel", { Text = "", Fg = "SubText", TextSize = 11, Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, ZIndex = 61, Parent = l })
		self._lockFrame, self._lockText = l, t
	end
	if self._lockFrame then
		self._lockFrame.Visible = self._locked
		self._lockText.Text = (locked and reason) and ("🔒 " .. tostring(reason)) or ""
	end
end
function Section:Lock(r) self:SetLocked(true, r) end
function Section:Unlock() self:SetLocked(false) end
function Section:Matches(q)
	q = tostring(q or ""):lower()
	return tostring(self.Name or ""):lower():find(q, 1, true) ~= nil
end
function Section:OnChanged(fn) if self.Master then self.Master._listeners = self.Master._listeners or {} table.insert(self.Master._listeners, fn) end return self end
function Section:Destroy() if self.Card then self.Card:Destroy() end end
function Section:Reset() if self.Master and self.Master.Initial ~= nil then self.Master:Set(self.Master.Initial) end end

-- ------------------------------------------------------------------ Tab: Module / Feature / Section
local function moduleSection(self, a, b, plain)
	local d = normalize(a, b)
	local toggleable = (not plain) and d.Toggle ~= false
	local o = {
		Name = d.Name or d.Title or "Module", Description = d.Description or d.Desc, Icon = d.Icon, Side = d.Side,
	}
	if toggleable then
		local default = d.Default
		if default == nil then default = true end
		o.Toggle = { Default = default, Flag = d.Flag, Callback = d.Callback }
		o.Collapsed = d.Opened == false
	else
		o.Collapsed = d.Opened == false
	end
	local sec = self:AddSection(o)
	if toggleable and sec.Master then
		sec.Master.Title = o.Name
		if d.Keybind and d.Keybind ~= false then
			attachKey(sec.Master, d.Keybind, function(mode)
				if mode == "Hold" then sec.Master:Set(true) else sec.Master:Set(not sec.Master.Value) end
			end, function(mode) if mode == "Hold" then sec.Master:Set(false) end end)
		end
		sec.Master.Def = o.Toggle
	end
	if sec.Card and not sec.TitleLabel then
		for _, c in ipairs(sec.Card:GetDescendants()) do
			if c:IsA("TextLabel") and c.Text == o.Name then sec.TitleLabel = c break end
		end
	end
	if d.Locked then sec:SetLocked(true, d.LockedReason) end
	if d.Visible == false then sec:SetVisible(false) end
	return sec
end

function Tab:AddModule(a, b) return moduleSection(self, a, b, false) end
Tab.Module = Tab.AddModule
Tab.Feature = Tab.AddModule
Tab.AddFeature = Tab.AddModule
local origAddSection = Tab.AddSection
function Tab:AddSection(a, b)
	if type(a) == "string" or (type(a) == "table" and a.Title ~= nil and a.Name == nil) then
		return moduleSection(self, a, b, true)
	end
	return origAddSection(self, a)
end
Tab.Section = Tab.AddSection

function Tab:Select(instant) if self.Window then self.Window:SelectTab(self, instant) end end
function Tab:SetTitle(t)
	self.Name = tostring(t)
	if self.Button then
		for _, c in ipairs(self.Button:GetDescendants()) do
			if c:IsA("TextLabel") then c.Text = self.Name break end
		end
	end
end
function Tab:SetVisible(v) if self.Button then self.Button.Visible = v ~= false end end
function Tab:ResetLayout() end

-- ------------------------------------------------------------------ Window additions
function Window:SetTitle(t)
	self.Title = tostring(t)
	if self.TitleLabel then self.TitleLabel.Text = self.Title end
end

function Window:SetSubtitle(t)
	t = tostring(t or "")
	self.Subtitle = t
	local block = self.TitleBlock
	if not (block and self.TitleLabel) then return end
	if not self._subLabel then
		self._subLabel = new("TextLabel", { Fg = "SubText", TextSize = 10, Position = UDim2.new(0, 0, 0.5, 6), Size = UDim2.new(1, 0, 0, 12), TextTruncate = Enum.TextTruncate.AtEnd, Parent = block })
	end
	self._subLabel.Text = t
	self._subLabel.Visible = t ~= ""
	self.TitleLabel.Size = t ~= "" and UDim2.new(1, 0, 0.5, 4) or UDim2.fromScale(1, 1)
end

function Window:SetVisible(v) self:Toggle(v ~= false) end
function Window:SetToggleKey(k) self.ToggleKey = keyFrom(k) or self.ToggleKey end
function Window:GetToggleKey() return self.ToggleKey end
function Window:Notify(o) return Library:Notify(o) end

function Window:SetScale(mult)
	Library.Prefs.ScaleMul = math.clamp(tonumber(mult) or 1, 0.4, 2)
	if ScaleObj and self.Visible and not self.Maximized then tween(ScaleObj, { Scale = fitScale() }, 0.2) end
end
function Window:GetScale() return Library.Prefs.ScaleMul or 1 end
function Window:SetFitScreen(on)
	self.FitScreen = on ~= false
	if self.FitScreen then self:SetScale(1) end
end

function Window:SetBlur(v)
	local size = (v == true and 12) or (type(v) == "number" and v) or 0
	if size > 0 and not (Library._blur and Library._blur.Parent) then
		local ok, fx = pcall(function()
			local b = Instance.new("BlurEffect")
			b.Name = "NexoBlur"
			b.Size = 0
			b.Parent = game:GetService("Lighting")
			return b
		end)
		Library._blur = ok and fx or nil
	end
	if Library._blur and Library._blur.Parent then tween(Library._blur, { Size = size }, 0.3) end
end

function Window:SetCompact(on)
	on = on and true or false
	if on == self.Compact then return end
	self.Compact = on
	if on then
		self._preCompact = { self.W, self.H }
		if self.W and self.H then self:SetSize(math.floor(self.W * 0.8), math.floor(self.H * 0.85)) end
	elseif self._preCompact then
		self:SetSize(self._preCompact[1], self._preCompact[2])
	end
end

function Window:SetWatermark(text)
	text = text and tostring(text) or ""
	if not self._watermark then
		local f = new("Frame", { Name = "Watermark", Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(0, 22), AutomaticSize = AutoX, Bg = "Card", BackgroundTransparency = 0.25, ZIndex = 2, Parent = Gui })
		corner(f, 7)
		stroke(f)
		padding(f, 10, 0, 10, 0)
		self._watermark = new("TextLabel", { Fg = "Text", TextSize = 11, Font = FONT_BOLD, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AutoX, Parent = f })
		self._watermark.Parent = f
		self._watermarkFrame = f
	end
	self._watermark.Text = text
	self._watermarkFrame.Visible = text ~= ""
end

function Window:SetInterface(t)
	t = t or {}
	if t.Theme then Library:SetTheme(t.Theme) end
	if t.Accent then Library:SetAccent(toColor(t.Accent)) end
	if t.Font then Library:SetFont(t.Font) end
	if t.Transparency then Library:SetTransparency(t.Transparency) end
	if t.Scale then self:SetScale(t.Scale) end
	if t.Blur ~= nil then self:SetBlur(t.Blur) end
	if t.Compact ~= nil then self:SetCompact(t.Compact) end
	if t.Watermark ~= nil then self:SetWatermark(t.Watermark) end
end

function Window:SaveState(name) return Library:SaveConfig(name or "autosave") end
function Window:LoadAutoload() return self:LoadAutoConfig() end
function Window:SetUser(u) self.User = u end
function Window:SetScreenButtonStyle(s) self.ScreenButtonStyle = s end
function Window:SelectFavorites() self.FavoritesSelected = true end

-- ------------------------------------------------------------------ Library additions
Library.Sounds = Library.Sounds or {}
function Library:SetSound(name, id, volume)
	if id == nil then self.Sounds[name] = nil return end
	if type(id) == "number" or tonumber(id) then id = "rbxassetid://" .. tostring(id) end
	self.Sounds[name] = { Id = id, Volume = volume or 0.5 }
end
function Library:GetSound(name) return self.Sounds[name] end
function Library:PlaySound(name)
	local s = self.Sounds[name]
	if not s then return end
	local snd = Instance.new("Sound")
	snd.SoundId, snd.Volume = s.Id, s.Volume
	snd.Parent = Gui
	snd.Ended:Connect(function() snd:Destroy() end)
	snd:Play()
	task.delay(10, function() if snd.Parent then snd:Destroy() end end)
end

function Library:SetThemeValues(map)
	for k, v in pairs(map or {}) do
		if Theme[k] ~= nil then Theme[k] = toColor(v, Theme[k]) end
	end
	for _, b in ipairs(Bound) do
		local o = b[1]
		if o.Parent then pcall(function() o[b[2]] = Theme[b[3]] end) end
	end
	for _, h in ipairs(Hooks) do pcall(h, true) end
end

function Library:AddIcons(map)
	for name, src in pairs(map or {}) do
		if type(src) == "table" then self:RegisterIcon(name, src[1] or src.Id, src[2] or src.Glyph)
		else self:RegisterIcon(name, src) end
	end
end

function Library:GetFlag(flag)
	local o = self.Options[flag]
	if o then return o:Get() end
	return self.Flags[flag]
end
function Library:SetFlag(flag, value, silent)
	local o = self.Options[flag]
	if o then o:Set(value, silent) return true end
	return false
end
function Library:IsCapturing() return self.Listening == true end

Library._unloadFns = Library._unloadFns or {}
function Library:OnUnload(fn) table.insert(self._unloadFns, fn) end
do
	local origUnload = Library.Unload
	function Library:Unload()
		for _, f in ipairs(self._unloadFns) do pcall(f) end
		self._unloadFns = {}
		return origUnload(self)
	end
end

end -- _oasisLayer

local ok, err = pcall(_oasisLayer)
if not ok then warn("[NexoUI] OasisUI API layer failed to load: " .. tostring(err)) end
end

env.__NexoUI = Library

return Library
