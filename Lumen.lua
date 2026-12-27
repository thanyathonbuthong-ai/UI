--[[
	Lumen UI: ModuleScript สำหรับเกม Roblox ของคุณเอง
	วางใน ReplicatedStorage แล้ว require จาก LocalScript
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local Lumen = {}

Lumen.DefaultTheme = {
	Base = Color3.fromRGB(23, 20, 42),
	Surface = Color3.fromRGB(34, 30, 58),
	Raised = Color3.fromRGB(48, 42, 82),
	Text = Color3.fromRGB(243, 240, 255),
	Muted = Color3.fromRGB(164, 157, 196),
	Accent = Color3.fromRGB(255, 122, 107),
	Secondary = Color3.fromRGB(94, 230, 197),
}

local Window, Tab, Section = {}, {}, {}
Window.__index, Tab.__index, Section.__index = Window, Tab, Section

---------------------------------------------------------------- helpers
local function new(class, props, children)
	local inst = Instance.new(class)
	for key, value in pairs(props or {}) do
		inst[key] = value
	end
	for _, child in ipairs(children or {}) do
		child.Parent = inst
	end
	return inst
end

local function corner(radius)
	return new("UICorner", { CornerRadius = UDim.new(0, radius) })
end

local function pad(all)
	local u = UDim.new(0, all)
	return new("UIPadding", { PaddingTop = u, PaddingBottom = u, PaddingLeft = u, PaddingRight = u })
end

local function list(gap, horizontal)
	return new("UIListLayout", {
		Padding = UDim.new(0, gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
	})
end

local function tween(inst, props, time)
	TweenService:Create(inst, TweenInfo.new(time or 0.18, Enum.EasingStyle.Quint), props):Play()
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

---------------------------------------------------------------- window internals
function Window:_connect(signal, fn)
	local connection = signal:Connect(fn)
	table.insert(self._connections, connection)
	return connection
end

function Window:_paint(inst, prop, key)
	self._painted[inst] = self._painted[inst] or {}
	self._painted[inst][prop] = key
	inst[prop] = self.Theme[key]
	return inst
end

function Window:_text(parent, text, props, colorKey)
	local label = new("TextLabel", {
		BackgroundTransparency = 1,
		Font = Enum.Font.BuilderSansMedium,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		Text = text,
		Size = UDim2.new(1, 0, 0, 20),
		Parent = parent,
	})
	for key, value in pairs(props or {}) do
		label[key] = value
	end
	return self:_paint(label, "TextColor3", colorKey or "Text")
end

function Window:_button(parent, text, props, bgKey)
	local button = new("TextButton", {
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Font = Enum.Font.BuilderSansBold,
		TextSize = 14,
		Text = text,
		Size = UDim2.new(1, 0, 0, 34),
		Parent = parent,
	}, { corner(10) })
	for key, value in pairs(props or {}) do
		button[key] = value
	end
	self:_paint(button, "BackgroundColor3", bgKey or "Raised")
	self:_paint(button, "TextColor3", "Text")
	return button
end

-- ลากด้วยเมาส์หรือนิ้ว: begin(input), move(input), finish()
function Window:_drag(handle, begin, move, finish)
	local active
	self:_connect(handle.InputBegan, function(input)
		if active or not isPress(input) then
			return
		end
		active = input
		if begin then
			begin(input)
		end
	end)
	self:_connect(UserInputService.InputChanged, function(input)
		if not active then
			return
		end
		local mouse = active.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseMovement
		if mouse or input == active then
			move(input)
		end
	end)
	self:_connect(UserInputService.InputEnded, function(input)
		if active and (input == active or input.UserInputType == active.UserInputType
			and input.UserInputType == Enum.UserInputType.MouseButton1) then
			active = nil
			if finish then
				finish()
			end
		end
	end)
end

function Window:_clamp(x, y)
	local screen = self.Gui.AbsoluteSize
	local size = self.Root.AbsoluteSize
	return math.clamp(x, 0, math.max(0, screen.X - size.X)), math.clamp(y, 0, math.max(0, screen.Y - size.Y))
end

function Window:_layout()
	local screen = self.Gui.AbsoluteSize
	if screen.X <= 0 then
		return
	end
	local narrow = screen.X < 640
	self.Narrow = narrow
	local width = math.min(self._wanted.X, screen.X - 16)
	local height = math.min(self._wanted.Y, screen.Y - 16)
	self.Root.Size = UDim2.fromOffset(width, height)
	local x, y = self.Root.Position.X.Offset, self.Root.Position.Y.Offset
	if not self._placed then
		x, y = (screen.X - width) / 2, (screen.Y - height) / 2
		self._placed = true
	end
	x = math.clamp(x, 0, math.max(0, screen.X - width))
	y = math.clamp(y, 0, math.max(0, screen.Y - height))
	self.Root.Position = UDim2.fromOffset(x, y)

	-- จอกว้าง: แถบเมนูอยู่ซ้าย / จอแคบ: ย้ายลงล่าง
	self.Rail.Position = narrow and UDim2.new(0, 8, 1, -60) or UDim2.fromOffset(8, 56)
	self.Rail.Size = narrow and UDim2.new(1, -16, 0, 52) or UDim2.new(0, 132, 1, -64)
	self.RailLayout.FillDirection = narrow and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
	self.Body.Position = narrow and UDim2.fromOffset(8, 56) or UDim2.fromOffset(148, 56)
	self.Body.Size = narrow and UDim2.new(1, -16, 1, -124) or UDim2.new(1, -156, 1, -64)
	self.Grip.Visible = not narrow
	for _, tab in ipairs(self.Tabs) do
		tab:_layout(narrow)
	end
end

---------------------------------------------------------------- window
function Lumen.new(options)
	options = options or {}
	local self = setmetatable({
		Flags = {},
		Tabs = {},
		Theme = table.clone(Lumen.DefaultTheme),
		ToggleKey = options.ToggleKey or Enum.KeyCode.RightShift,
		_wanted = options.Size or Vector2.new(660, 440),
		_connections = {},
		_painted = setmetatable({}, { __mode = "k" }),
		_refresh = {},
		_keybinds = {},
		_order = 0,
	}, Window)

	self.Gui = new("ScreenGui", {
		Name = "LumenUI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 50,
		Parent = options.Parent or Players.LocalPlayer:WaitForChild("PlayerGui"),
	})

	self.Root = new("Frame", { BorderSizePixel = 0, ClipsDescendants = true, Parent = self.Gui }, { corner(18) })
	self:_paint(self.Root, "BackgroundColor3", "Base")

	local header = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 52), Active = true, Parent = self.Root })
	local dot = new("Frame", { Position = UDim2.fromOffset(18, 19), Size = UDim2.fromOffset(14, 14), Rotation = 45, BorderSizePixel = 0, Parent = header }, { corner(4) })
	self:_paint(dot, "BackgroundColor3", "Accent")
	self:_text(header, options.Title or "Lumen", {
		Position = UDim2.fromOffset(44, 0),
		Size = UDim2.new(1, -100, 1, 0),
		Font = Enum.Font.BuilderSansExtraBold,
		TextSize = 19,
	})
	local hide = self:_button(header, "–", { Position = UDim2.new(1, -44, 0, 10), Size = UDim2.fromOffset(32, 32) })
	self:_connect(hide.Activated, function()
		self:SetVisible(false)
	end)

	self.Rail = new("ScrollingFrame", {
		BorderSizePixel = 0, ScrollBarThickness = 0,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.XY,
		Parent = self.Root,
	}, { corner(14), pad(6) })
	self:_paint(self.Rail, "BackgroundColor3", "Surface")
	self.RailLayout = list(6)
	self.RailLayout.Parent = self.Rail

	self.Body = new("Frame", { BackgroundTransparency = 1, Parent = self.Root })

	self.Grip = new("TextButton", {
		Text = "◢", TextSize = 12, BackgroundTransparency = 1,
		Position = UDim2.new(1, -18, 1, -18), Size = UDim2.fromOffset(18, 18), ZIndex = 5, Parent = self.Root,
	})
	self:_paint(self.Grip, "TextColor3", "Muted")

	self.Opener = self:_button(self.Gui, "◆", {
		Position = UDim2.fromOffset(12, 80), Size = UDim2.fromOffset(46, 46), TextSize = 20, Visible = false,
	}, "Accent")

	self.Toasts = new("Frame", {
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 12), Size = UDim2.new(0, 260, 1, -24), Parent = self.Gui,
	}, { list(8) })

	-- ลากหน้าต่าง
	local startInput, startPos
	self:_drag(header, function(input)
		startInput, startPos = input.Position, self.Root.Position
	end, function(input)
		local delta = input.Position - startInput
		local x, y = self:_clamp(startPos.X.Offset + delta.X, startPos.Y.Offset + delta.Y)
		self.Root.Position = UDim2.fromOffset(x, y)
	end)
	-- ปรับขนาด
	local sizeInput, startSize
	self:_drag(self.Grip, function(input)
		sizeInput, startSize = input.Position, self.Root.AbsoluteSize
	end, function(input)
		local delta = input.Position - sizeInput
		self._wanted = Vector2.new(math.max(480, startSize.X + delta.X), math.max(300, startSize.Y + delta.Y))
		self:_layout()
	end)
	-- ปุ่มเปิดกลับ: ลากได้ และแตะเพื่อเปิด
	local openInput, openPos, moved
	self:_drag(self.Opener, function(input)
		openInput, openPos, moved = input.Position, self.Opener.Position, false
	end, function(input)
		local delta = input.Position - openInput
		moved = moved or delta.Magnitude > 6
		self.Opener.Position = UDim2.fromOffset(openPos.X.Offset + delta.X, openPos.Y.Offset + delta.Y)
	end, function()
		if not moved then
			self:SetVisible(true)
		end
	end)

	self:_connect(UserInputService.InputBegan, function(input, processed)
		if self._listening then
			self._listening(input)
			return
		end
		if processed then
			return
		end
		if input.KeyCode == self.ToggleKey then
			self:SetVisible(not self.Root.Visible)
		end
		for _, bind in ipairs(self._keybinds) do
			bind.press(input)
		end
	end)
	self:_connect(UserInputService.InputEnded, function(input)
		for _, bind in ipairs(self._keybinds) do
			bind.release(input)
		end
	end)
	self:_connect(self.Gui:GetPropertyChangedSignal("AbsoluteSize"), function()
		self:_layout()
	end)

	self:_layout()
	return self
