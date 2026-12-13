--[[
    ViciousUI Library  v1.0.0
    Extracted from vicious_vs_lua.txt  (black / glass "7UP-style" hub)

    Quick start
    ───────────
        local Library = loadstring(readfile("ViciousUI.lua"))()

        local Window = Library:CreateWindow({
            Title = "VICIOUS  ·  DUELS",
            Badge = "V",
            Theme = "Default",     -- Default / Purple / Blue / Red / Pink / Yellow / Grey / Forest / Cyan / Orange
            Style = "Basic",       -- Basic | Glossy
            TabLayout = "Left",    -- Left | Top | Bottom | None
        })

        local Tab = Window:AddTab("SPEED")
        Tab:AddSection("MOVEMENT")
        Tab:AddToggle({ Name = "Speed", Default = false, Callback = function(v) end })
        Tab:AddNumber({ Name = "Normal Speed", Default = 60, Min = 1, Max = 200, Callback = function(v) end })
        Tab:AddButton({ Name = "Reset", Callback = function() end })
        Tab:AddChoice({ Name = "Method", Options = {"A","B"}, Default = 1, Callback = function(v) end })
        Tab:AddKeybind({ Name = "Toggle", Default = Enum.KeyCode.F, Callback = function() end })

    See ViciousUI_Example.lua for every component.
]]

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UIS              = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local player           = Players.LocalPlayer

local Library = {}
Library.__index = Library
Library.Version = "1.0.0"
Library.Style   = "Basic"
Library.Windows = {}

-- ════════════════════════════════════════════════════════════════
--  DATA
-- ════════════════════════════════════════════════════════════════
Library.Themes = {
    Default  = { Accent=Color3.fromRGB(255,255,255), AccentDim=Color3.fromRGB(180,180,190) },
    Purple   = { Accent=Color3.fromRGB(207,159,255), AccentDim=Color3.fromRGB(160,120,210) },
    Blue     = { Accent=Color3.fromRGB(58,128,245),  AccentDim=Color3.fromRGB(40,90,180)   },
    Red      = { Accent=Color3.fromRGB(232,52,68),   AccentDim=Color3.fromRGB(180,40,50)   },
    Pink     = { Accent=Color3.fromRGB(255,105,180), AccentDim=Color3.fromRGB(200,80,140)  },
    Yellow   = { Accent=Color3.fromRGB(255,214,0),   AccentDim=Color3.fromRGB(200,170,0)   },
    Grey     = { Accent=Color3.fromRGB(180,180,185), AccentDim=Color3.fromRGB(120,120,125) },
    Forest   = { Accent=Color3.fromRGB(46,200,120),  AccentDim=Color3.fromRGB(30,140,80)   },
    Cyan     = { Accent=Color3.fromRGB(0,220,255),   AccentDim=Color3.fromRGB(0,160,190)   },
    Orange   = { Accent=Color3.fromRGB(255,140,40),  AccentDim=Color3.fromRGB(200,100,30)  },
}

Library.Backgrounds = {
    { Name = "Default", Asset = "rbxassetid://130534646159433" },
    { Name = "BG 1",    Asset = "rbxassetid://119939437499528" },
    { Name = "BG 2",    Asset = "rbxassetid://118297761473655" },
    { Name = "BG 3",    Asset = "rbxassetid://101225172877643" },
    { Name = "BG 4",    Asset = "rbxassetid://17753412104"     },
}

local TWEEN_FAST = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local WHITE = Color3.fromRGB(255, 255, 255)

-- ════════════════════════════════════════════════════════════════
--  THEME ENGINE  (every "black" slot is derived from the accent)
-- ════════════════════════════════════════════════════════════════
local T = {}                 -- live colours, mutated in place
Library.Colors = T
local themeBinds = {}

local function darkFromAccent(accent, amount)
    amount = math.clamp(tonumber(amount) or 0.12, 0, 1)
    return Color3.new(
        math.clamp(accent.R * amount, 0, 1),
        math.clamp(accent.G * amount, 0, 1),
        math.clamp(accent.B * amount, 0, 1)
    )
end

local function computeTheme(name)
    if not Library.Themes[name] then name = "Default" end
    local t = Library.Themes[name]
    local accent = t.Accent
    local dim = t.AccentDim or accent:Lerp(Color3.new(0, 0, 0), 0.35)
    return {
        Name        = name,
        Accent      = accent,
        AccentDim   = dim,
        Bg          = darkFromAccent(accent, 0.10),
        Row         = darkFromAccent(accent, 0.18),
        Btn         = darkFromAccent(accent, 0.22),
        ToggleOff   = darkFromAccent(accent, 0.28),
        ToggleKnob  = Color3.fromRGB(200, 200, 210),
        KnobOn      = WHITE,
        TextPrimary = WHITE,
        TextWhite   = WHITE,
        TextDim     = dim:Lerp(Color3.fromRGB(200, 200, 210), 0.4),
        TextSection = accent,
        CardStroke  = dim,
        GradTop     = darkFromAccent(accent, 0.26),
        GradBot     = darkFromAccent(accent, 0.08),
    }
end

local function loadThemeColors(name)
    local c = computeTheme(name)
    for k in pairs(T) do T[k] = nil end
    for k, v in pairs(c) do T[k] = v end
end
loadThemeColors("Default")

-- run `fn` now and again every time the theme changes (while `inst` lives)
local function bind(inst, fn)
    pcall(fn)
    table.insert(themeBinds, { inst, fn })
end

local function refreshBinds()
    for i = #themeBinds, 1, -1 do
        local b = themeBinds[i]
        if b[1] and b[1].Parent then
            pcall(b[2])
        else
            table.remove(themeBinds, i)
        end
    end
end

-- ════════════════════════════════════════════════════════════════
--  SHINY TEXT  (moving highlight gradient on labels)
-- ════════════════════════════════════════════════════════════════
Library._shinyEntries = {}
Library._shinyLabels  = {}

function Library:_ensureShinyMaster()
    if self._shinyMasterConn then return end
    self._shinyMasterConn = RunService.Heartbeat:Connect(function()
        local now = tick()
        local entries = self._shinyEntries
        for label, e in pairs(entries) do
            if not label or not label.Parent or not e.grad or not e.grad.Parent then
                entries[label] = nil
            else
                local phase = ((now - e.t0) * e.spd) % 2
                e.grad.Offset = Vector2.new(phase - 1, 0)
            end
        end
    end)
end

function Library:ApplyShinyText(label, speed, bright)
    if not label then return end
    local existing = label:FindFirstChild("ShinyGrad")
    if existing then existing:Destroy() end
    self._shinyLabels[label] = { speed = speed or 0.55, bright = bright and true or false }

    local accent = T.Accent
    local function darken(c, f) return Color3.new(c.R * f, c.G * f, c.B * f) end
    local function lighten(c, f)
        return Color3.new(
            math.min(1, c.R + (1 - c.R) * f),
            math.min(1, c.G + (1 - c.G) * f),
            math.min(1, c.B + (1 - c.B) * f)
        )
    end
    local dark, mid, soft
    if bright then
        dark = lighten(accent, 0.35)
        mid  = lighten(accent, 0.55)
        soft = lighten(accent, 0.75)
    else
        dark = darken(accent, 0.22)
        mid  = darken(accent, 0.55)
        soft = Color3.new(
            math.min(1, accent.R * 0.85 + 0.15),
            math.min(1, accent.G * 0.85 + 0.15),
            math.min(1, accent.B * 0.85 + 0.15)
        )
    end

    label.TextColor3 = WHITE
    local grad = Instance.new("UIGradient")
    grad.Name = "ShinyGrad"
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, dark),
        ColorSequenceKeypoint.new(0.28, mid),
        ColorSequenceKeypoint.new(0.42, soft),
        ColorSequenceKeypoint.new(0.50, WHITE),
        ColorSequenceKeypoint.new(0.58, soft),
        ColorSequenceKeypoint.new(0.72, mid),
        ColorSequenceKeypoint.new(1.00, dark),
    })
    grad.Rotation = 12
    grad.Offset = Vector2.new(-1, 0)
    grad.Parent = label

    self._shinyEntries[label] = { grad = grad, spd = tonumber(speed) or 0.55, t0 = tick() }
    self:_ensureShinyMaster()
    return grad
end

function Library:RefreshShinyText()
    for label, info in pairs(self._shinyLabels) do
        if label and label.Parent then
            pcall(function() self:ApplyShinyText(label, info.speed, info.bright) end)
        else
            self._shinyLabels[label] = nil
            self._shinyEntries[label] = nil
        end
    end
end

-- ════════════════════════════════════════════════════════════════
--  LOW-LEVEL STYLE HELPERS  (1:1 with the original ui* helpers)
-- ════════════════════════════════════════════════════════════════
local function corner(inst, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 12)
    c.Parent = inst
    return c
end

local function cardStyle(f)
    f:SetAttribute("ViciousCard", true)
    corner(f, 12)
    local s = Instance.new("UIStroke")
    s.Name = "CardStroke"; s.Thickness = 1; s.Color = T.CardStroke; s.Transparency = 0.45
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = f
    local g = Instance.new("UIGradient")
    g.Name = "CardGrad"
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, T.GradTop),
        ColorSequenceKeypoint.new(1, T.GradBot),
    })
    g.Rotation = 45
    g.Parent = f
    if Library.Style == "Glossy" then
        g.Enabled = false
        f.BackgroundTransparency = 0.62
        s.Transparency = 0.35
        s.Color = T.Accent
    end
    bind(f, function()
        if Library.Style ~= "Basic" then return end
        g.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, T.GradTop),
            ColorSequenceKeypoint.new(1, T.GradBot),
        })
        s.Color = T.CardStroke
        f.BackgroundColor3 = T.Row
    end)
end

local function smallBtn(p)
    local b = Instance.new("TextButton")
    b.Position = p.Pos or UDim2.new(0, 0, 0, 0)
    b.Size = p.Size or UDim2.new(0, 40, 0, 23)
    b.BackgroundColor3 = T.Btn
    b.BorderSizePixel = 0
    b.Text = p.Text or ""
    b.TextColor3 = p.Col or T.TextDim
    b.TextSize = p.TS or 11
    b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = false
    b.ZIndex = p.Z or 1
    b.Parent = p.Parent
    corner(b, 12)
    bind(b, function() b.BackgroundColor3 = T.Btn end)
    return b
end

local function accentBar(parent, on)
    local b = Instance.new("Frame")
    b.Position = UDim2.new(0, 0, 0.5, -11)
    b.Size = UDim2.new(0, 3, 0, 22)
    b.BackgroundColor3 = on and T.Accent or T.TextWhite
    b.BackgroundTransparency = on and 0 or 1
    b.BorderSizePixel = 0
    b.Parent = parent
    corner(b, 12)
    return b
end

local function autoCanvas(scroll)
    local lay = scroll:FindFirstChildOfClass("UIListLayout")
    if not lay then return end
    local pad = scroll:FindFirstChildOfClass("UIPadding")
    local function upd()
        local padBottom = (pad and pad.PaddingBottom.Offset or 0)
        local padTop = (pad and pad.PaddingTop.Offset or 0)
        local h = lay.AbsoluteContentSize.Y + padBottom + padTop + 24
        scroll.CanvasSize = UDim2.new(0, 0, 0, math.max(h, 1))
    end
    lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(upd)
    task.defer(upd)
    task.delay(0.15, upd)
    task.delay(0.5, upd)
end

local function makeLabel(parent, text, pos, size, textSize, font, color, align)
    local l = Instance.new("TextLabel")
    l.Position = pos; l.Size = size
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = color
    l.TextSize = textSize
    l.Font = font
    l.TextXAlignment = align or Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

local function baseRow(parent, height, transparency)
    local r = Instance.new("Frame")
    r.ClipsDescendants = true
    r.Size = UDim2.new(1, 0, 0, height)
    r.BackgroundColor3 = T.Row
    r.BackgroundTransparency = transparency or 0.1
    r.BorderSizePixel = 0
    r.Parent = parent
    cardStyle(r)
    return r
end

local function clampPos(win, p) return p end -- (reserved)

Library._internal = {
    T = T, bind = bind, refreshBinds = refreshBinds, corner = corner, cardStyle = cardStyle,
    smallBtn = smallBtn, accentBar = accentBar, autoCanvas = autoCanvas, makeLabel = makeLabel,
    baseRow = baseRow, loadThemeColors = loadThemeColors, WHITE = WHITE, TWEEN_FAST = TWEEN_FAST,
}

-- ════════════════════════════════════════════════════════════════
--  TAB COMPONENTS
-- ════════════════════════════════════════════════════════════════
local I = Library._internal
local bind, corner, cardStyle, smallBtn, accentBar, makeLabel, baseRow =
    I.bind, I.corner, I.cardStyle, I.smallBtn, I.accentBar, I.makeLabel, I.baseRow

local Tab = {}
Tab.__index = Tab
Library.Tab = Tab

local function tintedImageColor()
    local a = T.Accent
    return Color3.new(
        math.clamp(0.55 + a.R * 0.45, 0, 1),
        math.clamp(0.55 + a.G * 0.45, 0, 1),
        math.clamp(0.55 + a.B * 0.45, 0, 1)
    )
end
Library._tintedImageColor = tintedImageColor

local function flag(win, o, obj)
    if o and o.Flag then win.Flags[o.Flag] = obj end
end

-- ── Section header ──────────────────────────────────────────────
function Tab:AddSection(text)
    local r = Instance.new("Frame")
    r.Size = UDim2.new(1, 0, 0, 24)
    r.BackgroundTransparency = 1
    r.Parent = self.Page
    local b = Instance.new("Frame")
    b.Position = UDim2.new(0, 0, 0.5, -6)
    b.Size = UDim2.new(0, 3, 0, 13)
    b.BorderSizePixel = 0
    b.Parent = r
    corner(b, 12)
    local l = makeLabel(r, text, UDim2.new(0, 12, 0, 0), UDim2.new(1, -12, 1, 0), 11,
        Enum.Font.GothamBold, T.TextSection)
    bind(r, function()
        b.BackgroundColor3 = T.Accent
        l.TextColor3 = T.TextSection
    end)
    return { Frame = r, SetText = function(_, t) l.Text = t end }
end

-- ── Toggle ──────────────────────────────────────────────────────
function Tab:AddToggle(o)
    o = o or {}
    local win = self.Window
    local state = o.Default == true
    local r = baseRow(self.Page, 46)
    local bar = accentBar(r, state)
    local l = makeLabel(r, o.Name or "Toggle", UDim2.new(0, 14, 0, 0), UDim2.new(1, -74, 1, 0), 14,
        Enum.Font.GothamMedium, T.TextPrimary)

    local tb = Instance.new("TextButton")
    tb.Position = UDim2.new(1, -54, 0.5, -11)
    tb.Size = UDim2.new(0, 44, 0, 22)
    tb.BackgroundColor3 = state and T.Accent or T.ToggleOff
    tb.BorderSizePixel = 0
    tb.Text = ""
    tb.AutoButtonColor = false
    tb.Parent = r
    corner(tb, 12)
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.BorderSizePixel = 0
    knob.Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = state and T.KnobOn or T.ToggleKnob
    knob.Parent = tb
    corner(knob, 12)

    local function visual(v)
        state = v
        TweenService:Create(tb, I.TWEEN_FAST, { BackgroundColor3 = v and T.Accent or T.ToggleOff }):Play()
        TweenService:Create(knob, I.TWEEN_FAST, {
            Position = v and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
            BackgroundColor3 = v and T.KnobOn or T.ToggleKnob,
        }):Play()
        TweenService:Create(bar, I.TWEEN_FAST, { BackgroundTransparency = v and 0 or 1 }):Play()
        bar.BackgroundColor3 = T.Accent
    end

    bind(r, function()
        bar.BackgroundColor3 = T.Accent
        tb.BackgroundColor3 = state and T.Accent or T.ToggleOff
        knob.BackgroundColor3 = state and T.KnobOn or T.ToggleKnob
        l.TextColor3 = T.TextPrimary
    end)

    local obj = { Frame = r }
    tb.MouseButton1Click:Connect(function()
        visual(not state)
        if o.Callback then o.Callback(state) end
        win:_save()
    end)
    function obj:Set(v, silent)
        visual(v and true or false)
        if not silent and o.Callback then o.Callback(state) end
    end
    function obj:Get() return state end
    flag(win, o, obj)
    return obj
