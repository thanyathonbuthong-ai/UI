--[[
  AmbitiousUI Library
  ดึงมาจาก ambitious_new.txt (Ambitious Hub) — หน้าตาตรงกับต้นฉบับ
  ทุกค่า (สี, ขนาด, ZIndex, Corner, Stroke, Gradient, Tween) คัดลอกจากโค้ดต้นฉบับ

  ใช้งาน:
    local Library = loadstring(game:HttpGet("..."))()   -- หรือ require
    local Win = Library:CreateWindow({ Name = "AmbitiousHub" })
    local Tab = Win:AddTab("MOVEMENT")
    Tab:AddSection("SPEED")
    Tab:AddToggle("Auto Steal", false, function(on) end)
  ดูตัวอย่างเต็มใน AmbitiousUI_Example.lua
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")

local Library = {}
Library.__index = Library
local Window = {}
Window.__index = Window
local Container = {}
Container.__index = Container

-- ============================================================
-- ค่าคงที่จากต้นฉบับ
-- ============================================================
local COLORS = {
  bg = Color3.fromRGB(0, 0, 0),
  row = Color3.fromRGB(6, 6, 9),
  row2 = Color3.fromRGB(8, 8, 12),
  stroke = Color3.fromRGB(90, 90, 105),
  strokeSoft = Color3.fromRGB(60, 60, 72),
  white = Color3.fromRGB(255, 255, 255),
  textDim = Color3.fromRGB(180, 180, 190),
  toggleBg = Color3.fromRGB(18, 18, 26),
  knob = Color3.fromRGB(238, 238, 245),
}

local DEFAULT_BACKGROUNDS = {
  "77599245856089",
  "128085595627413",
  "120663379122080",
  "71944223395764",
}

local DEFAULT_TITLE_STYLES = {
  { image = "rbxassetid://128938872032759", scale = 1,    prev = 2.5 },
  { image = "rbxassetid://80924330621180",  scale = 0.64, prev = 1.3 },
  { image = "rbxassetid://105333739149934", scale = 0.56, prev = 1.3 },
}

local MINI_LOGO = "rbxassetid://128938872032759"
local W_NARROW, W_WIDE, MAIN_H, BAR_W = 324, 359, 576, 30

-- ============================================================
-- Helper
-- ============================================================
local function make(class, props, parent)
  local o = Instance.new(class)
  for k, v in pairs(props) do o[k] = v end
  if parent then o.Parent = parent end
  return o
end

local function corner(parent, radius)
  local c = Instance.new("UICorner")
  c.CornerRadius = UDim.new(0, radius or 8)
  c.Parent = parent
  return c
end

local function stroke(parent, color, thickness, transparency)
  local s = Instance.new("UIStroke")
  s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
  s.Color = color or COLORS.stroke
  s.Thickness = thickness or 1
  s.Transparency = transparency or 0.35
  s.Parent = parent
  local g = Instance.new("UIGradient")
  g.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(155, 160, 185)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
  })
  g.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.55),
    NumberSequenceKeypoint.new(0.5, 0.1),
    NumberSequenceKeypoint.new(1, 0.55),
  })
  g.Parent = s
  return s
end

local function tween(obj, props, time)
  TweenService:Create(obj, TweenInfo.new(time or 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local function getHubParent()
  local ok, res = pcall(function()
    if type(gethui) == "function" then return gethui() end
    if type(get_hidden_gui) == "function" then return get_hidden_gui() end
    return game:GetService("CoreGui")
  end)
  if ok and typeof(res) == "Instance" then return res end
  return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function keyName(key)
  if not key then return "None" end
  if key == "MB3" then return "MB3" end
  local name = tostring(key):gsub("Enum.KeyCode.", "")
  name = name:gsub("Button", "BTN ")
  name = name:gsub("DPad", "DPad ")
  return name
end

local function purpleGradient()
  return ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(202, 148, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(147, 51, 234)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(101, 31, 190)),
  })
end

-- ============================================================
-- ธีม accent (ม่วงบนพื้นหลัง 1-2, เทาบน 3-4 และ custom)
-- ============================================================
local AccentList = {}
local AccentGrey = false

local function applyAccent()
  local c0, c1, c2, edge, soft, base
  if AccentGrey then
    c0 = Color3.fromRGB(126, 126, 138)
    c1 = Color3.fromRGB(62, 62, 70)
    c2 = Color3.fromRGB(20, 20, 24)
    edge = Color3.fromRGB(178, 178, 192)
    soft = Color3.fromRGB(92, 92, 102)
    base = Color3.fromRGB(62, 62, 70)
  else
    c0 = Color3.fromRGB(202, 148, 255)
    c1 = Color3.fromRGB(147, 51, 234)
    c2 = Color3.fromRGB(101, 31, 190)
    edge = Color3.fromRGB(216, 180, 254)
    soft = Color3.fromRGB(126, 71, 190)
    base = Color3.fromRGB(147, 51, 234)
  end
  local cs = ColorSequence.new({
    ColorSequenceKeypoint.new(0, c0),
    ColorSequenceKeypoint.new(0.5, c1),
    ColorSequenceKeypoint.new(1, c2),
  })
  local slideAlpha = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.08),
    NumberSequenceKeypoint.new(0.5, 0.02),
    NumberSequenceKeypoint.new(1, 0.08),
  })
  local pickAlpha = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.12),
    NumberSequenceKeypoint.new(0.5, 0.05),
    NumberSequenceKeypoint.new(1, 0.12),
  })
  for i = #AccentList, 1, -1 do
    local e = AccentList[i]
    if not (e and e.obj and e.obj.Parent) then
      table.remove(AccentList, i)
    else
      local st = e.obj:FindFirstChildOfClass("UIStroke")
      if e.kind == "soft" then
        if st then st.Color = soft end
      elseif e.kind == "button" then
        if not (e.grad and e.grad.Enabled == false) then
          e.obj.BackgroundColor3 = base
          e.obj.BackgroundTransparency = 0
          if e.grad then e.grad.Color = cs end
          if st then st.Color = edge end
        end
      elseif e.kind == "toggle" then
        e.obj.BackgroundColor3 = base
        if e.grad then e.grad.Color = cs end
        local isOn = (e.obj.BackgroundTransparency < 0.5)
        if e.track then
          if isOn then e.track.BackgroundColor3 = base end
          local tst = e.track:FindFirstChildOfClass("UIStroke")
          if tst and isOn then tst.Color = edge end
        end
        if e.knob and isOn then
          local kst = e.knob:FindFirstChildOfClass("UIStroke")
          if kst then kst.Color = edge end
        end
        if e.row and isOn then
          local rst = e.row:FindFirstChildOfClass("UIStroke")
          if rst then rst.Color = base end
        end
      else
        e.obj.BackgroundColor3 = base
        e.obj.BackgroundTransparency = (e.kind == "slide") and 0.1 or 0.28
        if e.grad then
          e.grad.Color = cs
          e.grad.Transparency = (e.kind == "slide") and slideAlpha or pickAlpha
        end
        if st then st.Color = edge end
      end
    end
  end
end

local function regAccent(obj, grad, kind, track, knob, row)
  if not obj then return end
  table.insert(AccentList, { obj = obj, grad = grad, kind = kind or "pick", track = track, knob = knob, row = row })
  pcall(applyAccent)
end

local function toggleOnColor()
  if AccentGrey then
    return Color3.fromRGB(62, 62, 70), Color3.fromRGB(178, 178, 192)
  end
  return Color3.fromRGB(147, 51, 234), Color3.fromRGB(216, 180, 254)
end

-- ============================================================
-- ลูกศร ▲▼ สองตัวซ้อนกัน + แอนิเมชันกางเมนู
-- ============================================================
local function arrowGlyph(arrow)
  local up = arrow:FindFirstChild("GlyphUp")
  local down = arrow:FindFirstChild("GlyphDown")
  if not up then
    local function mk(name, char)
      return make("TextLabel", {
        Name = name, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(0, 0, 0, 0),
        Text = char, TextColor3 = arrow.TextColor3,
        TextStrokeColor3 = arrow.TextStrokeColor3,
        TextStrokeTransparency = arrow.TextStrokeTransparency,
        TextSize = arrow.TextSize, Font = arrow.Font,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = (arrow.ZIndex or 1) + 1,
      }, arrow)
    end
    up = mk("GlyphUp", "\u{25B2}")
    down = mk("GlyphDown", "\u{25BC}")
    down.TextTransparency = 1
    down.TextStrokeTransparency = 1
    arrow.Text = ""
  end
  return up, down
end

local function clampCanvas(page)
  if not page or not page.Parent then return end
  if not page:IsA("ScrollingFrame") then return end
  task.defer(function()
    if not page or not page.Parent then return end
    local maxY = math.max(0, page.AbsoluteCanvasSize.Y - page.AbsoluteWindowSize.Y)
    local cp = page.CanvasPosition
    if cp.Y > maxY then page.CanvasPosition = Vector2.new(cp.X, maxY) end
  end)
end

