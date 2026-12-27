--!nocheck
--[[
	Hawk Lib  -  Roblox UI Library (Luau)
	ใช้ได้ทั้ง ModuleScript (require) และ executor (loadstring)
	ไอคอนทั้งหมดวาดด้วย Frame ล้วน ไม่ต้องใช้ asset id
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local TextService = game:GetService("TextService")
local HttpService = game:GetService("HttpService")

local Library = { Flags = {}, Windows = {}, Options = {} }

--========================================================
-- Theme (เทียบสีจากภาพ)
--========================================================
local Theme = {
	Window      = Color3.fromRGB(27, 27, 27),
	Content     = Color3.fromRGB(32, 32, 32),
	Card        = Color3.fromRGB(39, 39, 39),
	CardInner   = Color3.fromRGB(47, 47, 47),
	TabSelected = Color3.fromRGB(43, 43, 43),
	Input       = Color3.fromRGB(28, 28, 28),
	Track       = Color3.fromRGB(23, 23, 23),
	Fill        = Color3.fromRGB(84, 84, 84),
	Text        = Color3.fromRGB(255, 255, 255),
	SubText     = Color3.fromRGB(176, 176, 176),
	Muted       = Color3.fromRGB(120, 120, 120),
	Accent      = Color3.fromRGB(255, 56, 56),
	Purple      = Color3.fromRGB(157, 125, 255),
	Stroke      = Color3.fromRGB(55, 55, 55),
	Notify      = Color3.fromRGB(44, 44, 44),
}
Library.Theme = Theme

--========================================================
-- Utilities
--========================================================
local function Create(class, props, children)
	local obj = Instance.new(class)
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then parent = v else obj[k] = v end
	end
	for _, c in ipairs(children or {}) do c.Parent = obj end
	if parent then obj.Parent = parent end
	return obj
end

local function Frame(props)
	props = props or {}
	if props.BorderSizePixel == nil then props.BorderSizePixel = 0 end
	return Create("Frame", props)
end

local function Text(props)
	local d = {
		BackgroundTransparency = 1, BorderSizePixel = 0,
		Font = Enum.Font.Gotham, TextColor3 = Theme.Text, TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	}
	for k, v in pairs(props) do d[k] = v end
	return Create("TextLabel", d)
end

local function Button(props)
	local d = { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0 }
	for k, v in pairs(props) do d[k] = v end
	return Create("TextButton", d)
end

local function Corner(parent, r) return Create("UICorner", { CornerRadius = UDim.new(0, r), Parent = parent }) end
local function Round(parent) return Create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = parent }) end
local function Padding(parent, t, r, b, l)
	return Create("UIPadding", {
		PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r),
		PaddingBottom = UDim.new(0, b), PaddingLeft = UDim.new(0, l), Parent = parent,
	})
end
local function List(parent, pad)
	return Create("UIListLayout", { Padding = UDim.new(0, pad or 0), SortOrder = Enum.SortOrder.LayoutOrder, Parent = parent })
end
local function Stroke(parent, color, thick, trans)
	return Create("UIStroke", {
		Color = color, Thickness = thick or 1, Transparency = trans or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = parent,
	})
end

local function tween(obj, time, props, style, dir)
	local t = TweenService:Create(obj, TweenInfo.new(time or 0.18, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local function lighten(c, a) return c:Lerp(Color3.new(1, 1, 1), a) end

local function fmt(v)
	if math.abs(v - math.floor(v + 0.5)) < 1e-9 then return tostring(math.floor(v + 0.5)) end
	local s = string.format("%.3f", v):gsub("0+$", "")
	return (s:gsub("%.$", ""))
end

local function safe(fn, ...)
	if type(fn) == "function" then task.spawn(fn, ...) end
end

--========================================================
-- Icons (วาดด้วย Frame บนกริด 24x24)
--========================================================
local Glyphs = {}

local function mark(i) i:SetAttribute("Tint", true) return i end

local function gLine(root, x1, y1, x2, y2, th, color)
	local dx, dy = x2 - x1, y2 - y1
	local f = Frame({
		BackgroundColor3 = color, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale((x1 + x2) / 48, (y1 + y2) / 48),
		Size = UDim2.fromScale(math.sqrt(dx * dx + dy * dy) / 24, th / 24),
		Rotation = math.deg(math.atan2(dy, dx)), Parent = root,
	})
	Round(f)
	return mark(f)
end

local function gBlob(root, cx, cy, w, h, color, rot)
	local f = Frame({
		BackgroundColor3 = color, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(cx / 24, cy / 24), Size = UDim2.fromScale(w / 24, h / 24),
		Rotation = rot or 0, Parent = root,
	})
	Round(f)
	return mark(f)
end

local function gTri(root, a, b, c, color)
	local n = 16
	local pts = { a, b, c }
	local minY = math.min(a[2], b[2], c[2])
	local maxY = math.max(a[2], b[2], c[2])
	local h = (maxY - minY) / n
	for i = 0, n - 1 do
		local y = minY + (i + 0.5) * h
		local xs = {}
		for k = 1, 3 do
			local p, q = pts[k], pts[k % 3 + 1]
			if (p[2] <= y and q[2] > y) or (q[2] <= y and p[2] > y) then
				table.insert(xs, p[1] + (q[1] - p[1]) * ((y - p[2]) / (q[2] - p[2])))
			end
		end
		if #xs >= 2 then
			local x1, x2 = math.min(xs[1], xs[2]), math.max(xs[1], xs[2])
			mark(Frame({
				BackgroundColor3 = color,
				Position = UDim2.fromScale(x1 / 24, (minY + i * h) / 24),
				Size = UDim2.fromScale((x2 - x1) / 24, (h + 0.08) / 24), Parent = root,
			}))
		end
	end
end

Glyphs.minus = function(r, c) gLine(r, 4, 12, 20, 12, 2.2, c) end
Glyphs.close = function(r, c)
	gLine(r, 4.5, 4.5, 19.5, 19.5, 2.2, c)
	gLine(r, 19.5, 4.5, 4.5, 19.5, 2.2, c)
end
Glyphs.maximize = function(r, c)
	local t, a, b, l = 2.2, 2.5, 21.5, 6
	gLine(r, a, a, a + l, a, t, c); gLine(r, a, a, a, a + l, t, c)
	gLine(r, b, a, b - l, a, t, c); gLine(r, b, a, b, a + l, t, c)
	gLine(r, a, b, a + l, b, t, c); gLine(r, a, b, a, b - l, t, c)
	gLine(r, b, b, b - l, b, t, c); gLine(r, b, b, b, b - l, t, c)
end
Glyphs.chevron = function(r, c)
	gLine(r, 5.5, 9, 12, 15.5, 2.4, c)
	gLine(r, 12, 15.5, 18.5, 9, 2.4, c)
end
Glyphs.check = function(r, c)
	gLine(r, 4.5, 12.5, 9.5, 17.5, 2.4, c)
	gLine(r, 9.5, 17.5, 19.5, 7, 2.4, c)
end
Glyphs.gear = function(r, c, px)
	local s = px / 24
	local ring = Frame({
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(6 / 24, 6 / 24), Parent = r,
	})
	Round(ring)
	mark(Create("UIStroke", { Color = c, Thickness = 3.6 * s, Parent = ring }))
	for i = 0, 7 do
		local a = math.rad(i * 45)
		gBlob(r, 12 + math.cos(a) * 8, 12 + math.sin(a) * 8, 3.6, 4.6, c, i * 45 + 90)
	end
end
Glyphs.bell = function(r, c)
	gBlob(r, 12, 10.5, 11, 13, c)
	gBlob(r, 12, 16.6, 15, 3.4, c)
	gBlob(r, 12, 20.7, 4.6, 4.6, c)
	gBlob(r, 12, 3.7, 2, 2.6, c)
end
Glyphs.cursor = function(r, c)
	gTri(r, { 9, 9 }, { 14, 21 }, { 15.8, 15.8 }, c)
	gTri(r, { 9, 9 }, { 15.8, 15.8 }, { 21, 14 }, c)
	gLine(r, 15.5, 15.5, 20.5, 20.5, 2.4, c)
	gLine(r, 14, 4.1, 12, 6, 1.8, c)
	gLine(r, 5.1, 8, 2.2, 7.2, 1.8, c)
	gLine(r, 6, 12, 4.1, 14, 1.8, c)
	gLine(r, 7.2, 2.2, 8, 5.1, 1.8, c)
end
Glyphs.lock = function(r, c)
	local body = Frame({
		BackgroundColor3 = c, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(12 / 24, 16 / 24), Size = UDim2.fromScale(14 / 24, 10 / 24), Parent = r,
	})
	Create("UICorner", { CornerRadius = UDim.new(0.18, 0), Parent = body })
	mark(body)
	gLine(r, 8.5, 12, 8.5, 8.5, 2.2, c)
	gLine(r, 8.5, 8.5, 10.3, 5.8, 2.2, c)
	gLine(r, 10.3, 5.8, 13.7, 5.8, 2.2, c)
	gLine(r, 13.7, 5.8, 15.5, 8.5, 2.2, c)
	gLine(r, 15.5, 8.5, 15.5, 12, 2.2, c)
end
Glyphs.copy = function(r, c)
	gLine(r, 5.5, 15.5, 5.5, 5.5, 2.1, c)
	gLine(r, 5.5, 5.5, 15.5, 5.5, 2.1, c)
	gLine(r, 9, 9, 20, 9, 2.1, c)
	gLine(r, 20, 9, 20, 20, 2.1, c)
	gLine(r, 20, 20, 9, 20, 2.1, c)
	gLine(r, 9, 20, 9, 9, 2.1, c)
end
local function sunGlyph(r, c, px, rayLen, ringSize)
	local s = px / 24
	local ring = Frame({
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(ringSize / 24, ringSize / 24), Parent = r,
	})
	Round(ring)
	mark(Create("UIStroke", { Color = c, Thickness = 2 * s, Parent = ring }))
	local r0 = ringSize / 2 + 4
	for i = 0, 7 do
		local a = math.rad(i * 45)
		gLine(r, 12 + math.cos(a) * r0, 12 + math.sin(a) * r0, 12 + math.cos(a) * (r0 + rayLen), 12 + math.sin(a) * (r0 + rayLen), 2, c)
	end
end
Glyphs.sun = function(r, c, px) sunGlyph(r, c, px, 2.4, 6) end
Glyphs.sun_dim = function(r, c, px) sunGlyph(r, c, px, 1.6, 3) end
Glyphs.search = function(r, c, px)
	local s = px / 24
	local ring = Frame({
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(10 / 24, 10 / 24),
		Size = UDim2.fromScale(8 / 24, 8 / 24), Parent = r,
	})
	Round(ring)
	mark(Create("UIStroke", { Color = c, Thickness = 2.2 * s, Parent = ring }))
	gLine(r, 15.5, 15.5, 20.5, 20.5, 2.4, c)
end
Library.Glyphs = Glyphs

local function TintIcon(root, color)
	local list = root:GetDescendants()
	table.insert(list, root)
	for _, d in ipairs(list) do
		if d:IsA("ImageLabel") then d.ImageColor3 = color
		elseif d:GetAttribute("Tint") then
			if d:IsA("UIStroke") then d.Color = color else d.BackgroundColor3 = color end
		end
	end
end

Library.IconImages = {} -- ใส่รูปไอคอนของตัวเองทับไอคอนที่วาดไว้ เช่น Library.IconImages.gear = "rbxassetid://123"

local function MakeIcon(parent, px, color, icon)
	if icon == nil then return nil end
	if typeof(icon) == "string" and Library.IconImages[icon] then icon = Library.IconImages[icon] end
	if typeof(icon) == "number" then icon = "rbxassetid://" .. icon end
	if typeof(icon) == "string" and (icon:find("rbxasset") or icon:find("http")) then
		return Create("ImageLabel", {
			BackgroundTransparency = 1, Size = UDim2.fromOffset(px, px),
			Image = icon, ImageColor3 = color, Parent = parent,
		})
	end
	if Glyphs[icon] then
		local root = Frame({ BackgroundTransparency = 1, Size = UDim2.fromOffset(px, px), Parent = parent })
		Glyphs[icon](root, color, px)
		return root
	end
	return nil
end

--========================================================
-- GUI root
--========================================================
function Library:_getGui()
	if self.Gui and self.Gui.Parent then return self.Gui end
	local gui = Create("ScreenGui", {
		Name = "HawkLib", ResetOnSpawn = false, IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999,
	})
	local ok = false
	if gethui then ok = pcall(function() gui.Parent = gethui() end) end
	if not ok then ok = pcall(function() gui.Parent = CoreGui end) end
	if not ok or not gui.Parent then
		gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	end
	self.Gui = gui
	return gui
end

--========================================================
-- Elements (ใช้ร่วมกันทั้ง Tab / Section / Group)
--========================================================
local Elements = {}
local Section, Group, Tab = {}, {}, {}
Section.__index = Section
Group.__index = Group
Tab.__index = Tab

local function toHex(c)
	return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

local function title(cfg) return cfg.Title or cfg.Name or "" end

local function Register(cfg, obj, kind, save, load)
	obj.Kind = kind
	obj._save = save
	obj._load = load
	if cfg.Flag then Library.Options[cfg.Flag] = obj end
end

function Elements:_order()
	self._n = (self._n or 0) + 1
	return self._n
end

function Elements:_setScroll(on)
	if self._scroller then self._scroller.ScrollingEnabled = on end
end

-- สร้างการ์ด: คืนค่า (card, body)  body = ที่ใส่เนื้อหา (มี list layout ถ้าขอ listPad)
function Elements:_card(minH, listPad, class, padV)
	local nested = self._nested
	local props = {
		BackgroundColor3 = nested and Theme.CardInner or Theme.Card,
		BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self:_order(), Parent = self._parent,
	}
	local card
	if class == "TextButton" then
		props.Text = ""; props.AutoButtonColor = false
		card = Create("TextButton", props)
	else
		card = Create("Frame", props)
	end
	Corner(card, 8)
	local pt, pb = padV or 9, padV and (padV + 1) or 10
	local pl, pr = nested and 9 or 16, nested and 8 or 14
	Padding(card, pt, pr, pb, pl)
	card:SetAttribute("PadL", pl); card:SetAttribute("PadR", pr)
	card:SetAttribute("PadT", pt); card:SetAttribute("PadB", pb)
	Create("UISizeConstraint", { MinSize = Vector2.new(0, minH or 64), Parent = card })
	local body = card
	if listPad then
		body = Frame({
			BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, Parent = card,
		})
		List(body, listPad)
	end
	return card, body
end

local function Header(parent, ttl, desc, rightPad, align)
	local wrap = Frame({
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = parent,
	})
	local inner = Frame({
		BackgroundTransparency = 1, Size = UDim2.new(1, -(rightPad or 0), 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, Parent = wrap,
	})
	List(inner, 2)
	local t = Text({
		Text = ttl or "", Font = Enum.Font.GothamBold, TextSize = 16,
		Size = UDim2.new(1, 0, 0, 20), TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 1,
		TextXAlignment = align or Enum.TextXAlignment.Left,
		Visible = (ttl ~= nil and ttl ~= ""), Parent = inner,
	})
	local d = Text({
		Text = desc or "", TextSize = 15, TextColor3 = Theme.SubText,
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2,
		TextXAlignment = align or Enum.TextXAlignment.Left,
		Visible = (desc ~= nil and desc ~= ""), Parent = inner,
	})
	return wrap, t, d
end

local function BaseObj(card, t, d)
	local obj = { Instance = card }
	function obj:SetTitle(s) t.Text = s; t.Visible = (s ~= nil and s ~= "") end
	function obj:SetDescription(s) d.Text = s; d.Visible = (s ~= nil and s ~= "") end
	function obj:SetVisible(v) card.Visible = v end
	function obj:Destroy() card:Destroy() end
	return obj
end

-- เฟรมคลุมการ์ดทั้งใบ (รวม padding)
local function Cover(card, z)
	local pl, pr = card:GetAttribute("PadL") or 0, card:GetAttribute("PadR") or 0
	local pt, pb = card:GetAttribute("PadT") or 0, card:GetAttribute("PadB") or 0
	local f = Frame({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, (pr - pl) / 2, 0.5, (pb - pt) / 2),
		Size = UDim2.new(1, pl + pr, 1, pt + pb), ZIndex = z or 10, Parent = card,
	})
	Corner(f, 8)
	return f
end

-- ระบบ Locked (ล็อกการ์ด)
local function Lockable(card, cfg, obj)
	local overlay
	local function ensure()
		if overlay then return overlay end
		overlay = Cover(card, 20)
		overlay.BackgroundColor3 = Color3.new(0, 0, 0)
		overlay.BackgroundTransparency = 0.45
		overlay.Active = true
		local ic = MakeIcon(overlay, 18, Theme.SubText, "lock")
		ic.AnchorPoint = Vector2.new(1, 0.5)
		ic.Position = UDim2.new(1, -12, 0.5, 0)
		Text({
			Text = cfg.LockedTitle or "This element is locked", TextSize = 14, TextColor3 = Theme.SubText,
			TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(25, 0),
			Size = UDim2.new(1, -50, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = overlay,
		})
		return overlay
	end
	function obj:SetLocked(v)
		obj.Locked = v and true or false
		if v then ensure().Visible = true elseif overlay then overlay.Visible = false end
	end
	if cfg.Locked then obj:SetLocked(true) end
end

local function MakeDrag(owner, frame, onMove, onBegin, onEnd)
	local dragging = false
	frame.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			owner:_setScroll(false)
			if onBegin then onBegin() end
			onMove(i.Position.X, i.Position.Y)
		end
	end)
	local c1 = UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			onMove(i.Position.X, i.Position.Y)
		end
	end)
	local c2 = UserInputService.InputEnded:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			owner:_setScroll(true)
			if onEnd then onEnd() end
		end
	end)
	if owner._win then
		table.insert(owner._win._conns, c1)
		table.insert(owner._win._conns, c2)
	end
