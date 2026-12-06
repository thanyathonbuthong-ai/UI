--------------------------------------------------------------------------------
-- UnbrandedUI Library v1.0
-- Standalone UI library extracted from "UNBRANDED" BloxStrike Skin Changer
-- (source: SkinChangerBS.lua, ui sections at lines 81-449 and 1739-1917).
--
-- Place as a ModuleScript. Example usage: see Example.lua / README.md.
-- Target runtime: Roblox client (LocalScript). Studio-safe: executor APIs are
-- feature-detected adapters and are never required.
--------------------------------------------------------------------------------

local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local Library = {
	Version = "1.0.0",
}

--==============================================================================
-- THEME — exact values from source lines 82-116, 1768, 1785, 1816
--==============================================================================
Library.Theme = {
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

	WINDOW_GRADIENT = { Color3.fromRGB(32, 32, 36), Color3.fromRGB(20, 20, 24), 45 },
	HEADER_GRADIENT = { Color3.fromRGB(28, 28, 32), Color3.fromRGB(18, 18, 22), 90 },
	PILL_GRADIENT = { Color3.fromRGB(38, 38, 44), Color3.fromRGB(20, 20, 24), 90 },
	ACTIVE_GREEN = Color3.fromRGB(34, 170, 96),
	ACTIVE_GREEN_BG = Color3.fromRGB(16, 38, 28),

	-- Exact source values (lines 99-115)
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

--==============================================================================
-- MAID — owns connections / instances / cleanup callbacks. Idempotent.
--==============================================================================
function Library.newMaid()
	local maid = {
		_conns = {},
		_insts = {},
		_fns = {},
		Destroyed = false,
	}

	function maid:Give(resource)
		if self.Destroyed then
			-- never leak a resource given to a destroyed maid
			if typeof(resource) == "RBXScriptConnection" then resource:Disconnect() end
			if typeof(resource) == "Instance" then resource:Destroy() end
			return resource
		end
		if typeof(resource) == "RBXScriptConnection" then
			table.insert(self._conns, resource)
		elseif typeof(resource) == "Instance" then
			table.insert(self._insts, resource)
		elseif type(resource) == "function" then
			table.insert(self._fns, resource)
		end
		return resource
	end

	function maid:Clean()
		if self.Destroyed then return end
		self.Destroyed = true
		for _, c in ipairs(self._conns) do pcall(function() c:Disconnect() end) end
		for _, i in ipairs(self._insts) do pcall(function() i:Destroy() end) end
		for _, f in ipairs(self._fns) do pcall(f) end
		self._conns, self._insts, self._fns = {}, {}, {}
	end

	maid.Destroy = maid.Clean
	return maid
end

-- Error boundary: one pcall + warn context per callback invocation.
function Library.safeCall(fn, context, ...)
	if type(fn) ~= "function" then return end
	local ok, err = pcall(fn, ...)
	if not ok then
		warn("[UnbrandedUI callback error: " .. tostring(context or "?") .. "]", err)
	end
end

--==============================================================================
-- GUI PARENT RESOLUTION
-- Studio default: LocalPlayer.PlayerGui. If the host exposes gethui() /
-- syn.protect_gui (executor adapters, mirroring source lines 1750-1755) they are
-- used through pcall feature detection; a custom opts.Parent always wins.
--==============================================================================
function Library.resolveParent(opts)
	opts = opts or {}
	if opts.Parent then return opts.Parent end

	local ok, result = pcall(function()
		local synGui = syn and syn.protect_gui
		if type(synGui) == "function" then return nil end -- handled by caller below
		local gethuiFn = gethui
		if type(gethuiFn) == "function" then
			local okH, hui = pcall(gethuiFn)
			if okH and typeof(hui) == "Instance" then return hui end
		end
		return nil
	end)
	if ok and typeof(result) == "Instance" then return result end

	local player = Players.LocalPlayer
	if player then
		local okP, pg = pcall(function() return player:WaitForChild("PlayerGui", 5) end)
		if okP and pg then return pg end
	end
	-- Last resort (headless/no LocalPlayer contexts): CoreGui or PlayerGui of nil is unsafe; use CoreGui
	local okC, core = pcall(function() return game:GetService("CoreGui") end)
	if okC and core then return core end
	error("[UnbrandedUI] no suitable GUI parent found (client context required)")
end

--==============================================================================
-- PRIMITIVES — identical defaults to source UI.* helpers (lines 313-374)
--==============================================================================
local Controls = {}
Library.Controls = Controls
local C = Library.Theme

-- Helpers — exact source logic (lines 120-130)
Library.Helpers = {}

function Library.Helpers.getRarityColor(r)
	return C.RARITY_COLORS[r] or C.RARITY_COLORS.Stock
end

function Library.Helpers.getWearName(floatVal)
	local f = tonumber(floatVal) or 0
	for _, t in ipairs(C.WEAR_TIERS) do
		if f <= t.max then return t.name, t.short end
	end
	return "Battle-Scarred", "BS"
end

function Controls.addCorner(p, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 4)
	c.Parent = p
	return c
end

function Controls.addStroke(p, col, thick, trans)
	local s = Instance.new("UIStroke")
	s.Color = col or C.BORDER
	s.Thickness = thick or 1
	s.Transparency = trans or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = p
	return s
end

function Controls.addGradient(p, topColor, btmColor, rot)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(topColor or Color3.fromRGB(36, 36, 42), btmColor or Color3.fromRGB(22, 22, 26))
	g.Rotation = rot or 90
	g.Parent = p
	return g
end

function Controls.frame(parent, props)
	props = props or {}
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

function Controls.label(parent, props)
	props = props or {}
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

function Controls.button(parent, props)
	props = props or {}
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
	Controls.addCorner(b, props.Radius or 3)
	if props.BorderColor then Controls.addStroke(b, props.BorderColor, 1) end
	b.Parent = parent
	return b
end

function Controls.textbox(parent, props)
	props = props or {}
	local t = Instance.new("TextBox")
	t.BackgroundColor3 = props.Color or C.INPUT
	t.BorderSizePixel = 0
	t.Font = props.Font or C.FONT
	t.PlaceholderText = props.Placeholder or ""
	t.PlaceholderColor3 = props.PlaceholderColor or C.TEXT_DIM
	t.Text = props.Text or ""
	t.TextColor3 = props.TextColor or C.TEXT
	t.TextSize = props.TextSize or 11
	t.ClearTextOnFocus = props.ClearOnFocus == true
	t.MultiLine = props.MultiLine == true
	t.TextWrapped = props.Wrapped == true
	t.TextXAlignment = props.XAlign or Enum.TextXAlignment.Left
	t.TextYAlignment = props.YAlign or Enum.TextYAlignment.Center
	t.Size = props.Size or UDim2.new(1, -16, 0, 26)
	t.Position = props.Pos or UDim2.fromOffset(8, 6)
	t.ZIndex = props.Z or 1
	if props.Name then t.Name = props.Name end
	Controls.addStroke(t, props.BorderColor or C.BORDER_HI, 1)
	Controls.addCorner(t, props.Radius or 2)
	if props.PadLeft ~= false then
		local p = Instance.new("UIPadding")
		p.PaddingLeft = UDim.new(0, 6)
		if props.PadTop then p.PaddingTop = UDim.new(0, props.PadTop) end
		p.Parent = t
	end
	t.Parent = parent
	return t
end

function Controls.image(parent, props)
	props = props or {}
	local im = Instance.new("ImageLabel")
	im.BackgroundTransparency = 1
	im.ScaleType = props.ScaleType or Enum.ScaleType.Fit
	im.Image = props.Image or ""
	im.Size = props.Size or UDim2.fromOffset(36, 36)
	im.Position = props.Pos or UDim2.fromOffset(0, 0)
	im.ZIndex = props.Z or 1
	if props.Name then im.Name = props.Name end
	im.Parent = parent
	return im
end

-- Vertical list ScrollingFrame (source wScroll / cScroll / catalog pattern)
function Controls.listScroll(parent, props)
	props = props or {}
	local s = Instance.new("ScrollingFrame")
	s.BackgroundTransparency = props.Trans or 1
	s.BackgroundColor3 = props.Color or C.INPUT
	s.BorderSizePixel = 0
	s.ScrollBarThickness = props.ScrollBar or 3
	s.ScrollBarImageColor3 = props.ScrollBarColor or C.ACCENT
	if props.AutomaticCanvas == "X" then
		s.AutomaticCanvasSize = Enum.AutomaticSize.X
	elseif props.AutomaticCanvas == "XY" then
		s.AutomaticCanvasSize = Enum.AutomaticSize.XY
	else
		s.AutomaticCanvasSize = Enum.AutomaticSize.Y
	end
	s.CanvasSize = UDim2.new(0, 0, 0, 0)
	s.ScrollingDirection = props.ScrollingDirection or Enum.ScrollingDirection.Y
	s.Size = props.Size or UDim2.new(1, -10, 1, -32)
	s.Position = props.Pos or UDim2.fromOffset(5, 28)
	if props.Stroke then Controls.addStroke(s, props.Stroke, 1) end
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, props.Padding or 3)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = s
	if props.PadX or props.PadY then
		local p = Instance.new("UIPadding")
		p.PaddingLeft = UDim.new(0, props.PadX or 5)
		p.PaddingRight = UDim.new(0, props.PadX or 5)
		p.PaddingTop = UDim.new(0, props.PadY or 5)
		p.Parent = s
	end
	s.Parent = parent
	return s