local function expandAuto(holder, open, layout, arrow)
  if not holder or not holder.Parent then return end
  holder.ClipsDescendants = true
  local info = TweenInfo.new(0.26, Enum.EasingStyle.Quart, open and Enum.EasingDirection.Out or Enum.EasingDirection.In)
  holder:SetAttribute("_expandToken", (holder:GetAttribute("_expandToken") or 0) + 1)
  local myToken = holder:GetAttribute("_expandToken")

  if arrow then
    local gUp, gDown = arrowGlyph(arrow)
    if gUp and gDown then
      local st = arrow.TextStrokeTransparency
      TweenService:Create(gUp, info, { TextTransparency = open and 1 or 0, TextStrokeTransparency = open and 1 or st }):Play()
      TweenService:Create(gDown, info, { TextTransparency = open and 0 or 1, TextStrokeTransparency = open and st or 1 }):Play()
    end
  end

  local function contentHeight()
    local total, n = 0, 0
    for _, ch in ipairs(holder:GetChildren()) do
      if ch:IsA("GuiObject") and ch.Visible then
        total = total + ch.Size.Y.Offset
        n = n + 1
      end
    end
    if layout and layout:IsA("UIListLayout") and n > 1 then
      total = total + layout.Padding.Offset * (n - 1)
    end
    if total <= 0 and layout then total = layout.AbsoluteContentSize.Y end
    local pad = holder:FindFirstChildOfClass("UIPadding")
    if pad then total = total + pad.PaddingTop.Offset + pad.PaddingBottom.Offset end
    return total
  end

  local sx, ox = holder.Size.X.Scale, holder.Size.X.Offset
  if open then
    holder.AutomaticSize = Enum.AutomaticSize.None
    holder.Visible = true
    holder.Size = UDim2.new(sx, ox, 0, 0)
    local t = TweenService:Create(holder, info, { Size = UDim2.new(sx, ox, 0, contentHeight()) })
    t.Completed:Connect(function()
      if holder and holder.Parent and holder:GetAttribute("_expandToken") == myToken then
        holder.Size = UDim2.new(sx, ox, 0, 0)
        holder.AutomaticSize = Enum.AutomaticSize.Y
        holder.ClipsDescendants = false
        clampCanvas(holder.Parent)
      end
    end)
    t:Play()
  else
    holder.AutomaticSize = Enum.AutomaticSize.None
    holder.Size = UDim2.new(sx, ox, 0, contentHeight())
    local page = holder.Parent
    local t = TweenService:Create(holder, info, { Size = UDim2.new(sx, ox, 0, 0) })
    t.Completed:Connect(function()
      if holder and holder.Parent and holder:GetAttribute("_expandToken") == myToken then
        holder.Visible = false
      end
      clampCanvas(page)
    end)
    t:Play()
  end
end

-- ============================================================
-- Row builders (ใช้ร่วมกัน)
-- ============================================================
local function baseRow(parent, labelText, order, inset)
  local row = make("Frame", {
    Name = labelText, BackgroundColor3 = COLORS.row, BackgroundTransparency = 0.3,
    Size = UDim2.new(1, -(inset or 4), 0, 34), BorderSizePixel = 0,
    LayoutOrder = order, ZIndex = 4,
  }, parent)
  corner(row, 9)
  stroke(row, COLORS.strokeSoft, 1.15, 0.38)
  local label = make("TextLabel", {
    Name = "Label", BackgroundTransparency = 1, Text = labelText,
    TextColor3 = Color3.fromRGB(245, 245, 255),
    TextStrokeColor3 = Color3.fromRGB(0, 0, 0), TextStrokeTransparency = 0.25,
    TextSize = 12, Font = Enum.Font.GothamSemibold,
    TextXAlignment = Enum.TextXAlignment.Left,
    Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(1, -132, 1, 0), ZIndex = 5,
  }, row)
  row.MouseEnter:Connect(function() tween(row, { BackgroundTransparency = 0.22 }) end)
  row.MouseLeave:Connect(function() tween(row, { BackgroundTransparency = 0.3 }) end)
  return row, label
end

local function smallBox(class, text, size, pos, z, textSize)
  local b = make(class, {
    BackgroundColor3 = Color3.fromRGB(8, 8, 12), BackgroundTransparency = 0.18,
    Text = text, TextColor3 = COLORS.white, TextSize = textSize or 11,
    Font = Enum.Font.GothamSemibold, Size = size, Position = pos,
    BorderSizePixel = 0, ZIndex = z or 6,
  })
  if class == "TextButton" then b.AutoButtonColor = false end
  corner(b, 7)
  stroke(b, COLORS.strokeSoft, 1, 0.45)
  return b
end

-- Toggle (track + fill gradient + knob + shine)
local function buildToggle(row, default, rightOffset)
  local button = make("TextButton", {
    Name = "ToggleButton", BackgroundTransparency = 1, Text = "",
    Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(0, 0, 0, 0),
    AutoButtonColor = false, ZIndex = 7,
  }, row)
  local track = make("Frame", {
    Name = "Track", BackgroundColor3 = COLORS.toggleBg, BackgroundTransparency = 0.12,
    Size = UDim2.new(0, 44, 0, 22), Position = UDim2.new(1, rightOffset or -54, 0.5, -11),
    BorderSizePixel = 0, ClipsDescendants = false, ZIndex = 5,
  }, button)
  corner(track, 11)
  stroke(track, COLORS.strokeSoft, 1.3, 0.4)

  local fill = make("Frame", {
    Name = "Fill", BackgroundColor3 = Color3.fromRGB(147, 51, 234),
    BackgroundTransparency = default and 0 or 1,
    Size = UDim2.new(1, 0, 1, 0), BorderSizePixel = 0, ZIndex = 5,
  }, track)
  corner(fill, 11)
  local fillGrad = make("UIGradient", { Color = purpleGradient(), Rotation = 18 }, fill)

  local knob = make("Frame", {
    Name = "Knob", BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    Size = UDim2.new(0, 16, 0, 16),
    Position = default and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
    BorderSizePixel = 0, ZIndex = 7,
  }, track)
  corner(knob, 999)
  local knobStroke = make("UIStroke", {
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    Color = default and Color3.fromRGB(216, 180, 254) or Color3.fromRGB(120, 120, 135),
    Thickness = 1.4, Transparency = 0.15,
  }, knob)
  local shine = make("Frame", {
    Name = "Shine", BackgroundColor3 = COLORS.white, BackgroundTransparency = 0.55,
    Size = UDim2.new(1, -5, 0, 5), Position = UDim2.new(0, 2.5, 0, 2.5),
    BorderSizePixel = 0, ZIndex = 8,
  }, knob)
  corner(shine, 5)
  regAccent(fill, fillGrad, "toggle", track, knob, row)

  local trackStroke = track:FindFirstChildOfClass("UIStroke")
  local rowStroke = row:FindFirstChildOfClass("UIStroke")
  local function setVisual(on)
    local state = on and true or false
    tween(knob, { Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8) })
    local onBg, onEdge = toggleOnColor()
    tween(track, {
      BackgroundTransparency = state and 0 or 0.12,
      BackgroundColor3 = state and onBg or COLORS.toggleBg,
    })
    tween(fill, { BackgroundTransparency = state and 0 or 1 })
    tween(knobStroke, { Color = state and onEdge or Color3.fromRGB(120, 120, 135) })
    if trackStroke then
      tween(trackStroke, {
        Color = state and onEdge or COLORS.strokeSoft,
        Transparency = state and 0 or 0.4, Thickness = 1.4,
      })
    end
    if rowStroke then
      tween(rowStroke, {
        Color = state and onBg or COLORS.strokeSoft,
        Transparency = state and 0.08 or 0.38, Thickness = 1.25,
      })
    end
  end
  setVisual(default and true or false)
  return button, setVisual
end

local function selectorHolder(parent, name, order, inset)
  local holder = make("Frame", {
    Name = name, BackgroundColor3 = COLORS.row, BackgroundTransparency = 0.28,
    Size = UDim2.new(1, -(inset or 4), 0, 42), BorderSizePixel = 0,
    LayoutOrder = order, ZIndex = 4, ClipsDescendants = true,
  }, parent)
  corner(holder, 14)
  stroke(holder, Color3.fromRGB(126, 71, 190), 1.4, 0.32)
  regAccent(holder, nil, "soft")
  return holder
end

-- ============================================================
-- Container : metodi Add* (Tab e Collapsible li condividono)
-- ============================================================
function Container:_next()
  self._order = (self._order or 0) + 1
  return self._order
end

function Container:AddSection(text)
  return make("TextLabel", {
    Name = text, BackgroundTransparency = 1, Text = text,
    TextColor3 = Color3.fromRGB(245, 245, 255),
    TextStrokeColor3 = Color3.fromRGB(0, 0, 0), TextStrokeTransparency = 0.22,
    TextSize = 11, Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left,
    Size = UDim2.new(1, -6, 0, 15), LayoutOrder = self:_next(), ZIndex = 8,
  }, self.Parent)
end

function Container:AddToggle(text, default, callback)
  local row = baseRow(self.Parent, text, self:_next(), self.Inset)
  local button, setVisual = buildToggle(row, default)
  local obj = { Row = row, Value = default and true or false }
  function obj:Set(on, silent)
    obj.Value = on and true or false
    setVisual(obj.Value)
    if not silent and callback then callback(obj.Value) end
  end
  function obj:Get() return obj.Value end
  button.Activated:Connect(function() obj:Set(not obj.Value) end)
  return obj
