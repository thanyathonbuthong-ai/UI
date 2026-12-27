--[[
    Byte UI Library
    ---------------------------------------------------------------
    UI extracted from "raw (4).txt" and rebuilt as a reusable library.
    Look, sizes, colors, fonts, icons and animations match the original.

    Quick start
    ---------------------------------------------------------------
    local Library = loadstring(readfile("ByteUILibrary.lua"))()

    Library.new({
        Name   = "Byteverserys",       -- user card name
        Expiry = "Till:  Lifetime",    -- user card second line
        Logo   = "rbxassetid://84194878517331",
        AvatarUserId = 7329993111,
        FolderName   = "ByteUI",       -- save folder (flags + presets)
    })

    local tab  = Library:Create_Tab({ name = "Blatant", section_name = "Automation", icon = "shield-check" })
    local left = tab:Create_Section("left")                 -- no title
    local box  = tab:Create_Section("Triggerbot", "left")   -- with title

    left:Create_Toggle({ name = "Auto Parry", flag = "Auto_Parry", callback = function(v) end })
    left:Create_Slider({ name = "Accuracy", flag = "Accuracy", min = 1, max = 100, default = 50 })
    left:Create_Dropdown({ name = "Type", flag = "Type", options = { "A", "B" }, default = "A" })
    left:Create_ColorPicker({ name = "Color", flag = "Color", default = Color3.fromRGB(125, 109, 247) })
    left:Create_TextBox({ name = "Name", flag = "Name", placeholder = "Enter text..." })

    Library:Notify("Hello", 4)
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

repeat task.wait() until game:IsLoaded()

local Player = Players.LocalPlayer
while not Player do
    task.wait()
    Player = Players.LocalPlayer
end
local playerGui = Player:WaitForChild("PlayerGui")

local Library = { Flags = {}, Keybinds = {}, FolderName = "ByteUI" }

local Is_Mobile = UserInputService.TouchEnabled and not UserInputService.MouseEnabled

--// ------------------------------------------------------------------
--// Theme (exact values from the original UI)
--// ------------------------------------------------------------------
local C = {
    Window       = Color3.fromRGB(10, 11, 16),
    Panel        = Color3.fromRGB(14, 15, 20),
    PanelAlt     = Color3.fromRGB(21, 21, 26),
    Highlight    = Color3.fromRGB(23, 24, 32),
    Row          = Color3.fromRGB(39, 39, 47),
    Badge        = Color3.fromRGB(22, 23, 31),
    Popup        = Color3.fromRGB(9, 10, 15),
    Stroke       = Color3.fromRGB(47, 47, 58),
    Text         = Color3.fromRGB(243, 243, 247),
    TextMuted    = Color3.fromRGB(143, 143, 154),
    TextDim      = Color3.fromRGB(138, 138, 148),
    TextBreadcrumb = Color3.fromRGB(207, 207, 216),
    Accent       = Color3.fromRGB(125, 109, 247),
    ToggleOff    = Color3.fromRGB(37, 37, 47),
    KnobOff      = Color3.fromRGB(64, 64, 76),
    White        = Color3.fromRGB(255, 255, 255),
}

local MONT = "rbxasset://fonts/families/Montserrat.json"
local SEMI = Enum.FontWeight.SemiBold
local MED = Enum.FontWeight.Medium

local function font(weight)
    return Font.new(MONT, weight or MED, Enum.FontStyle.Normal)
end

--// ------------------------------------------------------------------
--// Instance helpers
--// ------------------------------------------------------------------
local function make(class, props, parent)
    local obj = Instance.new(class)

    if obj:IsA("GuiObject") then
        obj.BorderSizePixel = 0
    end
    if class == "TextLabel" or class == "TextButton" or class == "TextBox" or class == "ImageLabel" then
        obj.BackgroundTransparency = 1
    end
    if class == "TextButton" then
        obj.AutoButtonColor = false
        obj.Text = ""
    end

    for prop, value in pairs(props or {}) do
        obj[prop] = value
    end

    obj.Parent = parent
    return obj
end

local function corner(parent, radius)
    local c = Instance.new("UICorner")
    if radius then
        c.CornerRadius = radius
    end
    c.Parent = parent
    return c
end

local function stroke(parent, color, transparency, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Transparency = transparency or 0
    if thickness then
        s.Thickness = thickness
    end
    s.Parent = parent
    return s
end

-- UIShadow is an executor-side instance; skip silently if it is not available.
local function shadow(parent, transparency)
    local ok, obj = pcall(Instance.new, "UIShadow")
    if not ok or not obj then
        return nil
    end
    pcall(function()
        obj.Transparency = transparency
        obj.Parent = parent
    end)
    return obj
end

local function tween(obj, info, goal)
    local t = TweenService:Create(obj, info, goal)
    t:Play()
    return t
end

local function quint(time)
    return TweenInfo.new(time, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
end

local function text(parent, props)
    props.FontFace = props.FontFace or font(MED)
    return make("TextLabel", props, parent)
end

--// ------------------------------------------------------------------
--// Save / load (flags + presets)
--// ------------------------------------------------------------------
local function fsReady()
    return typeof(writefile) == "function" and typeof(readfile) == "function"
        and typeof(isfile) == "function" and typeof(isfolder) == "function"
        and typeof(makefolder) == "function"
end

local function encodeValue(value)
    if typeof(value) == "Color3" then
        return { __type = "Color3", R = value.R, G = value.G, B = value.B }
    end

    if type(value) == "table" then
        local out = {}
        for k, v in pairs(value) do
            out[k] = encodeValue(v)
        end
        return out
    end

    return value
end

local function decodeValue(value)
    if type(value) == "table" then
        if value.__type == "Color3" then
            return Color3.new(value.R or 0, value.G or 0, value.B or 0)
        end

        if value.R ~= nil and value.G ~= nil and value.B ~= nil and value.A == nil
            and value.__type == nil and value.keyName == nil then
            return Color3.new(value.R, value.G, value.B)
        end

        local out = {}
        for k, v in pairs(value) do
            out[k] = decodeValue(v)
        end
        return out
    end

    return value
end

local function flagsPath()
    return Library.FolderName .. "/" .. tostring(game.GameId) .. ".lua"
end

function Library.save_flags()
    if not fsReady() then
        return
    end

    pcall(function()
        writefile(flagsPath(), HttpService:JSONEncode(encodeValue(Library.Flags)))
    end)
end

function Library.load_flags()
    if not fsReady() then
        return
    end

    if not isfolder(Library.FolderName) then
        makefolder(Library.FolderName)
    end

    if not isfolder(Library.FolderName .. "/Presets") then
        makefolder(Library.FolderName .. "/Presets")
    end

    if not isfile(flagsPath()) then
        Library.save_flags()
        return
    end

    local ok, decoded = pcall(function()
        return decodeValue(HttpService:JSONDecode(readfile(flagsPath())))
    end)

    if ok and type(decoded) == "table" then
        Library.Flags = decoded
    else
        Library.save_flags()
    end
end

function Library:save_preset(name, flags)
    if not fsReady() then
        return
    end

    pcall(function()
        writefile(Library.FolderName .. "/Presets/" .. name .. ".json", HttpService:JSONEncode(encodeValue(flags)))
    end)
end

function Library:load_preset(name)
    if not fsReady() then
        return nil
    end

    local path = Library.FolderName .. "/Presets/" .. name .. ".json"
    if not isfile(path) then
        return nil
    end

    local ok, decoded = pcall(function()
        return decodeValue(HttpService:JSONDecode(readfile(path)))
    end)

    return ok and decoded or nil
end

function Library:list_presets()
    local list = {}

    if not fsReady() or typeof(listfiles) ~= "function" then
        return list
    end

    pcall(function()
        for _, presetPath in ipairs(listfiles(Library.FolderName .. "/Presets")) do
            local match = presetPath:match("[^/\\]+[/\\]Presets[/\\](.+)%.json")
            if match then
                table.insert(list, match)
            end
        end
    end)

    return list
end

function Library:validate(defaults, options)
    options = options or {}

    for k, v in pairs(defaults) do
        if options[k] == nil then
            options[k] = v
        end
    end

    return options
end

--// ------------------------------------------------------------------
--// Icons (Lucide + custom asset ids)
--// ------------------------------------------------------------------
local lucideOk, lucide = pcall(function()
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/mstudio45/lucide-roblox-direct/refs/heads/main/source.lua"))()
end)

local function isAssetUrl(value, allowAssetId)
    if typeof(value) ~= "string" then
        return false
    end

    return value:match("^content://") ~= nil
        or value:match("^rbxasset://%x+/") ~= nil
        or (allowAssetId == true and value:match("^rbxassetid://") ~= nil)
end

local function isCustomIcon(value)
    return typeof(value) == "string" and (
        value:match("^rbxasset://textures/") ~= nil
        or value:match("roblox%.com/asset/%?id=") ~= nil
        or value:match("rbxthumb://type=") ~= nil
    )
end

function Library:GetIcon(name)
    if not lucideOk or not lucide then
        return nil
    end

    local ok, result = pcall(lucide.GetAsset, name)
    if not ok then
        return nil
    end

    return result
end

function Library:GetCustomIcon(icon)
    if not icon then
        return nil
    end

    if tonumber(icon) then
        icon = string.format("rbxassetid://%s", tostring(icon))
    end

    if isAssetUrl(icon, true) then
        return { Url = icon, ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero }
    end

    if isCustomIcon(icon) then
        return { Url = icon, ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero, Custom = true }
    end

    return Library:GetIcon(icon)
end

--// ------------------------------------------------------------------
--// Notifications
--// ------------------------------------------------------------------
local notifyHolder

local function getNotifyHolder()
    if notifyHolder and notifyHolder.Parent then
        return notifyHolder
    end

    local gui = make("ScreenGui", { Name = "Zenthra Notification", ZIndexBehavior = Enum.ZIndexBehavior.Sibling, ResetOnSpawn = false }, playerGui)

    notifyHolder = make("Frame", {
        Name = "Notifications",
        Size = UDim2.new(0, 230, 0, 400),
        Position = UDim2.new(1, -16, 1, -16),
        AnchorPoint = Vector2.new(1, 1),
        BackgroundTransparency = 1,
        ZIndex = 10,
    }, gui)

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    layout.Padding = UDim.new(0, 8)
    layout.Parent = notifyHolder

    return notifyHolder
end

function Library:Notify(message, duration)
    duration = tonumber(duration) or 4

    local holder = getNotifyHolder()

    local slot = make("Frame", { Size = UDim2.fromOffset(230, 52), BackgroundTransparency = 1, ZIndex = 10 }, holder)

    local card = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(35, 35, 38),
        ZIndex = 10,
        Position = UDim2.fromOffset(260, 0),
    }, slot)
    corner(card, UDim.new(0, 10))

    local iconBox = make("Frame", {
        Position = UDim2.fromOffset(12, 14),
        Size = UDim2.fromOffset(24, 24),
        BackgroundColor3 = Color3.fromRGB(47, 47, 50),
        ZIndex = 11,
    }, card)
    corner(iconBox, UDim.new(0, 6))

    make("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        Font = Enum.Font.GothamBold,
        Text = "i",
        TextSize = 12,
        TextColor3 = Color3.fromRGB(236, 236, 236),
        ZIndex = 12,
    }, iconBox)

    make("TextLabel", {
        Position = UDim2.fromOffset(46, 12),
        Size = UDim2.new(1, -58, 0, 14),
        Font = Enum.Font.GothamBold,
        Text = tostring(message),
        TextSize = 12,
        TextColor3 = Color3.fromRGB(236, 236, 236),
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 11,
    }, card)

    local track = make("Frame", {
        Name = "track",
        Position = UDim2.fromOffset(46, 34),
        Size = UDim2.new(1, -60, 0, 3),
        BackgroundColor3 = Color3.fromRGB(56, 56, 59),
        ZIndex = 11,
    }, card)
    corner(track, UDim.new(0, 2))

    local fill = make("Frame", {
        Name = "fill",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(236, 236, 236),
        ZIndex = 12,
    }, track)
    corner(fill, UDim.new(0, 2))

    tween(fill, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 1, 0) })
    tween(card, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(0, 0) })

    task.delay(duration, function()
        local out = tween(card, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromOffset(260, 0) })

        out.Completed:Once(function()
            local collapse = tween(slot, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(230, 0) })

            collapse.Completed:Once(function()
                slot:Destroy()
            end)
        end)
    end)
end

--// ------------------------------------------------------------------
--// Key helpers
--// ------------------------------------------------------------------
local function inputToKey(input)
    if input.UserInputType == Enum.UserInputType.Keyboard then
        return input.KeyCode
    end

    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.MouseButton2
        or input.UserInputType == Enum.UserInputType.MouseButton3 then
        return input.UserInputType
    end

    return nil
end

local function keyToText(key)
    if typeof(key) == "EnumItem" then
        if key.EnumType == Enum.UserInputType then
            if key == Enum.UserInputType.MouseButton1 then return "M1" end
            if key == Enum.UserInputType.MouseButton2 then return "M2" end
            if key == Enum.UserInputType.MouseButton3 then return "M3" end
        end

        return (key.Name:gsub("Left", "L"):gsub("Right", "R"):gsub("Control", "Ctrl"):gsub("Shift", "Shf"))
    end

    return "None"
end

local modifierKeys = { Enum.KeyCode.LeftControl, Enum.KeyCode.RightControl, Enum.KeyCode.LeftAlt, Enum.KeyCode.RightAlt }