end

local function Collapsible(holder, layout, chevron, extra, open)
	local s = { Open = open }
	local function size() return UDim2.new(1, 0, 0, s.Open and (layout.AbsoluteContentSize.Y + extra) or 0) end
	chevron.Rotation = open and 0 or -90
	holder.Size = size()
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() holder.Size = size() end)
	function s.Set(v)
		s.Open = v
		tween(holder, 0.22, { Size = size() })
		tween(chevron, 0.22, { Rotation = v and 0 or -90 })
	end
	return s
end

--------------------------------------------------------------
-- Paragraph / Label / Heading / Divider / Space / Image
--------------------------------------------------------------
function Elements:AddParagraph(cfg)
	cfg = cfg or {}
	local card, body = self:_card(0, 3)
	local _, t, d = Header(body, title(cfg), nil, 0)
	local content = Text({
		Text = cfg.Content or cfg.Description or cfg.Desc or "", TextSize = 15, TextColor3 = Theme.SubText,
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top, LineHeight = 1.2, LayoutOrder = 2, Parent = body,
	})
	local obj = BaseObj(card, t, d)
	function obj:SetContent(s) content.Text = s end
	Lockable(card, cfg, obj)
	return obj
end

function Elements:AddLabel(cfg)
	if type(cfg) == "string" then cfg = { Title = cfg } end
	cfg = cfg or {}
	local card = self:_card(0)
	local _, t, d = Header(card, title(cfg), cfg.Description or cfg.Desc, 0)
	return BaseObj(card, t, d)
end

function Elements:AddHeading(cfg)
	if type(cfg) == "string" then cfg = { Title = cfg } end
	cfg = cfg or {}
	local l = Text({
		Text = title(cfg), Font = (cfg.Bold == false) and Enum.Font.Gotham or Enum.Font.GothamBold,
		TextSize = cfg.TextSize or 18, TextTransparency = cfg.TextTransparency or 0,
		TextWrapped = true, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = self:_order(), Parent = self._parent,
	})
	local obj = { Instance = l }
	function obj:SetTitle(s) l.Text = s end
	function obj:Destroy() l:Destroy() end
	return obj
end

function Elements:AddDivider()
	local f = Frame({
		BackgroundColor3 = self._nested and Color3.fromRGB(58, 58, 58) or Theme.CardInner,
		Size = UDim2.new(1, 0, 0, 10), LayoutOrder = self:_order(), Parent = self._parent,
	})
	Round(f)
	return { Instance = f, Destroy = function() f:Destroy() end }
end

function Elements:AddSpace(cfg)
	if type(cfg) == "number" then cfg = { Columns = cfg } end
	cfg = cfg or {}
	if self._isGroup then return {} end
	local f = Frame({
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, (cfg.Columns or 1) * 6),
		LayoutOrder = self:_order(), Parent = self._parent,
	})
	return { Instance = f, Destroy = function() f:Destroy() end }
end

