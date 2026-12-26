--[[
    tty0 UI Library (แยกจาก tty0 :: hide & seek menu / made by tty0)
    local Library = loadstring(readfile("tty0ui/Library.lua"))()
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ContextActionService = game:GetService("ContextActionService")
local LocalPlayer = Players.LocalPlayer

local Library = {}

Library.Themes = {
    { name = "phosphor", color = Color3.fromRGB(80, 255, 150) },
    { name = "amber",    color = Color3.fromRGB(255, 176, 0) },
    { name = "ice",      color = Color3.fromRGB(110, 220, 255) },
    { name = "magenta",  color = Color3.fromRGB(255, 80, 200) },
}

function Library:CreateWindow(options)
options = options or {}
local env = (getgenv and getgenv()) or _G
local UNLOAD_KEY = options.Id or "__tty0_unload"
if env[UNLOAD_KEY] then pcall(env[UNLOAD_KEY]) end

local CONFIG = {
    ToggleKey = options.ToggleKey or Enum.KeyCode.F1,
    Credit = options.Credit or "made by tty0",
    Title = options.Title or "tty0@hideseek:~$ menu",
    RowHeight = 22,
    Width = options.Width or 460,
}
local THEMES = options.Themes or Library.Themes

local Window = {}
local ROWS, State, Cleanup, unloadHooks = {}, {}, {}, {}
local alive = true
local started = false
local connections = {}
local function bind(signal, fn)
    local c = signal:Connect(fn)
    connections[#connections + 1] = c
    return c
end

local log, setFlag, refreshAll, unload

----------------------------------------------------------------------
-- GUI plumbing
----------------------------------------------------------------------
local function new(class, props, children)
    local inst = Instance.new(class)
    local parent
    for k, v in pairs(props) do
        if k == "Parent" then parent = v else inst[k] = v end
    end
    if children then
        for _, c in ipairs(children) do c.Parent = inst end
    end
    inst.Parent = parent
    return inst
end

local function tryParent(container)
    if not container then return nil end
    local ok = pcall(function()
        local probe = Instance.new("Folder")
        probe.Parent = container
        probe:Destroy()
    end)
    return ok and container or nil
end

local function pickGuiParent()
    local container
    if gethui then
        local ok, ui = pcall(gethui)
        if ok then container = tryParent(ui) end
    end
    if container then return container end
    local ok, coreGui = pcall(game.GetService, game, "CoreGui")
    if ok then container = tryParent(coreGui) end
    return container or LocalPlayer:WaitForChild("PlayerGui")
end

local themeIndex = 1
local function accent() return THEMES[themeIndex].color end

local tinted = {}
local function tint(inst, prop)
    tinted[#tinted + 1] = { inst, prop }
    inst[prop] = accent()
end
local function applyTheme()
    for _, e in ipairs(tinted) do
        if e[1].Parent then e[1][e[2]] = accent() end
    end
end

local function tween(inst, seconds, props, style, dir)
    local t = TweenService:Create(inst, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

local COLOR_DIM = Color3.fromRGB(110, 122, 116)
local COLOR_TEXT = Color3.fromRGB(190, 200, 195)

local W, ROW_H = CONFIG.Width, CONFIG.RowHeight
local H = 152 -- ปรับตามจำนวนแถว (10 แถว = 372)

local gui = new("ScreenGui", {
    Name = "tty0",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 100000,
})

local window = new("CanvasGroup", {
    Name = "Window",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(W, H),
    BackgroundColor3 = Color3.fromRGB(7, 9, 8),
    BorderSizePixel = 0,
    GroupTransparency = 1,
    Visible = false,
    Parent = gui,
})
new("UICorner", { CornerRadius = UDim.new(0, 4), Parent = window })
tint(new("UIStroke", { Thickness = 1, Parent = window }), "Color")
local uiScale = new("UIScale", { Scale = 0.94, Parent = window })

-- title bar
local titleBar = new("Frame", {
    Name = "TitleBar", Size = UDim2.new(1, 0, 0, 30),
    BackgroundTransparency = 1, Parent = window,
})
local titleLabel = new("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0),
    Size = UDim2.new(1, -90, 1, 0), Font = Enum.Font.Code, TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left, Text = "", Parent = titleBar,
})
tint(titleLabel, "TextColor3")
new("TextLabel", {
    BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -10, 0, 0), Size = UDim2.new(0, 80, 1, 0),
    Font = Enum.Font.Code, TextSize = 12, TextColor3 = COLOR_DIM,
    TextXAlignment = Enum.TextXAlignment.Right, Text = "[" .. CONFIG.ToggleKey.Name .. "] hide", Parent = titleBar,
})

local function divider(y)
    local f = new("Frame", {
        Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 1),
        BackgroundTransparency = 0.6, BorderSizePixel = 0, Parent = window,
    })
    tint(f, "BackgroundColor3")
    return f
end
divider(30)
local divLog = divider(58)
local divFoot = divider(132)

-- row list
local list = new("Frame", {
    Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 0, 0),
    BackgroundTransparency = 1, Parent = window,
})
local selBar = new("Frame", {
    Size = UDim2.new(1, 0, 0, ROW_H), BackgroundTransparency = 0.85,
    BorderSizePixel = 0, Parent = list,
})
tint(selBar, "BackgroundColor3")
local selEdge = new("Frame", { Size = UDim2.new(0, 2, 1, 0), BorderSizePixel = 0, Parent = selBar })
tint(selEdge, "BackgroundColor3")

local hintLabel = new("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 36),
    Size = UDim2.new(1, -20, 0, 18), Font = Enum.Font.Code, TextSize = 12,
    TextColor3 = COLOR_DIM, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, Text = "", Parent = window,
})