end

function Container:AddTextbox(text, value, callback)
  local row = baseRow(self.Parent, text, self:_next(), self.Inset)
  local box = make("TextBox", {
    Name = "ValueBox", BackgroundColor3 = Color3.fromRGB(8, 8, 12), BackgroundTransparency = 0.18,
    Text = tostring(value or ""), TextColor3 = COLORS.white, TextSize = 12,
    Font = Enum.Font.GothamSemibold, ClearTextOnFocus = false,
    Size = UDim2.new(0, 58, 0, 24), Position = UDim2.new(1, -68, 0.5, -12),
    BorderSizePixel = 0, ZIndex = 6,
  }, row)
  corner(box, 7)
  stroke(box, COLORS.strokeSoft, 1, 0.45)
  box.FocusLost:Connect(function(enter)
    if callback then callback(box.Text, enter) end
  end)
  return { Row = row, Box = box, Get = function() return box.Text end, Set = function(_, v) box.Text = tostring(v) end }
end

function Container:AddDropdown(text, value, options, callback)
  local row = baseRow(self.Parent, text, self:_next(), self.Inset)
  local select = make("TextButton", {
    Name = "Dropdown", BackgroundColor3 = Color3.fromRGB(8, 8, 12), BackgroundTransparency = 0.18,
    Text = tostring(value or "None") .. "  \u{25BC}", TextColor3 = COLORS.white, TextSize = 11,
    Font = Enum.Font.GothamSemibold, Size = UDim2.new(0, 70, 0, 24),
    Position = UDim2.new(1, -80, 0.5, -12), BorderSizePixel = 0, ZIndex = 6, AutoButtonColor = false,
  }, row)
  corner(select, 7)
  stroke(select, COLORS.strokeSoft, 1, 0.45)

  local holder = make("Frame", {
    Name = text .. " Options", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
    BorderSizePixel = 0, LayoutOrder = self:_next(), ZIndex = 4, ClipsDescendants = true,
    Visible = false,
  }, self.Parent)
  local list = make("UIListLayout", {
    Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
  }, holder)
  make("UIPadding", { PaddingTop = UDim.new(0, 4) }, holder)

  local obj = { Row = row, Value = value, Options = options or {} }
  local open = false
  local function setValue(v, silent)
    obj.Value = v
    if not open then select.Text = tostring(v) .. "  \u{25BC}" else select.Text = tostring(v) .. "  \u{25B2}" end
    if not silent and callback then callback(v) end
  end
  for i, opt in ipairs(obj.Options) do
    local r = baseRow(holder, tostring(opt), i, 8)
    r.Size = UDim2.new(1, -8, 0, 34)
    local click = make("TextButton", {
      BackgroundTransparency = 1, Text = "", Size = UDim2.new(1, 0, 1, 0),
      AutoButtonColor = false, ZIndex = 9,
    }, r)
    click.Activated:Connect(function()
      setValue(opt)
      open = false
      expandAuto(holder, false, list, nil)
      select.Text = tostring(opt) .. "  \u{25BC}"
    end)
  end
  select.Activated:Connect(function()
    open = not open
    select.Text = tostring(obj.Value or "None") .. (open and "  \u{25B2}" or "  \u{25BC}")
    expandAuto(holder, open, list, nil)
  end)
  function obj:Set(v, silent) setValue(v, silent) end
  function obj:Get() return obj.Value end
  return obj
end

function Container:AddStepper(text, default, minV, maxV, step, callback)
  local row = make("Frame", {
    Name = text, BackgroundColor3 = COLORS.row, BackgroundTransparency = 0.22,
    Size = UDim2.new(1, -(self.Inset or 4), 0, 42), BorderSizePixel = 0,
    LayoutOrder = self:_next(), ZIndex = 4,
  }, self.Parent)
  corner(row, 10)
  stroke(row, COLORS.strokeSoft, 1.15, 0.32)
  make("TextLabel", {
    Name = "Label", BackgroundTransparency = 1, Text = text,
    TextColor3 = Color3.fromRGB(245, 245, 255),
    TextStrokeColor3 = Color3.fromRGB(0, 0, 0), TextStrokeTransparency = 0.25,
    TextSize = 11, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left,
    Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(1, -155, 1, 0), ZIndex = 5,
  }, row)

  local value = default
  minV, maxV, step = minV or 0.5, maxV or 1.5, step or 0.05
  local function btn(name, sign, pos)
    local b = make("TextButton", {
      Name = name, BackgroundColor3 = Color3.fromRGB(8, 8, 12), BackgroundTransparency = 0.1,
      BorderSizePixel = 0, Text = sign, TextColor3 = Color3.fromRGB(245, 245, 255),
      TextSize = 14, Font = Enum.Font.GothamBlack, AutoButtonColor = false,
      Size = UDim2.new(0, 28, 0, 26), Position = pos, ZIndex = 6,
    }, row)
    corner(b, 7)
    stroke(b, COLORS.strokeSoft, 1, 0.5)
    return b
  end
  local minus = btn("Minus", "-", UDim2.new(1, -118, 0.5, -13))
  local valueBox = make("TextLabel", {
    Name = "Value", BackgroundColor3 = Color3.fromRGB(8, 8, 12), BackgroundTransparency = 0.05,
    BorderSizePixel = 0, Text = string.format("%.2f", value),
    TextColor3 = Color3.fromRGB(245, 245, 255), TextSize = 13, Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(0, 48, 0, 26),
    Position = UDim2.new(1, -84, 0.5, -13), ZIndex = 6,
  }, row)
  corner(valueBox, 7)
  stroke(valueBox, COLORS.strokeSoft, 1, 0.5)
  local plus = btn("Plus", "+", UDim2.new(1, -30, 0.5, -13))

  local obj = { Row = row }
  function obj:Set(v, silent)
    value = math.clamp(math.floor((v * 100) + 0.5) / 100, minV, maxV)
    valueBox.Text = string.format("%.2f", value)
    if not silent and callback then callback(value) end
  end
  function obj:Get() return value end
  minus.MouseButton1Click:Connect(function() obj:Set(value - step) end)
  plus.MouseButton1Click:Connect(function() obj:Set(value + step) end)
  return obj
end

function Container:AddKeybind(text, default, callback, onChanged)
  local row = baseRow(self.Parent, text, self:_next(), self.Inset)
  local current = default
  local btn = smallBox("TextButton", keyName(current), UDim2.new(0, 56, 0, 24), UDim2.new(1, -64, 0.5, -12), 6, 11)
  btn.Name = "KeybindButton"
  btn.Parent = row
  local clear = smallBox("TextButton", "\u{00D7}", UDim2.new(0, 22, 0, 24), UDim2.new(1, -90, 0.5, -12), 6, 14)
  clear.Name = "ClearKeybindButton"
  clear.Font = Enum.Font.GothamBlack
  clear.Parent = row

  local obj = { Row = row }
  local listening = false
  local conn
  local function stopListen()
    listening = false
    if conn then conn:Disconnect() conn = nil end
    btn.Text = keyName(current)
  end
  function obj:Set(key, silent)
    current = key
    btn.Text = keyName(current)
    if not silent and onChanged then onChanged(current) end
  end
  function obj:Get() return current end

  btn.Activated:Connect(function()
    if listening then return end
    listening = true
    btn.Text = "Press..."
    conn = UserInputService.InputBegan:Connect(function(input, gpe)
      if input.UserInputType == Enum.UserInputType.Keyboard then
        if input.KeyCode == Enum.KeyCode.Escape then stopListen() return end
        stopListen()
        obj:Set(input.KeyCode)
      elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
        stopListen()
        obj:Set("MB3")
      elseif input.UserInputType == Enum.UserInputType.Gamepad1 then
        stopListen()
        obj:Set(input.KeyCode)
      end
    end)
  end)
  clear.Activated:Connect(function()
    stopListen()
    obj:Set(nil)
  end)

  -- ตัวจับปุ่มจริง
  UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe or listening or not current then return end
    if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == current then
      if callback then callback() end
    elseif current == "MB3" and input.UserInputType == Enum.UserInputType.MouseButton3 then
      if callback then callback() end
    end
  end)
  return obj
end