end

-- ── Button (action row) ─────────────────────────────────────────
function Tab:AddButton(o)
    o = o or {}
    local r = baseRow(self.Page, 42)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = o.Name or "Button"
    btn.TextColor3 = T.TextPrimary
    btn.TextSize = 14
    btn.Font = Enum.Font.GothamBold
    btn.Parent = r
    local bar = accentBar(r, false)
    bind(r, function() btn.TextColor3 = T.TextPrimary end)

    btn.MouseButton1Click:Connect(function()
        bar.BackgroundColor3 = T.Accent
        TweenService:Create(bar, I.TWEEN_FAST, { BackgroundTransparency = 0 }):Play()
        task.delay(0.3, function()
            TweenService:Create(bar, I.TWEEN_FAST, { BackgroundTransparency = 1 }):Play()
        end)
        if o.Callback then o.Callback() end
    end)
    local obj = { Frame = r, Button = btn }
    function obj:SetText(t) btn.Text = t end
    return obj
end

-- ── Text input row ──────────────────────────────────────────────
local function inputRow(parent, label, def)
    local r = baseRow(parent, 44)
    local l = makeLabel(r, label, UDim2.new(0, 13, 0, 0), UDim2.new(1, -84, 1, 0), 13,
        Enum.Font.GothamMedium, T.TextPrimary)
    local bx = Instance.new("TextBox")
    bx.Position = UDim2.new(1, -66, 0.5, -12)
    bx.Size = UDim2.new(0, 56, 0, 25)
    bx.BackgroundColor3 = T.Btn
    bx.BorderSizePixel = 0
    bx.Text = tostring(def)
    bx.TextColor3 = T.Accent
    bx.TextSize = 13
    bx.Font = Enum.Font.GothamBold
    bx.ClearTextOnFocus = false
    bx.Parent = r
    corner(bx, 12)
    bind(r, function()
        l.TextColor3 = T.TextPrimary
        bx.BackgroundColor3 = T.Btn
        bx.TextColor3 = T.Accent
    end)
    return r, bx
end

function Tab:AddInput(o)
    o = o or {}
    local win = self.Window
    local r, bx = inputRow(self.Page, o.Name or "Input", o.Default or "")
    bx.FocusLost:Connect(function(enter)
        if o.Callback then o.Callback(bx.Text, enter) end
        win:_save()
    end)
    local obj = { Frame = r, Box = bx }
    function obj:Set(v) bx.Text = tostring(v) end
    function obj:Get() return bx.Text end
    flag(win, o, obj)
    return obj
end

-- ── Number row (validated TextBox) ──────────────────────────────
function Tab:AddNumber(o)
    o = o or {}
    local win = self.Window
    local minV, maxV = o.Min or -math.huge, o.Max or math.huge
    local current = o.Default or 0
    local r, bx = inputRow(self.Page, o.Name or "Number", current)
    bx.FocusLost:Connect(function()
        local n = tonumber(bx.Text)
        if n and n >= minV and n <= maxV then
            current = n
            if o.Callback then o.Callback(n) end
            win:_save()
        else
            bx.Text = tostring(current)
        end
    end)
    local obj = { Frame = r, Box = bx }
    function obj:Set(v, silent)
        v = tonumber(v)
        if v and v >= minV and v <= maxV then
            current = v
            bx.Text = tostring(v)
            if not silent and o.Callback then o.Callback(v) end
        end
    end
    function obj:Get() return current end
    flag(win, o, obj)
    return obj
end

-- ── Choice row  ( <  value  > ) ─────────────────────────────────
function Tab:AddChoice(o)
    o = o or {}
    local win = self.Window
    local options = o.Options or {}
    local idx = o.Default or 1
    if type(idx) == "string" then
        for i, v in ipairs(options) do if v == idx then idx = i break end end
        if type(idx) ~= "number" then idx = 1 end
    end

    local r = baseRow(self.Page, 44)
    local l = makeLabel(r, o.Name or "Choice", UDim2.new(0, 13, 0, 0), UDim2.new(0.43, 0, 0, 44), 13,
        Enum.Font.GothamMedium, T.TextPrimary)
    local la = smallBtn({ Parent = r, Pos = UDim2.new(1, -174, 0, 8), Size = UDim2.new(0, 29, 0, 27),
        Text = "<", Col = T.TextPrimary, TS = 13 })
    local vl = Instance.new("TextLabel")
    vl.Position = UDim2.new(1, -141, 0, 8)
    vl.Size = UDim2.new(0, 102, 0, 27)
    vl.BackgroundColor3 = T.Btn
    vl.BorderSizePixel = 0
    vl.Text = tostring(options[idx] or "")
    vl.TextColor3 = T.TextPrimary
    vl.TextSize = 10
    vl.Font = Enum.Font.GothamBold
    vl.Parent = r
    corner(vl, 12)
    local ra = smallBtn({ Parent = r, Pos = UDim2.new(1, -35, 0, 8), Size = UDim2.new(0, 29, 0, 27),
        Text = ">", Col = T.TextPrimary, TS = 13 })
    bind(r, function()
        l.TextColor3 = T.TextPrimary
        vl.BackgroundColor3 = T.Btn
        vl.TextColor3 = T.TextPrimary
        la.TextColor3 = T.TextPrimary
        ra.TextColor3 = T.TextPrimary
    end)

    local function upd()
        vl.Text = tostring(options[idx])
        if o.Callback then o.Callback(options[idx]) end
        win:_save()
    end
    la.MouseButton1Click:Connect(function() idx = idx - 1; if idx < 1 then idx = #options end; upd() end)
    ra.MouseButton1Click:Connect(function() idx = idx + 1; if idx > #options then idx = 1 end; upd() end)

    local obj = { Frame = r }
    function obj:Set(v)
        for i, opt in ipairs(options) do
            if opt == v then idx = i; vl.Text = tostring(opt); break end
        end
    end
    function obj:Get() return options[idx] end
    flag(win, o, obj)
    return obj
end

-- ── Cycle row  (label + accent value, tap to cycle) ─────────────
function Tab:AddCycle(o)
    o = o or {}
    local win = self.Window
    local options = o.Options or {}
    local idx = 1
    if o.Default ~= nil then
        for i, v in ipairs(options) do if v == o.Default then idx = i break end end
    end
    local split = o.Split or 0.55
    local r = baseRow(self.Page, 46, 0.03)
    local l = makeLabel(r, o.Name or "Cycle", UDim2.new(0, 13, 0, 0), UDim2.new(split, 0, 1, 0), 13,
        Enum.Font.GothamMedium, T.TextPrimary)
    local val = makeLabel(r, tostring(options[idx] or ""), UDim2.new(split, 0, 0, 0),
        UDim2.new(1 - split, -10, 1, 0), 12, Enum.Font.GothamBold, T.Accent, Enum.TextXAlignment.Right)
    bind(r, function()
        l.TextColor3 = T.TextPrimary
        val.TextColor3 = T.Accent
    end)
    local btn = Instance.new("TextButton", r)
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Activated:Connect(function()
        idx = idx % #options + 1
        val.Text = tostring(options[idx])
        if o.Callback then o.Callback(options[idx]) end
        win:_save()
    end)
    local obj = { Frame = r, Value = val }
    function obj:Set(v)
        for i, opt in ipairs(options) do
            if opt == v then idx = i; val.Text = tostring(opt); break end
        end
    end
    function obj:Get() return options[idx] end
    flag(win, o, obj)
    return obj
end

-- ── Info card (small dim text) ──────────────────────────────────
function Tab:AddLabel(text)
    local info = Instance.new("Frame")
    info.ClipsDescendants = true
    info.Size = UDim2.new(1, 0, 0, 32)
    info.BackgroundColor3 = T.Row
    info.BackgroundTransparency = 0.03
    info.BorderSizePixel = 0
    info.Parent = self.Page
    cardStyle(info)
    local lbl = makeLabel(info, text, UDim2.new(0, 8, 0, 0), UDim2.new(1, -16, 1, 0), 11,
        Enum.Font.GothamMedium, T.TextDim)
    bind(info, function() lbl.TextColor3 = T.TextDim end)
    local obj = { Frame = info }
    function obj:SetText(t) lbl.Text = t end
    return obj
end

-- ── Expandable toggle (toggle + arrow + option chips + per-mode settings)
local ARROW_GLOW_TRANSPARENCY = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.82, 0),
    NumberSequenceKeypoint.new(0.28, 0.06, 0),
    NumberSequenceKeypoint.new(0.52, 0.22, 0),
    NumberSequenceKeypoint.new(1, 0.82, 0),
})

local function styleArrowButton(arrow)
    local border = Instance.new("UIStroke")
    border.Name = "AnimatedArrowBorder"
    border.Color = WHITE
    border.Thickness = 1.8
    border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    border.Transparency = 0.05
    border.Parent = arrow
    local bg = Instance.new("UIGradient")
    bg.Rotation = 135
    bg.Transparency = ARROW_GLOW_TRANSPARENCY
    bg.Parent = border

    local glow = Instance.new("UIStroke")
    glow.Name = "AnimatedArrowGlow"
    glow.Color = WHITE
    glow.Thickness = 3.6
    glow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    glow.Transparency = 0.58
    glow.Parent = arrow
    local gg = Instance.new("UIGradient")
    gg.Name = "GlowGradient"
    gg.Rotation = 180
    gg.Transparency = ARROW_GLOW_TRANSPARENCY
    gg.Parent = glow
end

local function styleOptionChip(btn, active)
    btn.TextColor3 = Color3.fromRGB(0, 0, 0)
    btn.BackgroundColor3 = active and T.Accent or Color3.fromRGB(220, 220, 225)
    local stroke = btn:FindFirstChildOfClass("UIStroke")
    if not stroke then
        stroke = Instance.new("UIStroke")
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Parent = btn
    end
    stroke.Color = WHITE
    stroke.Thickness = active and 2 or 1.4
    stroke.Transparency = 0
    btn.TextStrokeColor3 = WHITE
    btn.TextStrokeTransparency = 0
end

