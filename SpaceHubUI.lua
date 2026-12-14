--[[
    ╔══════════════════════════════════════════════════════════════╗
    ║  SpaceHubUI  -  UI Library (สกัดจากสคริปต์ Space Hub Duel)   ║
    ╚══════════════════════════════════════════════════════════════╝

    มีเฉพาะส่วน UI เท่านั้น (ไม่มีโค้ดฟีเจอร์เกม / webhook / loadstring ใดๆ)

    Layouts (หน้าต่างหลัก 4 แบบ เหมือนต้นฉบับ V1-V4):
        "Flat"     = V1  หน้าเดียวเลื่อนลง (โค้งมน 26)
        "Sidebar"  = V2  (RaVe) แท็บด้านขวา + รูปโปรไฟล์
        "Bottom"   = V3  แท็บด้านล่าง + header art
        "Rail"     = V4  แท็บแนวตั้งด้านขวา (Clean Hub)

    Row styles:
        "Classic"  = แถวแบบ V1 (addToggleRow / addInputRow ...)
        "Card"     = แถวแบบ V2 (toggleRow / inputRow ... มี accent bar)

    ตัวอย่างการใช้งานดูที่ไฟล์ SpaceHubUI_Example.lua
]]

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService  = game:GetService("HttpService")
local GuiService   = game:GetService("GuiService")
local Stats        = game:GetService("Stats")
local CoreGui      = game:GetService("CoreGui")

local LP = Players.LocalPlayer

local Library = {}
Library.__index = Library
Library.Version = "1.0.0"

Library.Config = {
    RecolorAllText = true,   -- เหมือน applyAccentColor ในต้นฉบับ: เปลี่ยนสีตัวอักษรทุกตัวพร้อมกัน
    GuiParent      = nil,    -- ค่าเริ่มต้น = PlayerGui
    ProgressParent = nil,    -- ค่าเริ่มต้น = CoreGui (ถ้าไม่ได้ จะใช้ PlayerGui)
}

Library.Backgrounds = {
    "76835310118322",
    "114138477258742",
    "128490869357075",
    "114608427279807",
    "115887697595024",
}
Library.BackgroundIndex = 1
Library.TextColor       = Color3.fromRGB(255, 255, 255)
Library.SharedPosition  = nil
Library.Assets = {
    V3Art  = "138886580032113",   -- รูป header ของ layout "Bottom"
    Glow   = "108037416708175",
}

Library.Windows = {}
Library.Panels  = {}
Library.Flags   = {}
Library._roots  = {}
Library._bgListeners = {}

-- ───────────────────────── Theme ─────────────────────────
local C = {
    bg        = Color3.fromRGB(3, 3, 4),
    bgDark    = Color3.fromRGB(5, 5, 7),
    row       = Color3.fromRGB(10, 10, 13),
    input     = Color3.fromRGB(15, 15, 18),
    white     = Color3.fromRGB(255, 255, 255),
    whiteDim  = Color3.fromRGB(180, 185, 195),
    whiteDark = Color3.fromRGB(35, 35, 40),
    text      = Color3.fromRGB(242, 242, 245),
    textDim   = Color3.fromRGB(170, 175, 185),
    textMuted = Color3.fromRGB(100, 105, 115),
    divider   = Color3.fromRGB(38, 38, 44),
    accent    = Color3.fromRGB(255, 255, 255),
    accentDim = Color3.fromRGB(185, 185, 190),
    green     = Color3.fromRGB(255, 255, 255),
}
Library.Theme = C

-- ค่าสีของ style แบบ Card (V2)
local ACCENT       = Color3.fromRGB(255, 255, 255)
local BG_DARK      = Color3.fromRGB(10, 11, 13)
local ROW_BG       = Color3.fromRGB(16, 17, 20)
local CARD_STROKE  = Color3.fromRGB(34, 37, 43)
local TEXT_WHITE   = Color3.fromRGB(255, 255, 255)
local TEXT_PRIMARY = Color3.fromRGB(238, 238, 238)
local TEXT_DIM     = Color3.fromRGB(125, 125, 125)
local TEXT_SECTION = Color3.fromRGB(200, 205, 215)
local BTN_BG       = Color3.fromRGB(18, 18, 18)
local TOGGLE_OFF   = Color3.fromRGB(40, 40, 40)
local TOGGLE_KNOB  = Color3.fromRGB(185, 185, 185)
local KNOB_ON      = Color3.fromRGB(12, 12, 12)
local GRAD_TOP     = Color3.fromRGB(20, 21, 25)
local GRAD_BOT     = Color3.fromRGB(13, 14, 17)

local TWEEN_FAST = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_MED  = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

-- ───────────────────────── Helpers ─────────────────────────
local function new(class, props, parent)
    local inst = Instance.new(class)
    if props then
        for k, v in pairs(props) do inst[k] = v end
    end
    if parent then inst.Parent = parent end
    return inst
end

local function corner(p, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 10)
    c.Parent = p
    return c
end

local function stroke(p, col, t)
    local s = Instance.new("UIStroke")
    s.Color = col or C.divider
    s.Thickness = t or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = p
    return s
end