-- ตัวเลือกแบบสไลด์ (2..N ช่อง) เหมือน Aimbot Mode / Drop Method
function Container:AddSelector(name, options, default, callback, textSize)
  local holder = selectorHolder(self.Parent, name, self:_next(), self.Inset)
  local N = #options
  local slide = make("Frame", {
    Name = "SelectedSlide", BackgroundColor3 = Color3.fromRGB(147, 51, 234),
    BackgroundTransparency = 0.1, Size = UDim2.new(1 / N, -3, 1, -8),
    Position = UDim2.new(0, 4, 0, 4), BorderSizePixel = 0, ZIndex = 5,
  }, holder)
  corner(slide, 13)
  make("UIStroke", {
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.fromRGB(216, 180, 254),
    Thickness = 1.5, Transparency = 0.1,
  }, slide)
  local grad = make("UIGradient", {
    Color = purpleGradient(),
    Transparency = NumberSequence.new({
      NumberSequenceKeypoint.new(0, 0.08),
      NumberSequenceKeypoint.new(0.5, 0.02),
      NumberSequenceKeypoint.new(1, 0.08),
    }),
  }, slide)
  regAccent(slide, grad, "slide")
  grad.Rotation = 22

  local texts = {}
  for i, opt in ipairs(options) do
    texts[i] = make("TextLabel", {
      Name = "Text" .. i, BackgroundTransparency = 1, Text = tostring(opt),
      TextColor3 = COLORS.white, TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
      TextStrokeTransparency = 0.2, TextSize = textSize or 11, Font = Enum.Font.GothamBlack,
      TextXAlignment = Enum.TextXAlignment.Center,
      Size = UDim2.new(1 / N, 0, 1, 0), Position = UDim2.new((i - 1) / N, 0, 0, 0), ZIndex = 8,
    }, holder)
  end

  local obj = { Row = holder, Value = default or options[1] }
  local function offsetFor(i)
    local off = (N == 1) and 4 or (4 - 5 * (i - 1) / (N - 1))
    return UDim2.new((i - 1) / N, off, 0, 4)
  end
  function obj:Set(v, silent)
    local idx = table.find(options, v) or 1
    obj.Value = options[idx]
    tween(slide, { Position = offsetFor(idx) }, 0.18)
    for i, t in ipairs(texts) do
      local on = (i == idx)
      tween(t, { TextTransparency = on and 0 or 0.5, TextStrokeTransparency = on and 0.2 or 0.38 }, 0.14)
    end
    if not silent and callback then callback(obj.Value) end
  end
  function obj:Get() return obj.Value end
  for i, opt in ipairs(options) do
    local click = make("TextButton", {
      Name = "Click" .. i, BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
      Size = UDim2.new(1 / N, 0, 1, 0), Position = UDim2.new((i - 1) / N, 0, 0, 0), ZIndex = 10,
    }, holder)
    click.MouseButton1Click:Connect(function() obj:Set(opt) end)
  end
  obj:Set(obj.Value, true)
  return obj
end

-- ปุ่ม gradient (RESET) 78x24
function Container:AddButton(text, buttonText, callback)
  local row = baseRow(self.Parent, text, self:_next(), self.Inset)
  local bg = make("Frame", {
    BackgroundColor3 = Color3.fromRGB(147, 51, 234), BackgroundTransparency = 0, BorderSizePixel = 0,
    Size = UDim2.new(0, 78, 0, 24), Position = UDim2.new(1, -88, 0.5, -12), ZIndex = 7,
  }, row)
  corner(bg, 12)
  stroke(bg, Color3.fromRGB(216, 180, 254), 1.5, 0.15)
  local button = make("TextButton", {
    BackgroundTransparency = 1, BorderSizePixel = 0, Text = buttonText or "RUN",
    TextColor3 = Color3.fromRGB(255, 255, 255), TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
    TextStrokeTransparency = 0.3, TextSize = 12, Font = Enum.Font.GothamBlack,
    AutoButtonColor = false, Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(0, 0, 0, 0), ZIndex = 8,
  }, bg)
  local grad = make("UIGradient", { Color = purpleGradient(), Rotation = 18 }, bg)
  regAccent(bg, grad, "button")
  button.MouseEnter:Connect(function()
    tween(bg, { Size = UDim2.new(0, 82, 0, 26), Position = UDim2.new(1, -90, 0.5, -13) }, 0.12)
  end)
  button.MouseLeave:Connect(function()
    tween(bg, { Size = UDim2.new(0, 78, 0, 24), Position = UDim2.new(1, -88, 0.5, -12) }, 0.12)
  end)
  button.Activated:Connect(function() if callback then callback() end end)
  return { Row = row, Button = button }
end

-- ปุ่ม PICK 66x30 (แบบ Custom Background / Tab Position)
function Container:AddPick(text, buttonText, callback)
  local row = baseRow(self.Parent, text, self:_next(), self.Inset)
  row.Size = UDim2.new(1, -(self.Inset or 4), 0, 42)
  local holder = make("Frame", {
    Name = "PickHolder", BackgroundColor3 = Color3.fromRGB(147, 51, 234), BackgroundTransparency = 0.28,
    BorderSizePixel = 0, Size = UDim2.new(0, 66, 0, 30), Position = UDim2.new(1, -73, 0.5, -15),
    ClipsDescendants = true, ZIndex = 6,
  }, row)
  corner(holder, 15)
  stroke(holder, Color3.fromRGB(216, 180, 254), 1.5, 0.15)
  local grad = make("UIGradient", { Color = purpleGradient(), Rotation = 18 }, holder)
  regAccent(holder, grad, "pick")
  local btn = make("TextButton", {
    BackgroundTransparency = 1, Text = buttonText or "PICK", TextColor3 = COLORS.white,
    TextStrokeColor3 = Color3.fromRGB(0, 0, 0), TextStrokeTransparency = 0.3, TextSize = 12,
    Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Center,
    Size = UDim2.new(1, 0, 1, 0), BorderSizePixel = 0, ZIndex = 8, AutoButtonColor = false,
  }, holder)
  btn.MouseEnter:Connect(function()
    tween(holder, { Size = UDim2.new(0, 72, 0, 32), Position = UDim2.new(1, -76, 0.5, -16) }, 0.12)
  end)
  btn.MouseLeave:Connect(function()
    tween(holder, { Size = UDim2.new(0, 66, 0, 30), Position = UDim2.new(1, -73, 0.5, -15) }, 0.12)
  end)
  btn.Activated:Connect(function() if callback then callback() end end)
  return { Row = row, Button = btn }
end

-- แถว Mode (คลิกทั้งแถว, ค่าอยู่ขวา)
function Container:AddModeRow(text, value, callback)
  local row, label = baseRow(self.Parent, text, self:_next(), self.Inset)
  row.Size = UDim2.new(1, -(self.Inset or 4), 0, 42)
  label.TextSize = 13
  label.Size = UDim2.new(0, 110, 1, 0)
  local valueLbl = make("TextLabel", {
    Name = "ModeValue", BackgroundTransparency = 1, Text = tostring(value),
    TextColor3 = Color3.fromRGB(255, 255, 255), TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
    TextStrokeTransparency = 0.25, TextSize = 12, Font = Enum.Font.GothamSemibold,
    TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, -132, 0, 0),
    Size = UDim2.new(0, 120, 1, 0), ZIndex = 6,
  }, row)
  local click = make("TextButton", {
    Name = "ModeClick", BackgroundTransparency = 1, Text = "", Size = UDim2.new(1, 0, 1, 0),
    AutoButtonColor = false, ZIndex = 8,
  }, row)
  click.MouseButton1Click:Connect(function() if callback then callback() end end)
  return { Row = row, SetText = function(_, t) valueLbl.Text = tostring(t) end }
end

-- แถวพับได้ (ลูกศร ▲/▼) ข้างในใส่ Add* ได้เหมือน Tab
function Container:AddCollapsible(text, opts)
  opts = opts or {}
  local row = baseRow(self.Parent, text, self:_next(), self.Inset)
  local toggleObj
  local arrowX = -40
  if opts.Toggle then
    local button, setVisual = buildToggle(row, opts.Default)
    toggleObj = { Row = row, Value = opts.Default and true or false }
    function toggleObj:Set(on, silent)
      toggleObj.Value = on and true or false
      setVisual(toggleObj.Value)
      if not silent and opts.OnToggle then opts.OnToggle(toggleObj.Value) end
    end
    button.Activated:Connect(function() toggleObj:Set(not toggleObj.Value) end)
    arrowX = -90
  end
  local arrow = make("TextButton", {
    Name = "Arrow", BackgroundColor3 = Color3.fromRGB(8, 8, 12), BackgroundTransparency = 0.18,
    BorderSizePixel = 0, Size = UDim2.new(0, 28, 0, 24), Position = UDim2.new(1, arrowX, 0.5, -12),
    Text = "\u{25B2}", TextColor3 = COLORS.white, TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
    TextStrokeTransparency = 0.3, TextSize = 15, Font = Enum.Font.GothamBold,
    AutoButtonColor = false, ZIndex = 8,
  }, row)
  corner(arrow, 7)
  stroke(arrow, COLORS.strokeSoft, 1, 0.45)
  arrowGlyph(arrow)

  local holder = make("Frame", {
    Name = text .. " Options", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
    BorderSizePixel = 0, LayoutOrder = self:_next(), ZIndex = 4, ClipsDescendants = true, Visible = false,
  }, self.Parent)
  local list = make("UIListLayout", {
    Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
  }, holder)
  make("UIPadding", { PaddingTop = UDim.new(0, 4) }, holder)

  local expanded = false
  arrow.Activated:Connect(function()
    expanded = not expanded
    expandAuto(holder, expanded, list, arrow)
  end)

  local sub = setmetatable({ Parent = holder, Inset = 8, _order = 0, Window = self.Window }, { __index = Container })
  sub.Row = row
  sub.Toggle = toggleObj
  return sub
end

-- ============================================================
-- Window
-- ============================================================
local VALID_POS = { Up = true, Bottom = true, Left = true, Right = true }
local function validTabPosition(p)
  if VALID_POS[p] then return p end
  return "Up"
end