function Tab:AddExpandToggle(o)
    o = o or {}
    local win = self.Window
    local options = o.Options or {}
    local state = o.Default == true

    local container = Instance.new("Frame")
    container.BackgroundTransparency = 1
    container.Size = UDim2.new(1, 0, 0, 46)
    container.AutomaticSize = Enum.AutomaticSize.Y
    container.ClipsDescendants = false
    container.Parent = self.Page

    local col = Instance.new("UIListLayout")
    col.FillDirection = Enum.FillDirection.Vertical
    col.SortOrder = Enum.SortOrder.LayoutOrder
    col.Padding = UDim.new(0, 6)
    col.Parent = container

    local r = Instance.new("Frame")
    r.LayoutOrder = 1
    r.ClipsDescendants = true
    r.Size = UDim2.new(1, 0, 0, 46)
    r.BackgroundColor3 = T.Row
    r.BackgroundTransparency = 0.1
    r.BorderSizePixel = 0
    r.Parent = container
    cardStyle(r)

    local bar = accentBar(r, state)
    local l = makeLabel(r, o.Name or "Toggle", UDim2.new(0, 14, 0, 0), UDim2.new(1, -110, 1, 0), 14,
        Enum.Font.GothamMedium, T.TextPrimary)

    local expanded = false
    local arrow = Instance.new("TextButton")
    arrow.Name = "ArrowButton"
    arrow.Position = UDim2.new(1, -100, 0.5, -13)
    arrow.Size = UDim2.new(0, 36, 0, 26)
    arrow.BackgroundColor3 = Color3.fromRGB(8, 8, 12)
    arrow.BackgroundTransparency = 0.1
    arrow.BorderSizePixel = 0
    arrow.Text = "▼"
    arrow.TextColor3 = WHITE
    arrow.TextSize = 14
    arrow.Font = Enum.Font.GothamBlack
    arrow.AutoButtonColor = false
    arrow.Parent = r
    corner(arrow, 12)
    styleArrowButton(arrow)

    local tb = Instance.new("TextButton")
    tb.Position = UDim2.new(1, -54, 0.5, -11)
    tb.Size = UDim2.new(0, 44, 0, 22)
    tb.BackgroundColor3 = state and T.Accent or T.ToggleOff
    tb.BorderSizePixel = 0
    tb.Text = ""
    tb.AutoButtonColor = false
    tb.Parent = r
    corner(tb, 12)
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.BorderSizePixel = 0
    knob.Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = state and T.KnobOn or T.ToggleKnob
    knob.Parent = tb
    corner(knob, 12)

    local useScroll = #options > 4
    local optFrame = Instance.new("Frame")
    optFrame.LayoutOrder = 2
    optFrame.Size = UDim2.new(1, 0, 0, useScroll and 140 or 40)
    optFrame.BackgroundColor3 = T.Row
    optFrame.BackgroundTransparency = 0.12
    optFrame.BorderSizePixel = 0
    optFrame.Visible = false
    optFrame.ClipsDescendants = true
    optFrame.Parent = container
    cardStyle(optFrame)

    local optPad = Instance.new("UIPadding")
    optPad.PaddingLeft = UDim.new(0, 8); optPad.PaddingRight = UDim.new(0, 8)
    optPad.PaddingTop = UDim.new(0, 6);  optPad.PaddingBottom = UDim.new(0, 6)
    optPad.Parent = optFrame

    local optParent = optFrame
    local optScroll
    if useScroll then
        local scroll = Instance.new("ScrollingFrame")
        scroll.Name = "OptionsScroll"
        scroll.Size = UDim2.new(1, -4, 1, -4)
        scroll.Position = UDim2.new(0, 2, 0, 2)
        scroll.BackgroundTransparency = 1
        scroll.BorderSizePixel = 0
        scroll.ScrollBarThickness = 5
        scroll.ScrollBarImageColor3 = T.Accent
        scroll.ScrollingDirection = Enum.ScrollingDirection.Y
        scroll.ElasticBehavior = Enum.ElasticBehavior.Always
        scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        scroll.Parent = optFrame
        local sPad = Instance.new("UIPadding")
        sPad.PaddingLeft = UDim.new(0, 6); sPad.PaddingRight = UDim.new(0, 8)
        sPad.PaddingTop = UDim.new(0, 4);  sPad.PaddingBottom = UDim.new(0, 8)
        sPad.Parent = scroll
        local sLay = Instance.new("UIListLayout")
        sLay.FillDirection = Enum.FillDirection.Vertical
        sLay.Padding = UDim.new(0, 5)
        sLay.SortOrder = Enum.SortOrder.LayoutOrder
        sLay.Parent = scroll
        optParent = scroll
        optScroll = scroll
    else
        local optLayout = Instance.new("UIListLayout")
        optLayout.FillDirection = Enum.FillDirection.Horizontal
        optLayout.Padding = UDim.new(0, 6)
        optLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        optLayout.SortOrder = Enum.SortOrder.LayoutOrder
        optLayout.Parent = optFrame
    end

    local settingsHost = Instance.new("Frame")
    settingsHost.Name = "ModeSettings"
    settingsHost.LayoutOrder = 3
    settingsHost.Size = UDim2.new(1, 0, 0, 0)
    settingsHost.AutomaticSize = Enum.AutomaticSize.Y
    settingsHost.BackgroundTransparency = 1
    settingsHost.Visible = false
    settingsHost.Parent = container
    local settingsLayout = Instance.new("UIListLayout")
    settingsLayout.Padding = UDim.new(0, 6)
    settingsLayout.SortOrder = Enum.SortOrder.LayoutOrder
    settingsLayout.Parent = settingsHost

    local idx = o.DefaultOption or 1
    if type(idx) == "string" then
        for i, v in ipairs(options) do if v == idx then idx = i break end end
        if type(idx) ~= "number" then idx = 1 end
    end
    local optionBtns, modeSettings = {}, {}

    local function refreshOptionVisuals()
        for i, b in ipairs(optionBtns) do styleOptionChip(b, i == idx) end
    end
    local function refreshModeSettings()
        local any = false
        for lab, fr in pairs(modeSettings) do
            local show = expanded and (lab == options[idx])
            fr.Visible = show
            if show then any = true end
        end
        settingsHost.Visible = any
    end

    for i, opt in ipairs(options) do
        local b = Instance.new("TextButton")
        b.LayoutOrder = i
        if useScroll then
            b.Size = UDim2.new(1, -4, 0, 30)
        else
            b.Size = UDim2.new(0, math.max(56, #tostring(opt) * 9 + 18), 0, 28)
        end
        b.BorderSizePixel = 0
        b.Text = tostring(opt)
        b.TextSize = 12
        b.Font = Enum.Font.GothamBlack
        b.TextXAlignment = useScroll and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
        b.AutoButtonColor = false
        b.Parent = optParent
        corner(b, 12)
        if useScroll then
            local p = Instance.new("UIPadding")
            p.PaddingLeft = UDim.new(0, 10)
            p.Parent = b
        end
        styleOptionChip(b, i == idx)
        b.MouseButton1Click:Connect(function()
            idx = i
            refreshOptionVisuals()
            refreshModeSettings()
            if o.OptionCallback then o.OptionCallback(options[idx]) end
            win:_save()
        end)
        optionBtns[i] = b
    end

    local function setExpanded(v)
        expanded = v
        optFrame.Visible = v
        arrow.Text = v and "▲" or "▼"
        refreshModeSettings()
    end
    arrow.MouseButton1Click:Connect(function() setExpanded(not expanded) end)

    local function visual(v)
        state = v
        TweenService:Create(tb, I.TWEEN_FAST, { BackgroundColor3 = v and T.Accent or T.ToggleOff }):Play()
        TweenService:Create(knob, I.TWEEN_FAST, {
            Position = v and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
            BackgroundColor3 = v and T.KnobOn or T.ToggleKnob,
        }):Play()
        TweenService:Create(bar, I.TWEEN_FAST, { BackgroundTransparency = v and 0 or 1 }):Play()
        bar.BackgroundColor3 = T.Accent
    end

    bind(r, function()
        bar.BackgroundColor3 = T.Accent
        tb.BackgroundColor3 = state and T.Accent or T.ToggleOff
        knob.BackgroundColor3 = state and T.KnobOn or T.ToggleKnob
        l.TextColor3 = T.TextPrimary
        if optScroll then optScroll.ScrollBarImageColor3 = T.Accent end
        refreshOptionVisuals()
    end)

    tb.MouseButton1Click:Connect(function()
        visual(not state)
        if o.Callback then o.Callback(state) end
        win:_save()
    end)

    local obj = { Frame = container }
    function obj:Set(v, silent)
        visual(v and true or false)
        if not silent and o.Callback then o.Callback(state) end
    end
    function obj:Get() return state end
    function obj:SetOption(v)
        for i, opt in ipairs(options) do
            if opt == v then
                idx = i
                refreshOptionVisuals()
                refreshModeSettings()
                break
            end
        end
    end
    function obj:GetOption() return options[idx] end
    function obj:SetExpanded(v) setExpanded(v and true or false) end
    -- put any Frame/row under the toggle; it is only shown while `optionLabel` is selected & expanded
    function obj:RegisterModeSettings(optionLabel, frame)
        frame.Parent = settingsHost
        frame.Visible = false
        frame.Size = UDim2.new(1, 0, 0, 0)
        frame.AutomaticSize = Enum.AutomaticSize.Y
        modeSettings[optionLabel] = frame
        task.defer(refreshModeSettings)
    end
    -- the page of this expand-toggle's settings area, so you can build rows inside it
    obj.SettingsHost = settingsHost
    flag(win, o, obj)
    return obj
end

-- ── Keybind row ─────────────────────────────────────────────────
local function formatKeybindText(entry, mode)
    if not entry then return "..." end
    mode = mode or "both"
    if mode == "keyboard" then
        return (entry.kb and entry.kb.Name) or "..."
    elseif mode == "controller" then
        return (entry.gp and entry.gp.Name) or "..."
    end
    local parts = {}
    if entry.kb then table.insert(parts, entry.kb.Name) end
    if entry.gp then table.insert(parts, entry.gp.Name) end
    if #parts == 0 then return "..." end
    return table.concat(parts, " / ")
end
Library._formatKeybindText = formatKeybindText

function Tab:AddKeybind(o)
    o = o or {}
    local win = self.Window
    local bindMode = o.Mode or "both"     -- "keyboard" | "controller" | "both"
    local entry = { kb = o.Default, gp = o.DefaultController }

    local r = baseRow(self.Page, 44)
    local l = makeLabel(r, o.Name or "Keybind", UDim2.new(0, 13, 0, 0), UDim2.new(0.42, 0, 0, 44), 13,
        Enum.Font.GothamMedium, T.TextPrimary)
    local btn = smallBtn({ Parent = r, Pos = UDim2.new(1, -150, 0.5, -12), Size = UDim2.new(0, 140, 0, 25),
        Text = formatKeybindText(entry, bindMode), Col = T.TextDim, TS = 10 })
    btn:SetAttribute("BindMode", bindMode)
    bind(r, function()
        l.TextColor3 = T.TextPrimary
        if win._activeKB ~= btn then btn.TextColor3 = T.TextDim end
    end)

    local item = { entry = entry, btn = btn, mode = bindMode, callback = o.Callback, changed = o.Changed }
    table.insert(win._keybinds, item)

    local prompt = (bindMode == "controller") and "Press button..."
        or ((bindMode == "keyboard") and "Press key..." or "Press key / button...")
    btn.MouseButton1Click:Connect(function()
        if win._activeKB and win._activeKB ~= btn then win:_resetKeybindCapture() end
        win._activeKB = btn
        btn.Text = prompt
        btn.TextColor3 = Color3.fromRGB(150, 150, 150)
        win._anyKeyListening = true
        if win._kbTimeout then task.cancel(win._kbTimeout) end
        win._kbTimeout = task.delay(8, function() win:_resetKeybindCapture() end)
    end)

    local obj = { Frame = r, Entry = entry }
    function obj:Get() return entry.kb, entry.gp end
    function obj:Set(kb, gp)
        entry.kb = kb
        if gp ~= nil then entry.gp = gp end
        btn.Text = formatKeybindText(entry, bindMode)
    end
    flag(win, o, obj)
    return obj
end

-- ── Theme picker (cycle row + colour swatches) ──────────────────
function Tab:AddThemePicker(name)
    local win = self.Window
    local names = {}
    for n in pairs(Library.Themes) do table.insert(names, n) end
    table.sort(names)
    local idx = 1
    for i, n in ipairs(names) do if n == T.Name then idx = i break end end

    local r = baseRow(self.Page, 46, 0.03)
    local l = makeLabel(r, name or "Theme", UDim2.new(0, 13, 0, 0), UDim2.new(0.4, 0, 1, 0), 13,
        Enum.Font.GothamMedium, T.TextPrimary)
    local themeLbl = makeLabel(r, T.Name, UDim2.new(0.4, 0, 0, 0), UDim2.new(0.6, -10, 1, 0), 12,
        Enum.Font.GothamBold, T.Accent, Enum.TextXAlignment.Right)
    bind(r, function()
        l.TextColor3 = T.TextPrimary
        themeLbl.Text = T.Name
        themeLbl.TextColor3 = T.Accent
    end)

    local sw = Instance.new("Frame")
    sw.Size = UDim2.new(1, 0, 0, 36)
    sw.BackgroundTransparency = 1
    sw.Parent = self.Page
    local swLay = Instance.new("UIListLayout")
    swLay.FillDirection = Enum.FillDirection.Horizontal
    swLay.Padding = UDim.new(0, 6)
    swLay.VerticalAlignment = Enum.VerticalAlignment.Center
    swLay.Parent = sw
    for _, n in ipairs(names) do
        local t = Library.Themes[n]
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 28, 0, 16)
        b.BackgroundColor3 = t.Accent
        b.Text = ""
        b.AutoButtonColor = false
        b.Parent = sw
        corner(b, 12)
        local st = Instance.new("UIStroke")
        st.Color = WHITE; st.Transparency = 0.4; st.Parent = b
        b.MouseButton1Click:Connect(function() win:SetTheme(n) end)
    end
    local btn = Instance.new("TextButton", r)
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Activated:Connect(function()
        for i, n in ipairs(names) do if n == T.Name then idx = i break end end
        idx = idx % #names + 1
        win:SetTheme(names[idx])
    end)
    return { Frame = r, Swatches = sw }
end

-- ── Background picker (preview + thumbnails) ────────────────────
function Tab:AddBackgroundPicker()
    local win = self.Window
    local previewFrame = Instance.new("Frame")
    previewFrame.Size = UDim2.new(1, 0, 0, 90)
    previewFrame.BackgroundColor3 = T.Row
    previewFrame.BackgroundTransparency = 0.03
    previewFrame.BorderSizePixel = 0
    previewFrame.ClipsDescendants = true
    previewFrame.Parent = self.Page
    cardStyle(previewFrame)

    local previewImage = Instance.new("ImageLabel")
    previewImage.Size = UDim2.new(1, 0, 1, 0)
    previewImage.BackgroundTransparency = 1
    previewImage.Image = win:_bgAsset(win.SelectedBackground)
    previewImage.ScaleType = Enum.ScaleType.Crop
    previewImage.Parent = previewFrame
    corner(previewImage, 10)
    previewImage.ImageColor3 = tintedImageColor()

    local previewLabel = Instance.new("TextLabel")
    previewLabel.Size = UDim2.new(1, 0, 0, 22)
    previewLabel.Position = UDim2.new(0, 0, 1, -22)
    previewLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    previewLabel.BackgroundTransparency = 0.45
    previewLabel.Text = win.SelectedBackground or "Default"
    previewLabel.TextColor3 = T.TextPrimary
    previewLabel.Font = Enum.Font.GothamBold
    previewLabel.TextSize = 11
    previewLabel.ZIndex = 5
    previewLabel.Parent = previewFrame
    corner(previewLabel, 8)

    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 56)
    container.BackgroundTransparency = 1
    container.Parent = self.Page
    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.VerticalAlignment = Enum.VerticalAlignment.Center
    layout.Padding = UDim.new(0, 8)
    layout.Parent = container

    local selectedBtn
    local buttons = {}
    for _, bgInfo in ipairs(Library.Backgrounds) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 56, 0, 42)
        btn.BackgroundColor3 = T.Btn
        btn.BackgroundTransparency = 0.15
        btn.BorderSizePixel = 0
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.Parent = container
        corner(btn, 8)
        local stroke = Instance.new("UIStroke", btn)
        stroke.Color = T.Accent
        stroke.Thickness = 1.5
        stroke.Transparency = (win.SelectedBackground == bgInfo.Name) and 0.15 or 0.65

        local mini = Instance.new("ImageLabel")
        mini.Size = UDim2.new(1, -6, 1, -6)
        mini.Position = UDim2.new(0, 3, 0, 3)
        mini.BackgroundTransparency = 1
        mini.Image = bgInfo.Asset
        mini.ScaleType = Enum.ScaleType.Crop
        mini.Parent = btn
        corner(mini, 6)
        mini.ImageColor3 = tintedImageColor()

        local nameLbl = Instance.new("TextLabel")
        nameLbl.Size = UDim2.new(1, 0, 0, 12)
        nameLbl.Position = UDim2.new(0, 0, 1, 2)
        nameLbl.BackgroundTransparency = 1
        nameLbl.Text = bgInfo.Name
        nameLbl.TextColor3 = T.TextDim
        nameLbl.Font = Enum.Font.GothamBold
        nameLbl.TextSize = 8
        nameLbl.TextXAlignment = Enum.TextXAlignment.Center
        nameLbl.Parent = btn

        buttons[bgInfo.Name] = { btn = btn, stroke = stroke }
        if win.SelectedBackground == bgInfo.Name then
            selectedBtn = btn
            btn.BackgroundColor3 = T.Accent:Lerp(Color3.fromRGB(30, 30, 35), 0.55)
        end

        btn.MouseEnter:Connect(function()
            if selectedBtn ~= btn then
                TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0 }):Play()
            end
            previewImage.Image = bgInfo.Asset
            previewLabel.Text = bgInfo.Name
            previewImage.ImageColor3 = tintedImageColor()
        end)
        btn.MouseLeave:Connect(function()
            if selectedBtn ~= btn then
                TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0.15 }):Play()
            end
            previewImage.Image = win:_bgAsset(win.SelectedBackground)
            previewLabel.Text = win.SelectedBackground or "Default"
            previewImage.ImageColor3 = tintedImageColor()
        end)
        btn.MouseButton1Click:Connect(function()
            if selectedBtn and selectedBtn ~= btn then
                selectedBtn.BackgroundColor3 = T.Btn
                selectedBtn.BackgroundTransparency = 0.15
                for _, b in pairs(buttons) do
                    if b.btn == selectedBtn then b.stroke.Transparency = 0.65 end
                end
            end
            selectedBtn = btn
            btn.BackgroundColor3 = T.Accent:Lerp(Color3.fromRGB(30, 30, 35), 0.55)
            btn.BackgroundTransparency = 0.15
            stroke.Transparency = 0.15
            win:SetBackground(bgInfo.Name)
            previewImage.Image = bgInfo.Asset
            previewLabel.Text = bgInfo.Name
        end)
    end
    return { Frame = previewFrame }
end

-- ════════════════════════════════════════════════════════════════
--  WINDOW
-- ════════════════════════════════════════════════════════════════
local Window = {}
Window.__index = Window
Library.Window = Window

function Window:_save()
    if self.OnSave then pcall(self.OnSave, self) end
end

function Window:_bgAsset(name)
    for _, info in ipairs(Library.Backgrounds) do
        if info.Name == name then return info.Asset end
    end
    return (Library.Backgrounds[1] and Library.Backgrounds[1].Asset) or "rbxassetid://108828592911603"