local logLabel = new("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 62),
    Size = UDim2.new(1, -20, 0, 68), Font = Enum.Font.Code, TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    TextTruncate = Enum.TextTruncate.AtEnd, Text = "", Parent = window,
})
tint(logLabel, "TextColor3")

local creditLabel = new("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 134),
    Size = UDim2.new(0.5, -10, 0, 18), Font = Enum.Font.Code, TextSize = 12,
    TextColor3 = COLOR_DIM, TextXAlignment = Enum.TextXAlignment.Left,
    Text = CONFIG.Credit, Parent = window,
})
local keysLabel = new("TextLabel", {
    BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -10, 0, 134), Size = UDim2.new(0.5, -10, 0, 18),
    Font = Enum.Font.Code, TextSize = 12, TextColor3 = COLOR_DIM,
    TextXAlignment = Enum.TextXAlignment.Right, Text = "arrows + enter | " .. CONFIG.ToggleKey.Name, Parent = window,
})

-- CRT scanlines and sweeping beam
local scan = new("Frame", {
    Name = "Scanlines", Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1, ZIndex = 50, Parent = window,
})
local scanY = 0
local function fillScanlines()
    while scanY <= H do
        new("Frame", {
            Position = UDim2.fromOffset(0, scanY), Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.82,
            BorderSizePixel = 0, Parent = scan,
        })
        scanY += 3
    end
end
local beam = new("Frame", {
    Size = UDim2.new(1, 0, 0, 48), Position = UDim2.new(0, 0, 0, -48),
    BackgroundTransparency = 0.85, BorderSizePixel = 0, ZIndex = 40, Parent = window,
})
tint(beam, "BackgroundColor3")
new("UIGradient", {
    Rotation = 90,
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0),
        NumberSequenceKeypoint.new(1, 1),
    }),
    Parent = beam,
})
TweenService:Create(beam, TweenInfo.new(3.6, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1),
    { Position = UDim2.new(0, 0, 1, 0) }):Play()

----------------------------------------------------------------------
-- Log (typewriter)
----------------------------------------------------------------------
local logLines, logSeq, LOG_VISIBLE = {}, 0, 5