function Library:CreateWindow(opts)
  opts = opts or {}
  local self = setmetatable({}, Window)
  self.Opts = opts
  self.Conns = {}
  self.Pages, self.TabButtons, self.TabNames = {}, {}, {}
  self.Locked = opts.Locked == true
  self.TabPosition = validTabPosition(opts.TabPosition)
  self.Backgrounds = opts.Backgrounds or DEFAULT_BACKGROUNDS
  self.TitleStyles = opts.TitleStyles or DEFAULT_TITLE_STYLES
  self.TitleStyle = math.clamp(math.floor(tonumber(opts.TitleStyle) or 1), 1, #self.TitleStyles)
  self.Animating = false
  self.AnimToken = 0
  self.Idle = { delay = 5, value = 0.7, fadeOut = 0.3, fadeIn = 0.14, last = os.clock(), faded = false, group = nil, started = false }
  self.FullSize = UDim2.new(0, W_NARROW, 0, MAIN_H)
  self.BgIndex = 1
  self.BgCustom = nil

  local name = opts.Name or "AmbitiousHub"
  local parent = opts.Parent or getHubParent()
  local old = parent:FindFirstChild(name)
  if old then old:Destroy() end

  local Gui = make("ScreenGui", { Name = name, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, parent)
  self.Gui = Gui

  local Main = make("Frame", {
    Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Size = self.FullSize,
    Position = opts.Position or UDim2.new(0.5, 0, 0.5, 0),
    BackgroundColor3 = Color3.fromRGB(30, 30, 30), BorderSizePixel = 0,
    Active = true, ClipsDescendants = true,
  }, Gui)
  corner(Main, 28)
  stroke(Main, COLORS.stroke, 1.1, 0.35)
  self.Main = Main
  self.RestPos = Main.Position
  self:_draggable(Main)

  Main:GetPropertyChangedSignal("Position"):Connect(function()
    if self.Animating then return end
    self.RestPos = Main.Position
    if opts.OnPositionChanged then opts.OnPositionChanged(Main.Position) end
  end)

  -- Logo titolo
  self.TitleImage = make("ImageLabel", {
    Name = "AmbitiousTitleImage", AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, -106), Size = UDim2.new(0, 1000, 0, 300),
    BackgroundTransparency = 1, Image = "rbxassetid://128938872032759",
    ScaleType = Enum.ScaleType.Fit, ZIndex = 5,
  }, Main)

  -- Mini popup (logo che riapre la hub)
  local MiniFrame = make("Frame", {
    Name = "MiniFrame", AnchorPoint = Vector2.new(0, 0), Size = UDim2.new(0, 130, 0, 35),
    Position = opts.MiniPosition or UDim2.new(0, 132, 0, 112),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0,
    BorderSizePixel = 0, Visible = false, Active = true, ZIndex = 20,
  }, Gui)
  corner(MiniFrame, 8)
  stroke(MiniFrame, Color3.fromRGB(120, 120, 130), 1, 0.22)
  self.MiniFrame = MiniFrame

  local MiniButton = make("TextButton", {
    Name = "MiniButton", Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(0, 0, 0, 0),
    BackgroundTransparency = 1, Text = "", TextColor3 = Color3.fromRGB(0, 0, 0),
    TextStrokeColor3 = Color3.fromRGB(0, 0, 0), TextStrokeTransparency = 1, TextSize = 17,
    Font = Enum.Font.GothamBlack, AutoButtonColor = false, ZIndex = 21,
  }, MiniFrame)
  make("ImageLabel", {
    Name = "MiniLogo", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.new(4, 0, 4, 0), BackgroundTransparency = 1, Image = opts.MiniLogo or MINI_LOGO,
    ScaleType = Enum.ScaleType.Fit, ZIndex = 22,
  }, MiniButton)

  -- Sfondo
  self.BgImage = make("ImageLabel", {
    Name = "CustomBackground", BackgroundTransparency = 1, ImageTransparency = 0,
    ScaleType = Enum.ScaleType.Crop, Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(0, 0, 0, 0),
    Visible = false, ZIndex = 1,
  }, Main)
  corner(self.BgImage, 14)
  self.MiniBg = make("ImageLabel", {
    Name = "MiniBg", Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(0, 0, 0, 0),
    BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, ZIndex = 20,
  }, MiniFrame)
  corner(self.MiniBg, 8)

  -- Header
  make("Frame", {
    Name = "HeaderDivider", BackgroundColor3 = Color3.fromRGB(70, 70, 82), BackgroundTransparency = 0.45,
    BorderSizePixel = 0, Size = UDim2.new(1, -34, 0, 1), Position = UDim2.new(0, 17, 0, 88), ZIndex = 6,
  }, Main)

  local Close = make("TextButton", {
    Name = "Close", BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.28,
    Text = "-", TextColor3 = COLORS.white, TextSize = 22, Font = Enum.Font.GothamSemibold,
    Size = UDim2.new(0, 32, 0, 28), Position = UDim2.new(1, -42, 0, 10),
    AutoButtonColor = false, ZIndex = 5,
  }, Main)
  corner(Close, 8)
  stroke(Close, COLORS.stroke, 1, 0.35)
  self.CloseButton = Close

  local Lock = make("TextButton", {
    Name = "LockGUI", BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.28,
    TextColor3 = COLORS.white, TextSize = 8, Font = Enum.Font.GothamBlack,
    Size = UDim2.new(0, 32, 0, 28), Position = UDim2.new(0, 12, 0, 10),
    AutoButtonColor = false, ZIndex = 5,
  }, Main)
  corner(Lock, 8)
  stroke(Lock, COLORS.stroke, 1, 0.35)
  self.LockButton = Lock
  self:_updateLockVisual()
  Lock.Activated:Connect(function()
    self.Locked = not self.Locked
    self:_updateLockVisual()
    if opts.OnLockChanged then opts.OnLockChanged(self.Locked) end
  end)
  Close.Activated:Connect(function() self:Close(true) end)

  -- Content + Tabs
  self.Content = make("Frame", {
    Name = "Content", BackgroundTransparency = 1, Position = UDim2.new(0, 13, 0, 138),
    Size = UDim2.new(1, -26, 1, -137), ZIndex = 3,
  }, Main)
  self.Tabs = make("Frame", {
    Name = "Tabs", BackgroundTransparency = 1, Position = UDim2.new(0, 12, 0, 97),
    Size = UDim2.new(1, -24, 0, 34), ZIndex = 3,
  }, Main)
  self.TabLayout = make("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center,
  }, self.Tabs)

  -- Mini drag + click
  do
    local dragging, moved, held, dStart, sPos = false, false, nil, nil, nil
    MiniButton.InputBegan:Connect(function(input)
      if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging, moved, held, dStart, sPos = true, false, input, input.Position, MiniFrame.Position
      end
    end)
    table.insert(self.Conns, UserInputService.InputChanged:Connect(function(input)
      if not dragging then return end
      if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
      local d = input.Position - dStart
      if math.abs(d.X) > 6 or math.abs(d.Y) > 6 then moved = true end
      MiniFrame.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y)
    end))
    table.insert(self.Conns, UserInputService.InputEnded:Connect(function(input)
      if input ~= held then return end
      local wasDrag = moved
      dragging, held, dStart, sPos = false, nil, nil, nil
      if wasDrag then return end
      self:Open()
    end))
  end

  -- Toggle key
  if opts.ToggleKey then
    table.insert(self.Conns, UserInputService.InputBegan:Connect(function(input, gpe)
      if gpe then return end
      if input.KeyCode == opts.ToggleKey then self:Toggle() end
    end))
  end

  self:SetTitleStyle(self.TitleStyle)
  self:SetBackground(opts.Background or 1)
  self:SetTabPosition(self.TabPosition)
  self.Ready = true
  task.defer(function() self:_idleStart() end)
  return self
end

function Window:_updateLockVisual()
  local b = self.LockButton
  b.Text = self.Locked and "UNLOCK" or "LOCK"
  b.BackgroundTransparency = self.Locked and 0.08 or 0.28
  local st = b:FindFirstChildOfClass("UIStroke")
  if st then
    st.Transparency = self.Locked and 0.08 or 0.35
    st.Color = self.Locked and Color3.fromRGB(255, 255, 255) or COLORS.stroke
  end
end

function Window:_draggable(frame)
  local dragging, dragStart, startPos, dragInput = false, nil, nil, nil
  frame.InputBegan:Connect(function(input)
    if self.Locked then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
      dragging = true
      dragStart = input.Position
      startPos = frame.Position
      input.Changed:Connect(function()
        if input.UserInputState == Enum.UserInputState.End then dragging = false end
      end)
    end
  end)
  frame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
      dragInput = input
    end
  end)
  table.insert(self.Conns, UserInputService.InputChanged:Connect(function(input)
    if self.Locked then return end
    if input == dragInput and dragging then
      local delta = input.Position - dragStart
      frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
  end))
end

