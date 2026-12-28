--[[
	User Interface Library
	Made by Late

	Added later (WindUI parity):
	  Button    : Justify = "Between"|"Left"|"Center"|"Right", IconAlign = "Right"|"Left"
	  Input     : InputIcon = "search"
	  Keybind   : CanChange = false
	  Slider    : :SetMin(n) / :SetMax(n)
	  Paragraph : Buttons = { { Title, Icon, Color, Callback }, ... }
	  Section   : Title alias, TextXAlignment, returns object (:SetTitle / :Destroy)

	Extra WindUI-style additions:
	  Dropdown  : Multi, AllowNone, SearchBarEnabled, rich items { Title, Desc, Icon, Value, Callback } / { Type = "Divider" },
				  :Refresh(list, keep) :Select(v)
	  Slider	: IsTextbox, IsTooltip, Step
	  Input	 : ClearTextOnFocus
	  Section   : Options:AddCollapsible()
	  Tab	   : Options:LockTab / UnlockTab / SelectTab / AddTabDivider / ToggleSection (category arrow)
	  Window	: Options:Toggle / Destroy / SetToggleKey / Dialog
	  OpenButton: floating draggable open/close button -> CreateWindow({ OpenButton = {...} }), Options:EditOpenButton({...})
	              Background: OpenButton = { Background = "rbxassetid://.." | "https://.." | "video:.." | Color3 | Library:Gradient({...}), BackgroundImageTransparency = .35, ChipTransparency = .45 }
	              Options:SetOpenButtonBackground(src, transparency) / Options:RemoveOpenButtonBackground() / Options.OpenButton:SetBackground(...)

	Added in this version (WindUI parity, only what was missing):
	  Every element : :SetTitle(text) / :SetDesc(text) / :Lock() / :Unlock() / :IsLocked() / :Destroy()
	  Code          : :SetCode(text)   (AddCode now also supports Locked / Lock / Unlock / SetTitle / SetDesc)
	  Window        : :LockAll() / :UnlockAll() / :GetElements() / :GetLockedElements() / :GetUnlockedElements()
				  :Open() / :Close() / :IsOpen() / :OnOpen(fn) / :OnClose(fn) / :OnDestroy(fn)

	Window background colour / gradient (set it yourself, WindUI style):
		CreateWindow({ Background = "#1e90ff" })                                   --// one colour (hex string or Color3)
		CreateWindow({ Background = { "#5865f2", "#eb459e" }, BackgroundRotation = 45 })   --// 2+ colours spread evenly
		CreateWindow({ Background = Library:Gradient({ ["0"] = { Color = "#ff0000" }, ["50"] = { Color = "#00ff00" }, ["100"] = { Color = "#0000ff" } }, { Rotation = 90 }) })
		CreateWindow({ BackgroundGradient = { "#0f2027", "#203a43", "#2c5364" }, BackgroundRotation = 135, BackgroundAnimated = true, BackgroundSpeed = 20 })
		Window : :SetBackgroundColor(color, transparency?)  :SetBackgroundGradient(stops, { Rotation, Transparency, Offset, Animate, Speed })
						 :SetBackgroundRotation(deg)  :GetBackgroundRotation()  :AnimateBackground(bool|nil, speed?)  :IsBackgroundAnimated()  :GetBackgroundGradient()
						 :RemoveBackground()  (the same calls exist on Library: and apply to every window)
		Stops   : { "#a", "#b", "#c" } (spread evenly)  |  { ["0"] = { Color = .., Transparency = 0 }, ["100"] = { .. } } (key = position 0-100)
							| { { Color = .., Position = 30, Transparency = .2 }, ... }  |  ColorSequence  |  Library:Gradient({...}, { Rotation })
		Theme   : a theme's Background can be a gradient too -> Library:AddTheme({ Name = "Aurora", Background = Library:Gradient({ "#0f2027", "#2c5364" }, { Rotation = 90 }), ... })
							(a background you set by hand wins over the theme's; :RemoveBackground() goes back to the theme's)
		Title   : CreateWindow({ Title = "My Hub", TitleColor = "#ffcc00" })   or   TitleGradient = { "#ff0080", "#7928ca" }, TitleRotation = 0, TitleAnimated = true, TitleSpeed = 40
							Window:SetTitleColor(c)  :SetTitleGradient(stops, { Rotation, Animate, Speed })  :SetTitleRotation(deg)  :AnimateTitle(bool|nil, speed?)  :RemoveTitleColor()
		Open btn: CreateWindow({ OpenButton = { BackgroundGradient = { "#5865f2", "#eb459e" }, BackgroundRotation = 45, BackgroundAnimated = true, BackgroundSpeed = 30,
																							TitleGradient = { "#fff", "#ffd1f0" } } })      (Background = "#hex" | Color3 | { "#a", "#b" } | Library:Gradient also works)
							Window.OpenButton:SetBackgroundColor(c, t?) :SetBackgroundGradient(stops, { Rotation, Transparency, Animate, Speed }) :SetBackgroundRotation(deg) :AnimateBackground(bool|nil, speed?)
							Window.OpenButton:SetTitleColor(c) :SetTitleGradient(stops, props) :AnimateTitle(...) :RemoveTitleColor()   (the button title follows the hub name colour unless it has its own)
							Window:SetOpenButtonBackgroundColor(c, t?) / :SetOpenButtonBackgroundGradient(stops, props)
		Fixed   : the main background, the hub name colour / gradient and the open button's background / title colour can ONLY be set inside CreateWindow({...}).
		          As soon as CreateWindow has returned they are locked for good: every :Set... / :Animate... / :Remove... call on them is ignored (there is no unlock).

	Background (WindUI parity):
	  CreateWindow({ Background = "rbxassetid://.." | id | "https://.../pic.png" | "video:rbxassetid://.." | "video:https://.../clip.mp4" | Color3 | Library:Gradient({...}),
	                 BackgroundImageTransparency = 0.42, Transparent = true, TransparencyValue = 0.35 })
	  Window : :SetBackgroundImage(src, transparency) :SetBackgroundImageTransparency(n) :RemoveBackground() :GetBackground()
	           :ToggleTransparency(bool?) :SetTransparent(bool, value?) :IsTransparent() :SetBackgroundTransparency(n) :GetBackgroundTransparency()
	  Library: :Gradient(stops, { Rotation }) and the same SetBackground* / SetTransparent calls for every window

	WindUI theming (colours, names and fallbacks are the same as WindUI):
	  Themes    : Dark, Light, Rose, Plant, Red, Indigo, Sky, Violet, Amber, Emerald, Midnight, Crimson, Monokai Pro, Cotton Candy, Mellowsi
	  Window    : CreateWindow({ Theme = "Rose" })   Options:SetTheme("Sky")   Options:GetThemes()   Options:GetCurrentTheme()
	  Custom    : Library:AddTheme({ Name = "Mine", Accent = "#..", Dialog = "#..", Text = "#..", Background = "#..", Button = "#..",
				  Icon = "#..", Placeholder = "#..", Toggle = "#..", Slider = "#..", Checkbox = "#..", Primary = "#.." })
				  (same as Options:AddTheme).  Colours may be hex strings or Color3.  Missing keys fall back to WindUI's Dark theme.
				  Primary missing -> the highlight follows Accent (or Button when Accent is too close to the background).  Outline = border colour.
				  CreateWindow({ Theme = { Accent = "#..", Background = "#.." } }) and Library:SetTheme({...}) also take a table directly.
	  Icons     : OpenButton / AddTab accept "rbxassetid://..", an asset id, or a Lucide name ("settings", "lucide:sword")

	Font            : CreateWindow({ Font = "rbxassetid://12187365364" })  Library:SetFont(...) / Window:SetFont(...)  (asset id, Enum.Font, Font or font name)
	Tab category    : Window:AddTabSection({ Name = "Main" }) has a title + arrow; Window:AddTabSection({}) has no title (just a gap).  Both return an object -> AddTab({ Section = Group }).  Divider = true adds a line (Group:SetDivider(bool))
	Hub name        : CreateWindow({ Title = "My Hub" })  Window:SetTitle("New name")  Window:GetTitle()  ShowTitle = false hides it
	Sub text        : CreateWindow({ Title = "My Hub", SubTitle = "by Late - v1.0", SubTitleColor = "#aaaaaa", SubTitleSize = 11 })  (Subtitle / Desc also work)
	                  small line UNDER the hub name.  Window:GetSubTitle() only reads it.
	                  The header area at the top gets a little taller when there is sub text (+12px, CreateWindow({ SubTitleSpace = 16 }) to change).
	                  Fixed: it can ONLY be set inside CreateWindow({...}); once CreateWindow has returned, Window:SetSubTitle / :SetSubTitleColor / :SetSubTitleSize are ignored (no unlock).
	Window controls : CreateWindow({ ControlStyle = "Buttons" | "Dots" })  Window:SetControlStyle("Dots")  Window:GetControlStyle()
	                  "Buttons" = WindUI style top-right [ minimize ] [ fullscreen ] [ close ] ; "Dots" = the three colour dots
	                  Window:Tag({ Title = "v1.0" }) pills sit right after the hub name (WindUI style) on the same row and can be long (they only scroll when the window is too narrow). Template divider lines are hidden (ShowDividers = true keeps them).
	                  CreateWindow({ CloseDialog = false }) = the close button destroys the window without asking

	Custom themes (like WindUI):
	  Library:AddTheme({ Name = "Ocean", Accent = "#..", Dialog = "#..", Text = "#..", Background = "#..", Button = "#..", Icon = "#..", Placeholder = "#..", Toggle = "#..", Slider = "#..", Checkbox = "#..", Primary = "#.." })
	  CreateWindow({ Theme = "Ocean" })   Library:SetTheme("Ocean") / Window:SetTheme("Ocean") / Window:SetTheme({ ...colours... })
	  Library:GetThemes() / Library:GetTheme(name) / Library:GetCurrentTheme() / Library.Themes
	  Tab:AddThemeEditor({})  -> theme dropdown + colour pickers + save / copy code / reset

	Added in this version (only what WindUI has and this library did not):
	  ProgressBar : Tab:AddProgressBar({ Title, Desc, Value = { Min, Max, Default }, ShowValue, DisplayMode = "Percent"|"Value", Format, Animate,
	                AnimationDuration, Indeterminate, IndeterminateText, Speed, ControlGap, Width, ValueWidth })
	                :Set(n) :Get() :GetPercentage() :SetRange(min, max) :SetMin(n) :SetMax(n)
	  HStack / VStack : Tab:AddHStack({ AutoSpace }) / Tab:AddVStack() - nest them (Stack:AddVStack()) and fill them with Stack:AddButton({...}) etc.
	                The stack objects also accept WindUI names: Stack:Button({...}) Stack:Toggle({...}) Stack:HStack() Stack:VStack() ...
	  Button    : IconColor
	  Toggle    : Icon, :Toggle()  (Checkbox type accepts Icon too)
	  Every element : :Highlight()

	Added in this version (WindUI parity, only what was still missing):
	  Paragraph : Image = "rbxassetid://.." / "lucide-name" + ImageSize (icon on the left),  Thumbnail = "rbxassetid://.." + ThumbnailSize (picture above the text)
	  Code      : OnCopy = function(code) end   (fires after the Copy button copied the text)
	  Section   : Icon = "lucide-name" / "rbxassetid://.."
	  ConfigManager : Window.ConfigManager:CreateConfig("name") -> Config:Register("flag", element) / :Save() / :Load() / :Delete() / :GetName()
	                  Window.ConfigManager:AllConfigs() / :GetConfig("name")   (elements with Flag = "x" are registered automatically, same as before)

	Ported from WindUI in this version (only systems this library did not have):
	  Localization  : Library:Localization({ Enabled = true, Prefix = "loc:", DefaultLanguage = "en", Translations = { en = { HELLO = "Hello" }, th = { HELLO = "สวัสดี" } } })
	                  or CreateWindow({ Localization = {...} }).  Any text that is "loc:HELLO" is translated automatically (titles, descriptions, buttons, dropdown items ...).
	                  Library:SetLanguage("th") / :GetLanguage() / :GetLanguages() / :Translate("HELLO") / :OnLanguageChange(fn) / :AddLangObject(TextObject, "HELLO")
	                  Window:SetLanguage("th") / :GetLanguage() / :Localization({...})
	  KeySystem     : CreateWindow({ KeySystem = { Title, Note, Key = "abc" | { "a", "b" }, KeyValidator = function(key) return true end, SaveKey = true, URL = "https://..",
	                                               Thumbnail = { Image = "rbxassetid://..", Title = ".." }, API = { { Verify = function(key) end } } } })
	                  or Library:KeySystem({...}) -> yields until the key is right, returns true (false = cancelled; CreateWindow then returns nil)
	  Topbar buttons: Window:CreateTopbarButton("Name", "lucide-icon", callback, order) -> small button left of [ minimize ][ fullscreen ][ close ]
	                  Window:DisableTopbarButtons({ "Minimize", "Fullscreen", "Close", "Name" }) / :EnableTopbarButtons({...})
	  AutoLoad      : Config:SetAutoLoad(true) / :IsAutoLoad() / :SetAsCurrent()   ConfigManager:GetAutoLoadConfigs() / :SetCurrentConfig(cfg) / .CurrentConfig
	                  auto-load configs are applied when the window is created, also to elements that are created later (Flag = "x")
	  Icon sets     : Library:AddIcons("solar", { home = "rbxassetid://.." }, { Themed = true })  Library:SetIconsType("solar")   icon "solar:home" always works
	  Window        : :OnThemeChange(fn(themeName, theme))   :ScrollToTheElement(element)

	Theme polish (this version - real WindUI look):
	  - Surface layering rebuilt: deep window -> soft content -> subtle rows, depth now comes from
	    hair-line outlines instead of big brightness jumps (dark themes no longer look washed-out grey)
	  - Softer outlines: in-code element strokes get Transparency = .15 (gentle WindUI edge, not a hard box)
	  - 8px corner radius on every in-code element (rows, buttons, search box, key panel = 10)
	  - Mellowsi fixed: highlight no longer falls back to blue, buttons are visible now
	  - Crimson placeholder tinted, scrollbar uses the subtle track colour, hover feedback +8

	Full-UI theme switching (this version):
	  - SetTheme now recolours the WHOLE UI in one go: after the normal named/Custom repaint,
	    a global sweep walks every element (window, sidebar, pop-ups, dropdown lists, code-built
	    elements, tags, dialogs, notifications in their own ScreenGui ...) and swaps any colour
	    that still equals an old theme slot for the matching new slot colour
	  - Skipped on purpose: state colours (toggle knobs, slider handles, check marks),
	    NoTheme-tagged icons, and anything driven by a UIGradient (the gradient system owns those)
	  - The sidebar frame + notification ScreenGui are now themed too (they were never repainted before)
]]

--// Connections
local GetService = game.GetService
local RawConnect = game.Loaded.Connect
local AllConnections = {} --// every connection made through Connect(), disconnected by Library:DestroyAll()
local Connect = function(Signal, Callback)
	local Connection = RawConnect(Signal, Callback)
	table.insert(AllConnections, Connection)
	return Connection
end
local Wait = game.Loaded.Wait
local Clone = game.Clone 
local Destroy = game.Destroy 

if (not game:IsLoaded()) then
	local Loaded = game.Loaded
	Loaded.Wait(Loaded);
end

--// Important 
local Setup = {
	Keybind = Enum.KeyCode.LeftControl,
	Transparency = 0.2,
	ThemeMode = "Dark", --// "Dark" / "Light" (decided by the background brightness of the active theme)
	ThemeName = "Dark",
	Size = nil,
	Glass = false, --// true while any window uses the see-through (WindUI style) look
}

--// ---------------------------------------------------------------
--// WindUI themes  (same names + colours as WindUI)
--// Keys: Accent, Dialog, Outline, Text, Placeholder, Background, Button, Icon, Toggle, Slider, Checkbox, Primary
--// A key that is missing falls back to the Dark theme, exactly like WindUI does.
--// ---------------------------------------------------------------
--// ===============================================================
--// WindUI theme presets - ported VERBATIM from Footagesus/WindUI (src/themes/Init.lua)
--//   Themes stay RAW (hex strings / gradient specs): every slot is resolved at
--//   read time the WindUI way (GetWindProperty -> Fallbacks -> Dark theme).
--// A table value { Gradient = { stops }, Rotation = n } is a WindUI gradient
--// (Amber ships with them) parsed by ParseGradient.
--// ===============================================================
local WindThemes = {
	Dark = {
		Name = "Dark",
		Accent = "#18181b", Dialog = "#1a1a1a", Outline = "#FFFFFF", Text = "#FFFFFF",
		Placeholder = "#a1a1a1", Background = "#101010", Button = "#52525b", Icon = "#a1a1aa",
		Toggle = "#33C759", Slider = "#0091FF", Checkbox = "#0091FF",
		PanelBackground = "#FFFFFF", PanelBackgroundTransparency = 0.95,
		SliderIcon = "#908F95", Primary = "#0091FF",
		LabelBackground = "#000000", LabelBackgroundTransparency = 0.83,
		ElementBackground = "#2A2A2C", ElementBackgroundTransparency = 0,
	},
	Light = {
		Name = "Light",
		Accent = "#efefef", Dialog = "#f4f4f5", Outline = "#ffffff", Text = "#000000",
		Placeholder = "#555555", Background = "#FFFFFF", Button = "#18181b", Icon = "#52525b",
		Toggle = "#33C759", Slider = "#0091FF", Checkbox = "#0091FF",
		DropdownTabBackground = "#bebebe", DropdownBackground = "#ffffff",
		TabBackground = "#ffffff", TabBackgroundHover = "#f3f3f3", TabBackgroundHoverTransparency = 0,
		TabBackgroundActive = "#efefef", TabBackgroundActiveTransparency = 0,
		PanelBackground = "#efefef", PanelBackgroundTransparency = 0,
		LabelBackground = "#efefef", LabelBackgroundTransparency = 0,
		ElementBackground = "#ffffff", ElementBackgroundTransparency = 0,
	},
	Rose = {
		Name = "Rose",
		Accent = "#be185d", Dialog = "#4c0519", Text = "#fdf2f8", Placeholder = "#d67aa6",
		Background = "#1f0308", Button = "#e95f74", Icon = "#fb7185",
		ElementBackground = "#381E23", ElementBackgroundTransparency = 0,
	},
	Plant = {
		Name = "Plant",
		Accent = "#166534", Dialog = "#052e16", Text = "#f0fdf4", Placeholder = "#4fbf7a",
		Background = "#0a1b0f", Button = "#16a34a", Icon = "#4ade80",
		ElementBackground = "#28342A", ElementBackgroundTransparency = 0,
	},
	Red = {
		Name = "Red",
		Accent = "#991b1b", Dialog = "#450a0a", Text = "#fef2f2", Placeholder = "#d95353",
		Background = "#1c0606", Button = "#dc2626", Icon = "#ef4444",
		ElementBackground = "#322221", ElementBackgroundTransparency = 0,
	},
	Indigo = {
		Name = "Indigo",
		Accent = "#3730a3", Dialog = "#1e1b4b", Text = "#f1f5f9", Placeholder = "#7078d9",
		Background = "#0f0a2e", Button = "#4f46e5", Icon = "#6366f1",
		ElementBackground = "#282543", ElementBackgroundTransparency = 0,
	},
	Sky = {
		Name = "Sky",
		Accent = "#00d4ff", Dialog = "#0a4d66", Text = "#e6f7ff", Placeholder = "#66b3cc",
		Background = "#051a26", Button = "#00a8cc", Icon = "#2db8d9",
		Toggle = "#00d9d9", Slider = "#00d4ff", Checkbox = "#00d4ff",
		PanelBackground = "#0d3a47", PanelBackgroundTransparency = 0.8,
		ElementBackground = "#172E3B", ElementBackgroundTransparency = 0,
	},
	Violet = {
		Name = "Violet",
		Accent = "#6d28d9", Dialog = "#3c1361", Text = "#faf5ff", Placeholder = "#8f7ee0",
		Background = "#1e0a3e", Button = "#7c3aed", Icon = "#8b5cf6",
		ElementBackground = "#342650", ElementBackgroundTransparency = 0,
	},
	Amber = {
		Name = "Amber",
		Accent = { Gradient = { ["0"] = { Color = "#b45309" }, ["100"] = { Color = "#d97706" } }, Rotation = 45 },
		Dialog = { Gradient = { ["0"] = { Color = "#451a03" }, ["100"] = { Color = "#6b2e05" } }, Rotation = 90 },
		Text = { Gradient = { ["0"] = { Color = "#fffbeb" }, ["100"] = { Color = "#fff7ed" } }, Rotation = 45 },
		Placeholder = { Gradient = { ["0"] = { Color = "#d1a326" }, ["100"] = { Color = "#fbbf24" } }, Rotation = 45 },
		Background = { Gradient = { ["0"] = { Color = "#1c1003" }, ["100"] = { Color = "#3f210d" } }, Rotation = 90 },
		Button = { Gradient = { ["0"] = { Color = "#d97706" }, ["100"] = { Color = "#f59e0b" } }, Rotation = 45 },
		Icon = "#f59e0b",
		Toggle = { Gradient = { ["0"] = { Color = "#d97706" }, ["100"] = { Color = "#f59e0b" } }, Rotation = 45 },
		Slider = "#d97706",
		Checkbox = { Gradient = { ["0"] = { Color = "#d97706" }, ["100"] = { Color = "#fbbf24" } }, Rotation = 45 },
		PanelBackground = "#FFFFFF", PanelBackgroundTransparency = 0.95,
		ElementBackground = "#3A2E22", ElementBackgroundTransparency = 0,
	},
	Emerald = {
		Name = "Emerald",
		Accent = "#047857", Dialog = "#022c22", Text = "#ecfdf5", Placeholder = "#3fbf8f",
		Background = "#011411", Button = "#059669", Icon = "#10b981",
		ElementBackground = "#202E2A", ElementBackgroundTransparency = 0,
	},
	Midnight = {
		Name = "Midnight",
		Accent = "#1e3a8a", Dialog = "#0c1e42", Text = "#dbeafe", Placeholder = "#2f74d1",
		Background = "#0a0f1e", Button = "#2563eb", Primary = "#2563eb", Icon = "#5591f4",
		ElementBackground = "#242836", ElementBackgroundTransparency = 0,
	},
	Crimson = {
		Name = "Crimson",
		Accent = "#b91c1c", Dialog = "#450a0a", Text = "#fef2f2", Placeholder = "#6f757b",
		Background = "#0c0404", Button = "#991b1b", Icon = "#dc2626",
		ElementBackground = "#251F1F", ElementBackgroundTransparency = 0,
	},
	["Monokai Pro"] = {
		Name = "Monokai Pro",
		Accent = "#fc9867", Dialog = "#1e1e1e", Text = "#fcfcfa", Placeholder = "#afafaf",
		Background = "#191622", Button = "#ab9df2", Icon = "#a9dc76",
		ElementBackground = "#323039", ElementBackgroundTransparency = 0,
	},
	["Cotton Candy"] = {
		Name = "Cotton Candy",
		Accent = "#ec4899", Dialog = "#2d1b3d", Text = "#fdf2f8", Placeholder = "#8a5fd3",
		Background = "#1a0b2e", Button = "#d946ef", Slider = "#d946ef", Icon = "#06b6d4",
		ElementBackground = "#312643", ElementBackgroundTransparency = 0,
	},
	Mellowsi = {
		Name = "Mellowsi",
		Accent = "#342A1E", Dialog = "#291C13", Text = "#F5EBDD", Placeholder = "#9C8A73",
		Background = "#1C1002", Button = "#342A1E", Icon = "#C9B79C",
		Toggle = "#a9873f", Slider = "#C9A24D", Checkbox = "#C9A24D",
		ElementBackground = "#33291E", ElementBackgroundTransparency = 0,
	},
}

local ThemeOrder = { "Dark", "Light", "Rose", "Plant", "Red", "Indigo", "Sky", "Violet", "Amber", "Emerald", "Midnight", "Crimson", "Monokai Pro", "Cotton Candy", "Mellowsi" }
local ThemePresets = {}

local function ToColor(Value)
	if typeof(Value) == "Color3" then return Value end

	if type(Value) == "string" then
		local Ok, Result = pcall(Color3.fromHex, Value)
		if Ok then return Result end
	end
end

local function Brightness(Colour)
	return Colour.R * .299 + Colour.G * .587 + Colour.B * .114
end

--// ---------------------------------------------------------------
--// Readability helpers (contrast guards):
--// bright accent themes used to paint bright buttons / knobs with
--// hard-coded white text, so the text blended into the background and
--// disappeared. These pick a guaranteed-readable ink colour instead.
--// ---------------------------------------------------------------
local function RelativeLuminance(Colour)
	local function Channel(Value)
		return Value <= 0.03928 and Value / 12.92 or ((Value + 0.055) / 1.055) ^ 2.4
	end
	return 0.2126 * Channel(Colour.R) + 0.7152 * Channel(Colour.G) + 0.0722 * Channel(Colour.B)
end

local function ContrastRatio(A, B)
	local L1, L2 = RelativeLuminance(A), RelativeLuminance(B)
	if L1 < L2 then L1, L2 = L2, L1 end
	return (L1 + 0.05) / (L2 + 0.05)
end

--// black or white, whichever reads better on top of Background
local function BestText(Background)
	if typeof(Background) ~= "Color3" then return Color3.new(1, 1, 1) end
	local White = Color3.new(1, 1, 1)
	local Black = Color3.fromRGB(22, 22, 24)
	return (ContrastRatio(White, Background) >= ContrastRatio(Black, Background)) and White or Black
end

--// lift a secondary text colour until it meets Minimum contrast on its row background
local function EnsureContrast(Foreground, Background, Minimum)
	if typeof(Foreground) ~= "Color3" or typeof(Background) ~= "Color3" then return Foreground end
	if ContrastRatio(Foreground, Background) >= Minimum then return Foreground end

	local Target = (RelativeLuminance(Background) > 0.18) and Color3.fromRGB(22, 22, 24) or Color3.new(1, 1, 1)

	for Step = 1, 12 do
		local Mixed = Foreground:Lerp(Target, Step / 12)
		if ContrastRatio(Mixed, Background) >= Minimum then return Mixed end
	end
	return Target
end

--// icons sit on several surfaces (rows, sidebar, pop-ups): keep the weakest surface readable.
--// Picks white or black ink and blends the icon colour toward it until every surface passes Minimum.
local function BestOver(Foreground, Backgrounds, Minimum)
	if typeof(Foreground) ~= "Color3" then return Foreground end

	local function Weakest(C)
		local Value = math.huge
		for _, Bg in ipairs(Backgrounds) do
			if typeof(Bg) == "Color3" then Value = math.min(Value, ContrastRatio(C, Bg)) end
		end
		return Value
	end

	if Weakest(Foreground) >= Minimum then return Foreground end

	local White, Black = Color3.new(1, 1, 1), Color3.fromRGB(22, 22, 24)
	local Target = (Weakest(White) >= Weakest(Black)) and White or Black
	local Best, BestScore = Foreground, Weakest(Foreground)

	for Step = 1, 16 do
		local Mixed = Foreground:Lerp(Target, Step / 16)
		local Score = Weakest(Mixed)
		if Score > BestScore then Best, BestScore = Mixed, Score end
		if BestScore >= Minimum then break end
	end
	return Best
end

--// ---------------------------------------------------------------
--// Gradients - accepted everywhere a gradient is wanted
--//   (Background = ..., Library:Gradient(...), Window:SetBackgroundGradient(...), a theme's Background = ...)
--//     { ["0"] = { Color = "#ff0000", Transparency = 0 }, ["100"] = { Color = "#0000ff" } }   WindUI style, key = position 0-100
--//     { "#ff0000", "#00ff00", "#0000ff" }                                                      colours spread evenly (hex or Color3)
--//     { { Color = "#ff0000", Position = 0 }, { Color = Color3.new(0, 0, 1), Position = 70, Transparency = .2 } }
--//     ColorSequence.new(...)   or an already built Library:Gradient({...})
--// ---------------------------------------------------------------
local function ToOffset(Value)
	if typeof(Value) == "Vector2" then return Value end
	if type(Value) == "number" then return Vector2.new(math.clamp(Value, -1, 1), 0) end
	return Vector2.new(0, 0)
end

local function ParseGradient(Stops, Props)
	if type(Props) ~= "table" then Props = {} end

	if typeof(Stops) == "ColorSequence" then
		return { Color = Stops, Transparency = NumberSequence.new(0), Rotation = tonumber(Props.Rotation) or 0, Offset = ToOffset(Props.Offset) }
	end

	assert(type(Stops) == "table", "[UI LIB]: Gradient needs a table of colour stops")

	--// already built by Library:Gradient: only apply the overrides
	if typeof(Stops.Color) == "ColorSequence" then
		local Copy = table.clone(Stops)
		if Props.Rotation ~= nil then Copy.Rotation = tonumber(Props.Rotation) or 0 end
		if Props.Offset ~= nil then Copy.Offset = ToOffset(Props.Offset) end
		if Copy.Offset == nil then Copy.Offset = ToOffset(nil) end
		return Copy
	end

	local List = {}

	--// a real list ({ "#a", "#b" }) vs a position table ({ ["0"] = .., ["100"] = .. }): a list has no keys except 1..n
	local IsList = #Stops > 0
	if IsList then
		local Total = 0
		for _ in next, Stops do Total = Total + 1 end
		IsList = Total == #Stops
	end

	if IsList then
		local Count = #Stops

		for Index, Info in ipairs(Stops) do
			local Item = type(Info) == "table" and Info or { Color = Info }
			local Position = Item.Position or Item.Time

			if Position ~= nil then
				Position = math.clamp((tonumber(Position) or 0) / 100, 0, 1)
			else
				Position = (Count == 1) and 0 or (Index - 1) / (Count - 1)
			end

			table.insert(List, { Position, Item })
		end
	else
		for Key, Info in next, Stops do
			table.insert(List, { math.clamp((tonumber(Key) or 0) / 100, 0, 1), type(Info) == "table" and Info or { Color = Info } })
		end
	end

	table.sort(List, function(A, B) return A[1] < B[1] end)

	local Colors, Alphas, Last = {}, {}, -1

	for _, Item in ipairs(List) do
		local Time = Item[1]
		if Time <= Last then Time = Last + .0001 end --// two stops can't share one position

		if Time <= 1 then
			Last = Time
			table.insert(Colors, ColorSequenceKeypoint.new(Time, ToColor(Item[2].Color) or Color3.new(1, 1, 1)))
			table.insert(Alphas, NumberSequenceKeypoint.new(Time, math.clamp(tonumber(Item[2].Transparency) or 0, 0, 1)))
		end
	end

	if #Colors == 0 then
		Colors, Alphas = { ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)) }, { NumberSequenceKeypoint.new(0, 0) }
	end

	--// a sequence has to start at 0 and end at 1
	if Colors[1].Time > 0 then
		table.insert(Colors, 1, ColorSequenceKeypoint.new(0, Colors[1].Value))
		table.insert(Alphas, 1, NumberSequenceKeypoint.new(0, Alphas[1].Value))
	end
	if Colors[#Colors].Time < 1 then
		table.insert(Colors, ColorSequenceKeypoint.new(1, Colors[#Colors].Value))
		table.insert(Alphas, NumberSequenceKeypoint.new(1, Alphas[#Alphas].Value))
	end

	return {
		Color = ColorSequence.new(Colors),
		Transparency = NumberSequence.new(Alphas),
		Rotation = tonumber(Props.Rotation) or 0,
		Offset = ToOffset(Props.Offset),
	}
end

--// the middle colour of a gradient (used for brightness checks, e.g. Dark / Light mode of a theme whose Background is a gradient)
local function GradientAverage(Info)
	local R, G, B, Count = 0, 0, 0, 0

	for _, Point in ipairs(Info.Color.Keypoints) do
		R, G, B, Count = R + Point.Value.R, G + Point.Value.G, B + Point.Value.B, Count + 1
	end

	if Count == 0 then return Color3.new(0, 0, 0) end
	return Color3.new(R / Count, G / Count, B / Count)
end

--// ===============================================================
--// WINDUI THEME ENGINE - ported from Footagesus/WindUI (v1.6.x)
--//   src/modules/Creator.lua -> GetThemeProperty / AddThemeObject / UpdateTheme
--//   src/themes/Fallbacks.lua -> ThemeFallbacks
--// The old system (auto-derived slots + contrast guards that re-mixed every
--// colour the user picked) is REMOVED. Colours are now resolved exactly the
--// WindUI way, per slot, at read time:
--//   1. the theme table's own value (hex string / Color3 / gradient / number)
--//   2. a string reference to another slot (e.g. Primary = "Icon")
--//   3. the WindUI Fallbacks chain (Primary -> Icon, Dialog -> Accent ...)
--//   4. the WindUI "Dark" theme
--// ===============================================================
local ThemeFallbacks = {
	Primary = "Icon",

	White = Color3.new(1, 1, 1),
	Black = Color3.new(0, 0, 0),

	Dialog = "Accent",
	Background = "Accent",
	BackgroundTransparency = 0,
	Hover = "Text",

	PanelBackground = "White",
	PanelBackgroundTransparency = 0.95,

	WindowBackground = "Background",
	WindowShadow = "Black",

	WindowTopbarTitle = "Text",
	WindowTopbarAuthor = "Text",
	WindowTopbarIcon = "Icon",
	WindowTopbarButtonIcon = "Icon",

	WindowSearchBarBackground = "Dialog",

	TabBackground = "Hover",
	TabBackgroundHover = "Hover",
	TabBackgroundHoverTransparency = 0.97,
	TabBackgroundActive = "Hover",
	TabBackgroundActiveTransparency = 0.93,
	TabText = "Text",
	TabTextTransparency = 0.3,
	TabTextTransparencyActive = 0,
	TabTitle = "Text",
	TabIcon = "Icon",
	TabIconTransparency = 0.4,
	TabIconTransparencyActive = 0.1,
	TabBorderTransparency = 1,
	TabBorderTransparencyActive = 0.75,
	TabBorder = "White",

	ElementBackground = "Text",
	ElementBackgroundTransparency = 0.93,
	ElementTitle = "Text",
	ElementDesc = "Text",
	ElementIcon = "Icon",

	PopupBackground = "Background",
	PopupBackgroundTransparency = "BackgroundTransparency",
	PopupTitle = "Text",
	PopupContent = "Text",
	PopupIcon = "Icon",

	DialogBackground = "Dialog",
	DialogBackgroundTransparency = "BackgroundTransparency",
	DialogTitle = "Text",
	DialogContent = "Text",
	DialogIcon = "Icon",

	Toggle = "Button",
	ToggleBar = "White",

	Checkbox = "Primary",
	CheckboxIcon = "White",
	CheckboxBorder = "White",
	CheckboxBorderTransparency = 0.75,

	SliderIcon = "Icon",
	Slider = "Primary",
	SliderThumb = "White",

	ProgressBar = "Primary",
	ProgressBarTrack = "Text",
	ProgressBarTrackTransparency = 0.9,
	ProgressBarText = "Text",

	Tooltip = Color3.fromHex("4C4C4C"),
	TooltipText = "White",
	TooltipSecondary = "Primary",
	TooltipSecondaryText = "White",

	SectionIcon = "Icon",
	SectionExpandIcon = "Icon",
	SectionExpandIconTransparency = 0.4,
	SectionBox = "Text",
	SectionBoxTransparency = 0.95,
	SectionBoxBorder = "White",
	SectionBoxBorderTransparency = 0.75,
	SectionBoxBackground = "Text",
	SectionBoxBackgroundTransparency = 0.97,

	SearchBarBorder = "White",
	SearchBarBorderTransparency = 0.75,

	Notification = "Background",
	Notification2 = "White",
	Notification2Transparency = 0.92,
	NotificationTitle = "Text",
	NotificationTitleTransparency = 0,
	NotificationContent = "Text",
	NotificationContentTransparency = 0.4,
	NotificationDuration = "White",
	NotificationDurationTransparency = 0.95,
	NotificationBorder = "White",
	NotificationBorderTransparency = 0.75,

	DropdownTabBorder = "White",
	DropdownTabBackground = "ElementBackground",
	DropdownBackground = "Background",

	LabelBackground = "White",
	LabelBackgroundTransparency = 0.95,

	ViewportBackground = "ElementBackground",
	ViewportBackgroundTransparency = "ElementBackgroundTransparency",
}

--// the exact port of WindUI's Creator.GetThemeProperty
local function GetWindProperty(Property, ThemeTable, Depth)
	Depth = Depth or 0
	if Depth > 8 or typeof(ThemeTable) ~= "table" then return nil end

	local Value = ThemeTable[Property]

	if Value ~= nil then
		if type(Value) == "table" and type(Value.Gradient) == "table" then
			--// { Gradient = { stops }, Rotation = n } - WindUI gradient spec
			local Ok, Parsed = pcall(ParseGradient, Value.Gradient, Value)
			if Ok and Parsed then return Parsed end
		elseif typeof(Value) == "ColorSequence" or (type(Value) == "table" and #Value > 0) then
			--// a gradient written directly ({ "#a", "#b" } or ColorSequence)
			local Ok, Parsed = pcall(ParseGradient, Value)
			if Ok and Parsed then return Parsed end
		elseif type(Value) == "string" then
			if Value:sub(1, 1) == "#" then
				local Ok, Colour = pcall(Color3.fromHex, Value)
				if Ok then return Colour end
			else
				--// a reference to another slot (WindUI style)
				local Referenced = GetWindProperty(Value, ThemeTable, Depth + 1)
				if Referenced ~= nil then return Referenced end
			end
		else
			return Value --// Color3 / number
		end
	end

	local Fallback = ThemeFallbacks[Property]
	if Fallback ~= nil then
		if type(Fallback) == "string" and Fallback:sub(1, 1) ~= "#" then
			return GetWindProperty(Fallback, ThemeTable, Depth + 1)
		else
			return Fallback --// fixed colour / transparency number
		end
	end

	--// nothing anywhere -> the WindUI "Dark" theme decides
	return GetWindProperty(Property, WindThemes.Dark, Depth + 1)
end

--// a gradient value -> its middle colour (for the places that paint a plain colour;
--// real gradients are painted by the background system through BackgroundGradient)
local function AsColor(Value)
	if typeof(Value) == "Color3" then return Value end
	if type(Value) == "table" and typeof(Value.Color) == "ColorSequence" then
		local Ok, Colour = pcall(GradientAverage, Value)
		if Ok then return Colour end
	end
	return nil
end

--// resolves a theme into the colour slots this library paints with,
--// using ONLY WindUI's own values / fallbacks (nothing is re-mixed any more)
local function BuildTheme(Info, Name)
	local Raw = (type(Info) == "table" and Info) or WindThemes.Dark

	local BackValue = GetWindProperty("Background", Raw)
	local Back = AsColor(BackValue) or Color3.fromHex("#101010")
	local BackGradient = (type(BackValue) == "table" and typeof(BackValue.Color) == "ColorSequence") and BackValue or nil

	local Text = AsColor(GetWindProperty("Text", Raw)) or Color3.new(1, 1, 1)
	local Dialog = AsColor(GetWindProperty("Dialog", Raw)) or Back

	--// element rows: WindUI's ElementBackground (every built-in preset ships one).
	--// A custom theme without it = WindUI's own fallback (Text @ .93 transparency =
	--// 7% of the text colour over the window) -> the same look as a solid colour.
	local Component = AsColor(GetWindProperty("ElementBackground", Raw)) or Back:Lerp(Text, .07)

	--// secondary text (descriptions / input placeholders) must stay readable on the row:
	--// some presets picked a muted placeholder that sat at ~3:1 or less on ElementBackground
	local PlaceholderRaw = AsColor(GetWindProperty("Placeholder", Raw)) or Text
	local Placeholder = EnsureContrast(PlaceholderRaw, Component, 3.5)

	--// icons ride on rows, the sidebar and pop-up boxes: keep the dimmest of those surfaces readable,
	--// otherwise a theme's icon colour can blend straight into the background and disappear
	local IconRaw = AsColor(GetWindProperty("Icon", Raw)) or AsColor(GetWindProperty("Primary", Raw)) or Color3.new(.62, .62, .66)
	local Icon = BestOver(IconRaw, { Component, Dialog, Back }, 3.5)

	return {
		Name = Name or Raw.Name or "Custom",
		Light = Brightness(Back) > .6,
		Raw = Raw, --// the untouched WindUI theme table (for GetThemeProperty)

		--// this library's slots, each mapped to its WindUI source slot:
		Primary = Back,                     --// window   = WindowBackground
		Secondary = Dialog,                 --// content  = DialogBackground
		Component = Component,              --// rows     = ElementBackground
		Interactables = Component,          --// inputs / tracks = ElementBackground
		ElementBackground = Component,
		Tab = Text,                         --// TabText
		Title = Text,                       --// ElementTitle
		Description = Placeholder, --// secondary text (descriptions), contrast-guarded against Component
		Shadow = AsColor(GetWindProperty("WindowShadow", Raw)) or Color3.new(0, 0, 0),
		Outline = AsColor(GetWindProperty("Outline", Raw)),
		Icon = Icon, --// guarded against row / sidebar / pop-up surfaces
		Accent = AsColor(GetWindProperty("Accent", Raw)),
		Dialog = Dialog,
		Text = Text,
		Placeholder = Placeholder, --// input placeholder text, contrast-guarded against Component
		Background = Back,                  --// WindowBackground
		Button = AsColor(GetWindProperty("Button", Raw)),
		Toggle = AsColor(GetWindProperty("Toggle", Raw)),
		Slider = AsColor(GetWindProperty("Slider", Raw)),
		Checkbox = AsColor(GetWindProperty("Checkbox", Raw)),
		Highlight = AsColor(GetWindProperty("Primary", Raw)), --// WindUI Primary (highlight)

		BackgroundGradient = BackGradient,  --// a theme whose Background is a gradient paints it behind everything
	}
end

local function RegisterTheme(Info)
	assert(type(Info) == "table" and type(Info.Name) == "string", "[UI LIB]: AddTheme needs a table with a Name")

	ThemePresets[Info.Name] = BuildTheme(Info, Info.Name)
	if not table.find(ThemeOrder, Info.Name) then table.insert(ThemeOrder, Info.Name) end

	return ThemePresets[Info.Name]
end

for Name, Info in next, WindThemes do
	ThemePresets[Name] = BuildTheme(Info, Name)
end

local Theme = ThemePresets[Setup.ThemeName] or ThemePresets.Dark

--// WindUI look: elements are a soft light (dark theme) / dark (light theme) tint with a very high transparency
local function GlassBase() return (Setup.ThemeMode == "Light") and Color3.new(0, 0, 0) or Color3.new(1, 1, 1) end
local function GlassTint(Hover)
	local Base = GlassBase()
	local Colour = Base:Lerp(Theme.Button, .3)
	if Hover then Colour = Colour:Lerp(Base, .35) end
	return Colour
end

--// accepts a theme name, a WindUI style table or a table that already uses this library's slots
--// (WindUI: a theme is just a table of WindUI keys; every missing slot falls back through
--//  ThemeFallbacks into the "Dark" theme at read time - nothing is merged or re-mixed here)
local function ResolveTheme(Value)
	if type(Value) == "string" then
		return ThemePresets[Value]
	elseif type(Value) == "table" then
		return BuildTheme(Value, Value.Name or "Custom")
	end
end

--// ---------------------------------------------------------------
--// Icons - a Lucide subset (the same images WindUI uses)
--// ---------------------------------------------------------------
local Lucide = {
	["move"]="rbxassetid://116138709011735", ["menu"]="rbxassetid://77021539815611", ["app-window"]="rbxassetid://93142176757189",
	["layout-dashboard"]="rbxassetid://139929981863901", ["layout-grid"]="rbxassetid://81344910161871", ["layout-list"]="rbxassetid://87462136296578",
	["panel-left"]="rbxassetid://97419752870313", ["panel-left-open"]="rbxassetid://111075816195767", ["monitor"]="rbxassetid://72664649203050",
	["smartphone"]="rbxassetid://96623008834511", ["settings"]="rbxassetid://80758916183665", ["settings-2"]="rbxassetid://135684703553372",
	["sparkles"]="rbxassetid://138635884129147", ["star"]="rbxassetid://136141469398409", ["x"]="rbxassetid://110786993356448",
	["check"]="rbxassetid://93898873302694", ["plus"]="rbxassetid://111774323017047", ["minus"]="rbxassetid://118026365011536",
	["chevron-down"]="rbxassetid://134243273101015", ["chevron-up"]="rbxassetid://122444883127455", ["chevron-left"]="rbxassetid://73780377692148",
	["chevron-right"]="rbxassetid://92473583511724", ["arrow-up"]="rbxassetid://89282378235317", ["arrow-down"]="rbxassetid://98764963621439",
	["arrow-left"]="rbxassetid://102531941843733", ["arrow-right"]="rbxassetid://113692007244654", ["search"]="rbxassetid://121018724060431",
	["command"]="rbxassetid://93648221906330", ["layers"]="rbxassetid://81973586053257", ["box"]="rbxassetid://101768155599700",
	["boxes"]="rbxassetid://136372617578355", ["zap"]="rbxassetid://130551565616516", ["eye"]="rbxassetid://100033680381365",
	["eye-off"]="rbxassetid://135928786788378", ["user"]="rbxassetid://81589895647169", ["users"]="rbxassetid://115398113982385",
	["user-round"]="rbxassetid://136485052187963", ["circle-user"]="rbxassetid://136220511671311", ["gamepad-2"]="rbxassetid://92483947987410",
	["gamepad"]="rbxassetid://121607283959010", ["swords"]="rbxassetid://81872698913435", ["sword"]="rbxassetid://124448418211665",
	["crosshair"]="rbxassetid://134242818164054", ["target"]="rbxassetid://87563802520297", ["shield"]="rbxassetid://110987169760162",
	["shield-check"]="rbxassetid://87354736164608", ["palette"]="rbxassetid://86350350950064", ["brush"]="rbxassetid://127035535799640",
	["paintbrush"]="rbxassetid://125572663700289", ["rocket"]="rbxassetid://87412317685854", ["flame"]="rbxassetid://98218034436456",
	["bolt"]="rbxassetid://102881251417484", ["sliders-horizontal"]="rbxassetid://85538382643347", ["sliders-vertical"]="rbxassetid://101190569086853",
	["terminal"]="rbxassetid://106783148545356", ["code"]="rbxassetid://107380207681249", ["folder"]="rbxassetid://80846616596607",
	["file"]="rbxassetid://74748492079329", ["file-text"]="rbxassetid://90496405707281", ["info"]="rbxassetid://124560466474914",
	["bell"]="rbxassetid://97392696311902", ["lock"]="rbxassetid://134724289526879", ["globe"]="rbxassetid://114238209622913",
	["house"]="rbxassetid://98755624629571", ["map"]="rbxassetid://95107167260947", ["map-pin"]="rbxassetid://84279202219901",
	["compass"]="rbxassetid://115123411028382", ["navigation"]="rbxassetid://79308213542922", ["car"]="rbxassetid://121065933462582",
	["plane"]="rbxassetid://126985561580989", ["heart"]="rbxassetid://116559368303288", ["skull"]="rbxassetid://137726256442333",
	["ghost"]="rbxassetid://113822048130017", ["bug"]="rbxassetid://83626408925438", ["wrench"]="rbxassetid://112148279212860",
	["hammer"]="rbxassetid://83545120140895", ["cpu"]="rbxassetid://77549309870247", ["database"]="rbxassetid://126791525623846",
	["server"]="rbxassetid://92188766517878", ["wifi"]="rbxassetid://104669375183960", ["mouse-pointer"]="rbxassetid://72322454962935",
	["mouse-pointer-2"]="rbxassetid://117093892862228", ["keyboard"]="rbxassetid://121474456068237", ["scan"]="rbxassetid://123104789658180",
	["scan-eye"]="rbxassetid://99244790601968", ["radar"]="rbxassetid://138528222906635", ["activity"]="rbxassetid://94212016861936",
	["chart-bar"]="rbxassetid://105389816384108", ["chart-line"]="rbxassetid://101833156055618", ["list"]="rbxassetid://113179976918783",
	["grip"]="rbxassetid://109058783556768", ["crown"]="rbxassetid://127843403295538", ["gem"]="rbxassetid://112904952151156",
	["gift"]="rbxassetid://109855212076373", ["key"]="rbxassetid://96510194465420", ["camera"]="rbxassetid://79950339943067",
	["image"]="rbxassetid://112751259236831", ["music"]="rbxassetid://113343203848535", ["play"]="rbxassetid://135609604299893",
	["pause"]="rbxassetid://74873705394436", ["refresh-cw"]="rbxassetid://138133190015277", ["rotate-cw"]="rbxassetid://84183336178654",
	["save"]="rbxassetid://126116963775616", ["trash"]="rbxassetid://106723740584310", ["trash-2"]="rbxassetid://109843431391323",
	["download"]="rbxassetid://134814648082393", ["upload"]="rbxassetid://138212042425501", ["copy"]="rbxassetid://78979572434545",
	["link"]="rbxassetid://131607023382430", ["external-link"]="rbxassetid://129331830773832", ["message-circle"]="rbxassetid://127255077587058",
	["mail"]="rbxassetid://103945161245599", ["send"]="rbxassetid://127751956873796", ["clock"]="rbxassetid://121808839832144",
	["timer"]="rbxassetid://85473888890506", ["calendar"]="rbxassetid://114792700814035", ["sun"]="rbxassetid://110150589884127",
	["moon"]="rbxassetid://83380517901735", ["cloud"]="rbxassetid://121226497050352", ["droplet"]="rbxassetid://100597455015098",
	["wind"]="rbxassetid://114551690399915", ["leaf"]="rbxassetid://119951075637174", ["mountain"]="rbxassetid://73269957566415",
	["sprout"]="rbxassetid://100091687832508", ["feather"]="rbxassetid://91872927606406", ["bird"]="rbxassetid://132284145117371",
	["cat"]="rbxassetid://124252153404931", ["dog"]="rbxassetid://71920105558570", ["fish"]="rbxassetid://124360663785796",
	["paw-print"]="rbxassetid://112218825427601", ["coffee"]="rbxassetid://106864403231093", ["dices"]="rbxassetid://81268120302865",
	["puzzle"]="rbxassetid://136837798892463", ["trophy"]="rbxassetid://131545003268773", ["medal"]="rbxassetid://79016002264450",
	["flag"]="rbxassetid://78183383236196", ["bookmark"]="rbxassetid://121093149326239", ["tag"]="rbxassetid://129104970103940",
	["tags"]="rbxassetid://107179263080798", ["toggle-left"]="rbxassetid://85887872573050", ["toggle-right"]="rbxassetid://90411952142550",
	["power"]="rbxassetid://96479131758775", ["log-out"]="rbxassetid://84895399304975", ["log-in"]="rbxassetid://103768533135201",
	["triangle-alert"]="rbxassetid://125920361880643", ["circle-alert"]="rbxassetid://83898160590116", ["circle-check"]="rbxassetid://85262178816537",
	["circle-x"]="rbxassetid://76821953846248", ["wand-sparkles"]="rbxassetid://82546429942392", ["wand"]="rbxassetid://114580617777835",
	["bot"]="rbxassetid://80451686744860", ["brain"]="rbxassetid://92424107303177", ["atom"]="rbxassetid://73167696981648",
	["dna"]="rbxassetid://74007982981741", ["flask-conical"]="rbxassetid://128406680901165", ["satellite"]="rbxassetid://134967053164645",
	["orbit"]="rbxassetid://108926136860562", ["telescope"]="rbxassetid://91755049143647", ["lightbulb"]="rbxassetid://103871245626488",
	["magnet"]="rbxassetid://135162361226972", ["anchor"]="rbxassetid://92181172123618", ["ship"]="rbxassetid://83995100553930",
	["bike"]="rbxassetid://102930322246035", ["truck"]="rbxassetid://86662707764771", ["castle"]="rbxassetid://119275077187784",
	["tent"]="rbxassetid://109779587826330", ["axe"]="rbxassetid://132405197863294", ["pickaxe"]="rbxassetid://105888023317688",
	["shovel"]="rbxassetid://102465000512056", ["bomb"]="rbxassetid://139223800924636", ["dumbbell"]="rbxassetid://80277236776212",
	["footprints"]="rbxassetid://139192589041315", ["hand"]="rbxassetid://130703864968637", ["fingerprint"]="rbxassetid://112173305232811",
	["glasses"]="rbxassetid://87936407455373", ["shirt"]="rbxassetid://106579555405966", ["umbrella"]="rbxassetid://127502210274589",
	["tornado"]="rbxassetid://88358291515768", ["snowflake"]="rbxassetid://101235206534566", ["thermometer"]="rbxassetid://106546011492311",
	["gauge"]="rbxassetid://110273524101447", ["fuel"]="rbxassetid://106447647274511", ["battery"]="rbxassetid://70765800346189",
	["plug"]="rbxassetid://99782373064495", ["cable"]="rbxassetid://128449944504901", ["hard-drive"]="rbxassetid://88183305858463",
	["monitor-smartphone"]="rbxassetid://84335680433378", ["laptop"]="rbxassetid://111387063244975", ["tv"]="rbxassetid://135687724791776",
	["speaker"]="rbxassetid://96227183003618", ["headphones"]="rbxassetid://118833729589183", ["mic"]="rbxassetid://89640799126523",
	["volume-2"]="rbxassetid://89344380902620", ["bell-ring"]="rbxassetid://94612128913941",
}

--// WindUI custom icon sets:  Library:AddIcons("solar", { home = "rbxassetid://.." })   Library:SetIconsType("solar")
--//   "solar:home" always works; a plain "home" looks in the active set first, then in Lucide
local IconSets = {}
local IconsType --// name of the active custom set (nil = Lucide only)

--// returns  Image, ThemedFlag   (Lucide icons are white so they get tinted by the theme, other images keep their colours)
local function ResolveIcon(Icon)
	if type(Icon) == "number" then return "rbxassetid://" .. Icon, false end
	if type(Icon) ~= "string" or Icon == "" then return nil end

	if Icon:find("^rbxassetid://") or Icon:find("^rbxasset://") or Icon:find("^http") then return Icon, false end
	if Icon:find("^%d+$") then return "rbxassetid://" .. Icon, false end

	local Name = (Icon:lower():gsub("^lucide[:%-]", ""))
	if Name == "home" then Name = "house" end

	local SetName, SetKey = Icon:match("^([%w_%-]+):(.+)$")
	if SetName and SetName:lower() ~= "lucide" and IconSets[SetName:lower()] then
		local Set = IconSets[SetName:lower()]
		local Found = Set.Icons[SetKey] or Set.Icons[SetKey:lower()]
		if Found then return Found, Set.Themed end
	end

	if IconsType and IconSets[IconsType] and not Icon:lower():find("^lucide[:%-]") then
		local Set = IconSets[IconsType]
		local Found = Set.Icons[Icon] or Set.Icons[Name]
		if Found then return Found, Set.Themed end
	end

	if Lucide[Name] then return Lucide[Name], true end
end

--// Services & Functions
local Type, Blur = nil
local LocalPlayer = GetService(game, "Players").LocalPlayer;
local Services = {
	Insert = GetService(game, "InsertService");
	Tween = GetService(game, "TweenService");
	Run = GetService(game, "RunService");
	Input = GetService(game, "UserInputService");
}

local Player = {
	Mouse = LocalPlayer:GetMouse();
	GUI = LocalPlayer.PlayerGui;
}

--// ---------------------------------------------------------------
--// Spinner: slowly rotates a UIGradient (degrees per second)
--//   GetGradient() -> the UIGradient to rotate   InGame() -> false once its owner was destroyed   IsActive() -> optional, false = pause
--// ---------------------------------------------------------------
local function NewSpinner(GetGradient, InGame, IsActive)
	local Spin = { On = false, Speed = 30, Conn = nil }
	local Seen = false

	function Spin:Set(On, Speed)
		if type(On) == "table" then On, Speed = (On.Enabled ~= false), On.Speed end
		if Speed ~= nil then Spin.Speed = tonumber(Speed) or Spin.Speed end

		if On == nil then On = not Spin.On end
		On = On == true
		if On == Spin.On then return end

		Spin.On = On

		if Spin.Conn then
			Spin.Conn:Disconnect()
			Spin.Conn = nil
		end

		if On then
			Seen = false

			Spin.Conn = Connect(Services.Run.Heartbeat, function(Delta)
				if InGame() then
					Seen = true
				elseif Seen then --// it was in the game and is gone now -> destroyed
					if Spin.Conn then Spin.Conn:Disconnect() Spin.Conn = nil end
					Spin.On = false
					return
				end

				if IsActive and not IsActive() then return end

				local Gradient = GetGradient()
				if Gradient and Gradient.Parent then
					Gradient.Rotation = (Gradient.Rotation + Spin.Speed * Delta) % 360
				end
			end)
		end
	end

	return Spin
end

--// ---------------------------------------------------------------
--// Text style: a solid colour OR a (rotating) gradient on a TextLabel; falls back to the theme colour
--//   Style:SetColor(color)  Style:SetGradient(stops, { Rotation, Offset, Animate, Speed })  Style:SetRotation(deg)
--//   Style.Spin:Set(on, speed)  Style:Remove()  Style:Refresh() (call after a theme change)
--// ---------------------------------------------------------------
local function NewTextStyle(Label, GetDefault)
	local Style = { Color = nil, Info = nil, Gradient = nil }

	Style.Spin = NewSpinner(
		function() return Style.Gradient end,
		function() return Label:IsDescendantOf(game) end
	)

	function Style:Refresh()
		if Style.Info then
			Label.TextColor3 = Color3.new(1, 1, 1) --// the gradient is multiplied with the text colour
		elseif Style.Color then
			Label.TextColor3 = Style.Color
		else
			Label.TextColor3 = GetDefault()
		end
	end

	local function DropGradient()
		if Style.Gradient then Style.Gradient:Destroy() end
		Style.Gradient, Style.Info = nil, nil
	end

	function Style:SetColor(Color)
		local Value = ToColor(Color)
		assert(Value, '[UI LIB]: a text colour needs a Color3 or a hex string such as "#ff8800"')

		DropGradient()
		Style.Color = Value
		Style:Refresh()
	end

	function Style:SetGradient(Stops, Props)
		Props = type(Props) == "table" and Props or {}
		local Info = ParseGradient(Stops, Props)

		if not (Style.Gradient and Style.Gradient.Parent) then
			Style.Gradient = Instance.new("UIGradient")
			Style.Gradient.Parent = Label
		end

		Style.Gradient.Color = Info.Color
		Style.Gradient.Transparency = Info.Transparency
		Style.Gradient.Rotation = Info.Rotation
		Style.Gradient.Offset = Info.Offset
		Style.Info, Style.Color = Info, nil
		Style:Refresh()

		if Props.Animate ~= nil then
			Style.Spin:Set(Props.Animate, Props.Speed)
		elseif Props.Speed ~= nil then
			Style.Spin.Speed = tonumber(Props.Speed) or Style.Spin.Speed
		end
	end

	function Style:SetRotation(Degrees)
		Degrees = tonumber(Degrees) or 0
		if Style.Info then Style.Info.Rotation = Degrees end
		if Style.Gradient then Style.Gradient.Rotation = Degrees end
	end

	function Style:Remove()
		Style.Spin:Set(false)
		DropGradient()
		Style.Color = nil
		Style:Refresh()
	end

	return Style
end

local Tween = function(Object : Instance, Speed : number, Properties : {},  Info : { EasingStyle: Enum?, EasingDirection: Enum? })
	local Style, Direction

	if Info then
		Style, Direction = Info["EasingStyle"], Info["EasingDirection"]
	else
		Style, Direction = Enum.EasingStyle.Sine, Enum.EasingDirection.Out
	end

	return Services.Tween:Create(Object, TweenInfo.new(Speed, Style, Direction), Properties):Play()
end

--// Smooth easing presets (used by tab switching / tab buttons)
local Smooth = { EasingStyle = Enum.EasingStyle.Quint, EasingDirection = Enum.EasingDirection.Out }
local SmoothIn = { EasingStyle = Enum.EasingStyle.Quad, EasingDirection = Enum.EasingDirection.In }
local Spring = { EasingStyle = Enum.EasingStyle.Back, EasingDirection = Enum.EasingDirection.Out }

local SetProperty = function(Object: Instance, Properties: {})
	for Index, Property in next, Properties do
		Object[Index] = (Property);
	end

	return Object
end

local Multiply = function(Value, Amount)
	local New = {
		Value.X.Scale * Amount;
		Value.X.Offset * Amount;
		Value.Y.Scale * Amount;
		Value.Y.Offset * Amount;
	}

	return UDim2.new(unpack(New))
end

local Color = function(Color, Factor, Mode)
	Mode = Mode or Setup.ThemeMode --// "Light" themes get darker on hover, "Dark" themes lighter

	if Mode == "Light" then
		return Color3.fromRGB((Color.R * 255) - Factor, (Color.G * 255) - Factor, (Color.B * 255) - Factor)
	else
		return Color3.fromRGB((Color.R * 255) + Factor, (Color.G * 255) + Factor, (Color.B * 255) + Factor)
	end
end

local Drag = function(Canvas)
	if Canvas then
		local Dragging;
		local DragInput;
		local Start;
		local StartPosition;

		local function Update(input)
			local delta = input.Position - Start
			Canvas.Position = UDim2.new(StartPosition.X.Scale, StartPosition.X.Offset + delta.X, StartPosition.Y.Scale, StartPosition.Y.Offset + delta.Y)
		end

		Connect(Canvas.InputBegan, function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch and not Type then
				Dragging = true
				Start = Input.Position
				StartPosition = Canvas.Position

				Connect(Input.Changed, function()
					if Input.UserInputState == Enum.UserInputState.End then
						Dragging = false
					end
				end)
			end
		end)

		Connect(Canvas.InputChanged, function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch and not Type then
				DragInput = Input
			end
		end)

		Connect(Services.Input.InputChanged, function(Input)
			if Input == DragInput and Dragging and not Type then
				Update(Input)
			end
		end)
	end
end

Resizing = { 
	TopLeft = { X = Vector2.new(-1, 0),   Y = Vector2.new(0, -1)};
	TopRight = { X = Vector2.new(1, 0),    Y = Vector2.new(0, -1)};
	BottomLeft = { X = Vector2.new(-1, 0),   Y = Vector2.new(0, 1)};
	BottomRight = { X = Vector2.new(1, 0),    Y = Vector2.new(0, 1)};
}

Resizeable = function(Tab, Minimum, Maximum)
	task.spawn(function()
		local MousePos, Size, UIPos = nil, nil, nil

		if Tab and Tab:FindFirstChild("Resize") then
			local Positions = Tab:FindFirstChild("Resize")

			for Index, Types in next, Positions:GetChildren() do
				Connect(Types.InputBegan, function(Input)
					if Input.UserInputType == Enum.UserInputType.MouseButton1 then
						Type = Types
						MousePos = Vector2.new(Player.Mouse.X, Player.Mouse.Y)
						Size = Tab.AbsoluteSize
						UIPos = Tab.Position
					end
				end)

				Connect(Types.InputEnded, function(Input)
					if Input.UserInputType == Enum.UserInputType.MouseButton1 then
						Type = nil
					end
				end)
			end
		end

		local Resize = function(Delta)
			if Type and MousePos and Size and UIPos and Tab:FindFirstChild("Resize")[Type.Name] == Type then
				local Mode = Resizing[Type.Name]
				local NewSize = Vector2.new(Size.X + Delta.X * Mode.X.X, Size.Y + Delta.Y * Mode.Y.Y)
				NewSize = Vector2.new(math.clamp(NewSize.X, Minimum.X, Maximum.X), math.clamp(NewSize.Y, Minimum.Y, Maximum.Y))

				local AnchorOffset = Vector2.new(Tab.AnchorPoint.X * Size.X, Tab.AnchorPoint.Y * Size.Y)
				local NewAnchorOffset = Vector2.new(Tab.AnchorPoint.X * NewSize.X, Tab.AnchorPoint.Y * NewSize.Y)
				local DeltaAnchorOffset = NewAnchorOffset - AnchorOffset

				Tab.Size = UDim2.new(0, NewSize.X, 0, NewSize.Y)

				local NewPosition = UDim2.new(
					UIPos.X.Scale, 
					UIPos.X.Offset + DeltaAnchorOffset.X * Mode.X.X,
					UIPos.Y.Scale,
					UIPos.Y.Offset + DeltaAnchorOffset.Y * Mode.Y.Y
				)
				Tab.Position = NewPosition
			end
		end

		Connect(Player.Mouse.Move, function()
			if Type then
				Resize(Vector2.new(Player.Mouse.X, Player.Mouse.Y) - MousePos)
			end
		end)
	end)
end

--// Setup [UI]
if (identifyexecutor) then
	Screen = Services.Insert:LoadLocalAsset("rbxassetid://18490507748");
	Blur = loadstring(game:HttpGet("https://raw.githubusercontent.com/lxte/lates-lib/main/Assets/Blur.lua"))();
else
	Screen = (script.Parent);
	Blur = require(script.Blur)
end

Screen.Main.Visible = false

xpcall(function()
	Screen.Parent = game.CoreGui
end, function() 
	Screen.Parent = Player.GUI
end)

--// Tables for Data
local Animations = {}
local Blurs = {}
local Components = (Screen:FindFirstChild("Components"));

--// Notifications live in their own ScreenGui with a much higher DisplayOrder, so they are always drawn
--// above the main window, pop-ups and the open button (the template's "Frame" is moved into it).
local NotifyGui = Instance.new("ScreenGui")
NotifyGui.Name = "UINotifications"
NotifyGui.ResetOnSpawn = false
NotifyGui.IgnoreGuiInset = Screen.IgnoreGuiInset
NotifyGui.ZIndexBehavior = Screen.ZIndexBehavior
NotifyGui.DisplayOrder = math.max(Screen.DisplayOrder, 0) + 1000

xpcall(function()
	NotifyGui.Parent = Screen.Parent
end, function()
	NotifyGui.Parent = Player.GUI
end)

local NotifyFrame = Screen:FindFirstChild("Frame")
if NotifyFrame then NotifyFrame.Parent = NotifyGui end
local Library = {};

--// ---------------------------------------------------------------
--// Global theme repaint: a theme change must recolour the WHOLE UI at once,
--// never just the parts that happen to match a template name.
--//   RepaintThemeColors(OldTheme, NewTheme) walks EVERY element (main window, pop-ups,
--//   dropdown lists, code-built elements, notifications ...) and swaps any colour that
--//   still equals an old theme slot (Primary, Component, Outline, Text ...) for the
--//   matching slot of the new theme. Colours that are NOT theme colours (user colours,
--//   state colours like the white toggle knob) are left alone.
--// ---------------------------------------------------------------
local ThemeSlots = { "Primary", "Secondary", "Component", "Interactables", "ElementBackground", "Tab", "Title", "Description", "Shadow", "Outline", "Icon", "Accent", "Dialog", "Text", "Placeholder", "Background", "Button", "Toggle", "Slider", "Checkbox", "Highlight" }
--// knobs / handles / check marks carry a STATE colour (on = white), not a theme colour -> never swapped
local StateNames = { Circle = true, Knob = true, Handle = true, Check = true }

local function RepaintThemeColors(Old, New)
	if typeof(Old) ~= "table" or typeof(New) ~= "table" then return end

	local Map = {}
	for _, Key in ipairs(ThemeSlots) do
		local From, To = Old[Key], New[Key]
		if typeof(From) == "Color3" and typeof(To) == "Color3" and From ~= To then
			Map[From] = To --// a later slot with the same old colour wins (they share a source colour anyway)
		end
	end

	for _, Root in ipairs({ Screen, NotifyGui }) do
		if Root then
			for _, Obj in ipairs(Root:GetDescendants()) do
				--// anything with a UIGradient uses its base colour as a multiply canvas
				--// (gradient backgrounds, gradient titles ...) -> the gradient system owns it, never swap
				if not StateNames[Obj.Name] and Obj:GetAttribute("NoTheme") ~= true and Obj:FindFirstChildOfClass("UIGradient") == nil then
					if Obj:IsA("GuiObject") then
						local Mapped = Map[Obj.BackgroundColor3]
						if Mapped then Obj.BackgroundColor3 = Mapped end
					end

					if Obj:IsA("TextLabel") or Obj:IsA("TextButton") or Obj:IsA("TextBox") then
						local Mapped = Map[Obj.TextColor3]
						if Mapped then Obj.TextColor3 = Mapped end

						--// PlaceholderColor3 exists ONLY on TextBox (TextLabel / TextButton have no placeholder) -> guard or it errors
						if Obj:IsA("TextBox") then
							Mapped = Map[Obj.PlaceholderColor3]
							if Mapped then Obj.PlaceholderColor3 = Mapped end
						end
					end

					if Obj:IsA("ImageLabel") or Obj:IsA("ImageButton") then
						local Mapped = Map[Obj.ImageColor3]
						if Mapped then Obj.ImageColor3 = Mapped end
					end

					if Obj:IsA("UIStroke") then
						local Mapped = Map[Obj.Color]
						if Mapped then Obj.Color = Mapped end
					end

					if Obj:IsA("ScrollingFrame") then
						local Mapped = Map[Obj.ScrollBarImageColor3]
						if Mapped then Obj.ScrollBarImageColor3 = Mapped end
					end
				end
			end
		end
	end
end


function Library:AddTheme(Info) return RegisterTheme(Info) end
function Library:GetThemes() return table.clone(ThemeOrder) end

--// WindUI: Library:AddIcons("solar", { home = "rbxassetid://123", ... }, { Themed = true })  /  Library:SetIconsType("solar")
function Library:AddIcons(Name, Icons, Props)
	if type(Name) ~= "string" or type(Icons) ~= "table" then
		warn("[UI LIB]: AddIcons needs a name and a table { iconName = assetId }")
		return false
	end

	local Clean = {}
	for Key, Value in next, Icons do
		if type(Value) == "number" then Value = "rbxassetid://" .. tostring(math.floor(Value)) end
		if type(Value) == "string" then
			if Value:find("^%d+$") then Value = "rbxassetid://" .. Value end
			Clean[tostring(Key)] = Value
			Clean[tostring(Key):lower()] = Value
		end
	end

	IconSets[Name:lower()] = { Icons = Clean, Themed = not (type(Props) == "table" and Props.Themed == false) }
	return true
end

function Library:SetIconsType(Name)
	if Name == nil or Name == "lucide" or Name == "Lucide" then IconsType = nil return true end
	if not IconSets[tostring(Name):lower()] then
		warn("[UI LIB]: icon set '" .. tostring(Name) .. "' doesn't exist - Library:AddIcons first")
		return false
	end
	IconsType = tostring(Name):lower()
	return true
end

function Library:GetIconsType() return IconsType or "lucide" end

--// WindUI style, no window object needed:
--//   Library:SetTheme("Rose")  /  Library:SetTheme({ Name = "Mine", Background = "#..", ... })
--//   Library:GetCurrentTheme()  /  Library:GetTheme("Rose")  /  Library.Themes
local OpenWindows = {}
local PendingTheme --// theme given to Library:SetTheme() before a window exists; the next CreateWindow uses it

--// Library:DestroyAll()  ->  removes EVERYTHING: every window, open button, pop-up, notification, blur,
--// all connections (keybinds, heartbeat loops, tag scrolling ...) and the ScreenGui itself.
function Library:DestroyAll()
	for _, Win in ipairs(table.clone(OpenWindows)) do
		pcall(function() Win:Destroy() end)
	end
	table.clear(OpenWindows)

	for _, Connection in ipairs(AllConnections) do
		pcall(function() Connection:Disconnect() end)
	end
	table.clear(AllConnections)

	for _, Item in next, Blurs do
		pcall(function() if Item.root then Item.root:Destroy() end end)
	end
	table.clear(Blurs)

	pcall(function() Destroy(NotifyGui) end)
	pcall(function() Destroy(Screen) end)
end

--// ---------------------------------------------------------------
--// Fonts (like WindUI:SetFont)
--//   Library:SetFont("rbxassetid://12187365364")   a font family asset id (rbxassetid / plain number / rbxasset:// json path)
--//   Library:SetFont(Enum.Font.Gotham)  Library:SetFont("Ubuntu")  Library:SetFont(Font.new("rbxassetid://..."))
--//   CreateWindow({ Font = ... })   Window:SetFont(...)   Library:GetFont()   Library:SetFont(nil) -> back to the default fonts
--//   Bold / regular weights of every label are kept, only the family changes.
--// ---------------------------------------------------------------
local CurrentFamily --// nil = template fonts
local FontHooked = false
local FontSkip = { Arrow = true, Check = true, Mark = true }

local function FamilyOf(Value)
	if typeof(Value) == "Font" then return Value.Family end
	if typeof(Value) == "EnumItem" and Value.EnumType == Enum.Font then return Font.fromEnum(Value).Family end

	if type(Value) == "number" then return "rbxassetid://" .. tostring(math.floor(Value)) end

	if type(Value) == "string" and Value ~= "" then
		local Ok, Item = pcall(function() return Enum.Font[Value] end)
		if Ok and Item then return Font.fromEnum(Item).Family end

		if Value:match("^%d+$") then return "rbxassetid://" .. Value end
		return Value --// rbxassetid://.. / rbxasset://.. / a getcustomasset() path
	end
end

local function PaintFont(Object)
	if not CurrentFamily then return end
	if not (Object:IsA("TextLabel") or Object:IsA("TextButton") or Object:IsA("TextBox")) then return end
	if FontSkip[Object.Name] then return end
	if Object.Font == Enum.Font.Code or Object.Font == Enum.Font.RobotoMono then return end --// code blocks stay monospaced

	local Old = Object.FontFace
	if Old.Family == CurrentFamily then return end

	pcall(function() Object.FontFace = Font.new(CurrentFamily, Old.Weight, Old.Style) end)
end

local function PaintFontAll()
	for _, Root in ipairs({ Screen, NotifyGui }) do
		for _, Object in next, Root:GetDescendants() do PaintFont(Object) end
	end
end

function Library:SetFont(Value)
	if Value == nil or Value == false then
		warn("[UI LIB]: SetFont(nil) only affects elements created afterwards - re-run the script for the original fonts")
		CurrentFamily = nil
		return true
	end

	local Family = FamilyOf(Value)
	if not Family then
		warn("[UI LIB]: SetFont needs a font asset id, an Enum.Font, a Font or a font name")
		return false
	end

	CurrentFamily = Family

	if not FontHooked then
		FontHooked = true
		--// every element created later (and every notification) gets the font too
		Connect(Screen.DescendantAdded, PaintFont)
		Connect(NotifyGui.DescendantAdded, PaintFont)
	end

	PaintFontAll()

	for _, Win in ipairs(OpenWindows) do
		pcall(function() Win:_RefitFont() end)
	end

	return true
end

function Library:GetFont() return CurrentFamily end
Library.Themes = ThemePresets
function Library:GetTheme(Name) return ThemePresets[Name] end
function Library:GetCurrentTheme() return Setup.ThemeName end
function Library:SetTheme(Info)
	local Done = false

	for _, Win in ipairs(OpenWindows) do
		local Ok, Result = pcall(function() return Win:SetTheme(Info) end)
		Done = (Ok and Result) or Done
	end

	--// no window yet: remember it, the next CreateWindow uses it
	if not Done then
		local Found = ResolveTheme(Info)

		if Found then
			PendingTheme = Found
			Theme = Found
			Setup.ThemeName = Found.Name or Setup.ThemeName
			Setup.ThemeMode = (Found.Light and "Light") or "Dark"
			Done = true
		end
	end

	return Done
end

--// ===============================================================
--// WindUI Creator API - ported from Footagesus/WindUI (src/modules/Creator.lua)
--//   Library:GetThemeProperty("ElementBackground")   -> the colour a slot resolves to right now
--//   Library:AddThemeObject(Object, { BackgroundColor3 = "ElementBackground", ... })
--//   Library:UpdateTheme()                           -> repaint every registered object
--//   Library:SetThemeTag(Object, tag)                -> register + apply (WindUI SetThemeTag)
--// A gradient value paints the object white and drives a "LibraryGradient" UIGradient,
--// exactly like WindUI does.
--// ===============================================================
local WindThemeObjects = {} --// [Instance] = { Object = Instance, Properties = { Property = ThemeKey } }

local function ApplyWindValue(Object, Property, Value)
	if typeof(Value) == "Color3" then
		local Gradient = Object:FindFirstChild("LibraryGradient")
		if Gradient then Gradient:Destroy() end
		if Object[Property] ~= nil then Object[Property] = Value end
	elseif type(Value) == "table" and typeof(Value.Color) == "ColorSequence" then
		if Object[Property] ~= nil then Object[Property] = Color3.new(1, 1, 1) end

		local Gradient = Object:FindFirstChild("LibraryGradient")
		if not Gradient then
			Gradient = Instance.new("UIGradient")
			Gradient.Name = "LibraryGradient"
			Gradient.Parent = Object
		end

		Gradient.Color = Value.Color
		if Value.Transparency then Gradient.Transparency = Value.Transparency end
		Gradient.Rotation = Value.Rotation or 0
		if Value.Offset then Gradient.Offset = Value.Offset end
	elseif type(Value) == "number" then
		if Object[Property] ~= nil then Object[Property] = Value end
	end
end

function Library:AddThemeObject(Object, Properties, SkipUpdate)
	if typeof(Object) ~= "Instance" or type(Properties) ~= "table" then
		warn("[UI LIB]: AddThemeObject needs an Instance and a { Property = ThemeKey } table")
		return Object
	end

	if WindThemeObjects[Object] then
		for Property, Key in next, Properties do
			WindThemeObjects[Object].Properties[Property] = Key
		end
	else
		WindThemeObjects[Object] = { Object = Object, Properties = table.clone(Properties) }
	end

	if not SkipUpdate then Library:UpdateTheme(Object) end
	return Object
end

function Library:UpdateTheme(TargetObject)
	local function ApplyOne(Data)
		if not Data.Object or not Data.Object.Parent then return end --// destroyed / removed -> skip
		for Property, Key in next, Data.Properties do
			local Value = GetWindProperty(Key, Theme.Raw or WindThemes.Dark)
			if Value ~= nil then
				ApplyWindValue(Data.Object, Property, Value)
			else
				local Gradient = Data.Object:FindFirstChild("LibraryGradient")
				if Gradient then Gradient:Destroy() end
			end
		end
	end

	if TargetObject then
		local Data = WindThemeObjects[TargetObject]
		if Data then pcall(ApplyOne, Data) end
	else
		for _, Data in next, WindThemeObjects do
			pcall(ApplyOne, Data)
		end
	end
end

function Library:SetThemeTag(Object, ThemeTag)
	Library:AddThemeObject(Object, ThemeTag)
	Library:UpdateTheme(Object)
end

function Library:GetThemeProperty(Property)
	return GetWindProperty(Property, Theme.Raw or WindThemes.Dark)
end

--// WindUI:Gradient({ ["0"] = { Color = Color3 | "#hex", Transparency = 0 }, ["100"] = { ... } }, { Rotation = 45, Offset = Vector2.new(0, 0) })
--// also:  Library:Gradient({ "#ff0000", "#0000ff" }, { Rotation = 90 })   (colours spread evenly)
--// -> { Color = ColorSequence, Transparency = NumberSequence, Rotation = n, Offset = Vector2 }   (usable as Background = ...)
function Library.Gradient(First, Second, Third)
	if First == Library then return ParseGradient(Second, Third) end --// Library:Gradient(stops, props)
	return ParseGradient(First, Second)                              --// Library.Gradient(stops, props)
end

--// the same background / glass calls on every open window:  Library:SetBackgroundImage("rbxassetid://..", .4)
for _, Name in ipairs({ "SetBackgroundImage", "SetBackgroundImageTransparency", "RemoveBackground", "SetBackgroundTransparency", "SetTransparent", "ToggleTransparency", "SetOpenButtonBackground", "RemoveOpenButtonBackground",
		"SetBackgroundColor", "SetBackgroundGradient", "SetBackgroundRotation", "AnimateBackground",
	"SetTitleColor", "SetTitleGradient", "SetTitleRotation", "AnimateTitle", "RemoveTitleColor",
	"SetOpenButtonBackgroundColor", "SetOpenButtonBackgroundGradient" }) do
	Library[Name] = function(_, ...)
		for _, Win in ipairs(OpenWindows) do
			local Method = Win[Name]
			if Method then pcall(Method, Win, ...) end
		end
	end
end
local StoredInfo = {
	["Sections"] = {};
	["Tabs"] = {}
};

--// Animations [Window]
--// ---------------------------------------------------------------
--// WindUI Localization
--//   Library:Localization({ Enabled = true, Prefix = "loc:", DefaultLanguage = "en", Translations = { en = { KEY = "text" }, th = { KEY = "ข้อความ" } } })
--//   every TextLabel / TextButton / TextBox whose Text is "loc:KEY" is translated, and re-translated by Library:SetLanguage("th")
--// ---------------------------------------------------------------
local Localization = {
	Enabled = false,
	Prefix = "loc:",
	DefaultLanguage = "en",
	Language = "en",
	Translations = {},
	Keys = setmetatable({}, { __mode = "k" }),   --// Object -> translation key
	Hooked = setmetatable({}, { __mode = "k" }),
	Last = setmetatable({}, { __mode = "k" }),   --// Object -> the text this system wrote (so it ignores its own change)
}
local LangListeners = {}
local LangRootsHooked = false

local function LangPattern()
	return "^" .. (Localization.Prefix:gsub("%p", "%%%0")) .. "(.+)$"
end

local function TranslateKey(Key)
	local Pack = Localization.Translations
	local Value = Pack[Localization.Language] and Pack[Localization.Language][Key]

	if Value == nil and Pack[Localization.DefaultLanguage] then Value = Pack[Localization.DefaultLanguage][Key] end
	if Value == nil and Pack.en then Value = Pack.en[Key] end

	return Value
end

--// text -> translated text (works for plain strings that start with the prefix; used by the key window)
local function LocalizeText(Text)
	if type(Text) ~= "string" or not Localization.Enabled then return Text end

	local Key = Text:match(LangPattern())
	if not Key then return Text end

	local Value = TranslateKey(Key)
	return tostring(Value ~= nil and Value or Key)
end

local function ApplyLanguage(Object)
	local Key = Localization.Keys[Object]
	if not Key then return end

	local Value = TranslateKey(Key)
	local Text = tostring(Value ~= nil and Value or Key)

	Localization.Last[Object] = Text
	pcall(function() Object.Text = Text end)
end

local function HookText(Object)
	if not Localization.Enabled or Localization.Hooked[Object] then return end
	if not (Object:IsA("TextLabel") or Object:IsA("TextButton") or Object:IsA("TextBox")) then return end

	Localization.Hooked[Object] = true

	local function Check()
		local Text = Object.Text
		if Localization.Last[Object] == Text then return end --// our own write

		local Key = Text:match(LangPattern())
		if Key then
			Localization.Keys[Object] = Key
			ApplyLanguage(Object)
		else
			Localization.Keys[Object] = nil
			Localization.Last[Object] = nil
		end
	end

	Connect(Object:GetPropertyChangedSignal("Text"), Check)
	Check()
end

local function ScanLanguage()
	for _, Root in ipairs({ Screen, NotifyGui }) do
		for _, Object in next, Root:GetDescendants() do HookText(Object) end
	end
end

function Library:Localization(Info)
	Info = type(Info) == "table" and Info or {}

	Localization.Enabled = Info.Enabled or false
	Localization.Prefix = tostring(Info.Prefix or "loc:")
	Localization.DefaultLanguage = tostring(Info.DefaultLanguage or "en")
	Localization.Translations = Info.Translations or {}
	Localization.Language = Localization.DefaultLanguage

	if Localization.Enabled then
		if not LangRootsHooked then
			LangRootsHooked = true
			for _, Root in ipairs({ Screen, NotifyGui }) do
				--// deferred: the text is set right after the object is created
				Connect(Root.DescendantAdded, function(Object) task.defer(HookText, Object) end)
			end
		end

		ScanLanguage()
		for Object in next, Localization.Keys do ApplyLanguage(Object) end
	end

	return Localization
end

function Library:SetLanguage(Language)
	if not Localization.Enabled then return false end

	if Localization.Translations[Language] == nil then
		warn("[UI LIB]: language '" .. tostring(Language) .. "' has no translations")
		return false
	end

	Localization.Language = Language
	for Object in next, Localization.Keys do ApplyLanguage(Object) end
	for _, Callback in ipairs(LangListeners) do task.spawn(Callback, Language) end

	return true
end

function Library:GetLanguage() return Localization.Language end

function Library:GetLanguages()
	local List = {}
	for Name in next, Localization.Translations do table.insert(List, Name) end
	table.sort(List)
	return List
end

--// Library:Translate("HELLO") or Library:Translate("loc:HELLO") -> the text in the current language
function Library:Translate(Key)
	Key = tostring(Key)
	local Stripped = Key:match(LangPattern()) or Key
	local Value = TranslateKey(Stripped)
	return tostring(Value ~= nil and Value or Stripped)
end

function Library:OnLanguageChange(Callback)
	if type(Callback) ~= "function" then return end
	table.insert(LangListeners, Callback)

	return { Disconnect = function()
		local Index = table.find(LangListeners, Callback)
		if Index then table.remove(LangListeners, Index) end
	end }
end

--// Library:AddLangObject(TextObject, "HELLO")  -> any TextLabel / TextButton / TextBox follows the language
function Library:AddLangObject(Object, Key)
	if not Localization.Enabled or typeof(Object) ~= "Instance" then return false end

	HookText(Object)
	Localization.Keys[Object] = tostring(Key):match(LangPattern()) or tostring(Key)
	ApplyLanguage(Object)

	return true
end

--// ---------------------------------------------------------------
--// WindUI KeySystem
--//   Library:KeySystem({ Title, Note, Key = "abc" | { "a", "b" }, KeyValidator = function(key) .. end, SaveKey = true, URL = "https://..",
--//                       Thumbnail = { Image = "rbxassetid://..", Title = ".." }, API = { { Verify = function(key) .. end } }, Folder = "Hub", Cancel = false })
--//   yields until a right key was typed -> true   (Cancel button -> false).   Also: CreateWindow({ KeySystem = {...} })
--// ---------------------------------------------------------------
function Library:KeySystem(Info, WindowSettings)
	Info = type(Info) == "table" and Info or {}
	WindowSettings = type(WindowSettings) == "table" and WindowSettings or {}

	local WarnedAPI = false

	local function Verify(Key)
		Key = tostring(Key or "")
		Key = Key:gsub("^%s+", "")
		Key = Key:gsub("%s+$", "")

		if Key == "" then return false end

		if type(Info.KeyValidator) == "function" then
			local Ok, Result = pcall(Info.KeyValidator, Key)
			return (Ok and Result) and true or false
		end

		if type(Info.API) == "table" then
			for _, Service in next, Info.API do
				local Verifier = (type(Service) == "table" and Service.Verify) or (type(Service) == "function" and Service) or nil

				if Verifier then
					local Ok, Result = pcall(Verifier, Key)
					if Ok and Result then return true end
				elseif not WarnedAPI then
					WarnedAPI = true
					warn("[UI LIB]: KeySystem.API entries need a Verify = function(key) end (WindUI's built-in services are not included)")
				end
			end

			return false
		end

		if type(Info.Key) == "table" then return table.find(Info.Key, Key) ~= nil end
		return Info.Key ~= nil and tostring(Info.Key) == Key
	end

	--// saved key (same file name as WindUI: <Folder>/<hwid>.key)
	local FileOk = writefile and readfile and isfile and makefolder and isfolder
	local Hwid = "0"
	pcall(function() Hwid = tostring((gethwid and gethwid()) or LocalPlayer.UserId) end)
	Hwid = Hwid:gsub("[^%w_%-]", "")

	local Folder = tostring(Info.Folder or WindowSettings.Folder or WindowSettings.Title or "Temp")
	local KeyFile = Folder .. "/" .. Hwid .. ".key"

	if Info.SaveKey and FileOk and isfile(KeyFile) then
		local Ok, Saved = pcall(readfile, KeyFile)
		if Ok and Verify(Saved) then return true end
	end

	--// colours: the window's theme
	local T = ResolveTheme(WindowSettings.Theme)
	if not T and type(PendingTheme) == "table" and PendingTheme.Primary then T = PendingTheme end
	T = T or Theme

	local Gui = Instance.new("ScreenGui")
	Gui.Name = "UIKeySystem"
	Gui.ResetOnSpawn = false
	Gui.IgnoreGuiInset = true
	Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	Gui.DisplayOrder = 2000

	xpcall(function() Gui.Parent = Screen.Parent end, function() Gui.Parent = Player.GUI end)

	local function Make(Class, Props, Parent)
		local Object = Instance.new(Class)
		SetProperty(Object, Props)
		Object.Parent = Parent
		return Object
	end

	local function Round(Parent, Radius) return Make("UICorner", { CornerRadius = UDim.new(0, Radius) }, Parent) end

	local Backdrop = Make("Frame", {
		Name = "Backdrop", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1, BorderSizePixel = 0, Active = true,
	}, Gui)

	local Panel = Make("Frame", {
		Name = "KeyPanel", AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(.5, 0, .5, 12),
		Size = UDim2.fromOffset(tonumber(Info.Width) or 340, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = T.Primary, BorderSizePixel = 0, Active = true,
	}, Backdrop)
	Round(Panel, 10)
	Make("UIStroke", { Color = T.Shadow, Thickness = 1, Transparency = .2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, Panel)
	Make("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14), PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14) }, Panel)
	Make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, Panel)

	local Order = 0
	local function Next() Order += 1 return Order end

	--// thumbnail (picture on top)
	if type(Info.Thumbnail) == "table" and Info.Thumbnail.Image then
		local Image = ResolveIcon(Info.Thumbnail.Image) or tostring(Info.Thumbnail.Image)
		local Picture = Make("ImageLabel", {
			Name = "Thumbnail", LayoutOrder = Next(), Size = UDim2.new(1, 0, 0, tonumber(Info.Thumbnail.Height) or 110),
			BackgroundColor3 = T.Interactables, BorderSizePixel = 0, Image = Image, ScaleType = Enum.ScaleType.Crop,
		}, Panel)
		Round(Picture, 8)

		if Info.Thumbnail.Title then
			Make("TextLabel", {
				Name = "ThumbnailTitle", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -6), Size = UDim2.new(1, -16, 0, 18),
				BackgroundTransparency = 1, Text = LocalizeText(tostring(Info.Thumbnail.Title)), TextColor3 = Color3.new(1, 1, 1),
				Font = Enum.Font.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
			}, Picture)
		end
	end

	Make("TextLabel", {
		Name = "Title", LayoutOrder = Next(), Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1,
		Text = LocalizeText(tostring(Info.Title or WindowSettings.Title or "Key System")), TextColor3 = T.Title,
		Font = Enum.Font.GothamBold, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left,
	}, Panel)

	if Info.Note and tostring(Info.Note) ~= "" then
		Make("TextLabel", {
			Name = "Note", LayoutOrder = Next(), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1, Text = LocalizeText(tostring(Info.Note)), TextColor3 = T.Description,
			Font = Enum.Font.Gotham, TextSize = 13, TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		}, Panel)
	end

	local InputBack = Make("Frame", {
		Name = "Input", LayoutOrder = Next(), Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = T.Interactables, BorderSizePixel = 0,
	}, Panel)
	Round(InputBack, 8)

	local Box = Make("TextBox", {
		Name = "KeyBox", Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
		Text = "", ClearTextOnFocus = false, PlaceholderText = LocalizeText(tostring(Info.Placeholder or "Enter Key")),
		PlaceholderColor3 = T.Placeholder, TextColor3 = T.Title, Font = Enum.Font.Gotham, TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, InputBack)

	local Message = Make("TextLabel", {
		Name = "Message", LayoutOrder = Next(), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, Text = "", Visible = false, TextColor3 = T.Description,
		Font = Enum.Font.Gotham, TextSize = 12, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
	}, Panel)

	local Row = Make("Frame", { Name = "Buttons", LayoutOrder = Next(), Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1 }, Panel)
	Make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, Row)

	local Defs = {}
	if Info.Cancel ~= false then table.insert(Defs, { Name = "Cancel", Text = "Cancel" }) end
	if Info.URL then table.insert(Defs, { Name = "GetKey", Text = "Get Key" }) end
	table.insert(Defs, { Name = "Submit", Text = "Submit", Primary = true })

	local Buttons = {}
	for Index, Def in ipairs(Defs) do
		local Count = #Defs
		local Button = Make("TextButton", {
			Name = Def.Name, LayoutOrder = Index, Size = UDim2.new(1 / Count, -8 * (Count - 1) / Count, 1, 0),
			BackgroundColor3 = Def.Primary and T.Highlight or T.Interactables, BorderSizePixel = 0, AutoButtonColor = false,
			Text = LocalizeText(Def.Text), TextColor3 = Def.Primary and BestText(T.Highlight) or T.Title,
			Font = Enum.Font.GothamMedium, TextSize = 13,
		}, Row)
		Round(Button, 5)
		pcall(function() Animations:Press(Button, .95) end)
		Buttons[Def.Name] = Button
	end

	local Result --// nil = still open
	local Checking = false

	local function Say(Text, Colour)
		Message.Text = Text
		Message.TextColor3 = Colour or T.Description
		Message.Visible = Text ~= ""
	end

	local function Submit()
		if Checking or Result ~= nil then return end
		Checking = true
		Say("Checking...", T.Description)

		local Good = Verify(Box.Text)

		if Good then
			Say("Key is valid", Color3.fromRGB(51, 199, 89))

			if Info.SaveKey and FileOk then
				pcall(function()
					if not isfolder(Folder) then makefolder(Folder) end
					writefile(KeyFile, (Box.Text:gsub("^%s+", ""):gsub("%s+$", "")))
				end)
			end

			task.wait(.25)
			Result = true
		else
			Say("Invalid key", Color3.fromRGB(239, 68, 68))
			Checking = false
		end
	end

	Connect(Buttons.Submit.MouseButton1Click, Submit)
	Connect(Box.FocusLost, function(Enter) if Enter then Submit() end end)

	if Buttons.Cancel then
		Connect(Buttons.Cancel.MouseButton1Click, function() if not Checking then Result = false end end)
	end

	if Buttons.GetKey then
		Connect(Buttons.GetKey.MouseButton1Click, function()
			if setclipboard then
				pcall(setclipboard, tostring(Info.URL))
				Say("Link copied to the clipboard", T.Description)
			else
				Say(tostring(Info.URL), T.Description)
			end
		end)
	end

	if CurrentFamily then
		for _, Object in next, Gui:GetDescendants() do PaintFont(Object) end
	end

	Tween(Backdrop, .3, { BackgroundTransparency = .45 })
	Tween(Panel, .35, { Position = UDim2.fromScale(.5, .5) }, Smooth)

	repeat task.wait() until Result ~= nil or not Gui.Parent

	local Final = Result == true
	pcall(function() Gui:Destroy() end)

	return Final
end

function Animations:Open(Window: CanvasGroup, Transparency: number, UseCurrentSize: boolean)
	local Original = (UseCurrentSize and Window.Size) or Setup.Size
	local Multiplied = Multiply(Original, 1.1)
	local Shadow = Window:FindFirstChildOfClass("UIStroke")


	SetProperty(Shadow, { Transparency = 1 })
	SetProperty(Window, {
		Size = Multiplied,
		GroupTransparency = 1,
		Visible = true,
	})

	Tween(Shadow, .25, { Transparency = 0.5 })
	Tween(Window, .25, {
		Size = Original,
		GroupTransparency = Transparency or 0,
	})
end

function Animations:Close(Window: CanvasGroup)
	local Original = Window.Size
	local Multiplied = Multiply(Original, 1.1)
	local Shadow = Window:FindFirstChildOfClass("UIStroke")

	SetProperty(Window, {
		Size = Original,
	})

	Tween(Shadow, .25, { Transparency = 1 })
	Tween(Window, .25, {
		Size = Multiplied,
		GroupTransparency = 1,
	})

	task.wait(.25)
	Window.Size = Original
	Window.Visible = false
end


function Animations:Component(Component: any, Custom: boolean)	
	Connect(Component.InputBegan, function() 
		if Custom then
			Tween(Component, .25, { Transparency = .85 });
		else
			if Component:GetAttribute("GlassTint") then
				Tween(Component, .25, { BackgroundColor3 = GlassTint(true) });
			else
				Tween(Component, .25, { BackgroundColor3 = Color(Theme.Component, 8, Setup.ThemeMode) });
			end
		end
	end)

	Connect(Component.InputEnded, function() 
		if Custom then
			Tween(Component, .25, { Transparency = 1 });
		else
			if Component:GetAttribute("GlassTint") then
				Tween(Component, .25, { BackgroundColor3 = GlassTint() });
			else
				Tween(Component, .25, { BackgroundColor3 = Theme.Component });
			end
		end
	end)
end

--// Press feel (no scaling): scaling a button also scales its TEXT, and Roblox re-rasterises text on every
--// scale step -> it looks like the text "stretches" and lags.  Instead a soft overlay fades in under the
--// text on press and fades out on release, so the text never moves or resizes.
--// Animations:Press(Button, Depth, Target)  -> input comes from Button, the overlay is added to Target (default: Button)
function Animations:Press(Button: GuiObject, Depth: number?, Target: GuiObject?)
	Target = Target or Button
	if not Button or not Target or Target:FindFirstChild("PressOverlay") then return end

	local Overlay = Instance.new("Frame")
	SetProperty(Overlay, {
		Name = "PressOverlay",
		Active = false,
		BackgroundColor3 = (Setup.ThemeMode == "Light") and Color3.new(0, 0, 0) or Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = math.max(Target.ZIndex, 1), --// same level as the button (children draw above their parent) so it is always visible
		Parent = Target,
	})

	local Round = Target:FindFirstChildOfClass("UICorner")
	if Round then
		Clone(Round).Parent = Overlay
	else
		local Corner = Instance.new("UICorner")
		Corner.CornerRadius = UDim.new(0, 8)
		Corner.Parent = Overlay
	end

	local Down = false

	local function Press()
		if Down then return end
		Down = true
		Overlay.BackgroundColor3 = (Setup.ThemeMode == "Light") and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)
		Tween(Overlay, .1, { BackgroundTransparency = .78 }, { EasingStyle = Enum.EasingStyle.Quad, EasingDirection = Enum.EasingDirection.Out })
	end

	local function Release()
		if not Down then return end
		Down = false
		Tween(Overlay, .35, { BackgroundTransparency = 1 }, { EasingStyle = Enum.EasingStyle.Quint, EasingDirection = Enum.EasingDirection.Out })
	end

	local function IsPointer(Input)
		return Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch
	end

	Connect(Button.InputBegan, function(Input) if IsPointer(Input) then Press() end end)
	Connect(Button.InputEnded, function(Input) if IsPointer(Input) then Release() end end)
	Connect(Button.MouseLeave, Release)
end

--// Library [Window]

function Library:CreateWindow(Settings: { Title: string, Size: UDim2, Transparency: number, MinimizeKeybind: Enum.KeyCode?, Blurring: boolean, Theme: string })
	Settings = Settings or {}

	--// WindUI: CreateWindow({ Localization = {...}, KeySystem = {...} })
	if Settings.Localization then Library:Localization(Settings.Localization) end

	if Settings.KeySystem then
		if not Library:KeySystem(Settings.KeySystem, Settings) then return nil end
	end

	local Window = Clone(Screen:WaitForChild("Main"));
	local Sidebar = Window:FindFirstChild("Sidebar");
	local Holder = Window:FindFirstChild("Main");
	local BG = Window:FindFirstChild("BackgroundShadow");
	local Tab = Sidebar:FindFirstChild("Tab");

	--// Make the sidebar tab list scrollable (mouse wheel / finger drag) so every tab can be reached
	do
		local Old = Tab
		local Scroll = Old

		if not Old:IsA("ScrollingFrame") then
			Scroll = Instance.new("ScrollingFrame")
			SetProperty(Scroll, {
				Name = Old.Name,
				AnchorPoint = Old.AnchorPoint,
				Position = Old.Position,
				Size = Old.Size,
				BackgroundColor3 = Old.BackgroundColor3,
				BackgroundTransparency = Old.BackgroundTransparency,
				BorderSizePixel = 0,
				LayoutOrder = Old.LayoutOrder,
				ZIndex = Old.ZIndex,
				ClipsDescendants = true,
			})

			--// an auto-sized frame can never scroll, so give it a fixed height (the rest of the sidebar)
			if Old.AutomaticSize ~= Enum.AutomaticSize.None then
				Scroll.Size = UDim2.new(Old.Size.X.Scale, Old.Size.X.Offset, 1 - Old.Position.Y.Scale, -Old.Position.Y.Offset - 6)
			end

			for _, Child in next, Old:GetChildren() do
				Child.Parent = Scroll
			end

			Scroll.Parent = Old.Parent
			Destroy(Old)
		end

		SetProperty(Scroll, {
			Active = true,
			ScrollingEnabled = true,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			ScrollBarThickness = 2,
			ScrollBarImageColor3 = Theme.Interactables,
			ScrollBarImageTransparency = 0,
			VerticalScrollBarInset = Enum.ScrollBarInset.None,
			ElasticBehavior = Enum.ElasticBehavior.Never,
		})

		Tab = Scroll
	end

	local Options = {};
	local Examples = {};
	local Opened = true;
	local DropdownClosers = {} --// every dropdown list that is open right now (closed automatically when the tab changes)
	local Maximized = false;
	local BlurEnabled = false
	local Accent = Theme.Highlight --// highlight colour (WindUI "Primary"), updated by SetTheme
	local Custom = {} --// re-theme callbacks for code-built elements
	local LastTabOrder = 0 --// LayoutOrder of the newest tab (used by AddTabDivider)
	local SyncButton = function() end --// replaced by the open/close button below
	local TabChosen = false --// becomes true once any tab was opened (by script or by click)
	local TabCount = 0

	for Index, Example in next, Window:GetDescendants() do
		if Example.Name:find("Example") and not Examples[Example.Name] then
			Examples[Example.Name] = Example
		end
	end

	--// UI Blur & More
	Drag(Window);
	Resizeable(Window, Vector2.new(411, 271), Vector2.new(9e9, 9e9));
	Setup.Transparency = Settings.Transparency or 0

	--// Start small like WindUI (580 x 460) and always fit inside the screen.
	--// CreateWindow({ KeepSize = true }) uses the given Size as it is (still fitted to the screen).
	do
		local View = Screen.AbsoluteSize
		if View.X < 1 or View.Y < 1 then View = workspace.CurrentCamera.ViewportSize end

		local Wanted = Settings.Size or UDim2.fromOffset(580, 460)
		local Width = Wanted.X.Scale * View.X + Wanted.X.Offset
		local Height = Wanted.Y.Scale * View.Y + Wanted.Y.Offset

		if not Settings.KeepSize then
			Width, Height = math.min(Width, 580), math.min(Height, 460)
		end

		Width, Height = math.min(Width, View.X * .9), math.min(Height, View.Y * .9)
		Width = math.max(Width, math.min(411, View.X * .9)) --// 411 x 271 = smallest the window can be resized to
		Height = math.max(Height, math.min(271, View.Y * .9))

		Settings.Size = UDim2.fromOffset(math.floor(Width), math.floor(Height))
	end

	Setup.Size = Settings.Size
	do
		local Picked = ResolveTheme(Settings.Theme) or (not Settings.Theme and (PendingTheme or ResolveTheme(Setup.ThemeName))) or nil
		if Settings.Theme and not Picked then warn("[UI LIB]: theme '" .. tostring(Settings.Theme) .. "' doesn't exist, using Dark") end

		Theme = Picked or ThemePresets.Dark
		Setup.ThemeName = Theme.Name or "Custom"
		Setup.ThemeMode = (Theme.Light and "Light") or "Dark"
	end

	if Settings.Blurring then
		Blurs[Settings.Title] = Blur.new(Window, 5)
		BlurEnabled = true
	end

	if Settings.MinimizeKeybind then
		Setup.Keybind = Settings.MinimizeKeybind
	end

	--// WindUI triggers: Window:OnOpen(fn) / Window:OnClose(fn) / Window:OnDestroy(fn)
	local Triggers = { Open = {}, Close = {}, Destroy = {} }
	local function Fire(Kind)
		for _, Callback in ipairs(Triggers[Kind]) do task.spawn(Callback) end
	end

	--// Animate
	local Close = function()
		if Opened then
			if BlurEnabled then
				Blurs[Settings.Title].root.Parent = nil
			end

			Opened = false
			SyncButton()
			Animations:Close(Window)
			Window.Visible = false
			Fire("Close")
		else
			Animations:Open(Window, Setup.Transparency)
			Opened = true
			SyncButton()
			Fire("Open")

			if BlurEnabled then
				Blurs[Settings.Title].root.Parent = workspace.CurrentCamera
			end
		end
	end

	for Index, Button in next, Sidebar.Top.Buttons:GetChildren() do
		if Button:IsA("TextButton") then
			local Name = Button.Name
			Animations:Component(Button, true)
			Animations:Press(Button, .86)

			Connect(Button.MouseButton1Click, function() 
				if Name == "Close" then
					--// red dot: delete the whole UI and every system in it (CreateWindow({ CloseDialog = false }) = no confirm)
					if Settings.CloseDialog == false then
						Library:DestroyAll()
					else
						Options:Popup({
							Title = Settings.CloseTitle or "Delete UI",
							Content = Settings.CloseContent or "Do you want to close this window? Everything will be deleted and you will need to run the script again to open it.",
							Buttons = {
								{ Title = "Cancel" },
								{ Title = "Delete All", Variant = "Primary", Callback = function() Library:DestroyAll() end },
							},
						})
					end
				elseif Name == "Maximize" then
					if Maximized then
						Maximized = false
						Tween(Window, .15, { Size = Setup.Size });
					else
						Maximized = true
						Tween(Window, .15, { Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 0.5 )});
					end
				elseif Name == "Minimize" then
					Opened = false
					Window.Visible = false
					SyncButton()
					Fire("Close")

					if BlurEnabled and Blurs[Settings.Title] then
						Blurs[Settings.Title].root.Parent = nil
					end
				end
			end)
		end
	end

	--// ------------------------------------------------------------------
	--// WindUI style window controls (top-right):  [ minimize ] [ fullscreen ] [ close ]
	--//   * big hit area (34x28), hover + press feedback, icons follow the theme
	--//   * minimize  = hide the window (reopen with the OpenButton / toggle key)
	--//   * fullscreen = smooth toggle, remembers the old size + position
	--//   * close     = confirm dialog -> Window:Destroy()   (CreateWindow({ CloseDialog = false }) = destroy at once)
	--// The old three colour dots are hidden; the window title now sits in the sidebar header.
	--// ------------------------------------------------------------------
	local ControlsInset = 36 --// height reserved at the top of every tab so content never sits under the buttons
	local CurrentInset = 0   --// 36 once the top bar exists (both "Buttons" and "Dots" style)
	local TabScrolls = {}    --// every tab's scroll frame + its original size / position
	local RefreshTags = function() end --// replaced by the tag strip once Window:Tag() is used
	local ControlStyle = "Buttons"
	local TagsWidth = 0    --// total width of the Window:Tag pills (the hub name leaves room for them)
	local RefitTitle = function() end
	local DoFullscreen = function() end --// set by the control buttons: toggles fullscreen
	local TopBarFrame      --// header strip across the top of the content area (holds the Window:Tag pills); filled in "Dots" style

	local function PlaceScroll(Info)
		local Scroll, Pos, Size = Info.Scroll, Info.Position, Info.Size
		local Anchor = Scroll.AnchorPoint

		Scroll.Size = UDim2.new(Size.X.Scale, Size.X.Offset, Size.Y.Scale, Size.Y.Offset - CurrentInset)
		Scroll.Position = UDim2.new(Pos.X.Scale, Pos.X.Offset, Pos.Y.Scale, Pos.Y.Offset + CurrentInset * (1 - Anchor.Y))
	end

	do
		local TopFrame = Sidebar:FindFirstChild("Top")
		local OldDots = TopFrame and TopFrame:FindFirstChild("Buttons")
		local TitleLabel
		local TitleStyle
		local DotVisible = {}

		if OldDots then
			for _, Dot in next, OldDots:GetChildren() do
				if Dot:IsA("GuiObject") then DotVisible[Dot] = Dot.Visible end
			end
		end

		--// hub name in the sidebar header (tags are placed right after it)
		--//   CreateWindow({ Title = "My Hub" })   (HubName / Name also work)   ShowTitle = false hides it
		--//   Window:SetTitle("New name")  /  Window:GetTitle()
		local TitleText = tostring(Settings.HubName or Settings.Name or Settings.Title or "")
		local ShowTitle = Settings.ShowTitle ~= false
		local FitTitle = function() end

		--// sub text under the hub name:  CreateWindow({ SubTitle = "..." })  (Subtitle / Desc also work)
		local SubText = tostring(Settings.SubTitle or Settings.Subtitle or Settings.Desc or "")
		local SubSize = tonumber(Settings.SubTitleSize or Settings.SubtitleSize) or 11
		local SubColor = Settings.SubTitleColor or Settings.SubtitleColor
		local SubLabel

		--// sub text needs more room: the header area at the top of the window grows a little (default +12px, CreateWindow({ SubTitleSpace = 16 }) to change).
		--// The sidebar header gets taller, the tab list moves down by the same amount and every tab's content starts lower, so nothing is squeezed.
		--// (decided once here, because the sub text can not be changed after CreateWindow)
		if SubText ~= "" and ShowTitle and TopFrame then
			local Extra = math.max(tonumber(Settings.SubTitleSpace or Settings.SubtitleSpace) or 12, 0)

			if Extra > 0 then
				local Size = TopFrame.Size
				TopFrame.Size = UDim2.new(Size.X.Scale, Size.X.Offset, Size.Y.Scale, Size.Y.Offset + Extra)

				local Anchor = Tab.AnchorPoint
				local Pos, TabSize = Tab.Position, Tab.Size
				Tab.Position = UDim2.new(Pos.X.Scale, Pos.X.Offset, Pos.Y.Scale, Pos.Y.Offset + Extra * (1 - Anchor.Y))
				Tab.Size = UDim2.new(TabSize.X.Scale, TabSize.X.Offset, TabSize.Y.Scale, TabSize.Y.Offset - Extra)

				ControlsInset = ControlsInset + Extra --// tab content starts below the taller header
			end
		end

		local function SubColorValue()
			if SubColor ~= nil then
				if typeof(SubColor) == "Color3" then return SubColor end
				if type(SubColor) == "string" then
					local Ok, Result = pcall(Color3.fromHex, SubColor)
					if Ok then return Result end
				end
			end
			--// default sub text colour: the title colour blended toward the window colour BY HAND (no TextTransparency),
			--// then pushed away from the background until it is always readable, whatever custom theme is used
			local Back = Theme.Primary
			local Out = Theme.Title:Lerp(Back, .3)
			local Push = (Brightness(Back) > .6) and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)

			for _ = 1, 14 do
				if math.abs(Brightness(Out) - Brightness(Back)) >= .4 then break end
				Out = Out:Lerp(Push, .15)
			end

			return Out
		end

		if TopFrame then
			TitleLabel = Instance.new("TextLabel")
			SetProperty(TitleLabel, {
				Name = "WindowTitle",
				AnchorPoint = Vector2.new(0, .5),
				Position = UDim2.new(0, 14, .5, 0),
				Size = UDim2.fromOffset(60, 20),
				BackgroundTransparency = 1,
				Text = TitleText,
				Font = Enum.Font.GothamBold,
				TextSize = 14,
				TextColor3 = Theme.Title,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 16,
				Parent = Window, --// lives in the window (not the narrow sidebar) so a long hub name can run across the top like WindUI
			})

			SubLabel = Instance.new("TextLabel")
			SetProperty(SubLabel, {
				Name = "WindowSubTitle",
				AnchorPoint = Vector2.new(0, .5),
				Position = UDim2.new(0, 14, .5, 9),
				Size = UDim2.fromOffset(60, 14),
				BackgroundTransparency = 1,
				Text = SubText,
				Font = Enum.Font.Gotham,
				TextSize = SubSize,
				TextColor3 = SubColorValue(),
				TextTransparency = 0,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Visible = SubText ~= "",
				ZIndex = 16,
				Parent = Window,
			})
			table.insert(Custom, function() SubLabel.TextColor3 = SubColorValue() end)

			--// Fallback x-position (px from the left of the sidebar header) used when the dots
			--// have not been laid out yet, so the title can never sit on top of them.
			local DotsFallback = 76

			FitTitle = function()
				if not TitleLabel or not TitleLabel.Parent then return end

				--// everything below is in WINDOW coordinates (the title is a child of the window)
				local WindowX, WindowY, WindowW = Window.AbsolutePosition.X, Window.AbsolutePosition.Y, Window.AbsoluteSize.X
				local TopX = TopFrame.AbsolutePosition.X - WindowX
				local CenterY = TopFrame.AbsolutePosition.Y - WindowY + TopFrame.AbsoluteSize.Y / 2

				--// "Buttons" style: title sits at the left edge.
				--// "Dots" style: title starts AFTER the three colour dots so they never overlap.
				local StartX = TopX + 14
				local EndX = WindowW - 10

				local Controls = Window:FindFirstChild("WindowControls")
				if ControlStyle == "Buttons" and Controls and Controls.AbsoluteSize.X > 0 then
					EndX = Controls.AbsolutePosition.X - WindowX - 8 --// stop before the control buttons
				end

				if ControlStyle == "Dots" and OldDots then
					local DotsLeft, DotsRight

					for Dot in next, DotVisible do
						--// only count dots that are really laid out (size > 0), otherwise AbsolutePosition is 0 and the title lands on top of them
						if Dot.Parent and Dot.AbsoluteSize.X > 0 then
							local Left = Dot.AbsolutePosition.X - WindowX
							local Right = Left + Dot.AbsoluteSize.X
							DotsLeft = math.min(DotsLeft or Left, Left)
							DotsRight = math.max(DotsRight or Right, Right)
						end
					end

					if DotsRight and WindowW > 0 then
						if DotsLeft > TopX + TopFrame.AbsoluteSize.X / 2 then
							--// dots sit on the right side of the header: title stays on the left and stops before them
							EndX = math.min(EndX, DotsLeft - 10)
						else
							StartX = math.max(DotsRight + 12, TopX + 14)
						end
					else
						StartX = TopX + DotsFallback
					end
				end

				local Ok, Measured = pcall(function()
					--// measured with the font the label really uses (custom fonts included)
					local Params = Instance.new("GetTextBoundsParams")
					Params.Text = TitleText
					Params.Font = TitleLabel.FontFace
					Params.Size = 14
					Params.Width = 5000
					return GetService(game, "TextService"):GetTextBoundsAsync(Params)
				end)

				if not Ok then
					Ok, Measured = pcall(function()
						return GetService(game, "TextService"):GetTextSize(TitleText, 14, Enum.Font.GothamBold, Vector2.new(5000, 20))
					end)
				end

				local Wanted = (Ok and Measured.X or 80) + 2

				--// long names are allowed: the name may use the whole top row, only leaving room for the tags after it
				local Room = math.max(EndX - StartX, 30)
				local ForTags = (TagsWidth > 0) and math.min(TagsWidth + 8, Room * .45) or 0
				local Max = math.max(Room - ForTags, 30)

				local HasSub = SubText ~= "" and ShowTitle
				--// with sub text the pair (name + sub text) is centred in the (taller) header
				local TitleY = HasSub and (CenterY - 7) or CenterY

				TitleLabel.Position = UDim2.fromOffset(StartX, TitleY)
				TitleLabel.Size = UDim2.fromOffset(math.floor(math.min(Wanted, Max)), 20)

				if SubLabel then
					SubLabel.Visible = HasSub and TitleLabel.Visible
					SubLabel.Position = UDim2.fromOffset(StartX, TitleY + 16)
					SubLabel.Size = UDim2.fromOffset(math.floor(Room), SubSize + 3)
				end
			end

			RefitTitle = FitTitle

			FitTitle()
			Connect(TopFrame:GetPropertyChangedSignal("AbsoluteSize"), FitTitle)
			Connect(Window:GetPropertyChangedSignal("AbsoluteSize"), FitTitle)
			Connect(Window:GetPropertyChangedSignal("AbsolutePosition"), FitTitle)
			Connect(TopFrame:GetPropertyChangedSignal("AbsolutePosition"), FitTitle)
			if OldDots then
				Connect(OldDots:GetPropertyChangedSignal("AbsolutePosition"), FitTitle)
				Connect(OldDots:GetPropertyChangedSignal("AbsoluteSize"), FitTitle)

				--// re-fit whenever any single dot moves / resizes (layout finishing after the window is shown)
				for Dot in next, DotVisible do
					Connect(Dot:GetPropertyChangedSignal("AbsolutePosition"), FitTitle)
					Connect(Dot:GetPropertyChangedSignal("AbsoluteSize"), FitTitle)
				end
			end
			TitleStyle = NewTextStyle(TitleLabel, function() return Theme.Title end)
			table.insert(Custom, function() TitleStyle:Refresh() end) --// keeps a custom colour / gradient after a theme change
		end

		function Options:SetTitle(Text)
			TitleText = tostring(Text or "")
			if TitleLabel then TitleLabel.Text = TitleText end
			FitTitle()
			task.defer(RefreshTags)

			--// the floating open button follows the hub name unless it has its own title
			local Custom_ = type(Settings.OpenButton) == "table" and Settings.OpenButton.Title
			if not Custom_ and Options.OpenButton and Options.OpenButton.SetTitle then
				pcall(function() Options.OpenButton:SetTitle(TitleText) end)
			end
		end

		function Options:GetTitle() return TitleText end

		--// sub text under the hub name
		--// locked like the hub name colour: the sub text can ONLY be set inside CreateWindow({...}); after that these calls are ignored
		function Options:SetSubTitle(Text)
			if Options._StyleLocked then return end
			SubText = tostring(Text or "")
			if SubLabel then SubLabel.Text = SubText end
			FitTitle()
			task.defer(RefreshTags)
		end

		function Options:GetSubTitle() return SubText end

		function Options:SetSubTitleColor(Color)
			if Options._StyleLocked then return end
			SubColor = Color
			if SubLabel then
				SubLabel.TextColor3 = SubColorValue()
				SubLabel.TextTransparency = 0
			end
		end

		function Options:SetSubTitleSize(Size)
			if Options._StyleLocked then return end
			SubSize = tonumber(Size) or SubSize
			if SubLabel then SubLabel.TextSize = SubSize end
			FitTitle()
		end

		Options.SetSubtitle, Options.GetSubtitle = Options.SetSubTitle, Options.GetSubTitle
		Options.SetSubtitleColor, Options.SetSubtitleSize = Options.SetSubTitleColor, Options.SetSubTitleSize

		--// Hub name colour / gradient
		--//   CreateWindow({ Title = "My Hub", TitleColor = "#ffcc00" })
		--//   CreateWindow({ Title = "My Hub", TitleGradient = { "#ff0080", "#7928ca" }, TitleRotation = 0, TitleAnimated = true, TitleSpeed = 40 })
		--//   Window:SetTitleColor("#ffcc00" | Color3)   Window:SetTitleGradient(stops, { Rotation, Animate, Speed })   Window:SetTitleRotation(deg)
		--//   Window:AnimateTitle(true | false | nil(toggle), speed?)   Window:RemoveTitleColor()  -> theme colour   Window:GetTitleGradient()
		--//   The floating open button's title follows the hub name colour unless the button has its own (OpenButton:SetTitleColor / SetTitleGradient).
		local function MirrorTitle()
			local OB = Options.OpenButton
			if not (TitleStyle and OB and OB.TitleStyle) or OB._OwnTitleStyle then return end

			local Target = OB.TitleStyle
			if TitleStyle.Info then
				Target:SetGradient(TitleStyle.Info, { Animate = TitleStyle.Spin.On, Speed = TitleStyle.Spin.Speed })
			elseif TitleStyle.Color then
				Target:SetColor(TitleStyle.Color)
			else
				Target:Remove()
			end
		end
		Options._MirrorTitle = MirrorTitle

		function Options:SetTitleColor(Color)
			if TitleStyle and not Options._StyleLocked then TitleStyle:SetColor(Color) MirrorTitle() end
		end

		function Options:SetTitleGradient(Stops, Props)
			if TitleStyle and not Options._StyleLocked then TitleStyle:SetGradient(Stops, Props) MirrorTitle() end
		end

		function Options:SetTitleRotation(Degrees)
			if TitleStyle and not Options._StyleLocked then TitleStyle:SetRotation(Degrees) MirrorTitle() end
		end

		function Options:AnimateTitle(On, Speed)
			if TitleStyle and not Options._StyleLocked then TitleStyle.Spin:Set(On, Speed) MirrorTitle() end
		end

		function Options:RemoveTitleColor()
			if TitleStyle and not Options._StyleLocked then TitleStyle:Remove() MirrorTitle() end
		end

		function Options:GetTitleGradient() return TitleStyle and TitleStyle.Info end

		if Settings.TitleGradient ~= nil then
			local Animate = Settings.TitleAnimated
			if Animate == nil and Settings.TitleSpeed ~= nil then Animate = true end --// TitleSpeed alone starts the rotation

			Options:SetTitleGradient(Settings.TitleGradient, { Rotation = Settings.TitleRotation, Animate = Animate, Speed = Settings.TitleSpeed })
		elseif Settings.TitleColor ~= nil then
			Options:SetTitleColor(Settings.TitleColor)
		end

		function Options:SetFont(Value) return Library:SetFont(Value) end
		function Options:GetFont() return CurrentFamily end

		--// font changed -> hub name / tags are measured again
		function Options:_RefitFont()
			RefitTitle()
			task.defer(RefreshTags)
		end
		Options.SetHubName, Options.GetHubName = Options.SetTitle, Options.GetTitle

		--// bar
		local Bar = Instance.new("Frame")
		SetProperty(Bar, {
			Name = "WindowControls",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -8, 0, 4),
			Size = UDim2.fromOffset(0, 28),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 20,
			Parent = Window,
		})

		local BarLayout = Instance.new("UIListLayout")
		SetProperty(BarLayout, {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 4),
			Parent = Bar,
		})

		local RedHover = Color3.fromRGB(239, 68, 68)

		local function NewControl(Name, Order, Danger)
			local Control = Instance.new("TextButton")
			SetProperty(Control, {
				Name = "Ctrl" .. Name,
				LayoutOrder = Order,
				Size = UDim2.fromOffset(34, 28),
				BackgroundColor3 = Danger and RedHover or Theme.Title,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				ZIndex = 21,
				Parent = Bar,
			})

			local Round = Instance.new("UICorner")
			Round.CornerRadius = UDim.new(0, 8)
			Round.Parent = Control

			local HoverAlpha = Danger and .72 or .9
			local Inside = false

			Connect(Control.MouseEnter, function()
				Inside = true
				Tween(Control, .2, { BackgroundTransparency = HoverAlpha }, Smooth)
			end)

			Connect(Control.MouseLeave, function()
				Inside = false
				Tween(Control, .3, { BackgroundTransparency = 1 }, Smooth)
			end)

			Animations:Press(Control)

			table.insert(Custom, function()
				if not Danger then Control.BackgroundColor3 = Theme.Title end
			end)

			return Control
		end

		local function NewIcon(Control, Name)
			local Image = ResolveIcon(Name) or Name
			local Icon = Instance.new("ImageLabel")
			SetProperty(Icon, {
				Name = "CtrlIcon",
				AnchorPoint = Vector2.new(.5, .5),
				Position = UDim2.fromScale(.5, .5),
				Size = UDim2.fromOffset(16, 16),
				BackgroundTransparency = 1,
				Image = Image,
				ImageColor3 = Theme.Title,
				ZIndex = 22,
				Parent = Control,
			})
			Icon:SetAttribute("NoTheme", true)
			table.insert(Custom, function() Icon.ImageColor3 = Theme.Title end)

			return Icon
		end

		--// 1) minimize
		local Minimize = NewControl("Minimize", 1, false)
		NewIcon(Minimize, "minus")

		--// 2) fullscreen (icon is drawn: one square = enter, two squares = restore)
		local Fullscreen = NewControl("Fullscreen", 2, false)
		local Squares = {}

		local function NewSquare(Name)
			local Box = Instance.new("Frame")
			SetProperty(Box, {
				Name = Name,
				AnchorPoint = Vector2.new(.5, .5),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 22,
				Parent = Fullscreen,
			})

			local Rounded = Instance.new("UICorner")
			Rounded.CornerRadius = UDim.new(0, 2)
			Rounded.Parent = Box

			local Line = Instance.new("UIStroke")
			SetProperty(Line, { Name = "CtrlStroke", Thickness = 1.5, Color = Theme.Title, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = Box })

			table.insert(Custom, function() Line.Color = Theme.Title end)
			table.insert(Squares, Box)

			return Box
		end

		local Front, Back = NewSquare("CtrlFront"), NewSquare("CtrlBack")

		local function DrawFullscreenIcon(IsMax)
			if IsMax then
				Front.Size, Front.Position = UDim2.fromOffset(8, 8), UDim2.new(.5, -2, .5, 2)
				Back.Size, Back.Position = UDim2.fromOffset(8, 8), UDim2.new(.5, 2, .5, -2)
				Back.Visible = true
			else
				Front.Size, Front.Position = UDim2.fromOffset(11, 11), UDim2.fromScale(.5, .5)
				Back.Visible = false
			end
		end

		DrawFullscreenIcon(false)

		local SavedPosition
		DoFullscreen = function()
			if Maximized then
				Maximized = false
				DrawFullscreenIcon(false)
				Tween(Window, .4, { Size = Setup.Size, Position = SavedPosition or Window.Position }, Smooth)
			else
				Maximized = true
				SavedPosition = Window.Position
				DrawFullscreenIcon(true)
				Tween(Window, .4, { Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(.5, .5) }, Smooth)
			end
		end
		Connect(Fullscreen.MouseButton1Click, function() DoFullscreen() end)

		--// 3) close
		local CloseButton = NewControl("Close", 3, true)
		NewIcon(CloseButton, "x")

		Connect(Minimize.MouseButton1Click, function()
			if Opened then Close() end
		end)

		Connect(CloseButton.MouseButton1Click, function()
			if Settings.CloseDialog == false then
				Library:DestroyAll()
				return
			end

			Options:Popup({
				Title = Settings.CloseTitle or "Delete UI",
				Content = Settings.CloseContent or "Do you want to close this window? Everything will be deleted and you will need to run the script again to open it.",
				Buttons = {
					{ Title = "Cancel" },
					{ Title = "Delete All", Variant = "Primary", Callback = function() Library:DestroyAll() end },
				},
			})
		end)

		--// WindUI: Window:CreateTopbarButton("Name", "lucide-icon", callback, order)
		--//   small button left of [ minimize ][ fullscreen ][ close ] (same look + hover + press as them)
		--//   Window:DisableTopbarButtons({ "Minimize", "Fullscreen", "Close", "Name" }) / :EnableTopbarButtons({ ... })
		local TopbarList = {}
		local TopbarCount = 0

		function Options:CreateTopbarButton(Name, Icon, Callback, Order)
			Name = tostring(Name or "Button")
			TopbarCount += 1

			if TopbarList[Name] and TopbarList[Name].Parent then Destroy(TopbarList[Name]) end

			local Control = NewControl("Top" .. Name, -1000 + (tonumber(Order) or TopbarCount), false)
			TopbarList[Name] = Control

			if ResolveIcon(Icon) then
				NewIcon(Control, Icon)
			else
				SetProperty(Control, { Text = tostring(Icon or Name):sub(1, 2), TextColor3 = Theme.Title, Font = Enum.Font.GothamBold, TextSize = 12 })
				table.insert(Custom, function() Control.TextColor3 = Theme.Title end)
			end

			Connect(Control.MouseButton1Click, function()
				if type(Callback) == "function" then task.spawn(Callback) end
			end)

			local Object = { Instance = Control }
			function Object:Destroy() Destroy(Control) TopbarList[Name] = nil end
			function Object:SetVisible(Visible) Control.Visible = Visible ~= false end
			function Object:SetIcon(NewIconName)
				local Image = ResolveIcon(NewIconName)
				local Existing = Control:FindFirstChild("CtrlIcon")
				if Image and Existing then Existing.Image = Image end
			end

			return Object
		end

		local function TopbarByName(Name)
			Name = tostring(Name)
			local Lower = Name:lower()
			if Lower == "minimize" then return Minimize end
			if Lower == "fullscreen" then return Fullscreen end
			if Lower == "close" then return CloseButton end
			return TopbarList[Name]
		end

		function Options:DisableTopbarButtons(Names)
			for _, Name in ipairs(type(Names) == "table" and Names or { Names }) do
				local Control = TopbarByName(Name)
				if Control then Control.Visible = false end
			end
		end

		function Options:EnableTopbarButtons(Names)
			for _, Name in ipairs(type(Names) == "table" and Names or { Names }) do
				local Control = TopbarByName(Name)
				if Control then Control.Visible = true end
			end
		end

		--// ---------------------------------------------------------------
		--// Control style:  "Buttons" (WindUI: minimize / fullscreen / close, top-right)
		--//                 "Dots"    (the original three colour dots)
		--// CreateWindow({ ControlStyle = "Dots" })   Window:SetControlStyle("Buttons")   Window:GetControlStyle()
		--// ---------------------------------------------------------------
		--// ---------------------------------------------------------------
		--// Top bar  (right of the sidebar, same height as the control buttons)
		--//   "Dots"    -> visible filled bar, tags live inside it and can be as long as the window is wide
		--//   "Buttons" -> invisible, only holds the tags and stops before [ minimize ][ fullscreen ][ close ]
		--// ---------------------------------------------------------------
		TopBarFrame = Instance.new("Frame")
		SetProperty(TopBarFrame, {
			Name = "WindowTopBar",
			Position = UDim2.fromOffset(0, 4),
			Size = UDim2.fromOffset(0, 28),
			BackgroundColor3 = Theme.Interactables,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 15,
			Parent = Window,
		})

		local TopBarCorner = Instance.new("UICorner")
		TopBarCorner.CornerRadius = UDim.new(0, 8)
		TopBarCorner.Parent = TopBarFrame

		local function LayoutTopBar()
			if not TopBarFrame or not TopBarFrame.Parent then return end

			local WindowX, WindowW = Window.AbsolutePosition.X, Window.AbsoluteSize.X
			local Left = Sidebar.AbsolutePosition.X + Sidebar.AbsoluteSize.X - WindowX + 8
			local Right = WindowW - 8

			if ControlStyle == "Buttons" and Bar.AbsoluteSize.X > 0 then
				Right = Bar.AbsolutePosition.X - WindowX - 8 --// stop before the control buttons
			end

			TopBarFrame.Position = UDim2.fromOffset(Left, 4)
			TopBarFrame.Size = UDim2.fromOffset(math.max(Right - Left, 0), 28)
		end

		Connect(Window:GetPropertyChangedSignal("AbsoluteSize"), LayoutTopBar)
		Connect(Window:GetPropertyChangedSignal("AbsolutePosition"), LayoutTopBar)
		Connect(Sidebar:GetPropertyChangedSignal("AbsoluteSize"), LayoutTopBar)
		Connect(Bar:GetPropertyChangedSignal("AbsoluteSize"), LayoutTopBar)
		Connect(Bar:GetPropertyChangedSignal("AbsoluteSize"), function() RefitTitle() end)
		table.insert(Custom, function() TopBarFrame.BackgroundColor3 = Theme.Interactables end)

		local Aliases = {
			buttons = "Buttons", button = "Buttons", windui = "Buttons", modern = "Buttons", icons = "Buttons",
			dots = "Dots", dot = "Dots", mac = "Dots", classic = "Dots", circles = "Dots",
		}

		local function ApplyStyle(Style)
			local ShowButtons = Style == "Buttons"
			ControlStyle = Style

			Bar.Visible = ShowButtons
			if TitleLabel then TitleLabel.Visible = ShowTitle end

			for Dot, Original in next, DotVisible do
				if Dot.Parent then Dot.Visible = (not ShowButtons) and Original end
			end

			DrawFullscreenIcon(Maximized)

			--// the top bar exists in both styles, so the tab content always starts below it
			CurrentInset = ControlsInset
			TopBarFrame.BackgroundTransparency = 1 --// no filled band: nothing that looks like a divider line
			LayoutTopBar()
			for _, Info in ipairs(TabScrolls) do
				if Info.Scroll.Parent then PlaceScroll(Info) end
			end

			FitTitle()
			RefreshTags()
			task.defer(function() FitTitle() RefreshTags() end)
		end

		function Options:SetControlStyle(Style)
			local Key = Aliases[tostring(Style):lower()]

			if not Key then
				warn("[UI LIB]: control style '" .. tostring(Style) .. "' doesn't exist - use \"Buttons\" or \"Dots\"")
				return false
			end

			ApplyStyle(Key)
			return true
		end

		function Options:GetControlStyle() return ControlStyle end

		ApplyStyle(Aliases[tostring(Settings.ControlStyle or "Buttons"):lower()] or "Buttons")

		--// ---------------------------------------------------------------
		--// Divider lines of the template (sidebar header underline, sidebar | content split ...)
		--// are hidden, like WindUI's clean header.   CreateWindow({ ShowDividers = true }) keeps them.
		--// CreateWindow({ DebugDividers = true }) prints what was hidden.
		--// ---------------------------------------------------------------
		if Settings.ShowDividers ~= true then
			local LineNames = { underline = true, line = true, divider = true, separator = true, border = true, seperator = true }
			local Hidden = {}

			local function IsThin(Obj)
				local Size = Obj.Size
				return (Size.Y.Scale == 0 and Size.Y.Offset <= 2) or (Size.X.Scale == 0 and Size.X.Offset <= 2)
			end

			local function Scan(Parent)
				if not Parent then return end

				for _, Obj in next, Parent:GetChildren() do
					if Obj:IsA("Frame") and Obj ~= TopBarFrame and Obj.Name ~= "WindowControls" and Obj.Name ~= "BackgroundShadow" then
						if LineNames[Obj.Name:lower()] or (IsThin(Obj) and #Obj:GetChildren() == 0) then
							Obj.Visible = false
							table.insert(Hidden, Obj:GetFullName())
						end
					elseif Obj:IsA("UIStroke") and Parent ~= Window and Obj.Name ~= "Outline" then
						--// stroke drawn around the sidebar / its header
						Obj.Enabled = false
						table.insert(Hidden, Obj:GetFullName())
					end
				end
			end

			Scan(Window)
			Scan(Sidebar)
			Scan(Sidebar:FindFirstChild("Top"))
			Scan(Holder)

			if Settings.DebugDividers then print("[UI LIB]: hidden divider objects:\n" .. table.concat(Hidden, "\n")) end
		end
	end

	Connect(Services.Input.InputBegan, function(Input, Focused) 
		if (Input == Setup.Keybind or Input.KeyCode == Setup.Keybind) and not Focused then
			Close()
		end
	end)

	--// Tab Functions

	local PageHome = setmetatable({}, { __mode = "k" }) --// page -> its original Position (so the slide always returns to the exact spot)
	local PageToken = setmetatable({}, { __mode = "k" }) --// page -> latest animation id (rapid tab clicking never glitches)
	local PageLift = 16 --// pixels a page glides while it fades in / out

	--// closes every open dropdown list (also used by Window:CloseDropdowns())
	local function CloseAllDropdowns()
		local List = {}
		for Closer in next, DropdownClosers do table.insert(List, Closer) end
		for _, Closer in ipairs(List) do pcall(Closer) end
	end

	function Options:CloseDropdowns() CloseAllDropdowns() end

	function Options:SetTab(Name: string)
		TabChosen = true
		CloseAllDropdowns() --// a dropdown list never stays open on top of another tab

		--// ---- sidebar buttons: smooth highlight ----
		for Index, Button in next, Tab:GetChildren() do
			if Button:IsA("TextButton") then
				local Opened, SameName = Button.Value, (Button.Name == Name);
				local Padding = Button:FindFirstChildOfClass("UIPadding");
				local Text, Icon = Button:FindFirstChild("TextLabel"), Button:FindFirstChild("ICO")

				if SameName and not Opened.Value then
					--// scroll the sidebar so the selected tab is visible
					task.defer(function()
						if Tab:IsA("ScrollingFrame") and Tab.AbsoluteWindowSize.Y > 0 then
							local Top = Button.AbsolutePosition.Y - Tab.AbsolutePosition.Y + Tab.CanvasPosition.Y
							local Bottom = Top + Button.AbsoluteSize.Y + 6

							if Top < Tab.CanvasPosition.Y then
								Tween(Tab, .45, { CanvasPosition = Vector2.new(0, math.max(Top - 6, 0)) }, Smooth)
							elseif Bottom > Tab.CanvasPosition.Y + Tab.AbsoluteWindowSize.Y then
								Tween(Tab, .45, { CanvasPosition = Vector2.new(0, Bottom - Tab.AbsoluteWindowSize.Y) }, Smooth)
							end
						end
					end)

					Tween(Padding, .5, { PaddingLeft = UDim.new(0, 25) }, Smooth);
					Tween(Button, .5, { BackgroundTransparency = 0.9, Size = UDim2.new(1, -15, 0, 30) }, Smooth);
					SetProperty(Opened, { Value = true });

					--// the chosen tab "pops" a little: icon + text brighten
					if Text and Text.TextTransparency > 0 and not (StoredInfo["Tabs"][Name] and StoredInfo["Tabs"][Name].Locked) then
						Tween(Text, .35, { TextTransparency = 0 }, Smooth)
					end
				elseif not SameName and Opened.Value then
					Tween(Padding, .45, { PaddingLeft = UDim.new(0, 20) }, Smooth);
					Tween(Button, .45, { BackgroundTransparency = 1, Size = UDim2.new(1, -44, 0, 30) }, Smooth);
					SetProperty(Opened, { Value = false });
				end
			end
		end

		--// ---- pages: cross-fade + glide (old page drifts up and fades, new page rises from below) ----
		for Index, Main in next, Holder:GetChildren() do
			if Main:IsA("CanvasGroup") then
				local Opened, SameName = Main.Value, (Main.Name == Name);
				local Scroll = Main:FindFirstChild("ScrollingFrame");

				if not PageHome[Main] then PageHome[Main] = Main.Position end
				local Home = PageHome[Main]

				if SameName and not Opened.Value then
					Opened.Value = true

					PageToken[Main] = (PageToken[Main] or 0) + 1
					local Mine = PageToken[Main]

					local WasHidden = not Main.Visible or Main.GroupTransparency > .98

					--// start a little lower and invisible, then glide up into place
					if WasHidden then
						Main.GroupTransparency = 1
						Main.Position = UDim2.new(Home.X.Scale, Home.X.Offset, Home.Y.Scale, Home.Y.Offset + PageLift)
					end

					Main.Visible = true
					Main.ZIndex = 2 --// new page always sits above the one that is fading out

					--// tiny delay so the old page starts leaving first -> feels like one fluid motion
					task.delay(WasHidden and .06 or 0, function()
						if PageToken[Main] ~= Mine or not Main.Parent then return end

						Tween(Main, .5, { GroupTransparency = 0, Position = Home }, Smooth);
					end)

					if Scroll then
						pcall(function() Scroll.CanvasPosition = Vector2.new(0, 0) end)
					end

				elseif not SameName and Opened.Value then
					Opened.Value = false

					PageToken[Main] = (PageToken[Main] or 0) + 1
					local Mine = PageToken[Main]

					Main.ZIndex = 1

					--// fades out while drifting UP a little (opposite to the way the new page arrives)
					Tween(Main, .22, {
						GroupTransparency = 1,
						Position = UDim2.new(Home.X.Scale, Home.X.Offset, Home.Y.Scale, Home.Y.Offset - PageLift * .6),
					}, SmoothIn);

					task.delay(.24, function()
						--// only hide if the user did not switch back to this tab meanwhile (fixes flicker)
						if PageToken[Main] == Mine and not Opened.Value and Main.Parent then
							Main.Visible = false
							Main.Position = Home
						end
					end)
				end
			end
		end
	end

	local SectionStates = {} --// [SectionName] = { Opened = bool, Arrow = TextLabel }

	--// show / hide every tab button that belongs to a category
	local function PaintSection(Name: string, Animate: boolean?)
		local State = SectionStates[Name]
		if not State then return end

		for _, Info in next, StoredInfo["Tabs"] do
			if Info.Section == Name and Info[1] then
				Info[1].Visible = State.Opened
			end
		end

		if Animate then
			Tween(State.Arrow, .35, { Rotation = (State.Opened and 90) or 0 }, Smooth)
		else
			State.Arrow.Rotation = (State.Opened and 90) or 0
		end
	end

	--// Options:ToggleSection("Name", true/false/nil)
	function Options:ToggleSection(Name: string, Opened: boolean?)
		local State = SectionStates[Name]
		if not State then return end

		if Opened == nil then Opened = not State.Opened end
		State.Opened = Opened
		PaintSection(Name, true)
	end

	--// Category in the sidebar. The name is optional (like WindUI):
	--//   Window:AddTabSection({ Name = "Main", Order = 1 })    -> category with a title (+ arrow to open / close it)
	--//   Window:AddTabSection({ Order = 2 })                   -> no title: just a gap that separates groups of tabs
	--//   local Group = Window:AddTabSection({ Order = 2 })     -> use  Section = Group  in AddTab (or Section = Group.Name)
	--//   Divider = true  -> thin line on the category (works with or without a title);  default = no line
	local SectionCount = 0

	function Options:AddTabSection(Settings: { Name: string?, Title: string?, Order: number, Opened: boolean? })
		Settings = Settings or {}
		SectionCount = SectionCount + 1

		local Title = Settings.Title or Settings.Name
		local HasTitle = Title ~= nil and tostring(Title) ~= ""
		Title = HasTitle and tostring(Title) or ""

		local Key = Settings.Id or (HasTitle and Title) or ("__section" .. SectionCount)
		local Order = Settings.Order or SectionCount

		local Example = Examples["SectionExample"];
		local Section = Clone(Example);

		--// Divider = true draws a thin line (at the top of the category, or in the gap of a title-less one)
		--// Divider = false / nil: no line.     Group:SetDivider(true / false) changes it later.
		local Line
		local function SetDivider(On)
			if On and not Line then
				Line = Instance.new("Frame")
				SetProperty(Line, {
					Name = "SectionDivider",
					AnchorPoint = Vector2.new(.5, HasTitle and 0 or .5),
					Position = UDim2.new(.5, 0, HasTitle and 0 or .5, 0),
					Size = UDim2.new(1, -20, 0, 1),
					BackgroundColor3 = Theme.Outline,
					BackgroundTransparency = .65,
					BorderSizePixel = 0,
					ZIndex = Section.ZIndex + 1,
					Parent = Section,
				})
			elseif not On and Line then
				Line:Destroy()
				Line = nil
			end
		end

		table.insert(Custom, function() if Line then Line.BackgroundColor3 = Theme.Outline end end)

		StoredInfo["Sections"][Key] = Order
		SetProperty(Section, { 
			Parent = Example.Parent,
			Text = Title,
			Name = Key,
			LayoutOrder = Order,
			Visible = true
		});

		--// no title: a thin gap, no arrow, nothing to click (the tabs are always shown)
		if not HasTitle then
			Section.Size = UDim2.new(Section.Size.X.Scale, Section.Size.X.Offset, 0, 8)
			SectionStates[Key] = { Opened = true, Arrow = Instance.new("TextLabel") }
			SetDivider(Settings.Divider == true)

			return { Name = Key, Key = Key, Instance = Section, SetDivider = function(_, On) SetDivider(On) end }
		end

		--// arrow on the right side of the category title
		local Arrow = Instance.new("TextLabel")
		SetProperty(Arrow, {
			Name = "Arrow",
			AnchorPoint = Vector2.new(1, .5),
			Position = UDim2.new(1, -8, .5, 0),
			Size = UDim2.fromOffset(20, 20),
			BackgroundTransparency = 1,
			Text = "›",
			Font = Enum.Font.GothamBold,
			TextSize = 22,
			TextColor3 = Theme.Icon,
			ZIndex = Section.ZIndex + 1,
			Parent = Section,
		})

		--// the whole title row is the open / close button
		local Hit = Instance.new("TextButton")
		SetProperty(Hit, {
			Name = "Toggle",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = Section.ZIndex + 2,
			Parent = Section,
		})

		SectionStates[Key] = { Opened = Settings.Opened ~= false, Arrow = Arrow }
		PaintSection(Key, false)

		Connect(Hit.MouseButton1Click, function()
			Options:ToggleSection(Key)
		end)

		table.insert(Custom, function() Arrow.TextColor3 = Theme.Icon end)

		SetDivider(Settings.Divider == true)

		return { Name = Key, Key = Key, Instance = Section, SetDivider = function(_, On) SetDivider(On) end }
	end

	function Options:AddTab(Settings: { Title: string, Icon: string, Section: string? })
		if StoredInfo["Tabs"][Settings.Title] then 
			error("[UI LIB]: A tab with the same name has already been created") 
		end 

		if type(Settings.Section) == "table" then Settings.Section = Settings.Section.Key or Settings.Section.Name end

		local Example, MainExample = Examples["TabButtonExample"], Examples["MainExample"];
		local Section = StoredInfo["Sections"][Settings.Section];
		local Main = Clone(MainExample);
		local Tab = Clone(Example);

		if not Settings.Icon then
			Destroy(Tab["ICO"]);
		else
			SetProperty(Tab["ICO"], { Image = ResolveIcon(Settings.Icon) or Settings.Icon });
		end

		TabCount = TabCount + 1
		StoredInfo["Tabs"][Settings.Title] = { Tab, Order = TabCount, Section = Settings.Section }
		SetProperty(Tab["TextLabel"], { Text = Settings.Title });

		SetProperty(Main, { 
			Parent = MainExample.Parent,
			Name = Settings.Title;
		});

		SetProperty(Tab, { 
			Parent = Example.Parent,
			LayoutOrder = Section or #StoredInfo["Sections"] + 1,
			Name = Settings.Title;
			Visible = not (SectionStates[Settings.Section] and not SectionStates[Settings.Section].Opened);
		});

		LastTabOrder = Tab.LayoutOrder

		--// First run: open the first tab automatically (the one at the top of the sidebar).
		--// Deferred so every AddTab of the script has run; skipped if the script / user already picked a tab.
		task.defer(function()
			if TabChosen then return end

			local BestName, BestOrder, BestCreated
			for Name, Info in next, StoredInfo["Tabs"] do
				if not Info.Locked then
					local Order = Info[1].LayoutOrder

					if not BestName or Order < BestOrder or (Order == BestOrder and Info.Order < BestCreated) then
						BestName, BestOrder, BestCreated = Name, Order, Info.Order
					end
				end
			end

			if BestName then Options:SetTab(BestName) end
		end)

		--// smooth hover + press squish on the sidebar tab buttons
		do
			local Selected = Tab:FindFirstChild("Value")

			Tab.InputBegan:Connect(function(Input)
				if Input.UserInputType == Enum.UserInputType.MouseMovement and Selected and not Selected.Value then
					Tween(Tab, .3, { BackgroundTransparency = .94 }, Smooth)
				end
			end)

			Tab.InputEnded:Connect(function(Input)
				if Input.UserInputType == Enum.UserInputType.MouseMovement and Selected and not Selected.Value then
					Tween(Tab, .4, { BackgroundTransparency = 1 }, Smooth)
				end
			end)

		end

		Tab.MouseButton1Click:Connect(function()
			local Info = StoredInfo["Tabs"][Tab.Name]
			if Info and Info.Locked then return end --// LockTab

			Options:SetTab(Tab.Name);
		end)

		--// keep tab content clear of the top-right window controls (only in "Buttons" style)
		do
			local Scroll = Main.ScrollingFrame
			local Info = { Scroll = Scroll, Position = Scroll.Position, Size = Scroll.Size }

			table.insert(TabScrolls, Info)
			PlaceScroll(Info)
		end

		return Main.ScrollingFrame
	end
	
	--// popups, dropdown lists, colour picker and notifications are solid boxes in the theme's Dialog colour (set Dialog = "#.." in your theme).
	--// Never see-through: the glass pass leaves them alone (see "SolidBox")
	local function SolidBoxColor()
		return Theme.Dialog
	end

	--// Notifications
	
	function Options:Notify(Settings: { Title: string, Description: string, Duration: number }) 
		local Notification = Clone(Components["Notification"]);
		local Title, Description = Options:GetLabels(Notification);
		local Timer = Notification["Timer"];
		
		SetProperty(Title, { Text = Settings.Title });
		SetProperty(Description, { Text = Settings.Description or Settings.Content });
		SetProperty(Notification, {
			Parent = NotifyFrame or NotifyGui,
		})

		--// follows the theme: Dialog colour box, Outline border, theme text colours, Accent timer bar
		Notification.BackgroundColor3 = SolidBoxColor()
		local NotifyStroke = Notification:FindFirstChildOfClass("UIStroke")
		if NotifyStroke then NotifyStroke.Color = Theme.Outline end
		Title.TextColor3 = Theme.Title
		Description.TextColor3 = Theme.Description
		Timer.BackgroundColor3 = Theme.Accent

		--// always above everything else (also when ZIndexBehavior is Global)
		Notification.ZIndex = 5000
		for _, Descendant in next, Notification:GetDescendants() do
			if Descendant:IsA("GuiObject") then Descendant.ZIndex = 5000 + math.min(Descendant.ZIndex, 50) end
		end
		
		task.spawn(function() 
			local Duration = Settings.Duration or 2
			local Wait = task.wait;
			
			Animations:Open(Notification, Setup.Transparency, true); Tween(Timer, Duration, { Size = UDim2.new(0, 0, 0, 4) });
			Wait(Duration);
			Animations:Close(Notification);
			Wait(1);
			Notification:Destroy();
		end)
	end

	--// Component Functions

	function Options:GetLabels(Component)
		local Labels = Component:FindFirstChild("Labels")

		return Labels.Title, Labels.Description
	end

	--// Puts an icon on the left or right edge of a row and keeps the labels clear of it (WindUI: Icon / IconAlign / InputIcon)
	local function SideIcon(Row, Icon, Left, Name)
		local Image = ResolveIcon(Icon) or Icon
		if type(Image) ~= "string" or Image == "" then return end

		local Pic = Instance.new("ImageLabel")
		SetProperty(Pic, {
			Name = Name or "ButtonIcon",
			AnchorPoint = Vector2.new(Left and 0 or 1, .5),
			Position = UDim2.new(Left and 0 or 1, Left and 12 or -12, .5, 0),
			Size = UDim2.fromOffset(18, 18),
			BackgroundTransparency = 1,
			Image = Image,
			ImageColor3 = Theme.Icon,
			Parent = Row,
		})

		if Left then
			local Labels = Row:FindFirstChild("Labels")

			if Labels then
				local Pad = Labels:FindFirstChildOfClass("UIPadding")

				if not Pad then
					Pad = Instance.new("UIPadding")
					Pad.Parent = Labels
				end

				Pad.PaddingLeft = UDim.new(0, Pad.PaddingLeft.Offset + 30)
			end
		end

		return Pic
	end

	function Options:AddSection(Settings: { Name: string, Tab: Instance }) 
		local Section = Clone(Components["Section"]);
		SetProperty(Section, {
			Text = Settings.Name or Settings.Title,
			Parent = Settings.Tab,
			Visible = true,
		})

		--// WindUI: TextXAlignment = "Left" | "Center" | "Right"
		if Settings.TextXAlignment then
			pcall(function() Section.TextXAlignment = Enum.TextXAlignment[Settings.TextXAlignment] end)
		end

		--// WindUI: Icon = "lucide-name" / "rbxassetid://.." (icon in front of the section title)
		if Settings.Icon and Settings.Icon ~= "" then
			local Source = ResolveIcon(Settings.Icon) or Settings.Icon

			if type(Source) == "string" and Source ~= "" then
				local Pic = Instance.new("ImageLabel")

				SetProperty(Pic, {
					Name = "SectionIcon",
					AnchorPoint = Vector2.new(0, .5),
					Position = UDim2.new(0, 0, .5, 0),
					Size = UDim2.fromOffset(16, 16),
					BackgroundTransparency = 1,
					Image = Source,
					ImageColor3 = Section.TextColor3,
					Parent = Section,
				})

				local Pad = Section:FindFirstChildOfClass("UIPadding")

				if not Pad then
					Pad = Instance.new("UIPadding")
					Pad.Parent = Section
				end

				Pad.PaddingLeft = UDim.new(0, Pad.PaddingLeft.Offset + 22)
			end
		end

		local Object = { Instance = Section }

		function Object:SetTitle(Text) Section.Text = Text end
		function Object:Destroy() Destroy(Section) end

		return Object
	end
	
	function Options:AddButton(Settings: { [string]: any }) 
		local Button = Clone(Components["Button"]);
		local Title, Description = Options:GetLabels(Button);
		local Fill --// only used when Color is given

		Connect(Button.MouseButton1Click, function()
			if Settings.Callback then Settings.Callback() end
		end)
		Animations:Component(Button)
		SetProperty(Title, { Text = Settings.Title });
		SetProperty(Description, { Text = Settings.Description });
		SetProperty(Button, {
			Name = Settings.Title,
			Parent = Settings.Tab,
			Visible = true,
		})
		Animations:Press(Button)

		--// Coloured button (WindUI: Color = Color3)
		if Settings.Color then
			Button.BackgroundTransparency = 1

			Fill = Instance.new("Frame")
			SetProperty(Fill, {
				Name = "ColorFill",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Settings.Color,
				BorderSizePixel = 0,
				ZIndex = 0,
				Parent = Button,
			})

			local Rounded = false
			for _, Child in next, Button:GetChildren() do
				if Child:IsA("UICorner") then
					Clone(Child).Parent = Fill
					Rounded = true
				end
			end
			if not Rounded then
				local Round = Instance.new("UICorner")
				Round.CornerRadius = UDim.new(0, 8)
				Round.Parent = Fill
			end

			Connect(Button.InputBegan, function() Tween(Fill, .2, { BackgroundTransparency = .15 }) end)
			Connect(Button.InputEnded, function() Tween(Fill, .2, { BackgroundTransparency = 0 }) end)
		end

		--// Icon (rbxassetid / Lucide name).  WindUI: IconAlign = "Right" (default) | "Left"
		if Settings.Icon and Settings.Icon ~= "" then
			local Pic = SideIcon(Button, Settings.Icon, Settings.IconAlign == "Left", "ButtonIcon")
			local Tint = Settings.IconColor and ToColor(Settings.IconColor)

			--// WindUI: IconColor  (NoTheme keeps SetTheme from repainting it)
			if Pic and Tint then
				Pic:SetAttribute("NoTheme", true)
				Pic.ImageColor3 = Tint
			end
		end

		--// WindUI: Justify = "Between" (default) | "Left" | "Center" | "Right"
		do
			local Align = ({ Center = Enum.TextXAlignment.Center, Right = Enum.TextXAlignment.Right })[Settings.Justify]

			if Align then
				Title.TextXAlignment = Align
				Description.TextXAlignment = Align
			end
		end

		local Object = { Instance = Button }

		--// WindUI: Button:Highlight()
		function Object:Highlight()
			local Target = Fill or Button
			local Base = (Fill and Settings.Color) or Theme.Component

			Tween(Target, .15, { BackgroundColor3 = Accent })
			task.delay(.45, function()
				Tween(Target, .3, { BackgroundColor3 = Base })
			end)
		end

		function Object:SetTitle(Text) Title.Text = Text end
		function Object:SetDesc(Text) Description.Text = Text end

		return Object
	end

	function Options:AddInput(Settings: { [string]: any }) 
		if Settings.Type == "Textarea" then return Options:AddTextarea(Settings) end

		local Input = Clone(Components["Input"]);
		local Title, Description = Options:GetLabels(Input);
		local TextBox = Input["Main"]["Input"];

		if Settings.Default or Settings.Value then TextBox.Text = tostring(Settings.Default or Settings.Value) end
		if Settings.Placeholder then TextBox.PlaceholderText = Settings.Placeholder end
		if Settings.ClearTextOnFocus ~= nil then TextBox.ClearTextOnFocus = Settings.ClearTextOnFocus end

		Animations:Press(Input, .975)

		Connect(Input.MouseButton1Click, function() 
			TextBox:CaptureFocus()
		end)

		Connect(TextBox.FocusLost, function() 
			if Settings.Callback then Settings.Callback(TextBox.Text) end
		end)

		Animations:Component(Input)
		SetProperty(Title, { Text = Settings.Title });
		SetProperty(Description, { Text = Settings.Description });
		SetProperty(Input, {
			Name = Settings.Title,
			Parent = Settings.Tab,
			Visible = true,
		})

		--// WindUI: InputIcon = "search" (icon in front of the title)
		if Settings.InputIcon and Settings.InputIcon ~= "" then
			SideIcon(Input, Settings.InputIcon, true, "InputIcon")
		end

		local Object = { Instance = Input }

		function Object:Get() return TextBox.Text end
		function Object:Set(Text, Silent)
			TextBox.Text = tostring(Text or "")
			if not Silent and Settings.Callback then Settings.Callback(TextBox.Text) end
		end

		return Object
	end

	function Options:AddToggle(Settings: { [string]: any }) 
		if Settings.Type == "Checkbox" then return Options:AddCheckbox(Settings) end

		local Toggle = Clone(Components["Toggle"]);
		local Title, Description = Options:GetLabels(Toggle);

		local On = Toggle["Value"];
		local Main = Toggle["Main"];
		local Circle = Main["Circle"];
		
		local Set = function(Value)
			Value = Value and true or false

			if Value then
				Tween(Main,   .2, { BackgroundColor3 = Theme.Toggle });
				Tween(Circle, .2, { BackgroundColor3 = BestText(Theme.Toggle), Position = UDim2.new(1, -16, 0.5, 0) });
			else
				Tween(Main,   .2, { BackgroundColor3 = Theme.Interactables });
				Tween(Circle, .2, { BackgroundColor3 = Setup.Glass and Color3.fromRGB(255, 255, 255) or Theme.Primary, Position = UDim2.new(0, 3, 0.5, 0) });
			end
			
			On.Value = Value
		end 

		Animations:Press(Toggle, .975)

		Connect(Toggle.MouseButton1Click, function()
			local Value = not On.Value

			Set(Value)
			if Settings.Callback then Settings.Callback(Value) end
		end)

		Animations:Component(Toggle);
		Set(Settings.Default or Settings.Value);
		SetProperty(Title, { Text = Settings.Title });
		SetProperty(Description, { Text = Settings.Description });
		SetProperty(Toggle, {
			Name = Settings.Title,
			Parent = Settings.Tab,
			Visible = true,
		})

		local Object = { Instance = Toggle }

		--// WindUI: Icon = "bell"
		if Settings.Icon and Settings.Icon ~= "" then
			SideIcon(Toggle, Settings.Icon, true, "ToggleIcon")
		end

		--// WindUI: Toggle:Toggle()
		function Object:Toggle()
			Object:Set(not On.Value)
		end

		function Object:Get() return On.Value end
		function Object:Set(Value, Silent)
			Set(Value)
			if not Silent and Settings.Callback then Settings.Callback(On.Value) end
		end

		--// keep the knob readable when the theme changes (bright toggle colour -> dark knob)
		table.insert(Custom, function()
			Circle.BackgroundColor3 = On.Value and BestText(Theme.Toggle)
				or (Setup.Glass and Color3.fromRGB(255, 255, 255) or Theme.Primary)
		end)

		return Object
	end

	function Options:AddKeybind(Settings: { [string]: any }) 
		local Dropdown = Clone(Components["Keybind"]);
		local Title, Description = Options:GetLabels(Dropdown);
		local Bind = Dropdown["Main"].Options;
		
		local Mouse = { Enum.UserInputType.MouseButton1, Enum.UserInputType.MouseButton2, Enum.UserInputType.MouseButton3 }; 
		local Types = { 
			["Mouse"] = "Enum.UserInputType.MouseButton", 
			["Key"] = "Enum.KeyCode." 
		}

		local Current --// e.g. "G" or "MB2"

		--// Loads a saved / default bind from its name (does not wait for input)
		local function FromName(Name)
			Name = tostring(Name)
			local Number = Name:match("^MB(%d)$")

			if Number then
				return { UserInputType = Enum.UserInputType["MouseButton" .. Number], KeyCode = Enum.KeyCode.Unknown }
			end

			local Ok, Code = pcall(function() return Enum.KeyCode[Name] end)
			if Ok and Code then
				return { UserInputType = Enum.UserInputType.Keyboard, KeyCode = Code }
			end
		end
		
		Animations:Press(Dropdown, .975)

		Connect(Dropdown.MouseButton1Click, function()
			if Settings.CanChange == false then return end --// WindUI: CanChange = false -> key can't be rebound

			local Detect, Finished
			
			SetProperty(Bind, { Text = "..." });
			Detect = Connect(game.UserInputService.InputBegan, function(Key, Focused) 
				local InputType = (Key.UserInputType);
				
				if not Finished and not Focused then
					if table.find(Mouse, InputType) then
						Finished = true
						Current = (tostring(InputType):gsub(Types.Mouse, "MB"))
					elseif InputType == Enum.UserInputType.Keyboard then
						Finished = true
						Current = (tostring(Key.KeyCode):gsub(Types.Key, ""))
					end

					if Finished then
						Detect:Disconnect()
						SetProperty(Bind, { Text = Current });
						if Settings.Callback then Settings.Callback(Key) end
					end
				end 
			end)
		end)

		Animations:Component(Dropdown);
		SetProperty(Title, { Text = Settings.Title });
		SetProperty(Description, { Text = Settings.Description });
		SetProperty(Dropdown, {
			Name = Settings.Title,
			Parent = Settings.Tab,
			Visible = true,
		})

		local Object = { Instance = Dropdown }

		function Object:Get() return Current end
		function Object:Set(Name, Silent)
			local Fake = FromName(Name)

			if Fake then
				Current = tostring(Name)
				SetProperty(Bind, { Text = Current })
				if not Silent and Settings.Callback then Settings.Callback(Fake) end
			end
		end

		if Settings.Default or Settings.Value then
			Object:Set(Settings.Default or Settings.Value, true)
		end

		return Object
	end

	--// Dropdown
	--// Single : Callback(value)   -> tap the selected item again to un-select (Callback(nil))
	--// Multi  : Multi = true      -> Callback({ value1, value2, ... })  (empty list when nothing is selected)
	--// Nothing needs to be selected: AllowNone defaults to true (set AllowNone = false to force one choice)
	--// Nothing is selected at the start unless Default = "A" | { "A", "B" } is given
	--// Options may be a list { "A", "B" } or a dictionary { Name = value }; Placeholder = text shown when empty
	function Options:AddDropdown(Settings: { [string]: any }) 
		local Dropdown = Clone(Components["Dropdown"]);
		local Title, Description = Options:GetLabels(Dropdown);
		local Text = Dropdown["Main"].Options;

		local Multi = Settings.Multi == true
		local AllowNone = Settings.AllowNone ~= false
		local Empty = Settings.Placeholder or "None"
		local Entries, Chosen = {}, {} --// Chosen[Name] = true

		Settings.Options = Settings.Options or Settings.Values or {}

		--// Builds Entries from a list / dictionary.
		--// An entry may also be a table (WindUI style):
		--//   { Title = "A", Desc = "...", Icon = "rbxassetid://..", Value = any, Callback = function(v) end }
		--//   { Type = "Divider" }
		local function Build(List)
			Entries = {}

			local function Add(Name, Option)
				if type(Option) == "table" and Option.Type == "Divider" then
					table.insert(Entries, { Divider = true, Name = "__divider" .. (#Entries + 1) })
				elseif type(Option) == "table" and (Option.Title or Option.Name) then
					local Label_ = tostring(Option.Title or Option.Name)

					table.insert(Entries, {
						Name = Label_,
						Value = (Option.Value ~= nil and Option.Value) or Label_,
						Desc = Option.Desc or Option.Description,
						Icon = Option.Icon,
						Callback = Option.Callback,
						Locked = Option.Locked == true, --// WindUI: { Title = "..", Locked = true }
					})
				else
					table.insert(Entries, { Name = tostring(Name), Value = Option })
				end
			end

			--// Ordered list of entries (list -> keeps order, dictionary -> sorted by name)
			if #List > 0 then
				for _, Option in ipairs(List) do
					Add(Option, Option)
				end
			else
				local Sorted = {}

				for Name, Option in next, List do
					table.insert(Sorted, { Name = tostring(Name), Option = Option })
				end

				table.sort(Sorted, function(A, B) return A.Name < B.Name end)

				for _, Item in ipairs(Sorted) do
					Add(Item.Name, Item.Option)
				end
			end
		end

		Build(Settings.Options)

		local function Pick(Value)
			if Value == nil or Value == false or Value == "" then return nil end

			for _, Entry in ipairs(Entries) do
				if Entry.Value == Value or Entry.Name == tostring(Value) then
					return Entry
				end
			end

			--// WindUI: Value = 1  ->  the 1st item of the list (dividers are not counted)
			if type(Value) == "number" then
				local Count = 0

				for _, Entry in ipairs(Entries) do
					if not Entry.Divider then
						Count = Count + 1
						if Count == Value then return Entry end
					end
				end
			end
		end

		local function Selected() --// ordered list of chosen entries
			local List = {}

			for _, Entry in ipairs(Entries) do
				if Chosen[Entry.Name] then table.insert(List, Entry) end
			end

			return List
		end

		local function Values()
			local List = {}
			for _, Entry in ipairs(Selected()) do table.insert(List, Entry.Value) end
			return List
		end

		local function Refresh()
			local Names = {}
			for _, Entry in ipairs(Selected()) do table.insert(Names, Entry.Name) end

			Text.TextTruncate = Enum.TextTruncate.AtEnd
			Text.Text = (#Names > 0 and table.concat(Names, ", ")) or Empty
		end

		local function Fire()
			if not Settings.Callback then return end

			if Multi then
				Settings.Callback(Values())
			else
				local Entry = Selected()[1]
				Settings.Callback(Entry and Entry.Value)
			end
		end

		--// Applies a selection from outside / Default. Nil, false, "" or {} = select nothing.
		local function Apply(Value)
			Chosen = {}

			local List = (type(Value) == "table" and Value) or { Value }

			for _, Item in ipairs(List) do
				local Entry = Pick(Item)

				if Entry then
					Chosen[Entry.Name] = true
					if not Multi then break end
				end
			end

			Refresh()
		end

		Apply(Settings.Default ~= nil and Settings.Default or Settings.Value)

		local Opened --// the list that is currently open (nil = closed)
		local OpenedAt = 0

		--// Only counts a real tap: finger/mouse must not move (so scrolling the list
		--// never selects anything) and not within 0.3s after the list opened.
		local function OnTap(Button, Handler)
			local Start

			Connect(Button.InputBegan, function(Input)
				if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
					Start = Input.Position
				end
			end)

			Connect(Button.InputEnded, function(Input)
				if (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) and Start then
					local Moved = (Input.Position - Start).Magnitude
					Start = nil

					if Moved < 12 and (tick() - OpenedAt) > .3 then
						Handler()
					end
				end
			end)
		end

		local function CloseList()
			local Example = Opened
			if not Example then return end

			Opened = nil
			DropdownClosers[CloseList] = nil
			Tween(BG, .25, { BackgroundTransparency = 1 });

			task.spawn(function()
				Animations:Close(Example);
				task.wait(2)
				Destroy(Example);
			end)
		end

		Animations:Press(Dropdown, .975)

		Connect(Dropdown.MouseButton1Click, function()
			--// press again = close
			if Opened then
				CloseList()
				return
			end

			local Example = Clone(Examples["DropdownExample"]);
			local Buttons = Example["Top"]["Buttons"];
			Opened = Example
			OpenedAt = tick()
			DropdownClosers[CloseList] = true

			--// the list is a solid dark box, never see-through
			Example:SetAttribute("SolidBox", true)
			Example.BackgroundColor3 = SolidBoxColor()
			Example.BackgroundTransparency = 0

			Tween(BG, .25, { BackgroundTransparency = 0.6 });
			SetProperty(Example, { Parent = Window });
			Animations:Open(Example, 0, true)

			for _, Button in next, Buttons:GetChildren() do
				if Button:IsA("TextButton") then
					Animations:Component(Button, true)
					Connect(Button.MouseButton1Click, CloseList)
				end
			end

			local Repaint = {}

			local Sample = Examples["DropdownButtonExample"]
			local Rows = {} --// { Frame, Name, Divider } used by the search bar

			--// WindUI: SearchBarEnabled = true
			if Settings.SearchBarEnabled or Settings.Search then
				local Box = Instance.new("TextBox")
				SetProperty(Box, {
					Name = "!Search",
					LayoutOrder = -1,
					Size = UDim2.new(Sample.Size.X.Scale, Sample.Size.X.Offset, 0, 30),
					BackgroundColor3 = Theme.Interactables,
					BorderSizePixel = 0,
					ClearTextOnFocus = false,
					PlaceholderText = "Search...",
					PlaceholderColor3 = Theme.Description,
					Text = "",
					TextColor3 = Theme.Title,
					FontFace = Sample.Labels.Title.FontFace,
					TextSize = Sample.Labels.Title.TextSize,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = Example.ScrollingFrame,
				})

				local Round = Instance.new("UICorner")
				Round.CornerRadius = UDim.new(0, 8)
				Round.Parent = Box

				local Pad = Instance.new("UIPadding")
				Pad.PaddingLeft = UDim.new(0, 12)
				Pad.Parent = Box

				Connect(Box:GetPropertyChangedSignal("Text"), function()
					local Query = Box.Text:lower()

					for _, Row in ipairs(Rows) do
						if Query == "" then
							Row.Frame.Visible = true
						elseif Row.Divider then
							Row.Frame.Visible = false
						else
							Row.Frame.Visible = Row.Name:lower():find(Query, 1, true) ~= nil
						end
					end
				end)
			end

			for Index, Entry in ipairs(Entries) do
				if Entry.Divider then
					local Line = Instance.new("Frame")
					SetProperty(Line, {
						Name = "Underline",
						LayoutOrder = Index,
						Size = UDim2.new(Sample.Size.X.Scale, Sample.Size.X.Offset, 0, 1),
						BackgroundColor3 = Theme.Outline,
						BorderSizePixel = 0,
						Parent = Example.ScrollingFrame,
					})
					table.insert(Rows, { Frame = Line, Divider = true })
					continue
				end

				local Name = Entry.Name
				local Button = Clone(Examples["DropdownButtonExample"]);
				local ItemTitle, ItemDescription = Options:GetLabels(Button);

				SetProperty(ItemTitle, { Text = Name });
				SetProperty(Button, { Parent = Example.ScrollingFrame, Visible = true, LayoutOrder = Index });
				table.insert(Rows, { Frame = Button, Name = Name })

				if Entry.Desc then
					SetProperty(ItemDescription, { Text = tostring(Entry.Desc) });
				else
					Destroy(ItemDescription);
				end

				if Entry.Icon and Entry.Icon ~= "" then
					local Pic = Instance.new("ImageLabel")
					SetProperty(Pic, {
						Name = "EntryIcon",
						AnchorPoint = Vector2.new(1, .5),
						Position = UDim2.new(1, -38, .5, 0),
						Size = UDim2.fromOffset(16, 16),
						BackgroundTransparency = 1,
						Image = Entry.Icon,
						ImageColor3 = Theme.Icon,
						Parent = Button,
					})
				end

				--// check mark on the right side of selected items
				local Mark = Instance.new("TextLabel")
				SetProperty(Mark, {
					Name = "Check",
					AnchorPoint = Vector2.new(1, .5),
					Position = UDim2.new(1, -12, .5, 0),
					Size = UDim2.fromOffset(18, 18),
					BackgroundTransparency = 1,
					Text = "✓",
					Font = Enum.Font.GothamBold,
					TextSize = 16,
					TextColor3 = Accent,
					Visible = false,
					Parent = Button,
				})

				--// accent bar on the left edge of the selected row (the "light" that shows what is chosen)
				local Bar = Instance.new("Frame")
				SetProperty(Bar, {
					Name = "SelectBar",
					AnchorPoint = Vector2.new(0, .5),
					Position = UDim2.new(0, 4, .5, 0),
					Size = UDim2.new(0, 3, .55, 0),
					BackgroundColor3 = Accent,
					BorderSizePixel = 0,
					Visible = false,
					Parent = Button,
				})

				local BarRound = Instance.new("UICorner")
				BarRound.CornerRadius = UDim.new(1, 0)
				BarRound.Parent = Bar

				--// the row's own transparency is the "off" state (the template rows may be fully transparent,
				--// in which case a colour change alone would never be visible)
				local OffAlpha = Button.BackgroundTransparency
				local Hovering = false

				local function Paint()
					local On = Chosen[Name] == true
					Mark.Visible = On
					Bar.Visible = On
					Mark.TextColor3 = Accent
					Bar.BackgroundColor3 = Accent

					if On then
						--// selected row: tinted with the accent colour
						Tween(Button, .2, { BackgroundColor3 = Accent, BackgroundTransparency = .8 });
					elseif Hovering then
						Tween(Button, .2, { BackgroundColor3 = Color(Theme.Component, 8, Setup.ThemeMode), BackgroundTransparency = math.min(OffAlpha, .85) });
					else
						Tween(Button, .2, { BackgroundColor3 = Theme.Component, BackgroundTransparency = OffAlpha });
					end
				end

				table.insert(Repaint, Paint)
				Paint()

				Connect(Button.InputBegan, function(Input)
					if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
						Hovering = true
						Paint()
					end
				end)

				Connect(Button.InputEnded, function(Input)
					if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
						Hovering = false
						Paint()
					end
				end)

				OnTap(Button, function()
					if Entry.Locked then return end --// locked items can't be changed

					if Multi then
						if Chosen[Name] then
							if not AllowNone and #Selected() <= 1 then return end
							Chosen[Name] = nil
						else
							Chosen[Name] = true
						end

						for _, Update in ipairs(Repaint) do Update() end
						Refresh()
						Fire()
						if Entry.Callback and Chosen[Name] then task.spawn(Entry.Callback, Entry.Value) end
					else
						if Chosen[Name] then
							if not AllowNone then CloseList() return end
							Chosen = {} --// tap again = select nothing
						else
							Chosen = { [Name] = true }
						end

						for _, Update in ipairs(Repaint) do Update() end
						Refresh()
						Fire()
						if Entry.Callback and Chosen[Name] then task.spawn(Entry.Callback, Entry.Value) end
						CloseList()
					end
				end)
			end
		end)

		Animations:Component(Dropdown);
		SetProperty(Title, { Text = Settings.Title });
		SetProperty(Description, { Text = Settings.Description });
		SetProperty(Dropdown, {
			Name = Settings.Title,
			Parent = Settings.Tab,
			Visible = true,
		})

		local Object = { Instance = Dropdown }

		function Object:Get()
			if Multi then return Values() end

			local Entry = Selected()[1]
			return Entry and Entry.Value
		end

		function Object:Set(Value, Silent)
			Apply(Value)
			if not Silent then Fire() end
		end

		function Object:Clear(Silent) Object:Set(nil, Silent) end

		function Object:Save()
			local Names = {}
			for _, Entry in ipairs(Selected()) do table.insert(Names, Entry.Name) end

			if Multi then return Names end
			return Names[1] or false
		end

		function Object:Load(Data) Object:Set(Data) end
		function Object:Select(Value, Silent) Object:Set(Value, Silent) end

		--// WindUI: Dropdown:Refresh(NewList)  (Keep = true keeps the current selection when it still exists)
		function Object:Refresh(List, Keep)
			local Old = Chosen

			Build(List or {})
			Chosen = {}

			if Keep then
				for _, Entry in ipairs(Entries) do
					if Old[Entry.Name] then Chosen[Entry.Name] = true end
				end
			end

			Refresh()
		end

		return Object
	end

	--// WindUI slider colours:  track = Button colour (soft), fill = Slider colour, handle = white
	local function PaintSliderTrack(Track)
		Track.BackgroundColor3 = Theme.Button
		Track.BackgroundTransparency = (Theme.Light and .75) or .55
	end

	local function PaintSliderFill(Fill)
		Fill.BackgroundColor3 = Theme.Slider
		Fill.BackgroundTransparency = 0
	end

	local function PaintSliderHandle(Handle)
		Handle.BackgroundColor3 = BestText(Theme.Slider)
		Handle.BackgroundTransparency = 0

		local Ring = Handle:FindFirstChild("WindRing")
		if not Ring then
			Ring = Instance.new("UIStroke")
			Ring.Name = "WindRing"
			Ring.Thickness = 1
			Ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			Ring.Parent = Handle
		end

		Ring.Color = (Theme.Light and Theme.Button) or Theme.Slider
		Ring.Transparency = .55
	end

	function Options:AddSlider(Settings: { [string]: any }) 
		local Slider = Clone(Components["Slider"]);
		local Title, Description = Options:GetLabels(Slider);

		local Main = Slider["Slider"];
		local Amount = Main["Main"].Input;
		local Slide = Main["Slide"];
		local Fire = Slide["Fire"];
		local Fill = Slide["Highlight"];
		local Circle = Fill["Circle"];

		PaintSliderTrack(Slide)
		PaintSliderFill(Fill)
		PaintSliderHandle(Circle)

		--// Accepts the old style (MaxValue) and WindUI style (Value = { Min, Max, Default }, Step)
		local Range = (type(Settings.Value) == "table" and Settings.Value) or {}
		local Min = Settings.MinValue or Settings.Min or Range.Min or 0
		local Max = Settings.MaxValue or Settings.Max or Range.Max or 100
		local Step = Settings.Step

		local Active = false
		local Value = Min

		--// WindUI: IsTextbox = false hides the number box, IsTooltip = true shows the value above the handle
		if Settings.IsTextbox == false then Main["Main"].Visible = false end

		local Tip
		if Settings.IsTooltip then
			Tip = Instance.new("TextLabel")
			SetProperty(Tip, {
				Name = "Tooltip",
				AnchorPoint = Vector2.new(.5, 1),
				Position = UDim2.new(.5, 0, 0, -6),
				Size = UDim2.fromOffset(40, 20),
				BackgroundColor3 = Theme.Primary,
				TextColor3 = Theme.Title,
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				Visible = false,
				ZIndex = 10,
				Parent = Circle,
			})

			local Round = Instance.new("UICorner")
			Round.CornerRadius = UDim.new(0, 5)
			Round.Parent = Tip
		end
		
		local SetNumber = function(Number)
			if Step and Step > 0 then
				Number = math.floor((Number - Min) / Step + 0.5) * Step + Min
				Number = math.floor(Number * 1e6 + 0.5) / 1e6
			elseif Settings.AllowDecimals then
				local Power = 10 ^ (Settings.DecimalAmount or 2)
				Number = math.floor(Number * Power + 0.5) / Power
			else
				Number = math.round(Number)
			end
			
			return math.clamp(Number, Min, Max)
		end

		local Update = function(Number, Silent)
			local Scale = (Player.Mouse.X - Slide.AbsolutePosition.X) / Slide.AbsoluteSize.X			
			Scale = math.clamp(Scale, 0, 1)

			Value = SetNumber(Number or (Min + Scale * (Max - Min)))
			Amount.Text = tostring(Value)
			if Tip then Tip.Text = tostring(Value) end
			Fill.Size = UDim2.fromScale((Value - Min) / math.max(Max - Min, 1e-9), 1)

			if not Silent and Settings.Callback then
				Settings.Callback(Value)
			end
		end

		local Activate = function()
			Active = true
			if Tip then Tip.Visible = true end

			repeat task.wait()
				Update()
			until not Active

			if Tip then Tip.Visible = false end
		end
		
		Connect(Amount.FocusLost, function() 
			Update(tonumber(Amount.Text) or Value)
		end)

		Connect(Fire.MouseButton1Down, Activate)
		Connect(Services.Input.InputEnded, function(Input) 
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
				Active = false
			end
		end)

		Animations:Component(Slider);
		SetProperty(Title, { Text = Settings.Title });
		SetProperty(Description, { Text = Settings.Description });
		SetProperty(Slider, {
			Name = Settings.Title,
			Parent = Settings.Tab,
			Visible = true,
		})

		Update(Settings.Default or Range.Default or Min, true)

		local Object = { Instance = Slider }

		function Object:Get() return Value end
		function Object:Set(Number, Silent) Update(tonumber(Number) or Value, Silent) end

		--// WindUI: Slider:SetMin(n) / Slider:SetMax(n)
		function Object:SetMin(Number) Min = tonumber(Number) or Min Update(Value, true) end
		function Object:SetMax(Number) Max = tonumber(Number) or Max Update(Value, true) end

		--// repaint track / fill / handle on theme change (handle ink follows the fill colour)
		table.insert(Custom, function()
			PaintSliderTrack(Slide)
			PaintSliderFill(Fill)
			PaintSliderHandle(Circle)
		end)

		return Object
	end

	function Options:AddParagraph(Settings: { [string]: any }) 
		local Paragraph = Clone(Components["Paragraph"]);
		local Title, Description = Options:GetLabels(Paragraph);

		--// WindUI: Thumbnail = "rbxassetid://.." (picture above the text), ThumbnailSize = height in pixels
		if Settings.Thumbnail and Settings.Thumbnail ~= "" then
			Options:AddImage({ Tab = Settings.Tab, Image = Settings.Thumbnail, Height = Settings.ThumbnailSize or 80, Radius = 6 })
		end

		SetProperty(Title, { Text = Settings.Title });
		SetProperty(Description, { Text = Settings.Description });
		SetProperty(Paragraph, {
			Parent = Settings.Tab,
			Visible = true,
		})

		--// WindUI: Image = "rbxassetid://.." or a Lucide name, ImageSize = 30  (small picture on the left of the text)
		if Settings.Image and Settings.Image ~= "" then
			local Source = ResolveIcon(Settings.Image) or Settings.Image

			if type(Source) == "string" and Source ~= "" then
				local Size = tonumber(Settings.ImageSize) or 30
				local Pic = Instance.new("ImageLabel")

				SetProperty(Pic, {
					Name = "ParagraphImage",
					AnchorPoint = Vector2.new(0, .5),
					Position = UDim2.new(0, 12, .5, 0),
					Size = UDim2.fromOffset(Size, Size),
					BackgroundTransparency = 1,
					Image = Source,
					Parent = Paragraph,
				})

				local Labels = Paragraph:FindFirstChild("Labels")

				if Labels then
					local Pad = Labels:FindFirstChildOfClass("UIPadding")

					if not Pad then
						Pad = Instance.new("UIPadding")
						Pad.Parent = Labels
					end

					Pad.PaddingLeft = UDim.new(0, Pad.PaddingLeft.Offset + Size + 10)
				end
			end
		end

		--// WindUI: Buttons = { { Title = "OK", Icon = "check", Color = Color3, Callback = function() end }, ... }
		--// (shown side by side right under the paragraph)
		if type(Settings.Buttons) == "table" and #Settings.Buttons > 0 then
			local Row = Options:AddGroup({ Tab = Settings.Tab })

			for _, Info in ipairs(Settings.Buttons) do
				Options:AddButton({
					Tab = Row,
					Title = Info.Title or Info.Name,
					Icon = Info.Icon,
					Color = Info.Color,
					Callback = Info.Callback,
				})
			end
		end

		local Object = { Instance = Paragraph }

		function Object:SetTitle(Text) Title.Text = Text end
		function Object:SetDesc(Text) Description.Text = Text end

		return Object
	end

	--// =====================================================================
	--//  WindUI-style components (built in code, no extra assets required)
	--//  Checkbox / Colorpicker / Textarea / Group / Divider / Space /
	--//  Code / Image / Popup  (+ Multi dropdown above, Locked support)
	--// =====================================================================

	local GuiService = GetService(game, "GuiService")
	local Template = Components["Button"]
	local TitleRef = Template.Labels.Title
	local DescRef = Template.Labels.Description
	local RowWidth = Template.Size.X
	local RowHeight = (Template.Size.Y.Offset > 0 and Template.Size.Y.Offset) or 50

	local function Corner(Parent, Radius)
		local Round = Instance.new("UICorner")
		Round.CornerRadius = UDim.new(0, Radius or 8)
		Round.Parent = Parent
		return Round
	end

	local function Stroke(Parent, Colour, Thickness)
		local Line = Instance.new("UIStroke")
		Line.Name = "Outline" --// themed automatically by SetTheme
		Line.Color = Colour or Theme.Outline
		Line.Thickness = Thickness or 1
		Line.Transparency = .15 --// soft WindUI hair-line edge (not a hard border)
		Line.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		Line.Parent = Parent
		return Line
	end

	local function Label(Parent, Name, Text, Ref, TextColour)
		local Text_ = Instance.new("TextLabel")
		SetProperty(Text_, {
			Name = Name,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = Text or "",
			FontFace = Ref.FontFace,
			TextSize = Ref.TextSize,
			TextColor3 = TextColour,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = Parent,
		})
		return Text_
	end

	--// Mouse position in the same space as AbsolutePosition
	local function MousePosition()
		local Position = Services.Input:GetMouseLocation()
		local Inset = (Screen.IgnoreGuiInset and Vector2.new(0, 0)) or GuiService:GetGuiInset()
		return Position - Inset
	end

	--// Calls OnMove(X, Y) every frame while the pointer is held on Frame
	local function Track(Frame, OnMove)
		Connect(Frame.InputBegan, function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
				local Active = true
				local Ender
				Ender = Connect(Services.Input.InputEnded, function(End)
					if End.UserInputType == Enum.UserInputType.MouseButton1 or End.UserInputType == Enum.UserInputType.Touch then
						Active = false
						Ender:Disconnect()
					end
				end)

				task.spawn(function()
					repeat
						local Position = MousePosition()
						OnMove(Position.X, Position.Y)
						task.wait()
					until not Active
				end)
			end
		end)
	end

	--// Makes every descendant render above the window (works for both ZIndexBehaviors)
	local function Elevate(Root, Base)
		Root.ZIndex = Base

		for _, Descendant in next, Root:GetDescendants() do
			if Descendant:IsA("GuiObject") then
				local Depth, Parent = 0, Descendant

				while Parent ~= Root do
					Depth = Depth + 1
					Parent = Parent.Parent
				end

				Descendant.ZIndex = Base + Depth
			end
		end
	end

	--// Dark click-blocking layer used behind pop-ups
	local function NewSink()
		local Sink = Instance.new("TextButton")
		SetProperty(Sink, {
			Name = "ModalSink",
			Text = "",
			AutoButtonColor = false,
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			Parent = Window,
		})
		Sink:SetAttribute("SolidBox", true) --// everything inside stays opaque
		return Sink
	end

	--// Standard row (same look as Button / Toggle etc.)
	--// Returns Row, Title, Description, BottomY (y where free space starts when TopAligned)
	local function NewRow(Settings, Height, WidgetWidth, TopAligned)
		local Row = Instance.new("TextButton")
		SetProperty(Row, {
			Name = Settings.Title or "Element",
			Text = "",
			AutoButtonColor = false,
			BackgroundColor3 = Theme.Component,
			BorderSizePixel = 0,
			Size = UDim2.new(RowWidth.Scale, RowWidth.Offset, 0, Height or RowHeight),
		})

		local HasCorner = false
		for _, Child in next, Template:GetChildren() do
			if Child:IsA("UICorner") or Child:IsA("UIStroke") then
				if Child:IsA("UICorner") then HasCorner = true end
				Clone(Child).Parent = Row
			end
		end
		if not HasCorner then Corner(Row, 8) end

		--// "Labels" frame keeps the existing theme code working for this row
		local Labels = Instance.new("Frame")
		SetProperty(Labels, { Name = "Labels", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = Row })

		local Desc = Settings.Description or Settings.Desc
		local HasDesc = Desc ~= nil and Desc ~= ""
		local HasTitle = Settings.Title ~= nil and Settings.Title ~= ""
		local Reserve = (WidgetWidth or 0) + 28

		local Title = Label(Labels, "Title", Settings.Title, TitleRef, Theme.Title)
		local Description = Label(Labels, "Description", Desc, DescRef, Theme.Description)
		Description.Visible = HasDesc
		Title.Visible = HasTitle

		local Bottom = 10

		if TopAligned then
			SetProperty(Title, { Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -Reserve, 0, 18) })
			SetProperty(Description, { Position = UDim2.fromOffset(14, HasTitle and 28 or 10), Size = UDim2.new(1, -Reserve, 0, 14) })
			if HasTitle then Bottom = 32 end
			if HasDesc then Bottom = Bottom + 18 end
		else
			if HasDesc then
				SetProperty(Title, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, .5, 1), Size = UDim2.new(1, -Reserve, 0, 18) })
				SetProperty(Description, { Position = UDim2.new(0, 14, .5, 2), Size = UDim2.new(1, -Reserve, 0, 14) })
			else
				SetProperty(Title, { AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 14, .5, 0), Size = UDim2.new(1, -Reserve, 0, 18) })
			end
		end

		Animations:Component(Row)
		Row.Parent = Settings.Tab

		return Row, Title, Description, Bottom
	end

	--// "Locked" overlay (WindUI: Locked = true, LockedTitle = "...")
	local function AddLock(Row, Settings)
		local Lock = Instance.new("TextButton")
		SetProperty(Lock, {
			Name = "LockedOverlay",
			AutoButtonColor = false,
			BackgroundColor3 = Theme.Primary,
			BackgroundTransparency = .35,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 5,
			Visible = Settings.Locked == true,
			Text = Settings.LockedTitle or "",
			TextSize = 13,
			FontFace = TitleRef.FontFace,
			TextColor3 = Theme.Title,
			Parent = Row,
		})
		Corner(Lock, 6)

		table.insert(Custom, function()
			Lock.BackgroundColor3 = Theme.Primary
			Lock.TextColor3 = Theme.Title
		end)

		return Lock
	end

	local function BaseObject(Row, Overlay)
		local Object = { Instance = Row }

		function Object:Lock() Overlay.Visible = true end
		function Object:Unlock() Overlay.Visible = false end
		function Object:Destroy() Destroy(Row) end

		return Object
	end

	--// ------------------------------------------------------------------
	--// Checkbox   (also: AddToggle{ Type = "Checkbox" })
	--// ------------------------------------------------------------------
	function Options:AddCheckbox(Settings: { Title: string, Description: string, Default: boolean, Locked: boolean, LockedTitle: string, Tab: Instance, Callback: any })
		local Row = NewRow(Settings, nil, 34)
		local Object = BaseObject(Row, AddLock(Row, Settings))
		local Value = (Settings.Default or Settings.Value) == true

		if Settings.Icon and Settings.Icon ~= "" then
			SideIcon(Row, Settings.Icon, true, "CheckboxIcon")
		end

		local Box = Instance.new("Frame")
		SetProperty(Box, {
			Name = "Box",
			AnchorPoint = Vector2.new(1, .5),
			Position = UDim2.new(1, -14, .5, 0),
			Size = UDim2.fromOffset(22, 22),
			BorderSizePixel = 0,
			Parent = Row,
		})
		Corner(Box, 5)

		local Check = Instance.new("TextLabel")
		SetProperty(Check, {
			Name = "Check",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Text = "✓",
			Font = Enum.Font.GothamBold,
			TextSize = 15,
			TextColor3 = BestText(Theme.Checkbox),
			Parent = Box,
		})

		local function Paint(Animate)
			local Fill = (Value and Theme.Checkbox) or Theme.Interactables
			Check.TextColor3 = BestText(Fill)

			if Animate then
				Tween(Box, .15, { BackgroundColor3 = Fill })
				Tween(Check, .15, { TextTransparency = (Value and 0) or 1 })
			else
				Box.BackgroundColor3 = Fill
				Check.TextTransparency = (Value and 0) or 1
			end
		end

		function Object:Set(New, Silent)
			Value = New and true or false
			Paint(true)

			if not Silent and Settings.Callback then
				Settings.Callback(Value)
			end
		end

		function Object:Get() return Value end

		Animations:Press(Row, .975)

		Connect(Row.MouseButton1Click, function()
			Object:Set(not Value)
		end)

		Paint(false)
		table.insert(Custom, function() Paint(false) end)

		return Object
	end

	--// ------------------------------------------------------------------
	--// Textarea   (also: AddInput{ Type = "Textarea" })
	--// ------------------------------------------------------------------
	function Options:AddTextarea(Settings: { Title: string, Description: string, Default: string, Placeholder: string, Height: number, Locked: boolean, LockedTitle: string, Tab: Instance, Callback: any })
		local Row, _, _, Bottom = NewRow(Settings, Settings.Height or 120, 0, true)
		local Object = BaseObject(Row, AddLock(Row, Settings))

		local Holder = Instance.new("Frame")
		SetProperty(Holder, {
			Name = "TextAreaHolder",
			Position = UDim2.fromOffset(14, Bottom),
			Size = UDim2.new(1, -28, 1, -(Bottom + 12)),
			BackgroundColor3 = Theme.Interactables,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Parent = Row,
		})
		Corner(Holder, 5)

		local Pad = Instance.new("UIPadding")
		Pad.PaddingLeft, Pad.PaddingRight, Pad.PaddingTop, Pad.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 6), UDim.new(0, 6)
		Pad.Parent = Holder

		local Box = Instance.new("TextBox")
		SetProperty(Box, {
			Name = "TextArea",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			MultiLine = true,
			TextWrapped = true,
			ClearTextOnFocus = false,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			FontFace = DescRef.FontFace,
			TextSize = 13,
			TextColor3 = Theme.Title,
			PlaceholderColor3 = Theme.Description,
			PlaceholderText = Settings.Placeholder or "Enter text...",
			Text = Settings.Default or Settings.Value or "",
			Parent = Holder,
		})

		Animations:Press(Row, .985)
		Connect(Row.MouseButton1Click, function() Box:CaptureFocus() end)
		Connect(Box.FocusLost, function()
			if Settings.Callback then Settings.Callback(Box.Text) end
		end)

		function Object:Set(New, Silent)
			Box.Text = tostring(New or "")
			if not Silent and Settings.Callback then Settings.Callback(Box.Text) end
		end
		function Object:Get() return Box.Text end

		table.insert(Custom, function()
			Holder.BackgroundColor3 = Theme.Interactables
			Box.TextColor3 = Theme.Title
			Box.PlaceholderColor3 = Theme.Description
		end)

		return Object
	end

	--// ------------------------------------------------------------------
	--// Colorpicker  (HSV box + hue bar + optional transparency + hex)
	--// Callback(Color3, Transparency)
	--// ------------------------------------------------------------------
	function Options:AddColorpicker(Settings: { Title: string, Description: string, Default: Color3, Transparency: number?, Locked: boolean, LockedTitle: string, Tab: Instance, Callback: any })
		local Row = NewRow(Settings, nil, 52)
		local Object = BaseObject(Row, AddLock(Row, Settings))

		local Default = Settings.Default or Color3.fromRGB(255, 255, 255)
		local H, S, V = Default:ToHSV()
		local HasAlpha = Settings.Transparency ~= nil
		local A = Settings.Transparency or 0

		local Preview = Instance.new("Frame")
		SetProperty(Preview, {
			Name = "Preview",
			AnchorPoint = Vector2.new(1, .5),
			Position = UDim2.new(1, -14, .5, 0),
			Size = UDim2.fromOffset(40, 22),
			BackgroundColor3 = Default,
			BackgroundTransparency = A,
			BorderSizePixel = 0,
			Parent = Row,
		})
		Corner(Preview, 5)
		Stroke(Preview)

		local Sink, Panel, SV, Cursor, HueHandle, AlphaBack, AlphaFill, AlphaHandle, HexBox, DoneButton

		local function Apply(Silent)
			local Picked = Color3.fromHSV(H, S, V)
			Preview.BackgroundColor3 = Picked
			Preview.BackgroundTransparency = A

			if Panel then
				SV.BackgroundColor3 = Color3.fromHSV(H, 1, 1)
				Cursor.Position = UDim2.fromScale(S, 1 - V)
				HueHandle.Position = UDim2.fromScale(H, .5)
				HexBox.Text = "#" .. Picked:ToHex()

				if HasAlpha then
					AlphaFill.BackgroundColor3 = Picked
					AlphaHandle.Position = UDim2.fromScale(A, .5)
				end
			end

			if not Silent and Settings.Callback then
				Settings.Callback(Picked, A)
			end
		end

		local function Close()
			if Sink then
				Sink.Visible = false
				Sink.BackgroundTransparency = 1
			end
		end

		local function Build()
			Sink = NewSink()
			Sink.Visible = false
			Connect(Sink.MouseButton1Click, Close)

			local PanelHeight = (HasAlpha and 246) or 224
			Panel = Instance.new("Frame")
			SetProperty(Panel, {
				Name = "ColorpickerPanel",
				Active = true, --// swallow clicks so the sink doesn't close the panel
				AnchorPoint = Vector2.new(.5, .5),
				Position = UDim2.fromScale(.5, .5),
				Size = UDim2.fromOffset(250, PanelHeight),
				BackgroundColor3 = SolidBoxColor(),
				BorderSizePixel = 0,
				Parent = Sink,
			})
			Corner(Panel, 8)
			Stroke(Panel)

			local PanelTitle = Label(Panel, "Title", Settings.Title or "Colorpicker", TitleRef, Theme.Title)
			SetProperty(PanelTitle, { Position = UDim2.fromOffset(12, 8), Size = UDim2.new(1, -24, 0, 18) })

			--// Saturation / Value box
			SV = Instance.new("Frame")
			SetProperty(SV, { Name = "SV", Position = UDim2.fromOffset(12, 32), Size = UDim2.new(1, -24, 0, 120), BorderSizePixel = 0, Parent = Panel })
			Corner(SV, 4)

			local White = Instance.new("Frame")
			SetProperty(White, { Name = "White", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = SV })
			Corner(White, 4)
			local WhiteGradient = Instance.new("UIGradient")
			WhiteGradient.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
			WhiteGradient.Parent = White

			local Black = Instance.new("Frame")
			SetProperty(Black, { Name = "Black", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Parent = SV })
			Corner(Black, 4)
			local BlackGradient = Instance.new("UIGradient")
			BlackGradient.Rotation = 90
			BlackGradient.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
			BlackGradient.Parent = Black

			Cursor = Instance.new("Frame")
			SetProperty(Cursor, { Name = "Cursor", AnchorPoint = Vector2.new(.5, .5), Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1, Parent = SV })
			Corner(Cursor, 6)
			local CursorStroke = Instance.new("UIStroke")
			CursorStroke.Name = "CursorStroke"
			CursorStroke.Color = Color3.new(1, 1, 1)
			CursorStroke.Thickness = 2
			CursorStroke.Parent = Cursor

			Track(SV, function(X, Y)
				S = math.clamp((X - SV.AbsolutePosition.X) / SV.AbsoluteSize.X, 0, 1)
				V = 1 - math.clamp((Y - SV.AbsolutePosition.Y) / SV.AbsoluteSize.Y, 0, 1)
				Apply()
			end)

			--// Hue bar
			local Hue = Instance.new("Frame")
			SetProperty(Hue, { Name = "Hue", Position = UDim2.fromOffset(12, 160), Size = UDim2.new(1, -24, 0, 14), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = Panel })
			Corner(Hue, 4)
			local HueGradient = Instance.new("UIGradient")
			local Keys = {}
			for Step = 0, 6 do
				table.insert(Keys, ColorSequenceKeypoint.new(Step / 6, Color3.fromHSV(Step / 6, 1, 1)))
			end
			HueGradient.Color = ColorSequence.new(Keys)
			HueGradient.Parent = Hue

			HueHandle = Instance.new("Frame")
			SetProperty(HueHandle, { Name = "Handle", AnchorPoint = Vector2.new(.5, .5), Size = UDim2.new(0, 4, 1, 6), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = Hue })
			Corner(HueHandle, 2)

			Track(Hue, function(X)
				H = math.clamp((X - Hue.AbsolutePosition.X) / Hue.AbsoluteSize.X, 0, 1)
				Apply()
			end)

			--// Transparency bar (only when Transparency was given)
			if HasAlpha then
				AlphaBack = Instance.new("Frame")
				SetProperty(AlphaBack, { Name = "AlphaBack", Position = UDim2.fromOffset(12, 182), Size = UDim2.new(1, -24, 0, 14), BackgroundColor3 = Theme.Interactables, BorderSizePixel = 0, Parent = Panel })
				Corner(AlphaBack, 4)

				AlphaFill = Instance.new("Frame")
				SetProperty(AlphaFill, { Name = "AlphaFill", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHSV(H, S, V), BorderSizePixel = 0, Parent = AlphaBack })
				Corner(AlphaFill, 4)
				local AlphaGradient = Instance.new("UIGradient")
				AlphaGradient.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
				AlphaGradient.Parent = AlphaFill

				AlphaHandle = Instance.new("Frame")
				SetProperty(AlphaHandle, { Name = "Handle", AnchorPoint = Vector2.new(.5, .5), Size = UDim2.new(0, 4, 1, 6), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = AlphaBack })
				Corner(AlphaHandle, 2)

				Track(AlphaBack, function(X)
					A = math.clamp((X - AlphaBack.AbsolutePosition.X) / AlphaBack.AbsoluteSize.X, 0, 1)
					Apply()
				end)
			end

			--// Hex + Done
			local HexY = (HasAlpha and 206) or 184

			HexBox = Instance.new("TextBox")
			SetProperty(HexBox, {
				Name = "HexBox",
				Position = UDim2.fromOffset(12, HexY),
				Size = UDim2.new(1, -90, 0, 26),
				BackgroundColor3 = Theme.Interactables,
				BorderSizePixel = 0,
				ClearTextOnFocus = false,
				FontFace = DescRef.FontFace,
				TextSize = 13,
				TextColor3 = Theme.Title,
				PlaceholderText = "#FFFFFF",
				Text = "",
				Parent = Panel,
			})
			Corner(HexBox, 5)

			Connect(HexBox.FocusLost, function()
				local Ok, Parsed = pcall(Color3.fromHex, HexBox.Text)

				if Ok and Parsed then
					H, S, V = Parsed:ToHSV()
				end

				Apply()
			end)

			local Done = Instance.new("TextButton")
			SetProperty(Done, {
				Name = "Done",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -12, 0, HexY),
				Size = UDim2.fromOffset(64, 26),
				BackgroundColor3 = Accent,
				BorderSizePixel = 0,
				AutoButtonColor = true,
				Text = "Done",
				FontFace = TitleRef.FontFace,
				TextSize = 13,
				TextColor3 = BestText(Accent),
				Parent = Panel,
			})
			DoneButton = Done
			Corner(Done, 5)
			Animations:Press(Done, .9)
			Connect(Done.MouseButton1Click, Close)

			Elevate(Sink, 99)
		end

		Animations:Press(Row, .975)

		Connect(Row.MouseButton1Click, function()
			if not Panel then Build() end

			Apply(true)
			Sink.Visible = true
			Tween(Sink, .2, { BackgroundTransparency = .55 })
		end)

		function Object:Set(New: Color3, NewTransparency: number?, Silent: boolean?)
			if New then H, S, V = New:ToHSV() end
			if NewTransparency then A = NewTransparency end
			Apply(Silent)
		end

		function Object:Get() return Color3.fromHSV(H, S, V), A end

		table.insert(Custom, function()
			if Panel then
				Panel.BackgroundColor3 = SolidBoxColor()
				HexBox.BackgroundColor3 = Theme.Interactables
				HexBox.TextColor3 = Theme.Title
				if AlphaBack then AlphaBack.BackgroundColor3 = Theme.Interactables end
			end
			if DoneButton then DoneButton.TextColor3 = BestText(Accent) end
		end)

		function Object:Save() return { Color = "#" .. Color3.fromHSV(H, S, V):ToHex(), Alpha = A } end
		function Object:Load(Data)
			if type(Data) == "table" and Data.Color then
				local Ok, Parsed = pcall(Color3.fromHex, Data.Color)
				if Ok then Object:Set(Parsed, Data.Alpha) end
			end
		end

		Apply(true)
		return Object
	end

	--// ------------------------------------------------------------------
	--// Layout helpers: Space / Divider / Group
	--// ------------------------------------------------------------------
	function Options:AddSpace(Settings: { Tab: Instance, Columns: number?, Size: number? })
		Settings = Settings or {}
		local InGroup = Settings.Tab and (Settings.Tab.Name == "Group" or Settings.Tab.Name == "HStack")
		local Amount = Settings.Size or ((Settings.Columns or 1) * 6)

		local Space = Instance.new("Frame")
		SetProperty(Space, {
			Name = "Space",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = (InGroup and UDim2.fromOffset(Amount, 1)) or UDim2.new(RowWidth.Scale, RowWidth.Offset, 0, Amount),
			Parent = Settings.Tab,
		})

		return Space
	end

	function Options:AddDivider(Settings: { Tab: Instance })
		Settings = Settings or {}

		local Wrap = Instance.new("Frame")
		SetProperty(Wrap, {
			Name = "Divider",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(RowWidth.Scale, RowWidth.Offset, 0, 10),
			Parent = Settings.Tab,
		})

		local Line = Instance.new("Frame")
		SetProperty(Line, {
			Name = "Underline", --// themed automatically
			AnchorPoint = Vector2.new(0, .5),
			Position = UDim2.fromScale(0, .5),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = Theme.Outline,
			BorderSizePixel = 0,
			Parent = Wrap,
		})

		return Wrap
	end

	--// Put elements side by side:  local G = Options:AddGroup({ Tab = Tab }) ; Options:AddButton({ Tab = G, ... })
	function Options:AddGroup(Settings: { Tab: Instance, Gap: number? })
		Settings = Settings or {}
		local Gap = Settings.Gap or 6
		local Order = 0

		local Group = Instance.new("Frame")
		SetProperty(Group, {
			Name = "Group",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(RowWidth.Scale, RowWidth.Offset, 0, 0),
			Parent = Settings.Tab,
		})

		local Layout = Instance.new("UIListLayout")
		SetProperty(Layout, {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			Padding = UDim.new(0, Gap),
			Parent = Group,
		})

		local function Refit()
			local Items = {}

			for _, Child in next, Group:GetChildren() do
				if Child:IsA("GuiObject") and Child.Name ~= "Space" then
					table.insert(Items, Child)
				end
			end

			local Count = #Items
			if Count == 0 then return end

			for _, Child in next, Items do
				Child.Size = UDim2.new(1 / Count, -math.ceil(Gap * (Count - 1) / Count), Child.Size.Y.Scale, Child.Size.Y.Offset)
			end
		end

		Connect(Group.ChildAdded, function(Child)
			if Child:IsA("GuiObject") then
				Order = Order + 1
				Child.LayoutOrder = Order
				task.defer(Refit)
			end
		end)

		Connect(Group.ChildRemoved, function()
			task.defer(Refit)
		end)

		return Group
	end

	--// ------------------------------------------------------------------
	--// Code block with Copy button
	--// ------------------------------------------------------------------
	function Options:AddCode(Settings: { Title: string, Description: string, Code: string, MaxHeight: number?, Tab: Instance })
		local Code = Settings.Code or ""
		local Lines = select(2, Code:gsub("\n", "\n")) + 1
		local BoxHeight = math.min(Lines * 16 + 12, Settings.MaxHeight or 180)

		local Row, _, _, Bottom = NewRow(Settings, 0, 70, true)
		Bottom = math.max(Bottom, 38)
		Row.Size = UDim2.new(RowWidth.Scale, RowWidth.Offset, 0, Bottom + BoxHeight + 12)

		local Holder = Instance.new("ScrollingFrame")
		SetProperty(Holder, {
			Name = "CodeHolder",
			Position = UDim2.fromOffset(14, Bottom),
			Size = UDim2.new(1, -28, 0, BoxHeight),
			BackgroundColor3 = Theme.Interactables,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			AutomaticCanvasSize = Enum.AutomaticSize.XY,
			CanvasSize = UDim2.fromOffset(0, 0),
			ScrollingDirection = Enum.ScrollingDirection.XY,
			Parent = Row,
		})
		Corner(Holder, 5)

		local Pad = Instance.new("UIPadding")
		Pad.PaddingLeft, Pad.PaddingRight, Pad.PaddingTop, Pad.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 6), UDim.new(0, 6)
		Pad.Parent = Holder

		local CodeText = Instance.new("TextLabel")
		SetProperty(CodeText, {
			Name = "CodeText",
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.XY,
			Size = UDim2.fromOffset(0, 0),
			Font = Enum.Font.Code,
			TextSize = 13,
			TextColor3 = Theme.Title,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			RichText = false,
			Text = Code,
			Parent = Holder,
		})

		local Copy = Instance.new("TextButton")
		SetProperty(Copy, {
			Name = "Copy",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -14, 0, 8),
			Size = UDim2.fromOffset(54, 22),
			BackgroundColor3 = Theme.Interactables,
			BorderSizePixel = 0,
			Text = "Copy",
			FontFace = TitleRef.FontFace,
			TextSize = 12,
			TextColor3 = Theme.Title,
			Parent = Row,
		})
		Corner(Copy, 5)

		Animations:Press(Copy, .88)

		Connect(Copy.MouseButton1Click, function()
			local Clip = setclipboard or toclipboard or set_clipboard

			if Clip then
				Clip(Code)
				Options:Notify({ Title = "Copied", Description = "Code copied to clipboard", Duration = 1.5 })

				--// WindUI: OnCopy = function(code) end
				if type(Settings.OnCopy) == "function" then task.spawn(Settings.OnCopy, Code) end
			end
		end)

		table.insert(Custom, function()
			Holder.BackgroundColor3 = Theme.Interactables
			CodeText.TextColor3 = Theme.Title
			Copy.BackgroundColor3 = Theme.Interactables
			Copy.TextColor3 = Theme.Title
		end)

		local Object = { Instance = Row, Destroy = function() Destroy(Row) end }

		--// WindUI: Code:SetCode("...")
		function Object:SetCode(New)
			Code = tostring(New or "")
			CodeText.Text = Code
		end

		return Object
	end

	--// ------------------------------------------------------------------
	--// Image   (rbxassetid or http(s) url when the executor supports it)
	--// ------------------------------------------------------------------
	function Options:AddImage(Settings: { Image: string, AspectRatio: string?, Height: number?, Radius: number?, Tab: Instance })
		local Source = Settings.Image

		if type(Source) == "string" and Source:find("^https?://") and writefile and getcustomasset then
			local Ok, Result = pcall(function()
				local Hash = 0
				for Index = 1, #Source do
					Hash = (Hash * 31 + Source:byte(Index)) % 1000000007
				end

				local File = "uilib_img_" .. Hash .. ".png"
				if not (isfile and isfile(File)) then
					writefile(File, game:HttpGet(Source))
				end

				return getcustomasset(File)
			end)

			if Ok then Source = Result end
		end

		local Picture = Instance.new("ImageLabel")
		SetProperty(Picture, {
			Name = "Outline", --// harmless name: stops SetTheme from recolouring the picture
			Image = Source or "",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScaleType = Enum.ScaleType.Crop,
			Size = UDim2.new(RowWidth.Scale, RowWidth.Offset, 0, Settings.Height or 140),
			Parent = Settings.Tab,
		})
		Corner(Picture, Settings.Radius or 8)

		local Width, Height = (Settings.AspectRatio or ""):match("(%d+):(%d+)")
		if Width and Height then
			Picture.Size = UDim2.new(RowWidth.Scale, RowWidth.Offset, 0, 0)

			local Ratio = Instance.new("UIAspectRatioConstraint")
			Ratio.AspectRatio = tonumber(Width) / tonumber(Height)
			Ratio.DominantAxis = Enum.DominantAxis.Width
			Ratio.Parent = Picture
		end

		return Picture
	end

	--// ------------------------------------------------------------------
	--// Popup / Dialog
	--// Options:Popup({ Title, Content, Buttons = { { Title, Variant = "Primary"|"Tertiary", Callback } } })
	--// Multi-choice: Options:Popup({ Multi = true, Buttons = { { Title = "A", Selected = true }, { Title = "B" }, { Title = "OK", Variant = "Primary", Callback = function(Chosen) end } } })
	--// ------------------------------------------------------------------
	function Options:Popup(Settings: { Title: string, Content: string, Buttons: {} })
		Settings = Settings or {}

		local Sink = NewSink()
		local Panel = Instance.new("Frame")
		SetProperty(Panel, {
			Name = "PopupPanel",
			Active = true,
			AnchorPoint = Vector2.new(.5, .5),
			Position = UDim2.fromScale(.5, .5),
			Size = UDim2.fromOffset(300, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = SolidBoxColor(),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Parent = Sink,
		})
		Corner(Panel, 8)
		Stroke(Panel)

		local Pad = Instance.new("UIPadding")
		Pad.PaddingLeft, Pad.PaddingRight, Pad.PaddingTop, Pad.PaddingBottom = UDim.new(0, 14), UDim.new(0, 14), UDim.new(0, 14), UDim.new(0, 14)
		Pad.Parent = Panel

		local List = Instance.new("UIListLayout")
		List.SortOrder = Enum.SortOrder.LayoutOrder
		List.Padding = UDim.new(0, 8)
		List.Parent = Panel

		local PopupTitle = Label(Panel, "Title", Settings.Title or "", TitleRef, Theme.Title)
		SetProperty(PopupTitle, { Size = UDim2.new(1, 0, 0, 20), TextSize = TitleRef.TextSize + 2, LayoutOrder = 1 })

		local Content = Label(Panel, "Description", Settings.Content or Settings.Description or "", DescRef, Theme.Description)
		SetProperty(Content, {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			TextTruncate = Enum.TextTruncate.None,
			TextYAlignment = Enum.TextYAlignment.Top,
			LayoutOrder = 2,
		})

		local Object = {}
		function Object:Close() Destroy(Sink) end

		--// Multi-choice popup:
		--//   Options:Popup({ Title, Content, Multi = true, Buttons = {
		--//       { Title = "A", Selected = true, Callback = function(IsOn, Chosen) end },   --// option: toggles, popup stays open
		--//       { Title = "B" },
		--//       { Title = "OK", Variant = "Primary", Callback = function(Chosen) end },     --// Primary = confirm, closes
		--//   } })
		--//   Per button:  Select = true/false forces option / plain button,  Close = false keeps the popup open.
		--//   Object:GetSelected() -> { "A", "B" }
		local Choices = {} --// Choices[Index] = true when that option is on
		local Order = {}   --// { Index, Title } of every option, in order
		local Refreshers = {}

		function Object:GetSelected()
			local List = {}
			for _, Item in ipairs(Order) do
				if Choices[Item.Index] then table.insert(List, Item.Title) end
			end
			return List
		end

		for Index, Info in ipairs(Settings.Buttons or {}) do
			local Primary = Info.Variant == "Primary"
			local IsOption = Info.Select
			if IsOption == nil then IsOption = (Settings.Multi == true) and not Primary end

			local Button = Instance.new("TextButton")
			SetProperty(Button, {
				Name = Info.Title or "Button",
				LayoutOrder = 2 + Index,
				Size = UDim2.new(1, 0, 0, 32),
				BackgroundColor3 = (Primary and Accent) or Theme.Interactables,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = Info.Title or "",
				FontFace = TitleRef.FontFace,
				TextSize = 13,
				TextColor3 = (Primary and BestText(Accent)) or Theme.Title,
				Parent = Panel,
			})
			Corner(Button, 5)
			Animations:Press(Button, 0.95)

			if IsOption then
				Choices[Index] = Info.Selected == true
				table.insert(Order, { Index = Index, Title = Info.Title or "" })

				local Ring = Instance.new("UIStroke")
				SetProperty(Ring, { Name = "SelectRing", Color = Accent, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Enabled = false, Parent = Button })

				local Mark = Instance.new("TextLabel")
				SetProperty(Mark, {
					Name = "Check",
					AnchorPoint = Vector2.new(1, .5),
					Position = UDim2.new(1, -10, .5, 0),
					Size = UDim2.fromOffset(18, 18),
					BackgroundTransparency = 1,
					Text = "✓",
					Font = Enum.Font.GothamBold,
					TextSize = 16,
					TextColor3 = Accent,
					Visible = false,
					Parent = Button,
				})

				--// the light: the chosen option gets the accent colour + ring + check mark, the others stay plain
				local function Paint()
					local On = Choices[Index] == true
					Ring.Enabled = On
					Mark.Visible = On
					Tween(Button, .2, { BackgroundColor3 = On and Accent:Lerp(Theme.Interactables, .6) or Theme.Interactables })
				end

				table.insert(Refreshers, Paint)
				Paint()

				Connect(Button.MouseButton1Click, function()
					Choices[Index] = not Choices[Index]
					Paint()

					if Info.Callback then task.spawn(Info.Callback, Choices[Index], Object:GetSelected()) end
					if Info.Close == true then Object:Close() end
				end)
			else
				Connect(Button.MouseButton1Click, function()
					if Info.Callback then
						if Settings.Multi == true then Info.Callback(Object:GetSelected()) else Info.Callback() end
					end

					if Info.Close == false then return end

					--// let the press light be seen on the button that was chosen before the popup goes away
					task.delay(.12, function() Object:Close() end)
				end)
			end
		end

		Elevate(Sink, 99)
		Tween(Sink, .2, { BackgroundTransparency = .55 })

		return Object
	end


	--// =====================================================================
	--//  Extras: Tag, Video, Locked/aliases for every element, Flags + Config
	--// =====================================================================

	local HttpService = GetService(game, "HttpService")
	local WindowSettings = Settings

	--// ------------------------------------------------------------------
	--// Tag  (small badge next to the 3 window dots, auto-scrolls when too many)
	--// Options:Tag({ Title = "v1.0", Color = Color3, TextColor = Color3 })
	--// ------------------------------------------------------------------
	local TagHolder

	function Options:Tag(Info: { Title: string, Color: Color3?, TextColor: Color3? })
		Info = Info or {}

		if not TagHolder then
			local Bounds = Window --// tags float right after the hub name (WindUI style), so they are parented to the window
			local HolderHeight = 22

			--// scrolling strip: when the tags are too long it scrolls sideways instead of overflowing
			TagHolder = Instance.new("ScrollingFrame")
			SetProperty(TagHolder, {
				Name = "Tags",
				AnchorPoint = Vector2.new(0, 0.5),
				Size = UDim2.fromOffset(0, HolderHeight),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Active = true,
				ClipsDescendants = true,
				ScrollingDirection = Enum.ScrollingDirection.X,
				AutomaticCanvasSize = Enum.AutomaticSize.X,
				CanvasSize = UDim2.new(0, 0, 0, 0),
				ScrollBarThickness = 0,
				ElasticBehavior = Enum.ElasticBehavior.Never,
				ZIndex = 16,
				Parent = Bounds,
			})

			local Layout = Instance.new("UIListLayout")
			SetProperty(Layout, {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 4),
				Parent = TagHolder,
			})

			--// mouse wheel scrolls the tags sideways
			Connect(TagHolder.InputChanged, function(Input)
				if Input.UserInputType == Enum.UserInputType.MouseWheel then
					local Max = math.max(TagHolder.AbsoluteCanvasSize.X - TagHolder.AbsoluteSize.X, 0)
					local Next = TagHolder.CanvasPosition.X - Input.Position.Z * 24
					TagHolder.CanvasPosition = Vector2.new(math.clamp(Next, 0, Max), 0)
				end
			end)

			local function Place()
				local Content = Layout.AbsoluteContentSize.X
				local Top = Sidebar:FindFirstChild("Top")
				local Title = Window:FindFirstChild("WindowTitle")

				--// no header found -> strip along the bottom of the sidebar
				if not Top then
					TagHolder.AnchorPoint = Vector2.new(0, 1)
					TagHolder.Position = UDim2.fromOffset(Sidebar.AbsolutePosition.X - Window.AbsolutePosition.X + 10, Sidebar.AbsolutePosition.Y - Window.AbsolutePosition.Y + Sidebar.AbsoluteSize.Y - 10)
					TagHolder.Size = UDim2.fromOffset(math.min(Content, math.max(Sidebar.AbsoluteSize.X - 20, 0)), HolderHeight)
					return
				end

				local WindowX, WindowY, WindowW = Window.AbsolutePosition.X, Window.AbsolutePosition.Y, Window.AbsoluteSize.X
				local TopX = Top.AbsolutePosition.X - WindowX

				--// the tag starts right where the hub name ends (the name's Position / Size are updated instantly,
				--// and the name already sits after the three dots in "Dots" style)
				local StartX = TopX + 14
				if Title then
					StartX = Title.Position.X.Offset --// the title is a child of the window, so this is already window coordinates
					if Title.Visible and Title.Text ~= "" then
						StartX = StartX + Title.Size.X.Offset + 6
					end
				end

				--// same row as the hub name
				local Y = Top.AbsolutePosition.Y - WindowY + Top.AbsoluteSize.Y / 2
				if Title and Title.Visible and Title.Text ~= "" then
					Y = Title.Position.Y.Offset --// follows the hub name (it sits a little higher when there is sub text)
				end

				--// room: up to the right edge of the window (before the control buttons in "Buttons" style)
				local EndX = WindowW - 8
				local Controls = Window:FindFirstChild("WindowControls")
				if ControlStyle == "Buttons" and Controls and Controls.AbsoluteSize.X > 0 then
					EndX = Controls.AbsolutePosition.X - WindowX - 8
				end

				--// tell the hub name how much room the tags need; refit once if it changed
				if math.abs(TagsWidth - Content) > 1 then
					TagsWidth = Content
					task.defer(RefitTitle)
				end

				TagHolder.AnchorPoint = Vector2.new(0, 0.5)
				TagHolder.Position = UDim2.fromOffset(StartX, Y)
				TagHolder.Size = UDim2.fromOffset(math.min(Content, math.max(EndX - StartX, 0)), HolderHeight)
			end

			RefreshTags = Place
			Place()
			Connect(Layout:GetPropertyChangedSignal("AbsoluteContentSize"), Place)
			Connect(Window:GetPropertyChangedSignal("AbsoluteSize"), Place)
			Connect(Window:GetPropertyChangedSignal("AbsolutePosition"), Place)
			Connect(Sidebar:GetPropertyChangedSignal("AbsoluteSize"), Place)

			do
				local TopObject = Sidebar:FindFirstChild("Top")
				local TitleObject = Window:FindFirstChild("WindowTitle")
				local ControlsObject = Window:FindFirstChild("WindowControls")

				if TopObject then
					Connect(TopObject:GetPropertyChangedSignal("AbsoluteSize"), Place)
					Connect(TopObject:GetPropertyChangedSignal("AbsolutePosition"), Place)
				end

				if TitleObject then
					Connect(TitleObject:GetPropertyChangedSignal("Position"), Place)
					Connect(TitleObject:GetPropertyChangedSignal("Size"), Place)
					Connect(TitleObject:GetPropertyChangedSignal("Visible"), Place)
					Connect(TitleObject:GetPropertyChangedSignal("Text"), Place)
				end

				if ControlsObject then
					Connect(ControlsObject:GetPropertyChangedSignal("AbsoluteSize"), Place)
				end
			end

			task.defer(Place)

			--// auto scroll: when the tags do not fit, glide to the end, pause, glide back (pauses while hovered / touched)
			local SCROLL_SPEED = 30 --// pixels per second
			local SCROLL_PAUSE = 1.2 --// seconds to rest at each end
			local Paused, Direction, Resting = false, 1, 0

			Connect(TagHolder.MouseEnter, function() Paused = true end)
			Connect(TagHolder.MouseLeave, function() Paused = false end)
			Connect(TagHolder.InputBegan, function(Input)
				if Input.UserInputType == Enum.UserInputType.Touch then Paused = true end
			end)
			Connect(TagHolder.InputEnded, function(Input)
				if Input.UserInputType == Enum.UserInputType.Touch then Paused = false end
			end)

			Connect(Services.Run.Heartbeat, function(Delta)
				if Paused or not TagHolder.Parent then return end

				local Max = TagHolder.AbsoluteCanvasSize.X - TagHolder.AbsoluteSize.X
				if Max <= 1 then
					if TagHolder.CanvasPosition.X ~= 0 then TagHolder.CanvasPosition = Vector2.zero end
					return
				end

				if Resting > 0 then
					Resting = Resting - Delta
					return
				end

				local Next = TagHolder.CanvasPosition.X + SCROLL_SPEED * Delta * Direction

				if Next >= Max then
					Next, Direction, Resting = Max, -1, SCROLL_PAUSE
				elseif Next <= 0 then
					Next, Direction, Resting = 0, 1, SCROLL_PAUSE
				end

				TagHolder.CanvasPosition = Vector2.new(Next, 0)
			end)
		end

		--// Colours can be a Color3, a hex string ("#ff3366" / "ff3366"), an RGB table { 255, 51, 102 } or { R = , G = , B = }
		local function AsColor(Value)
			if typeof(Value) == "Color3" then return Value end

			if type(Value) == "string" then
				local Ok, Result = pcall(Color3.fromHex, Value)
				if Ok then return Result end
			elseif type(Value) == "table" then
				local R, G, B = Value.R or Value.r or Value[1], Value.G or Value.g or Value[2], Value.B or Value.b or Value[3]
				if tonumber(R) and tonumber(G) and tonumber(B) then
					if R <= 1 and G <= 1 and B <= 1 then return Color3.new(R, G, B) end
					return Color3.fromRGB(R, G, B)
				end
			end
		end

		--// WindUI style:
		--//   Window:Tag({ Title = "v1.0", Color = Color3.fromHex("#30ff6a"), Radius = 13 })
		--//   Color   = background (Color3 / hex string / {r,g,b}); text turns black or white automatically so it stays readable
		--//   Color2  = optional second colour -> gradient     TextColor = force a text colour     Outline = optional border colour
		--//   Returned tag:  :SetTitle(text)  :SetColor(color)  :Destroy()
		local function Pick(Key)
			return Info[Key]
		end

		--// readable text colour for a background (like WindUI)
		local function Contrast(Background)
			local Light = 0.299 * Background.R + 0.587 * Background.G + 0.114 * Background.B
			return Light > 0.6 and Color3.fromRGB(20, 20, 20) or Color3.new(1, 1, 1)
		end

		local Pill = Instance.new("Frame")
		SetProperty(Pill, {
			Name = "Tag",
			Size = UDim2.fromOffset(0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundColor3 = AsColor(Pick("Color")) or Accent,
			BackgroundTransparency = tonumber(Pick("Transparency")) or 0,
			BorderSizePixel = 0,
			ZIndex = 17,
			Parent = TagHolder,
		})
		Corner(Pill, tonumber(Pick("Radius")) or 99)

		local Pad = Instance.new("UIPadding")
		Pad.PaddingLeft, Pad.PaddingRight, Pad.PaddingTop, Pad.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8), UDim.new(0, 3), UDim.new(0, 3)
		Pad.Parent = Pill

		local Text = Instance.new("TextLabel")
		SetProperty(Text, {
			Name = "TagText",
			Size = UDim2.fromOffset(0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			Text = Info.Title or "",
			FontFace = DescRef.FontFace,
			TextSize = tonumber(Pick("TextSize")) or 12,
			TextColor3 = AsColor(Pick("TextColor")) or Contrast(Pill.BackgroundColor3),
			TextWrapped = false,
			ZIndex = 18,
			Parent = Pill,
		})

		local Gradient
		local function SetColors(First, Second)
			local A = AsColor(First) or Accent
			local B = AsColor(Second)

			if B then
				Pill.BackgroundColor3 = Color3.new(1, 1, 1) --// the gradient is multiplied with the background colour
				Gradient = Gradient or Instance.new("UIGradient")
				Gradient.Color = ColorSequence.new(A, B)
				Gradient.Parent = Pill
			else
				Pill.BackgroundColor3 = A
				if Gradient then Gradient:Destroy() Gradient = nil end
			end
		end

		local Color2 = Pick("Color2")
		if Color2 then SetColors(Pick("Color") or Accent, Color2) end

		local Ring
		local function SetOutline(Value)
			local C = AsColor(Value)

			if not C then
				if Ring then Ring:Destroy() Ring = nil end
				return
			end

			if not Ring then
				Ring = Instance.new("UIStroke")
				SetProperty(Ring, { Name = "TagOutline", Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = Pill })
			end
			Ring.Color = C
		end

		local Outline = Pick("Outline") or (Pick("Border") == true and (Pick("TextColor") or Color3.new(1, 1, 1))) or Pick("Border")
		if Outline == false then Outline = nil end
		if Outline then SetOutline(Outline) end

		return {
			Instance = Pill,
			SetTitle = function(_, NewText) Text.Text = tostring(NewText) end,
			SetColor = function(_, NewColor, Second)
				SetColors(NewColor, Second)
				if not AsColor(Pick("TextColor")) then
					Text.TextColor3 = Contrast(AsColor(NewColor) or Accent)
				end
			end,
			Destroy = function() Destroy(Pill) end,
		}
	end

	--// ------------------------------------------------------------------
	--// Video  (rbxassetid / url via getcustomasset). Tap to pause / play.
	--// ------------------------------------------------------------------
	--// Viewport (WindUI): shows a 3D object / model in the page.
	--//   Tab:Viewport({ Object = Model, Height = 200, Interactive = true, Camera = Camera? })
	--//   Interactive = true -> drag to rotate.   Returned: SetObject / SetCamera / SetHeight / SetInteractive / Instance
	function Options:AddViewport(Settings: { Object: Instance, Camera: Camera?, Height: number?, Interactive: boolean?, Focused: boolean?, Tab: Instance })
		local Height = Settings.Height or 200
		local Interactive = Settings.Interactive == true
		local Camera = Settings.Camera or Instance.new("Camera")

		local Frame = Instance.new("ViewportFrame")
		SetProperty(Frame, {
			Name = "Viewport",
			Size = UDim2.new(RowWidth.Scale, RowWidth.Offset, 0, Height),
			BackgroundColor3 = Theme.Component,
			BorderSizePixel = 0,
			CurrentCamera = Camera,
			Parent = Settings.Tab,
		})
		Corner(Frame, 8)
		Camera.Parent = Frame
		table.insert(Custom, function() Frame.BackgroundColor3 = Theme.Component end)

		local Object
		local Yaw, Pitch, Distance = 0, 0, 5

		local function Frameit()
			if not Object then return end

			local Ok, Center, Size = pcall(function()
				if Object:IsA("Model") then return Object:GetBoundingBox() end
				if Object:IsA("BasePart") then return Object.CFrame, Object.Size end
		end)
			if not Ok or not Center then return end

			Distance = math.max(Size.Magnitude * 1.2, 2)
			Frame:SetAttribute("Center", Center.Position)
		end

		local function UpdateCamera()
			local Center = Frame:GetAttribute("Center") or Vector3.zero
			Camera.CFrame = CFrame.new(Center) * CFrame.Angles(0, Yaw, 0) * CFrame.Angles(Pitch, 0, 0) * CFrame.new(0, 0, Distance)
		end

		local function SetObject(New)
			if Object then Object:Destroy() end
			Object = New
			if Object then
				Object.Parent = Frame
				Frameit()
				UpdateCamera()
			end
		end

		if Settings.Object then SetObject(Settings.Object) end

		--// drag to rotate
		local Dragging, Last = false, nil
		Connect(Frame.InputBegan, function(Input)
			if Interactive and (Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch) then
				Dragging, Last = true, Input.Position
			end
		end)
		Connect(Services.Input.InputEnded, function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then Dragging = false end
		end)
		Connect(Services.Input.InputChanged, function(Input)
			if Dragging and Last and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch) then
				local Delta = Input.Position - Last
				Last = Input.Position
				Yaw = Yaw - math.rad(Delta.X * .6)
				Pitch = math.clamp(Pitch - math.rad(Delta.Y * .6), -1.2, 1.2)
				UpdateCamera()
			end
		end)

		return {
			Instance = Frame,
			SetObject = function(_, New) SetObject(New) end,
			SetCamera = function(_, New) Camera = New Frame.CurrentCamera = New end,
			SetHeight = function(_, New) Frame.Size = UDim2.new(RowWidth.Scale, RowWidth.Offset, 0, New) end,
			SetInteractive = function(_, On) Interactive = On == true end,
			Destroy = function() Frame:Destroy() end,
		}
	end

	function Options:AddVideo(Info: { Video: string, Height: number?, Looped: boolean?, Volume: number?, AutoPlay: boolean?, Radius: number?, Tab: Instance })
		local Source = Info.Video

		if type(Source) == "string" and Source:find("^https?://") and writefile and getcustomasset then
			local Ok, Result = pcall(function()
				local Hash = 0
				for Index = 1, #Source do
					Hash = (Hash * 31 + Source:byte(Index)) % 1000000007
				end

				local File = "uilib_vid_" .. Hash .. ".webm"
				if not (isfile and isfile(File)) then
					writefile(File, game:HttpGet(Source))
				end

				return getcustomasset(File)
			end)

			if Ok then Source = Result end
		end

		local Player_ = Instance.new("VideoFrame")
		SetProperty(Player_, {
			Name = "Video",
			Video = Source or "",
			Looped = Info.Looped ~= false,
			Volume = Info.Volume or .5,
			BackgroundColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
			Size = UDim2.new(RowWidth.Scale, RowWidth.Offset, 0, Info.Height or 160),
			Parent = Info.Tab,
		})
		Corner(Player_, Info.Radius or 8)

		Connect(Player_.InputBegan, function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
				if Player_.Playing then Player_:Pause() else Player_:Play() end
			end
		end)

		if Info.AutoPlay ~= false then Player_:Play() end

		return Player_
	end

	--// ------------------------------------------------------------------
	--// ProgressBar   (WindUI: Tab:ProgressBar)
	--// Value = { Min, Max, Default }, ShowValue, DisplayMode = "Percent" | "Value", Format(value, percentage, min, max),
	--// Animate, AnimationDuration, Indeterminate, IndeterminateText, Speed, ControlGap, Width, ValueWidth
	--// ------------------------------------------------------------------
	function Options:AddProgressBar(Settings: { [string]: any })
		Settings = Settings or {}
		if Settings.Title == nil then Settings.Title = "Progress" end

		local Range = (type(Settings.Value) == "table" and Settings.Value) or {}
		local Min = tonumber(Range.Min) or 0
		local Max = tonumber(Range.Max) or 100
		if Max < Min then Min, Max = Max, Min end

		local Indeterminate = Settings.Indeterminate == true
		local IndeterminateText = tostring(Settings.IndeterminateText or "")
		local ShowValue = Settings.ShowValue
		if ShowValue == nil then ShowValue = not Indeterminate end

		local HasLabel = (Indeterminate and IndeterminateText ~= "") or (not Indeterminate and ShowValue == true)
		local Gap = Settings.ControlGap or 16
		local BarWidth = Settings.Width or 160
		local LabelWidth = (HasLabel and (Settings.ValueWidth or 44)) or 0
		local Total = BarWidth + LabelWidth + ((HasLabel and Gap) or 0)
		local Animate = Settings.Animate ~= false
		local Duration = Settings.AnimationDuration or .15
		local Mode = Settings.DisplayMode or "Percent"

		local Row = NewRow(Settings, nil, Total)
		local Object = BaseObject(Row, AddLock(Row, Settings))

		local Controls = Instance.new("Frame")
		SetProperty(Controls, {
			Name = "ProgressControls",
			AnchorPoint = Vector2.new(1, .5),
			Position = UDim2.new(1, -14, .5, 0),
			Size = UDim2.fromOffset(Total, 20),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Parent = Row,
		})

		local Track = Instance.new("Frame")
		SetProperty(Track, {
			Name = "ProgressTrack",
			AnchorPoint = Vector2.new(0, .5),
			Position = UDim2.fromScale(0, .5),
			Size = UDim2.fromOffset(BarWidth, 6),
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Parent = Controls,
		})
		Corner(Track, 3)

		local Fill = Instance.new("Frame")
		SetProperty(Fill, {
			Name = "ProgressFill",
			Size = UDim2.fromScale(0, 1),
			BorderSizePixel = 0,
			Parent = Track,
		})
		Corner(Fill, 3)

		local ValueLabel
		if HasLabel then
			ValueLabel = Instance.new("TextLabel")
			SetProperty(ValueLabel, {
				Name = "ProgressValue",
				AnchorPoint = Vector2.new(1, .5),
				Position = UDim2.fromScale(1, .5),
				Size = UDim2.fromOffset(LabelWidth, 20),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				FontFace = DescRef.FontFace,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextColor3 = Theme.Description,
				Text = "",
				Parent = Controls,
			})
		end

		local Current = math.clamp(tonumber(Range.Default) or Min, Min, Max)

		local function Percentage()
			if Max == Min then return 0 end
			return (Current - Min) / (Max - Min) * 100
		end

		local function Display()
			local Percent = Percentage()

			if type(Settings.Format) == "function" then
				local Ok, Result = pcall(Settings.Format, Current, Percent, Min, Max)
				if Ok and Result ~= nil then return tostring(Result) end
			end

			if Mode == "Value" then
				return tostring(math.floor(Current * 100 + .5) / 100)
			end

			return tostring(math.floor(Percent + .5)) .. "%"
		end

		local function Render(Instant)
			if Indeterminate then
				if ValueLabel then ValueLabel.Text = IndeterminateText end
				return
			end

			local Size = UDim2.fromScale(Percentage() / 100, 1)

			if Animate and not Instant then
				Tween(Fill, Duration, { Size = Size })
			else
				Fill.Size = Size
			end

			if ValueLabel then ValueLabel.Text = Display() end
		end

		local function Paint()
			PaintSliderTrack(Track)
			PaintSliderFill(Fill)
			if ValueLabel then ValueLabel.TextColor3 = Theme.Description end
		end

		Paint()
		table.insert(Custom, Paint)

		if Indeterminate then
			Fill.Size = UDim2.fromScale(.35, 1)
			local Speed = Settings.Speed or 1

			task.spawn(function()
				local Start = os.clock()

				while Row.Parent do
					local Phase = ((os.clock() - Start) * .8 * Speed) % 1
					Fill.Position = UDim2.fromScale(-.35 + Phase * 1.35, 0)
					task.wait()
				end
			end)
		end

		function Object:Get() return Current end
		function Object:GetPercentage() return Percentage() end

		function Object:Set(Number)
			Current = math.clamp(tonumber(Number) or Current, Min, Max)
			Render()
		end

		function Object:SetRange(NewMin, NewMax)
			Min = tonumber(NewMin) or Min
			Max = tonumber(NewMax) or Max
			if Max < Min then Min, Max = Max, Min end

			Current = math.clamp(Current, Min, Max)
			Render()
		end

		function Object:SetMin(NewMin) Object:SetRange(NewMin, Max) end
		function Object:SetMax(NewMax) Object:SetRange(Min, NewMax) end

		Render(true)

		return Object
	end

	--// ------------------------------------------------------------------
	--// HStack / VStack   (WindUI: Tab:HStack() / Tab:VStack(), AutoSpace)
	--// HStack puts its elements side by side (equal width), VStack stacks them top to bottom.
	--// They can be nested:  local H = Tab:AddHStack(); local L = H:AddVStack(); L:AddButton({ ... })
	--// AutoSpace = false removes the gap between the elements.
	--// ------------------------------------------------------------------
	local function NewStack(Settings, Horizontal)
		Settings = Settings or {}

		local Gap = (Settings.AutoSpace == false and 0) or Settings.Gap or 6
		local Order = 0
		local Parent = Settings.Tab
		local Nested = Parent ~= nil and (Parent.Name == "HStack" or Parent.Name == "VStack" or Parent.Name == "Group")

		local Stack = Instance.new("Frame")
		SetProperty(Stack, {
			Name = (Horizontal and "HStack") or "VStack",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = (Nested and UDim2.new(1, 0, 0, 0)) or UDim2.new(RowWidth.Scale, RowWidth.Offset, 0, 0),
			Parent = Parent,
		})

		local Layout = Instance.new("UIListLayout")
		SetProperty(Layout, {
			FillDirection = (Horizontal and Enum.FillDirection.Horizontal) or Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, Gap),
			Parent = Stack,
		})
		if Horizontal then Layout.VerticalAlignment = Enum.VerticalAlignment.Top end

		local function Refit()
			local Items, Count, Fixed = {}, 0, 0

			for _, Child in next, Stack:GetChildren() do
				if Child:IsA("GuiObject") then table.insert(Items, Child) end
			end

			if not Horizontal then
				for _, Child in next, Items do
					Child.Size = UDim2.new(1, 0, Child.Size.Y.Scale, Child.Size.Y.Offset)
				end

				return
			end

			Fixed = Gap * math.max(#Items - 1, 0)

			for _, Child in next, Items do
				if Child.Name == "Space" then
					Fixed = Fixed + Child.Size.X.Offset
				else
					Count = Count + 1
				end
			end

			if Count == 0 then return end

			for _, Child in next, Items do
				if Child.Name ~= "Space" then
					Child.Size = UDim2.new(1 / Count, -math.ceil(Fixed / Count), Child.Size.Y.Scale, Child.Size.Y.Offset)
				end
			end
		end

		Connect(Stack.ChildAdded, function(Child)
			if Child:IsA("GuiObject") then
				Order = Order + 1
				Child.LayoutOrder = Order
				task.defer(Refit)
			end
		end)

		Connect(Stack.ChildRemoved, function()
			task.defer(Refit)
		end)

		return Stack
	end

	function Options:AddHStack(Settings: { Tab: Instance, AutoSpace: boolean?, Gap: number? }) return NewStack(Settings, true) end
	function Options:AddVStack(Settings: { Tab: Instance, AutoSpace: boolean?, Gap: number? }) return NewStack(Settings, false) end

	--// ------------------------------------------------------------------
	--// Wrap every element: WindUI-style aliases (Desc / Content / Values / Value),
	--// Locked + LockedTitle + :Lock() / :Unlock() on ALL of them, and Flag registration
	--// ------------------------------------------------------------------
	local Flags = {}
	local PendingFlagValues = {} --// AutoLoad: saved values waiting for an element that is created later
	Options.Flags = Flags

	--// every element created through the wrapped Add* functions (for LockAll / GetElements ...)
	local Elements = {}

	for _, Name in ipairs({
		"AddButton", "AddInput", "AddToggle", "AddKeybind", "AddDropdown",
		"AddSlider", "AddParagraph", "AddCheckbox", "AddTextarea", "AddColorpicker", "AddCode", "AddProgressBar",
	}) do
		local Original = Options[Name]

		Options[Name] = function(Self, Info)
			Info = Info or {}

			if Info.Description == nil then Info.Description = Info.Desc or Info.Content end

			if Name == "AddDropdown" then
				Info.Options = Info.Options or Info.Values or {}
				if Info.Default == nil then Info.Default = Info.Value end
			end

			local Object = Original(Self, Info)

			if type(Object) == "table" then
				if Object.Instance and not Object.Lock then
					local Overlay = AddLock(Object.Instance, Info)

					function Object:Lock() Overlay.Visible = true end
					function Object:Unlock() Overlay.Visible = false end
					function Object:Destroy() Destroy(Object.Instance) end
				end

				--// WindUI: Element:SetTitle(text) / Element:SetDesc(text) on every element
				if Object.Instance and not Object.SetTitle then
					function Object:SetTitle(Text)
						local Ok, T = pcall(Options.GetLabels, Options, Object.Instance)
						if Ok and T then
							T.Text = tostring(Text or "")
							T.Visible = true
						end
					end
				end

				if Object.Instance and not Object.SetDesc then
					function Object:SetDesc(Text)
						local Ok, T, D = pcall(Options.GetLabels, Options, Object.Instance)
						if not (Ok and D) then return end

						local Show = Text ~= nil and tostring(Text) ~= ""
						D.Text = tostring(Text or "")

						--// row was built without a description: move the title up and put the description under it
						if Show and not D.Visible and T and T.AnchorPoint.Y == .5 then
							T.AnchorPoint = Vector2.new(0, 1)
							T.Position = UDim2.new(T.Position.X.Scale, T.Position.X.Offset, .5, 1)
							D.Position = UDim2.new(T.Position.X.Scale, T.Position.X.Offset, .5, 2)
							D.Size = UDim2.new(T.Size.X.Scale, T.Size.X.Offset, 0, 14)
						end

						D.Visible = Show
					end
				end

				--// WindUI: Element:Highlight() on every element
				if Object.Instance and not Object.Highlight then
					function Object:Highlight()
						local Row = Object.Instance

						if not (Row and Row.Parent) then return end

						Tween(Row, .15, { BackgroundColor3 = Accent })
						task.delay(.45, function()
							if Row.Parent then
								Tween(Row, .3, { BackgroundColor3 = Theme.Component })
							end
						end)
					end
				end

				if Object.Instance then
					function Object:IsLocked()
						local Overlay = Object.Instance:FindFirstChild("LockedOverlay")
						return Overlay ~= nil and Overlay.Visible
					end

					table.insert(Elements, Object)
				end

				if Info.Flag and Object.Get then
					Flags[Info.Flag] = Object

					--// AutoLoad: this element is created after the config was read -> give it its saved value now
					local Waiting = PendingFlagValues[Info.Flag]
					if Waiting ~= nil then
						PendingFlagValues[Info.Flag] = nil
						task.defer(function()
							pcall(function()
								if Object.Load then Object:Load(Waiting) else Object:Set(Waiting) end
							end)
						end)
					end
				end
			end

			return Object
		end
	end

	--// ------------------------------------------------------------------
	--// WindUI: Window:LockAll() / UnlockAll() / GetLocked() / GetUnlocked() / GetElements()
	--// ------------------------------------------------------------------
	local function Alive()
		local List = {}

		for _, Object in ipairs(Elements) do
			if Object.Instance and Object.Instance.Parent then table.insert(List, Object) end
		end

		Elements = List
		return List
	end

	function Options:GetElements() return table.clone(Alive()) end

	function Options:GetLockedElements()
		local List = {}
		for _, Object in ipairs(Alive()) do if Object:IsLocked() then table.insert(List, Object) end end
		return List
	end

	function Options:GetUnlockedElements()
		local List = {}
		for _, Object in ipairs(Alive()) do if not Object:IsLocked() then table.insert(List, Object) end end
		return List
	end

	function Options:LockAll()
		for _, Object in ipairs(Alive()) do if Object.Lock then Object:Lock() end end
	end

	function Options:UnlockAll()
		for _, Object in ipairs(Alive()) do if Object.Unlock then Object:Unlock() end end
	end

	--// ------------------------------------------------------------------
	--// Config:  give elements a Flag = "name", then
	--//   Options:SaveConfig("name")  Options:LoadConfig("name")
	--//   Options:GetConfigs()        Options:DeleteConfig("name")
	--// ------------------------------------------------------------------
	local ConfigRoot = tostring(WindowSettings.Folder or WindowSettings.Title or "UILibrary")
	local ConfigFolder = ConfigRoot .. "/configs"

	local function FileSupport()
		return writefile and readfile and isfile and makefolder and isfolder
	end

	local function ConfigPath(Name)
		return ConfigFolder .. "/" .. tostring(Name or "default") .. ".json"
	end

	function Options:SaveConfig(Name: string?)
		if not FileSupport() then
			warn("[UI LIB]: your executor has no file functions - can't save config")
			return false
		end

		local Data = {}

		for Flag, Object in next, Flags do
			local Ok, Value = pcall(function()
				if Object.Save then return Object:Save() end
				return Object:Get()
			end)

			if Ok and Value ~= nil then Data[Flag] = Value end
		end

		if not isfolder(ConfigRoot) then makefolder(ConfigRoot) end
		if not isfolder(ConfigFolder) then makefolder(ConfigFolder) end

		writefile(ConfigPath(Name), HttpService:JSONEncode(Data))
		return true
	end

	function Options:LoadConfig(Name: string?, KeepPending: boolean?)
		if not FileSupport() or not isfile(ConfigPath(Name)) then return false end

		local Ok, Data = pcall(function()
			return HttpService:JSONDecode(readfile(ConfigPath(Name)))
		end)
		if not Ok or type(Data) ~= "table" then return false end

		for Flag, Value in next, Data do
			local Object = Flags[Flag]

			if Object then
				pcall(function()
					if Object.Load then Object:Load(Value) else Object:Set(Value) end
				end)
			elseif KeepPending then
				PendingFlagValues[Flag] = Value
			end
		end

		return true
	end

	function Options:GetConfigs()
		local List = {}

		if FileSupport() and isfolder(ConfigFolder) and listfiles then
			for _, Path in ipairs(listfiles(ConfigFolder)) do
				local Name = tostring(Path):match("([^/\\]+)%.json$")
				if Name then table.insert(List, Name) end
			end
		end

		return List
	end

	function Options:DeleteConfig(Name: string?)
		if FileSupport() and delfile and isfile(ConfigPath(Name)) then
			delfile(ConfigPath(Name))
			return true
		end

		return false
	end

	--// ------------------------------------------------------------------
	--// WindUI style ConfigManager
	--//   local Config = Window.ConfigManager:CreateConfig("MyHub")
	--//   Config:Register("AutoFarm", ToggleObject)   Config:Save()   Config:Load()   Config:Delete()
	--//   Window.ConfigManager:AllConfigs()   Window.ConfigManager:GetConfig("MyHub")
	--//   (it saves / loads through Options:SaveConfig / LoadConfig, so every flagged element is included)
	--// ------------------------------------------------------------------
	do
		local Manager = { Configs = {} }
		Options.ConfigManager = Manager

		--// WindUI AutoLoad: configs marked with Config:SetAutoLoad(true) are loaded when the window is created
		--//   (stored in <Folder>/autoload.txt, one name per line)
		local AutoLoadFile = ConfigRoot .. "/autoload.txt"
		local AutoLoadNames = {}

		local function WriteAutoLoad()
			if not FileSupport() then return end
			pcall(function()
				if not isfolder(ConfigRoot) then makefolder(ConfigRoot) end
				writefile(AutoLoadFile, table.concat(AutoLoadNames, "\n"))
			end)
		end

		if FileSupport() and isfile(AutoLoadFile) then
			local Ok, Text = pcall(readfile, AutoLoadFile)
			if Ok and type(Text) == "string" then
				for Line in Text:gmatch("[^\r\n]+") do
					if not table.find(AutoLoadNames, Line) then table.insert(AutoLoadNames, Line) end
				end
			end
		end

		Manager.CurrentConfig = nil

		function Manager:GetAutoLoadConfigs() return table.clone(AutoLoadNames) end

		function Manager:SetCurrentConfig(Config)
			if type(Config) == "string" then Config = Manager.Configs[Config] end
			if type(Config) ~= "table" then return false end

			Manager.CurrentConfig = Config
			Options.CurrentConfig = Config
			return true
		end

		function Manager:AutoLoad()
			for _, ConfigName in ipairs(AutoLoadNames) do
				Options:LoadConfig(ConfigName, true)
			end
		end

		function Manager:CreateConfig(Name)
			Name = tostring(Name or "default")

			if Manager.Configs[Name] then return Manager.Configs[Name] end

			local Config = { Name = Name, Elements = {} }

			function Config:Register(Flag, Object)
				if type(Flag) == "string" and type(Object) == "table" and Object.Get then
					Config.Elements[Flag] = Object
					Flags[Flag] = Object
				end

				return Object
			end

			function Config:Save() return Options:SaveConfig(Name) end
			function Config:Load() return Options:LoadConfig(Name) end
			function Config:GetName() return Name end

			--// WindUI: Config:SetAutoLoad(true) / :IsAutoLoad() / :SetAsCurrent()
			function Config:SetAutoLoad(State)
				local Index = table.find(AutoLoadNames, Name)

				if State ~= false then
					if not Index then table.insert(AutoLoadNames, Name) end
				elseif Index then
					table.remove(AutoLoadNames, Index)
				end

				WriteAutoLoad()
				return true
			end

			function Config:IsAutoLoad() return table.find(AutoLoadNames, Name) ~= nil end
			function Config:SetAsCurrent() return Manager:SetCurrentConfig(Config) end

			function Config:Delete()
				Manager.Configs[Name] = nil
				return Options:DeleteConfig(Name)
			end

			Manager.Configs[Name] = Config
			return Config
		end

		function Manager:GetConfig(Name) return Manager.Configs[tostring(Name)] end
		function Manager:AllConfigs() return Options:GetConfigs() end

		Manager:AutoLoad() --// elements created after this point receive their saved value through PendingFlagValues
	end

	--// ------------------------------------------------------------------
	--// Collapsible section  (WindUI: Section with Opened / children)
	--//   local Content, Section = Options:AddCollapsible({ Title = "Group", Description = "...", Opened = true, Tab = Tab })
	--//   Options:AddButton({ Tab = Content, ... })	  --> elements go INSIDE Content
	--//   Section:Open()  Section:Close()  Section:Toggle()  Section:SetTitle("x")  Section:SetDesc("x")
	--// ------------------------------------------------------------------
	function Options:AddCollapsible(Settings: { Title: string, Description: string, Opened: boolean?, Tab: Instance })
		Settings = Settings or {}

		local Parent = Settings.Tab
		local ParentLayout = Parent and Parent:FindFirstChildOfClass("UIListLayout")
		local Gap = (ParentLayout and ParentLayout.Padding.Offset) or 6
		if Gap < 4 then Gap = 6 end

		local Wrap = Instance.new("Frame")
		SetProperty(Wrap, {
			Name = "Collapsible",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(RowWidth.Scale, RowWidth.Offset, 0, 0),
			Parent = Parent,
		})

		local WrapLayout = Instance.new("UIListLayout")
		SetProperty(WrapLayout, {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, Gap),
			Parent = Wrap,
		})

		local Header, HeaderTitle, HeaderDesc = NewRow({
			Title = Settings.Title,
			Description = Settings.Description or Settings.Desc,
			Tab = Wrap,
		}, nil, 24)
		Header.LayoutOrder = 0

		local Arrow = Instance.new("TextLabel")
		SetProperty(Arrow, {
			Name = "Arrow",
			AnchorPoint = Vector2.new(1, .5),
			Position = UDim2.new(1, -14, .5, 0),
			Size = UDim2.fromOffset(20, 20),
			BackgroundTransparency = 1,
			Text = "›",
			Font = Enum.Font.GothamBold,
			TextSize = 22,
			TextColor3 = Theme.Icon,
			Parent = Header,
		})

		local Content = Instance.new("Frame")
		SetProperty(Content, {
			Name = "Content",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 0),
			LayoutOrder = 1,
			Parent = Wrap,
		})

		local ContentLayout = Instance.new("UIListLayout")
		SetProperty(ContentLayout, {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, Gap),
			Parent = Content,
		})

		local Opened = Settings.Opened ~= false
		local Object = { Instance = Wrap, Content = Content }

		local function Paint(Animate)
			Content.Visible = Opened

			if Animate then
				Tween(Arrow, .2, { Rotation = (Opened and 90) or 0 })
			else
				Arrow.Rotation = (Opened and 90) or 0
			end
		end

		function Object:Open() Opened = true Paint(true) end
		function Object:Close() Opened = false Paint(true) end
		function Object:Toggle() Opened = not Opened Paint(true) end
		function Object:IsOpen() return Opened end
		function Object:SetTitle(Text) HeaderTitle.Text = Text end
		function Object:SetDesc(Text) HeaderDesc.Text = Text HeaderDesc.Visible = Text ~= "" end
		function Object:Destroy() Destroy(Wrap) end

		Animations:Press(Header, .98)
		Connect(Header.MouseButton1Click, function() Object:Toggle() end)

		Paint(false)
		table.insert(Custom, function() Arrow.TextColor3 = Theme.Icon end)

		return Content, Object
	end

	--// ------------------------------------------------------------------
	--// Tab helpers (WindUI: Tab:Select / Tab:Lock / Tab:Divider)
	--// ------------------------------------------------------------------
	function Options:SelectTab(Name: string) Options:SetTab(Name) end

	function Options:LockTab(Name: string, Locked: boolean?)
		local Info = StoredInfo["Tabs"][Name]
		if not Info then return end

		Locked = Locked ~= false
		Info.Locked = Locked

		local Button = Info[1]
		local Text = Button:FindFirstChild("TextLabel")
		local Icon = Button:FindFirstChild("ICO")

		if Text then Tween(Text, .2, { TextTransparency = (Locked and .6) or 0 }) end
		if Icon then Tween(Icon, .2, { ImageTransparency = (Locked and .6) or 0 }) end
	end

	function Options:UnlockTab(Name: string) Options:LockTab(Name, false) end

	function Options:AddTabDivider(Settings: { Order: number? })
		Settings = Settings or {}

		local Line = Instance.new("Frame")
		SetProperty(Line, {
			Name = "Underline", --// themed automatically
			BackgroundColor3 = Theme.Outline,
			BorderSizePixel = 0,
			Size = UDim2.new(1, -44, 0, 1),
			LayoutOrder = Settings.Order or LastTabOrder,
			Parent = Examples["TabButtonExample"].Parent,
		})

		return Line
	end

	--// ------------------------------------------------------------------
	--// Window helpers (WindUI: Window:Toggle / Window:Destroy / Window:SetToggleKey / Window:Dialog)
	--// ------------------------------------------------------------------
	function Options:Toggle() Close() end
	function Options:Open() if not Opened then Close() end end
	function Options:Close() if Opened then Close() end end
	function Options:IsOpen() return Opened end
	function Options:OnOpen(Callback) table.insert(Triggers.Open, Callback) end
	function Options:OnClose(Callback) table.insert(Triggers.Close, Callback) end
	function Options:OnDestroy(Callback) table.insert(Triggers.Destroy, Callback) end
	function Options:SetToggleKey(Key: Enum.KeyCode) Setup.Keybind = Key end

	--// ---- more WindUI window methods ----
	function Options:ToggleFullscreen() DoFullscreen() end
	function Options:IsResizable() return false end
	function Options:SetDraggable() end --// the window is always draggable
	function Options:GetWindowSize() return Window.AbsoluteSize end
	function Options:SetSize(Value) Options:SetSetting("Size", typeof(Value) == "Vector2" and UDim2.fromOffset(Value.X, Value.Y) or Value) end
	function Options:SetToTheCenter() Window.Position = UDim2.fromScale(.5, .5) end

	local UIScaleObject
	function Options:SetUIScale(Value)
		UIScaleObject = UIScaleObject or Instance.new("UIScale")
		UIScaleObject.Scale = math.clamp(tonumber(Value) or 1, .4, 2)
		UIScaleObject.Parent = Window
	end
	function Options:GetUIScale() return UIScaleObject and UIScaleObject.Scale or 1 end

	--// notifications under the window instead of above it (the default is above)
	function Options:SetNotificationLower(On)
		NotifyGui.DisplayOrder = On and (Screen.DisplayOrder - 1) or (math.max(Screen.DisplayOrder, 0) + 1000)
	end

	--// ------------------------------------------------------------------
	--// Background  (WindUI parity)
	--//   CreateWindow({
	--//       Background = "rbxassetid://..." | 123456 | "https://.../pic.png" | "video:rbxassetid://.." | "video:https://.../clip.mp4"
	--//                    | Color3 | ColorSequence | Library:Gradient({ ["0"] = { Color = .., Transparency = 0 }, ["100"] = { .. } }, { Rotation = 45 }),
	--//       BackgroundImageTransparency = 0.42,   --// 0 = picture fully visible, 1 = hidden
	--//       Transparent = true,                   --// glass window: the picture shows through the window, sidebar and every element
	--//       TransparencyValue = 0.35,             --// how see-through the glass is (0 - 0.95)
	--//   })
	--//   Window:SetBackgroundImage(src, transparency)  Window:SetBackgroundImageTransparency(n)  Window:RemoveBackground()  Window:GetBackground()
	--//   Window:ToggleTransparency(bool?)  Window:SetTransparent(bool, value?)  Window:IsTransparent()
	--//   Window:SetBackgroundTransparency(n)  Window:GetBackgroundTransparency()
	--//   Library:SetBackgroundImage(..) / :SetBackgroundImageTransparency(..) / :ToggleTransparency(..) / :SetTransparent(..) do it on every window.
	--//   Setting a Background turns the glass on automatically (unless CreateWindow({ Transparent = false })).
	--// ------------------------------------------------------------------
	local BGDefault = .42
	local BG_Layer, BG_Fill, BG_Picture, BG_Video, BG_Tint
	local BG_Kind, BG_Source, BG_Value = nil, nil, BGDefault
	local BG_Token = 0
	local BG_Gradient, BG_Info = nil, nil                         --// the UIGradient on the fill + the parsed gradient (nil for a plain colour)
	local BG_Manual, BG_FromTheme, BG_ThemeCall = false, false, false --// Manual = chosen by the script / the person, not by a theme whose Background is a gradient
	local BG_Locked = false --// becomes true when CreateWindow is done: the background can only be set while the window is being created
	local BG_Anim = NewSpinner(function() return BG_Gradient end, function() return Window:IsDescendantOf(game) end, function() return Window.Visible end) --// rotating gradient

	local function BG_Make()
		if BG_Layer and BG_Layer.Parent then return BG_Layer end

		--// sit under every other child of the window (sidebar, content ...)
		local Lowest = 0
		for _, Child in ipairs(Window:GetChildren()) do
			if Child:IsA("GuiObject") then Lowest = math.min(Lowest, Child.ZIndex - 1) end
		end

		local Sibling = Screen.ZIndexBehavior == Enum.ZIndexBehavior.Sibling
		local function Rank(Number) return Sibling and Number or Lowest end

		BG_Layer = Instance.new("Frame")
		SetProperty(BG_Layer, {
			Name = "WindowBackground",
			Active = false,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Size = UDim2.fromScale(1, 1),
			ZIndex = Lowest,
			Visible = false,
			Parent = Window,
		})

		local WindowCorner = Window:FindFirstChildOfClass("UICorner")
		if WindowCorner then Clone(WindowCorner).Parent = BG_Layer end

		BG_Fill = Instance.new("Frame")
		SetProperty(BG_Fill, {
			Name = "Fill", Active = false, BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = Rank(1), Parent = BG_Layer,
		})

		BG_Picture = Instance.new("ImageLabel")
		BG_Picture:SetAttribute("NoTheme", true) --// SetTheme must never recolour the picture
		SetProperty(BG_Picture, {
			Name = "Picture", Active = false, BackgroundTransparency = 1, BorderSizePixel = 0,
			ScaleType = Enum.ScaleType.Crop, Size = UDim2.fromScale(1, 1), ZIndex = Rank(2), Visible = false, Parent = BG_Layer,
		})

		BG_Video = Instance.new("VideoFrame")
		SetProperty(BG_Video, {
			Name = "Video", Active = false, BackgroundTransparency = 1, BorderSizePixel = 0,
			Looped = true, Volume = 0, Size = UDim2.fromScale(1, 1), ZIndex = Rank(2), Visible = false, Parent = BG_Layer,
		})

		--// a VideoFrame has no transparency of its own, so a theme coloured veil above it fades it instead
		BG_Tint = Instance.new("Frame")
		SetProperty(BG_Tint, {
			Name = "Tint", Active = false, BorderSizePixel = 0, BackgroundColor3 = Theme.Primary,
			BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = Rank(3), Visible = false, Parent = BG_Layer,
		})

		Custom["WindowBackground"] = function()
			if BG_Tint then BG_Tint.BackgroundColor3 = Theme.Primary end
			--// plain colour background must follow the theme's Background slot too,
			--// or the window keeps the colour it was created with forever (gradient fills are owned by their gradient)
			if BG_Kind == "Color" and BG_Fill and not BG_Gradient then
				BG_Fill.BackgroundColor3 = Theme.Background
			end
		end

		return BG_Layer
	end

	local function BG_Apply()
		if not BG_Layer then return end

		if BG_Kind == "Image" then
			BG_Picture.ImageTransparency = BG_Value
		elseif BG_Kind == "Video" then
			BG_Tint.BackgroundTransparency = 1 - BG_Value
		elseif BG_Kind == "Color" then
			BG_Fill.BackgroundTransparency = BG_Value
		end
	end

	local function BG_Reset()
		BG_Token = BG_Token + 1 --// invalidates a download that is still running

		if not BG_Layer then return end

		for _, Gradient in ipairs(BG_Fill:GetChildren()) do
			if Gradient:IsA("UIGradient") then Gradient:Destroy() end
		end

		BG_Gradient = nil
		BG_Fill.BackgroundTransparency = 1
		BG_Fill.BackgroundColor3 = Color3.new(1, 1, 1)
		BG_Picture.Visible, BG_Picture.Image = false, ""
		BG_Tint.Visible = false

		pcall(function() BG_Video:Pause() end)
		BG_Video.Visible = false
		pcall(function() BG_Video.Video = "" end)
	end

	--// http(s) link / local file / asset id  ->  something an Image or a VideoFrame can load
	local function BG_Resolve(Raw, IsVideo)
		if type(Raw) == "number" then return "rbxassetid://" .. tostring(math.floor(Raw)) end
		if type(Raw) ~= "string" or Raw == "" then return nil end

		if Raw:find("^https?://") then
			if not (writefile and getcustomasset) then
				warn("[UI LIB]: this executor can't download the background (needs writefile + getcustomasset), use an rbxassetid instead")
				return nil
			end

			local Ok, Result = pcall(function()
				local Hash = 0
				for Index = 1, #Raw do
					Hash = (Hash * 31 + Raw:byte(Index)) % 1000000007
				end

				local Ext = ".png"
				if IsVideo then
					local Lower = Raw:lower()
					Ext = (Lower:find("%.mp4") and ".mp4") or (Lower:find("%.mov") and ".mov") or ".webm"
				end

				local File = "uilib_bg_" .. Hash .. Ext
				if not (isfile and isfile(File)) then
					writefile(File, game:HttpGet(Raw))
				end

				return getcustomasset(File)
			end)

			if Ok then return Result end
			warn("[UI LIB]: couldn't load the background: " .. tostring(Result))
			return nil
		end

		if Raw:match("^%d+$") then return "rbxassetid://" .. Raw end
		if Raw:find("^rbxasset") then return Raw end

		--// a file inside the executor's workspace folder
		if isfile and getcustomasset then
			local Ok, Exists = pcall(isfile, Raw)
			if Ok and Exists then
				local Ok2, Asset = pcall(getcustomasset, Raw)
				if Ok2 and Asset then return Asset end
			end
		end

		return Raw
	end

	--// ---- glass: makes the window, the sidebar and every element see-through so the background shows ----
	local Glass = { On = false, Value = .35, Auto = false }
	local GlassGiven = setmetatable({}, { __mode = "k" }) --// object -> the transparency this code gave it
	local GlassWatched = setmetatable({}, { __mode = "k" })
	local GlassOriginal = {}
	local GlassHolderStroke = setmetatable({}, { __mode = "k" }) --// the content panel's outline -> its transparency before the glass hid it
	local GlassSkip = {
		WindowBackground = true, Fill = true, Picture = true, Video = true, Tint = true, BackgroundShadow = true,
		PressOverlay = true, Circle = true, Highlight = true, Slide = true, Resize = true, Shadow = true,
		--// things that carry their own colour / gradient / state and must stay as they are
		Handle = true, Cursor = true, SV = true, Hue = true, AlphaFill = true, AlphaBack = true, Preview = true,
		SelectBar = true, SelectRing = true, ColorFill = true, Check = true, ProgressFill = true, OpenKnob = true,
		Hit = true, Arrow = true, ModalSink = true, LockedOverlay = true, Underline = true, Divider = true,
		SectionDivider = true, __divider = true, OpenDivider = true, Viewport = true,
	}
	local GlassOrig = setmetatable({}, { __mode = "k" }) --// object -> its transparency before the glass touched it
	local GlassColor = setmetatable({}, { __mode = "k" }) --// object -> its colour before the glass tint
	local GlassStroke = setmetatable({}, { __mode = "k" }) --// object -> the thin outline the glass added
	local GlassChip = setmetatable({}, { __mode = "k" }) --// object -> "chip" (small box inside a row) | "track" (toggle track; its ON colour must stay readable)

	local GlassQueued = false
	local function GlassQueue(Delay)
		if not Glass.On or GlassQueued then return end
		GlassQueued = true

		task.delay(Delay or .15, function()
			GlassQueued = false
			if Glass.On then Options:_GlassPass() end
		end)
	end

	local GlassClasses = { "Frame", "TextButton", "TextBox", "TextLabel", "ScrollingFrame", "ImageButton", "ImageLabel", "CanvasGroup" }

	local function GlassCandidate(Object)
		for _, Class in ipairs(GlassClasses) do
			if Object:IsA(Class) then return true end
		end
		return false
	end

	local GlassClearElements --// defined below: puts every row / chip back to its normal solid look

	function Options:_GlassPass()
		if not Glass.On then return end

		local Base = math.clamp(Glass.Value, 0, .95)
		local Card = math.clamp(.78 + Glass.Value * .35, .8, .97)  --// element rows: a light glass tint (WindUI)
		local Chip = math.clamp(Card - .04, .75, .95)              --// small boxes inside a row (key box, value box, input box ...)
		local Track = .5                                            --// toggle tracks: see-through, but the ON colour still shows
		local Tint = GlassTint()
		local Edge = GlassBase()
		local EdgeAlpha = (Setup.ThemeMode == "Light") and .86 or .88
		local function LevelOf(Kind) return (Kind == "chip" and Chip) or (Kind == "track" and Track) or Card end

		--// a colour / gradient background IS the window fill: the plain window + sidebar fill must not tint it
		local Solid = BG_Kind == "Color"

		Window.BackgroundTransparency = Solid and 1 or Base
		--// the content panel behind the rows is what looked like a big black box: make it fully clear (WindUI has no such panel)
		Holder.BackgroundTransparency = 1

		for _, Line in ipairs(Holder:GetChildren()) do
			if Line:IsA("UIStroke") then
				if GlassHolderStroke[Line] == nil then GlassHolderStroke[Line] = Line.Transparency end
				Line.Transparency = 1
			end
		end

		if GlassOriginal.Sidebar ~= nil and GlassOriginal.Sidebar < 1 then
			Sidebar.BackgroundTransparency = Solid and 1 or Base
		end

		--// a colour / gradient background only clears the big panels so it shows; the rows, boxes and buttons keep their normal solid look.
		--// Only a picture / video makes them see-through (or Transparent = true / :SetTransparent(true), which the person asked for).
		if Solid and Glass.Auto then
			GlassClearElements()
			return
		end

		--// anything inside a popup / dropdown list (marked "SolidBox") is left opaque
		local function InSolidBox(Object)
			local Up = Object
			while Up and Up ~= Window do
				if Up:GetAttribute("SolidBox") then return true end
				Up = Up.Parent
			end
			return false
		end

		for _, Object in ipairs(Window:GetDescendants()) do
			if GlassCandidate(Object) and Object ~= Holder and Object ~= Sidebar and not GlassSkip[Object.Name] and not InSolidBox(Object) then
				local Given = GlassGiven[Object]

				if Given then
					--// keep it in step with the level, unless something else changed it meanwhile
					if math.abs(Object.BackgroundTransparency - Given) < .002 then
						local Level = LevelOf(GlassChip[Object])
						Object.BackgroundTransparency = Level
						GlassGiven[Object] = Level
					end

					--// after a theme change the colour goes back to the theme's own: tint it again (but never fight the hover tween)
					if Object:GetAttribute("GlassTint") then
						local Now = Object.BackgroundColor3
						local function Far(A, B) return math.abs(A.R - B.R) + math.abs(A.G - B.G) + math.abs(A.B - B.B) > .06 end

						if Far(Now, Tint) and Far(Now, GlassTint(true)) then
							Object.BackgroundColor3 = Tint
						end

						if GlassStroke[Object] and GlassStroke[Object].Parent then
							GlassStroke[Object].Color = Edge
							GlassStroke[Object].Transparency = EdgeAlpha
						end
					end
				elseif Object.BackgroundTransparency < .97 then
					local Size = Object.AbsoluteSize

					if Size.Y == 0 or Size.X == 0 then
						--// not laid out yet: look again once it has a size
						if not GlassWatched[Object] then
							GlassWatched[Object] = true
							Connect(Object:GetPropertyChangedSignal("AbsoluteSize"), function() GlassQueue(.1) end)
						end
					else
						--// tiny things (lines, dots, knobs, thin bars) keep their colour; a square-ish small thing is a knob / dot
						--// (the checkbox "Box" is the one square that should turn see-through)
						local Tiny = Size.Y < 14 or Size.X < 14
						local Knob = math.abs(Size.X - Size.Y) <= 2 and Size.X < 24 and Object.Name ~= "Box"

						if not Tiny and not Knob then
							--// what kind of box is it?
							--//   track : the toggle switch track (has a "Circle" knob inside)
							--//   chip  : a small box, or anything sitting inside a row that is already see-through
							--//   (none): a normal element row
							local Parent = Object.Parent
							local Inside = Parent ~= nil and GlassGiven[Parent] ~= nil
								and (Parent:IsA("Frame") or Parent:IsA("TextButton"))
								and Parent.AbsoluteSize.Y <= 120

							local Kind = nil
							if Object:FindFirstChild("Circle") then
								Kind = "track"
							elseif Inside or Size.Y < 32 or Size.X < 70 then
								Kind = "chip"
							end

							local Level = LevelOf(Kind)

							--// only ever make it MORE see-through, never more solid
							if Object.BackgroundTransparency < Level then
								GlassOrig[Object] = Object.BackgroundTransparency
								GlassChip[Object] = Kind
								Object.BackgroundTransparency = Level
								GlassGiven[Object] = Level

								--// WindUI look: light tint + hair-line outline (not on the toggle track / checkbox, they carry a state colour)
								if Kind == "track" then
									local Knob = Object:FindFirstChild("Circle")
									if Knob then Knob.BackgroundColor3 = BestText(Theme.Toggle) end
								end

								if Kind ~= "track" and Object.Name ~= "Box" then
									GlassColor[Object] = Object.BackgroundColor3
									Object:SetAttribute("GlassTint", true)
									Object.BackgroundColor3 = Tint
								end

								if Kind ~= "track" and not Object:FindFirstChildOfClass("UIStroke") and Size.Y >= 20 then
									local Line = Instance.new("UIStroke")
									Line.Name = "GlassStroke"
									Line.Thickness = 1
									Line.Color = Edge
									Line.Transparency = EdgeAlpha
									Line.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
									Line.Parent = Object
									GlassStroke[Object] = Line
								end
							end
						end
					end
				end
			end
		end
	end

	GlassClearElements = function()
		for Object, Given in next, GlassGiven do
			if Object.Parent and math.abs(Object.BackgroundTransparency - Given) < .002 then
				Object.BackgroundTransparency = GlassOrig[Object] or 0
			end
		end

		for Object, Kind in next, GlassChip do
			if Kind == "track" and Object.Parent then
				local Knob = Object:FindFirstChild("Circle")
				local State = Object.Parent:FindFirstChild("Value")
				if Knob then
					Knob.BackgroundColor3 = (State and State:IsA("BoolValue") and State.Value) and BestText(Theme.Toggle) or Theme.Primary
				end
			end
		end

		for Object, Colour in next, GlassColor do
			if Object.Parent then
				Object.BackgroundColor3 = Colour
				Object:SetAttribute("GlassTint", nil)
			end
		end

		for _, Line in next, GlassStroke do
			if Line.Parent then Line:Destroy() end
		end

		table.clear(GlassGiven)
		table.clear(GlassOrig)
		table.clear(GlassChip)
		table.clear(GlassColor)
		table.clear(GlassStroke)
	end

	local function GlassClear()
		GlassClearElements()

		Window.BackgroundTransparency = GlassOriginal.Window or 0
		Holder.BackgroundTransparency = GlassOriginal.Holder or 0

		for Line, Alpha in next, GlassHolderStroke do
			if Line.Parent then Line.Transparency = Alpha end
		end
		table.clear(GlassHolderStroke)
		Sidebar.BackgroundTransparency = GlassOriginal.Sidebar or Sidebar.BackgroundTransparency
	end

	local function SetGlass(On, Value)
		if Value ~= nil then Glass.Value = math.clamp(tonumber(Value) or Glass.Value, 0, .95) end

		Setup.Glass = On == true or (On == nil and Glass.On)

		if On and not Glass.On then
			GlassOriginal = { Window = Window.BackgroundTransparency, Holder = Holder.BackgroundTransparency, Sidebar = Sidebar.BackgroundTransparency }
			Glass.On = true

			if not Glass.Hooked then
				Glass.Hooked = true
				Connect(Window.DescendantAdded, function() GlassQueue(.15) end)
			end
		elseif not On and Glass.On then
			Glass.On, Glass.Auto = false, false
			GlassClear()
			return
		end

		if Glass.On then
			Options:_GlassPass()
			GlassQueue(.4) --// once more after the layout settled
		end
	end

	function Options:SetTransparent(On, Value)
		Glass.Auto = false --// the person decided, the background no longer controls it
		SetGlass(On == true, Value)
	end

	function Options:IsTransparent() return Glass.On end

	function Options:ToggleTransparency(On)
		if On == nil then On = not Glass.On end
		Options:SetTransparent(On == true)
	end

	--// 0 = solid window again, 1 = almost fully see-through
	function Options:SetBackgroundTransparency(Value)
		Value = math.clamp(tonumber(Value) or 0, 0, .95)

		if Value <= 0 then
			Options:SetTransparent(false)
		else
			Options:SetTransparent(true, Value)
		end
	end

	function Options:GetBackgroundTransparency() return Glass.On and Glass.Value or 0 end

	--// a theme whose Background is a gradient paints it, unless the script / person picked a background by hand
	local function BG_SyncTheme()
		if BG_Manual then return end

		local Wanted = Theme.BackgroundGradient
		if Wanted and BG_FromTheme and BG_Source == Wanted then return end --// already showing it
		if not Wanted and not BG_FromTheme then return end

		BG_ThemeCall = true
		pcall(function()
			if Wanted then Options:SetBackgroundImage(Wanted, 0) else Options:SetBackgroundImage(nil) end
		end)
		BG_ThemeCall = false
	end

	--// ---- the background itself ----
	function Options:SetBackgroundImage(Source, Transparency)
		if BG_Locked then return end --// locked: ignore every change

		BG_Reset()

		--// a hex string like "#1e90ff" is a colour, not a file
		if type(Source) == "string" then
			local Hex = Source:match("^%s*(#%x+)%s*$")
			if Hex and ToColor(Hex) then Source = ToColor(Hex) end
		end

		local Removing = Source == nil or Source == false or Source == ""
		if not BG_ThemeCall then BG_Manual = not Removing end
		BG_FromTheme = BG_ThemeCall and not Removing

		if Removing then
			BG_Kind, BG_Source, BG_Info = nil, nil, nil
			if BG_Layer then BG_Layer.Visible = false end
			if Glass.Auto then
				SetGlass(false)
			elseif Glass.On then
				Options:_GlassPass() --// window / sidebar fill come back
			end
			if not BG_ThemeCall then BG_SyncTheme() end --// no hand-made background any more -> the theme's own (if it has one)
			return
		end

		BG_Make().Visible = true
		BG_Source = Source

		local Mine = BG_Token

		--// colour / gradient
		if typeof(Source) == "Color3" or typeof(Source) == "ColorSequence" or type(Source) == "table" then
			BG_Kind = "Color"
			BG_Value = math.clamp(tonumber(Transparency) or 0, 0, 1)

			if typeof(Source) == "Color3" then
				BG_Fill.BackgroundColor3 = Source
				BG_Info = nil
			else
				local Info = ParseGradient(Source) --// hex / Color3 stops, { "#a", "#b" } lists, WindUI style tables, ColorSequence ...
				local Gradient = Instance.new("UIGradient")

				Gradient.Color = Info.Color
				if Info.Transparency then Gradient.Transparency = Info.Transparency end
				Gradient.Rotation = Info.Rotation or 0
				Gradient.Offset = Info.Offset or Vector2.new(0, 0)
				Gradient.Parent = BG_Fill

				BG_Gradient, BG_Info = Gradient, Info
			end

			BG_Apply()
		else
			local Text = tostring(Source)
			local Raw, IsVideo = Text, false

			local Prefixed = Text:match("^[Vv][Ii][Dd][Ee][Oo]:(.+)$")
			if Prefixed then
				Raw, IsVideo = (Prefixed:gsub("^%s+", "")), true
			else
				local Lower = Text:lower()
				if Lower:find("%.mp4") or Lower:find("%.webm") or Lower:find("%.mov") then IsVideo = true end
			end

			BG_Kind = IsVideo and "Video" or "Image"
			BG_Info = nil
			BG_Value = math.clamp(tonumber(Transparency) or BGDefault, 0, 1)

			task.spawn(function() --// a download may yield, never block CreateWindow
				local Asset = BG_Resolve(Raw, IsVideo)
				if Mine ~= BG_Token or not Asset then return end

				if IsVideo then
					BG_Video.Video = Asset
					BG_Video.Visible = true
					BG_Tint.Visible = true
					BG_Video.Looped = true
					BG_Video.Volume = 0
					pcall(function() BG_Video:Play() end)
				else
					BG_Picture.Image = Asset
					BG_Picture.Visible = true
				end

				BG_Apply()
			end)
		end

		--// a picture behind opaque panels would never be seen, so let it shine through (WindUI: Transparent = true)
		if not Glass.On and WindowSettings.Transparent ~= false then
			Glass.Auto = true
			SetGlass(true)
		elseif Glass.On then
			Options:_GlassPass() --// picture <-> colour changes how the window / sidebar fill is handled
		end
	end

	function Options:SetBackgroundImageTransparency(Value)
		if BG_Locked then return end
		BG_Value = math.clamp(tonumber(Value) or BGDefault, 0, 1)
		BG_Apply()
	end

	function Options:RemoveBackground() Options:SetBackgroundImage(nil) end
	function Options:GetBackground() return BG_Source, BG_Value end

	--// ------------------------------------------------------------------
	--// Colour / gradient background  (WindUI: Background = Color3 | Library:Gradient({...}))
	--//   Window:SetBackgroundColor("#1e90ff" | Color3, transparency?)
	--//   Window:SetBackgroundGradient({ "#5865f2", "#eb459e" }, { Rotation = 45, Transparency = 0, Animate = true, Speed = 30 })
	--//   Window:SetBackgroundGradient({ ["0"] = { Color = "#ff0000", Transparency = 0 }, ["50"] = { Color = "#00ff00" }, ["100"] = { Color = "#0000ff" } }, { Rotation = 90 })
	--//   Window:SetBackgroundRotation(deg)   Window:GetBackgroundRotation()
	--//   Window:AnimateBackground(true | false | nil(toggle), speedDegPerSec?)   Window:IsBackgroundAnimated()
	--//   Window:GetBackgroundGradient() -> { Color, Transparency, Rotation, Offset } (nil for a plain colour / picture)
	--//   Window:RemoveBackground()  -> back to the theme (a theme whose Background is a gradient paints it by itself)
	--// ------------------------------------------------------------------
	function Options:SetBackgroundColor(Color, Transparency)
		local Value = ToColor(Color)
		assert(Value, "[UI LIB]: SetBackgroundColor needs a Color3 or a hex string such as \"#1e90ff\"")
		Options:SetBackgroundImage(Value, Transparency or 0)
	end

	function Options:SetBackgroundGradient(Stops, Props)
		Props = type(Props) == "table" and Props or {}

		Options:SetBackgroundImage(ParseGradient(Stops, Props), Props.Transparency) --// Props.Transparency = how see-through the whole gradient is (0 - 1)

		if Props.Animate ~= nil then
			Options:AnimateBackground(Props.Animate, Props.Speed)
		elseif Props.Speed ~= nil then
			BG_Anim.Speed = tonumber(Props.Speed) or BG_Anim.Speed
		end
	end

	function Options:SetBackgroundRotation(Degrees)
		if BG_Locked then return end
		Degrees = tonumber(Degrees) or 0

		if BG_Info then BG_Info.Rotation = Degrees end
		if BG_Gradient and BG_Gradient.Parent then BG_Gradient.Rotation = Degrees end
	end

	function Options:GetBackgroundRotation() return (BG_Gradient and BG_Gradient.Rotation) or 0 end
	function Options:GetBackgroundGradient() return BG_Info end

	function Options:AnimateBackground(On, Speed)
		if BG_Locked then return end
		BG_Anim:Set(On, Speed)
	end

	function Options:IsBackgroundAnimated() return BG_Anim.On, BG_Anim.Speed end

	--// The background, hub name colour / gradient and open button looks are fixed once CreateWindow returns (see the end of CreateWindow).
	--// There is no way to unlock them again.   Window:IsBackgroundLocked() -> true once the window is built
	function Options:IsBackgroundLocked() return BG_Locked end
	Options.IsStyleLocked = Options.IsBackgroundLocked

	if WindowSettings.TransparencyValue ~= nil then Glass.Value = math.clamp(tonumber(WindowSettings.TransparencyValue) or Glass.Value, 0, .95) end
	if WindowSettings.Transparent == true then SetGlass(true) end --// no background -> the normal solid look; a background turns the glass on by itself
	--// CreateWindow({ Background = "#1e90ff" | Color3 | { "#a", "#b" } | Library:Gradient({...}) | "rbxassetid://.." | "video:..",
	--//                BackgroundGradient = { "#5865f2", "#eb459e" },  BackgroundRotation = 45,  BackgroundImageTransparency = 0,
	--//                BackgroundAnimated = true,  BackgroundSpeed = 30 })   (BackgroundSpeed alone also starts the rotation)
	if WindowSettings.BackgroundGradient ~= nil then
		Options:SetBackgroundGradient(WindowSettings.BackgroundGradient, { Rotation = WindowSettings.BackgroundRotation, Transparency = WindowSettings.BackgroundImageTransparency })
	elseif WindowSettings.Background ~= nil then
		Options:SetBackgroundImage(WindowSettings.Background, WindowSettings.BackgroundImageTransparency)
		if WindowSettings.BackgroundRotation ~= nil then Options:SetBackgroundRotation(WindowSettings.BackgroundRotation) end
	end

	if WindowSettings.BackgroundAnimated ~= nil or WindowSettings.BackgroundSpeed ~= nil then
		Options:AnimateBackground(WindowSettings.BackgroundAnimated ~= false, WindowSettings.BackgroundSpeed)
	end
	Options.Dialog = Options.Popup

	--// ------------------------------------------------------------------
	--// Open / close button  (same style as the main window: Primary background, Shadow outline,
	--// Component chip with Outline stroke, and a real toggle switch like the Toggle element)
	--//   CreateWindow({ ..., OpenButton = { Title = "Menu", Icon = "lucide:app-window" } })   (OpenButton = false -> none)
	--//   Icon       : "rbxassetid://..", an asset id, or a Lucide name ("settings", "lucide:sword")  (default: app-window)
	--//   Color      : optional ColorSequence / Color3 outline override  (default = theme Shadow, same as the window)
	--//   Options:EditOpenButton({ Title, Icon, IconThemed, Enabled, Position, OnlyIcon, ShowState, Draggable, OnlyMobile,
	--//                        HideWhenOpen, CornerRadius, StrokeThickness, Scale, Color })
	--//   Options.OpenButton:Show() / :Hide() / :SetTitle() / :SetIcon() / :SetScale() / :Destroy()
	--//   Background : Background = src (image / video / Color3 / gradient), BackgroundImageTransparency, ChipTransparency
	--//                Options.OpenButton:SetBackground(src, t) / :SetBackgroundTransparency(t) / :SetChipTransparency(t) / :RemoveBackground() / :GetBackground()
	--// Tap = open / close the window.  Drag = move the button.  The switch shows the window state.
	--// ------------------------------------------------------------------
	local OpenButton = {}

	do
		local Config = {
			Title = WindowSettings.HubName or WindowSettings.Name or WindowSettings.Title or "Menu",
			Icon = WindowSettings.Icon or "app-window",
			IconThemed = nil,     --// nil = Lucide icons follow the theme, your own images keep their colours
			Enabled = WindowSettings.OpenButton ~= false,
			OnlyMobile = false,   --// true = only on touch devices
			OnlyIcon = false,
			ShowState = true,     --// toggle switch that mirrors the window state
			Draggable = true,
			HideWhenOpen = false, --// true = button disappears while the window is open
			Scale = 1,
			StrokeThickness = 1,
			CornerRadius = UDim.new(0, 10),
			Color = nil,          --// nil = outline follows the theme
			Position = UDim2.new(.5, 0, 0, 34),
		}

		local BarHeight = 46
		local ChipHeight = 36

		--// ---- root: looks like the main window ----
		local Root = Instance.new("CanvasGroup")
		SetProperty(Root, {
			Name = "OpenButton",
			AnchorPoint = Vector2.new(.5, .5),
			Position = Config.Position,
			Size = UDim2.fromOffset(150, BarHeight),
			BackgroundColor3 = Theme.Highlight or Theme.Primary,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			GroupTransparency = 1,
			Visible = false,
			Parent = Screen,
		})

		local Round = Instance.new("UICorner")
		Round.CornerRadius = Config.CornerRadius
		Round.Parent = Root

		local Edge = Instance.new("UIStroke")
		SetProperty(Edge, {
			Name = "OpenStroke",
			Color = Theme.Shadow,
			Transparency = .5,
			Thickness = Config.StrokeThickness,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = Root,
		})

		--// only used when the user passes a custom Color
		local Gradient = Instance.new("UIGradient")
		Gradient.Enabled = false
		Gradient.Parent = Edge

		local Scaler = Instance.new("UIScale")
		Scaler.Parent = Root

		local Row = Instance.new("Frame")
		SetProperty(Row, {
			Name = "OpenRow",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 1, 0),
			Parent = Root,
		})

		local Layout = Instance.new("UIListLayout")
		SetProperty(Layout, {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 6),
			Parent = Row,
		})

		local Pad = Instance.new("UIPadding")
		SetProperty(Pad, { PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 8), Parent = Row })

		--// ---- drag handle ----
		local Grip = Instance.new("Frame")
		SetProperty(Grip, { Name = "OpenGrip", BackgroundTransparency = 1, Size = UDim2.fromOffset(26, ChipHeight), LayoutOrder = 1, Parent = Row })

		--// 9-dot (3x3) drag handle - the ONLY place the floating button can be dragged from
		local MoveIcon = Instance.new("Frame")
		SetProperty(MoveIcon, {
			Name = "MoveIcon",
			AnchorPoint = Vector2.new(.5, .5),
			Position = UDim2.fromScale(.5, .5),
			Size = UDim2.fromOffset(16, 16),
			BackgroundTransparency = 1,
			Parent = Grip,
		})

		local GripDots = {}
		for Row_ = 0, 2 do
			for Col_ = 0, 2 do
				local Dot = Instance.new("Frame")
				SetProperty(Dot, {
					Name = "GripDot",
					AnchorPoint = Vector2.new(.5, .5),
					Position = UDim2.new(0, 2 + Col_ * 6, 0, 2 + Row_ * 6),
					Size = UDim2.fromOffset(4, 4),
					BackgroundColor3 = Theme.Icon,
					BackgroundTransparency = .25,
					BorderSizePixel = 0,
					Parent = MoveIcon,
				})
				Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)
				GripDots[#GripDots + 1] = Dot
			end
		end

		local Divider = Instance.new("Frame")
		SetProperty(Divider, {
			Name = "OpenDivider",
			Size = UDim2.fromOffset(1, 20),
			BackgroundColor3 = Theme.Outline,
			BorderSizePixel = 0,
			LayoutOrder = 2,
			Parent = Row,
		})

		--// ---- chip: icon + title (same look as a Button element) ----
		local Inner = Instance.new("Frame")
		SetProperty(Inner, {
			Name = "OpenInner",
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, ChipHeight),
			BackgroundColor3 = Theme.Component,
			BorderSizePixel = 0,
			LayoutOrder = 3,
			Parent = Row,
		})

		local InnerRound = Instance.new("UICorner")
		InnerRound.Parent = Inner

		local InnerEdge = Instance.new("UIStroke")
		SetProperty(InnerEdge, {
			Name = "OpenInnerStroke",
			Color = Theme.Outline,
			Transparency = .6,
			Thickness = 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = Inner,
		})

		local InnerLayout = Instance.new("UIListLayout")
		SetProperty(InnerLayout, {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
			Parent = Inner,
		})

		local InnerPad = Instance.new("UIPadding")
		SetProperty(InnerPad, { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), Parent = Inner })

		local IconImage = Instance.new("ImageLabel")
		SetProperty(IconImage, {
			Name = "OpenIcon",
			Size = UDim2.fromOffset(20, 20),
			BackgroundTransparency = 1,
			ImageColor3 = Theme.Icon,
			LayoutOrder = 1,
			Visible = false,
			Parent = Inner,
		})

		local TitleLabel = Instance.new("TextLabel")
		SetProperty(TitleLabel, {
			Name = "OpenTitle",
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			Text = tostring(Config.Title),
			FontFace = Font.new(TitleRef.FontFace.Family, Enum.FontWeight.Medium),
			TextSize = TitleRef.TextSize,
			TextColor3 = Theme.Title,
			LayoutOrder = 2,
			Parent = Inner,
		})

		local TitleStyle = NewTextStyle(TitleLabel, function() return Theme.Title end) --// colour / gradient of the button's title
		OpenButton.TitleStyle = TitleStyle

		--// ---- state switch (same construction as the Toggle element) ----
		local Switch = Instance.new("Frame")
		SetProperty(Switch, {
			Name = "OpenSwitch",
			Size = UDim2.fromOffset(36, 20),
			BackgroundColor3 = Theme.Interactables,
			BorderSizePixel = 0,
			LayoutOrder = 4,
			Parent = Row,
		})
		Instance.new("UICorner", Switch).CornerRadius = UDim.new(1, 0)

		local Knob = Instance.new("Frame")
		SetProperty(Knob, {
			Name = "OpenKnob",
			AnchorPoint = Vector2.new(0, .5),
			Position = UDim2.new(0, 3, .5, 0),
			Size = UDim2.fromOffset(14, 14),
			BackgroundColor3 = Theme.Primary,
			BorderSizePixel = 0,
			Parent = Switch,
		})
		Instance.new("UICorner", Knob).CornerRadius = UDim.new(1, 0)

		--// ---- click area ----
		local Hit = Instance.new("TextButton")
		SetProperty(Hit, {
			Name = "Hit",
			Text = "",
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Parent = Root,
		})

		Elevate(Root, 200)
		Hit.ZIndex = 999

		--// drag area = the 9-dot grip only
		local GripHit = Instance.new("TextButton")
		SetProperty(GripHit, {
			Name = "GripHit",
			Text = "",
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, .5),
			Position = UDim2.new(0, 0, .5, 0),
			Size = UDim2.fromOffset(38, 46), --// bigger touch area for fingers, sits over the 9 dots
			Active = true,
			Parent = Root, --// sibling of Hit (not inside Row) so it really renders/receives input above Hit
		})
		GripHit.ZIndex = 1000

		--// ---- background behind the whole button (picture / video / colour / gradient) ----
		--//   OpenButton = { Background = "rbxassetid://.." | id | "https://.../pic.png" | "video:rbxassetid://.." | "video:https://.../clip.mp4"
		--//                              | Color3 | ColorSequence | Library:Gradient({ ["0"] = { Color = .. }, ["100"] = { Color = .. } }, { Rotation = 45 }),
		--//                  BackgroundImageTransparency = 0.35,   --// 0 = fully visible, 1 = hidden  (alias: BackgroundTransparency)
		--//                  ChipTransparency = 0.45 }             --// how see-through the title chip is while a background is set
		--//   OpenButton:SetBackground(src, transparency)  :SetBackgroundTransparency(n)  :SetChipTransparency(n)  :RemoveBackground()  :GetBackground()
		--//   Options:EditOpenButton({ Background = src })  /  Options:SetOpenButtonBackground(src, transparency)  /  Library:SetOpenButtonBackground(...)
		local OB_Layer, OB_Fill, OB_Picture, OB_Video, OB_Tint
		local OB_Kind, OB_Source, OB_Value = nil, nil, BGDefault
		local OB_ChipAlpha = .45
		local OB_Token = 0
		local OB_Gradient, OB_Info = nil, nil --// the UIGradient on the fill + the parsed gradient (nil for a plain colour)
		local OB_Spin = NewSpinner(function() return OB_Gradient end, function() return Root:IsDescendantOf(game) end, function() return Root.Visible end)

		local function OB_Make()
			if OB_Layer and OB_Layer.Parent then return OB_Layer end

			--// the layer sits under the row (ZIndex 201) and above the button's own plate
			local Sibling = Screen.ZIndexBehavior == Enum.ZIndexBehavior.Sibling
			local function Rank(Number) return Sibling and Number or 200 end

			OB_Layer = Instance.new("Frame")
			SetProperty(OB_Layer, {
				Name = "OpenBackground", Active = false, BackgroundTransparency = 1, BorderSizePixel = 0,
				ClipsDescendants = true, Size = UDim2.fromScale(1, 1), ZIndex = Rank(1), Visible = false, Parent = Root,
			})

			OB_Fill = Instance.new("Frame")
			SetProperty(OB_Fill, {
				Name = "OpenBGFill", Active = false, BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = Rank(1), Parent = OB_Layer,
			})

			OB_Picture = Instance.new("ImageLabel")
			OB_Picture:SetAttribute("NoTheme", true) --// SetTheme must never recolour the picture
			SetProperty(OB_Picture, {
				Name = "OpenBGPicture", Active = false, BackgroundTransparency = 1, BorderSizePixel = 0,
				ScaleType = Enum.ScaleType.Crop, Size = UDim2.fromScale(1, 1), ZIndex = Rank(2), Visible = false, Parent = OB_Layer,
			})

			OB_Video = Instance.new("VideoFrame")
			SetProperty(OB_Video, {
				Name = "OpenBGVideo", Active = false, BackgroundTransparency = 1, BorderSizePixel = 0,
				Looped = true, Volume = 0, Size = UDim2.fromScale(1, 1), ZIndex = Rank(2), Visible = false, Parent = OB_Layer,
			})

			--// a VideoFrame has no transparency of its own, so a theme coloured veil above it fades it instead
			OB_Tint = Instance.new("Frame")
			SetProperty(OB_Tint, {
				Name = "OpenBGTint", Active = false, BorderSizePixel = 0, BackgroundColor3 = Theme.Primary,
				BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = Rank(3), Visible = false, Parent = OB_Layer,
			})

			return OB_Layer
		end

		local function OB_Apply()
			if OB_Layer then
				if OB_Kind == "Image" then
					OB_Picture.ImageTransparency = OB_Value
				elseif OB_Kind == "Video" then
					OB_Tint.BackgroundTransparency = 1 - OB_Value
				elseif OB_Kind == "Color" then
					OB_Fill.BackgroundTransparency = OB_Value
				end
			end

			--// the title chip lets the background shine through (otherwise it would cover almost all of it)
			Inner.BackgroundTransparency = (OB_Kind ~= nil and OB_ChipAlpha) or 0
		end

		local function OB_Reset()
			OB_Token = OB_Token + 1 --// invalidates a download that is still running

			if not OB_Layer then return end

			for _, Gradient in ipairs(OB_Fill:GetChildren()) do
				if Gradient:IsA("UIGradient") then Gradient:Destroy() end
			end

			OB_Gradient = nil
			OB_Fill.BackgroundTransparency = 1
			OB_Fill.BackgroundColor3 = Color3.new(1, 1, 1)
			OB_Picture.Visible, OB_Picture.Image = false, ""
			OB_Tint.Visible = false

			pcall(function() OB_Video:Pause() end)
			OB_Video.Visible = false
			pcall(function() OB_Video.Video = "" end)
		end

		local function OB_Set(Source, Transparency)
			OB_Reset()

			if Source == nil or Source == false or Source == "" then
				OB_Kind, OB_Source = nil, nil
				if OB_Layer then OB_Layer.Visible = false end
				OB_Apply()
				return
			end

			OB_Make().Visible = true
			OB_Source = Source

			local Mine = OB_Token

			--// colour / gradient   ("#hex" strings are colours too)
			if type(Source) == "string" then
				local Hex = Source:match("^%s*(#%x+)%s*$")
				if Hex and ToColor(Hex) then Source = ToColor(Hex) end
			end

			if typeof(Source) == "Color3" or typeof(Source) == "ColorSequence" or type(Source) == "table" then
				OB_Kind = "Color"
				OB_Value = math.clamp(tonumber(Transparency) or 0, 0, 1)

				if typeof(Source) == "Color3" then
					OB_Fill.BackgroundColor3 = Source
					OB_Info = nil
				else
					local Info = ParseGradient(Source) --// hex / Color3 stops, { "#a", "#b" } lists, WindUI style tables, ColorSequence ...
					local Gradient = Instance.new("UIGradient")

					Gradient.Color = Info.Color
					if Info.Transparency then Gradient.Transparency = Info.Transparency end
					Gradient.Rotation = Info.Rotation or 0
					Gradient.Offset = Info.Offset or Vector2.new(0, 0)
					Gradient.Parent = OB_Fill

					OB_Gradient, OB_Info = Gradient, Info
				end
			else
				local Text = tostring(Source)
				local Raw, IsVideo = Text, false

				local Prefixed = Text:match("^[Vv][Ii][Dd][Ee][Oo]:(.+)$")
				if Prefixed then
					Raw, IsVideo = (Prefixed:gsub("^%s+", "")), true
				else
					local Lower = Text:lower()
					if Lower:find("%.mp4") or Lower:find("%.webm") or Lower:find("%.mov") then IsVideo = true end
				end

				OB_Kind = IsVideo and "Video" or "Image"
				OB_Value = math.clamp(tonumber(Transparency) or BGDefault, 0, 1)

				task.spawn(function() --// a download may yield, never block CreateWindow
					local Asset = BG_Resolve(Raw, IsVideo)
					if Mine ~= OB_Token or not Asset then return end

					if IsVideo then
						OB_Video.Video = Asset
						OB_Video.Visible = true
						OB_Tint.Visible = true
						OB_Video.Looped = true
						OB_Video.Volume = 0
						pcall(function() OB_Video:Play() end)
					else
						OB_Picture.Image = Asset
						OB_Picture.Visible = true
					end

					OB_Apply()
				end)
			end

			OB_Apply()
		end

		--// size follows the content
		local function Fit()
			local Width = Row.AbsoluteSize.X / math.max(Scaler.Scale, .01)
			Root.Size = UDim2.fromOffset(math.max(Width, 60), BarHeight)
		end
		Connect(Row:GetPropertyChangedSignal("AbsoluteSize"), Fit)

		local function IsMobile() return Services.Input.TouchEnabled and not Services.Input.KeyboardEnabled end

		--// icon: Lucide name or image id.  Returns true when an icon is shown
		local function ApplyIcon()
			local Image, Themed = ResolveIcon(Config.Icon)

			if not Image then
				IconImage.Visible = false
				return false
			end

			if Config.IconThemed ~= nil then Themed = Config.IconThemed end

			IconImage.Image = Image
			IconImage:SetAttribute("NoTheme", not Themed)
			IconImage.ImageColor3 = (Themed and Theme.Icon) or Color3.new(1, 1, 1)
			IconImage.Visible = true

			return true
		end

		--// switch follows the window state, exactly like a Toggle (on = Theme.Toggle, knob ink contrasts with it)
		local function Paint(Animate)
			local TrackColour = (Opened and Theme.Toggle) or Theme.Interactables
			local KnobColour = (Opened and BestText(Theme.Toggle)) or Theme.Primary
			local KnobPosition = (Opened and UDim2.new(1, -17, .5, 0)) or UDim2.new(0, 3, .5, 0)

			if Animate then
				Tween(Switch, .2, { BackgroundColor3 = TrackColour })
				Tween(Knob, .2, { BackgroundColor3 = KnobColour, Position = KnobPosition })
			else
				Switch.BackgroundColor3 = TrackColour
				Knob.BackgroundColor3 = KnobColour
				Knob.Position = KnobPosition
			end
		end

		--// show / hide with the same pop animation as the window
		local Shown = false
		local function Refresh()
			local Want = Config.Enabled and (not Config.OnlyMobile or IsMobile()) and not (Config.HideWhenOpen and Opened)

			if Want and not Shown then
				Shown = true
				Root.Visible = true
				Scaler.Scale = Config.Scale * .9
				Tween(Root, .25, { GroupTransparency = 0 })
				Tween(Scaler, .25, { Scale = Config.Scale })
			elseif not Want and Shown then
				Shown = false
				Tween(Root, .2, { GroupTransparency = 1 })
				Tween(Scaler, .2, { Scale = Config.Scale * .9 })

				task.delay(.22, function()
					if not Shown then Root.Visible = false end
				end)
			end
		end

		--// keep the button inside the screen after a drag.
		--// The top limit reaches the real top edge of the screen (over the Roblox top bar area), so it can be dragged higher.
		local function Clamp()
			local View = Screen.AbsoluteSize
			local Size, Place = Root.AbsoluteSize, Root.AbsolutePosition
			local Inset = (Screen.IgnoreGuiInset and 0) or GuiService:GetGuiInset().Y
			local MinY = -Inset + 4
			local X = math.clamp(Place.X, 0, math.max(View.X - Size.X, 0))
			local Y = math.clamp(Place.Y, MinY, math.max(View.Y - Size.Y, MinY))

			if math.abs(X - Place.X) > .5 or math.abs(Y - Place.Y) > .5 then
				local Now = Root.Position
				Tween(Root, .2, { Position = UDim2.new(Now.X.Scale, Now.X.Offset + (X - Place.X), Now.Y.Scale, Now.Y.Offset + (Y - Place.Y)) })
			end
		end

		--// tap = toggle window, move finger / mouse = drag
		local Busy = false
		local function Press()
			if Busy then return end
			Busy = true
			task.delay(.4, function() Busy = false end)
			task.spawn(Close)
		end

		local Tracked, StartInput, StartPosition, Dragged, AllowDrag

		--// Hit (whole button) = tap only.   GripHit (9 dots) = drag only.
		local function Begin(Input, CanDrag)
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
				Tracked, StartInput, StartPosition, Dragged, AllowDrag = Input, Input.Position, Root.Position, false, CanDrag
				Tween(Scaler, .1, { Scale = Config.Scale * .96 })

				local Ender
				Ender = Connect(Input.Changed, function()
					if Input.UserInputState == Enum.UserInputState.End then
						Ender:Disconnect()

						if Tracked == Input then
							Tracked = nil
							Tween(Scaler, .12, { Scale = Config.Scale })

							if Dragged then Clamp() elseif not CanDrag then Press() end
						end
					end
				end)
			end
		end

		Connect(Hit.InputBegan, function(Input) Begin(Input, false) end)
		Connect(GripHit.InputBegan, function(Input) Begin(Input, true) end)

		Connect(Services.Input.InputChanged, function(Input)
			if not Tracked or not AllowDrag or not Config.Draggable then return end

			local IsTouch = Tracked.UserInputType == Enum.UserInputType.Touch and Input.UserInputType == Enum.UserInputType.Touch
			if Input == Tracked or IsTouch or Input.UserInputType == Enum.UserInputType.MouseMovement then
				local Delta = Vector2.new(Input.Position.X - StartInput.X, Input.Position.Y - StartInput.Y)

				if not Dragged and Delta.Magnitude < 8 then return end

				Dragged = true
				Root.Position = UDim2.new(StartPosition.X.Scale, StartPosition.X.Offset + Delta.X, StartPosition.Y.Scale, StartPosition.Y.Offset + Delta.Y)
			end
		end)

		--// hover: same feedback as the other components (Component colour gets a bit lighter / darker)
		Connect(Hit.MouseEnter, function()
			Tween(Inner, .25, { BackgroundColor3 = Color(Theme.Component, 8, Setup.ThemeMode) })
			Tween(Edge, .25, { Transparency = .25 })
		end)
		Connect(Hit.MouseLeave, function()
			Tween(Inner, .25, { BackgroundColor3 = Theme.Component })
			Tween(Edge, .25, { Transparency = .5 })
		end)

		--// ---- public api ----
		local function ApplyColours()
			--// plate = the theme highlight (accent), chip = the row colour -> the whole floating
			--// open/close button visibly changes when the theme changes
			Root.BackgroundColor3 = Theme.Highlight or Theme.Primary
			Inner.BackgroundColor3 = Theme.Component
			InnerEdge.Color = Theme.Outline
			Divider.BackgroundColor3 = Theme.Outline
			TitleStyle:Refresh()
			for _, Dot in ipairs(GripDots) do Dot.BackgroundColor3 = Theme.Icon end
			if OB_Tint then OB_Tint.BackgroundColor3 = Theme.Primary end

			if Config.Color then
				Edge.Color = Color3.new(1, 1, 1)
				Gradient.Color = Config.Color
				Gradient.Enabled = true
			else
				Edge.Color = Theme.Highlight or Theme.Shadow
				Gradient.Enabled = false
			end
		end

		function OpenButton:Edit(Info)
			if type(Info) ~= "table" then return OpenButton end

			--// locked: the looks (background / title colour / outline colour) are ignored, everything else still works
			if Options._StyleLocked then
				Info = table.clone(Info)
				for _, Key in ipairs({ "Background", "BackgroundImageTransparency", "BackgroundTransparency", "BackgroundGradient", "BackgroundRotation",
					"BackgroundAnimated", "BackgroundSpeed", "ChipTransparency", "Color", "TitleColor", "TitleGradient", "TitleRotation", "TitleAnimated", "TitleSpeed" }) do
					Info[Key] = nil
				end
			end

			for Key, Value in next, Info do
				if Key == "Color" and typeof(Value) == "Color3" then
					Value = ColorSequence.new(Value)
				end

				Config[Key] = Value
			end

			if Info.ChipTransparency ~= nil then
				OB_ChipAlpha = math.clamp(tonumber(Info.ChipTransparency) or OB_ChipAlpha, 0, 1)
			end

			local GivenAlpha = Info.BackgroundImageTransparency
			if GivenAlpha == nil then GivenAlpha = Info.BackgroundTransparency end

			if Info.Background ~= nil then
				OB_Set(Info.Background, GivenAlpha) --// false / "" removes the background
			elseif GivenAlpha ~= nil then
				OB_Value = math.clamp(tonumber(GivenAlpha) or OB_Value, 0, 1)
			end

			--// OpenButton = { BackgroundGradient = { "#a", "#b" }, BackgroundRotation = 45, BackgroundAnimated = true, BackgroundSpeed = 30,
			--//                TitleColor = "#fc0"  |  TitleGradient = { "#a", "#b" }, TitleRotation = 0, TitleAnimated = true, TitleSpeed = 40 }
			if Info.BackgroundGradient ~= nil then
				OpenButton:SetBackgroundGradient(Info.BackgroundGradient, { Rotation = Info.BackgroundRotation, Transparency = GivenAlpha })
			elseif Info.BackgroundRotation ~= nil then
				OpenButton:SetBackgroundRotation(Info.BackgroundRotation)
			end

			if Info.BackgroundAnimated ~= nil or Info.BackgroundSpeed ~= nil then
				OB_Spin:Set(Info.BackgroundAnimated ~= false, Info.BackgroundSpeed)
			end

			if Info.TitleGradient ~= nil then
				local Animate = Info.TitleAnimated
				if Animate == nil and Info.TitleSpeed ~= nil then Animate = true end

				OpenButton:SetTitleGradient(Info.TitleGradient, { Rotation = Info.TitleRotation, Animate = Animate, Speed = Info.TitleSpeed })
			elseif Info.TitleColor ~= nil then
				OpenButton:SetTitleColor(Info.TitleColor)
			end

			OB_Apply()

			local HasIcon = ApplyIcon()
			local IconOnly = Config.OnlyIcon and HasIcon

			TitleLabel.Text = tostring(Config.Title or "")
			TitleLabel.Visible = not IconOnly
			InnerPad.PaddingLeft = UDim.new(0, (IconOnly and 9) or 12)
			InnerPad.PaddingRight = UDim.new(0, (IconOnly and 9) or 12)

			Grip.Visible = Config.Draggable ~= false
			Divider.Visible = Config.Draggable ~= false
			Switch.Visible = Config.ShowState ~= false

			Round.CornerRadius = Config.CornerRadius
			InnerRound.CornerRadius = UDim.new(Config.CornerRadius.Scale, math.max(Config.CornerRadius.Offset - 4, 0))
			Edge.Thickness = Config.StrokeThickness
			Scaler.Scale = Config.Scale
			if Info.Position then Root.Position = Info.Position end

			ApplyColours()
			Paint(false)
			Refresh()
			Fit()

			return OpenButton
		end

		function OpenButton:Show() Config.Enabled = true Refresh() end
		function OpenButton:Hide() Config.Enabled = false Refresh() end
		function OpenButton:SetTitle(Text) return OpenButton:Edit({ Title = Text }) end
		function OpenButton:SetIcon(Image) return OpenButton:Edit({ Icon = Image }) end
		function OpenButton:SetScale(Number) return OpenButton:Edit({ Scale = Number }) end

		function OpenButton:SetBackground(Source, Transparency)
			if Options._StyleLocked then return OpenButton end
			OB_Set(Source, Transparency)
			OB_Apply()
			return OpenButton
		end
		OpenButton.SetBackgroundImage = OpenButton.SetBackground

		function OpenButton:SetBackgroundTransparency(Value)
			if Options._StyleLocked then return OpenButton end
			OB_Value = math.clamp(tonumber(Value) or BGDefault, 0, 1)
			OB_Apply()
			return OpenButton
		end
		OpenButton.SetBackgroundImageTransparency = OpenButton.SetBackgroundTransparency

		function OpenButton:SetChipTransparency(Value)
			if Options._StyleLocked then return OpenButton end
			OB_ChipAlpha = math.clamp(tonumber(Value) or OB_ChipAlpha, 0, 1)
			OB_Apply()
			return OpenButton
		end

		function OpenButton:RemoveBackground() return OpenButton:SetBackground(nil) end

		--// colour / gradient background of the open button
		--//   OpenButton:SetBackgroundColor("#1e90ff" | Color3, transparency?)
		--//   OpenButton:SetBackgroundGradient({ "#5865f2", "#eb459e" }, { Rotation = 45, Transparency = 0, Animate = true, Speed = 30 })
		--//   OpenButton:SetBackgroundRotation(deg)   OpenButton:AnimateBackground(true | false | nil, speed?)   OpenButton:GetBackgroundGradient()
		function OpenButton:SetBackgroundColor(Color, Transparency)
			local Value = ToColor(Color)
			assert(Value, '[UI LIB]: SetBackgroundColor needs a Color3 or a hex string such as "#1e90ff"')
			return OpenButton:SetBackground(Value, Transparency or 0)
		end

		function OpenButton:SetBackgroundGradient(Stops, Props)
			if Options._StyleLocked then return OpenButton end
			Props = type(Props) == "table" and Props or {}
			OpenButton:SetBackground(ParseGradient(Stops, Props), Props.Transparency)

			if Props.Animate ~= nil then
				OB_Spin:Set(Props.Animate, Props.Speed)
			elseif Props.Speed ~= nil then
				OB_Spin.Speed = tonumber(Props.Speed) or OB_Spin.Speed
			end

			return OpenButton
		end

		function OpenButton:SetBackgroundRotation(Degrees)
			if Options._StyleLocked then return OpenButton end
			Degrees = tonumber(Degrees) or 0
			if OB_Info then OB_Info.Rotation = Degrees end
			if OB_Gradient and OB_Gradient.Parent then OB_Gradient.Rotation = Degrees end
			return OpenButton
		end

		function OpenButton:AnimateBackground(On, Speed)
			if Options._StyleLocked then return OpenButton end
			OB_Spin:Set(On, Speed)
			return OpenButton
		end
		function OpenButton:GetBackgroundGradient() return OB_Info end

		--// colour / gradient of the button's title (its own style; without one it follows the hub name colour)
		--//   OpenButton:SetTitleColor("#fc0")   OpenButton:SetTitleGradient({ "#a", "#b" }, { Rotation, Animate, Speed })
		--//   OpenButton:SetTitleRotation(deg)   OpenButton:AnimateTitle(on, speed?)   OpenButton:RemoveTitleColor()
		function OpenButton:SetTitleColor(Color)
			if Options._StyleLocked then return OpenButton end
			OpenButton._OwnTitleStyle = true
			TitleStyle:SetColor(Color)
			return OpenButton
		end

		function OpenButton:SetTitleGradient(Stops, Props)
			if Options._StyleLocked then return OpenButton end
			OpenButton._OwnTitleStyle = true
			TitleStyle:SetGradient(Stops, Props)
			return OpenButton
		end

		function OpenButton:SetTitleRotation(Degrees)
			if Options._StyleLocked then return OpenButton end
			OpenButton._OwnTitleStyle = true
			TitleStyle:SetRotation(Degrees)
			return OpenButton
		end

		function OpenButton:AnimateTitle(On, Speed)
			if Options._StyleLocked then return OpenButton end
			OpenButton._OwnTitleStyle = true
			TitleStyle.Spin:Set(On, Speed)
			return OpenButton
		end

		function OpenButton:RemoveTitleColor() --// back to following the hub name
			if Options._StyleLocked then return OpenButton end
			OpenButton._OwnTitleStyle = false
			TitleStyle:Remove()
			if Options._MirrorTitle then Options._MirrorTitle() end
			return OpenButton
		end
		function OpenButton:GetBackground() return OB_Source, OB_Value end
		function OpenButton:Destroy() Shown = false Destroy(Root) end
		OpenButton.Instance = Root

		SyncButton = function()
			Paint(true)
			Refresh()
		end

		table.insert(Custom, function()
			ApplyColours()
			ApplyIcon()
			Paint(false)
		end)

		local UserConfig = type(WindowSettings.OpenButton) == "table" and WindowSettings.OpenButton or {}
		OpenButton:Edit(UserConfig)

		--// First run: sit centred just ABOVE the window (unless OpenButton.Position was given)
		function OpenButton:PlaceAboveWindow(Gap)
			local View = Screen.AbsoluteSize
			if View.X < 1 or View.Y < 1 then View = workspace.CurrentCamera.ViewportSize end

			local Size = Setup.Size or Window.Size
			local Width = Size.X.Scale * View.X + Size.X.Offset
			local Height = Size.Y.Scale * View.Y + Size.Y.Offset
			local Place, Anchor = Window.Position, Window.AnchorPoint

			local CenterX = Place.X.Scale * View.X + Place.X.Offset + (.5 - Anchor.X) * Width
			local Top = Place.Y.Scale * View.Y + Place.Y.Offset - Anchor.Y * Height
			local Y = math.max(Top - (Gap or 10) - BarHeight / 2, BarHeight / 2 + 6)

			Root.Position = UDim2.fromOffset(CenterX, Y)
		end

		if not UserConfig.Position then
			OpenButton:PlaceAboveWindow()
		end

	end

	Options.OpenButton = OpenButton
	if Options._MirrorTitle then Options._MirrorTitle() end --// the button's title takes the hub name colour / gradient
	function Options:EditOpenButton(Info) return OpenButton:Edit(Info) end
	function Options:SetOpenButtonBackground(Source, Transparency) return OpenButton:SetBackground(Source, Transparency) end
	function Options:RemoveOpenButtonBackground() return OpenButton:RemoveBackground() end
	function Options:SetOpenButtonBackgroundColor(Color, Transparency) return OpenButton:SetBackgroundColor(Color, Transparency) end
	function Options:SetOpenButtonBackgroundGradient(Stops, Props) return OpenButton:SetBackgroundGradient(Stops, Props) end

	if WindowSettings.Font ~= nil then Library:SetFont(WindowSettings.Font) end

	function Options:Destroy()
		Fire("Destroy")
		OpenButton:Destroy()

		local Blurred = Blurs[Settings.Title]
		if Blurred then
			pcall(function() if Blurred.root then Blurred.root:Destroy() end end)
			Blurs[Settings.Title] = nil
		end

		local At = table.find(OpenWindows, Options)
		if At then table.remove(OpenWindows, At) end

		Destroy(Window)
	end

	local Themes = {
		Names = {	
			["Paragraph"] = function(Label)
				if Label:IsA("TextButton") then
					Label.BackgroundColor3 = Color(Theme.Component, 8, Setup.ThemeMode);
				end
			end,
			
			["Title"] = function(Label)
				if Label:IsA("TextLabel") then
					Label.TextColor3 = Theme.Title
				end
			end,

			["Description"] = function(Label)
				if Label:IsA("TextLabel") then
					Label.TextColor3 = Theme.Description
				end
			end,
			
			["Section"] = function(Label)
				if Label:IsA("TextLabel") then
					Label.TextColor3 = Theme.Title
				end
			end,

			["Options"] = function(Label)
				if Label:IsA("TextLabel") and Label.Parent.Name == "Main" then
					Label.TextColor3 = Theme.Title
				end
			end,
			
			["Notification"] = function(Label)
				if Label:IsA("CanvasGroup") then
					Label.BackgroundColor3 = SolidBoxColor()
					Label.UIStroke.Color = Theme.Outline
				end
			end,

			["TextLabel"] = function(Label)
				if Label:IsA("TextLabel") and Label.Parent:FindFirstChild("List") then
					Label.TextColor3 = Theme.Tab
				end
			end,

			["Main"] = function(Label)
				if Label:IsA("Frame") then

					if Label.Parent == Window then
						Label.BackgroundColor3 = Theme.Secondary
					elseif Label.Parent:FindFirstChild("Value") then
						local Toggle = Label.Parent.Value 
						local Circle = Label:FindFirstChild("Circle")
						
						if not Toggle.Value then
							Label.BackgroundColor3 = Theme.Interactables
							Label.Circle.BackgroundColor3 = Theme.Primary
						else
							Label.BackgroundColor3 = Theme.Toggle
						end
					else
						Label.BackgroundColor3 = Theme.Interactables
					end
				elseif Label:FindFirstChild("Padding") then
					Label.TextColor3 = Theme.Title
				end
			end,

			["Amount"] = function(Label)
				if Label:IsA("Frame") then
					Label.BackgroundColor3 = Theme.Interactables
				end
			end,

			["Slide"] = function(Label)
				if Label:IsA("Frame") then
					PaintSliderTrack(Label)
				end
			end,

			["Highlight"] = function(Label) --// slider fill
				if Label:IsA("Frame") and Label.Parent and Label.Parent.Name == "Slide" then
					PaintSliderFill(Label)
				end
			end,

			["Circle"] = function(Label) --// slider handle (the switch knob is also called Circle, so only touch the slider's)
				if Label:IsA("GuiObject") and Label.Parent and Label.Parent.Name == "Highlight" then
					PaintSliderHandle(Label)
				end
			end,

			["Input"] = function(Label)
				if Label:IsA("TextLabel") then
					Label.TextColor3 = Theme.Title
				elseif Label:FindFirstChild("Labels") then
					Label.BackgroundColor3 = Theme.Component
				elseif Label:IsA("TextBox") and Label.Parent.Name == "Main" then
					Label.TextColor3 = Theme.Title
				end
			end,

			["Outline"] = function(Stroke)
				if Stroke:IsA("UIStroke") then
					Stroke.Color = Theme.Outline
				end
			end,

			["DropdownExample"] = function(Label)
				Label.BackgroundColor3 = SolidBoxColor()
			end,

			["Underline"] = function(Label)
				if Label:IsA("Frame") then
					Label.BackgroundColor3 = Theme.Outline
				end
			end,
		},

		Classes = {
			["ImageLabel"] = function(Label)
				if Label.Image ~= "rbxassetid://6644618143" and not Label:GetAttribute("NoTheme") then
					Label.ImageColor3 = Theme.Icon
				end
			end,

			["TextLabel"] = function(Label)
				if Label:FindFirstChild("Padding") then
					Label.TextColor3 = Theme.Title
				end
			end,

			["TextButton"] = function(Label)
				if Label:FindFirstChild("Labels") then
					Label.BackgroundColor3 = Theme.Component
				end
			end,

			["ScrollingFrame"] = function(Label)
				Label.ScrollBarImageColor3 = Theme.Interactables
			end,
		},
	}

	function Options:AddTheme(Info) return RegisterTheme(Info) end
	function Options:GetThemes() return table.clone(ThemeOrder) end
	function Options:GetCurrentTheme() return Setup.ThemeName end

	--// SetTheme("Rose")  /  SetTheme({ Name = "Mine", Background = "#..", ... })  /  SetTheme(<table with Primary, Secondary ...>)
	--// WindUI: Window:OnThemeChange(function(themeName, theme) end)
	local ThemeListeners = {}

	function Options:OnThemeChange(Callback)
		if type(Callback) ~= "function" then return end
		table.insert(ThemeListeners, Callback)

		return { Disconnect = function()
			local Index = table.find(ThemeListeners, Callback)
			if Index then table.remove(ThemeListeners, Index) end
		end }
	end

	--// WindUI: Window:ScrollToTheElement(element)  -> scrolls the tab to the element and highlights it
	function Options:ScrollToTheElement(Target)
		local Row = Target

		if type(Target) == "table" then Row = Target.Instance or rawget(Target, "__Instance") or Target.Frame end
		if typeof(Row) ~= "Instance" or not Row.Parent then return false end

		local Scroll = Row:FindFirstAncestorOfClass("ScrollingFrame")
		if not Scroll then return false end

		local Y = Row.AbsolutePosition.Y - Scroll.AbsolutePosition.Y + Scroll.CanvasPosition.Y - 8
		Y = math.clamp(Y, 0, math.max(Scroll.AbsoluteCanvasSize.Y - Scroll.AbsoluteSize.Y, 0))

		Tween(Scroll, .35, { CanvasPosition = Vector2.new(Scroll.CanvasPosition.X, Y) })

		if type(Target) == "table" and Target.Highlight then
			task.delay(.3, function() pcall(Target.Highlight, Target) end)
		end

		return true
	end

	--// WindUI: Window:SetLanguage("th") / :GetLanguage() / :Localization({...})
	function Options:SetLanguage(Language) return Library:SetLanguage(Language) end
	function Options:GetLanguage() return Library:GetLanguage() end
	function Options:Localization(Info) return Library:Localization(Info) end

	function Options:SetTheme(Info)
		local New = (Info == nil and Theme) or ResolveTheme(Info)

		if not New then
			warn("[UI LIB]: theme '" .. tostring(Info) .. "' doesn't exist - Options:GetThemes() lists them")
			return false
		end

		local OldTheme = Theme --// what is on screen right now -> anything still wearing an old slot colour is swapped below
		Theme = New
		Setup.ThemeName = Theme.Name or Setup.ThemeName
		Setup.ThemeMode = (Theme.Light and "Light") or "Dark"
		Accent = Theme.Highlight or Accent

		--// the big sweep runs FIRST, while the whole UI still wears the OLD theme's colours:
		--// every colour anywhere that equals an old theme slot (dropdown lists, pop-ups,
		--// notifications, code-built elements, tags, dialogs ...) is swapped to the matching
		--// slot of the new theme -> a theme change always recolours the whole UI in one go,
		--// never just parts of it. (Running it after the repaint passes below could wrongly
		--// re-swap freshly painted colours that coincidentally match an old slot.)
		RepaintThemeColors(OldTheme, Theme)
		Library:UpdateTheme() --// WindUI: repaint every registered theme object with the new theme

		Window.BackgroundColor3 = Theme.Primary
		Holder.BackgroundColor3 = Theme.Secondary
		Sidebar.BackgroundColor3 = Theme.Primary --// the sidebar frame was never themed (stuck with the template colour) -> now follows every theme
		Window.UIStroke.Color = Theme.Shadow
		BG_SyncTheme() --// theme with a gradient Background -> paint it (or remove it again when the next theme has none)

		--// plain colour background (CreateWindow({ Background = "#.." })): repaint it with the new
		--// theme's Background, it used to stay frozen at the colour it was created with -> the window
		--// kept its old look no matter which theme / colour was picked in the theme editor
		if BG_Kind == "Color" and BG_Fill and not BG_Gradient then
			BG_Fill.BackgroundColor3 = Theme.Background
		end

		for _, Root in ipairs({ Screen, NotifyGui }) do
			for Index, Descendant in next, Root:GetDescendants() do
				local Name, Class =  Themes.Names[Descendant.Name],  Themes.Classes[Descendant.ClassName]

				if Name then
					Name(Descendant);
				elseif Class then
					Class(Descendant);
				end
			end
		end

		--// Sidebar tab buttons & top buttons use transparency as highlight,
		--// so their base color must contrast with the theme
		for _, Button in next, Sidebar.Tab:GetChildren() do
			if Button:IsA("TextButton") then
				Button.BackgroundColor3 = Theme.Title
			end
		end

		for _, Button in next, Sidebar.Top.Buttons:GetChildren() do
			if Button:IsA("TextButton") then
				Button.BackgroundColor3 = Theme.Title
			end
		end

		--// elements built in code (Checkbox, Colorpicker, Textarea, Code ...)
		for _, Refresh in next, Custom do
			pcall(Refresh)
		end

		GlassQueue(.05) --// glass: tint the elements with the new theme again

		for _, Listener in ipairs(ThemeListeners) do task.spawn(Listener, Setup.ThemeName, Theme) end

		return true
	end

	--// Changing Settings

	function Options:SetSetting(Setting, Value) --// Available settings - Size, Transparency, Blur, Theme
		if Setting == "Size" then
			
			Window.Size = Value
			Setup.Size = Value
			
		elseif Setting == "Transparency" then
			
			Window.GroupTransparency = Value
			Setup.Transparency = Value
			
			for _, Root in ipairs({ Screen, NotifyGui }) do
				for Index, Notification in next, Root:GetDescendants() do
					if Notification:IsA("CanvasGroup") and Notification.Name == "Notification" then
						Notification.GroupTransparency = Value
					end
				end
			end
			
		elseif Setting == "Blur" then
			
			local AlreadyBlurred, Root = Blurs[Settings.Title], nil
			
			if AlreadyBlurred then
				Root = Blurs[Settings.Title]["root"]
			end
			
			if Value then
				BlurEnabled = true

				if not AlreadyBlurred or not Root then
					Blurs[Settings.Title] = Blur.new(Window, 5)
				elseif Root and not Root.Parent then
					Root.Parent = workspace.CurrentCamera
				end
			elseif not Value and (AlreadyBlurred and Root and Root.Parent) then
				Root.Parent = nil
				BlurEnabled = false
			end
			
		elseif Setting == "Theme" and (typeof(Value) == "table" or typeof(Value) == "string") then
			
			Options:SetTheme(Value)
			
		elseif Setting == "Keybind" then
			
			Setup.Keybind = Value
			
		else
			warn("Tried to change a setting that doesn't exist or isn't available to change.")
		end
	end

	--// ------------------------------------------------------------------
	--// Theme editor: pick any theme + edit every colour live (WindUI colour keys)
	--//   Window:AddThemeEditor({ Tab = Tab })   (or Tab:AddThemeEditor({}))
	--//   -> theme dropdown, one colour picker per key, "Save as theme", "Copy theme code", "Reset"
	--// ------------------------------------------------------------------
	function Options:AddThemeEditor(Settings)
		Settings = Settings or {}

		local Tab = Settings.Tab
		assert(Tab, "[UI LIB]: AddThemeEditor needs a Tab")

		local Keys = {
			{ "Accent", "สีหลักของเมนู" },
			{ "Background", "พื้นหลังหน้าต่าง" },
			{ "ElementBackground", "สีพื้นปุ่ม / แถว" },
			{ "Dialog", "พื้นหลังช่อง / กล่อง" },
			{ "Text", "สีข้อความ" },
			{ "Placeholder", "สีข้อความรอง" },
			{ "Button", "สีปุ่ม" },
			{ "Icon", "สีไอคอน" },
			{ "Toggle", "สีสวิตช์ Toggle" },
			{ "Slider", "สีแถบ Slider" },
			{ "Checkbox", "สีช่องติ๊ก" },
			{ "Primary", "สีเน้น (Primary)" },
		}

		local Working, Pickers, Pending = {}, {}, false
		local StartName = Setup.ThemeName
		local SaveName = ""
		local ThemeDropdown

		local function Snapshot()
			Working = { Name = "Custom" }

			for _, Info in ipairs(Keys) do
				local Key = Info[1]
				Working[Key] = (Key == "Primary" and Theme.Highlight) or Theme[Key]
			end
		end

		local function PushToPickers()
			for Key, Picker in next, Pickers do
				if Working[Key] then Picker:Set(Working[Key], nil, true) end
			end
		end

		local function Apply()
			if Pending then return end
			Pending = true

			task.delay(.06, function()
				Pending = false
				Options:SetTheme(table.clone(Working))
			end)
		end

		Snapshot()

		Options:AddSection({ Tab = Tab, Name = "ธีม" })

		ThemeDropdown = Options:AddDropdown({
			Tab = Tab,
			Title = "เลือกธีม",
			Description = "เลือกธีมสำเร็จรูป หรือธีมที่คุณเพิ่มเอง",
			Options = Options:GetThemes(),
			Default = Setup.ThemeName,
			Callback = function(Name)
				if type(Name) ~= "string" or Name == Setup.ThemeName then return end

				if Options:SetTheme(Name) then
					Snapshot()
					PushToPickers()
				end
			end,
		})

		Options:AddSection({ Tab = Tab, Name = "แก้สีเอง" })

		for _, Info in ipairs(Keys) do
			local Key = Info[1]

			Pickers[Key] = Options:AddColorpicker({
				Tab = Tab,
				Title = Key,
				Description = Info[2],
				Default = Working[Key],
				Callback = function(Color)
					Working[Key] = Color
					Working.Name = "Custom"
					Apply()
				end,
			})
		end

		Options:AddSection({ Tab = Tab, Name = "บันทึก / คัดลอก" })

		Options:AddInput({
			Tab = Tab,
			Title = "ชื่อธีมใหม่",
			Description = "ตั้งชื่อแล้วกดปุ่มบันทึกด้านล่าง",
			Placeholder = "เช่น Ocean",
			Callback = function(Text) SaveName = Text end,
		})

		Options:AddButton({
			Tab = Tab,
			Title = "บันทึกเป็นธีม",
			Description = "เพิ่มเข้ารายการธีม (ใช้ได้จนกว่าจะปิดเกม)",
			Icon = "lucide:save",
			Callback = function()
				local Name = (SaveName ~= "" and SaveName) or ("Custom " .. (#Options:GetThemes() + 1))
				local Copy = table.clone(Working)
				Copy.Name = Name

				Options:AddTheme(Copy)
				Options:SetTheme(Name)
				ThemeDropdown:Refresh(Options:GetThemes())
				ThemeDropdown:Set(Name, true)
				Options:Notify({ Title = "บันทึกธีมแล้ว", Description = Name, Duration = 3 })
			end,
		})

		Options:AddButton({
			Tab = Tab,
			Title = "คัดลอกโค้ดธีม",
			Description = "ได้โค้ด Library:AddTheme({...}) ไปวางในสคริปต์ตัวเอง",
			Icon = "lucide:copy",
			Callback = function()
				local Lines = { "Library:AddTheme({", '\tName = "' .. ((SaveName ~= "" and SaveName) or "MyTheme") .. '",' }

				for _, Info in ipairs(Keys) do
					local Color = Working[Info[1]]
					if typeof(Color) == "Color3" then
						table.insert(Lines, '\t' .. Info[1] .. ' = "#' .. Color:ToHex() .. '",')
					end
				end

				table.insert(Lines, "})")

				local Code = table.concat(Lines, "\n")
				print(Code)

				if setclipboard then
					setclipboard(Code)
					Options:Notify({ Title = "คัดลอกแล้ว", Description = "วางโค้ดธีมได้เลย", Duration = 3 })
				else
					Options:Notify({ Title = "executor ไม่มี setclipboard", Description = "ดูโค้ดได้ใน Console (F9)", Duration = 4 })
				end
			end,
		})

		Options:AddButton({
			Tab = Tab,
			Title = "รีเซ็ตกลับธีมเริ่มต้น",
			Description = "กลับไปธีมตอนเปิดตัวแก้ธีม",
			Icon = "lucide:rotate-cw",
			Callback = function()
				if Options:SetTheme(StartName) then
					Snapshot()
					PushToPickers()
					ThemeDropdown:Set(StartName, true)
				end
			end,
		})

		return { Dropdown = ThemeDropdown, Pickers = Pickers, Refresh = function() Snapshot() PushToPickers() end }
	end

	--// Tab object fix: AddTab returns a wrapper so both styles work:
	--//   Window:AddSection({ Tab = Tab, ... })   and   Tab:AddSection({ ... })   (same for every Add* element)
	do
		local function Unwrap(Value)
			if type(Value) == "table" then
				local Inner = rawget(Value, "__Instance")
				if Inner then return Inner end
			end
			return Value
		end

		local function WrapTab(Frame, Aliases)
			local Proxy = {}
			rawset(Proxy, "__Instance", Frame)

			return setmetatable(Proxy, {
				__index = function(_, Key)
					--// stacks also accept the WindUI names:  Stack:Button({...})  Stack:HStack()  Stack:VStack() ...
					if Aliases and Aliases[Key] then Key = Aliases[Key] end

					if type(Key) == "string" and Key:sub(1, 3) == "Add" and type(Options[Key]) == "function" then
						return function(_, Info, ...)
							Info = Info or {}
							Info.Tab = Frame
							return Options[Key](Options, Info, ...)
						end
					end

					local Value = Frame[Key]
					if typeof(Value) == "function" then
						return function(_, ...) return Value(Frame, ...) end
					end
					return Value
				end,
				__newindex = function(_, Key, Value) Frame[Key] = Value end,
			})
		end

		--// every Add* element accepts either a real Instance or the wrapper as Tab
		local Names = {}
		for Name, Fn in next, Options do
			if type(Name) == "string" and Name:sub(1, 3) == "Add" and type(Fn) == "function" and Name ~= "AddTab" and Name ~= "AddTheme" then
				table.insert(Names, Name)
			end
		end
		for _, Name in ipairs(Names) do
			local Original = Options[Name]
			Options[Name] = function(Self, Info, ...)
				if type(Info) == "table" and Info.Tab ~= nil then Info.Tab = Unwrap(Info.Tab) end
				return Original(Self, Info, ...)
			end
		end

		local StackAliases = {}
		for _, Name in ipairs({
			"Section", "Button", "Toggle", "Checkbox", "Slider", "Input", "Textarea", "Dropdown", "Paragraph", "Keybind", "Colorpicker",
			"Code", "Divider", "Space", "Image", "Video", "Group", "HStack", "VStack", "ProgressBar", "Collapsible", "Viewport",
		}) do
			StackAliases[Name] = "Add" .. Name
		end

		--// AddHStack / AddVStack return an object that has the Add* functions (and the WindUI names) built in
		for _, Name in ipairs({ "AddHStack", "AddVStack" }) do
			local Inner = Options[Name]

			Options[Name] = function(Self, Info, ...)
				return WrapTab(Inner(Self, Info, ...), StackAliases)
			end
		end

		--// FIX: AddGroup returned a raw Frame -> Group:AddButton(...) errored with
		--//      "AddButton is not a valid member of Frame ...Group". Return the wrapper instead
		--//      (the wrapper is accepted as Tab everywhere because Unwrap runs on every Add*).
		do
			local InnerGroup = Options.AddGroup
			Options.AddGroup = function(Self, Info, ...)
				return WrapTab(InnerGroup(Self, Info, ...), StackAliases)
			end

			local InnerCollapsible = Options.AddCollapsible
			Options.AddCollapsible = function(Self, Info, ...)
				local Content, Section = InnerCollapsible(Self, Info, ...)
				return WrapTab(Content, StackAliases), Section
			end
		end

		local OriginalAddTab = Options.AddTab
		Options.AddTab = function(Self, Info, ...)
			return WrapTab(OriginalAddTab(Self, Info, ...), StackAliases) --// Tab:Button({...}) / Tab:Toggle({...}) / Tab:Section({...}) like WindUI
		end

		--// WindUI window API:
		--//   local Group = Window:Section({ Title = "Elements" })     -> category in the sidebar
		--//   local Tab   = Group:Tab({ Title = "Button", Icon = "mouse" })   /   Window:Tab({ Title = "..", Icon = ".." })
		--//   Group:Divider()  adds a line.   Tab options Desc / IconColor / IconShape / Border are accepted (ignored).
		function Options:Tab(Info)
			Info = Info or {}
			Info.Title = Info.Title or Info.Name or "Tab"
			return Options:AddTab(Info)
		end

		function Options:Section(Info)
			Info = Info or {}
			local Group = Options:AddTabSection({
				Name = Info.Title or Info.Name,
				Order = Info.Order,
				Opened = Info.Opened,
				Divider = Info.Divider,
			})

			function Group:Tab(TabInfo)
				TabInfo = TabInfo or {}
				TabInfo.Section = Group.Key
				return Options:Tab(TabInfo)
			end

			function Group:Divider() Group:SetDivider(true) end

			return Group
		end

		--// WindUI: WindUI:Notify({...}) / WindUI:Popup({...}) straight on the library (uses the newest window)
		function Library:Notify(Info)
			local Win = OpenWindows[#OpenWindows]
			if Win then return Win:Notify(Info) end
		end

		function Library:Popup(Info)
			local Win = OpenWindows[#OpenWindows]
			if Win then return Win:Popup(Info) end
		end

		function Library:Window(Info) return Library:CreateWindow(Info) end
		Library.Version = Library.Version or "1.0"
	end

	SetProperty(Window, { Size = Settings.Size, Visible = true, Parent = Screen });
	Options:SetTheme(Theme) --// apply theme (this was never called before!)
	--// from here on the looks are fixed: background, hub name colour / gradient and open button looks can no longer be changed
	BG_Locked, Options._StyleLocked = true, true
	Animations:Open(Window, Settings.Transparency or 0)

	table.insert(OpenWindows, Options)

	return Options
end

return Library