local function tw(obj, props, t, sty, dir)
    TweenService:Create(obj, TweenInfo.new(t or 0.18, sty or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props):Play()
end

local function safeCall(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, err = pcall(fn, ...)
    if not ok then warn("[SpaceHubUI] " .. tostring(err)) end
end

local function responsiveSize(defaultWidth, defaultHeight)
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
    local compact = (UIS.TouchEnabled and not UIS.KeyboardEnabled) or viewport.X <= 700
    if not compact then return defaultWidth, defaultHeight end
    local width  = math.min(defaultWidth,  math.max(220, viewport.X - 32))
    local height = math.min(defaultHeight, math.max(300, viewport.Y - 24))
    return width, height
end

local function isMobile()
    return UIS.TouchEnabled and not UIS.KeyboardEnabled
end

local function guiParent()
    return Library.Config.GuiParent or LP:WaitForChild("PlayerGui")
end

local function newScreenGui(name, props, parent)
    parent = parent or guiParent()
    local old = parent:FindFirstChild(name)
    if old then old:Destroy() end
    local gui = Instance.new("ScreenGui")
    gui.Name = name
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    if props then
        for k, v in pairs(props) do gui[k] = v end
    end
    gui.Parent = parent
    table.insert(Library._roots, gui)
    return gui
end

-- ลากหน้าต่าง (เหมือน makeDraggable ต้นฉบับ + รองรับ clamp / callback)
local function makeDraggable(handle, target, onMove, clampFn)
    target = target or handle
    local dragging, dragStart, startPos, dragInput = false, nil, nil, nil
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    local conn
    conn = UIS.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local d = input.Position - dragStart
            local pos = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            if clampFn then pos = clampFn(pos) end
            target.Position = pos
            if onMove then onMove(pos) end
        end
    end)
    handle.Destroying:Connect(function()
        if conn then conn:Disconnect() end
    end)
end

-- ───────────────────────── สีตัวอักษร / accent ─────────────────────────
local TEXT_CLASSES = { TextLabel = true, TextButton = true, TextBox = true }

local function recolor(root)
    if not Library.Config.RecolorAllText then return end
    local color = Library.TextColor
    if TEXT_CLASSES[root.ClassName] then root.TextColor3 = color end
    for _, o in ipairs(root:GetDescendants()) do
        if TEXT_CLASSES[o.ClassName] then o.TextColor3 = color end
    end
end
Library._Recolor = recolor

-- เหมือน applyAccentColor ในต้นฉบับ
function Library:SetTextColor(color)
    if typeof(color) ~= "Color3" then return end
    Library.TextColor = color
    C.text = color
    for i = #Library._roots, 1, -1 do
        local root = Library._roots[i]
        if root.Parent then recolor(root) else table.remove(Library._roots, i) end
    end
    if Library.OnTextColorChanged then safeCall(Library.OnTextColorChanged, color) end
end
Library.SetAccentColor = Library.SetTextColor

-- ───────────────────────── Backgrounds ─────────────────────────
function Library:SetBackgrounds(list)
    Library.Backgrounds = list or {}
end

function Library:SetBackground(index)
    index = math.clamp(index or 0, 0, #Library.Backgrounds)
    Library.BackgroundIndex = index
    local id = Library.Backgrounds[index]
    for _, w in ipairs(Library.Windows) do w:_ApplyBackground(id) end
    for _, p in ipairs(Library.Panels)  do p:_ApplyBackground(id) end
    for _, fn in ipairs(Library._bgListeners) do safeCall(fn, index, id) end
    if Library.OnBackgroundChanged then safeCall(Library.OnBackgroundChanged, index, id) end
end

-- ───────────────────────── Key listening / Hotkeys ─────────────────────────
local KeyListen = { cb = nil, label = nil, active = false, previousText = nil, prevBg = nil, prevTrans = nil }

local KEY_DISPLAY_ALIASES = {
    ButtonA = "A", ButtonB = "B", ButtonX = "X", ButtonY = "Y",
    ButtonR1 = "RB", ButtonR2 = "RT", ButtonL1 = "LB", ButtonL2 = "LT",
    DPadUp = "D↑", DPadDown = "D↓", DPadLeft = "D←", DPadRight = "D→",
    ButtonStart = "▶", ButtonSelect = "◀", ButtonR3 = "RS", ButtonL3 = "LS",
    Thumbstick1 = "L3", Thumbstick2 = "R3",
    CapsLock = "CapsLock",
    LeftControl = "Ctrl", RightControl = "Ctrl",
    LeftAlt = "Alt", RightAlt = "Alt",
}

local function prettyKeyName(keyCode)
    if not keyCode then return "None" end
    local raw = keyCode.Name
    return KEY_DISPLAY_ALIASES[raw] or raw
end
Library.PrettyKeyName = prettyKeyName

local function cancelKeyListen()
    local lbl = KeyListen.label
    if lbl then
        if lbl.Parent then
            if KeyListen.previousText then lbl.Text = KeyListen.previousText end
            if KeyListen.prevBg then lbl.BackgroundColor3 = KeyListen.prevBg end
            if KeyListen.prevTrans then lbl.BackgroundTransparency = KeyListen.prevTrans end
        end
    end
    KeyListen.cb, KeyListen.label, KeyListen.active = nil, nil, false
    KeyListen.previousText, KeyListen.prevBg, KeyListen.prevTrans = nil, nil, nil
end

local function startKeyListen(labelBtn, onKeySet)
    cancelKeyListen()
    KeyListen.cb = onKeySet
    KeyListen.label = labelBtn
    KeyListen.active = true
    KeyListen.previousText = labelBtn.Text
    KeyListen.prevBg = labelBtn.BackgroundColor3
    KeyListen.prevTrans = labelBtn.BackgroundTransparency
    labelBtn.Text = "..."
    labelBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    labelBtn.BackgroundTransparency = 0.3

    local captureId = labelBtn
    task.delay(8, function()
        if KeyListen.label == captureId and KeyListen.active then
            cancelKeyListen()
        end
    end)
end
Library.StartKeyListen = startKeyListen

local Hotkeys = {}   -- { Get = fn -> KeyCode, Fire = fn, Dead = bool }

local function registerHotkey(getKey, fire)
    local entry = { Get = getKey, Fire = fire, Dead = false }
    table.insert(Hotkeys, entry)
    return entry
end

local IGNORED_KEYS = {
    [Enum.KeyCode.Unknown]   = true,
    [Enum.KeyCode.LeftShift] = true,
    [Enum.KeyCode.RightShift] = true,
    [Enum.KeyCode.LeftMeta]  = true,
    [Enum.KeyCode.RightMeta] = true,
    [Enum.KeyCode.Tab]       = true,
}

UIS.InputBegan:Connect(function(input, gp)
    if KeyListen.active then
        local ut = input.UserInputType
        if ut ~= Enum.UserInputType.Keyboard and ut ~= Enum.UserInputType.Gamepad1 and ut ~= Enum.UserInputType.Gamepad2 then return end
        local key = input.KeyCode
        if IGNORED_KEYS[key] and key ~= Enum.KeyCode.CapsLock then return end
        if key == Enum.KeyCode.Escape then cancelKeyListen() return end
        local cb, lbl = KeyListen.cb, KeyListen.label
        local prevBg, prevTrans = KeyListen.prevBg, KeyListen.prevTrans
        KeyListen.cb, KeyListen.label, KeyListen.active = nil, nil, false
        KeyListen.previousText, KeyListen.prevBg, KeyListen.prevTrans = nil, nil, nil
        if lbl and lbl.Parent then
            lbl.Text = prettyKeyName(key)
            if prevBg then lbl.BackgroundColor3 = prevBg end
            if prevTrans then lbl.BackgroundTransparency = prevTrans end
        end
        if cb then task.spawn(cb, key) end
        return
    end

    local kc = input.KeyCode
    if kc == Enum.KeyCode.Unknown then return end
    if gp and kc ~= Enum.KeyCode.Space then return end
    for i = #Hotkeys, 1, -1 do
        local h = Hotkeys[i]
        if h.Dead then
            table.remove(Hotkeys, i)
        elseif h.Get() == kc then
            task.spawn(h.Fire)
        end
    end
end)

-- ───────────────────────── Notifications ─────────────────────────
function Library:Notify(text, dur)
    dur = dur or 3
    if not Library._notifFrame or not Library._notifFrame.Parent then
        local gui = newScreenGui("SpaceHubNotifications", { DisplayOrder = 1000 })
        local frame = new("Frame", {
            Position = UDim2.new(1, -262, 1, -396),
            Size = UDim2.new(0, 250, 0, 380),
            BackgroundTransparency = 1,
        }, gui)
        local l = new("UIListLayout", {
            Padding = UDim.new(0, 8),
            VerticalAlignment = Enum.VerticalAlignment.Bottom,
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, frame)
        Library._notifFrame = frame
    end
    local n = new("Frame", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = Color3.fromRGB(5, 5, 7),
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
    }, Library._notifFrame)
    corner(n, 10)
    local ns = new("UIStroke", { Color = ACCENT, Transparency = 0.5 }, n)
    local nl = new("TextLabel", {
        Size = UDim2.new(1, -16, 1, 0), Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1, Text = text, TextColor3 = TEXT_PRIMARY,
        TextSize = 11, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left,
    }, n)
    recolor(nl)
    task.delay(dur, function()
        if not n.Parent then return end
        TweenService:Create(n,  TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
        TweenService:Create(nl, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
        TweenService:Create(ns, TweenInfo.new(0.4), { Transparency = 1 }):Play()
        task.delay(0.45, function() n:Destroy() end)
    end)
end

-- ═════════════════════════════════════════════════════════════════
--  Components
-- ═════════════════════════════════════════════════════════════════
local Classic, Card = {}, {}

local function baseObject(tab, cfg, inst, typ)
    local obj = { Instance = inst, Type = typ, Tab = tab }
    function obj:SetVisible(v) inst.Visible = v end
    function obj:Destroy()
        if self._hotkey then self._hotkey.Dead = true end
        inst:Destroy()
    end
    if cfg.Flag then Library.Flags[cfg.Flag] = obj end
    table.insert(tab.Elements, obj)
    return obj
end

-- ───────────── helpers: Classic (V1) ─────────────
local function classicRow(tab, order, height, withStroke)
    local Row = new("Frame", {
        Name = "Frame", ZIndex = 4, LayoutOrder = order,
        Size = UDim2.new(1, 0, 0, height or 40),
        BackgroundColor3 = Color3.fromRGB(18, 18, 18),
        BackgroundTransparency = 0.5, BorderSizePixel = 0,
    }, tab.Page)
    corner(Row, 10)
    if withStroke then stroke(Row, Color3.fromRGB(28, 28, 34), 1) end
    return Row
end

local function classicLabel(Row, text, x, size)
    return new("TextLabel", {
        Name = "TextLabel", ZIndex = 5,
        Position = UDim2.new(0, x or 12, 0.5, -9),
        Size = size or UDim2.new(0.5, 0, 0, 16),
        BackgroundTransparency = 1, Text = text or "",
        TextColor3 = Color3.fromRGB(255, 255, 255), TextSize = 12,
        Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left,
    }, Row)
end

local function classicBtn(Row, pos, size, text, textSize, bg, bgTrans, txtColor)
    local b = new("TextButton", {
        ZIndex = 6, Position = pos, Size = size,
        BackgroundColor3 = bg or Color3.fromRGB(254, 254, 254),
        BackgroundTransparency = bgTrans or 0.5, BorderSizePixel = 0,
        Text = text, TextColor3 = txtColor or Color3.fromRGB(0, 0, 0),
        TextSize = textSize, Font = Enum.Font.GothamBold, AutoButtonColor = false,
    }, Row)
    corner(b, 6)
    return b
end

function Classic.Section(tab, cfg, order)
    local f = new("Frame", {
        Name = "Frame", LayoutOrder = order, Size = UDim2.new(1, 0, 0, 34),
        BackgroundTransparency = 1, BorderSizePixel = 0,
    }, tab.Page)
    local lbl = new("TextLabel", {
        Name = "TextLabel", ZIndex = 4, Position = UDim2.new(0, 0, 0, 6),
        Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = cfg.Name or "",
        TextColor3 = Color3.fromRGB(254, 254, 254), TextSize = 13, Font = Enum.Font.GothamBlack,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
    }, f)
    new("Frame", {
        ZIndex = 3, Position = UDim2.new(0, 0, 0, 30), Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Color3.fromRGB(254, 254, 254), BackgroundTransparency = 0.85, BorderSizePixel = 0,
    }, f)
    local obj = baseObject(tab, cfg, f, "Section")
    function obj:SetText(t) lbl.Text = t end
    return obj
end

function Classic.Input(tab, cfg, order)
    local Row = classicRow(tab, order, 40, false)
    classicLabel(Row, cfg.Name)
    local Box = new("Frame", {
        Name = "Box", ZIndex = 6, Position = UDim2.new(1, -66, 0.5, -12), Size = UDim2.new(0, 54, 0, 24),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.5, BorderSizePixel = 0,
    }, Row)
    corner(Box, 6)
    stroke(Box, Color3.fromRGB(254, 254, 254), 1.4)
    local numeric = cfg.Numeric ~= false
    local Tb = new("TextBox", {
        Name = "TextBox", ZIndex = 7, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        Text = tostring(cfg.Default or ""), TextColor3 = Color3.fromRGB(255, 255, 255), TextSize = 12,
        Font = Enum.Font.GothamBold, ClearTextOnFocus = false,
    }, Box)
    local obj = baseObject(tab, cfg, Row, "Input")
    obj.Value = cfg.Default
    obj.TextBox = Tb
    Tb.FocusLost:Connect(function()
        if numeric then
            local n = tonumber(Tb.Text)
            if n then
                if cfg.Integer then n = math.floor(n) end
                if cfg.Min then n = math.max(cfg.Min, n) end
                if cfg.Max then n = math.min(cfg.Max, n) end
                obj.Value = n
                Tb.Text = tostring(n)
                safeCall(cfg.Callback, n)
            else
                Tb.Text = tostring(obj.Value or "")
            end
        else
            obj.Value = Tb.Text
            safeCall(cfg.Callback, Tb.Text)
        end
    end)
    function obj:Get() return obj.Value end
    function obj:Set(v, silent)
        obj.Value = v
        Tb.Text = tostring(v)
        if not silent then safeCall(cfg.Callback, v) end
    end
    return obj
end

function Classic.Toggle(tab, cfg, order)
    local Row = classicRow(tab, order, 40, true)
    local obj = baseObject(tab, cfg, Row, "Toggle")
    obj.Value = cfg.Default and true or false
    obj.Key = cfg.Keybind
    local labelX = 12
    local keyBtn
    if cfg.Keybind then
        keyBtn = new("TextButton", {
            Name = "Keybind", ZIndex = 10, Position = UDim2.new(0, 12, 0.5, -12), Size = UDim2.new(0, 40, 0, 24),
            BackgroundColor3 = Color3.fromRGB(254, 254, 254), BackgroundTransparency = 0.5, BorderSizePixel = 0,
            Text = prettyKeyName(cfg.Keybind), TextColor3 = Color3.fromRGB(0, 0, 0), TextSize = 10,
            Font = Enum.Font.GothamBold,
        }, Row)
        corner(keyBtn, 6)
        keyBtn.MouseButton1Click:Connect(function()
            startKeyListen(keyBtn, function(newKey)
                obj.Key = newKey
                keyBtn.Text = prettyKeyName(newKey)
                safeCall(cfg.OnKeyChanged, newKey)
            end)
        end)
        labelX = 60
    end
    classicLabel(Row, cfg.Name, labelX, UDim2.new(0.55, 0, 0, 16))
    local Track = new("Frame", {
        Name = "Track", ZIndex = 6, Position = UDim2.new(1, -48, 0.5, -9), Size = UDim2.new(0, 36, 0, 18),
        BackgroundColor3 = Color3.fromRGB(40, 40, 40), BackgroundTransparency = 0.5, BorderSizePixel = 0,
    }, Row)
    corner(Track, 18)
    stroke(Track, Color3.fromRGB(70, 70, 70), 1)
    local Knob = new("Frame", {
        Name = "Knob", ZIndex = 7, Size = UDim2.new(0, 14, 0, 14),
        BackgroundColor3 = Color3.fromRGB(120, 120, 120), BackgroundTransparency = 0.5, BorderSizePixel = 0,
    }, Track)
    corner(Knob, 14)
    local function setV(on)
        obj.Value = on
        Track.BackgroundColor3 = on and Color3.fromRGB(254, 254, 254) or Color3.fromRGB(40, 40, 40)
        Track.BackgroundTransparency = on and 0.2 or 0.5
        Knob.BackgroundColor3 = on and Color3.fromRGB(20, 20, 20) or Color3.fromRGB(120, 120, 120)
        Knob.Position = on and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
    end
    setV(obj.Value)
    local Btn = new("TextButton", {
        Name = "TextButton", ZIndex = 8, BackgroundTransparency = 1, Text = "",
        Position = cfg.Keybind and UDim2.new(0, 58, 0, 0) or UDim2.new(0, 0, 0, 0),
        Size = cfg.Keybind and UDim2.new(1, -58, 1, 0) or UDim2.new(1, 0, 1, 0),
    }, Row)
    function obj:Set(v, silent)
        v = v and true or false
        setV(v)
        if not silent then safeCall(cfg.Callback, v) end
    end
    function obj:Get() return obj.Value end
    function obj:Toggle() obj:Set(not obj.Value) end
    function obj:SetKey(k)
        obj.Key = k
        if keyBtn then keyBtn.Text = prettyKeyName(k) end
    end
    function obj:Attach() end
    Btn.MouseButton1Click:Connect(function() obj:Toggle() end)
    if cfg.Keybind then
        obj._hotkey = registerHotkey(function() return obj.Key end, function() obj:Toggle() end)
    end
    return obj
end

function Classic.Selector(tab, cfg, order)
    local Row = classicRow(tab, order, 40, true)
    classicLabel(Row, cfg.Name, 12, UDim2.new(1, -152, 0, 16))
    local options = cfg.Options or {}
    local Btn = classicBtn(Row, UDim2.new(1, -70, 0.5, -12), UDim2.new(0, 58, 0, 24), "", 11)
    local obj = baseObject(tab, cfg, Row, "Selector")
    obj.Value = cfg.Default or options[1]
    local function setV(v) obj.Value = v; Btn.Text = tostring(v) end
    setV(obj.Value)
    Btn.MouseButton1Click:Connect(function()
        local index = table.find(options, obj.Value) or 1
        local nextValue = options[index % #options + 1]
        setV(nextValue)
        safeCall(cfg.Callback, nextValue)
    end)
    function obj:Set(v, silent) setV(v) if not silent then safeCall(cfg.Callback, v) end end
    function obj:Get() return obj.Value end
    return obj
end

function Classic.ModeSelector(tab, cfg, order)
    cfg.Options = { cfg.Left or "Normal", cfg.Right or "Carry" }
    return Classic.Selector(tab, cfg, order)
end

function Classic.Dropdown(tab, cfg, order)
    return Classic.Cycle(tab, cfg, order)
end

function Classic.Action(tab, cfg, order)
    local Row = classicRow(tab, order, 40, true)
    classicLabel(Row, cfg.Name)
    local hasKey = cfg.Keybind ~= nil
    local Action = classicBtn(Row,
        hasKey and UDim2.new(1, -134, 0.5, -12) or UDim2.new(1, -70, 0.5, -12),
        UDim2.new(0, 58, 0, 24), cfg.ButtonText or "RUN", 10)
    Action.Name = "ActionButton"
    local obj = baseObject(tab, cfg, Row, "Action")
    obj.Key = cfg.Keybind
    function obj:Fire() safeCall(cfg.Callback) end
    Action.MouseButton1Click:Connect(function() obj:Fire() end)
    if hasKey then
        local Key = classicBtn(Row, UDim2.new(1, -70, 0.5, -12), UDim2.new(0, 58, 0, 24),
            prettyKeyName(cfg.Keybind), 10, Color3.fromRGB(30, 30, 30), 0.5, Color3.fromRGB(165, 165, 170))
        Key.Name = "Keybind"
        Key.MouseButton1Click:Connect(function()
            startKeyListen(Key, function(newKey)
                obj.Key = newKey
                Key.Text = prettyKeyName(newKey)
                safeCall(cfg.OnKeyChanged, newKey)
            end)
        end)
        function obj:SetKey(k) obj.Key = k Key.Text = prettyKeyName(k) end
        obj._hotkey = registerHotkey(function() return obj.Key end, function() obj:Fire() end)
    end
    return obj
end

function Classic.Button(tab, cfg, order)
    cfg.Keybind = nil
    return Classic.Action(tab, cfg, order)
end

function Classic.Cycle(tab, cfg, order)
    local Row = classicRow(tab, order, 40, true)
    classicLabel(Row, cfg.Name)
    local options = cfg.Options
    local obj = baseObject(tab, cfg, Row, "Cycle")
    obj.Value = cfg.Default or cfg.Value or (options and options[1]) or ""
    local Btn = classicBtn(Row, UDim2.new(1, -70, 0.5, -12), UDim2.new(0, 58, 0, 24), tostring(obj.Value), 10)
    Btn.MouseButton1Click:Connect(function()
        local newValue
        if cfg.OnCycle then
            local ok, res = pcall(cfg.OnCycle)
            if ok then newValue = res else warn("[SpaceHubUI] " .. tostring(res)) end
        elseif options then
            local index = table.find(options, obj.Value) or 0
            newValue = options[index % #options + 1]
            safeCall(cfg.Callback, newValue)
        end
        if newValue ~= nil then obj.Value = newValue Btn.Text = tostring(newValue) end
    end)
    function obj:Set(v, silent)
        obj.Value = v
        Btn.Text = tostring(v)
        if not silent and options then safeCall(cfg.Callback, v) end
    end
    function obj:Get() return obj.Value end
    obj.Button = Btn
    return obj
end

-- แถวสไตล์ "settings" ของ V1 (โปร่งใส 0.6, โค้ง 8)
local function settingsRow(tab, order, height)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = C.row, BackgroundTransparency = 0.6,
        BorderSizePixel = 0, LayoutOrder = order,
    }, tab.Page)
    corner(row, 8)
    stroke(row, C.divider, 0.5)
    return row
end

function Classic.Keybind(tab, cfg, order)
    local row = settingsRow(tab, order, 38)
    new("TextLabel", {
        Size = UDim2.new(0.6, 0, 0, 14), Position = UDim2.new(0, 10, 0, 7), BackgroundTransparency = 1,
        Text = cfg.Name or "Keybind", TextColor3 = C.text, TextSize = 10, Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local btn = new("TextButton", {
        Size = UDim2.new(0, 40, 0, 20), Position = UDim2.new(1, -48, 0.5, -10),
        BackgroundColor3 = C.accent, BackgroundTransparency = 0.5, BorderSizePixel = 0,
        Text = prettyKeyName(cfg.Default), TextColor3 = C.text, TextSize = 8, Font = Enum.Font.GothamBold,
    }, row)
    corner(btn, 4)
    local obj = baseObject(tab, cfg, row, "Keybind")
    obj.Key = cfg.Default
    btn.MouseButton1Click:Connect(function()
        startKeyListen(btn, function(newKey)
            obj.Key = newKey
            btn.Text = prettyKeyName(newKey)
            safeCall(cfg.Callback, newKey)
        end)
    end)
    local hover = new("TextButton", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 0,
    }, row)
    hover.MouseEnter:Connect(function() tw(row, { BackgroundTransparency = 0.3 }) end)
    hover.MouseLeave:Connect(function() tw(row, { BackgroundTransparency = 0.6 }) end)
    function obj:Set(k, silent)
        obj.Key = k
        btn.Text = prettyKeyName(k)
        if not silent then safeCall(cfg.Callback, k) end
    end
    function obj:Get() return obj.Key end
    if cfg.OnPress then
        obj._hotkey = registerHotkey(function() return obj.Key end, function() safeCall(cfg.OnPress) end)
    end
    return obj
end

function Classic.Stepper(tab, cfg, order)
    local row = settingsRow(tab, order, 44)
    local min, max, step = cfg.Min or 0, cfg.Max or 100, cfg.Step or 1
    local decimals = cfg.Decimals or 2
    local fmt = cfg.Format or "%.2fx"
    local obj = baseObject(tab, cfg, row, "Stepper")
    obj.Value = cfg.Default or min
    new("TextLabel", {
        Position = UDim2.new(0, 13, 0, 0), Size = UDim2.new(0.43, 0, 0, 44), BackgroundTransparency = 1,
        Text = cfg.Name or "", TextColor3 = C.text, TextSize = 10, Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local function mk(text, x)
        local b = new("TextButton", {
            Position = UDim2.new(1, x, 0, 8), Size = UDim2.new(0, 29, 0, 27), BackgroundColor3 = C.input,
            BackgroundTransparency = 0.25, BorderSizePixel = 0, Text = text, TextColor3 = C.text,
            TextSize = 13, Font = Enum.Font.GothamBold, AutoButtonColor = false,
        }, row)
        corner(b, 7)
        stroke(b, C.divider, 0.5)
        return b
    end
    local minus = mk("-", -174)
    local valueLabel = new("TextLabel", {
        Position = UDim2.new(1, -141, 0, 8), Size = UDim2.new(0, 102, 0, 27), BackgroundColor3 = C.input,
        BackgroundTransparency = 0.25, BorderSizePixel = 0, TextColor3 = C.text, TextSize = 10,
        Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, row)
    corner(valueLabel, 7)
    stroke(valueLabel, C.divider, 0.5)
    local plus = mk("+", -35)
    local function refresh() valueLabel.Text = string.format(fmt, obj.Value) end
    local function change(delta, silent)
        local m = 10 ^ decimals
        obj.Value = math.clamp(math.floor((obj.Value + delta) * m + 0.5) / m, min, max)
        refresh()
        if not silent then safeCall(cfg.Callback, obj.Value) end
    end
    refresh()
    minus.MouseButton1Click:Connect(function() change(-step) end)
    plus.MouseButton1Click:Connect(function() change(step) end)
    function obj:Set(v, silent) obj.Value = math.clamp(v, min, max) refresh() if not silent then safeCall(cfg.Callback, obj.Value) end end
    function obj:Get() return obj.Value end
    return obj
end

function Classic.BackgroundPicker(tab, cfg, order)
    if cfg.Images then Library:SetBackgrounds(cfg.Images) end
    local images = Library.Backgrounds
    local palette = cfg.Palette or {
        Color3.fromRGB(205, 153, 255), Color3.fromRGB(55, 130, 240), Color3.fromRGB(240, 55, 75),
        Color3.fromRGB(245, 70, 170),  Color3.fromRGB(255, 210, 20), Color3.fromRGB(25, 25, 28),
        Color3.fromRGB(245, 245, 245), Color3.fromRGB(45, 145, 95),
    }
    local BgRow = new("Frame", {
        Size = UDim2.new(1, 0, 0, 86), BackgroundColor3 = C.row, BackgroundTransparency = 0.6,
        BorderSizePixel = 0, LayoutOrder = order, ZIndex = 2,
    }, tab.Page)
    corner(BgRow, 8)
    stroke(BgRow, C.divider, 0.5)
    local obj = baseObject(tab, cfg, BgRow, "BackgroundPicker")

    local function arrow(text, pos)
        local b = new("TextButton", {
            Size = UDim2.new(0, 22, 0, 34), Position = pos, BackgroundColor3 = C.input,
            BackgroundTransparency = 0.25, BorderSizePixel = 0, Text = text, TextColor3 = C.text,
            TextSize = 11, Font = Enum.Font.GothamBold, ZIndex = 4,
        }, BgRow)
        corner(b, 7)
        return b
    end
    local BgLeft  = arrow("<", UDim2.new(0, 4, 0, 6))
    local BgRight = arrow(">", UDim2.new(1, -26, 0, 6))

    local BtnNone = new("TextButton", {
        Size = UDim2.new(0, 36, 0, 34), Position = UDim2.new(0, 31, 0, 6), BackgroundColor3 = C.accent,
        BackgroundTransparency = Library.BackgroundIndex == 0 and 0.2 or 0.6, BorderSizePixel = 0,
        Text = "None", TextColor3 = C.text, TextSize = 9, Font = Enum.Font.GothamBold, ZIndex = 3,
    }, BgRow)
    corner(BtnNone, 6)
    local StrokeNone = stroke(BtnNone, Library.BackgroundIndex == 0 and C.accent or C.divider, 0.5)

    local strokes = {}
    local function updateButtons(index)
        tw(BtnNone, { BackgroundTransparency = index == 0 and 0.2 or 0.6 })
        StrokeNone.Color = index == 0 and C.accent or C.divider
        for i, s in ipairs(strokes) do s.Color = index == i and C.accent or C.divider end
    end

    for i, id in ipairs(images) do
        local prev = new("Frame", {
            Size = UDim2.new(0, 36, 0, 34), Position = UDim2.new(0, 70 + (i - 1) * 40, 0, 6),
            BackgroundColor3 = Color3.fromRGB(22, 22, 28), BorderSizePixel = 0,
        }, BgRow)
        corner(prev, 6)
        strokes[i] = stroke(prev, Library.BackgroundIndex == i and C.accent or C.divider, 0.5)
        local img = new("ImageLabel", {
            Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Image = "rbxassetid://" .. tostring(id),
            ScaleType = Enum.ScaleType.Crop,
        }, prev)
        corner(img, 6)
        local b = new("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "" }, prev)
        b.MouseButton1Click:Connect(function() obj:Set(i) end)
    end

    function obj:Set(index, silent)
        Library:SetBackground(index)
        if not silent then safeCall(cfg.Callback, Library.BackgroundIndex) end
    end
    function obj:Get() return Library.BackgroundIndex end
    BgLeft.MouseButton1Click:Connect(function() obj:Set((Library.BackgroundIndex or 0) - 1) end)
    BgRight.MouseButton1Click:Connect(function() obj:Set((Library.BackgroundIndex or 0) + 1) end)
    BtnNone.MouseButton1Click:Connect(function() obj:Set(0) end)

    -- palette สีตัวอักษร
    local paletteButtons = {}
    local function markPalette(selected)
        for _, pb in ipairs(paletteButtons) do
            pb.BackgroundTransparency = pb.BackgroundColor3 == selected and 0 or 0.18
        end
    end
    if cfg.ShowPalette ~= false then
        for i, color in ipairs(palette) do
            local pb = new("TextButton", {
                Size = UDim2.new(0, 20, 0, 10), Position = UDim2.new(0, 31 + (i - 1) * 22, 0, 63),
                BackgroundColor3 = color, BorderSizePixel = 0, Text = "", ZIndex = 4,
            }, BgRow)
            corner(pb, 3)
            paletteButtons[i] = pb
            pb.MouseButton1Click:Connect(function()
                Library:SetTextColor(color)
                markPalette(color)
                safeCall(cfg.OnColor, color)
            end)
        end
        markPalette(Library.TextColor)
    end

    local listener = function(index) updateButtons(index) end
    table.insert(Library._bgListeners, listener)
    updateButtons(Library.BackgroundIndex)

    BgRow.MouseEnter:Connect(function() tw(BgRow, { BackgroundTransparency = 0.3 }) end)
    BgRow.MouseLeave:Connect(function() tw(BgRow, { BackgroundTransparency = 0.6 }) end)
    return obj
end

-- ───────────── helpers: Card (V2) ─────────────
local function cardStyle(f)
    corner(f, 9)
    new("UIStroke", { Color = CARD_STROKE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.4 }, f)
    new("UIGradient", {
        Color = ColorSequence.new(GRAD_TOP, GRAD_BOT), Rotation = 90,
        Transparency = NumberSequence.new(0.08, 0.08),
    }, f)
end

local function smallBtn(p)
    local b = new("TextButton", {
        Position = p.Pos or UDim2.new(0, 0, 0, 0), Size = p.Size or UDim2.new(0, 40, 0, 23),
        BackgroundColor3 = p.Bg or BTN_BG, BorderSizePixel = 0, Text = p.Text or "",
        TextColor3 = p.Col or TEXT_DIM, TextSize = p.TS or 11, Font = Enum.Font.GothamBold,
        AutoButtonColor = false, ZIndex = p.Z or 1,
    }, p.Parent)
    corner(b, p.CR or 6)
    new("UIStroke", {
        Color = p.SC or CARD_STROKE, Thickness = p.ST or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = p.STr or 0.5,
    }, b)
    return b
end

local function accentBar(parent, on)
    local b = new("Frame", {
        Position = UDim2.new(0, 0, 0.5, -11), Size = UDim2.new(0, 3, 0, 22),
        BackgroundColor3 = on and ACCENT or TEXT_WHITE, BackgroundTransparency = on and 0 or 1, BorderSizePixel = 0,
    }, parent)
    corner(b, 2)
    return b
end

local function cardRow(tab, order, height)
    local r = new("Frame", {
        ClipsDescendants = true, Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = ROW_BG,
        BackgroundTransparency = 0.03, BorderSizePixel = 0, LayoutOrder = order,
    }, tab.Page)
    cardStyle(r)
    return r
end

local function cardLabel(r, text, size, w)
    return new("TextLabel", {
        Position = UDim2.new(0, 13, 0, 0), Size = w or UDim2.new(0.45, 0, 0, 44), BackgroundTransparency = 1,
        Text = text or "", TextColor3 = TEXT_PRIMARY, TextSize = size or 13, Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, r)
end

function Card.Section(tab, cfg, order)
    local r = new("Frame", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = order }, tab.Page)
    local b = new("Frame", {
        Position = UDim2.new(0, 0, 0.5, -6), Size = UDim2.new(0, 3, 0, 13), BackgroundColor3 = ACCENT, BorderSizePixel = 0,
    }, r)
    corner(b, 2)
    local l = new("TextLabel", {
        Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(1, -12, 1, 0), BackgroundTransparency = 1,
        Text = cfg.Name or "", TextColor3 = TEXT_SECTION, TextSize = 11, Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, r)
    local obj = baseObject(tab, cfg, r, "Section")
    function obj:SetText(t) l.Text = t end
    return obj
end

function Card.Input(tab, cfg, order)
    local r = cardRow(tab, order, 44)
    if cfg.Hidden then r.Visible = false end
    cardLabel(r, cfg.Name, 13, UDim2.new(1, -84, 1, 0))
    local bx = new("TextBox", {
        Position = UDim2.new(1, -66, 0.5, -12), Size = UDim2.new(0, 56, 0, 25), BackgroundColor3 = BTN_BG,
        BorderSizePixel = 0, Text = tostring(cfg.Default or ""), TextColor3 = ACCENT, TextSize = 13,
        Font = Enum.Font.GothamBold, ClearTextOnFocus = false,
    }, r)
    corner(bx, 6)
    new("UIStroke", { Color = CARD_STROKE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.5 }, bx)
    local numeric = cfg.Numeric ~= false
    local obj = baseObject(tab, cfg, r, "Input")
    obj.Value = cfg.Default
    obj.TextBox = bx
    bx.FocusLost:Connect(function()
        if numeric then
            local n = tonumber(bx.Text)
            if n then
                if cfg.Integer then n = math.floor(n) end
                if cfg.Min then n = math.max(cfg.Min, n) end
                if cfg.Max then n = math.min(cfg.Max, n) end
                obj.Value = n
                bx.Text = tostring(n)
                safeCall(cfg.Callback, n)
            else
                bx.Text = tostring(obj.Value or "")
            end
        else
            obj.Value = bx.Text
            safeCall(cfg.Callback, bx.Text)
        end
    end)
    function obj:Get() return obj.Value end
    function obj:Set(v, silent) obj.Value = v bx.Text = tostring(v) if not silent then safeCall(cfg.Callback, v) end end
    return obj
end

function Card.Toggle(tab, cfg, order)
    local keybind = cfg.Keybind
    local on = cfg.Default and true or false
    local r = cardRow(tab, order, keybind and 44 or 46)
    local bar = accentBar(r, on)
    local lw = keybind and UDim2.new(1, -120, 1, 0) or UDim2.new(1, -74, 1, 0)
    if cfg.Expand then lw = UDim2.new(1, -108, 1, 0) end
    new("TextLabel", {
        Position = UDim2.new(0, 14, 0, 0), Size = lw, BackgroundTransparency = 1, Text = cfg.Name or "",
        TextColor3 = TEXT_PRIMARY, TextSize = 14, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left,
    }, r)
    local tb = new("TextButton", {
        Position = UDim2.new(1, -54, 0.5, -11), Size = UDim2.new(0, 44, 0, 22),
        BackgroundColor3 = on and ACCENT or TOGGLE_OFF, BorderSizePixel = 0, Text = "", AutoButtonColor = false,
    }, r)
    corner(tb, 11)
    local knob = new("Frame", {
        Size = UDim2.new(0, 16, 0, 16), BorderSizePixel = 0,
        Position = on and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
        BackgroundColor3 = on and KNOB_ON or TOGGLE_KNOB,
    }, tb)
    Instance.new("UICorner", knob)

    local obj = baseObject(tab, cfg, r, "Toggle")
    obj.Value = on
    obj.Key = keybind
    local function visual(v)
        obj.Value = v
        TweenService:Create(tb, TWEEN_FAST, { BackgroundColor3 = v and ACCENT or TOGGLE_OFF }):Play()
        TweenService:Create(knob, TWEEN_FAST, {
            Position = v and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
            BackgroundColor3 = v and KNOB_ON or TOGGLE_KNOB,
        }):Play()
        TweenService:Create(bar, TWEEN_FAST, { BackgroundTransparency = v and 0 or 1 }):Play()
        bar.BackgroundColor3 = ACCENT
    end
    function obj:Set(v, silent)
        v = v and true or false
        visual(v)
        if not silent then safeCall(cfg.Callback, v) end
    end
    function obj:Get() return obj.Value end
    function obj:Toggle() obj:Set(not obj.Value) end
    tb.MouseButton1Click:Connect(function() obj:Toggle() end)

    if keybind then
        local kb = smallBtn({ Parent = r, Pos = UDim2.new(1, -104, 0.5, -11), Size = UDim2.new(0, 40, 0, 23),
            Text = prettyKeyName(keybind), Z = 4 })
        kb.MouseButton1Click:Connect(function()
            startKeyListen(kb, function(newKey)
                obj.Key = newKey
                kb.Text = prettyKeyName(newKey)
                safeCall(cfg.OnKeyChanged, newKey)
            end)
        end)
        function obj:SetKey(k) obj.Key = k kb.Text = prettyKeyName(k) end
        obj._hotkey = registerHotkey(function() return obj.Key end, function() obj:Toggle() end)
    end

    local subs = {}
    local expanded = false
    if cfg.Expand then
        local eb = smallBtn({ Parent = r, Pos = UDim2.new(1, -90, 0.5, -11), Size = UDim2.new(0, 26, 0, 22),
            Text = "▲", Col = ACCENT, Bg = Color3.fromRGB(24, 18, 23), SC = ACCENT, ST = 1.2, STr = 0.15 })
        eb.MouseButton1Click:Connect(function()
            expanded = not expanded
            eb.Text = expanded and "▼" or "▲"
            for _, rr in ipairs(subs) do rr.Visible = expanded end
        end)
    end
    -- ผูกแถวย่อย (ซ่อน/แสดงตามปุ่มลูกศร) เช่น toggle:Attach(inputObj)
    function obj:Attach(other)
        if not other then return end
        table.insert(subs, other.Instance)
        other.Instance.Visible = expanded
    end
    return obj
end

function Card.Action(tab, cfg, order)
    local keybind = cfg.Keybind
    local r = cardRow(tab, order, 42)
    local btn = new("TextButton", {
        Size = keybind and UDim2.new(1, -56, 1, 0) or UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        Text = cfg.Name or "", TextColor3 = TEXT_PRIMARY, TextSize = 14, Font = Enum.Font.GothamBold,
    }, r)
    local bar = accentBar(r, false)
    local obj = baseObject(tab, cfg, r, "Action")
    obj.Key = keybind
    function obj:Fire()
        bar.BackgroundColor3 = ACCENT
        TweenService:Create(bar, TWEEN_FAST, { BackgroundTransparency = 0 }):Play()
        task.delay(0.3, function()
            if bar.Parent then TweenService:Create(bar, TWEEN_FAST, { BackgroundTransparency = 1 }):Play() end
        end)
        safeCall(cfg.Callback)
    end
    btn.MouseButton1Click:Connect(function() obj:Fire() end)
    if keybind then
        local kb = smallBtn({ Parent = r, Pos = UDim2.new(1, -50, 0.5, -11), Size = UDim2.new(0, 40, 0, 23),
            Text = prettyKeyName(keybind), Z = 3 })
        kb.MouseButton1Click:Connect(function()
            startKeyListen(kb, function(newKey)
                obj.Key = newKey
                kb.Text = prettyKeyName(newKey)
                safeCall(cfg.OnKeyChanged, newKey)
            end)
        end)
        function obj:SetKey(k) obj.Key = k kb.Text = prettyKeyName(k) end
        obj._hotkey = registerHotkey(function() return obj.Key end, function() obj:Fire() end)
    end
    return obj
end

function Card.Button(tab, cfg, order)
    cfg.Keybind = nil
    local r = cardRow(tab, order, 42)
    local btn = new("TextButton", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = cfg.Name or "",
        TextColor3 = TEXT_PRIMARY, TextSize = 14, Font = Enum.Font.GothamBold,
    }, r)
    accentBar(r, false)
    local obj = baseObject(tab, cfg, r, "Button")
    btn.MouseButton1Click:Connect(function() safeCall(cfg.Callback) end)
    obj.Button = btn
    return obj
end

function Card.ModeSelector(tab, cfg, order)
    local lt, rt = cfg.Left or "LEFT", cfg.Right or "RIGHT"
    local r = cardRow(tab, order, 36)
    local sl = new("Frame", {
        ZIndex = 2, Position = UDim2.new(0, 4, 0, 4), Size = UDim2.new(0.5, -6, 1, -8),
        BackgroundColor3 = Color3.fromRGB(235, 45, 150), BorderSizePixel = 0,
    }, r)
    corner(sl, 7)
    new("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(205, 205, 205)), Rotation = 90 }, sl)
    local function half(text, x)
        return new("TextButton", {
            ZIndex = 3, Position = UDim2.new(x, 0, 0, 0), Size = UDim2.new(0.5, 0, 1, 0), BackgroundTransparency = 1,
            BorderSizePixel = 0, Text = text, TextSize = 11, Font = Enum.Font.GothamBold, AutoButtonColor = false,
        }, r)
    end
    local lb, rb = half(lt, 0), half(rt, 0.5)
    local obj = baseObject(tab, cfg, r, "ModeSelector")
    local function setM(left, silent)
        obj.Value = left and lt or rt
        obj.IsLeft = left
        TweenService:Create(sl, TWEEN_FAST, { Position = left and UDim2.new(0, 4, 0, 4) or UDim2.new(0.5, 2, 0, 4) }):Play()
        lb.TextColor3 = left and TEXT_WHITE or TEXT_DIM
        rb.TextColor3 = left and TEXT_DIM or TEXT_WHITE
        if not silent then safeCall(cfg.Callback, obj.Value, left) end
    end
    lb.MouseButton1Click:Connect(function() setM(true) end)
    rb.MouseButton1Click:Connect(function() setM(false) end)
    function obj:Set(v, silent) setM(v == lt or v == true or v == 1, silent) end
    function obj:Get() return obj.Value end
    obj.Value, obj.IsLeft = lt, true
    lb.TextColor3, rb.TextColor3 = TEXT_WHITE, TEXT_DIM
    if cfg.Default and (cfg.Default == rt or cfg.Default == 2) then setM(false, true) end
    return obj
end

local function cardArrowRow(tab, order, label, initialText, onLeft, onRight, leftText, rightText)
    local r = cardRow(tab, order, 44)
    cardLabel(r, label, 13, UDim2.new(0.43, 0, 0, 44))
    local la = smallBtn({ Parent = r, Pos = UDim2.new(1, -174, 0, 8), Size = UDim2.new(0, 29, 0, 27),
        Text = leftText or "<", Col = TEXT_PRIMARY, TS = 13, CR = 7, SC = CARD_STROKE, STr = 0.45 })
    local vl = new("TextLabel", {
        Position = UDim2.new(1, -141, 0, 8), Size = UDim2.new(0, 102, 0, 27), BackgroundColor3 = BTN_BG,
        BorderSizePixel = 0, Text = tostring(initialText), TextColor3 = TEXT_PRIMARY, TextSize = 10, Font = Enum.Font.GothamBold,
    }, r)
    corner(vl, 7)
    new("UIStroke", { Color = CARD_STROKE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.45 }, vl)
    local ra = smallBtn({ Parent = r, Pos = UDim2.new(1, -35, 0, 8), Size = UDim2.new(0, 29, 0, 27),
        Text = rightText or ">", Col = TEXT_PRIMARY, TS = 13, CR = 7, SC = CARD_STROKE, STr = 0.45 })
    la.MouseButton1Click:Connect(onLeft)
    ra.MouseButton1Click:Connect(onRight)
    return r, vl
end

function Card.Selector(tab, cfg, order)
    local options = cfg.Options or {}
    local idx = table.find(options, cfg.Default) or 1
    local obj
    local r, vl
    local function upd(silent)
        obj.Value = options[idx]
        vl.Text = tostring(options[idx])
        if not silent then safeCall(cfg.Callback, options[idx], idx) end
    end
    r, vl = cardArrowRow(tab, order, cfg.Name, options[idx] or "",
        function() idx = idx - 1 if idx < 1 then idx = #options end upd() end,
        function() idx = idx + 1 if idx > #options then idx = 1 end upd() end)
    obj = baseObject(tab, cfg, r, "Selector")
    obj.Value = options[idx]
    function obj:Set(v, silent) idx = table.find(options, v) or idx upd(silent) end
    function obj:Get() return obj.Value end
    return obj
end

function Card.Cycle(tab, cfg, order)
    local options = cfg.Options
    local obj, vl
    local function step(dir)
        local newValue
        if cfg.OnCycle then
            local ok, res = pcall(cfg.OnCycle, dir)
            if ok then newValue = res else warn("[SpaceHubUI] " .. tostring(res)) end
        elseif options then
            local index = table.find(options, obj.Value) or 1
            index = index + dir
            if index < 1 then index = #options elseif index > #options then index = 1 end
            newValue = options[index]
            safeCall(cfg.Callback, newValue)
        end
        if newValue ~= nil then obj.Value = newValue vl.Text = tostring(newValue) end
    end
    local initial = cfg.Default or cfg.Value or (options and options[1]) or ""
    local r
    r, vl = cardArrowRow(tab, order, cfg.Name, initial, function() step(-1) end, function() step(1) end)
    obj = baseObject(tab, cfg, r, "Cycle")
    obj.Value = initial
    function obj:Set(v, silent) obj.Value = v vl.Text = tostring(v) if not silent and options then safeCall(cfg.Callback, v) end end
    function obj:Get() return obj.Value end
    return obj
end

function Card.Stepper(tab, cfg, order)
    local min, max, step = cfg.Min or 0, cfg.Max or 100, cfg.Step or 1
    local decimals = cfg.Decimals or 2
    local fmt = cfg.Format or "%.2fx"
    local obj, vl
    local function change(delta, silent)
        local m = 10 ^ decimals
        obj.Value = math.clamp(math.floor((obj.Value + delta) * m + 0.5) / m, min, max)
        vl.Text = string.format(fmt, obj.Value)
        if not silent then safeCall(cfg.Callback, obj.Value) end
    end
    local startValue = cfg.Default or min
    local r
    r, vl = cardArrowRow(tab, order, cfg.Name, string.format(fmt, startValue),
        function() change(-step) end, function() change(step) end, "-", "+")
    obj = baseObject(tab, cfg, r, "Stepper")
    obj.Value = startValue
    function obj:Set(v, silent) obj.Value = math.clamp(v, min, max) vl.Text = string.format(fmt, obj.Value) if not silent then safeCall(cfg.Callback, obj.Value) end end
    function obj:Get() return obj.Value end
    return obj
end

function Card.Dropdown(tab, cfg, order)
    local options = cfg.Options or {}
    local r = cardRow(tab, order, 44)
    cardLabel(r, cfg.Name)
    local obj = baseObject(tab, cfg, r, "Dropdown")
    obj.Value = cfg.Default or options[1] or ""
    local dd = smallBtn({ Parent = r, Pos = UDim2.new(1, -130, 0, 8), Size = UDim2.new(0, 120, 0, 27),
        Text = tostring(obj.Value) .. "  v", Col = TEXT_PRIMARY, TS = 11, CR = 7, SC = CARD_STROKE, STr = 0.45 })
    local ca = new("Frame", {
        Position = UDim2.new(0, 13, 0, 44), Size = UDim2.new(1, -26, 0, 0), BackgroundTransparency = 1,
    }, r)
    local lay = new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, ca)
    local exp = false
    local function setExpanded(v)
        exp = v
        TweenService:Create(r, TWEEN_MED, { Size = UDim2.new(1, 0, 0, exp and (44 + lay.AbsoluteContentSize.Y + 10) or 44) }):Play()
    end
    dd.MouseButton1Click:Connect(function() setExpanded(not exp) end)
    for i, opt in ipairs(options) do
        local ob = new("TextButton", {
            LayoutOrder = i, Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = BTN_BG, BorderSizePixel = 0,
            Text = tostring(opt), TextColor3 = TEXT_PRIMARY, TextSize = 11, Font = Enum.Font.GothamBold, AutoButtonColor = false,
        }, ca)
        corner(ob, 6)
        ob.MouseButton1Click:Connect(function() obj:Set(opt) setExpanded(false) end)
    end
    function obj:Set(v, silent)
        obj.Value = v
        dd.Text = tostring(v) .. "  v"
        if not silent then safeCall(cfg.Callback, v) end
    end
    function obj:Get() return obj.Value end
    obj.Container = ca
    return obj
end

function Card.Keybind(tab, cfg, order)
    local r = cardRow(tab, order, 44)
    cardLabel(r, cfg.Name)
    local kb = smallBtn({ Parent = r, Pos = UDim2.new(1, -130, 0.5, -12), Size = UDim2.new(0, 120, 0, 25),
        Text = prettyKeyName(cfg.Default), Col = TEXT_DIM, TS = 11, CR = 6 })
    local obj = baseObject(tab, cfg, r, "Keybind")
    obj.Key = cfg.Default
    kb.MouseButton1Click:Connect(function()
        startKeyListen(kb, function(newKey)
            obj.Key = newKey
            kb.Text = prettyKeyName(newKey)
            safeCall(cfg.Callback, newKey)
        end)
    end)
    function obj:Set(k, silent) obj.Key = k kb.Text = prettyKeyName(k) if not silent then safeCall(cfg.Callback, k) end end
    function obj:Get() return obj.Key end
    if cfg.OnPress then
        obj._hotkey = registerHotkey(function() return obj.Key end, function() safeCall(cfg.OnPress) end)
    end
    return obj
end

-- Card ไม่มี BackgroundPicker ของตัวเอง ใช้แบบ Classic (เหมือนต้นฉบับที่ยัด V1 page ลงใน V2)
Card.BackgroundPicker = Classic.BackgroundPicker

-- ═════════════════════════════════════════════════════════════════
--  Tab
-- ═════════════════════════════════════════════════════════════════
local Tab = {}
Tab.__index = Tab

function Tab:_Next()
    self._order = self._order + 1
    return self._order
end

function Tab:_Make(kind, cfg)
    if type(cfg) == "string" then cfg = { Name = cfg } end
    cfg = cfg or {}
    local styleTbl = (self.Style == "Card") and Card or Classic
    local builder = styleTbl[kind] or Classic[kind]
    local obj = builder(self, cfg, cfg.Order or self:_Next())
    recolor(obj.Instance)
    return obj
end

function Tab:AddSection(cfg)          return self:_Make("Section", cfg) end
function Tab:AddInput(cfg)            return self:_Make("Input", cfg) end
function Tab:AddToggle(cfg)           return self:_Make("Toggle", cfg) end
function Tab:AddSelector(cfg)         return self:_Make("Selector", cfg) end
function Tab:AddCycle(cfg)            return self:_Make("Cycle", cfg) end
function Tab:AddAction(cfg)           return self:_Make("Action", cfg) end
function Tab:AddButton(cfg)           return self:_Make("Button", cfg) end
function Tab:AddModeSelector(cfg)     return self:_Make("ModeSelector", cfg) end
function Tab:AddDropdown(cfg)         return self:_Make("Dropdown", cfg) end
function Tab:AddKeybind(cfg)          return self:_Make("Keybind", cfg) end
function Tab:AddStepper(cfg)          return self:_Make("Stepper", cfg) end
function Tab:AddBackgroundPicker(cfg) return self:_Make("BackgroundPicker", cfg) end

function Tab:Select() self.Window:SelectTab(self) end

-- ═════════════════════════════════════════════════════════════════
--  Window layouts
-- ═════════════════════════════════════════════════════════════════
local Layouts = {}

local function sizeFor(win, dw, dh)
    local s = win.Cfg.Size
    if s then return responsiveSize(s.X, s.Y) end
    return responsiveSize(dw, dh)
end

local function setImage(img, id)
    if not (img and img.Parent) then return end
    img.Visible = id ~= nil
    if id then img.Image = "rbxassetid://" .. tostring(id) end
end

local function bindCanvas(scroll, source, extra)
    local layout = source:FindFirstChildOfClass("UIListLayout")
    local function upd()
        local h = layout and layout.AbsoluteContentSize.Y or source.AbsoluteSize.Y
        scroll.CanvasSize = UDim2.new(0, 0, 0, h + extra)
    end
    if layout then layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(upd) end
    source:GetPropertyChangedSignal("AbsoluteSize"):Connect(upd)
    task.defer(upd)
end

local function mountPage(tab, slot, widthOffset)
    tab.Page.Parent = slot
    tab.Page.Visible = true
    tab.Page.Size = UDim2.new(1, widthOffset or 0, 0, 0)
    tab.Page.AutomaticSize = Enum.AutomaticSize.Y
end

-- ───────────────────── Flat (V1) ─────────────────────
Layouts.Flat = function(win)
    local W, H = sizeFor(win, 330, 470)
    local gui = newScreenGui(win.Name)

    local Outer = new("Frame", {
        Name = "Outer", Size = UDim2.new(0, W, 0, H),
        Position = Library.SharedPosition or UDim2.new(0, 20, 0, 80),
        BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = false,
    }, gui)
    local Inner = new("Frame", {
        Name = "Inner", ClipsDescendants = false, Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = C.bg, BackgroundTransparency = 0, BorderSizePixel = 0,
    }, Outer)
    corner(Inner, 26)
    stroke(Inner, Color3.fromRGB(85, 85, 90), 1)

    local BgC = new("Frame", { Name = "BackgroundContainer", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 0 }, Inner)
    local BgGrad = new("Frame", {
        Name = "BgGrad", Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = C.bgDark, BorderSizePixel = 0, ZIndex = 0,
    }, BgC)
    corner(BgGrad, 26)
    new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 28, 34)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(8, 8, 11)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(2, 2, 3)),
        }),
        Rotation = 135,
    }, BgGrad)
    local BgImg = new("ImageLabel", {
        Name = "BackgroundImage", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Image = "",
        ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.02, ZIndex = 0, Visible = false,
    }, BgC)
    corner(BgImg, 26)
    local Shade = new("Frame", {
        Name = "BackgroundShade", Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.78, BorderSizePixel = 0, ZIndex = 1,
    }, BgC)
    corner(Shade, 26)

    -- ปุ่ม "-" ลอยระดับ ScreenGui (ตามตำแหน่งหน้าต่าง เหมือนต้นฉบับ)
    local closeBtn = new("TextButton", {
        Size = UDim2.new(0, 30, 0, 22), Position = UDim2.new(0, W - 40, 0, 7),
        BackgroundColor3 = C.accentDim, BackgroundTransparency = 0.5, BorderSizePixel = 0,
        Text = "-", TextColor3 = C.white, Font = Enum.Font.GothamBold, TextSize = 17, ZIndex = 1000,
    }, gui)
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 13)
    closeBtn.MouseEnter:Connect(function() tw(closeBtn, { BackgroundColor3 = Color3.fromRGB(40, 40, 50) }, 0.12) end)
    closeBtn.MouseLeave:Connect(function() tw(closeBtn, { BackgroundColor3 = C.row }, 0.12) end)

    local function updateClose()
        local p = Outer.Position
        closeBtn.Position = UDim2.new(p.X.Scale, p.X.Offset + Outer.Size.X.Offset - 40, p.Y.Scale, p.Y.Offset + 7)
    end
    updateClose()

    local Header = new("Frame", {
        Name = "Frame", Size = UDim2.new(1, 0, 0, 60), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 5,
    }, Inner)
    local Wordmark = new("TextLabel", {
        Name = "SpaceWordmark", ZIndex = 7, Position = UDim2.new(0, 12, 0, 4), Size = UDim2.new(1, -68, 0, 52),
        BackgroundTransparency = 1, BorderSizePixel = 0, Text = win.Wordmark, TextColor3 = C.white, TextSize = 32,
        Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
    }, Header)
    local HeaderMin = new("TextButton", {
        Name = "MinimizeButton", ZIndex = 6, Position = UDim2.new(1, -40, 0, 5), Size = UDim2.new(0, 30, 0, 22),
        BackgroundColor3 = Color3.fromRGB(20, 20, 20), BackgroundTransparency = 0.5, BorderSizePixel = 0,
        Text = "-", TextColor3 = Color3.fromRGB(255, 255, 255), TextSize = 14, Font = Enum.Font.GothamBold,
    }, Header)
    Instance.new("UICorner", HeaderMin)

    local Content = new("ScrollingFrame", {
        Name = "ScrollingFrame", Size = UDim2.new(1, 0, 1, -70), Position = UDim2.new(0, 0, 0, 60),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        ScrollBarImageColor3 = Color3.fromRGB(254, 254, 254), ScrollBarImageTransparency = 0.4,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y, ScrollingEnabled = true,
        ElasticBehavior = Enum.ElasticBehavior.Never,
    }, Inner)
    new("UIListLayout", { HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, Content)
    new("UIPadding", {
        PaddingTop = UDim.new(0, 0), PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4),
    }, Content)

    makeDraggable(Outer, Outer, function(pos) Library.SharedPosition = pos updateClose() end)

    local topBar
    local function showTopBar()
        if not topBar then
            topBar = new("TextButton", {
                Name = "SpaceTopBar", Size = UDim2.new(0, 90, 0, 24), Position = UDim2.new(0, 6, 0, 6),
                BackgroundColor3 = Color3.fromRGB(10, 10, 10), BorderSizePixel = 0, Text = "", ZIndex = 1000,
                Visible = false, Active = true,
            }, gui)
            Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 5)
            local s = Instance.new("UIStroke", topBar)
            s.Color = Color3.fromRGB(50, 50, 50)
            s.Thickness = 1
            local t = new("TextLabel", {
                Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = string.upper(win.Title),
                TextColor3 = Color3.fromRGB(255, 255, 255), Font = Enum.Font.GothamBlack, TextSize = 9,
                TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 1001,
            }, topBar)
            recolor(t)
            topBar.MouseButton1Click:Connect(function() win:SetVisible(true) end)
            topBar.MouseEnter:Connect(function() tw(topBar, { BackgroundColor3 = Color3.fromRGB(30, 30, 30) }, 0.1) end)
            topBar.MouseLeave:Connect(function() tw(topBar, { BackgroundColor3 = Color3.fromRGB(15, 15, 15) }, 0.1) end)
        end
        topBar.Visible = true
    end

    local L = { Gui = gui }
    function L.SetVisible(v)
        Outer.Visible = v
        closeBtn.Visible = v
        if v then
            if topBar then topBar.Visible = false end
        else
            showTopBar()
        end
    end
    closeBtn.MouseButton1Click:Connect(function() win:SetVisible(false) end)
    HeaderMin.MouseButton1Click:Connect(function() win:SetVisible(false) end)

    function L.AddTab(tab, index)
        mountPage(tab, Content, 0)
        tab.Page.LayoutOrder = index
    end
    function L.SelectTab(tab)
        task.defer(function()
            if tab.Page.Parent == Content then
                local y = tab.Page.AbsolutePosition.Y - Content.AbsolutePosition.Y + Content.CanvasPosition.Y
                Content.CanvasPosition = Vector2.new(0, math.max(0, y))
            end
        end)
    end
    function L.ApplyBackground(id)
        BgImg.Visible = id ~= nil
        if id then BgImg.Image = "rbxassetid://" .. tostring(id) end
        BgGrad.Visible = id == nil
    end
    function L.SetTitle(t) Wordmark.Text = t end
    function L.Destroy() gui:Destroy() end
    return L
end

-- ───────────────────── Sidebar (V2 / RaVe) ─────────────────────
Layouts.Sidebar = function(win)
    local panelWidth, panelHeight = sizeFor(win, 420, 528)
    local gui = newScreenGui(win.Name)
    local L = { Gui = gui }

    local Frame = new("Frame", {
        Name = "Frame", ClipsDescendants = true,
        Position = Library.SharedPosition or UDim2.new(0, 22, 0.5, -math.floor(panelHeight / 2)),
        Size = UDim2.fromOffset(panelWidth, panelHeight), BackgroundColor3 = BG_DARK, BorderSizePixel = 0,
    }, gui)
    corner(Frame, 16)
    do
        new("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 19, 26)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(9, 10, 13)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(11, 14, 20)),
            }),
            Rotation = 90,
        }, Frame)
        local st = new("UIStroke", { Color = ACCENT, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 1 }, Frame)
        new("UIGradient", {
            Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(205, 205, 205)), Rotation = 256.4,
        }, st)
    end

    local Header = new("Frame", { Size = UDim2.new(1, 0, 0, 68), BackgroundTransparency = 1 }, Frame)
    local TitleLbl = new("TextLabel", {
        ZIndex = 3, Position = UDim2.new(0, 18, 0, 13), Size = UDim2.new(0, 320, 0, 34), BackgroundTransparency = 1,
        Text = win.Title, TextColor3 = TEXT_WHITE, TextSize = 26, Font = Enum.Font.GothamBlack,
        TextXAlignment = Enum.TextXAlignment.Left, RichText = true,
    }, Header)
    new("UIGradient", { Offset = Vector2.new(-0.92, 0) }, TitleLbl)
    new("TextLabel", {
        ZIndex = 3, Position = UDim2.new(0, 20, 0, 45), Size = UDim2.new(0, 240, 0, 13), BackgroundTransparency = 1,
        Text = win.Subtitle, TextColor3 = TEXT_DIM, TextSize = 11, Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, Header)

    local MinBtn = new("TextButton", {
        ZIndex = 3, Position = UDim2.new(1, -42, 0, 13), Size = UDim2.new(0, 30, 0, 30), BackgroundColor3 = BTN_BG,
        BorderSizePixel = 0, Text = "-", TextColor3 = TEXT_PRIMARY, TextSize = 13, Font = Enum.Font.GothamBold, AutoButtonColor = false,
    }, Header)
    Instance.new("UICorner", MinBtn)
    new("UIStroke", { Color = CARD_STROKE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.4 }, MinBtn)

    local Div = new("Frame", {
        Position = UDim2.new(0, 16, 0, 64), Size = UDim2.new(1, -32, 0, 1), BackgroundColor3 = TEXT_WHITE, BorderSizePixel = 0,
    }, Frame)
    new("UIGradient", { Color = ColorSequence.new(ACCENT, ACCENT), Transparency = NumberSequence.new(0.2, 0.85) }, Div)

    local PagedContent = new("Frame", {
        Name = "PagedContent", Position = UDim2.new(0, 13, 0, 72), Size = UDim2.new(1, -128, 1, -86),
        BackgroundTransparency = 1, ZIndex = 2,
    }, Frame)

    local GeneralBG = new("ImageLabel", {
        Name = "GeneralBackground", ZIndex = 1, Position = UDim2.new(0, 13, 0, 72), Size = UDim2.new(1, -128, 1, -86),
        BackgroundColor3 = Color3.fromRGB(5, 5, 7), BackgroundTransparency = 0.12, BorderSizePixel = 0,
        Image = "", ImageTransparency = 0.2, ScaleType = Enum.ScaleType.Crop, Visible = false,
    }, Frame)
    Instance.new("UICorner", GeneralBG).CornerRadius = UDim.new(0, 10)

    local LayoutTabs = new("Frame", {
        Name = "LayoutTabs", ZIndex = 8, Position = UDim2.new(1, -100, 0, 72), Size = UDim2.new(0, 88, 1, -86),
        BackgroundTransparency = 1,
    }, Frame)
    local SideTabBG = new("ImageLabel", {
        Name = "SideTabBackground", ZIndex = 5, Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(5, 5, 7),
        BackgroundTransparency = 0.15, BorderSizePixel = 0, Image = "", ImageTransparency = 0.18,
        ScaleType = Enum.ScaleType.Crop, Visible = false,
    }, LayoutTabs)
    Instance.new("UICorner", SideTabBG).CornerRadius = UDim.new(0, 10)

    local TabHL = new("Frame", {
        ZIndex = 8, Size = UDim2.new(0.999991, 0, 0, 30), BackgroundColor3 = ACCENT, BackgroundTransparency = 0.82, BorderSizePixel = 0,
    }, LayoutTabs)
    Instance.new("UICorner", TabHL).CornerRadius = UDim.new(0, 7)
    new("UIStroke", { Color = ACCENT, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, TabHL)

    -- ข้อมูลผู้เล่นใต้แท็บ
    if win.Cfg.Identity ~= false then
        local idc = type(win.Cfg.Identity) == "table" and win.Cfg.Identity or {}
        local SideId = new("Frame", {
            Name = "SideIdentity", ZIndex = 10, Position = UDim2.new(0, 0, 0, 150), Size = UDim2.new(1, 0, 0, 132),
            BackgroundTransparency = 1, BorderSizePixel = 0,
        }, LayoutTabs)
        local av = new("ImageLabel", {
            ZIndex = 11, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.new(0, 72, 0, 72),
            BackgroundColor3 = Color3.fromRGB(8, 9, 11), BorderSizePixel = 0,
            Image = "rbxthumb://type=AvatarHeadShot&id=" .. LP.UserId .. "&w=150&h=150", ScaleType = Enum.ScaleType.Crop,
        }, SideId)
        Instance.new("UICorner", av).CornerRadius = UDim.new(0, 33)
        new("UIStroke", { Color = ACCENT, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, av)
        new("TextLabel", {
            ZIndex = 11, Position = UDim2.new(0, 0, 0, 80), Size = UDim2.new(1, 0, 0, 15), BackgroundTransparency = 1,
            Text = idc.Prefix or "buyer of,", TextColor3 = TEXT_DIM, TextSize = 10, Font = Enum.Font.GothamMedium,
        }, SideId)
        new("TextLabel", {
            ZIndex = 11, Position = UDim2.new(0, 0, 0, 98), Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1,
            Text = idc.Name or LP.DisplayName, TextColor3 = TEXT_PRIMARY, TextSize = 12, Font = Enum.Font.GothamBold,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, SideId)
        new("TextLabel", {
            ZIndex = 11, Position = UDim2.new(0, 0, 0, 116), Size = UDim2.new(1, 0, 0, 11), BackgroundTransparency = 1,
            Text = idc.Footer or "CORES LOADED", TextColor3 = ACCENT, Font = Enum.Font.GothamBold,
        }, SideId)
    end

    local MinPill = new("Frame", {
        Visible = false, Active = true, ZIndex = 40, Position = UDim2.new(0, 24, 0.35, 0), Size = UDim2.new(0, 140, 0, 40),
        BackgroundColor3 = Color3.fromRGB(5, 5, 7), BackgroundTransparency = 0.02, BorderSizePixel = 0,
    }, gui)
    Instance.new("UICorner", MinPill).CornerRadius = UDim.new(0, 12)
    new("UIStroke", { Color = Color3.fromRGB(55, 57, 63), ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.55 }, MinPill)
    local PillLbl = new("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = win.Title, TextColor3 = ACCENT,
        TextSize = 14, Font = Enum.Font.GothamBlack,
    }, MinPill)
    local PillBtn = new("TextButton", {
        ZIndex = 41, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
    }, MinPill)

    local function minimize() Frame.Visible = false MinPill.Visible = true end
    local function restore() MinPill.Visible = false Frame.Visible = true end
    PillBtn.MouseButton1Click:Connect(restore)
    MinBtn.MouseButton1Click:Connect(minimize)

    makeDraggable(Header, Frame, function(pos) Library.SharedPosition = pos end)
    makeDraggable(MinPill, MinPill)

    local minKey = win.Cfg.MinimizeKey
    if minKey == nil then minKey = Enum.KeyCode.LeftControl end
    local minHotkey
    if minKey then
        minHotkey = registerHotkey(function() return minKey end, function()
            if Frame.Visible then minimize() else restore() end
        end)
    end

    local tabButtons, pageSlots = {}, {}
    local tabOrder = {}

    local function makeTabButton(text, active)
        local b = new("TextButton", {
            ZIndex = 9, Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = Color3.fromRGB(18, 19, 23),
            BackgroundTransparency = active and 0 or 0.28, BorderSizePixel = 0, Text = text,
            TextColor3 = active and TEXT_WHITE or TEXT_DIM, TextSize = 9, Font = Enum.Font.GothamBold, AutoButtonColor = false,
        }, LayoutTabs)
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
        new("UIStroke", {
            Color = active and ACCENT or CARD_STROKE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.25,
        }, b)
        return b
    end

    function L.AddTab(tab, index)
        local slot = new("ScrollingFrame", {
            Name = "Page_" .. tab.Name, Visible = false, LayoutOrder = index, Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = ACCENT,
            CanvasSize = UDim2.new(0, 0, 0, 0),
        }, PagedContent)
        local lay = new("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, slot)
        new("UIPadding", { PaddingBottom = UDim.new(0, 10), PaddingRight = UDim.new(0, 4) }, slot)
        local function upd() slot.CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 10) end
        lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(upd)
        task.defer(upd)
        mountPage(tab, slot, 0)

        local btn = makeTabButton(tab:LabelFor("Sidebar"), false)
        btn.MouseButton1Click:Connect(function() win:SelectTab(tab) end)
        tabButtons[tab] = btn
        pageSlots[tab] = slot
        table.insert(tabOrder, tab)
    end

    function L.Relayout()
        local n = #tabOrder
        local topCount = math.ceil(n / 2)
        for i, tab in ipairs(tabOrder) do
            local btn = tabButtons[tab]
            if i <= topCount then
                btn.Position = UDim2.new(0, 0, 0, (i - 1) * 40)
            else
                btn.Position = UDim2.new(0, 0, 1, -38 - (i - topCount - 1) * 40)
            end
        end
    end

    function L.SelectTab(tab)
        for t, slot in pairs(pageSlots) do slot.Visible = (t == tab) end
        for t, b in pairs(tabButtons) do
            local act = (t == tab)
            b.TextColor3 = act and TEXT_WHITE or TEXT_DIM
            b.BackgroundTransparency = act and 0 or 0.28
            local st = b:FindFirstChildOfClass("UIStroke")
            if st then st.Color = act and ACCENT or CARD_STROKE end
        end
        local ab = tabButtons[tab]
        if ab then
            TweenService:Create(TabHL, TWEEN_MED, {
                Position = UDim2.new(ab.Position.X.Scale, ab.Position.X.Offset, ab.Position.Y.Scale, ab.Position.Y.Offset),
            }):Play()
        end
    end

    function L.SetVisible(v) gui.Enabled = v end
    function L.ApplyBackground(id)
        setImage(GeneralBG, id)
        setImage(SideTabBG, id)
    end
    function L.SetTitle(t) TitleLbl.Text = t PillLbl.Text = t end
    function L.Destroy()
        if minHotkey then minHotkey.Dead = true end
        gui:Destroy()
    end

    if win.Cfg.Intro ~= false then
        Frame.BackgroundTransparency = 1
        Frame.Size = UDim2.new(0, panelWidth, 0, 0)
        task.defer(function()
            TweenService:Create(Frame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Size = UDim2.fromOffset(panelWidth, panelHeight), BackgroundTransparency = 0,
            }):Play()
            if win.Cfg.LoadedMessage ~= false then
                task.delay(0.3, function() Library:Notify(win.Cfg.LoadedMessage or (win.Title .. " loaded!"), 4) end)
            end
        end)
    end
    return L
end

-- ───────────────────── Bottom tabs (V3) ─────────────────────
Layouts.Bottom = function(win)
    local panelWidth, panelHeight = sizeFor(win, 300, 480)
    local gui = newScreenGui(win.Name, { IgnoreGuiInset = false })
    local L = { Gui = gui }

    local main = new("Frame", {
        Name = "Main", Size = UDim2.fromOffset(panelWidth, panelHeight),
        Position = Library.SharedPosition or UDim2.new(0.5, -150, 0.5, -240),
        BackgroundColor3 = Color3.fromRGB(10, 10, 12), BorderSizePixel = 0, Active = true,
    }, gui)
    corner(main, 16)
    stroke(main, Color3.fromRGB(110, 110, 120), 1.5)

    local art = new("ImageLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "rbxassetid://" .. Library.Assets.V3Art,
        ImageTransparency = 0.38, ScaleType = Enum.ScaleType.Crop, ZIndex = 1,
    }, main)
    corner(art, 16)

    local header = new("Frame", {
        Size = UDim2.new(1, 0, 0, 88), BackgroundTransparency = 1, Active = true, ZIndex = 2,
    }, main)
    local headerArt = new("ImageLabel", {
        Size = UDim2.new(1, 0, 0, 145), BackgroundTransparency = 1, Image = "rbxassetid://" .. Library.Assets.V3Art,
        ImageTransparency = 0.2, ScaleType = Enum.ScaleType.Crop, ZIndex = 2,
    }, header)
    corner(headerArt, 16)
    new("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.6, 0.3), NumberSequenceKeypoint.new(1, 1),
        }),
    }, headerArt)

    local title = new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 66), Position = UDim2.new(0, 0, 0, 10), BackgroundTransparency = 1,
        Text = win.Cfg.V3Title or "Space", TextXAlignment = Enum.TextXAlignment.Center,
        TextColor3 = Color3.fromRGB(240, 240, 240), TextSize = 54, Font = Enum.Font.LuckiestGuy, ZIndex = 3,
    }, header)
    new("UIStroke", { Color = Color3.fromRGB(0, 0, 0), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual }, title)

    local min = new("TextButton", {
        Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -36, 0, 10), Text = "-", TextSize = 18,
        TextColor3 = Color3.fromRGB(240, 240, 240), BackgroundColor3 = Color3.fromRGB(35, 35, 40), BorderSizePixel = 0, ZIndex = 4,
    }, header)
    corner(min, 8)

    local content = new("Frame", {
        Position = UDim2.new(0, 12, 0, 88), Size = UDim2.new(1, -24, 1, -144), BackgroundTransparency = 1,
        ClipsDescendants = true, ZIndex = 2,
    }, main)

    local tabsBar = new("Frame", {
        Size = UDim2.new(1, -16, 0, 36), Position = UDim2.new(0, 8, 1, -44), BackgroundTransparency = 1, ZIndex = 5,
    }, main)

    local pages, buttons, order = {}, {}, {}

    function L.AddTab(tab, index)
        local page = new("ScrollingFrame", {
            Name = "V3Page_" .. tab.Name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 3, ScrollBarImageColor3 = Color3.fromRGB(110, 110, 118), Visible = false, ZIndex = 3,
        }, content)
        mountPage(tab, page, 0)
        bindCanvas(page, tab.Page, 18)
        pages[tab] = page

        local button = new("TextButton", {
            BackgroundTransparency = 1, BorderSizePixel = 0, Text = tab:LabelFor("Bottom"), TextSize = 10,
            Font = Enum.Font.GothamBold, TextColor3 = Color3.fromRGB(190, 190, 195), ZIndex = 6,
        }, tabsBar)
        corner(button, 8)
        button.MouseButton1Click:Connect(function() win:SelectTab(tab) end)
        buttons[tab] = button
        table.insert(order, tab)
    end

    function L.Relayout()
        local n = #order
        for i, tab in ipairs(order) do
            local b = buttons[tab]
            b.Size = UDim2.new(1 / n, -2, 0, 30)
            b.Position = UDim2.new((i - 1) / n, 1, 0.5, -15)
        end
    end

    function L.SelectTab(tab)
        for t, b in pairs(buttons) do
            b.TextColor3 = (t == tab) and Color3.fromRGB(240, 240, 240) or Color3.fromRGB(190, 190, 195)
        end
        for t, p in pairs(pages) do p.Visible = (t == tab) end
    end

    local minimized = false
    min.MouseButton1Click:Connect(function()
        minimized = not minimized
        min.Text = minimized and "+" or "-"
        content.Visible = not minimized
        tabsBar.Visible = not minimized
        main.Size = minimized and UDim2.fromOffset(math.min(panelWidth, 300), 94) or UDim2.fromOffset(panelWidth, panelHeight)
    end)

    local function clampPosition(raw)
        local camera = workspace.CurrentCamera
        local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
        local size = main.AbsoluteSize
        local inset = GuiService:GetGuiInset()
        local x = math.clamp(raw.X.Offset, 0, math.max(0, viewport.X - size.X))
        local y = math.clamp(raw.Y.Offset, 0, math.max(0, viewport.Y - inset.Y - size.Y))
        return UDim2.fromOffset(x, y)
    end
    main.Position = clampPosition(main.Position)
    Library.SharedPosition = main.Position
    makeDraggable(header, main, function(pos) Library.SharedPosition = pos end, clampPosition)

    function L.SetVisible(v) gui.Enabled = v end
    function L.ApplyBackground(id)
        setImage(art, id)
        setImage(headerArt, id)
    end
    function L.SetTitle(t) title.Text = t end
    function L.Destroy() gui:Destroy() end
    return L