function Elements:AddImage(cfg)
	cfg = cfg or {}
	local ratio = 16 / 9
	if type(cfg.AspectRatio) == "string" then
		local a, b = cfg.AspectRatio:match("(%d+%.?%d*):(%d+%.?%d*)")
		if a and b then ratio = tonumber(a) / tonumber(b) end
	elseif type(cfg.AspectRatio) == "number" then
		ratio = cfg.AspectRatio
	end
	local image = cfg.Image or ""
	if typeof(image) == "number" then image = "rbxassetid://" .. image end
	local img = Create("ImageLabel", {
		BackgroundColor3 = Theme.Card, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0),
		Image = image, ScaleType = Enum.ScaleType.Crop, LayoutOrder = self:_order(), Parent = self._parent,
	})
	Corner(img, cfg.Radius or 9)
	Create("UIAspectRatioConstraint", { AspectRatio = ratio, DominantAxis = Enum.DominantAxis.Width, Parent = img })
	local obj = { Instance = img }
	function obj:SetImage(i) img.Image = typeof(i) == "number" and ("rbxassetid://" .. i) or i end
	function obj:Destroy() img:Destroy() end
	return obj
end

--------------------------------------------------------------
-- Button  (Color / Justify / Icon / IconAlign / Highlight / Locked)
--------------------------------------------------------------
function Elements:AddButton(cfg)
	cfg = cfg or {}
	local desc = cfg.Description or cfg.Desc
	local hasDesc = desc ~= nil and desc ~= ""
	local colored = cfg.Color ~= nil
	local justify = cfg.Justify or "Left"
	local iconName = cfg.Icon
	if iconName == nil then iconName = "cursor" end
	local hasIcon = iconName ~= "" and iconName ~= false
	local iconAlign = cfg.IconAlign or "Right"
	local icSize = (iconName == "cursor") and 34 or 22
	local card = self:_card(hasDesc and 68 or 46, nil, "TextButton", (not hasDesc) and 13 or nil)
	local align = justify == "Center" and Enum.TextXAlignment.Center
		or (justify == "Right" and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left)
	local rightPad = (hasIcon and iconAlign == "Right") and (icSize + 10) or 0
	local wrap, t, d = Header(card, title(cfg), desc, rightPad, align)
	if hasIcon and iconAlign == "Left" then
		wrap.Position = UDim2.fromOffset(icSize + 10, 0)
		wrap.Size = UDim2.new(1, -(icSize + 10), 0, 0)
	end
	local ic
	if hasIcon then
		ic = MakeIcon(card, icSize, colored and Theme.Text or Color3.fromRGB(214, 214, 214), iconName)
		if ic then
			ic.AnchorPoint = Vector2.new(iconAlign == "Left" and 0 or 1, 0.5)
			ic.Position = UDim2.new(iconAlign == "Left" and 0 or 1, 0, 0.5, 0)
		end
	end
	if colored then
		card.BackgroundColor3 = cfg.Color
		t.TextColor3 = Theme.Text
		d.TextColor3 = Theme.Text
		d.TextTransparency = 0.25
	end
	local base = card.BackgroundColor3
	card.MouseEnter:Connect(function() tween(card, 0.12, { BackgroundColor3 = lighten(base, colored and 0.1 or 0.05) }) end)
	card.MouseLeave:Connect(function() tween(card, 0.12, { BackgroundColor3 = base }) end)
	card.MouseButton1Down:Connect(function() tween(card, 0.08, { BackgroundColor3 = lighten(base, colored and 0.18 or 0.1) }) end)
	card.MouseButton1Up:Connect(function() tween(card, 0.12, { BackgroundColor3 = lighten(base, colored and 0.1 or 0.05) }) end)
	card.MouseButton1Click:Connect(function() safe(cfg.Callback) end)

	local obj = BaseObj(card, t, d)
	function obj:Highlight()
		local f = Cover(card, 15)
		f.BackgroundColor3 = Color3.new(1, 1, 1)
		f.BackgroundTransparency = 0.6
		tween(f, 0.5, { BackgroundTransparency = 1 })
		task.delay(0.55, function() f:Destroy() end)
	end
	Lockable(card, cfg, obj)
	return obj
end

--------------------------------------------------------------
-- Toggle / Checkbox
--------------------------------------------------------------
function Elements:AddToggle(cfg)
	cfg = cfg or {}
	local isCheck = cfg.Type == "Checkbox"
	local desc = cfg.Description or cfg.Desc
	local ttl = title(cfg)
	local hasHead = ttl ~= "" or (desc ~= nil and desc ~= "")
	local card = self:_card(hasHead and ((desc and desc ~= "") and 64 or 52) or 46, nil, "TextButton", (not hasHead) and 10 or nil)
	local _, t, d = Header(card, ttl, desc, isCheck and 44 or 80)
	local obj = BaseObj(card, t, d)
	local sw, knob, box, tick
	if isCheck then
		box = Frame({
			BackgroundColor3 = Theme.Track, AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(24, 24), Parent = card,
		})
		Corner(box, 6)
		tick = MakeIcon(box, 18, Theme.Text, "check")
		tick.AnchorPoint = Vector2.new(0.5, 0.5)
		tick.Position = UDim2.fromScale(0.5, 0.5)
	else
		sw = Frame({
			BackgroundColor3 = Theme.Track, AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(48, 26), Parent = card,
		})
		Round(sw)
		knob = Frame({
			BackgroundColor3 = Theme.Text, AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 4, 0.5, 0), Size = UDim2.fromOffset(18, 18), Parent = sw,
		})
		Round(knob)
	end
	function obj:Set(v, silent)
		obj.Value = v and true or false
		if isCheck then
			tween(box, 0.15, { BackgroundColor3 = obj.Value and Theme.Accent or Theme.Track })
			tick.Visible = obj.Value
		else
			tween(sw, 0.15, { BackgroundColor3 = obj.Value and Theme.Accent or Theme.Track })
			tween(knob, 0.15, { Position = obj.Value and UDim2.new(1, -22, 0.5, 0) or UDim2.new(0, 4, 0.5, 0) })
		end
		if cfg.Flag then Library.Flags[cfg.Flag] = obj.Value end
		if not silent then safe(cfg.Callback, obj.Value) end
	end
	function obj:Get() return obj.Value end
	local base = card.BackgroundColor3
	card.MouseEnter:Connect(function() tween(card, 0.12, { BackgroundColor3 = lighten(base, 0.04) }) end)
	card.MouseLeave:Connect(function() tween(card, 0.12, { BackgroundColor3 = base }) end)
	card.MouseButton1Click:Connect(function() obj:Set(not obj.Value) end)
	obj:Set(cfg.Value == true or cfg.Default == true, true)
	Register(cfg, obj, "toggle", function() return obj.Value end, function(v) obj:Set(v == true) end)
	Lockable(card, cfg, obj)
	return obj
end

--------------------------------------------------------------
-- Input / Textarea
--------------------------------------------------------------
function Elements:AddInput(cfg)
	cfg = cfg or {}
	local desc = cfg.Description or cfg.Desc
	local ttl = title(cfg)
	local hasHead = ttl ~= "" or (desc ~= nil and desc ~= "")
	local textarea = cfg.Type == "Textarea"
	local stacked = textarea or not hasHead
	local card, body = self:_card(hasHead and 64 or 0, stacked and 8 or nil, nil, (not hasHead) and 8 or nil)
	local t, d
	if hasHead then
		local _w
		_w, t, d = Header(body, ttl, desc, stacked and 0 or 150)
	end
	local box = Frame({ BackgroundColor3 = Theme.Input, Parent = stacked and body or card })
	Corner(box, 6)
	if stacked then
		box.Size = UDim2.new(1, 0, 0, textarea and 90 or 34)
		box.LayoutOrder = 2
	else
		box.AnchorPoint = Vector2.new(1, 0.5)
		box.Position = UDim2.new(1, 0, 0.5, 0)
		box.Size = UDim2.fromOffset(134, 34)
	end
	local st = Stroke(box, Theme.Accent, 1, 1)
	local icon = cfg.Icon or cfg.InputIcon
	local leftPad = 8
	if icon and icon ~= "" then
		local ic = MakeIcon(box, 16, Theme.SubText, icon)
		if ic then
			ic.AnchorPoint = Vector2.new(0, textarea and 0 or 0.5)
			ic.Position = textarea and UDim2.fromOffset(10, 10) or UDim2.new(0, 10, 0.5, 0)
			leftPad = 32
		end
	end
	local tb = Create("TextBox", {
		BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
		Text = cfg.Value or cfg.Default or "",
		PlaceholderText = cfg.Placeholder or "Your text...", PlaceholderColor3 = Color3.fromRGB(112, 112, 112),
		TextColor3 = Theme.Text, Font = Enum.Font.Gotham, TextSize = 15,
		ClearTextOnFocus = cfg.ClearOnFocus == true, MultiLine = textarea, TextWrapped = textarea,
		TextTruncate = textarea and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd,
		TextXAlignment = (stacked or leftPad > 8) and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
		TextYAlignment = textarea and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center, Parent = box,
	})
	Padding(tb, textarea and 8 or 0, 8, textarea and 8 or 0, leftPad)
	if cfg.Numeric then
		tb:GetPropertyChangedSignal("Text"):Connect(function()
			local f = tb.Text:gsub("[^%d%.%-]", "")
			if f ~= tb.Text then tb.Text = f end
		end)
	end
	tb.Focused:Connect(function() tween(st, 0.15, { Transparency = 0.2 }) end)
	tb.FocusLost:Connect(function(enter)
		tween(st, 0.15, { Transparency = 1 })
		if cfg.Flag then Library.Flags[cfg.Flag] = tb.Text end
		safe(cfg.Callback, tb.Text, enter)
	end)
	local obj = BaseObj(card, t or Instance.new("TextLabel"), d or Instance.new("TextLabel"))
	function obj:Set(s) tb.Text = tostring(s) end
	function obj:Get() return tb.Text end
	Register(cfg, obj, "input", function() return tb.Text end, function(v) tb.Text = tostring(v) end)
	Lockable(card, cfg, obj)
	return obj
end
Elements.AddTextbox = Elements.AddInput