end

function Window:SetVisible(visible)
	self.Root.Visible = visible
	self.Opener.Visible = not visible
end

function Window:SetTheme(changes)
	for key, value in pairs(changes) do
		assert(self.Theme[key], "Unknown theme key: " .. tostring(key))
		self.Theme[key] = value
	end
	for inst, props in pairs(self._painted) do
		for prop, key in pairs(props) do
			inst[prop] = self.Theme[key]
		end
	end
	for _, refresh in ipairs(self._refresh) do
		refresh()
	end
end

function Window:Notify(info)
	local card = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0, BackgroundTransparency = 1, Parent = self.Toasts,
	}, { corner(12), pad(12), list(4) })
	self:_paint(card, "BackgroundColor3", "Raised")
	self:_text(card, info.Title or "Lumen", { AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.BuilderSansBold }, "Secondary")
	self:_text(card, info.Text or "", { AutomaticSize = Enum.AutomaticSize.Y, TextSize = 14 })
	tween(card, { BackgroundTransparency = 0 })
	task.delay(info.Duration or 3, function()
		card:Destroy()
	end)
end

function Window:ExportConfig()
	local data = {}
	for id, control in pairs(self.Flags) do
		if control._save then
			data[id] = control._save()
		end
	end
	return HttpService:JSONEncode(data)