end

-- ───────────────────── Rail (V4 / Clean Hub) ─────────────────────
Layouts.Rail = function(win)
    local panelWidth, panelHeight = sizeFor(win, 340, 495)
    local gui = newScreenGui(win.Name, { IgnoreGuiInset = true })
    local L = { Gui = gui }

    local main = new("Frame", {
        Name = "CleanHubV4", Size = UDim2.fromOffset(panelWidth, panelHeight),
        Position = Library.SharedPosition or UDim2.new(0, 20, 0, 110),
        BackgroundColor3 = Color3.fromRGB(9, 9, 12), BackgroundTransparency = 0.08, BorderSizePixel = 0, Active = true,
    }, gui)
    corner(main, 18)
    stroke(main, Color3.fromRGB(120, 120, 130), 1.3)

    local bg = new("ImageLabel", {
        Name = "CleanHubBackground", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ImageTransparency = 0.12,
        ScaleType = Enum.ScaleType.Crop, ZIndex = 1,
    }, main)
    corner(bg, 18)
    local overlay = new("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.52,
        BorderSizePixel = 0, ZIndex = 2,
    }, main)
    corner(overlay, 18)

    local rail = new("Frame", {
        Name = "Categories", Position = UDim2.new(1, -85, 0, 0), Size = UDim2.new(0, 85, 1, 0),
        BackgroundColor3 = Color3.fromRGB(12, 12, 16), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3,
    }, main)
    corner(rail, 18)

    local brand = new("TextLabel", {
        Size = UDim2.fromOffset(210, 30), Position = UDim2.fromOffset(74, 11), BackgroundTransparency = 1,
        Text = win.Title, TextColor3 = Color3.fromRGB(245, 245, 248), TextSize = 20, Font = Enum.Font.GothamBlack,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4,
    }, main)
    new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(0.48, Color3.fromRGB(238, 220, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(156, 101, 220)),
        }),
        Rotation = 12,
    }, brand)
    new("TextLabel", {
        Size = UDim2.fromOffset(170, 16), Position = UDim2.fromOffset(76, 38), BackgroundTransparency = 1,
        Text = win.Subtitle, TextColor3 = Color3.fromRGB(255, 255, 255), TextSize = 9, Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4,
    }, main)

    local avatar = new("ImageLabel", {
        Name = "Avatar", Size = UDim2.fromOffset(46, 46), Position = UDim2.fromOffset(20, 8),
        BackgroundColor3 = Color3.fromRGB(20, 20, 25),
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LP.UserId) .. "&w=150&h=150",
        ScaleType = Enum.ScaleType.Crop, ZIndex = 5,
    }, main)
    corner(avatar, 31)
    stroke(avatar, Color3.fromRGB(255, 255, 255), 2)

    local body = new("Frame", {
        Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, -85, 1, 0), BackgroundTransparency = 1, ZIndex = 3,
    }, main)
    local header = new("Frame", {
        Size = UDim2.new(1, -30, 0, 92), Position = UDim2.fromOffset(18, 8), BackgroundTransparency = 1, Active = true, ZIndex = 4,
    }, body)
    local heading = new("TextLabel", {
        Size = UDim2.new(1, -50, 1, 0), BackgroundTransparency = 1, Text = "", Visible = false,
        TextColor3 = Color3.fromRGB(238, 238, 242), TextSize = 25, Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5,
    }, header)
    local min = new("TextButton", {
        Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -30, 0, 12), BackgroundColor3 = Color3.fromRGB(35, 35, 42),
        Text = "−", TextColor3 = Color3.fromRGB(235, 235, 240), TextSize = 18, Font = Enum.Font.GothamBold,
        AutoButtonColor = false, ZIndex = 5,
    }, header)
    corner(min, 9)

    local content = new("Frame", {
        Position = UDim2.fromOffset(10, 76), Size = UDim2.new(1, -18, 1, -88), BackgroundColor3 = Color3.fromRGB(10, 10, 14),
        BackgroundTransparency = 0.24, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 4,
    }, body)
    corner(content, 13)

    local nav = new("Frame", {
        Size = UDim2.new(1, -10, 0, 150), Position = UDim2.fromOffset(5, 104), BackgroundTransparency = 1, ZIndex = 4,
    }, rail)
    new("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, nav)

    local pages, buttons, labels = {}, {}, {}

    function L.AddTab(tab, index)
        local page = new("ScrollingFrame", {
            Name = "V4Page_" .. tab.Name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 3, ScrollBarImageColor3 = Color3.fromRGB(150, 150, 158), Visible = false, ZIndex = 5,
        }, content)
        mountPage(tab, page, -8)
        bindCanvas(page, tab.Page, 18)
        pages[tab] = page

        local text = tab:LabelFor("Rail")
        labels[tab] = text
        local b = new("TextButton", {
            LayoutOrder = index, Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 1, BorderSizePixel = 0, Text = "  " .. text, TextColor3 = Color3.fromRGB(255, 255, 255),
            TextSize = 10, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, ZIndex = 5,
        }, nav)
        corner(b, 8)
        b.MouseButton1Click:Connect(function() win:SelectTab(tab) end)
        buttons[tab] = b
    end

    function L.SelectTab(tab)
        for t, p in pairs(pages) do p.Visible = (t == tab) end
        for t, b in pairs(buttons) do
            b.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            b.BackgroundTransparency = (t == tab) and 0.18 or 1
            b.TextColor3 = (t == tab) and Color3.fromRGB(12, 12, 16) or Color3.fromRGB(255, 255, 255)
        end
        heading.Text = labels[tab] or ""
    end

    local minimized = false
    min.MouseButton1Click:Connect(function()
        minimized = not minimized
        content.Visible = not minimized
        rail.Visible = not minimized
        main.Size = minimized and UDim2.fromOffset(math.min(panelWidth, 220), 62) or UDim2.fromOffset(panelWidth, panelHeight)
        min.Text = minimized and "+" or "−"
    end)

    local function clampPosition(position)
        local camera = workspace.CurrentCamera
        local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
        local size = main.AbsoluteSize
        local x = position.X.Scale * viewport.X + position.X.Offset
        local y = position.Y.Scale * viewport.Y + position.Y.Offset
        x = math.clamp(x, 0, math.max(0, viewport.X - size.X))
        y = math.clamp(y, 0, math.max(0, viewport.Y - size.Y))
        return UDim2.fromOffset(x, y)
    end
    main.Position = clampPosition(main.Position)
    Library.SharedPosition = main.Position
    makeDraggable(header, main, function(pos) Library.SharedPosition = pos end, clampPosition)

    function L.SetVisible(v) gui.Enabled = v end
    function L.ApplyBackground(id) setImage(bg, id) end
    function L.SetTitle(t) brand.Text = t end
    function L.Destroy() gui:Destroy() end
    return L
end

-- ═════════════════════════════════════════════════════════════════
--  Window
-- ═════════════════════════════════════════════════════════════════
local Window = {}
Window.__index = Window

function Tab:LabelFor(layout)
    if self.Labels[layout] then return self.Labels[layout] end
    if self.Label then return self.Label end
    if layout == "Sidebar" then return self.Name end
    return string.upper(self.Name)
end

--[[
    Library:CreateWindow({
        Name         = "SpaceHub",            -- ชื่อ ScreenGui
        Title        = "Space Hub",
        Subtitle     = "discord.gg/space-hub",
        Wordmark     = "SPACE",               -- ข้อความใหญ่ของ layout Flat
        Layout       = "Sidebar",             -- Flat | Sidebar | Bottom | Rail
        RowStyle     = "Classic",             -- Classic | Card
        ToggleKey    = Enum.KeyCode.RightControl,
        MinimizeKey  = Enum.KeyCode.LeftControl, -- เฉพาะ Sidebar (false = ปิด)
        Size         = Vector2.new(w, h),     -- (ไม่ใส่ = ขนาดเดิมของแต่ละ layout)
        Identity     = { Prefix=, Name=, Footer= } | false,  -- กล่องโปรไฟล์ของ Sidebar
        Intro        = true,                  -- แอนิเมชันเปิด + แจ้งเตือน (Sidebar)
        LoadedMessage= "Space Hub loaded!",
        BackgroundIndex = 1, Backgrounds = { "assetId", ... },
    })
]]
function Library:CreateWindow(cfg)
    cfg = cfg or {}
    local win = setmetatable({}, Window)
    win.Cfg = cfg
    win.Name = cfg.Name or "SpaceHub"
    win.Title = cfg.Title or "Space Hub"
    win.Subtitle = cfg.Subtitle or "discord.gg/space-hub"
    win.Wordmark = cfg.Wordmark or "SPACE"
    win.RowStyle = cfg.RowStyle or "Classic"
    win.ToggleKey = cfg.ToggleKey or Enum.KeyCode.RightControl
    win.Tabs = {}
    win.Visible = true
    if cfg.Backgrounds then Library.Backgrounds = cfg.Backgrounds end
    if cfg.BackgroundIndex ~= nil then Library.BackgroundIndex = cfg.BackgroundIndex end
    table.insert(Library.Windows, win)
    win._hotkey = registerHotkey(function() return win.ToggleKey end, function() win:Toggle() end)
    win:SetLayout(cfg.Layout or "Sidebar")
    return win
end

function Window:SetLayout(name)
    local builder = Layouts[name]
    if not builder then error("[SpaceHubUI] Unknown layout: " .. tostring(name)) end
    for _, t in ipairs(self.Tabs) do t.Page.Parent = nil end
    if self._layout then self._layout.Destroy() end
    self.Layout = name
    local L = builder(self)
    self._layout = L
    for i, t in ipairs(self.Tabs) do L.AddTab(t, i) end
    if L.Relayout then L.Relayout() end
    local active = self.ActiveTab or self.Tabs[1]
    if active then
        self.ActiveTab = active
        L.SelectTab(active)
    end
    L.ApplyBackground(Library.Backgrounds[Library.BackgroundIndex])
    L.SetVisible(self.Visible)
    recolor(L.Gui)
end

function Window:AddTab(name, cfg)
    cfg = cfg or {}
    local tab = setmetatable({
        Window = self, Name = name, Labels = cfg.Labels or {}, Label = cfg.Label,
        Elements = {}, _order = 0, Style = cfg.RowStyle or self.RowStyle,
    }, Tab)
    local page = new("Frame", {
        Name = "FlatPage_" .. name, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, Visible = true,
    })
    if tab.Style == "Card" then
        new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 7) }, page)
    else
        new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, page)
        new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, page)
    end
    tab.Page = page
    table.insert(self.Tabs, tab)
    local L = self._layout
    if L then
        L.AddTab(tab, #self.Tabs)
        if L.Relayout then L.Relayout() end
        if not self.ActiveTab then self:SelectTab(tab) end
    end
    return tab
end

function Window:GetTab(name)
    for _, t in ipairs(self.Tabs) do if t.Name == name then return t end end
end

function Window:SelectTab(tab)
    if type(tab) == "string" then tab = self:GetTab(tab) end
    if not tab then return end
    self.ActiveTab = tab
    if self._layout then self._layout.SelectTab(tab) end
    safeCall(self.Cfg.OnTabChanged, tab.Name)
end

function Window:SetVisible(v)
    self.Visible = v and true or false
    if self._layout then self._layout.SetVisible(self.Visible) end
end
function Window:Show() self:SetVisible(true) end
function Window:Hide() self:SetVisible(false) end
function Window:Toggle() self:SetVisible(not self.Visible) end

function Window:SetToggleKey(key) self.ToggleKey = key end
function Window:SetTitle(t)
    self.Title = t
    if self._layout then self._layout.SetTitle(t) end
end
function Window:Notify(text, dur) Library:Notify(text, dur) end
function Window:_ApplyBackground(id)
    if self._layout then self._layout.ApplyBackground(id) end
end

function Window:Destroy()
    if self._hotkey then self._hotkey.Dead = true end
    for _, t in ipairs(self.Tabs) do
        for _, e in ipairs(t.Elements) do
            if e._hotkey then e._hotkey.Dead = true end
        end
    end
    if self._layout then self._layout.Destroy() end
    for i, w in ipairs(Library.Windows) do
        if w == self then table.remove(Library.Windows, i) break end
    end
end

-- ═════════════════════════════════════════════════════════════════
--  MiniPanel  (หน้าต่างเล็กแบบ SPACE BYPASS / SPACE LAGGER)
-- ═════════════════════════════════════════════════════════════════
local Panel = {}
Panel.__index = Panel

local MUTED   = Color3.fromRGB(80, 80, 85)
local SEG_ON  = Color3.fromRGB(30, 30, 35)
local SEG_OFF = Color3.fromRGB(15, 15, 18)

--[[
    local panel = Library:CreateMiniPanel({
        Name = "SpaceBypass", Title = "SPACE BYPASS", Subtitle = "discord.gg/spaceduels",
        Size = Vector2.new(230, 145), Position = UDim2.new(1, -245, 0.5, -72),
        StatusIdle = "STATUS: IDLE", StatusActive = "STATUS: ACTIVE",
    })
]]
function Library:CreateMiniPanel(cfg)
    cfg = cfg or {}
    local p = setmetatable({ Cfg = cfg, Pills = {} }, Panel)
    local gui = newScreenGui(cfg.Name or "SpaceMiniPanel", { DisplayOrder = cfg.DisplayOrder or 0 })
    if cfg.Enabled == false then gui.Enabled = false end
    p.Gui = gui

    local size = cfg.Size or Vector2.new(230, 145)
    local main = new("Frame", {
        Size = UDim2.fromOffset(size.X, size.Y), Position = cfg.Position or UDim2.new(1, -245, 0.5, -72),
        BackgroundColor3 = Color3.fromRGB(8, 8, 10), BackgroundTransparency = 0.32, BorderSizePixel = 0,
        ClipsDescendants = true, ZIndex = 1,
    }, gui)
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
    local ms = Instance.new("UIStroke", main)
    ms.Color = Color3.fromRGB(255, 255, 255)
    ms.Thickness = 1
    ms.Transparency = 0.3
    makeDraggable(main)
    p.Main = main

    local auxBg = new("ImageLabel", {
        Name = "SpaceBackground", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "",
        ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.08, ZIndex = 1, Visible = false,
    }, main)
    Instance.new("UICorner", auxBg).CornerRadius = UDim.new(0, 12)
    p.BgImage = auxBg

    local auxGrad = new("Frame", {
        Name = "SpaceBackgroundGradient", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(8, 8, 10),
        BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 0, Visible = true,
    }, main)
    Instance.new("UICorner", auxGrad).CornerRadius = UDim.new(0, 12)
    new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 30, 38)),
            ColorSequenceKeypoint.new(0.55, Color3.fromRGB(9, 9, 12)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(2, 2, 4)),
        }),
        Rotation = 135,
    }, auxGrad)
    p.BgGrad = auxGrad

    p.TitleLabel = new("TextLabel", {
        Size = UDim2.new(0, 125, 0, 18), Position = UDim2.new(0, 10, 0, 5), BackgroundTransparency = 1,
        Text = cfg.Title or "SPACE PANEL", TextColor3 = Color3.fromRGB(255, 255, 255), Font = Enum.Font.GothamBlack,
        TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2,
    }, main)
    new("TextLabel", {
        Size = UDim2.new(0, 120, 0, 10), Position = UDim2.new(0, 10, 0, 22), BackgroundTransparency = 1,
        Text = cfg.Subtitle or "discord.gg/spaceduels", TextColor3 = MUTED, Font = Enum.Font.GothamBold,
        TextSize = 7, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2,
    }, main)
    new("Frame", {
        Size = UDim2.new(1, -20, 0, 1), Position = UDim2.new(0, 10, 0, 34), BackgroundColor3 = Color3.fromRGB(25, 25, 30),
        BorderSizePixel = 0, ZIndex = 2,
    }, main)
    p.StatusLabel = new("TextLabel", {
        Size = UDim2.new(1, -20, 0, 22), Position = UDim2.new(0, 10, 0, 38), BackgroundTransparency = 1,
        Text = cfg.StatusIdle or "STATUS: IDLE", TextColor3 = Color3.fromRGB(255, 255, 255), Font = Enum.Font.GothamBold,
        TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2,
    }, main)
    new("Frame", {
        Size = UDim2.new(1, -20, 0, 1), Position = UDim2.new(0, 10, 0, 52), BackgroundColor3 = Color3.fromRGB(25, 25, 30),
        BorderSizePixel = 0, ZIndex = 2,
    }, main)

    table.insert(Library.Panels, p)
    p:_ApplyBackground(Library.Backgrounds[Library.BackgroundIndex])
    recolor(gui)
    return p