--------------------------------------------------------------
-- Slider (Tooltip / Textbox / Icons)
--------------------------------------------------------------
function Elements:AddSlider(cfg)
	cfg = cfg or {}
	local vt = type(cfg.Value) == "table" and cfg.Value or {}
	local min = vt.Min or cfg.Min or 0
	local max = vt.Max or cfg.Max or 100
	local default = vt.Default or cfg.Default
	if default == nil and type(cfg.Value) == "number" then default = cfg.Value end
	if default == nil then default = min end
	local inc = cfg.Step or cfg.Increment or 1
	local suffix = cfg.Suffix or ""
	local desc = cfg.Description or cfg.Desc
	local ttl = title(cfg)
	local hasHead = ttl ~= "" or (desc ~= nil and desc ~= "")
	local icons = cfg.Icons or {}
	local card, body = self:_card(hasHead and 64 or 0, 8, nil, (not hasHead) and 10 or nil)
	local wrap, t, d
	if hasHead then wrap, t, d = Header(body, ttl, desc, cfg.IsTextbox and 90 or 70) end

	local row = Frame({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 2, Parent = body })
	local lp = icons.From and 28 or 0
	local rp = icons.To and 28 or 0
	local trackPos = UDim2.fromOffset(lp, 0)
	local trackSize = UDim2.new(1, -(lp + rp), 1, 0)
	local track = Frame({
		BackgroundColor3 = Theme.Track, Position = trackPos, Size = trackSize, ClipsDescendants = true, Parent = row,
	})
	Corner(track, 6)
	local fill = Frame({ BackgroundColor3 = Theme.Fill, Size = UDim2.fromScale(0, 1), Parent = track })
	Corner(fill, 6)
	if icons.From then
		local ic = MakeIcon(row, 18, Theme.SubText, icons.From)
		if ic then ic.AnchorPoint = Vector2.new(0, 0.5); ic.Position = UDim2.new(0, 0, 0.5, 0) end
	end
	if icons.To then
		local ic = MakeIcon(row, 18, Theme.SubText, icons.To)
		if ic then ic.AnchorPoint = Vector2.new(1, 0.5); ic.Position = UDim2.new(1, 0, 0.5, 0) end
	end

	local valueLbl, valueBox
	if hasHead and cfg.IsTextbox then
		valueBox = Create("TextBox", {
			BackgroundColor3 = Theme.Input, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, -2),
			Size = UDim2.fromOffset(64, 24), Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Theme.Text,
			ClearTextOnFocus = false, Text = "", Parent = wrap,
		})
		Corner(valueBox, 6)
	elseif hasHead then
		valueLbl = Text({
			Font = Enum.Font.GothamBold, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Right,
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(70, 20), Parent = wrap,
		})
	else
		valueLbl = Text({
			Font = Enum.Font.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Right,
			Size = UDim2.new(1, -10, 1, 0), Parent = track,
		})
	end

	local tip, tipLbl
	if cfg.IsTooltip then
		local tipHolder = Frame({ BackgroundTransparency = 1, Position = trackPos, Size = trackSize, Parent = row })
		tip = Frame({
			BackgroundColor3 = Color3.fromRGB(20, 20, 20), AutomaticSize = Enum.AutomaticSize.XY,
			Size = UDim2.new(), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0, 0, 0, -6),
			Visible = false, ZIndex = 10, Parent = tipHolder,
		})
		Corner(tip, 6)
		Stroke(tip, Theme.Stroke, 1, 0.3)
		Padding(tip, 4, 8, 4, 8)
		tipLbl = Text({
			Font = Enum.Font.GothamBold, TextSize = 13, AutomaticSize = Enum.AutomaticSize.XY,
			TextXAlignment = Enum.TextXAlignment.Center, Parent = tip,
		})
	end

	local obj = BaseObj(card, t or Instance.new("TextLabel"), d or Instance.new("TextLabel"))
	function obj:Set(v, silent)
		v = math.clamp(math.floor((v - min) / inc + 0.5) * inc + min, min, max)
		obj.Value = v
		local txt = fmt(v) .. suffix
		if valueBox then valueBox.Text = txt elseif valueLbl then valueLbl.Text = txt end
		local a = (max == min) and 0 or (v - min) / (max - min)
		tween(fill, 0.08, { Size = UDim2.fromScale(a, 1) })
		if tip then
			tipLbl.Text = txt
			tip.Position = UDim2.new(a, 0, 0, -6)
		end
		if cfg.Flag then Library.Flags[cfg.Flag] = v end
		if not silent then safe(cfg.Callback, v) end
	end
	function obj:Get() return obj.Value end

	MakeDrag(self, track, function(x)
		local a = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		obj:Set(min + (max - min) * a)
	end, function() if tip then tip.Visible = true end end,
		function() if tip then tip.Visible = false end end)

	if valueBox then
		valueBox.FocusLost:Connect(function()
			local n = tonumber((valueBox.Text:gsub("[^%d%.%-]", "")))
			if n then obj:Set(n) else obj:Set(obj.Value, true) end
		end)
	end
	obj:Set(default, true)
	Register(cfg, obj, "slider", function() return obj.Value end, function(v) obj:Set(tonumber(v) or min) end)
	Lockable(card, cfg, obj)
	return obj
end

--------------------------------------------------------------
-- Dropdown (Multi / AllowNone / Advanced values / Search)
--------------------------------------------------------------
function Elements:AddDropdown(cfg)
	cfg = cfg or {}
	local multi = cfg.Multi == true
	local allowNone = cfg.AllowNone
	if allowNone == nil then allowNone = multi end
	local desc = cfg.Description or cfg.Desc
	local ttl = title(cfg)
	local hasHead = ttl ~= "" or (desc ~= nil and desc ~= "")

	local items = {}
	local function norm(v)
		if type(v) == "table" then
			if v.Type == "Divider" then return { Divider = true, Raw = v } end
			return {
				Title = tostring(v.Title or v.Name or ""), Desc = v.Desc or v.Description, Icon = v.Icon,
				Callback = v.Callback, Locked = v.Locked, Raw = v,
			}
		end
		return { Title = tostring(v), Raw = v }
	end
	local function setValues(list)
		items = {}
		for _, v in ipairs(list or {}) do table.insert(items, norm(v)) end
	end
	setValues(cfg.Values or cfg.Options)

	local card, body = self:_card(64, 0)
	local wrap, t, d = Header(body, ttl, desc, 150)
	local box = Button({
		BackgroundTransparency = 0, BackgroundColor3 = Theme.Input, Parent = wrap,
	})
	Corner(box, 6)
	if hasHead then
		box.AnchorPoint = Vector2.new(1, 0.5)
		box.Position = UDim2.new(1, 0, 0.5, 0)
		box.Size = UDim2.fromOffset(134, 34)
	else
		wrap.AutomaticSize = Enum.AutomaticSize.None
		wrap.Size = UDim2.new(1, 0, 0, 34)
		box.Size = UDim2.new(1, 0, 0, 34)
	end
	local valLbl = Text({
		TextSize = 15, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -34, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = box,
	})
	local chev = MakeIcon(box, 16, Theme.SubText, "chevron")
	chev.AnchorPoint = Vector2.new(0.5, 0.5)
	chev.Position = UDim2.new(1, -15, 0.5, 0)

	local holder = Frame({
		BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.new(1, 0, 0, 0), LayoutOrder = 2, Parent = body,
	})
	Padding(holder, 8, 0, 0, 0)
	local searchBox
	if cfg.SearchBarEnabled or cfg.Searchable then
		local sb = Frame({ BackgroundColor3 = Theme.Input, Size = UDim2.new(1, 0, 0, 30), Parent = holder })
		Corner(sb, 6)
		local si = MakeIcon(sb, 14, Theme.SubText, "search")
		si.AnchorPoint = Vector2.new(0, 0.5)
		si.Position = UDim2.new(0, 10, 0.5, 0)
		searchBox = Create("TextBox", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -40, 1, 0), Text = "",
			PlaceholderText = "Search...", PlaceholderColor3 = Theme.Muted, TextColor3 = Theme.Text,
			Font = Enum.Font.Gotham, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false, Parent = sb,
		})
	end
	local scroll = Create("ScrollingFrame", {
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
		ScrollBarImageColor3 = Color3.fromRGB(95, 95, 95), CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, Position = UDim2.fromOffset(0, searchBox and 36 or 0),
		Size = UDim2.new(1, 0, 1, searchBox and -36 or 0), Parent = holder,
	})
	local layout = List(scroll, 4)

	local open = false
	local sel = {}
	local rows = {}
	local obj = BaseObj(card, t, d)

	local function selectedItems()
		local out = {}
		for _, it in ipairs(items) do
			if not it.Divider and sel[it.Title] then table.insert(out, it) end
		end
		return out
	end
	local function result()
		local list = {}
		for _, it in ipairs(selectedItems()) do table.insert(list, it.Raw) end
		if multi then return list end
		return list[1]
	end
	local function titles()
		local out = {}
		for _, it in ipairs(selectedItems()) do table.insert(out, it.Title) end
		return out
	end
	local function count()
		local n = 0
		for _ in pairs(sel) do n += 1 end
		return n
	end

	local function openHeight()
		return 8 + (searchBox and 36 or 0) + math.min(layout.AbsoluteContentSize.Y, 200) + 2
	end
	local function setOpen(v)
		open = v
		tween(holder, 0.2, { Size = UDim2.new(1, 0, 0, v and openHeight() or 0) })
		tween(chev, 0.2, { Rotation = v and 180 or 0 })
	end
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		if open then holder.Size = UDim2.new(1, 0, 0, openHeight()) end
	end)

	local function refresh()
		local names = titles()
		valLbl.Text = #names > 0 and table.concat(names, ", ") or (cfg.Placeholder or "Select...")
		valLbl.TextColor3 = #names > 0 and Theme.Text or Theme.Muted
		for _, r in ipairs(rows) do
			if r.update then r.update() end
		end
	end
	local function fire()
		if cfg.Flag then Library.Flags[cfg.Flag] = result() end
		safe(cfg.Callback, result())
	end

	local function choose(it)
		if it.Locked then return end
		local has = sel[it.Title]
		if multi then
			if has then
				if not allowNone and count() <= 1 then return end
				sel[it.Title] = nil
			else
				sel[it.Title] = true
			end
		else
			if has then
				if not allowNone then setOpen(false) return end
				sel = {}
			else
				sel = { [it.Title] = true }
			end
			setOpen(false)
		end
		refresh()
		if sel[it.Title] then safe(it.Callback, it.Raw) end
		fire()
	end

	local function applyFilter()
		local q = searchBox and searchBox.Text:lower() or ""
		for _, r in ipairs(rows) do
			if r.item.Divider then
				r.root.Visible = (q == "")
			else
				r.root.Visible = (q == "") or (r.item.Title:lower():find(q, 1, true) ~= nil)
			end
		end
	end
	if searchBox then searchBox:GetPropertyChangedSignal("Text"):Connect(applyFilter) end

	local function buildRows()
		for _, r in ipairs(rows) do r.root:Destroy() end
		rows = {}
		for i, it in ipairs(items) do
			if it.Divider then
				local f = Frame({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 9), LayoutOrder = i, Parent = scroll })
				Frame({
					BackgroundColor3 = Theme.Stroke, AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 1), Parent = f,
				})
				table.insert(rows, { root = f, item = it })
			else
				local hasDesc = it.Desc ~= nil and it.Desc ~= ""
				local b = Button({
					BackgroundTransparency = 0, BackgroundColor3 = Theme.Input,
					Size = UDim2.new(1, 0, 0, hasDesc and 46 or 32), LayoutOrder = i, Parent = scroll,
				})
				Corner(b, 6)
				local x = 10
				if it.Icon then
					local ic = MakeIcon(b, 16, Theme.SubText, it.Icon)
					if ic then
						ic.AnchorPoint = Vector2.new(0, 0.5)
						ic.Position = UDim2.new(0, 10, 0.5, 0)
						x = 34
					end
				end
				local tl = Text({
					Text = it.Title, Font = Enum.Font.GothamMedium, TextSize = 14, TextColor3 = Theme.SubText,
					Position = UDim2.fromOffset(x, hasDesc and 5 or 0), Size = UDim2.new(1, -(x + 36), 0, hasDesc and 18 or 32),
					TextTruncate = Enum.TextTruncate.AtEnd, Parent = b,
				})
				if hasDesc then
					Text({
						Text = it.Desc, TextSize = 12, TextColor3 = Theme.Muted, Position = UDim2.fromOffset(x, 24),
						Size = UDim2.new(1, -(x + 36), 0, 16), TextTruncate = Enum.TextTruncate.AtEnd, Parent = b,
					})
				end
				local mk = Frame({
					BackgroundColor3 = Theme.Track, BackgroundTransparency = multi and 0 or 1,
					AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
					Size = UDim2.fromOffset(16, 16), Parent = b,
				})
				Corner(mk, 4)
				local tick = MakeIcon(mk, multi and 12 or 16, Theme.Text, "check")
				tick.AnchorPoint = Vector2.new(0.5, 0.5)
				tick.Position = UDim2.fromScale(0.5, 0.5)
				local row = { root = b, item = it }
				local function baseColor() return sel[it.Title] and Color3.fromRGB(58, 58, 58) or Theme.Input end
				row.update = function()
					local on = sel[it.Title] == true
					b.BackgroundColor3 = baseColor()
					tick.Visible = on
					if multi then mk.BackgroundColor3 = on and Theme.Accent or Theme.Track end
					tl.TextColor3 = on and Theme.Text or Theme.SubText
					tl.TextTransparency = it.Locked and 0.6 or 0
				end
				b.MouseEnter:Connect(function() if not it.Locked then tween(b, 0.1, { BackgroundColor3 = lighten(baseColor(), 0.06) }) end end)
				b.MouseLeave:Connect(function() tween(b, 0.1, { BackgroundColor3 = baseColor() }) end)
				b.MouseButton1Click:Connect(function() choose(it) end)
				table.insert(rows, row)
			end
		end
		refresh()
		applyFilter()
	end

	local function setFrom(v)
		sel = {}
		if v == nil then return end
		local function add(x)
			if type(x) == "number" then
				local it = items[x]
				if it and not it.Divider then sel[it.Title] = true end
			elseif type(x) == "table" then
				if x.Title or x.Name then
					sel[tostring(x.Title or x.Name)] = true
				else
					for _, y in ipairs(x) do add(y) end
				end
			else
				sel[tostring(x)] = true
			end
		end
		add(v)
		if not multi then
			local first
			for _, it in ipairs(items) do
				if not it.Divider and sel[it.Title] then first = it.Title break end
			end
			sel = first and { [first] = true } or {}
		end
	end

	function obj:Set(v, silent)
		setFrom(v)
		refresh()
		if not silent then fire() end
	end
	function obj:Get() return result() end
	function obj:Refresh(newValues)
		setValues(newValues)
		local keep = {}
		for _, it in ipairs(items) do
			if not it.Divider and sel[it.Title] then keep[it.Title] = true end
		end
		sel = keep
		buildRows()
		if open then holder.Size = UDim2.new(1, 0, 0, openHeight()) end
	end
	box.MouseButton1Click:Connect(function() setOpen(not open) end)

	setFrom(cfg.Value ~= nil and cfg.Value or cfg.Default)
	buildRows()
	Register(cfg, obj, "dropdown", function()
		local n = titles()
		if multi then return n end
		return n[1]
	end, function(v) obj:Set(v) end)
	Lockable(card, cfg, obj)
	return obj
