--[[
    Allusive UI Library
    ---------------------------------------------------------------
    แยก UI ออกมาจากสคริป allusive_blade_ball.txt ให้เป็น Library ใช้ซ้ำได้
    หน้าตา / อนิเมชัน / ระบบเซฟค่า / ธีม / แท็บ Settings เหมือนต้นฉบับ

    ใช้งาน:
        local Library = loadstring(readfile("AllusiveUI.lua"))()
        -- หรือ loadstring(game:HttpGet("<raw url>"))()

        local UI = Library.new({
            Name   = "Allusive",                       -- ชื่อบนหัวเมนู
            Folder = "Allusive",                       -- โฟลเดอร์เซฟ config
            Logo   = "rbxassetid://99206841644167",    -- โลโก้มุมซ้ายบน
        })
        UI:load()

        local Combat = UI:create_tab("Combat", "sword")   -- ชื่อไอคอนแบบ Lucide
        local Module = Combat:create_module({
            title = "Auto Parry", description = "automatic ball deflection",
            section = "left", flag = "auto_parry", notify = true,
            callback = function(state) end,
        })
        Module:create_slider({ title = "Accuracy", flag = "acc", value = 75,
            minimum_value = 1, maximum_value = 100, decimals = 0, callback = function(v) end })
        -- Module รองรับ element แบบ WindUI ด้วย (ใส่ในการ์ดเดิมได้เลย)
        Module:Button({Title = "Save", Icon = "save", Callback = function() end})
        Module:Toggle({Title = "Option", Value = false, Callback = function(v) end})
        Module:Slider({Title = "Speed", Value = {Min = 0, Max = 100, Default = 50}, Callback = function(v) end})
        Module:Dropdown / Input / Paragraph / Keybind / Colorpicker / Code / Divider / Space /
               Image / ProgressBar / Group / HStack / VStack / Section / Viewport

    ใช้แบบ WindUI ทั้งชุด:
        local WindUI = loadstring(...)()        -- Library ตัวเดียวกัน (มี .WindUI ด้วย)
        local Window = WindUI:CreateWindow({Title = "My Hub", Icon = "house", Folder = "myhub",
                                            Theme = "Dark", ToggleKey = Enum.KeyCode.RightShift})
        local Tab = Window:Tab({Title = "Main", Icon = "house"})
        Tab:Toggle({Title = "ESP", Callback = function(v) end})   -- การ์ดมีสวิตช์แบบ Allusive
        Tab:Slider({...}); Tab:Button({...}); Tab:Dropdown({...}) -- วางลงการ์ดของ Tab
        local Sec = Tab:Section({Title = "Config"}) ; Sec:Input({...})
        WindUI:Notify({Title = "Hi", Content = "Loaded", Duration = 3})
        ...
]]

local genv = (getgenv and getgenv()) or _G
local cloneref = cloneref or function(inst) return inst end

local function getService(name)
    return cloneref(game:GetService(name))
end

local UserInputService = getService("UserInputService")
local ContentProvider  = getService("ContentProvider")
local TweenService     = getService("TweenService")
local HttpService      = getService("HttpService")
local TextService      = getService("TextService")
local Players          = getService("Players")
local CoreGui          = getService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Mouse       = LocalPlayer:GetMouse()

----------------------------------------------------------------
-- file helpers (กันกรณี executor ไม่มีฟังก์ชันไฟล์)
----------------------------------------------------------------
local fs = {
    isfolder   = isfolder   or function() return false end,
    makefolder = makefolder or function() end,
    writefile  = writefile  or function() end,
    readfile   = readfile   or function() return nil end,
    isfile     = isfile     or function() return false end,
}

----------------------------------------------------------------
-- random names (เหมือนต้นฉบับ: ทุก Instance ที่สร้างจะมีชื่อสุ่ม)
----------------------------------------------------------------
local CHARSET = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_"
local nameCounter = 0

local function randomString(minLen, maxLen)
    nameCounter = nameCounter + 1
    local len = math.random(minLen, maxLen)
    local out = table.create(len)
    for i = 1, len do
        local r = math.random(1, 63)
        if i == len then
            r = (r + nameCounter * 19 + len * 7) % 63 + 1
        end
        out[i] = string.sub(CHARSET, r, r)
    end
    return table.concat(out)
end

local function new(className)
    local inst = Instance.new(className)
    inst.Name = randomString(14, 22)
    return inst
end

local MARKER_ATTRIBUTE = randomString(12, 18)
local GLOBAL_KEY       = randomString(14, 22)

----------------------------------------------------------------
-- gui parent / registry / cleanup
----------------------------------------------------------------
local function getGuiParent()
    local root
    pcall(function()
        if typeof(gethui) ~= "function" then return end
        root = gethui()
        if root and typeof(cloneref) == "function" then
            root = cloneref(root)
        end
    end)
    if root then return root end
    return CoreGui
end

local function eachGuiParent(fn)
    fn(getGuiParent())
    fn(CoreGui)
    fn(LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui"))
end

local registryKey = "_AllusiveObfuscationRegistry"
local currentGui

local function registerGui(gui)
    if not gui then return end
    gui:SetAttribute(MARKER_ATTRIBUTE, randomString(14, 22))
    currentGui = gui
    genv[GLOBAL_KEY] = gui
    genv[registryKey] = {GuiRoot = gui, GlobalKey = GLOBAL_KEY, MarkerAttribute = MARKER_ATTRIBUTE}
end

local function destroyPrevious()
    local reg = genv[registryKey]
    if typeof(reg) == "table" then
        if typeof(reg.GuiRoot) == "Instance" and reg.GuiRoot.Parent then
            pcall(function() reg.GuiRoot:Destroy() end)
        end
        if typeof(reg.GlobalKey) == "string" then
            local old = genv[reg.GlobalKey]
            if typeof(old) == "Instance" and old.Parent then
                pcall(function() old:Destroy() end)
            end
            genv[reg.GlobalKey] = nil
        end
        if typeof(reg.MarkerAttribute) == "string" then
            local marker = reg.MarkerAttribute
            eachGuiParent(function(parent)
                if not parent then return end
                for _, child in ipairs(parent:GetChildren()) do
                    if child:IsA("ScreenGui") and child:GetAttribute(marker) ~= nil then
                        child:Destroy()
                    end
                end
            end)
        end
    end

    eachGuiParent(function(parent)
        if not parent then return end
        for _, child in ipairs(parent:GetChildren()) do
            if child:IsA("ScreenGui") and child:GetAttribute(MARKER_ATTRIBUTE) ~= nil then
                child:Destroy()
            end
        end
    end)

    local old = genv[GLOBAL_KEY]
    if typeof(old) == "Instance" and old.Parent then
        old:Destroy()
    end
    genv[GLOBAL_KEY] = nil

    if currentGui and currentGui.Parent then
        currentGui:Destroy()
    end
    currentGui = nil
end

local function createScreenGui()
    local gui = new("ScreenGui")
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = getGuiParent()
    registerGui(gui)
    return gui
end

----------------------------------------------------------------
-- state: colors / language / connections / library
----------------------------------------------------------------
local Language = {
    CheckboxEnabled = "Enabled",
    CheckboxDisabled = "Disabled",
    SliderValue = "Value",
    DropdownSelect = "Select",
    DropdownNone = "None",
    DropdownSelected = "Selected",
    ButtonClick = "Click",
    TextboxEnter = "Enter",
    ModuleEnabled = "Enabled",
    ModuleDisabled = "Disabled",
    TabGeneral = "General",
    TabSettings = "Settings",
    Loading = "Loading...",
    Error = "Error",
    Success = "Success",
}

local Colors = {
    Background = Color3.fromRGB(11, 11, 17),
    Card       = Color3.fromRGB(17, 17, 24),
    CardDeep   = Color3.fromRGB(13, 13, 20),
    Stroke     = Color3.fromRGB(36, 40, 58),
    StrokeHot  = Color3.fromRGB(72, 76, 130),
    Accent     = Color3.fromRGB(99, 102, 241),
    AccentDim  = Color3.fromRGB(55, 58, 190),
    AccentSoft = Color3.fromRGB(172, 178, 255),
    AccentGlow = Color3.fromRGB(99, 102, 241),
    Text       = Color3.fromRGB(235, 235, 245),
    SubText    = Color3.fromRGB(148, 152, 185),
    NotifyBg   = Color3.fromRGB(16, 16, 26),
    Danger     = Color3.fromRGB(240, 70, 70),
    Success    = Color3.fromRGB(72, 210, 140),
}

local DefaultColors = {}
for key, value in pairs(Colors) do
    DefaultColors[key] = value
end

local Connections = setmetatable({}, {
    __index = {
        disconnect = function(self, key)
            if not self[key] then return end
            self[key]:Disconnect()
            self[key] = nil
        end,
        disconnect_all = function(self)
            for _, conn in pairs(self) do
                if typeof(conn) ~= "function" then
                    conn:Disconnect()
                end
            end
        end,
    },
})

local Util = {
    map = function(_, x, inMin, inMax, outMin, outMax)
        return (x - inMin) * (outMax - outMin) / (inMax - inMin) + outMin
    end,
    viewport_point_to_world = function(_, pos, depth)
        local ray = workspace.CurrentCamera:ScreenPointToRay(pos.X, pos.Y)
        return ray.Origin + ray.Direction * depth
    end,
    get_offset = function(self)
        return self:map(workspace.CurrentCamera.ViewportSize.Y, 0, 2560, 8, 56)
    end,
}

local Library = {
    Language = Language,
    Colors = Colors,
    Util = Util,
    _all_modules = {},
    _config = nil,
    _choosing_keybind = false,
    _blocking_drag = false,
    _device = nil,
    _ui_open = true,
    _ui_scale = 1,
    _ui_loaded = false,
    _ui = nil,
    _dragging = false,
    _drag_start = nil,
    _container_position = nil,
    _tab = 0,
    _active_tab_ref = nil,
    _theme_container = nil,
    _theme_container_stroke = nil,
    _theme_vert_div = nil,
    _theme_search = nil,
    _theme_search_stroke = nil,
    _theme_client_grad = nil,
    _theme_pin = nil,
    _theme_logo = nil,
    _container_uiscale = nil,
    _applying_theme = false,
    _theme_pending = false,
    _theme_debounce = nil,
    _folder = "Allusive",
    _buttons = {},
}
Library.__index = Library

----------------------------------------------------------------
-- icons (Lucide set จาก ieltxq/Library)
----------------------------------------------------------------
local ICONS_URL = "https://raw.githubusercontent.com/ieltxq/Library/refs/heads/main/Icons"
local Icons = {}

local function loadIcons(url)
    local ok, result = pcall(function()
        return loadstring(game:HttpGet(url))()
    end)
    if ok and type(result) == "table" then
        Icons = result
    end
end

local function resolveIcon(name)
    if not name then return "" end
    if name:find("rbxassetid://") then return name end
    return Icons[name] or ""
end

----------------------------------------------------------------
-- config (เซฟ/โหลด flags, keybinds, ธีม)
----------------------------------------------------------------
local function saveConfig()
    local ok, err = pcall(function()
        fs.writefile(Library._folder .. "/" .. tostring(game.GameId) .. ".json", HttpService:JSONEncode(Library._config))
    end)
    if not ok then
        warn("failed to save config", err)
    end
end

local function loadConfig()
    local path = Library._folder .. "/" .. tostring(game.GameId) .. ".json"
    local default = {_flags = {}, _keybinds = {}, _library = {}}

    local ok, result = pcall(function()
        if not fs.isfile(path) then
            return nil
        end
        local raw = fs.readfile(path)
        if not raw then
            return nil
        end
        return HttpService:JSONDecode(raw)
    end)

    if not ok then
        warn("failed to load config", result)
        result = nil
    end

    local cfg = result or default
    cfg._flags = cfg._flags or {}
    cfg._keybinds = cfg._keybinds or {}
    cfg._library = cfg._library or {}
    return cfg
end

local function colorFromHSVTable(t)
    return Color3.fromHSV(t.H, t.S, t.V)
end

local function deriveStrokeHot(stroke)
    return Color3.new(
        math.clamp(stroke.R * 1.2 + 0.05, 0, 1),
        math.clamp(stroke.G * 1.2 + 0.05, 0, 1),
        math.clamp(stroke.B * 1.22 + 0.06, 0, 1)
    )
end

local function deriveAccentSoft(a)
    return Color3.new(
        math.clamp(a.R * 0.55 + 0.42, 0, 1),
        math.clamp(a.G * 0.55 + 0.42, 0, 1),
        math.clamp(a.B * 0.58 + 0.45, 0, 1)
    )
end

local function deriveAccentDim(a)
    return Color3.new(
        math.clamp(a.R * 0.42, 0, 1),
        math.clamp(a.G * 0.42, 0, 1),
        math.clamp(a.B * 0.48, 0, 1)
    )
end

local function deriveCardDeep(c)
    return Color3.new(c.R * 0.78, c.G * 0.78, c.B * 0.8)
end

local function deriveToggleOff(card)
    return Color3.new(
        math.clamp(card.R * 0.48, 0, 1),
        math.clamp(card.G * 0.48, 0, 1),
        math.clamp(card.B * 0.52, 0, 1)
    )
end

local function lerpColor(a, b, t)
    return Color3.new(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t)
end

----------------------------------------------------------------
-- small helpers
----------------------------------------------------------------
local GOTHAM = "rbxasset://fonts/families/GothamSSm.json"
local function gotham(weight)
    return Font.new(GOTHAM, weight)
end

local function quintOut(t)
    return TweenInfo.new(t, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
end

local function quintIn(t)
    return TweenInfo.new(t, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
end

local function tween(obj, info, props)
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

local function getTextBounds(text, font, size)
    local params = Instance.new("GetTextBoundsParams")
    params.Text = text
    params.Font = font
    params.Size = size
    params.Width = 10000
    return TextService:GetTextBoundsAsync(params)
end

local function measureText(text, font, size, width)
    local ok, bounds = pcall(function()
        local params = Instance.new("GetTextBoundsParams")
        params.Text = text
        params.Font = font
        params.Size = size
        params.Width = width or 10000
        return TextService:GetTextBoundsAsync(params)
    end)
    if ok and bounds then return bounds end
    local w = width or 10000
    local rawW = #text * size * 0.55
    return Vector2.new(math.min(rawW, w), math.max(1, math.ceil(rawW / w)) * (size + 2))
end

-- อ่านค่า option ได้หลายชื่อ (รองรับทั้ง WindUI: Title และสไตล์เดิม: title)
local function pick(o, ...)
    for _, key in ipairs({...}) do
        local v = o[key]
        if v ~= nil then return v end
    end
    return nil
end

local function toColor3(v)
    if typeof(v) == "Color3" then return v end
    if type(v) == "string" then
        local ok, c = pcall(function() return Color3.fromHex(v) end)
        if ok then return c end
    end
    return nil
end

local function stripKeyCode(s)
    return (s:gsub("Enum.KeyCode.", ""))
end

local function isPointer(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

----------------------------------------------------------------
-- notifications
----------------------------------------------------------------
local NotifyContainer

local function ensureNotifyContainer()
    if NotifyContainer and NotifyContainer.Parent then return end

    local gui = createScreenGui()
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Global

    NotifyContainer = new("Frame")
    NotifyContainer.Size = UDim2.new(0, 330, 1, -40)
    NotifyContainer.Position = UDim2.new(0, 18, 1, -20)
    NotifyContainer.AnchorPoint = Vector2.new(0, 1)
    NotifyContainer.BackgroundTransparency = 1
    NotifyContainer.ClipsDescendants = false
    NotifyContainer.Parent = gui

    local layout = Instance.new("UIListLayout")
    layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    layout.Padding = UDim.new(0, 10)
    layout.Parent = NotifyContainer
end

-- เรียกได้ทั้ง Library.SendNotification({...}) และ UI:SendNotification({...})
function Library.SendNotification(a, b)
    local opts = b or a
    ensureNotifyContainer()

    local duration  = opts.duration or 4
    local iconColor = opts.iconColor or Colors.Accent

    local holder = new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 66)
    holder.BackgroundTransparency = 1
    holder.Parent = NotifyContainer

    local card = new("Frame")
    card.Size = UDim2.new(1, 0, 1, 0)
    card.BackgroundColor3 = Color3.fromRGB(16, 16, 25)
    card.BackgroundTransparency = 0
    card.BorderSizePixel = 0
    card.ClipsDescendants = true
    card.Parent = holder

    local cardCorner = new("UICorner")
    cardCorner.CornerRadius = UDim.new(0, 12)
    cardCorner.Parent = card

    local cardStroke = new("UIStroke")
    cardStroke.Color = Colors.StrokeHot
    cardStroke.Transparency = 0.64
    cardStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    cardStroke.Parent = card

    local glow = new("Frame")
    glow.Size = UDim2.new(1, 0, 0, 34)
    glow.Position = UDim2.new(0, 0, 0, 0)
    glow.BackgroundColor3 = iconColor
    glow.BackgroundTransparency = 0.85
    glow.BorderSizePixel = 0
    glow.Parent = card

    local glowCorner = new("UICorner")
    glowCorner.CornerRadius = UDim.new(0, 12)
    glowCorner.Parent = glow

    local glowGradient = new("UIGradient")
    glowGradient.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
    glowGradient.Rotation = 90
    glowGradient.Parent = glow

    local iconBox = new("Frame")
    iconBox.Size = UDim2.new(0, 30, 0, 30)
    iconBox.Position = UDim2.new(0, 13, 0.5, 0)
    iconBox.AnchorPoint = Vector2.new(0, 0.5)
    iconBox.BackgroundColor3 = iconColor
    iconBox.BackgroundTransparency = 0.72
    iconBox.BorderSizePixel = 0
    iconBox.Parent = card

    local iconCorner = new("UICorner")
    iconCorner.CornerRadius = UDim.new(0, 8)
    iconCorner.Parent = iconBox

    local icon = new("ImageLabel")
    icon.BackgroundTransparency = 1
    icon.Size = UDim2.new(0, 14, 0, 14)
    icon.Position = UDim2.new(0.5, 0, 0.5, 0)
    icon.AnchorPoint = Vector2.new(0.5, 0.5)
    icon.Image = resolveIcon(opts.icon)
    icon.ImageColor3 = iconColor
    icon.Parent = iconBox

    local title = new("TextLabel")
    title.Text = opts.title or "Notification"
    title.FontFace = gotham(Enum.FontWeight.Bold)
    title.TextSize = 13
    title.TextColor3 = Colors.Text
    title.TextTransparency = 0
    title.BackgroundTransparency = 1
    title.Position = UDim2.new(0, 52, 0, 9)
    title.Size = UDim2.new(1, -60, 0, 16)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = card

    local body = new("TextLabel")
    body.Text = opts.text or ""
    body.FontFace = gotham(Enum.FontWeight.Regular)
    body.TextSize = 11
    body.TextColor3 = Colors.SubText
    body.BackgroundTransparency = 1
    body.Position = UDim2.new(0, 52, 0, 27)
    body.Size = UDim2.new(1, -60, 0, 28)
    body.TextWrapped = true
    body.TextXAlignment = Enum.TextXAlignment.Left
    body.TextYAlignment = Enum.TextYAlignment.Top
    body.Parent = card

    local barBack = new("Frame")
    barBack.Size = UDim2.new(1, -24, 0, 3)
    barBack.Position = UDim2.new(0, 12, 1, -5)
    barBack.AnchorPoint = Vector2.new(0, 1)
    barBack.BackgroundColor3 = Colors.Stroke
    barBack.BackgroundTransparency = 0.3
    barBack.BorderSizePixel = 0
    barBack.Parent = card

    local barBackCorner = new("UICorner")
    barBackCorner.CornerRadius = UDim.new(0, 2)
    barBackCorner.Parent = barBack

    local barFill = new("Frame")
    barFill.Size = UDim2.new(1, 0, 1, 0)
    barFill.BackgroundColor3 = iconColor
    barFill.BackgroundTransparency = 0.15
    barFill.BorderSizePixel = 0
    barFill.Parent = barBack

    local barFillCorner = new("UICorner")
    barFillCorner.CornerRadius = UDim.new(0, 2)
    barFillCorner.Parent = barFill

    card.Position = UDim2.new(-1.08, 0, 0, 0)
    tween(card, TweenInfo.new(0.52, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Position = UDim2.new(0, 0, 0, 0)})
    tween(barFill, TweenInfo.new(duration - 0.04, Enum.EasingStyle.Linear), {Size = UDim2.new(0, 0, 1, 0)})

    local closed = false
    local function close()
        if closed then return end
        closed = true
        tween(card, TweenInfo.new(0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {Position = UDim2.new(-1.08, 0, 0, 0)})
        task.delay(0.4, function()
            holder:Destroy()
        end)
    end

    task.delay(duration, close)
    return {Close = close, Destroy = close}
end

----------------------------------------------------------------
-- misc library methods
----------------------------------------------------------------
function Library:get_screen_scale()
    local ratio = workspace.CurrentCamera.ViewportSize.X / 1400
    if self._device == "Mobile" then
        self._ui_scale = math.clamp(ratio * 0.97, 0.68, 0.9)
    else
        self._ui_scale = math.clamp(ratio, 0.5, 1.2)
    end
end

function Library:get_device()
    if not UserInputService.TouchEnabled and UserInputService.KeyboardEnabled and UserInputService.MouseEnabled then
        self._device = "PC"
    elseif UserInputService.TouchEnabled then
        self._device = "Mobile"
    elseif UserInputService.GamepadEnabled then
        self._device = "Console"
    else
        self._device = "Unknown"
    end
end

function Library:removed(callback)
    self._ui.AncestryChanged:Once(callback)
end

-- ดึงปุ่มที่ตั้ง Flag ไว้ (เหมือน WindUI ที่เรียกผ่าน Flag)
function Library:get_button(flag)
    return self._buttons[flag]
end
Library.GetButton = Library.get_button

-- เหมือนต้นฉบับ: คืน true เฉพาะเมื่อมีค่าเซฟอยู่ และชนิดตรงกัน
function Library:flag_type(flag, typeName)
    if not Library._config._flags[flag] then
        return
    end
    return typeof(Library._config._flags[flag]) == typeName
end

function Library:remove_table_value(tbl, value)
    for index, v in ipairs(tbl) do
        if v == value then
            table.remove(tbl, index)
            return
        end
    end
end

function Library.new(options)
    options = options or {}

    Library._folder = options.Folder or "Allusive"
    Library._name = options.Name or "Allusive"
    Library._logo = options.Logo or "rbxassetid://99206841644167"
    Library._searchPlaceholder = options.SearchPlaceholder or "Search modules..."
    registryKey = "_" .. Library._name:gsub("[^%w_]", "") .. "ObfuscationRegistry"

    loadIcons(options.IconsUrl or ICONS_URL)
    destroyPrevious()

    if not fs.isfolder(Library._folder) then
        fs.makefolder(Library._folder)
    end

    Library._config = loadConfig()
    Library._config._gui = Library._config._gui or {}
    local g = Library._config._gui
    if g.toggle_key == nil then g.toggle_key = "Enum.KeyCode.RightControl" end
    if g.hide_minimized == nil then g.hide_minimized = false end
    if g.bg_transparency == nil then g.bg_transparency = 0.04 end

    ensureNotifyContainer()

    local self = setmetatable({_loaded = false}, Library)
    self:create_ui()
    return self
end

----------------------------------------------------------------
-- main window
----------------------------------------------------------------
function Library:create_ui()
    local self = self

    -- โหลดสีธีมที่เซฟไว้
    do
        local gui = Library._config._gui
        if gui and gui.colors then
            for key, hsv in pairs(gui.colors) do
                if type(hsv) == "table" and hsv.H ~= nil and Colors[key] then
                    Colors[key] = Color3.fromHSV(hsv.H, hsv.S, hsv.V)
                end
            end

            if gui.colors.Stroke then
                Colors.StrokeHot = deriveStrokeHot(Colors.Stroke)
            end

            if gui.colors.Accent then
                local a = Colors.Accent
                Colors.AccentSoft = deriveAccentSoft(a)
                Colors.AccentDim = deriveAccentDim(a)
                Colors.AccentGlow = a
            end

            if gui.colors.Card then
                Colors.CardDeep = deriveCardDeep(Colors.Card)
            end
        end
    end

    local screenGui = createScreenGui()

    local container = new("Frame")
    container.ClipsDescendants = true
    container.AnchorPoint = Vector2.new(0.5, 0.5)
    container.Name = "Container"
    container.BackgroundTransparency = Library._config._gui and Library._config._gui.bg_transparency or 0.04
    container.BackgroundColor3 = Colors.Background
    container.Position = UDim2.new(0.5, 0, 0.5, 0)
    container.Size = UDim2.new(0, 0, 0, 0)
    container.Active = true
    container.BorderSizePixel = 0
    container.Parent = screenGui

    local containerCorner = new("UICorner")
    containerCorner.CornerRadius = UDim.new(0, 18)
    containerCorner.Parent = container

    local containerStroke = new("UIStroke")
    containerStroke.Color = Colors.StrokeHot
    containerStroke.Transparency = 0.6
    containerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    containerStroke.Parent = container

    local handler = new("Frame")
    handler.BackgroundTransparency = 1
    handler.Name = "Handler"
    handler.Size = UDim2.new(0, 698, 0, 479)
    handler.BorderSizePixel = 0
    handler.Parent = container

    ------------------------------------------------------------
    -- search pill (มุมขวาบน)
    ------------------------------------------------------------
    local search = new("Frame")
    search.Name = "Search"
    search.Size = UDim2.new(0, 32, 0, 32)
    search.Position = UDim2.new(1, -14, 0, 10)
    search.AnchorPoint = Vector2.new(1, 0)
    search.BackgroundColor3 = Colors.CardDeep
    search.BackgroundTransparency = 0.3
    search.BorderSizePixel = 0
    search.Parent = handler

    local searchCorner = new("UICorner")
    searchCorner.CornerRadius = UDim.new(1, 0)
    searchCorner.Parent = search

    local searchStroke = new("UIStroke")
    searchStroke.Color = Colors.StrokeHot
    searchStroke.Transparency = 0.5
    searchStroke.Parent = search

    local searchIcon = new("ImageButton")
    searchIcon.Size = UDim2.new(0, 15, 0, 15)
    searchIcon.Position = UDim2.new(0, 8, 0.5, 0)
    searchIcon.AnchorPoint = Vector2.new(0, 0.5)
    searchIcon.ImageColor3 = Colors.Accent
    searchIcon.BackgroundTransparency = 1
    searchIcon.Image = resolveIcon("search")
    searchIcon.Parent = search

    local searchBox = new("TextBox")
    searchBox.Size = UDim2.new(1, -38, 1, 0)
    searchBox.Position = UDim2.new(0, 32, 0, 0)
    searchBox.TextXAlignment = Enum.TextXAlignment.Left
    searchBox.TextYAlignment = Enum.TextYAlignment.Center
    searchBox.BackgroundTransparency = 1
    searchBox.TextTransparency = 1
    searchBox.PlaceholderText = Library._searchPlaceholder
    searchBox.PlaceholderColor3 = Colors.SubText
    searchBox.TextColor3 = Colors.Text
    searchBox.FontFace = gotham(Enum.FontWeight.Regular)
    searchBox.TextSize = 12
    searchBox.ClearTextOnFocus = false
    searchBox.Text = ""
    searchBox.Parent = search

    local searchPadding = new("UIPadding")
    searchPadding.PaddingLeft = UDim.new(0, 2)
    searchPadding.Parent = searchBox

    local searchOpen = false

    searchIcon.MouseButton1Click:Connect(function()
        if searchOpen then return end
        searchOpen = true
        tween(search, quintOut(0.38), {Size = UDim2.new(0, 200, 0, 32)})
        tween(searchBox, TweenInfo.new(0.25), {TextTransparency = 0})
        task.delay(0.15, function()
            searchBox:CaptureFocus()
        end)
    end)

    searchBox.FocusLost:Connect(function()
        if searchBox.Text ~= "" then return end
        searchOpen = false
        searchBox:ReleaseFocus()
        tween(search, quintOut(0.38), {Size = UDim2.new(0, 32, 0, 32)})
        tween(searchBox, TweenInfo.new(0.2), {TextTransparency = 1})
    end)

    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local query = searchBox.Text:lower()
        for _, mod in ipairs(Library._all_modules) do
            mod.frame.Visible = query == "" or mod.title:find(query, 1, true) ~= nil
        end
    end)

    ------------------------------------------------------------
    -- tab list (ซ้าย)
    ------------------------------------------------------------
    local tabsFrame = new("ScrollingFrame")
    tabsFrame.ScrollBarImageTransparency = 1
    tabsFrame.ScrollBarThickness = 0
    tabsFrame.Name = "Tabs"
    tabsFrame.Size = UDim2.new(0, 129, 0, 440)
    tabsFrame.Selectable = false
    tabsFrame.AutomaticCanvasSize = Enum.AutomaticSize.XY
    tabsFrame.BackgroundTransparency = 1
    tabsFrame.Position = UDim2.new(0.0261, 0, 0.16, 0)
    tabsFrame.BorderSizePixel = 0
    tabsFrame.CanvasSize = UDim2.new(0, 0, 0.5, 0)
    tabsFrame.Parent = handler

    local tabsLayout = new("UIListLayout")
    tabsLayout.Padding = UDim.new(0, 4)
    tabsLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tabsLayout.Parent = tabsFrame

    local function makeDivider(position, size)
        local div = new("Frame")
        div.Name = "Divider"
        div.BackgroundTransparency = 0.38
        div.BorderSizePixel = 0
        div.BackgroundColor3 = Colors.Stroke
        div.Position = position
        div.Size = size
        div.Parent = handler

        local grad = new("UIGradient")
        grad.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.3, 0),
            NumberSequenceKeypoint.new(0.7, 0),
            NumberSequenceKeypoint.new(1, 1),
        })
        grad.Parent = div
    end

    makeDivider(UDim2.new(0.23, 0, 0.12, 0), UDim2.new(0, 450, 0, 1))
    makeDivider(UDim2.new(0, 0, 0.12, 0), UDim2.new(0, 157, 0, 1))

    local vertDivider = new("Frame")
    vertDivider.BackgroundTransparency = 0.48
    vertDivider.BorderSizePixel = 0
    vertDivider.BackgroundColor3 = Colors.Stroke
    vertDivider.Position = UDim2.new(0.225, 0, 0.13, 0)
    vertDivider.Size = UDim2.new(0, 1, 0.78, 0)
    vertDivider.Parent = handler

    local vertGradient = new("UIGradient")
    vertGradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.15, 0),
        NumberSequenceKeypoint.new(0.85, 0),
        NumberSequenceKeypoint.new(1, 1),
    })
    vertGradient.Rotation = 90
    vertGradient.Parent = vertDivider

    ------------------------------------------------------------
    -- client name + logo
    ------------------------------------------------------------
    local clientName = new("TextLabel")
    clientName.FontFace = gotham(Enum.FontWeight.Bold)
    clientName.TextColor3 = Colors.Accent
    clientName.TextTransparency = 0.05
    clientName.Text = Library._name
    clientName.Name = "ClientName"
    clientName.Size = UDim2.new(0, 68, 0, 14)
    clientName.AnchorPoint = Vector2.new(0, 0.5)
    clientName.Position = UDim2.new(0.056, 0, 0.055, 0)
    clientName.BackgroundTransparency = 1
    clientName.TextXAlignment = Enum.TextXAlignment.Left
    clientName.TextSize = 15
    clientName.Parent = handler

    if Library._name ~= "Allusive" then
        pcall(function()
            local bounds = getTextBounds(Library._name, gotham(Enum.FontWeight.Bold), 15)
            clientName.Size = UDim2.new(0, math.max(68, bounds.X), 0, 14)
        end)
    end

    local clientGradient = new("UIGradient")
    clientGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Colors.Accent),
        ColorSequenceKeypoint.new(0.42, Colors.Accent),
        ColorSequenceKeypoint.new(1, Colors.Accent),
    })
    clientGradient.Offset = Vector2.new(0, 0)
    clientGradient.Parent = clientName

    local pin = new("Frame")
    pin.Name = "Pin"
    pin.Position = UDim2.new(0.026, 0, 0.136, 0)
    pin.Size = UDim2.new(0, 2, 0, 16)
    pin.BorderSizePixel = 0
    pin.BackgroundColor3 = Colors.Accent
    pin.Visible = false
    pin.Parent = handler

    local pinCorner = new("UICorner")
    pinCorner.CornerRadius = UDim.new(0, 12)
    pinCorner.Parent = pin

    local logo = new("ImageLabel")
    logo.ScaleType = Enum.ScaleType.Fit
    logo.AnchorPoint = Vector2.new(0, 0.5)
    logo.Image = Library._logo
    logo.BackgroundTransparency = 1
    logo.Position = UDim2.new(0.025, 0, 0.055, 0)
    logo.Name = "Icon"
    logo.Size = UDim2.new(0, 18, 0, 18)
    logo.BorderSizePixel = 0
    logo.ImageColor3 = Colors.AccentSoft
    logo.Parent = handler
    logo.ImageRectSize = Vector2.new(32, 32)

    local sections = new("Folder")
    sections.Name = "Sections"
    sections.Parent = handler

    local minimize = new("TextButton")
    minimize.Text = ""
    minimize.AutoButtonColor = false
    minimize.BackgroundTransparency = 1
    minimize.Name = "Minimize"
    minimize.Position = UDim2.new(0.0201, 0, 0.0292, 0)
    minimize.Size = UDim2.new(0, 24, 0, 24)
    minimize.BorderSizePixel = 0
    minimize.Parent = handler

    local uiScale = new("UIScale")
    uiScale.Parent = container

    self._container_uiscale = uiScale
    self._ui = screenGui
    self._theme_container = container
    self._theme_container_stroke = containerStroke
    self._theme_vert_div = vertDivider
    self._theme_search = search
    self._theme_search_stroke = searchStroke
    self._theme_search_icon = searchIcon
    self._theme_search_box = searchBox
    self._theme_client_name = clientName
    self._theme_client_grad = clientGradient
    self._theme_pin = pin
    self._theme_logo = logo
    self._theme_tabs_ref = tabsFrame

    ------------------------------------------------------------
    -- dragging
    ------------------------------------------------------------
    local function onContainerInput(input)
        if Library._blocking_drag then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end

        self._dragging = true
        self._drag_start = input.Position
        self._container_position = container.Position

        Connections.container_input_ended = input.Changed:Connect(function()
            if input.UserInputState ~= Enum.UserInputState.End then return end
            Connections:disconnect("container_input_ended")
            self._dragging = false
        end)
    end

    local function onInputChanged(input)
        if not self._dragging or Library._blocking_drag then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end

        local delta = input.Position - self._drag_start
        tween(container, TweenInfo.new(0.2), {
            Position = UDim2.new(
                self._container_position.X.Scale, self._container_position.X.Offset + delta.X,
                self._container_position.Y.Scale, self._container_position.Y.Offset + delta.Y
            ),
        })
    end

    Connections.container_input_began = container.InputBegan:Connect(onContainerInput)
    Connections.input_changed = UserInputService.InputChanged:Connect(onInputChanged)

    self:removed(function()
        self._ui = nil
        Connections:disconnect_all()
    end)

    ------------------------------------------------------------
    -- window API
    ------------------------------------------------------------
    function self:Update1Run(value)
        if value == "nil" then
            container.BackgroundTransparency = 0.04
        else
            pcall(function()
                container.BackgroundTransparency = tonumber(value)
            end)
        end
    end

    function self:UIVisiblity()
        screenGui.Enabled = not screenGui.Enabled
    end

    function self:change_visiblity(show)
        self._vis_seq = (self._vis_seq or 0) + 1
        local seq = self._vis_seq
        local hiding = not show
        local device = self._device
        local hideMinimized = device == "PC"

        if device == "PC" then
            hideMinimized = Library._config._gui and Library._config._gui.hide_minimized
        end

        local scaleObj = self._container_uiscale
        local baseScale = self._ui_scale or 1

        if hiding and hideMinimized then
            if scaleObj then
                tween(scaleObj, quintIn(0.34), {Scale = 0.04})

                task.delay(0.36, function()
                    if seq ~= self._vis_seq then return end
                    if not self._ui_open then
                        screenGui.Enabled = false
                        scaleObj.Scale = baseScale
                    end
                end)
            else
                screenGui.Enabled = false
            end
            return
        end

        screenGui.Enabled = true

        if show and scaleObj then
            scaleObj.Scale = 0.04
            tween(scaleObj, quintOut(0.34), {Scale = baseScale})
        end

        tween(container, quintOut(0.34), {
            Size = show and UDim2.fromOffset(698, 479) or UDim2.fromOffset(104.5, 52),
        })
    end

    function self:load()
        local images = {}
        for _, d in ipairs(screenGui:GetDescendants()) do
            if d:IsA("ImageLabel") then
                table.insert(images, d)
            end
        end
        ContentProvider:PreloadAsync(images)
        self:get_device()

        if self._device == "Mobile" or self._device == "Unknown" then
            self:get_screen_scale()
            uiScale.Scale = self._ui_scale

            Connections.ui_scale = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
                self:get_screen_scale()
                uiScale.Scale = self._ui_scale
            end)
        end

        tween(container, quintOut(0.55), {Size = UDim2.fromOffset(698, 479)})
        self._ui_loaded = true
    end

    ------------------------------------------------------------
    -- tab / section state
    ------------------------------------------------------------
    function self:update_tabs(activeTab, animate)
        local doAnim = animate ~= false
        self._active_tab_ref = activeTab

        for _, tab in ipairs(tabsFrame:GetChildren()) do
            if tab.Name == "Tab" then
                tab.BackgroundColor3 = Colors.CardDeep
                local indicator = tab:FindFirstChild("Indicator")
                local label = tab:FindFirstChildOfClass("TextLabel")
                local labelGrad = label and label:FindFirstChildOfClass("UIGradient")
                local icon = tab:FindFirstChild("Icon")

                if tab == activeTab then
                    tab:SetAttribute("_active", true)

                    if doAnim then
                        tween(tab, quintOut(0.32), {BackgroundTransparency = 0.82})

                        if label then
                            tween(label, quintOut(0.32), {TextTransparency = 0, TextColor3 = Colors.Accent})
                        end
                        if labelGrad then
                            tween(labelGrad, quintOut(0.32), {Offset = Vector2.new(1, 0)})
                        end
                        if icon then
                            tween(icon, quintOut(0.32), {ImageTransparency = 0, ImageColor3 = Colors.Accent})
                        end
                        if indicator then
                            indicator.BackgroundColor3 = Colors.Accent
                            indicator.BackgroundTransparency = 1
                            indicator.Size = UDim2.new(0, 3, 0, 6)

                            tween(indicator, TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                                BackgroundTransparency = 0,
                                Size = UDim2.new(0, 3, 0, 22),
                            })
                        end
                    else
                        tab.BackgroundTransparency = 0.82

                        if label then
                            label.TextTransparency = 0
                            label.TextColor3 = Colors.Accent
                        end
                        if labelGrad then
                            labelGrad.Offset = Vector2.new(1, 0)
                        end
                        if icon then
                            icon.ImageTransparency = 0
                            icon.ImageColor3 = Colors.Accent
                        end
                        if indicator then
                            indicator.BackgroundColor3 = Colors.Accent
                            indicator.BackgroundTransparency = 0
                            indicator.Size = UDim2.new(0, 3, 0, 22)
                        end
                    end
                else
                    tab:SetAttribute("_active", false)

                    if doAnim then
                        tween(tab, quintOut(0.28), {BackgroundTransparency = 1})

                        if label then
                            tween(label, quintOut(0.28), {TextTransparency = 0.42, TextColor3 = Colors.Text})
                        end
                        if labelGrad then
                            tween(labelGrad, quintOut(0.28), {Offset = Vector2.new(0, 0)})
                        end
                        if icon then
                            tween(icon, quintOut(0.28), {ImageTransparency = 0.5, ImageColor3 = Colors.Text})
                        end
                        if indicator then
                            tween(indicator, quintOut(0.22), {BackgroundTransparency = 1, Size = UDim2.new(0, 3, 0, 10)})
                        end
                    else
                        tab.BackgroundTransparency = 1

                        if label then
                            label.TextTransparency = 0.42
                            label.TextColor3 = Colors.Text
                        end
                        if labelGrad then
                            labelGrad.Offset = Vector2.new(0, 0)
                        end
                        if icon then
                            icon.ImageTransparency = 0.5
                            icon.ImageColor3 = Colors.Text
                        end
                        if indicator then
                            indicator.BackgroundColor3 = Colors.Accent
                            indicator.BackgroundTransparency = 1
                            indicator.Size = UDim2.new(0, 3, 0, 10)
                        end
                    end
                end
            end
        end
    end

    function self:update_sections(leftSection, rightSection)
        for _, section in ipairs(sections:GetChildren()) do
            if section == leftSection or section == rightSection then
                section.Visible = true
                section.Position = UDim2.new(section.Position.X.Scale, 12, section.Position.Y.Scale, section.Position.Y.Offset)

                local scale = section:FindFirstChildOfClass("UIScale")
                if not scale then
                    scale = new("UIScale")
                    scale.Scale = 0.97
                    scale.Parent = section
                else
                    scale.Scale = 0.97
                end

                tween(section, quintOut(0.32), {
                    Position = UDim2.new(section.Position.X.Scale, 0, section.Position.Y.Scale, section.Position.Y.Offset),
                })
                tween(scale, quintOut(0.32), {Scale = 1})
            else
                section.Visible = false
            end
        end
    end

    ------------------------------------------------------------
    -- create_tab
    ------------------------------------------------------------
    function self:create_tab(title, iconName, tabOptions)
        local opts = tabOptions or {}
        local tabObj = {}

        local bounds = getTextBounds(title, gotham(Enum.FontWeight.SemiBold), 13)
        local activate = not opts.no_activate and (not tabsFrame:FindFirstChild("Tab") or self._active_tab_ref == nil)

        local tabButton = new("TextButton")
        tabButton.Text = ""
        tabButton.AutoButtonColor = false
        tabButton.BackgroundTransparency = 1
        tabButton.Name = "Tab"
        tabButton.Size = UDim2.new(0, 129, 0, 38)
        tabButton.BorderSizePixel = 0
        tabButton.BackgroundColor3 = Colors.CardDeep
        tabButton.Parent = tabsFrame

        if opts.layout_order ~= nil then
            tabButton.LayoutOrder = opts.layout_order
        else
            tabButton.LayoutOrder = self._tab
            self._tab = self._tab + 1
        end

        local tabCorner = new("UICorner")
        tabCorner.CornerRadius = UDim.new(0, 8)
        tabCorner.Parent = tabButton

        local tabScale = new("UIScale")
        tabScale.Scale = 1
        tabScale.Parent = tabButton

        local indicator = new("Frame")
        indicator.Name = "Indicator"
        indicator.Size = UDim2.new(0, 3, 0, 20)
        indicator.Position = UDim2.new(0, 2, 0.5, 0)
        indicator.AnchorPoint = Vector2.new(0, 0.5)
        indicator.BackgroundColor3 = Colors.Accent
        indicator.BackgroundTransparency = 1
        indicator.BorderSizePixel = 0
        indicator.Parent = tabButton

        local indicatorCorner = new("UICorner")
        indicatorCorner.CornerRadius = UDim.new(0, 3)
        indicatorCorner.Parent = indicator

        local tabLabel = new("TextLabel")
        tabLabel.FontFace = gotham(Enum.FontWeight.SemiBold)
        tabLabel.TextColor3 = Colors.Text
        tabLabel.TextTransparency = 0.38
        tabLabel.Text = title
        tabLabel.Size = UDim2.new(0, bounds.X, 0, 16)
        tabLabel.AnchorPoint = Vector2.new(0, 0.5)
        tabLabel.Position = UDim2.new(0.24, 0, 0.5, 0)
        tabLabel.BackgroundTransparency = 1
        tabLabel.TextXAlignment = Enum.TextXAlignment.Left
        tabLabel.TextSize = 13
        tabLabel.Parent = tabButton

        local tabLabelGradient = new("UIGradient")
        tabLabelGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Colors.Text),
            ColorSequenceKeypoint.new(0.65, Color3.fromRGB(120, 124, 185)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(58, 60, 100)),
        })
        tabLabelGradient.Parent = tabLabel

        local tabIcon = new("ImageLabel")
        tabIcon.ScaleType = Enum.ScaleType.Fit
        tabIcon.ImageTransparency = 0.45
        tabIcon.AnchorPoint = Vector2.new(0, 0.5)
        tabIcon.BackgroundTransparency = 1
        tabIcon.Position = UDim2.new(0.1, 0, 0.5, 0)
        tabIcon.Name = "Icon"
        tabIcon.Image = resolveIcon(iconName)
        tabIcon.ImageColor3 = Colors.Text
        tabIcon.Size = UDim2.new(0, 13, 0, 13)
        tabIcon.BorderSizePixel = 0
        tabIcon.Parent = tabButton

        local function makeSection(xScale)
            local scroll = new("ScrollingFrame")
            scroll.AutomaticCanvasSize = Enum.AutomaticSize.XY
            scroll.ScrollBarThickness = 0
            scroll.Size = UDim2.new(0, 243, 0, 360)
            scroll.Selectable = false
            scroll.ScrollBarImageTransparency = 1
            scroll.BackgroundTransparency = 1
            scroll.Position = UDim2.new(xScale, 0, 0.16, 0)
            scroll.BorderSizePixel = 0
            scroll.CanvasSize = UDim2.new(0, 0, 0.5, 0)
            scroll.Visible = false
            scroll.Parent = sections

            local layout = new("UIListLayout")
            layout.Padding = UDim.new(0, 10)
            layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
            layout.SortOrder = Enum.SortOrder.LayoutOrder
            layout.Parent = scroll

            local padding = new("UIPadding")
            padding.PaddingTop = UDim.new(0, 1)
            padding.PaddingBottom = UDim.new(0, 8)
            padding.Parent = scroll

            return scroll
        end

        local leftSection = makeSection(0.23)
        local rightSection = makeSection(0.6)

        if activate then
            self:update_tabs(tabButton)
            self:update_sections(leftSection, rightSection)
        end

        tabButton.MouseButton1Click:Connect(function()
            self:update_tabs(tabButton)
            self:update_sections(leftSection, rightSection)
        end)

        --------------------------------------------------------
        -- create_module
        --------------------------------------------------------
        function tabObj.create_module(_, mo)
            mo.flag = mo.flag or mo.title or "module"
            mo.callback = mo.callback or function() end

            local controlIndex = 0
            local module = {
                _state = false,
                _size = 0,
                _multiplier = 0,
                _accent_bar = nil,
            }

            local pinned = false
            mo.section = mo.section == "right" and rightSection or leftSection

            local function nextLayoutOrder()
                local highest = 0
                for _, child in ipairs(mo.section:GetChildren()) do
                    if child:IsA("Frame") and highest < child.LayoutOrder then
                        highest = child.LayoutOrder
                    end
                end
                return highest + 1
            end

            local frame = new("Frame")
            frame.ClipsDescendants = true
            frame.BorderSizePixel = 0
            frame.BackgroundTransparency = 0.68
            frame.Name = "Module"
            frame.Size = UDim2.new(1, -8, 0, 93)
            frame.BackgroundColor3 = Colors.Card
            frame.LayoutOrder = nextLayoutOrder()
            frame.Parent = mo.section
            local baseOrder = frame.LayoutOrder
            frame:SetAttribute("expanded", false)
            frame:SetAttribute("pinned", false)

            local frameLayout = new("UIListLayout")
            frameLayout.SortOrder = Enum.SortOrder.LayoutOrder
            frameLayout.Parent = frame

            local frameCorner = new("UICorner")
            frameCorner.CornerRadius = UDim.new(0, 10)
            frameCorner.Parent = frame

            local frameStroke = new("UIStroke")
            frameStroke.Color = Colors.Stroke
            frameStroke.Transparency = 0.32
            frameStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            frameStroke.Parent = frame

            table.insert(Library._all_modules, {
                frame = frame,
                title = (mo.title or ""):lower(),
                manager = module,
                flag = mo.flag,
            })

            local header = new("TextButton")
            header.Text = ""
            header.AutoButtonColor = false
            header.BackgroundTransparency = 1
            header.Name = "Header"
            header.Size = UDim2.new(1, 0, 0, 93)
            header.BorderSizePixel = 0
            header.Parent = frame

            local headerShade = new("Frame")
            headerShade.Size = UDim2.new(1, 0, 0, 58)
            headerShade.Position = UDim2.new(0, 0, 0, 0)
            headerShade.BackgroundColor3 = Colors.CardDeep
            headerShade.BackgroundTransparency = 0.6
            headerShade.BorderSizePixel = 0
            headerShade.ZIndex = 0
            headerShade.Parent = header

            local headerShadeGradient = new("UIGradient")
            headerShadeGradient.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
            headerShadeGradient.Rotation = 90
            headerShadeGradient.Parent = headerShade

            local accentBar = new("Frame")
            accentBar.Name = "AccentBar"
            accentBar.Size = UDim2.new(0, 2, 0, 50)
            accentBar.Position = UDim2.new(0, 2, 0.5, 0)
            accentBar.AnchorPoint = Vector2.new(0, 0.5)
            accentBar.BackgroundColor3 = Colors.AccentDim
            accentBar.BackgroundTransparency = 0.45
            accentBar.BorderSizePixel = 0
            accentBar.ZIndex = 3
            accentBar.Parent = header

            local accentBarCorner = new("UICorner")
            accentBarCorner.CornerRadius = UDim.new(0, 2)
            accentBarCorner.Parent = accentBar
            module._accent_bar = accentBar

            local headerIcon = new("ImageLabel")
            headerIcon.ImageColor3 = Colors.AccentSoft
            headerIcon.ScaleType = Enum.ScaleType.Fit
            headerIcon.AnchorPoint = Vector2.new(0, 0.5)
            headerIcon.Image = "rbxassetid://79095934438045"
            headerIcon.BackgroundTransparency = 1
            headerIcon.Position = UDim2.new(0.071, 0, 0.82, 0)
            headerIcon.Name = "Icon"
            headerIcon.Size = UDim2.new(0, 15, 0, 15)
            headerIcon.BorderSizePixel = 0
            headerIcon.ImageTransparency = 0.25
            headerIcon.Parent = header

            local pinBtn = new("ImageButton")
            pinBtn.Name = "PinBtn"
            pinBtn.Size = UDim2.new(0, 13, 0, 13)
            pinBtn.AnchorPoint = Vector2.new(1, 0.5)
            pinBtn.Position = UDim2.new(1, -10, 0.5, -23)
            pinBtn.BackgroundTransparency = 1
            pinBtn.Image = resolveIcon("pin") ~= "" and resolveIcon("pin") or "rbxassetid://7072718362"
            pinBtn.ImageColor3 = Colors.SubText
            pinBtn.ImageTransparency = 0.55
            pinBtn.BorderSizePixel = 0
            pinBtn.ZIndex = 5
            pinBtn.Parent = header

            pinBtn.MouseEnter:Connect(function()
                tween(pinBtn, TweenInfo.new(0.18), {
                    ImageColor3 = pinned and Colors.Accent or Colors.Text,
                    ImageTransparency = 0.1,
                })
            end)

            pinBtn.MouseLeave:Connect(function()
                tween(pinBtn, TweenInfo.new(0.22), {
                    ImageColor3 = pinned and Colors.Accent or Colors.SubText,
                    ImageTransparency = pinned and 0.08 or 0.55,
                })
            end)

            pinBtn.MouseButton1Click:Connect(function()
                pinned = not pinned
                frame:SetAttribute("pinned", pinned)

                if pinned then
                    frame.LayoutOrder = -1000
                    tween(pinBtn, quintOut(0.35), {ImageColor3 = Colors.Accent, ImageTransparency = 0.08})
                    tween(frameStroke, TweenInfo.new(0.35), {Color = Colors.Accent, Transparency = 0.55})
                else
                    frame.LayoutOrder = baseOrder
                    tween(pinBtn, quintOut(0.35), {ImageColor3 = Colors.SubText, ImageTransparency = 0.55})

                    if not module._state then
                        tween(frameStroke, TweenInfo.new(0.35), {Color = Colors.Stroke, Transparency = 0.32})
                    end
                end
            end)

            local moduleName = new("TextLabel")
            moduleName.FontFace = gotham(Enum.FontWeight.Bold)
            moduleName.TextColor3 = Colors.Text
            moduleName.TextTransparency = 0.06

            if not mo.rich then
                moduleName.Text = mo.title or "Module"
            else
                moduleName.RichText = true
                moduleName.Text = mo.richtext or "Module"
            end

            moduleName.Name = "ModuleName"
            moduleName.Size = UDim2.new(0, 205, 0, 14)
            moduleName.AnchorPoint = Vector2.new(0, 0.5)
            moduleName.Position = UDim2.new(0.073, 0, 0.24, 0)
            moduleName.BackgroundTransparency = 1
            moduleName.TextXAlignment = Enum.TextXAlignment.Left
            moduleName.TextSize = 13
            moduleName.Parent = header

            local moduleDesc = new("TextLabel")
            moduleDesc.FontFace = gotham(Enum.FontWeight.Regular)
            moduleDesc.TextColor3 = Colors.SubText
            moduleDesc.TextTransparency = 0.1
            moduleDesc.Text = mo.description or ""
            moduleDesc.Name = "Description"
            moduleDesc.Size = UDim2.new(0, 205, 0, 13)
            moduleDesc.AnchorPoint = Vector2.new(0, 0.5)
            moduleDesc.Position = UDim2.new(0.073, 0, 0.42, 0)
            moduleDesc.BackgroundTransparency = 1
            moduleDesc.TextXAlignment = Enum.TextXAlignment.Left
            moduleDesc.TextSize = 10
            moduleDesc.Parent = header

            local toggle = new("Frame")
            toggle.Name = "Toggle"
            toggle.BackgroundTransparency = 0.6
            toggle.Position = UDim2.new(0.82, 0, 0.757, 0)
            toggle.Size = UDim2.new(0, 26, 0, 13)
            toggle.BorderSizePixel = 0
            toggle.BackgroundColor3 = Color3.fromRGB(8, 8, 14)
            toggle.Parent = header

            local toggleCorner = new("UICorner")
            toggleCorner.CornerRadius = UDim.new(0, 12)
            toggleCorner.Parent = toggle

            local toggleStroke = new("UIStroke")
            toggleStroke.Color = Colors.Stroke
            toggleStroke.Transparency = 0.25
            toggleStroke.Parent = toggle

            local circle = new("Frame")
            circle.AnchorPoint = Vector2.new(0, 0.5)
            circle.BackgroundTransparency = 0.1
            circle.Position = UDim2.new(0, 2, 0.5, 0)
            circle.Name = "Circle"
            circle.Size = UDim2.new(0, 9, 0, 9)
            circle.BorderSizePixel = 0
            circle.BackgroundColor3 = Colors.SubText
            circle.Parent = toggle

            local circleCorner = new("UICorner")
            circleCorner.CornerRadius = UDim.new(0, 12)
            circleCorner.Parent = circle

            local keybindFrame = new("Frame")
            keybindFrame.Name = "Keybind"
            keybindFrame.BackgroundTransparency = 0.65
            keybindFrame.Position = UDim2.new(0.15, 0, 0.73, 0)
            keybindFrame.Size = UDim2.new(0, 33, 0, 15)
            keybindFrame.BorderSizePixel = 0
            keybindFrame.BackgroundColor3 = Colors.Accent
            keybindFrame.Parent = header

            local keybindCorner = new("UICorner")
            keybindCorner.CornerRadius = UDim.new(0, 3)
            keybindCorner.Parent = keybindFrame

            local keybindLabel = new("TextLabel")
            keybindLabel.FontFace = gotham(Enum.FontWeight.SemiBold)
            keybindLabel.TextColor3 = Colors.AccentSoft
            keybindLabel.Text = "None"
            keybindLabel.AnchorPoint = Vector2.new(0.5, 0.5)
            keybindLabel.Size = UDim2.new(0, 25, 0, 13)
            keybindLabel.BackgroundTransparency = 1
            keybindLabel.TextXAlignment = Enum.TextXAlignment.Left
            keybindLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
            keybindLabel.TextSize = 10
            keybindLabel.Parent = keybindFrame

            local notifyOn = false

            if mo.notify then
                local notifyKey = mo.flag .. "_notify"
                notifyOn = Library._config._library[notifyKey] == true

                local bell = new("ImageButton")
                bell.Name = "Bell"
                bell.Size = UDim2.new(0, 18, 0, 18)
                bell.AnchorPoint = Vector2.new(0, 0)
                bell.Position = UDim2.new(0.72, 0, 0.735, 0)
                bell.BackgroundTransparency = 1
                bell.Image = resolveIcon("bell")
                bell.ImageColor3 = notifyOn and Colors.Accent or Colors.SubText
                bell.ImageTransparency = notifyOn and 0.05 or 0.45
                bell.BorderSizePixel = 0
                bell.Parent = header

                bell.MouseButton1Click:Connect(function()
                    notifyOn = not notifyOn
                    Library._config._library[notifyKey] = notifyOn
                    saveConfig()

                    tween(bell, quintOut(0.3), {
                        ImageColor3 = notifyOn and Colors.Accent or Colors.SubText,
                        ImageTransparency = notifyOn and 0.05 or 0.45,
                    })
                end)
            end

            for _, yScale in ipairs({0.62, 1}) do
                local line = new("Frame")
                line.AnchorPoint = Vector2.new(0.5, 0)
                line.BackgroundTransparency = 0.12
                line.Position = UDim2.new(0.5, 0, yScale, 0)
                line.Size = UDim2.new(0, 241, 0, 1)
                line.BorderSizePixel = 0
                line.BackgroundColor3 = Colors.Stroke
                line.Parent = header
            end

            local optionsFrame = new("Frame")
            optionsFrame.Name = "Options"
            optionsFrame.BackgroundTransparency = 1
            optionsFrame.Position = UDim2.new(0, 0, 1, 0)
            optionsFrame.Size = UDim2.new(1, 0, 0, 8)
            optionsFrame.BorderSizePixel = 0
            optionsFrame.Parent = frame

            local optionsPadding = new("UIPadding")
            optionsPadding.PaddingTop = UDim.new(0, 8)
            optionsPadding.PaddingBottom = UDim.new(0, 10)
            optionsPadding.Parent = optionsFrame

            local optionsLayout = new("UIListLayout")
            optionsLayout.Padding = UDim.new(0, 6)
            optionsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
            optionsLayout.SortOrder = Enum.SortOrder.LayoutOrder
            optionsLayout.Parent = optionsFrame

            header.MouseEnter:Connect(function()
                if module._state then return end

                tween(frameStroke, quintOut(0.22), {Color = Colors.StrokeHot, Transparency = 0.1})
                tween(accentBar, TweenInfo.new(0.22), {BackgroundTransparency = 0.2})
            end)

            header.MouseLeave:Connect(function()
                if module._state then return end

                tween(frameStroke, quintOut(0.28), {Color = Colors.Stroke, Transparency = 0.32})
                tween(accentBar, TweenInfo.new(0.28), {BackgroundTransparency = 0.45})
            end)

            local function refreshSize()
                if module._state then
                    frame.Size = UDim2.new(1, -8, 0, 93 + module._size + module._multiplier + 16)
                end

                optionsFrame.Size = UDim2.new(1, -8, 0, module._size + module._multiplier)
            end

            function module:change_state(state)
                self._state = state
                frame:SetAttribute("expanded", self._state)

                if self._state then
                    tween(frame, quintOut(0.5), {
                        Size = UDim2.new(1, -8, 0, 93 + self._size + self._multiplier + 16),
                    })

                    tween(toggle, quintOut(0.45), {
                        BackgroundColor3 = Colors.Accent,
                        BackgroundTransparency = 0.3,
                    })

                    tween(circle, quintOut(0.35), {
                        Size = UDim2.new(0, 9, 0, 9),
                        Position = UDim2.new(1, -11, 0.5, 0),
                        BackgroundColor3 = Colors.Background,
                    })

                    self._ab_tween = tween(accentBar, quintOut(0.45), {
                        BackgroundColor3 = Colors.Accent,
                        BackgroundTransparency = 0.08,
                    })

                    tween(frameStroke, quintOut(0.45), {Color = Colors.Accent, Transparency = 0.68})
                else
                    tween(frame, quintOut(0.5), {Size = UDim2.new(1, -8, 0, 93)})

                    tween(toggle, quintOut(0.45), {
                        BackgroundColor3 = Color3.fromRGB(8, 8, 14),
                        BackgroundTransparency = 0.6,
                    })

                    tween(circle, quintOut(0.35), {
                        Size = UDim2.new(0, 9, 0, 9),
                        Position = UDim2.new(0, 2, 0.5, 0),
                        BackgroundColor3 = Colors.SubText,
                    })

                    self._ab_tween = tween(accentBar, quintOut(0.45), {
                        BackgroundColor3 = Colors.AccentDim,
                        BackgroundTransparency = 0.45,
                    })

                    tween(frameStroke, quintOut(0.45), {Color = Colors.Stroke, Transparency = 0.32})
                end

                Library._config._flags[mo.flag] = self._state
                saveConfig()
                mo.callback(self._state)

                if notifyOn then
                    Library.SendNotification({
                        title = mo.title or "Module",
                        text = self._state and Language.ModuleEnabled or Language.ModuleDisabled,
                        icon = self._state and "check" or "x",
                        iconColor = self._state and Colors.Accent or Colors.Danger,
                        duration = 2.5,
                    })
                end
            end

            function module:connect_keybind()
                if not Library._config._keybinds[mo.flag] then return end

                Connections[mo.flag .. "_keybind"] = UserInputService.InputBegan:Connect(function(input, processed)
                    if processed then return end
                    if tostring(input.KeyCode) ~= Library._config._keybinds[mo.flag] then return end
                    self:change_state(not self._state)
                end)
            end

            function module:scale_keybind(reset)
                if Library._config._keybinds[mo.flag] and not reset then
                    local keyName = stripKeyCode(Library._config._keybinds[mo.flag])
                    local b = getTextBounds(keyName, Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold), 10)
                    keybindFrame.Size = UDim2.fromOffset(b.X + 6, 15)
                    keybindLabel.Size = UDim2.fromOffset(b.X, 13)
                else
                    keybindFrame.Size = UDim2.fromOffset(31, 15)
                    keybindLabel.Size = UDim2.fromOffset(25, 13)
                end
            end

            if Library:flag_type(mo.flag, "boolean") then
                module._state = true
                frame:SetAttribute("expanded", true)
                toggle.BackgroundColor3 = Colors.Accent
                toggle.BackgroundTransparency = 0.3
                circle.BackgroundColor3 = Colors.Background
                circle.Position = UDim2.new(1, -11, 0.5, 0)
                accentBar.BackgroundColor3 = Colors.Accent
                accentBar.BackgroundTransparency = 0.08
                frameStroke.Color = Colors.Accent
                frameStroke.Transparency = 0.68
                mo.callback(module._state)
            end

            if Library._config._keybinds[mo.flag] then
                keybindLabel.Text = stripKeyCode(Library._config._keybinds[mo.flag])
                module:connect_keybind()
                module:scale_keybind()
            end

            -- คลิกกลางเมาส์ที่หัวโมดูล = ตั้งปุ่มลัด (Backspace = ลบ)
            Connections[mo.flag .. "_input_began"] = header.InputBegan:Connect(function(input)
                if Library._choosing_keybind then return end
                if input.UserInputType ~= Enum.UserInputType.MouseButton3 then return end

                Library._choosing_keybind = true

                local function onKey(keyInput, processed)
                    if processed then return end
                    if keyInput.KeyCode == Enum.KeyCode.Unknown then return end

                    if keyInput.KeyCode == Enum.KeyCode.Backspace then
                        module:scale_keybind(true)
                        Library._config._keybinds[mo.flag] = nil
                        saveConfig()
                        keybindLabel.Text = "None"
                        Connections:disconnect(mo.flag .. "_keybind")
                        Connections:disconnect("keybind_choose_start")
                        Library._choosing_keybind = false
                        return
                    end

                    Connections:disconnect("keybind_choose_start")
                    Library._config._keybinds[mo.flag] = tostring(keyInput.KeyCode)
                    saveConfig()
                    Connections:disconnect(mo.flag .. "_keybind")
                    module:connect_keybind()
                    module:scale_keybind()
                    Library._choosing_keybind = false
                    keybindLabel.Text = stripKeyCode(Library._config._keybinds[mo.flag])
                end

                Connections.keybind_choose_start = UserInputService.InputBegan:Connect(onKey)
            end)

            header.MouseButton1Click:Connect(function()
                module:change_state(not module._state)
            end)

            -- WindUI layer: เปิด field ให้ adapter ใช้ + ผูก element (Button/Toggle/Slider/...)
            module._frame = frame
            module._header = header
            module._name = moduleName
            module._desc = moduleDesc
            module._ctx = Library._make_module_ctx(module, optionsFrame, refreshSize, function()
                controlIndex = controlIndex + 1
                return controlIndex
            end)
            Library._attach_elements(module, module._ctx)
            module.create_button = module.Button

            ----------------------------------------------------
            -- slider
            ----------------------------------------------------
            function module:create_slider(o)
                controlIndex = controlIndex + 1
                o.callback = o.callback or function() end
                o.minimum_value = o.minimum_value or 0
                o.maximum_value = o.maximum_value or 100
                o.value = o.value or o.minimum_value

                if self._size == 0 then
                    self._size = 11
                end

                self._size = self._size + 28
                refreshSize()

                local decimals = o.decimals or 0
                local roundMult = 10 ^ decimals

                local function formatValue(v)
                    if decimals == 0 then
                        return tostring(math.floor(v))
                    end
                    return string.format("%." .. decimals .. "f", v)
                end

                local row = new("TextButton")
                row.Text = ""
                row.AutoButtonColor = false
                row.BackgroundTransparency = 1
                row.Name = "Slider"
                row.Size = UDim2.new(0, 207, 0, 22)
                row.BorderSizePixel = 0
                row.Parent = optionsFrame
                row.LayoutOrder = controlIndex

                local label = new("TextLabel")
                label.FontFace = gotham(Enum.FontWeight.SemiBold)
                label.TextSize = 11
                label.TextColor3 = Colors.Text
                label.TextTransparency = 0.16
                label.Text = o.title
                label.Size = UDim2.new(0, 153, 0, 13)
                label.Position = UDim2.new(0, 0, 0.05, 0)
                label.BackgroundTransparency = 1
                label.TextXAlignment = Enum.TextXAlignment.Left
                label.Parent = row

                local drag = new("Frame")
                drag.AnchorPoint = Vector2.new(0.5, 1)
                drag.BackgroundTransparency = 0.78
                drag.Position = UDim2.new(0.5, 0, 0.95, 0)
                drag.Name = "Drag"
                drag.Size = UDim2.new(0, 207, 0, 4)
                drag.BorderSizePixel = 0
                drag.BackgroundColor3 = Colors.Stroke
                drag.Parent = row

                local dragCorner = new("UICorner")
                dragCorner.CornerRadius = UDim.new(0, 12)
                dragCorner.Parent = drag

                local fill = new("Frame")
                fill.AnchorPoint = Vector2.new(0, 0.5)
                fill.BackgroundTransparency = 0.05
                fill.Position = UDim2.new(0, 0, 0.5, 0)
                fill.Name = "Fill"
                fill.Size = UDim2.new(0, 103, 0, 4)
                fill.BorderSizePixel = 0
                fill.BackgroundColor3 = Colors.Accent
                fill.Parent = drag

                local fillCorner = new("UICorner")
                fillCorner.CornerRadius = UDim.new(0, 3)
                fillCorner.Parent = fill

                local fillGradient = new("UIGradient")
                fillGradient.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Colors.AccentSoft), ColorSequenceKeypoint.new(1, Colors.AccentDim)})
                fillGradient.Parent = fill

                local knob = new("Frame")
                knob.AnchorPoint = Vector2.new(1, 0.5)
                knob.Name = "Circle"
                knob.Position = UDim2.new(1, 0, 0.5, 0)
                knob.Size = UDim2.new(0, 7, 0, 7)
                knob.BorderSizePixel = 0
                knob.BackgroundColor3 = Colors.AccentSoft
                knob.Parent = fill

                local knobCorner = new("UICorner")
                knobCorner.CornerRadius = UDim.new(0, 12)
                knobCorner.Parent = knob

                local valueLabel = new("TextLabel")
                valueLabel.FontFace = gotham(Enum.FontWeight.SemiBold)
                valueLabel.TextColor3 = Color3.fromRGB(235, 235, 245)
                valueLabel.TextTransparency = 0.2
                valueLabel.Text = "0"
                valueLabel.Name = "Value"
                valueLabel.Size = UDim2.new(0, 42, 0, 13)
                valueLabel.AnchorPoint = Vector2.new(1, 0)
                valueLabel.Position = UDim2.new(1, 0, 0, 0)
                valueLabel.BackgroundTransparency = 1
                valueLabel.TextXAlignment = Enum.TextXAlignment.Right
                valueLabel.TextSize = 10
                valueLabel.Parent = row

                local slider
                slider = {
                    set_percentage = function(_, value)
                        local rounded = math.floor(math.clamp(value, o.minimum_value, o.maximum_value) * roundMult + 0.5) / roundMult
                        local width = math.clamp((rounded - o.minimum_value) / (o.maximum_value - o.minimum_value), 0.02, 1) * drag.Size.X.Offset
                        Library._config._flags[o.flag] = rounded
                        valueLabel.Text = formatValue(rounded)
                        tween(fill, quintOut(0.5), {Size = UDim2.fromOffset(width, drag.Size.Y.Offset)})
                        o.callback(rounded)
                    end,
                    update = function(s)
                        s:set_percentage(o.minimum_value + (o.maximum_value - o.minimum_value) * math.clamp((Mouse.X - drag.AbsolutePosition.X) / drag.Size.X.Offset, 0, 1))
                    end,
                    input = function(s)
                        s:update()

                        Connections["slider_drag_" .. o.flag] = Mouse.Move:Connect(function()
                            s:update()
                        end)

                        Connections["slider_input_" .. o.flag] = UserInputService.InputEnded:Connect(function(input)
                            if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
                                return
                            end

                            Connections:disconnect("slider_drag_" .. o.flag)
                            Connections:disconnect("slider_input_" .. o.flag)

                            if not o.ignoresaved then
                                saveConfig()
                            end
                        end)
                    end,
                }

                if Library:flag_type(o.flag, "number") and not o.ignoresaved then
                    slider:set_percentage(Library._config._flags[o.flag])
                else
                    slider:set_percentage(o.value)
                end

                row.MouseButton1Down:Connect(function()
                    slider:input()
                end)

                return slider
            end

            ----------------------------------------------------
            -- double slider (min - max)
            ----------------------------------------------------
            function module:create_doubleslider(o)
                controlIndex = controlIndex + 1
                o.callback = o.callback or function() end

                if self._size == 0 then
                    self._size = 11
                end

                self._size = self._size + 28
                refreshSize()

                local decimals = o.decimals or 0
                local roundMult = 10 ^ decimals

                local function formatValue(v)
                    if decimals == 0 then
                        return tostring(math.floor(v))
                    end
                    return string.format("%." .. decimals .. "f", v)
                end

                local minV = o.minimum_value
                local maxV = o.maximum_value

                local defLow, defHigh
                if o.value and type(o.value) == "table" then
                    defLow = o.value[1] or o.value.L or minV
                    defHigh = o.value[2] or o.value.H or maxV
                else
                    defLow = o.value_low or minV
                    defHigh = o.value_high or maxV
                end

                local startLow, startHigh
                local saved = Library._config._flags[o.flag]
                if saved and type(saved) == "table" then
                    if saved.L ~= nil and saved.H ~= nil then
                        startLow = saved.L
                        startHigh = saved.H
                    elseif saved[1] ~= nil and saved[2] ~= nil then
                        startLow = saved[1]
                        startHigh = saved[2]
                    else
                        startLow = defLow
                        startHigh = defHigh
                    end
                else
                    startLow = defLow
                    startHigh = defHigh
                end

                local clampedLow = math.clamp(startLow, minV, maxV)
                local clampedHigh = math.clamp(startHigh, minV, maxV)
                local lowV, highV
                if clampedHigh < clampedLow then
                    lowV = clampedHigh
                    highV = clampedLow
                else
                    lowV = clampedLow
                    highV = clampedHigh
                end

                local row = new("TextButton")
                row.Text = ""
                row.AutoButtonColor = false
                row.BackgroundTransparency = 1
                row.Name = "DoubleSlider"
                row.Size = UDim2.new(0, 207, 0, 22)
                row.BorderSizePixel = 0
                row.Parent = optionsFrame
                row.LayoutOrder = controlIndex

                local label = new("TextLabel")
                label.FontFace = gotham(Enum.FontWeight.SemiBold)
                label.TextSize = 11
                label.TextColor3 = Colors.Text
                label.TextTransparency = 0.16
                label.Text = o.title
                label.Size = UDim2.new(0, 120, 0, 13)
                label.Position = UDim2.new(0, 0, 0.05, 0)
                label.BackgroundTransparency = 1
                label.TextXAlignment = Enum.TextXAlignment.Left
                label.Parent = row

                local drag = new("Frame")
                drag.Active = true
                drag.AnchorPoint = Vector2.new(0.5, 1)
                drag.BackgroundTransparency = 0.78
                drag.Position = UDim2.new(0.5, 0, 0.95, 0)
                drag.Name = "Drag"
                drag.Size = UDim2.new(0, 207, 0, 4)
                drag.BorderSizePixel = 0
                drag.BackgroundColor3 = Colors.Stroke
                drag.Parent = row

                local dragCorner = new("UICorner")
                dragCorner.CornerRadius = UDim.new(0, 12)
                dragCorner.Parent = drag

                local rangeFill = new("Frame")
                rangeFill.AnchorPoint = Vector2.new(0, 0.5)
                rangeFill.BackgroundTransparency = 0.05
                rangeFill.Name = "RangeFill"
                rangeFill.BorderSizePixel = 0
                rangeFill.BackgroundColor3 = Colors.Accent
                rangeFill.Parent = drag

                local rangeFillCorner = new("UICorner")
                rangeFillCorner.CornerRadius = UDim.new(0, 3)
                rangeFillCorner.Parent = rangeFill

                local rangeGradient = new("UIGradient")
                rangeGradient.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Colors.AccentSoft), ColorSequenceKeypoint.new(1, Colors.AccentDim)})
                rangeGradient.Parent = rangeFill

                local function makeKnob(name)
                    local knob = new("Frame")
                    knob.Active = true
                    knob.AnchorPoint = Vector2.new(0.5, 0.5)
                    knob.Name = name
                    knob.Size = UDim2.new(0, 7, 0, 7)
                    knob.BorderSizePixel = 0
                    knob.BackgroundColor3 = Colors.AccentSoft
                    knob.ZIndex = 2
                    knob.Parent = drag

                    local knobCorner = new("UICorner")
                    knobCorner.CornerRadius = UDim.new(0, 12)
                    knobCorner.Parent = knob
                    return knob
                end

                local knobL = makeKnob("KnobL")
                local knobR = makeKnob("KnobR")

                local valueLabel = new("TextLabel")
                valueLabel.FontFace = gotham(Enum.FontWeight.SemiBold)
                valueLabel.TextColor3 = Colors.Text
                valueLabel.TextTransparency = 0.2
                valueLabel.Text = "0 - 0"
                valueLabel.Name = "Value"
                valueLabel.Size = UDim2.new(0, 80, 0, 13)
                valueLabel.AnchorPoint = Vector2.new(1, 0)
                valueLabel.Position = UDim2.new(1, 0, 0, 0)
                valueLabel.BackgroundTransparency = 1
                valueLabel.TextXAlignment = Enum.TextXAlignment.Right
                valueLabel.TextSize = 9
                valueLabel.Parent = row

                local activeKnob
                local range = {}

                local function toScale(v)
                    return (v - minV) / (maxV - minV)
                end

                function range:set_range(a, b, silent)
                    local low = math.floor(math.clamp(a, minV, maxV) * roundMult + 0.5) / roundMult
                    local high = math.floor(math.clamp(b, minV, maxV) * roundMult + 0.5) / roundMult

                    if high < low then
                        low, high = high, low
                    end

                    local minGap = decimals == 0 and 1 or math.max((maxV - minV) * (0.5 / math.max(roundMult, 1)), 1 / roundMult)

                    if activeKnob and high - low < minGap then
                        if activeKnob == "low" then
                            low = math.clamp(high - minGap, minV, maxV)
                        else
                            high = math.clamp(low + minGap, minV, maxV)
                        end
                    end

                    Library._config._flags[o.flag] = {L = low, H = high}
                    valueLabel.Text = formatValue(low) .. " - " .. formatValue(high)

                    local sLow = toScale(low)
                    local sHigh = toScale(high)
                    rangeFill.Position = UDim2.new(sLow, 0, 0.5, 0)
                    rangeFill.Size = UDim2.new(math.max(sHigh - sLow, 0.02), 0, 1, 0)
                    knobL.Position = UDim2.new(sLow, 0, 0.5, 0)
                    knobR.Position = UDim2.new(sHigh, 0, 0.5, 0)
                    o.callback(low, high)

                    if not silent and not o.ignoresaved then
                        saveConfig()
                    end
                end

                function range:pick_which(x)
                    local target = minV + (maxV - minV) * math.clamp((x - drag.AbsolutePosition.X) / drag.AbsoluteSize.X, 0, 1)
                    local high = Library._config._flags[o.flag].H

                    if math.abs(target - Library._config._flags[o.flag].L) <= math.abs(target - high) then
                        return "low"
                    end

                    return "high"
                end

                function range:update_from_mouse()
                    local flags = Library._config._flags[o.flag]
                    if not flags or not activeKnob then return end

                    local target = minV + (maxV - minV) * math.clamp((Mouse.X - drag.AbsolutePosition.X) / drag.AbsoluteSize.X, 0, 1)
                    local low = flags.L
                    local high = flags.H

                    if activeKnob == "low" then
                        range:set_range(math.min(target, high), high, true)
                    elseif activeKnob == "high" then
                        range:set_range(low, math.max(target, low), true)
                    end
                end

                Library._config._flags[o.flag] = {L = lowV, H = highV}
                range:set_range(lowV, highV, true)

                local function beginDrag(which)
                    Connections:disconnect("dsl_drag_" .. o.flag)
                    Connections:disconnect("dsl_end_" .. o.flag)
                    activeKnob = which
                    range:update_from_mouse()

                    Connections["dsl_drag_" .. o.flag] = Mouse.Move:Connect(function()
                        range:update_from_mouse()
                    end)

                    Connections["dsl_end_" .. o.flag] = UserInputService.InputEnded:Connect(function(input)
                        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
                            return
                        end

                        Connections:disconnect("dsl_drag_" .. o.flag)
                        Connections:disconnect("dsl_end_" .. o.flag)
                        activeKnob = nil

                        if not o.ignoresaved then
                            saveConfig()
                        end
                    end)
                end

                knobL.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        beginDrag("low")
                    end
                end)

                knobR.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        beginDrag("high")
                    end
                end)

                drag.InputBegan:Connect(function(input)
                    if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
                        return
                    end

                    beginDrag(range:pick_which(input.Position.X))
                end)

                return range
            end

            ----------------------------------------------------
            -- dropdown (single / multi / search / keybind options)
            ----------------------------------------------------
            function module:create_dropdown(o)
                o.callback = o.callback or function() end
                o.options = o.options or {}
                o.maximum_options = o.maximum_options or #o.options

                if not o.Order then
                    controlIndex = controlIndex + 1
                end

                local dropdown = {_state = false, _size = 0}
                local notifyEnabled = false
                local ready = false
                local searchHeight = o.search and 26 or 0

                if not o.Order then
                    if self._size == 0 then
                        self._size = 11
                    end

                    self._size = self._size + 45
                    refreshSize()
                end

                if not Library._config._flags[o.flag] then
                    Library._config._flags[o.flag] = {}
                end

                local selected = {}

                local button = new("TextButton")
                button.Text = ""
                button.AutoButtonColor = false
                button.BackgroundTransparency = 1
                button.Name = "Dropdown"
                button.Size = UDim2.new(0, 207, 0, 39)
                button.BorderSizePixel = 0
                button.Parent = optionsFrame
                button.LayoutOrder = o.Order and o.OrderValue or controlIndex

                local title = new("TextLabel")
                title.FontFace = gotham(Enum.FontWeight.SemiBold)
                title.TextSize = 11
                title.TextColor3 = Colors.Text
                title.TextTransparency = 0.16
                title.Text = o.title
                title.Size = UDim2.new(0, 207, 0, 13)
                title.BackgroundTransparency = 1
                title.TextXAlignment = Enum.TextXAlignment.Left
                title.Parent = button

                if o.notify then
                    local notifyKey = o.flag .. "_dd_notify"

                    if not Library._config._library then
                        Library._config._library = {}
                    end

                    notifyEnabled = Library._config._library[notifyKey] == true

                    local bell = new("ImageButton")
                    bell.Name = "DDBell"
                    bell.Size = UDim2.new(0, 14, 0, 14)
                    bell.AnchorPoint = Vector2.new(1, 0.5)
                    bell.Position = UDim2.new(1, 0, 0.5, 0)
                    bell.BackgroundTransparency = 1
                    bell.Image = resolveIcon("bell")
                    bell.ImageColor3 = notifyEnabled and Colors.Accent or Colors.SubText
                    bell.ImageTransparency = notifyEnabled and 0.05 or 0.48
                    bell.BorderSizePixel = 0
                    bell.ZIndex = 6
                    bell.Parent = title

                    bell.MouseButton1Click:Connect(function()
                        notifyEnabled = not notifyEnabled
                        Library._config._library[notifyKey] = notifyEnabled
                        saveConfig()

                        tween(bell, quintOut(0.3), {
                            ImageColor3 = notifyEnabled and Colors.Accent or Colors.SubText,
                            ImageTransparency = notifyEnabled and 0.05 or 0.48,
                        })
                    end)
                end

                local box = new("Frame")
                box.ClipsDescendants = true
                box.AnchorPoint = Vector2.new(0.5, 0)
                box.BackgroundTransparency = 0.9
                box.Position = UDim2.new(0.5, 0, 1.2, 0)
                box.Name = "Box"
                box.Size = UDim2.new(0, 207, 0, 22)
                box.BorderSizePixel = 0
                box.BackgroundColor3 = Colors.Accent
                box.Parent = title

                local boxCorner = new("UICorner")
                boxCorner.CornerRadius = UDim.new(0, 6)
                boxCorner.Parent = box

                local boxStroke = new("UIStroke")
                boxStroke.Color = Colors.StrokeHot
                boxStroke.Transparency = 0.42
                boxStroke.Parent = box

                local boxLayout = new("UIListLayout")
                boxLayout.SortOrder = Enum.SortOrder.LayoutOrder
                boxLayout.Parent = box

                local boxHeader = new("Frame")
                boxHeader.AnchorPoint = Vector2.new(0.5, 0)
                boxHeader.BackgroundTransparency = 1
                boxHeader.Position = UDim2.new(0.5, 0, 0, 0)
                boxHeader.Size = UDim2.new(0, 207, 0, 22)
                boxHeader.BorderSizePixel = 0
                boxHeader.LayoutOrder = 1
                boxHeader.Parent = box

                local currentOption = new("TextLabel")
                currentOption.FontFace = gotham(Enum.FontWeight.SemiBold)
                currentOption.TextColor3 = Colors.Text
                currentOption.TextTransparency = 0.1
                currentOption.Name = "CurrentOption"
                currentOption.Size = UDim2.new(0, 161, 0, 13)
                currentOption.AnchorPoint = Vector2.new(0, 0.5)
                currentOption.Position = UDim2.new(0.05, 0, 0.5, 0)
                currentOption.BackgroundTransparency = 1
                currentOption.TextXAlignment = Enum.TextXAlignment.Left
                currentOption.TextSize = 10
                currentOption.Parent = boxHeader

                local currentGradient = new("UIGradient")
                currentGradient.Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(0.704, 0),
                    NumberSequenceKeypoint.new(0.872, 0.36),
                    NumberSequenceKeypoint.new(1, 1),
                })
                currentGradient.Parent = currentOption

                local arrow = new("TextLabel")
                arrow.Text = "⇅"
                arrow.FontFace = gotham(Enum.FontWeight.SemiBold)
                arrow.TextSize = 10
                arrow.TextColor3 = Colors.Accent
                arrow.BackgroundTransparency = 1
                arrow.Size = UDim2.new(0, 10, 0, 10)
                arrow.Position = UDim2.new(0.91, 0, 0.5, 0)
                arrow.AnchorPoint = Vector2.new(0, 0.5)
                arrow.Parent = boxHeader

                local searchBoxInput

                if o.search then
                    local searchRow = new("Frame")
                    searchRow.Size = UDim2.new(0, 207, 0, searchHeight)
                    searchRow.BackgroundColor3 = Colors.CardDeep
                    searchRow.BackgroundTransparency = 0.25
                    searchRow.BorderSizePixel = 0
                    searchRow.LayoutOrder = 2
                    searchRow.Parent = box

                    local searchLine = new("Frame")
                    searchLine.Size = UDim2.new(1, 0, 0, 1)
                    searchLine.Position = UDim2.new(0, 0, 0, 0)
                    searchLine.BackgroundColor3 = Colors.StrokeHot
                    searchLine.BackgroundTransparency = 0.5
                    searchLine.BorderSizePixel = 0
                    searchLine.Parent = searchRow

                    local searchRowIcon = new("ImageLabel")
                    searchRowIcon.Size = UDim2.new(0, 10, 0, 10)
                    searchRowIcon.Position = UDim2.new(0, 7, 0.5, 0)
                    searchRowIcon.AnchorPoint = Vector2.new(0, 0.5)
                    searchRowIcon.BackgroundTransparency = 1
                    searchRowIcon.Image = resolveIcon("search")
                    searchRowIcon.ImageColor3 = Colors.SubText
                    searchRowIcon.ImageTransparency = 0.25
                    searchRowIcon.Parent = searchRow

                    searchBoxInput = new("TextBox")
                    searchBoxInput.Size = UDim2.new(1, -24, 1, -2)
                    searchBoxInput.Position = UDim2.new(0, 21, 0, 1)
                    searchBoxInput.BackgroundTransparency = 1
                    searchBoxInput.TextColor3 = Colors.Text
                    searchBoxInput.PlaceholderColor3 = Colors.SubText
                    searchBoxInput.PlaceholderText = "Search..."
                    searchBoxInput.Text = ""
                    searchBoxInput.FontFace = gotham(Enum.FontWeight.Regular)
                    searchBoxInput.TextSize = 10
                    searchBoxInput.TextXAlignment = Enum.TextXAlignment.Left
                    searchBoxInput.ClearTextOnFocus = false
                    searchBoxInput.AutomaticSize = Enum.AutomaticSize.None
                    searchBoxInput.Parent = searchRow
                end

                local optionsScroll = new("ScrollingFrame")
                optionsScroll.Active = true
                optionsScroll.ScrollBarImageTransparency = 0.35
                optionsScroll.ScrollBarImageColor3 = Colors.SubText
                optionsScroll.AutomaticCanvasSize = Enum.AutomaticSize.XY
                optionsScroll.ScrollBarThickness = 3
                optionsScroll.Name = "Options"
                optionsScroll.Size = UDim2.new(0, 207, 0, 0)
                optionsScroll.BackgroundTransparency = 1
                optionsScroll.Position = UDim2.new(0, 0, 1, 0)
                optionsScroll.BorderSizePixel = 0
                optionsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
                optionsScroll.LayoutOrder = o.search and 3 or 2
                optionsScroll.Parent = box

                local optionsScrollLayout = new("UIListLayout")
                optionsScrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
                optionsScrollLayout.Parent = optionsScroll

                local optionsScrollPadding = new("UIPadding")
                optionsScrollPadding.PaddingTop = UDim.new(0, -1)
                optionsScrollPadding.PaddingLeft = UDim.new(0, 8)
                optionsScrollPadding.Parent = optionsScroll

                local function optionButtonOf(item)
                    if item:IsA("TextButton") then
                        return item
                    end
                    return item:FindFirstChild("OptionBtn")
                end

                if searchBoxInput then
                    searchBoxInput:GetPropertyChangedSignal("Text"):Connect(function()
                        local query = searchBoxInput.Text:lower()

                        for _, item in ipairs(optionsScroll:GetChildren()) do
                            if item.Name == "Option" then
                                local btn = optionButtonOf(item)

                                if btn then
                                    local visible = query == ""

                                    if query ~= "" then
                                        visible = btn.Text:lower():find(query, 1, true) ~= nil
                                    end

                                    item.Visible = visible
                                end
                            end
                        end
                    end)
                end

                local function refreshHighlights()
                    if o.multi_dropdown then
                        if #selected == 0 then
                            currentOption.Text = "None"
                        else
                            currentOption.Text = table.concat(selected, ", ")
                        end

                        for _, item in ipairs(optionsScroll:GetChildren()) do
                            if item.Name == "Option" then
                                local btn = optionButtonOf(item)

                                if btn then
                                    local isOn = table.find(selected, btn.Text)
                                    btn.TextTransparency = isOn and 0.1 or 0.6
                                    btn.TextColor3 = isOn and Colors.AccentSoft or Colors.Text
                                end
                            end
                        end

                        Library._config._flags[o.flag] = {table.unpack(selected)}
                    else
                        for _, item in ipairs(optionsScroll:GetChildren()) do
                            if item.Name == "Option" then
                                local btn = optionButtonOf(item)

                                if btn then
                                    local isOn = btn.Text == currentOption.Text
                                    btn.TextTransparency = isOn and 0.1 or 0.6
                                    btn.TextColor3 = isOn and Colors.AccentSoft or Colors.Text
                                end
                            end
                        end
                    end
                end

                function dropdown:update(option)
                    if o.multi_dropdown then
                        local name = typeof(option) ~= "string" and option.Name or option
                        local at = table.find(selected, name)

                        if at then
                            table.remove(selected, at)
                        else
                            table.insert(selected, name)
                        end

                        refreshHighlights()
                        saveConfig()
                        o.callback({table.unpack(selected)})

                        if notifyEnabled and ready then
                            Library.SendNotification({
                                title = o.title or "Dropdown",
                                text = 0 < #selected and table.concat(selected, ", ") or "None",
                                icon = "check",
                                iconColor = Colors.Accent,
                                duration = 2.5,
                            })
                        end
                    else
                        currentOption.Text = typeof(option) == "string" and option or option.Name
                        refreshHighlights()
                        Library._config._flags[o.flag] = option
                        saveConfig()
                        o.callback(option)

                        if notifyEnabled and ready then
                            Library.SendNotification({
                                title = o.title or "Dropdown",
                                text = typeof(option) == "string" and option or option.Name,
                                icon = "check",
                                iconColor = Colors.Accent,
                                duration = 2.5,
                            })
                        end
                    end
                end

                local openExtra = 0

                function dropdown:unfold_settings()
                    self._state = not self._state
                    local extra = self._size + searchHeight

                    if self._state then
                        module._multiplier = module._multiplier + extra
                        openExtra = extra
                    else
                        module._multiplier = module._multiplier - extra
                        openExtra = 0

                        if searchBoxInput then
                            searchBoxInput:ReleaseFocus()
                            searchBoxInput.Text = ""
                        end
                    end

                    tween(frame, quintOut(0.5), {
                        Size = UDim2.new(1, -8, 0, 93 + module._size + module._multiplier + 16),
                    })

                    tween(frame.Options, quintOut(0.5), {
                        Size = UDim2.new(1, -8, 0, module._size + module._multiplier),
                    })

                    tween(button, quintOut(0.5), {
                        Size = UDim2.fromOffset(207, self._state and 39 + extra or 39),
                    })

                    tween(box, quintOut(0.5), {
                        Size = UDim2.fromOffset(207, self._state and 22 + extra or 22),
                    })

                    tween(arrow, quintOut(0.5), {Rotation = self._state and 180 or 0})
                end

                local function addOption(option, index)
                    local name = typeof(option) == "string" and option or option.Name
                    local bindKey = o.flag .. "_" .. name

                    if o.keybind then
                        local row = new("Frame")
                        row.Size = UDim2.new(0, 186, 0, 16)
                        row.BackgroundTransparency = 1
                        row.Name = "Option"
                        row.BorderSizePixel = 0
                        row.Parent = optionsScroll

                        local optionBtn = new("TextButton")
                        optionBtn.FontFace = gotham(Enum.FontWeight.SemiBold)
                        optionBtn.Active = false
                        optionBtn.TextTransparency = 0.6
                        optionBtn.TextSize = 10
                        optionBtn.Size = UDim2.new(1, -44, 1, 0)
                        optionBtn.Position = UDim2.new(0, 0, 0, 0)
                        optionBtn.TextColor3 = Colors.Text
                        optionBtn.Text = name
                        optionBtn.AutoButtonColor = false
                        optionBtn.Name = "OptionBtn"
                        optionBtn.BackgroundTransparency = 1
                        optionBtn.TextXAlignment = Enum.TextXAlignment.Left
                        optionBtn.Selectable = false
                        optionBtn.BorderSizePixel = 0
                        optionBtn.Parent = row

                        local optionGradient = new("UIGradient")
                        optionGradient.Transparency = NumberSequence.new({
                            NumberSequenceKeypoint.new(0, 0),
                            NumberSequenceKeypoint.new(0.704, 0),
                            NumberSequenceKeypoint.new(0.872, 0.36),
                            NumberSequenceKeypoint.new(1, 1),
                        })
                        optionGradient.Parent = optionBtn

                        local savedBind = Library._config._keybinds[bindKey]
                        local bindText = savedBind and stripKeyCode(savedBind) or "..."

                        local bindBtn = new("TextButton")
                        bindBtn.AnchorPoint = Vector2.new(1, 0.5)
                        bindBtn.Position = UDim2.new(1, 0, 0.5, 0)
                        bindBtn.BackgroundColor3 = Colors.Accent
                        bindBtn.BackgroundTransparency = 0.6
                        bindBtn.TextColor3 = Colors.AccentSoft
                        bindBtn.TextSize = 9
                        bindBtn.FontFace = gotham(Enum.FontWeight.SemiBold)
                        bindBtn.Text = bindText
                        bindBtn.BorderSizePixel = 0
                        bindBtn.AutoButtonColor = false
                        bindBtn.Parent = row

                        local bindCorner = new("UICorner")
                        bindCorner.CornerRadius = UDim.new(0, 3)
                        bindCorner.Parent = bindBtn

                        local function resizeBind(text)
                            if text == "..." or text == "?" then
                                bindBtn.Size = UDim2.fromOffset(22, 14)
                                return
                            end

                            local b = getTextBounds(text, gotham(Enum.FontWeight.SemiBold), 9)
                            bindBtn.Size = UDim2.fromOffset(math.max(22, b.X + 8), 14)
                        end

                        resizeBind(bindText)

                        if savedBind then
                            Connections["dd_kb_" .. bindKey] = UserInputService.InputBegan:Connect(function(input, processed)
                                if processed then return end
                                if tostring(input.KeyCode) ~= Library._config._keybinds[bindKey] then return end
                                dropdown:update(option)
                            end)
                        end

                        bindBtn.InputBegan:Connect(function(input)
                            if input.UserInputType ~= Enum.UserInputType.MouseButton3 then return end
                            if Library._choosing_keybind then return end

                            Library._choosing_keybind = true
                            bindBtn.Text = "?"
                            resizeBind("?")
                            local listener

                            listener = UserInputService.InputBegan:Connect(function(keyInput, processed)
                                if processed then return end
                                if keyInput.UserInputType ~= Enum.UserInputType.Keyboard then return end
                                if keyInput.KeyCode == Enum.KeyCode.Unknown then return end

                                listener:Disconnect()

                                if keyInput.KeyCode == Enum.KeyCode.Backspace then
                                    Library._config._keybinds[bindKey] = nil
                                    saveConfig()
                                    bindBtn.Text = "..."
                                    resizeBind("...")
                                    Connections:disconnect("dd_kb_" .. bindKey)
                                else
                                    Library._config._keybinds[bindKey] = tostring(keyInput.KeyCode)
                                    saveConfig()
                                    bindBtn.Text = keyInput.KeyCode.Name
                                    resizeBind(keyInput.KeyCode.Name)
                                    Connections:disconnect("dd_kb_" .. bindKey)

                                    Connections["dd_kb_" .. bindKey] = UserInputService.InputBegan:Connect(function(i2, p2)
                                        if p2 then return end
                                        if tostring(i2.KeyCode) ~= Library._config._keybinds[bindKey] then return end
                                        dropdown:update(option)
                                    end)
                                end

                                Library._choosing_keybind = false
                            end)
                        end)

                        optionBtn.MouseButton1Click:Connect(function()
                            dropdown:update(option)
                        end)

                        if index <= o.maximum_options then
                            dropdown._size = dropdown._size + 16
                            optionsScroll.Size = UDim2.fromOffset(207, dropdown._size)
                        end
                    else
                        local optionBtn = new("TextButton")
                        optionBtn.FontFace = gotham(Enum.FontWeight.SemiBold)
                        optionBtn.Active = false
                        optionBtn.TextTransparency = 0.6
                        optionBtn.TextSize = 10
                        optionBtn.Size = UDim2.new(0, 186, 0, 16)
                        optionBtn.TextColor3 = Colors.Text
                        optionBtn.Text = name
                        optionBtn.AutoButtonColor = false
                        optionBtn.Name = "Option"
                        optionBtn.BackgroundTransparency = 1
                        optionBtn.TextXAlignment = Enum.TextXAlignment.Left
                        optionBtn.Selectable = false
                        optionBtn.BorderSizePixel = 0
                        optionBtn.Parent = optionsScroll

                        local optionGradient = new("UIGradient")
                        optionGradient.Transparency = NumberSequence.new({
                            NumberSequenceKeypoint.new(0, 0),
                            NumberSequenceKeypoint.new(0.704, 0),
                            NumberSequenceKeypoint.new(0.872, 0.36),
                            NumberSequenceKeypoint.new(1, 1),
                        })
                        optionGradient.Parent = optionBtn

                        optionBtn.MouseButton1Click:Connect(function()
                            dropdown:update(option)
                        end)

                        if index <= o.maximum_options then
                            dropdown._size = dropdown._size + 16
                            optionsScroll.Size = UDim2.fromOffset(207, dropdown._size)
                        end
                    end
                end

                if #o.options > 0 then
                    dropdown._size = 3

                    for index, option in ipairs(o.options) do
                        addOption(option, index)
                    end
                end

                function dropdown:set_options(newOptions)
                    if self._state then
                        local extra = self._size + searchHeight
                        self._state = false
                        module._multiplier = module._multiplier - extra
                        openExtra = 0
                        button.Size = UDim2.fromOffset(207, 39)
                        box.Size = UDim2.fromOffset(207, 22)
                        arrow.Rotation = 0

                        if searchBoxInput then
                            searchBoxInput:ReleaseFocus()
                            searchBoxInput.Text = ""
                        end
                    end

                    for _, item in ipairs(optionsScroll:GetChildren()) do
                        if item.Name == "Option" then
                            item:Destroy()
                        end
                    end

                    local previousText = currentOption.Text
                    local previousSelected = {}

                    if o.multi_dropdown then
                        for _, name in ipairs(selected) do
                            previousSelected[name] = true
                        end
                    end

                    selected = {}
                    self._size = #newOptions > 0 and 3 or 0
                    o.options = newOptions
                    o.maximum_options = #newOptions

                    for index, option in ipairs(newOptions) do
                        addOption(option, index)
                    end

                    if o.multi_dropdown then
                        local kept = {}

                        for _, option in ipairs(newOptions) do
                            local name = typeof(option) == "string" and option or option.Name

                            if previousSelected[name] then
                                table.insert(kept, name)
                            end
                        end

                        selected = kept

                        if #selected == 0 then
                            currentOption.Text = "None"
                            Library._config._flags[o.flag] = {}
                        else
                            currentOption.Text = table.concat(selected, ", ")
                            Library._config._flags[o.flag] = {table.unpack(selected)}
                        end

                        refreshHighlights()
                    else
                        local found = false

                        for _, option in ipairs(newOptions) do
                            local name = typeof(option) == "string" and option or option.Name

                            if name == previousText then
                                currentOption.Text = name
                                Library._config._flags[o.flag] = option
                                found = true
                                break
                            end
                        end

                        if not found then
                            if newOptions[1] then
                                currentOption.Text = typeof(newOptions[1]) == "string" and newOptions[1] or newOptions[1].Name
                                Library._config._flags[o.flag] = newOptions[1]
                            else
                                currentOption.Text = "None"
                                Library._config._flags[o.flag] = "None"
                            end
                        end

                        refreshHighlights()
                    end

                    saveConfig()
                    optionsScroll.Size = UDim2.fromOffset(207, self._size)

                    if module._state then
                        tween(frame, quintOut(0.4), {
                            Size = UDim2.new(1, -8, 0, 93 + module._size + module._multiplier + 16),
                        })

                        tween(frame.Options, quintOut(0.4), {
                            Size = UDim2.new(1, -8, 0, module._size + module._multiplier),
                        })
                    end
                end

                function dropdown:New(newOpts)
                    button:Destroy()
                    newOpts.OrderValue = button.LayoutOrder
                    module._multiplier = module._multiplier - openExtra
                    return module:create_dropdown(newOpts)
                end

                if o.multi_dropdown then
                    local savedList = Library._config._flags[o.flag]

                    if typeof(savedList) == "table" and #savedList > 0 then
                        for _, item in ipairs(savedList) do
                            local name = typeof(item) ~= "string" and item.Name or item

                            if not table.find(selected, name) then
                                table.insert(selected, name)
                            end
                        end

                        refreshHighlights()
                        o.callback({table.unpack(selected)})
                    else
                        currentOption.Text = "None"
                    end
                elseif Library:flag_type(o.flag, "string") then
                    dropdown:update(Library._config._flags[o.flag])
                elseif o.options[1] then
                    currentOption.Text = typeof(o.options[1]) == "string" and o.options[1] or o.options[1].Name
                    refreshHighlights()
                    Library._config._flags[o.flag] = o.options[1]
                    saveConfig()
                    o.callback(o.options[1])
                end

                ready = true

                button.MouseButton1Click:Connect(function()
                    dropdown:unfold_settings()
                end)

                return dropdown
            end

            ----------------------------------------------------
            -- checkbox (คลิกกลางเมาส์ = ตั้งปุ่มลัด)
            ----------------------------------------------------
            function module:create_checkbox(o)
                controlIndex = controlIndex + 1
                o.callback = o.callback or function() end
                o.flag = o.flag or o.title or "checkbox"

                local checkbox = {_state = false}

                if self._size == 0 then
                    self._size = 11
                end

                self._size = self._size + 21
                refreshSize()

                local row = new("TextButton")
                row.Text = ""
                row.AutoButtonColor = false
                row.BackgroundTransparency = 1
                row.Name = "Checkbox"
                row.Size = UDim2.new(0, 207, 0, 15)
                row.BorderSizePixel = 0
                row.Parent = optionsFrame
                row.LayoutOrder = controlIndex

                local label = new("TextLabel")
                label.FontFace = gotham(Enum.FontWeight.SemiBold)
                label.TextSize = 11
                label.TextColor3 = Colors.Text
                label.TextTransparency = 0.16
                label.Text = o.title or ""
                label.Size = UDim2.new(0, 142, 0, 13)
                label.AnchorPoint = Vector2.new(0, 0.5)
                label.Position = UDim2.new(0, 0, 0.5, 0)
                label.BackgroundTransparency = 1
                label.TextXAlignment = Enum.TextXAlignment.Left
                label.Parent = row

                local keyChip = new("Frame")
                keyChip.Size = UDim2.fromOffset(14, 14)
                keyChip.Position = UDim2.new(1, -20, 0.5, 0)
                keyChip.AnchorPoint = Vector2.new(1, 0.5)
                keyChip.BackgroundColor3 = Colors.Accent
                keyChip.BackgroundTransparency = 0.6
                keyChip.BorderSizePixel = 0
                keyChip.Parent = row

                local keyChipCorner = new("UICorner")
                keyChipCorner.CornerRadius = UDim.new(0, 4)
                keyChipCorner.Parent = keyChip

                local keyChipLabel = new("TextLabel")
                keyChipLabel.Size = UDim2.new(1, 0, 1, 0)
                keyChipLabel.BackgroundTransparency = 1
                keyChipLabel.TextColor3 = Colors.AccentSoft
                keyChipLabel.TextSize = 10
                keyChipLabel.Font = Enum.Font.SourceSans
                keyChipLabel.Text = Library._config._keybinds[o.flag] and stripKeyCode(Library._config._keybinds[o.flag]) or "..."
                keyChipLabel.Parent = keyChip

                local function resizeChip(text)
                    if text == "..." or text == "?" then
                        keyChip.Size = UDim2.fromOffset(14, 14)
                        return
                    end

                    local b = getTextBounds(text, Font.fromEnum(Enum.Font.SourceSans), 10)
                    keyChip.Size = UDim2.fromOffset(math.max(14, b.X + 6), 14)
                end

                resizeChip(keyChipLabel.Text)

                local box = new("Frame")
                box.AnchorPoint = Vector2.new(1, 0.5)
                box.BackgroundTransparency = 0.86
                box.Position = UDim2.new(1, 0, 0.5, 0)
                box.Name = "Box"
                box.Size = UDim2.new(0, 15, 0, 15)
                box.BorderSizePixel = 0
                box.BackgroundColor3 = Colors.Accent
                box.Parent = row

                local boxCorner = new("UICorner")
                boxCorner.CornerRadius = UDim.new(0, 4)
                boxCorner.Parent = box

                local boxStroke = new("UIStroke")
                boxStroke.Color = Colors.StrokeHot
                boxStroke.Transparency = 0.3
                boxStroke.Parent = box

                local boxFill = new("Frame")
                boxFill.AnchorPoint = Vector2.new(0.5, 0.5)
                boxFill.BackgroundTransparency = 0.08
                boxFill.Position = UDim2.new(0.5, 0, 0.5, 0)
                boxFill.Name = "Fill"
                boxFill.Size = UDim2.fromOffset(0, 0)
                boxFill.BorderSizePixel = 0
                boxFill.BackgroundColor3 = Colors.Accent
                boxFill.Parent = box

                local boxFillCorner = new("UICorner")
                boxFillCorner.CornerRadius = UDim.new(0, 3)
                boxFillCorner.Parent = boxFill

                function checkbox:change_state(state)
                    self._state = state
                    tween(box, quintOut(0.45), {BackgroundTransparency = state and 0.62 or 0.86})
                    tween(boxFill, quintOut(0.45), {Size = state and UDim2.fromOffset(9, 9) or UDim2.fromOffset(0, 0)})
                    Library._config._flags[o.flag] = self._state
                    saveConfig()
                    o.callback(self._state)
                end

                if Library:flag_type(o.flag, "boolean") then
                    checkbox:change_state(Library._config._flags[o.flag])
                end

                row.MouseButton1Click:Connect(function()
                    checkbox:change_state(not checkbox._state)
                end)

                row.InputBegan:Connect(function(input, processed)
                    if processed or input.UserInputType ~= Enum.UserInputType.MouseButton3 or Library._choosing_keybind then
                        return
                    end

                    Library._choosing_keybind = true
                    local listener

                    listener = UserInputService.InputBegan:Connect(function(keyInput, p2)
                        if p2 or keyInput.UserInputType ~= Enum.UserInputType.Keyboard or keyInput.KeyCode == Enum.KeyCode.Unknown then
                            return
                        end

                        listener:Disconnect()

                        if keyInput.KeyCode == Enum.KeyCode.Backspace then
                            Library._config._keybinds[o.flag] = nil
                            saveConfig()
                            keyChipLabel.Text = "..."
                            resizeChip("...")
                            Connections:disconnect(o.flag .. "_keybind")
                        else
                            Library._config._keybinds[o.flag] = tostring(keyInput.KeyCode)
                            saveConfig()
                            Connections:disconnect(o.flag .. "_keybind")

                            Connections[o.flag .. "_keybind"] = UserInputService.InputBegan:Connect(function(i2, p3)
                                if p3 then return end

                                if tostring(i2.KeyCode) == Library._config._keybinds[o.flag] then
                                    checkbox:change_state(not checkbox._state)
                                end
                            end)

                            keyChipLabel.Text = stripKeyCode(Library._config._keybinds[o.flag])
                            resizeChip(keyChipLabel.Text)
                        end

                        Library._choosing_keybind = false
                    end)
                end)

                Connections[o.flag .. "_keypress"] = UserInputService.InputBegan:Connect(function(input, processed)
                    if processed or input.UserInputType ~= Enum.UserInputType.Keyboard then return end

                    local bound = Library._config._keybinds[o.flag]

                    if bound and tostring(input.KeyCode) == bound then
                        checkbox:change_state(not checkbox._state)
                    end
                end)

                return checkbox
            end

            ----------------------------------------------------
            -- divider
            ----------------------------------------------------
            function module:create_divider(o)
                controlIndex = controlIndex + 1

                if self._size == 0 then
                    self._size = 11
                end

                self._size = self._size + 27
                refreshSize()

                local row = new("Frame")
                row.Size = UDim2.new(0, 207, 0, 20)
                row.BackgroundTransparency = 1
                row.Name = "DividerRow"
                row.Parent = optionsFrame
                row.LayoutOrder = controlIndex

                if o and o.showtopic then
                    local topic = new("TextLabel")
                    topic.FontFace = gotham(Enum.FontWeight.SemiBold)
                    topic.TextColor3 = Color3.fromRGB(235, 235, 245)
                    topic.TextTransparency = 0.2
                    topic.Text = o.title
                    topic.Size = UDim2.new(0, 153, 0, 13)
                    topic.Position = UDim2.new(0.5, 0, 0.501, 0)
                    topic.BackgroundTransparency = 1
                    topic.TextXAlignment = Enum.TextXAlignment.Center
                    topic.AnchorPoint = Vector2.new(0.5, 0.5)
                    topic.TextSize = 11
                    topic.ZIndex = 3
                    topic.TextStrokeTransparency = 0
                    topic.Parent = row
                end

                local drawLine = (o == nil) or (not o.disableline)

                if drawLine then
                    local line = new("Frame")
                    line.Size = UDim2.new(1, 0, 0, 1)
                    line.BackgroundColor3 = Color3.fromRGB(235, 235, 245)
                    line.BorderSizePixel = 0
                    line.ZIndex = 2
                    line.BackgroundTransparency = 0.55
                    line.Position = UDim2.new(0, 0, 0.5, -0.5)
                    line.Parent = row

                    local lineCorner = new("UICorner")
                    lineCorner.CornerRadius = UDim.new(0, 2)
                    lineCorner.Parent = line

                    local lineGradient = new("UIGradient")
                    lineGradient.Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 1),
                        NumberSequenceKeypoint.new(0.5, 0),
                        NumberSequenceKeypoint.new(1, 1),
                    })
                    lineGradient.Parent = line
                end

                return true
            end



            ----------------------------------------------------
            -- textbox
            ----------------------------------------------------
            function module:create_textbox(o)
                controlIndex = controlIndex + 1
                o.callback = o.callback or function() end

                if self._size == 0 then
                    self._size = 11
                end

                self._size = self._size + 45
                refreshSize()

                local label = new("TextLabel")
                label.FontFace = gotham(Enum.FontWeight.SemiBold)
                label.TextColor3 = Colors.Text
                label.TextTransparency = 0.16
                label.Text = o.title or "Textbox"
                label.Size = UDim2.new(0, 207, 0, 13)
                label.BackgroundTransparency = 1
                label.TextXAlignment = Enum.TextXAlignment.Left
                label.TextSize = 10
                label.Parent = optionsFrame
                label.LayoutOrder = controlIndex

                local input = new("TextBox")
                input.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular)
                input.TextColor3 = Colors.Text
                input.PlaceholderText = o.placeholder or "Enter text..."
                input.PlaceholderColor3 = Colors.SubText
                input.Text = Library._config._flags[o.flag] or ""
                input.Name = "Textbox"
                input.Size = UDim2.new(0, 207, 0, 20)
                input.BorderSizePixel = 0
                input.TextSize = 11
                input.BackgroundColor3 = Color3.fromRGB(22, 22, 35)
                input.BackgroundTransparency = 0
                input.ClearTextOnFocus = false
                input.Parent = optionsFrame
                input.LayoutOrder = controlIndex

                local inputCorner = new("UICorner")
                inputCorner.CornerRadius = UDim.new(0, 5)
                inputCorner.Parent = input

                local inputStroke = new("UIStroke")
                inputStroke.Color = Colors.Accent
                inputStroke.Transparency = 0.55
                inputStroke.Parent = input

                local inputPadding = new("UIPadding")
                inputPadding.PaddingLeft = UDim.new(0, 7)
                inputPadding.Parent = input

                input.Focused:Connect(function()
                    tween(input:FindFirstChildOfClass("UIStroke"), TweenInfo.new(0.2), {Transparency = 0.1})
                end)

                input.FocusLost:Connect(function()
                    tween(input:FindFirstChildOfClass("UIStroke"), TweenInfo.new(0.2), {Transparency = 0.55})
                end)

                local textbox = {
                    _text = "",
                    update_text = function(s, text)
                        s._text = text
                        Library._config._flags[o.flag] = text
                        saveConfig()
                        o.callback(text)
                    end,
                }

                if Library:flag_type(o.flag, "string") then
                    textbox:update_text(Library._config._flags[o.flag])
                end

                input.FocusLost:Connect(function()
                    tween(input:FindFirstChildOfClass("UIStroke"), TweenInfo.new(0.2), {Transparency = 0.55})
                    textbox:update_text(input.Text)
                end)

                return textbox
            end

            ----------------------------------------------------
            -- paragraph
            ----------------------------------------------------
            function module:create_paragraph(o)
                controlIndex = controlIndex + 1

                if self._size == 0 then
                    self._size = 11
                end

                self._size = self._size + (o.customScale or 70)
                refreshSize()

                local card = new("Frame")
                card.BackgroundColor3 = Colors.CardDeep
                card.BackgroundTransparency = 0.15
                card.Size = UDim2.new(1, -16, 0, 30)
                card.BorderSizePixel = 0
                card.Name = "Paragraph"
                card.AutomaticSize = Enum.AutomaticSize.Y
                card.Parent = optionsFrame
                card.LayoutOrder = controlIndex

                local cardCorner = new("UICorner")
                cardCorner.CornerRadius = UDim.new(0, 6)
                cardCorner.Parent = card

                local cardStroke = new("UIStroke")
                cardStroke.Color = Colors.Stroke
                cardStroke.Transparency = 0.25
                cardStroke.Parent = card

                local heading = new("TextLabel")
                heading.FontFace = gotham(Enum.FontWeight.Bold)
                heading.TextColor3 = Colors.Text
                heading.TextTransparency = 0.08
                heading.Text = o.title or "Title"
                heading.Size = UDim2.new(1, -10, 0, 20)
                heading.Position = UDim2.new(0, 5, 0, 5)
                heading.BackgroundTransparency = 1
                heading.TextXAlignment = Enum.TextXAlignment.Left
                heading.TextSize = 12
                heading.AutomaticSize = Enum.AutomaticSize.XY
                heading.Parent = card

                local body = new("TextLabel")
                body.FontFace = gotham(Enum.FontWeight.Regular)
                body.TextColor3 = Colors.SubText

                if not o.rich then
                    body.Text = o.text or ""
                else
                    body.RichText = true
                    body.Text = o.richtext or ""
                end

                body.Size = UDim2.new(1, -10, 0, 20)
                body.Position = UDim2.new(0, 5, 0, 30)
                body.BackgroundTransparency = 1
                body.TextXAlignment = Enum.TextXAlignment.Left
                body.TextYAlignment = Enum.TextYAlignment.Top
                body.TextSize = 11
                body.TextWrapped = true
                body.AutomaticSize = Enum.AutomaticSize.XY
                body.Parent = card

                card.MouseEnter:Connect(function()
                    tween(card, quintOut(0.25), {
                        BackgroundColor3 = Color3.fromRGB(20, 20, 32),
                        BackgroundTransparency = 0.08,
                    })
                end)

                card.MouseLeave:Connect(function()
                    tween(card, quintOut(0.25), {
                        BackgroundColor3 = Colors.CardDeep,
                        BackgroundTransparency = 0.15,
                    })
                end)

                return {}
            end

            ----------------------------------------------------
            -- text
            ----------------------------------------------------
            function module:create_text(o)
                controlIndex = controlIndex + 1

                if self._size == 0 then
                    self._size = 11
                end

                self._size = self._size + (o.customScale or 50)
                refreshSize()

                local card = new("Frame")
                card.BackgroundColor3 = Colors.CardDeep
                card.BackgroundTransparency = 0.15
                card.Size = UDim2.new(0, 207, 0, o.CustomYSize or 20)
                card.BorderSizePixel = 0
                card.Name = "Text"
                card.AutomaticSize = Enum.AutomaticSize.Y
                card.Parent = optionsFrame
                card.LayoutOrder = controlIndex

                local cardCorner = new("UICorner")
                cardCorner.CornerRadius = UDim.new(0, 6)
                cardCorner.Parent = card

                local cardStroke = new("UIStroke")
                cardStroke.Color = Colors.Stroke
                cardStroke.Transparency = 0.25
                cardStroke.Parent = card

                local body = new("TextLabel")
                body.FontFace = gotham(Enum.FontWeight.Regular)
                body.TextColor3 = Colors.SubText

                if not o.rich then
                    body.Text = o.text or ""
                else
                    body.RichText = true
                    body.Text = o.richtext or ""
                end

                body.Size = UDim2.new(1, -10, 1, 0)
                body.Position = UDim2.new(0, 5, 0, 5)
                body.BackgroundTransparency = 1
                body.TextXAlignment = Enum.TextXAlignment.Left
                body.TextYAlignment = Enum.TextYAlignment.Top
                body.TextSize = 10
                body.TextWrapped = true
                body.AutomaticSize = Enum.AutomaticSize.XY
                body.Parent = card

                card.MouseEnter:Connect(function()
                    tween(card, quintOut(0.25), {
                        BackgroundColor3 = Color3.fromRGB(20, 20, 32),
                        BackgroundTransparency = 0.08,
                    })
                end)

                card.MouseLeave:Connect(function()
                    tween(card, quintOut(0.25), {
                        BackgroundColor3 = Colors.CardDeep,
                        BackgroundTransparency = 0.15,
                    })
                end)

                return {
                    Set = function(_, newOpts)
                        if not newOpts.rich then
                            body.Text = newOpts.text or ""
                        else
                            body.RichText = true
                            body.Text = newOpts.richtext or ""
                        end
                    end,
                }
            end

            ----------------------------------------------------
            -- feature (ปุ่ม + checkbox + keybind ในแถวเดียว)
            ----------------------------------------------------
            function module:create_feature(o)
                controlIndex = controlIndex + 1

                if self._size == 0 then
                    self._size = 11
                end

                self._size = self._size + 20
                refreshSize()

                local row = new("Frame")
                row.Size = UDim2.new(0, 207, 0, 16)
                row.BackgroundTransparency = 1
                row.Parent = optionsFrame
                row.LayoutOrder = controlIndex

                local rowLayout = new("UIListLayout")
                rowLayout.FillDirection = Enum.FillDirection.Horizontal
                rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
                rowLayout.Parent = row

                local nameButton = new("TextButton")
                nameButton.FontFace = gotham(Enum.FontWeight.SemiBold)
                nameButton.TextSize = 11
                nameButton.Size = UDim2.new(1, -50, 0, 16)
                nameButton.BackgroundColor3 = Colors.CardDeep
                nameButton.BackgroundTransparency = 0.38
                nameButton.TextColor3 = Colors.Text
                nameButton.Text = "  " .. (o.title or "Feature")
                nameButton.AutoButtonColor = false
                nameButton.TextXAlignment = Enum.TextXAlignment.Left
                nameButton.TextTransparency = 0.12
                nameButton.Parent = row

                local nameCorner = new("UICorner")
                nameCorner.CornerRadius = UDim.new(0, 4)
                nameCorner.Parent = nameButton

                local right = new("Frame")
                right.Size = UDim2.new(0, 45, 0, 16)
                right.BackgroundTransparency = 1
                right.Parent = row

                local rightLayout = new("UIListLayout")
                rightLayout.Padding = UDim.new(0.1, 0)
                rightLayout.FillDirection = Enum.FillDirection.Horizontal
                rightLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
                rightLayout.SortOrder = Enum.SortOrder.LayoutOrder
                rightLayout.Parent = right

                local bindLabel = new("TextLabel")
                bindLabel.FontFace = gotham(Enum.FontWeight.SemiBold)
                bindLabel.Size = UDim2.new(0, 15, 0, 15)
                bindLabel.BackgroundColor3 = Colors.Accent
                bindLabel.TextColor3 = Colors.AccentSoft
                bindLabel.TextSize = 11
                bindLabel.BackgroundTransparency = 0.62
                bindLabel.LayoutOrder = 2
                bindLabel.Parent = right

                local bindCorner = new("UICorner")
                bindCorner.CornerRadius = UDim.new(0, 3)
                bindCorner.Parent = bindLabel

                local bindStroke = new("UIStroke")
                bindStroke.Color = Colors.Accent
                bindStroke.Transparency = 0.4
                bindStroke.Thickness = 1
                bindStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                bindStroke.Parent = bindLabel

                local bindClick = new("TextButton")
                bindClick.Size = UDim2.new(1, 0, 1, 0)
                bindClick.BackgroundTransparency = 1
                bindClick.TextTransparency = 1
                bindClick.Parent = bindLabel

                if not Library._config._flags then
                    Library._config._flags = {}
                end

                if not Library._config._flags[o.flag] then
                    Library._config._flags[o.flag] = {checked = false, BIND = o.default or "Unknown"}
                end

                local checked = Library._config._flags[o.flag].checked
                bindLabel.Text = Library._config._flags[o.flag].BIND == "Unknown" and "..." or Library._config._flags[o.flag].BIND

                local trigger

                if not o.disablecheck then
                    local checkButton = new("TextButton")
                    checkButton.Size = UDim2.new(0, 15, 0, 15)
                    checkButton.BackgroundColor3 = checked and Colors.Accent or Colors.CardDeep
                    checkButton.BackgroundTransparency = checked and 0.32 or 0.5
                    checkButton.Text = ""
                    checkButton.LayoutOrder = 1
                    checkButton.Parent = right

                    local checkCorner = new("UICorner")
                    checkCorner.CornerRadius = UDim.new(0, 3)
                    checkCorner.Parent = checkButton

                    local checkStroke = new("UIStroke")
                    checkStroke.Color = Colors.Accent
                    checkStroke.Transparency = 0.35
                    checkStroke.Thickness = 1
                    checkStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                    checkStroke.Parent = checkButton

                    function trigger()
                        checked = not checked

                        tween(checkButton, TweenInfo.new(0.3), {
                            BackgroundColor3 = checked and Colors.Accent or Colors.CardDeep,
                            BackgroundTransparency = checked and 0.32 or 0.5,
                        })

                        Library._config._flags[o.flag].checked = checked
                        saveConfig()

                        if o.callback then
                            o.callback(checked)
                        end
                    end

                    checkButton.MouseButton1Click:Connect(trigger)
                else
                    function trigger()
                        if o.button_callback then
                            o.button_callback()
                        end
                    end
                end

                bindClick.MouseButton1Click:Connect(function()
                    bindLabel.Text = "..."
                    local listener

                    listener = UserInputService.InputBegan:Connect(function(input, processed)
                        if processed then return end

                        if input.UserInputType == Enum.UserInputType.Keyboard then
                            local keyName = input.KeyCode.Name
                            Library._config._flags[o.flag].BIND = keyName
                            bindLabel.Text = keyName ~= "Unknown" and keyName or "..."
                            saveConfig()
                            listener:Disconnect()
                        elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
                            Library._config._flags[o.flag].BIND = "Unknown"
                            bindLabel.Text = "..."
                            saveConfig()
                            listener:Disconnect()
                        end
                    end)

                    Connections["feat_keybind_input_" .. o.flag] = listener
                end)

                Connections["feat_keybind_press_" .. o.flag] = UserInputService.InputBegan:Connect(function(input, processed)
                    if processed or input.UserInputType ~= Enum.UserInputType.Keyboard then return end

                    if input.KeyCode.Name == Library._config._flags[o.flag].BIND then
                        trigger()
                    end
                end)

                nameButton.MouseButton1Click:Connect(function()
                    if o.button_callback then
                        o.button_callback()
                    end
                end)

                if not o.disablecheck and o.callback then
                    o.callback(checked)
                end

                return row
            end

            ----------------------------------------------------
            -- color picker
            ----------------------------------------------------
            function module:create_colorpicker(o)
                controlIndex = controlIndex + 1

                local picker = {_h = 0, _s = 1, _v = 1}
                local startColor = o.color or o.value

                if Library._config._flags[o.flag] then
                    local saved = Library._config._flags[o.flag]

                    if type(saved) == "table" and saved.H ~= nil then
                        picker._h = saved.H
                        picker._s = saved.S
                        picker._v = saved.V
                    end
                elseif typeof(startColor) == "Color3" then
                    local h, s, v = Color3.toHSV(startColor)
                    picker._h = h
                    picker._s = s
                    picker._v = v
                end

                if self._size == 0 then
                    self._size = 11
                end

                self._size = self._size + 32
                refreshSize()

                local row = new("TextButton")
                row.Size = UDim2.new(0, 207, 0, 20)
                row.BackgroundTransparency = 1
                row.Text = ""
                row.AutoButtonColor = false
                row.Parent = optionsFrame
                row.LayoutOrder = controlIndex

                local label = new("TextLabel")
                label.Text = o.title or "Color"
                label.FontFace = gotham(Enum.FontWeight.SemiBold)
                label.TextSize = 11
                label.TextColor3 = Colors.Text
                label.TextTransparency = 0.16
                label.BackgroundTransparency = 1
                label.Size = UDim2.new(0, 150, 1, 0)
                label.TextXAlignment = Enum.TextXAlignment.Left
                label.Parent = row

                local swatch = new("Frame")
                swatch.Size = UDim2.new(0, 44, 0, 14)
                swatch.AnchorPoint = Vector2.new(1, 0.5)
                swatch.Position = UDim2.new(1, 0, 0.5, 0)
                swatch.BorderSizePixel = 0
                swatch.BackgroundColor3 = Color3.fromHSV(picker._h, picker._s, picker._v)
                swatch.Parent = row

                local swatchCorner = new("UICorner")
                swatchCorner.CornerRadius = UDim.new(0, 5)
                swatchCorner.Parent = swatch

                local swatchStroke = new("UIStroke")
                swatchStroke.Color = Colors.StrokeHot
                swatchStroke.Transparency = 0.38
                swatchStroke.Parent = swatch

                local chevron = new("TextLabel")
                chevron.Text = "›"
                chevron.FontFace = gotham(Enum.FontWeight.Bold)
                chevron.TextSize = 14
                chevron.TextColor3 = Colors.Accent
                chevron.BackgroundTransparency = 1
                chevron.Size = UDim2.new(0, 12, 1, 0)
                chevron.AnchorPoint = Vector2.new(1, 0.5)
                chevron.Position = UDim2.new(1, -50, 0.5, 0)
                chevron.Rotation = 90
                chevron.Parent = row

                local panel = new("Frame")
                panel.Size = UDim2.new(0, 207, 0, 0)
                panel.BackgroundTransparency = 1
                panel.ClipsDescendants = true
                panel.BorderSizePixel = 0
                panel.Parent = optionsFrame
                panel.LayoutOrder = controlIndex

                local satVal = new("Frame")
                satVal.Size = UDim2.new(1, 0, 0, 62)
                satVal.Position = UDim2.new(0, 0, 0, 4)
                satVal.BorderSizePixel = 0
                satVal.BackgroundColor3 = Color3.fromHSV(picker._h, 1, 1)
                satVal.ClipsDescendants = true
                satVal.Parent = panel

                local satValCorner = new("UICorner")
                satValCorner.CornerRadius = UDim.new(0, 7)
                satValCorner.Parent = satVal

                local whiteLayer = new("Frame")
                whiteLayer.Size = UDim2.new(1, 0, 1, 0)
                whiteLayer.BackgroundColor3 = Color3.new(1, 1, 1)
                whiteLayer.BorderSizePixel = 0
                whiteLayer.ZIndex = 2
                whiteLayer.Parent = satVal

                local whiteGradient = new("UIGradient")
                whiteGradient.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
                whiteGradient.Parent = whiteLayer

                local blackLayer = new("Frame")
                blackLayer.Size = UDim2.new(1, 0, 1, 0)
                blackLayer.BackgroundColor3 = Color3.new(0, 0, 0)
                blackLayer.BorderSizePixel = 0
                blackLayer.ZIndex = 3
                blackLayer.Parent = satVal

                local blackGradient = new("UIGradient")
                blackGradient.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)})
                blackGradient.Rotation = 90
                blackGradient.Parent = blackLayer

                local svCursor = new("Frame")
                svCursor.Size = UDim2.new(0, 12, 0, 12)
                svCursor.AnchorPoint = Vector2.new(0.5, 0.5)
                svCursor.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                svCursor.BorderSizePixel = 0
                svCursor.ZIndex = 5
                svCursor.Visible = false
                svCursor.Position = UDim2.new(picker._s, 0, 1 - picker._v, 0)
                svCursor.Parent = satVal

                local svCursorCorner = new("UICorner")
                svCursorCorner.CornerRadius = UDim.new(1, 0)
                svCursorCorner.Parent = svCursor

                local svCursorDot = new("Frame")
                svCursorDot.Size = UDim2.new(0, 8, 0, 8)
                svCursorDot.AnchorPoint = Vector2.new(0.5, 0.5)
                svCursorDot.Position = UDim2.new(0.5, 0, 0.5, 0)
                svCursorDot.BackgroundColor3 = Color3.new(1, 1, 1)
                svCursorDot.BorderSizePixel = 0
                svCursorDot.ZIndex = 6
                svCursorDot.Parent = svCursor

                local svCursorDotCorner = new("UICorner")
                svCursorDotCorner.CornerRadius = UDim.new(1, 0)
                svCursorDotCorner.Parent = svCursorDot

                local hueBar = new("Frame")
                hueBar.Size = UDim2.new(1, 0, 0, 12)
                hueBar.Position = UDim2.new(0, 0, 0, 72)
                hueBar.BorderSizePixel = 0
                hueBar.BackgroundColor3 = Color3.new(1, 1, 1)
                hueBar.Parent = panel

                local hueBarCorner = new("UICorner")
                hueBarCorner.CornerRadius = UDim.new(0, 5)
                hueBarCorner.Parent = hueBar

                local hueGradient = new("UIGradient")
                hueGradient.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
                    ColorSequenceKeypoint.new(0.167, Color3.fromHSV(0.167, 1, 1)),
                    ColorSequenceKeypoint.new(0.333, Color3.fromHSV(0.333, 1, 1)),
                    ColorSequenceKeypoint.new(0.5, Color3.fromHSV(0.5, 1, 1)),
                    ColorSequenceKeypoint.new(0.667, Color3.fromHSV(0.667, 1, 1)),
                    ColorSequenceKeypoint.new(0.833, Color3.fromHSV(0.833, 1, 1)),
                    ColorSequenceKeypoint.new(1, Color3.fromHSV(0, 1, 1)),
                })
                hueGradient.Parent = hueBar

                local hueCursor = new("Frame")
                hueCursor.Size = UDim2.new(0, 6, 1, 4)
                hueCursor.AnchorPoint = Vector2.new(0.5, 0.5)
                hueCursor.Position = UDim2.new(picker._h, 0, 0.5, 0)
                hueCursor.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                hueCursor.BorderSizePixel = 0
                hueCursor.ZIndex = 4
                hueCursor.Visible = false
                hueCursor.Parent = hueBar

                local hueCursorCorner = new("UICorner")
                hueCursorCorner.CornerRadius = UDim.new(0, 3)
                hueCursorCorner.Parent = hueCursor

                local hueCursorInner = new("Frame")
                hueCursorInner.Size = UDim2.new(0, 4, 1, 0)
                hueCursorInner.AnchorPoint = Vector2.new(0.5, 0.5)
                hueCursorInner.Position = UDim2.new(0.5, 0, 0.5, 0)
                hueCursorInner.BackgroundColor3 = Color3.new(1, 1, 1)
                hueCursorInner.BorderSizePixel = 0
                hueCursorInner.ZIndex = 5
                hueCursorInner.Parent = hueCursor

                local hueCursorInnerCorner = new("UICorner")
                hueCursorInnerCorner.CornerRadius = UDim.new(0, 2)
                hueCursorInnerCorner.Parent = hueCursorInner

                local function currentColor()
                    return Color3.fromHSV(picker._h, picker._s, picker._v)
                end

                local function refreshVisuals()
                    swatch.BackgroundColor3 = currentColor()
                    satVal.BackgroundColor3 = Color3.fromHSV(picker._h, 1, 1)
                    svCursor.Position = UDim2.new(picker._s, 0, 1 - picker._v, 0)
                    hueCursor.Position = UDim2.new(picker._h, 0, 0.5, 0)
                end

                local function commit()
                    Library._config._flags[o.flag] = {H = picker._h, S = picker._s, V = picker._v}
                    saveConfig()

                    if o.callback then
                        o.callback(currentColor())
                    end
                end

                local draggingSV = false
                local draggingHue = false

                satVal.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then
                        draggingSV = true
                        Library._blocking_drag = true
                    end
                end)

                hueBar.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then
                        draggingHue = true
                        Library._blocking_drag = true
                    end
                end)

                Connections["cp_moved_" .. o.flag] = UserInputService.InputChanged:Connect(function(input)
                    if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end

                    if draggingSV then
                        picker._s = math.clamp((input.Position.X - satVal.AbsolutePosition.X) / satVal.AbsoluteSize.X, 0, 1)
                        picker._v = 1 - math.clamp((input.Position.Y - satVal.AbsolutePosition.Y) / satVal.AbsoluteSize.Y, 0, 1)
                        refreshVisuals()

                        if o.callback then
                            o.callback(Color3.fromHSV(picker._h, picker._s, picker._v))
                        end
                    end

                    if not draggingHue then return end

                    picker._h = math.clamp((input.Position.X - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 1)
                    refreshVisuals()

                    if o.callback then
                        o.callback(Color3.fromHSV(picker._h, picker._s, picker._v))
                    end
                end)

                Connections["cp_ended_" .. o.flag] = UserInputService.InputEnded:Connect(function(input)
                    if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end

                    if draggingSV or draggingHue then
                        draggingSV = false
                        draggingHue = false
                        Library._blocking_drag = false
                        commit()
                    end
                end)

                local open = false

                row.MouseButton1Click:Connect(function()
                    open = not open
                    svCursor.Visible = open
                    hueCursor.Visible = open
                    self._size = open and self._size + 90 or self._size - 90

                    tween(panel, quintOut(0.35), {Size = UDim2.new(0, 207, 0, open and 90 or 0)})
                    tween(chevron, TweenInfo.new(0.3), {Rotation = open and -90 or 90})

                    if module._state then
                        frame.Size = UDim2.new(1, -8, 0, 93 + self._size + self._multiplier + 16)
                    end

                    optionsFrame.Size = UDim2.new(1, -8, 0, self._size + self._multiplier)
                end)

                refreshVisuals()

                if o.callback then
                    o.callback(currentColor())
                end

                function picker:Set(color)
                    local h, s, v = Color3.toHSV(color)
                    self._h = h
                    self._s = s
                    self._v = v
                    refreshVisuals()
                    commit()
                end

                return picker
            end

            return module
        end

        tabObj._left = leftSection
        tabObj._right = rightSection
        tabObj._button = tabButton
        tabObj._label = tabLabel
        tabObj._icon = tabIcon
        tabObj._select = function()
            self:update_tabs(tabButton)
            self:update_sections(leftSection, rightSection)
        end
        return tabObj
    end

    ------------------------------------------------------------
    -- theme
    ------------------------------------------------------------
    local function applyModuleTheme()
        local c = Colors

        for _, entry in ipairs(Library._all_modules) do
            local frame = entry.frame
            frame.BackgroundColor3 = c.Card
            local stroke = frame:FindFirstChildOfClass("UIStroke")

            if stroke then
                if frame:GetAttribute("pinned") == true then
                    stroke.Color = c.Accent
                    stroke.Transparency = 0.55
                elseif frame:GetAttribute("expanded") == true then
                    stroke.Color = c.Accent
                    stroke.Transparency = 0.68
                else
                    stroke.Color = c.Stroke
                    stroke.Transparency = 0.32
                end
            end

            local header = frame:FindFirstChild("Header")

            if header then
                header.BackgroundColor3 = c.CardDeep
                local manager = entry.manager
                local accentBar = manager and manager._accent_bar

                if accentBar then
                    if manager._ab_tween then
                        manager._ab_tween:Cancel()
                        manager._ab_tween = nil
                    end

                    if frame:GetAttribute("expanded") == true then
                        accentBar.BackgroundColor3 = c.Accent
                        accentBar.BackgroundTransparency = 0.08
                    else
                        accentBar.BackgroundColor3 = c.AccentDim
                        accentBar.BackgroundTransparency = 0.45
                    end
                end

                local nameLabel = header:FindFirstChild("ModuleName")
                if nameLabel then
                    nameLabel.TextColor3 = c.Text
                end

                local descLabel = header:FindFirstChild("Description")
                if descLabel then
                    descLabel.TextColor3 = c.SubText
                end

                local headerIcon = header:FindFirstChild("Icon")
                if headerIcon and headerIcon:IsA("GuiObject") then
                    headerIcon.ImageColor3 = c.AccentSoft
                end

                local keybind = header:FindFirstChild("Keybind")
                if keybind then
                    keybind.BackgroundColor3 = c.Accent
                    local keybindText = keybind:FindFirstChildOfClass("TextLabel")

                    if keybindText then
                        keybindText.TextColor3 = c.AccentSoft
                    end

                    local keybindStroke = keybind:FindFirstChildOfClass("UIStroke")
                    if keybindStroke then
                        keybindStroke.Color = c.Accent
                    end
                end

                local bell = header:FindFirstChild("Bell")
                if bell and bell:IsA("GuiObject") then
                    local on = Library._config._library[entry.flag .. "_notify"] == true
                    bell.ImageColor3 = on and c.Accent or c.SubText
                    bell.ImageTransparency = on and 0.05 or 0.45
                end

                local pinBtn = header:FindFirstChild("PinBtn")
                if pinBtn and pinBtn:IsA("GuiObject") then
                    if frame:GetAttribute("pinned") == true then
                        pinBtn.ImageColor3 = c.Accent
                        pinBtn.ImageTransparency = 0.08
                    else
                        pinBtn.ImageColor3 = c.SubText
                        pinBtn.ImageTransparency = 0.55
                    end
                end

                local toggle = header:FindFirstChild("Toggle")
                if toggle then
                    local isOn = toggle.BackgroundTransparency < 0.4
                    toggle.BackgroundColor3 = isOn and c.Accent or deriveToggleOff(c.Card)
                    local toggleStroke = toggle:FindFirstChildOfClass("UIStroke")

                    if toggleStroke then
                        toggleStroke.Color = c.Stroke
                    end

                    local toggleCircle = toggle:FindFirstChild("Circle")
                    if toggleCircle then
                        toggleCircle.BackgroundColor3 = isOn and c.Background or c.SubText
                    end
                end

                for _, child in ipairs(header:GetChildren()) do
                    if child:IsA("Frame") and child:FindFirstChildOfClass("UIGradient") then
                        child.BackgroundColor3 = c.CardDeep
                        break
                    end
                end

                for _, child in ipairs(header:GetChildren()) do
                    if child:IsA("Frame") and child.Size.Y.Offset == 1 and child.Name ~= "AccentBar" and child.Name ~= "Underline" then
                        child.BackgroundColor3 = c.Stroke
                    end
                end
            end

            local options = frame:FindFirstChild("Options")

            if options then
                for _, item in ipairs(options:GetChildren()) do
                    if item.Name == "Slider" or item.Name == "DoubleSlider" then
                        local drag = item:FindFirstChild("Drag")

                        if drag then
                            drag.BackgroundColor3 = c.Stroke
                            local fill = drag:FindFirstChild("Fill")

                            if fill then
                                fill.BackgroundColor3 = c.Accent
                                local fillGradient = fill:FindFirstChildOfClass("UIGradient")

                                if fillGradient then
                                    fillGradient.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, c.AccentSoft), ColorSequenceKeypoint.new(1, c.AccentDim)})
                                end

                                local fillKnob = fill:FindFirstChild("Circle")
                                if fillKnob then
                                    fillKnob.BackgroundColor3 = c.AccentSoft
                                end
                            end

                            local rangeFill = drag:FindFirstChild("RangeFill")

                            if rangeFill then
                                rangeFill.BackgroundColor3 = c.Accent
                                local rangeGradient = rangeFill:FindFirstChildOfClass("UIGradient")

                                if rangeGradient then
                                    rangeGradient.Color = ColorSequence.new({
                                        ColorSequenceKeypoint.new(0, c.AccentSoft),
                                        ColorSequenceKeypoint.new(1, c.AccentDim),
                                    })
                                end
                            end

                            for _, knobName in ipairs({"KnobL", "KnobR"}) do
                                local knob = drag:FindFirstChild(knobName)
                                if knob then
                                    knob.BackgroundColor3 = c.AccentSoft
                                end
                            end
                        end

                        for _, child in ipairs(item:GetChildren()) do
                            if child:IsA("TextLabel") then
                                child.TextColor3 = c.Text
                            end
                        end
                    elseif item.Name == "Checkbox" then
                        for _, child in ipairs(item:GetChildren()) do
                            if child:IsA("TextLabel") and child.Name ~= "Value" then
                                child.TextColor3 = c.Text
                            end

                            if child.Name == "Box" then
                                child.BackgroundColor3 = c.Accent
                                local boxStroke = child:FindFirstChildOfClass("UIStroke")

                                if boxStroke then
                                    boxStroke.Color = c.StrokeHot
                                end
                            elseif child.Name == "Fill" then
                                child.BackgroundColor3 = c.Accent
                            elseif child.Name == "CBKey" then
                                child.BackgroundColor3 = c.Accent
                                local keyStroke = child:FindFirstChildOfClass("UIStroke")

                                if keyStroke then
                                    keyStroke.Color = c.Accent
                                end
                            end
                        end
                    elseif item.Name == "Dropdown" then
                        for _, d in ipairs(item:GetDescendants()) do
                            if d:IsA("TextLabel") and d.Text == "⇅" then
                                d.TextColor3 = c.Accent
                            elseif d:IsA("TextLabel") then
                                d.TextColor3 = c.Text
                            elseif d:IsA("TextButton") and (d.Name == "Option" or d.Name == "OptionBtn") then
                                d.TextColor3 = c.Text
                            elseif d:IsA("Frame") and d.Name == "Box" then
                                d.BackgroundColor3 = c.Accent
                                local dStroke = d:FindFirstChildOfClass("UIStroke")

                                if dStroke then
                                    dStroke.Color = c.StrokeHot
                                end
                            elseif d:IsA("ImageLabel") and d.Name == "DDIcon" then
                                d.ImageColor3 = c.AccentSoft
                            elseif d:IsA("TextButton") and d.Name == "DDSlider" then
                                for _, child in ipairs(d:GetChildren()) do
                                    if child:IsA("TextLabel") then
                                        child.TextColor3 = c.Text
                                    end
                                end

                                local ddDrag = d:FindFirstChild("Drag")

                                if ddDrag then
                                    ddDrag.BackgroundColor3 = c.Stroke
                                    local ddFill = ddDrag:FindFirstChild("Fill")

                                    if ddFill then
                                        ddFill.BackgroundColor3 = c.Accent
                                        local ddGradient = ddFill:FindFirstChildOfClass("UIGradient")

                                        if ddGradient then
                                            ddGradient.Color = ColorSequence.new({
                                                ColorSequenceKeypoint.new(0, c.AccentSoft),
                                                ColorSequenceKeypoint.new(1, c.AccentDim),
                                            })
                                        end

                                        local ddKnob = ddFill:FindFirstChild("Circle")
                                        if ddKnob then
                                            ddKnob.BackgroundColor3 = c.AccentSoft
                                        end
                                    end
                                end
                            end
                        end
                    end
                end

                for _, d in ipairs(options:GetDescendants()) do
                    if d:IsA("UIStroke") then
                        local parent = d.Parent

                        if parent then
                            local n = parent.Name
                            if n == "Box" or n == "Swatch" or n == "Keybind" or n == "CBKey" or n == "FCB" then
                                d.Color = c.StrokeHot
                            end
                        end
                    elseif d:IsA("Frame") and d.Name == "PickerBox" then
                        local pickerStroke = d:FindFirstChildOfClass("UIStroke")

                        if pickerStroke then
                            pickerStroke.Color = c.StrokeHot
                        end
                    elseif d:IsA("TextLabel") and d.Name == "PickerArrow" then
                        d.TextColor3 = c.Accent
                    elseif d:IsA("TextLabel") and d.Parent and d.Parent.Name == "Row" then
                        d.TextColor3 = c.Text
                    end
                end
            end
        end
    end

    function self:apply_gui_theme_fast()
        task.defer(function()
            local c = Colors

            if self._theme_container then
                self._theme_container.BackgroundColor3 = c.Background
            end

            if self._theme_container_stroke then
                self._theme_container_stroke.Color = c.StrokeHot
            end

            if self._theme_search then
                self._theme_search.BackgroundColor3 = c.CardDeep
            end

            if self._theme_client_grad then
                self._theme_client_grad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, c.Accent),
                    ColorSequenceKeypoint.new(0.42, c.Accent),
                    ColorSequenceKeypoint.new(1, c.Accent),
                })
            end

            if self._theme_pin then
                self._theme_pin.BackgroundColor3 = c.Accent
            end

            if self._theme_logo then
                self._theme_logo.ImageColor3 = c.AccentSoft
            end

            local tabs = self._theme_tabs_ref

            if tabs then
                for _, tab in ipairs(tabs:GetChildren()) do
                    if tab.Name == "Tab" then
                        local tabIndicator = tab:FindFirstChild("Indicator")

                        if tabIndicator then
                            tabIndicator.BackgroundColor3 = c.Accent
                        end
                    end
                end
            end

            if self._active_tab_ref then
                self:update_tabs(self._active_tab_ref, false)
            end
        end)
    end

    function self:apply_gui_theme()
        if self._theme_debounce then
            pcall(task.cancel, self._theme_debounce)
            self._theme_debounce = nil
        end

        self._theme_pending = true

        self._theme_debounce = task.delay(0.05, function()
            self._theme_debounce = nil

            if not self._theme_pending then return end

            self._theme_pending = false

            if self._applying_theme then return end

            self._applying_theme = true
            local c = Colors
            local g = Library._config._gui

            if self._theme_container then
                self._theme_container.BackgroundColor3 = c.Background

                if g and g.bg_transparency ~= nil then
                    self._theme_container.BackgroundTransparency = g.bg_transparency
                end
            end

            if self._theme_container_stroke then
                self._theme_container_stroke.Color = c.StrokeHot
            end

            if self._theme_vert_div then
                self._theme_vert_div.BackgroundColor3 = c.Stroke
            end

            if self._theme_search then
                self._theme_search.BackgroundColor3 = c.CardDeep
            end

            if self._theme_search_stroke then
                self._theme_search_stroke.Color = c.StrokeHot
            end

            if self._theme_search_icon then
                self._theme_search_icon.ImageColor3 = c.Accent
            end

            if self._theme_search_box then
                self._theme_search_box.PlaceholderColor3 = c.SubText
                self._theme_search_box.TextColor3 = c.Text
            end

            if self._theme_client_name then
                self._theme_client_name.TextColor3 = c.Accent
            end

            if self._theme_client_grad then
                self._theme_client_grad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, c.Accent),
                    ColorSequenceKeypoint.new(0.42, c.Accent),
                    ColorSequenceKeypoint.new(1, c.Accent),
                })
            end

            if self._theme_pin then
                self._theme_pin.BackgroundColor3 = c.Accent
            end

            if self._theme_logo then
                self._theme_logo.ImageColor3 = c.AccentSoft
            end

            local tabs = self._theme_tabs_ref

            if tabs then
                for _, tab in ipairs(tabs:GetChildren()) do
                    if tab.Name == "Tab" then
                        local tabIndicator = tab:FindFirstChild("Indicator")

                        if tabIndicator then
                            tabIndicator.BackgroundColor3 = c.Accent
                        end

                        local tabText = tab:FindFirstChildOfClass("TextLabel")

                        if tabText then
                            local tabTextGradient = tabText:FindFirstChildOfClass("UIGradient")

                            if tabTextGradient then
                                tabTextGradient.Color = ColorSequence.new({
                                    ColorSequenceKeypoint.new(0, c.Text),
                                    ColorSequenceKeypoint.new(0.65, lerpColor(c.Text, c.SubText, 0.45)),
                                    ColorSequenceKeypoint.new(1, lerpColor(c.Text, c.SubText, 0.78)),
                                })
                            end
                        end

                        local tabIconImg = tab:FindFirstChild("Icon")

                        if tabIconImg and tabIconImg:IsA("GuiObject") then
                            tabIconImg.ImageColor3 = tab == self._active_tab_ref and c.Accent or c.Text
                        end
                    end
                end
            end

            if self._gui_tr then
                local tr = self._gui_tr

                if tr.drag then
                    tr.drag.BackgroundColor3 = c.Stroke
                end

                if tr.fill then
                    tr.fill.BackgroundColor3 = c.Accent
                    local trGradient = tr.fill:FindFirstChildOfClass("UIGradient")

                    if trGradient then
                        trGradient.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, c.AccentSoft), ColorSequenceKeypoint.new(1, c.AccentDim)})
                    end
                end

                if tr.circle then
                    tr.circle.BackgroundColor3 = c.AccentSoft
                end

                if tr.title then
                    tr.title.TextColor3 = c.Text
                end

                if tr.val then
                    tr.val.TextColor3 = c.Text
                end
            end

            if self._gui_sections then
                for _, section in ipairs(self._gui_sections) do
                    for _, d in ipairs(section:GetDescendants()) do
                        if d:IsA("TextLabel") then
                            if d:GetAttribute("GUICardHead") then
                                d.TextColor3 = c.AccentSoft
                            elseif d.Name == "Value" then
                                d.TextColor3 = c.Text
                            elseif d.Text == "›" then
                                d.TextColor3 = c.Accent
                            elseif d.Parent and d.Parent.Name == "resetBtn" then
                                d.TextColor3 = c.AccentSoft
                            else
                                d.TextColor3 = c.Text
                            end
                        end
                    end
                end
            end

            for _, child in ipairs(handler:GetChildren()) do
                if child.Name == "ThemeDivider" then
                    child.BackgroundColor3 = c.Stroke
                end
            end

            for _, d in ipairs(handler:GetDescendants()) do
                if d.Name == "GUICard" then
                    local cardStroke = d:FindFirstChildOfClass("UIStroke")

                    if cardStroke then
                        cardStroke.Color = c.Stroke
                    end

                    d.BackgroundColor3 = c.Card
                end
            end

            applyModuleTheme()

            if self._active_tab_ref then
                self:update_tabs(self._active_tab_ref, false)
            end

            if self._gui_reset_btn then
                local rb = self._gui_reset_btn

                if rb.btn then
                    rb.btn.BackgroundColor3 = c.CardDeep
                end

                if rb.stroke then
                    rb.stroke.Color = c.StrokeHot
                end

                if rb.lbl then
                    rb.lbl.TextColor3 = c.AccentSoft
                end
            end

            if self._gui_hide_toggle then
                local ht = self._gui_hide_toggle
                local on = Library._config._gui.hide_minimized == true
                local off = deriveToggleOff(c.Card)

                if ht.toggle then
                    ht.toggle.BackgroundColor3 = on and c.Accent or off
                end

                if ht.circ then
                    ht.circ.BackgroundColor3 = on and c.Background or c.SubText
                end
            end

            if self._gui_kb then
                local kb = self._gui_kb

                if kb.btn then
                    kb.btn.BackgroundColor3 = c.CardDeep
                end

                if kb.stroke then
                    kb.stroke.Color = c.StrokeHot
                end

                if kb.lbl then
                    kb.lbl.TextColor3 = c.AccentSoft
                end
            end

            self._applying_theme = false
        end)
    end

    function self:bind_gui_toggle_key()
        Connections:disconnect("library_visibility")
        local keyName = stripKeyCode(Library._config._gui and Library._config._gui.toggle_key or "Enum.KeyCode.RightControl")
        local toggleKey = Enum.KeyCode.RightControl

        for _, item in ipairs(Enum.KeyCode:GetEnumItems()) do
            if item.Name == keyName then
                toggleKey = item
                break
            end
        end

        Connections["library_visibility"] = UserInputService.InputBegan:Connect(function(input, processed)
            if processed then return end
            if input.KeyCode ~= toggleKey then return end

            if not screenGui.Enabled then
                screenGui.Enabled = true
            end

            self._ui_open = not self._ui_open
            self:change_visiblity(self._ui_open)
        end)
    end

    ------------------------------------------------------------
    -- built-in Settings tab (Interaction + Theme)
    ------------------------------------------------------------
    local function buildSettingsTab()
        local settingsTab = self:create_tab("Settings", "settings", {layout_order = 999999, no_activate = true})
        local leftSide = settingsTab._left
        local rightSide = settingsTab._right
        local leftCount = 0
        local rightCount = 0

        local function nextOrder(side)
            if side == "left" then
                leftCount = leftCount + 1
                return leftCount
            end

            rightCount = rightCount + 1
            return rightCount
        end

        local function makeCard(parent, headText)
            local card = new("Frame")
            card.Name = "GUICard"
            card.BackgroundColor3 = Colors.Card
            card.BackgroundTransparency = 0.68
            card.BorderSizePixel = 0
            card.Size = UDim2.new(1, -8, 0, 0)
            card.AutomaticSize = Enum.AutomaticSize.Y
            card.LayoutOrder = nextOrder(parent == leftSide and "left" or "right")
            card.Parent = parent

            local cardCorner = new("UICorner")
            cardCorner.CornerRadius = UDim.new(0, 12)
            cardCorner.Parent = card

            local cardStroke = new("UIStroke")
            cardStroke.Color = Colors.Stroke
            cardStroke.Transparency = 0.35
            cardStroke.Parent = card

            local cardPadding = new("UIPadding")
            cardPadding.PaddingLeft = UDim.new(0, 12)
            cardPadding.PaddingRight = UDim.new(0, 12)
            cardPadding.PaddingTop = UDim.new(0, 10)
            cardPadding.PaddingBottom = UDim.new(0, 12)
            cardPadding.Parent = card

            local cardLayout = new("UIListLayout")
            cardLayout.Padding = UDim.new(0, 10)
            cardLayout.SortOrder = Enum.SortOrder.LayoutOrder
            cardLayout.Parent = card

            local head = new("TextLabel")
            head.BackgroundTransparency = 1
            head.Size = UDim2.new(1, 0, 0, 16)
            head.FontFace = gotham(Enum.FontWeight.Bold)
            head.TextSize = 12
            head.TextColor3 = Colors.AccentSoft
            head.TextTransparency = 0.1
            head.TextXAlignment = Enum.TextXAlignment.Left
            head.Text = headText
            head.LayoutOrder = 0
            head:SetAttribute("GUICardHead", true)
            head.Parent = card

            return card
        end

        local interactionCard = makeCard(leftSide, "Interaction")
        local themeCard = makeCard(rightSide, "Theme")

        ----------------------------------------------------
        -- Toggle UI key
        ----------------------------------------------------
        local keyRow = new("Frame")
        keyRow.BackgroundTransparency = 1
        keyRow.Size = UDim2.new(1, 0, 0, 22)
        keyRow.LayoutOrder = 1
        keyRow.Parent = interactionCard

        local keyRowLabel = new("TextLabel")
        keyRowLabel.Size = UDim2.new(0, 120, 1, 0)
        keyRowLabel.BackgroundTransparency = 1
        keyRowLabel.FontFace = gotham(Enum.FontWeight.SemiBold)
        keyRowLabel.TextSize = 11
        keyRowLabel.TextColor3 = Colors.Text
        keyRowLabel.TextTransparency = 0.14
        keyRowLabel.TextXAlignment = Enum.TextXAlignment.Left
        keyRowLabel.Text = "Toggle UI"
        keyRowLabel.Parent = keyRow

        local keyButton = new("TextButton")
        keyButton.Size = UDim2.new(0, 72, 0, 20)
        keyButton.AnchorPoint = Vector2.new(1, 0.5)
        keyButton.Position = UDim2.new(1, 0, 0.5, 0)
        keyButton.BackgroundColor3 = Colors.CardDeep
        keyButton.BackgroundTransparency = 0.35
        keyButton.Text = ""
        keyButton.AutoButtonColor = false
        keyButton.Parent = keyRow

        local keyButtonCorner = new("UICorner")
        keyButtonCorner.CornerRadius = UDim.new(0, 6)
        keyButtonCorner.Parent = keyButton

        local keyButtonStroke = new("UIStroke")
        keyButtonStroke.Color = Colors.StrokeHot
        keyButtonStroke.Transparency = 0.45
        keyButtonStroke.Parent = keyButton

        local keyText = new("TextLabel")
        keyText.BackgroundTransparency = 1
        keyText.Size = UDim2.new(1, -6, 1, 0)
        keyText.Position = UDim2.new(0, 3, 0, 0)
        keyText.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
        keyText.TextSize = 10
        keyText.TextColor3 = Colors.AccentSoft
        keyText.Parent = keyButton

        local function refreshKeyText()
            keyText.Text = stripKeyCode(Library._config._gui.toggle_key or "Enum.KeyCode.RightControl")
        end

        refreshKeyText()
        self._gui_kb = {btn = keyButton, stroke = keyButton:FindFirstChildOfClass("UIStroke"), lbl = keyText}

        keyButton.MouseButton1Click:Connect(function()
            local listener

            listener = UserInputService.InputBegan:Connect(function(input, processed)
                if processed then return end
                if input.KeyCode == Enum.KeyCode.Unknown then return end

                if input.KeyCode == Enum.KeyCode.Backspace then
                    Library._config._gui.toggle_key = "Enum.KeyCode.RightControl"
                    saveConfig()
                    refreshKeyText()
                    self:bind_gui_toggle_key()
                    listener:Disconnect()
                    return
                end

                Library._config._gui.toggle_key = tostring(input.KeyCode)
                saveConfig()
                refreshKeyText()
                self:bind_gui_toggle_key()
                listener:Disconnect()
            end)
        end)

        ----------------------------------------------------
        -- Hide When Minimized (PC เท่านั้น)
        ----------------------------------------------------
        local hideRow = new("Frame")
        hideRow.BackgroundTransparency = 1
        hideRow.Size = UDim2.new(1, 0, 0, 22)
        hideRow.LayoutOrder = 2
        hideRow.Parent = interactionCard

        local hideLabel = new("TextLabel")
        hideLabel.Size = UDim2.new(1, -50, 1, 0)
        hideLabel.BackgroundTransparency = 1
        hideLabel.FontFace = gotham(Enum.FontWeight.SemiBold)
        hideLabel.TextSize = 11
        hideLabel.TextColor3 = Colors.Text
        hideLabel.TextTransparency = 0.14
        hideLabel.TextXAlignment = Enum.TextXAlignment.Left
        hideLabel.Text = "Hide When Minimized"
        hideLabel.Parent = hideRow

        local hideToggle = new("TextButton")
        hideToggle.Size = UDim2.new(0, 36, 0, 18)
        hideToggle.AnchorPoint = Vector2.new(1, 0.5)
        hideToggle.Position = UDim2.new(1, 0, 0.5, 0)
        hideToggle.BackgroundColor3 = Color3.fromRGB(8, 8, 14)
        hideToggle.BackgroundTransparency = 0.6
        hideToggle.Text = ""
        hideToggle.AutoButtonColor = false
        hideToggle.Parent = hideRow

        local hideToggleCorner = new("UICorner")
        hideToggleCorner.CornerRadius = UDim.new(1, 0)
        hideToggleCorner.Parent = hideToggle

        local hideCircle = new("Frame")
        hideCircle.Size = UDim2.new(0, 9, 0, 9)
        hideCircle.Position = UDim2.new(0, 2, 0.5, 0)
        hideCircle.AnchorPoint = Vector2.new(0, 0.5)
        hideCircle.BackgroundColor3 = Colors.SubText
        hideCircle.BorderSizePixel = 0
        hideCircle.Parent = hideToggle

        local hideCircleCorner = new("UICorner")
        hideCircleCorner.CornerRadius = UDim.new(1, 0)
        hideCircleCorner.Parent = hideCircle

        local savedHide = Library._config._gui.hide_minimized
        local hideOn = savedHide == true
        hideRow.Visible = self._device == "PC"
        self._gui_hide_toggle = {toggle = hideToggle, circ = hideCircle}

        local function setHide(state)
            hideOn = state
            Library._config._gui.hide_minimized = state
            saveConfig()
            local c = Colors
            local off = deriveToggleOff(c.Card)

            tween(hideToggle, TweenInfo.new(0.35), {
                BackgroundColor3 = state and c.Accent or off,
                BackgroundTransparency = state and 0.3 or 0.6,
            })

            tween(hideCircle, TweenInfo.new(0.3), {
                Position = state and UDim2.new(1, -11, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
                BackgroundColor3 = state and c.Background or c.SubText,
            })
        end

        if savedHide == true then
            setHide(true)
        end

        hideToggle.MouseButton1Click:Connect(function()
            setHide(not hideOn)
        end)

        ----------------------------------------------------
        -- Window Transparency
        ----------------------------------------------------
        local trRow = new("TextButton")
        trRow.Text = ""
        trRow.AutoButtonColor = false
        trRow.BackgroundTransparency = 1
        trRow.Size = UDim2.new(1, 0, 0, 22)
        trRow.LayoutOrder = 3
        trRow.Parent = interactionCard

        local trTitle = new("TextLabel")
        trTitle.FontFace = gotham(Enum.FontWeight.SemiBold)
        trTitle.TextSize = 11
        trTitle.TextColor3 = Colors.Text
        trTitle.TextTransparency = 0.16
        trTitle.Text = "Window Transparency"
        trTitle.Size = UDim2.new(0, 153, 0, 13)
        trTitle.Position = UDim2.new(0, 0, 0.05, 0)
        trTitle.BackgroundTransparency = 1
        trTitle.TextXAlignment = Enum.TextXAlignment.Left
        trTitle.Parent = trRow

        local trDrag = new("Frame")
        trDrag.Active = true
        trDrag.AnchorPoint = Vector2.new(0.5, 1)
        trDrag.BackgroundTransparency = 0.78
        trDrag.Position = UDim2.new(0.5, 0, 0.95, 0)
        trDrag.Name = "Drag"
        trDrag.Size = UDim2.new(1, 0, 0, 4)
        trDrag.BorderSizePixel = 0
        trDrag.BackgroundColor3 = Colors.Stroke
        trDrag.Parent = trRow

        local trDragCorner = new("UICorner")
        trDragCorner.CornerRadius = UDim.new(0, 12)
        trDragCorner.Parent = trDrag

        local trFill = new("Frame")
        trFill.AnchorPoint = Vector2.new(0, 0.5)
        trFill.BackgroundTransparency = 0.05
        trFill.Position = UDim2.new(0, 0, 0.5, 0)
        trFill.Name = "Fill"
        trFill.Size = UDim2.new(0.5, 0, 1, 0)
        trFill.BorderSizePixel = 0
        trFill.BackgroundColor3 = Colors.Accent
        trFill.Parent = trDrag

        local trFillCorner = new("UICorner")
        trFillCorner.CornerRadius = UDim.new(0, 3)
        trFillCorner.Parent = trFill

        local trFillGradient = new("UIGradient")
        trFillGradient.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Colors.AccentSoft), ColorSequenceKeypoint.new(1, Colors.AccentDim)})
        trFillGradient.Parent = trFill

        local trCircle = new("Frame")
        trCircle.AnchorPoint = Vector2.new(1, 0.5)
        trCircle.Name = "Circle"
        trCircle.Position = UDim2.new(1, 0, 0.5, 0)
        trCircle.Size = UDim2.new(0, 7, 0, 7)
        trCircle.BorderSizePixel = 0
        trCircle.BackgroundColor3 = Colors.AccentSoft
        trCircle.Parent = trFill

        local trCircleCorner = new("UICorner")
        trCircleCorner.CornerRadius = UDim.new(0, 12)
        trCircleCorner.Parent = trCircle

        local trValue = new("TextLabel")
        trValue.FontFace = gotham(Enum.FontWeight.SemiBold)
        trValue.TextColor3 = Colors.Text
        trValue.TextTransparency = 0.2
        trValue.Name = "Value"
        trValue.Size = UDim2.new(0, 42, 0, 13)
        trValue.AnchorPoint = Vector2.new(1, 0)
        trValue.Position = UDim2.new(1, 0, 0, 0)
        trValue.BackgroundTransparency = 1
        trValue.TextXAlignment = Enum.TextXAlignment.Right
        trValue.TextSize = 10
        trValue.Parent = trRow

        self._gui_tr = {
            drag = trDrag,
            fill = trFill,
            val = trValue,
            title = trTitle,
            circle = trCircle,
        }

        local function setTransparency(value)
            local v = math.clamp(value, 0, 1)
            Library._config._gui.bg_transparency = v
            saveConfig()

            if self._theme_container then
                self._theme_container.BackgroundTransparency = v
            end

            trFill.Size = UDim2.new(math.clamp(v, 0.02, 1), 0, 1, 0)
            trValue.Text = string.format("%.2f", v)
        end

        local savedTransparency = Library._config._gui.bg_transparency
        setTransparency(savedTransparency ~= nil and savedTransparency or 0.04)

        local function setTransparencyFromX(x)
            local width = trDrag.AbsoluteSize.X

            if width < 1 then return end

            setTransparency(math.clamp((x - trDrag.AbsolutePosition.X) / width, 0, 1))
        end

        trRow.MouseButton1Down:Connect(function()
            Connections:disconnect("gui_tr_drag")
            Connections:disconnect("gui_tr_end")
            setTransparencyFromX(Mouse.X)

            Connections.gui_tr_drag = UserInputService.InputChanged:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                    setTransparencyFromX(input.Position.X)
                end
            end)

            Connections.gui_tr_end = UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
                    return
                end

                Connections:disconnect("gui_tr_drag")
                Connections:disconnect("gui_tr_end")
                saveConfig()
            end)
        end)

        ----------------------------------------------------
        -- Theme colors
        ----------------------------------------------------
        local pickers = {}

        local colorDefs = {
            {title = "Main Color", key = "Background"},
            {title = "Secondary", key = "Card"},
            {title = "Accent", key = "Accent"},
            {title = "Stroke", key = "Stroke"},
            {title = "Text", key = "Text"},
            {title = "SubText", key = "SubText"},
        }

        if not Library._config._gui.colors then
            Library._config._gui.colors = {}
        end

        for _, def in ipairs(colorDefs) do
            if not Library._config._gui.colors[def.key] then
                local h, s, v = Color3.toHSV(DefaultColors[def.key])
                Library._config._gui.colors[def.key] = {H = h, S = s, V = v}
            end
        end

        saveConfig()

        local function applyDerived(key, color)
            Colors[key] = color

            if key == "Stroke" then
                Colors.StrokeHot = deriveStrokeHot(color)
            end

            if key == "Accent" then
                Colors.AccentSoft = deriveAccentSoft(color)
                Colors.AccentDim = deriveAccentDim(color)
                Colors.AccentGlow = color
            end

            if key == "Card" then
                Colors.CardDeep = deriveCardDeep(color)
            end
        end

        local function makeColorRow(title, key, index)
            local picker = {_h = 0, _s = 1, _v = 1}
            local saved = Library._config._gui.colors[key]

            if saved then
                picker._h = saved.H
                picker._s = saved.S
                picker._v = saved.V
            end

            local row = new("TextButton")
            row.Size = UDim2.new(1, 0, 0, 20)
            row.BackgroundTransparency = 1
            row.Text = ""
            row.AutoButtonColor = false
            row.LayoutOrder = index * 2
            row.Parent = themeCard

            local rowLabel = new("TextLabel")
            rowLabel.Text = title
            rowLabel.FontFace = gotham(Enum.FontWeight.SemiBold)
            rowLabel.TextSize = 11
            rowLabel.TextColor3 = Colors.Text
            rowLabel.TextTransparency = 0.14
            rowLabel.BackgroundTransparency = 1
            rowLabel.Size = UDim2.new(0, 130, 1, 0)
            rowLabel.TextXAlignment = Enum.TextXAlignment.Left
            rowLabel.Parent = row

            local swatch = new("Frame")
            swatch.Size = UDim2.new(0, 44, 0, 14)
            swatch.AnchorPoint = Vector2.new(1, 0.5)
            swatch.Position = UDim2.new(1, 0, 0.5, 0)
            swatch.BorderSizePixel = 0
            swatch.BackgroundColor3 = Color3.fromHSV(picker._h, picker._s, picker._v)
            swatch.Parent = row

            local swatchCorner = new("UICorner")
            swatchCorner.CornerRadius = UDim.new(0, 5)
            swatchCorner.Parent = swatch

            local swatchStroke = new("UIStroke")
            swatchStroke.Color = Colors.StrokeHot
            swatchStroke.Transparency = 0.64
            swatchStroke.Parent = swatch

            local chevron = new("TextLabel")
            chevron.Text = "›"
            chevron.FontFace = gotham(Enum.FontWeight.Bold)
            chevron.TextSize = 14
            chevron.TextColor3 = Colors.Accent
            chevron.BackgroundTransparency = 1
            chevron.Size = UDim2.new(0, 12, 1, 0)
            chevron.AnchorPoint = Vector2.new(1, 0.5)
            chevron.Position = UDim2.new(1, -50, 0.5, 0)
            chevron.Rotation = 90
            chevron.Parent = row

            local panel = new("Frame")
            panel.Size = UDim2.new(1, 0, 0, 0)
            panel.BackgroundTransparency = 1
            panel.ClipsDescendants = true
            panel.BorderSizePixel = 0
            panel.LayoutOrder = index * 2 + 1
            panel.Parent = themeCard

            local satVal = new("Frame")
            satVal.Size = UDim2.new(1, 0, 0, 62)
            satVal.Position = UDim2.new(0, 0, 0, 4)
            satVal.BorderSizePixel = 0
            satVal.BackgroundColor3 = Color3.fromHSV(picker._h, 1, 1)
            satVal.ClipsDescendants = true
            satVal.Parent = panel

            local satValCorner = new("UICorner")
            satValCorner.CornerRadius = UDim.new(0, 7)
            satValCorner.Parent = satVal

            local whiteLayer = new("Frame")
            whiteLayer.Size = UDim2.new(1, 0, 1, 0)
            whiteLayer.BackgroundColor3 = Color3.new(1, 1, 1)
            whiteLayer.BorderSizePixel = 0
            whiteLayer.ZIndex = 2
            whiteLayer.Parent = satVal

            local whiteGradient = new("UIGradient")
            whiteGradient.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
            whiteGradient.Parent = whiteLayer

            local blackLayer = new("Frame")
            blackLayer.Size = UDim2.new(1, 0, 1, 0)
            blackLayer.BackgroundColor3 = Color3.new(0, 0, 0)
            blackLayer.BorderSizePixel = 0
            blackLayer.ZIndex = 3
            blackLayer.Parent = satVal

            local blackGradient = new("UIGradient")
            blackGradient.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)})
            blackGradient.Rotation = 90
            blackGradient.Parent = blackLayer

            local svCursor = new("Frame")
            svCursor.Size = UDim2.new(0, 12, 0, 12)
            svCursor.AnchorPoint = Vector2.new(0.5, 0.5)
            svCursor.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            svCursor.BorderSizePixel = 0
            svCursor.ZIndex = 5
            svCursor.Visible = false
            svCursor.Position = UDim2.new(picker._s, 0, 1 - picker._v, 0)
            svCursor.Parent = satVal

            local svCursorCorner = new("UICorner")
            svCursorCorner.CornerRadius = UDim.new(1, 0)
            svCursorCorner.Parent = svCursor

            local svCursorDot = new("Frame")
            svCursorDot.Size = UDim2.new(0, 8, 0, 8)
            svCursorDot.AnchorPoint = Vector2.new(0.5, 0.5)
            svCursorDot.Position = UDim2.new(0.5, 0, 0.5, 0)
            svCursorDot.BackgroundColor3 = Color3.new(1, 1, 1)
            svCursorDot.BorderSizePixel = 0
            svCursorDot.ZIndex = 6
            svCursorDot.Parent = svCursor

            local svCursorDotCorner = new("UICorner")
            svCursorDotCorner.CornerRadius = UDim.new(1, 0)
            svCursorDotCorner.Parent = svCursorDot

            local hueBar = new("Frame")
            hueBar.Size = UDim2.new(1, 0, 0, 12)
            hueBar.Position = UDim2.new(0, 0, 0, 72)
            hueBar.BorderSizePixel = 0
            hueBar.BackgroundColor3 = Color3.new(1, 1, 1)
            hueBar.Parent = panel

            local hueBarCorner = new("UICorner")
            hueBarCorner.CornerRadius = UDim.new(0, 5)
            hueBarCorner.Parent = hueBar

            local hueGradient = new("UIGradient")
            hueGradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
                ColorSequenceKeypoint.new(0.167, Color3.fromHSV(0.167, 1, 1)),
                ColorSequenceKeypoint.new(0.333, Color3.fromHSV(0.333, 1, 1)),
                ColorSequenceKeypoint.new(0.5, Color3.fromHSV(0.5, 1, 1)),
                ColorSequenceKeypoint.new(0.667, Color3.fromHSV(0.667, 1, 1)),
                ColorSequenceKeypoint.new(0.833, Color3.fromHSV(0.833, 1, 1)),
                ColorSequenceKeypoint.new(1, Color3.fromHSV(0, 1, 1)),
            })
            hueGradient.Parent = hueBar

            local hueCursor = new("Frame")
            hueCursor.Size = UDim2.new(0, 6, 1, 4)
            hueCursor.AnchorPoint = Vector2.new(0.5, 0.5)
            hueCursor.Position = UDim2.new(picker._h, 0, 0.5, 0)
            hueCursor.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            hueCursor.BorderSizePixel = 0
            hueCursor.ZIndex = 4
            hueCursor.Visible = false
            hueCursor.Parent = hueBar

            local hueCursorCorner = new("UICorner")
            hueCursorCorner.CornerRadius = UDim.new(0, 3)
            hueCursorCorner.Parent = hueCursor

            local hueCursorInner = new("Frame")
            hueCursorInner.Size = UDim2.new(0, 4, 1, 0)
            hueCursorInner.AnchorPoint = Vector2.new(0.5, 0.5)
            hueCursorInner.Position = UDim2.new(0.5, 0, 0.5, 0)
            hueCursorInner.BackgroundColor3 = Color3.new(1, 1, 1)
            hueCursorInner.BorderSizePixel = 0
            hueCursorInner.ZIndex = 5
            hueCursorInner.Parent = hueCursor

            local hueCursorInnerCorner = new("UICorner")
            hueCursorInnerCorner.CornerRadius = UDim.new(0, 2)
            hueCursorInnerCorner.Parent = hueCursorInner

            local function currentColor()
                return Color3.fromHSV(picker._h, picker._s, picker._v)
            end

            local function refreshVisuals()
                swatch.BackgroundColor3 = currentColor()
                satVal.BackgroundColor3 = Color3.fromHSV(picker._h, 1, 1)
                svCursor.Position = UDim2.new(picker._s, 0, 1 - picker._v, 0)
                hueCursor.Position = UDim2.new(picker._h, 0, 0.5, 0)
            end

            local function commit()
                Library._config._gui.colors[key] = {H = picker._h, S = picker._s, V = picker._v}
                applyDerived(key, currentColor())
                saveConfig()
            end

            local lastFast = 0
            local draggingSV = false
            local draggingHue = false

            satVal.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    draggingSV = true
                    Library._blocking_drag = true
                end
            end)

            hueBar.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    draggingHue = true
                    Library._blocking_drag = true
                end
            end)

            Connections["gcp_m_" .. key] = UserInputService.InputChanged:Connect(function(input)
                if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end

                local now = tick()

                if draggingSV then
                    picker._s = math.clamp((input.Position.X - satVal.AbsolutePosition.X) / satVal.AbsoluteSize.X, 0, 1)
                    picker._v = 1 - math.clamp((input.Position.Y - satVal.AbsolutePosition.Y) / satVal.AbsoluteSize.Y, 0, 1)
                    refreshVisuals()
                    commit()

                    if now - lastFast >= 0.08 then
                        lastFast = now
                        self:apply_gui_theme_fast()
                    end
                end

                if not draggingHue then return end

                picker._h = math.clamp((input.Position.X - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 1)
                refreshVisuals()
                commit()

                if now - lastFast >= 0.08 then
                    lastFast = now
                    self:apply_gui_theme_fast()
                end
            end)

            Connections["gcp_e_" .. key] = UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end

                if draggingSV or draggingHue then
                    draggingSV = false
                    draggingHue = false
                    Library._blocking_drag = false
                    commit()
                    self:apply_gui_theme()
                end
            end)

            local open = false

            row.MouseButton1Click:Connect(function()
                open = not open
                svCursor.Visible = open
                hueCursor.Visible = open

                tween(panel, quintOut(0.35), {Size = UDim2.new(1, 0, 0, open and 90 or 0)})
                tween(chevron, TweenInfo.new(0.3), {Rotation = open and -90 or 90})
            end)

            refreshVisuals()

            function picker:SetFromColor(color)
                local h, s, v = Color3.toHSV(color)
                self._h = h
                self._s = s
                self._v = v
                refreshVisuals()
                Library._config._gui.colors[key] = {H = self._h, S = self._s, V = self._v}
                applyDerived(key, color)
            end

            pickers[key] = picker
        end

        for index, def in ipairs(colorDefs) do
            makeColorRow(def.title, def.key, index)
        end

        ----------------------------------------------------
        -- Restore Default Theme
        ----------------------------------------------------
        local resetBtn = new("TextButton")
        resetBtn.Name = "resetBtn"
        resetBtn.Size = UDim2.new(1, 0, 0, 32)
        resetBtn.BackgroundColor3 = Colors.CardDeep
        resetBtn.BackgroundTransparency = 0.25
        resetBtn.Text = ""
        resetBtn.AutoButtonColor = false
        resetBtn.LayoutOrder = 900
        resetBtn.Parent = themeCard

        local resetCorner = new("UICorner")
        resetCorner.CornerRadius = UDim.new(0, 8)
        resetCorner.Parent = resetBtn

        local resetStroke = new("UIStroke")
        resetStroke.Color = Colors.StrokeHot
        resetStroke.Transparency = 0.4
        resetStroke.Parent = resetBtn

        local resetLabel = new("TextLabel")
        resetLabel.BackgroundTransparency = 1
        resetLabel.Size = UDim2.new(1, 0, 1, 0)
        resetLabel.FontFace = gotham(Enum.FontWeight.SemiBold)
        resetLabel.TextSize = 11
        resetLabel.TextColor3 = Colors.AccentSoft
        resetLabel.Text = "Restore Default Theme"
        resetLabel.Parent = resetBtn

        self._gui_reset_btn = {btn = resetBtn, stroke = resetBtn:FindFirstChildOfClass("UIStroke"), lbl = resetLabel}

        resetBtn.MouseButton1Click:Connect(function()
            Library._config._gui.bg_transparency = 0.04
            Library._config._gui.colors = {}

            for key, color in pairs(DefaultColors) do
                local h, s, v = Color3.toHSV(color)
                Library._config._gui.colors[key] = {H = h, S = s, V = v}
                Colors[key] = color
            end

            Colors.StrokeHot = deriveStrokeHot(Colors.Stroke)
            Colors.AccentSoft = deriveAccentSoft(Colors.Accent)
            Colors.AccentDim = deriveAccentDim(Colors.Accent)
            Colors.AccentGlow = Colors.Accent
            Colors.CardDeep = deriveCardDeep(Colors.Card)
            saveConfig()
            setTransparency(0.04)

            for _, def in ipairs(colorDefs) do
                if pickers[def.key] then
                    pickers[def.key]:SetFromColor(DefaultColors[def.key])
                end
            end

            self:apply_gui_theme()
        end)

        self._gui_sections = {leftSide, rightSide}
    end

    task.defer(function()
        self:get_device()
        buildSettingsTab()
        self:apply_gui_theme()
    end)

    self:bind_gui_toggle_key()

    minimize.MouseButton1Click:Connect(function()
        if not screenGui.Enabled then
            screenGui.Enabled = true
        end

        self._ui_open = not self._ui_open
        self:change_visiblity(self._ui_open)
    end)

    return self
end


----------------------------------------------------------------
-- WindUI compatibility layer
-- ---------------------------------------------------------------
-- เอา API ของ WindUI (Footagesus/WindUI) มาครอบบน Allusive UI
--   local WindUI  = Library.WindUI            -- หรือใช้ Library ตรง ๆ เหมือน WindUI ก็ได้
--   local Window  = WindUI:CreateWindow({...})
--   local Tab     = Window:Tab({Title = "Main", Icon = "house"})
--   Tab:Button / Toggle / Slider / Input / Dropdown / Paragraph / Keybind /
--       Colorpicker / Code / Divider / Space / Image / Group / HStack / VStack /
--       ProgressBar / Section / Viewport
--   WindUI:Notify / Popup / AddTheme / SetTheme / Localization ...
-- ทุก element วาดด้วยสี/ฟอนต์/มุมโค้งของ Allusive และตามธีมที่เปลี่ยนได้
----------------------------------------------------------------
local WindUI = {
    Version = "1.6.64-allusive",
    TransparencyValue = nil,
    Creator = {},
}
Library.WindUI = WindUI

Library._theme_hooks = Library._theme_hooks or {}
Library._elements    = Library._elements or {}      -- Flag -> element (ใช้กับ ConfigManager)
Library._wind_all    = Library._wind_all or {}      -- token -> element (LockAll / UnlockAll)

-- เพิ่มฟังก์ชันไฟล์ที่ ConfigManager ต้องใช้
fs.listfiles = fs.listfiles or listfiles or function() return {} end
fs.delfile   = fs.delfile   or delfile   or function() end

local tokenCounter = 0
local function nextToken()
    tokenCounter = tokenCounter + 1
    return tokenCounter
end

local function addThemeHook(fn)
    local id = nextToken()
    Library._theme_hooks[id] = fn
    return function()
        Library._theme_hooks[id] = nil
    end
end

local function runThemeHooks()
    for _, fn in pairs(Library._theme_hooks) do
        pcall(fn)
    end
end

-- ห่อ apply_gui_theme ให้รีเฟรช element ของ WindUI ด้วย
function Library._wrap_theme(ui)
    for _, name in ipairs({"apply_gui_theme", "apply_gui_theme_fast"}) do
        local orig = ui[name]
        if type(orig) == "function" then
            ui[name] = function(s, ...)
                local result = orig(s, ...)
                runThemeHooks()
                return result
            end
        end
    end
end

----------------------------------------------------------------
-- localization ("loc:key")
----------------------------------------------------------------
local Loc = {Enabled = false, Prefix = "loc:", Lang = "en", Default = "en", Translations = {}}

local function L(text)
    if not Loc.Enabled or type(text) ~= "string" then return text end
    if text:sub(1, #Loc.Prefix) ~= Loc.Prefix then return text end

    local key = text:sub(#Loc.Prefix + 1)
    local langTable = Loc.Translations[Loc.Lang]
    local found = langTable and langTable[key]

    if found == nil and Loc.Translations[Loc.Default] then
        found = Loc.Translations[Loc.Default][key]
    end
    if found == nil and Loc.Translations.en then
        found = Loc.Translations.en[key]
    end
    if found ~= nil then return tostring(found) end
    return "[" .. key .. "]"
end

----------------------------------------------------------------
-- image / icon helpers
----------------------------------------------------------------
local function assetFromUrl(url)
    local ok, res = pcall(function()
        local folder = Library._folder .. "/assets"
        if not fs.isfolder(folder) then fs.makefolder(folder) end

        local clean = url:gsub("[^%w]", "")
        local path = folder .. "/" .. clean:sub(-40) .. ".png"

        if not fs.isfile(path) then
            fs.writefile(path, game:HttpGet(url))
        end

        local getAsset = getcustomasset or getsynasset
        return getAsset(path)
    end)

    if ok and res then return res end
    return ""
end

local function isUrl(s)
    return type(s) == "string" and s:sub(1, 4) == "http"
end

-- ชื่อ Lucide ("save" / "lucide:save"), rbxassetid, หรือ id ล้วน
local function iconAsset(name)
    if name == nil or name == "" then return "" end
    name = tostring(name)

    if name:find("rbxassetid://", 1, true) or name:find("rbxasset://", 1, true) then
        return name
    end
    if name:match("^%d+$") then
        return "rbxassetid://" .. name
    end

    name = name:gsub("^%a+:", "")
    return resolveIcon(name)
end

-- ใส่รูปให้ ImageLabel (รองรับลิงก์ http โดยโหลดมาเก็บไว้ก่อน)
local function applyImage(label, value)
    if isUrl(value) then
        label.Image = ""
        task.spawn(function()
            local asset = assetFromUrl(value)
            if label and label.Parent then label.Image = asset end
        end)
    else
        label.Image = iconAsset(value)
    end
end

local function parseAspect(v)
    if type(v) == "number" and v > 0 then return v end
    if type(v) == "string" then
        local a, b = v:match("^(%d+%.?%d*)%s*[:/]%s*(%d+%.?%d*)$")
        if a and b and tonumber(b) and tonumber(b) > 0 then
            return tonumber(a) / tonumber(b)
        end
        if tonumber(v) and tonumber(v) > 0 then return tonumber(v) end
    end
    return 1
end

-- สีชื่อสำหรับ Paragraph (ตามเอกสาร WindUI)
local NAMED_COLORS = {
    red    = Color3.fromHex("#e53935"),
    orange = Color3.fromHex("#f57c00"),
    green  = Color3.fromHex("#43a047"),
    blue   = Color3.fromHex("#039be5"),
    white  = Color3.fromHex("#ffffff"),
    grey   = Color3.fromHex("#484848"),
    gray   = Color3.fromHex("#484848"),
}

local function namedColor(v)
    if typeof(v) == "Color3" then return v end
    if type(v) == "string" then
        local c = NAMED_COLORS[v:lower()]
        if c then return c end
        return toColor3(v)
    end
    return nil
end

local function setProps(obj, props, instant, info)
    if instant then
        for k, v in pairs(props) do obj[k] = v end
    else
        tween(obj, info or quintOut(0.22), props)
    end
end

local function callSafe(fn, ...)
    if type(fn) ~= "function" then return end
    local args = table.pack(...)
    task.spawn(function()
        local ok, err = pcall(fn, table.unpack(args, 1, args.n))
        if not ok then
            warn("[Allusive] callback error: " .. tostring(err))
        end
    end)
end

local W_PAD, W_PADV = 8, 7
local TITLE_FONT = gotham(Enum.FontWeight.SemiBold)
local DESC_FONT  = gotham(Enum.FontWeight.Regular)
local BOLD_FONT  = gotham(Enum.FontWeight.Bold)

----------------------------------------------------------------
-- contexts: ที่ที่ element ถูกวางลงไป (module / section / group / stack)
--   ctx.parent        Instance ที่เป็นที่วางแถว
--   ctx.width         ความกว้างของแถว
--   ctx.order()       LayoutOrder ถัดไป
--   ctx.set_height(token, h|nil)  แจ้งความสูงของแถว (nil = เอาออก)
--   ctx.register_child(token, setWidth)   (เฉพาะ group แนวนอน)
----------------------------------------------------------------
local Elements = {}      -- ชื่อ -> function(ctx, options)

-- ctx ของ Allusive module (ใช้ _size เดิม เพื่อให้ปนกับ create_* เดิมได้)
function Library._make_module_ctx(module, parent, refresh, nextOrder)
    local heights = {}
    local ctx = {parent = parent, width = 207, order = nextOrder}

    function ctx.set_height(token, h)
        local prev = heights[token]
        local delta
        if h == nil then
            if prev == nil then return end
            delta = -(prev + 6)
            heights[token] = nil
        elseif prev == nil then
            delta = h + 6
            heights[token] = h
        else
            delta = h - prev
            heights[token] = h
        end

        if delta == 0 then return end
        if module._size == 0 then module._size = 11 end
        module._size = module._size + delta
        if module._size <= 11 then module._size = 0 end
        refresh()
    end

    return ctx
end

-- ctx แบบกองในกรอบ (แนวตั้งหรือแนวนอน) คืนความสูงรวมให้ onHeight
local function makeStackCtx(frame, width, direction, gap, onHeight)
    local sctx = {parent = frame, width = width, children = {}, _heights = {}, _order = 0}
    local horizontal = direction == "horizontal"
    gap = gap or 6

    local layout = new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, gap)
    layout.FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
    layout.Parent = frame

    function sctx.order()
        sctx._order = sctx._order + 1
        return sctx._order
    end

    local function recompute()
        local total, count = 0, 0
        for _, h in pairs(sctx._heights) do
            count = count + 1
            if horizontal then
                total = math.max(total, h)
            else
                total = total + h
            end
        end
        if not horizontal and count > 1 then
            total = total + gap * (count - 1)
        end
        frame.Size = UDim2.new(0, sctx.width, 0, total)
        if onHeight then onHeight(total, count) end
    end

    local function relayoutWidths()
        if not horizontal then return end
        local n = #sctx.children
        if n == 0 then return end
        local each = math.floor((sctx.width - gap * (n - 1)) / n)
        for _, child in ipairs(sctx.children) do
            child.setWidth(each)
        end
    end

    function sctx.register_child(token, setWidth)
        table.insert(sctx.children, {token = token, setWidth = setWidth})
        relayoutWidths()
    end

    function sctx.set_height(token, h)
        sctx._heights[token] = h

        if h == nil and horizontal then
            for i, child in ipairs(sctx.children) do
                if child.token == token then
                    table.remove(sctx.children, i)
                    break
                end
            end
            relayoutWidths()
        end

        recompute()
    end

    function sctx.set_width(w)
        sctx.width = w
        relayoutWidths()
        recompute()
    end

    recompute()
    return sctx
end

----------------------------------------------------------------
-- element base: การ์ดมีไตเติล/คำอธิบาย + Lock / Highlight / Destroy / flag
----------------------------------------------------------------
local function makeBase(ctx, o, cfg)
    cfg = cfg or {}
    local token = nextToken()
    local W = ctx.width
    local alive = true
    local hovering = false
    local registered = false
    local rowH = 0

    local base = {Type = cfg.kind or "Element", Locked = false, _token = token}
    local title = L(tostring(pick(o, "Title", "title") or cfg.defaultTitle or ""))
    local descText = pick(o, "Desc", "desc", "description")
    if descText ~= nil then descText = L(tostring(descText)) end

    local tint = cfg.tint
    local leftInset, topInset, accessoryW, bodyH = 0, 0, 0, 0
    local headerH, bodyY = 26, 0

    local row = new("Frame")
    row.Name = "WindRow"
    row.BackgroundTransparency = 1
    row.BorderSizePixel = 0
    row.Size = UDim2.new(0, W, 0, 26)
    row.Parent = ctx.parent
    row.LayoutOrder = ctx.order()

    local card = new(cfg.clickable and "TextButton" or "Frame")
    card.Name = "WindCard"
    if cfg.clickable then
        card.Text = ""
        card.AutoButtonColor = false
    end
    card.BorderSizePixel = 0
    card.ClipsDescendants = true
    card.Size = UDim2.new(1, 0, 1, 0)
    card.BackgroundColor3 = Colors.CardDeep
    card.BackgroundTransparency = 0.38
    card.Parent = row

    local cardCorner = new("UICorner")
    cardCorner.CornerRadius = UDim.new(0, 6)
    cardCorner.Parent = card

    local cardStroke = new("UIStroke")
    cardStroke.Color = Colors.Stroke
    cardStroke.Transparency = 0.3
    cardStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    cardStroke.Parent = card

    local iconImage = new("ImageLabel")
    iconImage.BackgroundTransparency = 1
    iconImage.Size = UDim2.fromOffset(14, 14)
    iconImage.ZIndex = 3
    iconImage.Visible = false
    iconImage.Parent = card

    local titleLabel = new("TextLabel")
    titleLabel.FontFace = TITLE_FONT
    titleLabel.TextSize = 11
    titleLabel.TextColor3 = Colors.Text
    titleLabel.TextTransparency = 0.1
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    titleLabel.BackgroundTransparency = 1
    titleLabel.ZIndex = 3
    titleLabel.Parent = card

    local descLabel = new("TextLabel")
    descLabel.FontFace = DESC_FONT
    descLabel.TextSize = 10
    descLabel.TextColor3 = Colors.SubText
    descLabel.TextXAlignment = Enum.TextXAlignment.Left
    descLabel.TextYAlignment = Enum.TextYAlignment.Top
    descLabel.TextWrapped = true
    descLabel.BackgroundTransparency = 1
    descLabel.ZIndex = 3
    descLabel.Parent = card

    local function setHeight(h)
        h = math.ceil(h)
        if registered and h == rowH then return end
        rowH = h
        row.Size = UDim2.new(0, W, 0, h)
        ctx.set_height(token, h)
        registered = true
    end

    local function relayout()
        if not alive then return end

        local textW = math.max(W - W_PAD * 2 - leftInset - (accessoryW > 0 and (accessoryW + 8) or 0), 20)
        local hasDesc = descText ~= nil and descText ~= ""
        local hasTitle = title ~= ""
        local textH = hasTitle and 13 or 0
        local descH = 0

        if hasDesc then
            descH = math.ceil(measureText(descText, DESC_FONT, 10, textW).Y)
            textH = textH + (hasTitle and 2 or 0) + descH
        end

        titleLabel.Visible = hasTitle
        titleLabel.Text = title
        titleLabel.Position = UDim2.fromOffset(W_PAD + leftInset, topInset + W_PADV)
        titleLabel.Size = UDim2.fromOffset(textW, 13)

        descLabel.Visible = hasDesc
        if hasDesc then
            descLabel.Text = descText
            descLabel.Position = UDim2.fromOffset(W_PAD + leftInset, topInset + W_PADV + (hasTitle and 15 or 0))
            descLabel.Size = UDim2.fromOffset(textW, descH)
        end

        local emptyHeader = (not hasTitle) and (not hasDesc) and accessoryW == 0

        if emptyHeader then
            headerH = topInset
            bodyY = topInset + W_PADV
        else
            headerH = math.max(26, topInset + W_PADV * 2 + textH)
            bodyY = headerH - 3
        end

        iconImage.Position = UDim2.fromOffset(W_PAD, topInset + W_PADV - 0.5)

        if cfg.onLayout then
            cfg.onLayout(headerH, bodyY, W)
        end

        local total = headerH
        if bodyH > 0 then
            total = bodyY + bodyH + W_PADV
        elseif emptyHeader then
            total = math.max(headerH, 1)
        end

        setHeight(total)
    end

    local function applyState(instant)
        if not alive then return end

        local bg, bgT, st, stT = Colors.CardDeep, 0.38, Colors.Stroke, 0.3
        if tint then
            bg, bgT, st, stT = tint, 0.55, tint, 0.45
        end

        local textT = 0.1
        if base.Locked then
            bgT = math.min(bgT + 0.2, 0.92)
            stT = math.min(stT + 0.25, 0.95)
            textT = 0.55
        elseif hovering and cfg.hover ~= false then
            bgT = math.max(bgT - 0.15, 0)
            if tint then
                stT = 0.15
            else
                st, stT = Colors.StrokeHot, 0.1
            end
        end

        setProps(card, {BackgroundColor3 = bg, BackgroundTransparency = bgT}, instant)
        setProps(cardStroke, {Color = st, Transparency = stT}, instant)
        setProps(titleLabel, {TextColor3 = Colors.Text, TextTransparency = textT}, instant)
        setProps(descLabel, {TextColor3 = Colors.SubText, TextTransparency = base.Locked and 0.45 or 0}, instant)
        setProps(iconImage, {ImageColor3 = Colors.AccentSoft, ImageTransparency = base.Locked and 0.5 or 0}, instant)

        if cfg.onState then cfg.onState(base.Locked, instant) end
    end

    card.MouseEnter:Connect(function()
        hovering = true
        applyState()
    end)

    card.MouseLeave:Connect(function()
        hovering = false
        applyState()
    end)

    local unhook = addThemeHook(function()
        applyState(true)
        if cfg.onTheme then cfg.onTheme() end
    end)

    ----------------------------------------------------------------
    -- internals ให้ element แต่ละตัวใช้
    ----------------------------------------------------------------
    base.row, base.card, base.stroke = row, card, cardStroke
    base.titleLabel, base.descLabel, base.iconImage = titleLabel, descLabel, iconImage
    base.Frame, base.ElementFrame = row, row

    function base.IsAlive() return alive end
    function base.getWidth() return W end
    function base.getHeaderH() return headerH end
    function base.getBodyY() return bodyY end
    function base.relayout() relayout() end
    function base.applyState(instant) applyState(instant) end
    function base.isHover() return hovering end

    function base.setAccessory(w)
        accessoryW = w or 0
        relayout()
    end

    function base.setBody(h)
        bodyH = h or 0
        relayout()
    end

    function base.setLeftInset(v)
        leftInset = v or 0
        relayout()
    end

    function base.setTopInset(v)
        topInset = v or 0
        relayout()
    end

    function base.setIcon(name)
        local img = iconAsset(name)
        iconImage.Image = img
        iconImage.Visible = img ~= ""
        leftInset = img ~= "" and 20 or 0
        relayout()
    end

    function base.setTint(c)
        tint = c
        applyState()
    end

    function base.setWidth(w)
        W = w
        row.Size = UDim2.new(0, W, 0, rowH)
        relayout()
    end

    -- ลงทะเบียน Flag (ให้ ConfigManager เซฟ/โหลดได้)
    function base.register(flag, kind, getter, setter)
        base.Flag = flag
        base._cfg = {kind = kind, get = getter, set = setter}
        if flag ~= nil then
            Library._elements[flag] = base
        end
    end

    ----------------------------------------------------------------
    -- public (ชื่อตาม WindUI)
    ----------------------------------------------------------------
    function base:SetTitle(text)
        if not alive then return end
        title = L(tostring(text))
        relayout()
    end

    function base:SetDesc(text)
        if not alive then return end
        descText = text ~= nil and L(tostring(text)) or nil
        relayout()
    end

    function base:Lock()
        if not alive or self.Locked then return end
        self.Locked = true
        applyState()
    end

    function base:Unlock()
        if not alive or not self.Locked then return end
        self.Locked = false
        applyState()
    end

    function base:Highlight()
        if not alive then return end

        task.spawn(function()
            for _ = 1, 2 do
                if not alive then return end
                tween(card, quintOut(0.25), {BackgroundColor3 = Colors.Accent, BackgroundTransparency = 0.45})
                tween(cardStroke, quintOut(0.25), {Color = Colors.Accent, Transparency = 0})
                task.wait(0.35)

                if not alive then return end
                applyState()
                task.wait(0.3)
            end
        end)
    end

    function base:Destroy()
        if not alive then return end
        alive = false
        unhook()
        Library._wind_all[token] = nil

        if self.Flag ~= nil and Library._elements[self.Flag] == self then
            Library._elements[self.Flag] = nil
        end

        if cfg.onDestroy then pcall(cfg.onDestroy) end

        ctx.set_height(token, nil)
        row:Destroy()
    end

    base.set_title = base.SetTitle
    base.set_desc  = base.SetDesc
    base.lock      = base.Lock
    base.unlock    = base.Unlock
    base.highlight = base.Highlight
    base.destroy   = base.Destroy

    -- element เรียกเมื่อสร้างเนื้อหาของตัวเองครบแล้ว: จัดเลย์เอาต์ครั้งแรก + เข้า group
    function base.finish()
        if pick(o, "Locked", "locked") == true then
            base.Locked = true
        end

        if cfg.icon ~= nil and cfg.icon ~= "" then
            local img = iconAsset(cfg.icon)
            if img ~= "" then
                iconImage.Image = img
                iconImage.Visible = true
                leftInset = 20
            end
        end

        if ctx.register_child then
            ctx.register_child(token, base.setWidth)   -- group แนวนอน: จะปรับความกว้างให้
        end

        applyState(true)
        relayout()
        return base
    end

    Library._wind_all[token] = base
    return base
end

----------------------------------------------------------------
-- Button
--   Title, Desc, Icon, IconAlign, IconColor, Color, Locked, LockedTitle,
--   Justify, Flag, Callback
--   :SetTitle :SetDesc :Lock :Unlock :Highlight :Destroy
----------------------------------------------------------------
Elements.Button = function(ctx, o)
    o = o or {}
    local token = nextToken()
    local W = ctx.width

    local title       = L(tostring(pick(o, "Title", "title") or "Button"))
    local descText    = pick(o, "Desc", "desc", "description")
    local iconName    = pick(o, "Icon", "icon")
    local iconLeft    = tostring(pick(o, "IconAlign", "icon_align", "iconalign") or "Right"):lower() == "left"
    local iconColor   = toColor3(pick(o, "IconColor", "icon_color", "iconcolor"))
    local tint        = toColor3(pick(o, "Color", "color"))
    local locked      = pick(o, "Locked", "locked") == true
    local lockedTitle = pick(o, "LockedTitle", "locked_title", "lockedtitle")
    local justify     = tostring(pick(o, "Justify", "justify") or "Between"):lower()
    local flag        = pick(o, "Flag", "flag")
    local callback    = pick(o, "Callback", "callback") or function() end

    if descText ~= nil then descText = L(tostring(descText)) end
    if justify ~= "between" and justify ~= "center" and justify ~= "left" and justify ~= "right" then
        justify = "between"
    end

    local PAD, PADV, ICON, GAP = 8, 7, 14, 6
    local button = {Type = "Button", Locked = locked, _token = token}
    local alive, hovering = true, false
    local rowH = 0

    local row = new("Frame")
    row.Name = "WindRow"
    row.BackgroundTransparency = 1
    row.BorderSizePixel = 0
    row.Size = UDim2.new(0, W, 0, 26)
    row.Parent = ctx.parent
    row.LayoutOrder = ctx.order()

    local card = new("TextButton")
    card.Name = "WindCard"
    card.Text = ""
    card.AutoButtonColor = false
    card.ClipsDescendants = true
    card.BorderSizePixel = 0
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.Position = UDim2.new(0.5, 0, 0.5, 0)
    card.Size = UDim2.new(1, 0, 1, 0)
    card.BackgroundColor3 = Colors.CardDeep
    card.BackgroundTransparency = 0.38
    card.Parent = row

    local cardCorner = new("UICorner")
    cardCorner.CornerRadius = UDim.new(0, 6)
    cardCorner.Parent = card

    local cardStroke = new("UIStroke")
    cardStroke.Color = Colors.Stroke
    cardStroke.Transparency = 0.3
    cardStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    cardStroke.Parent = card

    local pressScale = new("UIScale")
    pressScale.Parent = card

    local iconImage = new("ImageLabel")
    iconImage.BackgroundTransparency = 1
    iconImage.AnchorPoint = Vector2.new(0, 0.5)
    iconImage.Size = UDim2.fromOffset(ICON, ICON)
    iconImage.ZIndex = 3
    iconImage.Parent = card

    local titleLabel = new("TextLabel")
    titleLabel.FontFace = TITLE_FONT
    titleLabel.TextSize = 11
    titleLabel.TextColor3 = Colors.Text
    titleLabel.TextTransparency = 0.1
    titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    titleLabel.BackgroundTransparency = 1
    titleLabel.ZIndex = 3
    titleLabel.Parent = card

    local descLabel = new("TextLabel")
    descLabel.FontFace = DESC_FONT
    descLabel.TextSize = 10
    descLabel.TextColor3 = Colors.SubText
    descLabel.TextWrapped = true
    descLabel.TextYAlignment = Enum.TextYAlignment.Top
    descLabel.BackgroundTransparency = 1
    descLabel.ZIndex = 3
    descLabel.Parent = card

    local function applyState(instant)
        if not alive then return end

        local bg, bgT, st, stT = Colors.CardDeep, 0.38, Colors.Stroke, 0.3
        if tint then
            bg, bgT, st, stT = tint, 0.5, tint, 0.45
        end

        local textT, iconT = 0.1, 0
        if locked then
            bgT = math.min(bgT + 0.2, 0.92)
            stT = math.min(stT + 0.25, 0.95)
            textT, iconT = 0.55, 0.5
        elseif hovering then
            bgT = math.max(bgT - 0.18, 0)
            if tint then
                stT = 0.15
            else
                st, stT = Colors.StrokeHot, 0.1
            end
        end

        local iconTint = iconColor or (tint and Colors.Text or Colors.AccentSoft)
        setProps(card, {BackgroundColor3 = bg, BackgroundTransparency = bgT}, instant)
        setProps(cardStroke, {Color = st, Transparency = stT}, instant)
        setProps(titleLabel, {TextColor3 = Colors.Text, TextTransparency = textT}, instant)
        setProps(descLabel, {TextColor3 = Colors.SubText, TextTransparency = locked and 0.45 or 0}, instant)
        setProps(iconImage, {ImageColor3 = iconTint, ImageTransparency = iconT}, instant)
    end

    local function setHeight(h)
        if h == rowH and rowH ~= 0 then return end
        rowH = h
        row.Size = UDim2.new(0, W, 0, h)
        ctx.set_height(token, h)
    end

    local function layout()
        if not alive then return end

        local shownTitle = title
        if locked and lockedTitle then
            shownTitle = L(tostring(lockedTitle))
        end
        titleLabel.Text = shownTitle

        local img = iconAsset(iconName)
        if locked then
            local lockImg = resolveIcon("lock")
            if lockImg ~= "" then img = lockImg end
        end
        iconImage.Image = img

        local hasIcon = img ~= ""
        iconImage.Visible = hasIcon

        local hasDesc = descText ~= nil and descText ~= ""
        descLabel.Visible = hasDesc
        descLabel.Text = hasDesc and descText or ""

        local iconSpace = hasIcon and (ICON + GAP) or 0
        local avail = W - PAD * 2 - iconSpace

        local titleW = math.min(measureText(shownTitle, TITLE_FONT, 11).X, avail)
        local descW, descH = 0, 0
        if hasDesc then
            local b = measureText(descText, DESC_FONT, 10, avail)
            descW, descH = math.min(b.X, avail), math.ceil(b.Y)
        end

        local textW = math.min(math.max(titleW, descW) + 2, avail)
        local h = hasDesc and (PADV * 2 + 13 + 2 + descH) or 26

        local textX, iconX, boxW, align
        if justify == "between" then
            boxW = avail
            align = Enum.TextXAlignment.Left
            if iconLeft then
                iconX, textX = PAD, PAD + iconSpace
            else
                iconX, textX = W - PAD - ICON, PAD
            end
        else
            boxW = textW
            local groupW = iconSpace + textW
            local gx
            if justify == "center" then
                gx = math.floor((W - groupW) / 2)
                align = Enum.TextXAlignment.Center
            elseif justify == "left" then
                gx = PAD
                align = Enum.TextXAlignment.Left
            else
                gx = W - PAD - groupW
                align = Enum.TextXAlignment.Right
            end

            if iconLeft then
                iconX, textX = gx, gx + iconSpace
            else
                textX, iconX = gx, gx + textW + GAP
            end
        end

        iconImage.Position = UDim2.new(0, iconX, 0.5, 0)
        titleLabel.TextXAlignment = align
        titleLabel.Size = UDim2.fromOffset(boxW, 13)

        if hasDesc then
            titleLabel.AnchorPoint = Vector2.new(0, 0)
            titleLabel.Position = UDim2.fromOffset(textX, PADV)
            descLabel.TextXAlignment = align
            descLabel.Position = UDim2.fromOffset(textX, PADV + 15)
            descLabel.Size = UDim2.fromOffset(boxW, descH)
        else
            titleLabel.AnchorPoint = Vector2.new(0, 0.5)
            titleLabel.Position = UDim2.new(0, textX, 0.5, 0)
        end

        setHeight(math.ceil(h))
    end

    local function spawnRipple(x, y)
        local pos, size = card.AbsolutePosition, card.AbsoluteSize
        if size.X <= 0 or size.Y <= 0 then return end

        local dot = new("Frame")
        dot.AnchorPoint = Vector2.new(0.5, 0.5)
        dot.Position = UDim2.fromScale((x - pos.X) / size.X, (y - pos.Y) / size.Y)
        dot.Size = UDim2.fromOffset(0, 0)
        dot.BackgroundColor3 = tint and Colors.Text or Colors.Accent
        dot.BackgroundTransparency = 0.7
        dot.BorderSizePixel = 0
        dot.ZIndex = 2
        dot.Parent = card

        local dotCorner = new("UICorner")
        dotCorner.CornerRadius = UDim.new(1, 0)
        dotCorner.Parent = dot

        tween(dot, quintOut(0.55), {Size = UDim2.fromOffset(W * 2, W * 2), BackgroundTransparency = 1})
        task.delay(0.6, function()
            if dot then dot:Destroy() end
        end)
    end

    card.MouseEnter:Connect(function()
        hovering = true
        applyState()
    end)

    card.MouseLeave:Connect(function()
        hovering = false
        if not alive then return end
        tween(pressScale, quintOut(0.25), {Scale = 1})
        applyState()
    end)

    card.MouseButton1Down:Connect(function(x, y)
        if locked or not alive then return end
        tween(pressScale, quintOut(0.15), {Scale = 0.985})
        spawnRipple(x, y)
    end)

    card.MouseButton1Up:Connect(function()
        if not alive then return end
        tween(pressScale, quintOut(0.3), {Scale = 1})
    end)

    card.MouseButton1Click:Connect(function()
        if locked or not alive then return end
        callSafe(callback)
    end)

    local unhook = addThemeHook(function() applyState(true) end)

    function button:SetTitle(text)
        if not alive then return end
        title = L(tostring(text))
        layout()
    end

    function button:SetDesc(text)
        if not alive then return end
        descText = text ~= nil and L(tostring(text)) or nil
        layout()
    end

    function button:Lock()
        if not alive or locked then return end
        locked = true
        self.Locked = true
        layout()
        applyState()
    end

    function button:Unlock()
        if not alive or not locked then return end
        locked = false
        self.Locked = false
        layout()
        applyState()
    end

    function button:Highlight()
        if not alive then return end

        task.spawn(function()
            for _ = 1, 2 do
                if not alive then return end
                tween(card, quintOut(0.25), {BackgroundColor3 = Colors.Accent, BackgroundTransparency = 0.45})
                tween(cardStroke, quintOut(0.25), {Color = Colors.Accent, Transparency = 0})
                task.wait(0.35)

                if not alive then return end
                applyState()
                task.wait(0.3)
            end
        end)
    end

    function button:Destroy()
        if not alive then return end
        alive = false
        unhook()
        Library._wind_all[token] = nil

        if flag ~= nil and Library._buttons[flag] == self then
            Library._buttons[flag] = nil
        end

        ctx.set_height(token, nil)
        row:Destroy()
    end

    function button.setWidth(w)
        W = w
        row.Size = UDim2.new(0, W, 0, rowH)
        layout()
    end

    function button:SetCallback(fn)
        callback = fn or function() end
    end

    function button:Fire()
        if locked or not alive then return end
        callSafe(callback)
    end

    button.set_title = button.SetTitle
    button.set_desc  = button.SetDesc
    button.lock      = button.Lock
    button.unlock    = button.Unlock
    button.highlight = button.Highlight
    button.destroy   = button.Destroy
    button.Frame, button.ElementFrame = row, row

    if flag ~= nil then
        Library._buttons[flag] = button
    end

    if ctx.register_child then
        ctx.register_child(token, button.setWidth)
    end

    layout()
    applyState(true)
    Library._wind_all[token] = button
    return button
end

----------------------------------------------------------------
-- Toggle  (Type = "Toggle" | "Checkbox")
--   Title, Desc, Icon, Type, Value/Default, Locked, Flag, Callback
--   :Set(bool) :SetTitle :SetDesc :Lock :Unlock :Highlight :Destroy
----------------------------------------------------------------
Elements.Toggle = function(ctx, o)
    o = o or {}
    local callback = pick(o, "Callback", "callback")
    local flag = pick(o, "Flag", "flag")
    local isCheckbox = tostring(pick(o, "Type", "type") or "Toggle"):lower() == "checkbox"
    local value = pick(o, "Value", "Default", "value", "default") == true

    local switch, knob, box, fill
    local paint

    local base = makeBase(ctx, o, {
        kind = "Toggle",
        clickable = true,
        icon = pick(o, "Icon", "icon"),
        defaultTitle = "Toggle",
        onLayout = function(headerH, _, W)
            local y = math.floor(headerH / 2)
            if switch then switch.Position = UDim2.fromOffset(W - W_PAD, y) end
            if box then box.Position = UDim2.fromOffset(W - W_PAD, y) end
        end,
        onTheme = function()
            if paint then paint(true) end
        end,
    })

    local card = base.card

    if isCheckbox then
        box = new("Frame")
        box.AnchorPoint = Vector2.new(1, 0.5)
        box.Size = UDim2.fromOffset(15, 15)
        box.BorderSizePixel = 0
        box.BackgroundColor3 = Colors.Accent
        box.BackgroundTransparency = 0.86
        box.ZIndex = 3
        box.Parent = card

        local boxCorner = new("UICorner")
        boxCorner.CornerRadius = UDim.new(0, 4)
        boxCorner.Parent = box

        local boxStroke = new("UIStroke")
        boxStroke.Color = Colors.StrokeHot
        boxStroke.Transparency = 0.3
        boxStroke.Parent = box

        fill = new("Frame")
        fill.AnchorPoint = Vector2.new(0.5, 0.5)
        fill.Position = UDim2.new(0.5, 0, 0.5, 0)
        fill.Size = UDim2.fromOffset(0, 0)
        fill.BorderSizePixel = 0
        fill.BackgroundColor3 = Colors.Accent
        fill.BackgroundTransparency = 0.08
        fill.ZIndex = 4
        fill.Parent = box

        local fillCorner = new("UICorner")
        fillCorner.CornerRadius = UDim.new(0, 3)
        fillCorner.Parent = fill

        base.setAccessory(15)
    else
        switch = new("Frame")
        switch.AnchorPoint = Vector2.new(1, 0.5)
        switch.Size = UDim2.fromOffset(26, 13)
        switch.BorderSizePixel = 0
        switch.BackgroundColor3 = Color3.fromRGB(8, 8, 14)
        switch.BackgroundTransparency = 0.6
        switch.ZIndex = 3
        switch.Parent = card

        local switchCorner = new("UICorner")
        switchCorner.CornerRadius = UDim.new(0, 12)
        switchCorner.Parent = switch

        local switchStroke = new("UIStroke")
        switchStroke.Color = Colors.Stroke
        switchStroke.Transparency = 0.25
        switchStroke.Parent = switch

        knob = new("Frame")
        knob.AnchorPoint = Vector2.new(0, 0.5)
        knob.Position = UDim2.new(0, 2, 0.5, 0)
        knob.Size = UDim2.fromOffset(9, 9)
        knob.BorderSizePixel = 0
        knob.BackgroundColor3 = Colors.SubText
        knob.BackgroundTransparency = 0.1
        knob.ZIndex = 4
        knob.Parent = switch

        local knobCorner = new("UICorner")
        knobCorner.CornerRadius = UDim.new(0, 12)
        knobCorner.Parent = knob

        base.setAccessory(26)
    end

    paint = function(instant)
        if switch then
            setProps(switch, {
                BackgroundColor3 = value and Colors.Accent or Color3.fromRGB(8, 8, 14),
                BackgroundTransparency = value and 0.3 or 0.6,
            }, instant, quintOut(0.45))
            setProps(knob, {
                Position = value and UDim2.new(1, -11, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
                BackgroundColor3 = value and Colors.Background or Colors.SubText,
            }, instant, quintOut(0.35))
        else
            setProps(box, {
                BackgroundColor3 = Colors.Accent,
                BackgroundTransparency = value and 0.62 or 0.86,
            }, instant, quintOut(0.45))
            setProps(fill, {
                BackgroundColor3 = Colors.Accent,
                Size = value and UDim2.fromOffset(9, 9) or UDim2.fromOffset(0, 0),
            }, instant, quintOut(0.45))
        end
    end

    local function setValue(v, fire)
        value = v == true
        base.Value = value
        paint(false)
        if fire ~= false then callSafe(callback, value) end
    end

    card.MouseButton1Click:Connect(function()
        if base.Locked then return end
        setValue(not value)
    end)

    function base:Set(v)
        if not base.IsAlive() then return end
        setValue(v == true)
    end

    function base:GetValue() return value end

    base.Value = value
    paint(true)
    base.register(flag, "Toggle", function() return value end, function(v) setValue(v == true) end)
    return base.finish()
end

----------------------------------------------------------------
-- Slider
--   Title, Desc, Value = {Min, Max, Default}, Step, Locked, Flag, Callback,
--   Icons = {From, To}, Width (ไม่ใช้: แถบเต็มความกว้างการ์ด)
--   :Set :SetMin :SetMax :SetTitle :SetDesc :Lock :Unlock :Highlight :Destroy
----------------------------------------------------------------
Elements.Slider = function(ctx, o)
    o = o or {}
    local vt = pick(o, "Value", "value")
    local minV, maxV, def = 0, 100, nil

    if type(vt) == "table" then
        minV = vt.Min or vt.min or 0
        maxV = vt.Max or vt.max or 100
        def = vt.Default or vt.default
    elseif type(vt) == "number" then
        def = vt
    end
    def = def or pick(o, "Default", "default") or minV

    local step = tonumber(pick(o, "Step", "step")) or 1
    if step <= 0 then step = 1 end

    local callback = pick(o, "Callback", "callback")
    local flag = pick(o, "Flag", "flag")
    local icons = pick(o, "Icons", "icons")

    local stepText = string.format("%.6f", step)
    stepText = stepText:gsub("0+$", "")
    stepText = stepText:gsub("%.$", "")
    local fracPart = stepText:match("%.(%d+)")
    local decimals = fracPart and #fracPart or 0
    local mult = 10 ^ decimals

    local current
    local conns = {}
    local dragging = false
    local valueLabel, area, track, fill, knob

    local function snap(v)
        v = math.clamp(tonumber(v) or minV, minV, maxV)
        v = minV + math.floor((v - minV) / step + 0.5) * step
        v = math.clamp(v, minV, maxV)
        return math.floor(v * mult + 0.5) / mult
    end

    local function fmt(v)
        if decimals == 0 then return tostring(math.floor(v + 0.5)) end
        return string.format("%." .. decimals .. "f", v)
    end

    local base
    base = makeBase(ctx, o, {
        kind = "Slider",
        defaultTitle = "Slider",
        onLayout = function(headerH, bodyY, W)
            if valueLabel then valueLabel.Position = UDim2.fromOffset(W - W_PAD, math.floor(headerH / 2)) end
            if area then
                area.Position = UDim2.fromOffset(W_PAD, bodyY)
                area.Size = UDim2.fromOffset(W - W_PAD * 2, 14)
            end
        end,
        onTheme = function()
            if not track then return end
            track.BackgroundColor3 = Colors.Stroke
            fill.BackgroundColor3 = Colors.Accent
            knob.BackgroundColor3 = Colors.AccentSoft
            local g = fill:FindFirstChildOfClass("UIGradient")
            if g then
                g.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Colors.AccentSoft), ColorSequenceKeypoint.new(1, Colors.AccentDim)})
            end
        end,
        onDestroy = function()
            for _, c in ipairs(conns) do c:Disconnect() end
            if dragging then Library._blocking_drag = false end
        end,
    })

    local card = base.card

    valueLabel = new("TextLabel")
    valueLabel.FontFace = TITLE_FONT
    valueLabel.TextSize = 10
    valueLabel.TextColor3 = Colors.Text
    valueLabel.TextTransparency = 0.2
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.BackgroundTransparency = 1
    valueLabel.AnchorPoint = Vector2.new(1, 0.5)
    valueLabel.Size = UDim2.fromOffset(44, 13)
    valueLabel.ZIndex = 3
    valueLabel.Parent = card

    area = new("TextButton")
    area.Text = ""
    area.AutoButtonColor = false
    area.BackgroundTransparency = 1
    area.BorderSizePixel = 0
    area.ZIndex = 3
    area.Parent = card

    local inset = 0
    if type(icons) == "table" then
        local from, to = pick(icons, "From", "from"), pick(icons, "To", "to")
        inset = 16

        local function addIcon(name, left)
            local img = new("ImageLabel")
            img.BackgroundTransparency = 1
            img.AnchorPoint = Vector2.new(left and 0 or 1, 0.5)
            img.Position = UDim2.new(left and 0 or 1, 0, 0.5, 0)
            img.Size = UDim2.fromOffset(12, 12)
            img.ImageColor3 = Colors.SubText
            img.ZIndex = 4
            applyImage(img, name)
            img.Parent = area
        end

        if from then addIcon(from, true) end
        if to then addIcon(to, false) end
    end

    track = new("Frame")
    track.AnchorPoint = Vector2.new(0.5, 0.5)
    track.Position = UDim2.new(0.5, 0, 0.5, 0)
    track.Size = UDim2.new(1, -inset * 2, 0, 4)
    track.BackgroundColor3 = Colors.Stroke
    track.BackgroundTransparency = 0.5
    track.BorderSizePixel = 0
    track.ZIndex = 3
    track.Parent = area

    local trackCorner = new("UICorner")
    trackCorner.CornerRadius = UDim.new(0, 12)
    trackCorner.Parent = track

    fill = new("Frame")
    fill.AnchorPoint = Vector2.new(0, 0.5)
    fill.Position = UDim2.new(0, 0, 0.5, 0)
    fill.Size = UDim2.new(0.5, 0, 1, 0)
    fill.BackgroundColor3 = Colors.Accent
    fill.BackgroundTransparency = 0.05
    fill.BorderSizePixel = 0
    fill.ZIndex = 4
    fill.Parent = track

    local fillCorner = new("UICorner")
    fillCorner.CornerRadius = UDim.new(0, 3)
    fillCorner.Parent = fill

    local fillGradient = new("UIGradient")
    fillGradient.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Colors.AccentSoft), ColorSequenceKeypoint.new(1, Colors.AccentDim)})
    fillGradient.Parent = fill

    knob = new("Frame")
    knob.AnchorPoint = Vector2.new(1, 0.5)
    knob.Position = UDim2.new(1, 0, 0.5, 0)
    knob.Size = UDim2.fromOffset(8, 8)
    knob.BackgroundColor3 = Colors.AccentSoft
    knob.BorderSizePixel = 0
    knob.ZIndex = 5
    knob.Parent = fill

    local knobCorner = new("UICorner")
    knobCorner.CornerRadius = UDim.new(0, 12)
    knobCorner.Parent = knob

    local function refreshVisual(animate)
        local span = maxV - minV
        local ratio = span == 0 and 0 or (current - minV) / span
        valueLabel.Text = fmt(current)
        if animate then
            tween(fill, quintOut(0.25), {Size = UDim2.new(ratio, 0, 1, 0)})
        else
            fill.Size = UDim2.new(ratio, 0, 1, 0)
        end
    end

    local function setValue(v, fire, animate)
        local nv = snap(v)
        if nv == current then return end
        current = nv
        base.Value = current
        refreshVisual(animate)
        if fire ~= false then callSafe(callback, current) end
    end

    local function fromX(x)
        local size = track.AbsoluteSize.X
        if size <= 0 then return end
        local ratio = math.clamp((x - track.AbsolutePosition.X) / size, 0, 1)
        setValue(minV + (maxV - minV) * ratio, true, false)
    end

    area.InputBegan:Connect(function(input)
        if base.Locked or not isPointer(input) then return end
        dragging = true
        Library._blocking_drag = true
        fromX(input.Position.X)
    end)

    table.insert(conns, UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        fromX(input.Position.X)
    end))

    table.insert(conns, UserInputService.InputEnded:Connect(function(input)
        if dragging and isPointer(input) then
            dragging = false
            Library._blocking_drag = false
        end
    end))

    function base:Set(v)
        if not base.IsAlive() then return end
        setValue(v, true, true)
    end

    function base:SetMin(v)
        minV = tonumber(v) or minV
        if maxV <= minV then maxV = minV + step end
        current = snap(current)
        refreshVisual(true)
    end

    function base:SetMax(v)
        maxV = tonumber(v) or maxV
        if maxV <= minV then minV = maxV - step end
        current = snap(current)
        refreshVisual(true)
    end

    function base:GetValue() return current end

    current = snap(def)
    base.Value = current
    refreshVisual(false)
    base.setAccessory(44)
    base.setBody(14)

    base.register(flag, "Slider", function() return current end, function(v) setValue(v, true, true) end)
    return base.finish()
end

----------------------------------------------------------------
-- Input  (Type = "Input" | "Textarea")
--   Title, Desc, Value, Placeholder, Type, Icon / InputIcon, ClearTextOnFocus,
--   Locked, Flag, Callback(text)
--   :Set(text) :SetTitle :SetDesc :Lock :Unlock :Highlight :Destroy
----------------------------------------------------------------
Elements.Input = function(ctx, o)
    o = o or {}
    local callback = pick(o, "Callback", "callback")
    local flag = pick(o, "Flag", "flag")
    local itype = tostring(pick(o, "Type", "type") or "Input"):lower()
    local multiline = itype == "textarea"
    local placeholder = L(tostring(pick(o, "Placeholder", "placeholder") or ""))
    local clearOnFocus = pick(o, "ClearTextOnFocus", "cleartextonfocus") == true
    local inputIcon = pick(o, "InputIcon", "Icon", "inputicon", "icon")
    local value = pick(o, "Value", "Default", "value", "default")
    value = value ~= nil and tostring(value) or ""

    local FIELD_H = multiline and 62 or 22
    local field, fieldStroke, box

    local base
    base = makeBase(ctx, o, {
        kind = "Input",
        defaultTitle = "",
        onLayout = function(_, bodyY, W)
            if field then
                field.Position = UDim2.fromOffset(W_PAD, bodyY)
                field.Size = UDim2.fromOffset(W - W_PAD * 2, FIELD_H)
            end
        end,
        onTheme = function()
            if field then
                field.BackgroundColor3 = Colors.Card
                fieldStroke.Color = box and box:IsFocused() and Colors.Accent or Colors.Stroke
                box.TextColor3 = Colors.Text
                box.PlaceholderColor3 = Colors.SubText
            end
        end,
    })

    field = new("Frame")
    field.BackgroundColor3 = Colors.Card
    field.BackgroundTransparency = 0.2
    field.BorderSizePixel = 0
    field.ZIndex = 3
    field.Parent = base.card

    local fieldCorner = new("UICorner")
    fieldCorner.CornerRadius = UDim.new(0, 5)
    fieldCorner.Parent = field

    fieldStroke = new("UIStroke")
    fieldStroke.Color = Colors.Stroke
    fieldStroke.Transparency = 0.25
    fieldStroke.Parent = field

    local textLeft = 8
    local iconAssetId = iconAsset(inputIcon)
    if iconAssetId ~= "" then
        local ic = new("ImageLabel")
        ic.BackgroundTransparency = 1
        ic.Image = iconAssetId
        ic.ImageColor3 = Colors.SubText
        ic.Size = UDim2.fromOffset(12, 12)
        ic.AnchorPoint = Vector2.new(0, multiline and 0 or 0.5)
        ic.Position = UDim2.new(0, 7, multiline and 0 or 0.5, multiline and 6 or 0)
        ic.ZIndex = 4
        ic.Parent = field
        textLeft = 25
    end

    box = new("TextBox")
    box.BackgroundTransparency = 1
    box.FontFace = DESC_FONT
    box.TextSize = 11
    box.TextColor3 = Colors.Text
    box.PlaceholderText = placeholder
    box.PlaceholderColor3 = Colors.SubText
    box.Text = value
    box.ClearTextOnFocus = clearOnFocus
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.TextYAlignment = multiline and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center
    box.MultiLine = multiline
    box.TextWrapped = multiline
    box.TextTruncate = multiline and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd
    box.Size = UDim2.new(1, -(textLeft + 8), 1, multiline and -10 or 0)
    box.Position = UDim2.new(0, textLeft, 0, multiline and 5 or 0)
    box.ZIndex = 4
    box.Parent = field

    box.Focused:Connect(function()
        if base.Locked then
            box:ReleaseFocus()
            return
        end
        tween(fieldStroke, quintOut(0.2), {Color = Colors.Accent, Transparency = 0.1})
    end)

    box.FocusLost:Connect(function()
        tween(fieldStroke, quintOut(0.2), {Color = Colors.Stroke, Transparency = 0.25})
        if base.Locked then
            box.Text = value
            return
        end
        value = box.Text
        base.Value = value
        callSafe(callback, value)
    end)

    local function setText(text, fire)
        value = tostring(text == nil and "" or text)
        base.Value = value
        box.Text = value
        if fire ~= false then callSafe(callback, value) end
    end

    function base:Set(text)
        if not base.IsAlive() then return end
        setText(text, true)
    end

    function base:GetValue() return value end

    function base:SetPlaceholder(text)
        box.PlaceholderText = L(tostring(text))
    end

    base.Value = value
    base.setBody(FIELD_H)
    base.register(flag, "Input", function() return value end, function(v) setText(v, true) end)
    return base.finish()
end

----------------------------------------------------------------
-- Dropdown
--   Title, Desc, Values, Value, Multi, AllowNone, SearchBarEnabled, Locked,
--   Flag, Callback(selected)
--   :Select(value|table) :Refresh(values) :Open :Close :SetTitle :SetDesc
--   :Lock :Unlock :Highlight :Destroy
----------------------------------------------------------------
Elements.Dropdown = function(ctx, o)
    o = o or {}
    local callback = pick(o, "Callback", "callback")
    local flag = pick(o, "Flag", "flag")
    local multi = pick(o, "Multi", "multi") == true
    local allowNone = pick(o, "AllowNone", "allownone") == true
    local searchEnabled = pick(o, "SearchBarEnabled", "searchbarenabled", "SearchBar") == true

    local FIELD_H, ITEM_H, MAX_ROWS = 22, 22, 5
    local items, visible, selected = {}, {}, {}
    local itemButtons = {}
    local isOpen, query = false, ""
    local listTotal = 0

    local field, fieldLabel, chevron, listFrame, searchBox, scroll, chevronIsImage

    local function normalize(values)
        local out, seen = {}, {}
        for _, v in ipairs(values or {}) do
            local it
            if type(v) == "table" then
                local t = pick(v, "Title", "title") or v[1]
                if t ~= nil then
                    it = {Title = tostring(t), Icon = pick(v, "Icon", "icon"), Callback = pick(v, "Callback", "callback")}
                end
            elseif v ~= nil then
                it = {Title = tostring(v)}
            end

            if it and not seen[it.Title] then
                seen[it.Title] = true
                table.insert(out, it)
            end
        end
        return out
    end

    local function selectedList()
        local out = {}
        for _, it in ipairs(items) do
            if selected[it.Title] then table.insert(out, it.Title) end
        end
        return out
    end

    local base
    base = makeBase(ctx, o, {
        kind = "Dropdown",
        defaultTitle = "Dropdown",
        hover = false,
        onLayout = function(_, bodyY, W)
            if field then
                field.Position = UDim2.fromOffset(W_PAD, bodyY)
                field.Size = UDim2.fromOffset(W - W_PAD * 2, FIELD_H)
            end
            if listFrame then
                listFrame.Position = UDim2.fromOffset(W_PAD, bodyY + FIELD_H + 4)
                listFrame.Size = UDim2.fromOffset(W - W_PAD * 2, listTotal)
                listFrame.Visible = isOpen
            end
        end,
    })

    local card = base.card

    local function repaintItems()
        for title, entry in pairs(itemButtons) do
            local on = selected[title] == true
            entry.button.BackgroundColor3 = Colors.Accent
            entry.button.BackgroundTransparency = on and 0.82 or 1
            entry.label.TextColor3 = on and Colors.Accent or Colors.Text
            entry.label.TextTransparency = on and 0 or 0.15
            if entry.check then
                entry.check.ImageColor3 = Colors.Accent
                entry.check.Visible = on
            end
        end
    end

    local function updateFieldText()
        local list = selectedList()
        if #list == 0 then
            fieldLabel.Text = Language.DropdownNone
            fieldLabel.TextTransparency = 0.5
        else
            fieldLabel.Text = table.concat(list, ", ")
            fieldLabel.TextTransparency = 0.1
        end
    end

    local function currentValue()
        local list = selectedList()
        if multi then return list end
        return list[1]
    end

    local function applyBody()
        local h = FIELD_H
        listTotal = 0

        if isOpen then
            local rows = math.min(math.max(#visible, 1), MAX_ROWS)
            local listH = rows * ITEM_H + (rows - 1) * 2 + 8
            listTotal = (searchEnabled and 26 or 0) + listH
            h = FIELD_H + 4 + listTotal
        end

        if scroll then
            scroll.Position = UDim2.fromOffset(0, searchEnabled and 26 or 0)
            scroll.Size = UDim2.new(1, 0, 1, searchEnabled and -26 or 0)
        end

        base.setBody(h)
    end

    local function rebuild()
        for _, c in ipairs(scroll:GetChildren()) do
            if c:IsA("TextButton") or c:IsA("TextLabel") then c:Destroy() end
        end
        itemButtons = {}
        visible = {}

        local q = query:lower()
        for _, it in ipairs(items) do
            if q == "" or it.Title:lower():find(q, 1, true) then
                table.insert(visible, it)
            end
        end

        if #visible == 0 then
            local empty = new("TextLabel")
            empty.BackgroundTransparency = 1
            empty.Size = UDim2.new(1, 0, 0, ITEM_H)
            empty.FontFace = DESC_FONT
            empty.TextSize = 10
            empty.TextColor3 = Colors.SubText
            empty.Text = "No results"
            empty.ZIndex = 5
            empty.Parent = scroll
        end

        local fire
        for i, it in ipairs(visible) do
            local btn = new("TextButton")
            btn.Text = ""
            btn.AutoButtonColor = false
            btn.BorderSizePixel = 0
            btn.BackgroundColor3 = Colors.Accent
            btn.BackgroundTransparency = 1
            btn.Size = UDim2.new(1, 0, 0, ITEM_H)
            btn.LayoutOrder = i
            btn.ZIndex = 5
            btn.Parent = scroll

            local btnCorner = new("UICorner")
            btnCorner.CornerRadius = UDim.new(0, 4)
            btnCorner.Parent = btn

            local xInset = 8
            local iconId = iconAsset(it.Icon)
            if iconId ~= "" then
                local ic = new("ImageLabel")
                ic.BackgroundTransparency = 1
                ic.Image = iconId
                ic.ImageColor3 = Colors.SubText
                ic.AnchorPoint = Vector2.new(0, 0.5)
                ic.Position = UDim2.new(0, 7, 0.5, 0)
                ic.Size = UDim2.fromOffset(12, 12)
                ic.ZIndex = 6
                ic.Parent = btn
                xInset = 25
            end

            local label = new("TextLabel")
            label.BackgroundTransparency = 1
            label.FontFace = TITLE_FONT
            label.TextSize = 11
            label.TextColor3 = Colors.Text
            label.TextTransparency = 0.15
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.TextTruncate = Enum.TextTruncate.AtEnd
            label.Text = it.Title
            label.Position = UDim2.fromOffset(xInset, 0)
            label.Size = UDim2.new(1, -(xInset + 22), 1, 0)
            label.ZIndex = 6
            label.Parent = btn

            local check
            local checkId = resolveIcon("check")
            if checkId ~= "" then
                check = new("ImageLabel")
                check.BackgroundTransparency = 1
                check.Image = checkId
                check.ImageColor3 = Colors.Accent
                check.AnchorPoint = Vector2.new(1, 0.5)
                check.Position = UDim2.new(1, -7, 0.5, 0)
                check.Size = UDim2.fromOffset(12, 12)
                check.ZIndex = 6
                check.Visible = false
                check.Parent = btn
            end

            itemButtons[it.Title] = {button = btn, label = label, check = check}

            btn.MouseEnter:Connect(function()
                if not selected[it.Title] then
                    tween(btn, quintOut(0.15), {BackgroundTransparency = 0.9})
                end
            end)

            btn.MouseLeave:Connect(function()
                if not selected[it.Title] then
                    tween(btn, quintOut(0.15), {BackgroundTransparency = 1})
                end
            end)

            btn.MouseButton1Click:Connect(function()
                if base.Locked then return end
                if base._choose then base._choose(it) end
            end)
        end

        repaintItems()
        applyBody()
    end

    local function setOpen(state)
        if state and base.Locked then return end
        isOpen = state == true

        if chevron then
            tween(chevron, quintOut(0.25), {Rotation = isOpen and 180 or 0})
        end

        if isOpen then
            query = ""
            if searchBox then searchBox.Text = "" end
            rebuild()
        else
            applyBody()
        end
    end

    local function fireCallbacks(item)
        local list = selectedList()
        if multi then
            callSafe(callback, list)
        else
            callSafe(callback, list[1])
        end
        if item and item.Callback then callSafe(item.Callback) end
    end

    function base._choose(it)
        local t = it.Title

        if multi then
            if selected[t] then
                if not allowNone and #selectedList() <= 1 then return end
                selected[t] = nil
            else
                selected[t] = true
            end
        else
            if selected[t] then
                if not allowNone then
                    setOpen(false)
                    return
                end
                selected = {}
            else
                selected = {[t] = true}
            end
        end

        base.Value = currentValue()
        updateFieldText()
        repaintItems()
        if not multi then setOpen(false) end
        fireCallbacks(it)
    end

    -- field (ปุ่มแสดงค่าที่เลือก)
    field = new("TextButton")
    field.Text = ""
    field.AutoButtonColor = false
    field.BackgroundColor3 = Colors.Card
    field.BackgroundTransparency = 0.2
    field.BorderSizePixel = 0
    field.ZIndex = 3
    field.Parent = card

    local fieldCorner = new("UICorner")
    fieldCorner.CornerRadius = UDim.new(0, 5)
    fieldCorner.Parent = field

    local fieldStroke = new("UIStroke")
    fieldStroke.Color = Colors.Stroke
    fieldStroke.Transparency = 0.25
    fieldStroke.Parent = field

    fieldLabel = new("TextLabel")
    fieldLabel.BackgroundTransparency = 1
    fieldLabel.FontFace = TITLE_FONT
    fieldLabel.TextSize = 11
    fieldLabel.TextColor3 = Colors.Text
    fieldLabel.TextXAlignment = Enum.TextXAlignment.Left
    fieldLabel.TextTruncate = Enum.TextTruncate.AtEnd
    fieldLabel.Position = UDim2.fromOffset(8, 0)
    fieldLabel.Size = UDim2.new(1, -30, 1, 0)
    fieldLabel.ZIndex = 4
    fieldLabel.Parent = field

    local chevId = resolveIcon("chevron-down")
    if chevId ~= "" then
        chevron = new("ImageLabel")
        chevron.Image = chevId
        chevron.ImageColor3 = Colors.SubText
    else
        chevron = new("TextLabel")
        chevron.Text = "v"
        chevron.FontFace = BOLD_FONT
        chevron.TextSize = 10
        chevron.TextColor3 = Colors.SubText
    end
    chevron.BackgroundTransparency = 1
    chevron.AnchorPoint = Vector2.new(0.5, 0.5)
    chevron.Position = UDim2.new(1, -13, 0.5, 0)
    chevron.Size = UDim2.fromOffset(12, 12)
    chevron.ZIndex = 4
    chevron.Parent = field

    field.MouseEnter:Connect(function()
        if not base.Locked then tween(fieldStroke, quintOut(0.15), {Color = Colors.StrokeHot, Transparency = 0.1}) end
    end)
    field.MouseLeave:Connect(function()
        tween(fieldStroke, quintOut(0.2), {Color = Colors.Stroke, Transparency = 0.25})
    end)
    field.MouseButton1Click:Connect(function()
        if base.Locked then return end
        setOpen(not isOpen)
    end)

    -- list
    listFrame = new("Frame")
    listFrame.BackgroundColor3 = Colors.Card
    listFrame.BackgroundTransparency = 0.1
    listFrame.BorderSizePixel = 0
    listFrame.ClipsDescendants = true
    listFrame.Visible = false
    listFrame.ZIndex = 4
    listFrame.Parent = card

    local listCorner = new("UICorner")
    listCorner.CornerRadius = UDim.new(0, 5)
    listCorner.Parent = listFrame

    local listStroke = new("UIStroke")
    listStroke.Color = Colors.Stroke
    listStroke.Transparency = 0.25
    listStroke.Parent = listFrame

    if searchEnabled then
        searchBox = new("TextBox")
        searchBox.BackgroundTransparency = 1
        searchBox.FontFace = DESC_FONT
        searchBox.TextSize = 11
        searchBox.TextColor3 = Colors.Text
        searchBox.PlaceholderText = "Search..."
        searchBox.PlaceholderColor3 = Colors.SubText
        searchBox.Text = ""
        searchBox.ClearTextOnFocus = false
        searchBox.TextXAlignment = Enum.TextXAlignment.Left
        searchBox.Position = UDim2.fromOffset(8, 2)
        searchBox.Size = UDim2.new(1, -16, 0, 22)
        searchBox.ZIndex = 6
        searchBox.Parent = listFrame

        searchBox:GetPropertyChangedSignal("Text"):Connect(function()
            query = searchBox.Text
            rebuild()
        end)
    end

    scroll = new("ScrollingFrame")
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 2
    scroll.ScrollBarImageColor3 = Colors.AccentSoft
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.ZIndex = 5
    scroll.Parent = listFrame

    local scrollLayout = new("UIListLayout")
    scrollLayout.Padding = UDim.new(0, 2)
    scrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
    scrollLayout.Parent = scroll

    local scrollPad = new("UIPadding")
    scrollPad.PaddingTop = UDim.new(0, 4)
    scrollPad.PaddingBottom = UDim.new(0, 4)
    scrollPad.PaddingLeft = UDim.new(0, 4)
    scrollPad.PaddingRight = UDim.new(0, 4)
    scrollPad.Parent = scroll

    -- API
    local function applySelection(value)
        selected = {}
        local known = {}
        for _, it in ipairs(items) do known[it.Title] = true end

        if type(value) == "table" then
            for _, v in ipairs(value) do
                if known[tostring(v)] then selected[tostring(v)] = true end
                if not multi then break end
            end
        elseif value ~= nil and value ~= "" and known[tostring(value)] then
            selected[tostring(value)] = true
        end
    end

    function base:Select(value)
        if not base.IsAlive() then return end
        applySelection(value)
        base.Value = currentValue()
        updateFieldText()
        repaintItems()
        fireCallbacks(nil)
    end

    base.Set = base.Select

    function base:Refresh(values)
        if not base.IsAlive() then return end
        items = normalize(values)

        for title in pairs(selected) do
            local found = false
            for _, it in ipairs(items) do
                if it.Title == title then found = true break end
            end
            if not found then selected[title] = nil end
        end

        base.Value = currentValue()
        updateFieldText()
        if isOpen then rebuild() end
    end

    function base:Open() setOpen(true) end
    function base:Close() setOpen(false) end
    function base:GetValue() return currentValue() end

    local prevLock = base.Lock
    function base:Lock()
        prevLock(self)
        setOpen(false)
    end

    base.lock = base.Lock

    items = normalize(pick(o, "Values", "values"))
    applySelection(pick(o, "Value", "Default", "value", "default"))
    base.Value = currentValue()
    updateFieldText()

    local themeUnhook = addThemeHook(function()
        field.BackgroundColor3 = Colors.Card
        fieldStroke.Color = Colors.Stroke
        fieldLabel.TextColor3 = Colors.Text
        chevron[chevron:IsA("ImageLabel") and "ImageColor3" or "TextColor3"] = Colors.SubText
        listFrame.BackgroundColor3 = Colors.Card
        listStroke.Color = Colors.Stroke
        scroll.ScrollBarImageColor3 = Colors.AccentSoft
        repaintItems()
    end)

    local prevDestroy = base.Destroy
    function base:Destroy()
        themeUnhook()
        prevDestroy(self)
    end
    base.destroy = base.Destroy

    base.setBody(FIELD_H)
    base.register(flag, "Dropdown", currentValue, function(v)
        applySelection(v)
        base.Value = currentValue()
        updateFieldText()
        repaintItems()
        fireCallbacks(nil)
    end)
    return base.finish()
end

----------------------------------------------------------------
-- Paragraph
--   Title, Desc, Color, Image, ImageSize, Thumbnail, ThumbnailSize, Locked,
--   Buttons = {{Title, Icon, Callback, Variant}}
--   :SetTitle :SetDesc :Lock :Unlock :Destroy
----------------------------------------------------------------
Elements.Paragraph = function(ctx, o)
    o = o or {}
    local tint = namedColor(pick(o, "Color", "color"))
    local image = pick(o, "Image", "image")
    local imageSize = tonumber(pick(o, "ImageSize", "imagesize")) or 22
    local thumb = pick(o, "Thumbnail", "thumbnail")
    local thumbSize = tonumber(pick(o, "ThumbnailSize", "thumbnailsize")) or 80
    local buttons = pick(o, "Buttons", "buttons")

    local imageLabel, thumbLabel, holder, stack
    local hasButtons = type(buttons) == "table" and #buttons > 0

    local base
    base = makeBase(ctx, o, {
        kind = "Paragraph",
        defaultTitle = "Paragraph",
        hover = false,
        tint = tint,
        onLayout = function(_, bodyY, W)
            if thumbLabel then
                thumbLabel.Size = UDim2.fromOffset(W - W_PAD * 2, thumbSize)
            end
            if holder then
                holder.Position = UDim2.fromOffset(W_PAD, bodyY)
                if stack and stack.width ~= W - W_PAD * 2 then
                    stack.set_width(W - W_PAD * 2)
                end
            end
        end,
    })

    base.titleLabel.FontFace = BOLD_FONT
    base.titleLabel.TextSize = 12

    if thumb ~= nil and thumb ~= "" then
        thumbLabel = new("ImageLabel")
        thumbLabel.BackgroundColor3 = Colors.Card
        thumbLabel.BackgroundTransparency = 0.3
        thumbLabel.BorderSizePixel = 0
        thumbLabel.ScaleType = Enum.ScaleType.Crop
        thumbLabel.Position = UDim2.fromOffset(W_PAD, W_PADV)
        thumbLabel.Size = UDim2.fromOffset(base.getWidth() - W_PAD * 2, thumbSize)
        thumbLabel.ZIndex = 3
        applyImage(thumbLabel, thumb)
        thumbLabel.Parent = base.card

        local thumbCorner = new("UICorner")
        thumbCorner.CornerRadius = UDim.new(0, 6)
        thumbCorner.Parent = thumbLabel

        base.setTopInset(thumbSize + 6)
    end

    if image ~= nil and image ~= "" then
        imageLabel = new("ImageLabel")
        imageLabel.BackgroundTransparency = 1
        imageLabel.Size = UDim2.fromOffset(imageSize, imageSize)
        imageLabel.Position = UDim2.fromOffset(W_PAD, W_PADV + (thumbLabel and (thumbSize + 6) or 0))
        imageLabel.ScaleType = Enum.ScaleType.Fit
        imageLabel.ZIndex = 3
        if pick(o, "IconThemed", "iconthemed") == true then
            imageLabel.ImageColor3 = Colors.AccentSoft
        end
        applyImage(imageLabel, image)
        imageLabel.Parent = base.card
        base.setLeftInset(imageSize + 8)
    end

    if hasButtons then
        holder = new("Frame")
        holder.BackgroundTransparency = 1
        holder.BorderSizePixel = 0
        holder.ZIndex = 3
        holder.Parent = base.card

        stack = makeStackCtx(holder, base.getWidth() - W_PAD * 2, #buttons <= 2 and "horizontal" or "vertical", 6, function(total)
            base.setBody(total)
        end)

        for _, b in ipairs(buttons) do
            local variant = tostring(pick(b, "Variant", "variant") or "Secondary"):lower()
            Elements.Button(stack, {
                Title = pick(b, "Title", "title") or "Button",
                Icon = pick(b, "Icon", "icon"),
                Callback = pick(b, "Callback", "callback"),
                Justify = "Center",
                Color = variant == "primary" and Colors.Accent or nil,
            })
        end
    end

    return base.finish()
end

----------------------------------------------------------------
-- Keybind
--   Title, Desc, Value ("G"), Locked, Flag, Callback(keyName)
--   (Callback ยิงทั้งตอนเปลี่ยนปุ่ม และตอนกดปุ่มที่ผูกไว้)
--   :Set("X" | Enum.KeyCode.X) :SetTitle :SetDesc :Lock :Unlock :Destroy
----------------------------------------------------------------
Elements.Keybind = function(ctx, o)
    o = o or {}
    local callback = pick(o, "Callback", "callback")
    local flag = pick(o, "Flag", "flag")
    local value = tostring(pick(o, "Value", "Default", "value", "default") or "F")
    local listening = false
    local conns = {}
    local chip, chipLabel, chipStroke

    local base
    base = makeBase(ctx, o, {
        kind = "Keybind",
        clickable = true,
        defaultTitle = "Keybind",
        onLayout = function(headerH, _, W)
            if chip then chip.Position = UDim2.fromOffset(W - W_PAD, math.floor(headerH / 2)) end
        end,
        onDestroy = function()
            for _, c in ipairs(conns) do c:Disconnect() end
            if listening then Library._choosing_keybind = false end
        end,
    })

    chip = new("Frame")
    chip.AnchorPoint = Vector2.new(1, 0.5)
    chip.BackgroundColor3 = Colors.Accent
    chip.BackgroundTransparency = 0.65
    chip.BorderSizePixel = 0
    chip.ZIndex = 3
    chip.Parent = base.card

    local chipCorner = new("UICorner")
    chipCorner.CornerRadius = UDim.new(0, 4)
    chipCorner.Parent = chip

    chipStroke = new("UIStroke")
    chipStroke.Color = Colors.Accent
    chipStroke.Transparency = 1
    chipStroke.Parent = chip

    chipLabel = new("TextLabel")
    chipLabel.BackgroundTransparency = 1
    chipLabel.FontFace = BOLD_FONT
    chipLabel.TextSize = 10
    chipLabel.TextColor3 = Colors.AccentSoft
    chipLabel.Size = UDim2.new(1, 0, 1, 0)
    chipLabel.ZIndex = 4
    chipLabel.Parent = chip

    local function refreshChip()
        local text = listening and "..." or value
        chipLabel.Text = text
        chipLabel.TextColor3 = Colors.AccentSoft
        chip.BackgroundColor3 = Colors.Accent
        chipStroke.Color = Colors.Accent
        chipStroke.Transparency = listening and 0.2 or 1

        local w = math.max(24, math.ceil(measureText(text, BOLD_FONT, 10).X) + 12)
        chip.Size = UDim2.fromOffset(w, 17)
        base.setAccessory(w)
    end

    local function setValue(v, fire)
        local name = v
        if typeof(v) == "EnumItem" then name = v.Name end
        value = tostring(name)
        base.Value = value
        refreshChip()
        if fire ~= false then callSafe(callback, value) end
    end

    base.card.MouseButton1Click:Connect(function()
        if base.Locked then return end

        if listening then
            listening = false
            Library._choosing_keybind = false
            refreshChip()
            return
        end

        listening = true
        Library._choosing_keybind = true
        refreshChip()

        local c
        c = UserInputService.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
            c:Disconnect()

            listening = false
            Library._choosing_keybind = false

            if input.KeyCode ~= Enum.KeyCode.Escape and input.KeyCode ~= Enum.KeyCode.Unknown then
                setValue(input.KeyCode.Name, true)
            else
                refreshChip()
            end
        end)
    end)

    table.insert(conns, UserInputService.InputBegan:Connect(function(input, processed)
        if processed or listening or base.Locked then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if input.KeyCode.Name == value then
            callSafe(callback, value)
        end
    end))

    function base:Set(v)
        if not base.IsAlive() then return end
        setValue(v, true)
    end

    function base:GetValue() return value end

    local themeUnhook = addThemeHook(refreshChip)
    local prevDestroy = base.Destroy
    function base:Destroy()
        themeUnhook()
        prevDestroy(self)
    end
    base.destroy = base.Destroy

    base.Value = value
    refreshChip()
    base.register(flag, "Keybind", function() return value end, function(v) setValue(v, true) end)
    return base.finish()
end

----------------------------------------------------------------
-- Colorpicker
--   Title, Desc, Default (Color3), Transparency (ถ้าใส่จะมีแถบความโปร่งใส),
--   Locked, Flag, Callback(color, transparency)
--   :Set(color, transparency) / :Update :SetTitle :SetDesc :Lock :Unlock :Destroy
----------------------------------------------------------------
Elements.Colorpicker = function(ctx, o)
    o = o or {}
    local callback = pick(o, "Callback", "callback")
    local flag = pick(o, "Flag", "flag")
    local start = toColor3(pick(o, "Default", "Value", "default", "value")) or Color3.fromRGB(255, 255, 255)
    local transparency = pick(o, "Transparency", "transparency")
    local hasAlpha = transparency ~= nil
    transparency = tonumber(transparency) or 0

    local h, s, v = start:ToHSV()
    local isOpen = false
    local dragMode = nil
    local conns = {}

    local SV_H = 76
    local BODY_H = SV_H + (hasAlpha and 16 or 0) + 8 + 22

    local swatch, headerBtn, body, svBox, svCursor, hueBar, hueCursor
    local alphaBar, alphaFill, alphaCursor, hexBox

    local base
    base = makeBase(ctx, o, {
        kind = "Colorpicker",
        defaultTitle = "Colorpicker",
        hover = false,
        onLayout = function(headerH, bodyY, W)
            if swatch then swatch.Position = UDim2.fromOffset(W - W_PAD, math.floor(headerH / 2)) end
            if headerBtn then headerBtn.Size = UDim2.fromOffset(W, headerH) end
            if body then
                body.Position = UDim2.fromOffset(W_PAD, bodyY)
                body.Size = UDim2.fromOffset(W - W_PAD * 2, BODY_H)
                body.Visible = isOpen
            end
        end,
        onDestroy = function()
            for _, c in ipairs(conns) do c:Disconnect() end
            if dragMode then Library._blocking_drag = false end
        end,
    })

    local card = base.card

    local function currentColor()
        return Color3.fromHSV(h, s, v)
    end

    local function refreshVisual()
        local c = currentColor()
        swatch.BackgroundColor3 = c
        swatch.BackgroundTransparency = hasAlpha and transparency * 0.85 or 0
        svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        svCursor.Position = UDim2.fromScale(s, 1 - v)
        hueCursor.Position = UDim2.new(0.5, 0, h, 0)

        if hasAlpha then
            alphaFill.BackgroundColor3 = c
            alphaCursor.Position = UDim2.new(transparency, 0, 0.5, 0)
        end

        if not hexBox:IsFocused() then
            hexBox.Text = "#" .. c:ToHex():upper()
        end
    end

    local function fireCallback()
        callSafe(callback, currentColor(), transparency)
    end

    -- swatch + ปุ่มคลุมหัวการ์ด
    swatch = new("Frame")
    swatch.AnchorPoint = Vector2.new(1, 0.5)
    swatch.Size = UDim2.fromOffset(28, 14)
    swatch.BorderSizePixel = 0
    swatch.BackgroundColor3 = start
    swatch.ZIndex = 3
    swatch.Parent = card

    local swatchCorner = new("UICorner")
    swatchCorner.CornerRadius = UDim.new(0, 4)
    swatchCorner.Parent = swatch

    local swatchStroke = new("UIStroke")
    swatchStroke.Color = Colors.StrokeHot
    swatchStroke.Transparency = 0.3
    swatchStroke.Parent = swatch

    headerBtn = new("TextButton")
    headerBtn.Text = ""
    headerBtn.AutoButtonColor = false
    headerBtn.BackgroundTransparency = 1
    headerBtn.BorderSizePixel = 0
    headerBtn.Size = UDim2.fromOffset(base.getWidth(), 26)
    headerBtn.ZIndex = 2
    headerBtn.Parent = card

    -- body
    body = new("Frame")
    body.BackgroundTransparency = 1
    body.BorderSizePixel = 0
    body.Visible = false
    body.ZIndex = 3
    body.Parent = card

    svBox = new("TextButton")
    svBox.Text = ""
    svBox.AutoButtonColor = false
    svBox.BorderSizePixel = 0
    svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
    svBox.Position = UDim2.new(0, 0, 0, 0)
    svBox.Size = UDim2.new(1, -18, 0, SV_H)
    svBox.ClipsDescendants = true
    svBox.ZIndex = 4
    svBox.Parent = body

    local svCorner = new("UICorner")
    svCorner.CornerRadius = UDim.new(0, 5)
    svCorner.Parent = svBox

    local white = new("Frame")
    white.BorderSizePixel = 0
    white.BackgroundColor3 = Color3.new(1, 1, 1)
    white.Size = UDim2.new(1, 0, 1, 0)
    white.ZIndex = 5
    white.Parent = svBox

    local whiteGrad = new("UIGradient")
    whiteGrad.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
    whiteGrad.Parent = white

    local black = new("Frame")
    black.BorderSizePixel = 0
    black.BackgroundColor3 = Color3.new(0, 0, 0)
    black.Size = UDim2.new(1, 0, 1, 0)
    black.ZIndex = 6
    black.Parent = svBox

    local blackGrad = new("UIGradient")
    blackGrad.Rotation = 90
    blackGrad.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)})
    blackGrad.Parent = black

    svCursor = new("Frame")
    svCursor.AnchorPoint = Vector2.new(0.5, 0.5)
    svCursor.Size = UDim2.fromOffset(9, 9)
    svCursor.BackgroundTransparency = 1
    svCursor.ZIndex = 8
    svCursor.Parent = svBox

    local svCursorCorner = new("UICorner")
    svCursorCorner.CornerRadius = UDim.new(1, 0)
    svCursorCorner.Parent = svCursor

    local svCursorStroke = new("UIStroke")
    svCursorStroke.Color = Color3.new(1, 1, 1)
    svCursorStroke.Thickness = 1.5
    svCursorStroke.Parent = svCursor

    hueBar = new("TextButton")
    hueBar.Text = ""
    hueBar.AutoButtonColor = false
    hueBar.BorderSizePixel = 0
    hueBar.BackgroundColor3 = Color3.new(1, 1, 1)
    hueBar.AnchorPoint = Vector2.new(1, 0)
    hueBar.Position = UDim2.new(1, 0, 0, 0)
    hueBar.Size = UDim2.fromOffset(12, SV_H)
    hueBar.ZIndex = 4
    hueBar.Parent = body

    local hueCorner = new("UICorner")
    hueCorner.CornerRadius = UDim.new(0, 4)
    hueCorner.Parent = hueBar

    local hueGrad = new("UIGradient")
    hueGrad.Rotation = 90
    hueGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
        ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
        ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)),
        ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
        ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)),
        ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
        ColorSequenceKeypoint.new(1, Color3.fromHSV(0, 1, 1)),
    })
    hueGrad.Parent = hueBar

    hueCursor = new("Frame")
    hueCursor.AnchorPoint = Vector2.new(0.5, 0.5)
    hueCursor.Size = UDim2.new(1, 4, 0, 4)
    hueCursor.BackgroundColor3 = Color3.new(1, 1, 1)
    hueCursor.BorderSizePixel = 0
    hueCursor.ZIndex = 5
    hueCursor.Parent = hueBar

    local hueCursorCorner = new("UICorner")
    hueCursorCorner.CornerRadius = UDim.new(1, 0)
    hueCursorCorner.Parent = hueCursor

    if hasAlpha then
        alphaBar = new("TextButton")
        alphaBar.Text = ""
        alphaBar.AutoButtonColor = false
        alphaBar.BorderSizePixel = 0
        alphaBar.BackgroundColor3 = Colors.Stroke
        alphaBar.BackgroundTransparency = 0.3
        alphaBar.Position = UDim2.new(0, 0, 0, SV_H + 6)
        alphaBar.Size = UDim2.new(1, 0, 0, 10)
        alphaBar.ClipsDescendants = true
        alphaBar.ZIndex = 4
        alphaBar.Parent = body

        local alphaCorner = new("UICorner")
        alphaCorner.CornerRadius = UDim.new(0, 4)
        alphaCorner.Parent = alphaBar

        alphaFill = new("Frame")
        alphaFill.BorderSizePixel = 0
        alphaFill.BackgroundColor3 = start
        alphaFill.Size = UDim2.new(1, 0, 1, 0)
        alphaFill.ZIndex = 5
        alphaFill.Parent = alphaBar

        local alphaGrad = new("UIGradient")
        alphaGrad.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
        alphaGrad.Parent = alphaFill

        alphaCursor = new("Frame")
        alphaCursor.AnchorPoint = Vector2.new(0.5, 0.5)
        alphaCursor.Size = UDim2.new(0, 4, 1, 4)
        alphaCursor.BackgroundColor3 = Color3.new(1, 1, 1)
        alphaCursor.BorderSizePixel = 0
        alphaCursor.ZIndex = 6
        alphaCursor.Parent = alphaBar

        local alphaCursorCorner = new("UICorner")
        alphaCursorCorner.CornerRadius = UDim.new(1, 0)
        alphaCursorCorner.Parent = alphaCursor
    end

    local hexFrame = new("Frame")
    hexFrame.BackgroundColor3 = Colors.Card
    hexFrame.BackgroundTransparency = 0.2
    hexFrame.BorderSizePixel = 0
    hexFrame.Position = UDim2.new(0, 0, 0, SV_H + (hasAlpha and 22 or 6) + 2)
    hexFrame.Size = UDim2.new(1, 0, 0, 22)
    hexFrame.ZIndex = 4
    hexFrame.Parent = body

    local hexCorner = new("UICorner")
    hexCorner.CornerRadius = UDim.new(0, 5)
    hexCorner.Parent = hexFrame

    local hexStroke = new("UIStroke")
    hexStroke.Color = Colors.Stroke
    hexStroke.Transparency = 0.25
    hexStroke.Parent = hexFrame

    hexBox = new("TextBox")
    hexBox.BackgroundTransparency = 1
    hexBox.FontFace = DESC_FONT
    hexBox.TextSize = 11
    hexBox.TextColor3 = Colors.Text
    hexBox.ClearTextOnFocus = false
    hexBox.Text = ""
    hexBox.Size = UDim2.new(1, -16, 1, 0)
    hexBox.Position = UDim2.fromOffset(8, 0)
    hexBox.TextXAlignment = Enum.TextXAlignment.Left
    hexBox.ZIndex = 5
    hexBox.Parent = hexFrame

    hexBox.FocusLost:Connect(function()
        if base.Locked then
            refreshVisual()
            return
        end

        local text = hexBox.Text:gsub("#", "")
        local ok, c = pcall(function() return Color3.fromHex(text) end)
        if ok and c then
            h, s, v = c:ToHSV()
            refreshVisual()
            fireCallback()
        else
            refreshVisual()
        end
    end)

    local function updateFromPosition(pos)
        if not dragMode then return end

        if dragMode == "sv" then
            local a, sz = svBox.AbsolutePosition, svBox.AbsoluteSize
            if sz.X <= 0 or sz.Y <= 0 then return end
            s = math.clamp((pos.X - a.X) / sz.X, 0, 1)
            v = 1 - math.clamp((pos.Y - a.Y) / sz.Y, 0, 1)
        elseif dragMode == "hue" then
            local a, sz = hueBar.AbsolutePosition, hueBar.AbsoluteSize
            if sz.Y <= 0 then return end
            h = math.clamp((pos.Y - a.Y) / sz.Y, 0, 0.999)
        elseif dragMode == "alpha" and alphaBar then
            local a, sz = alphaBar.AbsolutePosition, alphaBar.AbsoluteSize
            if sz.X <= 0 then return end
            transparency = math.clamp((pos.X - a.X) / sz.X, 0, 1)
        end

        refreshVisual()
        fireCallback()
    end

    local function bindDrag(target, mode)
        target.InputBegan:Connect(function(input)
            if base.Locked or not isPointer(input) then return end
            dragMode = mode
            Library._blocking_drag = true
            updateFromPosition(input.Position)
        end)
    end

    bindDrag(svBox, "sv")
    bindDrag(hueBar, "hue")
    if alphaBar then bindDrag(alphaBar, "alpha") end

    table.insert(conns, UserInputService.InputChanged:Connect(function(input)
        if not dragMode then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        updateFromPosition(input.Position)
    end))

    table.insert(conns, UserInputService.InputEnded:Connect(function(input)
        if dragMode and isPointer(input) then
            dragMode = nil
            Library._blocking_drag = false
        end
    end))

    local function setOpen(state)
        if state and base.Locked then return end
        isOpen = state == true
        body.Visible = isOpen
        base.setBody(isOpen and BODY_H or 0)
    end

    headerBtn.MouseButton1Click:Connect(function()
        if base.Locked then return end
        setOpen(not isOpen)
    end)

    function base:Set(color, t)
        if not base.IsAlive() then return end
        local c = toColor3(color)
        if c then h, s, v = c:ToHSV() end
        if t ~= nil and hasAlpha then transparency = math.clamp(tonumber(t) or 0, 0, 1) end
        refreshVisual()
        fireCallback()
    end

    base.Update = base.Set

    function base:GetValue()
        return currentColor(), transparency
    end

    local prevLock = base.Lock
    function base:Lock()
        prevLock(self)
        setOpen(false)
    end
    base.lock = base.Lock

    local themeUnhook = addThemeHook(function()
        swatchStroke.Color = Colors.StrokeHot
        hexFrame.BackgroundColor3 = Colors.Card
        hexStroke.Color = Colors.Stroke
        hexBox.TextColor3 = Colors.Text
        if alphaBar then alphaBar.BackgroundColor3 = Colors.Stroke end
    end)

    local prevDestroy = base.Destroy
    function base:Destroy()
        themeUnhook()
        prevDestroy(self)
    end
    base.destroy = base.Destroy

    base.setAccessory(28)
    refreshVisual()
    base.register(flag, "Colorpicker", function()
        return {Color = currentColor():ToHex(), Transparency = transparency}
    end, function(data)
        if type(data) == "table" then
            base:Set(Color3.fromHex(tostring(data.Color or "ffffff")), data.Transparency)
        else
            base:Set(data)
        end
    end)
    return base.finish()
end

----------------------------------------------------------------
-- Code
--   Title, Code, OnCopy, Flag   :SetCode(text) :SetTitle :Destroy
----------------------------------------------------------------
Elements.Code = function(ctx, o)
    o = o or {}
    local code = tostring(pick(o, "Code", "code", "Value", "value") or "")
    local onCopy = pick(o, "OnCopy", "oncopy", "Callback", "callback")
    local flag = pick(o, "Flag", "flag")
    local CODE_FONT = Font.fromEnum(Enum.Font.Code)
    local MAX_H = 150

    local blockFrame, blockScroll, blockLabel, copyBtn
    local lastBody = -1

    local base
    base = makeBase(ctx, o, {
        kind = "Code",
        defaultTitle = "",
        hover = false,
        onLayout = function(headerH, bodyY, W)
            if copyBtn then copyBtn.Position = UDim2.fromOffset(W - W_PAD, math.floor(headerH / 2)) end

            if blockFrame then
                blockFrame.Position = UDim2.fromOffset(W_PAD, bodyY)

                local inner = W - W_PAD * 2 - 16
                local textH = math.ceil(measureText(code == "" and " " or code, CODE_FONT, 10, inner).Y)
                local bodyH = math.clamp(textH + 14, 26, MAX_H)

                blockFrame.Size = UDim2.fromOffset(W - W_PAD * 2, bodyH)
                blockLabel.Size = UDim2.new(1, 0, 0, textH)

                if bodyH ~= lastBody then
                    lastBody = bodyH
                    base.setBody(bodyH)
                end
            end
        end,
        onTheme = function()
            if blockFrame then
                blockFrame.BackgroundColor3 = Colors.Background
                blockLabel.TextColor3 = Colors.Text
            end
        end,
    })

    local card = base.card

    blockFrame = new("Frame")
    blockFrame.BackgroundColor3 = Colors.Background
    blockFrame.BackgroundTransparency = 0.3
    blockFrame.BorderSizePixel = 0
    blockFrame.ClipsDescendants = true
    blockFrame.ZIndex = 3
    blockFrame.Parent = card

    local blockCorner = new("UICorner")
    blockCorner.CornerRadius = UDim.new(0, 5)
    blockCorner.Parent = blockFrame

    local blockStroke = new("UIStroke")
    blockStroke.Color = Colors.Stroke
    blockStroke.Transparency = 0.3
    blockStroke.Parent = blockFrame

    blockScroll = new("ScrollingFrame")
    blockScroll.BackgroundTransparency = 1
    blockScroll.BorderSizePixel = 0
    blockScroll.Size = UDim2.new(1, 0, 1, 0)
    blockScroll.ScrollBarThickness = 2
    blockScroll.ScrollBarImageColor3 = Colors.AccentSoft
    blockScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    blockScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    blockScroll.ZIndex = 4
    blockScroll.Parent = blockFrame

    local scrollPad = new("UIPadding")
    scrollPad.PaddingTop = UDim.new(0, 7)
    scrollPad.PaddingBottom = UDim.new(0, 7)
    scrollPad.PaddingLeft = UDim.new(0, 8)
    scrollPad.PaddingRight = UDim.new(0, 8)
    scrollPad.Parent = blockScroll

    blockLabel = new("TextLabel")
    blockLabel.BackgroundTransparency = 1
    blockLabel.FontFace = CODE_FONT
    blockLabel.TextSize = 10
    blockLabel.TextColor3 = Colors.Text
    blockLabel.TextTransparency = 0.1
    blockLabel.TextXAlignment = Enum.TextXAlignment.Left
    blockLabel.TextYAlignment = Enum.TextYAlignment.Top
    blockLabel.TextWrapped = true
    blockLabel.Text = code
    blockLabel.ZIndex = 5
    blockLabel.Parent = blockScroll

    copyBtn = new("TextButton")
    copyBtn.AutoButtonColor = false
    copyBtn.AnchorPoint = Vector2.new(1, 0.5)
    copyBtn.Size = UDim2.fromOffset(22, 22)
    copyBtn.BackgroundTransparency = 1
    copyBtn.Text = ""
    copyBtn.ZIndex = 4
    copyBtn.Parent = card

    local copyIcon = resolveIcon("copy")
    local copyVisual
    if copyIcon ~= "" then
        copyVisual = new("ImageLabel")
        copyVisual.Image = copyIcon
        copyVisual.ImageColor3 = Colors.SubText
    else
        copyVisual = new("TextLabel")
        copyVisual.Text = "Copy"
        copyVisual.FontFace = TITLE_FONT
        copyVisual.TextSize = 9
        copyVisual.TextColor3 = Colors.SubText
    end
    copyVisual.BackgroundTransparency = 1
    copyVisual.AnchorPoint = Vector2.new(0.5, 0.5)
    copyVisual.Position = UDim2.new(0.5, 0, 0.5, 0)
    copyVisual.Size = copyIcon ~= "" and UDim2.fromOffset(14, 14) or UDim2.new(1, 0, 1, 0)
    copyVisual.ZIndex = 5
    copyVisual.Parent = copyBtn

    copyBtn.MouseButton1Click:Connect(function()
        local clip = setclipboard or toclipboard or (Clipboard and Clipboard.set)
        local ok = false
        if clip then ok = pcall(clip, code) end

        Library.SendNotification({
            title = ok and "Copied" or "Copy failed",
            text = ok and "Code copied to clipboard" or "Clipboard is not available",
            icon = ok and "check" or "x",
            iconColor = ok and Colors.Accent or Colors.Danger,
            duration = 2,
        })

        if ok then callSafe(onCopy, code) end
    end)

    function base:SetCode(text)
        if not base.IsAlive() then return end
        code = tostring(text == nil and "" or text)
        blockLabel.Text = code
        base.relayout()
    end

    base.Set = base.SetCode
    function base:GetValue() return code end

    base.setAccessory(22)
    base.setBody(30)
    return base.finish()
end

----------------------------------------------------------------
-- แถวเรียบ ๆ ที่ไม่ใช้การ์ด (Divider / Space / Image / Viewport / stacks)
----------------------------------------------------------------
local function makeSimple(ctx, height, kind)
    local token = nextToken()
    local W = ctx.width
    local alive = true
    local h = height

    local obj = {Type = kind, _token = token}

    local row = new("Frame")
    row.Name = "WindRow"
    row.BackgroundTransparency = 1
    row.BorderSizePixel = 0
    row.Size = UDim2.new(0, W, 0, h)
    row.Parent = ctx.parent
    row.LayoutOrder = ctx.order()

    ctx.set_height(token, h)

    obj.Frame, obj.ElementFrame, obj.row = row, row, row

    function obj.IsAlive() return alive end
    function obj.getWidth() return W end

    function obj.setHeight(nh)
        nh = math.ceil(nh)
        if nh == h then return end
        h = nh
        row.Size = UDim2.new(0, W, 0, h)
        ctx.set_height(token, h)
    end

    function obj.setWidth(w)
        W = w
        row.Size = UDim2.new(0, W, 0, h)
        if obj._onWidth then obj._onWidth(w) end
    end

    function obj:Destroy()
        if not alive then return end
        alive = false
        Library._wind_all[token] = nil
        if obj._onDestroy then pcall(obj._onDestroy) end
        ctx.set_height(token, nil)
        row:Destroy()
    end
    obj.destroy = obj.Destroy

    function obj:Lock() end
    function obj:Unlock() end
    function obj:Highlight() end

    if ctx.register_child then
        ctx.register_child(token, obj.setWidth)
    end

    Library._wind_all[token] = obj
    return obj, row
end

Elements.Divider = function(ctx, o)
    o = o or {}
    local obj, row = makeSimple(ctx, 9, "Divider")

    local line = new("Frame")
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.Position = UDim2.new(0.5, 0, 0.5, 0)
    line.Size = UDim2.new(1, 0, 0, 1)
    line.BorderSizePixel = 0
    line.BackgroundColor3 = toColor3(pick(o, "Color", "color")) or Colors.Stroke
    line.BackgroundTransparency = 0.38
    line.Parent = row

    local grad = new("UIGradient")
    grad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.3, 0),
        NumberSequenceKeypoint.new(0.7, 0),
        NumberSequenceKeypoint.new(1, 1),
    })
    grad.Parent = line

    local unhook = addThemeHook(function()
        if not toColor3(pick(o, "Color", "color")) then line.BackgroundColor3 = Colors.Stroke end
    end)
    obj._onDestroy = unhook
    return obj
end

Elements.Space = function(ctx, o)
    o = o or {}
    local height = tonumber(pick(o, "Height", "height"))
    if not height then
        height = (tonumber(pick(o, "Columns", "columns")) or 1) * 8
    end
    local obj = makeSimple(ctx, height, "Space")
    function obj:SetHeight(h) obj.setHeight(h) end
    return obj
end

Elements.Image = function(ctx, o)
    o = o or {}
    local aspect = parseAspect(pick(o, "AspectRatio", "aspectratio", "Ratio"))
    local radius = tonumber(pick(o, "Radius", "radius")) or 6
    local maxH = tonumber(pick(o, "MaxHeight", "maxheight")) or 220
    local obj, row = makeSimple(ctx, 60, "Image")

    local img = new("ImageLabel")
    img.BackgroundColor3 = Colors.CardDeep
    img.BackgroundTransparency = 0.38
    img.BorderSizePixel = 0
    img.ScaleType = Enum.ScaleType.Crop
    img.Size = UDim2.new(1, 0, 1, 0)
    img.ImageTransparency = tonumber(pick(o, "ImageTransparency", "imagetransparency")) or 0
    applyImage(img, pick(o, "Image", "image", "Value"))
    img.Parent = row

    local corner = new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = img

    local function fit()
        obj.setHeight(math.clamp(math.floor(obj.getWidth() / aspect), 20, maxH))
    end

    obj._onWidth = fit
    fit()

    function obj:Set(image) applyImage(img, image) end
    obj.SetImage = obj.Set
    return obj
end

----------------------------------------------------------------
-- ProgressBar
--   Title, Desc, Value (number | {Min,Max,Default}), Min, Max, Color, Suffix, Flag
--   :Set(value) :SetMin :SetMax :SetTitle :SetDesc :Destroy
----------------------------------------------------------------
Elements.ProgressBar = function(ctx, o)
    o = o or {}
    local vt = pick(o, "Value", "value", "Default", "default")
    local minV, maxV, def = tonumber(pick(o, "Min", "min")) or 0, tonumber(pick(o, "Max", "max")) or 100, 0

    if type(vt) == "table" then
        minV = vt.Min or vt.min or minV
        maxV = vt.Max or vt.max or maxV
        def = vt.Default or vt.default or minV
    elseif type(vt) == "number" then
        def = vt
    end

    local suffix = tostring(pick(o, "Suffix", "suffix") or "%")
    local usePercent = suffix == "%"
    local flag = pick(o, "Flag", "flag")
    local tintColor = toColor3(pick(o, "Color", "color"))
    local current = def
    local valueLabel, bar, fill

    local base
    base = makeBase(ctx, o, {
        kind = "ProgressBar",
        defaultTitle = "Progress",
        hover = false,
        onLayout = function(headerH, bodyY, W)
            if valueLabel then valueLabel.Position = UDim2.fromOffset(W - W_PAD, math.floor(headerH / 2)) end
            if bar then
                bar.Position = UDim2.fromOffset(W_PAD, bodyY + 3)
                bar.Size = UDim2.fromOffset(W - W_PAD * 2, 6)
            end
        end,
        onTheme = function()
            if bar then
                bar.BackgroundColor3 = Colors.Stroke
                fill.BackgroundColor3 = tintColor or Colors.Accent
            end
        end,
    })

    valueLabel = new("TextLabel")
    valueLabel.FontFace = TITLE_FONT
    valueLabel.TextSize = 10
    valueLabel.TextColor3 = Colors.Text
    valueLabel.TextTransparency = 0.2
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.BackgroundTransparency = 1
    valueLabel.AnchorPoint = Vector2.new(1, 0.5)
    valueLabel.Size = UDim2.fromOffset(44, 13)
    valueLabel.ZIndex = 3
    valueLabel.Parent = base.card

    bar = new("Frame")
    bar.BackgroundColor3 = Colors.Stroke
    bar.BackgroundTransparency = 0.5
    bar.BorderSizePixel = 0
    bar.ZIndex = 3
    bar.Parent = base.card

    local barCorner = new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 4)
    barCorner.Parent = bar

    fill = new("Frame")
    fill.BackgroundColor3 = tintColor or Colors.Accent
    fill.BackgroundTransparency = 0.05
    fill.BorderSizePixel = 0
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.ZIndex = 4
    fill.Parent = bar

    local fillCorner = new("UICorner")
    fillCorner.CornerRadius = UDim.new(0, 4)
    fillCorner.Parent = fill

    local function refresh(animate)
        local span = maxV - minV
        local ratio = span == 0 and 0 or math.clamp((current - minV) / span, 0, 1)

        if usePercent then
            valueLabel.Text = tostring(math.floor(ratio * 100 + 0.5)) .. "%"
        else
            valueLabel.Text = tostring(math.floor(current * 100 + 0.5) / 100) .. suffix
        end

        if animate then
            tween(fill, quintOut(0.3), {Size = UDim2.new(ratio, 0, 1, 0)})
        else
            fill.Size = UDim2.new(ratio, 0, 1, 0)
        end
    end

    function base:Set(v)
        if not base.IsAlive() then return end
        current = math.clamp(tonumber(v) or minV, minV, maxV)
        base.Value = current
        refresh(true)
    end

    function base:SetMin(v) minV = tonumber(v) or minV refresh(true) end
    function base:SetMax(v) maxV = tonumber(v) or maxV refresh(true) end
    function base:GetValue() return current end

    current = math.clamp(tonumber(current) or minV, minV, maxV)
    base.Value = current
    refresh(false)
    base.setAccessory(44)
    base.setBody(12)
    return base.finish()
end

----------------------------------------------------------------
-- Viewport  (Object, Interactive, Height)
----------------------------------------------------------------
Elements.Viewport = function(ctx, o)
    o = o or {}
    local height = tonumber(pick(o, "Height", "height")) or 120
    local object = pick(o, "Object", "object")
    local interactive = pick(o, "Interactive", "interactive") == true
    local obj, row = makeSimple(ctx, height, "Viewport")
    local conns = {}

    local vp = new("ViewportFrame")
    vp.BackgroundColor3 = Colors.CardDeep
    vp.BackgroundTransparency = 0.38
    vp.BorderSizePixel = 0
    vp.Size = UDim2.new(1, 0, 1, 0)
    vp.Parent = row

    local corner = new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = vp

    local stroke = new("UIStroke")
    stroke.Color = Colors.Stroke
    stroke.Transparency = 0.3
    stroke.Parent = vp

    local camera = Instance.new("Camera")
    camera.Parent = vp
    vp.CurrentCamera = camera

    if typeof(object) == "Instance" then
        local clone = object:Clone()
        clone.Parent = vp

        local center, size = Vector3.zero, Vector3.new(4, 4, 4)
        if clone:IsA("Model") then
            local cf, sz = clone:GetBoundingBox()
            center, size = cf.Position, sz
        elseif clone:IsA("BasePart") then
            center, size = clone.Position, clone.Size
        end

        local dist = math.max(size.Magnitude * 0.95, 3)
        local angle = 0.6

        local function place()
            local pos = center + Vector3.new(math.sin(angle) * dist, size.Y * 0.25, math.cos(angle) * dist)
            camera.CFrame = CFrame.lookAt(pos, center)
        end
        place()

        if interactive then
            local dragging, lastX = false, 0

            local hit = new("TextButton")
            hit.Text = ""
            hit.BackgroundTransparency = 1
            hit.Size = UDim2.new(1, 0, 1, 0)
            hit.ZIndex = 5
            hit.Parent = vp

            hit.InputBegan:Connect(function(input)
                if not isPointer(input) then return end
                dragging, lastX = true, input.Position.X
                Library._blocking_drag = true
            end)

            table.insert(conns, UserInputService.InputChanged:Connect(function(input)
                if not dragging then return end
                if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
                    return
                end
                angle = angle - (input.Position.X - lastX) * 0.012
                lastX = input.Position.X
                place()
            end))

            table.insert(conns, UserInputService.InputEnded:Connect(function(input)
                if dragging and isPointer(input) then
                    dragging = false
                    Library._blocking_drag = false
                end
            end))
        end
    end

    obj._onDestroy = function()
        for _, c in ipairs(conns) do c:Disconnect() end
    end
    return obj
end

----------------------------------------------------------------
-- Group / HStack / VStack  (ภาชนะที่เอา element ใส่ข้างในได้)
----------------------------------------------------------------
local ELEMENT_NAMES = {
    "Button", "Toggle", "Slider", "Input", "Dropdown", "Paragraph", "Keybind",
    "Colorpicker", "Code", "Divider", "Space", "Image", "ProgressBar",
    "Group", "HStack", "VStack", "Section", "Viewport",
}

local function attachElements(target, ctx)
    for _, name in ipairs(ELEMENT_NAMES) do
        target[name] = function(_, o)
            return Elements[name](ctx, o or {})
        end
    end
    target._ctx = ctx
end

Library._attach_elements = attachElements

local function makeStackElement(ctx, o, direction, kind)
    o = o or {}
    local gap = tonumber(pick(o, "Gap", "gap", "Spacing", "spacing")) or 6
    local token = nextToken()
    local alive = true

    local frame = new("Frame")
    frame.Name = "WindStack"
    frame.BackgroundTransparency = 1
    frame.BorderSizePixel = 0
    frame.Size = UDim2.new(0, ctx.width, 0, 0)
    frame.Parent = ctx.parent
    frame.LayoutOrder = ctx.order()

    local sctx = makeStackCtx(frame, ctx.width, direction, gap, function(total)
        ctx.set_height(token, total)
    end)

    local obj = {Type = kind, Frame = frame, ElementFrame = frame, _token = token}
    attachElements(obj, sctx)

    function obj.setWidth(w)
        sctx.set_width(w)
    end

    function obj:Destroy()
        if not alive then return end
        alive = false
        Library._wind_all[token] = nil
        ctx.set_height(token, nil)
        frame:Destroy()
    end
    obj.destroy = obj.Destroy

    function obj:Lock() end
    function obj:Unlock() end

    if ctx.register_child then
        ctx.register_child(token, obj.setWidth)
    end

    ctx.set_height(token, 0)
    Library._wind_all[token] = obj
    return obj
end

Elements.HStack = function(ctx, o) return makeStackElement(ctx, o, "horizontal", "HStack") end
Elements.Group  = function(ctx, o) return makeStackElement(ctx, o, "horizontal", "Group") end
Elements.VStack = function(ctx, o) return makeStackElement(ctx, o, "vertical", "VStack") end

----------------------------------------------------------------
-- Section (ซ้อนอยู่ใน module / section)
--   Title, Desc, Box, BoxBorder, Opened, TextSize, TextXAlignment, FontWeight, Icon
--   :Open :Close :Toggle :SetTitle :SetDesc :Destroy  + element ทั้งหมดข้างใน
----------------------------------------------------------------
local function alignmentOf(v)
    if typeof(v) == "EnumItem" then return v end
    local s = tostring(v or "Left"):lower()
    if s == "center" then return Enum.TextXAlignment.Center end
    if s == "right" then return Enum.TextXAlignment.Right end
    return Enum.TextXAlignment.Left
end

Elements.Section = function(ctx, o)
    o = o or {}
    local token = nextToken()
    local alive = true
    local title = L(tostring(pick(o, "Title", "title") or ""))
    local descText = pick(o, "Desc", "desc", "description")
    if descText ~= nil then descText = L(tostring(descText)) end
    local boxed = pick(o, "Box", "box") == true
    local opened = pick(o, "Opened", "opened") ~= false
    local textSize = tonumber(pick(o, "TextSize", "textsize")) or 12
    local fontWeight = pick(o, "FontWeight", "fontweight") or Enum.FontWeight.Bold
    local W = ctx.width
    local childCount = 0
    local contentH = 0

    local frame = new("Frame")
    frame.Name = "WindSection"
    frame.BackgroundTransparency = 1
    frame.BorderSizePixel = 0
    frame.Size = UDim2.new(0, W, 0, 24)
    frame.Parent = ctx.parent
    frame.LayoutOrder = ctx.order()

    local headBtn = new("TextButton")
    headBtn.Text = ""
    headBtn.AutoButtonColor = false
    headBtn.BackgroundTransparency = 1
    headBtn.BorderSizePixel = 0
    headBtn.Size = UDim2.new(1, 0, 0, 22)
    headBtn.Parent = frame

    local titleLabel = new("TextLabel")
    titleLabel.BackgroundTransparency = 1
    titleLabel.FontFace = gotham(fontWeight)
    titleLabel.TextSize = textSize
    titleLabel.TextColor3 = Colors.Text
    titleLabel.TextTransparency = 0.05
    titleLabel.TextXAlignment = alignmentOf(pick(o, "TextXAlignment", "textxalignment"))
    titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    titleLabel.Text = title
    titleLabel.Position = UDim2.fromOffset(2, 0)
    titleLabel.Size = UDim2.new(1, -22, 0, 22)
    titleLabel.Parent = headBtn

    local chevron
    local chevId = resolveIcon("chevron-down")
    if chevId ~= "" then
        chevron = new("ImageLabel")
        chevron.Image = chevId
        chevron.ImageColor3 = Colors.SubText
        chevron.BackgroundTransparency = 1
        chevron.AnchorPoint = Vector2.new(1, 0.5)
        chevron.Position = UDim2.new(1, -2, 0.5, 0)
        chevron.Size = UDim2.fromOffset(12, 12)
        chevron.Visible = false
        chevron.Parent = headBtn
    end

    local descLabel
    local headH = 22
    if descText ~= nil and descText ~= "" then
        descLabel = new("TextLabel")
        descLabel.BackgroundTransparency = 1
        descLabel.FontFace = DESC_FONT
        descLabel.TextSize = 10
        descLabel.TextColor3 = Colors.SubText
        descLabel.TextXAlignment = titleLabel.TextXAlignment
        descLabel.TextYAlignment = Enum.TextYAlignment.Top
        descLabel.TextWrapped = true
        descLabel.Text = descText
        descLabel.Position = UDim2.fromOffset(2, 20)
        local dh = math.ceil(measureText(descText, DESC_FONT, 10, W - 4).Y)
        descLabel.Size = UDim2.fromOffset(W - 4, dh)
        descLabel.Parent = frame
        headH = 22 + dh + 2
        headBtn.Size = UDim2.new(1, 0, 0, 22)
    end

    local content = new("Frame")
    content.Name = "Content"
    content.BackgroundTransparency = boxed and 0.7 or 1
    content.BackgroundColor3 = Colors.CardDeep
    content.BorderSizePixel = 0
    content.Position = UDim2.fromOffset(0, headH + 2)
    content.Size = UDim2.new(0, W, 0, 0)
    content.Visible = opened
    content.Parent = frame

    local boxStroke
    if boxed then
        local boxCorner = new("UICorner")
        boxCorner.CornerRadius = UDim.new(0, 6)
        boxCorner.Parent = content

        if pick(o, "BoxBorder", "boxborder") == true then
            boxStroke = new("UIStroke")
            boxStroke.Color = Colors.Stroke
            boxStroke.Transparency = 0.3
            boxStroke.Parent = content
        end
    end

    local pad = boxed and 6 or 0
    local inner = new("Frame")
    inner.BackgroundTransparency = 1
    inner.BorderSizePixel = 0
    inner.Position = UDim2.fromOffset(pad, pad)
    inner.Parent = content

    local obj = {Type = "Section", Frame = frame, ElementFrame = frame, _token = token}

    local function report()
        if not alive then return end
        local total = headH
        if opened and childCount > 0 then
            total = headH + 2 + contentH + pad * 2
            content.Size = UDim2.new(0, W, 0, contentH + pad * 2)
        end
        content.Visible = opened and childCount > 0
        frame.Size = UDim2.new(0, W, 0, total)
        ctx.set_height(token, total)
        if chevron then
            chevron.Visible = childCount > 0
            chevron.Rotation = opened and 180 or 0
        end
    end

    local sctx = makeStackCtx(inner, W - pad * 2, "vertical", 6, function(total, count)
        contentH = total
        childCount = count
        report()
    end)

    attachElements(obj, sctx)

    headBtn.MouseButton1Click:Connect(function()
        if childCount == 0 then return end
        opened = not opened
        report()
    end)

    function obj:Open() opened = true report() end
    function obj:Close() opened = false report() end

    function obj:SetTitle(t)
        title = L(tostring(t))
        titleLabel.Text = title
    end

    function obj:SetDesc(t)
        if descLabel then descLabel.Text = L(tostring(t)) end
    end

    function obj.setWidth(w)
        W = w
        sctx.set_width(w - pad * 2)
        titleLabel.Size = UDim2.new(1, -22, 0, 22)
        content.Size = UDim2.new(0, W, 0, content.Size.Y.Offset)
        report()
    end

    local unhook = addThemeHook(function()
        titleLabel.TextColor3 = Colors.Text
        if descLabel then descLabel.TextColor3 = Colors.SubText end
        if chevron then chevron.ImageColor3 = Colors.SubText end
        content.BackgroundColor3 = Colors.CardDeep
        if boxStroke then boxStroke.Color = Colors.Stroke end
    end)

    function obj:Destroy()
        if not alive then return end
        alive = false
        unhook()
        Library._wind_all[token] = nil
        ctx.set_height(token, nil)
        frame:Destroy()
    end
    obj.destroy = obj.Destroy

    function obj:Lock() end
    function obj:Unlock() end

    if ctx.register_child then
        ctx.register_child(token, obj.setWidth)
    end

    report()
    Library._wind_all[token] = obj
    return obj
end

----------------------------------------------------------------
-- Section ระดับ Tab (การ์ดหน้าตาเดียวกับ module ของ Allusive แต่ไม่มีสวิตช์)
----------------------------------------------------------------
local function pickSide(tabObj)
    local function load(scroll)
        local total = 0
        for _, child in ipairs(scroll:GetChildren()) do
            if child:IsA("Frame") then
                total = total + child.Size.Y.Offset + 10
            end
        end
        return total
    end

    if load(tabObj._left) <= load(tabObj._right) then
        return tabObj._left, "left"
    end
    return tabObj._right, "right"
end

local function nextLayoutOrderIn(scroll)
    local highest = 0
    for _, child in ipairs(scroll:GetChildren()) do
        if child:IsA("Frame") and highest < child.LayoutOrder then
            highest = child.LayoutOrder
        end
    end
    return highest + 1
end

local function removeModuleEntry(frame)
    for i, entry in ipairs(Library._all_modules) do
        if entry.frame == frame then
            table.remove(Library._all_modules, i)
            return
        end
    end
end

local function makeCard(tabObj, o)
    o = o or {}
    local title = L(tostring(pick(o, "Title", "title") or ""))
    local descText = pick(o, "Desc", "desc", "description")
    if descText ~= nil then descText = L(tostring(descText)) end
    local hasDesc = descText ~= nil and descText ~= ""

    local sideOpt = tostring(pick(o, "Side", "side") or ""):lower()
    local scroll
    if sideOpt == "right" then
        scroll = tabObj._right
    elseif sideOpt == "left" then
        scroll = tabObj._left
    else
        scroll = pickSide(tabObj)
    end

    local HEADER_H = hasDesc and 48 or 34
    local card = {_state = pick(o, "Opened", "opened") ~= false, _size = 0, _multiplier = 0, Type = "Section"}
    local alive = true

    local frame = new("Frame")
    frame.ClipsDescendants = true
    frame.BorderSizePixel = 0
    frame.BackgroundTransparency = 0.68
    frame.Name = "Module"
    frame.Size = UDim2.new(1, -8, 0, HEADER_H)
    frame.BackgroundColor3 = Colors.Card
    frame.LayoutOrder = nextLayoutOrderIn(scroll)
    frame.Parent = scroll
    frame:SetAttribute("expanded", card._state)
    frame:SetAttribute("pinned", false)

    local frameLayout = new("UIListLayout")
    frameLayout.SortOrder = Enum.SortOrder.LayoutOrder
    frameLayout.Parent = frame

    local frameCorner = new("UICorner")
    frameCorner.CornerRadius = UDim.new(0, 10)
    frameCorner.Parent = frame

    local frameStroke = new("UIStroke")
    frameStroke.Color = Colors.Stroke
    frameStroke.Transparency = 0.32
    frameStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    frameStroke.Parent = frame

    local header = new("TextButton")
    header.Text = ""
    header.AutoButtonColor = false
    header.BackgroundTransparency = 1
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, HEADER_H)
    header.BorderSizePixel = 0
    header.Parent = frame

    local accentBar = new("Frame")
    accentBar.Name = "AccentBar"
    accentBar.Size = UDim2.new(0, 2, 0, HEADER_H - 16)
    accentBar.Position = UDim2.new(0, 2, 0.5, 0)
    accentBar.AnchorPoint = Vector2.new(0, 0.5)
    accentBar.BackgroundColor3 = Colors.Accent
    accentBar.BackgroundTransparency = 0.3
    accentBar.BorderSizePixel = 0
    accentBar.ZIndex = 3
    accentBar.Parent = header

    local accentBarCorner = new("UICorner")
    accentBarCorner.CornerRadius = UDim.new(0, 2)
    accentBarCorner.Parent = accentBar
    card._accent_bar = accentBar

    local nameLabel = new("TextLabel")
    nameLabel.FontFace = BOLD_FONT
    nameLabel.TextColor3 = Colors.Text
    nameLabel.TextTransparency = 0.06
    nameLabel.Text = title
    nameLabel.Name = "ModuleName"
    nameLabel.Size = UDim2.new(1, -44, 0, 14)
    nameLabel.AnchorPoint = Vector2.new(0, 0.5)
    nameLabel.Position = hasDesc and UDim2.new(0, 14, 0, 16) or UDim2.new(0, 14, 0.5, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
    nameLabel.TextSize = 13
    nameLabel.Parent = header

    local descLabel = new("TextLabel")
    descLabel.FontFace = DESC_FONT
    descLabel.TextColor3 = Colors.SubText
    descLabel.TextTransparency = 0.1
    descLabel.Text = descText or ""
    descLabel.Name = "Description"
    descLabel.Size = UDim2.new(1, -44, 0, 13)
    descLabel.AnchorPoint = Vector2.new(0, 0.5)
    descLabel.Position = UDim2.new(0, 14, 0, 32)
    descLabel.BackgroundTransparency = 1
    descLabel.TextXAlignment = Enum.TextXAlignment.Left
    descLabel.TextTruncate = Enum.TextTruncate.AtEnd
    descLabel.TextSize = 10
    descLabel.Visible = hasDesc
    descLabel.Parent = header

    local chevron
    local chevId = resolveIcon("chevron-down")
    if chevId ~= "" then
        chevron = new("ImageLabel")
        chevron.Name = "Chevron"
        chevron.Image = chevId
        chevron.ImageColor3 = Colors.SubText
        chevron.BackgroundTransparency = 1
        chevron.AnchorPoint = Vector2.new(1, 0.5)
        chevron.Position = UDim2.new(1, -12, 0.5, 0)
        chevron.Size = UDim2.fromOffset(13, 13)
        chevron.Visible = false
        chevron.Parent = header
    end

    local optionsFrame = new("Frame")
    optionsFrame.Name = "Options"
    optionsFrame.BackgroundTransparency = 1
    optionsFrame.Position = UDim2.new(0, 0, 1, 0)
    optionsFrame.Size = UDim2.new(1, 0, 0, 8)
    optionsFrame.BorderSizePixel = 0
    optionsFrame.Parent = frame

    local optionsPadding = new("UIPadding")
    optionsPadding.PaddingTop = UDim.new(0, 8)
    optionsPadding.PaddingBottom = UDim.new(0, 10)
    optionsPadding.Parent = optionsFrame

    local optionsLayout = new("UIListLayout")
    optionsLayout.Padding = UDim.new(0, 6)
    optionsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    optionsLayout.SortOrder = Enum.SortOrder.LayoutOrder
    optionsLayout.Parent = optionsFrame

    local entry = {frame = frame, title = title:lower(), manager = card, flag = title}
    table.insert(Library._all_modules, entry)

    local function expandedHeight()
        if card._size > 0 then
            return HEADER_H + card._size + card._multiplier + 16
        end
        return HEADER_H
    end

    local function refresh()
        if not alive then return end
        optionsFrame.Size = UDim2.new(1, -8, 0, card._size + card._multiplier)
        if chevron then chevron.Visible = card._size > 0 end
        if card._state then
            frame.Size = UDim2.new(1, -8, 0, expandedHeight())
        end
    end

    function card:change_state(state)
        self._state = state == true
        frame:SetAttribute("expanded", self._state)

        tween(frame, quintOut(0.4), {
            Size = UDim2.new(1, -8, 0, self._state and expandedHeight() or HEADER_H),
        })

        if chevron then
            tween(chevron, quintOut(0.3), {Rotation = self._state and 180 or 0})
        end
    end

    header.MouseButton1Click:Connect(function()
        if card._size == 0 then return end
        card:change_state(not card._state)
    end)

    header.MouseEnter:Connect(function()
        tween(frameStroke, quintOut(0.22), {Color = Colors.StrokeHot, Transparency = 0.1})
    end)

    header.MouseLeave:Connect(function()
        tween(frameStroke, quintOut(0.28), {Color = Colors.Stroke, Transparency = 0.32})
    end)

    local order = 0
    local ctx = Library._make_module_ctx(card, optionsFrame, refresh, function()
        order = order + 1
        return order
    end)

    attachElements(card, ctx)
    card.Frame, card.ElementFrame = frame, frame

    function card:Open() self:change_state(true) end
    function card:Close() self:change_state(false) end

    function card:SetTitle(t)
        title = L(tostring(t))
        nameLabel.Text = title
        entry.title = title:lower()
    end

    function card:SetDesc(t)
        if t == nil or t == "" then
            descLabel.Visible = false
        else
            descLabel.Text = L(tostring(t))
            descLabel.Visible = true
        end
    end

    function card:Lock() end
    function card:Unlock() end

    function card:Destroy()
        if not alive then return end
        alive = false
        removeModuleEntry(frame)
        frame:Destroy()
    end
    card.destroy = card.Destroy

    refresh()
    return card
end

----------------------------------------------------------------
-- Toggle ระดับ Tab = module ของ Allusive (การ์ดมีสวิตช์ + ปุ่มลัด + ปักหมุด)
----------------------------------------------------------------
local function makeToggleModule(tab, o)
    o = o or {}
    local tabObj = tab._obj
    local title = L(tostring(pick(o, "Title", "title") or "Toggle"))
    local descText = pick(o, "Desc", "desc", "description")
    descText = descText ~= nil and L(tostring(descText)) or ""
    local flag = pick(o, "Flag", "flag") or title
    local callback = pick(o, "Callback", "callback")
    local initial = pick(o, "Value", "Default", "value", "default") == true
    local sideOpt = tostring(pick(o, "Side", "side") or ""):lower()

    local side = sideOpt
    if side ~= "left" and side ~= "right" then
        local _, picked = pickSide(tabObj)
        side = picked
    end

    local wrapper = {Type = "Toggle", Value = false, Locked = false}

    local module = tabObj:create_module({
        title = title,
        description = descText,
        flag = flag,
        section = side,
        notify = pick(o, "Notify", "notify") == true,
        callback = function(state)
            wrapper.Value = state
            callSafe(callback, state)
        end,
    })

    wrapper.Module = module
    wrapper.Frame = module._frame
    wrapper.ElementFrame = module._frame

    if not Library:flag_type(flag, "boolean") and initial then
        module:change_state(true)
    end
    wrapper.Value = module._state

    local overlay
    local function ensureOverlay()
        if overlay or not module._header then return end
        overlay = new("TextButton")
        overlay.Text = ""
        overlay.AutoButtonColor = false
        overlay.BackgroundColor3 = Color3.new(0, 0, 0)
        overlay.BackgroundTransparency = 0.55
        overlay.BorderSizePixel = 0
        overlay.Size = UDim2.new(1, 0, 1, 0)
        overlay.ZIndex = 30
        overlay.Visible = false
        overlay.Parent = module._header
    end

    function wrapper:Set(v)
        module:change_state(v == true)
    end

    function wrapper:GetValue()
        return module._state
    end

    function wrapper:SetTitle(t)
        if module._name then module._name.Text = L(tostring(t)) end
        for _, entry in ipairs(Library._all_modules) do
            if entry.frame == module._frame then entry.title = tostring(t):lower() end
        end
    end

    function wrapper:SetDesc(t)
        if module._desc then module._desc.Text = t ~= nil and L(tostring(t)) or "" end
    end

    function wrapper:Lock()
        ensureOverlay()
        self.Locked = true
        if overlay then overlay.Visible = true end
    end

    function wrapper:Unlock()
        self.Locked = false
        if overlay then overlay.Visible = false end
    end

    function wrapper:Highlight()
        local frame = module._frame
        if not frame then return end
        local stroke = frame:FindFirstChildOfClass("UIStroke")
        if not stroke then return end

        task.spawn(function()
            for _ = 1, 2 do
                tween(stroke, quintOut(0.25), {Color = Colors.Accent, Transparency = 0})
                task.wait(0.35)
                local on = module._state
                tween(stroke, quintOut(0.25), {Color = on and Colors.Accent or Colors.Stroke, Transparency = on and 0.68 or 0.32})
                task.wait(0.3)
            end
        end)
    end

    function wrapper:Destroy()
        Library._wind_all[wrapper] = nil
        if module._frame then
            removeModuleEntry(module._frame)
            module._frame:Destroy()
        end
    end

    wrapper.set_title = wrapper.SetTitle
    wrapper.set_desc  = wrapper.SetDesc
    wrapper.lock      = wrapper.Lock
    wrapper.unlock    = wrapper.Unlock
    wrapper.highlight = wrapper.Highlight
    wrapper.destroy   = wrapper.Destroy

    attachElements(wrapper, module._ctx)
    Library._wind_all[wrapper] = wrapper

    Library._elements[flag] = wrapper
    wrapper.Flag = flag
    wrapper._cfg = {
        kind = "Toggle",
        get = function() return module._state end,
        set = function(v) module:change_state(v == true) end,
    }

    return wrapper
end

----------------------------------------------------------------
-- Tab (WindUI) ครอบ tab ของ Allusive
----------------------------------------------------------------
local function wrapTab(window, tabObj, o)
    local title = L(tostring(pick(o, "Title", "title") or "Tab"))
    local tab = {Type = "Tab", Title = title, _obj = tabObj, _window = window, _count = 0}
    local current = nil
    local locked = false
    local lockOverlay

    local function container()
        if not current then
            current = makeCard(tabObj, {Title = tab.Title})
        end
        return current
    end

    function tab:Section(so)
        current = makeCard(tabObj, so)
        return current
    end

    function tab:Toggle(to)
        to = to or {}
        local t = tostring(pick(to, "Type", "type") or "Toggle"):lower()
        if t == "checkbox" then
            local c = container()
            return c:Toggle(to)
        end
        return makeToggleModule(tab, to)
    end

    for _, name in ipairs(ELEMENT_NAMES) do
        if name ~= "Toggle" and name ~= "Section" then
            tab[name] = function(_, eo)
                local c = container()
                return c[name](c, eo or {})
            end
        end
    end

    function tab:Select()
        if tabObj._select then tabObj._select() end
    end

    local function ensureOverlay()
        if lockOverlay or not tabObj._button then return end
        lockOverlay = new("TextButton")
        lockOverlay.Text = ""
        lockOverlay.AutoButtonColor = false
        lockOverlay.BackgroundColor3 = Color3.new(0, 0, 0)
        lockOverlay.BackgroundTransparency = 0.6
        lockOverlay.BorderSizePixel = 0
        lockOverlay.Size = UDim2.new(1, 0, 1, 0)
        lockOverlay.ZIndex = 10
        lockOverlay.Visible = false
        lockOverlay.Parent = tabObj._button

        local c = new("UICorner")
        c.CornerRadius = UDim.new(0, 8)
        c.Parent = lockOverlay
    end

    function tab:Lock()
        ensureOverlay()
        locked = true
        if lockOverlay then lockOverlay.Visible = true end
    end

    function tab:Unlock()
        locked = false
        if lockOverlay then lockOverlay.Visible = false end
    end

    function tab:SetTitle(t)
        tab.Title = L(tostring(t))
        if tabObj._label then tabObj._label.Text = tab.Title end
    end

    function tab:SetDesc() end

    function tab:ScrollToTheElement(index)
        local c = current
        if not c or not c.Frame then return end
        local scroll = c.Frame.Parent
        if scroll and scroll:IsA("ScrollingFrame") then
            scroll.CanvasPosition = Vector2.new(0, math.max(0, c.Frame.AbsolutePosition.Y - scroll.AbsolutePosition.Y + scroll.CanvasPosition.Y - 4))
        end
    end

    function tab:Destroy()
        if tabObj._button then tabObj._button:Destroy() end
        if tabObj._left then tabObj._left:Destroy() end
        if tabObj._right then tabObj._right:Destroy() end
    end

    if pick(o, "Locked", "locked") == true then
        tab:Lock()
    end

    return tab
end

----------------------------------------------------------------
-- modal (Dialog / Popup / Key System)
----------------------------------------------------------------
local function newModalGui()
    local gui = new("ScreenGui")
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 100
    gui.Parent = getGuiParent()
    gui:SetAttribute(MARKER_ATTRIBUTE, randomString(14, 22))
    return gui
end

local function addModalButton(parent, b, onDone)
    local variant = tostring(pick(b, "Variant", "variant") or "Secondary"):lower()
    local iconId = iconAsset(pick(b, "Icon", "icon"))

    local btn = new("TextButton")
    btn.AutoButtonColor = false
    btn.Text = L(tostring(pick(b, "Title", "title") or "OK"))
    btn.FontFace = TITLE_FONT
    btn.TextSize = 12
    btn.BorderSizePixel = 0
    btn.Size = UDim2.new(0, 0, 0, 30)
    btn.AutomaticSize = Enum.AutomaticSize.X
    btn.Parent = parent

    local pad = new("UIPadding")
    pad.PaddingLeft = UDim.new(0, iconId ~= "" and 30 or 14)
    pad.PaddingRight = UDim.new(0, 14)
    pad.Parent = btn

    local corner = new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = btn

    local stroke = new("UIStroke")
    stroke.Color = Colors.Stroke
    stroke.Transparency = 0.3
    stroke.Parent = btn

    local bgT = 0.2
    if variant == "primary" then
        btn.BackgroundColor3 = Colors.Accent
        btn.TextColor3 = Colors.Text
        bgT = 0.05
        stroke.Transparency = 1
    elseif variant == "tertiary" then
        btn.BackgroundColor3 = Colors.CardDeep
        btn.TextColor3 = Colors.AccentSoft
        bgT = 1
        stroke.Transparency = 1
    else
        btn.BackgroundColor3 = Colors.CardDeep
        btn.TextColor3 = Colors.Text
    end
    btn.BackgroundTransparency = bgT

    if iconId ~= "" then
        local ic = new("ImageLabel")
        ic.BackgroundTransparency = 1
        ic.Image = iconId
        ic.ImageColor3 = btn.TextColor3
        ic.AnchorPoint = Vector2.new(0, 0.5)
        ic.Position = UDim2.new(0, -18, 0.5, 0)
        ic.Size = UDim2.fromOffset(14, 14)
        ic.Parent = btn
    end

    btn.MouseEnter:Connect(function()
        tween(btn, quintOut(0.15), {BackgroundTransparency = math.max(bgT - 0.12, 0)})
    end)
    btn.MouseLeave:Connect(function()
        tween(btn, quintOut(0.2), {BackgroundTransparency = bgT})
    end)

    btn.MouseButton1Click:Connect(function()
        callSafe(pick(b, "Callback", "callback"))
        onDone()
    end)

    return btn
end

-- Window:Dialog / WindUI:Popup
local function openDialog(cfg)
    cfg = cfg or {}
    local gui = newModalGui()
    local dialog = {Type = "Dialog"}
    local closed = false

    local overlay = new("TextButton")
    overlay.Name = "WindDialog"
    overlay.Text = ""
    overlay.AutoButtonColor = false
    overlay.BackgroundColor3 = Color3.new(0, 0, 0)
    overlay.BackgroundTransparency = 1
    overlay.BorderSizePixel = 0
    overlay.Size = UDim2.new(1, 0, 1, 0)
    overlay.Parent = gui
    tween(overlay, quintOut(0.3), {BackgroundTransparency = 0.45})

    local width = tonumber(pick(cfg, "Width", "width")) or 320
    local card = new("Frame")
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.Position = UDim2.new(0.5, 0, 0.5, 0)
    card.Size = UDim2.new(0, width, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundColor3 = Colors.Card
    card.BackgroundTransparency = 0.02
    card.BorderSizePixel = 0
    card.Parent = overlay

    local cardCorner = new("UICorner")
    cardCorner.CornerRadius = UDim.new(0, 14)
    cardCorner.Parent = card

    local cardStroke = new("UIStroke")
    cardStroke.Color = Colors.StrokeHot
    cardStroke.Transparency = 0.45
    cardStroke.Parent = card

    local cardPad = new("UIPadding")
    cardPad.PaddingTop = UDim.new(0, 16)
    cardPad.PaddingBottom = UDim.new(0, 16)
    cardPad.PaddingLeft = UDim.new(0, 16)
    cardPad.PaddingRight = UDim.new(0, 16)
    cardPad.Parent = card

    local cardLayout = new("UIListLayout")
    cardLayout.Padding = UDim.new(0, 10)
    cardLayout.SortOrder = Enum.SortOrder.LayoutOrder
    cardLayout.Parent = card

    local scale = new("UIScale")
    scale.Scale = 0.92
    scale.Parent = card
    tween(scale, quintOut(0.35), {Scale = 1})

    local head = new("Frame")
    head.BackgroundTransparency = 1
    head.Size = UDim2.new(1, 0, 0, 20)
    head.LayoutOrder = 1
    head.Parent = card

    local textInset = 0
    local iconId = iconAsset(pick(cfg, "Icon", "icon"))
    if iconId ~= "" then
        local ic = new("ImageLabel")
        ic.BackgroundTransparency = 1
        ic.Image = iconId
        ic.ImageColor3 = Colors.Accent
        ic.AnchorPoint = Vector2.new(0, 0.5)
        ic.Position = UDim2.new(0, 0, 0.5, 0)
        ic.Size = UDim2.fromOffset(18, 18)
        ic.Parent = head
        textInset = 26
    end

    local titleLabel = new("TextLabel")
    titleLabel.BackgroundTransparency = 1
    titleLabel.FontFace = BOLD_FONT
    titleLabel.TextSize = 15
    titleLabel.TextColor3 = Colors.Text
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    titleLabel.Text = L(tostring(pick(cfg, "Title", "title") or "Dialog"))
    titleLabel.Position = UDim2.fromOffset(textInset, 0)
    titleLabel.Size = UDim2.new(1, -textInset, 1, 0)
    titleLabel.Parent = head

    local content = pick(cfg, "Content", "content", "Desc", "desc")
    if content ~= nil and tostring(content) ~= "" then
        local contentLabel = new("TextLabel")
        contentLabel.BackgroundTransparency = 1
        contentLabel.FontFace = DESC_FONT
        contentLabel.TextSize = 12
        contentLabel.TextColor3 = Colors.SubText
        contentLabel.TextWrapped = true
        contentLabel.TextXAlignment = Enum.TextXAlignment.Left
        contentLabel.TextYAlignment = Enum.TextYAlignment.Top
        contentLabel.Text = L(tostring(content))
        contentLabel.Size = UDim2.new(1, 0, 0, 0)
        contentLabel.AutomaticSize = Enum.AutomaticSize.Y
        contentLabel.LayoutOrder = 2
        contentLabel.Parent = card
    end

    function dialog:Close()
        if closed then return end
        closed = true
        tween(overlay, quintOut(0.2), {BackgroundTransparency = 1})
        tween(scale, quintIn(0.2), {Scale = 0.92})
        task.delay(0.22, function()
            if gui then gui:Destroy() end
        end)
    end
    dialog.Destroy = dialog.Close

    local buttons = pick(cfg, "Buttons", "buttons")
    if type(buttons) == "table" and #buttons > 0 then
        local row = new("Frame")
        row.BackgroundTransparency = 1
        row.Size = UDim2.new(1, 0, 0, 30)
        row.AutomaticSize = Enum.AutomaticSize.Y
        row.LayoutOrder = 3
        row.Parent = card

        local rowLayout = new("UIListLayout")
        rowLayout.FillDirection = Enum.FillDirection.Horizontal
        rowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
        rowLayout.Padding = UDim.new(0, 8)
        rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
        rowLayout.Parent = row

        for i, b in ipairs(buttons) do
            local btn = addModalButton(row, b, function() dialog:Close() end)
            btn.LayoutOrder = i
        end
    end

    return dialog
end

----------------------------------------------------------------
-- WindUI:Notify
----------------------------------------------------------------
function WindUI:Notify(cfg)
    cfg = cfg or {}
    local handle = Library.SendNotification({
        title = L(tostring(pick(cfg, "Title", "title") or "Notification")),
        text = L(tostring(pick(cfg, "Content", "content", "Desc", "desc") or "")),
        icon = (function()
            local ic = pick(cfg, "Icon", "icon")
            if ic == nil then return nil end
            ic = tostring(ic):gsub("^%a+:", "")
            return ic
        end)(),
        duration = tonumber(pick(cfg, "Duration", "duration")) or 4,
    })

    return handle or {Close = function() end}
end

function WindUI:Popup(cfg)
    return openDialog(cfg)
end

----------------------------------------------------------------
-- Themes
----------------------------------------------------------------
local Themes = {}
local themeListeners = {}
local currentTheme = "Dark"

local function hexTheme(bg, card, stroke, accent, text, sub)
    return {
        Background = Color3.fromHex(bg),
        Card = Color3.fromHex(card),
        Stroke = Color3.fromHex(stroke),
        Accent = Color3.fromHex(accent),
        Text = Color3.fromHex(text),
        SubText = Color3.fromHex(sub),
    }
end

Themes.Dark        = {}   -- ว่าง = ใช้สีเดิมของ Allusive
Themes.Light       = hexTheme("#f2f3f7", "#ffffff", "#d5d8e2", "#4f46e5", "#15161c", "#6b7080")
Themes.Rose        = hexTheme("#150c10", "#1f1218", "#46232f", "#f43f5e", "#fdeef2", "#b98a97")
Themes.Plant       = hexTheme("#0b130e", "#111d15", "#24402e", "#22c55e", "#ecf8ef", "#8bb69a")
Themes.Red         = hexTheme("#140b0b", "#1e1111", "#442222", "#ef4444", "#fbeeee", "#b98a8a")
Themes.Indigo      = hexTheme("#0b0b14", "#12121f", "#26294a", "#6366f1", "#ececfa", "#9396c4")
Themes.Sky         = hexTheme("#0a1218", "#101b24", "#1f3b4d", "#0ea5e9", "#eaf6fd", "#86aac0")
Themes.Violet      = hexTheme("#0f0b17", "#171120", "#35265a", "#8b5cf6", "#f1ecfb", "#a595c8")
Themes.Amber       = hexTheme("#130f08", "#1d1710", "#46361a", "#f59e0b", "#fbf3e3", "#bda57a")
Themes.Emerald     = hexTheme("#08130f", "#0f1d17", "#1f4034", "#10b981", "#e9f8f2", "#81b8a4")
Themes.Midnight    = hexTheme("#060a14", "#0c1220", "#1b2a4a", "#3b82f6", "#e8eefb", "#8299c4")
Themes.Crimson     = hexTheme("#12070a", "#1c0d11", "#4a1c26", "#dc2626", "#fceaea", "#bc8084")
Themes.MonokaiPro  = hexTheme("#19181a", "#221f22", "#403e41", "#ffd866", "#fcfcfa", "#939293")
Themes.CottonCandy = hexTheme("#181220", "#211a2b", "#46375c", "#ff7eb6", "#fdf0fa", "#c39bb8")

local function applyThemeTable(t)
    for _, key in ipairs({"Background", "Card", "Stroke", "Accent", "Text", "SubText"}) do
        Colors[key] = t[key] or DefaultColors[key]
    end

    Colors.StrokeHot = deriveStrokeHot(Colors.Stroke)
    Colors.AccentSoft = deriveAccentSoft(Colors.Accent)
    Colors.AccentDim = deriveAccentDim(Colors.Accent)
    Colors.AccentGlow = Colors.Accent
    Colors.CardDeep = deriveCardDeep(Colors.Card)

    local ui = Library._wind_ui
    if ui and ui._ui then
        pcall(function() ui:apply_gui_theme() end)
    end
    runThemeHooks()
end

-- รับทั้งคีย์ของ WindUI (Dialog/Outline/Placeholder) และของ Allusive (Card/Stroke/SubText)
function WindUI:AddTheme(def)
    def = def or {}
    local name = tostring(def.Name or def.name or "Custom")

    local function c(...)
        local v = pick(def, ...)
        return toColor3(v)
    end

    Themes[name] = {
        Background = c("Background", "background"),
        Card = c("Card", "card", "Dialog", "dialog"),
        Stroke = c("Stroke", "stroke", "Outline", "outline"),
        Accent = c("Accent", "accent"),
        Text = c("Text", "text"),
        SubText = c("SubText", "subtext", "Placeholder", "placeholder"),
    }
    return Themes[name]
end

function WindUI:SetTheme(name)
    local t = Themes[name]
    if not t then
        warn("[Allusive] theme not found: " .. tostring(name))
        return false
    end

    currentTheme = name
    applyThemeTable(t)

    for _, cb in pairs(themeListeners) do
        pcall(cb, name)
    end
    return true
end

function WindUI:GetThemes() return Themes end
function WindUI:GetCurrentTheme() return currentTheme end

function WindUI:OnThemeChange(fn)
    local id = nextToken()
    themeListeners[id] = fn
    return {Disconnect = function() themeListeners[id] = nil end}
end

----------------------------------------------------------------
-- Localization
----------------------------------------------------------------
function WindUI:Localization(cfg)
    cfg = cfg or {}
    Loc.Enabled = pick(cfg, "Enabled", "enabled") ~= false
    Loc.Prefix = tostring(pick(cfg, "Prefix", "prefix") or "loc:")
    Loc.Default = tostring(pick(cfg, "DefaultLanguage", "defaultlanguage") or "en")
    Loc.Lang = Loc.Default
    Loc.Translations = pick(cfg, "Translations", "translations") or {}
    return Loc
end

function WindUI:SetLanguage(lang)
    Loc.Lang = tostring(lang)
end

----------------------------------------------------------------
-- misc global
----------------------------------------------------------------
function WindUI:Gradient(stops, props)
    local keys = {}
    for k in pairs(stops or {}) do table.insert(keys, k) end
    table.sort(keys, function(a, b) return (tonumber(a) or 0) < (tonumber(b) or 0) end)

    local colorKeys, transKeys = {}, {}
    for _, k in ipairs(keys) do
        local stop = stops[k]
        local pos = math.clamp((tonumber(k) or 0) / 100, 0, 1)
        table.insert(colorKeys, ColorSequenceKeypoint.new(pos, toColor3(stop.Color) or Color3.new(1, 1, 1)))
        table.insert(transKeys, NumberSequenceKeypoint.new(pos, tonumber(stop.Transparency) or 0))
    end

    if #colorKeys == 1 then
        table.insert(colorKeys, ColorSequenceKeypoint.new(1, colorKeys[1].Value))
        table.insert(transKeys, NumberSequenceKeypoint.new(1, transKeys[1].Value))
    end

    return {
        __gradient = true,
        Color = ColorSequence.new(colorKeys),
        Transparency = NumberSequence.new(transKeys),
        Rotation = props and props.Rotation or 0,
    }
end

function WindUI:SetFont(_) end            -- Allusive ใช้ Gotham คงที่
function WindUI:SetParent(_) end          -- GUI ถูกจัดการโดยไลบรารีเอง
function WindUI:ToggleAcrylic(_) end
function WindUI:SetNotificationLower(_) end
function WindUI.Creator.AddIcons(_, _) end

function WindUI:GetTransparency()
    local ui = Library._wind_ui
    if ui and ui._theme_container then
        return ui._theme_container.BackgroundTransparency >= 0.2
    end
    return false
end

function WindUI:GetWindowSize()
    local ui = Library._wind_ui
    if ui and ui._theme_container then
        local s = ui._theme_container.Size
        return UDim2.fromOffset(s.X.Offset, s.Y.Offset)
    end
    return UDim2.fromOffset(698, 479)
end

----------------------------------------------------------------
-- ConfigManager  (Folder/config/<name>.json)
----------------------------------------------------------------
local function makeConfigManager(folder)
    local dir = folder .. "/config"
    local manager = {Folder = folder, Path = dir, Configs = {}}

    local function ensure()
        if not fs.isfolder(folder) then fs.makefolder(folder) end
        if not fs.isfolder(dir) then fs.makefolder(dir) end
    end

    function manager:Init(_) return self end

    function manager:CreateConfig(name)
        name = tostring(name or "default")
        ensure()

        local path = dir .. "/" .. name .. ".json"
        local config = {Name = name, Path = path, Custom = {}}

        function config:Save()
            ensure()
            local data = {}
            for flag, el in pairs(Library._elements) do
                local c = el._cfg
                if c and c.get then
                    local ok, value = pcall(c.get)
                    if ok then data[tostring(flag)] = {type = c.kind, value = value} end
                end
            end
            data.__custom = self.Custom

            local ok, err = pcall(function()
                fs.writefile(path, HttpService:JSONEncode(data))
            end)
            if not ok then warn("[Allusive] config save failed: " .. tostring(err)) end
            return ok
        end

        function config:Load()
            if not fs.isfile(path) then return false end

            local ok, data = pcall(function()
                return HttpService:JSONDecode(fs.readfile(path))
            end)
            if not ok or type(data) ~= "table" then return false end

            for flag, entry in pairs(data) do
                if flag ~= "__custom" and type(entry) == "table" then
                    local el = Library._elements[flag]
                    if el and el._cfg and el._cfg.set then
                        pcall(el._cfg.set, entry.value)
                    end
                end
            end

            self.Custom = type(data.__custom) == "table" and data.__custom or {}
            return true
        end

        function config:Delete()
            if fs.isfile(path) then fs.delfile(path) end
            manager.Configs[name] = nil
            return true
        end

        function config:Set(key, value) self.Custom[key] = value end
        function config:Get(key) return self.Custom[key] end

        -- API เก่า: Config:Register("Flag", element)
        function config:Register(flag, element)
            if element and element._cfg == nil and element.Set then
                element.Flag = flag
                element._cfg = {
                    kind = element.Type or "Value",
                    get = function() return element.Value end,
                    set = function(v) element:Set(v) end,
                }
            end
            if element then Library._elements[flag] = element end
            return element
        end

        manager.Configs[name] = config
        return config
    end

    function manager:GetConfig(name) return manager.Configs[name] end

    function manager:AllConfigs()
        ensure()
        local names = {}
        local ok, files = pcall(fs.listfiles, dir)
        if ok and type(files) == "table" then
            for _, p in ipairs(files) do
                local n = tostring(p):match("([^/\\]+)%.json$")
                if n then table.insert(names, n) end
            end
        end
        table.sort(names)
        return names
    end

    function manager:DeleteConfig(name)
        local path = dir .. "/" .. tostring(name) .. ".json"
        if not fs.isfile(path) then return false, "config not found" end
        local ok, err = pcall(fs.delfile, path)
        manager.Configs[name] = nil
        return ok, err
    end

    return manager
end

----------------------------------------------------------------
-- Key System
--   KeySystem = {Title, Note, Key = "x" | {"x","y"}, KeyValidator = fn, URL, SaveKey,
--                Thumbnail = {Image, Title}}
----------------------------------------------------------------
local function runKeySystem(ks, folder)
    local keys = ks.Key
    local validator = pick(ks, "KeyValidator", "Validator", "keyvalidator")

    if keys == nil and validator == nil then
        warn("[Allusive] KeySystem: no Key / KeyValidator given, skipping key check")
        return true
    end

    local function check(key)
        key = tostring(key or ""):match("^%s*(.-)%s*$")
        if key == "" then return false end

        if type(validator) == "function" then
            local ok, res = pcall(validator, key)
            return ok and res == true
        end
        if type(keys) == "string" then return key == keys end
        if type(keys) == "table" then
            for _, k in ipairs(keys) do
                if tostring(k) == key then return true end
            end
        end
        return false
    end

    local saveKey = ks.SaveKey == true
    local savePath = folder .. "/key.txt"

    if saveKey then
        local ok, saved = pcall(function()
            if fs.isfile(savePath) then return fs.readfile(savePath) end
        end)
        if ok and saved and check(saved) then return true end
    end

    local gui = newModalGui()
    local done = false

    local overlay = new("Frame")
    overlay.BackgroundColor3 = Color3.new(0, 0, 0)
    overlay.BackgroundTransparency = 0.35
    overlay.BorderSizePixel = 0
    overlay.Size = UDim2.new(1, 0, 1, 0)
    overlay.Parent = gui

    local card = new("Frame")
    card.AnchorPoint = Vector2.new(0.5, 0.5)
    card.Position = UDim2.new(0.5, 0, 0.5, 0)
    card.Size = UDim2.new(0, 340, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundColor3 = Colors.Card
    card.BorderSizePixel = 0
    card.Parent = overlay

    local cardCorner = new("UICorner")
    cardCorner.CornerRadius = UDim.new(0, 14)
    cardCorner.Parent = card

    local cardStroke = new("UIStroke")
    cardStroke.Color = Colors.StrokeHot
    cardStroke.Transparency = 0.45
    cardStroke.Parent = card

    local cardPad = new("UIPadding")
    cardPad.PaddingTop = UDim.new(0, 16)
    cardPad.PaddingBottom = UDim.new(0, 16)
    cardPad.PaddingLeft = UDim.new(0, 16)
    cardPad.PaddingRight = UDim.new(0, 16)
    cardPad.Parent = card

    local cardLayout = new("UIListLayout")
    cardLayout.Padding = UDim.new(0, 10)
    cardLayout.SortOrder = Enum.SortOrder.LayoutOrder
    cardLayout.Parent = card

    local order = 0
    local function nextOrder()
        order = order + 1
        return order
    end

    local thumb = pick(ks, "Thumbnail", "thumbnail")
    if type(thumb) == "table" and pick(thumb, "Image", "image") then
        local img = new("ImageLabel")
        img.BackgroundColor3 = Colors.CardDeep
        img.BorderSizePixel = 0
        img.ScaleType = Enum.ScaleType.Crop
        img.Size = UDim2.new(1, 0, 0, 110)
        img.LayoutOrder = nextOrder()
        applyImage(img, pick(thumb, "Image", "image"))
        img.Parent = card

        local ic = new("UICorner")
        ic.CornerRadius = UDim.new(0, 8)
        ic.Parent = img
    end

    local titleLabel = new("TextLabel")
    titleLabel.BackgroundTransparency = 1
    titleLabel.FontFace = BOLD_FONT
    titleLabel.TextSize = 16
    titleLabel.TextColor3 = Colors.Text
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Text = L(tostring(pick(ks, "Title", "title") or (type(thumb) == "table" and pick(thumb, "Title", "title")) or "Key System"))
    titleLabel.Size = UDim2.new(1, 0, 0, 20)
    titleLabel.LayoutOrder = nextOrder()
    titleLabel.Parent = card

    local note = pick(ks, "Note", "note")
    if note then
        local noteLabel = new("TextLabel")
        noteLabel.BackgroundTransparency = 1
        noteLabel.FontFace = DESC_FONT
        noteLabel.TextSize = 12
        noteLabel.TextColor3 = Colors.SubText
        noteLabel.TextWrapped = true
        noteLabel.TextXAlignment = Enum.TextXAlignment.Left
        noteLabel.TextYAlignment = Enum.TextYAlignment.Top
        noteLabel.Text = L(tostring(note))
        noteLabel.Size = UDim2.new(1, 0, 0, 0)
        noteLabel.AutomaticSize = Enum.AutomaticSize.Y
        noteLabel.LayoutOrder = nextOrder()
        noteLabel.Parent = card
    end

    local field = new("Frame")
    field.BackgroundColor3 = Colors.CardDeep
    field.BackgroundTransparency = 0.2
    field.BorderSizePixel = 0
    field.Size = UDim2.new(1, 0, 0, 32)
    field.LayoutOrder = nextOrder()
    field.Parent = card

    local fieldCorner = new("UICorner")
    fieldCorner.CornerRadius = UDim.new(0, 8)
    fieldCorner.Parent = field

    local fieldStroke = new("UIStroke")
    fieldStroke.Color = Colors.Stroke
    fieldStroke.Transparency = 0.25
    fieldStroke.Parent = field

    local box = new("TextBox")
    box.BackgroundTransparency = 1
    box.FontFace = DESC_FONT
    box.TextSize = 12
    box.TextColor3 = Colors.Text
    box.PlaceholderText = "Enter key..."
    box.PlaceholderColor3 = Colors.SubText
    box.Text = ""
    box.ClearTextOnFocus = false
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.Position = UDim2.fromOffset(10, 0)
    box.Size = UDim2.new(1, -20, 1, 0)
    box.Parent = field

    local row = new("Frame")
    row.BackgroundTransparency = 1
    row.Size = UDim2.new(1, 0, 0, 30)
    row.AutomaticSize = Enum.AutomaticSize.Y
    row.LayoutOrder = nextOrder()
    row.Parent = card

    local rowLayout = new("UIListLayout")
    rowLayout.FillDirection = Enum.FillDirection.Horizontal
    rowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    rowLayout.Padding = UDim.new(0, 8)
    rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
    rowLayout.Parent = row

    local function submit()
        if check(box.Text) then
            if saveKey then
                pcall(function()
                    if not fs.isfolder(folder) then fs.makefolder(folder) end
                    fs.writefile(savePath, box.Text)
                end)
            end
            done = true
            gui:Destroy()
        else
            fieldStroke.Color = Colors.Danger
            fieldStroke.Transparency = 0
            Library.SendNotification({
                title = "Invalid key",
                text = "The key you entered is not valid",
                icon = "x",
                iconColor = Colors.Danger,
                duration = 3,
            })
            task.delay(1.2, function()
                if fieldStroke and fieldStroke.Parent then
                    tween(fieldStroke, quintOut(0.3), {Color = Colors.Stroke, Transparency = 0.25})
                end
            end)
        end
    end

    local url = pick(ks, "URL", "Url", "url")
    if url then
        local b = addModalButton(row, {Title = "Get key", Icon = "link", Callback = function()
            local clip = setclipboard or toclipboard
            if clip then pcall(clip, tostring(url)) end
            Library.SendNotification({title = "Link copied", text = tostring(url), icon = "check", duration = 3})
        end}, function() end)
        b.LayoutOrder = 1
    end

    local submitBtn = addModalButton(row, {Title = "Submit", Variant = "Primary", Callback = submit}, function() end)
    submitBtn.LayoutOrder = 2

    box.FocusLost:Connect(function(enter)
        if enter then submit() end
    end)

    repeat task.wait(0.1) until done or not gui.Parent
    return done
end

----------------------------------------------------------------
-- WindUI:CreateWindow
----------------------------------------------------------------
local function stripIconName(icon)
    if icon == nil or icon == "" then return nil end
    icon = tostring(icon)
    if icon:find("rbxassetid://", 1, true) then return icon end
    if icon:match("^%d+$") then return "rbxassetid://" .. icon end
    icon = icon:gsub("^%a+:", "")
    return icon
end

function WindUI:CreateWindow(cfg)
    cfg = cfg or {}

    local title = L(tostring(pick(cfg, "Title", "title") or "Allusive"))
    local folder = pick(cfg, "Folder", "folder")
    if folder == nil or folder == "" then
        folder = (title:gsub("[^%w_%-]", ""))
        if folder == "" then folder = "Allusive" end
    end
    folder = tostring(folder)

    -- Key system: บล็อกจนกว่าจะใส่คีย์ถูก
    local ks = pick(cfg, "KeySystem", "keysystem")
    if type(ks) == "table" then
        runKeySystem(ks, folder)
    end

    local icon = pick(cfg, "Icon", "icon")
    local logoAsset
    if icon ~= nil and icon ~= "" then
        logoAsset = isUrl(icon) and assetFromUrl(icon) or iconAsset(icon)
        if logoAsset == "" then logoAsset = nil end
    end

    local UI = Library.new({Name = title, Folder = folder, Logo = logoAsset})
    Library._wind_ui = UI
    Library._wrap_theme(UI)

    if logoAsset and UI._theme_logo then
        UI._theme_logo.ImageRectSize = Vector2.new(0, 0)   -- แสดงรูปเต็ม ไม่ crop 32x32
    end

    local Window = {
        Type = "Window",
        UI = UI,
        Title = title,
        Author = pick(cfg, "Author", "author"),
        Folder = folder,
        Tabs = {},
        Closed = false,
    }

    local callbacks = {open = {}, close = {}, destroy = {}}

    -- ห่อ change_visiblity เพื่อยิง OnOpen / OnClose ทุกทาง (ปุ่มลัด / ปุ่มย่อ / API)
    local origVis = UI.change_visiblity
    UI.change_visiblity = function(s, show)
        origVis(s, show)
        Window.Closed = not show
        for _, cb in ipairs(show and callbacks.open or callbacks.close) do
            pcall(cb)
        end
    end

    UI:load()

    ------------------------------------------------------------
    -- ToggleKey / Theme / Transparent / Size
    ------------------------------------------------------------
    local function setToggleKey(key)
        local kc = key
        if type(key) == "string" then
            kc = Enum.KeyCode[key]
        end
        if typeof(kc) ~= "EnumItem" then return end
        Library._config._gui.toggle_key = tostring(kc)
        saveConfig()
        UI:bind_gui_toggle_key()
    end

    local toggleKey = pick(cfg, "ToggleKey", "togglekey")
    if toggleKey ~= nil then setToggleKey(toggleKey) end

    local themeName = pick(cfg, "Theme", "theme")
    if themeName ~= nil then WindUI:SetTheme(themeName) end

    if pick(cfg, "Transparent", "transparent") == true then
        UI:Update1Run(WindUI.TransparencyValue or 0.35)
    elseif WindUI.TransparencyValue then
        UI:Update1Run(WindUI.TransparencyValue)
    end

    local function setScale(scale)
        scale = math.clamp(scale, 0.4, 1.6)
        UI._ui_scale = scale
        if UI._container_uiscale then UI._container_uiscale.Scale = scale end
    end

    local sizeCfg = pick(cfg, "Size", "size")
    if typeof(sizeCfg) == "UDim2" then
        setScale(math.min(sizeCfg.X.Offset / 698, sizeCfg.Y.Offset / 479))
    end

    ------------------------------------------------------------
    -- visibility
    ------------------------------------------------------------
    function Window:Open()
        if UI._ui and not UI._ui.Enabled then UI._ui.Enabled = true end
        UI._ui_open = true
        UI:change_visiblity(true)
    end

    function Window:Close()
        UI._ui_open = false
        UI:change_visiblity(false)
        return {Destroy = function() Window:Destroy() end}
    end

    function Window:Toggle()
        if UI._ui_open then Window:Close() else Window:Open() end
    end

    function Window:Destroy()
        for _, cb in ipairs(callbacks.destroy) do pcall(cb) end

        local all = {}
        for _, el in pairs(Library._wind_all) do table.insert(all, el) end
        for _, el in ipairs(all) do
            if el.Destroy then pcall(el.Destroy, el) end
        end

        if Library._wind_ui == UI then Library._wind_ui = nil end
        pcall(function()
            if UI._ui then UI._ui:Destroy() end
        end)
    end

    function Window:OnOpen(fn) table.insert(callbacks.open, fn) end
    function Window:OnClose(fn) table.insert(callbacks.close, fn) end
    function Window:OnDestroy(fn) table.insert(callbacks.destroy, fn) end

    ------------------------------------------------------------
    -- appearance
    ------------------------------------------------------------
    local tagRow, topbarRow, bgImage

    local function tagOffsetX()
        local label = UI._theme_client_name
        local w = label and label.Size.X.Offset or 68
        return 39 + w + 12
    end

    function Window:SetTitle(t)
        title = L(tostring(t))
        Window.Title = title

        local label = UI._theme_client_name
        if label then
            label.Text = title
            pcall(function()
                local b = getTextBounds(title, gotham(Enum.FontWeight.Bold), 15)
                label.Size = UDim2.new(0, math.max(68, b.X), 0, 14)
            end)
        end
        if tagRow then tagRow.Position = UDim2.new(0, tagOffsetX(), 0, 26) end
    end

    function Window:SetAuthor(a) Window.Author = a end
    function Window:SetToggleKey(key) setToggleKey(key) end
    function Window:SetUIScale(s) setScale(tonumber(s) or 1) end

    function Window:SetSize(size)
        if typeof(size) == "UDim2" then
            setScale(math.min(size.X.Offset / 698, size.Y.Offset / 479))
        end
    end

    local fullscreenPrev
    function Window:ToggleFullscreen()
        if fullscreenPrev then
            setScale(fullscreenPrev)
            fullscreenPrev = nil
        else
            fullscreenPrev = UI._ui_scale or 1
            local vp = workspace.CurrentCamera.ViewportSize
            setScale(math.min(vp.X * 0.96 / 698, vp.Y * 0.96 / 479))
        end
    end

    function Window:SetBackgroundImage(img)
        local container = UI._theme_container
        if not container then return end

        if not bgImage then
            bgImage = new("ImageLabel")
            bgImage.Name = "WindBackground"
            bgImage.BackgroundTransparency = 1
            bgImage.BorderSizePixel = 0
            bgImage.ScaleType = Enum.ScaleType.Crop
            bgImage.Size = UDim2.new(1, 0, 1, 0)
            bgImage.ZIndex = 0
            bgImage.ImageTransparency = tonumber(pick(cfg, "BackgroundImageTransparency")) or 0.4

            local c = new("UICorner")
            c.CornerRadius = UDim.new(0, 18)
            c.Parent = bgImage
            bgImage.Parent = container
        end

        applyImage(bgImage, img)
        if container.BackgroundTransparency < 0.55 then
            container.BackgroundTransparency = 0.55
        end
    end

    function Window:SetBackgroundImageTransparency(t)
        if bgImage then bgImage.ImageTransparency = tonumber(t) or 0.4 end
    end

    function Window:SetPanelBackground(visible)
        local container = UI._theme_container
        if container then
            container.BackgroundTransparency = visible and (WindUI.TransparencyValue or 0.04) or 0.85
        end
    end

    local bg = pick(cfg, "Background", "background")
    if type(bg) == "string" and not bg:find("^video:") then
        Window:SetBackgroundImage(bg)
    elseif type(bg) == "table" and bg.__gradient and UI._theme_container then
        local g = new("UIGradient")
        g.Color = bg.Color
        g.Transparency = bg.Transparency
        g.Rotation = bg.Rotation or 0
        g.Parent = UI._theme_container
    end

    function Window:EditOpenButton(_) return Window end   -- ปุ่มย่อของ Allusive ใช้งานอยู่แล้ว

    function Window:LockAll()
        for _, el in pairs(Library._wind_all) do
            if el.Lock then pcall(el.Lock, el) end
        end
    end

    function Window:UnlockAll()
        for _, el in pairs(Library._wind_all) do
            if el.Unlock then pcall(el.Unlock, el) end
        end
    end

    ------------------------------------------------------------
    -- tabs / sections / divider ในแถบซ้าย
    ------------------------------------------------------------
    function Window:Tab(to)
        to = to or {}
        local tabTitle = L(tostring(pick(to, "Title", "title") or "Tab"))
        local tabIcon = stripIconName(pick(to, "Icon", "icon")) or ""

        local tabObj = UI:create_tab(tabTitle, tabIcon, {})
        local tab = wrapTab(Window, tabObj, to)
        table.insert(Window.Tabs, tab)
        return tab
    end

    function Window:SelectTab(tab)
        if type(tab) == "number" then tab = Window.Tabs[tab] end
        if tab and tab.Select then tab:Select() end
    end

    function Window:Section(so)
        so = so or {}
        local sectionTitle = L(tostring(pick(so, "Title", "title") or ""))
        local tabsFrame = UI._theme_tabs_ref

        local label = new("TextLabel")
        label.Name = "SectionLabel"
        label.BackgroundTransparency = 1
        label.FontFace = BOLD_FONT
        label.TextSize = 10
        label.TextColor3 = Colors.SubText
        label.TextTransparency = 0.15
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Text = sectionTitle:upper()
        label.Size = UDim2.new(0, 129, 0, 22)
        label.LayoutOrder = UI._tab
        UI._tab = UI._tab + 1
        label.Parent = tabsFrame

        local pad = new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 8)
        pad.PaddingTop = UDim.new(0, 6)
        pad.Parent = label

        addThemeHook(function() label.TextColor3 = Colors.SubText end)

        local section = {Type = "TabSection", Title = sectionTitle}

        function section:Tab(to) return Window:Tab(to) end
        function section:Section(so2) return Window:Section(so2) end
        function section:SetTitle(t) label.Text = L(tostring(t)):upper() end
        function section:Destroy() label:Destroy() end

        return section
    end

    function Window:Divider()
        local tabsFrame = UI._theme_tabs_ref

        local holder = new("Frame")
        holder.Name = "SectionDivider"
        holder.BackgroundTransparency = 1
        holder.Size = UDim2.new(0, 129, 0, 9)
        holder.LayoutOrder = UI._tab
        UI._tab = UI._tab + 1
        holder.Parent = tabsFrame

        local line = new("Frame")
        line.AnchorPoint = Vector2.new(0.5, 0.5)
        line.Position = UDim2.new(0.5, 0, 0.5, 0)
        line.Size = UDim2.new(1, -16, 0, 1)
        line.BorderSizePixel = 0
        line.BackgroundColor3 = Colors.Stroke
        line.BackgroundTransparency = 0.38
        line.Parent = holder

        addThemeHook(function() line.BackgroundColor3 = Colors.Stroke end)
        return {Destroy = function() holder:Destroy() end}
    end

    ------------------------------------------------------------
    -- Tag (ชิปข้างชื่อ) และปุ่มบนหัวหน้าต่าง
    ------------------------------------------------------------
    function Window:Tag(to)
        to = to or {}
        local handler = UI._theme_container and UI._theme_container:FindFirstChild("Handler")
        if not handler then return nil end

        if not tagRow then
            tagRow = new("Frame")
            tagRow.Name = "WindTags"
            tagRow.BackgroundTransparency = 1
            tagRow.AnchorPoint = Vector2.new(0, 0.5)
            tagRow.Position = UDim2.new(0, tagOffsetX(), 0, 26)
            tagRow.Size = UDim2.new(0, 0, 0, 18)
            tagRow.AutomaticSize = Enum.AutomaticSize.X
            tagRow.Parent = handler

            local layout = new("UIListLayout")
            layout.FillDirection = Enum.FillDirection.Horizontal
            layout.VerticalAlignment = Enum.VerticalAlignment.Center
            layout.Padding = UDim.new(0, 6)
            layout.SortOrder = Enum.SortOrder.LayoutOrder
            layout.Parent = tagRow
        end

        local tagColor = toColor3(pick(to, "Color", "color"))

        local chip = new("Frame")
        chip.BackgroundColor3 = tagColor or Colors.Accent
        chip.BackgroundTransparency = tagColor and 0.2 or 0.75
        chip.BorderSizePixel = 0
        chip.Size = UDim2.new(0, 0, 0, 18)
        chip.AutomaticSize = Enum.AutomaticSize.X
        chip.Parent = tagRow

        local chipCorner = new("UICorner")
        chipCorner.CornerRadius = UDim.new(0, 6)
        chipCorner.Parent = chip

        if pick(to, "Border", "border") == true then
            local s = new("UIStroke")
            s.Color = tagColor or Colors.Accent
            s.Transparency = 0.4
            s.Parent = chip
        end

        local chipPad = new("UIPadding")
        chipPad.PaddingLeft = UDim.new(0, 7)
        chipPad.PaddingRight = UDim.new(0, 7)
        chipPad.Parent = chip

        local chipLayout = new("UIListLayout")
        chipLayout.FillDirection = Enum.FillDirection.Horizontal
        chipLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        chipLayout.Padding = UDim.new(0, 4)
        chipLayout.Parent = chip

        local iconId = iconAsset(pick(to, "Icon", "icon"))
        if iconId ~= "" then
            local ic = new("ImageLabel")
            ic.BackgroundTransparency = 1
            ic.Image = iconId
            ic.ImageColor3 = tagColor and Colors.Text or Colors.AccentSoft
            ic.Size = UDim2.fromOffset(11, 11)
            ic.LayoutOrder = 1
            ic.Parent = chip
        end

        local label = new("TextLabel")
        label.BackgroundTransparency = 1
        label.FontFace = BOLD_FONT
        label.TextSize = 10
        label.TextColor3 = tagColor and Colors.Text or Colors.AccentSoft
        label.Text = L(tostring(pick(to, "Title", "title") or ""))
        label.Size = UDim2.new(0, 0, 0, 18)
        label.AutomaticSize = Enum.AutomaticSize.X
        label.LayoutOrder = 2
        label.Parent = chip

        local tag = {Type = "Tag"}
        function tag:SetTitle(t) label.Text = L(tostring(t)) end
        function tag:SetColor(c)
            local col = toColor3(c)
            if col then
                chip.BackgroundColor3 = col
                chip.BackgroundTransparency = 0.2
            end
        end
        function tag:Destroy() chip:Destroy() end
        return tag
    end

    function Window:CreateTopbarButton(name, iconName, callback, order)
        local handler = UI._theme_container and UI._theme_container:FindFirstChild("Handler")
        if not handler then return nil end

        if not topbarRow then
            topbarRow = new("Frame")
            topbarRow.Name = "WindTopbar"
            topbarRow.BackgroundTransparency = 1
            topbarRow.AnchorPoint = Vector2.new(1, 0)
            topbarRow.Position = UDim2.new(1, -54, 0, 10)
            topbarRow.Size = UDim2.new(0, 0, 0, 32)
            topbarRow.AutomaticSize = Enum.AutomaticSize.X
            topbarRow.Parent = handler

            local layout = new("UIListLayout")
            layout.FillDirection = Enum.FillDirection.Horizontal
            layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
            layout.VerticalAlignment = Enum.VerticalAlignment.Center
            layout.Padding = UDim.new(0, 6)
            layout.SortOrder = Enum.SortOrder.LayoutOrder
            layout.Parent = topbarRow
        end

        local btn = new("TextButton")
        btn.Name = tostring(name or "TopbarButton")
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.BackgroundColor3 = Colors.CardDeep
        btn.BackgroundTransparency = 0.3
        btn.BorderSizePixel = 0
        btn.Size = UDim2.fromOffset(30, 30)
        btn.LayoutOrder = tonumber(order) or 100
        btn.Parent = topbarRow

        local corner = new("UICorner")
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = btn

        local stroke = new("UIStroke")
        stroke.Color = Colors.StrokeHot
        stroke.Transparency = 0.5
        stroke.Parent = btn

        local ic = new("ImageLabel")
        ic.BackgroundTransparency = 1
        ic.Image = iconAsset(iconName)
        ic.ImageColor3 = Colors.Accent
        ic.AnchorPoint = Vector2.new(0.5, 0.5)
        ic.Position = UDim2.new(0.5, 0, 0.5, 0)
        ic.Size = UDim2.fromOffset(15, 15)
        ic.Parent = btn

        btn.MouseButton1Click:Connect(function()
            callSafe(callback)
        end)

        addThemeHook(function()
            btn.BackgroundColor3 = Colors.CardDeep
            stroke.Color = Colors.StrokeHot
            ic.ImageColor3 = Colors.Accent
        end)

        return {Destroy = function() btn:Destroy() end}
    end

    ------------------------------------------------------------
    -- dialog / config
    ------------------------------------------------------------
    function Window:Dialog(dc)
        return openDialog(dc)
    end

    Window.ConfigManager = makeConfigManager(folder)

    return Window
end

----------------------------------------------------------------
-- ให้ใช้ Library ตรง ๆ แบบ WindUI ได้: Library:CreateWindow / Library:Notify ...
----------------------------------------------------------------
for key, fn in pairs(WindUI) do
    if type(fn) == "function" and Library[key] == nil then
        Library[key] = fn
    end
end

Library.Elements = Elements
WindUI.Library = Library
Library.Version = Library.Version or WindUI.Version


return Library