end

-- Grid ScrollingFrame (source skin grid, line 1985-1992)
function Controls.gridScroll(parent, props)
	props = props or {}
	local s = Instance.new("ScrollingFrame")
	s.BackgroundColor3 = props.Color or C.INPUT
	s.BorderSizePixel = 0
	s.ScrollBarThickness = props.ScrollBar or 4
	s.ScrollBarImageColor3 = props.ScrollBarColor or C.ACCENT
	s.AutomaticCanvasSize = Enum.AutomaticSize.Y
	s.CanvasSize = UDim2.new(0, 0, 0, 0)
	s.Size = props.Size or UDim2.new(1, -16, 1, -112)
	s.Position = props.Pos or UDim2.fromOffset(8, 106)
	Controls.addStroke(s, props.Stroke or C.BORDER, 1)
	local g = Instance.new("UIGridLayout")
	g.CellPadding = props.CellPadding or UDim2.fromOffset(6, 6)
	g.CellSize = props.CellSize or UDim2.fromOffset(118, 128)
	g.SortOrder = Enum.SortOrder.LayoutOrder
	g.Parent = s
	local p = Instance.new("UIPadding")
	p.PaddingLeft = UDim.new(0, 6)
	p.PaddingRight = UDim.new(0, 6)
	p.PaddingTop = UDim.new(0, 6)
	p.Parent = s
	s.Parent = parent
	return s