end

function Window:_resetKeybindCapture()
    local active = self._activeKB
    if active then
        for _, item in ipairs(self._keybinds) do
            if item.btn == active then
                active.Text = Library._formatKeybindText(item.entry, item.mode)
                active.TextColor3 = T.TextDim
                break
            end
        end
        self._activeKB = nil
        self._anyKeyListening = false
        if self._kbTimeout then task.cancel(self._kbTimeout); self._kbTimeout = nil end
    end
end

local function isGamepadInputType(uit)
    return uit == Enum.UserInputType.Gamepad1 or uit == Enum.UserInputType.Gamepad2
        or uit == Enum.UserInputType.Gamepad3 or uit == Enum.UserInputType.Gamepad4
        or uit == Enum.UserInputType.Gamepad5 or uit == Enum.UserInputType.Gamepad6
        or uit == Enum.UserInputType.Gamepad7 or uit == Enum.UserInputType.Gamepad8
end

function Library:CreateWindow(o)
    o = o or {}
    local self = setmetatable({}, Window)
    self.Flags = {}
    self._keybinds = {}
    self._conns = {}
    self._tabs = {}
    self._themeListeners = {}
    self.OnSave = o.OnSave
    self.Locked = o.Locked == true
    self.TabPos = o.TabLayout or "Left"
    if self.TabPos == "Right" then self.TabPos = "Left" end
    self.SelectedBackground = o.Background or "Default"
    self.Scale = tonumber(o.Scale) or 1
    self.Visible = true
    Library.Style = (o.Style == "Glossy") and "Glossy" or "Basic"
    loadThemeColors(o.Theme or "Default")
    table.insert(Library.Windows, self)

    local function track(c) table.insert(self._conns, c); return c end

    -- remove any previous copy of this window -----------------------------
    local guiName = o.Name or "ViciousHubUI"
    do
        local parents = {}
        pcall(function() table.insert(parents, game:GetService("CoreGui")) end)
        pcall(function() table.insert(parents, player:FindFirstChild("PlayerGui")) end)
        pcall(function() if gethui then table.insert(parents, gethui()) end end)
        for _, p in ipairs(parents) do
            pcall(function()
                local old = p:FindFirstChild(guiName)
                if old then old:Destroy() end
            end)
        end
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = guiName
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 20
    pcall(function()
        if gethui then gui.Parent = gethui() else gui.Parent = player:WaitForChild("PlayerGui") end
    end)
    if not gui.Parent then gui.Parent = player:WaitForChild("PlayerGui") end
    self.Gui = gui

    -- ═════ metrics (7UP-style shell: title top | content | tab rail) ═════
    local WIN_W, WIN_H, TITLE_H, TAB_BAR_W = 450, 660, 44, 118
    local cam0 = workspace.CurrentCamera
    local vs0 = cam0 and cam0.ViewportSize or Vector2.new(1920, 1080)
    local isMobile = UIS.TouchEnabled or vs0.X < 900 or vs0.Y < 700
    if isMobile then
        WIN_W, WIN_H = 320, 480
        TAB_BAR_W = 88
    end
    if o.Size then WIN_W, WIN_H = o.Size.X, o.Size.Y end

    local Frame = Instance.new("Frame")
    Frame.Name = "MainOuter"
    Frame.Size = UDim2.new(0, WIN_W, 0, WIN_H)
    Frame.AnchorPoint = Vector2.new(0.5, 0.5)
    Frame.Position = o.Position or UDim2.new(0.5, 0, 0.5, 0)
    Frame.BackgroundColor3 = Color3.fromRGB(12, 12, 14)
    Frame.BackgroundTransparency = 0.35
    Frame.BorderSizePixel = 0
    Frame.ClipsDescendants = true
    Frame.Active = true
    Frame.Parent = gui
    self.Frame = Frame
    corner(Frame, 38)

    local mainStroke = Instance.new("UIStroke")
    mainStroke.Name = "MainStroke"
    mainStroke.Color = Color3.fromRGB(180, 180, 190)
    mainStroke.Thickness = 1.6
    mainStroke.Transparency = 0.25
    mainStroke.Parent = Frame

    local uiScaleObj = Instance.new("UIScale")
    uiScaleObj.Scale = self.Scale
    uiScaleObj.Parent = Frame
    self.UIScale = uiScaleObj

    local bgImage = Instance.new("ImageLabel")
    bgImage.Name = "BackgroundImage"
    bgImage.Size = UDim2.new(1, 0, 1, 0)
    bgImage.BackgroundColor3 = Color3.fromRGB(12, 12, 14)
    bgImage.BackgroundTransparency = 0.2
    bgImage.Image = self:_bgAsset(self.SelectedBackground)
    bgImage.ImageTransparency = 0.2
    bgImage.ScaleType = Enum.ScaleType.Crop
    bgImage.BorderSizePixel = 0
    bgImage.ZIndex = 0
    bgImage.Parent = Frame
    corner(bgImage, 38)
    self.BackgroundImage = bgImage

    local bgOverlay = Instance.new("Frame")
    bgOverlay.Name = "BgOverlay"
    bgOverlay.Size = UDim2.new(1, 0, 1, 0)
    bgOverlay.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
    bgOverlay.BackgroundTransparency = 0.55
    bgOverlay.BorderSizePixel = 0
    bgOverlay.ZIndex = 1
    bgOverlay.Parent = Frame
    corner(bgOverlay, 38)

    function self:_applyBackgroundTint()
        bgImage.ImageColor3 = Library._tintedImageColor()
    end

    function self:SetBackground(name)
        if type(name) == "string" and name ~= "" then self.SelectedBackground = name end
        if Library.Style == "Glossy" then
            bgImage.Visible = false
            bgImage.Image = ""
            bgImage.ImageTransparency = 1
            return
        end
        bgImage.Image = self:_bgAsset(self.SelectedBackground)
        self:_applyBackgroundTint()
        self:_save()
    end
    self:_applyBackgroundTint()

    -- ═════ Rainy-style glass (Glossy) ═════
    local function getGlassAccent()
        local a = T.Accent
        local dark = Color3.new(
            math.clamp(a.R * 0.42, 0, 1),
            math.clamp(a.G * 0.42, 0, 1),
            math.clamp(a.B * 0.48, 0, 1)
        )
        return a, dark
    end

    local function glassAccentSequence(t)
        local a, d = getGlassAccent()
        local pulse = math.sin((t or 0) * 0.7) * 0.14
        local function boost(c, amt)
            return Color3.new(
                math.clamp(c.R * (1 + amt), 0, 1),
                math.clamp(c.G * (1 + amt), 0, 1),
                math.clamp(c.B * (1 + amt), 0, 1)
            )
        end
        local brightA = boost(a, pulse)
        local softD = boost(d, pulse * 0.25)
        return ColorSequence.new({
            ColorSequenceKeypoint.new(0, softD),
            ColorSequenceKeypoint.new(0.30, brightA),
            ColorSequenceKeypoint.new(0.55, WHITE),
            ColorSequenceKeypoint.new(0.80, brightA),
            ColorSequenceKeypoint.new(1, softD),
        })
    end

    local function stopGlassEdgePulse()
        if self._glassToken then self._glassToken = self._glassToken + 1 end
        if self._glassShineConn then
            pcall(function() self._glassShineConn:Disconnect() end)
            self._glassShineConn = nil
        end
    end

    local function ensureGlassDecor(fr)
        local shine = fr:FindFirstChild("GlassShine")
        if not shine then
            shine = Instance.new("Frame")
            shine.Name = "GlassShine"
            shine.BackgroundColor3 = WHITE
            shine.BackgroundTransparency = 0
            shine.BorderSizePixel = 0
            shine.Size = UDim2.new(1, 0, 1, 0)
            shine.ZIndex = 2
            shine.Parent = fr
            corner(shine, 14)
            local sg = Instance.new("UIGradient")
            sg.Name = "ShineGrad"
            sg.Rotation = 25
            sg.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, WHITE),
                ColorSequenceKeypoint.new(0.45, WHITE),
                ColorSequenceKeypoint.new(1, WHITE),
            })
            sg.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.38, 1),
                NumberSequenceKeypoint.new(0.48, 0.72),
                NumberSequenceKeypoint.new(0.58, 1),
                NumberSequenceKeypoint.new(1, 1),
            })
            sg.Parent = shine
        end
        local topLine = fr:FindFirstChild("GlassTopLine")
        if not topLine then
            topLine = Instance.new("Frame")
            topLine.Name = "GlassTopLine"
            topLine.Size = UDim2.new(0, 140, 0, 2)
            topLine.Position = UDim2.new(0, 28, 0, 10)
            topLine.BackgroundColor3 = WHITE
            topLine.BorderSizePixel = 0
            topLine.ZIndex = 12
            topLine.Parent = fr
            corner(topLine, 2)
            local lg = Instance.new("UIGradient")
            lg.Name = "TopLineGrad"
            lg.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.15),
                NumberSequenceKeypoint.new(0.72, 0.48),
                NumberSequenceKeypoint.new(1, 1),
            })
            lg.Parent = topLine
        end
        local rim = fr:FindFirstChild("GlassRim")
        if not rim then
            rim = Instance.new("Frame")
            rim.Name = "GlassRim"
            rim.Size = UDim2.new(1, -16, 0, 28)
            rim.Position = UDim2.new(0, 8, 0, 6)
            rim.BackgroundColor3 = WHITE
            rim.BorderSizePixel = 0
            rim.ZIndex = 2
            rim.Parent = fr
            corner(rim, 12)
            local rg = Instance.new("UIGradient")
            rg.Rotation = 90
            rg.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.78),
                NumberSequenceKeypoint.new(0.55, 0.94),
                NumberSequenceKeypoint.new(1, 1),
            })
            rg.Parent = rim
        end
        return shine, topLine, rim
    end

    local function startGlassEdgePulse()
        stopGlassEdgePulse()
        local fr = Frame
        local st = fr:FindFirstChild("MainStroke")
        local shine, topLine = ensureGlassDecor(fr)
        local shineGrad = shine and shine:FindFirstChild("ShineGrad")
        local topGrad = topLine and topLine:FindFirstChild("TopLineGrad")
        local token = (self._glassToken or 0) + 1
        self._glassToken = token

        task.spawn(function()
            local bright = false
            while Library.Style == "Glossy" and fr.Parent and self._glassToken == token do
                bright = not bright
                local accent, dark = getGlassAccent()
                if st then
                    pcall(function()
                        TweenService:Create(st, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                            Transparency = bright and 0.28 or 0.62,
                            Color = bright and accent or dark,
                        }):Play()
                    end)
                end
                task.wait(1.4)
            end
        end)

        self._glassShineConn = RunService.Heartbeat:Connect(function()
            if Library.Style ~= "Glossy" or not fr.Parent then return end
            local t = tick()
            local accent = getGlassAccent()
            if shineGrad then
                local off = (t * 0.22) % 1.6 - 0.3
                shineGrad.Offset = Vector2.new(off, 0)
                shineGrad.Rotation = 18 + math.sin(t * 0.35) * 8
            end
            if topLine then topLine.BackgroundColor3 = accent end
            if topGrad then
                topGrad.Color = glassAccentSequence(t)
                topGrad.Offset = Vector2.new(math.sin(t * 0.8) * 0.35, 0)
            end
            local title = fr:FindFirstChild("Title", true)
            if title and title:IsA("TextLabel") then
                local tg = title:FindFirstChild("GlassTitleGrad")
                if tg then
                    tg.Color = glassAccentSequence(t)
                    tg.Offset = Vector2.new((t * 0.45) % 2 - 1, 0)
                end
            end
        end)
    end

    local function applyGlassEdgeTheme()
        if Library.Style ~= "Glossy" then return end
        local fr = Frame
        local accent, dark = getGlassAccent()
        local st = fr:FindFirstChild("MainStroke")
        if st then st.Color = accent; st.Thickness = 1.35 end
        local topLine = fr:FindFirstChild("GlassTopLine")
        if topLine then topLine.BackgroundColor3 = accent end
        for _, d in ipairs(fr:GetDescendants()) do
            if d:GetAttribute("ViciousCard") or d:FindFirstChild("CardStroke") then
                local stroke = d:FindFirstChild("CardStroke") or d:FindFirstChildOfClass("UIStroke")
                if stroke then
                    stroke.Color = dark
                    stroke.Transparency = 0.22
                    stroke.Thickness = 1.1
                end
            end
            if d.Name == "TabStroke" and d:IsA("UIStroke") then
                if d.Transparency > 0.2 then d.Color = dark else d.Color = accent end
            end
        end
        local header = fr:FindFirstChild("Header", true)
        if header then
            local hs = header:FindFirstChild("GlassHeaderStroke") or header:FindFirstChildOfClass("UIStroke")
            if hs then hs.Color = dark; hs.Transparency = 0.18 end
        end
    end

    local function applyUiStyle(style)
        style = (style == "Glossy") and "Glossy" or "Basic"
        Library.Style = style
        local fr = Frame
        if not fr or not fr.Parent then return end
        local glossy = (style == "Glossy")
        local accent, dark = getGlassAccent()

        fr.BackgroundColor3 = glossy and Color3.fromRGB(6, 14, 24) or (self._basicFrameColor or Color3.fromRGB(12, 12, 14))
        fr.BackgroundTransparency = glossy and 0.72 or 0.35
        local fc = fr:FindFirstChildOfClass("UICorner")
        if fc then fc.CornerRadius = glossy and UDim.new(0, 14) or UDim.new(0, 38) end

        local st = fr:FindFirstChild("MainStroke")
        if st then
            if glossy then
                st.Color = accent; st.Thickness = 1.35; st.Transparency = 0.45
            else
                st.Color = self._basicStrokeColor or Color3.fromRGB(180, 180, 190)
                st.Thickness = 1.6; st.Transparency = 0.25
            end
        end

        local bg = fr:FindFirstChild("BackgroundImage")
        if bg then
            if glossy then
                bg.Visible = false
                bg.Image = ""
                bg.ImageTransparency = 1
                bg.BackgroundTransparency = 1
            else
                bg.Visible = true
                bg.ImageTransparency = 0.2
                bg.BackgroundTransparency = 0.2
                bg.Image = self:_bgAsset(self.SelectedBackground)
                bg.ImageColor3 = Library._tintedImageColor()
            end
        end
        local ov = fr:FindFirstChild("BgOverlay")
        if ov then
            if glossy then
                ov.BackgroundColor3 = Color3.fromRGB(4, 14, 26)
                ov.BackgroundTransparency = 0.78
                local oc = ov:FindFirstChildOfClass("UICorner")
                if oc then oc.CornerRadius = UDim.new(0, 14) end
                local og = ov:FindFirstChild("GlassOverlayGrad")
                if not og then
                    og = Instance.new("UIGradient")
                    og.Name = "GlassOverlayGrad"
                    og.Rotation = 135
                    og.Parent = ov
                end
                og.Enabled = true
                og.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 40, 70)),
                    ColorSequenceKeypoint.new(0.45, Color3.fromRGB(6, 18, 34)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(2, 8, 16)),
                })
            else
                ov.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
                ov.BackgroundTransparency = 0.55
                local oc = ov:FindFirstChildOfClass("UICorner")
                if oc then oc.CornerRadius = UDim.new(0, 38) end
                local og = ov:FindFirstChild("GlassOverlayGrad")
                if og then og.Enabled = false end
            end
        end

        for _, n in ipairs({ "GlassShine", "GlassTopLine", "GlassRim" }) do
            local el = fr:FindFirstChild(n)
            if el then el.Visible = glossy end
        end
        if glossy then
            ensureGlassDecor(fr)
            for _, n in ipairs({ "GlassShine", "GlassTopLine", "GlassRim" }) do
                local el = fr:FindFirstChild(n)
                if el then
                    el.Visible = true
                    local c = el:FindFirstChildOfClass("UICorner")
                    if c then c.CornerRadius = UDim.new(0, n == "GlassTopLine" and 2 or 14) end
                end
            end
        end

        for _, child in ipairs(fr:GetChildren()) do
            if child:IsA("Frame") and child.Name == "SideRail" then child.Visible = not glossy end
        end

        local header = fr:FindFirstChild("Header", true)
        if header and header:IsA("Frame") then
            if glossy then
                header.BackgroundColor3 = Color3.fromRGB(5, 20, 36)
                header.BackgroundTransparency = 0.70
                local hc = header:FindFirstChildOfClass("UICorner")
                if hc then hc.CornerRadius = UDim.new(0, 10) end
                local hs = header:FindFirstChild("GlassHeaderStroke")
                if not hs then
                    hs = Instance.new("UIStroke")
                    hs.Name = "GlassHeaderStroke"
                    hs.Parent = header
                end
                hs.Color = dark; hs.Thickness = 1; hs.Transparency = 0.18
                local hg = header:FindFirstChild("GlassHeaderGrad")
                if not hg then
                    hg = Instance.new("UIGradient")
                    hg.Name = "GlassHeaderGrad"
                    hg.Rotation = 12
                    hg.Parent = header
                end
                hg.Enabled = true
                hg.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(8, 42, 76)),
                    ColorSequenceKeypoint.new(0.48, Color3.fromRGB(4, 22, 40)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(1, 9, 18)),
                })
            else
                header.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
                header.BackgroundTransparency = 0.5
                local hc = header:FindFirstChildOfClass("UICorner")
                if hc then hc.CornerRadius = UDim.new(0, 22) end
                local hs = header:FindFirstChild("GlassHeaderStroke")
                if hs then hs:Destroy() end
                local hg = header:FindFirstChild("GlassHeaderGrad")
                if hg then hg.Enabled = false end
            end
        end

        local title = fr:FindFirstChild("Title", true)
        if title and title:IsA("TextLabel") then
            local tg = title:FindFirstChild("GlassTitleGrad")
            if glossy then
                if not tg then
                    tg = Instance.new("UIGradient")
                    tg.Name = "GlassTitleGrad"
                    tg.Parent = title
                end
                tg.Enabled = true
                tg.Color = glassAccentSequence(0)
                title.TextColor3 = WHITE
                pcall(function() Library:ApplyShinyText(title, 0.55, true) end)
            else
                if tg then tg.Enabled = false end
                title.TextColor3 = WHITE
            end
        end

        local cbg = fr:FindFirstChild("ContentBg", true)
        if cbg and cbg:IsA("Frame") then
            if glossy then
                cbg.BackgroundColor3 = Color3.fromRGB(4, 8, 14)
                cbg.BackgroundTransparency = 0.88
                local cc = cbg:FindFirstChildOfClass("UICorner")
                if cc then cc.CornerRadius = UDim.new(0, 10) end
            else
                cbg.BackgroundColor3 = Color3.fromRGB(14, 14, 16)
                cbg.BackgroundTransparency = 0.5
                local cc = cbg:FindFirstChildOfClass("UICorner")
                if cc then cc.CornerRadius = UDim.new(0, 22) end
            end
        end
        local tabBar = fr:FindFirstChild("TabBar", true)
        if tabBar and (tabBar:IsA("Frame") or tabBar:IsA("ScrollingFrame")) then
            if glossy then
                tabBar.BackgroundColor3 = Color3.fromRGB(4, 4, 8)
                tabBar.BackgroundTransparency = 0.72
            else
                tabBar.BackgroundColor3 = Color3.fromRGB(12, 12, 14)
                tabBar.BackgroundTransparency = 0.35
            end
        end

        for _, d in ipairs(fr:GetDescendants()) do
            if d:GetAttribute("ViciousCard") or (d:IsA("Frame") and d:FindFirstChild("CardGrad")) then
                local grad = d:FindFirstChild("CardGrad")
                local stroke = d:FindFirstChild("CardStroke") or d:FindFirstChildOfClass("UIStroke")
                if glossy then
                    if grad then grad.Enabled = false end
                    d.BackgroundColor3 = Color3.fromRGB(10, 12, 18)
                    d.BackgroundTransparency = 0.40
                    if stroke then
                        stroke.Color = dark; stroke.Transparency = 0.22; stroke.Thickness = 1.1
                    end
                    local micro = d:FindFirstChild("GlassCardShine")
                    if not micro then
                        micro = Instance.new("Frame")
                        micro.Name = "GlassCardShine"
                        micro.Size = UDim2.new(1, 0, 0, 10)
                        micro.BackgroundColor3 = WHITE
                        micro.BorderSizePixel = 0
                        micro.ZIndex = (d.ZIndex or 1) + 1
                        micro.Parent = d
                        corner(micro, 10)
                        local mg = Instance.new("UIGradient")
                        mg.Rotation = 90
                        mg.Transparency = NumberSequence.new({
                            NumberSequenceKeypoint.new(0, 0.82),
                            NumberSequenceKeypoint.new(1, 1),
                        })
                        mg.Parent = micro
                    end
                    micro.Visible = true
                else
                    if grad then grad.Enabled = true end
                    d.BackgroundColor3 = T.Row
                    d.BackgroundTransparency = 0.03
                    if stroke then
                        stroke.Color = T.CardStroke; stroke.Transparency = 0.45; stroke.Thickness = 1
                    end
                    local micro = d:FindFirstChild("GlassCardShine")
                    if micro then micro.Visible = false end
                end
            end
        end

        if glossy then
            startGlassEdgePulse()
            applyGlassEdgeTheme()
        else
            stopGlassEdgePulse()
            for _, n in ipairs({ "GlassShine", "GlassTopLine", "GlassRim" }) do
                local el = fr:FindFirstChild(n)
                if el then el.Visible = false end
            end
        end
    end
    self._applyUiStyle = applyUiStyle

    -- side rails (monochrome 7UP look)
    for _, sideX in ipairs({ 6, WIN_W - 12 }) do
        local rail = Instance.new("Frame")
        rail.Name = "SideRail"
        rail.Size = UDim2.new(0, 2, 1, -28)
        rail.Position = UDim2.new(0, sideX, 0, 14)
        rail.BackgroundColor3 = WHITE
        rail.BackgroundTransparency = sideX < WIN_W / 2 and 0.88 or 0.82
        rail.BorderSizePixel = 0
        rail.ZIndex = 1
        rail.Parent = Frame
    end

    local mainContent = Instance.new("Frame")
    mainContent.Name = "MainContent"
    mainContent.Size = UDim2.new(1, -16, 1, -28)
    mainContent.Position = UDim2.new(0, 8, 0, 14)
    mainContent.BackgroundTransparency = 1
    mainContent.BorderSizePixel = 0
    mainContent.ZIndex = 3
    mainContent.ClipsDescendants = true
    mainContent.Parent = Frame
    corner(mainContent, 28)

    -- ═════ title bar ═════
    local titleBar = Instance.new("Frame")
    titleBar.Name = "Header"
    titleBar.Size = UDim2.new(1, 0, 0, TITLE_H)
    titleBar.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
    titleBar.BackgroundTransparency = 0.5
    titleBar.BorderSizePixel = 0
    titleBar.ZIndex = 5
    titleBar.Parent = mainContent
    corner(titleBar, 22)

    local badge = Instance.new("Frame")
    badge.Size = UDim2.new(0, 28, 0, 28)
    badge.Position = UDim2.new(0, 12, 0.5, -14)
    badge.BackgroundColor3 = WHITE
    badge.BorderSizePixel = 0
    badge.ZIndex = 6
    badge.Parent = titleBar
    corner(badge, 0).CornerRadius = UDim.new(1, 0)
    local badgeLbl = Instance.new("TextLabel")
    badgeLbl.Size = UDim2.new(1, 0, 1, 0)
    badgeLbl.BackgroundTransparency = 1
    badgeLbl.Text = o.Badge or "V"
    badgeLbl.TextColor3 = Color3.fromRGB(0, 0, 0)
    badgeLbl.Font = Enum.Font.GothamBlack
    badgeLbl.TextSize = 14
    badgeLbl.ZIndex = 7
    badgeLbl.Parent = badge

    local Title = Instance.new("TextLabel")
    Title.Name = "Title"
    Title.Size = UDim2.new(1, -140, 1, 0)
    Title.Position = UDim2.new(0, 48, 0, 0)
    Title.BackgroundTransparency = 1
    Title.Text = o.Title or "VICIOUS  ·  DUELS"
    Title.TextColor3 = WHITE
    Title.Font = Enum.Font.GothamBlack
    Title.TextSize = 14
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.ZIndex = 6
    Title.Parent = titleBar
    self.TitleLabel = Title

    local function headerBtn(text, size, pos, font, tsize)
        local b = Instance.new("TextButton")
        b.Size = size
        b.Position = pos
        b.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
        b.Text = text
        b.TextColor3 = WHITE
        b.Font = font
        b.TextSize = tsize
        b.AutoButtonColor = false
        b.ZIndex = 7
        b.Parent = titleBar
        corner(b, 8)
        return b
    end
    local MinBtn = headerBtn("—", UDim2.new(0, 28, 0, 28), UDim2.new(1, -72, 0.5, -14), Enum.Font.GothamBold, 14)
    local CloseBtn = headerBtn("×", UDim2.new(0, 28, 0, 28), UDim2.new(1, -36, 0.5, -14), Enum.Font.GothamBold, 16)

    local lockButton = Instance.new("TextButton")
    lockButton.Size = UDim2.new(0, 54, 0, 22)
    lockButton.Position = UDim2.new(1, -140, 0.5, -11)
    lockButton.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
    lockButton.BorderSizePixel = 0
    lockButton.Text = self.Locked and "LOCK" or "UNLOCK"
    lockButton.TextColor3 = Color3.fromRGB(180, 180, 190)
    lockButton.Font = Enum.Font.GothamBold
    lockButton.TextSize = 9
    lockButton.AutoButtonColor = false
    lockButton.ZIndex = 7
    lockButton.Parent = titleBar
    corner(lockButton, 8)
    lockButton.Activated:Connect(function()
        self:SetLocked(not self.Locked)
        self:_save()
    end)
    function self:SetLocked(v)
        self.Locked = v and true or false
        lockButton.Text = self.Locked and "LOCK" or "UNLOCK"
    end

    -- ═════ body ═════
    local contentBg = Instance.new("Frame")
    contentBg.Name = "ContentBg"
    contentBg.Size = UDim2.new(1, 0, 1, -(TITLE_H + 4))
    contentBg.Position = UDim2.new(0, 0, 0, TITLE_H + 4)
    contentBg.BackgroundColor3 = Color3.fromRGB(14, 14, 16)
    contentBg.BackgroundTransparency = 0.5
    contentBg.BorderSizePixel = 0
    contentBg.ClipsDescendants = true
    contentBg.ZIndex = 2
    contentBg.Parent = mainContent
    corner(contentBg, 22)

    local TabBar = Instance.new("ScrollingFrame")
    TabBar.Name = "TabBar"
    TabBar.Size = UDim2.new(0, TAB_BAR_W, 1, -12)
    TabBar.Position = UDim2.new(0, 4, 0, 6)
    TabBar.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
    TabBar.BackgroundTransparency = 0.5
    TabBar.BorderSizePixel = 0
    TabBar.ScrollBarThickness = 0
    TabBar.ScrollingDirection = Enum.ScrollingDirection.Y
    TabBar.CanvasSize = UDim2.new(0, 0, 0, 0)
    TabBar.AutomaticCanvasSize = Enum.AutomaticSize.Y
    TabBar.ZIndex = 4
    TabBar.Parent = contentBg
    corner(TabBar, 14)

    local TabsLayout = Instance.new("UIListLayout")
    TabsLayout.FillDirection = Enum.FillDirection.Vertical
    TabsLayout.Padding = UDim.new(0, 6)
    TabsLayout.SortOrder = Enum.SortOrder.LayoutOrder
    TabsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    TabsLayout.Parent = TabBar
    local TabPad = Instance.new("UIPadding")
    TabPad.PaddingTop = UDim.new(0, 8)
    TabPad.PaddingBottom = UDim.new(0, 8)
    TabPad.Parent = TabBar

    local PagedContent = Instance.new("Frame")
    PagedContent.Name = "PagedContent"
    PagedContent.Size = UDim2.new(1, -(TAB_BAR_W + 12), 1, -8)
    PagedContent.Position = UDim2.new(0, TAB_BAR_W + 8, 0, 4)
    PagedContent.BackgroundTransparency = 1
    PagedContent.ClipsDescendants = true
    PagedContent.ZIndex = 3
    PagedContent.Parent = contentBg

    local NoneScroll = Instance.new("ScrollingFrame")
    NoneScroll.Name = "NoneScroll"
    NoneScroll.Visible = false
    NoneScroll.Size = UDim2.new(1, 0, 1, 0)
    NoneScroll.BackgroundTransparency = 1
    NoneScroll.BorderSizePixel = 0
    NoneScroll.ScrollBarThickness = 8
    NoneScroll.ScrollBarImageColor3 = T.Accent
    NoneScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    NoneScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    NoneScroll.ScrollingDirection = Enum.ScrollingDirection.Y
    NoneScroll.ZIndex = 3
    NoneScroll.Parent = contentBg
    local noneLay = Instance.new("UIListLayout")
    noneLay.Padding = UDim.new(0, 10)
    noneLay.SortOrder = Enum.SortOrder.LayoutOrder
    noneLay.Parent = NoneScroll
    local nonePad = Instance.new("UIPadding")
    nonePad.PaddingTop = UDim.new(0, 4)
    nonePad.PaddingBottom = UDim.new(0, 40)
    nonePad.PaddingLeft = UDim.new(0, 2)
    nonePad.PaddingRight = UDim.new(0, 6)
    nonePad.Parent = NoneScroll
    bind(NoneScroll, function() NoneScroll.ScrollBarImageColor3 = T.Accent end)

    self.TabBar, self.PagedContent, self.ContentBg = TabBar, PagedContent, contentBg

    -- ═════ tab / page factories ═════
    local function makeSideTab(name, text, order, active)
        local b = Instance.new("TextButton")
        b.Name = name
        b.Size = UDim2.new(1, -12, 0, 36)
        b.BackgroundColor3 = active and WHITE or Color3.fromRGB(16, 16, 18)
        b.BackgroundTransparency = active and 0.12 or 0.55
        b.BorderSizePixel = 0
        b.Text = text
        b.TextColor3 = active and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(200, 200, 210)
        b.Font = Enum.Font.GothamBlack
        b.TextSize = 11
        b.AutoButtonColor = false
        b.LayoutOrder = order
        b.ZIndex = 5
        b.Parent = TabBar
        corner(b, 10)
        local st = Instance.new("UIStroke")
        st.Name = "TabStroke"
        st.Color = WHITE
        st.Thickness = active and 1.4 or 1
        st.Transparency = active and 0.15 or 0.7
        st.Parent = b
        b:SetAttribute("IsActiveTab", active and true or false)
        b.MouseEnter:Connect(function()
            if not b:GetAttribute("IsActiveTab") then
                TweenService:Create(b, I.TWEEN_FAST, {
                    BackgroundColor3 = Color3.fromRGB(36, 36, 40),
                    BackgroundTransparency = 0.05,
                    TextColor3 = WHITE,
                }):Play()
                st.Transparency = 0.35; st.Thickness = 1.2
            end
        end)
        b.MouseLeave:Connect(function()
            if not b:GetAttribute("IsActiveTab") then
                TweenService:Create(b, I.TWEEN_FAST, {
                    BackgroundColor3 = Color3.fromRGB(16, 16, 18),
                    BackgroundTransparency = 0.5,
                    TextColor3 = Color3.fromRGB(200, 200, 210),
                }):Play()
                st.Transparency = 0.7; st.Thickness = 1
            end
        end)
        return b
    end

    local function makePage(name, order, vis)
        local p = Instance.new("ScrollingFrame")
        p.Name = name
        p.Visible = vis ~= false
        p.LayoutOrder = order
        p.Size = UDim2.new(1, 0, 1, 0)
        p.BackgroundTransparency = 1
        p.BorderSizePixel = 0
        p.ScrollBarThickness = 8
        p.ScrollBarImageColor3 = T.Accent
        p.ScrollBarImageTransparency = 0.15
        p.ScrollingEnabled = true
        p.ScrollingDirection = Enum.ScrollingDirection.Y
        p.ElasticBehavior = Enum.ElasticBehavior.Always
        p.AutomaticCanvasSize = Enum.AutomaticSize.Y
        p.CanvasSize = UDim2.new(0, 0, 0, 0)
        p.Parent = PagedContent
        local l = Instance.new("UIListLayout")
        l.Padding = UDim.new(0, 7)
        l.SortOrder = Enum.SortOrder.LayoutOrder
        l.Parent = p
        local pd = Instance.new("UIPadding")
        pd.PaddingTop = UDim.new(0, 4)
        pd.PaddingBottom = UDim.new(0, 40)
        pd.PaddingRight = UDim.new(0, 6)
        pd.PaddingLeft = UDim.new(0, 2)
        pd.Parent = p
        autoCanvas(p)
        bind(p, function() p.ScrollBarImageColor3 = T.Accent end)
        return p
    end

    -- ═════ tab switching ═════
    function self:SelectTab(name)
        if (self.TabPos or "Left") == "None" then return end
        if self._curTab == name then return end
        local found
        for _, t in ipairs(self._tabs) do if t.Name == name then found = t break end end
        if not found then return end
        self._curTab = name
        for _, t in ipairs(self._tabs) do
            local act = (t.Name == name)
            t.Page.Visible = act
            local b = t.Button
            b:SetAttribute("IsActiveTab", act)
            b.BackgroundColor3 = act and WHITE or Color3.fromRGB(16, 16, 18)
            b.BackgroundTransparency = act and 0.15 or 0.5
            b.TextColor3 = act and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(200, 200, 210)
            local st = b:FindFirstChild("TabStroke")
            if st then
                st.Thickness = act and 1.4 or 1
                st.Transparency = act and 0.15 or 0.7
            end
        end
        if self._placeSidebarAvatar then
            pcall(function() self._placeSidebarAvatar((self.TabPos or "Left") == "Left") end)
        end
    end

    -- ═════ None layout (every page in one scroll) ═════
    local NoneExitBar = Instance.new("Frame")
    NoneExitBar.Name = "NoneExitBar"
    NoneExitBar.Visible = false
    NoneExitBar.Size = UDim2.new(1, -8, 0, 34)
    NoneExitBar.Position = UDim2.new(0, 4, 0, 4)
    NoneExitBar.BackgroundColor3 = Color3.fromRGB(10, 14, 22)
    NoneExitBar.BackgroundTransparency = 0.25
    NoneExitBar.BorderSizePixel = 0
    NoneExitBar.ZIndex = 20
    NoneExitBar.Parent = contentBg
    corner(NoneExitBar, 10)
    local noneExitStroke = Instance.new("UIStroke")
    noneExitStroke.Color = T.Accent
    noneExitStroke.Transparency = 0.35
    noneExitStroke.Thickness = 1.2
    noneExitStroke.Parent = NoneExitBar
    bind(NoneExitBar, function() noneExitStroke.Color = T.Accent end)
    local noneExitLbl = Instance.new("TextLabel")
    noneExitLbl.Size = UDim2.new(1, -100, 1, 0)
    noneExitLbl.Position = UDim2.new(0, 12, 0, 0)
    noneExitLbl.BackgroundTransparency = 1
    noneExitLbl.Text = "LAYOUT  ·  NONE  (scroll all)"
    noneExitLbl.TextColor3 = Color3.fromRGB(220, 230, 245)
    noneExitLbl.Font = Enum.Font.GothamBold
    noneExitLbl.TextSize = 11
    noneExitLbl.TextXAlignment = Enum.TextXAlignment.Left
    noneExitLbl.ZIndex = 21
    noneExitLbl.Parent = NoneExitBar
    local noneExitBtn = Instance.new("TextButton")
    noneExitBtn.Size = UDim2.new(0, 86, 0, 24)
    noneExitBtn.Position = UDim2.new(1, -92, 0.5, -12)
    noneExitBtn.BackgroundColor3 = Color3.fromRGB(20, 28, 40)
    noneExitBtn.Text = "TABS ON"
    noneExitBtn.TextColor3 = WHITE
    noneExitBtn.Font = Enum.Font.GothamBlack
    noneExitBtn.TextSize = 11
    noneExitBtn.AutoButtonColor = false
    noneExitBtn.ZIndex = 22
    noneExitBtn.Parent = NoneExitBar
    corner(noneExitBtn, 8)

    local function refreshNonePageHeights()
        for _, t in ipairs(self._tabs) do
            local p = t.Page
            if p and p.Parent == NoneScroll then
                local lay = p:FindFirstChildOfClass("UIListLayout")
                local pad = p:FindFirstChildOfClass("UIPadding")
                local h = 40
                if lay then
                    h = lay.AbsoluteContentSize.Y
                    if pad then h = h + (pad.PaddingTop.Offset or 0) + (pad.PaddingBottom.Offset or 0) end
                    h = math.max(h + 8, 48)
                end
                p.Size = UDim2.new(1, 0, 0, h)
                p.CanvasSize = UDim2.new(0, 0, 0, h)
            end
        end
    end

    local function exitNoneLayout()
        NoneExitBar.Visible = false
        NoneScroll.Visible = false
        PagedContent.Visible = true
        TabBar.Visible = true
        for _, t in ipairs(self._tabs) do
            local p = t.Page
            p.Parent = PagedContent
            p.Size = UDim2.new(1, 0, 1, 0)
            p.ScrollingEnabled = true
            p.AutomaticSize = Enum.AutomaticSize.None
            p.AutomaticCanvasSize = Enum.AutomaticSize.Y
            p.Visible = (t.Name == self._curTab)
        end
    end

    local function enterNoneLayout()
        TabBar.Visible = false
        PagedContent.Visible = false
        NoneScroll.Visible = true
        NoneExitBar.Visible = true
        NoneScroll.Position = UDim2.new(0, 4, 0, 42)
        NoneScroll.Size = UDim2.new(1, -8, 1, -46)
        NoneScroll.ScrollingEnabled = true
        NoneScroll.Active = true
        NoneScroll.ScrollBarThickness = 8
        NoneScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        for i, t in ipairs(self._tabs) do
            local p = t.Page
            p.Parent = NoneScroll
            p.LayoutOrder = i
            p.Visible = true
            p.ScrollingEnabled = false
            p.AutomaticSize = Enum.AutomaticSize.None
            p.AutomaticCanvasSize = Enum.AutomaticSize.None
            local lay = p:FindFirstChildOfClass("UIListLayout")
            local h = 200
            if lay then h = math.max(lay.AbsoluteContentSize.Y + 48, 80) end
            p.Size = UDim2.new(1, 0, 0, h)
            p.CanvasSize = UDim2.new(0, 0, 0, h)
            if lay and not p:GetAttribute("NoneHooked") then
                p:SetAttribute("NoneHooked", true)
                lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                    if self.TabPos == "None" then refreshNonePageHeights() end
                end)
            end
        end
        if self._placeSidebarAvatar then self._placeSidebarAvatar(false) end
        task.defer(refreshNonePageHeights)
        task.delay(0.1, refreshNonePageHeights)
        task.delay(0.35, refreshNonePageHeights)
    end

    -- ═════ tab dock: Left | Top | Bottom | None ═════
    local function applyTabLayout(pos, noSave)
        pos = pos or self.TabPos or "Left"
        if pos == "Right" then pos = "Left" end
        self.TabPos = pos
        local barW = TAB_BAR_W
        TabsLayout.FillDirection = Enum.FillDirection.Vertical
        TabsLayout.Padding = UDim.new(0, 6)
        TabBar.ScrollingDirection = Enum.ScrollingDirection.Y
        TabBar.AutomaticCanvasSize = Enum.AutomaticSize.Y

        if pos == "None" then
            enterNoneLayout()
            if not noSave then self:_save() end
            return
        end
        exitNoneLayout()

        if pos == "Top" then
            TabBar.Size = UDim2.new(1, -8, 0, 42)
            TabBar.Position = UDim2.new(0, 4, 0, 4)
            TabsLayout.FillDirection = Enum.FillDirection.Horizontal
            TabsLayout.Padding = UDim.new(0, 8)
            TabBar.ScrollingDirection = Enum.ScrollingDirection.X
            TabBar.AutomaticCanvasSize = Enum.AutomaticSize.X
            for _, t in ipairs(self._tabs) do t.Button.Size = UDim2.new(0, 72, 0, 32) end
            PagedContent.Position = UDim2.new(0, 4, 0, 50)
            PagedContent.Size = UDim2.new(1, -8, 1, -54)
        elseif pos == "Bottom" then
            TabBar.Size = UDim2.new(1, -8, 0, 42)
            TabBar.Position = UDim2.new(0, 4, 1, -46)
            TabsLayout.FillDirection = Enum.FillDirection.Horizontal
            TabsLayout.Padding = UDim.new(0, 8)
            TabBar.ScrollingDirection = Enum.ScrollingDirection.X
            TabBar.AutomaticCanvasSize = Enum.AutomaticSize.X
            for _, t in ipairs(self._tabs) do t.Button.Size = UDim2.new(0, 78, 0, 32) end
            PagedContent.Position = UDim2.new(0, 4, 0, 4)
            PagedContent.Size = UDim2.new(1, -8, 1, -54)
        else -- Left
            TabBar.Size = UDim2.new(0, barW, 1, -12)
            TabBar.Position = UDim2.new(0, 4, 0, 6)
            TabsLayout.FillDirection = Enum.FillDirection.Vertical
            TabsLayout.Padding = UDim.new(0, 14)
            TabBar.ScrollingDirection = Enum.ScrollingDirection.Y
            TabBar.AutomaticCanvasSize = Enum.AutomaticSize.Y
            for _, t in ipairs(self._tabs) do t.Button.Size = UDim2.new(1, -12, 0, 40) end
            PagedContent.Position = UDim2.new(0, barW + 8, 0, 4)
            PagedContent.Size = UDim2.new(1, -(barW + 12), 1, -8)
            if self._placeSidebarAvatar then self._placeSidebarAvatar(true) end
        end
        if pos ~= "Left" and self._placeSidebarAvatar then self._placeSidebarAvatar(false) end
        if not noSave then self:_save() end
    end
    self._applyTabLayout = applyTabLayout
    noneExitBtn.Activated:Connect(function() applyTabLayout("Left") end)

    function self:SetTabLayout(pos) applyTabLayout(pos) end

    function self:AddTab(name, text)
        local order = #self._tabs + 1
        local active = (order == 1)
        local b = makeSideTab("Tab_" .. name, text or name, order, active)
        local page = makePage("Page_" .. name, order, active)
        local tab = setmetatable({ Window = self, Page = page, Button = b, Name = name }, Tab)
        table.insert(self._tabs, tab)
        if active then self._curTab = name end
        b.MouseButton1Click:Connect(function() self:SelectTab(name) end)
        applyTabLayout(self.TabPos, true)
        return tab
    end

    -- ═════ sidebar avatar (spinning ring, under the tab rail) ═════
    do
        local AVATAR_SIZE = 70
        local avatarHost = Instance.new("Frame")
        avatarHost.Name = "SidebarAvatarHost"
        avatarHost.BackgroundTransparency = 1
        avatarHost.BorderSizePixel = 0
        avatarHost.ClipsDescendants = false
        avatarHost.ZIndex = 12
        avatarHost.Visible = false
        avatarHost.Parent = contentBg

        local ring = Instance.new("Frame")
        ring.Name = "SidebarAvatarRing"
        ring.Size = UDim2.new(0, AVATAR_SIZE + 8, 0, AVATAR_SIZE + 8)
        ring.BackgroundColor3 = WHITE
        ring.BorderSizePixel = 0
        ring.ZIndex = 12
        ring.Parent = avatarHost
        corner(ring, 0).CornerRadius = UDim.new(1, 0)
        local ringGrad = Instance.new("UIGradient", ring)
        local function ringColors()
            local acc = T.Accent
            local hi = Color3.new(math.min(1, acc.R * 1.15 + 0.05), math.min(1, acc.G * 1.15 + 0.05), math.min(1, acc.B * 1.15 + 0.05))
            local lo = Color3.new(acc.R * 0.25, acc.G * 0.25, acc.B * 0.25)
            return ColorSequence.new({
                ColorSequenceKeypoint.new(0, lo),
                ColorSequenceKeypoint.new(0.18, hi),
                ColorSequenceKeypoint.new(0.36, lo),
                ColorSequenceKeypoint.new(0.54, hi),
                ColorSequenceKeypoint.new(0.72, lo),
                ColorSequenceKeypoint.new(0.90, hi),
                ColorSequenceKeypoint.new(1, lo),
            })
        end
        ringGrad.Color = ringColors()
        ringGrad.Rotation = 0
        bind(ring, function() ringGrad.Color = ringColors() end)

        local hold = Instance.new("Frame")
        hold.Name = "SidebarAvatarHold"
        hold.Size = UDim2.new(0, AVATAR_SIZE, 0, AVATAR_SIZE)
        hold.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
        hold.BorderSizePixel = 0
        hold.ZIndex = 13
        hold.Parent = avatarHost
        corner(hold, 0).CornerRadius = UDim.new(1, 0)
        local holdStroke = Instance.new("UIStroke", hold)
        holdStroke.Color = Color3.fromRGB(0, 0, 0)
        holdStroke.Thickness = 1.5
        holdStroke.Transparency = 0.2

        local av = Instance.new("ImageLabel")
        av.Name = "SidebarAvatar"
        av.Size = UDim2.new(1, -4, 1, -4)
        av.Position = UDim2.new(0, 2, 0, 2)
        av.BackgroundTransparency = 1
        av.Image = ""
        av.ZIndex = 14
        av.Parent = hold
        corner(av, 0).CornerRadius = UDim.new(1, 0)
        self.Avatar = av
        task.spawn(function()
            local ok, url = pcall(function()
                return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
            end)
            if ok and url and av and av.Parent then av.Image = url end
        end)

        local acc = 0
        track(RunService.Heartbeat:Connect(function(dt)
            if not avatarHost.Visible then return end
            if not ringGrad or not ringGrad.Parent then return end
            acc = acc + (dt or 0.016)
            if acc < 0.033 then return end
            local step = acc
            acc = 0
            ringGrad.Rotation = (ringGrad.Rotation + step * 140) % 360
        end))

        self._placeSidebarAvatar = function(show)
            local on = (show == true) and ((self.TabPos or "Left") == "Left") and (o.Avatar ~= false)
            avatarHost.Visible = on
            if not on then
                if (self.TabPos or "Left") == "Left" then
                    TabBar.Size = UDim2.new(0, TAB_BAR_W, 1, -12)
                end
                return
            end
            local barW = TAB_BAR_W
            local gap = 10
            local hostH = AVATAR_SIZE + 20
            avatarHost.Size = UDim2.new(0, barW, 0, hostH)
            avatarHost.Position = UDim2.new(0, 4, 1, -(hostH + 6))
            avatarHost.ZIndex = 6
            avatarHost.ClipsDescendants = false
            TabBar.Size = UDim2.new(0, TAB_BAR_W, 1, -(12 + hostH + gap))
            TabBar.Position = UDim2.new(0, 4, 0, 6)
            local ringS = AVATAR_SIZE + 8
            ring.Size = UDim2.new(0, ringS, 0, ringS)
            hold.Size = UDim2.new(0, AVATAR_SIZE, 0, AVATAR_SIZE)
            ring.Position = UDim2.new(0.5, -math.floor(ringS / 2), 0.5, -math.floor(ringS / 2))
            hold.Position = UDim2.new(0.5, -math.floor(AVATAR_SIZE / 2), 0.5, -math.floor(AVATAR_SIZE / 2))
        end
    end

    -- ═════ drag ═════
    do
        local dragging, dragStart, startPos = false, nil, nil
        titleBar.InputBegan:Connect(function(input)
            if self.Locked then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = Frame.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then dragging = false end
                end)
            end
        end)
        track(UIS.InputChanged:Connect(function(input)
            if not dragging then return end
            if self.Locked then dragging = false return end
            if not dragStart or not startPos then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                local d = input.Position - dragStart
                Frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end))
    end

    -- ═════ show / hide / minimize / close ═════
    local MinPill = Instance.new("Frame")
    MinPill.Name = "MinPill"
    MinPill.Visible = false
    MinPill.Active = true
    MinPill.ZIndex = 40
    MinPill.AnchorPoint = Vector2.new(0.5, 0)
    MinPill.Position = UDim2.new(0.5, 0, 0, 10)
    MinPill.Size = UDim2.new(0, 150, 0, 36)
    MinPill.BackgroundColor3 = Color3.fromRGB(6, 6, 6)
    MinPill.BackgroundTransparency = 0.02
    MinPill.BorderSizePixel = 0
    MinPill.Parent = gui
    corner(MinPill, 12)
    do
        local pst = Instance.new("UIStroke")
        pst.Color = WHITE
        pst.Thickness = 1.2
        pst.Transparency = 0.45
        pst.Parent = MinPill
    end
    do
        local l = Instance.new("TextLabel")
        l.Name = "MinPillTitle"
        l.Size = UDim2.new(1, 0, 1, 0)
        l.BackgroundTransparency = 1
        l.Text = o.PillText or "kyzen.vs"
        l.TextColor3 = T.Accent
        l.TextSize = 13
        l.Font = Enum.Font.GothamBlack
        l.Parent = MinPill
        pcall(function() Library:ApplyShinyText(l, 0.5) end)
        local b = Instance.new("TextButton")
        b.ZIndex = 41
        b.Size = UDim2.new(1, 0, 1, 0)
        b.BackgroundTransparency = 1
        b.Text = ""
        b.AutoButtonColor = false
        b.Active = true
        b.Parent = MinPill

        local pDrag, pMoved, pStart, pOrigin
        b.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                if self.Locked then return end
                pDrag = true; pMoved = false; pStart = i.Position; pOrigin = MinPill.Position
                i.Changed:Connect(function()
                    if i.UserInputState == Enum.UserInputState.End then pDrag = false end
                end)
            end
        end)
        local function pUpdate(i)
            if not pDrag or not pStart then return end
            local d = i.Position - pStart
            if math.abs(d.X) > 3 or math.abs(d.Y) > 3 then pMoved = true end
            MinPill.Position = UDim2.new(pOrigin.X.Scale, pOrigin.X.Offset + d.X, pOrigin.Y.Scale, pOrigin.Y.Offset + d.Y)
        end
        track(UIS.InputChanged:Connect(function(i)
            if self.Locked then pDrag = false return end
            if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then pUpdate(i) end
        end))
        b.MouseButton1Click:Connect(function()
            if pMoved then pMoved = false return end
            MinPill.Visible = false
            self:Show()
            self:_save()
        end)
    end
    self.MinPill = MinPill

    local function baseFrameLook()
        local glossy = Library.Style == "Glossy"
        return glossy and Color3.fromRGB(6, 14, 24) or (self._basicFrameColor or Color3.fromRGB(12, 12, 14)),
            glossy and 0.72 or 0.35
    end

    local function restoreFrameVisuals()
        local scale = Frame:FindFirstChildOfClass("UIScale")
        if scale then scale.Scale = self.Scale end
        local col, tr = baseFrameLook()
        Frame.BackgroundColor3 = col
        Frame.BackgroundTransparency = tr
        if self._hiddenSnapshot then
            for inst, bgT in pairs(self._hiddenSnapshot) do
                if inst and inst.Parent then pcall(function() inst.BackgroundTransparency = bgT end) end
            end
            self._hiddenSnapshot = nil
        end
        for _, d in ipairs(Frame:GetDescendants()) do
            if d:IsA("TextLabel") or d:IsA("TextButton") then
                pcall(function() d.TextTransparency = 0 end)
            end
        end
    end

    local function animateHide(thenFn)
        if Frame:GetAttribute("Closing") then return end
        Frame:SetAttribute("Closing", true)
        local scale = Frame:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", Frame)
        local startPos = Frame.Position
        local ti = TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        TweenService:Create(scale, ti, { Scale = self.Scale * 0.78 }):Play()
        TweenService:Create(Frame, ti, {
            Position = UDim2.new(startPos.X.Scale, startPos.X.Offset, startPos.Y.Scale, startPos.Y.Offset + 28),
            BackgroundTransparency = 0.7,
        }):Play()
        for _, d in ipairs(Frame:GetDescendants()) do
            if d:IsA("TextLabel") or d:IsA("TextButton") then
                pcall(function() TweenService:Create(d, TweenInfo.new(0.22), { TextTransparency = 1 }):Play() end)
            end
        end
        task.delay(0.34, function()
            Frame.Visible = false
            Frame:SetAttribute("Closing", false)
            Frame.Position = startPos
            restoreFrameVisuals()
            if thenFn then thenFn() end
        end)
    end

    local function animateShow()
        restoreFrameVisuals()
        Frame.Visible = true
        local scale = Frame:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", Frame)
        scale.Scale = self.Scale * 0.82
        local _, baseTr = baseFrameLook()
        Frame.BackgroundTransparency = 0.5
        local ti = TweenInfo.new(0.36, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        TweenService:Create(scale, ti, { Scale = self.Scale }):Play()
        TweenService:Create(Frame, ti, { BackgroundTransparency = baseTr }):Play()
        for _, d in ipairs(Frame:GetDescendants()) do
            if d:IsA("TextLabel") or d:IsA("TextButton") then
                pcall(function()
                    d.TextTransparency = 1
                    TweenService:Create(d, TweenInfo.new(0.28), { TextTransparency = 0 }):Play()
                end)
            end
        end
    end

    -- close: heavier fade (everything), restored on next Show()
    local function closeUI()
        if Frame:GetAttribute("Closing") then return end
        Frame:SetAttribute("Closing", true)
        self._hiddenSnapshot = {}
        local scale = Frame:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", Frame)
        local startPos = Frame.Position
        local ti = TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        TweenService:Create(scale, ti, { Scale = self.Scale * 0.72 }):Play()
        TweenService:Create(Frame, ti, {
            Position = UDim2.new(startPos.X.Scale, startPos.X.Offset, startPos.Y.Scale, startPos.Y.Offset + 40),
            BackgroundTransparency = 0.85,
        }):Play()
        for _, d in ipairs(Frame:GetDescendants()) do
            if d:IsA("GuiObject") and d ~= Frame then
                self._hiddenSnapshot[d] = d.BackgroundTransparency
                pcall(function()
                    TweenService:Create(d, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                        BackgroundTransparency = math.min(1, (d.BackgroundTransparency or 0) + 0.7),
                    }):Play()
                end)
                if d:IsA("TextLabel") or d:IsA("TextButton") then
                    pcall(function() TweenService:Create(d, TweenInfo.new(0.28), { TextTransparency = 1 }):Play() end)
                end
            end
        end
        task.delay(0.4, function()
            Frame.Visible = false
            Frame:SetAttribute("Closing", false)
            Frame.Position = startPos
            self.Visible = false
            restoreFrameVisuals()
        end)
    end

    function self:Show()
        MinPill.Visible = false
        self.Visible = true
        animateShow()
    end
    function self:Hide(thenFn)
        self.Visible = false
        animateHide(thenFn)
    end
    function self:Toggle()
        if self.Visible then self:Hide() else self:Show() end
    end
    function self:Minimize()
        self.Visible = false
        animateHide(function() MinPill.Visible = true end)
    end
    function self:Close() closeUI() end

    MinBtn.MouseButton1Click:Connect(function() self:Minimize(); self:_save() end)
    CloseBtn.MouseButton1Click:Connect(function() closeUI() end)

    -- ═════ keybind capture / dispatch ═════
    self._anyKeyListening = false
    track(UIS.InputBegan:Connect(function(input, gameProcessed)
        if self._anyKeyListening then
            local active = self._activeKB
            if active then
                local kc = input.KeyCode
                if kc == Enum.KeyCode.Escape then
                    self:_resetKeybindCapture(); self:_save(); return
                end
                local uit = input.UserInputType
                local mode = active:GetAttribute("BindMode") or "both"
                local isKb = (uit == Enum.UserInputType.Keyboard)
                local isGp = isGamepadInputType(uit)
                if (isKb or isGp) and kc ~= Enum.KeyCode.Unknown then
                    if isKb and mode == "controller" then return end
                    if isGp and mode == "keyboard" then return end
                    for _, item in ipairs(self._keybinds) do
                        if item.btn == active then
                            if isKb then item.entry.kb = kc else item.entry.gp = kc end
                            active.Text = Library._formatKeybindText(item.entry, mode)
                            active.TextColor3 = T.TextDim
                            self._activeKB = nil
                            self._anyKeyListening = false
                            if self._kbTimeout then task.cancel(self._kbTimeout); self._kbTimeout = nil end
                            if item.changed then pcall(item.changed, item.entry.kb, item.entry.gp) end
                            self:_save()
                            break
                        end
                    end
                end
            end
            return
        end
        if gameProcessed then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard and not isGamepadInputType(input.UserInputType) then return end
        local kc = input.KeyCode
        if kc == Enum.KeyCode.Unknown then return end
        for _, item in ipairs(self._keybinds) do
            local e = item.entry
            if (e.kb and e.kb == kc) or (e.gp and e.gp == kc) then
                if item.callback then task.spawn(item.callback) end
            end
        end
    end))

    -- ═════ public window API ═════
    function self:OnThemeChanged(fn) table.insert(self._themeListeners, fn) end

    function self:SetTheme(name)
        if not Library.Themes[name] then return end
        loadThemeColors(name)
        if Library.Style == "Basic" then
            self._basicFrameColor = T.Bg
            self._basicStrokeColor = T.Accent
            Frame.BackgroundColor3 = T.Bg
        else
            -- glossy keeps its own glass colours; theme only tints the glass edges
        end
        local st = Frame:FindFirstChild("MainStroke")
        if st and Library.Style == "Basic" then st.Color = T.Accent end
        if Library.Style == "Glossy" then
            pcall(applyGlassEdgeTheme)
        else
            pcall(function() self:_applyBackgroundTint() end)
        end
        refreshBinds()
        pcall(function() Library:RefreshShinyText() end)
        for _, fn in ipairs(self._themeListeners) do pcall(fn, name, T) end
        self:_save()
    end

    function self:SetStyle(style)
        applyUiStyle(style)
        self:_save()
    end

    function self:SetScale(v)
        v = tonumber(v)
        if not v then return end
        self.Scale = v
        uiScaleObj.Scale = v
    end

    function self:SetTitle(t) Title.Text = t end

    function self:Destroy()
        stopGlassEdgePulse()
        for _, c in ipairs(self._conns) do pcall(function() c:Disconnect() end) end
        self._conns = {}
        if self._activeKB then self:_resetKeybindCapture() end
        pcall(function() gui:Destroy() end)
        for i, w in ipairs(Library.Windows) do
            if w == self then table.remove(Library.Windows, i) break end
        end
    end

    -- initial style / layout ------------------------------------------------
    applyTabLayout(self.TabPos, true)
    applyUiStyle(Library.Style)
    if o.Scale == nil then uiScaleObj.Scale = 1 end

    return self