--// ------------------------------------------------------------------
--// Window builders
--// ------------------------------------------------------------------
local function buildMain(window, opts)
    local gui = make("ScreenGui", {
        Name = "Byte_UI",
        IgnoreGuiInset = true,
        ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        ResetOnSpawn = false,
    }, playerGui)
    window.Gui = gui

    local main = make("Frame", {
        Name = "Main_Menu_Window",
        BackgroundColor3 = C.Window,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.new(0, 718, 0, 440),
        Position = UDim2.new(0.5, 0, 0.5, 0),
    }, gui)
    corner(main, UDim.new(0, 14))
    window.Main = main

    window.Scale = Instance.new("UIScale")
    window._targetScale = Is_Mobile and 0.8 or 1
    window.Scale.Scale = window._targetScale
    window.Scale.Parent = main

    -- left panel -------------------------------------------------------
    local left = make("Frame", {
        Name = "left_panel",
        BackgroundColor3 = C.Panel,
        Size = UDim2.new(0, 180, 1, -32),
        Position = UDim2.new(-0.03755, 0, 0, 16),
    }, main)
    corner(left, UDim.new(0, 14))
    shadow(left, 0.55)
    window.LeftPanel = left

    window.TabContainer = make("Frame", {
        Name = "TabContainer",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 274),
        Position = UDim2.new(0, 0, 0, 90),
    }, left)
    local tabLayout = Instance.new("UIListLayout")
    tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tabLayout.Padding = UDim.new(0, 6)
    tabLayout.FillDirection = Enum.FillDirection.Vertical
    tabLayout.Parent = window.TabContainer

    make("ImageLabel", {
        Name = "IMG_Logo",
        ScaleType = Enum.ScaleType.Fit,
        Image = opts.Logo or "rbxassetid://84194878517331",
        Size = UDim2.new(0, 144, 0, 36),
        Position = UDim2.new(0, 18, 0, 14),
    }, left)

    -- user card ----------------------------------------------------------
    local card = make("Frame", {
        Name = "UserCard",
        BackgroundColor3 = C.PanelAlt,
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 158, 0, 32),
        Position = UDim2.new(0, 0, 1, -44),
    }, left)

    window.UserName = text(card, {
        Name = "Name",
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        FontFace = font(SEMI),
        TextColor3 = C.Text,
        Size = UDim2.new(0, 90, 0, 13),
        Text = opts.Name or "Byteverserys",
        Position = UDim2.new(0, 57, 0, 0),
    })
    window.UserName.Parent = card

    window.UserExpiry = text(card, {
        Name = "Expiry",
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        FontFace = font(SEMI),
        TextColor3 = Color3.fromRGB(143, 143, 154),
        Size = UDim2.new(0, 96, 0, 11),
        Text = opts.Expiry or "Till:  Lifetime",
        Position = UDim2.new(0, 57, 0, 15),
    })

    local avatar = make("ImageLabel", {
        Name = "IMG_Avatar",
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(opts.AvatarUserId or 7329993111) .. "&w=48&h=48",
        Size = UDim2.new(0, 32, 0, 31),
        Position = UDim2.new(0.09494, 0, 0.01989, 0),
    }, card)
    corner(avatar, UDim.new(1, 0))

    -- top bar ------------------------------------------------------------
    local top = make("Frame", {
        Name = "top_bar_content",
        BackgroundColor3 = Color3.fromRGB(27, 27, 34),
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -158, 0, 62),
        Position = UDim2.new(0, 158, 0, 0),
    }, main)

    local search = make("Frame", {
        Name = "search",
        BackgroundColor3 = C.Panel,
        Size = UDim2.new(0, 200, 0, 34),
        Position = UDim2.new(0, 8, 0, 23),
    }, top)
    corner(search, UDim.new(0, 10))
    stroke(search, C.Stroke, 0.55)

    make("ImageLabel", {
        Name = "IMG_SearchIcon",
        ScaleType = Enum.ScaleType.Fit,
        Image = "rbxassetid://109659294248163",
        Size = UDim2.new(0, 14, 0, 14),
        Position = UDim2.new(0, 12, 0, 10),
    }, search)

    window.SearchPlaceholder = text(search, {
        Name = "Placeholder",
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        FontFace = font(SEMI),
        TextColor3 = C.TextMuted,
        Size = UDim2.new(0, 160, 0, 34),
        Text = "Search...",
        Position = UDim2.new(0, 28, 0, 0),
    })

    window.SearchInput = make("TextBox", {
        Name = "Input",
        SelectionStart = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 2,
        TextSize = 12,
        TextColor3 = C.Text,
        FontFace = font(SEMI),
        ClearTextOnFocus = false,
        Size = UDim2.new(0, 160, 0, 34),
        Position = UDim2.new(0, 28, 0, 0),
        Text = "",
    }, search)

    window.SearchStroke = stroke(search, C.Accent, 1)

    -- config button --------------------------------------------------------
    local config = make("Frame", {
        Name = "LegitPvP_Button",
        BackgroundColor3 = C.Panel,
        Size = UDim2.new(0, 100, 0, 34),
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -7, 0, 23),
    }, top)
    corner(config, UDim.new(0, 10))
    window.ConfigButton = config

    window.ConfigLabel = text(config, {
        Name = "Label",
        AutomaticSize = Enum.AutomaticSize.X,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        FontFace = font(SEMI),
        TextColor3 = C.Text,
        Size = UDim2.new(0, 0, 0, 34),
        Text = "Config 1",
        Position = UDim2.new(0, 12, 0, 0),
    })

    window.ConfigLabel:GetPropertyChangedSignal("TextBounds"):Connect(function()
        local scale = window.Scale.Scale
        if scale > 0 then
            config.Size = UDim2.new(0, math.max(100, window.ConfigLabel.TextBounds.X / scale + 54), 0, 34)
        end
    end)

    make("ImageLabel", {
        Name = "IMG_FolderIcon",
        ScaleType = Enum.ScaleType.Fit,
        Image = "rbxassetid://10723386277",
        Size = UDim2.new(0, 16, 0, 16),
        Position = UDim2.new(1, -30, 0, 9),
    }, config)

    window.ConfigHit = make("TextButton", {
        Name = "Hit",
        ZIndex = 3,
        Size = UDim2.new(1, 0, 1, 0),
    }, config)

    -- tab indicator + highlight ---------------------------------------------
    window.Indicator = make("ImageLabel", {
        Name = "IMG_Indicator",
        Image = "rbxassetid://90362801488029",
        Size = UDim2.new(0, 3, 0, 15),
        Position = UDim2.new(0, 0, 0, 93),
    }, left)

    window.Highlight = make("Frame", {
        Name = "Highlight",
        BackgroundColor3 = C.Highlight,
        Size = UDim2.new(1, -26, 0, 23),
        Position = UDim2.new(0, 8, 0, 90),
        Visible = true,
        ZIndex = 0,
    }, left)
    corner(window.Highlight)
    stroke(window.Highlight, C.Stroke, 0.55)

    -- titles -----------------------------------------------------------------
    window.MainTitle = text(main, {
        Name = "MainTitle",
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        FontFace = font(SEMI),
        TextColor3 = C.Text,
        Size = UDim2.new(0, 200, 0, 16),
        Text = "",
        Position = UDim2.new(0, 166, 0, 92),
    })

    window.ExtraTitle = text(main, {
        Name = "ExtraTitle",
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        FontFace = font(SEMI),
        TextColor3 = C.Text,
        Size = UDim2.new(0, 200, 0, 16),
        Text = "Extras",
        Position = UDim2.new(0, 444, 0, 92),
    })
end

local function buildBreadcrumb(window)
    local crumb = make("Frame", {
        Name = "breadcrumb",
        BackgroundColor3 = Color3.fromRGB(27, 27, 34),
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -158, 0, 22),
        Position = UDim2.new(0, 158, 0, 62),
    }, window.Main)

    local chevron = make("ImageLabel", {
        Name = "IMG_BreadcrumbIcon",
        ScaleType = Enum.ScaleType.Fit,
        Size = UDim2.new(0, 15, 0, 15),
        Position = UDim2.new(0, 8, 0, 3),
    }, crumb)

    local icon = Library:GetIcon("chevron-right")
    if icon then
        chevron.Image = icon.Url
        chevron.ImageRectOffset = icon.ImageRectOffset
        chevron.ImageRectSize = icon.ImageRectSize
    end

    local sectionLabel = text(crumb, {
        Name = "Section",
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        FontFace = font(SEMI),
        TextColor3 = C.TextMuted,
        Size = UDim2.new(0, 48, 0, 22),
        Text = "",
        Position = UDim2.new(0, 25, 0, 0),
    })

    local arrow = text(crumb, {
        Name = "Arrow",
        TextSize = 18,
        FontFace = font(SEMI),
        TextColor3 = Color3.fromRGB(106, 106, 117),
        Size = UDim2.new(0, 25, 0, 26),
        Text = "",
        Position = UDim2.new(0, 72, 0, -4),
    })

    local arrowImage = make("ImageLabel", {
        BackgroundColor3 = C.White,
        Image = "rbxassetid://10709768347",
        Size = UDim2.new(0, 13, 0, 13),
        Position = UDim2.new(0.28, 0, 0.30769, 0),
    }, arrow)
    Instance.new("UIAspectRatioConstraint").Parent = arrowImage

    local elementLabel = text(crumb, {
        Name = "Element",
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        FontFace = font(SEMI),
        TextColor3 = C.TextBreadcrumb,
        Size = UDim2.new(0, 120, 0, 22),
        Text = "",
        Position = UDim2.new(0, 91, 0, 0),
    })

    window.BreadcrumbSection = sectionLabel
    window.BreadcrumbElement = elementLabel

    local function relayout()
        local scale = window._targetScale or 1
        if scale <= 0 then
            scale = 1
        end

        local sectionWidth = math.max(math.ceil(sectionLabel.TextBounds.X / scale), 1)
        sectionLabel.Size = UDim2.new(0, sectionWidth, 0, 22)
        sectionLabel.Position = UDim2.new(0, 25, 0, 0)

        local arrowX = 25 + sectionWidth + 2
        arrow.Position = UDim2.new(0, arrowX, 0, -4)

        local elementX = arrowX + 20 + 4
        elementLabel.Size = UDim2.new(0, math.max(math.ceil(elementLabel.TextBounds.X / scale), 1), 0, 22)
        elementLabel.Position = UDim2.new(0, elementX, 0, 0)
    end

    sectionLabel:GetPropertyChangedSignal("TextBounds"):Connect(relayout)
    elementLabel:GetPropertyChangedSignal("TextBounds"):Connect(relayout)
    task.defer(relayout)
end