end

function Panel:_ApplyBackground(id)
    if self.BgImage and self.BgImage.Parent then
        self.BgImage.Visible = id ~= nil
        if id then self.BgImage.Image = "rbxassetid://" .. tostring(id) end
    end
    if self.BgGrad and self.BgGrad.Parent then self.BgGrad.Visible = id == nil end
end

function Panel:SetVisible(v) self.Gui.Enabled = v and true or false end
function Panel:SetTitle(t) self.TitleLabel.Text = t end
function Panel:SetStatus(t) self.StatusLabel.Text = t end

-- เปิด/ปิดสถานะ (ข้อความ STATUS + สวิตช์ pill)
function Panel:SetActive(on)
    self.Active = on and true or false
    self.StatusLabel.Text = on and (self.Cfg.StatusActive or "STATUS: ACTIVE") or (self.Cfg.StatusIdle or "STATUS: IDLE")
    self.StatusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    for _, pill in ipairs(self.Pills) do
        pill.Bg.BackgroundColor3 = on and Color3.fromRGB(60, 60, 65) or Color3.fromRGB(25, 25, 30)
        pill.Dot.Position = on and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
        pill.Dot.BackgroundColor3 = on and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(55, 55, 60)
    end
end

function Panel:AddLabel(cfg)
    local l = new("TextLabel", {
        Size = cfg.Size or UDim2.new(0, 100, 0, 12), Position = cfg.Position or UDim2.new(0, 120, 0, 58),
        BackgroundTransparency = 1, Text = cfg.Text or "", TextColor3 = cfg.Color or MUTED, Font = Enum.Font.GothamBold,
        TextSize = cfg.TextSize or 9, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2,
    }, self.Main)
    recolor(l)
    return l