local function renderLog()
    local out = {}
    for i = math.max(1, logSeq - LOG_VISIBLE + 1), logSeq do
        out[#out + 1] = logLines[i] or ""
    end
    logLabel.Text = table.concat(out, "\n")
end

log = function(msg)
    msg = "> " .. tostring(msg)
    logSeq += 1
    local id = logSeq
    logLines[id] = ""
    logLines[id - 50] = nil
    task.spawn(function()
        for n = 1, #msg do
            if not alive then return end
            logLines[id] = string.sub(msg, 1, n)
            renderLog()
            task.wait(0.01)
        end
    end)
end

----------------------------------------------------------------------
-- Rows
----------------------------------------------------------------------
local selected = 1
local rowUI = {}
local rowById = {}

local function valueText(spec)
    if spec.kind == "toggle" then return State[spec.id] and "on" or "off" end
    if spec.kind == "slider" then return tostring(State[spec.id]) end
    if spec.id == "theme" then return THEMES[themeIndex].name end
    return "enter"
end

local function refreshRow(i)
    local spec, ui = ROWS[i], rowUI[i]
    local prefix = (selected == i) and "> " or "  "
    local mark = ""
    if spec.kind == "toggle" then mark = State[spec.id] and "[x] " or "[ ] "
    elseif spec.kind == "action" then mark = "$ " end
    ui.name.Text = prefix .. mark .. spec.label
    ui.name.TextColor3 = (selected == i) and accent() or COLOR_TEXT
    ui.value.Text = valueText(spec)
    if spec.kind == "toggle" then
        ui.value.TextColor3 = State[spec.id] and accent() or COLOR_DIM
    elseif spec.kind == "slider" then
        ui.value.TextColor3 = COLOR_TEXT
    else
        ui.value.TextColor3 = COLOR_DIM
    end
    if spec.kind == "slider" then
        ui.dec.TextColor3 = accent()
        ui.inc.TextColor3 = accent()
    end
end

refreshAll = function()
    if #ROWS == 0 then return end
    for i = 1, #ROWS do refreshRow(i) end
    hintLabel.Text = "// " .. ROWS[selected].hint
end

local function flicker(id)
    task.spawn(function()
        for i, spec in ipairs(ROWS) do
            if spec.id == id then
                local ui = rowUI[i]
                local len = #ui.value.Text
                local glyphs = "01#$%&@"
                for _ = 1, 3 do
                    if not alive then return end
                    local s = {}
                    for k = 1, len do
                        local r = math.random(1, #glyphs)
                        s[k] = string.sub(glyphs, r, r)
                    end
                    ui.value.Text = table.concat(s)
                    task.wait(0.03)
                end
                if alive then refreshRow(i) end
                return
            end
        end
    end)
end

local function selectRow(i)
    selected = ((i - 1) % #ROWS) + 1
    tween(selBar, 0.12, { Position = UDim2.fromOffset(0, (selected - 1) * ROW_H) })
    refreshAll()
end

local function cycleTheme(dir)
    themeIndex = ((themeIndex - 1 + dir) % #THEMES) + 1
    applyTheme()
    refreshAll()
    log("theme: " .. THEMES[themeIndex].name)
end

local function activate(i)
    local spec = ROWS[i]
    if spec.kind == "toggle" then
        setFlag(spec.id, not State[spec.id])
    elseif spec.id == "theme" then
        cycleTheme(1)
    elseif spec.id == "unload" then
        unload()
    elseif spec.callback then
        spec.callback()
    end
end

local function adjust(i, dir)
    local spec = ROWS[i]
    if spec.kind == "slider" then
        local v = math.clamp(State[spec.id] + dir * spec.step, spec.min, spec.max)
        if v ~= State[spec.id] then
            State[spec.id] = v
            refreshRow(i)
            if spec.callback then spec.callback(v) end
        end
    elseif spec.kind == "toggle" then
        setFlag(spec.id, dir > 0)
    elseif spec.id == "theme" then
        cycleTheme(dir)
    end
end

local function buildRow(i, spec)
    local row = new("Frame", {
        Position = UDim2.fromOffset(0, (i - 1) * ROW_H),
        Size = UDim2.new(1, 0, 0, ROW_H), BackgroundTransparency = 1, Parent = list,
    })
    local name = new("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0),
        Size = UDim2.new(1, -100, 1, 0), Font = Enum.Font.Code, TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left, Text = "", Parent = row,
    })
    local value = new("TextLabel", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5),
        Font = Enum.Font.Code, TextSize = 14, Text = "", Parent = row,
    })
    local ui = { name = name, value = value }
    local hit = new("TextButton", {
        BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "", Parent = row,
    })
    bind(hit.MouseEnter, function() if selected ~= i then selectRow(i) end end)
    bind(hit.MouseButton1Click, function() selectRow(i); activate(i) end)

    if spec.kind == "slider" then
        value.Position = UDim2.new(1, -24, 0.5, 0)
        value.Size = UDim2.fromOffset(52, 16)
        value.TextXAlignment = Enum.TextXAlignment.Center
        local function stepButton(text, x, dir)
            local b = new("TextButton", {
                BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, x, 0.5, 0), Size = UDim2.fromOffset(18, 18),
                Font = Enum.Font.Code, TextSize = 14, Text = text, Parent = row,
            })
            bind(b.MouseButton1Click, function() selectRow(i); adjust(i, dir) end)
            return b
        end
        ui.dec = stepButton("<", -78, -1)
        ui.inc = stepButton(">", -6, 1)
    else
        value.Position = UDim2.new(1, -10, 0.5, 0)
        value.Size = UDim2.fromOffset(90, 16)
        value.TextXAlignment = Enum.TextXAlignment.Right
    end
    rowUI[i] = ui