local function buildKeybindWindow(window)
    local kpw = make("Frame", {
        Name = "KeybindWindow",
        BackgroundColor3 = C.Popup,
        ZIndex = 90,
        Size = UDim2.new(0, 150, 0, 76),
        Position = UDim2.new(0, 250, 0, 200),
        Visible = false,
        ClipsDescendants = true,
    }, window.Gui)
    corner(kpw, UDim.new(0, 10))
    stroke(kpw, Color3.fromRGB(48, 48, 58), 0, 0.45)
    window.kpw = kpw

    local newBind = make("Frame", {
        Name = "NewBind",
        BackgroundColor3 = C.Badge,
        ZIndex = 56,
        Size = UDim2.new(0, 134, 0, 26),
        Position = UDim2.new(0, 8, 0, 8),
    }, kpw)
    corner(newBind, UDim.new(0, 7))
    window.kpw_nbf_s = stroke(newBind, C.Accent, 1)

    make("ImageLabel", {
        Name = "IMG_BindIcon",
        ScaleType = Enum.ScaleType.Fit,
        ImageColor3 = C.TextDim,
        Image = "rbxassetid://122878673716704",
        ZIndex = 56,
        Size = UDim2.new(0, 12, 0, 12),
        Position = UDim2.new(0, 9, 0, 7),
    }, newBind)

    window.kpw_nbf_p = text(newBind, {
        Name = "Placeholder",
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        FontFace = font(MED),
        TextColor3 = C.TextDim,
        ZIndex = 56,
        Size = UDim2.new(0, 82, 0, 26),
        Text = "New bind",
        Position = UDim2.new(0, 27, 0, 0),
    })

    make("ImageLabel", {
        Name = "IMG_Plus",
        ScaleType = Enum.ScaleType.Fit,
        ImageColor3 = C.TextDim,
        Image = "rbxassetid://101123124881873",
        ZIndex = 57,
        Size = UDim2.new(0, 12, 0, 12),
        Position = UDim2.new(0, 116, 0, 7),
    }, newBind)

    window.kpw_nbf_h = make("TextButton", { Name = "Hit", ZIndex = 57, Size = UDim2.new(1, 0, 1, 0) }, newBind)

    -- mode buttons -----------------------------------------------------------
    local toggleBtn = make("Frame", {
        Name = "ToggleButton",
        BackgroundColor3 = Color3.fromRGB(41, 43, 54),
        ZIndex = 56,
        Size = UDim2.new(0, 65, 0, 26),
        Position = UDim2.new(0, 8, 0, 42),
    }, kpw)
    corner(toggleBtn, UDim.new(0, 7))
    stroke(toggleBtn, Color3.fromRGB(84, 84, 100), 1)
    window.kpw_tb_h = make("TextButton", { Name = "Hit", ZIndex = 57, Size = UDim2.new(1, 0, 1, 0) }, toggleBtn)

    -- (ZIndex 56 here so the sliding selection pill, created after it, always renders above)
    local holdBtn = make("Frame", {
        Name = "HoldButton",
        BackgroundColor3 = Color3.fromRGB(41, 43, 54),
        ZIndex = 56,
        Size = UDim2.new(0, 65, 0, 26),
        Position = UDim2.new(0, 77, 0, 42),
    }, kpw)
    corner(holdBtn, UDim.new(0, 7))
    stroke(holdBtn, Color3.fromRGB(84, 84, 100), 1)
    window.kpw_hb_h = make("TextButton", { Name = "Hit", ZIndex = 57, Size = UDim2.new(1, 0, 1, 0) }, holdBtn)

    window.kpw_ms = make("Frame", {
        Name = "ModeSelection",
        BackgroundColor3 = Color3.fromRGB(125, 104, 246),
        ZIndex = 56,
        Size = UDim2.new(0, 65, 0, 26),
        Position = UDim2.new(0, 8, 0, 42),
    }, kpw)
    corner(window.kpw_ms, UDim.new(0, 7))

    window.kpw_tl = text(kpw, {
        Name = "ToggleLabel",
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Center,
        FontFace = font(SEMI),
        TextColor3 = Color3.fromRGB(34, 29, 72),
        ZIndex = 57,
        Size = UDim2.new(0, 65, 0, 26),
        Text = "Toggle",
        Position = UDim2.new(0, 8, 0, 42),
    })

    window.kpw_hl = text(kpw, {
        Name = "HoldLabel",
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Center,
        FontFace = font(SEMI),
        TextColor3 = Color3.fromRGB(244, 244, 248),
        ZIndex = 57,
        Size = UDim2.new(0, 65, 0, 26),
        Text = "Hold",
        Position = UDim2.new(0, 77, 0, 42),
    })

    -- wiring -------------------------------------------------------------------
    local function setMode(mode)
        local active = window.ActiveKeybindToggle
        if not active then
            return
        end

        active.KeybindMode = mode

        if Library.Keybinds[active] then
            Library.Keybinds[active].mode = mode
        end

        if active.flag and Library.Flags[active.flag .. "_keybind"] then
            Library.Flags[active.flag .. "_keybind"].mode = mode
            Library.save_flags()
        end

        local toggleMode = mode == "toggle"
        tween(window.kpw_ms, quint(0.2), { Position = UDim2.new(0, toggleMode and 8 or 77, 0, 42) })
        window.kpw_tl.TextColor3 = toggleMode and Color3.fromRGB(34, 29, 72) or Color3.fromRGB(244, 244, 248)
        window.kpw_hl.TextColor3 = toggleMode and Color3.fromRGB(244, 244, 248) or Color3.fromRGB(34, 29, 72)
    end

    window.kpw_nbf_h.MouseButton1Click:Connect(function()
        if not window.ActiveKeybindToggle then
            return
        end

        window.WaitingForKey = true
        window.kpw_nbf_p.Text = "Press a key..."
        window.kpw_nbf_p.TextColor3 = C.Accent
        tween(window.kpw_nbf_s, TweenInfo.new(0.2), { Transparency = 0 })
    end)

    window.kpw_tb_h.MouseButton1Click:Connect(function() setMode("toggle") end)
    window.kpw_hb_h.MouseButton1Click:Connect(function() setMode("hold") end)

    local function clearBind(active)
        active.Keybind = nil
        active.KeybindName = nil
        Library.Keybinds[active] = nil

        if active.flag then
            Library.Flags[active.flag .. "_keybind"] = nil
            Library.save_flags()
        end

        if active.BadgeText then
            active.BadgeText.Text = "···"
            active.BadgeText.TextColor3 = C.TextDim
        end

        if active.BadgeStroke then
            tween(active.BadgeStroke, TweenInfo.new(0.2), { Transparency = 1 })
        end
    end
    window.clearBind = clearBind

    -- capture the new key
    UserInputService.InputBegan:Connect(function(input)
        if not window.WaitingForKey then
            return
        end

        if input.KeyCode == Enum.KeyCode.End then
            window.WaitingForKey = false

            if window.ActiveKeybindToggle then
                clearBind(window.ActiveKeybindToggle)
            end

            window.kpw_nbf_p.Text = "New bind"
            window.kpw_nbf_p.TextColor3 = C.TextDim
            tween(window.kpw_nbf_s, TweenInfo.new(0.2), { Transparency = 1 })
            return
        end

        local pressed = inputToKey(input)
        if pressed == nil or table.find(modifierKeys, pressed) then
            return
        end

        window.WaitingForKey = false

        local active = window.ActiveKeybindToggle
        if not active then
            return
        end

        active.Keybind = pressed
        active.KeybindName = keyToText(pressed)
        active.KeybindMode = active.KeybindMode or "toggle"

        Library.Keybinds[active] = { key = pressed, mode = active.KeybindMode, flag = active.flag }

        if active.flag then
            Library.Flags[active.flag .. "_keybind"] = {
                keyName = pressed.Name,
                keyType = pressed.EnumType == Enum.KeyCode and "KeyCode" or "UserInputType",
                displayName = keyToText(pressed),
                mode = active.KeybindMode,
            }
            Library.save_flags()
        end

        window.kpw_nbf_p.Text = keyToText(pressed)
        window.kpw_nbf_p.TextColor3 = C.Text
        tween(window.kpw_nbf_s, TweenInfo.new(0.2), { Transparency = 1 })

        if active.BadgeText then
            active.BadgeText.Text = keyToText(pressed)
            active.BadgeText.TextColor3 = C.Accent
        end

        if active.BadgeStroke then
            tween(active.BadgeStroke, TweenInfo.new(0.2), { Transparency = 0 })
        end
    end)

    -- trigger bound keys
    UserInputService.InputBegan:Connect(function(input, processed)
        if processed or window.WaitingForKey then
            return
        end

        local pressed = inputToKey(input)
        if pressed == nil then
            return
        end

        for owner, bind in pairs(Library.Keybinds) do
            if bind.key == pressed and owner.flag then
                if bind.mode == "toggle" then
                    if not owner._keybindHeld then
                        owner._keybindHeld = true
                        pcall(function() owner:Toggle() end)
                    end
                elseif bind.mode == "hold" then
                    owner._keybindHeld = true
                    pcall(function() owner:Toggle(true) end)
                end
            end
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        local released = inputToKey(input)
        if released == nil then
            return
        end

        for owner, bind in pairs(Library.Keybinds) do
            if bind.key == released and owner.flag then
                owner._keybindHeld = false

                if bind.mode == "hold" then
                    pcall(function() owner:Toggle(false) end)
                end
            end
        end
    end)
end

local function buildColorPicker(window)
    local cpw = make("Frame", {
        Name = "color_picker_window",
        BackgroundColor3 = C.Popup,
        ZIndex = 90,
        Size = UDim2.new(0, 150, 0, 200),
        Position = UDim2.new(-0.04, 1098, 0.286, 240),
        Visible = false,
        ClipsDescendants = true,
    }, window.Gui)
    corner(cpw, UDim.new(0, 10))
    stroke(cpw, Color3.fromRGB(48, 48, 58), 0.45)
    window.cpw = cpw
    window.cpw_sh = shadow(cpw, 1)

    -- saturation / value palette
    local palette = make("Frame", {
        Name = "Palette",
        BackgroundColor3 = Color3.fromRGB(0, 110, 255),
        ClipsDescendants = true,
        Position = UDim2.new(0, 10, 0, 10),
        Size = UDim2.new(0, 106, 0, 106),
        ZIndex = 51,
    }, cpw)
    corner(palette, UDim.new(0, 6))
    window.cpw_pal = palette

    local whiteOverlay = make("Frame", {
        Name = "WhiteOverlay",
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 51,
    }, palette)
    corner(whiteOverlay, UDim.new(0, 6))
    local whiteGradient = Instance.new("UIGradient")
    whiteGradient.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
    whiteGradient.Parent = whiteOverlay

    local blackOverlay = make("Frame", {
        Name = "BlackOverlay",
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 51,
    }, palette)
    corner(blackOverlay, UDim.new(0, 6))
    local blackGradient = Instance.new("UIGradient")
    blackGradient.Rotation = 90
    blackGradient.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
    blackGradient.Parent = blackOverlay

    window.cpw_pal_sel = make("Frame", {
        Name = "Selector",
        BackgroundTransparency = 1,
        Position = UDim2.new(0.9, 0, 0, 0),
        Size = UDim2.new(0, 10, 0, 10),
        ZIndex = 52,
    }, palette)
    corner(window.cpw_pal_sel, UDim.new(0, 4))
    stroke(window.cpw_pal_sel, Color3.fromRGB(255, 255, 255), 0, 2)

    -- hue strip
    local hue = make("Frame", {
        Name = "HueStrip",
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        Position = UDim2.new(0, 124, 0, 10),
        Size = UDim2.new(0, 12, 0, 106),
        ZIndex = 51,
    }, cpw)
    corner(hue, UDim.new(0, 5))
    window.cpw_hue = hue

    local hueGradient = Instance.new("UIGradient")
    hueGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
        ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
        ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
        ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
        ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
    })
    hueGradient.Rotation = 90
    hueGradient.Parent = hue

    window.cpw_hue_k = make("Frame", {
        Name = "Knob",
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        Position = UDim2.new(0, 0, 0, 0),
        Size = UDim2.new(0, 12, 0, 9),
        ZIndex = 52,
    }, hue)
    corner(window.cpw_hue_k, UDim.new(0, 4))
    stroke(window.cpw_hue_k, Color3.fromRGB(31, 30, 38), 0, 2)

    -- alpha bar
    local alpha = make("Frame", {
        Name = "AlphaBar",
        BackgroundColor3 = Color3.fromRGB(42, 42, 52),
        ClipsDescendants = true,
        Position = UDim2.new(0, 10, 0, 124),
        Size = UDim2.new(0, 126, 0, 10),
        ZIndex = 51,
    }, cpw)
    corner(alpha, UDim.new(0, 6))
    window.cpw_alpha = alpha

    make("ImageLabel", {
        Name = "Checkers",
        Image = "rbxassetid://18274452449",
        ImageColor3 = Color3.fromRGB(255, 255, 255),
        ImageTransparency = 0.6,
        ScaleType = Enum.ScaleType.Tile,
        TileSize = UDim2.new(0, 6, 0, 6),
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 51,
    }, alpha)

    window.cpw_alpha_ramp = make("Frame", {
        Name = "Ramp",
        BackgroundColor3 = Color3.fromRGB(28, 108, 221),
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 51,
    }, alpha)
    corner(window.cpw_alpha_ramp, UDim.new(0, 6))
    local rampGradient = Instance.new("UIGradient")
    rampGradient.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
    rampGradient.Parent = window.cpw_alpha_ramp

    window.cpw_alpha_k = make("Frame", {
        Name = "Knob",
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        Position = UDim2.new(0.93, 0, 0, 0),
        Size = UDim2.new(0, 9, 0, 10),
        ZIndex = 52,
    }, alpha)
    corner(window.cpw_alpha_k, UDim.new(0, 4))
    stroke(window.cpw_alpha_k, Color3.fromRGB(30, 30, 38), 0, 2)

    -- hex field
    local hex = make("Frame", {
        Name = "HexField",
        BackgroundColor3 = C.Badge,
        Position = UDim2.new(0, 10, 0, 142),
        Size = UDim2.new(0, 126, 0, 24),
        ZIndex = 51,
    }, cpw)
    corner(hex, UDim.new(0, 6))

    window.cpw_hex_v = make("TextBox", {
        Name = "Value",
        Position = UDim2.new(0, 9, 0, 0),
        Size = UDim2.new(0, 108, 0, 24),
        ZIndex = 51,
        FontFace = font(MED),
        Text = "1C6CDDFF",
        TextColor3 = Color3.fromRGB(244, 244, 248),
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
    }, hex)

    -- state / logic --------------------------------------------------------
    local state = { hue = 0.6, saturation = 0.87, value = 0.87, alpha = 1, isOpen = false, currentTarget = nil }
    window.ColorPickerState = state

    local function currentColor()
        return Color3.fromHSV(state.hue, state.saturation, state.value)
    end

    local function hexText()
        local c = currentColor()
        return string.format("%02X%02X%02X%02X",
            math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5),
            math.floor(c.B * 255 + 0.5), math.floor(state.alpha * 255 + 0.5))
    end

    local function refresh()
        local color = currentColor()
        local info = quint(0.15)

        tween(window.cpw_pal, info, { BackgroundColor3 = Color3.fromHSV(state.hue, 1, 1) })
        tween(window.cpw_pal_sel, info, { Position = UDim2.new(math.min(state.saturation, 0.92), 0, math.min(1 - state.value, 0.92), 0) })
        tween(window.cpw_hue_k, info, { Position = UDim2.new(0, 0, math.min(state.hue, 0.92), 0) })
        tween(window.cpw_alpha_k, info, { Position = UDim2.new(math.min(state.alpha, 0.93), 0, 0, 0) })
        tween(window.cpw_alpha_ramp, info, { BackgroundColor3 = color })
        window.cpw_hex_v.Text = hexText()

        local target = state.currentTarget
        if target then
            tween(target.swatch, info, { BackgroundColor3 = color })

            if target.callback then
                target.callback(color)
            end

            if target.flag then
                Library.Flags[target.flag] = color
                Library.save_flags()
            end
        end
    end

    local function close()
        state.isOpen = false
        state.currentTarget = nil

        if window.cpw_sh then
            tween(window.cpw_sh, TweenInfo.new(0.2), { Transparency = 1 })
        end

        local closing = tween(cpw, quint(0.25), { Size = UDim2.new(0, 0, 0, 0) })
        closing.Completed:Once(function()
            cpw.Visible = false
        end)
    end
    window.closeColorPicker = close

    window.openColorPicker = function(swatch, callback, flag)
        if cpw.Visible and state.currentTarget and state.currentTarget.swatch == swatch then
            close()
            return
        end

        state.isOpen = true
        state.currentTarget = { swatch = swatch, callback = callback, flag = flag }

        local h, s, v = swatch.BackgroundColor3:ToHSV()
        state.hue, state.saturation, state.value, state.alpha = h, s, v, 1

        local swatchPos = swatch.AbsolutePosition
        local guiPos = window.Gui.AbsolutePosition
        cpw.Position = UDim2.new(0, swatchPos.X - guiPos.X - 150 - 8, 0, swatchPos.Y - guiPos.Y - (178 - swatch.AbsoluteSize.Y) / 2)
        cpw.Size = UDim2.new(0, 0, 0, 0)
        cpw.Visible = true

        if window.cpw_sh then
            tween(window.cpw_sh, TweenInfo.new(0.2), { Transparency = 0.55 })
        end
        tween(cpw, quint(0.25), { Size = UDim2.new(0, 150, 0, 178) })
        refresh()
    end

    -- dragging helpers
    local function track(parent, onMove)
        local hit = make("TextButton", { Name = "Hit", ZIndex = 53, Size = UDim2.new(1, 0, 1, 0) }, parent)
        local dragging = false

        hit.MouseButton1Down:Connect(function()
            dragging = true
            onMove(UserInputService:GetMouseLocation())
        end)

        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                onMove(input.Position)
            end
        end)

        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
    end

    track(palette, function(pos)
        local ap, as = palette.AbsolutePosition, palette.AbsoluteSize
        state.saturation = math.clamp((pos.X - ap.X) / math.max(1, as.X), 0, 1)
        state.value = 1 - math.clamp((pos.Y - ap.Y) / math.max(1, as.Y), 0, 1)
        refresh()
    end)

    track(hue, function(pos)
        state.hue = math.clamp((pos.Y - hue.AbsolutePosition.Y) / math.max(1, hue.AbsoluteSize.Y), 0, 0.999)
        refresh()
    end)

    track(alpha, function(pos)
        state.alpha = math.clamp((pos.X - alpha.AbsolutePosition.X) / math.max(1, alpha.AbsoluteSize.X), 0, 1)
        refresh()
    end)

    window.cpw_hex_v.FocusLost:Connect(function()
        local r, g, b, a = window.cpw_hex_v.Text:gsub("#", ""):upper():match("^(%x%x)(%x%x)(%x%x)(%x?%x?)$")

        if r then
            local color = Color3.fromRGB(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16))
            state.hue, state.saturation, state.value = color:ToHSV()
            state.alpha = (a ~= "" and tonumber(a, 16) / 255) or 1
        end

        refresh()
    end)

    -- click outside closes
    UserInputService.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end

        if cpw.Visible and state.isOpen and state.currentTarget then
            local p = input.Position
            local ap, as = cpw.AbsolutePosition, cpw.AbsoluteSize
            local sp, ss = state.currentTarget.swatch.AbsolutePosition, state.currentTarget.swatch.AbsoluteSize

            local insidePicker = p.X >= ap.X and p.X <= ap.X + as.X and p.Y >= ap.Y and p.Y <= ap.Y + as.Y
            local insideSwatch = p.X >= sp.X - 8 and p.X <= sp.X + ss.X + 8 and p.Y >= sp.Y - 8 and p.Y <= sp.Y + ss.Y + 8

            if not insidePicker and not insideSwatch then
                close()
            end
        end
    end)