-- ---------- Tab / Page ----------
function Window:AddTab(name)
  local page = make("ScrollingFrame", {
    Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
    ScrollBarImageTransparency = 1, CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 1, 0),
    ZIndex = 3, Visible = false,
  }, self.Content)
  make("UIListLayout", {
    Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder,
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
  }, page)
  make("UIPadding", { Name = "PagePad", PaddingBottom = UDim.new(0, 12) }, page)
  self.Pages[name] = page
  table.insert(self.TabNames, name)

  local btn = make("TextButton", {
    Name = name, Size = UDim2.new(0, 54, 0, 34), BackgroundColor3 = Color3.fromRGB(5, 5, 8),
    BackgroundTransparency = 0.72, BorderSizePixel = 0, Text = name,
    TextColor3 = Color3.fromRGB(170, 170, 180), TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
    TextStrokeTransparency = 0.35, TextSize = 8, Font = Enum.Font.GothamBlack,
    AutoButtonColor = false, ZIndex = 4, LayoutOrder = #self.TabNames,
  }, self.Tabs)
  corner(btn, 7)
  stroke(btn, COLORS.stroke, 1, 0.52)
  self.TabButtons[name] = btn
  btn.MouseButton1Click:Connect(function() self:SetTab(name) end)

  local tab = setmetatable({ Parent = page, Inset = 4, _order = 0, Window = self, Page = page, Name = name }, { __index = Container })
  self:SetTabPosition(self.TabPosition, true)
  if not self.ActiveTab then self:SetTab(name) end
  return tab
end

function Window:SetTab(name)
  self.ActiveTab = name
  for pageName, page in pairs(self.Pages) do page.Visible = (pageName == name) end
  for tabName, btn in pairs(self.TabButtons) do
    local on = tabName == name
    btn.TextColor3 = on and COLORS.white or Color3.fromRGB(170, 170, 180)
    btn.BackgroundTransparency = on and 0.28 or 0.72
    local st = btn:FindFirstChildOfClass("UIStroke")
    if st then
      st.Transparency = on and 0.05 or 0.52
      st.Color = on and Color3.fromRGB(245, 245, 255) or COLORS.stroke
    end
    local lbl = btn:FindFirstChild("VWord")
    if lbl and lbl.Visible then lbl.TextColor3 = btn.TextColor3 end
  end
end

-- ---------- Posizione delle tab (Up / Bottom / Left / Right) ----------
local H, V = Enum.FillDirection.Horizontal, Enum.FillDirection.Vertical
local LAYOUTS = {
  Up = {
    wide = false, tabsPos = UDim2.new(0, 12, 0, 97), tabsSize = UDim2.new(1, -24, 0, 34),
    dir = H, pad = UDim.new(0, 5), vAlign = Enum.VerticalAlignment.Center,
    contentPos = UDim2.new(0, 13, 0, 138), contentSize = UDim2.new(1, -26, 1, -137), padTop = 0, padBottom = 12,
  },
  Bottom = {
    wide = false, tabsPos = UDim2.new(0, 12, 1, -46), tabsSize = UDim2.new(1, -24, 0, 34),
    dir = H, pad = UDim.new(0, 5), vAlign = Enum.VerticalAlignment.Center,
    contentPos = UDim2.new(0, 13, 0, 97), contentSize = UDim2.new(1, -26, 1, -153), padTop = 10, padBottom = 0,
  },
  Left = {
    wide = true, tabsPos = UDim2.new(0, 10, 0, 97), tabsSize = UDim2.new(0, BAR_W, 1, -109),
    dir = V, pad = UDim.new(0, 3), vAlign = Enum.VerticalAlignment.Center, rot = -90,
    contentPos = UDim2.new(0, 48, 0, 97), contentSize = UDim2.new(1, -61, 1, -96), padTop = 10, padBottom = 12,
  },
  Right = {
    wide = true, tabsPos = UDim2.new(1, -40, 0, 97), tabsSize = UDim2.new(0, BAR_W, 1, -109),
    dir = V, pad = UDim.new(0, 3), vAlign = Enum.VerticalAlignment.Center, rot = 90,
    contentPos = UDim2.new(0, 13, 0, 97), contentSize = UDim2.new(1, -61, 1, -96), padTop = 10, padBottom = 12,
  },
}
local WORD_SIZE, WORD_PAD = 15, 14
local wordLenCache = {}
local function wordLength(word)
  local n = wordLenCache[word]
  if not n then
    local ok, sz = pcall(function()
      return TextService:GetTextSize(word, WORD_SIZE, Enum.Font.GothamBlack, Vector2.new(4000, 100))
    end)
    n = (ok and sz and math.ceil(sz.X)) or (#word * WORD_SIZE * 0.62)
    wordLenCache[word] = n
  end
  return n
end

local function buildWord(btn, name, rot)
  local lbl = btn:FindFirstChild("VWord")
  if lbl and lbl:GetAttribute("Word") == name and lbl.Rotation == rot then return lbl end
  if lbl then lbl:Destroy() end
  lbl = make("TextLabel", {
    Name = "VWord", BackgroundTransparency = 1, Text = name, Font = Enum.Font.GothamBlack,
    TextSize = WORD_SIZE, TextXAlignment = Enum.TextXAlignment.Center,
    TextYAlignment = Enum.TextYAlignment.Center, TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
    TextStrokeTransparency = 0.35, TextWrapped = false,
    Size = UDim2.new(0, wordLength(name), 0, WORD_SIZE + 6), AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 0), Rotation = rot, ZIndex = 5,
  }, btn)
  lbl:SetAttribute("Word", name)
  return lbl
end

function Window:SetTabPosition(pos, silent)
  pos = validTabPosition(pos)
  local L = LAYOUTS[pos]
  self.TabPosition = pos
  self.FullSize = UDim2.new(0, L.wide and W_WIDE or W_NARROW, 0, MAIN_H)
  self.Main.Size = self.FullSize
  self.Tabs.Position = L.tabsPos
  self.Tabs.Size = L.tabsSize
  self.TabLayout.FillDirection = L.dir
  self.TabLayout.Padding = L.pad
  self.TabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
  self.TabLayout.VerticalAlignment = L.vAlign

  for name, btn in pairs(self.TabButtons) do
    local pad = btn:FindFirstChild("TabPad") or make("UIPadding", { Name = "TabPad" }, btn)
    if L.dir == V then
      btn.Text = ""
      btn.AutomaticSize = Enum.AutomaticSize.None
      pad.PaddingTop = UDim.new(0, 0)
      pad.PaddingBottom = UDim.new(0, 0)
      btn.Size = UDim2.new(1, 0, 0, wordLength(name) + WORD_PAD)
      buildWord(btn, name, L.rot or 90).Visible = true
    else
      btn.AutomaticSize = Enum.AutomaticSize.None
      local lbl = btn:FindFirstChild("VWord")
      if lbl then lbl.Visible = false end
      btn.Text = name
      btn.TextSize = 8
      btn.TextWrapped = false
      btn.TextXAlignment = Enum.TextXAlignment.Center
      btn.TextYAlignment = Enum.TextYAlignment.Center
      pad.PaddingTop = UDim.new(0, 0)
      pad.PaddingBottom = UDim.new(0, 0)
      btn.Size = UDim2.new(0, 54, 0, 34)
    end
  end
  self.Content.Position = L.contentPos
  self.Content.Size = L.contentSize
  for _, page in pairs(self.Pages) do
    local pad = page:FindFirstChild("PagePad")
    if pad then
      pad.PaddingTop = UDim.new(0, L.padTop)
      pad.PaddingBottom = UDim.new(0, L.padBottom)
    end
  end
  if self.ActiveTab then self:SetTab(self.ActiveTab) end
  if not silent and self.Ready and self.Opts.OnTabPositionChanged then self.Opts.OnTabPositionChanged(pos) end
end