end

--------------------------------------------------------------
-- Keybind
--------------------------------------------------------------
function Elements:AddKeybind(cfg)
	cfg = cfg or {}
	local card = self:_card(64)
	local _, t, d = Header(card, title(cfg), cfg.Description or cfg.Desc, 110)
	local box = Button({
		BackgroundTransparency = 0, BackgroundColor3 = Theme.Input, AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(92, 34), Parent = card,
	})
	Corner(box, 6)
	local st = Stroke(box, Theme.Accent, 1, 1)
	local lbl = Text({
		Font = Enum.Font.GothamMedium, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1), TextTruncate = Enum.TextTruncate.AtEnd, Parent = box,
	})
	local obj = BaseObj(card, t, d)
	local listening = false
	local function keyName(v)
		if typeof(v) == "EnumItem" then return v.Name end
		return tostring(v)
	end
	function obj:Set(v, silent)
		obj.Value = v == nil and "None" or keyName(v)
		lbl.Text = obj.Value
		if cfg.Flag then Library.Flags[cfg.Flag] = obj.Value end
		if not silent then safe(cfg.Callback, obj.Value) end
	end
	function obj:Get() return obj.Value end
	box.MouseButton1Click:Connect(function()
		listening = true
		lbl.Text = "..."
		tween(st, 0.12, { Transparency = 0.2 })
	end)
	local conn = UserInputService.InputBegan:Connect(function(i, gpe)
		if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
		if listening then
			listening = false
			tween(st, 0.12, { Transparency = 1 })
			if i.KeyCode == Enum.KeyCode.Escape then
				lbl.Text = obj.Value
			elseif i.KeyCode == Enum.KeyCode.Backspace then
				obj:Set("None")
			else
				obj:Set(i.KeyCode)
			end
		elseif not gpe and obj.Value ~= "None" and i.KeyCode.Name == obj.Value then
			safe(cfg.OnPress, obj.Value)
		end
	end)
	if self._win then table.insert(self._win._conns, conn) end
	obj:Set(cfg.Value or cfg.Default or "None", true)
	Register(cfg, obj, "keybind", function() return obj.Value end, function(v) obj:Set(v) end)
	Lockable(card, cfg, obj)
	return obj
end

