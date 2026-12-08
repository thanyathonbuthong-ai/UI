--[[
	Slotted UI Library
	UI extracted 1:1 from the Slotted (Zenny) script: black / white glass window,
	particles, glowing edge, pill tabs, hero home page, stat cards, quick actions,
	quick pills, feature indicator list, popups, search, lab panel.

	Usage:
		local Library = loadstring(readfile("SlottedUILibrary.lua"))()
		local Window = Library:CreateWindow({ Name = "Slotted", Settings = Settings })
		local Tab = Window:AddTab("Combat", 1, "⚔️")
		local Section = Tab:AddSection("Auto Block")
		Section:AddSwitch({ Title = "Auto Block", Subtitle = "Hold F", Flag = "autoBlock" })
		Window:Init()

	Every component is bound to a flag inside Library.Flags (your Settings table).
	One window at a time, like the original script (CreateWindow destroys the old one).
]]

local Library = {}

-- Services.
local playersService = game:GetService("Players")
local runService = game:GetService("RunService")
local userInputService = game:GetService("UserInputService")
local tweenService = game:GetService("TweenService")
local coreGuiService = game:GetService("CoreGui")

local localPlayer = playersService.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

-- Constants.
local COLORS = {
	card = Color3.fromRGB(12, 12, 12),
	accent = Color3.fromRGB(255, 255, 255),
	accentDark = Color3.fromRGB(165, 165, 165),
	text = Color3.fromRGB(245, 245, 245),
	dim = Color3.fromRGB(150, 150, 150),
	off = Color3.fromRGB(32, 32, 32),
	good = Color3.fromRGB(120, 255, 190),
	now = Color3.fromRGB(255, 240, 130),
	bad = Color3.fromRGB(255, 110, 130),
	warn = Color3.fromRGB(255, 200, 110),
	ink = Color3.fromRGB(0, 0, 0),
}
local SMOOTH = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local QUICK = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

Library.Colors = COLORS
Library.Smooth = SMOOTH
Library.Quick = QUICK

-- State.
local connections = {}
local uiRefreshers = {}
local callbacks = {}
local keybinds = {}
local rowOrder = setmetatable({}, { __mode = "k" })
local rowRegistry = {}
local sectionHeaders = setmetatable({}, { __mode = "k" })
local pageOfScroll = setmetatable({}, { __mode = "k" })
local infoRows = {}
local bindCapture = nil
local Settings = {}

local State = {
	gui = nil,
	holder = nil,
	tabs = {},
	tabOrder = {},
	activeTab = nil,
	selectTab = nil,
	windowOpen = false,
	setWindowOpen = nil,
	popups = {},
	onChanged = nil,
	onUnload = nil,
	indicators = {},
	home = nil,
	loadedAt = 0,
	mainWidth = 700,
}

Library.Flags = Settings
Library.Refreshers = uiRefreshers

local Window = {}
local Tab = {}
Tab.__index = Tab
local Section = {}
Section.__index = Section

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------

---Connect a signal and track it for destroy.
local function connect(signal, callback)
	local connection = signal:Connect(callback)
	table.insert(connections, connection)
	return connection
end
Library.Connect = connect

---Create an instance with properties in one call.
local function newInstance(className, properties, parent)
	local instance = Instance.new(className)
	for key, value in pairs(properties) do
		instance[key] = value
	end
	instance.Parent = parent
	return instance
end
Library.New = newInstance

---Play a smooth tween on an instance.
local function tween(instance, properties, info)
	tweenService:Create(instance, info or SMOOTH, properties):Play()
end
Library.Tween = tween

local function isPointer(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isPointerMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

local function corner(parent, radius)
	return newInstance("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function outline(parent, transparency, thickness)
	return newInstance("UIStroke", {
		Color = COLORS.accent,
		Transparency = transparency,
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

---Get the next layout order for a parent.
local function nextOrder(parent)
	rowOrder[parent] = (rowOrder[parent] or 0) + 1
	return rowOrder[parent]
end

---Register a refresh function for a setting; several rows can share one key.
local function registerRefresher(key, fn)
	local previous = uiRefreshers[key]
	uiRefreshers[key] = function(animated)
		if previous then
			pcall(previous, animated)
		end

		fn(animated)
	end
end

---Register a callback that runs when a flag changes.
local function addCallback(key, fn)
	if not fn then
		return
	end

	callbacks[key] = callbacks[key] or {}
	table.insert(callbacks[key], fn)
end

---Tell everyone a flag changed.
local function fire(key)
	local list = callbacks[key]
	if list then
		for _, fn in ipairs(list) do
			task.spawn(fn, Settings[key])
		end
	end

	if State.onChanged then
		task.spawn(State.onChanged, key, Settings[key])
	end
end

---Add a press-scale effect to a gui object.
local function addPress(target)
	local scale = newInstance("UIScale", { Scale = 1 }, target)

	connect(target.InputBegan, function(input)
		if isPointer(input) then
			tween(scale, { Scale = 0.95 }, QUICK)
		end
	end)
	connect(target.InputEnded, function(input)
		if isPointer(input) then
			tween(scale, { Scale = 1 }, QUICK)
		end
	end)
end
Library.AddPress = addPress

---------------------------------------------------------------------------
-- Flags
---------------------------------------------------------------------------

---Set a flag, refresh its rows and fire callbacks.
---@param flag string
---@param value any
function Library:SetFlag(flag, value)
	Settings[flag] = value

	local refresh = uiRefreshers[flag]
	if refresh then
		refresh(true)
	end

	fire(flag)
end

---Get a flag.
function Library:GetFlag(flag)
	return Settings[flag]
end

---Flip a boolean flag.
function Library:ToggleFlag(flag)
	Library:SetFlag(flag, not Settings[flag])
end

---Refresh the rows of a flag after you changed Settings by hand.
function Library:Refresh(flag)
	local refresh = uiRefreshers[flag]
	if refresh then
		refresh(true)
	end
end

---Flip a flag from a hotkey and show the popup.
---@param flag string
---@param title string
function Library:Toggle(flag, title)
	Library:ToggleFlag(flag)

	local on = Settings[flag]
	Library:Popup(string.format("%s %s", title, on and "ON" or "OFF"), on and COLORS.good or COLORS.bad, 0.12)
end

---Flash a short message on screen; a new one at the same height replaces the old.
---@param text string
---@param color Color3
---@param height number Screen height as a 0-1 scale.
function Library:Popup(text, color, height)
	local gui = State.gui
	if not gui then
		return
	end

	color = color or COLORS.text
	height = height or 0.12

	local previous = State.popups[height]
	if previous then
		previous:Destroy()
	end

	local label = newInstance("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, height),
		Size = UDim2.fromOffset(280, 30),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = color,
		TextTransparency = 1,
		TextStrokeTransparency = 0.5,
		Font = Enum.Font.GothamBlack,
		TextSize = 20,
	}, gui)
	State.popups[height] = label

	tween(label, { TextTransparency = 0, Position = UDim2.fromScale(0.5, height - 0.02) }, QUICK)
	task.delay(0.9, function()
		if not label.Parent then
			return
		end

		tween(label, { TextTransparency = 1, TextStrokeTransparency = 1 })
		task.delay(0.3, function()
			label:Destroy()
		end)
	end)
end

---------------------------------------------------------------------------
-- Rows and sections
---------------------------------------------------------------------------

---Add a titled card to a page and return the card.
local function addSection(page, title)
	local header = newInstance("TextLabel", {
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Text = string.upper(title),
		TextColor3 = COLORS.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		LayoutOrder = nextOrder(page),
	}, page)

	local card = newInstance("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = COLORS.card,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(page),
	}, page)
	corner(card, 14)
	outline(card, 0.82)
	newInstance("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, card)

	sectionHeaders[card] = header
	return card
end

---Create a row with a title and optional subtitle.
local function createRow(card, title, subtitle, className)
	local row = newInstance(className, {
		Size = UDim2.new(1, 0, 0, subtitle and 48 or 40),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(card),
	}, card)
	if className == "TextButton" then
		row.Text = ""
		row.AutoButtonColor = false
	end

	local titleLabel = newInstance("TextLabel", {
		Position = UDim2.fromOffset(14, subtitle and 6 or 0),
		Size = UDim2.new(0.55, -14, 0, subtitle and 20 or 40),
		BackgroundTransparency = 1,
		Text = title,
		TextColor3 = COLORS.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamMedium,
		TextSize = 14,
	}, row)

	if subtitle then
		newInstance("TextLabel", {
			Position = UDim2.fromOffset(14, 26),
			Size = UDim2.new(0.55, -14, 0, 16),
			BackgroundTransparency = 1,
			Text = subtitle,
			TextColor3 = COLORS.dim,
			TextXAlignment = Enum.TextXAlignment.Left,
			Font = Enum.Font.Gotham,
			TextSize = 11,
		}, row)
	end

	newInstance("Frame", {
		Position = UDim2.new(0, 14, 1, -1),
		Size = UDim2.new(1, -28, 0, 1),
		BackgroundColor3 = COLORS.accent,
		BackgroundTransparency = 0.92,
		BorderSizePixel = 0,
	}, row)

	table.insert(rowRegistry, { row = row, title = title:lower(), card = card })
	return row, titleLabel
end

---Add a section (titled card) to this tab.
---@param title string
---@return table Section
function Tab:AddSection(title)
	local card = addSection(self.scroll, title)
	return setmetatable({ card = card, header = sectionHeaders[card], tab = self }, Section)
end

---Remove every row of this section (used for dynamic lists like the whitelist).
function Section:Clear()
	for _, child in ipairs(self.card:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end

	for index = #rowRegistry, 1, -1 do
		if rowRegistry[index].card == self.card then
			table.remove(rowRegistry, index)
		end
	end

	rowOrder[self.card] = 0
end

---Add a plain row with only a title.
---@param text string
function Section:AddLabel(text)
	return (createRow(self.card, text, nil, "Frame"))
end

---Switch row bound to a boolean flag.
---@param opts table { Title, Subtitle, Flag, Default, Callback }
function Section:AddSwitch(opts)
	local key = opts.Flag
	if Settings[key] == nil then
		Settings[key] = opts.Default == true
	end

	local row = createRow(self.card, opts.Title, opts.Subtitle, "TextButton")

	local track = newInstance("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(40, 22),
		BorderSizePixel = 0,
	}, row)
	newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, track)

	local knob = newInstance("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
	}, track)
	newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)

	local function refresh(animated)
		local on = Settings[key]
		local trackGoal = { BackgroundColor3 = on and COLORS.accent or COLORS.off }
		local knobGoal = {
			Position = on and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
			BackgroundColor3 = on and COLORS.ink or COLORS.dim,
		}

		if animated then
			tween(track, trackGoal)
			tween(knob, knobGoal)
			return
		end

		track.BackgroundColor3 = trackGoal.BackgroundColor3
		knob.Position = knobGoal.Position
		knob.BackgroundColor3 = knobGoal.BackgroundColor3
	end

	refresh(false)
	registerRefresher(key, refresh)
	addCallback(key, opts.Callback)
	connect(row.MouseButton1Click, function()
		Library:SetFlag(key, not Settings[key])
	end)

	return row
