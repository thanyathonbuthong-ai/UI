--[[  BrickUI : เหลี่ยมคม / เมนู Dock ด้านล่าง / หน้าย่อยด้านซ้าย / บล็อก 2 คอลัมน์ ]]
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local Http = game:GetService("HttpService")

local Lib = { Flags = {}, _conns = {}, _paint = {}, _binds = {} }
local Lucide
pcall(function()
	Lucide = loadstring(game:HttpGet("https://github.com/latte-soft/lucide-roblox/releases/latest/download/lucide-roblox.luau"))()
end)

local rgb = Color3.fromRGB
local Themes = {
	Onyx     = { bg = rgb(19,19,22), block = rgb(28,28,33), cell = rgb(44,44,51), text = rgb(238,238,241), dim = rgb(140,140,150), accent = rgb(242,242,245), on = rgb(19,19,22) },
	Midnight = { bg = rgb(14,17,28), block = rgb(22,27,43), cell = rgb(36,44,68), text = rgb(232,238,255), dim = rgb(130,142,175), accent = rgb(96,156,255), on = rgb(10,14,26) },
	Mint     = { bg = rgb(13,21,19), block = rgb(21,33,30), cell = rgb(34,52,47), text = rgb(234,252,247), dim = rgb(128,165,153), accent = rgb(94,234,186), on = rgb(8,24,18) },
	Crimson  = { bg = rgb(21,13,13), block = rgb(33,21,21), cell = rgb(53,33,33), text = rgb(255,238,238), dim = rgb(175,135,135), accent = rgb(240,62,72), on = rgb(255,255,255) },
	Sakura   = { bg = rgb(25,19,23), block = rgb(37,28,34), cell = rgb(57,43,52), text = rgb(255,242,247), dim = rgb(180,145,162), accent = rgb(255,176,206), on = rgb(40,16,28) },
	Gold     = { bg = rgb(20,17,13), block = rgb(32,27,20), cell = rgb(51,43,31), text = rgb(255,250,238), dim = rgb(172,157,125), accent = rgb(232,196,96), on = rgb(28,20,4) },
}
local T = {}
for k, v in pairs(Themes.Onyx) do T[k] = v end

----------------------------------------------------------------- helpers
local function new(class, props, parent)
	local o = Instance.new(class)
	if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
	if o:IsA("GuiButton") then o.AutoButtonColor = false end
	for k, v in pairs(props or {}) do o[k] = v end
	o.Parent = parent
	return o
end
local function paint(o, prop, key)
	o[prop] = T[key]
	table.insert(Lib._paint, function() if o.Parent then o[prop] = T[key] end end)
end
local function on(signal, fn)
	local c = signal:Connect(fn)
	table.insert(Lib._conns, c)
	return c
end
local function tween(o, props, t) TS:Create(o, TweenInfo.new(t or 0.14, Enum.EasingStyle.Quad), props):Play() end
local function list(parent, gap, horizontal)
	return new("UIListLayout", { Padding = UDim.new(0, gap or 4), SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical }, parent)
end
local function pad(parent, n)
	new("UIPadding", { PaddingTop = UDim.new(0, n), PaddingBottom = UDim.new(0, n), PaddingLeft = UDim.new(0, n), PaddingRight = UDim.new(0, n) }, parent)
end
local function box(parent, size, key, props)
	local f = new("Frame", { Size = size }, parent)
	paint(f, "BackgroundColor3", key)
	for k, v in pairs(props or {}) do f[k] = v end
	return f
end
local function text(parent, str, key, props)
	local l = new("TextLabel", { BackgroundTransparency = 1, Text = str, Font = Enum.Font.GothamMedium, TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.fromScale(1, 1), TextTruncate = Enum.TextTruncate.AtEnd }, parent)
	paint(l, "TextColor3", key or "text")
	for k, v in pairs(props or {}) do l[k] = v end
	return l