end

-- ปุ่มสลับ 2+ ตัวเลือก เช่น PC | MOBILE  หรือ V1 | V2
function Panel:AddSegmented(cfg)
    local options = cfg.Options or { "PC", "MOBILE" }
    local n = #options
    local container = new("Frame", {
        Size = cfg.Size or UDim2.new(0, 100, 0, 22), Position = cfg.Position or UDim2.new(0, 10, 0, 58),
        BackgroundColor3 = SEG_OFF, BorderSizePixel = 0, ZIndex = 2,
    }, self.Main)
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 6)
    local cs = Instance.new("UIStroke", container)
    cs.Color = Color3.fromRGB(30, 30, 35)
    cs.Thickness = 1

    local obj = { Instance = container, Value = cfg.Default or options[1] }
    local buttons = {}
    local function refresh()
        for opt, b in pairs(buttons) do
            local on = opt == obj.Value
            b.BackgroundColor3 = on and SEG_ON or SEG_OFF
            b.TextColor3 = on and Color3.fromRGB(255, 255, 255) or MUTED
        end
    end
    for i, opt in ipairs(options) do
        local b = new("TextButton", {
            Size = UDim2.new(1 / n, 0, 1, 0), Position = UDim2.new((i - 1) / n, 0, 0, 0), BackgroundColor3 = SEG_OFF,
            BackgroundTransparency = 0, BorderSizePixel = 0, Text = tostring(opt), TextColor3 = MUTED,
            Font = Enum.Font.GothamBold, TextSize = cfg.TextSize or 8, ZIndex = 3,
        }, container)
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        buttons[opt] = b
        b.MouseButton1Click:Connect(function() obj:Set(opt) end)
    end
    function obj:Set(v, silent)
        obj.Value = v
        refresh()
        if not silent then safeCall(cfg.Callback, v) end
    end
    function obj:Get() return obj.Value end
    function obj:SetVisible(v) container.Visible = v end
    refresh()
    recolor(container)
    return obj
