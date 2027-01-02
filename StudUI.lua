--==============================================================================
--  StudUI - Roblox-inspired UI library for script hubs
--  Version 1.0.0
--
--  A self-contained Luau library. No external dependencies, no Studio plugins,
--  no third-party frameworks. Written from scratch for executor runtimes.
--
--  Quick start:
--      local StudUI = loadstring(game:HttpGet("https://.../StudUI.lua"))()
--      local Window  = StudUI:CreateWindow({ Title = "My Hub", Subtitle = "v1.0" })
--      local Tab     = Window:CreateTab({ Name = "Combat" })
--      Tab:CreateToggle({ Title = "Enabled", Default = false, Callback = function(v) end })
--
--  Module map (in this file, top to bottom):
--      Core            services, runtime detection, utilities, animation, flags
--      Theme           dark/light palettes, accent presets, fonts, repaint registry
--      Gui             instance helpers (frames, labels, corners, strokes, ...)
--      Icons           vector icons drawn with primitives (no image assets needed)
--      Sound           sound system with per-event assets, pitch and volume
--      Tooltip         hover tooltips
--      SmoothScroll    custom scrollbar + wheel tweening for scrolling frames
--      Notifications   toast notifications in their own ScreenGui
--      Config          config save/load/export/import with optional file storage
--      Elements        Button, Toggle, Slider, Dropdown, MultiDropdown, TextBox,
--                      Keybind, ColorPicker, Label, Paragraph, Divider, Section
--      Containers      Container, Tab, SubTab
--      Window          the main window (title bar, sidebar, search, drag, ...)
--      Settings        built-in settings panel
--      Library         public API (returned)
--==============================================================================

local VERSION = "1.0.0"
local PREFIX = "[StudUI] "

local Library = {
    Version = VERSION,
    Flags = {},     -- flag -> current value (read with Library:GetValue)
    Windows = {},
    Settings = {
        Theme = "Dark",
        Accent = "Roblox Red",
        Font = "Gotham",
        UIScale = 1,
        WindowTransparency = 0,
        Blur = false,
        BlurSize = 12,
        AnimSpeed = 1,
        Sounds = true,
        Volume = 0.5,
        HoverSounds = false,
        SmoothScroll = true,
        NotifDuration = 5,
        NotifPosition = "TopRight",
        NotifSound = true,
        AutoLoadConfig = "",
        FloatingToggle = true,
    },
}

-- Modules defined later in this file are forward declared here so that any
-- module can reference any other regardless of definition order.
local Theme, Gui, Icons, Sound, Tooltip, SmoothScroll, Notifications, Config
local Element, Container, Tab, SubTab, Section, Window, Settings

--------------------------------------------------------------------------------
-- Core: services and runtime detection
--------------------------------------------------------------------------------

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local ContentProvider = game:GetService("ContentProvider")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local typeof = typeof or type
local unpack = table.unpack or unpack

local Compat = {
    Touch = UserInputService.TouchEnabled == true,
    -- Optional executor filesystem APIs. Nothing breaks when they are absent;
    -- configs then live in memory for the current session only.
    HasFS = type(writefile) == "function" and type(readfile) == "function",
    HasFolder = type(makefolder) == "function",
    HasDelete = type(delfile) == "function",
    HasList = type(listfiles) == "function",
    HasClipboard = type(setclipboard) == "function" or type(toclipboard) == "function",
}

-- Roblox's built-in UI assets. These ship with every client, so they are the
-- safest default sound sources. Every event can be overridden (see Sound).
local BUILTIN_SOUNDS = "rbxasset://sounds/"

--------------------------------------------------------------------------------
-- Core: utilities
--------------------------------------------------------------------------------

local Util = {}

local function packCount(...) return select("#", ...) end

function Util.isColor(value)
    return typeof(value) == "Color3"
end

function Util.isEnum(value)
    return typeof(value) == "EnumItem"
end

function Util.clone(t)
    if type(t) ~= "table" then return t end
    local out = {}
    for k, v in pairs(t) do out[k] = v end
    return out
end

function Util.deepClone(t)
    if type(t) ~= "table" then return t end
    local out = {}
    for k, v in pairs(t) do
        out[k] = type(v) == "table" and Util.deepClone(v) or v
    end
    return out
end

-- Returns a copy of `defaults` with every non-nil key of `overrides` applied.
function Util.merge(defaults, overrides)
    local out = Util.deepClone(defaults or {})
    if type(overrides) == "table" then
        for k, v in pairs(overrides) do
            if v ~= nil then out[k] = v end
        end
    end
    return out
end

function Util.clamp(value, low, high)
    if value < low then return low end
    if value > high then return high end
    return value
end

function Util.lerp(a, b, alpha)
    return a + (b - a) * alpha
end

function Util.lerpColor(a, b, alpha)
    return Color3.new(Util.lerp(a.R, b.R, alpha), Util.lerp(a.G, b.G, alpha), Util.lerp(a.B, b.B, alpha))
end