end
local function button(parent, size, key, props)
	local b = new("TextButton", { Size = size, Text = "" }, parent)
	if key then paint(b, "BackgroundColor3", key) else b.BackgroundTransparency = 1 end
	for k, v in pairs(props or {}) do b[k] = v end
	return b
end
local function icon(parent, name, size, key, props)
	local img = new("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromOffset(size, size),
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) }, parent)
	if Lucide then
		pcall(function()
			local a = Lucide.GetAsset(name, 48)
			img.Image, img.ImageRectSize, img.ImageRectOffset = a.Url, a.ImageRectSize, a.ImageRectOffset
		end)
	end
	paint(img, "ImageColor3", key or "text")
	for k, v in pairs(props or {}) do img[k] = v end
	return img
end
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function drag(handle, fn, began)
	on(handle.InputBegan, function(i)
		if not isPress(i) then return end
		if began then began(i) end
		fn(i)
		local move, stop
		move = UIS.InputChanged:Connect(function(m)
			if m.UserInputType == Enum.UserInputType.MouseMovement or m == i then fn(m) end
		end)
		stop = UIS.InputEnded:Connect(function(e)
			if e == i or e.UserInputType == Enum.UserInputType.MouseButton1 then move:Disconnect() stop:Disconnect() end
		end)
	end)
end
local function movable(handle, target)
	local from, start
	drag(handle, function(i)
		local d = i.Position - from
		target.Position = UDim2.new(start.X.Scale, start.X.Offset + d.X, start.Y.Scale, start.Y.Offset + d.Y)
	end, function(i) from, start = i.Position, target.Position end)
end

----------------------------------------------------------------- theme / config
function Lib:SetTheme(name)
	local p = type(name) == "table" and name or Themes[name]
	if not p then return end
	for k, v in pairs(p) do T[k] = v end
	for _, f in ipairs(self._paint) do f() end
end
function Lib:Save(name)
	if not writefile then return false end
	local data = {}
	for flag, c in pairs(self.Flags) do
		local v = c.Get()
		if typeof(v) == "Color3" then v = { hex = v:ToHex() } end
		data[flag] = v
	end
	return pcall(function()
		if makefolder and not isfolder(self.Folder) then makefolder(self.Folder) end
		writefile(self.Folder .. "/" .. name .. ".json", Http:JSONEncode(data))
	end)
end
function Lib:Load(name)
	local ok, data = pcall(function() return Http:JSONDecode(readfile(self.Folder .. "/" .. name .. ".json")) end)
	if not ok then return false end
	for flag, v in pairs(data) do
		local c = self.Flags[flag]
		if c then
			if type(v) == "table" and v.hex then v = Color3.fromHex(v.hex) end
			c.Set(v)
		end
	end
	return true
end
function Lib:Configs()
	local out = {}
	pcall(function()
		for _, path in ipairs(listfiles(self.Folder)) do
			local n = path:match("([^/\\]+)%.json$")
			if n then table.insert(out, n) end
		end
	end)
	return out
end

----------------------------------------------------------------- controls
local Block = {}
Block.__index = Block

local function row(block, name, height)
	local holder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, block.body)
	list(holder, 3)
	local head = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, height or 28) }, holder)
	local label = name and text(head, name, "text", { Size = UDim2.new(0.55, -18, 0, 28), Position = UDim2.fromOffset(18, 0) })
	if name then
		local pin = button(head, UDim2.fromOffset(14, 28))
		local ic = icon(pin, "pin", 11, "cell")
		local pinned
		on(pin.MouseButton1Click, function()
			if pinned then pinned:Destroy() pinned = nil paint(ic, "ImageColor3", "cell") return end
			paint(ic, "ImageColor3", "accent")
			pinned = block.window:_shortcut(name, block.page)
		end)
		table.insert(block.window.index, { name = name, page = block.page })
	end
	return holder, head, label
end

local function register(block, opts, control)
	Lib.Flags[opts.Flag or (block.path .. "/" .. opts.Name)] = control
	return control
end
local function fire(opts, ...) if opts.Callback then task.spawn(opts.Callback, ...) end end