--------------------------------------------------------------
-- Colorpicker (HSV + Hue + Transparency + Hex)
--------------------------------------------------------------
function Elements:AddColorpicker(cfg)
	cfg = cfg or {}
	local color = cfg.Default or cfg.Value or Color3.fromRGB(255, 255, 255)
	local h, s, v = color:ToHSV()
	local useAlpha = cfg.Transparency ~= nil
	local transp = cfg.Transparency or 0

	local card, body = self:_card(64, 0)
	local wrap, t, d = Header(body, title(cfg), cfg.Description or cfg.Desc, 60)
	local swatch = Button({
		BackgroundTransparency = 0, BackgroundColor3 = color, AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(40, 30), Parent = wrap,
	})
	Corner(swatch, 6)
	Stroke(swatch, Theme.Stroke, 1, 0.1)

	local holder = Frame({
		BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.new(1, 0, 0, 0), LayoutOrder = 2, Parent = body,
	})
	Padding(holder, 8, 0, 4, 0)
	local content = Frame({
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = holder,
	})
	local layout = List(content, 8)

	-- กล่อง Saturation / Value
	local sv = Frame({ BackgroundColor3 = Color3.fromHSV(h, 1, 1), Size = UDim2.new(1, 0, 0, 120), LayoutOrder = 1, ClipsDescendants = true, Parent = content })
	Corner(sv, 6)
	local white = Frame({ BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), Parent = sv })
	Corner(white, 6)
	Create("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = white })
	local black = Frame({ BackgroundColor3 = Color3.new(0, 0, 0), Size = UDim2.fromScale(1, 1), Parent = sv })
	Corner(black, 6)
	Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = black })
	local svCursor = Frame({
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(14, 14), ZIndex = 3, Parent = sv,
	})
	Round(svCursor)
	Stroke(svCursor, Color3.new(1, 1, 1), 2, 0)

	-- แถบ Hue
	local hue = Frame({ BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.new(1, 0, 0, 14), LayoutOrder = 2, Parent = content })
	Round(hue)
	local seq = {}
	for i = 0, 6 do table.insert(seq, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1))) end
	Create("UIGradient", { Color = ColorSequence.new(seq), Parent = hue })
	local hueCursor = Frame({
		BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(6, 20), Parent = hue,
	})
	Corner(hueCursor, 3)
	Stroke(hueCursor, Color3.fromRGB(20, 20, 20), 1, 0.3)

	-- แถบ Transparency
	local apply
	local alphaFill, alphaCursor
	if useAlpha then
		local alphaBar = Frame({ BackgroundColor3 = Theme.Track, Size = UDim2.new(1, 0, 0, 14), LayoutOrder = 3, Parent = content })
		Round(alphaBar)
		alphaFill = Frame({ BackgroundColor3 = color, Size = UDim2.fromScale(1, 1), Parent = alphaBar })
		Round(alphaFill)
		Create("UIGradient", { Transparency = NumberSequence.new(1, 0), Parent = alphaFill })
		alphaCursor = Frame({
			BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(6, 20), Parent = alphaBar,
		})
		Corner(alphaCursor, 3)
		Stroke(alphaCursor, Color3.fromRGB(20, 20, 20), 1, 0.3)
		MakeDrag(self, alphaBar, function(x)
			transp = 1 - math.clamp((x - alphaBar.AbsolutePosition.X) / alphaBar.AbsoluteSize.X, 0, 1)
			apply(false)
		end)
	end

	-- Hex
	local hexRow = Frame({ BackgroundColor3 = Theme.Input, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 4, Parent = content })
	Corner(hexRow, 6)
	local hexBox = Create("TextBox", {
		BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.Code, TextSize = 14,
		TextColor3 = Theme.Text, ClearTextOnFocus = false, Text = toHex(color), Parent = hexRow,
	})

	local obj = BaseObj(card, t, d)
	local open = false
	local function openHeight() return layout.AbsoluteContentSize.Y + 12 end
	local function setOpen(val)
		open = val
		tween(holder, 0.22, { Size = UDim2.new(1, 0, 0, val and openHeight() or 0) })
	end

	apply = function(silent)
		color = Color3.fromHSV(h, s, v)
		obj.Value = color
		obj.Transparency = transp
		swatch.BackgroundColor3 = color
		swatch.BackgroundTransparency = useAlpha and transp or 0
		sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		svCursor.Position = UDim2.new(s, 0, 1 - v, 0)
		hueCursor.Position = UDim2.new(h, 0, 0.5, 0)
		if useAlpha then
			alphaFill.BackgroundColor3 = color
			alphaCursor.Position = UDim2.new(1 - transp, 0, 0.5, 0)
		end
		hexBox.Text = toHex(color)
		if cfg.Flag then Library.Flags[cfg.Flag] = color end
		if not silent then safe(cfg.Callback, color, transp) end
	end
	MakeDrag(self, sv, function(x, y)
		s = math.clamp((x - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
		v = 1 - math.clamp((y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
		apply(false)
	end)
	MakeDrag(self, hue, function(x)
		h = math.clamp((x - hue.AbsolutePosition.X) / hue.AbsoluteSize.X, 0, 1)
		apply(false)
	end)
	hexBox.FocusLost:Connect(function()
		local ok, c = pcall(function() return Color3.fromHex(hexBox.Text) end)
		if ok and c then
			h, s, v = c:ToHSV()
			apply(false)
		else
			hexBox.Text = toHex(color)
		end
	end)
	swatch.MouseButton1Click:Connect(function() setOpen(not open) end)

	function obj:Set(c, tr, silent)
		h, s, v = c:ToHSV()
		if tr ~= nil then transp = tr end
		apply(silent)
	end
	function obj:Get() return color, transp end
	apply(true)
	Register(cfg, obj, "color", function() return { Hex = toHex(color), Transparency = transp } end, function(data)
		if type(data) == "table" and data.Hex then
			local ok, c = pcall(function() return Color3.fromHex(data.Hex) end)
			if ok then obj:Set(c, data.Transparency) end
		end
	end)
	Lockable(card, cfg, obj)
	return obj
end

--------------------------------------------------------------
-- Code (กล่องโค้ด + ปุ่มคัดลอก)
--------------------------------------------------------------
function Elements:AddCode(cfg)
	cfg = cfg or {}
	local code = cfg.Code or cfg.Content or ""
	local card, body = self:_card(0, 8)
	local wrap, t, d = Header(body, title(cfg), nil, 40)
	local copyBtn = Button({
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, -2), Size = UDim2.fromOffset(28, 28), Parent = wrap,
	})
	Corner(copyBtn, 6)
	local ic = MakeIcon(copyBtn, 18, Theme.SubText, "copy")
	ic.AnchorPoint = Vector2.new(0.5, 0.5)
	ic.Position = UDim2.fromScale(0.5, 0.5)
	copyBtn.MouseEnter:Connect(function() tween(copyBtn, 0.1, { BackgroundTransparency = 0.85, BackgroundColor3 = Color3.new(1, 1, 1) }) end)
	copyBtn.MouseLeave:Connect(function() tween(copyBtn, 0.1, { BackgroundTransparency = 1 }) end)

	local lines = select(2, code:gsub("\n", "\n")) + 1
	local scroll = Create("ScrollingFrame", {
		BackgroundColor3 = Theme.Input, BorderSizePixel = 0, ScrollBarThickness = 3,
		ScrollBarImageColor3 = Color3.fromRGB(95, 95, 95), CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.XY, ScrollingDirection = Enum.ScrollingDirection.XY,
		Size = UDim2.new(1, 0, 0, math.clamp(lines * 17 + 20, 44, 220)), LayoutOrder = 2, Parent = body,
	})
	Corner(scroll, 6)
	Padding(scroll, 10, 10, 10, 10)
	local lbl = Text({
		Text = code, Font = Enum.Font.Code, TextSize = 13, TextColor3 = Color3.fromRGB(210, 210, 210),
		AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.new(), TextYAlignment = Enum.TextYAlignment.Top, Parent = scroll,
	})
	copyBtn.MouseButton1Click:Connect(function()
		if setclipboard then pcall(setclipboard, lbl.Text) end
		safe(cfg.OnCopy, lbl.Text)
		ic:Destroy()
		ic = MakeIcon(copyBtn, 18, Theme.Text, "check")
		ic.AnchorPoint = Vector2.new(0.5, 0.5)
		ic.Position = UDim2.fromScale(0.5, 0.5)
		task.delay(1.2, function()
			if ic and ic.Parent then
				ic:Destroy()
				ic = MakeIcon(copyBtn, 18, Theme.SubText, "copy")
				ic.AnchorPoint = Vector2.new(0.5, 0.5)
				ic.Position = UDim2.fromScale(0.5, 0.5)
			end
		end)
	end)
	local obj = BaseObj(card, t, d)
	function obj:SetCode(s) lbl.Text = s end
	Lockable(card, cfg, obj)
	return obj
end

--------------------------------------------------------------
-- Group (แถวแนวนอน เรียงหลายอันข้างกัน)
--------------------------------------------------------------
function Elements:AddGroup()
	local gap = 10
	local row = Frame({
		BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = self:_order(), Parent = self._parent,
	})
	Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, gap),
		SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Top, Parent = row,
	})
	local function rebalance()
		local kids = {}
		for _, c in ipairs(row:GetChildren()) do
			if c:IsA("GuiObject") then table.insert(kids, c) end
		end
		local n = #kids
		for _, c in ipairs(kids) do
			c.Size = UDim2.new(1 / n, -(gap * (n - 1)) / n, c.Size.Y.Scale, c.Size.Y.Offset)
		end
	end
	row.ChildAdded:Connect(function() task.defer(rebalance) end)
	row.ChildRemoved:Connect(function() task.defer(rebalance) end)
	return setmetatable({
		_parent = row, _nested = self._nested, _scroller = self._scroller, _win = self._win,
		_n = 0, _isGroup = true, Instance = row,
	}, Group)
end