-- Number of decimals implied by a slider step (0.01 -> 2, 1 -> 0)
function Util.decimalsOf(step)
    if type(step) ~= "number" or step <= 0 then return 0 end
    local text = string.format("%.10f", step):gsub("0+$", "")
    local dot = string.find(text, ".", 1, true)
    return dot and (#text - dot) or 0
end

-- Snap a value onto a step grid and remove floating point noise.
function Util.round(value, step)
    if type(step) ~= "number" or step <= 0 then return value end
    local snapped = math.floor(value / step + 0.5) * step
    return tonumber(string.format("%." .. Util.decimalsOf(step) .. "f", snapped)) or snapped
end

function Util.formatNumber(value, step, suffix)
    local text = string.format("%." .. Util.decimalsOf(step) .. "f", value)
    if suffix then text = text .. suffix end
    return text
end

-- amount > 0 moves toward white, amount < 0 moves toward black
function Util.shade(color, amount)
    if amount >= 0 then
        return Util.lerpColor(color, Color3.new(1, 1, 1), amount)
    end
    return Util.lerpColor(color, Color3.new(0, 0, 0), -amount)
end

-- Relative luminance approximation in 0..1
function Util.luminance(color)
    return 0.299 * color.R + 0.587 * color.G + 0.114 * color.B
end

-- Readable text color for a given background.
function Util.contrastText(color)
    if Util.luminance(color) > 0.62 then
        return Color3.fromRGB(24, 26, 30)
    end
    return Color3.fromRGB(255, 255, 255)
end

function Util.colorToHex(color)
    return string.upper(string.format("%02X%02X%02X",
        math.floor(color.R * 255 + 0.5) % 256,
        math.floor(color.G * 255 + 0.5) % 256,
        math.floor(color.B * 255 + 0.5) % 256))
end

function Util.hexToColor(hex)
    if type(hex) ~= "string" then return nil end
    hex = hex:gsub("^#", ""):gsub("%s", "")
    if #hex == 3 then
        hex = hex:sub(1, 1) .. hex:sub(1, 1) .. hex:sub(2, 2) .. hex:sub(2, 2) .. hex:sub(3, 3) .. hex:sub(3, 3)
    end
    if #hex ~= 6 then return nil end
    local r = tonumber(hex:sub(1, 2), 16)
    local g = tonumber(hex:sub(3, 4), 16)
    local b = tonumber(hex:sub(5, 6), 16)
    if not (r and g and b) then return nil end
    return Color3.fromRGB(r, g, b)
end

-- File-system safe identifier
function Util.sanitize(text)
    local out = tostring(text or "Hub"):gsub("[^%w_]", "")
    if out == "" then out = "Hub" end
    return out
end

function Util.lower(text)
    return string.lower(tostring(text or ""))
end

-- Runs a user callback in its own thread so it can yield or error without
-- breaking the UI.
function Util.safeCall(callback, ...)
    if type(callback) ~= "function" then return end
    local args = { n = packCount(...), ... }
    task.spawn(function()
        local ok, err = pcall(callback, unpack(args, 1, args.n))
        if not ok then
            warn(PREFIX .. "callback error: " .. tostring(err))
        end
    end)
end

-- Mouse/touch position in screen space (the same space as AbsolutePosition).
function Util.mouseScreen()
    local pos = UserInputService:GetMouseLocation()
    return Vector2.new(pos.X, pos.Y)
end

function Util.inputPosition(input)
    local pos = input.Position
    return Vector2.new(pos.X, pos.Y)
end

function Util.isPress(input)
    local t = input.UserInputType
    return t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch
end

local KEY_LABELS = {
    RightShift = "RShift", LeftShift = "LShift", RightControl = "RCtrl", LeftControl = "LCtrl",
    RightAlt = "RAlt", LeftAlt = "LAlt", Return = "Enter", CapsLock = "Caps",
    One = "1", Two = "2", Three = "3", Four = "4", Five = "5", Six = "6", Seven = "7",
    Eight = "8", Nine = "9", Zero = "0", LeftBracket = "[", RightBracket = "]",
    Semicolon = ";", Backslash = "\\", Slash = "/", Period = ".", Comma = ",", Minus = "-",
    Equals = "=", LeftCurly = "{", RightCurly = "}", Quote = "'", Backquote = "`",
}
local INPUT_LABELS = {
    MouseButton1 = "MB1", MouseButton2 = "MB2", MouseButton3 = "MB3", MouseWheel = "Wheel",
}

-- Human readable name for a keybind table: { Type = "KeyCode"|"MouseButton", Value = ... }
function Util.keyName(binding)
    if type(binding) ~= "table" or binding.Value == nil then return "None" end
    local name = binding.Value.Name
    if binding.Type == "MouseButton" then
        return INPUT_LABELS[name] or name
    end
    return KEY_LABELS[name] or name
end

-- Tracks a press-and-drag interaction. `onMove` receives a Vector2 position in
-- screen space. `onEnd` fires once when the press is released. Returns a
-- function that ends the drag early. Connections are owned by `owner` so they
-- are cleaned up if the owner is destroyed mid-drag.
function Util.beginDrag(owner, input, onMove, onEnd)
    local isTouch = input.UserInputType == Enum.UserInputType.Touch
    local inputType = input.UserInputType
    local done = false
    local changed, ended

    local function finish()
        if done then return end
        done = true
        if changed then changed:Disconnect() end
        if ended then ended:Disconnect() end
        if onEnd then onEnd() end
    end

    changed = owner:_connect(UserInputService.InputChanged, function(moved)
        if done then return end
        if isTouch then
            if moved.UserInputType == inputType then
                onMove(Util.inputPosition(moved))
            end
        elseif moved.UserInputType == Enum.UserInputType.MouseMovement then
            onMove(Util.mouseScreen())
        end
    end)

    ended = owner:_connect(UserInputService.InputEnded, function(released)
        if released.UserInputType == inputType then
            finish()
        end
    end)

    owner:_connect(UserInputService.WindowFocusLost, function()
        finish()
    end)

    return finish
end

--------------------------------------------------------------------------------
-- Core: animation
--------------------------------------------------------------------------------

Anim = { Speed = 1 }

function Anim.info(seconds, style, direction, repeatCount, reverses, delay)
    local duration = math.max(0, seconds or 0.2) / math.max(0.1, Anim.Speed or 1)
    return TweenInfo.new(duration, style or Enum.EasingStyle.Quart, direction or Enum.EasingDirection.Out,
        repeatCount or 0, reverses or false, delay or 0)
end

-- Tweens started through Anim.play. Tracked so Unload can cancel anything
-- still in flight instead of letting it write to destroyed instances.
local activeTweens = setmetatable({}, { __mode = "k" })

-- Creates and plays a tween. Returns the tween (or nil if the instance is gone).
function Anim.play(instance, seconds, properties, style, direction)
    if not instance then return nil end
    local ok, tween = pcall(TweenService.Create, TweenService, instance, Anim.info(seconds, style, direction), properties)
    if ok and tween then
        local played = pcall(function() tween:Play() end)
        if played then
            activeTweens[tween] = true
            tween.Completed:Connect(function() activeTweens[tween] = nil end)
            return tween
        end
    end
    return nil
end

-- Cancels every tracked tween that has not finished yet.
function Anim.cancelAll()
    for tween in pairs(activeTweens) do
        pcall(function() tween:Cancel() end)
    end
    activeTweens = setmetatable({}, { __mode = "k" })
end

-- Sets a UIScale to `from` and tweens it back to `to`.
function Anim.pop(scaleObject, from, to, seconds)
    if not scaleObject then return end
    scaleObject.Scale = from
    return Anim.play(scaleObject, seconds, { Scale = to }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end

function Anim.onComplete(tween, callback)
    if not tween then
        task.defer(callback)
        return
    end
    local connection -- declared first so the handler can see this local
    connection = tween.Completed:Connect(function(state)
        connection:Disconnect()
        callback(state)
    end)
    return connection
end

--------------------------------------------------------------------------------
-- Core: flags and element registry
--------------------------------------------------------------------------------

local Registry = {
    Elements = {},     -- set of elements that carry a Flag
    Keybinds = {},     -- set of Keybind elements
}

function Registry.add(element)
    Registry.Elements[element] = true
end

function Registry.remove(element)
    Registry.Elements[element] = nil
    Registry.Keybinds[element] = nil
end

function Registry.get(flag)
    for element in pairs(Registry.Elements) do
        if element.Flag == flag and not element._destroyed then
            return element
        end
    end
    return nil
end

-- flag -> value for every non-internal flagged element.
function Registry.snapshot()
    local data = {}
    for element in pairs(Registry.Elements) do
        if not element._destroyed and not element.Internal and element.Flag then
            local ok, value = pcall(element.GetSerializedValue, element)
            if ok and value ~= nil then
                data[element.Flag] = value
            end
        end
    end
    return data
end

-- Applies a flag table without firing callbacks. Returns the number of flags applied.
function Registry.apply(data)
    local applied = 0
    if type(data) ~= "table" then return 0 end
    for flag, value in pairs(data) do
        local element = Registry.get(flag)
        if element then
            local ok = pcall(element.SetSerializedValue, element, value)
            if ok then applied = applied + 1 end
        end
    end
    return applied
end

------------------------------------------------------------------------------
--------------------------------------------------------------------------------
-- Theme: palettes, accents, fonts, and a repaint registry
--------------------------------------------------------------------------------

Theme = {
    Mode = "Dark",
    AccentName = "Roblox Red",
    Accent = Color3.fromRGB(255, 72, 72),
    FontFamily = "Gotham",
    Palettes = {
        Dark = {
            Background = Color3.fromRGB(24, 26, 30),       -- window body
            BackgroundDeep = Color3.fromRGB(16, 17, 20),    -- title bar, sidebar, overlays
            Surface = Color3.fromRGB(33, 36, 41),           -- cards, inputs, controls
            SurfaceHover = Color3.fromRGB(44, 48, 55),
            SurfaceActive = Color3.fromRGB(56, 61, 70),
            Border = Color3.fromRGB(60, 65, 74),
            Text = Color3.fromRGB(240, 242, 245),
            TextSecondary = Color3.fromRGB(158, 164, 174),
            TextMuted = Color3.fromRGB(120, 126, 136),
            Scrollbar = Color3.fromRGB(130, 136, 146),
            Shadow = Color3.fromRGB(0, 0, 0),
            Success = Color3.fromRGB(0, 176, 111),
            Warning = Color3.fromRGB(255, 171, 43),
            Error = Color3.fromRGB(235, 64, 52),
            Info = Color3.fromRGB(0, 140, 255),
        },
        Light = {
            Background = Color3.fromRGB(246, 247, 249),
            BackgroundDeep = Color3.fromRGB(236, 238, 241),
            Surface = Color3.fromRGB(255, 255, 255),
            SurfaceHover = Color3.fromRGB(240, 241, 244),
            SurfaceActive = Color3.fromRGB(228, 230, 234),
            Border = Color3.fromRGB(222, 225, 230),
            Text = Color3.fromRGB(24, 26, 30),
            TextSecondary = Color3.fromRGB(108, 114, 124),
            TextMuted = Color3.fromRGB(150, 156, 166),
            Scrollbar = Color3.fromRGB(190, 194, 200),
            Shadow = Color3.fromRGB(0, 0, 0),
            Success = Color3.fromRGB(0, 150, 95),
            Warning = Color3.fromRGB(230, 140, 0),
            Error = Color3.fromRGB(220, 50, 40),
            Info = Color3.fromRGB(0, 120, 230),
        },
    },
    -- Accent presets. `Dark`/`Light` give per-theme variants, `Color` is used for both.
    Presets = {
        { Name = "Roblox Red", Dark = Color3.fromRGB(255, 72, 72), Light = Color3.fromRGB(226, 35, 26) },
        { Name = "Roblox Blue", Dark = Color3.fromRGB(0, 150, 255), Light = Color3.fromRGB(0, 120, 235) },
        { Name = "Blox Green", Dark = Color3.fromRGB(0, 190, 120), Light = Color3.fromRGB(0, 160, 100) },
        { Name = "Purple", Dark = Color3.fromRGB(150, 110, 255), Light = Color3.fromRGB(125, 85, 235) },
        { Name = "Orange", Dark = Color3.fromRGB(255, 150, 40), Light = Color3.fromRGB(240, 130, 0) },
        { Name = "Pink", Dark = Color3.fromRGB(255, 90, 180), Light = Color3.fromRGB(230, 60, 150) },
        { Name = "Monochrome", Dark = Color3.fromRGB(235, 237, 241), Light = Color3.fromRGB(30, 33, 38) },
    },
    -- Font families. A table maps weights (Regular, Medium, Bold, Black) to
    -- Enum.Font values. A string names a Roblox font family used through FontFace.
    Fonts = {
        ["Gotham"] = { Enum.Font.Gotham, Enum.Font.GothamSemibold, Enum.Font.GothamBold, Enum.Font.GothamBlack },
        ["Builder Sans"] = "BuilderSans",
        ["Montserrat"] = { Enum.Font.Montserrat, Enum.Font.Montserrat, Enum.Font.Montserrat, Enum.Font.Montserrat },
        ["Ubuntu"] = { Enum.Font.Ubuntu, Enum.Font.Ubuntu, Enum.Font.Ubuntu, Enum.Font.Ubuntu },
        ["Roboto"] = { Enum.Font.Roboto, Enum.Font.Roboto, Enum.Font.Roboto, Enum.Font.Roboto },
        ["Nunito"] = { Enum.Font.Nunito, Enum.Font.Nunito, Enum.Font.Nunito, Enum.Font.Nunito },
    },
    FontNames = { "Gotham", "Builder Sans", "Montserrat", "Ubuntu", "Roboto", "Nunito" },
    _fontCache = {},
}

local painters = {} -- set of handles; each handle carries its paint function

-- Returns the Color3 for a palette role. Computed roles: Accent, AccentHover,
-- AccentText (readable text on the accent) and AccentSoft (a muted accent).
function Theme.get(role)
    local palette = Theme.Palettes[Theme.Mode] or Theme.Palettes.Dark
    local value = palette[role]
    if value then return value end
    if role == "Accent" then
        return Theme.Accent
    elseif role == "AccentHover" then
        return Util.shade(Theme.Accent, Theme.Mode == "Dark" and 0.14 or -0.1)
    elseif role == "AccentText" then
        return Util.contrastText(Theme.Accent)
    elseif role == "AccentSoft" then
        return Util.lerpColor(Theme.Accent, palette.Text, 0.3)
    end
    return palette.Text
end

-- Registers a paint function. The function is called now and whenever the theme changes.
function Theme.add(paint)
    local handle = {}
    painters[handle] = paint
    local ok, err = pcall(paint)
    if not ok then
        painters[handle] = nil
        warn(PREFIX .. "paint error: " .. tostring(err))
    end
    return handle
end

function Theme.remove(handle)
    if handle then painters[handle] = nil end
end

-- Repaints every registered element. Broken painters are dropped automatically.
function Theme.apply()
    for handle, paint in pairs(painters) do
        local ok, err = pcall(paint)
        if not ok then
            painters[handle] = nil
            warn(PREFIX .. "paint error: " .. tostring(err))
        end
    end
end

function Theme.presetNames()
    local names = {}
    for _, preset in ipairs(Theme.Presets) do names[#names + 1] = preset.Name end
    return names
end

local function resolvePresetColor(preset)
    local variant = Theme.Mode == "Light" and preset.Light or preset.Dark
    return variant or preset.Color
end

function Theme.setMode(mode)
    if mode ~= "Light" and mode ~= "Dark" then return end
    Theme.Mode = mode
    -- Re-resolve the accent so per-theme variants take effect.
    for _, preset in ipairs(Theme.Presets) do
        if preset.Name == Theme.AccentName then
            Theme.Accent = resolvePresetColor(preset)
        end
    end
    Theme.apply()
end

-- Accepts a preset name ("Roblox Red") or a Color3.
function Theme.setAccent(accent)
    if Util.isColor(accent) then
        Theme.Accent = accent
        Theme.AccentName = "Custom"
    else
        for _, preset in ipairs(Theme.Presets) do
            if preset.Name == accent then
                Theme.AccentName = accent
                Theme.Accent = resolvePresetColor(preset)
                break
            end
        end
    end
    Theme.apply()
end

function Theme.setFont(name)
    if Theme.Fonts[name] then
        Theme.FontFamily = name
        Theme.apply()
    end
end

-- Returns font properties ({Font = Enum.Font} or {FontFace = Font}) for a weight.
function Theme.font(weight)
    local index = (weight == "Black" and 4) or (weight == "Bold" and 3) or (weight == "Medium" and 2) or 1
    local family = Theme.Fonts[Theme.FontFamily] or Theme.Fonts.Gotham
    if type(family) == "table" then
        return { Font = family[index] or family[1] }
    end
    local weights = {
        Regular = Enum.Font.Weight.Regular, Medium = Enum.Font.Weight.Medium,
        Bold = Enum.Font.Weight.Bold, Black = Enum.Font.Weight.Bold,
    }
    -- Font.new allocates; cache one Font per (family, weight).
    local key = family .. "/" .. tostring(weight)
    local cached = Theme._fontCache[key]
    if cached then return cached end
    local ok, font = pcall(function()
        return Font.new("rbxasset://fonts/families/" .. family .. ".json", weights[weight] or weights.Regular)
    end)
    local result = { Font = Enum.Font.BuilderSans }
    if ok and font then
        result = { FontFace = font }
    end
    Theme._fontCache[key] = result
    return result
end

function Theme.applyFont(textObject, weight)
    local props = Theme.font(weight)
    if props.FontFace then
        textObject.FontFace = props.FontFace
    else
        textObject.Font = props.Font
    end
end

------------------------------------------------------------------------------
--------------------------------------------------------------------------------
-- Gui: instance helpers
--------------------------------------------------------------------------------

Gui = {}

local function mergeProps(defaults, props)
    local merged = {}
    for key, value in pairs(defaults) do merged[key] = value end
    if type(props) == "table" then
        for key, value in pairs(props) do
            -- Parent is applied last; Weight is a helper key resolved by Gui.label.
            if key ~= "Parent" and key ~= "Weight" then merged[key] = value end
        end
    end
    return merged
end

-- Applies properties to an existing instance (Parent last).
function Gui.apply(instance, props)
    if type(props) == "table" then
        for key, value in pairs(props) do
            if key ~= "Parent" then instance[key] = value end
        end
        if props.Parent ~= nil then instance.Parent = props.Parent end
    end
    return instance
end

-- Creates an instance of `class`, applies `props`, then parents it.
function Gui.new(class, props, parent)
    local instance = Instance.new(class)
    if type(props) == "table" then
        for key, value in pairs(props) do
            if key ~= "Parent" then instance[key] = value end
        end
    end
    instance.Parent = parent or (type(props) == "table" and props.Parent) or nil
    return instance
end

local function create(class, defaults, props, parent)
    return Gui.new(class, mergeProps(defaults, props), parent)
end

local FRAME_DEFAULTS = { BackgroundTransparency = 1, BorderSizePixel = 0 }
local TEXT_DEFAULTS = {
    BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", TextSize = 14,
    TextColor3 = Color3.fromRGB(255, 255, 255), TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Center, RichText = false,
}

function Gui.frame(parent, props)
    return create("Frame", FRAME_DEFAULTS, props, parent)
end

-- CanvasGroup when available (for group fades), otherwise a plain Frame.
function Gui.canvas(parent, props)
    local ok, instance = pcall(Instance.new, "CanvasGroup")
    if not ok or not instance then
        return Gui.frame(parent, props)
    end
    Gui.apply(instance, mergeProps(FRAME_DEFAULTS, props))
    instance.Parent = parent
    return instance
end

-- props.Weight: "Regular" | "Medium" | "Bold" | "Black"
function Gui.label(parent, props)
    local weight = type(props) == "table" and props.Weight or nil
    local label = create("TextLabel", TEXT_DEFAULTS, props, parent)
    label.TextColor3 = Theme.get("Text")
    Theme.applyFont(label, weight or "Regular")
    return label
end

function Gui.button(parent, props)
    local button = create("TextButton", mergeProps(TEXT_DEFAULTS, { AutoButtonColor = false }), props, parent)
    Theme.applyFont(button, "Regular")
    return button
end

function Gui.image(parent, props)
    return create("ImageLabel", mergeProps(FRAME_DEFAULTS, {
        ScaleType = Enum.ScaleType.Fit, ImageColor3 = Color3.fromRGB(255, 255, 255),
    }), props, parent)
end

function Gui.textBox(parent, props)
    local box = create("TextBox", mergeProps(TEXT_DEFAULTS, {
        ClearTextOnFocus = false, PlaceholderText = "", TextTruncate = Enum.TextTruncate.AtEnd,
    }), props, parent)
    Theme.applyFont(box, "Regular")
    return box
end

function Gui.scroll(parent, props)
    return create("ScrollingFrame", mergeProps(FRAME_DEFAULTS, {
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 0, ScrollBarImageTransparency = 1,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
    }), props, parent)
end

function Gui.corner(instance, radius)
    return Gui.new("UICorner", { CornerRadius = UDim.new(0, radius) }, instance)
end

function Gui.stroke(instance, thickness, color, transparency)
    return Gui.new("UIStroke", {
        Thickness = thickness or 1,
        Color = color or Theme.get("Border"),
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, instance)
end

function Gui.pad(instance, left, top, right, bottom)
    return Gui.new("UIPadding", {
        PaddingLeft = UDim.new(0, left or 0), PaddingTop = UDim.new(0, top or 0),
        PaddingRight = UDim.new(0, right or 0), PaddingBottom = UDim.new(0, bottom or 0),
    }, instance)
end

-- Vertical UIListLayout sorted by LayoutOrder.
function Gui.list(instance, padding, direction, horizontal, vertical)
    return Gui.new("UIListLayout", {
        Padding = UDim.new(0, padding or 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
        FillDirection = direction or Enum.FillDirection.Vertical,
        HorizontalAlignment = horizontal or Enum.HorizontalAlignment.Left,
        VerticalAlignment = vertical or Enum.VerticalAlignment.Top,
    }, instance)
end

function Gui.scale(instance, scale)
    return Gui.new("UIScale", { Scale = scale or 1 }, instance)
end

function Gui.sizeConstraint(instance, minWidth, minHeight, maxWidth, maxHeight)
    return Gui.new("UISizeConstraint", {
        MinSize = Vector2.new(minWidth or 0, minHeight or 0),
        MaxSize = Vector2.new(maxWidth or math.huge, maxHeight or math.huge),
    }, instance)
end

-- Width from the parent, height from the content.
function Gui.fitY(instance, widthScale, widthOffset)
    instance.Size = UDim2.new(widthScale or 1, widthOffset or 0, 0, 0)
    instance.AutomaticSize = Enum.AutomaticSize.Y
    return instance
end

function Gui.gradient(instance, color, transparency, rotation)
    return Gui.new("UIGradient", { Color = color, Transparency = transparency, Rotation = rotation or 0 }, instance)
end

-- GroupTransparency on CanvasGroups; a no-op on plain frames.
function Gui.setGroupAlpha(instance, alpha)
    if not instance then return false end
    return pcall(function() instance.GroupTransparency = alpha end)
end

function Gui.clear(instance)
    if not instance then return end
    for _, child in ipairs(instance:GetChildren()) do
        if not child:IsA("UIComponent") then
            child:Destroy()
        end
    end
end

-- Draws a vector icon (see Icons). Returns { Frame, Paint }.
function Gui.icon(parent, name, size, props)
    return Icons.draw(parent, name, size, props)
end

-- Normalizes "123", 123 or "rbxassetid://123" into a full asset URL.
function Gui.assetId(value)
    if type(value) == "number" then
        return "rbxassetid://" .. tostring(value)
    end
    local text = tostring(value or "")
    if text == "" then return nil end
    if string.find(text, "://", 1, true) then return text end
    return "rbxassetid://" .. text
end

-- ImageLabel for an optional icon; returns nil when no icon is given.
function Gui.iconImage(parent, icon, size, props)
    local id = Gui.assetId(icon)
    if not id then return nil end
    local merged = Util.merge(props or {}, { Image = id, Size = UDim2.new(0, size, 0, size) })
    return Gui.image(parent, merged)
end

--------------------------------------------------------------------------------
-- Icons: vector icons drawn with primitives
--------------------------------------------------------------------------------

Icons = {}

local WHITE = Color3.new(1, 1, 1)

local function bar(parent, cx, cy, length, thickness, rotation)
    local frame = Gui.frame(parent, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(cx, 0, cy, 0),
        Size = UDim2.new(length, 0, 0, thickness),
        BackgroundColor3 = WHITE,
        Rotation = rotation or 0,
    })
    Gui.corner(frame, UDim.new(0.5, 0))
    return frame
end

local function dot(parent, cx, cy, diameter)
    local frame = Gui.frame(parent, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(cx, 0, cy, 0),
        Size = UDim2.new(diameter, 0, diameter, 0),
        BackgroundColor3 = WHITE,
    })
    Gui.corner(frame, UDim.new(0.5, 0))
    return frame
end

-- Outline primitives return the UIStroke (the paintable part), then the frame.
local function ring(parent, cx, cy, diameter, thickness)
    local frame = Gui.frame(parent, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(cx, 0, cy, 0),
        Size = UDim2.new(diameter, 0, diameter, 0),
        BackgroundTransparency = 1,
    })
    Gui.corner(frame, UDim.new(0.5, 0))
    return Gui.stroke(frame, thickness or 1.5), frame
end

local function box(parent, cx, cy, width, height, radius, thickness)
    local frame = Gui.frame(parent, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(cx, 0, cy, 0),
        Size = UDim2.new(width, 0, height, 0),
        BackgroundTransparency = thickness and 1 or 0,
        BackgroundColor3 = WHITE,
    })
    if radius and radius > 0 then Gui.corner(frame, radius) end
    if thickness then
        return Gui.stroke(frame, thickness), frame
    end
    return frame
end

-- Each builder fills `parts` with { Fill = frame } or { Stroke = stroke }.
local BUILDERS -- forward declared so builders can reference each other
BUILDERS = {
    close = function(parent, parts)
        parts[#parts + 1] = { Fill = bar(parent, 0.5, 0.5, 0.58, 1.6, 45) }
        parts[#parts + 1] = { Fill = bar(parent, 0.5, 0.5, 0.58, 1.6, -45) }
    end,
    minimize = function(parent, parts)
        parts[#parts + 1] = { Fill = bar(parent, 0.5, 0.62, 0.5, 1.6, 0) }
    end,
    maximize = function(parent, parts)
        parts[#parts + 1] = { Stroke = box(parent, 0.5, 0.5, 0.56, 0.56, 2, 1.5) }
    end,
    restore = function(parent, parts)
        parts[#parts + 1] = { Stroke = box(parent, 0.42, 0.58, 0.5, 0.5, 2, 1.5) }
        parts[#parts + 1] = { Stroke = box(parent, 0.62, 0.38, 0.36, 0.36, 1.5, 1.5) }
    end,
    search = function(parent, parts)
        parts[#parts + 1] = { Stroke = ring(parent, 0.42, 0.42, 0.58, 1.6) }
        parts[#parts + 1] = { Fill = bar(parent, 0.74, 0.74, 0.3, 1.6, 45) }
    end,
    chevronDown = function(parent, parts)
        parts[#parts + 1] = { Fill = bar(parent, 0.32, 0.44, 0.44, 1.8, 45) }
        parts[#parts + 1] = { Fill = bar(parent, 0.68, 0.44, 0.44, 1.8, -45) }
    end,
    chevronUp = function(parent, parts)
        parts[#parts + 1] = { Fill = bar(parent, 0.32, 0.56, 0.44, 1.8, -45) }
        parts[#parts + 1] = { Fill = bar(parent, 0.68, 0.56, 0.44, 1.8, 45) }
    end,
    check = function(parent, parts)
        parts[#parts + 1] = { Fill = bar(parent, 0.3, 0.56, 0.34, 1.8, 45) }
        parts[#parts + 1] = { Fill = bar(parent, 0.58, 0.46, 0.62, 1.8, -60) }
    end,
    plus = function(parent, parts)
        parts[#parts + 1] = { Fill = bar(parent, 0.5, 0.5, 0.6, 1.6, 0) }
        parts[#parts + 1] = { Fill = bar(parent, 0.5, 0.5, 0.6, 1.6, 90) }
    end,
    settings = function(parent, parts)
        for index, y in ipairs({ 0.24, 0.5, 0.76 }) do
            parts[#parts + 1] = { Fill = bar(parent, 0.5, y, 0.74, 1.6, 0) }
            parts[#parts + 1] = { Fill = dot(parent, ({ 0.34, 0.64, 0.46 })[index], y, 0.24) }
        end
    end,
    alert = function(parent, parts)
        parts[#parts + 1] = { Stroke = ring(parent, 0.5, 0.5, 0.9, 1.6) }
        parts[#parts + 1] = { Fill = bar(parent, 0.5, 0.42, 0.1, 3.2, 90) }
        parts[#parts + 1] = { Fill = dot(parent, 0.5, 0.7, 0.13) }
    end,
    info = function(parent, parts)
        parts[#parts + 1] = { Stroke = ring(parent, 0.5, 0.5, 0.9, 1.6) }
        parts[#parts + 1] = { Fill = bar(parent, 0.5, 0.58, 0.1, 3.2, 90) }
        parts[#parts + 1] = { Fill = dot(parent, 0.5, 0.32, 0.13) }
    end,
    checkCircle = function(parent, parts)
        parts[#parts + 1] = { Stroke = ring(parent, 0.5, 0.5, 0.9, 1.6) }
        BUILDERS.check(parent, parts)
    end,
    xCircle = function(parent, parts)
        parts[#parts + 1] = { Stroke = ring(parent, 0.5, 0.5, 0.9, 1.6) }
        parts[#parts + 1] = { Fill = bar(parent, 0.5, 0.5, 0.34, 1.6, 45) }
        parts[#parts + 1] = { Fill = bar(parent, 0.5, 0.5, 0.34, 1.6, -45) }
    end,
    trash = function(parent, parts)
        parts[#parts + 1] = { Fill = bar(parent, 0.5, 0.22, 0.72, 1.6, 0) }
        parts[#parts + 1] = { Fill = bar(parent, 0.5, 0.12, 0.26, 1.6, 0) }
        parts[#parts + 1] = { Stroke = box(parent, 0.5, 0.58, 0.56, 0.6, 2, 1.6) }
    end,
    save = function(parent, parts)
        parts[#parts + 1] = { Stroke = box(parent, 0.5, 0.5, 0.8, 0.8, 2, 1.6) }
        parts[#parts + 1] = { Stroke = box(parent, 0.5, 0.74, 0.44, 0.26, 1, 1.4) }
    end,
    download = function(parent, parts)
        parts[#parts + 1] = { Fill = bar(parent, 0.5, 0.42, 0.56, 1.6, 90) }
        parts[#parts + 1] = { Fill = bar(parent, 0.32, 0.62, 0.34, 1.6, 45) }
        parts[#parts + 1] = { Fill = bar(parent, 0.68, 0.62, 0.34, 1.6, -45) }
        parts[#parts + 1] = { Fill = bar(parent, 0.5, 0.86, 0.76, 1.6, 0) }
    end,
    upload = function(parent, parts)
        parts[#parts + 1] = { Fill = bar(parent, 0.5, 0.5, 0.56, 1.6, 90) }
        parts[#parts + 1] = { Fill = bar(parent, 0.32, 0.3, 0.34, 1.6, -45) }
        parts[#parts + 1] = { Fill = bar(parent, 0.68, 0.3, 0.34, 1.6, 45) }
        parts[#parts + 1] = { Fill = bar(parent, 0.5, 0.86, 0.76, 1.6, 0) }
    end,
    grip = function(parent, parts)
        parts[#parts + 1] = { Fill = bar(parent, 0.5, 0.3, 0.7, 1.6, 0) }
        parts[#parts + 1] = { Fill = bar(parent, 0.5, 0.5, 0.7, 1.6, 0) }
        parts[#parts + 1] = { Fill = bar(parent, 0.5, 0.7, 0.7, 1.6, 0) }
    end,
}

-- The classic Roblox stud: a rounded square with a circle in the middle.
-- Paint(color) colors the square `color` and the circle with a readable contrast.
function Icons.stud(parent, size, props)
    local container = Gui.frame(parent, Util.merge({
        Size = UDim2.new(0, size, 0, size), BackgroundColor3 = Theme.get("Accent"),
    }, props))
    Gui.corner(container, UDim.new(0, size * 0.22))
    local inner = Gui.frame(container, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.new(0, size * 0.44, 0, size * 0.44), BackgroundColor3 = WHITE,
    })
    Gui.corner(inner, UDim.new(0.5, 0))
    return container, {
        Frame = container,
        Inner = inner,
        Paint = function(color)
            container.BackgroundColor3 = color
            inner.BackgroundColor3 = Util.contrastText(color)
        end,
    }
end

-- Draws icon `name` at `size` pixels. Returns { Frame, Paint(color) }.
function Icons.draw(parent, name, size, props)
    local container = Gui.frame(parent, Util.merge({
        Size = UDim2.new(0, size, 0, size), BackgroundTransparency = 1,
    }, props))
    local builder = BUILDERS[name]
    local parts = {}
    if builder then
        builder(container, parts)
    else
        parts[#parts + 1] = { Fill = dot(container, 0.5, 0.5, 0.6) }
    end
    local paint = function(color)
        for _, part in ipairs(parts) do
            if part.Fill then
                part.Fill.BackgroundColor3 = color
            elseif part.Stroke then
                part.Stroke.Color = color
            end
        end
    end
    paint(Theme.get("Text"))
    return { Frame = container, Paint = paint }
end

function Icons.exists(name)
    return BUILDERS[name] ~= nil
end

------------------------------------------------------------------------------
--------------------------------------------------------------------------------
-- Sound: UI sound effects
--------------------------------------------------------------------------------

Sound = {
    Enabled = true,      -- master switch
    Volume = 0.5,        -- master volume 0..1
    Hover = false,       -- subtle hover ticks
    Events = {
        Click     = { Id = BUILTIN_SOUNDS .. "clickfast.wav",           Speed = 1.0,  Volume = 0.7 },
        Hover     = { Id = BUILTIN_SOUNDS .. "clickfast.wav",           Speed = 1.7,  Volume = 0.16 },
        ToggleOn  = { Id = BUILTIN_SOUNDS .. "switch.wav",              Speed = 1.0,  Volume = 0.6 },
        ToggleOff = { Id = BUILTIN_SOUNDS .. "switch.wav",              Speed = 0.85, Volume = 0.6 },
        Tab       = { Id = BUILTIN_SOUNDS .. "clickfast.wav",           Speed = 1.25, Volume = 0.5 },
        Slider    = { Id = BUILTIN_SOUNDS .. "snap.mp3",                 Speed = 1.5,  Volume = 0.22 },
        Notify    = { Id = BUILTIN_SOUNDS .. "electronicpingshort.wav",  Speed = 1.0,  Volume = 0.6 },
        Open      = { Id = BUILTIN_SOUNDS .. "swoosh.wav",               Speed = 1.3,  Volume = 0.5 },
        Close     = { Id = BUILTIN_SOUNDS .. "swoosh.wav",               Speed = 0.9,  Volume = 0.5 },
    },
    _instances = {},
    _parent = nil,
}

-- Sounds are parented here (any 2D location works; must exist before playing).
function Sound.setParent(parent)
    Sound._parent = parent
    for _, instance in pairs(Sound._instances) do
        instance.Parent = parent
    end
end

function Sound._get(name)
    local definition = Sound.Events[name]
    if not definition then return nil end
    local instance = Sound._instances[name]
    if not instance then
        local ok, created = pcall(function()
            local sound = Instance.new("Sound")
            sound.Name = "StudUI_" .. name
            sound.SoundId = definition.Id
            sound.Parent = Sound._parent
            return sound
        end)
        if not ok then return nil end
        instance = created
        Sound._instances[name] = instance
    end
    if instance.SoundId ~= definition.Id then
        instance.SoundId = definition.Id
    end
    return instance
end

-- Plays an event. `pitch` multiplies the event's PlaybackSpeed.
function Sound.play(name, pitch)
    if not Sound.Enabled then return end
    if name == "Hover" and not Sound.Hover then return end
    local definition = Sound.Events[name]
    if not definition or not Sound._parent then return end
    local instance = Sound._get(name)
    if not instance then return end
    pcall(function()
        instance.Volume = Util.clamp(definition.Volume * Sound.Volume, 0, 1)
        instance.PlaybackSpeed = definition.Speed * (pitch or 1)
        instance.TimePosition = 0
        instance:Play()
    end)
end

-- Customizes an event: Sound.set("Click", "rbxassetid://123", 1.1, 0.8)
function Sound.set(name, id, speed, volume)
    local definition = Sound.Events[name]
    if not definition then return false end
    if id then definition.Id = id end
    if speed then definition.Speed = speed end
    if volume then definition.Volume = volume end
    local instance = Sound._instances[name]
    if instance then
        instance.SoundId = definition.Id
    end
    return true
end

function Sound.get(name)
    return Sound.Events[name] and Util.clone(Sound.Events[name]) or nil
end

function Sound.eventNames()
    local names = {}
    for name in pairs(Sound.Events) do names[#names + 1] = name end
    table.sort(names)
    return names
end

-- Warm asset loading so the first click is not silent.
function Sound.preload()
    task.spawn(function()
        local list = {}
        for name in pairs(Sound.Events) do
            local instance = Sound._get(name)
            if instance then list[#list + 1] = instance end
        end
        pcall(function() ContentProvider:PreloadAsync(list) end)
    end)
end

function Sound.destroy()
    for _, instance in pairs(Sound._instances) do
        pcall(function() instance:Destroy() end)
    end
    Sound._instances = {}
end

--------------------------------------------------------------------------------
-- Tooltip: hover tooltips
--------------------------------------------------------------------------------

Tooltip = {
    Enabled = true,
    Delay = 0.45,
    _tip = nil,
    _label = nil,
    _scale = nil,
    _thread = nil,
    _paintHandle = nil,
}

function Tooltip._ensure()
    if Tooltip._tip and Tooltip._tip.Parent then return Tooltip._tip end
    local gui = Notifications.ensureGui()
    local tip = Gui.canvas(gui, {
        Size = UDim2.new(0, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = Color3.fromRGB(12, 13, 16),
        Visible = false,
        ZIndex = 500,
    })
    Gui.corner(tip, 6)
    Gui.stroke(tip, 1, Color3.fromRGB(70, 74, 82), 0)
    Gui.pad(tip, 10, 6, 10, 6)
    Tooltip._label = Gui.label(tip, { TextSize = 12.5, TextColor3 = Color3.fromRGB(245, 246, 248) })
    Tooltip._label.Font = Theme.font("Medium").Font
    Tooltip._scale = Gui.scale(tip, 0.96)
    Tooltip._tip = tip
    Tooltip._paintHandle = Theme.add(function()
        local dark = Theme.Mode == "Dark"
        tip.BackgroundColor3 = dark and Color3.fromRGB(12, 13, 16) or Color3.fromRGB(30, 33, 38)
        Tooltip._label.TextColor3 = Color3.fromRGB(245, 246, 248)
        Theme.applyFont(Tooltip._label, "Medium")
    end)
    return tip
end

-- Shows the tooltip near the mouse. Must be called from the main thread or a
-- deferred callback; positions itself again on the next frame once measured.
function Tooltip.show(text)
    if not Tooltip.Enabled or Compat.Touch then return end
    local tip = Tooltip._ensure()
    Tooltip._label.Text = text
    tip.Visible = true
    Tooltip._position()
    task.defer(Tooltip._position)
    Gui.setGroupAlpha(tip, 0)
    Anim.pop(Tooltip._scale, 0.96, 1, 0.18)
end

function Tooltip._position()
    local tip = Tooltip._tip
    if not tip or not tip.Visible then return end
    local gui = tip.Parent
    local mouse = Util.mouseScreen()
    local origin = gui.AbsolutePosition
    local viewport = gui.AbsoluteSize
    local size = tip.AbsoluteSize
    local x = mouse.X - origin.X + 14
    local y = mouse.Y - origin.Y + 18
    if viewport.X > 0 then
        x = Util.clamp(x, 8, math.max(8, viewport.X - size.X - 8))
        y = Util.clamp(y, 8, math.max(8, viewport.Y - size.Y - 8))
    end
    tip.Position = UDim2.fromOffset(x, y)
end

function Tooltip.hide()
    if Tooltip._thread then
        task.cancel(Tooltip._thread)
        Tooltip._thread = nil
    end
    if Tooltip._tip then
        Tooltip._tip.Visible = false
    end
end

-- Attaches a tooltip to `guiObject`. `getText` returns the text to show.
function Tooltip.attach(owner, guiObject, getText)
    if Compat.Touch or not Tooltip.Enabled then return end
    owner:_connect(guiObject.MouseEnter, function()
        if owner._destroyed then return end
        local text = getText()
        if not text or text == "" then return end
        if Tooltip._thread then task.cancel(Tooltip._thread) end
        Tooltip._thread = task.delay(Tooltip.Delay, function()
            Tooltip._thread = nil
            Tooltip.show(text)
        end)
    end)
    owner:_connect(guiObject.MouseLeave, function()
        Tooltip.hide()
    end)
    owner:_connect(guiObject.MouseButton1Down, function()
        Tooltip.hide()
    end)
end

function Tooltip.destroy()
    Tooltip.hide()
    Theme.remove(Tooltip._paintHandle)
    Tooltip._paintHandle = nil
    if Tooltip._tip then
        Tooltip._tip:Destroy()
        Tooltip._tip = nil
    end
end

--------------------------------------------------------------------------------
-- SmoothScroll: custom scrollbar + smooth wheel scrolling for a ScrollingFrame
--------------------------------------------------------------------------------

SmoothScroll = { Enabled = true, _all = setmetatable({}, { __mode = "k" }) }

-- Attaches to `scroll` and draws its scrollbar thumb inside `thumbParent`.
function SmoothScroll.attach(owner, scroll, thumbParent)
    local controller = {}
    local function applyMode()
        -- Touch devices always use native scrolling so drags feel natural.
        scroll.ScrollingEnabled = Compat.Touch or not SmoothScroll.Enabled
    end
    applyMode()
    scroll.ScrollBarThickness = 0
    scroll.ScrollBarImageTransparency = 1
    controller.ApplyMode = applyMode
    SmoothScroll._all[controller] = true

    local thumb = Gui.frame(thumbParent, {
        BackgroundColor3 = Theme.get("Scrollbar"),
        BackgroundTransparency = 0.25,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -4, 0, 0),
        Size = UDim2.new(0, 4, 0, 24),
        Visible = false,
        ZIndex = 40,
    })
    Gui.corner(thumb, 2)
    local paintHandle = Theme.add(function()
        if not owner._destroyed then thumb.BackgroundColor3 = Theme.get("Scrollbar") end
    end)
    controller.PaintHandle = paintHandle

    local function trackHeight()
        return math.max(0, thumbParent.AbsoluteSize.Y - 8)
    end

    local function update()
        if owner._destroyed then return end
        local canvas = scroll.AbsoluteCanvasSize.Y
        local window = scroll.AbsoluteWindowSize.Y
        local maxY = canvas - window
        if maxY <= 0 or window <= 0 or trackHeight() <= 0 then
            thumb.Visible = false
            return
        end
        local height = Util.clamp(window / canvas * trackHeight(), 24, trackHeight())
        local y = Util.clamp(scroll.CanvasPosition.Y / maxY, 0, 1) * (trackHeight() - height)
        thumb.Size = UDim2.new(0, 4, 0, height)
        thumb.Position = UDim2.new(1, -4, 0, 4 + y)
        thumb.Visible = true
    end
    controller.Update = update

    owner:_connect(scroll:GetPropertyChangedSignal("AbsoluteCanvasSize"), update)
    owner:_connect(scroll:GetPropertyChangedSignal("AbsoluteWindowSize"), update)
    owner:_connect(scroll:GetPropertyChangedSignal("CanvasPosition"), update)
    owner:_connect(thumbParent:GetPropertyChangedSignal("AbsoluteSize"), update)
    task.defer(update)

    if not Compat.Touch then
        -- Smooth wheel scrolling: the mouse position is tested against the
        -- frame bounds so it works while hovering any child element.
        local function isOver()
            local mouse = Util.mouseScreen()
            local origin = scroll.AbsolutePosition
            local size = scroll.AbsoluteSize
            return mouse.X >= origin.X and mouse.X <= origin.X + size.X
                and mouse.Y >= origin.Y and mouse.Y <= origin.Y + size.Y
        end
        local wheelTween
        owner:_connect(UserInputService.InputChanged, function(input)
            if owner._destroyed or not SmoothScroll.Enabled then return end
            if input.UserInputType ~= Enum.UserInputType.MouseWheel then return end
            local maxY = scroll.AbsoluteCanvasSize.Y - scroll.AbsoluteWindowSize.Y
            if maxY <= 0 or not isOver() then return end
            local target = Util.clamp(scroll.CanvasPosition.Y - input.Position.Z * 0.4, 0, maxY)
            if wheelTween then wheelTween:Cancel() end
            wheelTween = TweenService:Create(scroll, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { CanvasPosition = Vector2.new(0, target) })
            wheelTween:Play()
        end)
        owner:_connect(thumb.InputBegan, function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
            local startMouse = Util.mouseScreen().Y
            local startCanvas = scroll.CanvasPosition.Y
            local maxY = scroll.AbsoluteCanvasSize.Y - scroll.AbsoluteWindowSize.Y
            local travel = trackHeight() - thumb.AbsoluteSize.Y
            local ratio = travel > 0 and maxY / travel or 1
            Util.beginDrag(owner, input, function(position)
                scroll.CanvasPosition = Vector2.new(0, Util.clamp(startCanvas + (position.Y - startMouse) * ratio, 0, maxY))
            end)
        end)
    end

    -- The registry is weak-keyed: controllers are collected with their owners.
    return controller
end

-- Switches between smooth (desktop) and native scrolling for every attached frame.
function SmoothScroll.setEnabled(enabled)
    SmoothScroll.Enabled = enabled and true or false
    for controller in pairs(SmoothScroll._all) do
        pcall(controller.ApplyMode)
    end
end

--------------------------------------------------------------------------------
-- Notifications: toast notifications in a dedicated ScreenGui
--------------------------------------------------------------------------------

Notifications = {
    Duration = 5,
    Position = "TopRight",
    Sound = true,
    Width = 320,
    Types = {
        Success = { Role = "Success", Icon = "checkCircle", Title = "Success", Pitch = 1.0 },
        Error   = { Role = "Error",   Icon = "xCircle",    Title = "Error",   Pitch = 0.8 },
        Warning = { Role = "Warning", Icon = "alert",      Title = "Warning", Pitch = 0.9 },
        Info    = { Role = "Info",    Icon = "info",       Title = "Info",    Pitch = 1.1 },
        Default = { Role = "Accent",  Icon = "stud",       Title = "Notification", Pitch = 1.0 },
    },
    Positions = {
        TopRight     = { Horizontal = Enum.HorizontalAlignment.Right,    Vertical = Enum.VerticalAlignment.Top,    Bottom = false },
        TopLeft      = { Horizontal = Enum.HorizontalAlignment.Left,     Vertical = Enum.VerticalAlignment.Top,    Bottom = false },
        Top          = { Horizontal = Enum.HorizontalAlignment.Center,   Vertical = Enum.VerticalAlignment.Top,    Bottom = false },
        BottomRight  = { Horizontal = Enum.HorizontalAlignment.Right,    Vertical = Enum.VerticalAlignment.Bottom, Bottom = true },
        BottomLeft   = { Horizontal = Enum.HorizontalAlignment.Left,     Vertical = Enum.VerticalAlignment.Bottom, Bottom = true },
        Bottom       = { Horizontal = Enum.HorizontalAlignment.Center,   Vertical = Enum.VerticalAlignment.Bottom, Bottom = true },
    },
    _gui = nil,
    _containers = {},
    _order = 0,
}

function Notifications.positionNames()
    local names = {}
    for name in pairs(Notifications.Positions) do names[#names + 1] = name end
    table.sort(names)
    return names
end

function Notifications.ensureGui()
    if Notifications._gui and Notifications._gui.Parent then return Notifications._gui end
    local gui = Gui.new("ScreenGui", {
        Name = "StudUI_Notifications",
        ResetOnSpawn = false,
        IgnoreGuiInset = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 999999,
    })
    pcall(function() gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets end)
    gui.Parent = Library.getGuiParent()
    Notifications._gui = gui
    Notifications._containers = {}
    Sound.setParent(gui)
    return gui
end

function Notifications.destroyGui()
    Tooltip.destroy()
    if Notifications._gui then
        Notifications._gui:Destroy()
        Notifications._gui = nil
    end
    Notifications._containers = {}
end

function Notifications._container(position)
    local existing = Notifications._containers[position]
    if existing then return existing end
    local spec = Notifications.Positions[position] or Notifications.Positions.TopRight
    local gui = Notifications.ensureGui()
    local container = Gui.frame(gui, { Size = UDim2.new(1, 0, 1, 0), ZIndex = 100 })
    Gui.pad(container, 16, 16, 16, 16)
    Gui.list(container, 8, Enum.FillDirection.Vertical, spec.Horizontal, spec.Vertical)
    Notifications._containers[position] = container
    return container
end

local Notification = {}
Notification.__index = Notification

function Notification:Dismiss()
    if self._destroyed then return end
    self._destroyed = true
    if self._thread then task.cancel(self._thread) end
    if self._tween then self._tween:Cancel() end
    Theme.remove(self._paintHandle)
    local root = self.Root
    local tween = Anim.play(self.Scale, 0.18, { Scale = 0.92 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    Anim.play(root, 0.18, { GroupTransparency = 1 })
    local finished = false
    local function finish()
        if finished then return end
        finished = true
        if root then root:Destroy() end
    end
    Anim.onComplete(tween, finish)
    task.delay(0.5, finish)
end

function Notification:Pause()
    if self._destroyed or self.Duration <= 0 then return end
    self.Remaining = math.max(0, self.Remaining - (os.clock() - self.Started))
    if self._tween then self._tween:Pause() end
    if self._thread then
        task.cancel(self._thread)
        self._thread = nil
    end
end

function Notification:Resume()
    if self._destroyed or self.Duration <= 0 then return end
    self.Started = os.clock()
    if self._tween then self._tween:Cancel() end
    if self.Remaining > 0 then
        self._tween = TweenService:Create(self.Fill, TweenInfo.new(self.Remaining, Enum.EasingStyle.Linear),
            { Size = UDim2.new(0, 0, 1, 0) })
        self._tween:Play()
        self._thread = task.delay(self.Remaining, function() self:Dismiss() end)
    else
        self:Dismiss()
    end
end

-- cfg: { Title, Description, Type, Duration, Position, Sound, Color, Icon, Image }
function Notifications.notify(cfg)
    if type(cfg) ~= "table" then cfg = {} end
    local kind = Notifications.Types[cfg.Type] and cfg.Type or "Default"
    local definition = Notifications.Types[kind]
    local gui = Notifications.ensureGui()
    local container = Notifications._container(cfg.Position or Notifications.Position)
    local viewportWidth = gui.AbsoluteSize.X
    local width = Notifications.Width
    if viewportWidth > 0 then
        width = math.min(width, viewportWidth - 32)
    end

    local root = Gui.canvas(container, {
        Size = UDim2.new(0, width, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Theme.get("Surface"),
        LayoutOrder = Notifications._order,
    })
    Notifications._order = Notifications._order + 1
    if (Notifications.Positions[cfg.Position or Notifications.Position] or Notifications.Positions.TopRight).Bottom then
        root.LayoutOrder = -root.LayoutOrder
    end
    Gui.corner(root, 10)
    local stroke = Gui.stroke(root, 1)
    local scale = Gui.scale(root, 0.92)
    Gui.pad(root, 12, 10, 12, 10)
    Gui.list(root, 10)

    -- Invisible button that catches clicks so the toast can be dismissed.
    local catcher = Gui.button(root, { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 1 })

    local row = Gui.frame(root, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2 })
    Gui.list(row, 10, Enum.FillDirection.Horizontal)

    local color = Util.isColor(cfg.Color) and cfg.Color or Theme.get(definition.Role)

    local iconWrap = Gui.frame(row, { Size = UDim2.new(0, 30, 0, 30), BackgroundColor3 = color })
    Gui.corner(iconWrap, 8)
    local icon
    if cfg.Image then
        local image = Gui.iconImage(iconWrap, cfg.Image, 16, {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
        })
        icon = { Frame = image, Paint = function(color) if image then image.ImageColor3 = color end end }
    elseif (cfg.Icon or definition.Icon) == "stud" then
        local _, drawn = Icons.stud(iconWrap, 16, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0) })
        icon = drawn
    else
        icon = Icons.draw(iconWrap, cfg.Icon or definition.Icon, 16, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0) })
    end

    local textColumn = Gui.frame(row, { Size = UDim2.new(1, -30 - 20 - 20, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2 })
    Gui.list(textColumn, 2)
    local title = Gui.label(textColumn, { Size = UDim2.new(1, 0, 0, 18), Text = cfg.Title or definition.Title, TextSize = 14, Weight = "Bold", TextTruncate = Enum.TextTruncate.AtEnd })
    local description
    if cfg.Description and cfg.Description ~= "" then
        description = Gui.label(textColumn, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = cfg.Description, TextSize = 12.5, Weight = "Regular", TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
    end

    local closeButton = Gui.button(row, { Size = UDim2.new(0, 20, 0, 20), LayoutOrder = 3, BackgroundTransparency = 1 })
    Gui.corner(closeButton, 6)
    local closeIcon = Icons.draw(closeButton, "close", 10, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0) })

    local track = Gui.frame(root, { Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = Theme.get("SurfaceActive"), LayoutOrder = 3 })
    Gui.corner(track, 2)
    local fill = Gui.frame(track, { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = color })
    Gui.corner(fill, 2)

    local self = setmetatable({}, Notification)
    self.Root = root
    self.Scale = scale
    self.Fill = fill
    self.Duration = tonumber(cfg.Duration) or Notifications.Duration
    self.Remaining = self.Duration
    self.Started = os.clock()
    self._destroyed = false

    self._paintHandle = Theme.add(function()
        root.BackgroundColor3 = Theme.get("Surface")
        stroke.Color = Theme.get("Border")
        track.BackgroundColor3 = Theme.get("SurfaceActive")
        local paintColor = Util.isColor(cfg.Color) and cfg.Color or Theme.get(definition.Role)
        iconWrap.BackgroundColor3 = paintColor
        fill.BackgroundColor3 = paintColor
        if icon and icon.Paint then icon.Paint(Util.contrastText(paintColor)) end
        title.TextColor3 = Theme.get("Text")
        if description then description.TextColor3 = Theme.get("TextSecondary") end
        closeIcon.Paint(Theme.get("TextMuted"))
        Theme.applyFont(title, "Bold")
        if description then Theme.applyFont(description, "Regular") end
    end)

    closeButton.Activated:Connect(function() self:Dismiss() end)
    catcher.Activated:Connect(function() self:Dismiss() end)
    root.MouseEnter:Connect(function() self:Pause() end)
    root.MouseLeave:Connect(function() self:Resume() end)

    Gui.setGroupAlpha(root, 1)
    Anim.play(scale, 0.32, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    Anim.play(root, 0.22, { GroupTransparency = 0 })

    if cfg.Sound ~= false and Notifications.Sound then
        Sound.play("Notify", definition.Pitch)
    end

    self:Resume()
    return self
end

--------------------------------------------------------------------------------
-- Config: save/load/export/import with optional executor file storage
--------------------------------------------------------------------------------

Config = {
    BaseFolder = "StudUI",
    HubName = "Hub",
    _memory = {},
}

local function joinPath(...)
    local parts = {}
    for index = 1, select("#", ...) do
        local part = select(index, ...)
        if part and part ~= "" then parts[#parts + 1] = part end
    end
    return table.concat(parts, "/")
end

function Config.setHub(name)
    Config.HubName = Util.sanitize(name)
    Config._memory = {}
end

function Config._ensureFolder(path)
    if Compat.HasFolder then
        pcall(makefolder, path)
    end
end

function Config._folder(kind)
    return joinPath(Config.BaseFolder, Config.HubName, kind)
end

function Config._path(kind, name)
    return joinPath(Config._folder(kind), Util.sanitize(name) .. ".json")
end

-- Writes JSON to `path` (creating folders). Falls back to memory storage
-- when the executor has no filesystem API or the write fails.
function Config._write(path, json)
    if not Compat.HasFS then
        Config._memory[path] = json
        return true
    end
    Config._ensureFolder(Config.BaseFolder)
    Config._ensureFolder(joinPath(Config.BaseFolder, Config.HubName))
    local folder = string.match(path, "^(.*)/[^/]+$")
    if folder then Config._ensureFolder(folder) end
    local ok = pcall(writefile, path, json)
    if not ok then Config._memory[path] = json end
    return ok
end

function Config._read(path)
    if Compat.HasFS then
        local ok, content = pcall(function()
            if type(isfile) == "function" and not isfile(path) then return nil end
            return readfile(path)
        end)
        if ok and type(content) == "string" then return content end
    end
    return Config._memory[path]
end

function Config._delete(path)
    Config._memory[path] = nil
    if Compat.HasFS and Compat.HasDelete then
        pcall(delfile, path)
    end
end

local function encode(data)
    local ok, json = pcall(HttpService.JSONEncode, HttpService, data)
    if ok and type(json) == "string" then return json end
    return nil
end

local function decode(json)
    local ok, data = pcall(HttpService.JSONDecode, HttpService, json)
    if ok and type(data) == "table" then return data end
    return nil
end

function Config.save(name, data)
    local json = encode(data)
    if not json then return false end
    return Config._write(Config._path("configs", name), json)
end

function Config.load(name)
    local json = Config._read(Config._path("configs", name))
    return json and decode(json) or nil
end

function Config.delete(name)
    Config._delete(Config._path("configs", name))
end

-- Returns a sorted list of saved config names.
function Config.list()
    local names, seen = {}, {}
    for path in pairs(Config._memory) do
        local name = string.match(path, "([^/]+)%.json$")
        if name then
            name = name:gsub("%%(%x%x)", function(code) return string.char(tonumber(code, 16)) end)
            if not seen[name] then
                seen[name] = true
                names[#names + 1] = name
            end
        end
    end
    if Compat.HasFS and Compat.HasList then
        local ok, files = pcall(listfiles, Config._folder("configs"))
        if ok and type(files) == "table" then
            for _, path in ipairs(files) do
                local name = string.match(tostring(path), "([^/]+)%.json$")
                if name and not seen[name] then
                    seen[name] = true
                    names[#names + 1] = name
                end
            end
        end
    end
    table.sort(names)
    return names
end

function Config.saveSettings(settings)
    local json = encode(settings)
    if not json then return false end
    return Config._write(Config._path("settings", "ui"), json)
end

function Config.loadSettings()
    local json = Config._read(Config._path("settings", "ui"))
    return json and decode(json) or nil
end

function Config.clearMemory()
    Config._memory = {}
end

------------------------------------------------------------------------------
--------------------------------------------------------------------------------
-- Elements: base class
--------------------------------------------------------------------------------

local ROW_H = Compat.Touch and 44 or 36       -- single-line row height
local CONTROL_H = Compat.Touch and 44 or 36   -- buttons, inputs, dropdown headers
local ITEM_H = Compat.Touch and 38 or 30      -- dropdown items
local CHIP_H = Compat.Touch and 32 or 28      -- keybind / color chips

Element = {}
Element.__index = Element

function Element.new(kind, container, cfg)
    cfg = cfg or {}
    local self = setmetatable({}, Element)
    self.Kind = kind
    self.Cfg = cfg
    self.Container = container
    self.Window = container and container.Window
    self.Title = cfg.Title or cfg.Name or ""
    self.Description = cfg.Description
    self.TooltipText = cfg.Tooltip
    self.Callback = cfg.Callback
    self.Flag = cfg.Flag
    self.Internal = cfg.Internal == true
    self.Disabled = cfg.Disabled == true
    self.Value = nil
    self._conns = {}
    self._destroyed = false
    self._hovered = false
    self._hidden = false
    self._searchText = nil
    return self
end

-- Connections made through this method are disconnected on Destroy().
function Element:_connect(signal, callback)
    local connection = signal:Connect(callback)
    local conns = self._conns
    conns[#conns + 1] = connection
    return connection
end

function Element:searchText()
    if not self._searchText then
        local keywords = ""
        if type(self.Cfg.Keywords) == "table" then
            keywords = table.concat(self.Cfg.Keywords, " ")
        end
        self._searchText = Util.lower(self.Title .. " " .. (self.Description or "") .. " "
            .. (self.TooltipText or "") .. " " .. keywords)
    end
    return self._searchText
end

function Element:matches(query)
    return string.find(self:searchText(), query, 1, true) ~= nil
end

-- Called by the container when a search query changes.
function Element:applySearch(query)
    if not self.Frame then return end
    local match = query == nil or query == "" or self:matches(query)
    self.Frame.Visible = match and not self._hidden
end

-- Attaches the element to its container and registers it for theming.
function Element:mount(frame)
    self.Frame = frame
    self._paintHandle = Theme.add(function()
        if not self._destroyed then self:paint() end
    end)
    self.Container:mountElement(self, frame)
    if self.Flag then
        Registry.add(self)
        if self.Value ~= nil then Library.Flags[self.Flag] = self.Value end
    end
    if self.TooltipText and self.TooltipText ~= "" then
        Tooltip.attach(self, frame, function() return self.TooltipText end)
    end
    return frame
end

function Element:paint() end

function Element:SetTitle(text)
    self.Title = text or ""
    self._searchText = nil
    if self._title then
        self._title.Text = self.Title
        self._title.Visible = self.Title ~= ""
    end
end

function Element:SetDescription(text)
    self.Description = text
    self._searchText = nil
    if self._desc then
        self._desc.Text = text or ""
        self._desc.Visible = (text or "") ~= ""
    end
end

function Element:SetTooltip(text)
    self.TooltipText = text
    self._searchText = nil
    if text and text ~= "" and not self._tooltipAttached then
        self._tooltipAttached = true
        Tooltip.attach(self, self.Frame, function() return self.TooltipText end)
    elseif not (text and text ~= "") then
        Tooltip.hide()
    end
end

function Element:SetVisible(visible)
    self._hidden = not visible
    if self.Frame then self.Frame.Visible = visible and true or false end
end

function Element:SetDisabled(disabled)
    self.Disabled = disabled == true
    self:paint()
end

function Element:SetFlag(flag)
    if self.Flag and self.Flag ~= flag then
        Library.Flags[self.Flag] = nil
    end
    self.Flag = flag
    if flag then
        Registry.add(self)
        if self.Value ~= nil then Library.Flags[flag] = self.Value end
    else
        Registry.remove(self)
    end
end

-- Serialization hooks used by the config system.
function Element:GetSerializedValue()
    return self.Value
end

function Element:SetSerializedValue(value)
    return self:SetValue(value, false)
end

function Element:SetValue(value, fire)
    self.Value = value
end

function Element:GetValue()
    return self.Value
end

function Element:Destroy()
    if self._destroyed then return end
    self._destroyed = true
    for _, connection in ipairs(self._conns) do
        pcall(function() connection:Disconnect() end)
    end
    self._conns = {}
    Theme.remove(self._paintHandle)
    if self._scrollController then Theme.remove(self._scrollController.PaintHandle) end
    Registry.remove(self)
    if self.Flag then Library.Flags[self.Flag] = nil end
    if self.Container then self.Container:unmountElement(self) end
    if self.Frame then
        pcall(function() self.Frame:Destroy() end)
        self.Frame = nil
    end
end

-- Hover tracking. Sets self._hovered, calls the optional hooks and repaints.
function Element:_hover(guiObject, onEnter, onLeave)
    self:_connect(guiObject.MouseEnter, function()
        self._hovered = true
        if onEnter then onEnter() end
        self:paint()
    end)
    self:_connect(guiObject.MouseLeave, function()
        self._hovered = false
        if onLeave then onLeave() end
        self:paint()
    end)
end

-- Title + optional description labels inside `parent`.
function Element:_labels(parent, widthScale, widthOffset)
    local title = Gui.label(parent, {
        Size = UDim2.new(widthScale or 1, widthOffset or 0, 0, 18),
        Text = self.Title, TextSize = 14, Weight = "Medium",
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    title.Visible = self.Title ~= ""
    local description
    if self.Description and self.Description ~= "" then
        description = Gui.label(parent, {
            Size = UDim2.new(widthScale or 1, widthOffset or 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, Text = self.Description, TextSize = 12,
            Weight = "Regular", TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
        })
    end
    self._title, self._desc = title, description
    return title, description
end

-- A control area anchored to the right edge of `parent`.
function Element:_control(parent, width, height, top)
    return Gui.frame(parent, {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, top or 0),
        Size = UDim2.new(0, width, 0, height),
    })
end

-- Labels on the left, a control area on the right. Returns row, control.
function Element:_row(controlWidth, controlHeight)
    local row = Gui.frame(nil, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
    local pad = math.floor((ROW_H - 18) / 2)
    Gui.pad(row, 10, pad, 10, pad)
    Gui.corner(row, 8)
    local control = self:_control(row, controlWidth, controlHeight, pad)
    self:_labels(row, 1, -(controlWidth + 10))
    return row, control
end

-- Labels row (with optional right-aligned value label) that a full-width
-- control is appended to. Returns row, valueLabel.
function Element:_stack(valueWidth)
    local row = Gui.frame(nil, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
    Gui.list(row, 6)
    Gui.pad(row, 2, 8, 2, 10)
    local head = Gui.frame(row, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
    local value
    if valueWidth then
        value = Gui.label(head, {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0),
            Size = UDim2.new(0, valueWidth, 0, 18), TextXAlignment = Enum.TextXAlignment.Right,
            TextSize = 13, Weight = "Bold",
        })
        value.Visible = false
    end
    self:_labels(head, 1, valueWidth and -(valueWidth + 10) or 0)
    self._valueLabel = value
    return row, value
end

-- Applies the standard text colors for title/description.
function Element:_paintLabels(titleColor)
    if self._title then
        self._title.TextColor3 = titleColor or Theme.get("Text")
        self._title.TextTransparency = self.Disabled and 0.4 or 0
        Theme.applyFont(self._title, "Medium")
    end
    if self._desc then
        self._desc.TextColor3 = Theme.get("TextSecondary")
        self._desc.TextTransparency = self.Disabled and 0.4 or 0
        Theme.applyFont(self._desc, "Regular")
    end
end

function Element:_paintRowHover()
    local row = self.Frame
    row.BackgroundColor3 = Theme.get("SurfaceHover")
    row.BackgroundTransparency = (self._hovered and not self.Disabled) and 0.45 or 1
end

-- Inline panel (dropdown list, color picker) that animates its height.
function Element:_buildPanel(parent)
    local panel = Gui.frame(parent, {
        Size = UDim2.new(1, 0, 0, 0), Visible = false, ClipsDescendants = true,
        BackgroundColor3 = Theme.get("Surface"), LayoutOrder = 3,
    })
    Gui.corner(panel, 8)
    local stroke = Gui.stroke(panel, 1)
    return panel, stroke
end

function Element:_setPanelOpen(panel, open, height)
    if open then
        panel.Visible = true
    end
    if self._panelTween then self._panelTween:Cancel() end
    local target = UDim2.new(1, 0, 0, open and height or 0)
    self._panelTween = Anim.play(panel, 0.22, { Size = target }, Enum.EasingStyle.Quint,
        open and Enum.EasingDirection.Out or Enum.EasingDirection.In)
    if not open then
        local tween = self._panelTween
        Anim.onComplete(tween, function()
            if not self._open and panel.Parent then panel.Visible = false end
        end)
    end
end

--------------------------------------------------------------------------------
-- Button
--------------------------------------------------------------------------------

local Button = setmetatable({}, { __index = Element })
Button.__index = Button
Button.Kind = "Button"
local BUTTON_VARIANTS = { Primary = true, Secondary = true, Ghost = true, Danger = true, Contrast = true }

function Button.new(container, cfg)
    cfg = cfg or {}
    local self = setmetatable(Element.new("Button", container, cfg), Button)
    self.Variant = BUTTON_VARIANTS[cfg.Variant] and cfg.Variant or "Secondary"

    local button = Gui.new("TextButton", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        Text = "", AutoButtonColor = false, BorderSizePixel = 0,
        BackgroundColor3 = Theme.get("Surface"),
    })
    Gui.corner(button, 8)
    self._stroke = Gui.stroke(button, 1)
    self._scale = Gui.scale(button, 1)
    Gui.sizeConstraint(button, 0, CONTROL_H)
    local padY = math.floor((CONTROL_H - 18) / 2)
    Gui.pad(button, 12, padY, 12, padY)
    Gui.list(button, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)

    local iconSpace = 0
    if cfg.Icon then
        local icon = Gui.iconImage(button, cfg.Icon, 18, { LayoutOrder = 1 })
        if icon then iconSpace = 26 end
    end

    local textColumn = Gui.frame(button, {
        Size = UDim2.new(1, -iconSpace, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2,
    })
    Gui.list(textColumn, 2)
    self:_labels(textColumn, 1, 0)

    self:mount(button)
    self:_hover(button, function() Sound.play("Hover") end)
    self:_connect(button.Activated, function()
        if self.Disabled then return end
        Sound.play("Click")
        Anim.pop(self._scale, 0.97, 1, 0.2)
        Util.safeCall(self.Callback)
    end)
    return self
end

function Button:paint()
    local hovered = self._hovered and not self.Disabled
    local bg, bgAlpha, text, descColor, strokeColor, strokeAlpha
    local variant = self.Variant
    if variant == "Primary" then
        bg = hovered and Theme.get("AccentHover") or Theme.get("Accent")
        text = Theme.get("AccentText")
        descColor = Util.lerpColor(Theme.get("AccentText"), bg, 0.3)
        strokeAlpha = 1
    elseif variant == "Danger" then
        bg = hovered and Util.shade(Theme.get("Error"), 0.14) or Theme.get("Error")
        text = Color3.new(1, 1, 1)
        descColor = Util.lerpColor(Color3.new(1, 1, 1), bg, 0.3)
        strokeAlpha = 1
    elseif variant == "Contrast" then
        bg = hovered and Theme.get("SurfaceActive") or Theme.get("Text")
        text = Theme.get("Background")
        descColor = Util.lerpColor(Theme.get("Background"), bg, 0.3)
        strokeAlpha = 1
    elseif variant == "Ghost" then
        bg = Theme.get("SurfaceHover")
        bgAlpha = hovered and 0.4 or 1
        text = Theme.get("Text")
        strokeAlpha = 1
    else
        bg = hovered and Theme.get("SurfaceHover") or Theme.get("Surface")
        text = Theme.get("Text")
        strokeColor = Theme.get("Border")
        strokeAlpha = 0
    end
    if self.Disabled then
        bgAlpha = math.min(1, (bgAlpha or 0) + 0.45)
    end
    self.Frame.BackgroundColor3 = bg
    self.Frame.BackgroundTransparency = bgAlpha or 0
    self._stroke.Color = strokeColor or bg
    self._stroke.Transparency = strokeAlpha or 0
    self._title.TextColor3 = text
    self._title.TextTransparency = self.Disabled and 0.4 or 0
    Theme.applyFont(self._title, "Medium")
    if self._desc then
        self._desc.TextColor3 = descColor or Theme.get("TextSecondary")
        Theme.applyFont(self._desc, "Regular")
    end
end

--------------------------------------------------------------------------------
-- Toggle
--------------------------------------------------------------------------------

local Toggle = setmetatable({}, { __index = Element })
Toggle.__index = Toggle
Toggle.Kind = "Toggle"

function Toggle.new(container, cfg)
    cfg = cfg or {}
    local self = setmetatable(Element.new("Toggle", container, cfg), Toggle)
    local default = cfg.Default
    if cfg.Value ~= nil then default = cfg.Value end
    self.Value = default and true or false

    local width, height = Compat.Touch and 44 or 40, Compat.Touch and 24 or 22
    local knobSize = height - 4
    self._width, self._knobSize = width, knobSize

    local row, control = self:_row(width, height)
    local track = Gui.new("TextButton", {
        Size = UDim2.new(1, 0, 1, 0), Text = "", AutoButtonColor = false, BorderSizePixel = 0,
        BackgroundColor3 = Theme.get("SurfaceActive"),
    }, control)
    Gui.corner(track, height / 2)
    self._trackStroke = Gui.stroke(track, 1)
    local knob = Gui.frame(track, {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0),
        Size = UDim2.new(0, knobSize, 0, knobSize), BackgroundColor3 = Color3.new(1, 1, 1),
    })
    Gui.corner(knob, UDim.new(0.5, 0))
    self._track, self._knob = track, knob

    self:mount(row)
    self:_hover(row)
    self:_connect(track.Activated, function()
        if self.Disabled then return end
        self:SetValue(not self.Value, true)
    end)
    self:_refresh(true)
    return self
end

function Toggle:_refresh(instant)
    local on = self.Value
    local x = on and (self._width - self._knobSize - 2) or 2
    local target = UDim2.new(0, x, 0.5, 0)
    if instant then
        self._knob.Position = target
        self:paint()
        return
    end
    Anim.play(self._knob, 0.28, { Position = target }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    Anim.play(self._track, 0.2, { BackgroundColor3 = on and Theme.get("Accent") or Theme.get("SurfaceActive") })
    Anim.play(self._trackStroke, 0.2, {
        Color = on and Theme.get("Accent") or Theme.get("Border"),
        Transparency = on and 1 or 0,
    })
end

function Toggle:paint()
    self:_paintRowHover()
    local on = self.Value
    self._track.BackgroundColor3 = on and Theme.get("Accent") or Theme.get("SurfaceActive")
    self._track.BackgroundTransparency = self.Disabled and 0.4 or 0
    self._trackStroke.Color = on and Theme.get("Accent") or Theme.get("Border")
    self._trackStroke.Transparency = on and 1 or 0
    self._knob.BackgroundColor3 = Color3.new(1, 1, 1)
    self:_paintLabels()
end

function Toggle:SetValue(value, fire)
    value = value and true or false
    local changed = value ~= self.Value
    self.Value = value
    if self.Flag then Library.Flags[self.Flag] = value end
    if changed then self:_refresh(false) end
    if changed and fire ~= false then
        Sound.play(value and "ToggleOn" or "ToggleOff")
        Util.safeCall(self.Callback, value)
    end
end

--------------------------------------------------------------------------------
-- Slider
--------------------------------------------------------------------------------

local Slider = setmetatable({}, { __index = Element })
Slider.__index = Slider
Slider.Kind = "Slider"

function Slider.new(container, cfg)
    cfg = cfg or {}
    local self = setmetatable(Element.new("Slider", container, cfg), Slider)
    self.Min = tonumber(cfg.Min) or 0
    self.Max = tonumber(cfg.Max) or 100
    if self.Max < self.Min then self.Min, self.Max = self.Max, self.Min end
    self.Step = tonumber(cfg.Step) or 1
    self.Suffix = cfg.Suffix or ""
    self.Prefix = cfg.Prefix or ""
    local value = cfg.Default
    if cfg.Value ~= nil then value = cfg.Value end
    self.Value = Util.round(Util.clamp(tonumber(value) or self.Min, self.Min, self.Max), self.Step)

    local knobSize = Compat.Touch and 20 or 16
    local areaHeight = Compat.Touch and 24 or 20
    self._knobSize = knobSize

    local row, valueLabel = self:_stack(90)
    valueLabel.Visible = true

    local area = Gui.frame(row, { Size = UDim2.new(1, 0, 0, areaHeight + 16), LayoutOrder = 2, Active = true })
    local bar = Gui.frame(area, {
        Position = UDim2.new(0, knobSize / 2, 0, (areaHeight - 6) / 2),
        Size = UDim2.new(1, -knobSize, 0, 6),
        BackgroundColor3 = Theme.get("SurfaceActive"),
    })
    Gui.corner(bar, 3)
    self._fill = Gui.frame(bar, { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Theme.get("Accent") })
    Gui.corner(self._fill, 3)
    local knob = Gui.frame(bar, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.new(0, knobSize, 0, knobSize), BackgroundColor3 = Color3.new(1, 1, 1),
    })
    Gui.corner(knob, UDim.new(0.5, 0))
    self._knobStroke = Gui.stroke(knob, 2, Theme.get("Accent"), 0)
    self._knobScale = Gui.scale(knob, 1)
    self._area, self._bar, self._knob = area, bar, knob

    Gui.label(area, {
        Size = UDim2.new(0, 60, 0, 14), Position = UDim2.new(0, 0, 1, -14), TextSize = 11,
        Text = Util.formatNumber(self.Min, self.Step), TextColor3 = Theme.get("TextMuted"), Weight = "Regular",
    })
    Gui.label(area, {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 1, -14), Size = UDim2.new(0, 60, 0, 14),
        TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right,
        Text = Util.formatNumber(self.Max, self.Step), TextColor3 = Theme.get("TextMuted"), Weight = "Regular",
    })

    self:mount(row)
    self:_hover(area)
    self:_connect(area.InputBegan, function(input)
        if self.Disabled or not Util.isPress(input) then return end
        self._dragging = true
        Anim.play(self._knobScale, 0.15, { Scale = 1.15 })
        Sound.play("Click")
        self:_fromPosition(Util.inputPosition(input))
        Util.beginDrag(self, input, function(position)
            self:_fromPosition(position)
        end, function()
            self._dragging = false
            if not self._destroyed then Anim.play(self._knobScale, 0.2, { Scale = 1 }) end
        end)
    end)
    self:_refresh(true)
    return self
end

function Slider:_fromPosition(position)
    local origin, size = self._bar.AbsolutePosition, self._bar.AbsoluteSize
    if size.X <= 0 then return end
    local ratio = Util.clamp((position.X - origin.X) / size.X, 0, 1)
    local raw = self.Min + ratio * (self.Max - self.Min)
    self:SetValue(Util.round(raw, self.Step), true)
end

function Slider:_refresh(instant)
    local range = self.Max - self.Min
    local ratio = range > 0 and (self.Value - self.Min) / range or 0
    local size = UDim2.new(ratio, 0, 1, 0)
    local position = UDim2.new(ratio, 0, 0.5, 0)
    if instant or self._dragging then
        self._fill.Size = size
        self._knob.Position = position
        self:paint()
        return
    end
    Anim.play(self._fill, 0.22, { Size = size }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    Anim.play(self._knob, 0.22, { Position = position }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    self:paint()
end

function Slider:paint()
    self._bar.BackgroundColor3 = Theme.get("SurfaceActive")
    self._fill.BackgroundColor3 = Theme.get("Accent")
    self._knob.BackgroundColor3 = Color3.new(1, 1, 1)
    self._knobStroke.Color = Theme.get("Accent")
    if self._valueLabel then
        self._valueLabel.Text = Util.formatNumber(self.Value, self.Step, self.Suffix)
        self._valueLabel.TextColor3 = Theme.get("Accent")
        Theme.applyFont(self._valueLabel, "Bold")
    end
    self:_paintLabels()
end

function Slider:SetValue(value, fire)
    value = tonumber(value)
    if not value then return end
    value = Util.round(Util.clamp(value, self.Min, self.Max), self.Step)
    local changed = value ~= self.Value
    self.Value = value
    if self.Flag then Library.Flags[self.Flag] = value end
    if changed then self:_refresh(false) end
    if changed and fire ~= false then
        if self._dragging then
            local now = os.clock()
            if now - (self._lastTick or 0) > 0.07 then
                self._lastTick = now
                Sound.play("Slider")
            end
        end
        Util.safeCall(self.Callback, value)
    end
end

function Slider:SetRange(min, max)
    self.Min, self.Max = tonumber(min) or self.Min, tonumber(max) or self.Max
    self:SetValue(self.Value, false)
end

--------------------------------------------------------------------------------
-- TextBox
--------------------------------------------------------------------------------

local TextBox = setmetatable({}, { __index = Element })
TextBox.__index = TextBox
TextBox.Kind = "TextBox"

function TextBox.new(container, cfg)
    cfg = cfg or {}
    local self = setmetatable(Element.new("TextBox", container, cfg), TextBox)
    local value = cfg.Default
    if cfg.Value ~= nil then value = cfg.Value end
    self.Value = value ~= nil and tostring(value) or ""
    self.Live = cfg.Live == true
    self.Placeholder = cfg.Placeholder or "Enter text..."

    local row = Gui.frame(nil, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
    Gui.list(row, 6)
    Gui.pad(row, 2, 8, 2, 10)
    self:_labels(row)
    local box = Gui.frame(row, {
        Size = UDim2.new(1, 0, 0, CONTROL_H), LayoutOrder = 2, BackgroundColor3 = Theme.get("Surface"),
    })
    Gui.corner(box, 8)
    self._stroke = Gui.stroke(box, 1)
    Gui.pad(box, 12, 0, 12, 0)
    self._box = box
    local input = Gui.textBox(box, {
        Size = UDim2.new(1, 0, 1, 0), Text = self.Value, PlaceholderText = self.Placeholder,
        PlaceholderColor3 = Theme.get("TextMuted"), TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = Theme.get("Text"), ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd,
    })
    if cfg.Numeric then
        pcall(function() input.Numeric = true end)
    end
    self._input = input

    self:mount(row)
    self:_hover(box)
    self:_connect(input.Focused, function()
        self._focused = true
        self:paint()
    end)
    self:_connect(input.FocusLost, function(enterPressed)
        self._focused = false
        self:paint()
        local text = input.Text
        local changed = text ~= self.Value
        self.Value = text
        if self.Flag then Library.Flags[self.Flag] = text end
        if (changed or enterPressed) and not self.Live then
            Sound.play("Click")
            Util.safeCall(self.Callback, text, enterPressed)
        end
    end)
    if self.Live then
        self:_connect(input:GetPropertyChangedSignal("Text"), function()
            if input.Text == self.Value then return end
            self.Value = input.Text
            if self.Flag then Library.Flags[self.Flag] = input.Text end
            Util.safeCall(self.Callback, input.Text)
        end)
    end
    return self
end

function TextBox:paint()
    self._box.BackgroundColor3 = self._hovered and Theme.get("SurfaceHover") or Theme.get("Surface")
    self._stroke.Color = self._focused and Theme.get("Accent") or Theme.get("Border")
    self._stroke.Thickness = self._focused and 2 or 1
    self._input.TextColor3 = Theme.get("Text")
    self._input.PlaceholderColor3 = Theme.get("TextMuted")
    Theme.applyFont(self._input, "Regular")
    self:_paintLabels()
end

function TextBox:SetValue(text, fire)
    text = text ~= nil and tostring(text) or ""
    local changed = text ~= self.Value
    self.Value = text
    self._input.Text = text
    if self.Flag then Library.Flags[self.Flag] = text end
    if changed and fire ~= false then
        Util.safeCall(self.Callback, text, false)
    end
end

function TextBox:SetPlaceholder(text)
    self.Placeholder = text
    self._input.PlaceholderText = text
end

function TextBox:Focus()
    self._input:CaptureFocus()
end

--------------------------------------------------------------------------------
-- Keybind
--------------------------------------------------------------------------------

local Keybind = setmetatable({}, { __index = Element })
Keybind.__index = Keybind
Keybind.Kind = "Keybind"

local MOUSE_BUTTONS = { MouseButton1 = true, MouseButton2 = true, MouseButton3 = true }

local function normalizeBinding(value)
    if typeof(value) == "table" and value.Type and value.Value then
        return { Type = value.Type, Value = value.Value }
    end
    if Util.isEnum(value) then
        local name = value.Name
        if MOUSE_BUTTONS[name] then
            return { Type = "MouseButton", Value = value }
        end
        local ok, items = pcall(function() return Enum.KeyCode:GetEnumItems() end)
        if ok and type(items) == "table" then
            for _, keyCode in ipairs(items) do
                if keyCode == value then
                    return { Type = "KeyCode", Value = value }
                end
            end
        end
    end
    return nil
end

function Keybind.new(container, cfg)
    cfg = cfg or {}
    local self = setmetatable(Element.new("Keybind", container, cfg), Keybind)
    self.Binding = normalizeBinding(cfg.Default or cfg.Value)
    self.Value = self.Binding
    self.Mode = cfg.Mode == "Toggle" and "Toggle" or "Hold"
    self.State = false
    self._listening = false

    local chipWidth = 76
    local row, control = self:_row(chipWidth, CHIP_H)
    local chip = Gui.new("TextButton", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(0, 0, 0, CHIP_H), AutomaticSize = Enum.AutomaticSize.X,
        Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundColor3 = Theme.get("Surface"),
    }, control)
    Gui.corner(chip, 6)
    self._chipStroke = Gui.stroke(chip, 1)
    Gui.sizeConstraint(chip, chipWidth, CHIP_H)
    Gui.pad(chip, 10, 0, 10, 0)
    self._chipLabel = Gui.label(chip, {
        Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
        TextXAlignment = Enum.TextXAlignment.Center, TextSize = 12, Weight = "Medium",
    })
    self._chip = chip

    self:mount(row)
    self:_hover(row)
    self:_connect(chip.Activated, function()
        if self.Disabled then return end
        self:StartListening()
    end)
    Registry.Keybinds[self] = true
    self:_refresh()
    return self
end

function Keybind:_refresh()
    self._chipLabel.Text = self._listening and "Press..." or Util.keyName(self.Binding)
    self:paint()
end

function Keybind:paint()
    self:_paintRowHover()
    local active = self.State
    self._chip.BackgroundColor3 = active and Theme.get("Accent") or Theme.get("Surface")
    self._chip.BackgroundTransparency = self.Disabled and 0.4 or 0
    self._chipStroke.Color = (self._listening or active) and Theme.get("Accent") or Theme.get("Border")
    self._chipStroke.Transparency = self._listening and 0 or (active and 1 or 0)
    self._chipLabel.TextColor3 = active and Theme.get("AccentText") or Theme.get("Text")
    Theme.applyFont(self._chipLabel, "Medium")
    self:_paintLabels()
end

function Keybind:StartListening()
    if self._listening or self._destroyed then return end
    self._listening = true
    Library._capture = self
    self._chipStroke.Transparency = 0
    self._pulse = TweenService:Create(self._chipStroke,
        TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { Transparency = 0.75 })
    self._pulse:Play()
    self:_refresh()
end

function Keybind:StopListening()
    if not self._listening then return end
    self._listening = false
    if Library._capture == self then Library._capture = nil end
    if self._pulse then
        self._pulse:Cancel()
        self._pulse = nil
    end
    self._chipStroke.Transparency = 0
    self:_refresh()
end

-- Called by the library input handler for the press that is being captured.
function Keybind:_captureInput(input)
    local binding
    if input.UserInputType == Enum.UserInputType.Keyboard then
        local keyCode = input.KeyCode
        if keyCode == Enum.KeyCode.Escape then
            self:StopListening()
            return
        end
        if keyCode ~= Enum.KeyCode.Backspace and keyCode ~= Enum.KeyCode.Delete then
            binding = { Type = "KeyCode", Value = keyCode }
        end
    elseif MOUSE_BUTTONS[input.UserInputType.Name] then
        binding = { Type = "MouseButton", Value = input.UserInputType }
    else
        return -- ignore touch, wheel, etc. and keep listening
    end
    self:StopListening()
    self:SetValue(binding, false)
    Sound.play("Click")
    Util.safeCall(self.Callback, self.Mode == "Toggle" and self.State or false, true)
end

function Keybind:matchesInput(input)
    local binding = self.Binding
    if not binding then return false end
    if binding.Type == "KeyCode" then
        return input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == binding.Value
    end
    return input.UserInputType == binding.Value
end

function Keybind:_inputBegan()
    if self.Disabled or not self.Binding then return end
    if self.Mode == "Toggle" then
        self.State = not self.State
        self:paint()
        Sound.play(self.State and "ToggleOn" or "ToggleOff")
        Util.safeCall(self.Callback, self.State)
    else
        if self.State then return end
        self.State = true
        self:paint()
        Util.safeCall(self.Callback, true)
    end
end

function Keybind:_inputEnded()
    if self.Mode == "Toggle" or not self.State then return end
    self.State = false
    self:paint()
    Util.safeCall(self.Callback, false)
end

-- binding: { Type = "KeyCode"|"MouseButton", Value = EnumItem } or an EnumItem, or nil to clear.
function Keybind:SetValue(binding, fire)
    binding = normalizeBinding(binding)
    local changed = Util.keyName(binding) ~= Util.keyName(self.Binding)
    self.Binding = binding
    self.Value = binding
    self.State = false
    if self.Flag then Library.Flags[self.Flag] = self:GetSerializedValue() end
    self:_refresh()
    if changed and fire then
        Util.safeCall(self.Callback, false)
    end
end

Keybind.GetBinding = function(self) return self.Binding and Util.clone(self.Binding) or nil end

function Keybind:GetSerializedValue()
    local binding = self.Binding
    if not binding then return nil end
    return { Type = binding.Type, Value = binding.Value.Name }
end

function Keybind:SetSerializedValue(value)
    if type(value) ~= "table" or type(value.Value) ~= "string" then return false end
    local enumType = (value.Type == "MouseButton") and Enum.UserInputType or Enum.KeyCode
    local ok, enumValue = pcall(function() return enumType[value.Value] end)
    if not ok or not enumValue then return false end
    self:SetValue({ Type = value.Type, Value = enumValue }, false)
    return true
end

------------------------------------------------------------------------------
--------------------------------------------------------------------------------
-- Dropdown and MultiDropdown (one implementation, two factories)
--------------------------------------------------------------------------------

local Dropdown = setmetatable({}, { __index = Element })
Dropdown.__index = Dropdown
Dropdown.Kind = "Dropdown"

local function copyValues(values)
    local out = {}
    if type(values) == "table" then
        for _, value in ipairs(values) do out[#out + 1] = value end
    end
    return out
end

function Dropdown.new(container, cfg, multi)
    cfg = cfg or {}
    local self = setmetatable(Element.new(multi and "MultiDropdown" or "Dropdown", container, cfg), Dropdown)
    self.Multi = multi and true or false
    self.ListValues = copyValues(cfg.Values)
    self.MaxVisible = math.max(2, tonumber(cfg.MaxVisible) or 6)
    self.Placeholder = cfg.Placeholder or "Select an option"
    self.Searchable = cfg.Searchable == true or (cfg.Searchable ~= false and #self.ListValues > 12)
    self._open = false
    self._query = ""
    self._items = {}
    self._selected = {}
    self.OnOpen = cfg.OnOpen -- optional callback fired when the list opens (useful for refreshing values)

    if self.Multi then
        local defaults = cfg.Default
        if cfg.Value ~= nil then defaults = cfg.Value end
        for _, value in ipairs(defaults or {}) do self._selected[value] = true end
        self.Value = self:_selection()
    else
        local default = cfg.Default
        if cfg.Value ~= nil then default = cfg.Value end
        self.Value = default
    end

    local row = Gui.frame(nil, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
    Gui.list(row, 6)
    Gui.pad(row, 2, 8, 2, 10)
    self:_labels(row)

    -- Header button
    local header = Gui.new("TextButton", {
        Size = UDim2.new(1, 0, 0, CONTROL_H), LayoutOrder = 2, Text = "", AutoButtonColor = false,
        BorderSizePixel = 0, BackgroundColor3 = Theme.get("Surface"),
    })
    Gui.corner(header, 8)
    self._stroke = Gui.stroke(header, 1)
    Gui.pad(header, 12, 0, 8, 0)
    self._header = header
    self._headerText = Gui.label(header, {
        Size = UDim2.new(1, -28, 1, 0), TextSize = 14, Weight = "Regular", TextTruncate = Enum.TextTruncate.AtEnd,
    })
    self._chevron = Icons.draw(header, "chevronDown", 16, {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
    })

    -- Expandable panel
    local panel, panelStroke = self:_buildPanel(row)
    self._panel, self._panelStroke = panel, panelStroke
    Gui.list(panel, 4)
    Gui.pad(panel, 4, 4, 4, 4)

    if self.Searchable then
        local searchWrap = Gui.frame(panel, {
            Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 1, BackgroundColor3 = Theme.get("BackgroundDeep"),
        })
        Gui.corner(searchWrap, 6)
        self._searchIcon = Icons.draw(searchWrap, "search", 14, {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0),
        })
        self._searchBox = Gui.textBox(searchWrap, {
            Size = UDim2.new(1, -32, 1, 0), Position = UDim2.new(0, 28, 0, 0), BackgroundTransparency = 1,
            PlaceholderText = "Search...", PlaceholderColor3 = Theme.get("TextMuted"), TextSize = 13,
        })
        self:_connect(self._searchBox:GetPropertyChangedSignal("Text"), function()
            self._query = Util.lower(self._searchBox.Text)
            self:_rebuild()
        end)
    end

    local scrollWrap = Gui.frame(panel, { Size = UDim2.new(1, 0, 0, 0), LayoutOrder = 2 })
    local scroll = Gui.scroll(scrollWrap, { Size = UDim2.new(1, 0, 1, 0) })
    Gui.pad(scroll, 0, 2, 0, 2)
    Gui.list(scroll, 2)
    self._scroll, self._scrollWrap = scroll, scrollWrap
    self._scrollController = SmoothScroll.attach(self, scroll, scrollWrap)

    self._empty = Gui.label(panel, {
        Size = UDim2.new(1, 0, 0, 24), LayoutOrder = 3, TextSize = 12, Text = "No results",
        TextXAlignment = Enum.TextXAlignment.Center, Visible = false,
    })

    self:mount(row)
    self:_hover(header)
    self:_connect(header.Activated, function()
        if self.Disabled then return end
        self:SetOpen(not self._open)
    end)
    self:_rebuild()
    return self
end

function Dropdown:_selection()
    local out = {}
    for _, value in ipairs(self.ListValues) do
        if self._selected[value] then out[#out + 1] = value end
    end
    return out
end

function Dropdown:_rebuild()
    for _, item in ipairs(self._items) do
        if item.Frame and item.Frame.Parent then item.Frame:Destroy() end
    end
    self._items = {}
    local visible = 0
    for index, value in ipairs(self.ListValues) do
        local text = tostring(value)
        if self._query == "" or string.find(Util.lower(text), self._query, 1, true) then
            visible = visible + 1
            local item = Gui.new("TextButton", {
                Size = UDim2.new(1, 0, 0, ITEM_H), Text = "", AutoButtonColor = false,
                BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = index,
            })
            Gui.corner(item, 6)
            Gui.pad(item, 10, 0, 10, 0)
            local label = Gui.label(item, {
                Size = UDim2.new(1, -24, 1, 0), Text = text, TextSize = 13, Weight = "Regular",
                TextTruncate = Enum.TextTruncate.AtEnd,
            })
            local mark
            if self.Multi then
                local box = Gui.frame(item, {
                    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0, 14, 0, 14),
                })
                Gui.corner(box, 4)
                local boxStroke = Gui.stroke(box, 1)
                local check = Icons.draw(box, "check", 10, {
                    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
                })
                mark = { Box = box, BoxStroke = boxStroke, Check = check }
            else
                mark = { Check = Icons.draw(item, "check", 14, {
                    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
                }) }
            end
            local record = { Frame = item, Label = label, Mark = mark, Value = value, Hovered = false, Selected = false }
            record.Paint = function() self:_paintItem(record) end
            item.Activated:Connect(function() self:_pick(value) end)
            item.MouseEnter:Connect(function()
                record.Hovered = true
                record.Paint()
            end)
            item.MouseLeave:Connect(function()
                record.Hovered = false
                record.Paint()
            end)
            self._items[#self._items + 1] = record
        end
    end

    local rows = math.max(1, math.min(visible, self.MaxVisible))
    local scrollHeight = rows * (ITEM_H + 2) + 2
    self._scrollWrap.Size = UDim2.new(1, 0, 0, scrollHeight)
    self._empty.Visible = visible == 0
    self._panelHeight = 8 + (self.Searchable and 34 or 0) + (visible == 0 and 24 or scrollHeight)
    self:_refreshMarks()
    self:_updateHeader()
    if self._open then
        self:_setPanelOpen(self._panel, true, self._panelHeight)
    end
    if self._scrollController then self._scrollController.Update() end
end

function Dropdown:_paintItem(record)
    local selected = self.Multi and self._selected[record.Value] == true or (not self.Multi and self.Value == record.Value)
    record.Selected = selected
    local accent = Theme.get("Accent")
    if selected then
        record.Frame.BackgroundColor3 = accent
        record.Frame.BackgroundTransparency = record.Hovered and 0.72 or 0.84
    else
        record.Frame.BackgroundColor3 = Theme.get("SurfaceHover")
        record.Frame.BackgroundTransparency = record.Hovered and 0.4 or 1
    end
    record.Label.TextColor3 = Theme.get("Text")
    Theme.applyFont(record.Label, "Regular")
    if self.Multi then
        record.Mark.Box.BackgroundColor3 = accent
        record.Mark.Box.BackgroundTransparency = selected and 0 or 1
        record.Mark.BoxStroke.Color = selected and accent or Theme.get("Border")
        record.Mark.Check.Frame.Visible = selected
        record.Mark.Check.Paint(Theme.get("AccentText"))
    else
        record.Mark.Check.Frame.Visible = selected
        record.Mark.Check.Paint(accent)
    end
end

function Dropdown:_refreshMarks()
    for _, record in ipairs(self._items) do
        self:_paintItem(record)
    end
end

function Dropdown:_updateHeader()
    local text, hasValue
    if self.Multi then
        local count = #self.Value
        hasValue = count > 0
        if count == 0 then
            text = self.Placeholder
        elseif count <= 3 then
            local parts = {}
            for _, value in ipairs(self.Value) do parts[#parts + 1] = tostring(value) end
            text = table.concat(parts, ", ")
        else
            text = count .. " selected"
        end
    else
        hasValue = self.Value ~= nil
        text = hasValue and tostring(self.Value) or self.Placeholder
    end
    self._headerText.Text = text
    self._headerText.TextColor3 = hasValue and Theme.get("Text") or Theme.get("TextMuted")
    Theme.applyFont(self._headerText, "Regular")
end

function Dropdown:_pick(value)
    if self.Multi then
        self._selected[value] = (not self._selected[value]) or nil
        self.Value = self:_selection()
        if self.Flag then Library.Flags[self.Flag] = Util.clone(self.Value) end
        self:_refreshMarks()
        self:_updateHeader()
        Sound.play("Click")
        Util.safeCall(self.Callback, Util.clone(self.Value))
    else
        local changed = self.Value ~= value
        self.Value = value
        if self.Flag then Library.Flags[self.Flag] = value end
        self:_refreshMarks()
        self:_updateHeader()
        Sound.play("Click")
        self:SetOpen(false)
        if changed then Util.safeCall(self.Callback, value) end
    end
end

function Dropdown:SetOpen(open)
    open = open and true or false
    if open == self._open or self._destroyed then return end
    self._open = open
    if open then
        Sound.play("Click")
        if type(self.OnOpen) == "function" then
            local ok, err = pcall(self.OnOpen)
            if not ok then warn(PREFIX .. "OnOpen error: " .. tostring(err)) end
        end
    end
    self:_setPanelOpen(self._panel, open, self._panelHeight or 0)
    Anim.play(self._chevron.Frame, 0.22, { Rotation = open and 180 or 0 })
    self:paint()
    if open and self._searchBox and not Compat.Touch then
        local box = self._searchBox
        task.defer(function()
            if not self._destroyed and self._open then box:CaptureFocus() end
        end)
    end
end

function Dropdown:IsOpen()
    return self._open
end

function Dropdown:paint()
    self._header.BackgroundColor3 = self._hovered and Theme.get("SurfaceHover") or Theme.get("Surface")
    self._header.BackgroundTransparency = self.Disabled and 0.4 or 0
    self._stroke.Color = self._open and Theme.get("Accent") or Theme.get("Border")
    self._panel.BackgroundColor3 = Theme.get("Surface")
    self._panelStroke.Color = Theme.get("Border")
    self._chevron.Paint(Theme.get("TextSecondary"))
    if self._searchIcon then self._searchIcon.Paint(Theme.get("TextMuted")) end
    if self._searchBox then
        self._searchBox.TextColor3 = Theme.get("Text")
        self._searchBox.PlaceholderColor3 = Theme.get("TextMuted")
        Theme.applyFont(self._searchBox, "Regular")
    end
    if self._empty then
        self._empty.TextColor3 = Theme.get("TextMuted")
        Theme.applyFont(self._empty, "Regular")
    end
    self:_refreshMarks()
    self:_updateHeader()
    self:_paintLabels()
end

function Dropdown:SetValue(value, fire)
    if self.Multi then
        self._selected = {}
        if type(value) == "table" then
            for _, item in ipairs(value) do self._selected[item] = true end
        end
        self.Value = self:_selection()
        if self.Flag then Library.Flags[self.Flag] = Util.clone(self.Value) end
        self:_refreshMarks()
        self:_updateHeader()
        if fire ~= false then Util.safeCall(self.Callback, Util.clone(self.Value)) end
    else
        self.Value = value
        if self.Flag then Library.Flags[self.Flag] = value end
        self:_refreshMarks()
        self:_updateHeader()
        if fire ~= false then Util.safeCall(self.Callback, value) end
    end
end

function Dropdown:SetValues(values)
    self.ListValues = copyValues(values)
    if self.Multi then
        self.Value = self:_selection()
    elseif self.Value ~= nil then
        local found = false
        for _, item in ipairs(self.ListValues) do
            if item == self.Value then found = true end
        end
        if not found then self.Value = nil end
    end
    if self.Flag then Library.Flags[self.Flag] = self.Multi and Util.clone(self.Value) or self.Value end
    self:_rebuild()
end

-- Panels stay open until closed explicitly or by clicking elsewhere.
function Dropdown:_contains(position)
    for _, object in ipairs({ self._panel, self._header }) do
        local origin, size = object.AbsolutePosition, object.AbsoluteSize
        if position.X >= origin.X and position.X <= origin.X + size.X
            and position.Y >= origin.Y and position.Y <= origin.Y + size.Y then
            return true
        end
    end
    return false
end

local MultiDropdown = setmetatable({}, { __index = Dropdown })
MultiDropdown.__index = MultiDropdown
MultiDropdown.Kind = "MultiDropdown"

--------------------------------------------------------------------------------
-- ColorPicker
--------------------------------------------------------------------------------

local ColorPicker = setmetatable({}, { __index = Element })
ColorPicker.__index = ColorPicker
ColorPicker.Kind = "ColorPicker"

local function hsvState(color)
    local h, s, v = color:ToHSV()
    return h, s, v
end

local function keypoint(time, color)
    return ColorSequenceKeypoint.new(time, color)
end

function ColorPicker.new(container, cfg)
    cfg = cfg or {}
    local self = setmetatable(Element.new("ColorPicker", container, cfg), ColorPicker)
    self.HasAlpha = cfg.Alpha == true
    local initial = cfg.Default
    if cfg.Value ~= nil then initial = cfg.Value end
    if not Util.isColor(initial) then initial = Color3.fromRGB(255, 255, 255) end
    self.Value = initial
    self.AlphaValue = tonumber(cfg.DefaultAlpha) or 1
    self._h, self._s, self._v = hsvState(initial)
    self._open = false

    local swatchWidth = 100
    local row = Gui.frame(nil, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
    Gui.list(row, 6)
    Gui.pad(row, 10, 8, 10, 8)
    Gui.corner(row, 8)
    local head = Gui.frame(row, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
    local control = self:_control(head, swatchWidth, CHIP_H, 0)
    self:_labels(head, 1, -(swatchWidth + 10))

    local swatch = Gui.new("TextButton", {
        Size = UDim2.new(1, 0, 1, 0), Text = "", AutoButtonColor = false, BorderSizePixel = 0,
        BackgroundColor3 = initial,
    }, control)
    Gui.corner(swatch, 6)
    self._swatchStroke = Gui.stroke(swatch, 1)
    self._swatchLabel = Gui.label(swatch, {
        Size = UDim2.new(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Center, TextSize = 12, Weight = "Medium",
    })
    self._swatch = swatch

    local panel, panelStroke = self:_buildPanel(row)
    self._panel, self._panelStroke = panel, panelStroke
    Gui.list(panel, 8)
    Gui.pad(panel, 10, 10, 10, 10)

    -- Saturation / value square
    local svHeight = Compat.Touch and 150 or 130
    local sv = Gui.frame(panel, { Size = UDim2.new(1, 0, 0, svHeight), Active = true, ClipsDescendants = true })
    Gui.corner(sv, 8)
    local svBase = Gui.frame(sv, { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromHSV(self._h, 1, 1) })
    Gui.corner(svBase, 8)
    local whiteOverlay = Gui.frame(sv, { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1) })
    Gui.corner(whiteOverlay, 8)
    Gui.gradient(whiteOverlay, ColorSequence.new(Color3.new(1, 1, 1), Color3.new(1, 1, 1)), NumberSequence.new(0, 1), 0)
    local blackOverlay = Gui.frame(sv, { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0) })
    Gui.corner(blackOverlay, 8)
    Gui.gradient(blackOverlay, ColorSequence.new(Color3.new(0, 0, 0), Color3.new(0, 0, 0)), NumberSequence.new(1, 0), 90)
    local svDot = Gui.frame(sv, {
        AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 14, 0, 14), BackgroundColor3 = initial,
    })
    Gui.corner(svDot, UDim.new(0.5, 0))
    local svDotStroke = Gui.stroke(svDot, 2, Color3.new(1, 1, 1), 0)
    self._sv, self._svBase, self._svDot = sv, svBase, svDot

    -- Hue bar
    local barHeight = 14
    local hue = Gui.frame(panel, { Size = UDim2.new(1, 0, 0, barHeight), Active = true })
    Gui.corner(hue, barHeight / 2)
    Gui.gradient(hue, ColorSequence.new({
        keypoint(0, Color3.fromRGB(255, 0, 0)), keypoint(0.17, Color3.fromRGB(255, 255, 0)),
        keypoint(0.33, Color3.fromRGB(0, 255, 0)), keypoint(0.5, Color3.fromRGB(0, 255, 255)),
        keypoint(0.67, Color3.fromRGB(0, 0, 255)), keypoint(0.83, Color3.fromRGB(255, 0, 255)),
        keypoint(1, Color3.fromRGB(255, 0, 0)),
    }), NumberSequence.new(0, 0), 0)
    local hueKnob = Gui.frame(hue, {
        AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, barHeight + 6, 0, barHeight + 6),
        BackgroundColor3 = Color3.fromHSV(self._h, 1, 1),
    })
    Gui.corner(hueKnob, UDim.new(0.5, 0))
    local hueKnobStroke = Gui.stroke(hueKnob, 2, Color3.new(1, 1, 1), 0)
    self._hue, self._hueKnob = hue, hueKnob
    self._hueKnobStroke = hueKnobStroke

    -- Alpha bar (optional)
    local panelHeight = 20 + svHeight + 8 + barHeight + 8 + 28
    if self.HasAlpha then
        local alpha = Gui.frame(panel, { Size = UDim2.new(1, 0, 0, barHeight), Active = true, BackgroundColor3 = Theme.get("SurfaceActive") })
        Gui.corner(alpha, barHeight / 2)
        local alphaFill = Gui.frame(alpha, { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = initial })
        Gui.corner(alphaFill, barHeight / 2)
        local alphaGradient = Gui.gradient(alphaFill, ColorSequence.new(initial, initial), NumberSequence.new(1, 0), 0)
        local alphaKnob = Gui.frame(alpha, {
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, barHeight + 6, 0, barHeight + 6),
            BackgroundColor3 = Color3.new(1, 1, 1),
        })
        Gui.corner(alphaKnob, UDim.new(0.5, 0))
        local alphaKnobStroke = Gui.stroke(alphaKnob, 2, Theme.get("TextSecondary"), 0)
        self._alpha, self._alphaKnob, self._alphaGradient = alpha, alphaKnob, alphaGradient
        self._alphaKnobStroke = alphaKnobStroke
        panelHeight = panelHeight + barHeight + 8
    end

    -- Hex / RGBA inputs
    local inputs = Gui.frame(panel, { Size = UDim2.new(1, 0, 0, 28) })
    Gui.list(inputs, 6, Enum.FillDirection.Horizontal)
    self._hexBox = self:_smallInput(inputs, 86, "HEX")
    self._rBox = self:_smallInput(inputs, 48, "R")
    self._gBox = self:_smallInput(inputs, 48, "G")
    self._bBox = self:_smallInput(inputs, 48, "B")
    if self.HasAlpha then self._aBox = self:_smallInput(inputs, 48, "A") end
    self._panelHeight = panelHeight
    self._svDotStroke = svDotStroke

    self:mount(row)
    self:_hover(row)
    self:_connect(swatch.Activated, function()
        if self.Disabled then return end
        self:SetOpen(not self._open)
    end)
    local function bindDrag(object, handler)
        self:_connect(object.InputBegan, function(input)
            if self.Disabled or not Util.isPress(input) then return end
            handler(Util.inputPosition(input))
            Util.beginDrag(self, input, handler)
        end)
    end
    bindDrag(sv, function(position) self:_svFrom(position) end)
    bindDrag(hue, function(position) self:_hueFrom(position) end)
    if self._alpha then
        bindDrag(self._alpha, function(position) self:_alphaFrom(position) end)
    end
    self:_refreshIndicators()
    self:_refreshInputs()
    return self
end

function ColorPicker:_ratio(position, object, axis)
    local origin, size = object.AbsolutePosition, object.AbsoluteSize
    local span = axis == "x" and size.X or size.Y
    if span <= 0 then return nil end
    local delta = axis == "x" and (position.X - origin.X) or (position.Y - origin.Y)
    return Util.clamp(delta / span, 0, 1)
end

function ColorPicker:_svFrom(position)
    local s, v = self:_ratio(position, self._sv, "x"), self:_ratio(position, self._sv, "y")
    if not s or not v then return end
    self._s, self._v = s, 1 - v
    self:_commit(true)
end

function ColorPicker:_hueFrom(position)
    local h = self:_ratio(position, self._hue, "x")
    if not h then return end
    self._h = h
    self:_commit(true)
end

function ColorPicker:_alphaFrom(position)
    local a = self:_ratio(position, self._alpha, "x")
    if not a then return end
    self.AlphaValue = a
    self:_commit(true)
end

function ColorPicker:_commit(fire)
    self.Value = Color3.fromHSV(self._h, self._s, self._v)
    if self.Flag then Library.Flags[self.Flag] = self.Value end
    self:_refreshIndicators()
    if fire then
        local now = os.clock()
        if now - (self._lastTick or 0) > 0.06 then
            self._lastTick = now
            Sound.play("Slider")
        end
        Util.safeCall(self.Callback, self.Value, self.AlphaValue)
    end
end

function ColorPicker:_refreshIndicators()
    local color = self.Value
    self._svBase.BackgroundColor3 = Color3.fromHSV(self._h, 1, 1)
    self._svDot.Position = UDim2.new(self._s, 0, 1 - self._v, 0)
    self._svDot.BackgroundColor3 = color
    self._hueKnob.Position = UDim2.new(self._h, 0, 0.5, 0)
    self._hueKnob.BackgroundColor3 = Color3.fromHSV(self._h, 1, 1)
    self._swatch.BackgroundColor3 = color
    self._swatch.BackgroundTransparency = (1 - self.AlphaValue) * 0.85
    self._swatchLabel.Text = Util.colorToHex(color)
    if self._alphaKnob then
        self._alphaKnob.Position = UDim2.new(self.AlphaValue, 0, 0.5, 0)
        self._alphaGradient.Color = ColorSequence.new(color, color)
    end
end

function ColorPicker:_refreshInputs()
    self._hexBox.Text = Util.colorToHex(self.Value)
    self._rBox.Text = tostring(math.floor(self.Value.R * 255 + 0.5))
    self._gBox.Text = tostring(math.floor(self.Value.G * 255 + 0.5))
    self._bBox.Text = tostring(math.floor(self.Value.B * 255 + 0.5))
    if self._aBox then
        self._aBox.Text = tostring(math.floor(self.AlphaValue * 100 + 0.5))
    end
end

function ColorPicker:_smallInput(parent, width, placeholder)
    local box = Gui.frame(parent, { Size = UDim2.new(0, width, 0, 28), BackgroundColor3 = Theme.get("BackgroundDeep") })
    Gui.corner(box, 6)
    Gui.pad(box, 8, 0, 8, 0)
    local input = Gui.textBox(box, {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, PlaceholderText = placeholder,
        PlaceholderColor3 = Theme.get("TextMuted"), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center,
    })
    self:_connect(input.FocusLost, function()
        local text = input.Text
        local number = tonumber(text)
        if number or placeholder == "HEX" then
            self:_applyInput(placeholder, number, text)
        end
        self:_refreshInputs()
    end)
    return input
end

function ColorPicker:_applyInput(which, number, text)
    if which == "HEX" then
        local color = Util.hexToColor(text)
        if color then self._h, self._s, self._v = hsvState(color) end
    elseif which == "A" then
        self.AlphaValue = Util.clamp(number, 0, 100) / 100
    else
        local channel = Util.clamp(number, 0, 255) / 255
        local r, g, b = self.Value.R, self.Value.G, self.Value.B
        if which == "R" then r = channel elseif which == "G" then g = channel else b = channel end
        self._h, self._s, self._v = hsvState(Color3.new(r, g, b))
    end
    self:_commit(true)
end

function ColorPicker:SetOpen(open)
    open = open and true or false
    if open == self._open or self._destroyed then return end
    self._open = open
    if open then Sound.play("Click") end
    self:_setPanelOpen(self._panel, open, self._panelHeight)
    self:paint()
end

function ColorPicker:_contains(position)
    local origin, size = self._panel.AbsolutePosition, self._panel.AbsoluteSize
    return position.X >= origin.X and position.X <= origin.X + size.X
        and position.Y >= origin.Y and position.Y <= origin.Y + size.Y
end

function ColorPicker:paint()
    self:_paintRowHover()
    local color = self.Value
    self._swatchStroke.Color = self._open and Theme.get("Accent") or Theme.get("Border")
    self._swatch.BackgroundColor3 = color
    self._swatchLabel.TextColor3 = Util.contrastText(color)
    Theme.applyFont(self._swatchLabel, "Medium")
    self._panel.BackgroundColor3 = Theme.get("Surface")
    self._panelStroke.Color = Theme.get("Border")
    self._svDotStroke.Color = Color3.new(1, 1, 1)
    self._hueKnobStroke.Color = Color3.new(1, 1, 1)
    if self._alphaKnobStroke then self._alphaKnobStroke.Color = Theme.get("TextSecondary") end
    for _, input in ipairs({ self._hexBox, self._rBox, self._gBox, self._bBox, self._aBox }) do
        if input then
            input.TextColor3 = Theme.get("Text")
            input.PlaceholderColor3 = Theme.get("TextMuted")
            Theme.applyFont(input, "Regular")
        end
    end
    self:_paintLabels()
end

function ColorPicker:SetValue(color, fire, alpha)
    if not Util.isColor(color) then return end
    self.Value = color
    self._h, self._s, self._v = hsvState(color)
    if tonumber(alpha) then self.AlphaValue = Util.clamp(tonumber(alpha), 0, 1) end
    if self.Flag then Library.Flags[self.Flag] = color end
    self:_refreshIndicators()
    self:_refreshInputs()
    self:paint()
    if fire ~= false then Util.safeCall(self.Callback, color, self.AlphaValue) end
end

function ColorPicker:SetAlpha(alpha, fire)
    local value = tonumber(alpha)
    if not value then return end
    self.AlphaValue = Util.clamp(value, 0, 1)
    self:_refreshIndicators()
    self:_refreshInputs()
    if fire ~= false then Util.safeCall(self.Callback, self.Value, self.AlphaValue) end
end

function ColorPicker:GetSerializedValue()
    return {
        math.floor(self.Value.R * 255 + 0.5), math.floor(self.Value.G * 255 + 0.5),
        math.floor(self.Value.B * 255 + 0.5), Util.round(self.AlphaValue, 0.01),
    }
end

function ColorPicker:SetSerializedValue(value)
    if type(value) ~= "table" or not (value[1] and value[2] and value[3]) then return false end
    local alpha = tonumber(value[4]) or 1
    self:SetValue(Color3.fromRGB(value[1], value[2], value[3]), false, alpha)
    return true
end

--------------------------------------------------------------------------------
-- Label
--------------------------------------------------------------------------------

local Label = setmetatable({}, { __index = Element })
Label.__index = Label
Label.Kind = "Label"

function Label.new(container, cfg)
    cfg = cfg or {}
    local self = setmetatable(Element.new("Label", container, cfg), Label)
    self.Style = cfg.Style or "Default"
    local text = cfg.Text or cfg.Content or self.Title
    if self.Title == "" then self.Title = text end
    local frame = Gui.frame(nil, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
    Gui.pad(frame, 4, 6, 4, 6)
    self._text = Gui.label(frame, {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = text, TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextXAlignment = cfg.Align == "Center" and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
    })
    self:mount(frame)
    return self
end

function Label:paint()
    local size, color, weight = 14, Theme.get("Text"), "Regular"
    local style = self.Style
    if style == "Subtle" then
        size, color = 12, Theme.get("TextSecondary")
    elseif style == "Title" then
        size, weight = 15, "Bold"
    elseif style == "Heading" then
        size, weight = 18, "Bold"
    elseif style == "Accent" then
        color, weight = Theme.get("Accent"), "Medium"
    elseif style == "Muted" then
        size, color = 13, Theme.get("TextMuted")
    end
    self._text.TextSize = size
    self._text.TextColor3 = color
    Theme.applyFont(self._text, weight)
end

function Label:SetText(text)
    self._text.Text = text or ""
    self.Title = text or ""
    self._searchText = nil
end

--------------------------------------------------------------------------------
-- Paragraph
--------------------------------------------------------------------------------

local Paragraph = setmetatable({}, { __index = Element })
Paragraph.__index = Paragraph
Paragraph.Kind = "Paragraph"

function Paragraph.new(container, cfg)
    cfg = cfg or {}
    local self = setmetatable(Element.new("Paragraph", container, cfg), Paragraph)
    self.Text = cfg.Text or cfg.Content or ""
    local frame = Gui.frame(nil, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
    Gui.list(frame, 4)
    Gui.pad(frame, 2, 8, 2, 8)
    self._title = Gui.label(frame, { Size = UDim2.new(1, 0, 0, 18), Text = self.Title, TextSize = 14, Weight = "Bold" })
    self._title.Visible = self.Title ~= ""
    self._text = Gui.label(frame, {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = self.Text, TextSize = 13,
        Weight = "Regular", TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
    })
    self:mount(frame)
    return self
end

function Paragraph:paint()
    if self.Title ~= "" then
        self._title.TextColor3 = Theme.get("Text")
        Theme.applyFont(self._title, "Bold")
    end
    self._text.TextColor3 = Theme.get("TextSecondary")
    Theme.applyFont(self._text, "Regular")
end

function Paragraph:SetText(text)
    self.Text = text or ""
    self._text.Text = self.Text
    self._searchText = nil
end

--------------------------------------------------------------------------------
-- Divider
--------------------------------------------------------------------------------

local Divider = setmetatable({}, { __index = Element })
Divider.__index = Divider
Divider.Kind = "Divider"

function Divider.new(container, cfg)
    cfg = cfg or {}
    local self = setmetatable(Element.new("Divider", container, cfg), Divider)
    self.Title = cfg.Text or cfg.Title or ""
    local withLabel = self.Title ~= ""
    local frame = Gui.frame(nil, { Size = UDim2.new(1, 0, 0, withLabel and 22 or 9) })
    Gui.pad(frame, 0, 4, 0, 4)
    local function line()
        return Gui.frame(frame, { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Theme.get("Border") })
    end
    if withLabel then
        Gui.list(frame, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
        self._lines = { line(), nil }
        self._label = Gui.label(frame, {
            Size = UDim2.new(0, 0, 0, 14), AutomaticSize = Enum.AutomaticSize.X, Text = self.Title,
            TextSize = 11, Weight = "Medium", TextXAlignment = Enum.TextXAlignment.Center,
        })
        self._lines[2] = line()
    else
        self._lines = { Gui.frame(frame, {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Theme.get("Border"),
        }) }
    end
    self:mount(frame)
    return self
end

function Divider:paint()
    local border = Theme.get("Border")
    for _, line in ipairs(self._lines) do
        line.BackgroundColor3 = border
    end
    if self._label then
        self._label.TextColor3 = Theme.get("TextMuted")
        Theme.applyFont(self._label, "Medium")
    end
end

------------------------------------------------------------------------------
--------------------------------------------------------------------------------
-- Container: holds elements (pages, sub-tab pages and section bodies)
--------------------------------------------------------------------------------

Container = {}
Container.__index = Container

-- opts.Scroll: the container is a scrollable page with its own scrollbar.
function Container.new(window, parent, opts)
    opts = opts or {}
    local self = setmetatable({}, Container)
    self.Class = "Container"
    self.Window = window
    self.Elements = {}
    self._conns = {}
    self._destroyed = false
    if opts.Scroll then
        local wrap = Gui.frame(parent, { Size = UDim2.new(1, 0, 1, 0) })
        local scroll = Gui.scroll(wrap, { Size = UDim2.new(1, 0, 1, 0) })
        Gui.pad(scroll, 16, 12, 16, 16)
        Gui.list(scroll, 8)
        local empty = Gui.label(wrap, {
            Size = UDim2.new(1, -32, 0, 40), Position = UDim2.new(0, 16, 0, 24), TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Center, Visible = false,
        })
        self.Wrap, self.Holder, self.Scroll, self._empty = wrap, scroll, scroll, empty
        self.ScrollController = SmoothScroll.attach(self, scroll, wrap)
    else
        local holder = Gui.frame(parent, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
        Gui.list(holder, 4)
        self.Holder = holder
    end
    return self
end

function Container:_connect(signal, callback)
    local connection = signal:Connect(callback)
    local conns = self._conns
    conns[#conns + 1] = connection
    return connection
end

function Container:mountElement(element, frame)
    self.Elements[#self.Elements + 1] = element
    frame.LayoutOrder = #self.Elements
    frame.Parent = self.Holder
end

function Container:unmountElement(element)
    local index = table.find and table.find(self.Elements, element) or nil
    if not index then
        for i, candidate in ipairs(self.Elements) do
            if candidate == element then index = i break end
        end
    end
    if index then table.remove(self.Elements, index) end
    for i, child in ipairs(self.Elements) do
        if child.Frame then child.Frame.LayoutOrder = i end
    end
end

-- Filters the elements by query ("" shows everything). Returns the number of visible elements.
function Container:applySearch(query)
    local visible = 0
    for _, element in ipairs(self.Elements) do
        element:applySearch(query)
        if element.Frame and element.Frame.Visible then visible = visible + 1 end
    end
    self:SetEmptyText(query, visible)
    return visible
end

function Container:SetEmptyText(query, visible)
    if not self._empty then return end
    local hasQuery = query ~= nil and query ~= ""
    self._empty.Visible = hasQuery and visible == 0
    if hasQuery then
        self._empty.Text = ('No results for "%s"'):format(query)
        self._empty.TextColor3 = Theme.get("TextMuted")
    end
end

function Container:Destroy()
    if self._destroyed then return end
    self._destroyed = true
    local list = {}
    for index, element in ipairs(self.Elements) do list[index] = element end
    self.Elements = {}
    for _, element in ipairs(list) do
        pcall(function() element:Destroy() end)
    end
    for _, connection in ipairs(self._conns) do
        pcall(function() connection:Disconnect() end)
    end
    self._conns = {}
    if self.ScrollController then
        Theme.remove(self.ScrollController.PaintHandle)
    end
end

--------------------------------------------------------------------------------
-- Section: a card that is both an element (in its parent container) and a container
--------------------------------------------------------------------------------

Section = setmetatable({}, { __index = Element })
Section.__index = function(_, key)
    return Section[key] or Container[key] or Element[key]
end
Section.Kind = "Section"

function Section.new(container, cfg)
    cfg = cfg or {}
    local self = setmetatable(Element.new("Section", container, cfg), Section)
    self.Class = "Section"
    self.Elements = {}

    local frame = Gui.frame(nil, {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Theme.get("Surface"),
    })
    Gui.corner(frame, 10)
    self._stroke = Gui.stroke(frame, 1)
    Gui.pad(frame, 12, 10, 12, 10)
    Gui.list(frame, 6)
    self._header = Gui.label(frame, { Size = UDim2.new(1, 0, 0, 18), Text = self.Title, TextSize = 13, Weight = "Bold" })
    self._header.Visible = self.Title ~= ""
    self._headerDesc = Gui.label(frame, {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = self.Description or "",
        TextSize = 12, Weight = "Regular", TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
    })
    self._headerDesc.Visible = (self.Description or "") ~= ""
    local holder = Gui.frame(frame, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
    Gui.list(holder, 4)
    self.Holder = holder

    self:mount(frame)
    return self
end

function Section:paint()
    self.Frame.BackgroundColor3 = Theme.get("Surface")
    self._stroke.Color = Theme.get("Border")
    if self.Title ~= "" then
        self._header.TextColor3 = Theme.get("Text")
        Theme.applyFont(self._header, "Bold")
    end
    if self._headerDesc.Visible then
        self._headerDesc.TextColor3 = Theme.get("TextSecondary")
        Theme.applyFont(self._headerDesc, "Regular")
    end
end

-- A section is shown when its own title matches (all children shown) or when
-- at least one child matches (only matching children shown).
function Section:applySearch(query)
    if not self.Frame then return end
    if query == nil or query == "" then
        for _, element in ipairs(self.Elements) do element:applySearch(query) end
        self.Frame.Visible = not self._hidden
        return
    end
    local own = self:matches(query)
    local childMatches = 0
    for _, element in ipairs(self.Elements) do
        if own then
            element:applySearch(nil) -- the section itself matched: show every child
        else
            element:applySearch(query)
        end
        if element.Frame and element.Frame.Visible then childMatches = childMatches + 1 end
    end
    self.Frame.Visible = (own or childMatches > 0) and not self._hidden
end

function Section:Destroy()
    if self._destroyed then return end
    local list = {}
    for index, element in ipairs(self.Elements) do list[index] = element end
    self.Elements = {}
    for _, element in ipairs(list) do
        pcall(function() element:Destroy() end)
    end
    Element.Destroy(self)
end

function Section:SetTitle(text)
    Element.SetTitle(self, text)
    self._header.Text = text or ""
    self._header.Visible = (text or "") ~= ""
end

function Section:SetDescription(text)
    Element.SetDescription(self, text)
    self._headerDesc.Text = text or ""
    self._headerDesc.Visible = (text or "") ~= ""
end

--------------------------------------------------------------------------------
-- SubTab: a chip inside a tab plus its own page container
--------------------------------------------------------------------------------

SubTab = setmetatable({}, { __index = Container })
SubTab.__index = SubTab
SubTab.Kind = "SubTab"

function SubTab.new(tab, cfg)
    cfg = cfg or {}
    local self = setmetatable(Container.new(tab.Window, tab.SubPages, { Scroll = true }), SubTab)
    self.Class = "SubTab"
    self.Tab = tab
    self.Cfg = cfg
    self.Name = cfg.Name or cfg.Title or "SubTab"
    self.Internal = cfg.Internal == true
    self._matchCount = 0

    local chip = Gui.new("TextButton", {
        Size = UDim2.new(0, 0, 0, 30), AutomaticSize = Enum.AutomaticSize.X, Text = "",
        AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0,
        BackgroundColor3 = Theme.get("Surface"), LayoutOrder = #tab.SubTabs + 1,
    }, tab.SubScroll)
    Gui.corner(chip, 8)
    self._chipStroke = Gui.stroke(chip, 1, Theme.get("Border"), 1)
    Gui.pad(chip, 12, 0, 12, 0)
    self._chipLabel = Gui.label(chip, {
        Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, Text = self.Name,
        TextSize = 13, Weight = "Medium",
    })
    self._chip = chip
    self.Wrap.Visible = false

    self:_connect(chip.Activated, function()
        self.Tab.Window:SelectTab(self.Tab, self)
    end)
    self:_connect(chip.MouseEnter, function()
        self._hovered = true
        self:paint()
    end)
    self:_connect(chip.MouseLeave, function()
        self._hovered = false
        self:paint()
    end)
    self._paintHandle = Theme.add(function()
        if not self._destroyed then self:paint() end
    end)

    tab.SubTabs[#tab.SubTabs + 1] = self
    tab:_onSubTabAdded(self)
    return self
end

function SubTab:paint()
    local selected = self.Tab.ActiveSubTab == self and self.Tab.Window.ActiveTab == self.Tab
    local accent = Theme.get("Accent")
    self._chip.BackgroundColor3 = selected and accent or Theme.get("Surface")
    self._chip.BackgroundTransparency = selected and 0 or (self._hovered and 0.4 or 0.7)
    self._chipStroke.Transparency = selected and 1 or 0
    self._chipStroke.Color = Theme.get("Border")
    self._chipLabel.TextColor3 = selected and Theme.get("AccentText")
        or ((self.Tab.Window:_query() ~= "" and self._matchCount == 0) and Theme.get("TextMuted") or Theme.get("Text"))
    Theme.applyFont(self._chipLabel, "Medium")
end

function SubTab:Select()
    self.Tab.Window:SelectTab(self.Tab, self)
end

function SubTab:Destroy()
    if self._destroyed then return end
    Theme.remove(self._paintHandle)
    local index = table.find(self.Tab.SubTabs, self)
    if index then table.remove(self.Tab.SubTabs, index) end
    if self.Tab.ActiveSubTab == self then
        self.Tab.ActiveSubTab = self.Tab.SubTabs[1]
    end
    self._chip:Destroy()
    Container.Destroy(self)
    self.Tab:_onSubTabRemoved()
end

--------------------------------------------------------------------------------
-- Tab: a sidebar entry plus a page (with optional sub-tabs)
--------------------------------------------------------------------------------

Tab = {}
Tab.__index = Tab
Tab.Kind = "Tab"

local function firstLetter(text)
    local letter = string.sub(tostring(text or "?"), 1, 1)
    return string.upper(letter)
end

function Tab.new(window, cfg)
    cfg = cfg or {}
    local self = setmetatable({}, Tab)
    self.Class = "Tab"
    self.Window = window
    self.Cfg = cfg
    self.Name = cfg.Name or cfg.Title or "Tab"
    self.Icon = cfg.Icon
    self.IconName = cfg.IconName
    self.Internal = cfg.Internal == true
    self.Bottom = cfg.Bottom == true
    self.SubTabs = {}
    self._conns = {}
    self._destroyed = false
    self._matchCount = 0

    local page = Gui.frame(window.Pages, { Size = UDim2.new(1, 0, 1, 0), Visible = false })
    self.Page = page
    self._pageScale = Gui.scale(page, 1)
    self.SubBar = Gui.frame(page, { Size = UDim2.new(1, 0, 0, 44), Visible = false })
    Gui.pad(self.SubBar, 16, 0, 16, 0)
    self.SubScroll = Gui.scroll(self.SubBar, {
        Size = UDim2.new(1, 0, 1, 0), ScrollingDirection = Enum.ScrollingDirection.X,
        AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollBarThickness = 0,
    })
    Gui.list(self.SubScroll, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
    self.SubPages = Gui.frame(page, {
        Position = UDim2.new(0, 0, 0, 44), Size = UDim2.new(1, 0, 1, -44), Visible = false,
    })
    self.Main = Container.new(window, page, { Scroll = true })
    self:_buildItem()
    return self
end

function Tab:_connect(signal, callback)
    local connection = signal:Connect(callback)
    local conns = self._conns
    conns[#conns + 1] = connection
    return connection
end

function Tab:_buildItem()
    local item = Gui.new("TextButton", {
        Size = UDim2.new(1, 0, 0, 40), Text = "", AutoButtonColor = false,
        BackgroundTransparency = 1, BorderSizePixel = 0, BackgroundColor3 = Theme.get("Surface"),
    })
    Gui.corner(item, 8)
    self._item = item
    self._itemStroke = Gui.stroke(item, 1, Theme.get("Border"), 1)
    self._indicator = Gui.frame(item, {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.new(0, 3, 0, 0), BackgroundColor3 = Theme.get("Accent"),
    })
    Gui.corner(self._indicator, 2)

    local tile = Gui.frame(item, {
        Position = UDim2.new(0, 8, 0, 8), Size = UDim2.new(0, 24, 0, 24),
        BackgroundColor3 = Theme.get("Accent"), BackgroundTransparency = 0.86,
    })
    Gui.corner(tile, 6)
    self._tile = tile
    if self.Icon then
        self._tileImage = Gui.iconImage(tile, self.Icon, 16, {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
        })
    elseif self.IconName then
        self._tileIcon = Icons.draw(tile, self.IconName, 14, {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
        })
    else
        self._tileLetter = Gui.label(tile, {
            Size = UDim2.new(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Center,
            TextSize = 13, Weight = "Bold", Text = firstLetter(self.Name),
        })
    end
    self._label = Gui.label(item, {
        Position = UDim2.new(0, 44, 0, 0), Size = UDim2.new(1, -52, 1, 0), Text = self.Name,
        TextSize = 14, Weight = "Medium", TextTruncate = Enum.TextTruncate.AtEnd,
    })
    self._count = Gui.label(item, {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.new(0, 40, 0, 16),
        TextXAlignment = Enum.TextXAlignment.Right, TextSize = 12, Weight = "Bold", Visible = false,
    })

    self:_connect(item.Activated, function()
        self.Window:SelectTab(self)
    end)
    self:_connect(item.MouseEnter, function()
        self._hovered = true
        self:paint()
    end)
    self:_connect(item.MouseLeave, function()
        self._hovered = false
        self:paint()
    end)
    self._paintHandle = Theme.add(function()
        if not self._destroyed then self:paint() end
    end)
end

function Tab:paint()
    local selected = self.Window.ActiveTab == self
    local accent = Theme.get("Accent")
    local query = self.Window:_query()
    local searching = query ~= ""
    local dimmed = searching and self._matchCount == 0

    if selected then
        self._item.BackgroundColor3 = Theme.get("Surface")
        self._item.BackgroundTransparency = 0
        self._itemStroke.Transparency = 0.35
    else
        self._item.BackgroundColor3 = Theme.get("Surface")
        self._item.BackgroundTransparency = self._hovered and 0.6 or 1
        self._itemStroke.Transparency = 1
    end
    self._indicator.Size = UDim2.new(0, 3, 0, selected and 18 or 0)
    self._indicator.BackgroundColor3 = accent

    self._tile.BackgroundColor3 = accent
    self._tile.BackgroundTransparency = selected and 0 or 0.86
    local tileColor = selected and Theme.get("AccentText") or accent
    if self._tileLetter then
        self._tileLetter.TextColor3 = tileColor
        Theme.applyFont(self._tileLetter, "Bold")
    elseif self._tileImage and self._tileImage.Parent then
        self._tileImage.ImageColor3 = tileColor
    elseif self._tileIcon then
        self._tileIcon.Paint(tileColor)
    end

    self._label.TextColor3 = dimmed and Theme.get("TextMuted") or (selected and Theme.get("Text") or Theme.get("TextSecondary"))
    self._label.TextTransparency = dimmed and 0.25 or 0
    Theme.applyFont(self._label, "Medium")

    local showCount = searching and not self.Window._compact and self._matchCount > 0
    self._count.Visible = showCount
    if showCount then
        self._count.Text = tostring(self._matchCount)
        self._count.TextColor3 = accent
        Theme.applyFont(self._count, "Bold")
    end
end

function Tab:_setCompact(compact)
    self._label.Visible = not compact
    self._tile.Position = UDim2.new(compact and 0.5 or 0, compact and -12 or 8, 0, 8)
    self._count.Visible = false
    self:paint()
end

function Tab:_onSubTabAdded(subTab)
    if #self.SubTabs == 1 then
        self.ActiveSubTab = subTab
        self.SubBar.Visible = true
        self.SubPages.Visible = true
        self.Main.Wrap.Visible = false
    end
    subTab.Wrap.Visible = (subTab == self.ActiveSubTab)
    self:paint()
end

function Tab:_onSubTabRemoved()
    if #self.SubTabs == 0 then
        self.ActiveSubTab = nil
        self.SubBar.Visible = false
        self.SubPages.Visible = false
        self.Main.Wrap.Visible = true
    else
        for _, subTab in ipairs(self.SubTabs) do
            subTab.Wrap.Visible = (subTab == self.ActiveSubTab)
        end
        if self.Window.ActiveTab == self and self.ActiveSubTab then
            self.ActiveSubTab:applySearch(self.Window:_query())
        end
    end
end

-- Elements created directly on a tab with sub-tabs go to the active sub-tab.
function Tab:_target()
    if #self.SubTabs > 0 then
        return self.ActiveSubTab or self.SubTabs[1]
    end
    return self.Main
end

-- Applies a search to this tab's containers. Returns the number of matches.
function Tab:applySearch(query)
    local total = 0
    if #self.SubTabs > 0 then
        for _, subTab in ipairs(self.SubTabs) do
            local count = subTab:applySearch(query)
            subTab._matchCount = count
            total = total + count
            subTab:paint()
        end
    else
        total = self.Main:applySearch(query)
    end
    if query and query ~= "" and string.find(Util.lower(self.Name), query, 1, true) then
        total = total + 1
    end
    self._matchCount = total
    return total
end

function Tab:Select()
    self.Window:SelectTab(self)
end

function Tab:SetName(name)
    self.Name = name or self.Name
    self._label.Text = self.Name
    if self._tileLetter then self._tileLetter.Text = firstLetter(self.Name) end
    if self.Window.ActiveTab == self then self.Window._pageTitle.Text = self.Name end
end

function Tab:Destroy()
    if self._destroyed then return end
    self._destroyed = true
    Theme.remove(self._paintHandle)
    local subTabs = {}
    for index, subTab in ipairs(self.SubTabs) do subTabs[index] = subTab end
    self.SubTabs = {}
    for _, subTab in ipairs(subTabs) do
        pcall(function() subTab:Destroy() end)
    end
    self.Main:Destroy()
    local index = table.find(self.Window.Tabs, self)
    if index then table.remove(self.Window.Tabs, index) end
    if self.Window.ActiveTab == self then
        self.Window.ActiveTab = nil
        local nextTab = self.Window.Tabs[1]
        if nextTab then self.Window:SelectTab(nextTab, nil, true) end
    end
    for _, connection in ipairs(self._conns) do
        pcall(function() connection:Disconnect() end)
    end
    self._conns = {}
    self.Page:Destroy()
    self._item:Destroy()
end

--------------------------------------------------------------------------------
-- Component factories and Create* sugar
--------------------------------------------------------------------------------

local Factories = {}

local function define(kind, builder)
    Factories[kind] = builder
    local name = "Create" .. kind
    Container[name] = function(self, cfg) return builder(self, cfg) end
    Tab[name] = function(self, cfg) return builder(self:_target(), cfg) end
    -- Window[name] is registered in the Window module (Window is defined later).
end

define("Button", function(container, cfg) return Button.new(container, cfg) end)
define("Toggle", function(container, cfg) return Toggle.new(container, cfg) end)
define("Slider", function(container, cfg) return Slider.new(container, cfg) end)
define("Dropdown", function(container, cfg) return Dropdown.new(container, cfg, false) end)
define("MultiDropdown", function(container, cfg) return Dropdown.new(container, cfg, true) end)
define("TextBox", function(container, cfg) return TextBox.new(container, cfg) end)
define("Keybind", function(container, cfg) return Keybind.new(container, cfg) end)
define("ColorPicker", function(container, cfg) return ColorPicker.new(container, cfg) end)
define("Label", function(container, cfg) return Label.new(container, cfg) end)
define("Paragraph", function(container, cfg) return Paragraph.new(container, cfg) end)
define("Divider", function(container, cfg) return Divider.new(container, cfg) end)
define("Section", function(container, cfg) return Section.new(container, cfg) end)

function Container:Create(kind, cfg)
    local factory = Factories[kind]
    if not factory then
        error(PREFIX .. "unknown component: " .. tostring(kind), 2)
    end
    return factory(self, cfg)
end

-- Exposed for the Window module to build its own Create* sugar.
function Tab.factories()
    return Factories
end

function Tab:CreateSubTab(cfg)
    return SubTab.new(self, cfg)
end

------------------------------------------------------------------------------
--------------------------------------------------------------------------------
-- Window: the main window
--------------------------------------------------------------------------------

Window = {}
Window.__index = Window

local TITLE_H = 48
local SIDEBAR_W = 196
local SIDEBAR_COMPACT_W = 56
local HEADER_H = 44
local FOOTER_H = 26
local DEFAULT_SIZE = Vector2.new(680, 480)
local MIN_SIZE = Vector2.new(420, 320)
local COMPACT_BREAKPOINT = 600

function Window.new(cfg)
    cfg = cfg or {}
    local self = setmetatable({}, Window)
    self.Class = "Window"
    self.Cfg = cfg
    self.Title = cfg.Title or "Stud Hub"
    self.Subtitle = cfg.Subtitle
    self.Name = Util.sanitize(cfg.Name or self.Title)
    self.Tabs = {}
    self._conns = {}
    self._buttons = {}
    self._destroyed = false
    self.Visible = false
    self.Maximized = false
    self._compact = false
    self._token = 0
    self._animating = false
    self._baseScale = 1
    self._hoveredButtons = {}

    local toggleKey = Enum.KeyCode.RightShift
    if cfg.Keybind ~= nil then toggleKey = cfg.Keybind end
    if cfg.ToggleKeybind ~= nil then toggleKey = cfg.ToggleKeybind end
    self.ToggleKeybind = toggleKey -- false disables the keybind

    local size = DEFAULT_SIZE
    if typeof(cfg.Size) == "Vector2" then size = cfg.Size end
    if tonumber(cfg.Width) then size = Vector2.new(cfg.Width, size.Y) end
    if tonumber(cfg.Height) then size = Vector2.new(size.X, cfg.Height) end
    self._userSize = Vector2.new(math.max(MIN_SIZE.X, size.X), math.max(MIN_SIZE.Y, size.Y))
    self._size = self._userSize
    self._pos = Vector2.new(0, 0)

    self:_build()
    self:_connect(self.ScreenGui:GetPropertyChangedSignal("AbsoluteSize"), function()
        task.defer(function()
            if not self._destroyed then self:_relayout() end
        end)
    end)

    self:_updateScale()
    self:_relayout()
    if cfg.Center == false and typeof(cfg.Position) == "UDim2" then
        self._pos = Vector2.new(cfg.Position.X.Offset, cfg.Position.Y.Offset)
        self:_relayout()
    else
        self:_center()
        self:_applyPosition()
    end

    if cfg.ShowSettings ~= false and Settings then
        Settings.build(self)
    end

    if cfg.Loading == false then
        self:Show()
    else
        self:_showLoading(cfg.Loading)
    end
    return self
end

function Window:_connect(signal, callback)
    local connection = signal:Connect(callback)
    local conns = self._conns
    conns[#conns + 1] = connection
    return connection
end

function Window:_hover(guiObject, onEnter, onLeave)
    self:_connect(guiObject.MouseEnter, function()
        if onEnter then onEnter() end
    end)
    self:_connect(guiObject.MouseLeave, function()
        if onLeave then onLeave() end
    end)
end

--------------------------------------------------------------------------------
-- Construction
--------------------------------------------------------------------------------

function Window:_build()
    local gui = Gui.new("ScreenGui", {
        Name = "StudUI_" .. self.Name, ResetOnSpawn = false, IgnoreGuiInset = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999998,
    })
    pcall(function() gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets end)

    local parent = Library.getGuiParent()
    local previous = parent:FindFirstChild(gui.Name)
    if previous then
        pcall(function() previous:Destroy() end)
    end
    gui.Parent = parent
    self.ScreenGui = gui

    local root = Gui.canvas(gui, {
        AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(self._size.X, self._size.Y),
        BackgroundTransparency = 1, ClipsDescendants = true, Visible = false,
    })
    Gui.corner(root, 14)
    self._isCanvas = root.ClassName == "CanvasGroup"
    pcall(function()
        local shadow = Instance.new("UIDropShadowEffect")
        shadow.Color = Theme.get("Shadow")
        shadow.Transparency = 0.5
        shadow.Size = UDim.new(0, 24)
        shadow.Offset = UDim.new(0, 6)
        shadow.Parent = root
        self._shadow = shadow
    end)
    self.Root = root
    self._scale = Gui.scale(root, 1)

    local body = Gui.frame(root, {
        Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Theme.get("Background"),
        ClipsDescendants = self._isCanvas == false,
    })
    Gui.corner(body, 14)
    self._bodyStroke = Gui.stroke(body, 1)
    self.Body = body

    self:_buildTitleBar()
    self:_buildSidebar()
    self:_buildPages()
    self:_buildFloatButton()
    self:_applyLayout()

    self._paintHandle = Theme.add(function()
        if not self._destroyed then self:paint() end
    end)
end

function Window:_buildTitleBar()
    local bar = Gui.frame(self.Body, {
        Size = UDim2.new(1, 0, 0, TITLE_H), Active = true, BackgroundColor3 = Theme.get("BackgroundDeep"),
    })
    Gui.corner(bar, 14)
    -- Fade the bar into the body so only the window's rounded top corners show.
    Gui.gradient(bar, ColorSequence.new(Color3.new(1, 1, 1), Color3.new(1, 1, 1)), NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.75, 0), NumberSequenceKeypoint.new(1, 1),
    }), 90)
    self.TitleBar = bar

    local logoContainer, logo = Icons.stud(bar, 26, { Position = UDim2.new(0, 14, 0, 11) })
    self._logo = logo
    if self.Cfg.Icon then
        self._logoImage = Gui.iconImage(bar, self.Cfg.Icon, 26, { Position = UDim2.new(0, 14, 0, 11) })
        if self._logoImage then logoContainer.Visible = false end
    end

    self._titleLabel = Gui.label(bar, {
        Position = UDim2.new(0, 50, 0, 9), Size = UDim2.new(1, -190, 0, 18), Text = self.Title,
        TextSize = 15, Weight = "Bold", TextTruncate = Enum.TextTruncate.AtEnd,
    })
    self._subtitleLabel = Gui.label(bar, {
        Position = UDim2.new(0, 50, 0, 27), Size = UDim2.new(1, -190, 0, 14), Text = self.Subtitle or "",
        TextSize = 11.5, Weight = "Regular", TextTruncate = Enum.TextTruncate.AtEnd,
    })
    self._subtitleLabel.Visible = (self.Subtitle or "") ~= ""

    local function windowButton(iconName, order, onClick, isClose)
        local button = Gui.new("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -(8 + (order - 1) * 36), 0.5, 0),
            Size = UDim2.new(0, 28, 0, 28), Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
            BackgroundColor3 = Theme.get("Surface"),
        })
        Gui.corner(button, 8)
        local icon = Icons.draw(button, iconName, 14, {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
        })
        local record = { Button = button, Icon = icon, Close = isClose, Hovered = false, IconName = iconName }
        self._buttons[record] = true
        self:_connect(button.Activated, onClick)
        self:_connect(button.MouseEnter, function()
            record.Hovered = true
            self:_paintButtons()
        end)
        self:_connect(button.MouseLeave, function()
            record.Hovered = false
            self:_paintButtons()
        end)
        return record
    end

    windowButton("close", 1, function() self:Destroy() end, true)
    self._maximizeButton = windowButton("maximize", 2, function()
        self:SetMaximized(not self.Maximized)
    end)
    windowButton("minimize", 3, function() self:Hide() end)

    self:_connect(bar.InputBegan, function(input)
        if self._destroyed or self.Maximized or not Util.isPress(input) then return end
        local press = Util.inputPosition(input)
        for record in pairs(self._buttons) do
            local origin, size = record.Button.AbsolutePosition, record.Button.AbsoluteSize
            if press.X >= origin.X and press.X <= origin.X + size.X
                and press.Y >= origin.Y and press.Y <= origin.Y + size.Y then
                return
            end
        end
        local startPos, startMouse = self._pos, press
        Util.beginDrag(self, input, function(position)
            local viewport = self:_viewport()
            local scale = self._baseScale
            local maxX = math.max(8, viewport.X - self._size.X * scale - 8)
            local maxY = math.max(8, viewport.Y - self._size.Y * scale - 8)
            self._pos = Vector2.new(
                Util.clamp(startPos.X + position.X - startMouse.X, 8, maxX),
                Util.clamp(startPos.Y + position.Y - startMouse.Y, 8, maxY))
            self:_applyPosition()
        end)
    end)
end

function Window:_buildSidebar()
    local sidebar = Gui.frame(self.Body, {
        Position = UDim2.new(0, 0, 0, TITLE_H), Size = UDim2.new(0, SIDEBAR_W, 1, -TITLE_H),
        BackgroundColor3 = Theme.get("BackgroundDeep"),
    })
    Gui.pad(sidebar, 8, 8, 8, 8)
    local list = Gui.frame(sidebar, { Size = UDim2.new(1, 0, 1, -60) })
    local listScroll = Gui.scroll(list, { Size = UDim2.new(1, 0, 1, 0) })
    Gui.list(listScroll, 4)
    self._tabList = listScroll
    self._tabListController = SmoothScroll.attach(self, listScroll, list)

    self._bottom = Gui.frame(sidebar, {
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -8), Size = UDim2.new(1, 0, 0, 40),
    })
    self._bottomDivider = Gui.frame(sidebar, {
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -52), Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Theme.get("Border"), BackgroundTransparency = 0.4, Visible = false,
    })
    self.Sidebar = sidebar
end

function Window:_buildPages()
    local column = Gui.frame(self.Body, {
        Position = UDim2.new(0, SIDEBAR_W, 0, TITLE_H), Size = UDim2.new(1, -SIDEBAR_W, 1, -TITLE_H),
    })
    self.PageColumn = column

    local header = Gui.frame(column, { Size = UDim2.new(1, 0, 0, HEADER_H) })
    Gui.pad(header, 16, 0, 12, 0)
    self.Header = header
    self._pageTitle = Gui.label(header, { Size = UDim2.new(1, -250, 1, 0), Text = "", TextSize = 16, Weight = "Bold" })

    local search = Gui.frame(header, {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.new(0, 220, 0, 30),
        BackgroundColor3 = Theme.get("Surface"),
    })
    Gui.corner(search, 8)
    self._searchStroke = Gui.stroke(search, 1)
    self._searchIcon = Icons.draw(search, "search", 14, {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0),
    })
    self.SearchBox = Gui.textBox(search, {
        Size = UDim2.new(1, -54, 1, 0), Position = UDim2.new(0, 32, 0, 0), BackgroundTransparency = 1,
        PlaceholderText = "Search...", PlaceholderColor3 = Theme.get("TextMuted"), TextSize = 13,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    self._clearButton = Gui.new("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.new(0, 20, 0, 20),
        Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Visible = false,
    }, search)
    Gui.corner(self._clearButton, 6)
    self._clearIcon = Icons.draw(self._clearButton, "close", 10, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
    })
    self.SearchFrame = search

    self.Pages = Gui.frame(column, { Position = UDim2.new(0, 0, 0, HEADER_H), Size = UDim2.new(1, 0, 1, -HEADER_H) })

    self.Footer = Gui.frame(column, {
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, FOOTER_H),
    })
    self._footerLabel = Gui.label(self.Footer, {
        Size = UDim2.new(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Center, TextSize = 11, Weight = "Regular",
    })

    self:_connect(self.SearchBox:GetPropertyChangedSignal("Text"), function()
        self:_applySearch()
    end)
    self:_connect(self.SearchBox.Focused, function()
        self._searchFocused = true
        self:paint()
    end)
    self:_connect(self.SearchBox.FocusLost, function(enterPressed)
        self._searchFocused = false
        self:paint()
        if enterPressed then self.SearchBox:ReleaseFocus() end
    end)
    self:_connect(self._clearButton.Activated, function()
        self.SearchBox.Text = ""
    end)
end

function Window:_buildFloatButton()
    local button = Gui.new("TextButton", {
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 1, -12), Size = UDim2.new(0, 48, 0, 48),
        Text = "", AutoButtonColor = false, BackgroundColor3 = Theme.get("Surface"), Visible = false,
    }, self.ScreenGui)
    Gui.corner(button, UDim.new(0.5, 0))
    self._floatStroke = Gui.stroke(button, 1)
    local _, icon = Icons.stud(button, 22, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0) })
    self._floatIcon = icon
    self._floatScale = Gui.scale(button, 1)
    self.FloatButton = button
    self:_hover(button, function()
        if not self._destroyed then Anim.play(self._floatScale, 0.15, { Scale = 1.08 }) end
    end, function()
        if not self._destroyed then Anim.play(self._floatScale, 0.15, { Scale = 1 }) end
    end)
    self:_connect(button.Activated, function() self:Show() end)
    self._floatPaint = Theme.add(function()
        if self._destroyed then return end
        button.BackgroundColor3 = Theme.get("Surface")
        self._floatStroke.Color = Theme.get("Border")
        self._floatIcon.Paint(Theme.get("Accent"))
    end)
end

--------------------------------------------------------------------------------
-- Layout and responsiveness
--------------------------------------------------------------------------------

-- Usable screen area for this window's ScreenGui (falls back to the camera viewport).
function Window:_viewport()
    local size = self.ScreenGui.AbsoluteSize
    if size.X > 0 and size.Y > 0 then
        return size
    end
    local viewport = Vector2.new(1280, 720)
    local ok, camera = pcall(function() return workspace.CurrentCamera end)
    if ok and camera and camera.ViewportSize.X > 0 then
        viewport = camera.ViewportSize
    end
    local insetY = 0
    local insetOk, inset = pcall(function() return GuiService:GetGuiInset() end)
    if insetOk and inset then insetY = inset.Y end
    return Vector2.new(viewport.X, math.max(100, viewport.Y - insetY))
end

function Window:_computeSize()
    local viewport = self:_viewport()
    local scale = math.max(0.1, self._baseScale)
    local maxW = math.max(240, (viewport.X - 24) / scale)
    local maxH = math.max(200, (viewport.Y - 24) / scale)
    local target = self.Maximized and Vector2.new(maxW, maxH) or self._userSize
    return Vector2.new(math.min(target.X, maxW), math.min(target.Y, maxH))
end

function Window:_center()
    local viewport = self:_viewport()
    local scale = self._baseScale
    self._pos = Vector2.new(
        math.max(8, (viewport.X - self._size.X * scale) / 2),
        math.max(8, (viewport.Y - self._size.Y * scale) / 2))
end

function Window:_applyPosition()
    local scale = self._baseScale
    self.Root.Position = UDim2.fromOffset(
        self._pos.X + self._size.X * scale / 2,
        self._pos.Y + self._size.Y * scale / 2)
end

-- Recomputes the size for the current viewport and keeps the window on screen.
function Window:_relayout()
    if self._destroyed then return end
    self._size = self:_computeSize()
    self.Root.Size = UDim2.fromOffset(self._size.X, self._size.Y)
    local compact = self._size.X < COMPACT_BREAKPOINT
    if compact ~= self._compact then
        self._compact = compact
        self:_applyLayout()
    end
    local viewport = self:_viewport()
    local scale = self._baseScale
    local maxX = math.max(8, viewport.X - self._size.X * scale - 8)
    local maxY = math.max(8, viewport.Y - self._size.Y * scale - 8)
    self._pos = Vector2.new(Util.clamp(self._pos.X, 8, maxX), Util.clamp(self._pos.Y, 8, maxY))
    self:_applyPosition()
end

-- Applies the compact (icon-only sidebar) or full layout.
function Window:_applyLayout()
    local compact = self._compact
    local sideWidth = compact and SIDEBAR_COMPACT_W or SIDEBAR_W
    self.Sidebar.Size = UDim2.new(0, sideWidth, 1, -TITLE_H)
    self.PageColumn.Position = UDim2.new(0, sideWidth, 0, TITLE_H)
    self.PageColumn.Size = UDim2.new(1, -sideWidth, 1, -TITLE_H)
    self._pageTitle.Visible = not compact
    if compact then
        self.SearchFrame.AnchorPoint = Vector2.new(0, 0.5)
        self.SearchFrame.Position = UDim2.new(0, 12, 0.5, 0)
        self.SearchFrame.Size = UDim2.new(1, -24, 0, 30)
    else
        self.SearchFrame.AnchorPoint = Vector2.new(1, 0.5)
        self.SearchFrame.Position = UDim2.new(1, -12, 0.5, 0)
        self.SearchFrame.Size = UDim2.new(0, 220, 0, 30)
    end
    for _, tab in ipairs(self.Tabs) do
        tab:_setCompact(compact)
    end
    local footerHeight = (Compat.Touch or not self.ToggleKeybind) and 0 or FOOTER_H
    self.Footer.Size = UDim2.new(1, 0, 0, footerHeight)
    self.Footer.Visible = footerHeight > 0
    self.Pages.Size = UDim2.new(1, 0, 1, -(HEADER_H + footerHeight))
    self:_updateFooter()
end

function Window:_updateFooter()
    if not self._footerLabel then return end
    local binding = self.ToggleKeybind
    if typeof(binding) == "table" then
        binding = { Type = binding.Type, Value = binding.Value }
    elseif binding then
        binding = { Type = "KeyCode", Value = binding }
    end
    if binding then
        self._footerLabel.Text = Util.keyName(binding) .. "  toggles this menu"
    else
        self._footerLabel.Text = ""
    end
end

function Window:_updateScale()
    local scale = tonumber(Library.Settings.UIScale) or 1
    self._baseScale = Util.clamp(scale, 0.5, 2)
    if not self._animating and not self._destroyed then
        self._scale.Scale = self._baseScale
    end
end

--------------------------------------------------------------------------------
-- Visibility
--------------------------------------------------------------------------------

function Window:_animateIn()
    self._animating = true
    local base = self._baseScale
    self._scale.Scale = base * 0.92
    Gui.setGroupAlpha(self.Root, 1)
    Anim.play(self._scale, 0.4, { Scale = base }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    Anim.play(self.Root, 0.26, { GroupTransparency = 0 })
    task.delay(0.45 / math.max(0.1, Anim.Speed), function()
        self._animating = false
        -- The tween captured the base scale when it started; re-apply the
        -- current one in case the UI scale changed during the animation.
        if not self._destroyed then self._scale.Scale = self._baseScale end
    end)
end

function Window:_animateOut(callback)
    self._animating = true
    local base = self._baseScale
    local tween = Anim.play(self._scale, 0.2, { Scale = base * 0.92 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    Anim.play(self.Root, 0.18, { GroupTransparency = 1 })
    Anim.onComplete(tween, callback)
end

function Window:_setFloatVisible(visible)
    local button = self.FloatButton
    if not button or self._destroyed then return end
    if visible then
        button.Visible = true
        Anim.pop(self._floatScale, 0.6, 1, 0.32)
    elseif button.Visible then
        local tween = Anim.play(self._floatScale, 0.18, { Scale = 0.6 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
        Anim.onComplete(tween, function()
            if not self._destroyed then
                button.Visible = false
                self._floatScale.Scale = 1
            end
        end)
    end
end

function Window:Show()
    if self._destroyed or self.Visible then return end
    self.Visible = true
    self._token = self._token + 1
    Sound.play("Open")
    self:_setFloatVisible(false)
    self:_relayout()
    self.Root.Visible = true
    self:_animateIn()
    Library:_updateBlur()
end

function Window:Hide()
    if self._destroyed or not self.Visible then return end
    self.Visible = false
    local token = self._token + 1
    self._token = token
    Sound.play("Close")
    Tooltip.hide()
    for element in pairs(Registry.Elements) do
        if element.Window == self and element._open and element.SetOpen then
            pcall(function() element:SetOpen(false) end)
        end
    end
    self:_animateOut(function()
        if token ~= self._token or self._destroyed then return end
        self.Root.Visible = false
        if Library.Settings.FloatingToggle ~= false and self.Cfg.FloatingToggle ~= false then
            self:_setFloatVisible(true)
        end
    end)
    Library:_updateBlur()
end

function Window:Toggle()
    if self.Visible then self:Hide() else self:Show() end
end

function Window:Minimize()
    self:Hide()
end

function Window:SetMaximized(maximized)
    maximized = maximized and true or false
    if maximized == self.Maximized or self._destroyed then return end
    self.Maximized = maximized
    Sound.play("Click")
    if maximized then
        self._restorePos = self._pos
    end
    self._maximizeButton.IconName = maximized and "restore" or "maximize"
    local target = self:_computeSize()
    local viewport = self:_viewport()
    local scale = self._baseScale
    local targetPos = maximized
        and Vector2.new(math.max(8, (viewport.X - target.X * scale) / 2), math.max(8, (viewport.Y - target.Y * scale) / 2))
        or (self._restorePos or self._pos)
    self._size = target
    self._pos = targetPos
    local compact = target.X < COMPACT_BREAKPOINT
    if compact ~= self._compact then
        self._compact = compact
        self:_applyLayout()
    end
    Anim.play(self.Root, 0.36, {
        Size = UDim2.fromOffset(target.X, target.Y),
        Position = UDim2.fromOffset(targetPos.X + target.X * scale / 2, targetPos.Y + target.Y * scale / 2),
    }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    self:_redrawMaximizeIcon()
    task.delay(0.4 / math.max(0.1, Anim.Speed), function()
        self:_relayout()
    end)
end

function Window:_redrawMaximizeIcon()
    local record = self._maximizeButton
    if not record then return end
    for _, child in ipairs(record.Button:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    record.Icon = Icons.draw(record.Button, record.IconName, 14, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
    })
    self:_paintButtons()
end

function Window:Destroy(instant)
    if self._destroyed then return end
    self._destroyed = true
    self._token = self._token + 1
    Library.Windows[self] = nil
    if self._loadingThread then
        task.cancel(self._loadingThread)
        self._loadingThread = nil
    end
    if self._loadingOverlay then
        self._loadingOverlay:Destroy()
        self._loadingOverlay = nil
    end
    Tooltip.hide()
    for element in pairs(Registry.Elements) do
        if element.Window == self then
            pcall(function() element:Destroy() end)
        end
    end
    local tabs = {}
    for index, tab in ipairs(self.Tabs) do tabs[index] = tab end
    self.Tabs = {}
    for _, tab in ipairs(tabs) do
        pcall(function() tab:Destroy() end)
    end
    for _, connection in ipairs(self._conns) do
        pcall(function() connection:Disconnect() end)
    end
    self._conns = {}

    local function finish()
        Theme.remove(self._paintHandle)
        Theme.remove(self._floatPaint)
        if self._tabListController then Theme.remove(self._tabListController.PaintHandle) end
        if self.ScreenGui then
            self.ScreenGui:Destroy()
            self.ScreenGui = nil
        end
    end
    if instant or not self.Root.Visible then
        finish()
    else
        Sound.play("Close")
        self:_animateOut(finish)
    end
    Library:_updateBlur()
end

--------------------------------------------------------------------------------
-- Tabs
--------------------------------------------------------------------------------

function Window:CreateTab(cfg)
    cfg = cfg or {}
    if self._destroyed then return nil end
    local tab = Tab.new(self, cfg)
    self.Tabs[#self.Tabs + 1] = tab
    if tab.Bottom then
        tab._item.Parent = self._bottom
        self._bottomDivider.Visible = true
    else
        tab._item.Parent = self._tabList
    end
    tab:_setCompact(self._compact)
    if not self.ActiveTab then
        self:SelectTab(tab, nil, true)
    end
    if cfg.Select then
        self:SelectTab(tab)
    end
    return tab
end

function Window:GetTab(name)
    for _, tab in ipairs(self.Tabs) do
        if tab.Name == name then return tab end
    end
    return nil
end

function Window:_query()
    return self.SearchBox and Util.lower(self.SearchBox.Text) or ""
end

function Window:SelectTab(tab, subTab, silent)
    if not tab or tab._destroyed or self._destroyed then return end
    if subTab and #tab.SubTabs > 0 then
        local valid = table.find(tab.SubTabs, subTab) ~= nil
        if valid then
            tab.ActiveSubTab = subTab
            for _, candidate in ipairs(tab.SubTabs) do
                candidate.Wrap.Visible = (candidate == subTab)
            end
            for _, candidate in ipairs(tab.SubTabs) do candidate:paint() end
        end
    end
    local previous = self.ActiveTab
    self.ActiveTab = tab
    if previous then
        previous.Page.Visible = false
        previous:paint()
    end
    tab.Page.Visible = true
    tab._pageScale.Scale = 0.985
    tab.Page.Position = UDim2.new(0, 0, 0, 6)
    Anim.play(tab._pageScale, 0.24, { Scale = 1 })
    Anim.play(tab.Page, 0.24, { Position = UDim2.new(0, 0, 0, 0) })
    tab:paint()
    self._pageTitle.Text = tab.Name
    if not silent then
        Sound.play("Tab")
    end
    self:_applySearch()
end

-- The active content container; elements created directly on the window land here.
function Window:_content()
    local tab = self.ActiveTab
    if not tab then
        tab = self:CreateTab({ Name = "Main" })
    end
    return tab:_target()
end

function Window:_applySearch()
    if not self.SearchBox or self._destroyed then return end
    local query = self:_query()
    self._clearButton.Visible = query ~= ""
    if #self.Tabs == 0 then return end
    local best, bestCount = nil, 0
    for _, tab in ipairs(self.Tabs) do
        local count = tab:applySearch(query)
        if not tab.Internal and count > bestCount then
            best, bestCount = tab, count
        end
    end
    for _, tab in ipairs(self.Tabs) do tab:paint() end
    if query ~= "" and self.ActiveTab and self.ActiveTab._matchCount == 0 and best then
        self:SelectTab(best, nil, true)
    end
end

-- Programmatic search: Window:Search("aim") / Window:Search("")
function Window:Search(query)
    if self.SearchBox then
        self.SearchBox.Text = query or ""
    end
end

--------------------------------------------------------------------------------
-- Painting
--------------------------------------------------------------------------------

function Window:_paintButtons()
    for record in pairs(self._buttons) do
        local button = record.Button
        if record.Hovered then
            button.BackgroundTransparency = 0
            button.BackgroundColor3 = record.Close and Theme.get("Error") or Theme.get("SurfaceActive")
            record.Icon.Paint(record.Close and Color3.new(1, 1, 1) or Theme.get("Text"))
        else
            button.BackgroundTransparency = 1
            record.Icon.Paint(Theme.get("TextSecondary"))
        end
    end
end

function Window:paint()
    local transparency = Util.clamp(tonumber(Library.Settings.WindowTransparency) or 0, 0, 0.7)
    local deep = Theme.get("BackgroundDeep")
    self.Body.BackgroundColor3 = Theme.get("Background")
    self.Body.BackgroundTransparency = transparency
    self._bodyStroke.Color = Theme.get("Border")
    self._bodyStroke.Transparency = transparency * 0.5
    self.TitleBar.BackgroundColor3 = deep
    self.TitleBar.BackgroundTransparency = transparency
    self.Sidebar.BackgroundColor3 = deep
    self.Sidebar.BackgroundTransparency = transparency
    self._titleLabel.TextColor3 = Theme.get("Text")
    Theme.applyFont(self._titleLabel, "Bold")
    self._subtitleLabel.TextColor3 = Theme.get("TextSecondary")
    Theme.applyFont(self._subtitleLabel, "Regular")
    self._pageTitle.TextColor3 = Theme.get("Text")
    Theme.applyFont(self._pageTitle, "Bold")
    self.SearchFrame.BackgroundColor3 = Theme.get("Surface")
    self._searchStroke.Color = self._searchFocused and Theme.get("Accent") or Theme.get("Border")
    self._searchIcon.Paint(Theme.get("TextMuted"))
    self._clearIcon.Paint(Theme.get("TextSecondary"))
    self.SearchBox.TextColor3 = Theme.get("Text")
    self.SearchBox.PlaceholderColor3 = Theme.get("TextMuted")
    Theme.applyFont(self.SearchBox, "Regular")
    self._footerLabel.TextColor3 = Theme.get("TextMuted")
    Theme.applyFont(self._footerLabel, "Regular")
    self._bottomDivider.BackgroundColor3 = Theme.get("Border")
    if self._logo then self._logo.Paint(Theme.get("Accent")) end
    if self._logoImage then self._logoImage.ImageColor3 = Theme.get("Text") end
    if self._shadow then
        self._shadow.Transparency = Theme.Mode == "Dark" and 0.5 or 0.72
    end
    self:_paintButtons()
end

--------------------------------------------------------------------------------
-- Loading overlay
--------------------------------------------------------------------------------

function Window:_showLoading(options)
    local duration, manual = 1.4, false
    if type(options) == "table" then
        duration = tonumber(options.Duration) or duration
        manual = options.Manual == true
    end
    local overlay = Gui.canvas(self.ScreenGui, {
        Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Theme.get("BackgroundDeep"), BackgroundTransparency = 0.2,
    })
    local card = Gui.frame(overlay, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 300, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Theme.get("Background"),
    })
    Gui.corner(card, 14)
    Gui.stroke(card, 1)
    Gui.pad(card, 28, 28, 28, 28)
    Gui.list(card, 10, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
    local cardScale = Gui.scale(card, 0.9)
    cardScale.Scale = 0.9
    Anim.play(cardScale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    local _, logo = Icons.stud(card, 52)
    self._loadingLogo = logo
    -- Pulsing stud
    local inner = logo.Inner
    local pulse = TweenService:Create(inner,
        TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { Size = UDim2.new(0, 52 * 0.3, 0, 52 * 0.3) })
    pulse:Play()

    local title = Gui.label(card, {
        Size = UDim2.new(1, 0, 0, 22), Text = (type(options) == "table" and options.Title) or self.Title,
        TextSize = 18, Weight = "Bold", TextXAlignment = Enum.TextXAlignment.Center,
    })
    local subtitle = Gui.label(card, {
        Size = UDim2.new(1, 0, 0, 16), TextXAlignment = Enum.TextXAlignment.Center, TextSize = 13,
        Weight = "Regular", Text = (type(options) == "table" and options.Subtitle) or "Loading...",
    })
    self._loadingLabel = subtitle

    local track = Gui.frame(card, {
        Size = UDim2.new(0, 220, 0, 4), BackgroundColor3 = Theme.get("SurfaceActive"), ClipsDescendants = true,
    })
    Gui.corner(track, 2)
    local shimmer = Gui.frame(track, {
        Size = UDim2.new(0, 70, 0, 4), BackgroundColor3 = Theme.get("Accent"), Position = UDim2.new(-0.35, 0, 0, 0),
    })
    Gui.corner(shimmer, 2)
    local sweep = TweenService:Create(shimmer, TweenInfo.new(1.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
        { Position = UDim2.new(1, 0, 0, 0) })
    sweep:Play()

    self._loadingOverlay = overlay
    self._loadingTweens = { pulse, sweep }
    self._loadingPaint = Theme.add(function()
        overlay.BackgroundColor3 = Theme.get("BackgroundDeep")
        card.BackgroundColor3 = Theme.get("Background")
        title.TextColor3 = Theme.get("Text")
        subtitle.TextColor3 = Theme.get("TextSecondary")
        track.BackgroundColor3 = Theme.get("SurfaceActive")
        shimmer.BackgroundColor3 = Theme.get("Accent")
        logo.Paint(Theme.get("Accent"))
        Theme.applyFont(title, "Bold")
        Theme.applyFont(subtitle, "Regular")
    end)

    if not manual then
        self._loadingThread = task.delay(duration / math.max(0.1, Anim.Speed), function()
            self._loadingThread = nil
            self:FinishLoading()
        end)
    end
end

-- Ends the loading screen and reveals the window.
function Window:FinishLoading()
    if self._destroyed or not self._loadingOverlay then return end
    if self._loadingThread then
        task.cancel(self._loadingThread)
        self._loadingThread = nil
    end
    local overlay = self._loadingOverlay
    self._loadingOverlay = nil
    for _, tween in ipairs(self._loadingTweens or {}) do
        pcall(function() tween:Cancel() end)
    end
    self._loadingTweens = nil
    Theme.remove(self._loadingPaint)
    Anim.play(overlay, 0.35, { GroupTransparency = 1 })
    task.delay(0.45 / math.max(0.1, Anim.Speed), function()
        if overlay then overlay:Destroy() end
    end)
    self:Show()
end

function Window:SetLoadingText(text)
    if self._loadingLabel then
        self._loadingLabel.Text = text or ""
    end
end

--------------------------------------------------------------------------------
-- Public helpers
--------------------------------------------------------------------------------

function Window:SetTitle(title, subtitle)
    self.Title = title or self.Title
    self._titleLabel.Text = self.Title
    if subtitle ~= nil then
        self.Subtitle = subtitle
        self._subtitleLabel.Text = subtitle
        self._subtitleLabel.Visible = (subtitle or "") ~= ""
    end
end

function Window:SetIcon(icon)
    self.Cfg.Icon = icon
    if self._logoImage then
        self._logoImage:Destroy()
        self._logoImage = nil
    end
    if self._logo then
        self._logo.Frame.Visible = true
    end
    if icon then
        self._logoImage = Gui.iconImage(self.TitleBar, icon, 26, { Position = UDim2.new(0, 14, 0, 11) })
        if self._logoImage and self._logo then self._logo.Frame.Visible = false end
    end
end

function Window:SetToggleKeybind(keyCode)
    self.ToggleKeybind = keyCode or false
    self:_applyLayout()
end

function Window:IsOpen()
    return self.Visible and not self._destroyed
end

function Window:GetSize()
    return Vector2.new(self._size.X, self._size.Y)
end

function Window:GetPosition()
    return Vector2.new(self._pos.X, self._pos.Y)
end

function Window:SetPosition(x, y)
    self._pos = Vector2.new(tonumber(x) or 0, tonumber(y) or 0)
    self:_relayout()
end

function Window:Notify(cfg, description, kind)
    return Library:Notify(cfg, description, kind)
end

-- Create* sugar: elements created directly on the window go to the active tab.
for kind, factory in pairs(Tab.factories()) do
    Window["Create" .. kind] = function(self, cfg)
        return factory(self:_content(), cfg)
    end
end

------------------------------------------------------------------------------
--------------------------------------------------------------------------------
-- Settings: the built-in settings panel (uses the library's own components)
--------------------------------------------------------------------------------

Settings = {}

function Settings.build(window)
    local S = Library.Settings
    local tab = window:CreateTab({ Name = "Settings", IconName = "settings", Bottom = true, Internal = true })
    local function persist()
        Library:_saveSettings()
    end

    local general = tab:CreateSubTab({ Name = "General" })
    local appearance = tab:CreateSubTab({ Name = "Appearance" })
    local audio = tab:CreateSubTab({ Name = "Audio" })
    local alerts = tab:CreateSubTab({ Name = "Notifications" })
    local configs = tab:CreateSubTab({ Name = "Configs" })
    local about = tab:CreateSubTab({ Name = "About" })

    ---------------------------------------------------------------- General
    local g = general:CreateSection({ Title = "General", Description = "Window behaviour and navigation." })
    g:CreateToggle({
        Title = "Smooth scrolling", Internal = true, Default = S.SmoothScroll,
        Description = "Animated wheel scrolling with a custom scrollbar (desktop).",
        Callback = function(value)
            S.SmoothScroll = value
            SmoothScroll.setEnabled(value)
            persist()
        end,
    })
    g:CreateToggle({
        Title = "Floating toggle button", Internal = true, Default = S.FloatingToggle,
        Description = "Show a button to reopen the window while it is hidden.",
        Callback = function(value)
            S.FloatingToggle = value
            persist()
        end,
    })
    local toggleBind = g:CreateKeybind({
        Title = "Toggle menu", Internal = true, Default = window.ToggleKeybind,
        Description = "Show or hide the window with a key. Backspace clears the binding.",
        Callback = function(_, changed)
            if not changed then return end
            local binding = toggleBind:GetBinding()
            window:SetToggleKeybind(binding or false)
            persist()
        end,
    })

    ---------------------------------------------------------------- Appearance
    local a = appearance:CreateSection({ Title = "Theme", Description = "Colors, typography and window styling." })
    a:CreateDropdown({
        Title = "Theme", Internal = true, Values = { "Dark", "Light" }, Default = S.Theme,
        Callback = function(value)
            S.Theme = value
            Theme.setMode(value)
            persist()
        end,
    })
    local accentValues = Theme.presetNames()
    accentValues[#accentValues + 1] = "Custom"
    local accentDropdown = a:CreateDropdown({
        Title = "Accent color", Internal = true, Values = accentValues, Default = S.Accent,
        Callback = function(value)
            S.Accent = value
            if value ~= "Custom" then
                Theme.setAccent(value)
            end
            persist()
        end,
    })
    a:CreateColorPicker({
        Title = "Custom accent", Internal = true, Default = Theme.Accent,
        Description = "Pick any color to use as the accent.",
        Callback = function(color)
            S.Accent = "Custom"
            S.AccentColor = { math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5) }
            Theme.setAccent(color)
            accentDropdown:SetValue("Custom", false)
            persist()
        end,
    })
    a:CreateDropdown({
        Title = "Font", Internal = true, Values = Theme.FontNames, Default = S.Font,
        Callback = function(value)
            S.Font = value
            Theme.setFont(value)
            persist()
        end,
    })
    a:CreateSlider({
        Title = "Animation speed", Internal = true, Min = 0.5, Max = 2, Step = 0.05, Suffix = "x", Default = S.AnimSpeed,
        Callback = function(value)
            S.AnimSpeed = value
            Anim.Speed = value
            persist()
        end,
    })
    local styling = appearance:CreateSection({ Title = "Window", Description = "Transparency, scale and background effects." })
    styling:CreateSlider({
        Title = "Window transparency", Internal = true, Min = 0, Max = 60, Suffix = "%",
        Default = math.floor((S.WindowTransparency or 0) * 100 + 0.5),
        Callback = function(value)
            S.WindowTransparency = value / 100
            Theme.apply()
            persist()
        end,
    })
    styling:CreateSlider({
        Title = "UI scale", Internal = true, Min = 0.75, Max = 1.5, Step = 0.05, Suffix = "x", Default = S.UIScale,
        Callback = function(value)
            S.UIScale = value
            for current in pairs(Library.Windows) do
                current:_updateScale()
                current:_relayout()
            end
            persist()
        end,
    })
    styling:CreateToggle({
        Title = "Background blur", Internal = true, Default = S.Blur,
        Description = "Blur the game behind the window while it is open.",
        Callback = function(value)
            S.Blur = value
            Library:_updateBlur()
            persist()
        end,
    })
    styling:CreateSlider({
        Title = "Blur strength", Internal = true, Min = 0, Max = 40, Default = S.BlurSize,
        Callback = function(value)
            S.BlurSize = value
            Library:_updateBlur()
            persist()
        end,
    })

    ---------------------------------------------------------------- Audio
    local s = audio:CreateSection({ Title = "Sound", Description = "UI sound effects." })
    s:CreateToggle({
        Title = "UI sounds", Internal = true, Default = S.Sounds, Description = "Play sounds for clicks, toggles, tabs and notifications.",
        Callback = function(value)
            S.Sounds = value
            Sound.Enabled = value
            persist()
        end,
    })
    s:CreateSlider({
        Title = "Volume", Internal = true, Min = 0, Max = 100, Suffix = "%",
        Default = math.floor((S.Volume or 0.5) * 100 + 0.5),
        Callback = function(value)
            S.Volume = value / 100
            Sound.Volume = value / 100
            persist()
        end,
    })
    s:CreateToggle({
        Title = "Hover sounds", Internal = true, Default = S.HoverSounds, Description = "A subtle tick when hovering buttons.",
        Callback = function(value)
            S.HoverSounds = value
            Sound.Hover = value
            persist()
        end,
    })
    s:CreateButton({
        Title = "Preview sounds", Internal = true, Variant = "Secondary",
        Description = "Plays every UI sound in sequence.", Callback = function() Library:PreviewSounds() end,
    })

    ---------------------------------------------------------------- Notifications
    local n = alerts:CreateSection({ Title = "Notifications", Description = "Defaults for toast notifications." })
    n:CreateSlider({
        Title = "Default duration", Internal = true, Min = 1, Max = 15, Step = 0.5, Suffix = "s", Default = S.NotifDuration,
        Callback = function(value)
            S.NotifDuration = value
            Notifications.Duration = value
            persist()
        end,
    })
    n:CreateDropdown({
        Title = "Position", Internal = true, Values = Notifications.positionNames(), Default = S.NotifPosition,
        Callback = function(value)
            S.NotifPosition = value
            Notifications.Position = value
            persist()
        end,
    })
    n:CreateToggle({
        Title = "Play notification sound", Internal = true, Default = S.NotifSound,
        Callback = function(value)
            S.NotifSound = value
            Notifications.Sound = value
            persist()
        end,
    })
    n:CreateButton({
        Title = "Preview notifications", Internal = true, Variant = "Secondary",
        Description = "Shows one notification of each type.", Callback = function() Library:PreviewNotifications() end,
    })

    ---------------------------------------------------------------- Configs
    local c = configs:CreateSection({ Title = "Configs", Description = "Save and restore every option in this hub." })
    local nameBox = c:CreateTextBox({ Title = "Config name", Internal = true, Placeholder = "my-config", Default = "default" })
    -- Returns a copy of `values` with an empty "none" entry in front.
    local function withNone(values)
        local list = { "" }
        for _, value in ipairs(values) do list[#list + 1] = value end
        return list
    end
    local configList, autoList
    local refresh = function()
        local values = Library:GetConfigs()
        configList:SetValues(values)
        autoList:SetValues(withNone(values))
        return values
    end
    configList = c:CreateDropdown({
        Title = "Saved configs", Internal = true, Values = Library:GetConfigs(),
        OnOpen = function() refresh() end,
    })
    local autoList -- declared before use below
    c:CreateButton({
        Title = "Save config", Internal = true, Variant = "Primary", Icon = nil,
        Description = "Writes the current values to " .. (Compat.HasFS and "a file" or "memory (this executor has no file API)") .. ".",
        Callback = function()
            Library:SaveConfig(nameBox.Value ~= "" and nameBox.Value or "default")
            refresh()
        end,
    })
    c:CreateButton({
        Title = "Load config", Internal = true, Variant = "Secondary",
        Callback = function()
            Library:LoadConfig(configList.Value)
        end,
    })
    c:CreateButton({
        Title = "Delete config", Internal = true, Variant = "Danger",
        Callback = function()
            Library:DeleteConfig(configList.Value)
            refresh()
        end,
    })
    autoList = c:CreateDropdown({
        Title = "Auto load", Internal = true, Values = withNone(Library:GetConfigs()), Default = S.AutoLoadConfig,
        Description = "Loaded automatically every time the window opens.",
        OnOpen = function() refresh() end,
        Callback = function(value)
            S.AutoLoadConfig = (value == "" or value == nil) and "" or value
            persist()
        end,
    })
    c:CreateButton({
        Title = "Export to clipboard", Internal = true, Variant = "Secondary",
        Description = Compat.HasClipboard and "Copies the current configuration as JSON." or "Shows the JSON export (no clipboard API available).",
        Callback = function()
            Library:ExportConfig(Compat.HasClipboard)
        end,
    })
    local importBox = c:CreateTextBox({ Title = "Import JSON", Internal = true, Placeholder = "Paste exported JSON" })
    c:CreateButton({
        Title = "Import", Internal = true, Variant = "Secondary",
        Callback = function()
            Library:ImportConfig(importBox.Value)
        end,
    })

    ---------------------------------------------------------------- About
    about:CreateParagraph({
        Title = "StudUI " .. Library.Version, Internal = true,
        Text = "A Roblox-inspired UI library for script hubs. Self-contained Luau, no external dependencies. "
            .. "Built from scratch with components, animations, sounds, notifications and configs that work together.",
    })
    about:CreateDivider({ Text = "Session" })
    about:CreateLabel({ Title = "", Text = "Hub: " .. Config.HubName, Style = "Muted", Internal = true })
    about:CreateButton({
        Title = "Unload interface", Internal = true, Variant = "Danger",
        Description = "Destroys the window, notifications and sounds.", Callback = function() Library:Unload() end,
    })
    return tab
end

------------------------------------------------------------------------------
--------------------------------------------------------------------------------
-- Library: public API
--------------------------------------------------------------------------------

Library._guiParent = nil
Library._inputConns = nil
Library._capture = nil -- Keybind element currently listening for a press
Library._settingsLoaded = false
Library._hubName = nil
Library._blur = nil

local SETTING_TYPES = {
    Theme = "string", Accent = "string", AccentColor = "table", Font = "string", UIScale = "number",
    WindowTransparency = "number", Blur = "boolean", BlurSize = "number", AnimSpeed = "number",
    Sounds = "boolean", Volume = "number", HoverSounds = "boolean", SmoothScroll = "boolean",
    NotifDuration = "number", NotifPosition = "string", NotifSound = "boolean", AutoLoadConfig = "string",
    FloatingToggle = "boolean",
}

-- Resolves where ScreenGuis are parented. Prefers an executor-provided hidden
-- container, then CoreGui (verified with a probe write), then PlayerGui.
function Library.getGuiParent()
    if Library._guiParent then
        return Library._guiParent
    end
    local parent
    if type(gethui) == "function" then
        local ok, result = pcall(gethui)
        if ok and typeof(result) == "Instance" then
            parent = result
        end
    end
    if not parent then
        local ok, coreGui = pcall(game.GetService, game, "CoreGui")
        if ok and coreGui then
            local probed = pcall(function()
                local probe = Instance.new("Folder")
                probe.Name = "StudUI_Probe"
                probe.Parent = coreGui
                probe:Destroy()
            end)
            if probed then
                parent = coreGui
            end
        end
    end
    if not parent then
        local ok, playerGui = pcall(function()
            return LocalPlayer:WaitForChild("PlayerGui", 5)
        end)
        if ok and playerGui then
            parent = playerGui
        end
    end
    if not parent then
        -- Nothing renders without a parent, but the library still must not error.
        parent = Instance.new("Folder")
    end
    Library._guiParent = parent
    return parent
end

--------------------------------------------------------------------------------
-- Input
--------------------------------------------------------------------------------

local function matchesToggle(window, input)
    local binding = window.ToggleKeybind
    if not binding then return false end
    if typeof(binding) == "table" then
        if binding.Type == "KeyCode" then
            return input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == binding.Value
        end
        return input.UserInputType == binding.Value
    end
    return input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == binding
end

function Library:_ensureInputHandler()
    if self._inputConns then return end
    local conns = {}
    self._inputConns = conns

    conns[#conns + 1] = UserInputService.InputBegan:Connect(function(input, gameProcessed)
        -- 1) A keybind element is listening for the next press.
        local capture = self._capture
        if capture and not capture._destroyed then
            if Util.isPress(input) or input.UserInputType == Enum.UserInputType.Keyboard then
                capture:_captureInput(input)
                return
            end
        end
        -- 2) Clicking elsewhere closes open dropdowns and color panels.
        if Util.isPress(input) then
            local position = Util.inputPosition(input)
            for element in pairs(Registry.Elements) do
                if element._open and element.SetOpen and element._contains and not element._destroyed then
                    if not element:_contains(position) then
                        pcall(function() element:SetOpen(false) end)
                    end
                end
            end
        end
        if gameProcessed then return end
        -- 3) Window toggle keybinds.
        for window in pairs(self.Windows) do
            if not window._destroyed and matchesToggle(window, input) then
                window:Toggle()
            end
        end
        -- 4) Keybind elements.
        for element in pairs(Registry.Keybinds) do
            if not element._destroyed and element:matchesInput(input) then
                element:_inputBegan()
            end
        end
    end)

    conns[#conns + 1] = UserInputService.InputEnded:Connect(function(input)
        for element in pairs(Registry.Keybinds) do
            if not element._destroyed and element:matchesInput(input) then
                element:_inputEnded()
            end
        end
    end)
end

--------------------------------------------------------------------------------
-- Settings persistence
--------------------------------------------------------------------------------

function Library:_loadSettings()
    local saved = Config.loadSettings()
    if type(saved) == "table" then
        for key, expected in pairs(SETTING_TYPES) do
            local value = saved[key]
            if value ~= nil and type(value) == expected then
                if expected == "number" then
                    local number = tonumber(value)
                    if number == number then self.Settings[key] = number end
                else
                    self.Settings[key] = value
                end
            end
        end
    end
    self:_applySettings()
end

function Library:_applySettings()
    local S = self.Settings
    Anim.Speed = Util.clamp(tonumber(S.AnimSpeed) or 1, 0.25, 3)
    Sound.Enabled = S.Sounds ~= false
    Sound.Volume = Util.clamp(tonumber(S.Volume) or 0.5, 0, 1)
    Sound.Hover = S.HoverSounds == true
    SmoothScroll.setEnabled(S.SmoothScroll ~= false)
    Notifications.Duration = tonumber(S.NotifDuration) or 5
    Notifications.Position = Notifications.Positions[S.NotifPosition] and S.NotifPosition or "TopRight"
    Notifications.Sound = S.NotifSound ~= false
    Theme.FontFamily = Theme.Fonts[S.Font] and S.Font or "Gotham"
    Theme.Mode = S.Theme == "Light" and "Light" or "Dark"

    if S.Accent == "Custom" and type(S.AccentColor) == "table" and S.AccentColor[1] then
        Theme.Accent = Color3.fromRGB(S.AccentColor[1], S.AccentColor[2], S.AccentColor[3])
        Theme.AccentName = "Custom"
    else
        local preset = Theme.Presets[1]
        for _, candidate in ipairs(Theme.Presets) do
            if candidate.Name == S.Accent then preset = candidate end
        end
        S.Accent = preset.Name
        Theme.AccentName = preset.Name
        Theme.Accent = (Theme.Mode == "Light" and preset.Light or preset.Dark) or preset.Color
    end
    Theme.apply()
    for window in pairs(self.Windows) do
        if not window._destroyed then
            window:_updateScale()
            window:_relayout()
        end
    end
    self:_updateBlur()
end

function Library:_saveSettings(immediate)
    if self._saveThread then
        task.cancel(self._saveThread)
        self._saveThread = nil
    end
    if immediate then
        return Config.saveSettings(self.Settings)
    end
    self._saveThread = task.delay(0.6, function()
        self._saveThread = nil
        Config.saveSettings(self.Settings)
    end)
end

-- Blur is only active while at least one window is visible.
function Library:_updateBlur()
    local wanted = self.Settings.Blur == true
    if wanted then
        wanted = false
        for window in pairs(self.Windows) do
            if window.Visible and not window._destroyed then wanted = true end
        end
    end
    local ok, camera = pcall(function() return workspace.CurrentCamera end)
    if not ok or not camera then return end
    if wanted then
        if not self._blur or not self._blur.Parent then
            local created, blur = pcall(function()
                local effect = Instance.new("BlurEffect")
                effect.Name = "StudUI_Blur"
                effect.Parent = camera
                return effect
            end)
            if created then self._blur = blur end
        end
        if self._blur then
            self._blur.Size = Util.clamp(tonumber(self.Settings.BlurSize) or 12, 0, 56)
        end
    elseif self._blur then
        pcall(function() self._blur:Destroy() end)
        self._blur = nil
    end
end

--------------------------------------------------------------------------------
-- Windows
--------------------------------------------------------------------------------

function Library:CreateWindow(cfg)
    cfg = cfg or {}
    local hubName = Util.sanitize(cfg.Name or cfg.Title or "Hub")
    if hubName ~= self._hubName then
        self._hubName = hubName
        Config.setHub(hubName)
        self._settingsLoaded = false
    end
    if not self._settingsLoaded then
        self._settingsLoaded = true
        self:_loadSettings()
    end
    self:_ensureInputHandler()
    self._unloaded = false
    -- Sounds and notifications are parented to a shared ScreenGui, which must
    -- exist before the window plays its opening sound.
    Notifications.ensureGui()

    local window = Window.new(cfg)
    self.Windows[window] = window
    Sound.preload()

    local autoLoad = cfg.AutoLoadConfig or self.Settings.AutoLoadConfig
    if autoLoad and autoLoad ~= "" then
        local name = autoLoad
        task.delay(0.1, function()
            if window._destroyed then return end
            local data = Config.load(name)
            if data and type(data.flags) == "table" then
                local applied = Registry.apply(data.flags)
                if applied > 0 then
                    Notifications.notify({ Type = "Info", Title = "Config loaded", Description = ('"%s" restored %d values'):format(name, applied), Duration = 3 })
                end
            end
        end)
    end
    return window
end

function Library:Unload()
    self:_saveSettings(true)
    local windows = {}
    for window in pairs(self.Windows) do windows[#windows + 1] = window end
    self.Windows = {}
    for _, window in ipairs(windows) do
        pcall(function() window:Destroy(true) end)
    end
    Notifications.destroyGui()
    if self._inputConns then
        for _, connection in ipairs(self._inputConns) do
            pcall(function() connection:Disconnect() end)
        end
        self._inputConns = nil
    end
    for element in pairs(Registry.Elements) do
        pcall(function() element:Destroy() end)
    end
    Registry.Elements = {}
    Registry.Keybinds = {}
    for flag in pairs(self.Flags) do self.Flags[flag] = nil end
    Anim.cancelAll()
    Sound.destroy()
    if self._saveThread then
        task.cancel(self._saveThread)
        self._saveThread = nil
    end
    self._capture = nil
    self._settingsLoaded = false
    self._unloaded = true
    if self._blur then
        pcall(function() self._blur:Destroy() end)
        self._blur = nil
    end
end

--------------------------------------------------------------------------------
-- Notifications
--------------------------------------------------------------------------------

-- Library:Notify({ Title = ..., Description = ..., Type = "Success" | "Error" | "Warning" | "Info" })
-- or the shorthand Library:Notify("Title", "Description", "Success")
function Library:Notify(config, description, kind)
    if type(config) == "table" then
        return Notifications.notify(config)
    end
    return Notifications.notify({ Title = config, Description = description, Type = kind })
end

function Library:PreviewNotifications()
    local types = { "Success", "Error", "Warning", "Info" }
    for index, kind in ipairs(types) do
        task.delay((index - 1) * 0.35, function()
            Notifications.notify({ Type = kind, Title = kind .. " notification", Description = "This is a " .. string.lower(kind) .. " toast. Hover to pause, click to dismiss.", Duration = 4 })
        end)
    end
end

function Library:PreviewSounds()
    local names = Sound.eventNames()
    for index, name in ipairs(names) do
        task.delay((index - 1) * 0.3, function()
            Sound.play(name)
            Notifications.notify({ Type = "Info", Title = "Sound: " .. name, Duration = 1 })
        end)
    end
end

--------------------------------------------------------------------------------
-- Configs
--------------------------------------------------------------------------------

local function configCount(flags)
    local count = 0
    for _ in pairs(flags) do count = count + 1 end
    return count
end

function Library:SaveConfig(name)
    name = Util.sanitize(name or "default")
    local flags = Registry.snapshot()
    local ok = Config.save(name, {
        _meta = { version = VERSION, hub = Config.HubName, saved = os.time() },
        flags = flags,
    })
    Notifications.notify({
        Type = ok and "Success" or "Error",
        Title = ok and "Config saved" or "Could not save config",
        Description = ok and ('"%s" stored %d values'):format(name, configCount(flags)) or "The executor blocked file access.",
        Duration = 3,
    })
    return ok
end

function Library:LoadConfig(name)
    name = Util.sanitize(name or "default")
    local data = Config.load(name)
    if not data or type(data.flags) ~= "table" then
        Notifications.notify({ Type = "Error", Title = "Config not found", Description = ('"%s" does not exist'):format(name), Duration = 3 })
        return false
    end
    local applied = Registry.apply(data.flags)
    Notifications.notify({ Type = "Success", Title = "Config loaded", Description = ('"%s" restored %d values'):format(name, applied), Duration = 3 })
    return true
end

function Library:DeleteConfig(name)
    name = Util.sanitize(name or "default")
    Config.delete(name)
    Notifications.notify({ Type = "Info", Title = "Config deleted", Description = ('"%s" was removed'):format(name), Duration = 2.5 })
    return true
end

function Library:GetConfigs()
    return Config.list()
end

-- Returns the current values as a JSON string. With copy = true the JSON is
-- also copied to the clipboard when the executor supports it.
function Library:ExportConfig(copy)
    local payload = { _meta = { version = VERSION, hub = Config.HubName, saved = os.time() }, flags = Registry.snapshot() }
    local ok, json = pcall(HttpService.JSONEncode, HttpService, payload)
    if not ok then return nil end
    if copy then
        local clip = setclipboard or toclipboard
        local copied = type(clip) == "function" and pcall(clip, json) or false
        Notifications.notify({ Type = copied and "Success" or "Info", Title = copied and "Copied to clipboard" or "Export", Description = copied and "Paste the JSON anywhere to back it up." or json, Duration = copied and 3 or 10 })
    end
    return json
end

function Library:ImportConfig(json)
    if type(json) ~= "string" or json == "" then
        Notifications.notify({ Type = "Error", Title = "Import failed", Description = "The JSON string is empty.", Duration = 3 })
        return false
    end
    local ok, payload = pcall(HttpService.JSONDecode, HttpService, json)
    local flags = ok and type(payload) == "table" and payload.flags or nil
    if type(flags) ~= "table" then
        Notifications.notify({ Type = "Error", Title = "Import failed", Description = "The JSON could not be read.", Duration = 3 })
        return false
    end
    local applied = Registry.apply(flags)
    Notifications.notify({ Type = "Success", Title = "Import complete", Description = ("%d values restored"):format(applied), Duration = 3 })
    return true
end

--------------------------------------------------------------------------------
-- Flags
--------------------------------------------------------------------------------

function Library:GetValue(flag)
    local element = Registry.get(flag)
    if element then return element:GetValue() end
    return self.Flags[flag]
end

function Library:SetValue(flag, value)
    local element = Registry.get(flag)
    if element then
        element:SetValue(value, false)
        return true
    end
    return false
end

--------------------------------------------------------------------------------
-- Live customization
--------------------------------------------------------------------------------

function Library:SetTheme(mode)
    self.Settings.Theme = mode == "Light" and "Light" or "Dark"
    Theme.setMode(self.Settings.Theme)
    self:_saveSettings()
end

function Library:SetAccent(accent)
    if Util.isColor(accent) then
        self.Settings.Accent = "Custom"
        self.Settings.AccentColor = { math.floor(accent.R * 255 + 0.5), math.floor(accent.G * 255 + 0.5), math.floor(accent.B * 255 + 0.5) }
    else
        self.Settings.Accent = tostring(accent)
    end
    Theme.setAccent(accent)
    self:_saveSettings()
end

function Library:SetFont(name)
    self.Settings.Font = name
    Theme.setFont(name)
    self:_saveSettings()
end

function Library:SetAnimationSpeed(multiplier)
    self.Settings.AnimSpeed = Util.clamp(tonumber(multiplier) or 1, 0.25, 3)
    Anim.Speed = self.Settings.AnimSpeed
    self:_saveSettings()
end

function Library:SetVolume(volume)
    self.Settings.Volume = Util.clamp(tonumber(volume) or 0.5, 0, 1)
    Sound.Volume = self.Settings.Volume
    self:_saveSettings()
end

function Library:SetSoundsEnabled(enabled)
    self.Settings.Sounds = enabled and true or false
    Sound.Enabled = self.Settings.Sounds
    self:_saveSettings()
end

-- Library:SetSound("Click", "rbxassetid://123456", 1.1, 0.8)
function Library:SetSound(event, id, speed, volume)
    return Sound.set(event, id, speed, volume)
end

function Library:GetSound(event)
    return Sound.get(event)
end

function Library:SetNotificationDefaults(defaults)
    if type(defaults) ~= "table" then return end
    if tonumber(defaults.Duration) then
        self.Settings.NotifDuration = tonumber(defaults.Duration)
        Notifications.Duration = self.Settings.NotifDuration
    end
    if Notifications.Positions[defaults.Position] then
        self.Settings.NotifPosition = defaults.Position
        Notifications.Position = defaults.Position
    end
    if defaults.Sound ~= nil then
        self.Settings.NotifSound = defaults.Sound and true or false
        Notifications.Sound = self.Settings.NotifSound
    end
    self:_saveSettings()
end

function Library:SetUIScale(scale)
    self.Settings.UIScale = Util.clamp(tonumber(scale) or 1, 0.5, 2)
    for window in pairs(self.Windows) do
        if not window._destroyed then
            window:_updateScale()
            window:_relayout()
        end
    end
    self:_saveSettings()
end

function Library:SetWindowTransparency(transparency)
    self.Settings.WindowTransparency = Util.clamp(tonumber(transparency) or 0, 0, 0.7)
    Theme.apply()
    self:_saveSettings()
end

function Library:SetBlur(enabled, size)
    self.Settings.Blur = enabled and true or false
    if tonumber(size) then self.Settings.BlurSize = tonumber(size) end
    self:_updateBlur()
    self:_saveSettings()
end

-- Exposed for advanced users and tooling.
Library.Theme = Theme
Library.Anim = Anim
Library.Sound = Sound
Library.Notifications = Notifications
Library.Config = Config

-- Make the library reachable from other scripts (getgenv().StudUI) when the
-- executor provides a shared global environment.
-- Register globally. Re-executing the script replaces a stale instance
-- instead of stacking a second copy of the interface.
pcall(function()
    if type(getgenv) == "function" then
        local shared = getgenv()
        if type(shared) == "table" then
            local previous = shared.StudUI
            if type(previous) == "table" and previous ~= Library
                and type(previous.Unload) == "function" and previous._unloaded ~= true then
                pcall(previous.Unload, previous)
            end
            shared.StudUI = Library
        end
    end
end)

return Library