function Block:Toggle(opts)
	local holder, head = row(self, opts.Name)
	local state = false
	local sq = button(head, UDim2.fromOffset(22, 22), "cell", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0) })
	local tick = icon(sq, "check", 16, "on", { Visible = false })
	local function draw() sq.BackgroundColor3 = state and T.accent or T.cell; tick.Visible = state end
	table.insert(Lib._paint, draw)
	local c = { Get = function() return state end }
	function c.Set(v) state = v == true draw() fire(opts, state) end
	on(sq.MouseButton1Click, function() c.Set(not state) end)
	-- ลิ้นชักตั้งค่าเพิ่มเติม (กดปุ่มฟันเฟือง)
	function c.Options()
		local gear = button(head, UDim2.fromOffset(22, 22), nil, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -28, 0.5, 0) })
		icon(gear, "settings-2", 14, "dim")
		local drawer = box(holder, UDim2.new(1, 0, 0, 0), "bg", { AutomaticSize = Enum.AutomaticSize.Y, Visible = false, LayoutOrder = 9 })
		pad(drawer, 6) list(drawer, 4)
		on(gear.MouseButton1Click, function() drawer.Visible = not drawer.Visible end)
		return setmetatable({ body = drawer, window = self.window, page = self.page, path = self.path .. "/" .. opts.Name }, Block)
	end
	if opts.Default then c.Set(true) end
	return register(self, opts, c)
end

-- แถบบล็อกเป็นช่อง ๆ
local function cells(parent, count, onRatio)
	local bar = button(parent, UDim2.new(1, 0, 0, 12))
	list(bar, 2, true)
	local parts = {}
	for i = 1, count do parts[i] = box(bar, UDim2.new(1 / count, -2, 1, 0), "cell", { LayoutOrder = i }) end
	drag(bar, function(i) onRatio(math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)) end)
	local ratio = 0
	local function draw(r)
		ratio = r or ratio
		for i, p in ipairs(parts) do p.BackgroundColor3 = (i - 0.5) / count <= ratio and T.accent or T.cell end
	end
	table.insert(Lib._paint, function() draw() end)
	return draw
end

function Block:Slider(opts)
	local holder, head = row(self, opts.Name)
	local min, max, step = opts.Min or 0, opts.Max or 100, opts.Step or 1
	local value = min
	local out = text(head, "", "dim", { Size = UDim2.new(0.45, 0, 1, 0), Position = UDim2.fromScale(0.55, 0), TextXAlignment = Enum.TextXAlignment.Right })
	local draw
	local c = { Get = function() return value end }
	function c.Set(v, silent)
		v = math.clamp(math.floor((v - min) / step + 0.5) * step + min, min, max)
		local changed = v ~= value
		value = v
		out.Text = tostring(math.floor(v * 1000 + 0.5) / 1000) .. (opts.Suffix or "")
		draw((v - min) / math.max(max - min, 1e-6))
		if changed and not silent then fire(opts, v) end
	end
	draw = cells(holder, 24, function(r) c.Set(min + (max - min) * r) end)
	c.Set(opts.Default or min, true)
	return register(self, opts, c)
end