end

---Slider row bound to a number flag.
---@param opts table { Title, Subtitle, Flag, Min, Max, Step, Suffix, Default, Callback }
function Section:AddSlider(opts)
	local key = opts.Flag
	local min, max, step = opts.Min or 0, opts.Max or 100, opts.Step or 1
	local suffix = opts.Suffix or ""
	if Settings[key] == nil then
		Settings[key] = opts.Default or min
	end

	local row = createRow(self.card, opts.Title, opts.Subtitle, "Frame")
	local scroll = self.card.Parent

	local hit = newInstance("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0.55, 0, 0.5, 0),
		Size = UDim2.new(0.45, -86, 0, 30),
		BackgroundTransparency = 1,
		Active = true,
	}, row)

	local bar = newInstance("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 0, 6),
		BackgroundColor3 = COLORS.off,
		BorderSizePixel = 0,
	}, hit)
	newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, bar)

	local fill = newInstance("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = COLORS.accent,
		BorderSizePixel = 0,
	}, bar)
	newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)

	local knob = newInstance("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
	}, bar)
	newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)

	local value = newInstance("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(64, 20),
		BackgroundTransparency = 1,
		TextColor3 = COLORS.text,
		TextXAlignment = Enum.TextXAlignment.Right,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
	}, row)

	local function render(animated)
		local alpha = math.clamp((Settings[key] - min) / (max - min), 0, 1)
		if animated then
			tween(fill, { Size = UDim2.fromScale(alpha, 1) }, QUICK)
			tween(knob, { Position = UDim2.new(alpha, 0, 0.5, 0) }, QUICK)
		else
			fill.Size = UDim2.fromScale(alpha, 1)
			knob.Position = UDim2.new(alpha, 0, 0.5, 0)
		end

		value.Text = string.format("%g%s", Settings[key], suffix)
	end

	local function setFromX(x)
		local alpha = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		Settings[key] = math.floor((min + (max - min) * alpha) / step + 0.5) * step
		render(true)
		fire(key)
	end

	local dragging = false
	render(false)
	registerRefresher(key, render)
	addCallback(key, opts.Callback)

	connect(hit.InputBegan, function(input)
		if isPointer(input) then
			dragging = true
			scroll.ScrollingEnabled = false
			setFromX(input.Position.X)
		end
	end)
	connect(userInputService.InputChanged, function(input)
		if dragging and isPointerMove(input) then
			setFromX(input.Position.X)
		end
	end)
	connect(userInputService.InputEnded, function(input)
		if dragging and isPointer(input) then
			dragging = false
			scroll.ScrollingEnabled = true
		end
	end)

	return row
end

---Row that cycles through string options on click.
---@param opts table { Title, Subtitle, Flag, Options, Default, Callback }
function Section:AddCycle(opts)
	local key, options = opts.Flag, opts.Options
	if Settings[key] == nil then
		Settings[key] = opts.Default or options[1]
	end

	local row = createRow(self.card, opts.Title, opts.Subtitle, "TextButton")

	local value = newInstance("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(110, 20),
		BackgroundTransparency = 1,
		TextColor3 = COLORS.accent,
		TextXAlignment = Enum.TextXAlignment.Right,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		Text = Settings[key],
	}, row)

	registerRefresher(key, function()
		value.Text = Settings[key]
	end)
	addCallback(key, opts.Callback)

	connect(row.MouseButton1Click, function()
		local index = table.find(options, Settings[key]) or 0
		Settings[key] = options[index % #options + 1]
		value.Text = Settings[key]
		fire(key)
	end)

	return row
end

---Row that binds a key; Backspace clears it and Escape cancels.
---@param opts table { Title, Subtitle, Flag, Toggle, ToggleTitle, Callback }
---Toggle: flag name that the key flips (with a popup). Callback: runs when the key is pressed.
function Section:AddKeybind(opts)
	local key = opts.Flag
	if Settings[key] == nil or Settings[key] == "Unknown" then
		Settings[key] = "None"
	end

	local row = createRow(self.card, opts.Title, opts.Subtitle, "TextButton")

	local pill = newInstance("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(74, 24),
		BackgroundColor3 = COLORS.off,
		TextColor3 = COLORS.accent,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		Text = Settings[key],
	}, row)
	newInstance("UICorner", { CornerRadius = UDim.new(0, 8) }, pill)

	registerRefresher(key, function()
		pill.Text = Settings[key]
	end)

	if opts.Toggle or opts.Callback then
		table.insert(keybinds, {
			flag = key,
			toggle = opts.Toggle,
			title = opts.ToggleTitle or opts.Title,
			callback = opts.Callback,
		})
	end

	connect(row.MouseButton1Click, function()
		-- Cancel any other row that is still listening.
		if bindCapture then
			bindCapture(Enum.KeyCode.Escape)
		end

		pill.Text = "..."
		bindCapture = function(code)
			bindCapture = nil
			if code == Enum.KeyCode.Backspace then
				Settings[key] = "None"
			elseif code ~= Enum.KeyCode.Escape then
				Settings[key] = code.Name
			end
			pill.Text = Settings[key]
			fire(key)
		end
	end)

	return row