end

function Window:ImportConfig(json)
	local ok, data = pcall(HttpService.JSONDecode, HttpService, json)
	if not ok or type(data) ~= "table" then
		return false, "invalid JSON"
	end
	local failed = {}
	for id, value in pairs(data) do
		local control = self.Flags[id]
		if control and control._load and not pcall(control._load, value) then
			table.insert(failed, id)
		end
	end
	if #failed > 0 then
		return false, "failed: " .. table.concat(failed, ", ")
	end
	return true
end

function Window:Destroy()
	for _, connection in ipairs(self._connections) do
		connection:Disconnect()
	end
	table.clear(self._connections)
	table.clear(self._keybinds)
	self._listening = nil
	self.Gui:Destroy()
end

---------------------------------------------------------------- tabs & sections
function Window:AddTab(name, glyph)
	local tab = setmetatable({ Window = self, _sections = 0 }, Tab)
	tab.Button = self:_button(self.Rail, (glyph and glyph .. "  " or "") .. name, {
		Size = UDim2.fromOffset(120, 40),
	}, "Surface")
	tab.Page = new("ScrollingFrame", {
		BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3,
		Visible = false, Parent = self.Body,
	})
	tab.Layout = list(8, true)
	tab.Layout.Parent = tab.Page
	tab.Columns = {}
	for index = 1, 2 do
		tab.Columns[index] = new("Frame", {
			BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = index, Parent = tab.Page,
		}, { list(8) })
	end
	table.insert(self.Tabs, tab)
	self:_connect(tab.Button.Activated, function()
		self:SelectTab(tab)
	end)
	tab:_layout(self.Narrow)
	if #self.Tabs == 1 then
		self:SelectTab(tab)
	end
	return tab