function Block:Dropdown(opts)
	local holder, head = row(self, opts.Name)
	local items, multi, chosen = opts.Items or {}, opts.Multi, {}
	local face = button(head, UDim2.new(0.45, 0, 0, 24), "cell", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0) })
	local label = text(face, "", "text", { Size = UDim2.new(1, -28, 1, 0), Position = UDim2.fromOffset(8, 0) })
	local arrow = icon(face, "chevron-down", 14, "dim", { Position = UDim2.new(1, -12, 0.5, 0) })
	local drop = new("ScrollingFrame", { Visible = false, BackgroundTransparency = 1, ScrollBarThickness = 3, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y }, holder)
	list(drop, 2)
	local buttons = {}
	local c = {}
	function c.Get()
		local out = {}
		for _, it in ipairs(items) do if chosen[it] then table.insert(out, it) end end
		if multi then return out end
		return out[1]
	end
	local function draw()
		for it, b in pairs(buttons) do
			b.BackgroundColor3 = chosen[it] and T.accent or T.bg
			b.TextColor3 = chosen[it] and T.on or T.text
		end
		local v = c.Get()
		label.Text = multi and (#v == 0 and "ไม่เลือก" or table.concat(v, ", ")) or tostring(v or "ไม่เลือก")
	end
	table.insert(Lib._paint, draw)
	local function open(v) drop.Visible = v arrow.Rotation = v and 180 or 0 end
	function c.Set(v)
		chosen = {}
		if type(v) == "table" then for _, x in ipairs(v) do chosen[x] = true end elseif v ~= nil then chosen[v] = true end
		draw() fire(opts, c.Get())
	end
	function c.Refresh(new_)
		items = new_
		for _, b in pairs(buttons) do b:Destroy() end
		buttons = {}
		for i, it in ipairs(items) do
			local b = new("TextButton", { Size = UDim2.new(1, -5, 0, 22), Text = tostring(it), Font = Enum.Font.Gotham, TextSize = 12, LayoutOrder = i }, drop)
			buttons[it] = b
			on(b.MouseButton1Click, function()
				if multi then chosen[it] = not chosen[it] or nil else chosen = { [it] = true } open(false) end
				draw() fire(opts, c.Get())
			end)
		end
		drop.Size = UDim2.new(1, 0, 0, math.min(#items, 6) * 24)
		draw()
	end
	on(face.MouseButton1Click, function() open(not drop.Visible) end)
	c.Refresh(items)
	local def = opts.Default
	if def ~= nil then
		if type(def) == "table" then for _, x in ipairs(def) do chosen[x] = true end else chosen[def] = true end
		draw()
	end
	return register(self, opts, c)
end

function Block:Button(opts)
	local _, head = row(self, nil, 28)
	local b = button(head, UDim2.fromScale(1, 1), "cell")
	text(b, opts.Name, "text", { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -34, 1, 0) })
	icon(b, "arrow-up-right", 14, "accent", { Position = UDim2.new(1, -14, 0.5, 0) })
	on(b.MouseButton1Click, function()
		b.BackgroundColor3 = T.accent
		tween(b, { BackgroundColor3 = T.cell }, 0.3)
		fire(opts)
	end)
	table.insert(self.window.index, { name = opts.Name, page = self.page })
	return b
end

function Block:Keybind(opts)
	local _, head = row(self, opts.Name)
	local key, listening = opts.Default, false
	local cap = button(head, UDim2.fromOffset(74, 22), "cell", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Font = Enum.Font.GothamBold, TextSize = 11 })
	paint(cap, "TextColor3", "text")
	local c = { Get = function() return key and key.Name or "" end }
	function c.Set(v)
		if type(v) == "string" then local ok, k = pcall(function() return Enum.KeyCode[v] end) v = ok and k or nil end
		key = v
		cap.Text = key and key.Name or "None"
		if opts.Changed then task.spawn(opts.Changed, key) end
	end
	c.Set(key)
	on(cap.MouseButton1Click, function() listening = true cap.Text = "..." end)
	on(UIS.InputBegan, function(i, busy)
		if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
		if listening then
			listening = false
			c.Set(i.KeyCode ~= Enum.KeyCode.Escape and i.KeyCode ~= Enum.KeyCode.Backspace and i.KeyCode or nil)
		elseif key and i.KeyCode == key and not busy then
			fire(opts)
		end
	end)
	return register(self, opts, c)
end

function Block:Input(opts)
	local _, head = row(self, opts.Name)
	local tb = new("TextBox", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0.45, 0, 0, 24),
		Font = Enum.Font.Gotham, TextSize = 12, ClearTextOnFocus = false, Text = opts.Default or "", PlaceholderText = opts.Placeholder or "พิมพ์...", ClipsDescendants = true }, head)
	paint(tb, "BackgroundColor3", "cell") paint(tb, "TextColor3", "text")
	local c = { Get = function() return tb.Text end }
	function c.Set(v) tb.Text = tostring(v) fire(opts, tb.Text) end
	on(tb.FocusLost, function() fire(opts, tb.Text) end)
	return register(self, opts, c)