--------------------------------------------------------------
-- Section (พับได้)
--------------------------------------------------------------
function Elements:AddSection(cfg)
	if type(cfg) == "string" then cfg = { Title = cfg } end
	cfg = cfg or {}
	local boxed = cfg.Box ~= false
	local open = cfg.Opened
	if open == nil then open = cfg.Open end
	if open == nil then open = true end
	local desc = cfg.Description or cfg.Desc
	local hasDesc = desc ~= nil and desc ~= ""
	local card = Frame({
		BackgroundColor3 = self._nested and Theme.CardInner or Theme.Card, BackgroundTransparency = boxed and 0 or 1,
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self:_order(), Parent = self._parent,
	})
	if boxed then Corner(card, 8) end
	List(card, 0)
	local head = Button({ Size = UDim2.new(1, 0, 0, hasDesc and 56 or 40), LayoutOrder = 1, Parent = card })
	Text({
		Text = title(cfg), Font = Enum.Font.GothamBold, TextSize = 17,
		Position = UDim2.fromOffset(9, hasDesc and 6 or 0),
		Size = hasDesc and UDim2.new(1, -50, 0, 22) or UDim2.new(1, -50, 1, 0), Parent = head,
	})
	if hasDesc then
		Text({
			Text = desc, TextSize = 13, TextColor3 = Theme.SubText, Position = UDim2.fromOffset(9, 28),
			Size = UDim2.new(1, -50, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd, Parent = head,
		})
	end
	local chev = MakeIcon(head, 22, Theme.Text, "chevron")
	chev.AnchorPoint = Vector2.new(0.5, 0.5)
	chev.Position = UDim2.new(1, -24, 0.5, 0)
	local bodyF = Frame({
		BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.new(1, 0, 0, 0), LayoutOrder = 2, Parent = card,
	})
	local side = boxed and 11 or 0
	Padding(bodyF, 0, side, 0, side)
	local layout = List(bodyF, 10)
	local col = Collapsible(bodyF, layout, chev, boxed and 13 or 0, open)
	head.MouseButton1Click:Connect(function() col.Set(not col.Open) end)
	return setmetatable({
		_parent = bodyF, _nested = boxed, _scroller = self._scroller, _win = self._win,
		_n = 0, Collapse = col, Instance = card,
	}, Section)
end

function Section:SetOpen(v) self.Collapse.Set(v) end
function Section:Destroy() self.Instance:Destroy() end
function Group:Destroy() self.Instance:Destroy() end
function Tab:Select() self._win:SelectTab(self) end

-- alias แบบ WindUI: Tab:Button / Tab:Toggle / Tab:Input ... (ตัด "Add" ออก)
do
	local names = {}
	for name in pairs(Elements) do
		if type(name) == "string" and name:sub(1, 3) == "Add" then table.insert(names, name) end
	end
	for _, name in ipairs(names) do Elements[name:sub(4)] = Elements[name] end
	for k, f in pairs(Elements) do
		Section[k] = f
		Group[k] = f
		Tab[k] = f
	end
	Section.AddSection = Elements.AddSection
end

--========================================================
-- Window
--========================================================
function Library:CreateWindow(cfg)
	cfg = cfg or {}
	local gui = self:_getGui()
	local size = cfg.Size or UDim2.fromOffset(742, 565)
	local Window = { Tabs = {}, _conns = {}, Selected = nil }
	local TOP = 62
	local minimized, maximized = false, false
	local savedPos

	local Root = Frame({
		Name = "HawkWindow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = size, BackgroundColor3 = Theme.Window, ClipsDescendants = true, Parent = gui,
	})
	Corner(Root, 10)
	Stroke(Root, Theme.Stroke, 1, 0.2)
	local Scale = Create("UIScale", { Parent = Root })
	local function updateScale()
		local vp = gui.AbsoluteSize
		if vp.X <= 0 then return end
		Scale.Scale = math.max(0.4, math.min(1, (vp.X - 24) / size.X.Offset, (vp.Y - 24) / size.Y.Offset))
	end
	updateScale()
	table.insert(Window._conns, gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateScale))

	-- Topbar -------------------------------------------------------
	local Top = Frame({ Name = "Topbar", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, TOP), Parent = Root })
	local TitleLbl = Text({
		Text = cfg.Title or "Hawk Lib", TextSize = 18,
		Position = UDim2.fromOffset(17, -3), Size = UDim2.new(1, -200, 1, 0), Parent = Top,
	})

	-- Tag (ป้ายเล็กข้างชื่อหน้าต่าง) -----------------------------
	local TagHolder = Frame({
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(120, 28),
		Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X, Parent = Top,
	})
	Create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
		VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Parent = TagHolder,
	})
	local function placeTags()
		local w = TextService:GetTextSize(TitleLbl.Text, 18, Enum.Font.Gotham, Vector2.new(1000, 100)).X
		TagHolder.Position = UDim2.fromOffset(17 + w + 12, 28)
	end
	placeTags()
	function Window:Tag(tc)
		tc = tc or {}
		local tag = Frame({
			BackgroundColor3 = tc.Color or Theme.Card, Size = UDim2.fromOffset(0, 22),
			AutomaticSize = Enum.AutomaticSize.X, Parent = TagHolder,
		})
		Round(tag)
		if tc.Border ~= false then Stroke(tag, Theme.Stroke, 1, 0.3) end
		Padding(tag, 0, 9, 0, 9)
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5),
			VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Parent = tag,
		})
		if tc.Icon then
			local ic = MakeIcon(tag, 14, Theme.Text, tc.Icon)
			if ic then ic.LayoutOrder = 1 end
		end
		local lbl = Text({
			Text = tc.Title or "", Font = Enum.Font.GothamBold, TextSize = 13, LayoutOrder = 2,
			AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 22), Parent = tag,
		})
		local obj = {}
		function obj:SetTitle(s) lbl.Text = s end
		function obj:Destroy() tag:Destroy() end
		return obj
	end

	local function control(icon, px, fromRight, cb)
		local b = Button({
			BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -fromRight, 0, 31), Size = UDim2.fromOffset(36, 36), Parent = Top,
		})
		Corner(b, 8)
		local ic = MakeIcon(b, px, Theme.Text, icon)
		ic.AnchorPoint = Vector2.new(0.5, 0.5)
		ic.Position = UDim2.fromScale(0.5, 0.5)
		b.MouseEnter:Connect(function() tween(b, 0.12, { BackgroundTransparency = 0.92 }) end)
		b.MouseLeave:Connect(function() tween(b, 0.12, { BackgroundTransparency = 1 }) end)
		b.MouseButton1Click:Connect(cb)
		return b
	end

	local Body = Frame({
		Name = "Body", BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, TOP), Size = UDim2.new(1, 0, 1, -TOP), Parent = Root,
	})

	local function fullSize()
		if maximized then
			local vp, s = gui.AbsoluteSize, Scale.Scale
			return UDim2.fromOffset(vp.X / s - 24, vp.Y / s - 24)
		end
		return size
	end

	function Window:Minimize()
		minimized = not minimized
		local fs = fullSize()
		if minimized then
			tween(Root, 0.25, { Size = UDim2.new(fs.X.Scale, fs.X.Offset, 0, TOP) })
			task.delay(0.25, function() if minimized then Body.Visible = false end end)
		else
			Body.Visible = true
			tween(Root, 0.25, { Size = fs })
		end
	end
	function Window:Maximize()
		if minimized then return end
		maximized = not maximized
		if maximized then
			savedPos = Root.Position
			tween(Root, 0.25, { Size = fullSize(), Position = UDim2.fromScale(0.5, 0.5) })
		else
			tween(Root, 0.25, { Size = size, Position = savedPos or UDim2.fromScale(0.5, 0.5) })
		end
	end
	function Window:Toggle() Root.Visible = not Root.Visible end
	function Window:SetTitle(s) TitleLbl.Text = s; placeTags() end
	function Window:Destroy()
		for _, c in ipairs(Window._conns) do pcall(function() c:Disconnect() end) end
		Root:Destroy()
		for i, w in ipairs(Library.Windows) do if w == Window then table.remove(Library.Windows, i) break end end
		safe(cfg.OnClose)
	end

	control("minus", 24, 126, function() Window:Minimize() end)
	control("maximize", 24, 79, function() Window:Maximize() end)
	control("close", 24, 32, function() Window:Destroy() end)

	-- Drag ---------------------------------------------------------
	local dragging, dragStart, startPos = false, nil, nil
	Top.InputBegan:Connect(function(i)
		if maximized then return end
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, dragStart, startPos = true, i.Position, Root.Position
		end
	end)
	table.insert(Window._conns, UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - dragStart
			local s = Scale.Scale
			Root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X / s, startPos.Y.Scale, startPos.Y.Offset + d.Y / s)
		end
	end))
	table.insert(Window._conns, UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
	end))

	local toggleKey = cfg.ToggleKey
	if toggleKey == nil then toggleKey = Enum.KeyCode.RightShift end
	function Window:SetToggleKey(k)
		if type(k) == "string" then k = Enum.KeyCode[k] end
		toggleKey = k
	end
	table.insert(Window._conns, UserInputService.InputBegan:Connect(function(i, gpe)
		if not gpe and toggleKey and i.KeyCode == toggleKey then Window:Toggle() end
	end))

	-- Sidebar + Content -------------------------------------------
	local Sidebar = Frame({ BackgroundTransparency = 1, Size = UDim2.new(0, 215, 1, 0), Parent = Body })
	local SideScroll = Create("ScrollingFrame", {
		BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 0, Parent = Sidebar,
	})
	Padding(SideScroll, 1, 16, 12, 22)
	List(SideScroll, 9)

	local Content = Frame({
		BackgroundColor3 = Theme.Content, Position = UDim2.fromOffset(215, 0),
		Size = UDim2.new(1, -215, 1, 0), Parent = Body,
	})
	Corner(Content, 10)
	for _, p in ipairs({
		{ UDim2.fromOffset(0, 0), Vector2.new(0, 0) },
		{ UDim2.new(1, 0, 0, 0), Vector2.new(1, 0) },
		{ UDim2.new(0, 0, 1, 0), Vector2.new(0, 1) },
	}) do
		Frame({
			BackgroundColor3 = Theme.Content, Position = p[1], AnchorPoint = p[2],
			Size = UDim2.fromOffset(12, 12), ZIndex = 5, Parent = Content,
		})
	end

	local sideOrder = 0
	local function nextSide() sideOrder += 1 return sideOrder end

	local function newPage()
		local page = Create("ScrollingFrame", {
			Name = "Page", BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 3, ScrollBarImageColor3 = Color3.fromRGB(95, 95, 95),
			ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false, Parent = Content,
		})
		Padding(page, 12, 21, 14, 19)
		List(page, 10)
		return page
	end

	local function newTabButton(parent, name, icon, sub)
		local btn = Button({
			BackgroundColor3 = Theme.TabSelected, Size = UDim2.new(1, 0, 0, sub and 38 or 40),
			LayoutOrder = nextSide(), Parent = parent,
		})
		Corner(btn, 8)
		local bar = Frame({
			BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 1, 0.5, 0), Size = UDim2.fromOffset(4, 20), Parent = btn,
		})
		Round(bar)
		local x = 12
		if icon then
			local ic = MakeIcon(btn, 18, Theme.Text, icon)
			if ic then
				ic.AnchorPoint = Vector2.new(0, 0.5)
				ic.Position = UDim2.new(0, 13, 0.5, 0)
				x = 41
			end
		end
		local lbl = Text({
			Text = name, Font = Enum.Font.GothamMedium, TextSize = sub and 15 or 16,
			TextColor3 = Color3.fromRGB(215, 215, 215), Position = UDim2.fromOffset(x, 0),
			Size = UDim2.new(1, -x - 6, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = btn,
		})
		local selected = false
		local api = { Button = btn }
		function api.SetSelected(v)
			selected = v
			tween(btn, 0.15, { BackgroundTransparency = v and 0 or 1 })
			tween(bar, 0.15, { BackgroundTransparency = v and 0 or 1 })
			tween(lbl, 0.15, { TextColor3 = v and Theme.Text or Color3.fromRGB(215, 215, 215) })
		end
		btn.MouseEnter:Connect(function() if not selected then tween(btn, 0.1, { BackgroundTransparency = 0.75 }) end end)
		btn.MouseLeave:Connect(function() if not selected then tween(btn, 0.1, { BackgroundTransparency = 1 }) end end)
		return api
	end

	function Window:SelectTab(tab)
		if Window.Selected == tab then return end
		local old = Window.Selected
		if old then
			old.Page.Visible = false
			for _, b in ipairs(old.Buttons) do b.SetSelected(false) end
		end
		Window.Selected = tab
		tab.Page.Position = UDim2.fromOffset(0, 10)
		tab.Page.Visible = true
		tween(tab.Page, 0.2, { Position = UDim2.fromOffset(0, 0) })
		for _, b in ipairs(tab.Buttons) do b.SetSelected(true) end
	end

	local function makeTab(parent, c, sub)
		c = c or {}
		local tab = c.Link
		if not tab then
			local page = newPage()
			tab = setmetatable({
				Name = c.Name, Page = page, Buttons = {}, _parent = page, _nested = false,
				_scroller = page, _win = Window, _n = 0,
			}, Tab)
			table.insert(Window.Tabs, tab)
		end
		local b = newTabButton(parent, c.Name or tab.Name or "Tab", c.Icon, sub)
		b.Button.MouseButton1Click:Connect(function() Window:SelectTab(tab) end)
		table.insert(tab.Buttons, b)
		if not Window.Selected then Window:SelectTab(tab) elseif Window.Selected == tab then b.SetSelected(true) end
		return tab
	end

	function Window:AddTab(c) return makeTab(SideScroll, c, false) end

	function Window:AddTabGroup(c)
		c = c or {}
		local holder = Frame({
			BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextSide(), Parent = SideScroll,
		})
		List(holder, 0)
		local header = Button({ Size = UDim2.new(1, 0, 0, 38), LayoutOrder = 1, Parent = holder })
		Text({
			Text = c.Name or "Group", Font = Enum.Font.GothamBold, TextSize = 20,
			Position = UDim2.fromOffset(5, 0), Size = UDim2.new(1, -40, 1, 0), Parent = header,
		})
		local chev = MakeIcon(header, 22, Theme.Text, "chevron")
		chev.AnchorPoint = Vector2.new(0.5, 0.5)
		chev.Position = UDim2.new(1, -13, 0.5, 0)
		local items = Frame({
			BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.new(1, 0, 0, 0),
			LayoutOrder = 2, Parent = holder,
		})
		Padding(items, 0, 12, 0, 13)
		local layout = List(items, 8)
		local col = Collapsible(items, layout, chev, 0, c.Open ~= false)
		header.MouseButton1Click:Connect(function() col.Set(not col.Open) end)
		local group = { Collapse = col }
		function group:AddTab(tc) return makeTab(items, tc, true) end
		group.Tab = group.AddTab
		function group:SetOpen(v) col.Set(v) end
		return group
	end

	Window.Tab = Window.AddTab
	Window.Section = Window.AddTabGroup
	Window.Root = Root
	table.insert(Library.Windows, Window)
	return Window
end

--========================================================
-- Notifications (Notify / Notification / Timer)
--========================================================
local function getLayer(self, side)
	local gui = self:_getGui()
	local key = side == "left" and "_leftLayer" or "_rightLayer"
	if self[key] and self[key].Parent then return self[key] end
	local layer = Frame({ Name = "Notify_" .. side, BackgroundTransparency = 1, ZIndex = 50, Parent = gui })
	if side == "left" then
		layer.AnchorPoint = Vector2.new(0, 1)
		layer.Position = UDim2.new(0, 32, 1, -33)
	else
		layer.AnchorPoint = Vector2.new(1, 1)
		layer.Position = UDim2.new(1, -26, 1, -34)
	end
	layer.Size = UDim2.new(0, 360, 1, -60)
	Create("UIListLayout", {
		Padding = UDim.new(0, 15), SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = Enum.FillDirection.Vertical, VerticalAlignment = Enum.VerticalAlignment.Bottom,
		HorizontalAlignment = side == "left" and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Right,
		Parent = layer,
	})
	local sc = Create("UIScale", { Parent = layer })
	local function upd() sc.Scale = math.clamp(gui.AbsoluteSize.X / 900, 0.6, 1) end
	upd()
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(upd)
	self[key] = layer
	return layer
end

function Library:_notify(kind, cfg)
	cfg = cfg or {}
	local side = (kind == "notify") and "left" or "right"
	local layer = getLayer(self, side)
	self._nOrder = (self._nOrder or 0) + 1
	local H = ({ notify = 78, notification = 79, timer = 76 })[kind]
	local dir = side == "left" and -1 or 1

	local wrap = Frame({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, H), LayoutOrder = self._nOrder, Parent = layer })
	local card = Frame({
		BackgroundColor3 = Theme.Notify, Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(dir * 1.3, 0), ClipsDescendants = true, Parent = wrap,
	})
	Corner(card, 9)
	Stroke(card, Theme.Stroke, 1, 0.35)

	local dead = false
	local function dismiss()
		if dead then return end
		dead = true
		tween(card, 0.25, { Position = UDim2.fromScale(dir * 1.3, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(0.25, function()
			tween(wrap, 0.2, { Size = UDim2.new(1, 0, 0, 0) })
			task.delay(0.2, function() wrap:Destroy() end)
		end)
	end

	local titleX = (kind == "timer") and 14 or 77
	if kind ~= "timer" then
		local box = Frame({
			BackgroundColor3 = Theme.Purple, Position = UDim2.fromOffset(13, 13),
			Size = UDim2.fromOffset(52, 52), Parent = card,
		})
		Corner(box, 8)
		local ic = MakeIcon(box, 28, Color3.new(1, 1, 1), cfg.Icon or "bell")
		if ic then
			ic.AnchorPoint = Vector2.new(0.5, 0.5)
			ic.Position = UDim2.fromScale(0.5, 0.5)
		end
	end
	local rightPad = (kind == "notify") and 66 or (cfg.CanClose and 40 or 14)
	Text({
		Text = cfg.Title or "", Font = Enum.Font.GothamBold, TextSize = 16,
		Position = UDim2.fromOffset(titleX, kind == "timer" and 13 or 19),
		Size = UDim2.new(1, -(titleX + rightPad), 0, 22), TextTruncate = Enum.TextTruncate.AtEnd, Parent = card,
	})
	Text({
		Text = cfg.Content or cfg.Description or "", TextSize = 15, TextColor3 = Color3.fromRGB(205, 205, 205),
		Position = UDim2.fromOffset(titleX, kind == "timer" and 35 or 43),
		Size = UDim2.new(1, -(titleX + rightPad), 0, 20), TextTruncate = Enum.TextTruncate.AtEnd, Parent = card,
	})

	if kind ~= "notify" and cfg.CanClose then
		local cb = Button({
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromOffset(24, 24), Parent = card,
		})
		local cic = MakeIcon(cb, 16, Theme.SubText, "close")
		cic.AnchorPoint = Vector2.new(0.5, 0.5)
		cic.Position = UDim2.fromScale(0.5, 0.5)
		cb.MouseEnter:Connect(function() TintIcon(cic, Theme.Text) end)
		cb.MouseLeave:Connect(function() TintIcon(cic, Theme.SubText) end)
		cb.MouseButton1Click:Connect(function() dismiss() end)
	end

	if kind == "notify" then
		local function iconBtn(name, px, y, cb)
			local b = Button({
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -29, 0, y),
				Size = UDim2.fromOffset(32, 26), Parent = card,
			})
			local ic = MakeIcon(b, px, Theme.Text, name)
			ic.AnchorPoint = Vector2.new(0.5, 0.5)
			ic.Position = UDim2.fromScale(0.5, 0.5)
			b.MouseEnter:Connect(function() TintIcon(ic, Theme.SubText) end)
			b.MouseLeave:Connect(function() TintIcon(ic, Theme.Text) end)
			b.MouseButton1Click:Connect(cb)
		end
		iconBtn("check", 26, 26, function() safe(cfg.Callback, true); dismiss() end)
		iconBtn("close", 22, 53, function() safe(cfg.OnCancel, false); dismiss() end)
	end

	local duration = cfg.Duration
	if duration == nil and kind ~= "notify" then duration = 5 end
	if kind == "timer" then
		local bar = Frame({
			BackgroundColor3 = Color3.new(1, 1, 1), Position = UDim2.new(0, 2, 1, -8),
			Size = UDim2.new(1, -4, 0, 6), Parent = card,
		})
		Corner(bar, 3)
		tween(bar, duration, { Size = UDim2.new(0, 0, 0, 6) }, Enum.EasingStyle.Linear)
	end

	tween(card, 0.35, { Position = UDim2.fromScale(0, 0) }, Enum.EasingStyle.Quint)
	if duration then task.delay(duration, dismiss) end
	return { Dismiss = dismiss, Instance = card }
end

-- ปุ่มยืนยัน (check) / ปิด (close) ซ้ายล่าง  (Callback = กด check, OnCancel = กด close)
function Library:Notify(cfg) return self:_notify("notify", cfg) end
-- การ์ดมีไอคอนระฆัง ขวาล่าง
function Library:Notification(cfg) return self:_notify("notification", cfg) end
-- การ์ดไม่มีไอคอน + แถบเวลานับถอยหลัง ขวาล่าง
function Library:Timer(cfg) return self:_notify("timer", cfg) end

function Library:Destroy()
	for _, w in ipairs({ table.unpack(self.Windows) }) do w:Destroy() end
	if self.Gui then self.Gui:Destroy() end
	self.Gui, self._leftLayer, self._rightLayer = nil, nil, nil
end

--========================================================
-- Popup / Dialog
--========================================================
function Library:Popup(cfg)
	cfg = cfg or {}
	local gui = self:_getGui()
	local dim = Frame({
		BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
		ZIndex = 100, Active = true, Parent = gui,
	})
	tween(dim, 0.2, { BackgroundTransparency = 0.45 })
	local card = Frame({
		BackgroundColor3 = Theme.Window, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(380, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 101, Parent = dim,
	})
	Corner(card, 12)
	Stroke(card, Theme.Stroke, 1, 0.2)
	Padding(card, 18, 18, 18, 18)
	List(card, 12)
	local sc = Create("UIScale", { Parent = card })
	local function upd() sc.Scale = math.clamp((gui.AbsoluteSize.X - 24) / 380, 0.5, 1) end
	upd()

	local head = Frame({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36), LayoutOrder = 1, Parent = card })
	local x = 0
	if cfg.Icon ~= false then
		local box = Frame({ BackgroundColor3 = Theme.Purple, Size = UDim2.fromOffset(36, 36), Parent = head })
		Corner(box, 8)
		local ic = MakeIcon(box, 20, Color3.new(1, 1, 1), cfg.Icon or "bell")
		if ic then
			ic.AnchorPoint = Vector2.new(0.5, 0.5)
			ic.Position = UDim2.fromScale(0.5, 0.5)
		end
		x = 48
	end
	Text({
		Text = cfg.Title or "", Font = Enum.Font.GothamBold, TextSize = 18, Position = UDim2.fromOffset(x, 0),
		Size = UDim2.new(1, -x, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = head,
	})
	if cfg.Content and cfg.Content ~= "" then
		Text({
			Text = cfg.Content, TextSize = 15, TextColor3 = Theme.SubText, TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Parent = card,
		})
	end

	local closed = false
	local function close()
		if closed then return end
		closed = true
		tween(dim, 0.15, { BackgroundTransparency = 1 })
		task.delay(0.15, function() dim:Destroy() end)
	end

	local buttons = cfg.Buttons or {}
	if #buttons > 0 then
		local row = Frame({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 38), LayoutOrder = 3, Parent = card })
		local n = #buttons
		for i, bc in ipairs(buttons) do
			local variant = bc.Variant or "Secondary"
			local b = Button({
				BackgroundTransparency = variant == "Tertiary" and 1 or 0,
				BackgroundColor3 = variant == "Primary" and Theme.Accent or Theme.CardInner,
				Position = UDim2.new((i - 1) / n, (i - 1) * 8 / n, 0, 0),
				Size = UDim2.new(1 / n, -(8 * (n - 1)) / n, 1, 0), Parent = row,
			})
			Corner(b, 8)
			if variant == "Tertiary" then Stroke(b, Theme.Stroke, 1, 0.2) end
			local ic = bc.Icon and MakeIcon(b, 16, Theme.Text, bc.Icon)
			local lbl = Text({
				Text = bc.Title or "", Font = Enum.Font.GothamBold, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Center,
				Size = UDim2.fromScale(1, 1), Parent = b,
			})
			if ic then
				ic.AnchorPoint = Vector2.new(0, 0.5)
				ic.Position = UDim2.new(0, 12, 0.5, 0)
			end
			local base = b.BackgroundColor3
			b.MouseEnter:Connect(function()
				if variant == "Tertiary" then tween(b, 0.1, { BackgroundTransparency = 0.9, BackgroundColor3 = Color3.new(1, 1, 1) })
				else tween(b, 0.1, { BackgroundColor3 = lighten(base, 0.08) }) end
			end)
			b.MouseLeave:Connect(function()
				if variant == "Tertiary" then tween(b, 0.1, { BackgroundTransparency = 1 })
				else tween(b, 0.1, { BackgroundColor3 = base }) end
			end)
			b.MouseButton1Click:Connect(function()
				safe(bc.Callback)
				if not bc.Keep then close() end
			end)
		end
	end
	return { Close = close, Instance = card }
end

--========================================================
-- Config (Flag -> บันทึก/โหลดค่า)
--========================================================
function Library:GetConfig()
	local data = {}
	for flag, obj in pairs(self.Options) do
		if obj._save then
			local ok, v = pcall(obj._save)
			if ok then data[flag] = v end
		end
	end
	return data
end

function Library:SaveConfig(name)
	local json = HttpService:JSONEncode(self:GetConfig())
	if writefile then
		pcall(function()
			if makefolder and isfolder and not isfolder("HawkLib") then makefolder("HawkLib") end
			writefile("HawkLib/" .. (name or "default") .. ".json", json)
		end)
	end
	return json
end

function Library:LoadConfig(nameOrJson)
	local json = nameOrJson
	if type(json) == "string" and not json:find("^%s*{") then
		local path = "HawkLib/" .. json .. ".json"
		if readfile and isfile and isfile(path) then json = readfile(path) else return false end
	end
	local ok, data = pcall(function() return HttpService:JSONDecode(json) end)
	if not ok or type(data) ~= "table" then return false end
	for flag, v in pairs(data) do
		local o = self.Options[flag]
		if o and o._load then pcall(o._load, v) end
	end
	return true
end

return Library