end


local function relayout()
    local listH = ROW_H * #ROWS
    H = 152 + listH
    window.Size = UDim2.fromOffset(W, H)
    list.Size = UDim2.new(1, 0, 0, listH)
    hintLabel.Position = UDim2.fromOffset(10, 36 + listH)
    divLog.Position = UDim2.fromOffset(0, 58 + listH)
    logLabel.Position = UDim2.fromOffset(10, 62 + listH)
    divFoot.Position = UDim2.fromOffset(0, 132 + listH)
    creditLabel.Position = UDim2.fromOffset(10, 134 + listH)
    keysLabel.Position = UDim2.new(1, -10, 0, 134 + listH)
    fillScanlines()
end

local function addRow(spec)
    local i = #ROWS + 1
    ROWS[i] = spec
    rowById[spec.id] = spec
    relayout()
    buildRow(i, spec)
    refreshAll()
end

----------------------------------------------------------------------
-- Toggle state
----------------------------------------------------------------------
local Start = {}

setFlag = function(id, on)
    on = on and true or false
    if State[id] == on then return end
    State[id] = on
    if on then
        if Start[id] then Start[id]() end
    else
        if Cleanup[id] then Cleanup[id]() end
    end
    if rowById[id] and rowById[id].changed then rowById[id].changed(on) end
    log((rowById[id] and rowById[id].label or id) .. ": " .. (on and "on" or "off"))
    refreshAll()
    flicker(id)
end

----------------------------------------------------------------------
-- Open/close, navigation, drag
----------------------------------------------------------------------
local NAV_ACTION = "tty0_nav"
local menuOpen = false

local function navHandler(_, state, input)
    if state ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Sink end
    local k = input.KeyCode
    if k == Enum.KeyCode.Up then selectRow(selected - 1)
    elseif k == Enum.KeyCode.Down then selectRow(selected + 1)
    elseif k == Enum.KeyCode.Left then adjust(selected, -1)
    elseif k == Enum.KeyCode.Right then adjust(selected, 1)
    elseif k == Enum.KeyCode.Return then activate(selected) end
    return Enum.ContextActionResult.Sink
end