end

function Window:SelectTab(selected)
	for _, tab in ipairs(self.Tabs) do
		local on = tab == selected
		tab.Page.Visible = on
		self._painted[tab.Button].BackgroundColor3 = on and "Raised" or "Surface"
		tween(tab.Button, { BackgroundColor3 = self.Theme[on and "Raised" or "Surface"] })
	end
end

function Tab:_layout(narrow)
	self.Layout.FillDirection = narrow and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
	for _, column in ipairs(self.Columns) do
		column.Size = narrow and UDim2.new(1, -6, 0, 0) or UDim2.new(0.5, -7, 0, 0)
	end
end

function Tab:AddSection(title, column)
	self._sections = self._sections + 1
	local window = self.Window
	local frame = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0,
		Parent = self.Columns[column or ((self._sections - 1) % 2 + 1)],
	}, { corner(14), pad(12), list(10) })
	window:_paint(frame, "BackgroundColor3", "Surface")
	window:_text(frame, title, { Font = Enum.Font.BuilderSansExtraBold, TextSize = 16 }, "Secondary")
	return setmetatable({ Window = window, Frame = frame, Page = self.Page }, Section)
end

---------------------------------------------------------------- component base
function Section:_row(height)
	local window = self.Window
	window._order = window._order + 1
	return new("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, height or 0),
		AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = window._order, Parent = self.Frame,
	}, { list(6) })
end

function Section:_control(id, row, initial, options)
	local window = self.Window
	local control = { Value = initial, Row = row, _listeners = {} }
	function control:Get()
		return self.Value
	end
	function control:OnChanged(fn)
		table.insert(self._listeners, fn)
		return self
	end
	function control:SetVisible(visible)
		self.Row.Visible = visible
		return self
	end
	function control:DependsOn(other, expected)
		local function update()
			self.Row.Visible = other.Value == expected
		end
		other:OnChanged(update)
		update()
		return self
	end
	function control:_emit(silent)
		if self._render then
			self._render()
		end
		if silent then
			return
		end
		local callbacks = { options.Callback }
		for _, fn in ipairs(self._listeners) do
			table.insert(callbacks, fn)
		end
		for _, fn in pairs(callbacks) do
			task.spawn(function(value)
				local ok, err = pcall(fn, value)
				if not ok then
					warn("[Lumen] " .. tostring(id) .. ": " .. tostring(err))
				end
			end, self.Value)
		end
	end
	if id then
		assert(not window.Flags[id], "Duplicate control id: " .. id)
		window.Flags[id] = control
	end
	return control
end

---------------------------------------------------------------- components
function Section:AddLabel(text)
	local row = self:_row()
	local label = self.Window:_text(row, text, { AutomaticSize = Enum.AutomaticSize.Y, TextSize = 14 }, "Muted")
	return { Set = function(_, value) label.Text = value end }
end

function Section:AddButton(options)
	local button = self.Window:_button(self:_row(), options.Text)
	local armed = false
	self.Window:_connect(button.Activated, function()
		if options.Confirm and not armed then
			armed, button.Text = true, "กดอีกครั้งเพื่อยืนยัน"
			task.delay(2, function()
				armed, button.Text = false, options.Text
			end)
			return
		end
		armed, button.Text = false, options.Text
		if options.Callback then
			task.spawn(options.Callback)
		end
	end)
	return button
end

