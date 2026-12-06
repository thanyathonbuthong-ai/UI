--[[
    UnbrandedUI Library  (v1.0.0)
    Reusable Luau UI library converted from the "unbranded" Skin Changer & Case Studio window.

    Target runtime : Roblox Studio / LocalScript -> require(ModuleScript). UI only.
    Scope          : This module builds the interface and exposes events + setters.
                     It contains NO game logic. Every button reports to you through a Signal
                     (e.g. Skins.OnApply); what happens next is up to your own code.
    Not included   : require() of game modules, remotes, inventory changes, executor APIs
                     (gethui / syn / setclipboard / filesystem). See README.md and AUDIT.md.

    Status         : Static review only. Not executed in Roblox Studio. See README.md.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LIB = "UnbrandedUI"

local Library = {}
Library.__index = Library
Library.Version = "1.0.0"

--------------------------------------------------------------------------------
-- Theme (values copied 1:1 from the source `C` table + colours that the source
-- hard-coded inside constructors, now given names)
--------------------------------------------------------------------------------
local DEFAULT_THEME = {
	BG = Color3.fromRGB(24, 24, 27),
	SIDE = Color3.fromRGB(18, 18, 20),
	CARD = Color3.fromRGB(30, 30, 34),
	CARD_ALT = Color3.fromRGB(36, 36, 42),
	INPUT = Color3.fromRGB(14, 14, 16),
	BORDER = Color3.fromRGB(44, 44, 50),
	BORDER_HI = Color3.fromRGB(65, 65, 75),
	TEXT = Color3.fromRGB(245, 245, 247),
	TEXT_DIM = Color3.fromRGB(140, 140, 150),
	ACCENT = Color3.fromRGB(220, 220, 225),
	ACCENT_DIM = Color3.fromRGB(40, 40, 48),
	GOLD = Color3.fromRGB(230, 185, 80),
	RED = Color3.fromRGB(235, 75, 75),
	PINK = Color3.fromRGB(215, 80, 150),
	FONT = Enum.Font.SourceSansBold,
	FONT_REG = Enum.Font.SourceSans,

	-- named versions of colours that were literals in the source
	WINDOW_GRAD_TOP = Color3.fromRGB(32, 32, 36),
	WINDOW_GRAD_BOTTOM = Color3.fromRGB(20, 20, 24),
	HEADER_GRAD_TOP = Color3.fromRGB(28, 28, 32),
	HEADER_GRAD_BOTTOM = Color3.fromRGB(18, 18, 22),
	PILL_BG = Color3.fromRGB(24, 24, 28),
	PILL_GRAD_TOP = Color3.fromRGB(38, 38, 44),
	PILL_GRAD_BOTTOM = Color3.fromRGB(20, 20, 24),
	ACTIVE_CARD_BG = Color3.fromRGB(16, 38, 28),
	ACTIVE_GREEN = Color3.fromRGB(34, 170, 96),
	WHITE = Color3.fromRGB(255, 255, 255),
	WS_CURRENT_BG = Color3.fromRGB(60, 15, 65),
	WS_ENABLED_BG = Color3.fromRGB(25, 45, 30),
	WS_PREVIEW_BG = Color3.fromRGB(50, 40, 12),
	FX_PINK = Color3.fromRGB(255, 140, 220),
	TRACER_CYAN = Color3.fromRGB(0, 255, 230),
	EXPORT_BG = Color3.fromRGB(30, 20, 50),
	EXPORT_FG = Color3.fromRGB(180, 140, 255),
	PRESET_FALLBACK = Color3.fromRGB(120, 120, 130),

	WEAR_TIERS = {
		{ name = "Factory New", short = "FN", max = 0.07, min = 0.00, sample = 0.035 },
		{ name = "Minimal Wear", short = "MW", max = 0.15, min = 0.07, sample = 0.11 },
		{ name = "Field-Tested", short = "FT", max = 0.38, min = 0.15, sample = 0.26 },
		{ name = "Well-Worn", short = "WW", max = 0.45, min = 0.38, sample = 0.415 },
		{ name = "Battle-Scarred", short = "BS", max = 1.00, min = 0.45, sample = 0.70 },
	},
	RARITY_COLORS = {
		Stock = Color3.fromRGB(170, 170, 175),
		Blue = Color3.fromRGB(75, 105, 255),
		Purple = Color3.fromRGB(136, 71, 255),
		Pink = Color3.fromRGB(211, 44, 230),
		Red = Color3.fromRGB(235, 75, 75),
		Special = Color3.fromRGB(255, 215, 0),
		Yellow = Color3.fromRGB(255, 215, 0),
	},
	RARITY_RANK = { Stock = 0, Blue = 1, Purple = 2, Pink = 3, Red = 4, Special = 5, Yellow = 5 },
}

local function buildTheme(override)
	local theme = {}
	for k, v in pairs(DEFAULT_THEME) do
		theme[k] = v
	end
	if override ~= nil then
		assert(type(override) == "table", LIB .. ": options.Theme must be a table")
		for k, v in pairs(override) do
			if DEFAULT_THEME[k] == nil then
				warn(("[%s] unknown theme token '%s' ignored"):format(LIB, tostring(k)))
			elseif typeof(v) ~= typeof(DEFAULT_THEME[k]) then
				warn(("[%s] theme token '%s' must be a %s"):format(LIB, tostring(k), typeof(DEFAULT_THEME[k])))
			else
				theme[k] = v
			end
		end
	end
	return theme
end

--------------------------------------------------------------------------------
-- Default content lists (UI choices that the source defined in its workshop engine)
--------------------------------------------------------------------------------
Library.Defaults = {
	SkinGroups = { "ALL", "RIFLES", "PISTOLS", "SMG & HEAVY", "KNIVES", "GLOVES & WRAPS", "CHARMS", "ZEUS & NADES", "BADGES", "ACTIVE" },
	RarityFilters = { "ALL", "Special", "Red", "Pink", "Purple", "Blue", "Stock" },
	CaseFilters = { "ALL", "CASES", "PACKAGES", "CAPSULES" },
	Materials = {
		"Original", "Plastic", "SmoothPlastic", "Metal", "DiamondPlate", "CorrodedMetal", "Foil", "Neon", "ForceField",
		"Glass", "Ice", "Glacier", "Marble", "Granite", "Basalt", "CrackedLava", "Slate", "Concrete", "Fabric", "Wood", "Salt",
	},
	ColorFx = { "None", "Rainbow Cycle", "Chroma Wave", "Breathing", "Strobe Flash" },
	Palette = {
		Color3.fromRGB(0, 230, 118), Color3.fromRGB(0, 220, 255), Color3.fromRGB(0, 130, 255), Color3.fromRGB(90, 70, 255), Color3.fromRGB(180, 0, 255),
		Color3.fromRGB(255, 0, 140), Color3.fromRGB(255, 30, 80), Color3.fromRGB(255, 120, 0), Color3.fromRGB(255, 215, 0), Color3.fromRGB(70, 255, 0),
		Color3.fromRGB(255, 255, 255), Color3.fromRGB(190, 195, 205), Color3.fromRGB(120, 125, 135), Color3.fromRGB(60, 62, 70), Color3.fromRGB(15, 15, 20),
		Color3.fromRGB(150, 10, 25), Color3.fromRGB(110, 60, 30), Color3.fromRGB(232, 150, 130), Color3.fromRGB(20, 90, 60), Color3.fromRGB(40, 50, 120),
	},
	Presets = {
		{ name = "Gold Plated", Material = "Metal", Color = Color3.fromRGB(255, 200, 70), Reflectance = 0.40 },
		{ name = "Chrome", Material = "Metal", Color = Color3.fromRGB(225, 230, 240), Reflectance = 0.85 },
		{ name = "Rose Gold", Material = "Metal", Color = Color3.fromRGB(232, 150, 130), Reflectance = 0.45 },
		{ name = "Obsidian", Material = "SmoothPlastic", Color = Color3.fromRGB(12, 12, 16), Reflectance = 0.25 },
		{ name = "Blood Steel", Material = "Metal", Color = Color3.fromRGB(150, 10, 25), Reflectance = 0.30 },
		{ name = "Arctic Ice", Material = "Ice", Color = Color3.fromRGB(150, 220, 255), Reflectance = 0.15, Transparency = 0.10 },
		{ name = "Molten Core", Material = "CrackedLava", Color = Color3.fromRGB(255, 90, 10) },
		{ name = "Neon Tron", Material = "Neon", Color = Color3.fromRGB(0, 220, 255) },
		{ name = "Toxic Waste", Material = "Neon", Color = Color3.fromRGB(90, 255, 30) },
		{ name = "Candy Pop", Material = "SmoothPlastic", Color = Color3.fromRGB(255, 90, 175), Reflectance = 0.20 },
		{ name = "Ghost Glass", Material = "Glass", Color = Color3.fromRGB(200, 230, 255), Reflectance = 0.10, Transparency = 0.45 },
		{ name = "Amethyst Foil", Material = "Foil", Color = Color3.fromRGB(140, 60, 230), Reflectance = 0.30 },
		{ name = "Rainbow Chroma", Material = "SmoothPlastic", Color = Color3.fromRGB(255, 255, 255), Reflectance = 0.15, ColorFx = "Chroma Wave" },
		{ name = "Pulse Crimson", Material = "Neon", Color = Color3.fromRGB(255, 30, 80), ColorFx = "Breathing" },
	},
	AuraStyles = { "None", "Celestial Nebula", "Cyber Glitch", "Hellfire Flame", "Lightning Spark", "Toxic Radiance", "Golden Deity", "Frost Glaze", "Void Eclipse", "Rainbow Prism" },
	TracerEffects = { "None", "Laser Beam", "Plasma Bolt", "Lightning Arc", "Rainbow Streak", "Golden Bullet", "Void Ray", "Hellfire Tracer" },
	TracerColors = { -- ordered list; Rainbow Spectrum maps to white exactly like the source
		{ "Neon Cyan", Color3.fromRGB(0, 255, 230) },
		{ "Laser Red", Color3.fromRGB(255, 30, 40) },
		{ "Plasma Magenta", Color3.fromRGB(255, 0, 180) },
		{ "Golden Flash", Color3.fromRGB(255, 215, 0) },
		{ "Toxic Lime", Color3.fromRGB(80, 255, 20) },
		{ "Electric Blue", Color3.fromRGB(0, 130, 255) },
		{ "Rainbow Spectrum", Color3.fromRGB(255, 255, 255) },
		{ "Hyper White", Color3.fromRGB(255, 255, 255) },
	},
	WorkshopWeapons = {
		"AK-47", "M4A4", "M4A1-S", "AWP", "SSG 08", "AUG", "SG 553", "FAMAS", "Galil AR",
		"Glock-18", "USP-S", "Desert Eagle", "P250", "Five-SeveN", "Tec-9", "Dual Berettas", "R8 Revolver",
		"MAC-10", "MP9", "P90", "MP7", "UMP-45", "PP-Bizon", "Negev", "M249", "Nova", "XM1014", "MAG-7", "Sawed-Off",
		"Karambit", "Butterfly Knife", "M9 Bayonet", "LightSaber", "Skeleton Knife", "Classic Knife", "Survival Knife", "Bowie Knife", "Flip Knife", "Stiletto Knife", "Gut Knife",
	},
}

-- Optional helper: the grouping rules the source used to bucket weapons into sidebar groups.
local RIFLES = { ["AK-47"] = true, ["M4A4"] = true, ["M4A1-S"] = true, ["AWP"] = true, ["SSG 08"] = true, ["AUG"] = true, ["SG 553"] = true, ["FAMAS"] = true, ["Galil AR"] = true }
local PISTOLS = { ["Glock-18"] = true, ["USP-S"] = true, ["Desert Eagle"] = true, ["P250"] = true, ["Five-SeveN"] = true, ["Tec-9"] = true, ["Dual Berettas"] = true, ["R8 Revolver"] = true }
local SMG_HEAVY = { ["MAC-10"] = true, ["MP9"] = true, ["P90"] = true, ["Nova"] = true, ["XM1014"] = true, ["MAG-7"] = true, ["Sawed-Off"] = true, ["Negev"] = true }

function Library.ClassifyGroup(weaponName, itemType)
	if itemType == "Melee" then return "KNIVES" end
	if itemType == "Glove" then return "GLOVES & WRAPS" end
	if itemType == "Charm" then return "CHARMS" end
	if itemType == "Badge" then return "BADGES" end
	if itemType == "Grenade" or itemType == "Zeus x27" then return "ZEUS & NADES" end
	if RIFLES[weaponName] then return "RIFLES" end
	if PISTOLS[weaponName] then return "PISTOLS" end
	if SMG_HEAVY[weaponName] then return "SMG & HEAVY" end
	return "ALL"
end

--------------------------------------------------------------------------------
-- Small utilities
--------------------------------------------------------------------------------
local function cleanSkinName(skinName)
	if type(skinName) ~= "string" then
		return tostring(skinName or "")
	end
	return (string.gsub(skinName, "_PATTERN_%d+$", ""))
end

local function wearOf(theme, floatVal)
	local f = tonumber(floatVal) or 0
	for _, t in ipairs(theme.WEAR_TIERS) do
		if f <= t.max then
			return t.name, t.short
		end
	end
	return "Battle-Scarred", "BS"
end

local function rarityColorOf(theme, rarity)
	return theme.RARITY_COLORS[rarity] or theme.RARITY_COLORS.Stock
end

local function round(v, places)
	local m = 10 ^ (places or 6)
	return math.floor(v * m + 0.5) / m
end

local function trim(s)
	return (tostring(s or ""):match("^%s*(.-)%s*$"))
end

local function isPointerStart(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isPointerMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

--------------------------------------------------------------------------------
-- Maid: owns connections / instances / functions. Clean() is idempotent.
--------------------------------------------------------------------------------
local Maid = {}
Maid.__index = Maid

local function cleanupTask(item)
	local kind = typeof(item)
	if kind == "RBXScriptConnection" then
		item:Disconnect()
	elseif kind == "Instance" then
		item:Destroy()
	elseif kind == "function" then
		item()
	elseif kind == "thread" then
		pcall(task.cancel, item)
	elseif kind == "table" and type(item.Destroy) == "function" then
		item:Destroy()
	elseif kind == "table" and type(item.Disconnect) == "function" then
		item:Disconnect()
	end
end

function Maid.new()
	return setmetatable({ _tasks = {}, _dead = false }, Maid)
end

function Maid:Give(item)
	if self._dead then
		pcall(cleanupTask, item)
		return item
	end
	table.insert(self._tasks, item)
	return item
end

function Maid:Remove(item)
	for i = #self._tasks, 1, -1 do
		if self._tasks[i] == item then
			table.remove(self._tasks, i)
			break
		end
	end
	pcall(cleanupTask, item)
end

function Maid:Clean()
	local tasks = self._tasks
	self._tasks = {}
	for i = #tasks, 1, -1 do
		local ok, err = pcall(cleanupTask, tasks[i])
		if not ok then
			warn(("[%s] cleanup error: %s"):format(LIB, tostring(err)))
		end
	end
end

function Maid:Destroy()
	self._dead = true
	self:Clean()
end

--------------------------------------------------------------------------------
-- Signal: handlers run in their own thread inside pcall, after UI state is updated.
--------------------------------------------------------------------------------
local Signal = {}
Signal.__index = Signal

function Signal.new(name)
	return setmetatable({ _name = name, _handlers = {}, _dead = false }, Signal)
end

function Signal:Connect(fn)
	assert(type(fn) == "function", LIB .. ": Signal:Connect expects a function")
	local handler = { fn = fn, live = true }
	local connection = { Connected = true }
	if self._dead then
		connection.Connected = false
		function connection:Disconnect() end
		return connection
	end
	table.insert(self._handlers, handler)
	local owner = self
	function connection:Disconnect()
		if not handler.live then return end
		handler.live = false
		connection.Connected = false
		local list = owner._handlers
		for i = #list, 1, -1 do
			if list[i] == handler then
				table.remove(list, i)
				break
			end
		end
	end
	return connection
end

function Signal:Fire(...)
	if self._dead then return end
	local args = table.pack(...)
	local snapshot = table.clone(self._handlers)
	for _, handler in ipairs(snapshot) do
		task.spawn(function()
			if self._dead or not handler.live then return end
			local ok, err = pcall(handler.fn, table.unpack(args, 1, args.n))
			if not ok then
				warn(("[%s] error in handler for '%s': %s"):format(LIB, self._name, tostring(err)))
			end
		end)
	end
end

function Signal:Destroy()
	self._dead = true
	for _, h in ipairs(self._handlers) do
		h.live = false
	end
	self._handlers = {}
end

--------------------------------------------------------------------------------
-- UI primitives (same constructors and defaults as the source `UI` table)
--------------------------------------------------------------------------------
local function makeUI(C, maid)
	local UI = {}

	function UI.addCorner(p, r)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, r or 4)
		c.Parent = p
		return c
	end

	function UI.addStroke(p, col, thick, trans)
		local s = Instance.new("UIStroke")
		s.Color = col or C.BORDER
		s.Thickness = thick or 1
		s.Transparency = trans or 0
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = p
		return s
	end

	function UI.addGradient(p, topColor, btmColor, rot)
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new(topColor or Color3.fromRGB(36, 36, 42), btmColor or Color3.fromRGB(22, 22, 26))
		g.Rotation = rot or 90
		g.Parent = p
		return g
	end

	function UI.frame(parent, props)
		local f = Instance.new("Frame")
		f.BackgroundColor3 = props.Color or C.BG
		f.BackgroundTransparency = props.Trans or 0
		f.BorderSizePixel = 0
		f.Size = props.Size or UDim2.fromScale(1, 1)
		f.Position = props.Pos or UDim2.fromOffset(0, 0)
		f.ClipsDescendants = props.Clip or false
		f.ZIndex = props.Z or 1
		if props.Name then f.Name = props.Name end
		f.Parent = parent
		return f
	end

	function UI.label(parent, props)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Font = props.Font or C.FONT
		l.Text = props.Text or ""
		l.TextColor3 = props.TextColor or C.TEXT
		l.TextSize = props.TextSize or 11
		l.TextXAlignment = props.XAlign or Enum.TextXAlignment.Left
		l.TextYAlignment = props.YAlign or Enum.TextYAlignment.Center
		l.Size = props.Size or UDim2.fromScale(1, 1)
		l.Position = props.Pos or UDim2.fromOffset(0, 0)
		l.TextWrapped = props.Wrapped or false
		l.ZIndex = props.Z or 1
		if props.Name then l.Name = props.Name end
		l.Parent = parent
		return l
	end

	function UI.button(parent, props)
		local b = Instance.new("TextButton")
		b.BackgroundColor3 = props.Color or C.CARD
		b.BorderSizePixel = 0
		b.AutoButtonColor = false
		b.Font = props.Font or C.FONT
		b.Text = props.Text or ""
		b.TextColor3 = props.TextColor or C.TEXT
		b.TextSize = props.TextSize or 11
		b.Size = props.Size or UDim2.fromOffset(100, 26)
		b.Position = props.Pos or UDim2.fromOffset(0, 0)
		b.ZIndex = props.Z or 1
		if props.Name then b.Name = props.Name end
		UI.addCorner(b, props.Radius or 3)
		if props.BorderColor then UI.addStroke(b, props.BorderColor, 1) end
		b.Parent = parent
		return b
	end

	-- Click helper: connection is owned by the window maid.
	function UI.onClick(button, fn)
		return maid:Give(button.MouseButton1Click:Connect(fn))
	end

	--- Cycler row:  TITLE  [<]  value  [>]
	-- OnChanged fires when the arrows are pressed; Set / SetChoices are silent (like the source).
	function UI.cycler(parent, props)
		local tw = props.TitleWidth or 80
		local row = UI.frame(parent, { Color = C.CARD, Size = UDim2.new(1, 0, 0, 26) })
		UI.addStroke(row, C.BORDER, 1)
		UI.addCorner(row, 2)
		UI.label(row, { Text = props.Title or "", TextColor = C.TEXT_DIM, TextSize = 9, Size = UDim2.fromOffset(tw, 26), Pos = UDim2.fromOffset(6, 0) })
		local prevBtn = UI.button(row, { Text = "<", Color = C.CARD_ALT, BorderColor = C.BORDER, TextColor = C.TEXT_DIM, TextSize = 10, Size = UDim2.fromOffset(18, 18), Pos = UDim2.fromOffset(tw + 8, 4) })
		local valLbl = UI.label(row, { Text = props.Current or "None", TextColor = props.TextColor or C.TEXT, TextSize = 10, XAlign = Enum.TextXAlignment.Center, Size = UDim2.new(1, -(tw + 56), 1, 0), Pos = UDim2.fromOffset(tw + 28, 0) })
		local nextBtn = UI.button(row, { Text = ">", Color = C.CARD_ALT, BorderColor = C.BORDER, TextColor = C.TEXT_DIM, TextSize = 10, Size = UDim2.fromOffset(18, 18), Pos = UDim2.new(1, -24, 0, 4) })

		local choices = props.Choices or {}
		local idx = 1
		for i, c in ipairs(choices) do
			if c == props.Current then idx = i break end
		end

		local function step(newIdx)
			if #choices == 0 then return end
			idx = ((newIdx - 1) % #choices) + 1
			local sel = choices[idx]
			valLbl.Text = tostring(sel)
			if props.OnChanged then props.OnChanged(sel) end
		end
		UI.onClick(prevBtn, function() step(idx - 1) end)
		UI.onClick(nextBtn, function() step(idx + 1) end)

		return {
			Frame = row,
			Set = function(val)
				for i, c in ipairs(choices) do
					if c == val then
						idx = i
						valLbl.Text = tostring(val)
						break
					end
				end
			end,
			SetChoices = function(newChoices, defaultVal)
				choices = newChoices
				idx = 1
				if defaultVal then
					for i, c in ipairs(choices) do
						if c == defaultVal then idx = i break end
					end
				end
				valLbl.Text = tostring(choices[idx] or "None")
			end,
		}
	end

	--- Stepper row:  TITLE  [-]  value  [+]
	function UI.stepper(parent, props)
		local tw = props.TitleWidth or 80
		local fmt = props.Format or "%.2f"
		local row = UI.frame(parent, { Color = C.CARD, Size = UDim2.new(1, 0, 0, 26) })
		UI.addStroke(row, C.BORDER, 1)
		UI.addCorner(row, 2)
		UI.label(row, { Text = props.Title or "", TextColor = C.TEXT_DIM, TextSize = 9, Size = UDim2.fromOffset(tw, 26), Pos = UDim2.fromOffset(6, 0) })
		local subBtn = UI.button(row, { Text = "-", Color = C.CARD_ALT, BorderColor = C.BORDER, TextColor = C.TEXT_DIM, TextSize = 10, Size = UDim2.fromOffset(18, 18), Pos = UDim2.fromOffset(tw + 8, 4) })
		local valLbl = UI.label(row, { Text = string.format(fmt, props.Value or 0), TextColor = props.TextColor or C.TEXT, TextSize = 10, XAlign = Enum.TextXAlignment.Center, Size = UDim2.new(1, -(tw + 56), 1, 0), Pos = UDim2.fromOffset(tw + 28, 0) })
		local addBtn = UI.button(row, { Text = "+", Color = C.CARD_ALT, BorderColor = C.BORDER, TextColor = C.TEXT_DIM, TextSize = 10, Size = UDim2.fromOffset(18, 18), Pos = UDim2.new(1, -24, 0, 4) })

		local curVal = props.Value or 0
		local minVal = props.Min or 0
		local maxVal = props.Max or 100
		local stepSize = props.Step or 1

		local function setVal(v)
			curVal = round(math.clamp(v, minVal, maxVal)) -- round(): avoids 0.15000000000000002 style noise
			valLbl.Text = string.format(fmt, curVal)
			if props.OnChanged then props.OnChanged(curVal) end
		end
		UI.onClick(subBtn, function() setVal(curVal - stepSize) end)
		UI.onClick(addBtn, function() setVal(curVal + stepSize) end)

		return {
			Frame = row,
			Set = function(v) -- silent
				curVal = math.clamp(v or 0, minVal, maxVal)
				valLbl.Text = string.format(fmt, curVal)
			end,
		}
	end

	return UI
end

--------------------------------------------------------------------------------
-- Shared page helpers
--------------------------------------------------------------------------------
local function makeScroll(parent, p)
	local s = Instance.new("ScrollingFrame")
	if p.Color then
		s.BackgroundColor3 = p.Color
	else
		s.BackgroundTransparency = 1
	end
	s.BorderSizePixel = 0
	s.ScrollBarThickness = p.Thick or 3
	if p.BarColor then s.ScrollBarImageColor3 = p.BarColor end
	if p.Dir == "X" then
		s.ScrollingDirection = Enum.ScrollingDirection.X
		s.AutomaticCanvasSize = Enum.AutomaticSize.X
	else
		s.AutomaticCanvasSize = Enum.AutomaticSize.Y
	end
	s.CanvasSize = UDim2.new(0, 0, 0, 0)
	s.Size = p.Size
	s.Position = p.Pos
	s.Parent = parent
	return s
end

local function makeTextBox(parent, C, p)
	local t = Instance.new("TextBox")
	t.BackgroundColor3 = C.INPUT
	t.BorderSizePixel = 0
	t.Font = p.Font or C.FONT
	t.Text = p.Text or ""
	if p.Placeholder then
		t.PlaceholderText = p.Placeholder
		t.PlaceholderColor3 = C.TEXT_DIM
	end
	t.TextColor3 = p.TextColor or C.TEXT
	t.TextSize = p.TextSize or 11
	if p.KeepText then t.ClearTextOnFocus = false end
	t.Size = p.Size
	t.Position = p.Pos
	t.Parent = parent
	return t
end

local function addPaddingLeft(parent, px)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, px)
	pad.Parent = parent
	return pad
end

-- A child Maid that is destroyed together with the window (used for lists that get rebuilt).
local function subMaid(parentMaid)
	local m = Maid.new()
	parentMaid:Give(function() m:Destroy() end)
	return m
end

-- Source quirk #1: the source recoloured BorderColor3 (invisible, BorderSizePixel = 0) instead of the
-- UIStroke. Default = exact replica. FixSourceQuirks = true updates the UIStroke.
local function setBorder(window, button, color)
	if window.FixQuirks then
		local st = button:FindFirstChildOfClass("UIStroke")
		if st then st.Color = color end
	else
		button.BorderColor3 = color
	end
end

--------------------------------------------------------------------------------
-- SKINS page
--------------------------------------------------------------------------------
local function buildSkins(window, page, opts)
	local C, UI, maid = window.Theme, window.UI, window.Maid
	local newSignal = window._newSignal
	local fixQuirks = window.FixQuirks

	local Skins = {
		Page = page,
		OnSelect = newSignal("Skins.OnSelect"),                 -- (entry, inspectState)
		OnInspectChanged = newSignal("Skins.OnInspectChanged"), -- (inspectState)
		OnApply = newSignal("Skins.OnApply"),                   -- (payload)
		OnResetAll = newSignal("Skins.OnResetAll"),             -- ()
		OnInspectScene = newSignal("Skins.OnInspectScene"),     -- (inspectState)  "3D SCENE" button
		OnLiveApplyChanged = newSignal("Skins.OnLiveApplyChanged"), -- (boolean)
		OnMenuSyncChanged = newSignal("Skins.OnMenuSyncChanged"),   -- (boolean)
	}

	local groups = opts.Groups or Library.Defaults.SkinGroups
	local rarityFilters = opts.RarityFilters or Library.Defaults.RarityFilters
	local provider = opts.PreviewProvider
	local thumbResolver = opts.ThumbnailResolver
	local autoMark = opts.AutoMarkActive ~= false
	if provider ~= nil then assert(type(provider) == "function", LIB .. ": Skins.PreviewProvider must be a function") end
	if thumbResolver ~= nil then assert(type(thumbResolver) == "function", LIB .. ": Skins.ThumbnailResolver must be a function") end

	local S = {
		ActiveGroup = opts.InitialGroup or "RIFLES",
		ActiveWeapon = opts.InitialWeapon or "AK-47",
		ActiveRarity = "ALL",
		SearchQuery = "",
		Yaw = 0.55, Pitch = 0.22, Dist = 4, Center = Vector3.zero,
		Dragging = false, LastPos = nil, HoverViewport = false,
		AutoSpin = true, LiveApply = true, MenuSync = true,
		Float = 0.015, StatTrak = false, NameTag = "",
		CharmSkin = "", CharmPattern = 1,
		CharmPos = fixQuirks and "1" or 1, -- source quirk #2: number 1 never equals tostring(p)
		Selected = nil,
		Catalog = {}, ByWeapon = {}, WeaponsByGroup = {}, Charms = {},
		Overrides = { Weapons = {} },
		Cards = {},
		PreviewModel = nil,
		CharmCycleIndex = 0,
	}
	local groupBtns, rarityBtns, charmPosBtns = {}, {}, {}
	local gridMaid = subMaid(maid)
	local stripMaid = subMaid(maid)

	------------------------------------------------------------------ layout
	local left = UI.frame(page, { Color = C.SIDE, Size = UDim2.new(0, 155, 1, 0), Pos = UDim2.fromOffset(0, 0) })
	UI.frame(left, { Color = C.BORDER, Size = UDim2.new(0, 1, 1, 0), Pos = UDim2.new(1, -1, 0, 0) })
	UI.label(left, { Text = "WEAPONS & ITEMS", TextColor = C.TEXT_DIM, TextSize = 10, Size = UDim2.new(1, -12, 0, 24), Pos = UDim2.fromOffset(8, 4) })
	local wScroll = makeScroll(left, { Thick = 3, Size = UDim2.new(1, -10, 1, -94), Pos = UDim2.fromOffset(5, 28) })
	local wl = Instance.new("UIListLayout")
	wl.Padding = UDim.new(0, 3)
	wl.Parent = wScroll

	local sFoot = UI.frame(left, { Color = C.CARD, Size = UDim2.new(1, -10, 0, 58), Pos = UDim2.new(0, 5, 1, -62) })
	UI.addStroke(sFoot, C.BORDER, 1)
	UI.addCorner(sFoot, 2)
	local liveBtn = UI.button(sFoot, { Text = "LIVE APPLY: ON", Color = C.ACCENT_DIM, BorderColor = C.ACCENT, TextColor = C.ACCENT, TextSize = 9, Size = UDim2.new(1, -6, 0, 24), Pos = UDim2.fromOffset(3, 3) })
	local syncBtn = UI.button(sFoot, { Text = "MENU INV SYNC: ON", Color = C.ACCENT_DIM, BorderColor = C.ACCENT, TextColor = C.ACCENT, TextSize = 9, Size = UDim2.new(1, -6, 0, 24), Pos = UDim2.fromOffset(3, 29) })

	local center = UI.frame(page, { Color = C.BG, Size = UDim2.new(0, 395, 1, 0), Pos = UDim2.fromOffset(155, 0) })
	UI.frame(center, { Color = C.BORDER, Size = UDim2.new(0, 1, 1, 0), Pos = UDim2.new(1, -1, 0, 0) })

	local topBar = UI.frame(center, { Color = C.SIDE, Size = UDim2.new(1, 0, 0, 68), Pos = UDim2.fromOffset(0, 0) })
	UI.frame(topBar, { Color = C.BORDER, Size = UDim2.new(1, 0, 0, 1), Pos = UDim2.new(0, 0, 1, -1) })
	local searchBox = makeTextBox(topBar, C, { Placeholder = "Search skin, weapon, collection...", KeepText = true, Size = UDim2.new(1, -16, 0, 26), Pos = UDim2.fromOffset(8, 6) })
	UI.addStroke(searchBox, C.BORDER_HI, 1)
	UI.addCorner(searchBox, 2)
	addPaddingLeft(searchBox, 6)

	local catBar = UI.frame(topBar, { Trans = 1, Size = UDim2.new(1, -16, 0, 24), Pos = UDim2.fromOffset(8, 36) })
	local ctl = Instance.new("UIListLayout")
	ctl.FillDirection = Enum.FillDirection.Horizontal
	ctl.Padding = UDim.new(0, 4)
	ctl.Parent = catBar

	local wStrip = makeScroll(center, { Color = C.SIDE, Thick = 2, Dir = "X", Size = UDim2.new(1, -16, 0, 30), Pos = UDim2.fromOffset(8, 72) })
	UI.addStroke(wStrip, C.BORDER, 1)
	local wsl = Instance.new("UIListLayout")
	wsl.FillDirection = Enum.FillDirection.Horizontal
	wsl.VerticalAlignment = Enum.VerticalAlignment.Center
	wsl.Padding = UDim.new(0, 4)
	wsl.Parent = wStrip
	local wsp = Instance.new("UIPadding")
	wsp.PaddingLeft = UDim.new(0, 4)
	wsp.PaddingRight = UDim.new(0, 4)
	wsp.Parent = wStrip

	local grid = makeScroll(center, { Color = C.INPUT, Thick = 4, BarColor = C.ACCENT, Size = UDim2.new(1, -16, 1, -112), Pos = UDim2.fromOffset(8, 106) })
	UI.addStroke(grid, C.BORDER, 1)
	local gl = Instance.new("UIGridLayout")
	gl.CellPadding = UDim2.fromOffset(6, 6)
	gl.CellSize = UDim2.fromOffset(118, 128)
	gl.SortOrder = Enum.SortOrder.LayoutOrder
	gl.Parent = grid
	local gp = Instance.new("UIPadding")
	gp.PaddingLeft = UDim.new(0, 6)
	gp.PaddingRight = UDim.new(0, 6)
	gp.PaddingTop = UDim.new(0, 6)
	gp.Parent = grid

	local right = UI.frame(page, { Color = C.BG, Size = UDim2.new(1, -550, 1, 0), Pos = UDim2.fromOffset(550, 0) })
	local vpBox = UI.frame(right, { Name = "InspectViewportBox", Color = C.SIDE, Size = UDim2.new(1, -16, 0, 210), Pos = UDim2.fromOffset(8, 8), Clip = true })
	UI.addStroke(vpBox, C.BORDER_HI, 1)
	UI.addCorner(vpBox, 2)

	local vpf = Instance.new("ViewportFrame")
	vpf.BackgroundTransparency = 1
	vpf.BorderSizePixel = 0
	vpf.Size = UDim2.fromScale(1, 1)
	vpf.Parent = vpBox
	vpf.Ambient = Color3.fromRGB(180, 180, 195)
	vpf.LightColor = Color3.fromRGB(255, 255, 255)
	vpf.LightDirection = Vector3.new(-1, -1, -1)
	local world = Instance.new("WorldModel")
	world.Parent = vpf
	local cam = Instance.new("Camera")
	cam.FieldOfView = 38
	cam.Parent = vpf
	vpf.CurrentCamera = cam

	local fallbackImg = Instance.new("ImageLabel")
	fallbackImg.BackgroundTransparency = 1
	fallbackImg.ScaleType = Enum.ScaleType.Fit
	fallbackImg.Size = UDim2.fromOffset(48, 48)
	fallbackImg.Position = UDim2.new(1, -54, 1, -54)
	fallbackImg.Visible = false
	fallbackImg.Parent = vpBox

	local previewTitle = UI.label(vpBox, { Text = "", TextColor = C.TEXT, TextSize = 11, Size = UDim2.new(1, -64, 0, 16), Pos = UDim2.new(0, 8, 1, -34), Z = 5 })
	local previewSub = UI.label(vpBox, { Text = "", TextColor = C.TEXT_DIM, TextSize = 9, Size = UDim2.new(1, -64, 0, 14), Pos = UDim2.new(0, 8, 1, -18), Z = 5 })
	local previewEmpty = UI.label(vpBox, { Text = "3D PREVIEW UNAVAILABLE FOR THIS ITEM", TextColor = C.TEXT_DIM, TextSize = 10, XAlign = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), Z = 2 })
	previewEmpty.Visible = false

	local spinBtn = UI.button(vpBox, { Text = "SPIN: ON", Color = C.CARD_ALT, BorderColor = C.ACCENT, TextColor = C.ACCENT, TextSize = 9, Size = UDim2.fromOffset(58, 18), Pos = UDim2.new(1, -64, 0, 6), Z = 5 })
	local sceneBtn = UI.button(vpBox, { Text = "3D SCENE", Color = C.CARD_ALT, BorderColor = C.GOLD, TextColor = C.GOLD, TextSize = 9, Size = UDim2.fromOffset(60, 18), Pos = UDim2.fromOffset(6, 6), Z = 5 })

	local cScroll = makeScroll(right, { Thick = 3, Size = UDim2.new(1, -16, 1, -276), Pos = UDim2.fromOffset(8, 224) })
	local cl = Instance.new("UIListLayout")
	cl.Padding = UDim.new(0, 6)
	cl.Parent = cScroll

	-- float block
	local wBlk = UI.frame(cScroll, { Color = C.CARD, Size = UDim2.new(1, -4, 0, 68) })
	UI.addStroke(wBlk, C.BORDER, 1)
	UI.addCorner(wBlk, 2)
	local floatHeader = UI.label(wBlk, { Text = "FLOAT: 0.0150 (FN)", TextColor = C.ACCENT, TextSize = 10, Size = UDim2.new(1, -12, 0, 16), Pos = UDim2.fromOffset(6, 4) })
	local floatBg = UI.frame(wBlk, { Color = C.INPUT, Size = UDim2.new(1, -12, 0, 12), Pos = UDim2.fromOffset(6, 22) })
	UI.addStroke(floatBg, C.BORDER_HI, 1)
	local floatFill = UI.frame(floatBg, { Color = C.ACCENT, Size = UDim2.fromScale(0.015, 1) })
	local wearRow = UI.frame(wBlk, { Trans = 1, Size = UDim2.new(1, -12, 0, 22), Pos = UDim2.fromOffset(6, 40) })
	local wbl = Instance.new("UIListLayout")
	wbl.FillDirection = Enum.FillDirection.Horizontal
	wbl.Padding = UDim.new(0, 4)
	wbl.Parent = wearRow

	-- stattrak / name tag block
	local mBlk = UI.frame(cScroll, { Color = C.CARD, Size = UDim2.new(1, -4, 0, 64) })
	UI.addStroke(mBlk, C.BORDER, 1)
	UI.addCorner(mBlk, 2)
	local killTrakBtn = UI.button(mBlk, { Text = "KILLTRAK: OFF", Color = C.CARD_ALT, BorderColor = C.BORDER_HI, TextColor = C.TEXT_DIM, TextSize = 10, Size = UDim2.fromOffset(118, 24), Pos = UDim2.fromOffset(6, 6) })
	local killsInput = makeTextBox(mBlk, C, { Text = "1337", TextColor = C.GOLD, Size = UDim2.new(1, -134, 0, 24), Pos = UDim2.fromOffset(128, 6) })
	UI.addStroke(killsInput, C.BORDER, 1)
	UI.addCorner(killsInput, 2)
	local nameTagInput = makeTextBox(mBlk, C, { Placeholder = "Custom NameTag (optional)...", KeepText = true, Size = UDim2.new(1, -12, 0, 24), Pos = UDim2.fromOffset(6, 34) })
	UI.addStroke(nameTagInput, C.BORDER, 1)
	UI.addCorner(nameTagInput, 2)
	addPaddingLeft(nameTagInput, 6)

	-- charm block
	local chBlk = UI.frame(cScroll, { Color = C.CARD, Size = UDim2.new(1, -4, 0, 66) })
	UI.addStroke(chBlk, C.BORDER, 1)
	UI.addCorner(chBlk, 2)
	local charmLabel = UI.label(chBlk, { Text = "CHARM: NONE", TextColor = C.TEXT_DIM, TextSize = 10, Size = UDim2.new(1, -12, 0, 16), Pos = UDim2.fromOffset(6, 4) })
	local charmCycleBtn = UI.button(chBlk, { Text = "NEXT CHARM", Color = C.CARD_ALT, BorderColor = C.BORDER_HI, TextColor = C.TEXT, TextSize = 10, Size = UDim2.fromOffset(118, 22), Pos = UDim2.fromOffset(6, 22) })
	local charmClearBtn = UI.button(chBlk, { Text = "CLEAR", Color = C.CARD_ALT, BorderColor = C.BORDER, TextColor = C.TEXT_DIM, TextSize = 10, Size = UDim2.fromOffset(58, 22), Pos = UDim2.fromOffset(128, 22) })
	local charmPatBtn = UI.button(chBlk, { Text = "PAT #1", Color = C.CARD_ALT, BorderColor = C.BORDER, TextColor = C.GOLD, TextSize = 10, Size = UDim2.new(1, -196, 0, 22), Pos = UDim2.fromOffset(190, 22) })
	UI.label(chBlk, { Text = "Attach Slot:", TextColor = C.TEXT_DIM, TextSize = 9, Size = UDim2.fromOffset(78, 16), Pos = UDim2.fromOffset(6, 47) })
	for p = 1, 4 do
		charmPosBtns[p] = UI.button(chBlk, {
			Text = tostring(p),
			Color = p == 1 and C.ACCENT_DIM or C.CARD_ALT,
			BorderColor = p == 1 and C.ACCENT or C.BORDER,
			TextColor = p == 1 and C.ACCENT or C.TEXT_DIM,
			TextSize = 9,
			Size = UDim2.fromOffset(38, 16),
			Pos = UDim2.fromOffset(88 + (p - 1) * 42, 47),
		})
	end

	local actRow = UI.frame(right, { Trans = 1, Size = UDim2.new(1, -16, 0, 34), Pos = UDim2.new(0, 8, 1, -42) })
	local applyBtn = UI.button(actRow, { Text = "APPLY & EQUIP SKIN", Color = C.ACCENT_DIM, BorderColor = C.ACCENT, TextColor = C.ACCENT, TextSize = 11, Size = UDim2.new(0.66, -4, 1, 0), Pos = UDim2.fromOffset(0, 0) })
	local resetAllBtn = UI.button(actRow, { Text = "RESET ALL", Color = C.CARD_ALT, BorderColor = C.RED, TextColor = C.RED, TextSize = 10, Size = UDim2.new(0.34, -4, 1, 0), Pos = UDim2.new(0.66, 4, 0, 0) })

	Skins.ViewportFrame, Skins.World, Skins.Camera = vpf, world, cam
	Skins.SearchBox, Skins.Grid = searchBox, grid

	------------------------------------------------------------------ helpers
	local function resolveThumb(entry, floatVal, pattern)
		if not entry then return "" end
		if thumbResolver then
			local ok, res = pcall(thumbResolver, entry, floatVal, pattern)
			if ok and type(res) == "string" and res ~= "" then return res end
		end
		if entry.type == "Charm" and type(entry.charmImages) == "table" and #entry.charmImages > 0 then
			local idx = math.clamp(tonumber(pattern) or 1, 1, #entry.charmImages)
			local img = entry.charmImages[idx] or entry.charmImages[1]
			if img and img.assetId then return img.assetId end
		end
		if type(entry.wearImages) == "table" and #entry.wearImages > 0 then
			local target = wearOf(C, floatVal or 0.05)
			for _, w in ipairs(entry.wearImages) do
				if w.wear == target and w.assetId then return w.assetId end
			end
			if entry.wearImages[1] and entry.wearImages[1].assetId then
				return entry.wearImages[1].assetId
			end
		end
		return entry.imageAssetId or ""
	end

	local function killsValue()
		return tonumber(killsInput.Text) or 1337
	end

	local function charmPayload(entry)
		if S.CharmSkin ~= "" and entry and entry.type == "Weapon" then
			return { Skin = S.CharmSkin, Pattern = S.CharmPattern, Position = S.CharmPos }
		end
		return false
	end

	local function snapshot()
		local e = S.Selected
		return {
			Entry = e,
			Float = S.Float,
			Wear = (wearOf(C, S.Float)),
			StatTrak = S.StatTrak,
			Kills = killsValue(),
			NameTag = S.NameTag,
			Charm = charmPayload(e),
			CharmSkin = S.CharmSkin,
			CharmPattern = S.CharmPattern,
			CharmSlot = S.CharmPos,
		}
	end

	local function isOverrideActive(entry)
		if not entry then return false end
		local o = S.Overrides
		if entry.type == "Melee" and o.Knife then
			return o.Knife.weapon == entry.weapon and o.Knife.skin == entry.skin
		elseif entry.type == "Glove" and o.Glove then
			return o.Glove.weapon == entry.weapon and o.Glove.skin == entry.skin
		elseif entry.type == "Badge" and o.Badge then
			return o.Badge.skin == entry.skin
		end
		local ov = o.Weapons[entry.weapon]
		return ov ~= nil and ov.skin == entry.skin
	end

	local function refreshCards()
		for _, ref in ipairs(S.Cards) do
			if ref.card and ref.card.Parent then
				local active = isOverrideActive(ref.entry)
				local selected = (S.Selected == ref.entry)
				ref.pill.Visible = active
				ref.card.BackgroundColor3 = active and C.ACTIVE_CARD_BG or (selected and C.CARD_ALT or C.CARD)
				if ref.stroke then
					ref.stroke.Color = active and C.ACTIVE_GREEN or (selected and C.TEXT or C.BORDER)
					ref.stroke.Thickness = (active or selected) and 2 or 1
				end
			end
		end
	end

	local function refreshCustomizer()
		local e = S.Selected
		local fMin = (e and e.floatRange and e.floatRange.min) or 0
		local fMax = (e and e.floatRange and e.floatRange.max) or 1
		S.Float = math.clamp(S.Float, fMin, fMax)
		local _, wShort = wearOf(C, S.Float)
		floatHeader.Text = ("FLOAT: %.4f (%s) [%.2f-%.2f]"):format(S.Float, wShort, fMin, fMax)
		floatFill.Size = UDim2.fromScale(math.clamp(S.Float, 0.01, 1), 1)
		killTrakBtn.Text = S.StatTrak and "KILLTRAK: ON" or "KILLTRAK: OFF"
		killTrakBtn.BackgroundColor3 = S.StatTrak and C.ACCENT_DIM or C.CARD_ALT
		killTrakBtn.TextColor3 = S.StatTrak and C.GOLD or C.TEXT_DIM
		if S.CharmSkin ~= "" then
			charmLabel.Text = ("CHARM: %s (Pat #%d · Slot %s)"):format(S.CharmSkin, S.CharmPattern, tostring(S.CharmPos))
			charmLabel.TextColor3 = C.GOLD
		else
			charmLabel.Text = "CHARM: NONE (Select Charm or Cycle)"
			charmLabel.TextColor3 = C.TEXT_DIM
		end
		charmPatBtn.Text = ("PAT #%d"):format(S.CharmPattern)
		for p = 1, 4 do
			local on = (tostring(S.CharmPos) == tostring(p)) and fixQuirks or (S.CharmPos == tostring(p))
			charmPosBtns[p].BackgroundColor3 = on and C.ACCENT_DIM or C.CARD_ALT
			charmPosBtns[p].TextColor3 = on and C.ACCENT or C.TEXT_DIM
		end
		if e and e.type == "Charm" then applyBtn.Text = "EQUIP CHARM FOR ATTACH"
		elseif e and e.type == "Glove" then applyBtn.Text = "APPLY GLOVES / WRAPS LIVE"
		elseif e and e.type == "Melee" then applyBtn.Text = "APPLY KNIFE & ANIM LIVE"
		elseif e and e.type == "Badge" then applyBtn.Text = "EQUIP BADGE LIVE"
		else applyBtn.Text = "APPLY & EQUIP SKIN LIVE" end
	end

	------------------------------------------------------------------ 3D preview
	local function clearPreview()
		if S.PreviewModel then
			pcall(function() S.PreviewModel:Destroy() end)
			S.PreviewModel = nil
		end
		for _, ch in ipairs(world:GetChildren()) do
			pcall(function() ch:Destroy() end)
		end
	end

	local function loadPreviewModel(built, titleText, subText, titleCol, thumbAsset, defaultYaw)
		clearPreview()
		previewTitle.Text = titleText or ""
		previewTitle.TextColor3 = titleCol or C.TEXT
		previewSub.Text = subText or ""

		if built then
			if built:IsA("BasePart") then
				built.Anchored = true
				built.CanCollide = false
			end
			for _, d in ipairs(built:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Anchored = true
					d.CanCollide = false
				end
			end
			built.Parent = world
			S.PreviewModel = built
			local okBB, cf, sz
			if built:IsA("Model") then
				okBB, cf, sz = pcall(function() return built:GetBoundingBox() end)
			elseif built:IsA("BasePart") then
				okBB, cf, sz = true, built.CFrame, built.Size
			end
			if okBB and sz then
				local maxDim = math.max(sz.X, sz.Y, sz.Z, 0.25)
				if built:IsA("Model") then
					pcall(function() built:PivotTo(built:GetPivot() - cf.Position) end)
					local ok2, cf2, sz2 = pcall(function() return built:GetBoundingBox() end)
					S.Center = ok2 and cf2.Position or Vector3.zero
					if ok2 then maxDim = math.max(sz2.X, sz2.Y, sz2.Z, 0.25) end
				else
					built.Position = Vector3.zero
					S.Center = Vector3.zero
				end
				S.Dist = math.clamp(maxDim * 1.48, 0.9, 10)
				S.Yaw = defaultYaw or 1.45
				S.Pitch = 0.2
			end
		end

		local hasThumb = thumbAsset ~= nil and thumbAsset ~= ""
		previewEmpty.Visible = (not built) and not hasThumb
		if hasThumb then
			fallbackImg.Image = thumbAsset
			if built then
				fallbackImg.Size = UDim2.fromOffset(48, 48)
				fallbackImg.Position = UDim2.new(1, -54, 1, -54)
			else
				fallbackImg.Size = UDim2.fromOffset(150, 150)
				fallbackImg.Position = UDim2.new(0.5, -75, 0.5, -85)
			end
			fallbackImg.Visible = true
		else
			fallbackImg.Visible = false
		end
	end

	local function loadPreviewEntry(entry, floatVal, stVal, ntVal, charmTbl)
		if not entry then return end
		local wName = wearOf(C, floatVal)
		local built
		if provider then
			local ok, mdl = pcall(provider, entry, {
				Float = floatVal, StatTrak = stVal, NameTag = ntVal, Charm = charmTbl, CharmPattern = S.CharmPattern,
			})
			if ok then
				if typeof(mdl) == "Instance" then built = mdl end
			else
				warn(("[%s] Skins.PreviewProvider error: %s"):format(LIB, tostring(mdl)))
			end
		end
		local yaw = (entry.type == "Glove" or entry.type == "Charm") and 0.35 or 1.45
		loadPreviewModel(
			built,
			("%s | %s"):format(entry.weapon, entry.displaySkin),
			("%s · %s (%.4f) · %s"):format(entry.rarity, wName, floatVal, entry.type),
			rarityColorOf(C, entry.rarity),
			resolveThumb(entry, floatVal, S.CharmPattern),
			yaw
		)
	end

	local function selectEntry(entry)
		S.Selected = entry
		if entry and entry.floatRange then
			local fMin, fMax = entry.floatRange.min or 0, entry.floatRange.max or 1
			if S.Float < fMin or S.Float > fMax then
				S.Float = math.clamp(fMin + 0.015, fMin, fMax)
			end
		end
		if entry and entry.type == "Charm" then
			S.CharmSkin = entry.skin
			local maxPat = (entry.charmImages and #entry.charmImages > 0) and #entry.charmImages or 1
			S.CharmPattern = math.clamp(S.CharmPattern, 1, maxPat)
		end
		refreshCustomizer()
		refreshCards()
		loadPreviewEntry(entry, S.Float, S.StatTrak and killsValue() or false, S.NameTag, charmPayload(entry))
	end

	------------------------------------------------------------------ strip + grid
	local rebuildGrid -- forward

	local function styleToggle(btn, on)
		btn.BackgroundColor3 = on and C.ACCENT_DIM or C.CARD_ALT
		btn.TextColor3 = on and C.ACCENT or C.TEXT_DIM
	end

	local function rebuildWeaponStrip()
		stripMaid:Clean()
		for _, ch in ipairs(wStrip:GetChildren()) do
			if ch:IsA("TextButton") then ch:Destroy() end
		end
		local weapons = S.WeaponsByGroup[S.ActiveGroup] or {}
		local allOn = (S.ActiveWeapon == "ALL")
		local allB = UI.button(wStrip, {
			Text = "ALL",
			Color = allOn and C.ACCENT_DIM or C.CARD,
			BorderColor = allOn and C.ACCENT or C.BORDER,
			TextColor = allOn and C.ACCENT or C.TEXT_DIM,
			TextSize = 10,
			Size = UDim2.fromOffset(42, 22),
		})
		stripMaid:Give(allB.MouseButton1Click:Connect(function()
			S.ActiveWeapon = "ALL"
			rebuildWeaponStrip()
			rebuildGrid()
		end))
		for _, wName in ipairs(weapons) do
			local on = (S.ActiveWeapon == wName)
			local b = UI.button(wStrip, {
				Text = wName,
				Color = on and C.ACCENT_DIM or C.CARD,
				BorderColor = on and C.ACCENT or C.BORDER,
				TextColor = on and C.ACCENT or C.TEXT,
				TextSize = 10,
				Size = UDim2.fromOffset(math.max(54, #wName * 7 + 14), 22),
			})
			stripMaid:Give(b.MouseButton1Click:Connect(function()
				S.ActiveWeapon = wName
				rebuildWeaponStrip()
				rebuildGrid()
			end))
		end
	end

	local function refreshActive()
		if S.ActiveGroup == "ACTIVE" then rebuildGrid() else refreshCards() end
	end

	function rebuildGrid()
		gridMaid:Clean()
		for _, ch in ipairs(grid:GetChildren()) do
			if ch:IsA("Frame") or ch:IsA("TextButton") then ch:Destroy() end
		end
		S.Cards = {}
		local q = string.lower(S.SearchQuery or "")
		local source = {}
		if S.ActiveGroup == "ACTIVE" then
			local o = S.Overrides
			if o.Knife then table.insert(source, o.Knife) end
			if o.Glove then table.insert(source, o.Glove) end
			if o.Badge then table.insert(source, o.Badge) end
			local names = {}
			for wName in pairs(o.Weapons) do table.insert(names, wName) end
			table.sort(names) -- deterministic order (the source iterated pairs())
			for _, wName in ipairs(names) do table.insert(source, o.Weapons[wName]) end
		elseif S.ActiveWeapon ~= "ALL" and S.ByWeapon[S.ActiveWeapon] then
			source = S.ByWeapon[S.ActiveWeapon]
		else
			source = S.Catalog
		end

		local shown = 0
		for _, entry in ipairs(source) do
			local mGrp = (S.ActiveGroup == "ALL" or S.ActiveGroup == "ACTIVE" or entry.group == S.ActiveGroup)
			local mRar = (S.ActiveRarity == "ALL" or entry.rarity == S.ActiveRarity)
			local mQ = (q == "" or string.find(string.lower(entry.weapon .. " " .. entry.displaySkin), q, 1, true) ~= nil)
			if mGrp and mRar and mQ then
				shown += 1
				if shown > 220 and q == "" and S.ActiveWeapon == "ALL" then break end
				local rCol = rarityColorOf(C, entry.rarity)
				local card = UI.button(grid, { Text = "", Color = C.CARD, BorderColor = C.BORDER, Size = UDim2.fromOffset(118, 128) })
				card.LayoutOrder = shown
				UI.frame(card, { Color = rCol, Size = UDim2.new(1, 0, 0, 3), Z = 2 })
				local img = Instance.new("ImageLabel")
				img.BackgroundTransparency = 1
				img.ScaleType = Enum.ScaleType.Fit
				img.Image = resolveThumb(entry, 0.05, 1)
				img.Size = UDim2.new(1, -12, 0, 68)
				img.Position = UDim2.fromOffset(6, 8)
				img.Parent = card
				if entry.rarity == "Special" then
					UI.label(card, { Text = "★", TextColor = C.GOLD, TextSize = 11, Size = UDim2.fromOffset(18, 14), Pos = UDim2.fromOffset(4, 4), Z = 3 })
				end
				local pill = UI.frame(card, { Color = C.ACTIVE_GREEN, Size = UDim2.fromOffset(46, 14), Pos = UDim2.new(1, -50, 0, 6), Z = 4 })
				UI.addCorner(pill, 3)
				UI.label(pill, { Text = "ACTIVE", TextColor = C.WHITE, TextSize = 8, XAlign = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), Z = 5 })
				pill.Visible = false
				UI.label(card, { Text = entry.weapon, TextColor = C.TEXT_DIM, TextSize = 9, Size = UDim2.new(1, -10, 0, 14), Pos = UDim2.fromOffset(5, 80) })
				UI.label(card, { Text = entry.displaySkin, TextColor = rCol, TextSize = 10, Size = UDim2.new(1, -10, 0, 26), Pos = UDim2.fromOffset(5, 95), Wrapped = true })
				table.insert(S.Cards, { entry = entry, card = card, stroke = card:FindFirstChildOfClass("UIStroke"), pill = pill })
				gridMaid:Give(card.MouseButton1Click:Connect(function()
					selectEntry(entry)
					Skins.OnSelect:Fire(entry, snapshot())
				end))
			end
		end
		refreshCards()
	end

	------------------------------------------------------------------ static controls
	local function updateGroupStyles()
		for grp, btn in pairs(groupBtns) do
			local on = (grp == S.ActiveGroup)
			btn.BackgroundColor3 = on and C.ACCENT_DIM or C.CARD
			btn.TextColor3 = on and C.ACCENT or C.TEXT
			local st = btn:FindFirstChildOfClass("UIStroke")
			if st then st.Color = on and C.ACCENT or C.BORDER end
		end
	end

	for _, grp in ipairs(groups) do
		local b = UI.button(wScroll, { Text = grp, Color = C.CARD, BorderColor = C.BORDER, TextColor = C.TEXT, TextSize = 10, Size = UDim2.new(1, -4, 0, 26) })
		groupBtns[grp] = b
		UI.onClick(b, function()
			S.ActiveGroup = grp
			local list = S.WeaponsByGroup[grp]
			S.ActiveWeapon = (list and #list > 0 and grp ~= "ALL") and list[1] or "ALL"
			updateGroupStyles()
			rebuildWeaponStrip()
			rebuildGrid()
		end)
	end
	updateGroupStyles()

	local function updateRarityStyles()
		for rar, btn in pairs(rarityBtns) do
			local on = (rar == S.ActiveRarity)
			local col = (rar == "ALL") and C.ACCENT or rarityColorOf(C, rar)
			btn.BackgroundColor3 = on and C.CARD_ALT or C.INPUT
			btn.TextColor3 = on and col or C.TEXT_DIM
			local st = btn:FindFirstChildOfClass("UIStroke")
			if st then st.Color = on and col or C.BORDER end
		end
	end

	for _, rar in ipairs(rarityFilters) do
		local lbl = rar == "ALL" and "ALL" or (rar == "Special" and "GOLD" or rar:upper():sub(1, 4))
		local b = UI.button(catBar, { Text = lbl, Color = C.INPUT, BorderColor = C.BORDER, TextColor = C.TEXT_DIM, TextSize = 9, Size = UDim2.fromOffset(48, 22) })
		rarityBtns[rar] = b
		UI.onClick(b, function()
			S.ActiveRarity = rar
			updateRarityStyles()
			rebuildGrid()
		end)
	end
	updateRarityStyles()

	for _, tier in ipairs(C.WEAR_TIERS) do
		local wb = UI.button(wearRow, { Text = tier.short, Color = C.CARD_ALT, BorderColor = C.BORDER, TextColor = C.TEXT, TextSize = 10, Size = UDim2.fromOffset(44, 20) })
		UI.onClick(wb, function()
			local e = S.Selected
			local fMin = (e and e.floatRange and e.floatRange.min) or 0
			local fMax = (e and e.floatRange and e.floatRange.max) or 1
			S.Float = math.clamp(tier.sample, fMin, fMax)
			selectEntry(e)
			Skins.OnInspectChanged:Fire(snapshot())
		end)
	end

	-- float bar drag (owned by this control only; never moves the window)
	local draggingFloat = false
	local function updateFloatFromX(absX)
		local rel = math.clamp((absX - floatBg.AbsolutePosition.X) / math.max(floatBg.AbsoluteSize.X, 1), 0, 1)
		local e = S.Selected
		local fMin, fMax = (e and e.floatRange and e.floatRange.min) or 0, (e and e.floatRange and e.floatRange.max) or 1
		S.Float = fMin + (fMax - fMin) * rel
		refreshCustomizer()
	end
	maid:Give(floatBg.InputBegan:Connect(function(inp)
		if isPointerStart(inp) then
			draggingFloat = true
			updateFloatFromX(inp.Position.X)
			local conn
			conn = inp.Changed:Connect(function()
				if inp.UserInputState == Enum.UserInputState.End then
					draggingFloat = false
					maid:Remove(conn)
					selectEntry(S.Selected)
					Skins.OnInspectChanged:Fire(snapshot())
				end
			end)
			maid:Give(conn)
		end
	end))
	window:_addMoveHandler(function(inp)
		if draggingFloat and isPointerMove(inp) then updateFloatFromX(inp.Position.X) end
	end)

	-- 3D orbit
	maid:Give(vpBox.InputBegan:Connect(function(inp)
		if isPointerStart(inp) then
			S.Dragging = true
			S.LastPos = inp.Position
			local conn
			conn = inp.Changed:Connect(function()
				if inp.UserInputState == Enum.UserInputState.End then
					S.Dragging = false
					maid:Remove(conn)
				end
			end)
			maid:Give(conn)
		end
	end))
	maid:Give(vpBox.MouseEnter:Connect(function() S.HoverViewport = true end))
	maid:Give(vpBox.MouseLeave:Connect(function() S.HoverViewport = false end))
	window:_addMoveHandler(function(inp)
		if S.Dragging and S.LastPos and isPointerMove(inp) then
			local d = inp.Position - S.LastPos
			S.LastPos = inp.Position
			S.Yaw -= d.X * 0.012
			S.Pitch = math.clamp(S.Pitch + d.Y * 0.01, -1.1, 1.1)
		elseif inp.UserInputType == Enum.UserInputType.MouseWheel and window:IsVisible() and S.HoverViewport then
			S.Dist = math.clamp(S.Dist - inp.Position.Z * 0.35, 0.8, 16)
		end
	end)

	function Skins:_render(dt)
		if S.AutoSpin and not S.Dragging then S.Yaw += dt * 0.55 end
		local offset = (CFrame.Angles(0, S.Yaw, 0) * CFrame.Angles(-S.Pitch, 0, 0)) * Vector3.new(0, 0, S.Dist)
		cam.CFrame = CFrame.lookAt(S.Center + offset, S.Center)
	end

	maid:Give(searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		S.SearchQuery = searchBox.Text or ""
		rebuildGrid()
	end))
	UI.onClick(killTrakBtn, function()
		S.StatTrak = not S.StatTrak
		selectEntry(S.Selected)
		Skins.OnInspectChanged:Fire(snapshot())
	end)
	maid:Give(nameTagInput.FocusLost:Connect(function()
		S.NameTag = nameTagInput.Text or ""
		selectEntry(S.Selected)
		Skins.OnInspectChanged:Fire(snapshot())
	end))
	maid:Give(killsInput.FocusLost:Connect(function()
		if S.StatTrak then
			selectEntry(S.Selected)
			Skins.OnInspectChanged:Fire(snapshot())
		end
	end))

	UI.onClick(charmCycleBtn, function()
		if #S.Charms == 0 then return end
		S.CharmCycleIndex = (S.CharmCycleIndex % #S.Charms) + 1
		S.CharmSkin = S.Charms[S.CharmCycleIndex].skin
		S.CharmPattern = 1
		selectEntry(S.Selected)
		Skins.OnInspectChanged:Fire(snapshot())
	end)
	UI.onClick(charmClearBtn, function()
		S.CharmSkin = ""
		selectEntry(S.Selected)
		Skins.OnInspectChanged:Fire(snapshot())
	end)
	UI.onClick(charmPatBtn, function()
		local maxPat = 16
		for _, c in ipairs(S.Charms) do
			if c.skin == S.CharmSkin and type(c.charmImages) == "table" and #c.charmImages > 0 then
				maxPat = #c.charmImages
				break
			end
		end
		S.CharmPattern = (S.CharmPattern % maxPat) + 1
		selectEntry(S.Selected)
		Skins.OnInspectChanged:Fire(snapshot())
	end)
	for p = 1, 4 do
		UI.onClick(charmPosBtns[p], function()
			S.CharmPos = tostring(p)
			selectEntry(S.Selected)
			Skins.OnInspectChanged:Fire(snapshot())
		end)
	end

	local function setSpin(on)
		S.AutoSpin = on and true or false
		spinBtn.Text = S.AutoSpin and "SPIN: ON" or "SPIN: OFF"
		spinBtn.TextColor3 = S.AutoSpin and C.ACCENT or C.TEXT_DIM
	end
	UI.onClick(spinBtn, function() setSpin(not S.AutoSpin) end)

	UI.onClick(sceneBtn, function()
		if not S.Selected then return end
		Skins.OnInspectScene:Fire(snapshot())
	end)

	local function setLive(on)
		S.LiveApply = on and true or false
		liveBtn.Text = S.LiveApply and "LIVE APPLY: ON" or "LIVE APPLY: OFF"
		liveBtn.BackgroundColor3 = S.LiveApply and C.ACCENT_DIM or C.CARD_ALT
		liveBtn.TextColor3 = S.LiveApply and C.ACCENT or C.TEXT_DIM
	end
	local function setSync(on)
		S.MenuSync = on and true or false
		syncBtn.Text = S.MenuSync and "MENU INV SYNC: ON" or "MENU INV SYNC: OFF"
		syncBtn.BackgroundColor3 = S.MenuSync and C.ACCENT_DIM or C.CARD_ALT
		syncBtn.TextColor3 = S.MenuSync and C.ACCENT or C.TEXT_DIM
	end
	UI.onClick(liveBtn, function()
		setLive(not S.LiveApply)
		Skins.OnLiveApplyChanged:Fire(S.LiveApply)
	end)
	UI.onClick(syncBtn, function()
		setSync(not S.MenuSync)
		Skins.OnMenuSyncChanged:Fire(S.MenuSync)
	end)

	local function setOverride(entry)
		local o = S.Overrides
		if entry.type == "Melee" then o.Knife = entry
		elseif entry.type == "Glove" then o.Glove = entry
		elseif entry.type == "Badge" then o.Badge = entry
		else o.Weapons[entry.weapon] = entry end
	end

	UI.onClick(applyBtn, function()
		local e = S.Selected
		if not e then return end
		local payload
		if e.type == "Charm" then
			S.CharmSkin = e.skin
			refreshCustomizer()
			payload = {
				Entry = e, Type = "Charm", Name = e.weapon, Skin = e.skin, Rarity = e.rarity, Float = S.Float,
				StatTrack = false, NameTag = false,
				Charm = { Skin = e.skin, Pattern = S.CharmPattern, Position = S.CharmPos },
			}
		else
			local isGun = (e.type == "Weapon" or e.type == "Melee")
			payload = {
				Entry = e, Type = e.type, Name = e.weapon, Skin = e.skin, Rarity = e.rarity, Float = S.Float,
				StatTrack = isGun and (S.StatTrak and killsValue() or false) or false,
				NameTag = (S.NameTag ~= "" and S.NameTag or false),
				Charm = charmPayload(e),
				Pattern = tonumber(string.match(e.skin, "_PATTERN_(%d+)$")),
			}
			if autoMark then setOverride(e) end
		end
		refreshActive()
		Skins.OnApply:Fire(payload)
	end)

	UI.onClick(resetAllBtn, function()
		S.Overrides = { Weapons = {} }
		S.CharmSkin = ""
		S.NameTag = ""
		nameTagInput.Text = ""
		refreshActive()
		if S.Selected then selectEntry(S.Selected) end
		Skins.OnResetAll:Fire()
	end)

	------------------------------------------------------------------ public API
	local function findEntry(weapon, skin)
		for _, e in ipairs(S.ByWeapon[weapon] or {}) do
			if e.skin == skin then return e end
		end
		return nil
	end
	Skins.FindEntry = function(_, weapon, skin) return findEntry(weapon, skin) end

	--- Replace the catalog. `entries` is an array of tables:
	--  { weapon, skin, [displaySkin], [type="Weapon"], [group], [rarity="Stock"], [floatRange={min,max}],
	--    [imageAssetId], [wearImages={{wear,assetId}}], [charmImages={{assetId}}], [description], [collection] }
	function Skins:SetCatalog(entries)
		assert(type(entries) == "table", LIB .. ": Skins:SetCatalog expects an array table")
		if window._destroyed then return end
		local list, byWeapon, groupLists, charms = {}, {}, {}, {}
		for _, g in ipairs(groups) do groupLists[g] = {} end
		groupLists.ALL = groupLists.ALL or {}
		local seen = {}
		local function noteWeapon(grp, wName)
			groupLists[grp] = groupLists[grp] or {}
			seen[grp] = seen[grp] or {}
			if not seen[grp][wName] then
				seen[grp][wName] = true
				table.insert(groupLists[grp], wName)
			end
		end
		for i, raw in ipairs(entries) do
			if type(raw) == "table" and type(raw.weapon) == "string" and type(raw.skin) == "string" then
				local itemType = raw.type or "Weapon"
				local entry = {
					weapon = raw.weapon,
					skin = raw.skin,
					displaySkin = raw.displaySkin or cleanSkinName(raw.skin),
					type = itemType,
					group = raw.group or Library.ClassifyGroup(raw.weapon, itemType),
					rarity = raw.rarity or "Stock",
					floatRange = raw.floatRange or { min = 0, max = 1 },
					wearImages = raw.wearImages or {},
					charmImages = raw.charmImages or {},
					imageAssetId = raw.imageAssetId or raw.thumbnail or "",
					description = raw.description or "",
					collection = raw.collection or "",
					source = raw,
				}
				table.insert(list, entry)
				byWeapon[entry.weapon] = byWeapon[entry.weapon] or {}
				table.insert(byWeapon[entry.weapon], entry)
				noteWeapon(entry.group, entry.weapon)
				noteWeapon("ALL", entry.weapon)
				if itemType == "Charm" then table.insert(charms, entry) end
			else
				warn(("[%s] Skins:SetCatalog skipped entry #%d (needs string fields 'weapon' and 'skin')"):format(LIB, i))
			end
		end
		local rank = C.RARITY_RANK
		for _, entries2 in pairs(byWeapon) do
			table.sort(entries2, function(a, b)
				if (a.skin == "Stock") ~= (b.skin == "Stock") then return a.skin == "Stock" end
				local ra, rb = rank[a.rarity] or 0, rank[b.rarity] or 0
				if ra ~= rb then return ra > rb end
				return a.displaySkin < b.displaySkin
			end)
		end
		table.sort(list, function(a, b)
			local ra, rb = rank[a.rarity] or 0, rank[b.rarity] or 0
			if ra ~= rb then return ra > rb end
			if a.weapon ~= b.weapon then return a.weapon < b.weapon end
			return a.displaySkin < b.displaySkin
		end)
		for _, l in pairs(groupLists) do table.sort(l) end
		table.sort(charms, function(a, b) return (rank[a.rarity] or 0) > (rank[b.rarity] or 0) end)

		S.Catalog, S.ByWeapon, S.WeaponsByGroup, S.Charms = list, byWeapon, groupLists, charms
		S.CharmCycleIndex = 0
		S.Overrides = { Weapons = {} }
		S.Selected = nil

		-- make the initial group / weapon valid for this catalog
		local gl2 = S.WeaponsByGroup[S.ActiveGroup]
		local groupKnown = false
		for _, g in ipairs(groups) do if g == S.ActiveGroup then groupKnown = true break end end
		if not groupKnown then S.ActiveGroup = "ALL" end
		gl2 = S.WeaponsByGroup[S.ActiveGroup]
		local weaponKnown = (S.ActiveWeapon == "ALL")
		for _, w in ipairs(gl2 or {}) do if w == S.ActiveWeapon then weaponKnown = true break end end
		if not weaponKnown then
			S.ActiveWeapon = (gl2 and #gl2 > 0 and S.ActiveGroup ~= "ALL") and gl2[1] or "ALL"
		end
		updateGroupStyles()
		rebuildWeaponStrip()
		rebuildGrid()

		local first = (S.ByWeapon[opts.InitialWeapon or "AK-47"] or {})[1] or list[1]
		if first and opts.AutoSelectFirst ~= false then
			selectEntry(first) -- silent: OnSelect is only fired for user/explicit selections
		else
			refreshCustomizer()
			clearPreview()
		end
	end

	--- Select an entry (table from the catalog, or "Weapon|Skin"). Fires OnSelect.
	function Skins:Select(entryOrKey)
		if window._destroyed then return end
		local e = entryOrKey
		if type(entryOrKey) == "string" then
			local w, s = entryOrKey:match("^(.-)|(.+)$")
			e = w and findEntry(w, s) or nil
		end
		if type(e) ~= "table" or not findEntry(e.weapon, e.skin) then
			warn(("[%s] Skins:Select got an entry that is not in the catalog"):format(LIB))
			return
		end
		selectEntry(e)
		Skins.OnSelect:Fire(e, snapshot())
	end

	function Skins:GetSelection()
		return snapshot()
	end

	function Skins:SetOverride(entry)
		if window._destroyed then return end
		assert(type(entry) == "table" and entry.weapon and entry.skin, LIB .. ": Skins:SetOverride expects a catalog entry")
		setOverride(entry)
		refreshActive()
	end

	function Skins:ClearOverrides()
		if window._destroyed then return end
		S.Overrides = { Weapons = {} }
		refreshActive()
	end

	function Skins:GetOverrides()
		local o = S.Overrides
		local copy = { Weapons = table.clone(o.Weapons), Knife = o.Knife, Glove = o.Glove, Badge = o.Badge }
		return copy
	end

	--- Show a model you built yourself. The library takes ownership of `model` (destroys it when replaced).
	-- info = { Title, Subtitle, TitleColor, Thumbnail, DefaultYaw }
	function Skins:SetPreview(model, info)
		if window._destroyed then
			if typeof(model) == "Instance" then model:Destroy() end
			return
		end
		info = info or {}
		loadPreviewModel(typeof(model) == "Instance" and model or nil, info.Title, info.Subtitle, info.TitleColor, info.Thumbnail, info.DefaultYaw)
	end

	function Skins:ClearPreview()
		if window._destroyed then return end
		clearPreview()
	end

	function Skins:SetLiveApply(on) if not window._destroyed then setLive(on) end end
	function Skins:SetMenuSync(on) if not window._destroyed then setSync(on) end end
	function Skins:SetSpin(on) if not window._destroyed then setSpin(on) end end

	function Skins:Refresh()
		if window._destroyed then return end
		rebuildWeaponStrip()
		rebuildGrid()
	end

	function Skins:_cleanup()
		clearPreview()
	end

	-- initial visual state (same order as the source's startup)
	rebuildWeaponStrip()
	rebuildGrid()
	refreshCustomizer()

	return Skins
end

--------------------------------------------------------------------------------
-- CASES page
--------------------------------------------------------------------------------
local function buildCases(window, page, opts)
	local C, UI, maid = window.Theme, window.UI, window.Maid
	local newSignal = window._newSignal
	local fixQuirks = window.FixQuirks

	local Cases = {
		Page = page,
		OnSelect = newSignal("Cases.OnSelect"),               -- (case)
		OnAddCases = newSignal("Cases.OnAddCases"),           -- (case, quantity)
		OnAddAllCases = newSignal("Cases.OnAddAllCases"),     -- (quantity)   "+10 ALL CASES"
		OnClearCases = newSignal("Cases.OnClearCases"),       -- (case)       "CLEAR CASES"
		OnClearAll = newSignal("Cases.OnClearAll"),           -- ()           "CLEAR STASH"
		OnEquipItem = newSignal("Cases.OnEquipItem"),         -- (item, case) row "EQUIP"
		OnPreviewItem = newSignal("Cases.OnPreviewItem"),     -- (item, case) row "3D VIEW"
	}
	local thumbResolver = opts.ThumbnailResolver
	if thumbResolver ~= nil then assert(type(thumbResolver) == "function", LIB .. ": Cases.ThumbnailResolver must be a function") end
	local filters = opts.Filters or Library.Defaults.CaseFilters

	local S = { Catalog = {}, Counts = {}, Selected = nil, ActiveFilter = "ALL" }
	local filterBtns = {}
	local catalogMaid = subMaid(maid)
	local dropsMaid = subMaid(maid)

	local left = UI.frame(page, { Color = C.SIDE, Size = UDim2.new(0, 320, 1, 0), Pos = UDim2.fromOffset(0, 0) })
	UI.frame(left, { Color = C.BORDER, Size = UDim2.new(0, 1, 1, 0), Pos = UDim2.new(1, -1, 0, 0) })

	local searchBox = makeTextBox(left, C, { Placeholder = "Search case / package / capsule...", KeepText = true, Size = UDim2.new(1, -16, 0, 24), Pos = UDim2.fromOffset(8, 8) })
	UI.addStroke(searchBox, C.BORDER_HI, 1)
	UI.addCorner(searchBox, 2)
	addPaddingLeft(searchBox, 6)

	local typeBar = UI.frame(left, { Trans = 1, Size = UDim2.new(1, -16, 0, 22), Pos = UDim2.fromOffset(8, 36) })
	local ctl = Instance.new("UIListLayout")
	ctl.FillDirection = Enum.FillDirection.Horizontal
	ctl.Padding = UDim.new(0, 4)
	ctl.Parent = typeBar

	local gbBar = UI.frame(left, { Trans = 1, Size = UDim2.new(1, -16, 0, 24), Pos = UDim2.fromOffset(8, 62) })
	local add10AllBtn = UI.button(gbBar, { Text = "+10 ALL CASES", Color = C.ACCENT_DIM, BorderColor = C.ACCENT, TextColor = C.ACCENT, TextSize = 9, Size = UDim2.new(0.55, -4, 1, 0), Pos = UDim2.fromOffset(0, 0) })
	local clearStashBtn = UI.button(gbBar, { Text = "CLEAR STASH", Color = C.CARD_ALT, BorderColor = C.RED, TextColor = C.RED, TextSize = 9, Size = UDim2.new(0.45, -4, 1, 0), Pos = UDim2.new(0.55, 4, 0, 0) })

	local catScroll = makeScroll(left, { Color = C.INPUT, Thick = 4, BarColor = C.GOLD, Size = UDim2.new(1, -16, 1, -96), Pos = UDim2.fromOffset(8, 90) })
	UI.addStroke(catScroll, C.BORDER, 1)
	local ccl = Instance.new("UIListLayout")
	ccl.Padding = UDim.new(0, 5)
	ccl.Parent = catScroll
	local ccp = Instance.new("UIPadding")
	ccp.PaddingLeft = UDim.new(0, 5)
	ccp.PaddingRight = UDim.new(0, 5)
	ccp.PaddingTop = UDim.new(0, 5)
	ccp.Parent = catScroll

	local right = UI.frame(page, { Color = C.BG, Size = UDim2.new(1, -320, 1, 0), Pos = UDim2.fromOffset(320, 0) })
	local selHdr = UI.frame(right, { Color = C.CARD, Size = UDim2.new(1, -16, 0, 68), Pos = UDim2.fromOffset(8, 8) })
	UI.addStroke(selHdr, C.BORDER_HI, 1)
	UI.addCorner(selHdr, 2)
	local selImg = Instance.new("ImageLabel")
	selImg.BackgroundTransparency = 1
	selImg.ScaleType = Enum.ScaleType.Fit
	selImg.Size = UDim2.fromOffset(56, 56)
	selImg.Position = UDim2.fromOffset(6, 6)
	selImg.Parent = selHdr
	local selTitle = UI.label(selHdr, { Text = "SELECT A CASE", TextColor = C.GOLD, TextSize = 13, Size = UDim2.new(1, -180, 0, 20), Pos = UDim2.fromOffset(68, 6) })
	local selOdds = UI.label(selHdr, { Text = "Click any case on the left to add cases to inventory.", TextColor = C.TEXT_DIM, TextSize = 9, Size = UDim2.new(1, -76, 0, 34), Pos = UDim2.fromOffset(68, 28), Wrapped = true })
	local selBadge = UI.label(selHdr, { Text = "INVENTORY: 0", TextColor = C.ACCENT, TextSize = 10, XAlign = Enum.TextXAlignment.Right, Size = UDim2.fromOffset(130, 20), Pos = UDim2.new(1, -138, 0, 6) })

	local actCard = UI.frame(right, { Color = C.SIDE, Size = UDim2.new(1, -16, 0, 42), Pos = UDim2.fromOffset(8, 82) })
	UI.addStroke(actCard, C.BORDER, 1)
	UI.addCorner(actCard, 2)
	local row1 = UI.frame(actCard, { Trans = 1, Size = UDim2.new(1, -12, 0, 28), Pos = UDim2.fromOffset(6, 7) })
	local r1 = Instance.new("UIListLayout")
	r1.FillDirection = Enum.FillDirection.Horizontal
	r1.Padding = UDim.new(0, 6)
	r1.Parent = row1
	local add1Btn = UI.button(row1, { Text = "+1 CASE", Color = C.ACCENT_DIM, BorderColor = C.ACCENT, TextColor = C.ACCENT, TextSize = 10, Size = UDim2.new(0.18, -4, 1, 0) })
	local add5Btn = UI.button(row1, { Text = "+5 CASES", Color = C.CARD_ALT, BorderColor = C.ACCENT, TextColor = C.ACCENT, TextSize = 10, Size = UDim2.new(0.18, -4, 1, 0) })
	local add10Btn = UI.button(row1, { Text = "+10 CASES", Color = C.CARD_ALT, BorderColor = C.GOLD, TextColor = C.GOLD, TextSize = 10, Size = UDim2.new(0.20, -4, 1, 0) })
	local add25Btn = UI.button(row1, { Text = "+25 CASES", Color = C.CARD_ALT, BorderColor = C.BORDER_HI, TextColor = C.TEXT, TextSize = 10, Size = UDim2.new(0.20, -4, 1, 0) })
	local clearThisBtn = UI.button(row1, { Text = "CLEAR CASES", Color = C.CARD_ALT, BorderColor = C.RED, TextColor = C.RED, TextSize = 9, Size = UDim2.new(0.24, -4, 1, 0) })

	local contHdr = UI.frame(right, { Trans = 1, Size = UDim2.new(1, -16, 0, 18), Pos = UDim2.fromOffset(8, 130) })
	local contentsTitle = UI.label(contHdr, { Text = "POSSIBLE DROPS IN THIS CASE", TextColor = C.TEXT_DIM, TextSize = 10, Size = UDim2.new(1, 0, 1, 0) })

	local dropsScroll = makeScroll(right, { Color = C.INPUT, Thick = 4, BarColor = C.GOLD, Size = UDim2.new(1, -16, 1, -156), Pos = UDim2.fromOffset(8, 150) })
	UI.addStroke(dropsScroll, C.BORDER, 1)
	local cbl = Instance.new("UIListLayout")
	cbl.Padding = UDim.new(0, 4)
	cbl.Parent = dropsScroll
	local cbp = Instance.new("UIPadding")
	cbp.PaddingLeft = UDim.new(0, 6)
	cbp.PaddingRight = UDim.new(0, 6)
	cbp.PaddingTop = UDim.new(0, 6)
	cbp.Parent = dropsScroll

	------------------------------------------------------------------ logic
	local function caseId(c) return c.caseId or c.name end

	local function updateHeaders()
		local total = 0
		for _, v in pairs(S.Counts) do total += v end
		window:_setStatusText(("STASH: %d CASES · %d SERIES AVAILABLE"):format(total, #S.Catalog))
		if S.Selected then
			selBadge.Text = ("INVENTORY: %d"):format(S.Counts[caseId(S.Selected)] or 0)
		end
	end

	local rebuildCatalog -- forward

	local function resolveItemThumb(item, wName, sName)
		if type(item.thumbnail) == "string" and item.thumbnail ~= "" then return item.thumbnail end
		if thumbResolver then
			local ok, res = pcall(thumbResolver, wName, sName, item)
			if ok and type(res) == "string" then return res end
		end
		return ""
	end

	local function rebuildDrops()
		dropsMaid:Clean()
		for _, ch in ipairs(dropsScroll:GetChildren()) do
			if ch:IsA("Frame") then ch:Destroy() end
		end
		local cObj = S.Selected
		if not cObj then return end
		local pool = {}
		for _, sp in ipairs(cObj.specialContents or {}) do table.insert(pool, sp) end
		for _, ct in ipairs(cObj.contents or {}) do table.insert(pool, ct) end
		local rank = C.RARITY_RANK
		table.sort(pool, function(a, b) return (rank[a.rarity] or 0) > (rank[b.rarity] or 0) end)
		contentsTitle.Text = ("POSSIBLE DROPS IN THIS CASE (%d ITEMS)"):format(#pool)

		for _, it in ipairs(pool) do
			local sk = it.skin or {}
			local wName, sName = sk.weaponName or "?", sk.skinName or "?"
			local rCol = rarityColorOf(C, it.rarity or "Blue")
			local row = UI.frame(dropsScroll, { Color = C.CARD, Size = UDim2.new(1, -4, 0, 44) })
			UI.addStroke(row, C.BORDER, 1)
			UI.addCorner(row, 2)
			UI.frame(row, { Color = rCol, Size = UDim2.new(0, 3, 1, 0) })
			local img = Instance.new("ImageLabel")
			img.BackgroundTransparency = 1
			img.ScaleType = Enum.ScaleType.Fit
			img.Image = resolveItemThumb(it, wName, sName)
			img.Size = UDim2.fromOffset(36, 36)
			img.Position = UDim2.fromOffset(8, 4)
			img.Parent = row
			UI.label(row, { Text = ("%s%s | %s"):format(it.isSpecial and "★ " or "", wName, cleanSkinName(sName)), TextColor = rCol, TextSize = 11, Size = UDim2.new(1, -160, 0, 18), Pos = UDim2.fromOffset(50, 4) })
			UI.label(row, { Text = ("%s · %s"):format(it.rarity or "?", sk.type or "Weapon"), TextColor = C.TEXT_DIM, TextSize = 9, Size = UDim2.new(1, -160, 0, 14), Pos = UDim2.fromOffset(50, 24) })
			local pb = UI.button(row, { Text = "3D VIEW", Color = C.CARD_ALT, BorderColor = C.BORDER_HI, TextColor = C.TEXT, TextSize = 9, Size = UDim2.fromOffset(60, 24), Pos = UDim2.new(1, -138, 0, 10) })
			local eb = UI.button(row, { Text = "EQUIP", Color = C.ACCENT_DIM, BorderColor = C.ACCENT, TextColor = C.ACCENT, TextSize = 9, Size = UDim2.fromOffset(68, 24), Pos = UDim2.new(1, -74, 0, 10) })

			dropsMaid:Give(pb.MouseButton1Click:Connect(function()
				-- UI navigation: jump to the SKINS tab if that item exists in its catalog
				local entry = window.Skins:FindEntry(wName, sName)
				if entry then
					window:SwitchTab("SKINS")
					window:SetVisible(true)
					window.Skins:Select(entry)
				end
				Cases.OnPreviewItem:Fire(it, cObj)
			end))
			dropsMaid:Give(eb.MouseButton1Click:Connect(function()
				Cases.OnEquipItem:Fire(it, cObj)
			end))
		end
	end

	local function refreshSelected()
		local cObj = S.Selected
		if not cObj then return end
		selTitle.Text = string.upper(cObj.name or "CASE")
		selTitle.TextColor3 = rarityColorOf(C, cObj.caseRarity or "Special")
		selImg.Image = cObj.imageAssetId or ""
		local parts = {}
		for _, rc in ipairs(cObj.rarityChances or {}) do
			table.insert(parts, ("%s %.1f%%"):format(rc.rarity, rc.chance))
		end
		if tonumber(cObj.specialChance) and tonumber(cObj.specialChance) > 0 then
			table.insert(parts, ("Special %.2f%%"):format(cObj.specialChance))
		end
		selOdds.Text = (#parts > 0) and table.concat(parts, " · ") or (cObj.description or "Drops CS2 style skins.")
		updateHeaders()
		rebuildDrops()
	end

	local function filterMatches(cType)
		local f = S.ActiveFilter
		if f == "ALL" or f == cType then return true end
		if f == "CASES" and cType == "Case" then return true end
		-- source quirk #3: "PACKAGES"/"CAPSULES" were compared with the raw caseType ("Package"...), so they never matched
		if fixQuirks and string.upper(cType) .. "S" == f then return true end
		return false
	end

	function rebuildCatalog()
		catalogMaid:Clean()
		for _, ch in ipairs(catScroll:GetChildren()) do
			if ch:IsA("Frame") then ch:Destroy() end
		end
		local q = string.lower(searchBox.Text or "")
		for _, cObj in ipairs(S.Catalog) do
			local cType = cObj.caseType or "Case"
			local mQ = (q == "" or string.find(string.lower(cObj.name .. " " .. cType), q, 1, true) ~= nil)
			if filterMatches(cType) and mQ then
				local count = S.Counts[caseId(cObj)] or 0
				local isSel = (S.Selected == cObj)
				local row = UI.frame(catScroll, { Color = isSel and C.CARD_ALT or C.CARD, Size = UDim2.new(1, -4, 0, 48) })
				UI.addStroke(row, isSel and C.GOLD or C.BORDER, 1)
				UI.addCorner(row, 2)
				local img = Instance.new("ImageLabel")
				img.BackgroundTransparency = 1
				img.ScaleType = Enum.ScaleType.Fit
				img.Image = cObj.imageAssetId or ""
				img.Size = UDim2.fromOffset(40, 40)
				img.Position = UDim2.fromOffset(5, 4)
				img.Parent = row

				local sb = Instance.new("TextButton")
				sb.BackgroundTransparency = 1
				sb.Text = ""
				sb.Size = UDim2.new(1, -125, 1, 0)
				sb.Position = UDim2.fromOffset(48, 0)
				sb.Parent = row
				catalogMaid:Give(sb.MouseButton1Click:Connect(function()
					S.Selected = cObj
					refreshSelected()
					rebuildCatalog()
					Cases.OnSelect:Fire(cObj)
				end))
				UI.label(sb, { Text = cObj.name, TextColor = isSel and C.GOLD or C.TEXT, TextSize = 11, Size = UDim2.new(1, 0, 0, 18), Pos = UDim2.fromOffset(0, 4) })
				UI.label(sb, { Text = ("%s · In Inventory: %d"):format(cType, count), TextColor = count > 0 and C.ACCENT or C.TEXT_DIM, TextSize = 9, Size = UDim2.new(1, 0, 0, 14), Pos = UDim2.fromOffset(0, 24) })

				local quick = {
					{ "+1", C.ACCENT, -114, 1 },
					{ "+5", C.GOLD, -76, 5 },
					{ "+10", C.PINK, -38, 10 },
				}
				for _, q2 in ipairs(quick) do
					local b = UI.button(row, { Text = q2[1], Color = C.CARD_ALT, BorderColor = q2[2], TextColor = q2[2], TextSize = 9, Size = UDim2.fromOffset(34, 22), Pos = UDim2.new(1, q2[3], 0, 13) })
					catalogMaid:Give(b.MouseButton1Click:Connect(function()
						S.Selected = cObj
						refreshSelected()
						Cases.OnAddCases:Fire(cObj, q2[4])
					end))
				end
			end
		end
	end

	for _, fName in ipairs(filters) do
		local on = (S.ActiveFilter == fName)
		local fb = UI.button(typeBar, {
			Text = fName,
			Color = on and C.ACCENT_DIM or C.CARD,
			BorderColor = on and C.ACCENT or C.BORDER,
			TextColor = on and C.ACCENT or C.TEXT_DIM,
			TextSize = 9,
			Size = UDim2.fromOffset(68, 20),
		})
		filterBtns[fName] = fb
		UI.onClick(fb, function()
			S.ActiveFilter = fName
			for k, b in pairs(filterBtns) do
				local isF = (k == fName)
				b.BackgroundColor3 = isF and C.ACCENT_DIM or C.CARD
				setBorder(window, b, isF and C.ACCENT or C.BORDER)
				b.TextColor3 = isF and C.ACCENT or C.TEXT_DIM
			end
			rebuildCatalog()
		end)
	end

	maid:Give(searchBox:GetPropertyChangedSignal("Text"):Connect(function() rebuildCatalog() end))

	UI.onClick(add10AllBtn, function() Cases.OnAddAllCases:Fire(10) end)
	UI.onClick(clearStashBtn, function() Cases.OnClearAll:Fire() end)
	local function addSelected(qty)
		if S.Selected then Cases.OnAddCases:Fire(S.Selected, qty) end
	end
	UI.onClick(add1Btn, function() addSelected(1) end)
	UI.onClick(add5Btn, function() addSelected(5) end)
	UI.onClick(add10Btn, function() addSelected(10) end)
	UI.onClick(add25Btn, function() addSelected(25) end)
	UI.onClick(clearThisBtn, function()
		if S.Selected then Cases.OnClearCases:Fire(S.Selected) end
	end)

	------------------------------------------------------------------ public API
	--- cases: array of { name, [caseId], [caseType="Case"], [caseRarity], [imageAssetId], [description],
	--    [rarityChances={{rarity,chance}}], [specialChance], [contents], [specialContents] }
	--  content item: { rarity, [isSpecial], skin = { weaponName, skinName, [type] }, [thumbnail] }
	function Cases:SetCatalog(list)
		assert(type(list) == "table", LIB .. ": Cases:SetCatalog expects an array table")
		if window._destroyed then return end
		local clean = {}
		for i, c in ipairs(list) do
			if type(c) == "table" and type(c.name) == "string" then
				table.insert(clean, c)
			else
				warn(("[%s] Cases:SetCatalog skipped #%d (needs a string 'name')"):format(LIB, i))
			end
		end
		S.Catalog = clean
		S.Selected = clean[1]
		rebuildCatalog()
		refreshSelected()
		updateHeaders()
	end

	--- Set the displayed counter for a case (key = caseId or name).
	function Cases:SetCount(key, count)
		if window._destroyed then return end
		assert(type(key) == "string", LIB .. ": Cases:SetCount key must be a string")
		count = math.max(0, math.floor(tonumber(count) or 0))
		S.Counts[key] = count
		updateHeaders()
		rebuildCatalog()
	end

	function Cases:GetCount(key)
		return S.Counts[key] or 0
	end

	function Cases:ClearCounts()
		if window._destroyed then return end
		S.Counts = {}
		updateHeaders()
		rebuildCatalog()
	end

	function Cases:Select(caseObj)
		if window._destroyed then return end
		for _, c in ipairs(S.Catalog) do
			if c == caseObj or caseId(c) == caseObj then
				S.Selected = c
				refreshSelected()
				rebuildCatalog()
				Cases.OnSelect:Fire(c)
				return
			end
		end
		warn(("[%s] Cases:Select: case not found in catalog"):format(LIB))
	end

	function Cases:GetSelected()
		return S.Selected
	end

	return Cases
end

--------------------------------------------------------------------------------
-- CONFIGS page
--------------------------------------------------------------------------------
local function buildConfigs(window, page, opts)
	local C, UI, maid = window.Theme, window.UI, window.Maid
	local newSignal = window._newSignal

	local Configs = {
		Page = page,
		OnSelectProfile = newSignal("Configs.OnSelectProfile"), -- (name)
		OnSave = newSignal("Configs.OnSave"),                   -- (name)
		OnLoad = newSignal("Configs.OnLoad"),                   -- (name)
		OnDelete = newSignal("Configs.OnDelete"),               -- (name)
		OnExport = newSignal("Configs.OnExport"),               -- ()
		OnImport = newSignal("Configs.OnImport"),               -- (text)
	}
	local storageLabel = opts.StorageLabel
	local S = { Profiles = {}, Active = "Default" }
	local listMaid = subMaid(maid)

	local pCol = UI.frame(page, { Color = C.SIDE, Size = UDim2.new(0, 260, 1, 0), Pos = UDim2.fromOffset(0, 0) })
	UI.frame(pCol, { Color = C.BORDER, Size = UDim2.new(0, 1, 1, 0), Pos = UDim2.new(1, -1, 0, 0) })
	UI.label(pCol, { Text = "SAVED PROFILES", TextColor = C.TEXT_DIM, TextSize = 10, Size = UDim2.new(1, -12, 0, 24), Pos = UDim2.fromOffset(8, 4) })
	local pScroll = makeScroll(pCol, { Thick = 3, Size = UDim2.new(1, -10, 1, -32), Pos = UDim2.fromOffset(5, 28) })
	local pl = Instance.new("UIListLayout")
	pl.Padding = UDim.new(0, 4)
	pl.Parent = pScroll

	local dCol = UI.frame(page, { Color = C.BG, Size = UDim2.new(1, -260, 1, 0), Pos = UDim2.fromOffset(260, 0) })
	local sumCard = UI.frame(dCol, { Color = C.CARD, Size = UDim2.new(1, -16, 0, 140), Pos = UDim2.fromOffset(8, 8) })
	UI.addStroke(sumCard, C.BORDER_HI, 1)
	UI.addCorner(sumCard, 2)
	local sumLbl = UI.label(sumCard, { Text = "", TextColor = C.TEXT, TextSize = 10, Size = UDim2.new(1, -16, 1, -16), Pos = UDim2.fromOffset(8, 8), Wrapped = true, YAlign = Enum.TextYAlignment.Top })

	local actCard = UI.frame(dCol, { Color = C.SIDE, Size = UDim2.new(1, -16, 0, 150), Pos = UDim2.fromOffset(8, 156) })
	UI.addStroke(actCard, C.BORDER, 1)
	UI.addCorner(actCard, 2)

	local nameBox = makeTextBox(actCard, C, { Placeholder = "Profile Name (e.g. Competitive Emerald)...", KeepText = true, Size = UDim2.new(1, -16, 0, 26), Pos = UDim2.fromOffset(8, 8) })
	UI.addStroke(nameBox, C.BORDER_HI, 1)
	UI.addCorner(nameBox, 2)
	addPaddingLeft(nameBox, 6)

	local bRow = UI.frame(actCard, { Trans = 1, Size = UDim2.new(1, -16, 0, 28), Pos = UDim2.fromOffset(8, 40) })
	local saveBtn = UI.button(bRow, { Text = "SAVE PROFILE", Color = C.ACCENT_DIM, BorderColor = C.ACCENT, TextColor = C.ACCENT, TextSize = 10, Size = UDim2.new(0.33, -4, 1, 0), Pos = UDim2.fromOffset(0, 0) })
	local loadBtn = UI.button(bRow, { Text = "LOAD PROFILE", Color = C.CARD_ALT, BorderColor = C.GOLD, TextColor = C.GOLD, TextSize = 10, Size = UDim2.new(0.33, -4, 1, 0), Pos = UDim2.new(0.33, 2, 0, 0) })
	local delBtn = UI.button(bRow, { Text = "DELETE", Color = C.CARD_ALT, BorderColor = C.RED, TextColor = C.RED, TextSize = 10, Size = UDim2.new(0.34, -4, 1, 0), Pos = UDim2.new(0.66, 4, 0, 0) })

	local expRow = UI.frame(actCard, { Trans = 1, Size = UDim2.new(1, -16, 0, 28), Pos = UDim2.fromOffset(8, 74) })
	local exportBtn = UI.button(expRow, { Text = "EXPORT JSON (COPY CLIPBOARD)", Color = C.EXPORT_BG, BorderColor = C.EXPORT_FG, TextColor = C.EXPORT_FG, TextSize = 10, Size = UDim2.new(0.5, -4, 1, 0), Pos = UDim2.fromOffset(0, 0) })
	local importBtn = UI.button(expRow, { Text = "IMPORT JSON (FROM BOX BELOW)", Color = C.EXPORT_BG, BorderColor = C.EXPORT_FG, TextColor = C.EXPORT_FG, TextSize = 10, Size = UDim2.new(0.5, -4, 1, 0), Pos = UDim2.new(0.5, 4, 0, 0) })

	local pasteBox = makeTextBox(dCol, C, {
		Font = Enum.Font.Code,
		Placeholder = "Paste an exported profile JSON here, then press IMPORT JSON.\nEXPORT also fills this box so you can copy it by hand.",
		KeepText = true, TextSize = 10,
		Size = UDim2.new(1, -16, 1, -322), Pos = UDim2.fromOffset(8, 314),
	})
	pasteBox.MultiLine = true
	pasteBox.TextWrapped = true
	pasteBox.TextXAlignment = Enum.TextXAlignment.Left
	pasteBox.TextYAlignment = Enum.TextYAlignment.Top
	UI.addStroke(pasteBox, C.BORDER_HI, 1)
	UI.addCorner(pasteBox, 2)
	local pbp = Instance.new("UIPadding")
	pbp.PaddingLeft = UDim.new(0, 6)
	pbp.PaddingTop = UDim.new(0, 4)
	pbp.Parent = pasteBox

	Configs.NameInput, Configs.PasteBox = nameBox, pasteBox

	local function defaultSummary()
		local lines = ("PROFILE: [%s]\n\n• Status: READY TO LOAD"):format(S.Active)
		if storageLabel then lines ..= "\n• Stored on disk: " .. storageLabel end
		return lines
	end

	local function rebuildProfileList()
		listMaid:Clean()
		for _, ch in ipairs(pScroll:GetChildren()) do
			if ch:IsA("GuiButton") then ch:Destroy() end
		end
		for _, pName in ipairs(S.Profiles) do
			local isCur = (S.Active == pName)
			local b = UI.button(pScroll, { Text = pName, Color = isCur and C.ACCENT_DIM or C.CARD, BorderColor = isCur and C.ACCENT or C.BORDER, TextColor = isCur and C.ACCENT or C.TEXT, TextSize = 10, Size = UDim2.new(1, -4, 0, 24) })
			listMaid:Give(b.MouseButton1Click:Connect(function()
				S.Active = pName
				nameBox.Text = pName
				rebuildProfileList()
				sumLbl.Text = ("PROFILE: [%s]\n\n• Status: READY TO LOAD\n• Click 'LOAD PROFILE' to apply."):format(pName)
				Configs.OnSelectProfile:Fire(pName)
			end))
		end
	end

	UI.onClick(saveBtn, function()
		local pName = trim(nameBox.Text)
		if pName == "" then pName = "Profile_" .. os.date("%H%M%S") end
		S.Active = pName
		nameBox.Text = pName
		Configs.OnSave:Fire(pName)
	end)
	UI.onClick(loadBtn, function()
		Configs.OnLoad:Fire(S.Active)
	end)
	UI.onClick(delBtn, function()
		Configs.OnDelete:Fire(S.Active)
	end)
	UI.onClick(exportBtn, function() Configs.OnExport:Fire() end)
	UI.onClick(importBtn, function() Configs.OnImport:Fire(pasteBox.Text or "") end)

	------------------------------------------------------------------ public API
	--- names: array of profile names (shown sorted, like the source)
	function Configs:SetProfiles(names)
		assert(type(names) == "table", LIB .. ": Configs:SetProfiles expects an array of strings")
		if window._destroyed then return end
		local list = {}
		for _, n in ipairs(names) do
			if type(n) == "string" and n ~= "" then table.insert(list, n) end
		end
		table.sort(list)
		S.Profiles = list
		rebuildProfileList()
	end

	function Configs:SetActiveProfile(name)
		if window._destroyed then return end
		assert(type(name) == "string", LIB .. ": profile name must be a string")
		S.Active = name
		nameBox.Text = name
		rebuildProfileList()
	end

	function Configs:GetActiveProfile() return S.Active end

	--- Replace the summary text. Pass nil to restore the default text.
	function Configs:SetSummary(text)
		if window._destroyed then return end
		sumLbl.Text = text or defaultSummary()
	end

	--- Same layout as the source's refreshSummary. fields = { ActiveSkins, WorkshopEnabled, Extra }
	function Configs:RefreshSummary(fields)
		if window._destroyed then return end
		fields = fields or {}
		local text = ("PROFILE: [%s]\n\n• Active skins right now: %d\n• Workshop weapons enabled: %d\n• Saved profiles: %d"):format(
			S.Active, fields.ActiveSkins or 0, fields.WorkshopEnabled or 0, #S.Profiles)
		if storageLabel then text ..= "\n• Stored on disk: " .. storageLabel end
		if fields.Extra then text ..= "\n• " .. tostring(fields.Extra) end
		sumLbl.Text = text
	end

	function Configs:SetPasteText(text)
		if window._destroyed then return end
		pasteBox.Text = tostring(text or "")
	end

	function Configs:GetPasteText()
		return pasteBox.Text or ""
	end

	sumLbl.Text = defaultSummary()
	return Configs
end

--------------------------------------------------------------------------------
-- WORKSHOP page
--------------------------------------------------------------------------------
local function parseColorText(s)
	s = (tostring(s or ""):gsub("%s", ""))
	local hex = s:match("^#?(%x%x%x%x%x%x)$")
	if hex then
		return Color3.fromRGB(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16))
	end
	local r, g, b = s:match("^(%d+),(%d+),(%d+)$")
	if r then
		return Color3.fromRGB(math.clamp(tonumber(r), 0, 255), math.clamp(tonumber(g), 0, 255), math.clamp(tonumber(b), 0, 255))
	end
	return nil
end

local function colorToHex(c)
	return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

local function buildWorkshop(window, page, opts)
	local C, UI, maid = window.Theme, window.UI, window.Maid
	local newSignal = window._newSignal
	local fixQuirks = window.FixQuirks
	local D = Library.Defaults

	local Workshop = {
		Page = page,
		OnWeaponSelected = newSignal("Workshop.OnWeaponSelected"),     -- (weapon)
		OnToggleEnabled = newSignal("Workshop.OnToggleEnabled"),       -- (weapon, enabled)
		OnPreset = newSignal("Workshop.OnPreset"),                     -- (preset, weapon)
		OnPartSelected = newSignal("Workshop.OnPartSelected"),         -- (part, weapon)
		OnPropertyChanged = newSignal("Workshop.OnPropertyChanged"),   -- (prop, value, weapon, part)
		OnAuraStyleChanged = newSignal("Workshop.OnAuraStyleChanged"), -- (name)
		OnAuraIntensityChanged = newSignal("Workshop.OnAuraIntensityChanged"), -- (number)
		OnTracerEffectChanged = newSignal("Workshop.OnTracerEffectChanged"),   -- (name)
		OnTracerColorChanged = newSignal("Workshop.OnTracerColorChanged"),     -- (name, Color3)
		OnCopyToAll = newSignal("Workshop.OnCopyToAll"),               -- (weapon)
		OnResetWeapon = newSignal("Workshop.OnResetWeapon"),           -- (weapon)
		OnResetAll = newSignal("Workshop.OnResetAll"),                 -- ()
	}

	local materials = opts.Materials or D.Materials
	local fxChoices = opts.ColorFx or D.ColorFx
	local palette = opts.Palette or D.Palette
	local presets = opts.Presets or D.Presets
	local auraStyles = opts.AuraStyles or D.AuraStyles
	local tracerEffects = opts.TracerEffects or D.TracerEffects
	local tracerColors = opts.TracerColors or D.TracerColors

	local S = {
		Weapons = {}, Status = {}, Active = opts.InitialWeapon or "AK-47", Part = "All Parts",
		Yaw = 1.25, Pitch = 0.2, Dist = 4.2, Center = Vector3.zero,
		Dragging = false, LastPos = nil, HoverPreview = false,
		FxAcc = 0, TickHandler = nil, LastHex = "",
	}
	local listMaid = subMaid(maid)

	local function upper(s) return string.upper(s) end
	local function status(name)
		local st = S.Status[name]
		if not st then st = {}; S.Status[name] = st end
		return st
	end

	------------------------------------------------------------------ layout
	local wpnCol = UI.frame(page, { Color = C.SIDE, Size = UDim2.new(0, 150, 1, 0), Pos = UDim2.fromOffset(0, 0) })
	UI.label(wpnCol, { Text = "WEAPONS & KNIVES", TextColor = C.TEXT_DIM, TextSize = 10, Size = UDim2.new(1, -12, 0, 24), Pos = UDim2.fromOffset(8, 4) })
	local wpnScroll = makeScroll(wpnCol, { Thick = 3, Size = UDim2.new(1, -10, 1, -32), Pos = UDim2.fromOffset(5, 28) })
	local wLayout = Instance.new("UIListLayout")
	wLayout.Padding = UDim.new(0, 3)
	wLayout.Parent = wpnScroll

	local prevCol = UI.frame(page, { Color = C.BG, Size = UDim2.new(0, 360, 1, 0), Pos = UDim2.fromOffset(150, 0) })
	UI.frame(prevCol, { Color = C.BORDER, Size = UDim2.new(0, 1, 1, 0), Pos = UDim2.new(1, -1, 0, 0) })

	local vpFrame = Instance.new("ViewportFrame")
	vpFrame.BackgroundTransparency = 1
	vpFrame.BorderSizePixel = 0
	vpFrame.Size = UDim2.new(1, -16, 1, -64)
	vpFrame.Position = UDim2.fromOffset(8, 8)
	vpFrame.Parent = prevCol
	vpFrame.Ambient = Color3.fromRGB(180, 180, 195)
	vpFrame.LightColor = Color3.fromRGB(255, 255, 255)
	vpFrame.LightDirection = Vector3.new(-1, -1, -1)
	local cam = Instance.new("Camera")
	cam.FieldOfView = 50
	cam.Parent = vpFrame
	vpFrame.CurrentCamera = cam
	local world = Instance.new("WorldModel")
	world.Parent = vpFrame

	local prevBadge = UI.frame(prevCol, { Color = C.SIDE, Size = UDim2.new(1, -16, 0, 42), Pos = UDim2.new(0, 8, 1, -50) })
	UI.addStroke(prevBadge, C.BORDER, 1)
	UI.addCorner(prevBadge, 2)
	local titleLbl = UI.label(prevBadge, { Text = S.Active .. " // WORKSHOP STUDIO", TextColor = C.TEXT, TextSize = 11, Size = UDim2.new(1, -12, 0, 18), Pos = UDim2.fromOffset(8, 2) })
	local subLbl = UI.label(prevBadge, { Text = "PART: ALL PARTS | ROTATE: DRAG PREVIEW", TextColor = C.TEXT_DIM, TextSize = 9, Size = UDim2.new(1, -12, 0, 16), Pos = UDim2.fromOffset(8, 20) })

	local ctrlCol = UI.frame(page, { Color = C.BG, Size = UDim2.new(1, -510, 1, 0), Pos = UDim2.fromOffset(510, 0) })
	local ctrl = makeScroll(ctrlCol, { Thick = 3, Size = UDim2.new(1, -16, 1, -12), Pos = UDim2.fromOffset(8, 6) })
	local ctrlLayout = Instance.new("UIListLayout")
	ctrlLayout.Padding = UDim.new(0, 7)
	ctrlLayout.SortOrder = Enum.SortOrder.LayoutOrder
	ctrlLayout.Parent = ctrl

	Workshop.ViewportFrame, Workshop.World, Workshop.Camera = vpFrame, world, cam

	local function header(text, order)
		local h = UI.label(ctrl, { Text = text, TextColor = C.PINK, TextSize = 10, Size = UDim2.new(1, 0, 0, 18) })
		h.LayoutOrder = order
		return h
	end

	local refreshToggle, populateWeapons -- forward declarations

	local function emitProp(prop, value)
		status(S.Active).Dirty = true
		refreshToggle()
		populateWeapons()
		Workshop.OnPropertyChanged:Fire(prop, value, S.Active, S.Part)
	end

	------------------------------------------------------------------ enable toggle
	local toggleBtn = UI.button(ctrl, { Text = "ENABLE FOR " .. upper(S.Active), Color = C.CARD_ALT, BorderColor = C.BORDER_HI, TextColor = C.TEXT_DIM, TextSize = 11, Size = UDim2.new(1, 0, 0, 28) })
	toggleBtn.LayoutOrder = 1

	function refreshToggle()
		local st = status(S.Active)
		local name = upper(S.Active)
		if st.Enabled then
			toggleBtn.Text = "CUSTOM SKIN: [ENABLED FOR " .. name .. "]  (click to disable)"
			toggleBtn.BackgroundColor3 = C.WS_CURRENT_BG
			toggleBtn.TextColor3 = C.PINK
			setBorder(window, toggleBtn, C.PINK)
		elseif st.Dirty then
			toggleBtn.Text = "PREVIEW ONLY - CLICK TO APPLY IN-GAME (" .. name .. ")"
			toggleBtn.BackgroundColor3 = C.WS_PREVIEW_BG
			toggleBtn.TextColor3 = C.GOLD
			setBorder(window, toggleBtn, C.GOLD)
		else
			toggleBtn.Text = "ENABLE FOR " .. name
			toggleBtn.BackgroundColor3 = C.CARD_ALT
			toggleBtn.TextColor3 = C.TEXT_DIM
			setBorder(window, toggleBtn, C.BORDER_HI)
		end
	end

	UI.onClick(toggleBtn, function()
		local st = status(S.Active)
		st.Enabled = not st.Enabled
		refreshToggle()
		populateWeapons()
		Workshop.OnToggleEnabled:Fire(S.Active, st.Enabled)
	end)

	------------------------------------------------------------------ presets
	header("STYLE PRESETS (ONE CLICK)", 2)
	local presetRows = math.ceil(#presets / 3)
	local presetBox = UI.frame(ctrl, { Color = C.CARD, Size = UDim2.new(1, 0, 0, 10 + presetRows * 26) })
	presetBox.LayoutOrder = 3
	UI.addStroke(presetBox, C.BORDER, 1)
	UI.addCorner(presetBox, 2)

	local partCycler, matCycler, fxCycler, reflStepper, transStepper, texCycler, hexInput, customInput

	local function updatePartLabel()
		subLbl.Text = ("PART: %s | ROTATE: DRAG PREVIEW"):format(upper(S.Part or "All Parts"))
	end

	do
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 5)
		pad.PaddingRight = UDim.new(0, 5)
		pad.PaddingTop = UDim.new(0, 5)
		pad.PaddingBottom = UDim.new(0, 5)
		pad.Parent = presetBox
		local pg = Instance.new("UIGridLayout")
		pg.CellSize = UDim2.new(1 / 3, -3, 0, 22)
		pg.CellPadding = UDim2.fromOffset(4, 4)
		pg.SortOrder = Enum.SortOrder.LayoutOrder
		pg.Parent = presetBox
		for i, preset in ipairs(presets) do
			local pc = preset.Color or C.PRESET_FALLBACK
			local pb = UI.button(presetBox, { Text = preset.name, Color = pc:Lerp(Color3.new(0, 0, 0), 0.62), BorderColor = pc, TextColor = C.WHITE, TextSize = 9 })
			pb.LayoutOrder = i
			UI.onClick(pb, function()
				local st = status(S.Active)
				st.Enabled, st.Dirty = true, true
				S.Part = "All Parts"
				refreshToggle()
				populateWeapons()
				updatePartLabel()
				Workshop.OnPreset:Fire(preset, S.Active)
			end)
		end
	end

	------------------------------------------------------------------ part styling
	header("PART CUSTOMIZATION & WRAPS", 4)

	partCycler = UI.cycler(ctrl, {
		Title = "SELECT PART", TitleWidth = 84, Choices = { "All Parts" }, Current = "All Parts", TextColor = C.PINK,
		OnChanged = function(pName)
			S.Part = pName
			updatePartLabel()
			Workshop.OnPartSelected:Fire(pName, S.Active)
		end,
	})
	partCycler.Frame.LayoutOrder = 5

	matCycler = UI.cycler(ctrl, {
		Title = "MATERIAL", TitleWidth = 84, Choices = materials, Current = "Original", TextColor = C.TEXT,
		OnChanged = function(m) emitProp("Material", m) end,
	})
	matCycler.Frame.LayoutOrder = 6

	local palRows = math.ceil(#palette / 10)
	local colBox = UI.frame(ctrl, { Color = C.CARD, Size = UDim2.new(1, 0, 0, 22 + palRows * 28 + 6) })
	colBox.LayoutOrder = 7
	UI.addStroke(colBox, C.BORDER, 1)
	UI.addCorner(colBox, 2)
	UI.label(colBox, { Text = "PART COLOR PALETTE", TextColor = C.TEXT_DIM, TextSize = 9, Size = UDim2.new(1, -12, 0, 16), Pos = UDim2.fromOffset(6, 3) })
	local palFrame = UI.frame(colBox, { Trans = 1, Size = UDim2.new(1, -12, 0, palRows * 28), Pos = UDim2.fromOffset(6, 22) })

	local function setHexText(color)
		S.LastHex = color and colorToHex(color) or ""
		if hexInput then hexInput.Text = S.LastHex end
	end

	do
		local pgl = Instance.new("UIGridLayout")
		pgl.CellSize = UDim2.new(0.1, -4, 0, 24)
		pgl.CellPadding = UDim2.fromOffset(4, 4)
		pgl.SortOrder = Enum.SortOrder.LayoutOrder
		pgl.Parent = palFrame
		for i, col in ipairs(palette) do
			local pb = UI.button(palFrame, { Text = "", Color = col, BorderColor = C.BORDER_HI })
			pb.LayoutOrder = i
			UI.onClick(pb, function()
				setHexText(col)
				emitProp("Color", col)
			end)
		end
	end

	local hexBox = UI.frame(ctrl, { Color = C.CARD, Size = UDim2.new(1, 0, 0, 26) })
	hexBox.LayoutOrder = 8
	UI.addStroke(hexBox, C.BORDER, 1)
	UI.addCorner(hexBox, 2)
	UI.label(hexBox, { Text = "HEX / R,G,B", TextColor = C.TEXT_DIM, TextSize = 9, Size = UDim2.fromOffset(72, 26), Pos = UDim2.fromOffset(6, 0) })
	hexInput = makeTextBox(hexBox, C, { Placeholder = "#FFAA00 or 255,170,0", KeepText = true, TextSize = 10, Size = UDim2.new(1, -140, 1, -4), Pos = UDim2.fromOffset(78, 2) })
	local origColBtn = UI.button(hexBox, { Text = "ORIGINAL", Color = C.CARD_ALT, BorderColor = C.BORDER_HI, TextColor = C.TEXT_DIM, TextSize = 9, Size = UDim2.fromOffset(56, 20), Pos = UDim2.new(1, -60, 0, 3) })
	maid:Give(hexInput.FocusLost:Connect(function()
		local c = parseColorText(hexInput.Text)
		if c then
			setHexText(c)
			emitProp("Color", c)
		else
			hexInput.Text = S.LastHex -- invalid text: restore the last valid value
		end
	end))
	UI.onClick(origColBtn, function()
		setHexText(nil)
		emitProp("Color", nil)
	end)

	fxCycler = UI.cycler(ctrl, {
		Title = "COLOR FX", TitleWidth = 84, Choices = fxChoices, Current = "None", TextColor = C.FX_PINK,
		OnChanged = function(fx) emitProp("ColorFx", fx) end,
	})
	fxCycler.Frame.LayoutOrder = 9

	reflStepper = UI.stepper(ctrl, {
		Title = "REFLECTANCE", TitleWidth = 84, Min = 0, Max = 1, Step = 0.05, Value = 0, Format = "%.2f", TextColor = C.TEXT,
		OnChanged = function(v) emitProp("Reflectance", v > 0.001 and v or nil) end,
	})
	reflStepper.Frame.LayoutOrder = 10

	transStepper = UI.stepper(ctrl, {
		Title = "TRANSPARENCY", TitleWidth = 84, Min = 0, Max = 0.9, Step = 0.05, Value = 0, Format = "%.2f", TextColor = C.TEXT,
		OnChanged = function(v) emitProp("Transparency", v > 0.001 and v or nil) end,
	})
	transStepper.Frame.LayoutOrder = 11

	texCycler = UI.cycler(ctrl, {
		Title = "TEXTURE WRAP", TitleWidth = 84, Choices = { "None" }, Current = "None", TextColor = C.TEXT,
		OnChanged = function(texName)
			emitProp("CustomAssetId", "")
			emitProp("Texture", texName)
		end,
	})
	texCycler.Frame.LayoutOrder = 12

	local customBox = UI.frame(ctrl, { Color = C.CARD, Size = UDim2.new(1, 0, 0, 26) })
	customBox.LayoutOrder = 13
	UI.addStroke(customBox, C.BORDER, 1)
	UI.addCorner(customBox, 2)
	UI.label(customBox, { Text = "CUSTOM ASSET ID", TextColor = C.TEXT_DIM, TextSize = 9, Size = UDim2.fromOffset(88, 26), Pos = UDim2.fromOffset(6, 0) })
	customInput = makeTextBox(customBox, C, { Placeholder = "rbxassetid:// (Paste texture ID)", KeepText = true, TextSize = 10, Size = UDim2.new(1, -100, 1, -4), Pos = UDim2.fromOffset(96, 2) })
	maid:Give(customInput.FocusLost:Connect(function()
		emitProp("CustomAssetId", customInput.Text)
	end))

	local texNote = UI.label(ctrl, { Text = "No built-in wraps available - paste your own texture asset ID above.", TextColor = C.TEXT_DIM, TextSize = 9, Size = UDim2.new(1, 0, 0, 14) })
	texNote.LayoutOrder = 14

	------------------------------------------------------------------ aura / tracers
	header("WEAPON AURA (GLOWING EFFECTS)", 15)
	local auraCycler = UI.cycler(ctrl, {
		Title = "AURA STYLE", TitleWidth = 84, Choices = auraStyles, Current = "None", TextColor = C.FX_PINK,
		OnChanged = function(n) Workshop.OnAuraStyleChanged:Fire(n) end,
	})
	auraCycler.Frame.LayoutOrder = 16
	local auraIntensity = UI.stepper(ctrl, {
		Title = "AURA INTENSITY", TitleWidth = 84, Min = 0.25, Max = 4.0, Step = 0.25, Value = 1.0, Format = "%.2fx", TextColor = C.PINK,
		OnChanged = function(v) Workshop.OnAuraIntensityChanged:Fire(v) end,
	})
	auraIntensity.Frame.LayoutOrder = 17

	header("CUSTOM BULLET TRACERS", 18)
	local tracerCycler = UI.cycler(ctrl, {
		Title = "TRACER EFFECT", TitleWidth = 84, Choices = tracerEffects, Current = "None", TextColor = C.TRACER_CYAN,
		OnChanged = function(n) Workshop.OnTracerEffectChanged:Fire(n) end,
	})
	tracerCycler.Frame.LayoutOrder = 19

	local tracerNames, tracerMap = {}, {}
	for _, pair in ipairs(tracerColors) do
		table.insert(tracerNames, pair[1])
		tracerMap[pair[1]] = pair[2]
	end
	local tracerColorCycler = UI.cycler(ctrl, {
		Title = "TRACER COLOR", TitleWidth = 84, Choices = tracerNames, Current = tracerNames[1] or "None", TextColor = C.TRACER_CYAN,
		OnChanged = function(n) Workshop.OnTracerColorChanged:Fire(n, tracerMap[n] or C.TRACER_CYAN) end,
	})
	tracerColorCycler.Frame.LayoutOrder = 20

	local actBox = UI.frame(ctrl, { Trans = 1, Size = UDim2.new(1, 0, 0, 26) })
	actBox.LayoutOrder = 21
	local copyAllBtn = UI.button(actBox, { Text = "COPY TO ALL", Color = C.CARD_ALT, BorderColor = C.BORDER_HI, TextColor = C.ACCENT, TextSize = 9, Size = UDim2.new(0.33, -4, 1, 0), Pos = UDim2.fromOffset(0, 0) })
	local resetCurBtn = UI.button(actBox, { Text = "RESET GUN", Color = C.CARD_ALT, BorderColor = C.RED, TextColor = C.RED, TextSize = 9, Size = UDim2.new(0.33, -4, 1, 0), Pos = UDim2.new(0.33, 2, 0, 0) })
	local resetAllBtn = UI.button(actBox, { Text = "RESET ALL", Color = C.CARD_ALT, BorderColor = C.RED, TextColor = C.RED, TextSize = 9, Size = UDim2.new(0.34, -4, 1, 0), Pos = UDim2.new(0.66, 4, 0, 0) })

	UI.onClick(copyAllBtn, function()
		local src = S.Status[S.Active]
		if src then
			for _, w in ipairs(S.Weapons) do
				if w ~= S.Active then S.Status[w] = table.clone(src) end
			end
			populateWeapons()
		end
		Workshop.OnCopyToAll:Fire(S.Active)
	end)
	UI.onClick(resetCurBtn, function()
		S.Status[S.Active] = nil
		S.Part = "All Parts"
		partCycler.SetChoices({ "All Parts" }, "All Parts")
		updatePartLabel()
		refreshToggle()
		populateWeapons()
		Workshop.OnResetWeapon:Fire(S.Active)
	end)
	UI.onClick(resetAllBtn, function()
		S.Status = {}
		S.Part = "All Parts"
		partCycler.SetChoices({ "All Parts" }, "All Parts")
		updatePartLabel()
		refreshToggle()
		populateWeapons()
		Workshop.OnResetAll:Fire()
	end)

	------------------------------------------------------------------ weapon list
	function populateWeapons()
		listMaid:Clean()
		for _, ch in ipairs(wpnScroll:GetChildren()) do
			if ch:IsA("GuiButton") then ch:Destroy() end
		end
		for _, wName in ipairs(S.Weapons) do
			local isCur = (S.Active == wName)
			local st = S.Status[wName]
			local isEnabled = st and st.Enabled
			local tag = isEnabled and " [ON]" or ((st and st.Dirty) and " *" or "")
			local b = UI.button(wpnScroll, {
				Text = wName .. tag,
				Color = isCur and C.WS_CURRENT_BG or (isEnabled and C.WS_ENABLED_BG or C.CARD),
				BorderColor = isCur and C.PINK or (isEnabled and C.ACCENT or C.BORDER),
				TextColor = isCur and C.PINK or (isEnabled and C.ACCENT or C.TEXT),
				TextSize = 10,
				Size = UDim2.new(1, -4, 0, 24),
			})
			listMaid:Give(b.MouseButton1Click:Connect(function()
				S.Active = wName
				titleLbl.Text = wName .. " // WORKSHOP STUDIO"
				S.Part = "All Parts"
				partCycler.SetChoices({ "All Parts" }, "All Parts")
				updatePartLabel()
				populateWeapons()
				refreshToggle()
				Workshop.OnWeaponSelected:Fire(wName)
			end))
		end
	end

	------------------------------------------------------------------ preview orbit
	maid:Give(vpFrame.InputBegan:Connect(function(inp)
		if isPointerStart(inp) then
			S.Dragging = true
			S.LastPos = inp.Position
			local conn
			conn = inp.Changed:Connect(function()
				if inp.UserInputState == Enum.UserInputState.End then
					S.Dragging = false
					maid:Remove(conn)
				end
			end)
			maid:Give(conn)
		end
	end))
	maid:Give(vpFrame.MouseEnter:Connect(function() S.HoverPreview = true end))
	maid:Give(vpFrame.MouseLeave:Connect(function() S.HoverPreview = false end))
	window:_addMoveHandler(function(inp)
		if S.Dragging and isPointerMove(inp) then
			local delta = inp.Position - (S.LastPos or inp.Position)
			S.LastPos = inp.Position
			S.Yaw = S.Yaw - delta.X * 0.012
			S.Pitch = math.clamp(S.Pitch + delta.Y * 0.012, -1.2, 1.2)
		elseif inp.UserInputType == Enum.UserInputType.MouseWheel and window:IsVisible() and window.ActiveTab == "WORKSHOP" then
			-- source quirk #4: the source zoomed on any wheel input while this tab was open (even over the controls)
			if (not fixQuirks) or S.HoverPreview then
				S.Dist = math.clamp(S.Dist - inp.Position.Z * 0.35, 1.5, 8.0)
			end
		end
	end)

	function Workshop:_render(dt)
		if not S.Dragging then S.Yaw = S.Yaw + dt * 0.5 end
		local cf = CFrame.new(S.Center) * CFrame.Angles(0, S.Yaw, 0) * CFrame.Angles(S.Pitch, 0, 0) * CFrame.new(0, 0, S.Dist)
		cam.CFrame = CFrame.lookAt(cf.Position, S.Center)
		S.FxAcc += dt
		if S.FxAcc >= 0.05 then
			S.FxAcc = 0
			local handler = S.TickHandler
			if handler then
				local ok, err = pcall(handler, world, os.clock())
				if not ok then warn(("[%s] Workshop preview tick handler error: %s"):format(LIB, tostring(err))) end
			end
		end
	end

	------------------------------------------------------------------ public API
	function Workshop:SetWeapons(list)
		assert(type(list) == "table", LIB .. ": Workshop:SetWeapons expects an array of strings")
		if window._destroyed then return end
		local names = {}
		for _, n in ipairs(list) do
			if type(n) == "string" then table.insert(names, n) end
		end
		S.Weapons = names
		populateWeapons()
	end

	--- status = { Enabled = bool, Dirty = bool }   ([ON] / * markers in the weapon list)
	function Workshop:SetWeaponStatus(name, st)
		if window._destroyed then return end
		assert(type(name) == "string", LIB .. ": weapon name must be a string")
		S.Status[name] = st and { Enabled = st.Enabled == true, Dirty = st.Dirty == true } or nil
		populateWeapons()
		if name == S.Active then refreshToggle() end
	end

	--- Silent: updates title, list highlight and toggle text; does not fire OnWeaponSelected.
	function Workshop:SetActiveWeapon(name)
		if window._destroyed then return end
		assert(type(name) == "string", LIB .. ": weapon name must be a string")
		S.Active = name
		titleLbl.Text = name .. " // WORKSHOP STUDIO"
		populateWeapons()
		refreshToggle()
	end

	function Workshop:GetActiveWeapon() return S.Active end
	function Workshop:GetActivePart() return S.Part end

	--- parts: array of names (should start with "All Parts"); active: optional selected part.
	function Workshop:SetParts(parts, active)
		assert(type(parts) == "table", LIB .. ": Workshop:SetParts expects an array of strings")
		if window._destroyed then return end
		local found = false
		for _, p in ipairs(parts) do
			if p == (active or S.Part) then found = true break end
		end
		S.Part = found and (active or S.Part) or "All Parts"
		partCycler.SetChoices(parts, S.Part)
		updatePartLabel()
	end

	--- Silent. values = { Material, Texture, ColorFx, Reflectance, Transparency, CustomAssetId, Color }
	function Workshop:SetPartValues(values)
		if window._destroyed then return end
		values = values or {}
		matCycler.Set(values.Material or "Original")
		texCycler.Set(values.Texture or "None")
		fxCycler.Set(values.ColorFx or "None")
		reflStepper.Set(values.Reflectance or 0)
		transStepper.Set(values.Transparency or 0)
		customInput.Text = values.CustomAssetId or ""
		setHexText(values.Color)
	end

	--- Silent.
	function Workshop:SetAura(style, intensity)
		if window._destroyed then return end
		auraCycler.Set(style or "None")
		auraIntensity.Set(intensity or 1.0)
	end

	function Workshop:SetTracer(effect, colorName)
		if window._destroyed then return end
		tracerCycler.Set(effect or "None")
		if colorName then tracerColorCycler.Set(colorName) end
	end

	function Workshop:SetTextureChoices(list)
		assert(type(list) == "table", LIB .. ": Workshop:SetTextureChoices expects an array of strings")
		if window._destroyed then return end
		local good = { "None" }
		for _, n in ipairs(list) do
			if type(n) == "string" and n ~= "None" then table.insert(good, n) end
		end
		texCycler.SetChoices(good, "None")
		texNote.Text = (#good > 1)
			and (("%d built-in wraps verified. Paste your own asset ID above for more."):format(#good - 1))
			or "No built-in wraps load right now - paste your own texture asset ID above."
	end

	--- Show a model you built (a Model with parts). The library takes ownership and destroys it when replaced.
	-- options = { LightColor = Color3 }
	function Workshop:SetPreview(model, options)
		if window._destroyed then
			if typeof(model) == "Instance" then model:Destroy() end
			return
		end
		for _, ch in ipairs(world:GetChildren()) do ch:Destroy() end
		if typeof(model) ~= "Instance" then return end
		options = options or {}
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
			end
		end
		local light = Instance.new("PointLight")
		light.Name = "PreviewLight"
		light.Brightness = 2.0
		light.Range = 25
		light.Color = options.LightColor or Color3.fromRGB(240, 240, 255)
		light.Parent = (model:IsA("Model") and model.PrimaryPart) or model:FindFirstChildWhichIsA("BasePart") or model
		model.Parent = world
		if model:IsA("Model") then
			local ok, cf, sz = pcall(function() return model:GetBoundingBox() end)
			if ok and cf and sz then
				pcall(function() model:PivotTo(model:GetPivot() - cf.Position) end)
				S.Center = Vector3.zero
				local maxDim = math.max(sz.X, sz.Y, sz.Z, 1.0)
				S.Dist = math.clamp(maxDim * 1.5, 2.5, 6.5)
			end
		end
	end

	function Workshop:ClearPreview()
		if window._destroyed then return end
		for _, ch in ipairs(world:GetChildren()) do ch:Destroy() end
	end

	--- Optional ~20 Hz callback while this tab is visible: handler(worldModel, os.clock()). Pass nil to remove.
	function Workshop:SetPreviewTickHandler(fn)
		assert(fn == nil or type(fn) == "function", LIB .. ": handler must be a function or nil")
		S.TickHandler = fn
	end

	function Workshop:_cleanup()
		for _, ch in ipairs(world:GetChildren()) do pcall(function() ch:Destroy() end) end
	end

	populateWeapons()
	refreshToggle()
	return Workshop
end

--------------------------------------------------------------------------------
-- Window
--------------------------------------------------------------------------------
local Window = {}
Window.__index = Window

local TAB_NAMES = { "SKINS", "CASES", "WORKSHOP", "CONFIGS" }
local activeWindow = nil

local function resolveParent(options)
	if options.ParentResolver ~= nil then
		assert(type(options.ParentResolver) == "function", LIB .. ": options.ParentResolver must be a function")
		local ok, result = pcall(options.ParentResolver)
		if ok and typeof(result) == "Instance" then
			return result
		end
		warn(("[%s] ParentResolver did not return an Instance (%s); falling back to PlayerGui"):format(LIB, tostring(result)))
	end
	local player = Players.LocalPlayer
	if not player then
		error(LIB .. ": the UI must be created from a client context (Players.LocalPlayer is nil)", 0)
	end
	return player:WaitForChild("PlayerGui")
end

function Window:IsVisible()
	return (not self._destroyed) and self.Frame.Visible
end

function Window:SetVisible(visible)
	if self._destroyed then return end
	visible = visible and true or false
	if self.Frame.Visible == visible then return end
	self.Frame.Visible = visible
	self:_syncRender()
	self.OnVisibilityChanged:Fire(visible)
end

function Window:Toggle()
	self:SetVisible(not self:IsVisible())
end

function Window:SwitchTab(tabName)
	if self._destroyed then return end
	if not self._pages[tabName] then
		warn(("[%s] unknown tab '%s'"):format(LIB, tostring(tabName)))
		return
	end
	local C = self.Theme
	self.ActiveTab = tabName
	for name, pg in pairs(self._pages) do
		pg.Visible = (name == tabName)
		local btn = self._tabButtons[name]
		if btn then
			local on = (name == tabName)
			btn.BackgroundColor3 = on and C.CARD_ALT or C.SIDE
			setBorder(self, btn, on and C.ACCENT or C.BORDER)
			btn.TextColor3 = on and C.TEXT or C.TEXT_DIM
		end
	end
	self:_syncRender()
	self.OnTabChanged:Fire(tabName)
end

--- Manual zoom for the whole window. SetScale(nil) returns to automatic fit-to-screen.
function Window:SetScale(scale)
	if self._destroyed then return end
	assert(scale == nil or (type(scale) == "number" and scale > 0), LIB .. ": Window:SetScale expects a positive number or nil")
	self._userScale = scale
	self._updateScale()
end

function Window:GetScale()
	return self._destroyed and 1 or self._uiScale.Scale
end

--- Header status text. color defaults to ACCENT (like the source's notifyStatus).
function Window:SetStatus(message, color)
	if self._destroyed then return end
	self._statusLabel.Text = tostring(message)
	self._statusLabel.TextColor3 = color or self.Theme.ACCENT
end

-- text only, colour untouched (used by the CASES header like the source's updateHeaders)
function Window:_setStatusText(message)
	if self._destroyed then return end
	self._statusLabel.Text = tostring(message)
end

function Window:_addMoveHandler(fn)
	table.insert(self._moveHandlers, fn)
end

function Window:_syncRender()
	local need = (not self._destroyed) and self.Frame.Visible and (self.ActiveTab == "SKINS" or self.ActiveTab == "WORKSHOP")
	if need and not self._renderConn then
		self._renderConn = RunService.RenderStepped:Connect(function(dt)
			if self._destroyed then return end
			if self.ActiveTab == "SKINS" then
				self.Skins:_render(dt)
			elseif self.ActiveTab == "WORKSHOP" then
				self.Workshop:_render(dt)
			end
		end)
		self.Maid:Give(self._renderConn)
	elseif (not need) and self._renderConn then
		self.Maid:Remove(self._renderConn)
		self._renderConn = nil
	end
end

function Window:Destroy()
	if self._destroyed then return end
	self._destroyed = true
	if activeWindow == self then activeWindow = nil end
	self.OnDestroying:Fire()
	if self.Skins then pcall(function() self.Skins:_cleanup() end) end
	if self.Workshop then pcall(function() self.Workshop:_cleanup() end) end
	self.Maid:Destroy() -- disconnects everything, then destroys the ScreenGui (given first => destroyed last)
	for _, s in ipairs(self._signals) do s:Destroy() end
	self._signals = {}
end

--------------------------------------------------------------------------------
-- Library.new
--------------------------------------------------------------------------------
--- options (all optional):
--   Brand = "UNBRANDED", GuiName = "unbranded", Theme = { token = value },
--   ToggleKeys = { Enum.KeyCode.RightShift, Enum.KeyCode.Insert }, StartVisible = true,
--   ParentResolver = function() return Instance end,   -- e.g. an executor adapter you inject yourself
--   ReplaceExisting = true, FixSourceQuirks = false,
--   AutoScale = true, MaxScale = 1, MinScale = 0.3, ScaleMargin = 8,   -- shrink the window to fit small screens
--   Skins = { PreviewProvider, ThumbnailResolver, Groups, RarityFilters, InitialGroup, InitialWeapon, AutoMarkActive, AutoSelectFirst },
--   Cases = { ThumbnailResolver, Filters },
--   Workshop = { Materials, ColorFx, Palette, Presets, AuraStyles, TracerEffects, TracerColors, InitialWeapon },
--   Configs = { StorageLabel }
function Library.new(options)
	if options == nil then options = {} end
	assert(type(options) == "table", LIB .. ": Library.new expects an options table")

	local brand = options.Brand == nil and "UNBRANDED" or options.Brand
	assert(type(brand) == "string", LIB .. ": options.Brand must be a string")
	local guiName = options.GuiName == nil and "unbranded" or options.GuiName
	assert(type(guiName) == "string", LIB .. ": options.GuiName must be a string")
	local toggleKeys = options.ToggleKeys or { Enum.KeyCode.RightShift, Enum.KeyCode.Insert }
	assert(type(toggleKeys) == "table", LIB .. ": options.ToggleKeys must be an array of Enum.KeyCode")
	local keySet = {}
	for _, k in ipairs(toggleKeys) do
		assert(typeof(k) == "EnumItem" and k.EnumType == Enum.KeyCode, LIB .. ": options.ToggleKeys entries must be Enum.KeyCode values")
		keySet[k] = true
	end
	for _, section in ipairs({ "Skins", "Cases", "Workshop", "Configs" }) do
		if options[section] ~= nil then
			assert(type(options[section]) == "table", LIB .. (": options.%s must be a table"):format(section))
		end
	end

	if activeWindow and options.ReplaceExisting ~= false then
		activeWindow:Destroy()
	end

	local C = buildTheme(options.Theme)
	local maid = Maid.new()
	local UI = makeUI(C, maid)

	local self = setmetatable({}, Window)
	self.Theme = C
	self.Maid = maid
	self.UI = UI
	self.FixQuirks = options.FixSourceQuirks == true
	self.ActiveTab = "SKINS"
	self._destroyed = false
	self._signals = {}
	self._moveHandlers = {}
	self._pages = {}
	self._tabButtons = {}
	self._newSignal = function(name)
		local s = Signal.new(name)
		table.insert(self._signals, s)
		return s
	end
	self.OnTabChanged = self._newSignal("Window.OnTabChanged")               -- (tabName)
	self.OnVisibilityChanged = self._newSignal("Window.OnVisibilityChanged") -- (boolean)
	self.OnDestroying = self._newSignal("Window.OnDestroying")               -- ()

	-- root ScreenGui
	local gui = Instance.new("ScreenGui")
	gui.Name = guiName
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	maid:Give(gui)
	self.Gui = gui

	-- one shared InputChanged router for every drag / orbit / slider
	maid:Give(UserInputService.InputChanged:Connect(function(input)
		for _, handler in ipairs(self._moveHandlers) do
			handler(input)
		end
	end))

	-- main window
	local win = UI.frame(gui, {
		Name = "MainWindow", Color = C.BG,
		Size = UDim2.fromOffset(880, 560), Pos = UDim2.new(0.5, 0, 0.5, 0),
		Clip = true, Z = 10,
	})
	win.AnchorPoint = Vector2.new(0.5, 0.5) -- same place as (0.5,-440,0.5,-280); lets UIScale shrink around the centre
	UI.addCorner(win, 6)
	UI.addStroke(win, C.BORDER, 1)
	UI.addGradient(win, C.WINDOW_GRAD_TOP, C.WINDOW_GRAD_BOTTOM, 45)
	self.Frame = win

	-- Fit-to-screen: the whole 880x560 layout is scaled uniformly (nothing is re-flowed).
	local autoScale = options.AutoScale ~= false
	local maxScale = options.MaxScale or 1
	local minScale = options.MinScale or 0.3
	local scaleMargin = options.ScaleMargin or 8
	assert(type(maxScale) == "number" and maxScale > 0, LIB .. ": options.MaxScale must be a positive number")
	assert(type(minScale) == "number" and minScale > 0 and minScale <= maxScale, LIB .. ": options.MinScale must be in (0, MaxScale]")
	local uiScale = Instance.new("UIScale")
	uiScale.Name = "FitScale"
	uiScale.Parent = win
	self._uiScale = uiScale
	self._userScale = nil
	function self._updateScale()
		if self._destroyed then return end
		if self._userScale then
			uiScale.Scale = self._userScale
			return
		end
		if not autoScale then
			uiScale.Scale = 1
			return
		end
		local vp = gui.AbsoluteSize
		if vp.X <= 0 or vp.Y <= 0 then return end
		local fit = math.min((vp.X - scaleMargin * 2) / 880, (vp.Y - scaleMargin * 2) / 560)
		uiScale.Scale = math.clamp(math.min(fit, maxScale), minScale, maxScale)
	end
	maid:Give(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() self._updateScale() end))

	-- generic pointer drag helper (drag only starts from `handle`)
	local function makeDrag(handle, target)
		local active, startInput, startPos = false, nil, nil
		maid:Give(handle.InputBegan:Connect(function(input)
			if isPointerStart(input) then
				active = true
				startInput = input.Position
				startPos = target.Position
				local conn
				conn = input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						active = false
						maid:Remove(conn)
					end
				end)
				maid:Give(conn)
			end
		end))
		self:_addMoveHandler(function(input)
			if active and isPointerMove(input) then
				local delta = input.Position - startInput
				target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			end
		end)
	end

	-- floating toggle pill (draggable)
	local pill = Instance.new("TextButton")
	pill.Name = "MobileToggle"
	pill.BackgroundColor3 = C.PILL_BG
	pill.BorderSizePixel = 0
	pill.Font = C.FONT
	pill.Text = brand
	pill.TextColor3 = C.TEXT
	pill.TextSize = 11
	pill.Size = UDim2.fromOffset(104, 30)
	pill.Position = UDim2.new(0, 16, 0.5, -15)
	pill.ZIndex = 9999
	pill.Parent = gui
	UI.addCorner(pill, 4)
	UI.addStroke(pill, C.BORDER_HI, 1)
	UI.addGradient(pill, C.PILL_GRAD_TOP, C.PILL_GRAD_BOTTOM, 90)
	makeDrag(pill, pill)
	UI.onClick(pill, function() self:Toggle() end)
	self.TogglePill = pill

	-- header (the only region that drags the window)
	local header = UI.frame(win, { Color = C.SIDE, Size = UDim2.new(1, 0, 0, 42), Pos = UDim2.fromOffset(0, 0) })
	UI.frame(header, { Color = C.BORDER, Size = UDim2.new(1, 0, 0, 1), Pos = UDim2.new(0, 0, 1, -1) })
	UI.addGradient(header, C.HEADER_GRAD_TOP, C.HEADER_GRAD_BOTTOM, 90)
	makeDrag(header, win)

	UI.label(header, { Text = brand, TextColor = C.TEXT, TextSize = 13, Size = UDim2.fromOffset(120, 42), Pos = UDim2.fromOffset(14, 0) })

	local tabCont = UI.frame(header, { Trans = 1, Size = UDim2.new(0, 420, 1, 0), Pos = UDim2.fromOffset(140, 0) })
	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.Padding = UDim.new(0, 6)
	tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	tabLayout.Parent = tabCont

	local body = UI.frame(win, { Color = C.BG, Size = UDim2.new(1, 0, 1, -42), Pos = UDim2.fromOffset(0, 42) })

	for _, tName in ipairs(TAB_NAMES) do
		local pg = UI.frame(body, { Name = "Page_" .. tName, Color = C.BG, Size = UDim2.fromScale(1, 1), Pos = UDim2.fromOffset(0, 0) })
		pg.Visible = (tName == "SKINS")
		self._pages[tName] = pg
		local first = (tName == "SKINS")
		local tBtn = UI.button(tabCont, {
			Text = tName,
			Color = first and C.CARD_ALT or C.SIDE,
			BorderColor = first and C.ACCENT or C.BORDER,
			TextColor = first and C.TEXT or C.TEXT_DIM,
			TextSize = 10,
			Size = UDim2.fromOffset(88, 26),
		})
		self._tabButtons[tName] = tBtn
		UI.onClick(tBtn, function() self:SwitchTab(tName) end)
	end

	local statusLbl = UI.label(header, {
		Text = "READY", TextColor = C.TEXT_DIM, TextSize = 10, XAlign = Enum.TextXAlignment.Right,
		Size = UDim2.new(0, 220, 1, 0), Pos = UDim2.new(1, -260, 0, 0),
	})
	self._statusLabel = statusLbl

	local closeBtn = UI.button(header, {
		Text = "X", Color = C.CARD_ALT, BorderColor = C.BORDER, TextColor = C.TEXT_DIM, TextSize = 10,
		Size = UDim2.fromOffset(26, 26), Pos = UDim2.new(1, -34, 0, 8),
	})
	UI.onClick(closeBtn, function() self:SetVisible(false) end)

	-- pages
	self.Skins = buildSkins(self, self._pages.SKINS, options.Skins or {})
	self.Cases = buildCases(self, self._pages.CASES, options.Cases or {})
	self.Workshop = buildWorkshop(self, self._pages.WORKSHOP, options.Workshop or {})
	self.Configs = buildConfigs(self, self._pages.CONFIGS, options.Configs or {})

	-- visibility hotkeys (processed input, e.g. typing in a TextBox, is ignored)
	maid:Give(UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		if keySet[input.KeyCode] then
			self:Toggle()
		end
	end))

	-- parent last so the finished tree appears at once
	gui.Parent = resolveParent(options)
	self._updateScale()

	if options.StartVisible == false then
		win.Visible = false
	end

	local defaultKeys = (#toggleKeys == 2 and keySet[Enum.KeyCode.RightShift] and keySet[Enum.KeyCode.Insert])
	if defaultKeys then
		self:SetStatus(("READY // RIGHT-SHIFT OR TAP [%s] TO TOGGLE"):format(brand), C.ACCENT)
	else
		local names = {}
		for _, k in ipairs(toggleKeys) do table.insert(names, string.upper(k.Name)) end
		self:SetStatus(("READY // %s OR TAP [%s] TO TOGGLE"):format(table.concat(names, " / "), brand), C.ACCENT)
	end

	self:_syncRender()
	activeWindow = self
	return self
end

--- Alias matching the documented API shape: Library:CreateWindow(options)
function Library:CreateWindow(options)
	return Library.new(options)
end

return Library