end

-- กล่องตัวเลข  [ - | 12345 | + ]
function Panel:AddNumberBox(cfg)
    local min, max, step = cfg.Min or 0, cfg.Max or 100, cfg.Step or 1
    local container = new("Frame", {
        Size = cfg.Size or UDim2.new(0, 100, 0, 26), Position = cfg.Position or UDim2.new(0, 120, 0, 72),
        BackgroundColor3 = SEG_OFF, BorderSizePixel = 0, ZIndex = 2,
    }, self.Main)
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 6)
    local cs = Instance.new("UIStroke", container)
    cs.Color = Color3.fromRGB(30, 30, 35)
    cs.Thickness = 1
    local obj = { Instance = container, Value = cfg.Default or min }

    local function arrowBtn(text, pos)
        return new("TextButton", {
            Size = UDim2.new(0, 30, 1, 0), Position = pos, BackgroundTransparency = 1, Text = text,
            TextColor3 = Color3.fromRGB(150, 150, 155), Font = Enum.Font.GothamBold, TextSize = 18, ZIndex = 3,
        }, container)
    end
    local minus = arrowBtn("-", UDim2.new(0, 0, 0, 0))
    local box = new("TextBox", {
        Size = UDim2.new(1, -60, 1, 0), Position = UDim2.new(0, 30, 0, 0), BackgroundTransparency = 1,
        Text = tostring(obj.Value), TextColor3 = Color3.fromRGB(255, 255, 255), Font = Enum.Font.GothamBlack,
        TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3, ClearTextOnFocus = false,
    }, container)
    local area = new("TextButton", {
        Size = UDim2.new(1, -60, 1, 0), Position = UDim2.new(0, 30, 0, 0), BackgroundTransparency = 1, Text = "", ZIndex = 4,
    }, container)
    local plus = arrowBtn("+", UDim2.new(1, -30, 0, 0))

    function obj:Set(v, silent)
        obj.Value = math.clamp(v, min, max)
        box.Text = tostring(obj.Value)
        if not silent then safeCall(cfg.Callback, obj.Value) end
    end
    function obj:Get() return obj.Value end
    minus.MouseButton1Click:Connect(function() obj:Set(obj.Value - step) end)
    plus.MouseButton1Click:Connect(function() obj:Set(obj.Value + step) end)
    box.FocusLost:Connect(function()
        local num = tonumber(box.Text)
        if num then obj:Set(math.floor(num)) else box.Text = tostring(obj.Value) end
    end)
    area.MouseButton1Click:Connect(function() box:CaptureFocus() end)
    area.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.Touch then box:CaptureFocus() end
    end)
    recolor(container)
    return obj