end

---Row with an action button.
---@param opts table { Title, Subtitle, Button, Callback }
function Section:AddAction(opts)
	local row = createRow(self.card, opts.Title, opts.Subtitle, "Frame")

	local button = newInstance("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(92, 26),
		BackgroundColor3 = COLORS.accent,
		Text = opts.Button or "Run",
		TextColor3 = COLORS.ink,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		AutoButtonColor = false,
	}, row)
	newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, button)
	addPress(button)
	connect(button.MouseButton1Click, function()
		if opts.Callback then
			opts.Callback()
		end
	end)

	return row, button
end

---Row showing text that refreshes twice a second.
---@param opts table { Title, Get }
function Section:AddInfo(opts)
	local row = createRow(self.card, opts.Title, nil, "Frame")

	local value = newInstance("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.new(0.45, 0, 0, 20),
		BackgroundTransparency = 1,
		Text = tostring(opts.Get()),
		TextColor3 = COLORS.dim,
		TextXAlignment = Enum.TextXAlignment.Right,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
	}, row)

	table.insert(infoRows, { label = value, get = opts.Get })
	return row, value
end

---Card holding one block of monospace text that refreshes while the tab is open.
---@param opts table { Title, Get, Always }
function Tab:AddTextCard(opts)
	local card = addSection(self.scroll, opts.Title)
	local label = newInstance("TextLabel", {
		Size = UDim2.new(1, -24, 0, 0),
		Position = UDim2.fromOffset(12, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = COLORS.dim,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Font = Enum.Font.Code,
		TextSize = 11,
		LayoutOrder = 1,
	}, card)
	newInstance("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, card)

	local name = self.name
	table.insert(infoRows, {
		label = label,
		get = function()
			if opts.Always or State.activeTab == name then
				return opts.Get()
			end

			return label.Text
		end,
	})

	return label
end

---------------------------------------------------------------------------
-- Lab panel (rotating preview + result card with timeline)
---------------------------------------------------------------------------

---Build the preview card and result card at the top of a tab.
---@param opts table { OnRun(count), IsBusy(), RunningText(count), GetSummary() }
---@return table { ShowResult, RebuildPreview }
function Tab:AddLabPanel(opts)
	opts = opts or {}
	local lab = self.scroll

	local function getSummary()
		return opts.GetSummary and opts.GetSummary() or "No runs yet"
	end

	local labTop = newInstance("Frame", {
		Size = UDim2.new(1, 0, 0, 244),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(lab),
	}, lab)

	-- Rotating copy of your character.
	local previewCard = newInstance("Frame", {
		Size = UDim2.new(0, 150, 1, 0),
		BackgroundColor3 = COLORS.card,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
	}, labTop)
	corner(previewCard, 14)
	outline(previewCard, 0.8)

	local previewHolder = newInstance("Frame", {
		Position = UDim2.fromOffset(6, 6),
		Size = UDim2.new(1, -12, 1, -34),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, previewCard)
	newInstance("TextLabel", {
		Position = UDim2.new(0, 0, 1, -26),
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Text = "Drag to spin",
		TextColor3 = COLORS.dim,
		Font = Enum.Font.Gotham,
		TextSize = 10,
	}, previewCard)

	local previewViewport = newInstance("ViewportFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(170, 190, 175),
		LightColor = Color3.new(1, 1, 1),
		LightDirection = Vector3.new(-0.5, -1, -0.6),
		Active = true,
	}, previewHolder)
	local previewCamera = newInstance("Camera", { FieldOfView = 40 }, previewViewport)
	previewViewport.CurrentCamera = previewCamera

	local previewModel, previewPivot = nil, nil
	local previewAngle, spinPausedUntil = 0, 0

	local function rebuildPreview()
		if previewModel then
			previewModel:Destroy()
			previewModel = nil
		end

		local character = localPlayer.Character
		if not character then
			return
		end

		local archivable = character.Archivable
		character.Archivable = true
		local clone = character:Clone()
		character.Archivable = archivable
		if not clone then
			return
		end

		for _, descendant in ipairs(clone:GetDescendants()) do
			if descendant:IsA("Script") or descendant:IsA("LocalScript") then
				descendant:Destroy()
			end
		end

		clone:PivotTo(CFrame.new(0, 0, 0))
		clone.Parent = previewViewport
		previewModel = clone
		previewPivot = clone:GetPivot()

		local center, size = clone:GetBoundingBox()
		local distance = (size.Y / 2) / math.tan(math.rad(20)) * 1.3 + size.Z / 2
		previewCamera.CFrame = CFrame.lookAt(center.Position + Vector3.new(0, size.Y * 0.05, -distance), center.Position)
	end

	task.defer(function()
		pcall(rebuildPreview)
	end)
	connect(localPlayer.CharacterAdded, function()
		task.delay(1.5, function()
			pcall(rebuildPreview)
		end)
	end)

	connect(runService.RenderStepped, function(delta)
		if previewModel and previewPivot and os.clock() > spinPausedUntil then
			previewAngle += delta * 0.8
			previewModel:PivotTo(previewPivot * CFrame.Angles(0, previewAngle, 0))
		end
	end)

	local previewDragging = false
	connect(previewViewport.InputBegan, function(input)
		if isPointer(input) then
			previewDragging = true
			spinPausedUntil = os.clock() + 2
		end
	end)
	connect(userInputService.InputChanged, function(input)
		if previewDragging and previewModel and previewPivot and isPointerMove(input) then
			previewAngle += input.Delta.X * 0.015
			spinPausedUntil = os.clock() + 2
			previewModel:PivotTo(previewPivot * CFrame.Angles(0, previewAngle, 0))
		end
	end)
	connect(userInputService.InputEnded, function(input)
		if previewDragging and isPointer(input) then
			previewDragging = false
		end
	end)

	-- Result card.
	local resultCard = newInstance("Frame", {
		Position = UDim2.fromOffset(158, 0),
		Size = UDim2.new(1, -158, 1, 0),
		BackgroundColor3 = COLORS.card,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
	}, labTop)
	corner(resultCard, 14)
	outline(resultCard, 0.8)

	newInstance("TextLabel", {
		Position = UDim2.fromOffset(14, 8),
		Size = UDim2.new(1, -28, 0, 14),
		BackgroundTransparency = 1,
		Text = "RESULT",
		TextColor3 = COLORS.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamBold,
		TextSize = 10,
	}, resultCard)
	local resultTitle = newInstance("TextLabel", {
		Position = UDim2.fromOffset(14, 22),
		Size = UDim2.new(1, -28, 0, 30),
		BackgroundTransparency = 1,
		Text = "Ready",
		TextColor3 = COLORS.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Font = Enum.Font.GothamBlack,
		TextSize = 22,
	}, resultCard)
	local resultDetail = newInstance("TextLabel", {
		Position = UDim2.fromOffset(14, 54),
		Size = UDim2.new(1, -28, 0, 70),
		BackgroundTransparency = 1,
		Text = "Pick a test below, then tap Run Test.",
		TextColor3 = COLORS.dim,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Font = Enum.Font.Gotham,
		TextSize = 11,
	}, resultCard)

	local timelineFrame = newInstance("Frame", {
		Position = UDim2.fromOffset(14, 132),
		Size = UDim2.new(1, -28, 0, 28),
		BackgroundColor3 = COLORS.off,
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
	}, resultCard)
	corner(timelineFrame, 6)

	newInstance("TextLabel", {
		Position = UDim2.fromOffset(14, 164),
		Size = UDim2.new(1, -28, 0, 14),
		BackgroundTransparency = 1,
		Text = "top bar: dash   green: in reach   accent: block   tick: M1 or hit",
		TextColor3 = COLORS.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Gotham,
		TextSize = 9,
	}, resultCard)
	local summaryLabel = newInstance("TextLabel", {
		Position = UDim2.fromOffset(14, 180),
		Size = UDim2.new(1, -28, 0, 16),
		BackgroundTransparency = 1,
		Text = "No runs yet",
		TextColor3 = COLORS.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamMedium,
		TextSize = 11,
	}, resultCard)

	---Draw the timeline bars and ticks of a result.
	local function renderTimeline(timeline)
		for _, child in ipairs(timelineFrame:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end

		if not timeline then
			return
		end

		for _, bar in ipairs(timeline.bars) do
			local from = math.clamp(bar.from / timeline.total, 0, 1)
			local to = math.clamp(bar.to / timeline.total, 0, 1)
			if to > from then
				local frame = newInstance("Frame", {
					Position = UDim2.new(from, 0, bar.lane * 0.5, bar.lane == 1 and 1 or 0),
					Size = UDim2.new(to - from, 0, 0.5, -1),
					BackgroundColor3 = bar.color,
					BackgroundTransparency = 0.15,
					BorderSizePixel = 0,
				}, timelineFrame)
				corner(frame, 3)
			end
		end

		for _, tick in ipairs(timeline.ticks) do
			newInstance("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(math.clamp(tick.at / timeline.total, 0, 1), 0, 0, -3),
				Size = UDim2.new(0, 3, 1, 6),
				BackgroundColor3 = tick.color,
				BorderSizePixel = 0,
			}, timelineFrame)
		end
	end

	---Show a result in the card: { title, ok, lines, summary, timeline }.
	local function showResult(result)
		resultTitle.Text = result.title or "-"
		resultTitle.TextColor3 = result.ok and COLORS.good or COLORS.bad

		local lines = {}
		for _, line in ipairs(result.lines or {}) do
			if line ~= "" then
				table.insert(lines, line)
			end
		end
		resultDetail.Text = table.concat(lines, "\n")
		summaryLabel.Text = result.summary or getSummary()
		renderTimeline(result.timeline)
	end

	local runOnce = newInstance("TextButton", {
		Position = UDim2.fromOffset(14, 204),
		Size = UDim2.fromOffset(108, 28),
		BackgroundColor3 = COLORS.accent,
		Text = "Run Test",
		TextColor3 = COLORS.ink,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		AutoButtonColor = false,
	}, resultCard)
	newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, runOnce)
	addPress(runOnce)
	connect(runOnce.MouseButton1Click, function()
		if opts.IsBusy and opts.IsBusy() then
			return
		end

		showResult({
			title = "Running...",
			ok = true,
			lines = { opts.RunningText and opts.RunningText(1) or "Running test." },
			summary = getSummary(),
		})
		if opts.OnRun then
			opts.OnRun(1)
		end
	end)

	local runBatch = newInstance("TextButton", {
		Position = UDim2.fromOffset(130, 204),
		Size = UDim2.fromOffset(108, 28),
		BackgroundTransparency = 1,
		Text = "Run x10",
		TextColor3 = COLORS.text,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		AutoButtonColor = false,
	}, resultCard)
	newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, runBatch)
	outline(runBatch, 0.4, 1.5)
	addPress(runBatch)
	connect(runBatch.MouseButton1Click, function()
		if opts.IsBusy and opts.IsBusy() then
			return
		end

		showResult({
			title = "Running...",
			ok = true,
			lines = { opts.RunningText and opts.RunningText(10) or "Running 10 tests." },
			summary = "",
		})
		if opts.OnRun then
			opts.OnRun(10)
		end
	end)

	return { ShowResult = showResult, RebuildPreview = rebuildPreview }