end

function Block:Color(opts)
	local holder, head = row(self, opts.Name)
	local color = opts.Default or Color3.new(1, 1, 1)
	local h, s, v = color:ToHSV()
	local sw = button(head, UDim2.fromOffset(36, 22), nil, { BackgroundTransparency = 0, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0) })
	local panel = new("Frame", { Visible = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, holder)
	list(panel, 4)
	local draws = {}
	local function apply(silent)
		color = Color3.fromHSV(h, s, v)
		sw.BackgroundColor3 = color
		draws[1](h) draws[2](s) draws[3](v)
		if not silent then fire(opts, color) end
	end
	draws[1] = cells(panel, 24, function(r) h = r apply() end)
	draws[2] = cells(panel, 24, function(r) s = r apply() end)
	draws[3] = cells(panel, 24, function(r) v = r apply() end)
	local c = { Get = function() return color end }
	function c.Set(x) h, s, v = x:ToHSV() apply() end
	on(sw.MouseButton1Click, function() panel.Visible = not panel.Visible end)
	apply(true)
	return register(self, opts, c)
end

function Block:Label(str)
	local _, head = row(self, nil, 0)
	head.AutomaticSize = Enum.AutomaticSize.Y
	local l = text(head, str, "dim", { TextWrapped = true, TextTruncate = Enum.TextTruncate.None, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
	return { Set = function(x) l.Text = tostring(x) end }
end

function Block:Gallery(opts)
	local holder = row(self, nil, 0)
	local grid = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, holder)
	new("UIGridLayout", { CellSize = UDim2.new(0.333, -4, 0, 70), CellPadding = UDim2.fromOffset(4, 4) }, grid)
	for _, item in ipairs(opts.Items) do
		local b = button(grid, UDim2.new(), "cell")
		new("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -8, 1, -22), Position = UDim2.fromOffset(4, 4), Image = item.Image or "", ScaleType = Enum.ScaleType.Fit }, b)
		text(b, item.Name, "text", { Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 1, -17), TextXAlignment = Enum.TextXAlignment.Center, TextSize = 10 })
		on(b.MouseButton1Click, function() fire(opts, item.Name) end)
	end
end

----------------------------------------------------------------- window
local Window = {}
Window.__index = Window

function Lib:Window(opts)
	opts = opts or {}
	self.Folder = opts.Folder or "BrickUI"
	local gui = new("ScreenGui", { Name = "BrickUI", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 100 })
	gui.Parent = (gethui and gethui()) or Players.LocalPlayer:WaitForChild("PlayerGui")
	self.gui = gui
	local win = setmetatable({ lib = self, gui = gui, index = {}, cats = {} }, Window)

	local root = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(660, 470) }, gui)
	local scale = new("UIScale", {}, root)
	local function fit()
		local vp = gui.AbsoluteSize
		scale.Scale = math.min(1, (vp.X - 16) / 660, (vp.Y - 16) / 470)
	end
	on(gui:GetPropertyChangedSignal("AbsoluteSize"), fit) fit()
	win.root = root

	-- เงาแข็งเยื้องลงขวา
	box(root, UDim2.fromOffset(660, 404), "accent", { Position = UDim2.fromOffset(7, 7) })
	local main = box(root, UDim2.fromOffset(660, 404), "bg", { Active = true, ClipsDescendants = true })
	local side = box(main, UDim2.new(0, 150, 1, 0), "block")
	box(side, UDim2.new(1, -24, 0, 5), "accent", { Position = UDim2.fromOffset(12, 12) })
	text(side, opts.Title or "BrickUI", "text", { Font = Enum.Font.GothamBlack, TextSize = 20, Size = UDim2.new(1, -24, 0, 30), Position = UDim2.fromOffset(12, 24) })
	win.side = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 66), Size = UDim2.new(1, 0, 1, -66) }, side)
	local header = new("Frame", { BackgroundTransparency = 1, Active = true, Position = UDim2.fromOffset(160, 8), Size = UDim2.new(1, -168, 0, 30) }, main)
	win.title = text(header, "", "text", { Font = Enum.Font.GothamBold, TextSize = 15, Size = UDim2.new(1, -110, 1, 0) })
	win.pages = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(160, 44), Size = UDim2.new(1, -168, 1, -52) }, main)
	movable(header, root) movable(side, root)

	local function tool(name, x, fn)
		local b = button(header, UDim2.fromOffset(30, 30), "block", { Position = UDim2.new(1, x, 0, 0) })
		icon(b, name, 15)
		on(b.MouseButton1Click, fn)
	end
	tool("x", -30, function() win:Confirm("ปิดเมนู", "ต้องการ Unload ใช่ไหม?", function() win:Unload() end) end)
	tool("minus", -64, function() win:Toggle() end)
	tool("search", -98, function() win:Search() end)

	-- Dock ลอยแยกด้านล่าง
	win.dock = box(root, UDim2.fromOffset(0, 50), "block", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 420), AutomaticSize = Enum.AutomaticSize.X })
	pad(win.dock, 6) list(win.dock, 6, true)

	-- ปุ่มเปิด/ปิดทรงข้าวหลามตัด
	local float = button(gui, UDim2.fromOffset(34, 34), "accent", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 40, 0.4, 0), Rotation = 45 })
	icon(float, "layout-grid", 18, "on", { Rotation = -45 })
	local moved
	movable(float, float)
	on(float.InputBegan, function(i) if isPress(i) then moved = float.Position end end)
	on(float.InputEnded, function(i) if isPress(i) and float.Position == moved then win:Toggle() end end)

	win.key = opts.Key or Enum.KeyCode.RightShift
	on(UIS.InputBegan, function(i, busy) if not busy and i.KeyCode == win.key then win:Toggle() end end)

	win.toasts = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 60), Size = UDim2.new(0, 240, 1, -70) }, gui)
	list(win.toasts, 6)

	local pinCat = win:Category("ปักหมุด", "pin")
	win.pinBlock = pinCat:Page("ทางลัด", "bookmark"):Block("ฟีเจอร์ที่ปักหมุดไว้", 1)
	return win