end

-- Generic drag helper (source window/pill drag pattern, lines 1787-1832).
-- opts: { Maid = maid, OnMove = function(delta) end }
function Controls.makeDraggable(frame, opts)
	opts = opts or {}
	local maid = opts.Maid or Library.newMaid()
	local dragging, dragStart, startPos = false, nil, nil
	maid:Give(frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			local c
			c = maid:Give(input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					if c then c:Disconnect() end
				end
			end))
		end
	end))
	maid:Give(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			if opts.OnMove then
				Library.safeCall(opts.OnMove, "drag", delta, startPos)
			else
				frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			end
		end
	end))
end

-- Click helper that registers into a Maid (ownership + cleanup)
function Controls.bindClick(button, maid, fn)
	local conn = button.MouseButton1Click:Connect(function()
		Library.safeCall(fn, "Click:" .. tostring(button.Text or button.Name), nil)
	end)
	if maid then maid:Give(conn) end
	return conn
end

-- Active/inactive restyle for selectable buttons (exact source restyle values)
-- opts: { On = {Bg=,Border=,Text=}, Off = {Bg=,Border=,Text=} }
function Controls.styleActive(btn, on, opts)
	opts = opts or {}
	local onS = opts.On or { Bg = C.ACCENT_DIM, Border = C.ACCENT, Text = C.ACCENT }
	local offS = opts.Off or { Bg = C.CARD, Border = C.BORDER, Text = C.TEXT_DIM }
	local s = on and onS or offS
	btn.BackgroundColor3 = s.Bg
	btn.BorderColor3 = s.Border
	btn.TextColor3 = s.Text
end