end

-- แถบ "Click To Activate" + pill สวิตช์ (ใช้สำหรับโหมดมือถือ)
function Panel:AddPill(cfg)
    local container = new("Frame", {
        Size = cfg.Size or UDim2.new(1, 0, 0, 30), Position = cfg.Position or UDim2.new(0, 0, 0, 106),
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2,
    }, self.Main)
    new("TextLabel", {
        Size = UDim2.new(0.6, -12, 1, 0), Position = UDim2.new(0, 12, 0, 0), BackgroundTransparency = 1,
        Text = cfg.Text or "Click To Activate", TextColor3 = MUTED, Font = Enum.Font.GothamBold, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
    }, container)
    local pillBg = new("Frame", {
        Size = UDim2.new(0, 40, 0, 20), Position = UDim2.new(1, -52, 0.5, -10), BackgroundColor3 = Color3.fromRGB(25, 25, 30),
        BorderSizePixel = 0, ZIndex = 7,
    }, container)
    Instance.new("UICorner", pillBg).CornerRadius = UDim.new(0, 10)
    local ps = Instance.new("UIStroke", pillBg)
    ps.Color = Color3.fromRGB(35, 35, 40)
    ps.Thickness = 1
    local dot = new("Frame", {
        Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(0, 3, 0.5, -7), BackgroundColor3 = Color3.fromRGB(55, 55, 60),
        BorderSizePixel = 0, ZIndex = 8,
    }, pillBg)
    Instance.new("UICorner", dot).CornerRadius = UDim.new(0, 7)
    local click = new("TextButton", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 4,
    }, container)
    click.MouseButton1Click:Connect(function() safeCall(cfg.Callback) end)
    table.insert(self.Pills, { Bg = pillBg, Dot = dot })
    if cfg.Visible == false then container.Visible = false end
    recolor(container)
    return { Instance = container, SetVisible = function(_, v) container.Visible = v end }
end

-- ปุ่ม HOTKEY (label + ปุ่มกดเลือกคีย์)
function Panel:AddHotkey(cfg)
    local lbl = new("TextLabel", {
        Size = UDim2.new(0, 50, 0, 12), Position = cfg.LabelPosition or UDim2.new(0, 10, 0, 104), BackgroundTransparency = 1,
        Text = cfg.Text or "HOTKEY", TextColor3 = MUTED, Font = Enum.Font.GothamBold, TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2,
    }, self.Main)
    local btn = new("TextButton", {
        Size = UDim2.new(0, 70, 0, 22), Position = cfg.Position or UDim2.new(0, 68, 0, 118), BackgroundColor3 = SEG_OFF,
        BorderSizePixel = 0, Text = prettyKeyName(cfg.Default), TextColor3 = Color3.fromRGB(200, 200, 205),
        Font = Enum.Font.GothamBold, TextSize = 10, ZIndex = 3,
    }, self.Main)
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    local bs = Instance.new("UIStroke", btn)
    bs.Color = Color3.fromRGB(30, 30, 35)
    bs.Thickness = 1

    local obj = { Key = cfg.Default, Label = lbl, Button = btn }
    btn.MouseButton1Click:Connect(function()
        startKeyListen(btn, function(newKey)
            obj.Key = newKey
            btn.Text = prettyKeyName(newKey)
            safeCall(cfg.Callback, newKey)
        end)
    end)
    function obj:Set(k, silent)
        obj.Key = k
        btn.Text = prettyKeyName(k)
        if not silent then safeCall(cfg.Callback, k) end
    end
    function obj:Get() return obj.Key end
    function obj:SetVisible(v) lbl.Visible = v btn.Visible = v end
    if cfg.Visible == false then obj:SetVisible(false) end
    if cfg.OnPress then
        obj._hotkey = registerHotkey(function() return obj.Key end, function() safeCall(cfg.OnPress) end)
    end
    recolor(lbl)
    recolor(btn)
    return obj
end

function Panel:Destroy()
    self.Gui:Destroy()
    for i, p in ipairs(Library.Panels) do
        if p == self then table.remove(Library.Panels, i) break end
    end
end

-- ═════════════════════════════════════════════════════════════════
--  Floating buttons (ปุ่มลอยด้านข้างจอ ลากย้ายได้ จำตำแหน่งได้)
-- ═════════════════════════════════════════════════════════════════
--[[
    local fb = Library:CreateFloatingButtons({
        Columns = 2,
        SaveFile = "SpaceHub_btnpos.json",       -- nil = ไม่บันทึกตำแหน่ง
        Buttons = {
            { Label = "DROP\nBR",   Key = "DropBR",     Press = function() end },
            { Label = "AUTO\nBAT",  Key = "Lock", Toggle = true, Get = function() return false end, Set = function(v) end },
        },
    })
    fb:SetState("Lock", true)   -- เปลี่ยนสีปุ่มจากโค้ด
]]
function Library:CreateFloatingButtons(cfg)
    cfg = cfg or {}
    local BG_OFF = Color3.fromRGB(0, 0, 0)
    local BG_ON  = Color3.fromRGB(38, 38, 38)
    local FONT_SZ = cfg.TextSize or 8
    local BW = cfg.ButtonSize and cfg.ButtonSize.X or 55
    local BH = cfg.ButtonSize and cfg.ButtonSize.Y or 55
    local GAP = cfg.Gap or 4
    local COLS = cfg.Columns or 2
    local defs = cfg.Buttons or {}
    local ROWS = math.max(1, math.ceil(#defs / COLS))
    local CORNER = UDim.new(0, 12)

    local gui = newScreenGui(cfg.Name or "SpaceFloatingButtons", { IgnoreGuiInset = true, DisplayOrder = cfg.DisplayOrder or 20 })
    local container = new("Frame", {
        Name = "FloatingButtonsContainer", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
        ZIndex = 499, Visible = cfg.Visible ~= false,
    }, gui)

    local savedPos = {}
    local file = cfg.SaveFile
    if file then
        pcall(function()
            if readfile then
                local ok, content = pcall(readfile, file)
                if ok and content and content ~= "" then
                    local ok2, data = pcall(HttpService.JSONDecode, HttpService, content)
                    if ok2 and type(data) == "table" then savedPos = data end
                end
            end
        end)
    end
    local function savePositions()
        if not file then return end
        task.spawn(function()
            pcall(function()
                if not writefile then return end
                writefile(file, HttpService:JSONEncode(savedPos))
            end)
        end)
    end

    local vp = workspace.CurrentCamera.ViewportSize
    local CONTENT_W = COLS * BW + (COLS - 1) * GAP
    local CONTENT_H = ROWS * BH + (ROWS - 1) * GAP
    local BASE_X = vp.X - CONTENT_W - 10
    local BASE_Y = vp.Y / 2 - CONTENT_H / 2

    local obj = { Gui = gui, Container = container, Buttons = {}, _setters = {} }

    for i, def in ipairs(defs) do
        local col = def.Col or ((i - 1) % COLS)
        local row = def.Row or math.floor((i - 1) / COLS)
        local key = def.Key or ("Btn" .. i)
        local sp = savedPos[key]
        local initX = sp and sp.x or (BASE_X + col * (BW + GAP))
        local initY = sp and sp.y or (BASE_Y + row * (BH + GAP))
        local initOn = def.Toggle and def.Get and def.Get() or false

        local btn = new("TextButton", {
            Size = UDim2.new(0, BW, 0, BH), Position = UDim2.new(0, initX, 0, initY),
            BackgroundColor3 = initOn and BG_ON or BG_OFF, BackgroundTransparency = 0, BorderSizePixel = 0,
            Text = "", AutoButtonColor = false, ZIndex = 500, Active = true,
        }, container)
        Instance.new("UICorner", btn).CornerRadius = CORNER
        local bStroke = Instance.new("UIStroke", btn)
        bStroke.Color = initOn and Color3.fromRGB(180, 180, 180) or Color3.fromRGB(55, 55, 55)
        bStroke.Thickness = 0.5
        new("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = def.Label or key,
            TextColor3 = Color3.fromRGB(255, 255, 255), Font = Enum.Font.GothamBlack, TextSize = FONT_SZ,
            TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center,
            TextWrapped = true, ZIndex = 501,
        }, btn)

        local function setVis(v)
            btn.BackgroundColor3 = v and BG_ON or BG_OFF
            bStroke.Color = v and Color3.fromRGB(180, 180, 180) or Color3.fromRGB(55, 55, 55)
        end
        obj._setters[key] = setVis
        obj.Buttons[key] = btn

        local dragging, dragStartInput, dragStartPos, touchMoved = false, nil, nil, false
        btn.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                touchMoved = false
                dragStartInput = Vector2.new(inp.Position.X, inp.Position.Y)
                dragStartPos = Vector2.new(btn.Position.X.Offset, btn.Position.Y.Offset)
            end
        end)
        btn.InputChanged:Connect(function(inp)
            if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                local delta = Vector2.new(inp.Position.X, inp.Position.Y) - dragStartInput
                if delta.Magnitude > 6 then touchMoved = true end
                if touchMoved then
                    local vp2 = workspace.CurrentCamera.ViewportSize
                    local newX = math.clamp(dragStartPos.X + delta.X, 0, vp2.X - BW)
                    local newY = math.clamp(dragStartPos.Y + delta.Y, 0, vp2.Y - BH)
                    btn.Position = UDim2.new(0, newX, 0, newY)
                end
            end
        end)
        btn.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragging = false
                savedPos[key] = { x = btn.Position.X.Offset, y = btn.Position.Y.Offset }
                savePositions()
                if not touchMoved then
                    if def.Toggle then
                        local newVal = not (def.Get and def.Get() or false)
                        if def.Set then safeCall(def.Set, newVal) end
                        setVis(newVal)
                    else
                        safeCall(def.Press)
                        TweenService:Create(btn, TweenInfo.new(0.07), { BackgroundColor3 = Color3.fromRGB(40, 40, 40) }):Play()
                        task.delay(0.18, function()
                            if btn.Parent then
                                TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = BG_OFF }):Play()
                            end
                        end)
                    end
                end
                touchMoved = false
            end
        end)
    end

    function obj:SetVisible(v) container.Visible = v and true or false end
    function obj:SetState(key, v) local s = obj._setters[key] if s then s(v and true or false) end end
    function obj:Destroy() gui:Destroy() end
    recolor(gui)
    return obj
end

-- ═════════════════════════════════════════════════════════════════
--  Progress bars  (V1 pill / V2 compact / V3 large)
-- ═════════════════════════════════════════════════════════════════
local function progressParent()
    local parent = Library.Config.ProgressParent
    if parent then return parent end
    local ok = pcall(function() return CoreGui.Name end)
    if ok then return CoreGui end
    return guiParent()
end

local function startStats(update, alive)
    local frames, last = 0, tick()
    local conn
    conn = RunService.RenderStepped:Connect(function()
        if not alive() then conn:Disconnect() return end
        frames = frames + 1
        local now = tick()
        if now - last >= 1 then
            local fps = math.floor(frames / (now - last))
            local ping = "--"
            pcall(function()
                ping = tostring(math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()))
            end)
            update(fps, ping)
            frames, last = 0, now
        end
    end)
    return conn
end