end

-- ════════════════════════════════════════════════════════════════
--  STATUS BAR  (the draggable "AUTO STEAL" progress pill)
-- ════════════════════════════════════════════════════════════════
--  local bar = Library:CreateStatusBar({ Window = Window, Title = "AUTO STEAL", Width = 300 })
--  bar:SetState("STEALING", true)   bar:SetProgress(0.5)
function Library:CreateStatusBar(o)
    o = o or {}
    local win = o.Window
    local name = o.Name or "ViciousStatusBar"

    for _, parent in ipairs({ player:FindFirstChild("PlayerGui"), (function()
        local ok, cg = pcall(function() return game:GetService("CoreGui") end)
        return ok and cg or nil
    end)(), (function()
        local ok, h = pcall(function() return gethui and gethui() end)
        return ok and h or nil
    end)() }) do
        if parent then
            pcall(function()
                local old = parent:FindFirstChild(name)
                if old then old:Destroy() end
            end)
        end
    end

    local accent = T.Accent
    local accentDark = Color3.new(accent.R * 0.45, accent.G * 0.45, accent.B * 0.55)

    local function accentGrad(t)
        local pulse = math.sin((t or tick()) * 0.7) * 0.14
        local aR = math.clamp(math.floor(accent.R * 255 * (1 + pulse)), 0, 255)
        local aG = math.clamp(math.floor(accent.G * 255 * (1 + pulse)), 0, 255)
        local aB = math.clamp(math.floor(accent.B * 255 * (1 + pulse)), 0, 255)
        local dR = math.clamp(math.floor(accentDark.R * 255 * (0.75 + pulse * 0.25)), 0, 255)
        local dG = math.clamp(math.floor(accentDark.G * 255 * (0.75 + pulse * 0.25)), 0, 255)
        local dB = math.clamp(math.floor(accentDark.B * 255 * (0.75 + pulse * 0.25)), 0, 255)
        return ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(dR, dG, dB)),
            ColorSequenceKeypoint.new(0.3, Color3.fromRGB(aR, aG, aB)),
            ColorSequenceKeypoint.new(0.6, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(0.82, Color3.fromRGB(aR, aG, aB)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(dR, dG, dB)),
        })
    end

    local SB_W = math.clamp(tonumber(o.Width) or 300, 200, 380)
    local SB_H = 46

    local sg = Instance.new("ScreenGui")
    sg.Name = name
    sg.ResetOnSpawn = false
    sg.DisplayOrder = 200
    sg.IgnoreGuiInset = true
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcall(function()
        if gethui then sg.Parent = gethui() else sg.Parent = player:WaitForChild("PlayerGui") end
    end)
    if not sg.Parent then sg.Parent = player:WaitForChild("PlayerGui") end

    local spFrame = Instance.new("Frame")
    spFrame.Name = "StealProgressGui"
    spFrame.Size = UDim2.new(0, SB_W, 0, SB_H)
    spFrame.Position = o.Position or UDim2.new(0.58, 0, 0.88, 0)
    spFrame.AnchorPoint = Vector2.new(0.5, 1)
    spFrame.BackgroundColor3 = Color3.fromRGB(4, 28, 52)
    spFrame.BackgroundTransparency = 0.46
    spFrame.BorderSizePixel = 0
    spFrame.Active = true
    spFrame.ZIndex = 20
    spFrame.ClipsDescendants = true
    spFrame.Parent = sg
    corner(spFrame, 10)

    local sbStroke = Instance.new("UIStroke", spFrame)
    sbStroke.Color = accent
    sbStroke.Thickness = 1.15
    sbStroke.Transparency = 0.46

    local sbBgGrad = Instance.new("UIGradient", spFrame)
    sbBgGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 93, 145)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(7, 43, 78)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(2, 22, 43)),
    })
    sbBgGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.08),
        NumberSequenceKeypoint.new(0.55, 0.22),
        NumberSequenceKeypoint.new(1, 0.34),
    })
    sbBgGrad.Rotation = 18

    local sideAccent = Instance.new("Frame", spFrame)
    sideAccent.Size = UDim2.new(0, 2, 0, 24)
    sideAccent.Position = UDim2.new(0, 0, 0.5, -12)
    sideAccent.BackgroundColor3 = accent
    sideAccent.BackgroundTransparency = 0.18
    sideAccent.BorderSizePixel = 0
    sideAccent.ZIndex = 22
    corner(sideAccent, 2)

    local dot = Instance.new("Frame", spFrame)
    dot.Size = UDim2.new(0, 6, 0, 6)
    dot.Position = UDim2.new(0, 12, 0, 11)
    dot.BackgroundColor3 = accentDark
    dot.BackgroundTransparency = 0.12
    dot.BorderSizePixel = 0
    dot.ZIndex = 22
    corner(dot, 4)

    local titleLbl = Instance.new("TextLabel", spFrame)
    titleLbl.Size = UDim2.new(0, 105, 0, 16)
    titleLbl.Position = UDim2.new(0, 24, 0, 5)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = o.Title or "AUTO STEAL"
    titleLbl.TextColor3 = Color3.fromRGB(215, 240, 255)
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = 10
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.ZIndex = 22
    local titleGrad = Instance.new("UIGradient", titleLbl)
    titleGrad.Color = accentGrad(0)

    local stateLbl = Instance.new("TextLabel", spFrame)
    stateLbl.Size = UDim2.new(0, 88, 0, 12)
    stateLbl.Position = UDim2.new(0, 12, 0, 22)
    stateLbl.BackgroundTransparency = 1
    stateLbl.Text = "OFF"
    stateLbl.TextColor3 = Color3.fromRGB(102, 158, 205)
    stateLbl.TextSize = 8
    stateLbl.Font = Enum.Font.GothamBold
    stateLbl.TextXAlignment = Enum.TextXAlignment.Left
    stateLbl.TextTruncate = Enum.TextTruncate.AtEnd
    stateLbl.ZIndex = 22

    local perfLbl = Instance.new("TextLabel", spFrame)
    perfLbl.Size = UDim2.new(0, 100, 0, 12)
    perfLbl.Position = UDim2.new(0.5, -50, 0, 22)
    perfLbl.BackgroundTransparency = 1
    perfLbl.Text = "FPS --  |  --ms"
    perfLbl.TextColor3 = Color3.fromRGB(130, 181, 220)
    perfLbl.TextSize = 8
    perfLbl.Font = Enum.Font.GothamMedium
    perfLbl.TextXAlignment = Enum.TextXAlignment.Center
    perfLbl.ZIndex = 22
    perfLbl.Visible = o.ShowPerf ~= false

    local pctLbl = Instance.new("TextLabel", spFrame)
    pctLbl.Size = UDim2.new(0, 44, 0, 14)
    pctLbl.Position = UDim2.new(1, -52, 0, 21)
    pctLbl.BackgroundTransparency = 1
    pctLbl.Text = "0%"
    pctLbl.TextColor3 = accent
    pctLbl.Font = Enum.Font.GothamBlack
    pctLbl.TextSize = 10
    pctLbl.TextXAlignment = Enum.TextXAlignment.Right
    pctLbl.ZIndex = 22

    local track = Instance.new("Frame", spFrame)
    track.Size = UDim2.new(1, -24, 0, 4)
    track.Position = UDim2.new(0, 12, 1, -8)
    track.BackgroundColor3 = Color3.fromRGB(16, 73, 111)
    track.BackgroundTransparency = 0.48
    track.BorderSizePixel = 0
    track.ZIndex = 21
    corner(track, 3)

    local fillLine = Instance.new("Frame", track)
    fillLine.Size = UDim2.new(0, 0, 1, 0)
    fillLine.BackgroundColor3 = accent
    fillLine.BackgroundTransparency = 0.1
    fillLine.BorderSizePixel = 0
    fillLine.ZIndex = 22
    corner(fillLine, 3)
    local fillGrad = Instance.new("UIGradient", fillLine)
    fillGrad.Color = accentGrad(0)

    local clickBtn = Instance.new("TextButton", spFrame)
    clickBtn.Size = UDim2.new(1, 0, 1, 0)
    clickBtn.BackgroundTransparency = 1
    clickBtn.Text = ""
    clickBtn.ZIndex = 30

    local obj = { Gui = sg, Frame = spFrame }
    local active, targetPct, lastPct = false, 0, 0
    local conns = {}

    local function applyColors()
        accent = T.Accent
        accentDark = Color3.new(accent.R * 0.45, accent.G * 0.45, accent.B * 0.55)
        sbStroke.Color = active and accent or accentDark
        sideAccent.BackgroundColor3 = accent
        fillLine.BackgroundColor3 = accent
        pctLbl.TextColor3 = accent
        titleGrad.Color = accentGrad(0)
        fillGrad.Color = accentGrad(0)
        dot.BackgroundColor3 = active and accent or accentDark
    end
    bind(spFrame, applyColors)

    function obj:SetState(text, isActive)
        active = isActive and true or false
        stateLbl.Text = tostring(text or "")
        stateLbl.TextColor3 = active and Color3.fromRGB(160, 218, 255) or Color3.fromRGB(102, 158, 205)
        dot.BackgroundColor3 = active and accent or accentDark
        sbStroke.Color = active and accent or accentDark
    end
    function obj:SetProgress(p) targetPct = math.clamp(tonumber(p) or 0, 0, 1) end
    function obj:SetTitle(t) titleLbl.Text = t end
    function obj:SetVisible(v) sg.Enabled = v and true or false end
    function obj:Destroy()
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        pcall(function() sg:Destroy() end)
    end

    -- smoothing + fps / ping read-out
    do
        local acc, frames, last, fpsSmooth, fpsVal = 0, 0, tick(), 0, 0
        table.insert(conns, RunService.Heartbeat:Connect(function(dt)
            acc = acc + (dt or 0.016)
            frames = frames + 1
            local now = tick()
            local elapsed = now - last
            if elapsed >= 0.4 then
                local instant = frames / math.max(elapsed, 0.001)
                fpsSmooth = (fpsSmooth <= 0) and instant or (fpsSmooth * 0.65 + instant * 0.35)
                fpsVal = math.clamp(math.floor(fpsSmooth + 0.5), 0, 999)
                frames = 0
                last = now
            end
            if targetPct <= 0 and lastPct <= 0.002 then
                if acc < 0.08 then return end
            elseif acc < 0.033 then
                return
            end
            acc = 0
            lastPct = lastPct + (targetPct - lastPct) * 0.82
            if math.abs(lastPct - targetPct) < 0.002 then lastPct = targetPct end
            fillLine.Size = UDim2.new(math.clamp(lastPct, 0, 1), 0, 1, 0)
            fillGrad.Color = accentGrad(tick())
            titleGrad.Color = accentGrad(tick())
            pctLbl.Text = math.floor(lastPct * 100 + 0.5) .. "%"
            if o.ShowPerf ~= false then
                local ping = 0
                pcall(function()
                    ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
                end)
                perfLbl.Text = "FPS " .. tostring(fpsVal) .. "  |  " .. tostring(ping) .. "ms"
            end
        end))
    end

    -- drag
    do
        local dragging, dragStart, startPos, wasDragged = false, nil, nil, false
        local function locked() return (win and win.Locked) or o.Locked == true end
        clickBtn.InputBegan:Connect(function(inp)
            if locked() then return end
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                wasDragged = false
                dragStart = inp.Position
                startPos = spFrame.Position
                inp.Changed:Connect(function()
                    if inp.UserInputState == Enum.UserInputState.End then
                        dragging = false
                        if o.OnMoved then pcall(o.OnMoved, spFrame.Position) end
                        if win then win:_save() end
                    end
                end)
            end
        end)
        table.insert(conns, UIS.InputChanged:Connect(function(inp)
            if locked() then dragging = false return end
            if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                local delta = inp.Position - dragStart
                if math.abs(delta.X) > 3 or math.abs(delta.Y) > 3 then wasDragged = true end
                spFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end))
        clickBtn.Activated:Connect(function()
            if wasDragged then wasDragged = false return end
            if o.OnClick then pcall(o.OnClick) end
        end)
    end

    return obj