end

--// ------------------------------------------------------------------
--// Presets window (config list)
--// ------------------------------------------------------------------
local function buildPresets(window, opts)
    local ef = make("Frame", {
        Name = "name_config_window",
        Visible = false,
        ZIndex = 60,
        BackgroundColor3 = C.Window,
        Size = UDim2.new(0, 236, 0, 490),
        Position = UDim2.new(0, 737, 0, 3),
        ClipsDescendants = true,
    }, window.Main)
    corner(ef, UDim.new(0, 12))
    stroke(ef, C.Stroke, 0.4)
    window.ef = ef

    make("ImageLabel", {
        Name = "IMG_CloudIcon",
        ZIndex = 61,
        ScaleType = Enum.ScaleType.Fit,
        ImageColor3 = Color3.fromRGB(151, 151, 162),
        Image = "rbxassetid://70621328130295",
        Size = UDim2.new(0, 18, 0, 18),
        Position = UDim2.new(0, 14, 0, 15),
    }, ef)

    text(ef, {
        Name = "Title",
        ZIndex = 61,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        FontFace = font(SEMI),
        TextColor3 = C.Text,
        Size = UDim2.new(0, 120, 0, 24),
        Text = "Presets",
        Position = UDim2.new(0, 40, 0, 12),
    })

    -- add button
    local addButton = make("Frame", {
        Name = "AddButton",
        ZIndex = 61,
        BackgroundColor3 = Color3.fromRGB(25, 24, 43),
        Size = UDim2.new(0, 26, 0, 26),
        Position = UDim2.new(0, 196, 0, 11),
    }, ef)
    corner(addButton, UDim.new(0, 7))
    stroke(addButton, Color3.fromRGB(85, 85, 101), 1)

    make("ImageLabel", {
        Name = "IMG_Add",
        ZIndex = 61,
        ScaleType = Enum.ScaleType.Fit,
        ImageColor3 = C.Text,
        Image = "rbxassetid://101123124881873",
        Size = UDim2.new(0, 14, 0, 14),
        Position = UDim2.new(0, 6, 0, 6),
    }, addButton)

    local addHit = make("TextButton", { Name = "Hit", ZIndex = 62, Size = UDim2.new(1, 0, 1, 0) }, addButton)

    -- search
    local presetSearch = make("Frame", {
        Name = "PresetSearch",
        ZIndex = 61,
        BackgroundColor3 = Color3.fromRGB(25, 24, 34),
        Size = UDim2.new(0, 174, 0, 34),
        Position = UDim2.new(0, 14, 0, 39),
    }, ef)
    corner(presetSearch)

    make("ImageLabel", {
        Name = "IMG_SearchIcon",
        ZIndex = 56,
        ScaleType = Enum.ScaleType.Fit,
        ImageColor3 = Color3.fromRGB(151, 151, 162),
        Image = "rbxassetid://72296609649861",
        Size = UDim2.new(0, 14, 0, 14),
        Position = UDim2.new(0, 10, 0, 10),
    }, presetSearch)

    local presetInput = make("TextBox", {
        Name = "Input",
        TextXAlignment = Enum.TextXAlignment.Left,
        PlaceholderColor3 = Color3.fromRGB(121, 121, 132),
        ZIndex = 61,
        TextSize = 12,
        TextColor3 = C.Text,
        FontFace = font(MED),
        ClearTextOnFocus = false,
        PlaceholderText = "Search",
        Size = UDim2.new(0, 130, 0, 34),
        Position = UDim2.new(0, 32, 0, 0),
        Text = "",
    }, presetSearch)

    -- sort button
    local sortButton = make("Frame", {
        Name = "SortButton",
        ZIndex = 61,
        BackgroundColor3 = Color3.fromRGB(25, 24, 34),
        Size = UDim2.new(0, 30, 0, 34),
        Position = UDim2.new(0, 192, 0, 50),
    }, ef)
    corner(sortButton)

    local sortIcon = make("ImageLabel", {
        Name = "IMG_SortIcon",
        ZIndex = 61,
        ScaleType = Enum.ScaleType.Fit,
        ImageColor3 = Color3.fromRGB(151, 151, 162),
        Image = "rbxassetid://117405374619280",
        Size = UDim2.new(0, 14, 0, 14),
        Position = UDim2.new(0, 8, 0, 10),
    }, sortButton)

    local sortHit = make("TextButton", { Name = "Hit", ZIndex = 62, Size = UDim2.new(1, 0, 1, 0) }, sortButton)
    stroke(sortButton, Color3.fromRGB(85, 85, 101), 0, 1)

    -- state ---------------------------------------------------------------------
    local colorRow = Color3.fromRGB(25, 24, 43)
    local colorRowHover = Color3.fromRGB(31, 30, 39)
    local colorRowActive = Color3.fromRGB(31, 30, 39)
    local nameIdle = Color3.fromRGB(150, 150, 161)
    local nameActive = C.Text
    local editIdle = Color3.fromRGB(120, 120, 131)
    local editActive = Color3.fromRGB(150, 150, 161)
    local deleteIdle = Color3.fromRGB(120, 120, 131)
    local deleteActive = Color3.fromRGB(224, 82, 76)
    local sortIdle = Color3.fromRGB(150, 150, 161)
    local sortActive = C.Accent

    local list = {}
    local current = nil
    local sorted = false
    local loading = true

    local marker = make("ImageLabel", {
        Name = "indicator",
        Size = UDim2.new(0, 3, 0, 18),
        Image = "rbxassetid://90362801488029",
        ImageColor3 = C.Accent,
        ZIndex = 62,
    }, nil)

    local function snapshot()
        local out = {}

        for k, value in pairs(Library.Flags) do
            if type(value) == "table" then
                local copy = {}
                for k2, entry in pairs(value) do
                    copy[k2] = entry
                end
                out[k] = copy
            else
                out[k] = value
            end
        end

        return out
    end

    local function applyFlags(flags)
        if not flags then
            return
        end

        for k in pairs(Library.Flags) do
            if k ~= "__lastPreset" then
                Library.Flags[k] = nil
            end
        end

        for k, value in pairs(flags) do
            Library.Flags[k] = value
        end
    end

    local function stripped(flags)
        local out = {}

        for k, value in pairs(flags or {}) do
            if k ~= "__lastPreset" then
                out[k] = value
            end
        end

        return out
    end

    local function persist()
        if loading then
            return
        end

        for _, entry in ipairs(list) do
            Library:save_preset(entry.name, stripped(entry.flags))
        end

        Library.Flags.__lastPreset = current and current.name or nil
        Library.save_flags()
    end

    local function refresh()
        local query = string.lower(presetInput.Text or "")
        local visible = {}

        for _, entry in ipairs(list) do
            if query == "" or string.find(string.lower(entry.name), query, 1, true) then
                table.insert(visible, entry)
            end
        end

        if sorted then
            table.sort(visible, function(a, b)
                return string.lower(a.name) < string.lower(b.name)
            end)
        end

        for _, entry in ipairs(list) do
            entry.row.Visible = false
        end

        for index, entry in ipairs(visible) do
            entry.row.Visible = true
            entry.row.Position = UDim2.new(0, 14, 0, 98 + (index - 1) * 42)
        end

        ef.Size = UDim2.new(0, 236, 0, math.max(300, 98 + #visible * 42 + 14))
    end
    window.RefreshPresets = refresh

    local function restyle()
        for _, entry in ipairs(list) do
            local active = entry == current
            tween(entry.row, quint(0.15), { BackgroundColor3 = active and colorRowActive or colorRow })
            entry.nameLabel.FontFace = font(active and SEMI or MED)
            entry.nameLabel.TextColor3 = active and nameActive or nameIdle
            entry.editIcon.ImageColor3 = active and editActive or editIdle
            entry.deleteIcon.ImageColor3 = active and deleteActive or deleteIdle
        end

        if current then
            marker.Parent = current.row
            marker.Position = UDim2.new(0, 0, 0, 8)
            window.ConfigLabel.Text = current.name
        end
    end

    local function selectPreset(entry)
        if current == entry then
            return
        end

        if current then
            current.flags = snapshot()
        end

        current = entry
        window.ApplyingPreset = true

        for k, value in pairs(Library.Flags) do
            if k ~= "__lastPreset" and type(value) == "boolean" then
                Library.Flags[k] = false
            end
        end

        for _, widget in ipairs(window.Widgets) do
            widget()
        end

        applyFlags(entry.flags)

        for _, widget in ipairs(window.Widgets) do
            widget()
        end

        window.ApplyingPreset = false
        restyle()
        persist()
    end

    local function addPreset(name, flags, makeCurrent)
        local row = make("Frame", {
            Name = "Config_" .. name:gsub("%s", "_"),
            BackgroundColor3 = colorRow,
            Position = UDim2.new(0, 14, 0, 98),
            Size = UDim2.new(0, 208, 0, 34),
            ZIndex = 61,
        }, ef)
        corner(row, UDim.new(0, 8))

        local nameLabel = make("TextLabel", {
            Name = "Name",
            Position = UDim2.new(0, 14, 0, 0),
            Size = UDim2.new(0, 130, 0, 34),
            ZIndex = 61,
            FontFace = font(MED),
            Text = name,
            TextColor3 = nameIdle,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, row)

        local editIcon = make("ImageLabel", {
            Name = "IMG_Edit",
            Position = UDim2.new(0, 150, 0, 9),
            Size = UDim2.new(0, 16, 0, 16),
            ZIndex = 61,
            Image = "rbxassetid://131819263664272",
            ImageColor3 = editIdle,
            ScaleType = Enum.ScaleType.Fit,
        }, row)

        local deleteIcon = make("ImageLabel", {
            Name = "IMG_Delete",
            Position = UDim2.new(0, 178, 0, 9),
            Size = UDim2.new(0, 16, 0, 16),
            ZIndex = 61,
            Image = "rbxassetid://126010725826757",
            ImageColor3 = deleteIdle,
            ScaleType = Enum.ScaleType.Fit,
        }, row)

        local record = { name = name, flags = flags or snapshot(), row = row, nameLabel = nameLabel, editIcon = editIcon, deleteIcon = deleteIcon }
        table.insert(list, record)

        local selectHit = make("TextButton", {
            Name = "Hit_Select",
            Size = UDim2.new(0, 144, 1, 0),
            Position = UDim2.new(0, 0, 0, 0),
            ZIndex = 62,
        }, row)

        selectHit.MouseEnter:Connect(function()
            if record ~= current then
                tween(row, quint(0.15), { BackgroundColor3 = colorRowHover })
            end
        end)

        selectHit.MouseLeave:Connect(function()
            if record ~= current then
                tween(row, quint(0.15), { BackgroundColor3 = colorRow })
            end
        end)

        selectHit.MouseButton1Click:Connect(function()
            selectPreset(record)
        end)

        local editHit = make("TextButton", {
            Name = "Hit_Edit",
            Size = UDim2.new(0, 24, 0, 24),
            Position = UDim2.new(0, 146, 0, 5),
            ZIndex = 63,
        }, row)

        editHit.MouseButton1Click:Connect(function()
            local box = make("TextBox", {
                BackgroundTransparency = 0,
                BackgroundColor3 = colorRowActive,
                Position = UDim2.new(0, 10, 0, 5),
                Size = UDim2.new(0, 132, 0, 24),
                ZIndex = 64,
                FontFace = font(MED),
                Text = record.name,
                TextColor3 = C.Text,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                ClearTextOnFocus = false,
            }, row)
            corner(box, UDim.new(0, 6))
            box:CaptureFocus()

            box.FocusLost:Connect(function()
                local newName = box.Text:gsub("^%s+", ""):gsub("%s+$", "")

                if newName ~= "" then
                    local oldName = record.name
                    record.name = newName
                    nameLabel.Text = newName

                    if record == current then
                        window.ConfigLabel.Text = newName
                    end

                    if oldName ~= newName and typeof(delfile) == "function" then
                        pcall(function()
                            delfile(Library.FolderName .. "/Presets/" .. oldName .. ".json")
                        end)
                    end
                end

                box:Destroy()
                refresh()
                persist()
            end)
        end)

        local deleteHit = make("TextButton", {
            Name = "Hit_Delete",
            Size = UDim2.new(0, 24, 0, 24),
            Position = UDim2.new(0, 174, 0, 5),
            ZIndex = 63,
        }, row)

        deleteHit.MouseButton1Click:Connect(function()
            if #list <= 1 then
                return
            end

            for index, entry in ipairs(list) do
                if entry == record then
                    table.remove(list, index)
                    break
                end
            end

            if typeof(delfile) == "function" then
                pcall(function()
                    delfile(Library.FolderName .. "/Presets/" .. record.name .. ".json")
                end)
            end

            if marker.Parent == row then
                marker.Parent = nil
            end

            row:Destroy()

            if current == record then
                current = nil

                if list[1] then
                    selectPreset(list[1])
                else
                    window.ConfigLabel.Text = "Config 1"
                end
            end

            refresh()
            persist()
        end)

        if makeCurrent then
            current = record
        end

        refresh()
        restyle()
        persist()
        return record
    end

    -- initial presets --------------------------------------------------------------
    local names = Library:list_presets()

    if #names > 0 then
        table.sort(names, function(a, b)
            return a < b
        end)

        for _, name in ipairs(names) do
            local loaded = Library:load_preset(name)

            if loaded then
                addPreset(name, loaded, false)
            end
        end

        local last = Library.Flags.__lastPreset
        for _, entry in ipairs(list) do
            if entry.name == last then
                current = entry
            end
        end
    else
        for index, name in ipairs(opts.Configs or { "Legit PvP", "Rage HVH" }) do
            addPreset(name, nil, index == 1)
        end
    end

    loading = false

    presetInput:GetPropertyChangedSignal("Text"):Connect(refresh)

    sortHit.MouseButton1Click:Connect(function()
        sorted = not sorted
        tween(sortIcon, quint(0.2), { ImageColor3 = sorted and sortActive or sortIdle })
        refresh()
    end)

    addHit.MouseButton1Click:Connect(function()
        local base = "Config " .. tostring(#list + 1)
        local name = base
        local counter = 1

        local function exists(candidate)
            for _, entry in ipairs(list) do
                if entry.name == candidate then
                    return true
                end
            end

            return false
        end

        while exists(name) do
            counter = counter + 1
            name = base .. " (" .. counter .. ")"
        end

        selectPreset(addPreset(name, snapshot(), true))
    end)

    refresh()
    restyle()

    -- open / close from the config button
    window.ConfigHit.MouseButton1Click:Connect(function()
        ef.Visible = not ef.Visible

        if ef.Visible then
            refresh()
            local size = ef.Size
            ef.Size = UDim2.new(0, 236, 0, 0)
            tween(ef, quint(0.25), { Size = size })
        else
            tween(ef, quint(0.25), { Size = UDim2.new(0, 0, 0, 0) })
        end
    end)
end

--// ------------------------------------------------------------------
--// Global search
--// ------------------------------------------------------------------
local function buildSearch(window)
    local input = window.SearchInput
    local placeholder = window.SearchPlaceholder
    local focusStroke = window.SearchStroke

    local function makeScroller(name, x)
        local scroller = make("ScrollingFrame", {
            Name = name,
            BackgroundTransparency = 1,
            Size = UDim2.new(0, 264, 0, 322),
            Position = UDim2.new(0, x, 0, 118),
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Color3.fromRGB(80, 80, 90),
            ClipsDescendants = true,
            Visible = false,
            CanvasSize = UDim2.new(0, 0, 0, 0),
        }, window.Main)

        local layout = Instance.new("UIListLayout")
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Padding = UDim.new(0, 10)
        layout.Parent = scroller

        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            scroller.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y)
        end)

        return scroller
    end

    local leftScroll = makeScroller("SearchScrollLeft", 166)
    local rightScroll = makeScroller("SearchScrollRight", 444)

    local function labelOf(child)
        local label = child:FindFirstChild("Label", true)

        if label and label:IsA("TextLabel") then
            return label.Text
        end

        return child.Name
    end

    local function containersOf(tab)
        return tab.AllContainers or { { container = tab.ContentContainer, section = tab.Section or "left" } }
    end

    input.Focused:Connect(function()
        tween(focusStroke, TweenInfo.new(0.2), { Transparency = 0 })
    end)

    input.FocusLost:Connect(function()
        tween(focusStroke, TweenInfo.new(0.2), { Transparency = 1 })
    end)

    input:GetPropertyChangedSignal("Text"):Connect(function()
        local query = string.lower(input.Text)

        if query == "" then
            placeholder.Visible = true
            leftScroll.Visible = false
            rightScroll.Visible = false

            for _, tab in ipairs(window.Tabs) do
                for _, entry in ipairs(containersOf(tab)) do
                    if entry.container.Parent ~= window.Main then
                        entry.container.Parent = window.Main
                    end

                    for _, child in ipairs(entry.container:GetChildren()) do
                        if child:IsA("GuiObject") then
                            child.Visible = true
                        end
                    end

                    entry.container.Visible = tab == window.CurrentTabs[entry.section]
                    entry.container.Position = UDim2.new(0, entry.section == "right" and 444 or 166, 0, 118)
                end
            end
        else
            placeholder.Visible = false
            leftScroll.Visible = true
            rightScroll.Visible = true

            local rightOrder, leftOrder = 0, 0

            for _, tab in ipairs(window.Tabs) do
                for _, entry in ipairs(containersOf(tab)) do
                    local matched = false

                    for _, child in ipairs(entry.container:GetChildren()) do
                        if child:IsA("GuiObject") then
                            if string.find(string.lower(labelOf(child)), query, 1, true) then
                                child.Visible = true
                                matched = true
                            else
                                child.Visible = false
                            end
                        end
                    end

                    if matched then
                        if entry.section == "right" then
                            entry.container.Parent = rightScroll
                            entry.container.LayoutOrder = rightOrder
                            rightOrder = rightOrder + 1
                        else
                            entry.container.Parent = leftScroll
                            entry.container.LayoutOrder = leftOrder
                            leftOrder = leftOrder + 1
                        end

                        entry.container.Position = UDim2.new(0, 0, 0, 0)
                        entry.container.Visible = true
                    else
                        entry.container.Visible = false

                        if entry.container.Parent ~= window.Main then
                            entry.container.Parent = window.Main
                        end
                    end
                end
            end
        end
    end)
end

--// ------------------------------------------------------------------
--// Window behaviour (open/close, dragging, mobile button)
--// ------------------------------------------------------------------
local function buildBehaviour(window, opts)
    local gui, main, scale = window.Gui, window.Main, window.Scale
    local info = TweenInfo.new(0.65, Enum.EasingStyle.Back, Enum.EasingDirection.InOut)

    function window.Open()
        gui.Enabled = true
        scale.Scale = 0
        tween(scale, info, { Scale = window._targetScale })
    end

    function window.Close()
        local closing = tween(scale, info, { Scale = 0 })
        closing.Completed:Wait()
        gui.Enabled = false
    end

    function window.ToggleVisible()
        if gui.Enabled then
            window.Close()
        else
            window.Open()
        end
    end

    local toggleKeys = opts.ToggleKeys or { Enum.KeyCode.RightControl, Enum.KeyCode.Insert, Enum.KeyCode.RightAlt, Enum.KeyCode.LeftAlt }

    UserInputService.InputBegan:Connect(function(input, processed)
        if processed then
            return
        end

        if table.find(toggleKeys, input.KeyCode) then
            if gui.Enabled then
                window.Close()
            else
                gui.Enabled = true
                tween(scale, info, { Scale = window._targetScale })
            end
        end
    end)

    -- dragging
    main.Active = true
    main.Selectable = true

    local dragging, dragStart, startPos = false, nil, nil

    main.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
        end
    end)

    main.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- mobile floating button
    if not Is_Mobile then
        return
    end

    local mobileGui = make("ScreenGui", { Name = "Mobile_Gui", ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, CoreGui)
    window.MobileGui = mobileGui

    local button = make("TextButton", {
        Name = "Mobile",
        Modal = false,
        TextSize = 14,
        TextColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0,
        BackgroundColor3 = Color3.fromRGB(28, 29, 34),
        FontFace = font(SEMI),
        Size = UDim2.new(0, 122, 0, 38),
        BorderColor3 = Color3.fromRGB(0, 0, 0),
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -4, 0.918, -5),
    }, mobileGui)
    corner(button, UDim.new(0, 13))

    make("ImageLabel", {
        Name = "Shadow",
        ZIndex = 0,
        ImageTransparency = 0.2,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Image = "rbxassetid://17183270335",
        Size = UDim2.new(0, 140, 0, 58),
        Position = UDim2.new(0.5, 0, 0.5, 0),
    }, button)

    make("ImageLabel", {
        Name = "Icon",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Image = "rbxassetid://10709810463",
        Size = UDim2.new(0, 15, 0, 15),
        Position = UDim2.new(0.5, 0, 0.5, 0),
    }, button)

    local drag = { Dragging = false, DragStart = nil, StartPosition = nil, DragInput = nil }

    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            drag.Dragging = true
            drag.DragStart = input.Position
            drag.StartPosition = button.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    drag.Dragging = false
                end
            end)
        end
    end)

    button.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            drag.DragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == drag.DragInput and drag.Dragging then
            local delta = input.Position - drag.DragStart
            button.Position = UDim2.new(drag.StartPosition.X.Scale, drag.StartPosition.X.Offset + delta.X, drag.StartPosition.Y.Scale, drag.StartPosition.Y.Offset + delta.Y)
        end
    end)

    button.TouchTap:Connect(function()
        window.ToggleVisible()
    end)

    button.InputBegan:Connect(function(input, processed)
        if processed then
            return
        end

        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            window.ToggleVisible()
        end
    end)