--[[
    local bar = Library:CreateProgressBar({
        Style = "V1" | "V2" | "V3",
        Scale = 1.05,               -- 0.75 - 1.5
        Color = Color3.fromRGB(245,245,245),
        Title = "STEAL",            -- (V1)
        ModeText = "NORMAL 62 RADIUS", -- (V3)
        PercentColor = Color3.fromRGB(0,0,0), -- (V1) ต้นฉบับเป็นสีดำ
    })
    bar:SetProgress(0.5)    -- 0..1
    bar:Reset()
    bar:SetScale(1.2)       -- สร้างใหม่ตามต้นฉบับ
    bar:Destroy()
]]
function Library:CreateProgressBar(cfg)
    cfg = cfg or {}
    local style = cfg.Style or "V1"
    local sizeFactor = math.clamp(tonumber(cfg.Scale) or 1.05, 0.75, 1.5)
    local barColor = cfg.Color or Color3.fromRGB(245, 245, 245)
    local parent = progressParent()
    local name = cfg.Name or "SpaceProgressBar"

    local old = parent:FindFirstChild(name)
    if old then old:Destroy() end

    local gui = new("ScreenGui", {
        Name = name, ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, parent)

    local obj = { Gui = gui, Style = style }
    local fill, percentLabel
    local alive = function() return gui.Parent ~= nil end

    if style == "V2" then
        local shadow = new("Frame", {
            Position = UDim2.new(0.5, -151 * sizeFactor, 1, -70 * sizeFactor), Size = UDim2.new(0, 300, 0, 54),
            BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.35, BorderSizePixel = 0,
        })
        corner(shadow, 11)
        new("UIScale", { Scale = sizeFactor }, shadow)

        local bar = new("TextButton", {
            Name = "CompactProgressBarV2", Position = UDim2.new(0.5, -154 * sizeFactor, 1, -74 * sizeFactor),
            Size = UDim2.new(0, 300, 0, 54), BackgroundColor3 = Color3.fromRGB(5, 6, 8), BorderSizePixel = 0,
            Text = "", AutoButtonColor = false, Active = true,
        }, gui)
        corner(bar, 12)
        stroke(bar, Color3.fromRGB(0, 0, 0), 1.5)
        new("UIScale", { Scale = sizeFactor }, bar)
        makeDraggable(bar)

        local avatar = new("ImageLabel", {
            Position = UDim2.new(0, 8, 0, 8), Size = UDim2.new(0, 36, 0, 36), BackgroundColor3 = Color3.fromRGB(12, 12, 14),
            BorderSizePixel = 0,
        }, bar)
        corner(avatar, 10)
        stroke(avatar, Color3.fromRGB(70, 70, 75), 1)
        pcall(function()
            avatar.Image = Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
        end)

        percentLabel = new("TextLabel", {
            Position = UDim2.new(0, 52, 0, 8), Size = UDim2.new(0, 46, 0, 16), BackgroundTransparency = 1, Text = "0%",
            TextColor3 = Color3.fromRGB(245, 245, 245), TextSize = 14, Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
        }, bar)
        local statsLabel = new("TextLabel", {
            Position = UDim2.new(0, 108, 0, 9), Size = UDim2.new(1, -116, 0, 13), BackgroundTransparency = 1,
            Text = "FPS --  |  PING --ms", TextColor3 = Color3.fromRGB(180, 182, 188), TextSize = 8,
            Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 3,
        }, bar)
        local track = new("Frame", {
            Position = UDim2.new(0, 52, 1, -14), Size = UDim2.new(1, -60, 0, 6), BackgroundColor3 = Color3.fromRGB(22, 22, 25),
            BorderSizePixel = 0, ClipsDescendants = true,
        }, bar)
        corner(track, 6)
        fill = new("Frame", {
            Name = "LeftToRightFill", Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = barColor, BorderSizePixel = 0,
        }, track)
        corner(fill, 5)
        new("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, barColor:Lerp(Color3.new(1, 1, 1), 0.18)),
                ColorSequenceKeypoint.new(1, barColor),
            }),
        }, fill)
        startStats(function(fps, ping)
            statsLabel.Text = "FPS " .. fps .. "  |  PING " .. ping .. "ms  |  " .. os.date("%I:%M %p")
        end, alive)

    elseif style == "V3" then
        local bar = new("Frame", {
            Name = "StealBarV3", Active = true, ZIndex = 50, AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.new(0, 324, 0, 58),
            BackgroundColor3 = Color3.fromRGB(12, 12, 14), BorderSizePixel = 0,
        }, gui)
        corner(bar, 16)
        new("UIGradient", {
            Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(110, 110, 118)), Rotation = 90,
        }, bar)
        local barStroke = new("UIStroke", {
            Color = Color3.fromRGB(254, 254, 254), Thickness = 2.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.25,
        }, bar)
        new("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(90, 90, 90)),
                ColorSequenceKeypoint.new(0.48, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(90, 90, 90)),
            }),
        }, barStroke)
        local edge = new("Frame", {
            Name = "Edge", ZIndex = 49, Position = UDim2.new(0, -4, 0, -4), Size = UDim2.new(1, 8, 1, 8),
            BackgroundColor3 = Color3.fromRGB(0, 0, 0), BorderSizePixel = 0,
        }, bar)
        corner(edge, 20)
        new("UIScale", { Scale = sizeFactor }, bar)
        makeDraggable(bar)

        percentLabel = new("TextLabel", {
            Name = "StealPercent", ZIndex = 54, Position = UDim2.new(0, 11, 0, 2), Size = UDim2.new(0, 90, 0, 18),
            BackgroundTransparency = 1, Text = "0%", TextColor3 = Color3.fromRGB(255, 255, 255), TextSize = 17,
            Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left,
        }, bar)
        local function small(nm, pos, sz, text, align)
            return new("TextLabel", {
                Name = nm, ZIndex = 54, Position = pos, Size = sz, BackgroundTransparency = 1, Text = text,
                TextColor3 = Color3.fromRGB(190, 190, 198), TextSize = 11, Font = Enum.Font.GothamBold, TextXAlignment = align,
            }, bar)
        end
        local fpsLabel = small("StealFps", UDim2.new(0, 11, 0, 21), UDim2.new(0, 90, 0, 13), "FPS: --", Enum.TextXAlignment.Left)
        local modeInfo = small("StealModeInfo", UDim2.new(0.5, -80, 0, 21), UDim2.new(0, 160, 0, 13),
            cfg.ModeText or "NORMAL 62 RADIUS", Enum.TextXAlignment.Center)
        local pingLabel = small("StealPing", UDim2.new(1, -101, 0, 21), UDim2.new(0, 90, 0, 13), "PING: --", Enum.TextXAlignment.Right)
        obj.ModeLabel = modeInfo

        local track = new("Frame", {
            Name = "StealBarTrack", ZIndex = 51, ClipsDescendants = true, Position = UDim2.new(0, 9, 1, -22),
            Size = UDim2.new(1, -18, 0, 16), BackgroundColor3 = Color3.fromRGB(22, 22, 26), BorderSizePixel = 0,
        }, bar)
        corner(track, 8)
        fill = new("Frame", {
            Name = "Fill", ZIndex = 52, Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(254, 254, 254),
            BorderSizePixel = 0,
        }, track)
        corner(fill, 8)
        new("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(150, 150, 150)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 150, 150)),
            }),
        }, fill)
        startStats(function(fps, ping)
            fpsLabel.Text = "FPS: " .. fps
            pingLabel.Text = "PING: " .. ping .. "ms"
        end, alive)

    else -- V1
        local gs = isMobile() and 0.8 or 1
        local shadow = new("Frame", {
            Name = "StealBarShadow", ZIndex = 9,
            Position = UDim2.new(0.5, -177 * gs * sizeFactor, 1, -39 * gs * sizeFactor),
            Size = UDim2.new(0, 352 * gs, 0, 35 * gs), BackgroundColor3 = Color3.fromRGB(0, 0, 0),
            BackgroundTransparency = 0.35, BorderSizePixel = 0,
        }, gui)
        new("UIScale", { Scale = sizeFactor }, shadow)
        Instance.new("UICorner", shadow).CornerRadius = UDim.new(0, 14)

        local bar = new("TextButton", {
            Name = "StealBar", ZIndex = 10, ClipsDescendants = true,
            Position = UDim2.new(0.5, -180 * gs * sizeFactor, 1, -43 * gs * sizeFactor),
            Size = UDim2.new(0, 352 * gs, 0, 35 * gs), BackgroundColor3 = Color3.fromRGB(8, 8, 9),
            BackgroundTransparency = 0, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Active = true,
        }, gui)
        new("UIScale", { Scale = sizeFactor }, bar)
        makeDraggable(bar)
        makeDraggable(shadow)
        local function updateShadow()
            shadow.Position = UDim2.new(bar.Position.X.Scale, bar.Position.X.Offset - 3 * gs,
                bar.Position.Y.Scale, bar.Position.Y.Offset + 3 * gs)
        end
        bar:GetPropertyChangedSignal("Position"):Connect(updateShadow)
        updateShadow()

        Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 19)
        local bs = Instance.new("UIStroke", bar)
        bs.Color = Color3.fromRGB(0, 0, 0)
        bs.Thickness = 1.5
        bs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        bs.Transparency = 0.1
        new("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 22, 24)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(3, 3, 4)),
            }),
            Rotation = 0,
        }, bar)

        local track = new("Frame", {
            Name = "ProgressTrack", ZIndex = 11, Size = UDim2.new(0, 210 * gs, 1, 0),
            BackgroundColor3 = Color3.fromRGB(22, 22, 22), BorderSizePixel = 0, ClipsDescendants = true,
        }, bar)
        Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
        local ts = Instance.new("UIStroke", track)
        ts.Thickness = 1.5
        ts.Color = Color3.fromRGB(22, 22, 22)
        ts.Transparency = 1

        fill = new("Frame", {
            Name = "LeftToRightFill", ZIndex = 11, Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = barColor,
            BackgroundTransparency = 0.08, BorderSizePixel = 0,
        }, track)
        Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 14)
        new("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, barColor:Lerp(Color3.new(1, 1, 1), 0.18)),
                ColorSequenceKeypoint.new(0.5, barColor),
                ColorSequenceKeypoint.new(1, barColor:Lerp(Color3.new(0, 0, 0), 0.16)),
            }),
        }, fill)

        local dot = new("Frame", {
            Name = "DotPoint", ZIndex = 12, Position = UDim2.new(0, 12 * gs, 0.5, -4 * gs), Size = UDim2.new(0, 8 * gs, 0, 8 * gs),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0.3, BorderSizePixel = 0, Visible = false,
        }, bar)
        Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

        percentLabel = new("TextLabel", {
            Name = "Percent", ZIndex = 12, Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(1, -14 * gs, 1, 0),
            BackgroundTransparency = 1, Text = "", TextColor3 = cfg.PercentColor or Color3.fromRGB(0, 0, 0),
            TextSize = 10 * gs, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Right, Visible = true,
        }, bar)
        new("TextLabel", {
            Name = "StealTitle", ZIndex = 13, Position = UDim2.new(0, 15 * gs, 0, 0), Size = UDim2.new(0, 125 * gs, 1, 0),
            BackgroundTransparency = 1, Text = cfg.Title or "STEAL", TextColor3 = Color3.fromRGB(245, 245, 245),
            TextSize = 12 * gs, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left,
        }, track)
        new("Frame", {
            Name = "StatsDivider", ZIndex = 13, Position = UDim2.new(0, 212 * gs, 0, 5 * gs), Size = UDim2.new(0, 1 * gs, 1, -10 * gs),
            BackgroundColor3 = Color3.fromRGB(45, 45, 48), BorderSizePixel = 0,
        }, bar)
        local statsLabel = new("TextLabel", {
            Name = "Stats", ZIndex = 13, Position = UDim2.new(0, 224 * gs, 0, 0), Size = UDim2.new(0, 125 * gs, 1, 0),
            BackgroundTransparency = 1, Text = "FPS: --   PING: --", TextColor3 = Color3.fromRGB(235, 235, 238),
            TextSize = 11 * gs, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left,
        }, bar)
        startStats(function(fps, ping)
            statsLabel.Text = "FPS:" .. tostring(fps) .. "   PING:" .. ping
        end, alive)
    end

    obj.Fill = fill
    obj.PercentLabel = percentLabel

    function obj:SetProgress(p)
        p = math.clamp(p or 0, 0, 1)
        fill.Size = UDim2.new(p, 0, 1, 0)
        percentLabel.Text = tostring(math.floor(p * 100)) .. "%"
    end
    function obj:SetText(t) percentLabel.Text = t end
    function obj:SetModeText(t) if obj.ModeLabel then obj.ModeLabel.Text = t end end
    function obj:Reset()
        fill.Size = UDim2.new(0, 0, 1, 0)
        percentLabel.Text = (style == "V1") and "" or "0%"
    end
    function obj:SetVisible(v) gui.Enabled = v and true or false end
    function obj:SetScale(s)
        local newCfg = {}
        for k, v in pairs(cfg) do newCfg[k] = v end
        newCfg.Scale = s
        gui:Destroy()
        local nb = Library:CreateProgressBar(newCfg)
        for k, v in pairs(nb) do obj[k] = v end
    end
    function obj:Destroy() gui:Destroy() end
    obj:Reset()
    return obj
end

-- ข้อความตัวเลขกลางจอ (เช่น ตัวนับ ragdoll)
function Library:CreateCountdownLabel(cfg)
    cfg = cfg or {}
    local gui = newScreenGui(cfg.Name or "SpaceHubCountdown", { DisplayOrder = 999999 })
    local label = new("TextLabel", {
        Name = "Countdown", Size = UDim2.new(0, 220, 0, 54), Position = cfg.Position or UDim2.new(0.5, -110, 0.3, 0),
        BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 34, Font = Enum.Font.GothamBold, TextStrokeTransparency = 0.5,
        TextStrokeColor3 = Color3.fromRGB(0, 0, 0), Visible = false,
    }, gui)
    local obj = { Gui = gui, Label = label }
    function obj:Show(text) label.Text = tostring(text) label.Visible = true end
    function obj:Hide() label.Visible = false label.Text = "" end
    function obj:Destroy() gui:Destroy() end
    return obj
end

-- ป้ายเหนือหัวตัวละคร: ข้อความ 2 บรรทัด (หัวข้อ + ขีดเส้นใต้ + ค่า)  เช่น "Speed: 0.0"
function Library:CreateOverheadTag(cfg)
    cfg = cfg or {}
    local bb = new("BillboardGui", {
        Name = cfg.Name or "SpeedBillboard", Size = cfg.Size or UDim2.new(0, 240, 0, 70),
        StudsOffset = cfg.Offset or Vector3.new(0, 2.5, 0), AlwaysOnTop = true,
    })
    local mainFrame = new("Frame", { Name = "MainFrame", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 }, bb)
    local function txt(name, pos, text)
        return new("TextLabel", {
            Name = name, Size = UDim2.new(1, 0, 0.5, 0), Position = pos, BackgroundTransparency = 1,
            TextColor3 = Color3.fromRGB(255, 255, 255), Font = Enum.Font.GothamBold, TextSize = 20,
            TextStrokeTransparency = 0, TextStrokeColor3 = Color3.fromRGB(0, 0, 0), Text = text,
        }, mainFrame)
    end
    txt("DiscordLabel", UDim2.new(0, 0, 0, 0), cfg.Title or "discord.gg/spaceduels")
    new("Frame", {
        Name = "Underline", Size = UDim2.new(0.50, 0, 0, 1.5), Position = UDim2.new(0.25, 0, 0.48, 0),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0, BorderSizePixel = 0,
    }, mainFrame)
    local value = txt("SpeedLabel", UDim2.new(0, 0, 0.5, 0), cfg.Text or "Speed: 0.0")
    bb.Parent = cfg.Adornee
    local obj = { Gui = bb, Label = value }
    function obj:SetText(t) value.Text = t end
    function obj:Destroy() bb:Destroy() end
    return obj
end

-- ป้ายเล็กเหนือหัวผู้เล่นอื่น (ตัวเลขอย่างเดียว TextScaled)
function Library:CreateMiniTag(cfg)
    cfg = cfg or {}
    local bb = new("BillboardGui", {
        Name = cfg.Name or "EnemySpeedBillboard", Size = UDim2.new(0, 80, 0, 25),
        StudsOffset = cfg.Offset or Vector3.new(0, 2.5, 0), AlwaysOnTop = true,
    })
    local mainFrame = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 }, bb)
    local label = new("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 1,
        TextColor3 = Color3.fromRGB(255, 255, 255), Font = Enum.Font.GothamBold, TextScaled = true,
        TextStrokeTransparency = 0, TextStrokeColor3 = Color3.fromRGB(0, 0, 0), Text = cfg.Text or "0.0",
    }, mainFrame)
    bb.Parent = cfg.Adornee
    local obj = { Gui = bb, Label = label }
    function obj:SetText(t) label.Text = t end
    function obj:Destroy() bb:Destroy() end
    return obj
end

-- ═════════════════════════════════════════════════════════════════
--  Config (บันทึก/โหลดค่าของ element ที่ตั้ง Flag ไว้)
-- ═════════════════════════════════════════════════════════════════
function Library:GetConfig()
    local out = {}
    for flag, obj in pairs(Library.Flags) do
        local v
        if obj.Type == "Keybind" then
            v = obj.Key and obj.Key.Name
        elseif obj.Get then
            v = obj:Get()
        end
        if typeof(v) == "EnumItem" then v = v.Name end
        local t = type(v)
        if t == "number" or t == "string" or t == "boolean" then out[flag] = v end
    end
    out.__textColor = { Library.TextColor.R, Library.TextColor.G, Library.TextColor.B }
    out.__background = Library.BackgroundIndex
    return out
end

function Library:SetConfig(tbl)
    if type(tbl) ~= "table" then return end
    for flag, v in pairs(tbl) do
        local obj = Library.Flags[flag]
        if obj and obj.Set then
            if obj.Type == "Keybind" then
                local kc = Enum.KeyCode[v]
                if kc then obj:Set(kc) end
            else
                obj:Set(v)
            end
        end
    end
    if type(tbl.__textColor) == "table" then
        Library:SetTextColor(Color3.new(tbl.__textColor[1], tbl.__textColor[2], tbl.__textColor[3]))
    end
    if type(tbl.__background) == "number" then Library:SetBackground(tbl.__background) end
end

function Library:SaveConfig(file)
    if not writefile then return false end
    return pcall(function() writefile(file or "SpaceHubUI.json", HttpService:JSONEncode(Library:GetConfig())) end)
end

function Library:LoadConfig(file)
    if not readfile then return false end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(file or "SpaceHubUI.json")) end)
    if ok then Library:SetConfig(data) end
    return ok
end

function Library:Destroy()
    for i = #Library.Windows, 1, -1 do Library.Windows[i]:Destroy() end
    for i = #Library.Panels, 1, -1 do Library.Panels[i]:Destroy() end
    if Library._notifFrame and Library._notifFrame.Parent then Library._notifFrame.Parent:Destroy() end
end

return Library