end

function Window:Toggle() self.root.Visible = not self.root.Visible end

function Window:_show(page)
	for _, cat in ipairs(self.cats) do
		local active = cat == page.cat
		cat.list.Visible = active
		cat.active = active
		cat.draw()
		for _, p in ipairs(cat.pages) do
			p.frame.Visible = p == page
			p.active = p == page
			p.draw()
		end
	end
	page.cat.last = page
	self.title.Text = page.cat.name .. " / " .. page.name
end

function Window:Category(name, iconName)
	local win = self
	local cat = { name = name, pages = {} }
	cat.list = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false }, self.side)
	list(cat.list, 2)
	local b = button(self.dock, UDim2.fromOffset(38, 38), "cell", { LayoutOrder = #self.cats + 1 })
	local ic = icon(b, iconName or "box", 19)
	function cat.draw() b.BackgroundColor3 = cat.active and T.accent or T.cell; ic.ImageColor3 = cat.active and T.on or T.text end
	table.insert(Lib._paint, cat.draw)
	on(b.MouseButton1Click, function() local p = cat.last or cat.pages[1] if p then win:_show(p) end end)
	table.insert(self.cats, cat)
	cat.draw()

	function cat:Page(pname, picon)
		local page = { name = pname, cat = cat }
		local tab = button(cat.list, UDim2.new(1, 0, 0, 30), nil, { LayoutOrder = #cat.pages + 1 })
		local mark = box(tab, UDim2.new(0, 4, 1, 0), "accent")
		local tic = icon(tab, picon or "square", 14, "dim", { Position = UDim2.new(0, 20, 0.5, 0) })
		local tl = text(tab, pname, "dim", { Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -38, 1, 0) })
		function page.draw()
			mark.Visible = page.active == true
			tl.TextColor3 = page.active and T.text or T.dim
			tic.ImageColor3 = page.active and T.accent or T.dim
		end
		table.insert(Lib._paint, page.draw)
		page.frame = new("ScrollingFrame", { Visible = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ScrollingDirection = Enum.ScrollingDirection.Y }, win.pages)
		local cols = {}
		for i = 1, 2 do
			cols[i] = new("Frame", { BackgroundTransparency = 1, Position = UDim2.new((i - 1) * 0.5, (i - 1) * 2, 0, 0),
				Size = UDim2.new(0.5, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, page.frame)
			list(cols[i], 8)
		end
		function page:Block(title, column)
			local frame = box(cols[column or 1], UDim2.new(1, 0, 0, 0), "block", { AutomaticSize = Enum.AutomaticSize.Y })
			list(frame, 0)
			local top = button(frame, UDim2.new(1, 0, 0, 28), nil, { LayoutOrder = 1 })
			box(top, UDim2.fromOffset(8, 8), "accent", { Position = UDim2.fromOffset(9, 10), Rotation = 45 })
			text(top, title, "text", { Font = Enum.Font.GothamBold, Position = UDim2.fromOffset(26, 0), Size = UDim2.new(1, -52, 1, 0) })
			local chev = icon(top, "chevron-down", 14, "dim", { Position = UDim2.new(1, -14, 0.5, 0) })
			local body = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2 }, frame)
			pad(body, 8) list(body, 4)
			on(top.MouseButton1Click, function() body.Visible = not body.Visible chev.Rotation = body.Visible and 0 or -90 end)
			return setmetatable({ body = body, window = win, page = page, path = cat.name .. "/" .. pname .. "/" .. title }, Block)
		end
		table.insert(cat.pages, page)
		page.draw()
		if cat.name ~= "ปักหมุด" and not win.opened then win.opened = true win:_show(page) end
		return page
	end
	return cat
end

function Window:_shortcut(name, page)
	local b = button(self.pinBlock.body, UDim2.new(1, 0, 0, 28), "cell")
	text(b, name .. "  (" .. page.cat.name .. ")", "text", { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -16, 1, 0) })
	on(b.MouseButton1Click, function() self:_show(page) end)
	return b
end

function Window:_modal(height)
	local shade = button(self.gui, UDim2.fromScale(1, 1), nil, { BackgroundTransparency = 0.45, BackgroundColor3 = Color3.new(), ZIndex = 50 })
	self.gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local card = box(shade, UDim2.fromOffset(300, height), "block", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Active = true })
	box(card, UDim2.new(1, 0, 0, 5), "accent")
	return shade, card
end

function Window:Confirm(title, message, yes)
	local shade, card = self:_modal(130)
	text(card, title, "text", { Font = Enum.Font.GothamBold, TextSize = 15, Position = UDim2.fromOffset(14, 14), Size = UDim2.new(1, -28, 0, 22) })
	text(card, message, "dim", { TextWrapped = true, Position = UDim2.fromOffset(14, 40), Size = UDim2.new(1, -28, 0, 36) })
	for i, label in ipairs({ "ยกเลิก", "ยืนยัน" }) do
		local b = button(card, UDim2.new(0.5, -18, 0, 30), i == 2 and "accent" or "cell", { Position = UDim2.new((i - 1) * 0.5, i == 1 and 14 or 4, 1, -42) })
		text(b, label, i == 2 and "on" or "text", { TextXAlignment = Enum.TextXAlignment.Center })
		on(b.MouseButton1Click, function() shade:Destroy() if i == 2 and yes then yes() end end)
	end
end

function Window:Search()
	local shade, card = self:_modal(280)
	local input = new("TextBox", { Position = UDim2.fromOffset(10, 14), Size = UDim2.new(1, -20, 0, 30), Text = "", PlaceholderText = "ค้นหาฟีเจอร์...", Font = Enum.Font.Gotham, TextSize = 13 }, card)
	paint(input, "BackgroundColor3", "cell") paint(input, "TextColor3", "text")
	local results = new("ScrollingFrame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 52), Size = UDim2.new(1, -20, 1, -62),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3 }, card)
	list(results, 3)
	local function fill()
		for _, c in ipairs(results:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
		for _, e in ipairs(self.index) do
			if e.name:lower():find(input.Text:lower(), 1, true) then
				local b = button(results, UDim2.new(1, -5, 0, 26), "bg")
				text(b, e.name .. "  (" .. e.page.name .. ")", "text", { Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -12, 1, 0) })
				on(b.MouseButton1Click, function() shade:Destroy() self:_show(e.page) end)
			end
		end
	end
	on(input:GetPropertyChangedSignal("Text"), fill)
	on(shade.MouseButton1Click, function() shade:Destroy() end)
	fill()
end

function Window:Notify(title, message, duration)
	local n = box(self.toasts, UDim2.new(1, 0, 0, 48), "block")
	box(n, UDim2.new(0, 5, 1, 0), "accent")
	text(n, title, "text", { Font = Enum.Font.GothamBold, Position = UDim2.fromOffset(14, 6), Size = UDim2.new(1, -20, 0, 16) })
	text(n, message or "", "dim", { Position = UDim2.fromOffset(14, 23), Size = UDim2.new(1, -20, 0, 16) })
	local bar = box(n, UDim2.new(1, -5, 0, 2), "accent", { Position = UDim2.new(0, 5, 1, -2) })
	tween(bar, { Size = UDim2.new(0, 0, 0, 2) }, duration or 3)
	task.delay(duration or 3, function() n:Destroy() end)
end

function Window:Watermark(str)
	local w = box(self.gui, UDim2.fromOffset(0, 26), "block", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 12), AutomaticSize = Enum.AutomaticSize.X, Active = true })
	pad(w, 6)
	local l = text(w, str, "text", { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, TextTruncate = Enum.TextTruncate.None, Font = Enum.Font.GothamBold })
	movable(w, w)
	return { Set = function(x) l.Text = x end, Show = function(v) w.Visible = v end }