--==============================================================================
-- CYCLER — source UI.cycler (lines 375-417); adds Get() and silent Set()
--==============================================================================
function Controls.Cycler(parent, props)
	props = props or {}
	local row = Controls.frame(parent, { Color = C.CARD, Size = UDim2.new(1, 0, 0, 26) })
	Controls.addStroke(row, C.BORDER, 1)
	Controls.addCorner(row, 2)
	local titleW = props.TitleWidth or 80
	Controls.label(row, { Text = props.Title or "", TextColor = C.TEXT_DIM, TextSize = 9, Size = UDim2.fromOffset(titleW, 26), Pos = UDim2.fromOffset(6, 0) })
	local prevBtn = Controls.button(row, { Text = "<", Color = C.CARD_ALT, BorderColor = C.BORDER, TextColor = C.TEXT_DIM, TextSize = 10, Size = UDim2.fromOffset(18, 18), Pos = UDim2.fromOffset(titleW + 8, 4) })
	local valLbl = Controls.label(row, { Text = props.Current or "None", TextColor = props.TextColor or C.TEXT, TextSize = 10, XAlign = Enum.TextXAlignment.Center, Size = UDim2.new(1, -(titleW + 56), 1, 0), Pos = UDim2.fromOffset(titleW + 28, 0) })
	local nextBtn = Controls.button(row, { Text = ">", Color = C.CARD_ALT, BorderColor = C.BORDER, TextColor = C.TEXT_DIM, TextSize = 10, Size = UDim2.fromOffset(18, 18), Pos = UDim2.new(1, -24, 0, 4) })

	local choices = props.Choices or {}
	local idx = 1
	for i, c in ipairs(choices) do
		if c == props.Current then idx = i break end
	end

	local self = {}
	local function setIndex(newIdx, fire)
		if #choices == 0 then return end
		idx = ((newIdx - 1) % #choices) + 1
		local sel = choices[idx]
		valLbl.Text = tostring(sel)
		if fire ~= false and props.OnChanged then
			Library.safeCall(props.OnChanged, "Cycler:" .. tostring(props.Title), sel)
		end
	end

	Controls.bindClick(prevBtn, props.Maid, function() setIndex(idx - 1) end)
	Controls.bindClick(nextBtn, props.Maid, function() setIndex(idx + 1) end)

	function self.Get() return choices[idx] end
	function self.Set(val) -- silent (display only), like source
		for i, c in ipairs(choices) do
			if c == val then
				idx = i
				valLbl.Text = tostring(val)
				break
			end
		end
	end
	function self.SetChoices(newChoices, defaultVal)
		choices = newChoices or {}
		idx = 1
		if defaultVal then
			for i, c in ipairs(choices) do
				if c == defaultVal then idx = i break end
			end
		end
		valLbl.Text = tostring(choices[idx] or "None")
	end
	self.Frame = row
	return self
end

--==============================================================================
-- STEPPER — source UI.stepper (lines 418-448); adds Get() and silent Set()
--==============================================================================
function Controls.Stepper(parent, props)
	props = props or {}
	local row = Controls.frame(parent, { Color = C.CARD, Size = UDim2.new(1, 0, 0, 26) })
	Controls.addStroke(row, C.BORDER, 1)
	Controls.addCorner(row, 2)
	local titleW = props.TitleWidth or 80
	Controls.label(row, { Text = props.Title or "", TextColor = C.TEXT_DIM, TextSize = 9, Size = UDim2.fromOffset(titleW, 26), Pos = UDim2.fromOffset(6, 0) })
	local subBtn = Controls.button(row, { Text = "-", Color = C.CARD_ALT, BorderColor = C.BORDER, TextColor = C.TEXT_DIM, TextSize = 10, Size = UDim2.fromOffset(18, 18), Pos = UDim2.fromOffset(titleW + 8, 4) })
	local valLbl = Controls.label(row, { Text = string.format(props.Format or "%.2f", props.Value or 0), TextColor = props.TextColor or C.TEXT, TextSize = 10, XAlign = Enum.TextXAlignment.Center, Size = UDim2.new(1, -(titleW + 56), 1, 0), Pos = UDim2.fromOffset(titleW + 28, 0) })
	local addBtn = Controls.button(row, { Text = "+", Color = C.CARD_ALT, BorderColor = C.BORDER, TextColor = C.TEXT_DIM, TextSize = 10, Size = UDim2.fromOffset(18, 18), Pos = UDim2.new(1, -24, 0, 4) })

	local curVal = props.Value or 0
	local minVal = props.Min or 0
	local maxVal = props.Max or 100
	local step = props.Step or 1
	local self = {}

	local function render()
		valLbl.Text = string.format(props.Format or "%.2f", curVal)
	end
	local function setVal(v, fire)
		curVal = math.clamp(v, minVal, maxVal)
		render()
		if fire ~= false and props.OnChanged then
			Library.safeCall(props.OnChanged, "Stepper:" .. tostring(props.Title), curVal)
		end
	end

	Controls.bindClick(subBtn, props.Maid, function() setVal(curVal - step) end)
	Controls.bindClick(addBtn, props.Maid, function() setVal(curVal + step) end)

	function self.Get() return curVal end
	function self.Set(v) -- silent (display only), like source
		curVal = math.clamp(v or 0, minVal, maxVal)
		render()
	end
	self.Frame = row
	return self
end

--==============================================================================
-- TOGGLE BUTTON — the LIVE APPLY / KILLTRAK / ENABLE pattern
-- (restyle values from source lines 2537-2545, 3288-3303)
-- opts: { TextOn, TextOff, On={Bg,Border,Text}, Off={Bg,Border,Text}, Default, OnChanged(value) }
--==============================================================================
function Controls.ToggleButton(parent, props)
	props = props or {}
	local onS = props.On or { Bg = C.ACCENT_DIM, Border = C.ACCENT, Text = C.ACCENT }
	local offS = props.Off or { Bg = C.CARD_ALT, Border = C.BORDER, Text = C.TEXT_DIM }
	local btn = Controls.button(parent, {
		Text = props.Default and props.TextOn or props.TextOff,
		Color = props.Default and onS.Bg or offS.Bg,
		BorderColor = props.Default and onS.Border or offS.Border,
		TextColor = props.Default and onS.Text or offS.Text,
		TextSize = props.TextSize or 9,
		Size = props.Size or UDim2.new(1, -6, 0, 24),
		Pos = props.Pos or UDim2.fromOffset(3, 3),
	})
	local value = props.Default == true

	local function render()
		btn.Text = value and props.TextOn or props.TextOff
		btn.BackgroundColor3 = value and onS.Bg or offS.Bg
		btn.BorderColor3 = value and onS.Border or offS.Border
		btn.TextColor3 = value and onS.Text or offS.Text
	end

	local self = {}
	function self.Get() return value end
	function self.Set(v, fire)
		v = v == true
		if v == value and fire ~= true then return v end
		value = v
		render()
		if fire ~= false and props.OnChanged then
			Library.safeCall(props.OnChanged, "Toggle:" .. tostring(props.TextOn), value)
		end
		return value
	end
	Controls.bindClick(btn, props.Maid, function() self.Set(not value) end)
	self.Button = btn
	return self
end

--==============================================================================
-- FLOAT BAR — draggable float/value bar (source FloatBarBg, lines 2031-2034,
-- 2383-2401). 12px INPUT bar, BORDER_HI stroke, ACCENT fill (min 0.01 scale).
-- props: { Height, FillMin, OnChanged(rel), OnRelease() }
--==============================================================================
function Controls.FloatBar(parent, props)
	props = props or {}
	local bg = Controls.frame(parent, { Color = C.INPUT, Size = props.Size or UDim2.new(1, -12, 0, 12), Pos = props.Pos or UDim2.fromOffset(6, 22) })
	Controls.addStroke(bg, C.BORDER_HI, 1)
	local fill = Controls.frame(bg, { Color = props.FillColor or C.ACCENT, Size = UDim2.fromScale(props.FillMin or 0.01, 1) })

	local self = { Frame = bg, Fill = fill, Min = props.Min or 0, Max = props.Max or 1 }
	local function upd(absX)
		local rel = math.clamp((absX - bg.AbsolutePosition.X) / math.max(bg.AbsoluteSize.X, 1), 0, 1)
		fill.Size = UDim2.fromScale(math.clamp(rel, props.FillMin or 0.01, 1), 1)
		Library.safeCall(props.OnChanged, "FloatBar", rel)
	end
	local dragging = false
	local maid = props.Maid or Library.newMaid()
	maid:Give(bg.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			upd(inp.Position.X)
			local c
			c = maid:Give(inp.Changed:Connect(function()
				if inp.UserInputState == Enum.UserInputState.End then
					dragging = false
					if c then c:Disconnect() end
					Library.safeCall(props.OnRelease, "FloatBar")
				end
			end))
		end
	end))
	maid:Give(UserInputService.InputChanged:Connect(function(inp)
		if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			upd(inp.Position.X)
		end
	end))
	function self.SetRel(rel)
		fill.Size = UDim2.fromScale(math.clamp(rel, props.FillMin or 0.01, 1), 1)
	end
	function self.IsDragging() return dragging end
	return self