function Section:AddToggle(id, options)
	local window = self.Window
	local row = self:_row()
	local hit = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), Parent = row })
	window:_text(hit, options.Text, { Size = UDim2.new(1, -54, 1, 0) })
	local track = new("Frame", { Position = UDim2.new(1, -44, 0.5, -12), Size = UDim2.fromOffset(44, 24), BorderSizePixel = 0, Parent = hit }, { corner(12) })
	local knob = new("Frame", { Size = UDim2.fromOffset(18, 18), BorderSizePixel = 0, Parent = track }, { corner(9) })
	window:_paint(knob, "BackgroundColor3", "Text")
	local control = self:_control(id, row, options.Default == true, options)
	control._render = function()
		tween(track, { BackgroundColor3 = window.Theme[control.Value and "Accent" or "Raised"] })
		tween(knob, { Position = UDim2.fromOffset(control.Value and 23 or 3, 3) })
	end
	function control:Set(value, silent)
		self.Value = value == true
		self:_emit(silent)
	end
	control._save = function() return control.Value end
	control._load = function(value) control:Set(value) end
	table.insert(window._refresh, control._render)
	window:_connect(hit.Activated, function()
		control:Set(not control.Value)
	end)
	control._render()
	return control
end

function Section:AddSlider(id, options)
	local window = self.Window
	local low, high, step = options.Min or 0, options.Max or 100, options.Step or 1
	assert(high > low and step > 0, "Slider needs Max > Min and Step > 0")
	local row = self:_row()
	local label = window:_text(row, "")
	local hit = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22), Parent = row })
	local track = new("Frame", { Position = UDim2.new(0, 0, 0.5, -4), Size = UDim2.new(1, 0, 0, 8), BorderSizePixel = 0, Parent = hit }, { corner(4) })
	window:_paint(track, "BackgroundColor3", "Raised")
	local fill = new("Frame", { BorderSizePixel = 0, Parent = track }, { corner(4) })
	window:_paint(fill, "BackgroundColor3", "Accent")

	local function snap(value)
		value = low + math.floor((value - low) / step + 0.5) * step
		return math.clamp(tonumber(string.format("%.6f", value)), low, high)
	end
	local control = self:_control(id, row, snap(options.Default or low), options)
	control._render = function()
		label.Text = options.Text .. ": " .. tostring(control.Value) .. (options.Suffix or "")
		fill.Size = UDim2.fromScale((control.Value - low) / (high - low), 1)
	end
	function control:Set(value, silent)
		value = snap(assert(tonumber(value), "number expected"))
		if value == self.Value then
			return
		end
		self.Value = value
		self:_emit(silent)
	end
	control._save = function() return control.Value end
	control._load = function(value) control:Set(value) end

	local function follow(input)
		local alpha = (input.Position.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X)
		control:Set(low + math.clamp(alpha, 0, 1) * (high - low))
	end
	local page = self.Page
	window:_drag(hit, function(input)
		page.ScrollingEnabled = false
		follow(input)
	end, follow, function()
		page.ScrollingEnabled = true
	end)
	control._render()
	return control
end

function Section:AddDropdown(id, options)
	local window = self.Window
	local multi = options.Multi == true
	local row = self:_row()
	window:_text(row, options.Text)
	local head = window:_button(row, "")
	local menu = new("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, Visible = false, Parent = row,
	}, { list(4) })
	local values = table.clone(options.Values or {})
	local items = {}

	local initial = options.Default
	if multi then
		initial = table.clone(options.Default or {})
	elseif initial == nil then
		initial = values[1]
	end
	local control = self:_control(id, row, initial, options)

	local function selected(value)
		if multi then
			return table.find(control.Value, value) ~= nil
		end
		return control.Value == value
	end
	control._render = function()
		local shown = multi and table.concat(control.Value, ", ") or control.Value
		head.Text = (shown == nil or shown == "") and "เลือก…" or tostring(shown)
		head.TextTruncate = Enum.TextTruncate.AtEnd
		for value, item in pairs(items) do
			item.Text = (selected(value) and "● " or "○ ") .. value
		end
	end
	function control:Set(value, silent)
		if multi then
			local clean = {}
			for _, entry in ipairs(value) do
				if table.find(values, entry) then
					table.insert(clean, entry)
				end
			end
			self.Value = clean
		else
			assert(value == nil or table.find(values, value), "value not in list")
			self.Value = value
		end
		self:_emit(silent)
	end
	function control:SetValues(list_)
		for _, item in pairs(items) do
			item:Destroy()
		end
		table.clear(items)
		values = table.clone(list_)
		for index, value in ipairs(values) do
			local item = window:_button(menu, value, { LayoutOrder = index, Size = UDim2.new(1, 0, 0, 30) })
			items[value] = item
			item.Activated:Connect(function()
				if multi then
					local nextValue = table.clone(control.Value)
					local found = table.find(nextValue, value)
					if found then
						table.remove(nextValue, found)
					else
						table.insert(nextValue, value)
					end
					control:Set(nextValue)
				else
					menu.Visible = false
					control:Set(value)
				end
			end)
		end
		if multi then
			control:Set(control.Value, true)
		elseif not table.find(values, control.Value) then
			control:Set(values[1], true)
		else
			control._render()
		end
	end
	control._save = function() return control.Value end
	control._load = function(value) control:Set(value) end
	window:_connect(head.Activated, function()
		menu.Visible = not menu.Visible
	end)
	control:SetValues(values)
	return control