end

---------------------------------------------------------------------------
-- Home page (hero, stat cards, quick actions, system status)
---------------------------------------------------------------------------

---Build the home page.
---@param opts table? { Welcome, Title, Tagline, Description, Emblem, GetStarted = {Text, Tab, Callback}, Explore = {Text, Tab, Callback}, Tiles = { {title, flag, icon} }, ViewAllTab, Status = function() -> ok, text, detail }
---@return table Tab
function Window:AddHome(opts)
	opts = opts or {}
	local tab = Window:AddTab("Home", 0, "🏠")
	local home = tab.scroll

	local getStartedInfo = opts.GetStarted or { Text = "Get Started  ➜", Tab = "Combat" }
	local exploreInfo = opts.Explore or { Text = "Explore Tools", Tab = "Dashes" }
	local tileInfo = opts.Tiles or {
		{ "Auto Block", "autoBlock", "🛡" },
		{ "Side Dash M1", "catchEnabled", "💨" },
		{ "BDC M1", "bdcCatch", "⏪" },
		{ "Front Dash Block", "frontBlock", "⚡" },
	}

	local hero = newInstance("Frame", {
		Size = UDim2.new(1, 0, 0, 162),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = 1,
	}, home)
	corner(hero, 20)
	outline(hero, 0.7)
	newInstance("UIGradient", {
		Rotation = 20,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 30, 30)),
		}),
	}, hero)

	newInstance("TextLabel", {
		Position = UDim2.fromOffset(20, 12),
		Size = UDim2.fromOffset(200, 20),
		BackgroundTransparency = 1,
		Text = opts.Welcome or "Welcome to",
		TextColor3 = COLORS.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Gotham,
		TextSize = 15,
	}, hero)
	local heroTitle = newInstance("TextLabel", {
		Position = UDim2.fromOffset(20, 30),
		Size = UDim2.fromOffset(240, 46),
		BackgroundTransparency = 1,
		Text = opts.Title or State.name,
		TextColor3 = Color3.new(1, 1, 1),
		TextStrokeColor3 = COLORS.accent,
		TextStrokeTransparency = 0.85,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamBlack,
		TextSize = 42,
	}, hero)
	newInstance("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), COLORS.accentDark),
	}, heroTitle)
	newInstance("TextLabel", {
		Position = UDim2.fromOffset(20, 80),
		Size = UDim2.fromOffset(260, 20),
		BackgroundTransparency = 1,
		Text = opts.Tagline or "Smarter. Faster. Stronger.",
		TextColor3 = COLORS.accent,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
	}, hero)
	newInstance("TextLabel", {
		Position = UDim2.fromOffset(20, 102),
		Size = UDim2.fromOffset(250, 16),
		BackgroundTransparency = 1,
		Text = opts.Description or "Your TSB combat assistant.",
		TextColor3 = COLORS.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Gotham,
		TextSize = 11,
	}, hero)

	local getStarted = newInstance("TextButton", {
		Position = UDim2.fromOffset(20, 124),
		Size = UDim2.fromOffset(118, 30),
		BackgroundColor3 = COLORS.accent,
		Text = getStartedInfo.Text,
		TextColor3 = COLORS.ink,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		AutoButtonColor = false,
	}, hero)
	newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, getStarted)
	addPress(getStarted)

	local explore = newInstance("TextButton", {
		Position = UDim2.fromOffset(146, 124),
		Size = UDim2.fromOffset(116, 30),
		BackgroundTransparency = 1,
		Text = exploreInfo.Text,
		TextColor3 = COLORS.text,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		AutoButtonColor = false,
	}, hero)
	newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, explore)
	outline(explore, 0.4, 1.5)
	addPress(explore)

	-- Orbit ring around a big letter.
	local emblem = newInstance("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -26, 0.5, 0),
		Size = UDim2.fromOffset(132, 132),
		BackgroundTransparency = 1,
	}, hero)
	local glow = newInstance("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(96, 96),
		BackgroundColor3 = COLORS.accent,
		BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
	}, emblem)
	newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, glow)
	local ring = newInstance("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(128, 128),
		BackgroundTransparency = 1,
	}, emblem)
	newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
	local ringStroke = outline(ring, 0, 3)
	newInstance("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.55, 0.9),
			NumberSequenceKeypoint.new(1, 0),
		}),
	}, ringStroke)
	local bigLetter = newInstance("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = opts.Emblem or State.logo,
		TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBlack,
		TextSize = 78,
	}, emblem)
	newInstance("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), COLORS.accentDark),
	}, bigLetter)

	connect(runService.RenderStepped, function(delta)
		ring.Rotation = (ring.Rotation + delta * 40) % 360
	end)

	local function go(info)
		if info.Tab then
			State.selectTab(info.Tab)
		end
		if info.Callback then
			info.Callback()
		end
	end
	connect(getStarted.MouseButton1Click, function()
		go(getStartedInfo)
	end)
	connect(explore.MouseButton1Click, function()
		go(exploreInfo)
	end)

	-- Stat cards.
	local statsRow = newInstance("Frame", {
		Size = UDim2.new(1, 0, 0, 66),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
	}, home)
	newInstance("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, statsRow)

	---Build one stat card with a value and a small bar chart.
	local function addStat(order, icon, title, barCount)
		local card = newInstance("Frame", {
			Size = UDim2.new(1 / 3, -6, 1, 0),
			BackgroundColor3 = COLORS.card,
			BackgroundTransparency = 0.2,
			BorderSizePixel = 0,
			LayoutOrder = order,
		}, statsRow)
		corner(card, 14)
		outline(card, 0.8)

		local box = newInstance("TextLabel", {
			Position = UDim2.fromOffset(10, 15),
			Size = UDim2.fromOffset(36, 36),
			BackgroundColor3 = COLORS.off,
			Text = icon,
			TextColor3 = COLORS.accent,
			Font = Enum.Font.GothamBold,
			TextSize = 16,
		}, card)
		corner(box, 10)

		newInstance("TextLabel", {
			Position = UDim2.fromOffset(54, 12),
			Size = UDim2.new(0.5, -40, 0, 14),
			BackgroundTransparency = 1,
			Text = title,
			TextColor3 = COLORS.dim,
			TextXAlignment = Enum.TextXAlignment.Left,
			Font = Enum.Font.Gotham,
			TextSize = 10,
		}, card)
		local value = newInstance("TextLabel", {
			Position = UDim2.fromOffset(54, 28),
			Size = UDim2.new(0.5, -40, 0, 26),
			BackgroundTransparency = 1,
			Text = "-",
			TextColor3 = COLORS.text,
			TextXAlignment = Enum.TextXAlignment.Left,
			Font = Enum.Font.GothamBold,
			TextSize = 17,
		}, card)

		local bars = newInstance("Frame", {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -10, 1, -10),
			Size = UDim2.new(0.34, 0, 0, 34),
			BackgroundTransparency = 1,
		}, card)
		newInstance("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			Padding = UDim.new(0, 2),
		}, bars)

		local list = {}
		for index = 1, barCount do
			local bar = newInstance("Frame", {
				Size = UDim2.new(1 / barCount, -2, 0.2, 0),
				BackgroundColor3 = COLORS.accent,
				BackgroundTransparency = 0.2,
				BorderSizePixel = 0,
				LayoutOrder = index,
			}, bars)
			newInstance("UICorner", { CornerRadius = UDim.new(0, 2) }, bar)
			list[index] = bar
		end

		return value, list
	end

	local fpsValue, fpsBars = addStat(1, "⚡", "FPS", 8)
	local moduleValue, moduleBars = addStat(2, "▣", "Active Modules", 8)
	local runtimeValue, runtimeBars = addStat(3, "🕒", "Runtime", 8)

	-- Quick actions and system status.
	local lowerRow = newInstance("Frame", {
		Size = UDim2.new(1, 0, 0, 126),
		BackgroundTransparency = 1,
		LayoutOrder = 3,
	}, home)
	newInstance("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, lowerRow)

	local quickCard = newInstance("Frame", {
		Size = UDim2.new(0.66, -4, 1, 0),
		BackgroundColor3 = COLORS.card,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		LayoutOrder = 1,
	}, lowerRow)
	corner(quickCard, 14)
	outline(quickCard, 0.8)
	newInstance("TextLabel", {
		Position = UDim2.fromOffset(14, 8),
		Size = UDim2.fromOffset(140, 22),
		BackgroundTransparency = 1,
		Text = "Quick Actions",
		TextColor3 = COLORS.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
	}, quickCard)
	local viewAll = newInstance("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 8),
		Size = UDim2.fromOffset(70, 22),
		BackgroundTransparency = 1,
		Text = "View All ➜",
		TextColor3 = COLORS.dim,
		TextXAlignment = Enum.TextXAlignment.Right,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		AutoButtonColor = false,
	}, quickCard)
	connect(viewAll.MouseButton1Click, function()
		State.selectTab(opts.ViewAllTab or getStartedInfo.Tab or "Combat")
	end)

	local tileGrid = newInstance("Frame", {
		Position = UDim2.fromOffset(10, 34),
		Size = UDim2.new(1, -20, 1, -42),
		BackgroundTransparency = 1,
	}, quickCard)
	local tileWidth = math.max(math.floor((State.mainWidth * 0.66 - 4 - 20 - 18) / 4), 44)
	newInstance("UIGridLayout", {
		CellSize = UDim2.fromOffset(tileWidth, 78),
		CellPadding = UDim2.fromOffset(6, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, tileGrid)

	local tiles = {}
	for index, info in ipairs(tileInfo) do
		if Settings[info[2]] == nil then
			Settings[info[2]] = false
		end

		local tile = newInstance("TextButton", {
			BackgroundColor3 = COLORS.off,
			BackgroundTransparency = 0.45,
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = index,
		}, tileGrid)
		corner(tile, 12)
		local tileStroke = outline(tile, 0.85)
		addPress(tile)

		newInstance("TextLabel", {
			Position = UDim2.fromOffset(8, 6),
			Size = UDim2.fromOffset(28, 26),
			BackgroundTransparency = 1,
			Text = info[3],
			TextColor3 = COLORS.accent,
			TextXAlignment = Enum.TextXAlignment.Left,
			Font = Enum.Font.Gotham,
			TextSize = 20,
		}, tile)
		newInstance("TextLabel", {
			Position = UDim2.fromOffset(8, 36),
			Size = UDim2.new(1, -12, 0, 34),
			BackgroundTransparency = 1,
			Text = info[1],
			TextColor3 = COLORS.text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
		}, tile)

		tiles[index] = { tile = tile, stroke = tileStroke, key = info[2] }
		connect(tile.MouseButton1Click, function()
			Library:SetFlag(info[2], not Settings[info[2]])
		end)
	end

	local statusCard = newInstance("Frame", {
		Size = UDim2.new(0.34, -4, 1, 0),
		BackgroundColor3 = COLORS.card,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		LayoutOrder = 2,
	}, lowerRow)
	corner(statusCard, 14)
	outline(statusCard, 0.8)
	newInstance("TextLabel", {
		Position = UDim2.fromOffset(14, 8),
		Size = UDim2.new(1, -28, 0, 22),
		BackgroundTransparency = 1,
		Text = "System Status",
		TextColor3 = COLORS.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
	}, statusCard)
	local statusDot = newInstance("Frame", {
		Position = UDim2.fromOffset(14, 42),
		Size = UDim2.fromOffset(8, 8),
		BackgroundColor3 = COLORS.accent,
		BorderSizePixel = 0,
	}, statusCard)
	newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, statusDot)
	local statusText = newInstance("TextLabel", {
		Position = UDim2.fromOffset(28, 36),
		Size = UDim2.new(1, -36, 0, 20),
		BackgroundTransparency = 1,
		Text = "All Systems Operational",
		TextColor3 = COLORS.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Font = Enum.Font.Gotham,
		TextSize = 11,
	}, statusCard)
	local statusDetail = newInstance("TextLabel", {
		Position = UDim2.fromOffset(14, 62),
		Size = UDim2.new(1, -28, 0, 50),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = COLORS.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		Font = Enum.Font.Gotham,
		TextSize = 10,
	}, statusCard)

	-- Called twice a second by the window.
	local fpsHistory = {}
	State.home = {
		update = function(fps)
			table.insert(fpsHistory, fps)
			if #fpsHistory > #fpsBars then
				table.remove(fpsHistory, 1)
			end

			fpsValue.Text = string.format("%d", fps)
			for index, bar in ipairs(fpsBars) do
				local sample = fpsHistory[index] or 0
				tween(bar, { Size = UDim2.new(1 / #fpsBars, -2, math.clamp(sample / 70, 0.08, 1), 0) }, QUICK)
			end

			local active = 0
			for _, info in ipairs(State.indicators) do
				if Settings[info[1]] then
					active += 1
				end
			end
			moduleValue.Text = tostring(active)
			for index, bar in ipairs(moduleBars) do
				local lit = index <= math.ceil(active / (math.max(#State.indicators, 1) / #moduleBars))
				tween(bar, {
					Size = UDim2.new(1 / #moduleBars, -2, 0.2 + 0.8 * index / #moduleBars, 0),
					BackgroundTransparency = (lit and active > 0) and 0.1 or 0.7,
				}, QUICK)
			end

			local seconds = math.floor(os.clock() - State.loadedAt)
			if seconds >= 3600 then
				runtimeValue.Text = string.format("%dh %02dm", seconds // 3600, (seconds % 3600) // 60)
			else
				runtimeValue.Text = string.format("%dm %02ds", seconds // 60, seconds % 60)
			end
			for index, bar in ipairs(runtimeBars) do
				tween(bar, { Size = UDim2.new(1 / #runtimeBars, -2, 0.25 + 0.5 * math.abs(math.sin(os.clock() / 3 + index)), 0) }, SMOOTH)
			end

			for _, tile in ipairs(tiles) do
				local on = Settings[tile.key]
				tween(tile.tile, { BackgroundColor3 = on and COLORS.accentDark or COLORS.off, BackgroundTransparency = on and 0.35 or 0.45 }, QUICK)
				tween(tile.stroke, { Transparency = on and 0.1 or 0.85 }, QUICK)
			end

			local ok, text, detail = true, "All Systems Operational", ""
			if opts.Status then
				local success, a, b, c = pcall(opts.Status)
				if success then
					ok, text, detail = a, b, c
				end
			end
			statusDot.BackgroundColor3 = ok and COLORS.accent or COLORS.bad
			statusText.Text = text or ""
			statusDetail.Text = detail or ""
		end,
	}

	return tab
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

---Add a tab (pill in the strip + scrolling page).
---@param name string
---@param order number?
---@param icon string?
---@return table Tab
function Window:AddTab(name, order, icon)
	order = order or (#State.tabOrder + 1)
	icon = icon or ""

	local tab = newInstance("TextButton", {
		Size = UDim2.fromOffset(0, 28),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = COLORS.accent,
		BackgroundTransparency = 1,
		Text = icon ~= "" and (icon .. "  " .. name) or name,
		TextColor3 = COLORS.dim,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		AutoButtonColor = false,
		LayoutOrder = order,
	}, State.nav)
	newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, tab)
	newInstance("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, tab)

	local indicator = newInstance("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, 0),
		Size = UDim2.new(0.5, 0, 0, 2),
		BackgroundColor3 = COLORS.accent,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, tab)
	newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, indicator)

	local page = newInstance("CanvasGroup", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		Visible = false,
	}, State.content)
	local scroll = newInstance("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}, page)
	newInstance("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
	newInstance("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 12), PaddingRight = UDim.new(0, 2) }, scroll)

	State.tabs[name] = { tab = tab, page = page, indicator = indicator }
	pageOfScroll[scroll] = name
	table.insert(State.tabOrder, name)
	connect(tab.MouseButton1Click, function()
		State.selectTab(name)
	end)

	return setmetatable({ name = name, scroll = scroll, page = page, button = tab }, Tab)
end

---Select a tab by name.
function Window:SelectTab(name)
	State.selectTab(name)
end

---Open the window.
function Window:Open()
	State.setWindowOpen(true)
end

---Close (minimize) the window.
function Window:Close()
	State.setWindowOpen(false)
end

---Flip the window open or closed.
function Window:Toggle()
	State.setWindowOpen(not State.windowOpen)
end

function Window:Popup(text, color, height)
	Library:Popup(text, color, height)
end

---Select the first tab and open the window; call after every tab is built.
---@param defaultTab string?
function Window:Init(defaultTab)
	local name = defaultTab or (State.tabs.Home and "Home") or State.tabOrder[1]
	if name then
		State.selectTab(name)
	end
	State.setWindowOpen(true)
end

---Run the unload callback, then destroy the UI.
function Window:Unload()
	if State.onUnload then
		pcall(State.onUnload)
	end

	Library:Destroy()
end

---The root ScreenGui.
function Window:GetGui()
	return State.gui
end

---Folder for world objects (highlights, adornments, billboards) that the script creates.
function Window:GetHolder()
	return State.holder
end

setmetatable(Window, { __index = Library })

---Destroy the whole UI and disconnect everything.
function Library:Destroy()
	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	table.clear(connections)
	table.clear(infoRows)
	table.clear(rowRegistry)
	table.clear(keybinds)
	table.clear(callbacks)
	table.clear(uiRefreshers)
	table.clear(State.tabs)
	table.clear(State.tabOrder)
	table.clear(State.popups)
	bindCapture = nil
	State.home = nil
	State.activeTab = nil
	State.windowOpen = false

	if State.gui then
		State.gui:Destroy()
		State.gui = nil
	end
	State.holder = nil
end

---Create the window.
---@param opts table
--- Name = "Slotted", Logo = "S", OpenerText = "Z", Settings = {}, ToggleKey = Enum.KeyCode.RightShift,
--- OnChanged = function(flag, value), OnUnload = function(),
--- QuickPills = { {"Block", "autoBlock"}, ... },
--- Indicators = { {"autoBlock", "Auto Block"}, ... },
--- HolderName = "ZennyObjects"
---@return table Window
function Library:CreateWindow(opts)
	opts = opts or {}
	if State.gui then
		Library:Destroy()
	end

	Settings = opts.Settings or {}
	Library.Flags = Settings
	for flag, default in pairs({ quickPills = true, indicators = true, indicatorsAll = true }) do
		if Settings[flag] == nil then
			Settings[flag] = default
		end
	end

	State.onChanged = opts.OnChanged
	State.onUnload = opts.OnUnload
	State.indicators = opts.Indicators or {}
	State.name = opts.Name or "Slotted"
	State.logo = opts.Logo or "S"
	State.loadedAt = os.clock()
	local toggleKey = opts.ToggleKey or Enum.KeyCode.RightShift

	local gui = newInstance("ScreenGui", { Name = State.name, ResetOnSpawn = false, DisplayOrder = 50 }, nil)
	local parented = pcall(function()
		gui.Parent = (gethui and gethui()) or coreGuiService
	end)
	if not parented or not gui.Parent then
		gui.Parent = playerGui
	end
	State.gui = gui
	State.holder = newInstance("Folder", { Name = opts.HolderName or "ZennyObjects" }, gui)

	local camera = workspace.CurrentCamera
	local viewport = camera and camera.ViewportSize or Vector2.new(800, 400)
	local width = math.min(viewport.X - 24, 720)
	local height = math.min(viewport.Y - 24, 380)
	State.mainWidth = width - 20

	local window = newInstance("CanvasGroup", {
		Name = "Window",
		Size = UDim2.fromOffset(width, height),
		Position = UDim2.fromOffset(math.floor((viewport.X - width) / 2), math.floor((viewport.Y - height) / 2)),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.04,
		BorderSizePixel = 0,
		GroupTransparency = 1,
		Visible = false,
	}, gui)
	corner(window, 24)
	newInstance("UIGradient", {
		Rotation = 135,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 14, 14)),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(0, 0, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 18, 18)),
		}),
	}, window)

	-- Glowing edge that fades from the bottom left.
	local edge = newInstance("UIStroke", { Color = COLORS.accent, Thickness = 2, Transparency = 0 }, window)
	newInstance("UIGradient", {
		Rotation = 45,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(0.5, 0.85),
			NumberSequenceKeypoint.new(1, 0.4),
		}),
	}, edge)
	local windowScale = newInstance("UIScale", { Scale = 0.94 }, window)

	-- Soft inner glow along the window border and a faint light from the top.
	local innerGlow = newInstance("Frame", {
		Name = "InnerGlow",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, window)
	corner(innerGlow, 24)
	newInstance("UIStroke", { Color = COLORS.accent, Thickness = 10, Transparency = 0.93 }, innerGlow)
	local topLight = newInstance("Frame", {
		Name = "TopLight",
		Size = UDim2.new(1, 0, 0, 110),
		BackgroundColor3 = COLORS.accent,
		BorderSizePixel = 0,
	}, window)
	newInstance("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.9),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, topLight)

	-- White particles drifting in the background; each one has a halo that twinkles.
	local particleLayer = newInstance("Frame", {
		Name = "Particles",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, window)
	local particles = {}
	for index = 1, 36 do
		local size = math.random(2, 4)
		local dot = newInstance("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(size, size),
			BackgroundColor3 = COLORS.accent,
			BackgroundTransparency = 0.3,
			BorderSizePixel = 0,
		}, particleLayer)
		newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
		local halo = newInstance("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(size * 6, size * 6),
			BackgroundColor3 = COLORS.accent,
			BackgroundTransparency = 0.92,
			BorderSizePixel = 0,
		}, dot)
		newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, halo)

		particles[index] = {
			dot = dot,
			halo = halo,
			x = math.random(),
			y = math.random(),
			vx = (math.random() - 0.5) * 0.02,
			vy = -(0.008 + math.random() * 0.03),
			phase = math.random() * 6.28,
			speed = 0.6 + math.random() * 1.6,
		}
	end

	local glowClock = 0
	connect(runService.Heartbeat, function(delta)
		if not window.Visible then
			return
		end

		glowClock += delta
		for _, particle in ipairs(particles) do
			particle.x = (particle.x + particle.vx * delta) % 1
			particle.y = (particle.y + particle.vy * delta) % 1
			local twinkle = 0.5 + 0.5 * math.sin(glowClock * particle.speed + particle.phase)
			particle.dot.Position = UDim2.fromScale(particle.x, particle.y)
			particle.dot.BackgroundTransparency = 0.8 - 0.65 * twinkle
			particle.halo.BackgroundTransparency = 0.96 - 0.1 * twinkle
		end

		edge.Transparency = 0.05 + 0.2 * (0.5 + 0.5 * math.sin(glowClock * 1.4))
	end)

	-- Main area: top bar and pages.
	local main = newInstance("Frame", {
		Position = UDim2.fromOffset(10, 10),
		Size = UDim2.new(1, -20, 1, -20),
		BackgroundTransparency = 1,
	}, window)

	local topBar = newInstance("Frame", {
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		Active = true,
	}, main)

	-- Logo; dragging it moves the window like the top bar.
	local logoRow = newInstance("Frame", {
		Size = UDim2.fromOffset(112, 40),
		BackgroundTransparency = 1,
		Active = true,
	}, topBar)
	local badge = newInstance("Frame", {
		Position = UDim2.fromOffset(2, 6),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = COLORS.accent,
		BorderSizePixel = 0,
	}, logoRow)
	corner(badge, 8)
	newInstance("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), COLORS.accentDark),
	}, badge)
	newInstance("UIStroke", { Color = COLORS.accent, Thickness = 3, Transparency = 0.8 }, badge)
	newInstance("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = State.logo,
		TextColor3 = COLORS.ink,
		Font = Enum.Font.GothamBlack,
		TextSize = 18,
	}, badge)
	newInstance("TextLabel", {
		Position = UDim2.fromOffset(38, 0),
		Size = UDim2.new(1, -38, 1, 0),
		BackgroundTransparency = 1,
		Text = State.name,
		TextColor3 = COLORS.text,
		TextStrokeColor3 = COLORS.accent,
		TextStrokeTransparency = 0.8,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamBold,
		TextSize = 19,
	}, logoRow)

	local search = newInstance("Frame", {
		Size = UDim2.new(1, -(118 + 240), 0, 34),
		Position = UDim2.fromOffset(118, 3),
		BackgroundColor3 = COLORS.card,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
	}, topBar)
	newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, search)
	outline(search, 0.75)
	newInstance("TextLabel", {
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.fromOffset(20, 34),
		BackgroundTransparency = 1,
		Text = "🔍",
		TextColor3 = COLORS.dim,
		TextSize = 14,
		Font = Enum.Font.Gotham,
	}, search)
	local searchBox = newInstance("TextBox", {
		Position = UDim2.fromOffset(36, 0),
		Size = UDim2.new(1, -44, 1, 0),
		BackgroundTransparency = 1,
		PlaceholderText = "Search features...",
		PlaceholderColor3 = COLORS.dim,
		Text = "",
		TextColor3 = COLORS.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		Font = Enum.Font.Gotham,
		TextSize = 13,
	}, search)

	-- Window controls on the far right.
	local closeButton = newInstance("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundTransparency = 1,
		Text = "✕",
		TextColor3 = COLORS.dim,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		AutoButtonColor = false,
	}, topBar)
	local minimizeButton = newInstance("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -30, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundTransparency = 1,
		Text = "—",
		TextColor3 = COLORS.dim,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		AutoButtonColor = false,
	}, topBar)

	-- User chip.
	local chip = newInstance("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -62, 0.5, 0),
		Size = UDim2.fromOffset(132, 36),
		BackgroundColor3 = COLORS.card,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
	}, topBar)
	newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, chip)
	outline(chip, 0.75)

	local avatar = newInstance("ImageLabel", {
		Position = UDim2.fromOffset(4, 4),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = COLORS.off,
		Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", localPlayer.UserId),
		BorderSizePixel = 0,
	}, chip)
	newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, avatar)
	outline(avatar, 0.2, 1.5)

	newInstance("TextLabel", {
		Position = UDim2.fromOffset(38, 3),
		Size = UDim2.new(1, -44, 0, 16),
		BackgroundTransparency = 1,
		Text = localPlayer.DisplayName,
		TextColor3 = COLORS.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
	}, chip)
	newInstance("TextLabel", {
		Position = UDim2.fromOffset(38, 18),
		Size = UDim2.new(1, -44, 0, 14),
		BackgroundTransparency = 1,
		Text = "● Online",
		TextColor3 = COLORS.accent,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Gotham,
		TextSize = 10,
	}, chip)

	local bell = newInstance("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -200, 0.5, 0),
		Size = UDim2.fromOffset(32, 32),
		BackgroundTransparency = 1,
		Text = "🔔",
		TextColor3 = COLORS.dim,
		Font = Enum.Font.Gotham,
		TextSize = 16,
		AutoButtonColor = false,
	}, topBar)
	connect(bell.MouseButton1Click, function()
		if opts.BellTab then
			State.selectTab(opts.BellTab)
		end
		if opts.OnBell then
			opts.OnBell()
		end
	end)

	-- Horizontal tab strip under the top bar.
	local nav = newInstance("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 44),
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.X,
	}, main)
	newInstance("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
	}, nav)
	newInstance("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2) }, nav)

	local unload = newInstance("TextButton", {
		Size = UDim2.fromOffset(70, 28),
		BackgroundTransparency = 1,
		Text = "Unload",
		TextColor3 = COLORS.accent,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		AutoButtonColor = false,
		LayoutOrder = 99,
	}, nav)
	newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, unload)
	outline(unload, 0.4, 1.5)
	addPress(unload)
	connect(unload.MouseButton1Click, function()
		Window:Unload()
	end)

	local content = newInstance("Frame", {
		Position = UDim2.fromOffset(0, 84),
		Size = UDim2.new(1, 0, 1, -84),
		BackgroundTransparency = 1,
	}, main)

	State.nav = nav
	State.content = content

	-- Tab switching.
	local tabs = State.tabs
	State.selectTab = function(name)
		if not tabs[name] then
			return
		end

		State.activeTab = name
		for tabName, entry in pairs(tabs) do
			local active = tabName == name
			if active then
				entry.page.Visible = true
			else
				task.delay(0.22, function()
					if State.activeTab ~= tabName then
						entry.page.Visible = false
					end
				end)
			end

			tween(entry.page, { GroupTransparency = active and 0 or 1 })
			tween(entry.tab, {
				BackgroundTransparency = active and 0.88 or 1,
				TextColor3 = active and COLORS.text or COLORS.dim,
			})
			tween(entry.indicator, { BackgroundTransparency = active and 0 or 1 })
		end
	end

	-- Search filters rows on every page and jumps to a page with matches.
	local function applySearch(query)
		query = query:lower()
		local counts = {}
		local visibleCards = {}

		for _, entry in ipairs(rowRegistry) do
			if entry.row.Parent then
				local match = query == "" or entry.title:find(query, 1, true) ~= nil
				entry.row.Visible = match

				if match then
					visibleCards[entry.card] = true
					local pageName = pageOfScroll[entry.card.Parent]
					if pageName then
						counts[pageName] = (counts[pageName] or 0) + 1
					end
				end
			end
		end

		for card, header in pairs(sectionHeaders) do
			if card.Parent then
				local visible = query == "" or visibleCards[card] == true
				card.Visible = visible
				header.Visible = visible
			end
		end

		return counts
	end

	connect(searchBox:GetPropertyChangedSignal("Text"), function()
		local counts = applySearch(searchBox.Text)
		if searchBox.Text ~= "" and not counts[State.activeTab] then
			for _, name in ipairs(State.tabOrder) do
				if counts[name] then
					State.selectTab(name)
					break
				end
			end
		end
	end)

	-- Refresh the home stats and info rows twice a second.
	local frames, statsElapsed = 0, 0
	connect(runService.Heartbeat, function(delta)
		frames += 1
		statsElapsed += delta
		if statsElapsed < 0.5 then
			return
		end

		local fps = frames / statsElapsed
		frames, statsElapsed = 0, 0

		if State.home then
			pcall(State.home.update, fps)
		end

		for _, info in ipairs(infoRows) do
			if info.label.Parent then
				local ok, text = pcall(info.get)
				if ok and text ~= nil then
					info.label.Text = tostring(text)
				end
			end
		end
	end)

	-- Open and close with a fade and scale.
	State.setWindowOpen = function(state)
		State.windowOpen = state
		if state then
			window.Visible = true
		else
			task.delay(0.22, function()
				if not State.windowOpen then
					window.Visible = false
				end
			end)
		end

		tween(window, { GroupTransparency = state and 0 or 1 })
		tween(windowScale, { Scale = state and 1 or 0.94 })
	end

	connect(minimizeButton.MouseButton1Click, function()
		State.setWindowOpen(false)
	end)

	-- Close needs a second tap so it is not hit by accident.
	local closeArmed = false
	connect(closeButton.MouseButton1Click, function()
		if closeArmed then
			Window:Unload()
			return
		end

		closeArmed = true
		closeButton.TextColor3 = COLORS.bad
		task.delay(2, function()
			closeArmed = false
			if closeButton.Parent then
				closeButton.TextColor3 = COLORS.dim
			end
		end)
	end)

	-- Floating opener for when the window is hidden.
	local opener = newInstance("TextButton", {
		Position = UDim2.fromOffset(12, math.floor(viewport.Y / 2) - 20),
		Size = UDim2.fromOffset(44, 44),
		BackgroundColor3 = COLORS.accent,
		Text = opts.OpenerText or "Z",
		TextColor3 = COLORS.ink,
		Font = Enum.Font.GothamBlack,
		TextSize = 20,
		AutoButtonColor = false,
	}, gui)
	newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, opener)
	newInstance("UIStroke", { Color = COLORS.accent, Transparency = 0.5, Thickness = 3 }, opener)
	addPress(opener)
	connect(opener.MouseButton1Click, function()
		State.setWindowOpen(not State.windowOpen)
	end)

	-- Keys: window toggle, key capture and bound toggle keys.
	connect(userInputService.InputBegan, function(input, processed)
		if not processed and input.KeyCode == toggleKey then
			State.setWindowOpen(not State.windowOpen)
		end
	end)

	connect(userInputService.InputBegan, function(input, processed)
		-- Taps and clicks carry KeyCode.Unknown; only real keyboard keys may bind or toggle.
		if input.UserInputType ~= Enum.UserInputType.Keyboard or input.KeyCode == Enum.KeyCode.Unknown then
			return
		end

		-- A keybind row is waiting for its key.
		if bindCapture then
			bindCapture(input.KeyCode)
			return
		end

		if processed then
			return
		end

		for _, bind in ipairs(keybinds) do
			local bound = Settings[bind.flag]
			if bound ~= "None" and bound ~= "Unknown" and bound == input.KeyCode.Name then
				if bind.toggle then
					Library:Toggle(bind.toggle, bind.title)
				end
				if bind.callback then
					task.spawn(bind.callback, input.KeyCode)
				end
				break
			end
		end
	end)

	-- Drag the window from the top bar or the logo.
	local dragStart, startPosition
	local function beginDrag(input)
		if isPointer(input) then
			dragStart, startPosition = input.Position, window.Position
		end
	end
	connect(topBar.InputBegan, beginDrag)
	connect(logoRow.InputBegan, beginDrag)
	connect(userInputService.InputChanged, function(input)
		if dragStart and isPointerMove(input) then
			local delta = input.Position - dragStart
			local screen = workspace.CurrentCamera.ViewportSize
			local x = math.clamp(startPosition.X.Offset + delta.X, 0, math.max(screen.X - width, 0))
			local y = math.clamp(startPosition.Y.Offset + delta.Y, 0, math.max(screen.Y - height, 0))
			window.Position = UDim2.fromOffset(x, y)
		end
	end)
	connect(userInputService.InputEnded, function(input)
		if dragStart and isPointer(input) then
			dragStart = nil
		end
	end)

	-- Quick toggle pills for fast changes mid-fight.
	local quick = newInstance("Frame", {
		Position = UDim2.fromOffset(12, math.floor(viewport.Y / 2) + 34),
		Size = UDim2.fromOffset(96, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, gui)
	newInstance("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, quick)

	local quickEntries = {}
	for index, info in ipairs(opts.QuickPills or {}) do
		if Settings[info[2]] == nil then
			Settings[info[2]] = false
		end

		local pill = newInstance("TextButton", {
			Size = UDim2.fromOffset(96, 30),
			BackgroundColor3 = COLORS.off,
			BackgroundTransparency = 0.3,
			Text = info[1],
			TextColor3 = COLORS.dim,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			AutoButtonColor = false,
			LayoutOrder = index,
		}, quick)
		newInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, pill)
		local stroke = newInstance("UIStroke", { Color = COLORS.accent, Transparency = 0.7, Thickness = 1 }, pill)
		addPress(pill)
		quickEntries[index] = { pill = pill, stroke = stroke, key = info[2] }

		connect(pill.MouseButton1Click, function()
			Library:SetFlag(info[2], not Settings[info[2]])
		end)
	end

	local quickElapsed = 0
	connect(runService.Heartbeat, function(delta)
		quickElapsed += delta
		if quickElapsed < 0.15 then
			return
		end

		quickElapsed = 0
		quick.Visible = Settings.quickPills

		for _, entry in ipairs(quickEntries) do
			local on = Settings[entry.key]
			if entry.shown ~= on then
				entry.shown = on
				tween(entry.pill, {
					BackgroundColor3 = on and COLORS.accent or COLORS.off,
					BackgroundTransparency = on and 0.1 or 0.3,
					TextColor3 = on and COLORS.ink or COLORS.dim,
				})
				tween(entry.stroke, { Transparency = on and 0.2 or 0.7 })
			end
		end
	end)

	-- Active feature list on the left.
	local indicatorLabel = newInstance("TextLabel", {
		Position = UDim2.fromOffset(14, 96),
		Size = UDim2.fromOffset(190, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		TextColor3 = COLORS.accent,
		TextStrokeTransparency = 0.5,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		RichText = true,
		Text = "",
	}, gui)

	local indicatorElapsed = 0
	connect(runService.Heartbeat, function(delta)
		indicatorElapsed += delta
		if indicatorElapsed < 0.25 then
			return
		end

		indicatorElapsed = 0
		indicatorLabel.Visible = Settings.indicators

		-- Active features light up; the rest stay dim so the whole kit is visible.
		local lines = { string.format('<font color="#%s"><b>%s</b></font>', COLORS.accent:ToHex(), State.name) }
		for _, info in ipairs(State.indicators) do
			if Settings[info[1]] then
				table.insert(lines, string.format('<font color="#%s">%s</font>', COLORS.good:ToHex(), info[2]))
			elseif Settings.indicatorsAll then
				table.insert(lines, string.format('<font color="#%s">%s</font>', COLORS.dim:ToHex(), info[2]))
			end
		end
		indicatorLabel.Text = table.concat(lines, "\n")
	end)

	return Window
end

return Library