end

--// ------------------------------------------------------------------
--// Library.new  (creates the window)
--// ------------------------------------------------------------------
function Library.new(a, b)
    local opts = (a == Library) and b or a
    opts = opts or {}

    Library.FolderName = opts.FolderName or Library.FolderName

    local previous = playerGui:FindFirstChild("Byte_UI")
    if previous then
        previous:Destroy()
    end

    Library.load_flags()

    local window = {
        CurrentTabs = { left = nil, right = nil },
        Tabs = {},
        ActiveKeybindToggle = nil,
        WaitingForKey = false,
        Widgets = {},
    }
    Library.Window = window

    buildMain(window, opts)
    buildPresets(window, opts)
    buildKeybindWindow(window)
    buildColorPicker(window)
    buildBreadcrumb(window)
    buildBehaviour(window, opts)
    buildSearch(window)

    return window
end

function Library:Destroy()
    local window = Library.Window
    if not window then
        return
    end

    if window.Gui then
        window.Gui:Destroy()
    end

    if window.MobileGui then
        window.MobileGui:Destroy()
    end

    Library.Window = nil
end

--// ------------------------------------------------------------------
--// Tabs
--// ------------------------------------------------------------------
function Library:Create_Tab(userOptions)
    local window = Library.Window
    assert(window, "Call Library.new() before Library:Create_Tab()")

    local tab = { Hover = false, Active = false, Section = "left" }

    local options = Library:validate({
        name = "Preview Tab",
        section_name = "Fallback",
        section = "left",
        icon = "rbxassetid://83752373575368",
    }, userOptions or {})

    tab.Section = string.lower(options.section or "left")
    table.insert(window.Tabs, tab)

    if not window.CurrentTabs[tab.Section] then
        window.CurrentTabs[tab.Section] = tab
    end

    local function applyTitles()
        if tab.Section == "right" then
            window.ExtraTitle.Text = options.name
        else
            window.BreadcrumbElement.Text = options.section_name or "Fallback"
            window.BreadcrumbSection.Text = options.name
            window.MainTitle.Text = options.name
        end
    end

    if window.CurrentTabs[tab.Section] == tab then
        applyTitles()
    end

    -- sidebar entry ----------------------------------------------------------
    tab.Entry = make("Frame", {
        Name = options.name,
        BackgroundColor3 = C.PanelAlt,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 25),
        Position = UDim2.new(0, 0, 0, 90),
    }, window.TabContainer)

    tab.Icon = make("ImageLabel", {
        Name = "IMG_Icon",
        ZIndex = 2,
        ScaleType = Enum.ScaleType.Fit,
        ImageColor3 = C.TextMuted,
        Size = UDim2.new(0, 14, 0, 14),
        Position = UDim2.new(0, 22, 0, 6),
    }, tab.Entry)

    local customIcon = Library:GetCustomIcon(options.icon)
    if customIcon then
        tab.Icon.Image = customIcon.Url
        tab.Icon.ImageRectOffset = customIcon.ImageRectOffset or Vector2.zero
        tab.Icon.ImageRectSize = customIcon.ImageRectSize or Vector2.zero
    end

    tab.Label = text(tab.Entry, {
        Name = "Label",
        ZIndex = 2,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        FontFace = font(SEMI),
        TextColor3 = C.TextMuted,
        Size = UDim2.new(1, -50, 0, 26),
        Text = options.name,
        Position = UDim2.new(0, 43, 0, 0),
        TextScaled = true,
    })

    local sizeConstraint = Instance.new("UITextSizeConstraint")
    sizeConstraint.MaxTextSize = 12
    sizeConstraint.MinTextSize = 7
    sizeConstraint.Parent = tab.Label

    tab.Hit = make("TextButton", { Name = "Hit", ZIndex = 3, Size = UDim2.new(1, 0, 1, 0) }, tab.Entry)

    local function setColors(active)
        tab.Icon.ImageColor3 = active and Color3.fromRGB(255, 255, 255) or C.TextMuted
        tab.Label.TextColor3 = active and Color3.fromRGB(255, 255, 255) or C.TextMuted
    end

    -- content container -----------------------------------------------------------
    tab.ContentContainer = make("Frame", {
        Name = options.name .. "_content",
        BackgroundColor3 = C.Panel,
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(0, 264, 0, 0),
        Position = UDim2.new(0, tab.Section == "right" and 444 or 166, 0, 118),
        Visible = window.CurrentTabs[tab.Section] == tab,
    }, window.Main)
    corner(tab.ContentContainer, UDim.new(0, 10))
    shadow(tab.ContentContainer, 0.55)

    local contentLayout = Instance.new("UIListLayout")
    contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
    contentLayout.Parent = tab.ContentContainer

    tab.AllContainers = { { container = tab.ContentContainer, section = tab.Section } }

    function tab.Activate()
        if tab.Active then
            return
        end

        local sections = {}
        for _, entry in ipairs(tab.AllContainers) do
            sections[entry.section] = true
        end

        for section in pairs(sections) do
            local other = window.CurrentTabs[section]
            if other ~= nil and other ~= tab then
                other.Deactivate()
            end
        end

        tab.Active = true

        for _, entry in ipairs(tab.AllContainers) do
            window.CurrentTabs[entry.section] = tab
            entry.container.Visible = true
        end
    end

    function tab.Deactivate()
        if not tab.Active then
            return
        end

        tab.Active = false
        tab.Hover = false

        for _, entry in ipairs(tab.AllContainers) do
            entry.container.Visible = false
        end
    end

    tab.Hit.MouseEnter:Connect(function()
        tab.Hover = true

        if not tab.Active then
            if not window.Highlight.Visible then
                window.Highlight.Visible = true
            end

            tab.Icon.ImageColor3 = Color3.fromRGB(200, 200, 200)
            tab.Label.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end)

    tab.Hit.MouseLeave:Connect(function()
        tab.Hover = false

        if not tab.Active then
            setColors(false)
        end
    end)

    tab.Hit.MouseButton1Click:Connect(function()
        local sections = {}
        for _, entry in ipairs(tab.AllContainers) do
            sections[entry.section] = true
        end

        for section in pairs(sections) do
            local other = window.CurrentTabs[section]

            if other and other ~= tab then
                other.Active = false

                if other.AllContainers then
                    for _, entry in ipairs(other.AllContainers) do
                        entry.container.Visible = false
                    end
                else
                    other.ContentContainer.Visible = false
                end

                other.Icon.ImageColor3 = C.TextMuted
                other.Label.TextColor3 = C.TextMuted
            end
        end

        tab.Active = true

        for _, entry in ipairs(tab.AllContainers) do
            entry.container.Visible = true
            window.CurrentTabs[entry.section] = tab
        end

        setColors(true)

        if not window.Highlight.Visible then
            window.Highlight.Visible = true
        end

        applyTitles()

        local scale = window._targetScale or 1
        if scale <= 0 then
            scale = 1
        end

        local entryH = tab.Entry.AbsoluteSize.Y
        local entryY = tab.Entry.AbsolutePosition.Y
        local panelY = window.LeftPanel.AbsolutePosition.Y

        local indicatorY = (entryY - panelY + (entryH - window.Indicator.AbsoluteSize.Y) / 2) / scale
        tween(window.Indicator, quint(0.25), { Position = UDim2.new(0, 0, 0, indicatorY) })

        local highlightY = (entryY - panelY + (entryH - window.Highlight.AbsoluteSize.Y) / 2) / scale
        tween(window.Highlight, quint(0.25), { Position = UDim2.new(0, 8, 0, highlightY) })
    end)

    if window.CurrentTabs[tab.Section] == tab then
        tab.Activate()
        setColors(true)
    end

    --// ----------------------------------------------------------------
    --// Components
    --// ----------------------------------------------------------------
    local function parentOf(o)
        return o.tab and o.tab.ContentContainer or tab.ContentContainer
    end

    function tab:Create_Toggle(userOpts)
        local o = Library:validate({ name = "Toggle", flag = nil, callback = nil, tab = nil }, userOpts or {})

        local toggle = { State = false, flag = o.flag, Keybind = nil, WaitingForKey = false }

        toggle.Row = make("Frame", {
            Name = o.name .. "_toggle",
            BackgroundColor3 = C.Row,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 38),
            LayoutOrder = 0,
        }, parentOf(o))

        toggle.Label = text(toggle.Row, {
            Name = "Label",
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            FontFace = font(MED),
            TextColor3 = C.TextMuted,
            Size = UDim2.new(0, 200, 0, 38),
            Text = o.name,
            Position = UDim2.new(0, 14, 0, 0),
        })

        -- keybind badge
        toggle.Badge = make("Frame", {
            Name = "KeybindBadge",
            BackgroundColor3 = C.Badge,
            AnchorPoint = Vector2.new(1, 0.5),
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.new(0, 0, 0, 22),
            Position = UDim2.new(1, -52, 0.5, 0),
        }, toggle.Row)
        corner(toggle.Badge, UDim.new(0, 7))

        local padding = Instance.new("UIPadding")
        padding.PaddingLeft = UDim.new(0, 6)
        padding.PaddingRight = UDim.new(0, 6)
        padding.Parent = toggle.Badge

        toggle.BadgeText = text(toggle.Badge, {
            Name = "Text",
            TextSize = 12,
            FontFace = font(SEMI),
            TextColor3 = C.TextDim,
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.new(0, 0, 1, 0),
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = "···",
        })

        local maxSize = Instance.new("UISizeConstraint")
        maxSize.MaxSize = Vector2.new(48, 22)
        maxSize.Parent = toggle.BadgeText

        toggle.KeybindHit = make("TextButton", {
            Name = "Keybind_Hit",
            ZIndex = 4,
            Size = UDim2.new(0, 44, 0, 26),
            Position = UDim2.new(1, -52, 0.5, 0),
            AnchorPoint = Vector2.new(1, 0.5),
        }, toggle.Row)
        corner(toggle.KeybindHit, UDim.new(0, 7))
        toggle.BadgeStroke = stroke(toggle.KeybindHit, C.Accent, 1)

        -- switch
        toggle.Track = make("Frame", {
            Name = "Toggle",
            BackgroundColor3 = C.ToggleOff,
            AnchorPoint = Vector2.new(1, 0.5),
            Size = UDim2.new(0, 30, 0, 17),
            Position = UDim2.new(1, -12, 0.5, 0),
        }, toggle.Row)
        corner(toggle.Track, UDim.new(1, 0))

        toggle.Knob = make("Frame", {
            Name = "Knob",
            BackgroundColor3 = C.KnobOff,
            Size = UDim2.new(0, 13, 0, 13),
            Position = UDim2.new(0, 2, 0, 2),
        }, toggle.Track)
        corner(toggle.Knob, UDim.new(1, 0))
        shadow(toggle.Knob, 0.75)

        toggle.Hit = make("TextButton", { Name = "Hit", ZIndex = 2, Size = UDim2.new(1, 0, 1, 0) }, toggle.Row)

        local function readState()
            if toggle.flag then
                return Library.Flags[toggle.flag]
            end

            return toggle.State
        end

        local function paint(on, animate)
            local trackGoal = { BackgroundColor3 = on and C.Accent or C.ToggleOff }
            local knobGoal = {
                Position = UDim2.new(0, on and 15 or 2, 0, 2),
                BackgroundColor3 = on and C.White or C.KnobOff,
            }

            if animate == false then
                toggle.Track.BackgroundColor3 = trackGoal.BackgroundColor3
                toggle.Knob.Position = knobGoal.Position
                toggle.Knob.BackgroundColor3 = knobGoal.BackgroundColor3
                return
            end

            if toggle._activeTweens then
                for _, running in ipairs(toggle._activeTweens) do
                    running:Cancel()
                end
            end

            toggle._activeTweens = {
                tween(toggle.Track, TweenInfo.new(0.2), trackGoal),
                tween(toggle.Knob, TweenInfo.new(0.2), knobGoal),
            }
        end

        paint(readState() and true or false, false)

        function toggle:Toggle(value)
            local new
            if value == nil then
                new = not (readState() or false)
            else
                new = value and true or false
            end

            toggle.State = new

            if toggle.flag then
                Library.Flags[toggle.flag] = new
            end

            paint(new)

            if not window.ApplyingPreset then
                pcall(Library.save_flags)
            end

            if o.callback then
                o.callback(new)
            end
        end

        function toggle:SetValue(value)
            toggle:Toggle(value)
        end

        function toggle:GetValue()
            return readState() and true or false
        end

        if toggle.flag and Library.Flags[toggle.flag] == nil then
            Library.Flags[toggle.flag] = false
        end

        toggle:Toggle(readState() or false)

        toggle.Hit.MouseButton1Click:Connect(function()
            toggle:Toggle()
        end)

        -- keybind popup
        toggle.KeybindHit.MouseButton1Click:Connect(function()
            local kpw = window.kpw

            if not kpw.Visible then
                window.ActiveKeybindToggle = toggle
                window.WaitingForKey = false
                kpw.Size = UDim2.new(0, 0, 0, 0)
                kpw.Visible = true

                local rowPos = toggle.Row.AbsolutePosition
                local guiPos = window.Gui.AbsolutePosition
                local rowSize = toggle.Row.AbsoluteSize

                kpw.Position = UDim2.new(0, rowPos.X - guiPos.X + rowSize.X - 52 - 20 - 5 - 150, 0, rowPos.Y - guiPos.Y + (rowSize.Y - 76) / 2)

                if toggle.Keybind then
                    window.kpw_nbf_p.Text = toggle.KeybindName or "New bind"
                    window.kpw_nbf_p.TextColor3 = C.Text
                    tween(window.kpw_nbf_s, TweenInfo.new(0.2), { Transparency = 0 })
                else
                    window.kpw_nbf_p.Text = "New bind"
                    window.kpw_nbf_p.TextColor3 = C.TextDim
                    tween(window.kpw_nbf_s, TweenInfo.new(0.2), { Transparency = 1 })
                end

                if (toggle.KeybindMode or "toggle") == "toggle" then
                    window.kpw_ms.Position = UDim2.new(0, 8, 0, 42)
                    window.kpw_tl.TextColor3 = Color3.fromRGB(34, 29, 72)
                    window.kpw_hl.TextColor3 = Color3.fromRGB(244, 244, 248)
                else
                    window.kpw_ms.Position = UDim2.new(0, 77, 0, 42)
                    window.kpw_tl.TextColor3 = Color3.fromRGB(244, 244, 248)
                    window.kpw_hl.TextColor3 = Color3.fromRGB(34, 29, 72)
                end

                tween(kpw, quint(0.3), { Size = UDim2.new(0, 150, 0, 76) })
            else
                window.WaitingForKey = false
                tween(window.kpw_nbf_s, TweenInfo.new(0.2), { Transparency = 1 })

                local closing = tween(kpw, quint(0.3), { Size = UDim2.new(0, 0, 0, 0) })
                closing.Completed:Once(function()
                    kpw.Visible = false
                end)
            end
        end)

        toggle.KeybindHit.MouseButton2Click:Connect(function()
            if toggle.Keybind then
                window.clearBind(toggle)
            end
        end)

        -- restore saved bind
        if toggle.flag and Library.Flags[toggle.flag .. "_keybind"] then
            local saved = Library.Flags[toggle.flag .. "_keybind"]
            local key

            if saved.keyType == "KeyCode" then
                key = Enum.KeyCode[saved.keyName]
            elseif saved.keyType == "UserInputType" then
                key = Enum.UserInputType[saved.keyName]
            end

            if key then
                toggle.Keybind = key
                toggle.KeybindName = saved.displayName or key.Name
                toggle.KeybindMode = saved.mode or "toggle"
                Library.Keybinds[toggle] = { key = key, mode = toggle.KeybindMode, flag = toggle.flag }

                toggle.BadgeText.Text = toggle.KeybindName
                toggle.BadgeText.TextColor3 = C.Accent
                toggle.BadgeStroke.Transparency = 0
            end
        end

        if toggle.flag then
            table.insert(window.Widgets, function()
                pcall(function()
                    toggle:Toggle(Library.Flags[toggle.flag] == true)
                end)
            end)
        end

        return toggle
    end

    function tab:Create_Slider(userOpts)
        local o = Library:validate({
            name = "Slider", min = 0, max = 100, default = 50, suffix = "%", callback = nil, tab = nil, flag = nil,
        }, userOpts or {})

        local slider = { MouseDown = false, Hover = false, flag = o.flag }

        slider.Card = make("Frame", {
            Name = o.name .. "_slider",
            BackgroundColor3 = C.Panel,
            AutomaticSize = Enum.AutomaticSize.Y,
            Size = UDim2.new(0, 264, 0, 0),
            Position = UDim2.new(0, 0, 0, 0),
        }, parentOf(o))
        corner(slider.Card, UDim.new(0, 10))
        shadow(slider.Card, 0.55)

        local cardLayout = Instance.new("UIListLayout")
        cardLayout.SortOrder = Enum.SortOrder.LayoutOrder
        cardLayout.Parent = slider.Card

        make("Frame", {
            Name = "Divider_3",
            BackgroundColor3 = C.Row,
            Size = UDim2.new(1, 0, 0, 1),
            LayoutOrder = 3,
        }, slider.Card)

        slider.Row = make("Frame", {
            Name = "Row",
            Size = UDim2.new(1, 0, 0, 38),
            LayoutOrder = 4,
            BackgroundTransparency = 1,
        }, slider.Card)

        text(slider.Row, {
            Name = "Label",
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            FontFace = font(MED),
            TextColor3 = C.TextMuted,
            Size = UDim2.new(0, 200, 0, 38),
            Text = o.name,
            Position = UDim2.new(0, 14, 0, 0),
        })

        slider.ValueLabel = text(slider.Row, {
            Name = "Value",
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Right,
            FontFace = font(MED),
            TextColor3 = C.Text,
            AnchorPoint = Vector2.new(1, 0.5),
            Size = UDim2.new(0, 49, 0, 38),
            Text = tostring(o.default or 100) .. o.suffix,
            Position = UDim2.new(1, -95, 0.5, 0),
        })

        slider.Bar = make("Frame", {
            Name = "Slider",
            BackgroundColor3 = Color3.fromRGB(53, 53, 63),
            AnchorPoint = Vector2.new(1, 0.5),
            Size = UDim2.new(0, 75, 0, 4),
            Position = UDim2.new(1, -12, 0.5, 0),
        }, slider.Row)
        corner(slider.Bar, UDim.new(0, 2))

        local initial = ((o.default or 100) - (o.min or 0)) / ((o.max or 100) - (o.min or 0))

        slider.Fill = make("Frame", {
            Name = "Fill",
            BackgroundColor3 = C.Accent,
            Size = UDim2.fromScale(initial, 1),
        }, slider.Bar)
        corner(slider.Fill, UDim.new(0, 2))

        slider.Knob = make("Frame", {
            Name = "Knob",
            BackgroundColor3 = C.White,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.new(0, 10, 0, 10),
            Position = UDim2.new(initial, 0, 0.5, 0),
        }, slider.Bar)
        corner(slider.Knob, UDim.new(1, 0))
        stroke(slider.Knob, Color3.fromRGB(31, 31, 39), 0, 2)

        slider.Hit = make("TextButton", {
            Name = "Hit",
            ZIndex = 3,
            Size = UDim2.new(0, 91, 0, 26),
            Position = UDim2.new(1, -95, 0.5, -13),
        }, slider.Row)

        make("Frame", {
            Name = "Divider_5",
            BackgroundColor3 = C.Row,
            Size = UDim2.new(1, 0, 0, 1),
            LayoutOrder = 5,
        }, slider.Card)

        slider.Value = o.default

        function slider:SetValue(value, inputPosition)
            local ratio

            if value == nil then
                local x = (inputPosition or UserInputService:GetMouseLocation()).X
                ratio = math.clamp((x - slider.Bar.AbsolutePosition.X) / slider.Bar.AbsoluteSize.X, 0, 1)
                value = math.round((o.max - o.min) * ratio + o.min)
            else
                ratio = (value - o.min) / (o.max - o.min)
            end

            slider.Value = value
            slider.ValueLabel.Text = tostring(value) .. o.suffix
            slider.Fill.Size = UDim2.fromScale(ratio, 1)
            slider.Knob.Position = UDim2.new(ratio, 0, 0.5, 0)

            if slider.flag then
                Library.Flags[slider.flag] = slider:GetValue()

                if not window.ApplyingPreset then
                    Library.save_flags()
                end
            end

            if o.callback then
                o.callback(slider:GetValue())
            end
        end

        function slider:GetValue()
            return tonumber(slider.ValueLabel.Text:match("%-?%d+"))
        end

        slider.Hit.MouseEnter:Connect(function() slider.Hover = true end)
        slider.Hit.MouseLeave:Connect(function() slider.Hover = false end)

        local dragging = false

        slider.Hit.MouseButton1Down:Connect(function()
            dragging = true
            slider:SetValue(nil, UserInputService:GetMouseLocation())
        end)

        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                slider:SetValue(nil, input.Position)
            end
        end)

        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)

        if slider.flag then
            if Library.Flags[slider.flag] ~= nil then
                slider:SetValue(Library.Flags[slider.flag])
            else
                Library.Flags[slider.flag] = o.default or 39
            end

            table.insert(window.Widgets, function()
                if Library.Flags[slider.flag] ~= nil then
                    slider:SetValue(Library.Flags[slider.flag])
                end
            end)
        end

        return slider
    end

    function tab:Create_Dropdown(userOpts)
        local o = Library:validate({
            name = "Dropdown", options = { "Option 1", "Option 2", "Option 3" }, default = nil, callback = nil, flag = nil, tab = nil,
        }, userOpts or {})

        local dropdown = {
            Selected = (o.flag and Library.Flags[o.flag]) or o.default or o.options[1],
            flag = o.flag,
            Open = false,
        }

        dropdown.Row = make("Frame", {
            Name = o.name .. "_dropdown",
            BackgroundColor3 = C.Row,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 38),
            LayoutOrder = 0,
        }, parentOf(o))

        text(dropdown.Row, {
            Name = "Label",
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            FontFace = font(MED),
            TextColor3 = C.TextMuted,
            Size = UDim2.new(0, 120, 0, 38),
            Text = o.name,
            Position = UDim2.new(0, 14, 0, 0),
        })

        dropdown.Button = make("Frame", {
            Name = "DropdownButton",
            BackgroundColor3 = C.Row,
            AnchorPoint = Vector2.new(1, 0.5),
            Size = UDim2.new(0, 80, 0, 22),
            Position = UDim2.new(1, -12, 0.5, 0),
        }, dropdown.Row)
        corner(dropdown.Button, UDim.new(0, 6))
        shadow(dropdown.Button, 0.55)

        dropdown.ValueLabel = text(dropdown.Button, {
            Name = "Value",
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            FontFace = font(MED),
            TextColor3 = C.Text,
            Size = UDim2.new(1, -26, 1, 0),
            Text = dropdown.Selected,
            Position = UDim2.new(0, 8, 0, 0),
            TextTruncate = Enum.TextTruncate.AtEnd,
        })

        dropdown.Caret = make("ImageLabel", {
            Name = "IMG_Caret",
            ScaleType = Enum.ScaleType.Fit,
            Image = "rbxassetid://10709790948",
            ImageColor3 = C.TextMuted,
            Size = UDim2.new(0, 10, 0, 10),
            Position = UDim2.new(1, -15, 0, 6),
        }, dropdown.Button)

        dropdown.HoverStroke = stroke(dropdown.Button, Color3.fromRGB(70, 70, 86), 1)

        dropdown.Hit = make("TextButton", { Name = "Hit", ZIndex = 3, Size = UDim2.new(1, 0, 1, 0) }, dropdown.Button)

        dropdown.ValueLabel:GetPropertyChangedSignal("TextBounds"):Connect(function()
            local width = math.clamp(math.ceil(dropdown.ValueLabel.TextBounds.X) + 34, 58, 150)
            tween(dropdown.Button, quint(0.2), { Size = UDim2.new(0, width, 0, 22) })
        end)

        -- shared popup
        if not window.DropdownPopup then
            local popup = make("Frame", {
                Name = "dropdown_popup",
                BackgroundColor3 = C.Panel,
                ClipsDescendants = true,
                ZIndex = 52,
                Size = UDim2.new(0, 139, 0, 0),
                Position = UDim2.new(0, 500, 0, 200),
                Visible = false,
            }, window.Gui)
            corner(popup, UDim.new(0, 10))
            stroke(popup, C.Stroke, 0.4)

            window.DropdownPopup = popup
            window.DropdownPopupData = { window = popup, currentAnchor = nil, currentCallback = nil, currentDropdown = nil }

            window.closeDropdownPopup = function()
                local data = window.DropdownPopupData

                if data.currentDropdown then
                    data.currentDropdown.Open = false
                    tween(data.currentDropdown.Caret, quint(0.2), { Rotation = 0 })
                end

                data.currentAnchor = nil
                data.currentCallback = nil
                data.currentDropdown = nil

                local closing = tween(popup, quint(0.2), { Size = UDim2.new(0, popup.AbsoluteSize.X, 0, 0) })
                closing.Completed:Once(function()
                    popup.Visible = false
                end)
            end

            UserInputService.InputBegan:Connect(function(input)
                if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
                    return
                end

                if popup.Visible and window.DropdownPopupData.currentAnchor then
                    local p = input.Position
                    local ap, as = popup.AbsolutePosition, popup.AbsoluteSize
                    local anchor = window.DropdownPopupData.currentAnchor
                    local np, ns = anchor.AbsolutePosition, anchor.AbsoluteSize

                    local insidePopup = p.X >= ap.X and p.X <= ap.X + as.X and p.Y >= ap.Y and p.Y <= ap.Y + as.Y
                    local insideAnchor = p.X >= np.X - 4 and p.X <= np.X + ns.X + 4 and p.Y >= np.Y - 4 and p.Y <= np.Y + ns.Y + 4

                    if not insidePopup and not insideAnchor then
                        window.closeDropdownPopup()
                    end
                end
            end)
        end

        local function openPopup()
            local popup = window.DropdownPopup
            local anchor = dropdown.Button

            if popup.Visible and window.DropdownPopupData.currentAnchor == anchor then
                window.closeDropdownPopup()
                return
            end

            if popup.Visible then
                popup.Visible = false

                if window.DropdownPopupData.currentDropdown then
                    window.DropdownPopupData.currentDropdown.Open = false
                    window.DropdownPopupData.currentDropdown.Caret.Rotation = 0
                end
            end

            dropdown.Open = true
            window.DropdownPopupData.currentAnchor = anchor

            window.DropdownPopupData.currentCallback = function(selected)
                dropdown.Selected = selected
                dropdown.ValueLabel.Text = selected

                if dropdown.flag then
                    Library.Flags[dropdown.flag] = selected
                    Library.save_flags()
                end

                if o.callback then
                    o.callback(selected)
                end
            end

            window.DropdownPopupData.currentDropdown = dropdown
            tween(dropdown.Caret, quint(0.2), { Rotation = 180 })

            for _, child in ipairs(popup:GetChildren()) do
                if child:IsA("Frame") or child:IsA("TextButton") then
                    child:Destroy()
                end
            end

            local width = 139
            for _, option in ipairs(o.options) do
                width = math.max(width, #option * 7 + 54)
            end
            width = math.min(width, 240)

            local rows = {}

            for index, option in ipairs(o.options) do
                local selected = option == dropdown.Selected

                local row = make("Frame", {
                    Name = "Option_" .. option,
                    BackgroundColor3 = C.Row,
                    BackgroundTransparency = selected and 0 or 1,
                    Position = UDim2.new(0, 5, 0, 6 + (index - 1) * 26),
                    Size = UDim2.new(0, width - 10, 0, 26),
                    ZIndex = 53,
                }, popup)
                corner(row, UDim.new(0, 6))

                if selected then
                    make("ImageLabel", {
                        Name = "IMG_Check",
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.new(0, 9, 0.5, 0),
                        Size = UDim2.new(0, 12, 0, 12),
                        ZIndex = 53,
                        Image = "rbxassetid://86817768619372",
                        ImageColor3 = Color3.fromRGB(246, 246, 250),
                        ScaleType = Enum.ScaleType.Fit,
                        ImageTransparency = 1,
                    }, row)
                end

                local label = make("TextLabel", {
                    Name = "Label",
                    Position = UDim2.new(0, 30, 0, 0),
                    Size = UDim2.new(0, width - 46, 0, 26),
                    ZIndex = 53,
                    FontFace = font(selected and SEMI or MED),
                    Text = option,
                    TextColor3 = selected and Color3.fromRGB(246, 246, 250) or Color3.fromRGB(132, 132, 143),
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTransparency = 1,
                }, row)

                local hit = make("TextButton", { ZIndex = 54, Size = UDim2.new(1, 0, 1, 0) }, row)

                if not selected then
                    hit.MouseEnter:Connect(function()
                        tween(row, quint(0.15), { BackgroundTransparency = 0 })
                    end)

                    hit.MouseLeave:Connect(function()
                        tween(row, quint(0.15), { BackgroundTransparency = 1 })
                    end)
                end

                hit.MouseButton1Click:Connect(function()
                    local callback = window.DropdownPopupData.currentCallback
                    window.closeDropdownPopup()

                    if callback then
                        callback(option)
                    end
                end)

                table.insert(rows, { row = row, label = label, selected = selected })
            end

            local anchorPos = anchor.AbsolutePosition
            local guiPos = window.Gui.AbsolutePosition
            local anchorSize = anchor.AbsoluteSize
            local height = 12 + #o.options * 26

            popup.Position = UDim2.new(0, anchorPos.X - guiPos.X + anchorSize.X - width, 0, anchorPos.Y - guiPos.Y + anchorSize.Y + 4)
            popup.Size = UDim2.new(0, width, 0, math.floor(height * 0.72))
            popup.Visible = true
            tween(popup, quint(0.25), { Size = UDim2.new(0, width, 0, height) })

            for index, entry in ipairs(rows) do
                task.delay(index * 0.025, function()
                    tween(entry.label, quint(0.2), { TextTransparency = 0 })

                    if entry.selected then
                        local check = entry.row:FindFirstChild("IMG_Check")
                        if check then
                            tween(check, quint(0.2), { ImageTransparency = 0 })
                        end
                    end
                end)
            end
        end

        dropdown.Hit.MouseEnter:Connect(function()
            tween(dropdown.HoverStroke, quint(0.15), { Transparency = 0.35 })
        end)

        dropdown.Hit.MouseLeave:Connect(function()
            tween(dropdown.HoverStroke, quint(0.15), { Transparency = 1 })
        end)

        dropdown.Hit.MouseButton1Click:Connect(openPopup)

        if dropdown.flag then
            Library.Flags[dropdown.flag] = dropdown.Selected
        end

        function dropdown:SetValue(selected)
            dropdown.Selected = selected
            dropdown.ValueLabel.Text = selected

            if dropdown.flag then
                Library.Flags[dropdown.flag] = selected
            end

            if o.callback then
                o.callback(selected)
            end
        end

        function dropdown:GetValue()
            return dropdown.Selected
        end

        if dropdown.flag then
            table.insert(window.Widgets, function()
                if Library.Flags[dropdown.flag] ~= nil then
                    dropdown:SetValue(Library.Flags[dropdown.flag])
                end
            end)
        end

        return dropdown
    end

    function tab:Create_ColorPicker(userOpts)
        local o = Library:validate({
            name = "ColorPicker", default = Color3.fromRGB(255, 255, 255), callback = nil, flag = nil, tab = nil,
        }, userOpts or {})

        local function initialColor()
            if o.flag and Library.Flags[o.flag] then
                local saved = Library.Flags[o.flag]

                if typeof(saved) == "table" then
                    return Color3.new(saved.R or 1, saved.G or 1, saved.B or 1)
                end

                if typeof(saved) == "Color3" then
                    return saved
                end
            end

            return o.default or Color3.fromRGB(255, 255, 255)
        end

        local picker = { Color = initialColor(), flag = o.flag }

        picker.Row = make("Frame", {
            Name = o.name .. "_colorpicker",
            BackgroundColor3 = C.Row,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 38),
            LayoutOrder = 0,
        }, parentOf(o))

        text(picker.Row, {
            Name = "Label",
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            FontFace = font(MED),
            TextColor3 = C.TextMuted,
            Size = UDim2.new(0, 120, 0, 38),
            Text = o.name,
            Position = UDim2.new(0, 14, 0, 0),
        })

        picker.Swatch = make("Frame", {
            Name = "ColorSwatch",
            BackgroundColor3 = picker.Color,
            AnchorPoint = Vector2.new(1, 0.5),
            Size = UDim2.new(0, 16, 0, 16),
            Position = UDim2.new(1, -12, 0.5, 0),
        }, picker.Row)
        corner(picker.Swatch, UDim.new(0, 4))
        picker.HoverStroke = stroke(picker.Swatch, Color3.fromRGB(70, 70, 86), 1)

        picker.Hit = make("TextButton", {
            Name = "Hit",
            ZIndex = 3,
            Size = UDim2.new(0, 24, 0, 24),
            Position = UDim2.new(1, -32, 0.5, -12),
        }, picker.Row)

        picker.Hit.MouseEnter:Connect(function()
            tween(picker.HoverStroke, quint(0.15), { Transparency = 0.35 })
        end)

        picker.Hit.MouseLeave:Connect(function()
            tween(picker.HoverStroke, quint(0.15), { Transparency = 1 })
        end)

        picker.Hit.MouseButton1Click:Connect(function()
            window.openColorPicker(picker.Swatch, function(color)
                picker.Color = color

                if o.callback then
                    o.callback(color)
                end
            end, picker.flag)
        end)

        if picker.flag then
            Library.Flags[picker.flag] = picker.Color
        end

        function picker:SetColor(color)
            picker.Color = color
            picker.Swatch.BackgroundColor3 = color

            if picker.flag then
                Library.Flags[picker.flag] = color
            end

            if o.callback then
                o.callback(color)
            end
        end

        function picker:GetColor()
            return picker.Color
        end

        if picker.flag then
            table.insert(window.Widgets, function()
                local color = Library.Flags[picker.flag]

                if color then
                    if typeof(color) == "table" then
                        color = Color3.new(color.R or 1, color.G or 1, color.B or 1)
                    end

                    picker:SetColor(color)
                end
            end)
        end

        return picker
    end

    function tab:Create_TextBox(userOpts)
        local o = Library:validate({
            name = "TextBox",
            default = "...",
            placeholder = "Enter text...",
            callback = nil,
            flag = nil,
            tab = nil,
            clearOnFocus = false,
            numeric = false,
        }, userOpts or {})

        local box = { Value = (o.flag and Library.Flags[o.flag]) or o.default or "", flag = o.flag }

        box.Row = make("Frame", {
            Name = o.name .. "_textbox",
            BackgroundColor3 = C.Row,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, -0.088, 57),
            LayoutOrder = 0,
        }, parentOf(o))

        make("Frame", {
            Name = "Divider",
            BackgroundColor3 = C.Row,
            Size = UDim2.new(1, 0, 0, 1),
            Position = UDim2.new(0, 0, 0, 0),
        }, box.Row)

        text(box.Row, {
            Name = "Label",
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Center,
            FontFace = font(MED),
            TextColor3 = C.TextMuted,
            Size = UDim2.new(1, 0, 0, 14),
            Text = "",
            Position = UDim2.new(0, 0, 0, 6),
        })

        box.InputFrame = make("Frame", {
            Name = "InputFrame",
            BackgroundColor3 = C.Row,
            Size = UDim2.new(1, -28, 0, 24),
            Position = UDim2.new(0, 14, 0, 12),
        }, box.Row)
        corner(box.InputFrame, UDim.new(0, 6))
        shadow(box.InputFrame, 0.55)
        box.Stroke = stroke(box.InputFrame, Color3.fromRGB(70, 70, 86), 1)

        box.Input = make("TextBox", {
            Name = "Input",
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Center,
            FontFace = font(MED),
            TextColor3 = C.Text,
            Size = UDim2.new(1, -16, 1, 0),
            Text = box.Value,
            PlaceholderText = o.placeholder,
            PlaceholderColor3 = Color3.fromRGB(132, 132, 143),
            Position = UDim2.new(0, 8, 0, 0),
            TextTruncate = Enum.TextTruncate.AtEnd,
            ClearTextOnFocus = o.clearOnFocus,
            ZIndex = 2,
        }, box.InputFrame)

        if o.numeric then
            box.Input.Numeric = true
        end

        local focused = false

        box.Input.Focused:Connect(function()
            focused = true
            tween(box.Stroke, quint(0.15), { Transparency = 0 })
        end)

        box.Input.FocusLost:Connect(function()
            focused = false
            tween(box.Stroke, quint(0.15), { Transparency = 1 })
            box.Value = box.Input.Text

            if box.flag then
                Library.Flags[box.flag] = box.Value
                Library.save_flags()
            end

            if o.callback then
                o.callback(box.Value)
            end
        end)

        box.Input.MouseEnter:Connect(function()
            tween(box.Stroke, quint(0.15), { Transparency = 0.35 })
        end)

        box.Input.MouseLeave:Connect(function()
            if not focused then
                tween(box.Stroke, quint(0.15), { Transparency = 1 })
            end
        end)

        if box.flag and Library.Flags[box.flag] == nil then
            Library.Flags[box.flag] = box.Value
        end

        if box.flag and Library.Flags[box.flag] and Library.Flags[box.flag] ~= "" and o.callback then
            task.defer(function()
                o.callback(Library.Flags[box.flag])
            end)
        end

        function box:SetValue(value)
            box.Value = value
            box.Input.Text = value

            if box.flag then
                Library.Flags[box.flag] = value
            end

            if o.callback then
                o.callback(value)
            end
        end

        function box:GetValue()
            return box.Value
        end

        if box.flag then
            table.insert(window.Widgets, function()
                if Library.Flags[box.flag] ~= nil then
                    box:SetValue(Library.Flags[box.flag])
                end
            end)
        end

        return box
    end

    --// ----------------------------------------------------------------
    --// Sections
    --// ----------------------------------------------------------------
    function tab:Create_Section(a, b)
        local title, side

        if a == "left" or a == "right" then
            side = a
        else
            title = a
            side = b or tab.Section
        end

        side = string.lower(side or "left")

        local section = { section = side, Tab = tab, title = title }
        local wrapperKey = "_wrapper_" .. side
        local columnX = side == "right" and 444 or 166
        local columnW = 264

        local function fitHeight(frame, layout)
            local function apply()
                frame.Size = UDim2.new(0, columnW, 0, layout.AbsoluteContentSize.Y)
            end

            layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(apply)
            apply()
        end

        if not tab[wrapperKey] then
            if tab.ContentContainer then
                tab.ContentContainer.Visible = false

                for index = #tab.AllContainers, 1, -1 do
                    if tab.AllContainers[index].container == tab.ContentContainer then
                        table.remove(tab.AllContainers, index)
                    end
                end
            end

            tab[wrapperKey] = make("Frame", {
                Name = (tab.Entry.Name or "Tab") .. "_" .. side .. "_wrapper",
                BackgroundTransparency = 1,
                Size = UDim2.new(0, columnW, 0, 0),
                Position = UDim2.new(0, columnX, 0, 118),
            }, window.Main)

            local wrapperLayout = Instance.new("UIListLayout")
            wrapperLayout.SortOrder = Enum.SortOrder.LayoutOrder
            wrapperLayout.Padding = UDim.new(0, 10)
            wrapperLayout.Parent = tab[wrapperKey]
            fitHeight(tab[wrapperKey], wrapperLayout)

            if not window.CurrentTabs[side] then
                window.CurrentTabs[side] = tab
            end

            tab[wrapperKey].Visible = window.CurrentTabs[side] == tab
            table.insert(tab.AllContainers, { container = tab[wrapperKey], section = side })
        end

        local wrapper = tab[wrapperKey]

        if title then
            section.MainTitle = text(wrapper, {
                Name = "MainTitle",
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                FontFace = font(SEMI),
                TextColor3 = C.Text,
                Size = UDim2.new(0, 200, 0, 16),
                Text = title,
            })
        end

        section.ContentContainer = make("Frame", {
            Name = (tab.Entry.Name or "Tab") .. "_" .. side .. "_content",
            BackgroundColor3 = C.Panel,
            Size = UDim2.new(0, columnW, 0, 0),
            Visible = true,
        }, wrapper)
        corner(section.ContentContainer, UDim.new(0, 10))
        shadow(section.ContentContainer, 0.55)

        local sectionLayout = Instance.new("UIListLayout")
        sectionLayout.SortOrder = Enum.SortOrder.LayoutOrder
        sectionLayout.Padding = UDim.new(0, 2)
        sectionLayout.Parent = section.ContentContainer
        fitHeight(section.ContentContainer, sectionLayout)

        for _, kind in ipairs({ "Toggle", "Slider", "Dropdown", "ColorPicker", "TextBox" }) do
            section["Create_" .. kind] = function(_, userOpts)
                local o = userOpts or {}
                o.tab = section
                return tab["Create_" .. kind](tab, o)
            end
        end

        return section
    end

    return tab
end

return Library