end

function Section:AddTextbox(id, options)
	local window = self.Window
	local row = self:_row()
	window:_text(row, options.Text)
	local box = new("TextBox", {
		Size = UDim2.new(1, 0, 0, 34), BorderSizePixel = 0, ClearTextOnFocus = false,
		Font = Enum.Font.BuilderSans, TextSize = 14, Text = "",
		PlaceholderText = options.Placeholder or "", Parent = row,
	}, { corner(10), pad(8) })
	window:_paint(box, "BackgroundColor3", "Raised")
	window:_paint(box, "TextColor3", "Text")
	window:_paint(box, "PlaceholderColor3", "Muted")
	local control = self:_control(id, row, tostring(options.Default or ""), options)
	control._render = function() box.Text = control.Value end
	function control:Set(value, silent)
		value = tostring(value)
		if options.Numeric and value ~= "" and not tonumber(value) then
			self._render()
			return
		end
		if options.MaxLength then
			value = string.sub(value, 1, (utf8.offset(value, options.MaxLength + 1) or #value + 1) - 1)
		end
		self.Value = value
		self:_emit(silent)
	end
	control._save = function() return control.Value end
	control._load = function(value) control:Set(value) end
	window:_connect(box.FocusLost, function()
		control:Set(box.Text)
	end)
	control._render()
	return control
end

-- Value = true/false (สถานะทำงาน), Key = ปุ่มที่ผูกไว้
function Section:AddKeybind(id, options)
	local window = self.Window
	local modes = { "Toggle", "Hold", "Always" }
	local row = self:_row()
	window:_text(row, options.Text)
	local line = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34), Parent = row })
	local keyButton = window:_button(line, "", { Size = UDim2.new(0.6, -3, 1, 0) })
	local modeButton = window:_button(line, "", { Size = UDim2.new(0.4, -3, 1, 0), Position = UDim2.new(0.6, 3, 0, 0) })
	local control = self:_control(id, row, false, options)
	control.Key = options.Default
	control.Mode = options.Mode or "Toggle"
	local listening = false

	local function matches(input)
		local key = control.Key
		if not key then
			return false
		end
		return input.KeyCode == key or input.UserInputType == key
	end
	local function setActive(active)
		if active ~= control.Value then
			control.Value = active
			control:_emit()
		end
	end
	control._render = function()
		keyButton.Text = listening and "กดปุ่ม…" or (control.Key and control.Key.Name or "ไม่ได้ตั้ง")
		modeButton.Text = control.Mode
	end
	function control:SetKey(key)
		setActive(false)
		self.Key = key
		if options.ChangedCallback then
			options.ChangedCallback(key)
		end
		self._render()
		setActive(self.Mode == "Always")
	end
	function control:SetMode(mode)
		assert(table.find(modes, mode), "unknown keybind mode")
		self.Mode = mode
		self._render()
		setActive(mode == "Always")
	end
	control._save = function()
		return { key = control.Key and control.Key.Name, mode = control.Mode }
	end
	control._load = function(data)
		local key
		if data.key then
			local isMouse = string.sub(data.key, 1, 5) == "Mouse"
			key = isMouse and Enum.UserInputType[data.key] or Enum.KeyCode[data.key]
		end
		control:SetKey(key)
		control:SetMode(data.mode)
	end

	window:_connect(keyButton.Activated, function()
		if window._listening then
			return
		end
		listening = true
		control._render()
		-- Escape = ยกเลิก, Backspace = ล้างปุ่ม
		window._listening = function(input)
			local key
			if input.UserInputType == Enum.UserInputType.Keyboard then
				key = input.KeyCode
			elseif string.sub(input.UserInputType.Name, 1, 5) == "Mouse" then
				key = input.UserInputType
			else
				return
			end
			window._listening, listening = nil, false
			if key == Enum.KeyCode.Backspace then
				control:SetKey(nil)
			elseif key ~= Enum.KeyCode.Escape then
				control:SetKey(key)
			end
			control._render()
		end
	end)
	window:_connect(modeButton.Activated, function()
		control:SetMode(modes[table.find(modes, control.Mode) % #modes + 1])
	end)
	table.insert(window._keybinds, {
		press = function(input)
			if matches(input) then
				if control.Mode == "Toggle" then
					setActive(not control.Value)
				elseif control.Mode == "Hold" then
					setActive(true)
				end
			end
		end,
		release = function(input)
			if control.Mode == "Hold" and matches(input) then
				setActive(false)
			end
		end,
	})
	control._render()
	if control.Mode == "Always" then
		setActive(true)
	end
	return control
end

function Section:AddColorPicker(id, options)
	local window = self.Window
	local row = self:_row()
	window:_text(row, options.Text)
	local swatch = window:_button(row, "")
	window._painted[swatch] = nil
	local panel = new("Frame", {
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, Visible = false, Parent = row,
	}, { list(6) })
	local control = self:_control(id, row, options.Default or Color3.new(1, 1, 1), options)
	local hsv = { control.Value:ToHSV() }
	local knobs = {}

	control._render = function()
		swatch.BackgroundColor3 = control.Value
		swatch.Text = "#" .. control.Value:ToHex()
		swatch.TextColor3 = hsv[3] > 0.6 and hsv[2] < 0.6 and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)
		for index, knob in ipairs(knobs) do
			knob.Position = UDim2.new(hsv[index], -3, 0, -2)
		end
	end
	function control:Set(value, silent)
		assert(typeof(value) == "Color3", "Color3 expected")
		self.Value = value
		hsv = { value:ToHSV() }
		self:_emit(silent)
	end

	local page = self.Page
	for index = 1, 3 do -- Hue, Saturation, Value
		local bar = new("TextButton", {
			Text = "", AutoButtonColor = false, BorderSizePixel = 0,
			BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.new(1, 0, 0, 16),
			LayoutOrder = index, Parent = panel,
		}, { corner(8) })
		local points = {}
		for step = 0, 6 do
			local t = step / 6
			local color = index == 1 and Color3.fromHSV(t, 1, 1)
				or index == 2 and Color3.new(1, 1, 1):Lerp(Color3.fromRGB(255, 90, 90), t)
				or Color3.new(t, t, t)
			table.insert(points, ColorSequenceKeypoint.new(t, color))
		end
		new("UIGradient", { Color = ColorSequence.new(points), Parent = bar })
		knobs[index] = new("Frame", { Size = UDim2.fromOffset(6, 20), BackgroundColor3 = Color3.new(1, 1, 1), Parent = bar }, {
			corner(3), new("UIStroke", { Color = Color3.new(0, 0, 0) }),
		})
		local function follow(input)
			hsv[index] = math.clamp((input.Position.X - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
			control.Value = Color3.fromHSV(hsv[1], hsv[2], hsv[3])
			control:_emit()
		end
		window:_drag(bar, function(input)
			page.ScrollingEnabled = false
			follow(input)
		end, follow, function()
			page.ScrollingEnabled = true
		end)
	end
	control._save = function() return "#" .. control.Value:ToHex() end
	control._load = function(hex) control:Set(Color3.fromHex(hex)) end
	window:_connect(swatch.Activated, function()
		panel.Visible = not panel.Visible
	end)
	control._render()
	return control
end

-- เพิ่ม component ใหม่: Lumen.RegisterComponent("Name", function(section, ...) end)
function Lumen.RegisterComponent(name, builder)
	assert(not Section["Add" .. name], "Component already exists: " .. name)
	Section["Add" .. name] = builder
end

return Lumen