-- ---------- Titolo / sfondo ----------
function Window:SetTitleStyle(idx)
  idx = math.clamp(math.floor(tonumber(idx) or 1), 1, #self.TitleStyles)
  self.TitleStyle = idx
  local st = self.TitleStyles[idx]
  local k = tonumber(st.scale) or 1
  self.TitleImage.Image = st.image
  self.TitleImage.Size = UDim2.new(0, 1000 * k, 0, 300 * k)
  self.TitleImage.Position = UDim2.new(0.5, 0, 0, 44 - 150 * k)
  if self.Ready and self.Opts.OnTitleStyleChanged then self.Opts.OnTitleStyleChanged(idx) end
end

function Window:SetBackground(indexOrNil, customAssetId)
  if customAssetId then
    self.BgCustom = tostring(customAssetId)
    self.BgIndex = 0
    self.BgImage.Image = "rbxassetid://" .. self.BgCustom
    self.MiniBg.Image = "rbxassetid://" .. self.BgCustom
    AccentGrey = true
  else
    local i = math.floor(tonumber(indexOrNil) or 1)
    if not self.Backgrounds[i] then i = 1 end
    self.BgCustom = nil
    self.BgIndex = i
    self.BgImage.Image = "rbxassetid://" .. self.Backgrounds[i]
    self.MiniBg.Image = "rbxassetid://" .. self.Backgrounds[i]
    AccentGrey = not (i == 1 or i == 2)
  end
  self.BgImage.Visible = true
  pcall(applyAccent)
  if self.BgButtonsUpdate then self.BgButtonsUpdate() end
  if self.Ready and self.Opts.OnBackgroundChanged then self.Opts.OnBackgroundChanged(self.BgIndex, self.BgCustom) end
end

-- riga "Title Style" con frecce ◀ ▶ e anteprima del logo
function Container:AddTitleStyle()
  local win = self.Window
  local row = baseRow(self.Parent, "Title Style", self:_next(), self.Inset)
  row.Size = UDim2.new(1, -(self.Inset or 4), 0, 42)
  local lbl = row:FindFirstChild("Label")
  if lbl then lbl.Size = UDim2.new(1, -162, 1, 0) end
  local N = #win.TitleStyles

  local function arrowBtn(text, x)
    local b = make("TextButton", {
      BackgroundColor3 = Color3.fromRGB(8, 8, 12), BackgroundTransparency = 0.1, BorderSizePixel = 0,
      Text = text, TextColor3 = Color3.fromRGB(245, 245, 255), TextSize = 12,
      Font = Enum.Font.GothamBlack, AutoButtonColor = false, Size = UDim2.new(0, 24, 0, 24),
      Position = UDim2.new(1, x, 0.5, -12), ZIndex = 6,
    }, row)
    corner(b, 7)
    stroke(b, COLORS.strokeSoft, 1, 0.5)
    return b
  end
  local prev = arrowBtn("\u{25C0}", -146)
  local box = make("Frame", {
    Name = "TitleStylePreview", BackgroundTransparency = 1, BorderSizePixel = 0,
    Size = UDim2.new(0, 82, 0, 36), Position = UDim2.new(1, -118, 0.5, -18),
    ClipsDescendants = true, ZIndex = 6,
  }, row)
  local img = make("ImageLabel", {
    Name = "Img", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(1, 0, 1, 0),
    ScaleType = Enum.ScaleType.Fit, ZIndex = 7,
  }, box)
  local nxt = arrowBtn("\u{25B6}", -36)

  local function refresh()
    local st = win.TitleStyles[win.TitleStyle]
    if st then
      img.Image = st.image
      local k = tonumber(st.prev) or 1
      img.Size = UDim2.new(k, 0, k, 0)
    end
  end
  local function step(d)
    local idx = ((win.TitleStyle - 1 + d) % N) + 1
    win:SetTitleStyle(idx)
    refresh()
  end
  prev.MouseButton1Click:Connect(function() step(-1) end)
  nxt.MouseButton1Click:Connect(function() step(1) end)
  refresh()
  return { Row = row, Refresh = refresh }
end

-- riga con le miniature dello sfondo (58x40 ciascuna)
function Container:AddBackgroundPicker()
  local win = self.Window
  local bgRow = make("Frame", {
    Name = "Background Image Picker", BackgroundColor3 = COLORS.row, BackgroundTransparency = 0.3,
    Size = UDim2.new(1, -(self.Inset or 4), 0, 58), BorderSizePixel = 0,
    LayoutOrder = self:_next(), ZIndex = 4,
  }, self.Parent)
  corner(bgRow, 9)
  stroke(bgRow, COLORS.strokeSoft, 1.15, 0.38)

  local buttons = {}
  local function update()
    for index, b in pairs(buttons) do
      local selected = (index == win.BgIndex) and (win.BgCustom == nil)
      b.BackgroundTransparency = selected and 0.12 or 0.42
      local st = b:FindFirstChildOfClass("UIStroke")
      if st then
        st.Color = selected and Color3.fromRGB(245, 245, 255) or COLORS.strokeSoft
        st.Transparency = selected and 0.12 or 0.55
        st.Thickness = selected and 1.15 or 1
      end
    end
  end
  win.BgButtonsUpdate = update

  for i, id in ipairs(win.Backgrounds) do
    local holder = make("Frame", {
      Name = "Image " .. i, BackgroundColor3 = Color3.fromRGB(5, 5, 8), BackgroundTransparency = 0.35,
      BorderSizePixel = 0, Size = UDim2.new(0, 58, 0, 40),
      Position = UDim2.new(0, 16 + 68 * (i - 1), 0.5, -20), ZIndex = 6, ClipsDescendants = true,
    }, bgRow)
    corner(holder, 8)
    stroke(holder, COLORS.strokeSoft, 1, 0.45)
    local pv = make("ImageLabel", {
      Name = "Preview", BackgroundTransparency = 1, Image = "rbxassetid://" .. id,
      ScaleType = Enum.ScaleType.Crop, Size = UDim2.new(1, 0, 1, 0), ZIndex = 6,
    }, holder)
    corner(pv, 8)
    local click = make("TextButton", {
      Name = "Click", BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
      Size = UDim2.new(1, 0, 1, 0), ZIndex = 7,
    }, holder)
    buttons[i] = holder
    click.MouseButton1Click:Connect(function() win:SetBackground(i) end)
  end
  update()
  return { Row = bgRow, Update = update }
end

-- ---------- Apri / Chiudi con animazione dal bordo ----------
function Window:_vp()
  local cam = workspace.CurrentCamera
  local vp = (cam and cam.ViewportSize) or Vector2.new(1920, 1080)
  if vp.X < 1 or vp.Y < 1 then vp = Vector2.new(1920, 1080) end
  return vp
end

function Window:_edgeFor(pos)
  local vp = self:_vp()
  local cx = pos.X.Scale * vp.X + pos.X.Offset
  local cy = pos.Y.Scale * vp.Y + pos.Y.Offset
  local dLeft, dTop = cx / vp.X, cy / vp.Y
  local dRight, dBottom = 1 - dLeft, 1 - dTop
  local best, dir = dLeft, "Left"
  if dRight < best then best, dir = dRight, "Right" end
  if dTop < best then best, dir = dTop, "Top" end
  if dBottom < best then best, dir = dBottom, "Bottom" end
  return dir
end

function Window:_offscreen(pos, dir)
  local vp = self:_vp()
  local sz = self.Main.AbsoluteSize
  local sw = (sz.X > 1) and sz.X or 324
  local sh = (sz.Y > 1) and sz.Y or 576
  local cx = pos.X.Scale * vp.X + pos.X.Offset
  local cy = pos.Y.Scale * vp.Y + pos.Y.Offset
  local dx, dy = 0, 0
  if dir == "Left" then dx = -(cx + sw * 0.8)
  elseif dir == "Right" then dx = (vp.X - cx) + sw * 0.8
  elseif dir == "Top" then dy = -(cy + sh * 0.8)
  else dy = (vp.Y - cy) + sh * 0.8 end
  return UDim2.new(pos.X.Scale, pos.X.Offset + dx, pos.Y.Scale, pos.Y.Offset + dy)
end

function Window:_rest()
  local p = self.RestPos or self.Main.Position
  local vp = self:_vp()
  local sz = self.Main.AbsoluteSize
  local sw = (sz.X > 1) and sz.X or 324
  local sh = (sz.Y > 1) and sz.Y or 576
  local cx = p.X.Scale * vp.X + p.X.Offset
  local cy = p.Y.Scale * vp.Y + p.Y.Offset
  local ncx = math.clamp(cx, sw * 0.25, math.max(vp.X - sw * 0.25, sw * 0.25))
  local ncy = math.clamp(cy, sh * 0.15, math.max(vp.Y - sh * 0.15, sh * 0.15))
  if math.abs(ncx - cx) > 0.5 or math.abs(ncy - cy) > 0.5 then
    p = UDim2.new(p.X.Scale, p.X.Offset + (ncx - cx), p.Y.Scale, p.Y.Offset + (ncy - cy))
    self.RestPos = p
  end
  return p
end

function Window:_miniPop(show)
  local mini = self.MiniFrame
  local full = UDim2.new(0, 130, 0, 35)
  if show then
    mini.Size = UDim2.new(0, 0, 0, 0)
    mini.Visible = true
    TweenService:Create(mini, TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = full }):Play()
  else
    TweenService:Create(mini, TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.In), { Size = UDim2.new(0, 0, 0, 0) }):Play()
    task.delay(0.17, function()
      mini.Visible = false
      mini.Size = full
    end)
  end
end

function Window:Close(showMini)
  self.Minimized = true
  local Main = self.Main
  if not Main.Visible then
    if showMini then self:_miniPop(true) end
    return
  end
  self.AnimToken += 1
  local token = self.AnimToken
  self.Animating = true
  local restPos = self:_rest()
  local restSize = self.FullSize
  local dir = self:_edgeFor(restPos)
  local offPos = self:_offscreen(restPos, dir)
  TweenService:Create(Main, TweenInfo.new(0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Position = offPos }):Play()
  if showMini then
    task.delay(0.2, function()
      if token ~= self.AnimToken then return end
      self:_miniPop(true)
    end)
  end
  task.delay(0.4, function()
    if token ~= self.AnimToken then return end
    Main.Visible = false
    Main.Rotation = 0
    Main.Size = restSize
    Main.Position = restPos
    self.Animating = false
  end)
end

function Window:Open()
  self.Minimized = false
  self:IdleWake()
  self.AnimToken += 1
  local token = self.AnimToken
  self:_miniPop(false)
  local Main = self.Main
  local restPos = self:_rest()
  local restSize = self.FullSize
  local dir = self:_edgeFor(restPos)
  self.Animating = true
  Main.Size = restSize
  Main.Rotation = 0
  Main.Position = self:_offscreen(restPos, dir)
  Main.Visible = true
  TweenService:Create(Main, TweenInfo.new(0.52, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = restPos }):Play()
  task.delay(0.6, function()
    if token ~= self.AnimToken then return end
    Main.Rotation = 0
    Main.Size = restSize
    Main.Position = restPos
    self.Animating = false
  end)