end

-- หน้า ตั้งค่า สำเร็จรูป: ธีม / คอนฟิก / ปุ่มเมนู
function Window:Settings()
	local cat = self:Category("ตั้งค่า", "settings")
	local page = cat:Page("เมนู", "sliders-horizontal")
	local look = page:Block("หน้าตา", 1)
	local names = {}
	for n in pairs(Themes) do table.insert(names, n) end
	table.sort(names)
	look:Dropdown({ Name = "ธีม", Items = names, Default = "Onyx", Callback = function(n) Lib:SetTheme(n) end })
	look:Keybind({ Name = "ปุ่มเปิดเมนู", Default = self.key, Changed = function(k) if k then self.key = k end end })
	local cfg = page:Block("คอนฟิก", 2)
	local name = cfg:Input({ Name = "ชื่อ", Default = "default", Flag = "_cfgName" })
	local pick = cfg:Dropdown({ Name = "ที่บันทึกไว้", Items = Lib:Configs(), Flag = "_cfgPick" })
	local function safe() return (name.Get():gsub("[^%w_%- ]", "")) end
	cfg:Button({ Name = "บันทึก", Callback = function()
		local ok = safe() ~= "" and Lib:Save(safe())
		pick.Refresh(Lib:Configs())
		self:Notify("คอนฟิก", ok and "บันทึกแล้ว" or "บันทึกไม่สำเร็จ")
	end })
	cfg:Button({ Name = "โหลด", Callback = function()
		local ok = pick.Get() and Lib:Load(pick.Get())
		self:Notify("คอนฟิก", ok and "โหลดแล้ว" or "โหลดไม่สำเร็จ")
	end })
end

function Window:Unload()
	for _, c in ipairs(Lib._conns) do c:Disconnect() end
	if self.OnUnload then pcall(self.OnUnload) end
	self.gui:Destroy()
	Lib._conns, Lib._paint, Lib.Flags = {}, {}, {}
end

return Lib