end

--==============================================================================
-- COLOR PARSER — source lines 3015-3026 ("#FFAA00" / "255,170,0")
--==============================================================================
function Controls.parseColor(s)
	s = tostring(s or ""):gsub("%s", "")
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

--==============================================================================
-- 3D VIEWPORT — source Skins inspect viewport (1996-2030, 2404-2430) and
-- Workshop preview (2863-2879, 3222-3264) merged. Orbit drag, wheel zoom,
-- auto spin, fallback image, empty caption, OnBuildModel hook.
-- opts: { Fov, Ambient, LightDirection, SpinSpeed, SpinDefault, PitchClamp,
--         DragYaw, DragPitch, DistClamp = {min,max}, ZoomClamp, Maid,
--         IsVisible = function() -> bool, OnBuildModel = function(ctx) -> Instance }
--==============================================================================
function Controls.Viewport(parent, props)
	props = props or {}
	local maid = props.Maid or Library.newMaid()
	local box = Controls.frame(parent, { Name = props.Name or "ViewportBox", Color = C.SIDE, Size = props.Size or UDim2.new(1, -16, 0, 210), Pos = props.Pos or UDim2.fromOffset(8, 8), Clip = true })
	if props.Bordered ~= false then
		Controls.addStroke(box, C.BORDER_HI, 1)
	end
	Controls.addCorner(box, 2)

	local vpf = Instance.new("ViewportFrame")
	vpf.BackgroundTransparency = 1
	vpf.BorderSizePixel = 0
	vpf.Size = UDim2.fromScale(1, 1)
	vpf.Ambient = props.Ambient or Color3.fromRGB(180, 180, 195)
	vpf.LightColor = Color3.fromRGB(255, 255, 255)
	vpf.LightDirection = props.LightDirection or Vector3.new(-1, -1, -1)
	vpf.Parent = box
	local world = Instance.new("WorldModel")
	world.Parent = vpf
	local cam = Instance.new("Camera")
	cam.FieldOfView = props.Fov or 38
	cam.Parent = vpf
	vpf.CurrentCamera = cam

	local fb = Instance.new("ImageLabel")
	fb.BackgroundTransparency = 1
	fb.ScaleType = Enum.ScaleType.Fit
	fb.Size = UDim2.fromOffset(48, 48)
	fb.Position = UDim2.new(1, -54, 1, -54)
	fb.Visible = false
	fb.Parent = box

	local title = Controls.label(box, { Text = "", TextColor = C.TEXT, TextSize = 11, Size = UDim2.new(1, -64, 0, 16), Pos = UDim2.new(0, 8, 1, -34), Z = 5 })
	local sub = Controls.label(box, { Text = "", TextColor = C.TEXT_DIM, TextSize = 9, Size = UDim2.new(1, -64, 0, 14), Pos = UDim2.new(0, 8, 1, -18), Z = 5 })
	local empty = Controls.label(box, { Text = props.EmptyText or "3D PREVIEW UNAVAILABLE FOR THIS ITEM", TextColor = C.TEXT_DIM, TextSize = 10, XAlign = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), Z = 2 })
	empty.Visible = false

	local st = {
		OrbitYaw = 0.55, OrbitPitch = 0.22, OrbitDist = 4, OrbitCenter = Vector3.zero,
		OrbitDragging = false, OrbitLastPos = nil,
		SpinEnabled = props.SpinDefault ~= false,
		SpinSpeed = props.SpinSpeed or 0.55,
		PitchClamp = props.PitchClamp or 1.1,
		DragYaw = props.DragYaw or 0.012,
		DragPitch = props.DragPitch or 0.01,
		ZoomClamp = props.ZoomClamp or { 0.8, 16 },
	}

	-- Orbit drag (source 2404-2411 / 3222-3234)
	maid:Give(box.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			st.OrbitDragging = true
			st.OrbitLastPos = inp.Position
			local c
			c = maid:Give(inp.Changed:Connect(function()
				if inp.UserInputState == Enum.UserInputState.End then
					st.OrbitDragging = false
					if c then c:Disconnect() end
				end
			end))
		end
	end))

	-- Drag rotate + wheel zoom (source 2412-2424 / 3236-3245)
	maid:Give(UserInputService.InputChanged:Connect(function(inp)
		if st.OrbitDragging and st.OrbitLastPos and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local d = inp.Position - st.OrbitLastPos
			st.OrbitLastPos = inp.Position
			st.OrbitYaw = st.OrbitYaw - d.X * st.DragYaw
			st.OrbitPitch = math.clamp(st.OrbitPitch + d.Y * st.DragPitch, -st.PitchClamp, st.PitchClamp)
		elseif inp.UserInputType == Enum.UserInputType.MouseWheel and (not props.IsVisible or props.IsVisible()) then
			local mp = UserInputService:GetMouseLocation()
			local ap, as = box.AbsolutePosition, box.AbsoluteSize
			if props.ZoomAnywhere or (mp.X >= ap.X and mp.X <= ap.X + as.X and mp.Y >= ap.Y and mp.Y <= ap.Y + as.Y) then
				st.OrbitDist = math.clamp(st.OrbitDist - inp.Position.Z * 0.35, st.ZoomClamp[1], st.ZoomClamp[2])
			end
		end
	end))

	-- Camera render loop (source 2425-2430 / 3247-3264)
	maid:Give(game:GetService("RunService").RenderStepped:Connect(function(dt)
		if props.IsVisible and not props.IsVisible() then return end
		if st.SpinEnabled and not st.OrbitDragging then
			st.OrbitYaw = st.OrbitYaw + dt * st.SpinSpeed
		end
		local offset = (CFrame.Angles(0, st.OrbitYaw, 0) * CFrame.Angles(-st.OrbitPitch, 0, 0)) * Vector3.new(0, 0, st.OrbitDist)
		cam.CFrame = CFrame.lookAt(st.OrbitCenter + offset, st.OrbitCenter)
	end))

	local self = { Frame = box, Viewport = vpf, World = world, Camera = cam, State = st, Title = title, Sub = sub, Fallback = fb, EmptyLabel = empty, Maid = maid }

	-- Mirrors source loadPreviewModel (lines 2071-2125)
	function self.SetModel(built, titleText, subText, titleCol, thumbAsset, defaultYaw)
		if self.Model then pcall(function() self.Model:Destroy() end) self.Model = nil end
		for _, ch in ipairs(world:GetChildren()) do pcall(function() ch:Destroy() end) end
		title.Text = titleText or ""
		title.TextColor3 = titleCol or C.TEXT
		sub.Text = subText or ""

		if built then
			for _, d in ipairs(built:GetDescendants()) do
				if d:IsA("BasePart") then d.Anchored = true d.CanCollide = false end
			end
			built.Parent = world
			self.Model = built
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
					st.OrbitCenter = ok2 and cf2.Position or Vector3.zero
					if ok2 then maxDim = math.max(sz2.X, sz2.Y, sz2.Z, 0.25) end
				else
					built.Position = Vector3.zero
					st.OrbitCenter = Vector3.zero
				end
				st.OrbitDist = math.clamp(maxDim * 1.48, 0.9, 10)
				st.OrbitYaw = defaultYaw or 1.45
				st.OrbitPitch = 0.2
			end
		end

		local hasThumb = thumbAsset and thumbAsset ~= ""
		empty.Visible = (not built) and not hasThumb
		if hasThumb then
			fb.Image = thumbAsset
			if built then
				fb.Size = UDim2.fromOffset(48, 48)
				fb.Position = UDim2.new(1, -54, 1, -54)
			else
				fb.Size = UDim2.fromOffset(150, 150)
				fb.Position = UDim2.new(0.5, -75, 0.5, -85)
			end
			fb.Visible = true
		else
			fb.Visible = false
		end
	end

	-- Integration hook: ctx = { Entry, Title, Sub, TitleColor, Thumb, Yaw }
	-- The integrator builds and returns an Instance (Model/BasePart), or nil.
	function self.ShowEntry(ctx)
		ctx = ctx or {}
		local built = nil
		if props.OnBuildModel then
			local ok, res = pcall(props.OnBuildModel, ctx)
			if ok and typeof(res) == "Instance" then built = res end
		end
		self.SetModel(built, ctx.Title, ctx.Sub, ctx.TitleColor, ctx.Thumb, ctx.Yaw)
		return built
	end

	function self.Clear()
		self.SetModel(nil, "", "")
	end

	return self