end

-- ════════════════════════════════════════════════════════════════
--  FLOATING BUTTON  (the draggable on-screen "mobile" buttons)
-- ════════════════════════════════════════════════════════════════
--  local b = Library:CreateFloatingButton({ Text = "AIMBOT", Toggle = true,
--      Position = UDim2.new(0, 300, 0, 80), Callback = function(on) end })
local floatGui
local function getFloatGui(name)
    if floatGui and floatGui.Parent then return floatGui end
    local g = Instance.new("ScreenGui")
    g.Name = name or "ViciousFloatingButtons"
    g.ResetOnSpawn = false
    g.DisplayOrder = 15
    g.IgnoreGuiInset = true
    pcall(function() if syn and syn.protect_gui then syn.protect_gui(g) end end)
    if not pcall(function() g.Parent = game:GetService("CoreGui") end) then
        g.Parent = player:WaitForChild("PlayerGui")
    end
    floatGui = g
    return g
end

function Library:CreateFloatingButton(o)
    o = o or {}
    local win = o.Window
    local size = o.Size or Vector2.new(62, 48)
    local parent = o.Parent or getFloatGui()
    local isToggle = o.Toggle ~= false
    local isOn = false

    local btn = Instance.new("TextButton")
    btn.Name = "Btn_" .. tostring(o.Key or o.Text or "button")
    btn.Size = UDim2.new(0, size.X, 0, size.Y)
    btn.Position = o.Position or UDim2.new(0, 20, 0, 80)
    btn.BackgroundColor3 = T.Btn
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.TextColor3 = WHITE
    btn.TextSize = 10
    btn.Font = Enum.Font.GothamBlack
    btn.TextWrapped = true
    btn.BorderSizePixel = 0
    btn.ZIndex = 101
    btn.AutoButtonColor = false
    btn.Parent = parent

    local txtLbl = Instance.new("TextLabel")
    txtLbl.Name = "BtnText"
    txtLbl.Size = UDim2.new(1, -4, 1, -4)
    txtLbl.Position = UDim2.new(0, 2, 0, 2)
    txtLbl.BackgroundTransparency = 1
    txtLbl.Text = o.Text or "BUTTON"
    txtLbl.TextColor3 = WHITE
    txtLbl.TextSize = 10
    txtLbl.Font = Enum.Font.GothamBlack
    txtLbl.TextWrapped = true
    txtLbl.ZIndex = 102
    txtLbl.Parent = btn
    pcall(function() Library:ApplyShinyText(txtLbl, 0.55, true) end)

    corner(btn, 12)
    btn.TextStrokeTransparency = 1
    local stroke = Instance.new("UIStroke")
    stroke.Name = "BtnStroke"
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color = T.Accent
    stroke.Thickness = 1
    stroke.Transparency = 0.45
    stroke.Parent = btn

    local function btnOn()
        local a = T.Accent
        return Color3.new(
            math.clamp(a.R * 0.55 + 0.12, 0, 1),
            math.clamp(a.G * 0.55 + 0.12, 0, 1),
            math.clamp(a.B * 0.55 + 0.12, 0, 1)
        )
    end

    local function setOn(v)
        isOn = v and true or false
        stroke.Color = T.Accent
        if isOn then
            TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = btnOn(), BackgroundTransparency = 0.35 }):Play()
            stroke.Thickness = 1.6
            stroke.Transparency = 0.15
        else
            TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = T.Btn, BackgroundTransparency = 1 }):Play()
            stroke.Thickness = 1
            stroke.Transparency = 0.45
        end
    end
    bind(btn, function()
        stroke.Color = T.Accent
        if isOn then btn.BackgroundColor3 = btnOn() else btn.BackgroundColor3 = T.Btn end
    end)

    btn.MouseButton1Down:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.05), { BackgroundColor3 = btnOn(), BackgroundTransparency = 0.45 }):Play()
    end)
    btn.MouseButton1Up:Connect(function()
        if not isOn then
            TweenService:Create(btn, TweenInfo.new(0.1), { BackgroundColor3 = T.Btn, BackgroundTransparency = 1 }):Play()
        end
    end)

    local dragging, dragStart, startPos = false, nil, nil
    local function locked() return (win and win.Locked) or o.Locked == true end
    btn.InputBegan:Connect(function(input)
        if locked() then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = btn.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if o.OnMoved then pcall(o.OnMoved, btn.Position) end
                end
            end)
        end
    end)
    btn.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            btn.Position = UDim2.new(0, startPos.X.Offset + delta.X, 0, startPos.Y.Offset + delta.Y)
        end
    end)
    local lockConn = UIS.InputChanged:Connect(function()
        if dragging and locked() then dragging = false end
    end)

    btn.Activated:Connect(function()
        if isToggle then setOn(not isOn) end
        if o.Callback then o.Callback(isOn) end
    end)

    local obj = { Button = btn, Label = txtLbl }
    function obj:SetOn(v) setOn(v) end
    function obj:Get() return isOn end
    function obj:SetText(t) txtLbl.Text = t end
    function obj:Destroy()
        pcall(function() lockConn:Disconnect() end)
        pcall(function() btn:Destroy() end)
    end
    return obj
end

function Library:Destroy()
    for i = #Library.Windows, 1, -1 do
        local w = Library.Windows[i]
        if w and w.Destroy then w:Destroy() end
    end
    if self._shinyMasterConn then
        pcall(function() self._shinyMasterConn:Disconnect() end)
        self._shinyMasterConn = nil
    end
    if floatGui then pcall(function() floatGui:Destroy() end); floatGui = nil end
end

return Library