local function setOpen(open)
    if open == menuOpen then return end
    menuOpen = open
    if open then
        window.Visible = true
        ContextActionService:BindActionAtPriority(NAV_ACTION, navHandler, false,
            Enum.ContextActionPriority.High.Value,
            Enum.KeyCode.Up, Enum.KeyCode.Down, Enum.KeyCode.Left, Enum.KeyCode.Right, Enum.KeyCode.Return)
        tween(window, 0.18, { GroupTransparency = 0 })
        tween(uiScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
        task.spawn(function()
            local base = window.Position
            for _ = 1, 6 do
                if not alive then return end
                window.Position = base + UDim2.fromOffset(math.random(-6, 6), math.random(-2, 2))
                task.wait(0.025)
            end
            window.Position = base
        end)
    else
        ContextActionService:UnbindAction(NAV_ACTION)
        tween(window, 0.14, { GroupTransparency = 1 })
        tween(uiScale, 0.14, { Scale = 0.94 })
        task.delay(0.16, function()
            if alive and not menuOpen then window.Visible = false end
        end)
    end
end

bind(UserInputService.InputBegan, function(input)
    if input.KeyCode == CONFIG.ToggleKey and not UserInputService:GetFocusedTextBox() then
        setOpen(not menuOpen)
    end
end)

local dragging, dragStart, startPos = false, nil, nil
bind(titleBar.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging, dragStart, startPos = true, input.Position, window.Position
    end
end)
bind(UserInputService.InputChanged, function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        window.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
            startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
bind(UserInputService.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- title cursor blink and glitch
task.spawn(function()
    local base = CONFIG.Title
    local noise = "#$%&@!?/\\|"
    local cursorOn = true
    while alive do
        cursorOn = not cursorOn
        if math.random() < 0.1 then
            local chars = {}
            for i = 1, #base do chars[i] = string.sub(base, i, i) end
            for _ = 1, 3 do
                local r = math.random(1, #noise)
                chars[math.random(1, #chars)] = string.sub(noise, r, r)
            end
            titleLabel.Text = table.concat(chars)
            task.wait(0.07)
        end
        titleLabel.Text = base .. (cursorOn and "_" or " ")
        task.wait(0.43)
    end
end)

----------------------------------------------------------------------
-- Unload
----------------------------------------------------------------------
unload = function()
    if not alive then return end
    alive = false
    for _, fn in pairs(Cleanup) do pcall(fn) end
    for _, fn in ipairs(unloadHooks) do pcall(fn) end
    pcall(function() ContextActionService:UnbindAction(NAV_ACTION) end)
    for _, c in ipairs(connections) do c:Disconnect() end
    table.clear(connections)
    gui:Destroy()
    if env[UNLOAD_KEY] == unload then env[UNLOAD_KEY] = nil end
end
env[UNLOAD_KEY] = unload

----------------------------------------------------------------------
-- Public API
----------------------------------------------------------------------
Window.State = State
Window.Gui = gui

function Window:AddToggle(o)
    State[o.Id] = false
    Start[o.Id] = o.OnEnable
    Cleanup[o.Id] = o.OnDisable
    addRow({ id = o.Id, kind = "toggle", label = o.Label or o.Id, hint = o.Hint or "",
        callback = nil, default = o.Default, changed = o.Callback })
end

function Window:AddSlider(o)
    local min, max = o.Min or 0, o.Max or 100
    State[o.Id] = math.clamp(o.Default or min, min, max)
    addRow({ id = o.Id, kind = "slider", label = o.Label or o.Id, hint = o.Hint or "",
        min = min, max = max, step = o.Step or 1, callback = o.Callback })
end

function Window:AddAction(o)
    addRow({ id = o.Id, kind = "action", label = o.Label or o.Id, hint = o.Hint or "", callback = o.Callback })
end

function Window:AddTheme(o)
    o = o or {}
    addRow({ id = "theme", kind = "action", label = o.Label or "theme",
        hint = o.Hint or "left/right or Enter cycles the color theme" })
end

function Window:AddUnload(o)
    o = o or {}
    addRow({ id = "unload", kind = "action", label = o.Label or "unload",
        hint = o.Hint or "restores everything and removes the menu" })
end

function Window:Set(id, value)
    local spec = rowById[id]
    if not spec then return end
    if spec.kind == "toggle" then
        setFlag(id, value)
    elseif spec.kind == "slider" then
        State[id] = math.clamp(value, spec.min, spec.max)
        refreshAll()
        if spec.callback then spec.callback(State[id]) end
    end
end

-- ครอบ loop ของฟีเจอร์: ถ้า error จะปิด toggle นั้นให้
function Window:Guarded(id, fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            warn("[tty0] " .. id .. " error: " .. tostring(err))
            log(id .. " error, disabled")
            if State[id] then setFlag(id, false) end
        end
    end
end

function Window:Bind(signal, fn) return bind(signal, fn) end
function Window:OnUnload(fn) unloadHooks[#unloadHooks + 1] = fn end
function Window:Log(msg) log(msg) end
function Window:GetAccent() return accent() end
function Window:IsAlive() return alive end
function Window:SetOpen(open) setOpen(open) end
function Window:Unload() unload() end

function Window:Start()
    if started or not alive or #ROWS == 0 then return end
    started = true
    gui.Parent = pickGuiParent()
    selectRow(1)
    setOpen(true)
    for _, spec in ipairs(ROWS) do
        if spec.kind == "toggle" and spec.default then setFlag(spec.id, true) end
    end
end

return Window
end

return Library