end

--==============================================================================
-- WINDOW — source master ui (lines 1739-1917) + toggle keybind (3609-3614)
-- opts: {
--   Title = "UNBRANDED", Size = Vector2.new(880, 560),
--   ToggleKeys = { Enum.KeyCode.RightShift, Enum.KeyCode.Insert },
--   TogglePill = true, TabOffset = 140, TabSize = Vector2.new(88, 26),
--   Parent = nil,  -- custom gui parent (default: Library.resolveParent)
-- }
--==============================================================================
function Library.createWindow(opts)
	opts = opts or {}
	local maid = Library.newMaid()
	local title = tostring(opts.Title or "UNBRANDED")

	local gui = Instance.new("ScreenGui")
	gui.Name = opts.GuiName or "UnbrandedUI"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = opts.DisplayOrder or 10
	gui.Parent = Library.resolveParent(opts)

	local win = Controls.frame(gui, {
		Name = "MainWindow",
		Color = C.BG,
		Size = UDim2.fromOffset(opts.Size and opts.Size.X or 880, opts.Size and opts.Size.Y or 560),
		Pos = UDim2.new(0.5, -(opts.Size and opts.Size.X or 880) / 2, 0.5, -(opts.Size and opts.Size.Y or 560) / 2),
		Clip = true,
		Z = 10,
	})
	Controls.addCorner(win, 6)
	Controls.addStroke(win, C.BORDER, 1)
	Controls.addGradient(win, C.WINDOW_GRADIENT[1], C.WINDOW_GRADIENT[2], C.WINDOW_GRADIENT[3])

	local self = {
		ScreenGui = gui,
		Root = win,
		Maid = maid,
		Pages = {},
		TabButtons = {},
		ActiveTab = nil,
		Destroyed = false,
	}

	-- Floating toggle pill (source lines 1771-1811): draggable, click toggles window
	if opts.TogglePill ~= false then
		local pill = Instance.new("TextButton")
		pill.Name = "MobileToggle"
		pill.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
		pill.BorderSizePixel = 0
		pill.Font = C.FONT
		pill.Text = title
		pill.TextColor3 = C.TEXT
		pill.TextSize = 11
		pill.Size = UDim2.fromOffset(104, 30)
		pill.Position = UDim2.new(0, 16, 0.5, -15)
		pill.ZIndex = 9999
		pill.Parent = gui
		Controls.addCorner(pill, 4)
		Controls.addStroke(pill, C.BORDER_HI, 1)
		Controls.addGradient(pill, C.PILL_GRADIENT[1], C.PILL_GRADIENT[2], C.PILL_GRADIENT[3])
		Controls.makeDraggable(pill, { Maid = maid })
		Controls.bindClick(pill, maid, function() self:Toggle() end)
		self.TogglePill = pill
	end

	-- Header: brand, drag region, tab bar, status, close (source 1814-1897)
	local header = Controls.frame(win, { Color = C.SIDE, Size = UDim2.new(1, 0, 0, 42), Pos = UDim2.fromOffset(0, 0) })
	Controls.frame(header, { Color = C.BORDER, Size = UDim2.new(1, 0, 0, 1), Pos = UDim2.new(0, 0, 1, -1) })
	Controls.addGradient(header, C.HEADER_GRADIENT[1], C.HEADER_GRADIENT[2], C.HEADER_GRADIENT[3])
	self.Header = header

	Controls.makeDraggable(header, { Maid = maid, OnMove = function(delta, startPos)
		win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end })

	Controls.label(header, { Text = title, TextColor = C.TEXT, TextSize = 13, Size = UDim2.fromOffset(120, 42), Pos = UDim2.fromOffset(14, 0) })

	local tabOffset = opts.TabOffset or 140
	local tabCont = Controls.frame(header, { Trans = 1, Size = UDim2.new(0, 420, 1, 0), Pos = UDim2.fromOffset(tabOffset, 0) })
	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.Padding = UDim.new(0, 6)
	tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	tabLayout.Parent = tabCont
	self.TabContainer = tabCont

	local body = Controls.frame(win, { Color = C.BG, Size = UDim2.new(1, 0, 1, -42), Pos = UDim2.fromOffset(0, 42) })
	self.Body = body

	local statusLbl = Controls.label(header, {
		Text = "READY",
		TextColor = C.TEXT_DIM,
		TextSize = 10,
		XAlign = Enum.TextXAlignment.Right,
		Size = UDim2.new(0, 220, 1, 0),
		Pos = UDim2.new(1, -260, 0, 0),
	})
	self.StatusLabel = statusLbl
	self._statusCallbacks = {}

	local closeBtn = Controls.button(header, {
		Text = "X",
		Color = C.CARD_ALT,
		BorderColor = C.BORDER,
		TextColor = C.TEXT_DIM,
		TextSize = 10,
		Size = UDim2.fromOffset(26, 26),
		Pos = UDim2.new(1, -34, 0, 8),
	})
	Controls.bindClick(closeBtn, maid, function() self:SetVisible(false) end)

	function self.AddTab(tabName, tabOrder)
		if self.Pages[tabName] then return self.Pages[tabName] end
		local page = Controls.frame(body, { Name = "Page_" .. tabName, Color = C.BG, Size = UDim2.fromScale(1, 1), Pos = UDim2.fromOffset(0, 0) })
		page.LayoutOrder = tabOrder or (#self.Pages + 1)
		page.Visible = false
		self.Pages[tabName] = page

		local tSize = opts.TabSize or Vector2.new(88, 26)
		local tBtn = Controls.button(tabCont, {
			Text = tabName,
			Color = C.SIDE,
			BorderColor = C.BORDER,
			TextColor = C.TEXT_DIM,
			TextSize = 10,
			Size = UDim2.fromOffset(tSize.X, tSize.Y),
		})
		Controls.addCorner(tBtn, 3)
		self.TabButtons[tabName] = tBtn
		Controls.bindClick(tBtn, maid, function() self:SwitchTab(tabName) end)

		if self.ActiveTab == nil then
			self:SwitchTab(tabName)
		end
		return page
	end

	-- Source switchTab (lines 1899-1911): page visibility + exact restyle values
	function self.SwitchTab(targetTab)
		self.ActiveTab = targetTab
		for tName, page in pairs(self.Pages) do
			page.Visible = (tName == targetTab)
			local btn = self.TabButtons[tName]
			if btn then
				local on = (tName == targetTab)
				btn.BackgroundColor3 = on and C.CARD_ALT or C.SIDE
				btn.BorderColor3 = on and C.ACCENT or C.BORDER
				btn.TextColor3 = on and C.TEXT or C.TEXT_DIM
			end
		end
	end

	function self.OnStatus(fn)
		table.insert(self._statusCallbacks, fn)
	end

	-- Source notifyStatus (lines 160-163, 1874-1886): label + callback list
	function self.SetStatus(msg, col)
		statusLbl.Text = tostring(msg)
		statusLbl.TextColor3 = col or C.ACCENT
		for _, cb in ipairs(self._statusCallbacks) do
			Library.safeCall(cb, "StatusCallback", msg, col or C.ACCENT)
		end
	end

	function self.SetVisible(v)
		win.Visible = v == true
	end

	function self.Toggle()
		win.Visible = not win.Visible
	end

	function self.IsVisible()
		return win.Visible
	end

	function self.Destroy()
		if self.Destroyed then return end
		self.Destroyed = true
		maid:Clean()
		pcall(function() gui:Destroy() end)
	end

	-- Toggle keybind (source 3609-3614): RightShift/Insert, gameProcessedEvent aware
	local keys = opts.ToggleKeys or { Enum.KeyCode.RightShift, Enum.KeyCode.Insert }
	maid:Give(UserInputService.InputBegan:Connect(function(input, gp)
		if gp then return end
		for _, k in ipairs(keys) do
			if input.KeyCode == k then
				self:Toggle()
				break
			end
		end
	end))

	return self
end

return Library