end

function Window:Toggle()
  if self.Main.Visible and not self.Minimized then self:Close(true) else self:Open() end
end

-- ---------- Idle fade (CanvasGroup, 5s -> 0.7) ----------
local function idleStays(ch)
  if ch.Name == "CustomBackground" then return true end
  return ch:IsA("UICorner") or ch:IsA("UIStroke") or ch:IsA("UIScale") or ch:IsA("UIPadding")
    or ch:IsA("UIListLayout") or ch:IsA("UIGradient") or ch:IsA("UIAspectRatioConstraint")
    or ch:IsA("UISizeConstraint")
end

function Window:_idleGroup()
  local S = self.Idle
  if S.group and S.group.Parent then return S.group end
  local ok, g = pcall(function() return Instance.new("CanvasGroup") end)
  if not ok or not g then return nil end
  g.Name = "AmbitiousFadeGroup"
  g.BackgroundTransparency = 1
  g.BorderSizePixel = 0
  g.Size = UDim2.new(1, 0, 1, 0)
  g.Position = UDim2.new(0, 0, 0, 0)
  g.ZIndex = 2
  g.GroupTransparency = 0
  g.Active = false
  g.Parent = self.Main
  for _, ch in ipairs(self.Main:GetChildren()) do
    if ch ~= g and not idleStays(ch) then ch.Parent = g end
  end
  self.Main.ChildAdded:Connect(function(ch)
    if ch == g or idleStays(ch) then return end
    task.defer(function() if ch.Parent == self.Main then ch.Parent = g end end)
  end)
  S.group = g
  return g
end

function Window:_idleSet(fade)
  local S = self.Idle
  local g = self:_idleGroup()
  if not g then return end
  S.faded = fade and true or false
  TweenService:Create(g, TweenInfo.new(fade and S.fadeOut or S.fadeIn, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    { GroupTransparency = fade and S.value or 0 }):Play()
end

function Window:IdleWake()
  local S = self.Idle
  S.last = os.clock()
  if S.faded then self:_idleSet(false) end
end

function Window:_idleStart()
  local S = self.Idle
  if S.started or self.Opts.IdleFade == false then return end
  S.started = true
  local wake = function() self:IdleWake() end
  self.Main.InputBegan:Connect(wake)
  self.Main.InputChanged:Connect(wake)
  self.Main.MouseEnter:Connect(wake)
  table.insert(self.Conns, UserInputService.InputBegan:Connect(function(input)
    local t = input.UserInputType
    if t == Enum.UserInputType.Gamepad1 or t == Enum.UserInputType.Gamepad2
      or t == Enum.UserInputType.Gamepad3 or t == Enum.UserInputType.Gamepad4 then
      self:IdleWake()
    end
  end))
  task.spawn(function()
    while self.Gui and self.Gui.Parent do
      task.wait(0.25)
      if self.Main.Visible and not self.Animating then
        if not S.faded and (os.clock() - S.last) >= S.delay then self:_idleSet(true) end
      elseif S.faded then
        self:_idleSet(false)
        S.last = os.clock()
      end
    end
  end)
end

function Window:SetScale(v)
  local sc = self.Main:FindFirstChild("AmbitiousMainScale") or Instance.new("UIScale")
  sc.Name = "AmbitiousMainScale"
  sc.Scale = v
  sc.Parent = self.Main
end

function Window:Destroy()
  for _, c in ipairs(self.Conns) do pcall(function() c:Disconnect() end) end
  if self.Gui then self.Gui:Destroy() end
end

-- ============================================================
-- Mobile buttons (bottoni fluttuanti trascinabili, testo "galattico")
-- ============================================================
function Library:CreateMobileButtons(opts)
  opts = opts or {}
  local mgr = { Buttons = {}, Scale = opts.Scale or 0.75, HideAll = false, HideList = {} }
  local parent = opts.Parent or getHubParent()
  local old = parent:FindFirstChild(opts.Name or "AmbitiousHubMobileButtons")
  if old then old:Destroy() end
  local gui = make("ScreenGui", {
    Name = opts.Name or "AmbitiousHubMobileButtons", ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 1000,
  }, parent)
  mgr.Gui = gui

  local function galactic()
    return ColorSequence.new({
      ColorSequenceKeypoint.new(0.00, Color3.fromRGB(220, 100, 255)),
      ColorSequenceKeypoint.new(0.50, Color3.fromRGB(120, 60, 220)),
      ColorSequenceKeypoint.new(1.00, Color3.fromRGB(40, 20, 150)),
    })
  end

  -- key, label ("DROP\nBR"), defaultPos (UDim2), onPress(), getState() -> bool
  function mgr:Add(key, label, pos, onPress, getState)
    local holder = make("Frame", {
      Name = "MBH_" .. key, Size = UDim2.new(0, 78, 0, 58), Position = pos,
      BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1000, Active = true,
    }, gui)
    local btn = make("TextButton", {
      Name = "MB_" .. key, Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(0, 0, 0, 0),
      BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0, BorderSizePixel = 0,
      BorderColor3 = Color3.fromRGB(0, 0, 0), BorderMode = Enum.BorderMode.Inset,
      Text = label, TextColor3 = Color3.fromRGB(255, 255, 255), Font = Enum.Font.GothamBlack,
      TextSize = 10, TextWrapped = true, AutoButtonColor = false, ZIndex = 1002, Active = true,
    }, holder)
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
    local txtGrad = make("UIGradient", {
      Name = "_AmbitiousShimmerGradient", Rotation = 0, Transparency = NumberSequence.new(0), Color = galactic(),
    }, btn)
    local bgGrad = make("UIGradient", {
      Name = "BgGradient", Rotation = 0, Transparency = NumberSequence.new(0), Color = galactic(), Enabled = false,
    }, btn)
    local glow = make("Frame", {
      Name = "Glow", Size = UDim2.new(1, 4, 1, 4), Position = UDim2.new(0, -2, 0, -2),
      BackgroundColor3 = Color3.fromRGB(180, 50, 255), BackgroundTransparency = 0.9,
      BorderSizePixel = 0, ZIndex = 1000,
    }, holder)
    Instance.new("UICorner", glow).CornerRadius = UDim.new(0, 13)
    local sc = make("UIScale", { Name = "MobileButtonScale", Scale = mgr.Scale }, holder)

    local function updateButton(state)
      if state then
        btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        btn.BackgroundTransparency = 0
        btn.TextColor3 = Color3.fromRGB(0, 0, 0)
        txtGrad.Enabled = false
        bgGrad.Enabled = true
        glow.BackgroundTransparency = 0.3
      else
        btn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        btn.BackgroundTransparency = 0
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        txtGrad.Enabled = true
        bgGrad.Enabled = false
        glow.BackgroundTransparency = 0.9
      end
    end

    local pressing, dragging, pressPos, holderStart = false, false, nil, nil
    btn.InputBegan:Connect(function(i)
      if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        pressing, dragging, pressPos, holderStart = true, false, i.Position, holder.Position
        updateButton(true)
      end
    end)
    btn.InputEnded:Connect(function(i)
      if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        if pressing and not dragging and onPress then pcall(onPress, btn) end
        if dragging and opts.OnMoved then opts.OnMoved(key, holder.Position) end
        pressing, dragging = false, false
        task.delay(0.02, function()
          if btn and btn.Parent then updateButton(getState and getState() or false) end
        end)
      end
    end)
    UserInputService.InputChanged:Connect(function(i)
      if (opts.IsLocked and opts.IsLocked()) or not pressing then return end
      if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
      local d = i.Position - pressPos
      if not dragging and (math.abs(d.X) > 6 or math.abs(d.Y) > 6) then dragging = true end
      if dragging then
        holder.Position = UDim2.new(holderStart.X.Scale, holderStart.X.Offset + d.X, holderStart.Y.Scale, holderStart.Y.Offset + d.Y)
      end
    end)

    local entry = { holder = holder, btn = btn, scale = sc, setActive = updateButton, default = pos }
    mgr.Buttons[key] = entry
    updateButton(getState and getState() or false)
    return entry
  end

  function mgr:SetScale(v)
    mgr.Scale = math.clamp(tonumber(v) or 0.75, 0.30, 1.35)
    for _, e in pairs(mgr.Buttons) do e.scale.Scale = mgr.Scale end
  end

  function mgr:Hide(hide)
    mgr.HideAll = hide and true or false
    for key, e in pairs(mgr.Buttons) do
      local included = mgr.HideList[key] ~= false
      e.holder.Visible = not (mgr.HideAll and included)
    end
  end

  function mgr:Reset()
    mgr:SetScale(0.75)
    mgr.HideList = {}
    mgr:Hide(false)
    for _, e in pairs(mgr.Buttons) do
      e.holder.Position = e.default
      e.holder.Size = UDim2.new(0, 78, 0, 58)
    end
  end

  function mgr:Destroy() gui:Destroy() end
  return mgr
end

Library.Colors = COLORS
return Library
