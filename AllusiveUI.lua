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

    task.delay(duration, function()
        tween(card, TweenInfo.new(0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {Position = UDim2.new(-1.08, 0, 0, 0)})
        task.delay(0.4, function()
            holder:Destroy()
        end)
    end)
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

return Library
