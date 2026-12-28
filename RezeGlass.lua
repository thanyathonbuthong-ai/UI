--[[
    RezeGlass.lua v2 — Library UI สำหรับ Roblox
    พอร์ต UI จาก Reze Glass 1.1 (C++ / Dear ImGui) แบบ 1:1
    เรนเดอร์ด้วย Roblox Instance GUI (Frame/UICorner/UIGradient/UIStroke/TweenService)
    + ไอคอน Lucide สไตล์ iOS — คมชัด สวย เบากว่า Drawing API มาก

    การใช้งาน:
        local RezeGlass = loadstring(readfile("RezeGlass.lua"))()
        local window = RezeGlass.Create({})

    ต้องรันใน Roblox client (executor) — ใช้ UserInputService/TweenService มาตรฐาน
]]

local VERSION = "1.1-gui"

-- ============================== utils ==============================

local function clamp(x, a, b)
    if x < a then return a end
    if x > b then return b end
    return x
end

local function unit(x) return clamp(x, 0, 1) end
local function lerp(a, b, t) return a + (b - a) * t end

local function smooth(x)
    x = unit(x)
    return x * x * (3 - 2 * x)
end

local function outCubic(x)
    x = 1 - unit(x)
    return 1 - x * x * x
end

local function wrap(k, n)
    if n == nil then n = 6 end
    return (k % n + n) % n
end

local function rgb(r, g, b) return Color3.new(r / 255, g / 255, b / 255) end

local function hsvToRgb(h, s, v)
    if s <= 0 then return v, v, v end
    h = h * 6
    local i = math.floor(h)
    local f = h - i
    local p = v * (1 - s)
    local q = v * (1 - s * f)
    local t = v * (1 - s * (1 - f))
    i = i % 6
    if i == 0 then return v, t, p
    elseif i == 1 then return q, v, p
    elseif i == 2 then return p, v, t
    elseif i == 3 then return p, q, v
    elseif i == 4 then return t, p, v
    else return v, p, q end
end

local function rgbToHsv(r, g, b)
    local mx = math.max(r, g, b)
    local mn = math.min(r, g, b)
    local d = mx - mn
    local h
    if d == 0 then h = 0
    elseif mx == r then h = ((g - b) / d) % 6
    elseif mx == g then h = (b - r) / d + 2
    else h = (r - g) / d + 4 end
    local s
    if mx == 0 then s = 0 else s = d / mx end
    return h / 6, s, mx
end

local function hsvColor(h, s, v)
    local r, g, b = hsvToRgb(h, s, v)
    return rgb(r * 255, g * 255, b * 255)
end

-- ============================== services ==============================

local Services
Services = setmetatable({}, {__index = function(_, name)
    local ok, s = pcall(game.GetService, game, name)
    if ok then Services[name] = s end
    return s
end})

local TweenService = Services.TweenService
local UserInputService = Services.UserInputService
local RunService = Services.RunService
local Lighting = Services.Lighting

-- ============================== theme ==============================

local WHITE = rgb(250, 248, 255)
local BODY = rgb(230, 228, 237)
local SOFT = rgb(183, 181, 192)
local INK = rgb(16, 14, 21)
local BLACK = Color3.new(0, 0, 0)
local LILAC = rgb(192, 123, 228)

local FONT = Enum.Font.Gotham
local FONT_MEDIUM = Enum.Font.GothamMedium
local FONT_BOLD = Enum.Font.GothamBold

local CORNER = 36      -- รัศมีมุมหน้าต่าง
local CARD_R = 21      -- รัศมีมุมการ์ด/ป็อปอัป
local INPUT_R = 13     -- รัศมีมุมช่องอินพุต

-- ============================== lucide icons ==============================

local ICONS = {
    Movement = "rbxassetid://116138709011735",        -- move
    Profiles = "rbxassetid://81973586053257",          -- layers
    Hotkeys = "rbxassetid://121474456068237",         -- keyboard
    Aimbot = "rbxassetid://134242818164054",          -- crosshair
    Triggerbot = "rbxassetid://130551565616516",      -- zap
    Visuals = "rbxassetid://100033680381365",         -- eye
    Search = "rbxassetid://121018724060431",
    Bell = "rbxassetid://97392696311902",
    Gear = "rbxassetid://80758916183665",             -- settings
    Support = "rbxassetid://124560466474914",         -- info
    YouTube = "rbxassetid://135609604299893",         -- play
    Discord = "rbxassetid://83881670383280",          -- message-square
    TikTok = "rbxassetid://113343203848535",          -- music
    Pulse = "rbxassetid://94212016861936",            -- activity
    Shield = "rbxassetid://110987169760162",
    Bolt = "rbxassetid://102881251417484",
    Clock = "rbxassetid://121808839832144",
    Range = "rbxassetid://73085922906397",            -- maximize-2
    Mouse = "rbxassetid://73096068864710",
    Sliders = "rbxassetid://85538382643347",
    Filter = "rbxassetid://108829540827529",           -- funnel
    Flag = "rbxassetid://78183383236196",
    Stars = "rbxassetid://138635884129147",            -- sparkles
    Check = "rbxassetid://93898873302694",
    Down = "rbxassetid://134243273101015",
    Left = "rbxassetid://73780377692148",
    Close = "rbxassetid://110786993356448",           -- x
    Minus = "rbxassetid://118026365011536",
    Reset = "rbxassetid://110116685948665",           -- rotate-ccw
    Palette = "rbxassetid://86350350950064",
    Pin = "rbxassetid://120978111007514",
    Save = "rbxassetid://93898873302694",
    Copy = "rbxassetid://93898873302694",
}

-- ============================== catalog ==============================

local Catalog = {}

Catalog.Pages = {
    {name = "Movement",   description = "Adjust movement and control response.",        middleTab = "Controls",  icon = "Movement"},
    {name = "Profiles",   description = "Manage features for each profile.",            middleTab = "Switching",  icon = "Profiles"},
    {name = "Hotkeys",    description = "Configure activation keys and input behavior.", middleTab = "Bindings",   icon = "Hotkeys"},
    {name = "Aimbot",     description = "Customize the aim preview and its motion.",    middleTab = "Tracking",   icon = "Aimbot"},
    {name = "Triggerbot", description = "Control the response and activation timing.",   middleTab = "Timing",     icon = "Triggerbot"},
    {name = "Visuals",    description = "Player overlays and visual feedback.",         middleTab = "Overlay",    icon = "Visuals"},
}

Catalog.Cards = {
    { -- Movement (0)
        {title = "Movement input",       tag = "Controls",  description = "Choose which controls appear in the preview.",         icon = "Movement", kind = "Filter",   enabled = true},
        {title = "Smooth transitions",   tag = "Response", description = "Adjust how quickly the direction indicator turns.",   icon = "Pulse",    kind = "Response", enabled = true},
        {title = "Direction indicator",  tag = "Display",  description = "Show the current direction beside the movement pad.",  icon = "Range",   kind = "Display",  enabled = true},
        {title = "Input history",        tag = "History",  description = "Keep recent directions visible on the timeline.",      icon = "Clock",   kind = "Timing",   enabled = false},
        {title = "Activation binding",   tag = "Input",    description = "Assign a shortcut and choose Hold or Toggle.",        icon = "Mouse",   kind = "Binding",  enabled = true},
        {title = "Input threshold",      tag = "Limits",   description = "Set the smallest movement the preview will show.",   icon = "Sliders", kind = "Limits",   enabled = false},
        {title = "Center dead zone",     tag = "Filter",   description = "Ignore small changes near the center of the pad.",   icon = "Filter",  kind = "Filter",   enabled = true},
        {title = "Return to center",     tag = "Response", description = "Set how quickly the indicator moves back to rest.",    icon = "Reset",   kind = "Response", enabled = true},
        {title = "Speed readout",        tag = "Display",  description = "Show a numeric value next to the speed bar.",         icon = "Pulse",   kind = "Display",  enabled = false},
        {title = "Motion trail",         tag = "Trace",    description = "Fade older positions as the indicator moves.",        icon = "Stars",   kind = "Response", enabled = false},
        {title = "Idle timeout",         tag = "Timing",   description = "Hide the pad after a period of inactivity.",          icon = "Clock",   kind = "Timing",   enabled = true},
        {title = "Reset shortcut",       tag = "Input",    description = "Pick a key to clear the movement timeline.",          icon = "Hotkeys", kind = "Binding",  enabled = false},
    },
    { -- Profiles (1)
        {title = "Profile selection",     tag = "Profiles",   description = "Choose a profile for the current layout.",           icon = "Profiles", kind = "Filter",   enabled = true},
        {title = "Shared settings",       tag = "Defaults",   description = "Choose which settings carry over between profiles.", icon = "Sliders",  kind = "Filter",   enabled = true},
        {title = "Remember last profile", tag = "Filter",     description = "Reopen the last profile and confirm changes.",       icon = "Visuals",  kind = "Filter",   enabled = true},
        {title = "Favorites first",       tag = "Priority",  description = "Keep pinned profiles at the top of the list.",      icon = "Stars",    kind = "Filter",   enabled = true},
        {title = "Profile priority",      tag = "Range",     description = "Set the priority of this profile.",                  icon = "Flag",     kind = "Limits",   enabled = true},
        {title = "Activation binding",   tag = "Input",      description = "Assign a shortcut and choose Hold or Toggle.",        icon = "Mouse",    kind = "Binding",  enabled = true},
        {title = "Switch delay",         tag = "Smoothing", description = "Wait before switching when the selection changes.",  icon = "Pulse",    kind = "Timing",   enabled = true},
        {title = "Profile blending",     tag = "Switching", description = "Adjust the transition between two profiles.",        icon = "Gear",     kind = "Response", enabled = true},
        {title = "Profile badge",        tag = "Display",   description = "Show the active profile in the header.",               icon = "Pin",      kind = "Display",  enabled = false},
        {title = "Switch notification",  tag = "Alerts",    description = "Choose how long the profile name stays visible.",    icon = "Bell",     kind = "Timing",   enabled = false},
        {title = "Profile transition",    tag = "Timing",   description = "Adjust how long the profile change takes.",           icon = "Pulse",    kind = "Timing",   enabled = true},
        {title = "Previous profile",     tag = "Shortcut",  description = "Set a key to return to the last profile.",            icon = "Hotkeys",  kind = "Binding",  enabled = false},
    },
    { -- Hotkeys (2)
        {title = "Quick activation",      tag = "Activation", description = "Choose when shortcuts are active.",                 icon = "Hotkeys",  kind = "Limits",   enabled = true},
        {title = "Hold response",        tag = "Response",   description = "Adjust how the interface responds to held inputs.", icon = "Pulse",    kind = "Response", enabled = true},
        {title = "Check input state",    tag = "State",      description = "Choose which conditions allow a shortcut to run.", icon = "Gear",      kind = "Filter",   enabled = false},
        {title = "Prefer primary binding", tag = "Priority", description = "Set which key takes precedence when bindings overlap.", icon = "Sliders", kind = "Filter",   enabled = true},
        {title = "Activation threshold", tag = "Range",      description = "Set the threshold for analog input.",               icon = "Range",     kind = "Limits",   enabled = false},
        {title = "Activation binding",   tag = "Keybind",    description = "Assign the key and choose Hold or Toggle.",         icon = "Mouse",    kind = "Binding",  enabled = false},
        {title = "Key repeat",           tag = "Timing",     description = "Set the delay between repeated keystrokes.",        icon = "Pulse",    kind = "Timing",   enabled = false},
        {title = "Chord window",         tag = "Timing",     description = "Set how far apart the keys in a shortcut can be pressed.", icon = "Clock", kind = "Timing",   enabled = true},
        {title = "Conflict warning",     tag = "Alerts",     description = "Flag shortcuts that share the same key.",           icon = "Bell",     kind = "Filter",   enabled = true},
        {title = "Shortcut hints",      tag = "Display",    description = "Show the assigned keys next to their actions.",      icon = "Hotkeys",  kind = "Display",  enabled = true},
        {title = "Release delay",        tag = "Response",   description = "Keep the active state briefly after a key is released.", icon = "Clock",  kind = "Timing",   enabled = false},
        {title = "Clear all bindings",   tag = "Reset",      description = "Choose a shortcut to reset the current bindings.",   icon = "Reset",    kind = "Binding",  enabled = false},
    },
    { -- Aimbot (3)
        {title = "Aim preview",          tag = "Preview",    description = "Choose which guides appear in the preview.",          icon = "Aimbot",   kind = "Display",  enabled = true},
        {title = "Adaptive smoothing",   tag = "Response",   description = "Adjust the motion of the preview marker.",            icon = "Pulse",    kind = "Response", enabled = true},
        {title = "Distance filter",      tag = "Range",      description = "Limit the distance shown on the preview scale.",      icon = "Filter",   kind = "Limits",   enabled = true},
        {title = "Activation binding",   tag = "Input",      description = "Assign a shortcut and choose Hold or Toggle.",        icon = "Mouse",    kind = "Binding",  enabled = false},
        {title = "Tracking circle",     tag = "Display",    description = "Set the color and size of the guide circle.",         icon = "Range",    kind = "Display",  enabled = true},
        {title = "Marker priority",      tag = "Priority",   description = "Choose which marker appears above the others.",      icon = "Flag",     kind = "Filter",   enabled = true},
        {title = "Transition speed",     tag = "Motion",     description = "Set how quickly the highlight changes position.",     icon = "Pulse",    kind = "Response", enabled = true},
        {title = "Focus duration",       tag = "Timing",     description = "Set how long the selected marker stays highlighted.", icon = "Clock",    kind = "Timing",   enabled = false},
        {title = "Center dot",           tag = "Crosshair", description = "Show a small point at the center of the guide.",      icon = "Aimbot",   kind = "Display",  enabled = false},
        {title = "Preview scale",        tag = "Range",      description = "Set the minimum and maximum size of the preview.",    icon = "Sliders",  kind = "Limits",   enabled = true},
        {title = "Show labels",          tag = "Display",    description = "Display short labels beside the markers.",           icon = "Visuals",  kind = "Display",  enabled = false},
        {title = "Reset preview",        tag = "Shortcut",   description = "Choose a key to recenter the guide.",                 icon = "Reset",    kind = "Binding",  enabled = false},
    },
    { -- Triggerbot (4)
        {title = "Activation preview",  tag = "Preview",   description = "Choose the states shown on the timing diagram.",     icon = "Triggerbot", kind = "Display", enabled = true},
        {title = "Input sequence",     tag = "Filter",    description = "Select which inputs appear on the timeline.",         icon = "Filter",     kind = "Filter",  enabled = true},
        {title = "Distance filter",     tag = "Range",     description = "Set the maximum distance for activation.",            icon = "Flag",       kind = "Limits",  enabled = true},
        {title = "Activation binding", tag = "Input",     description = "Assign the key and select Hold or Toggle.",           icon = "Mouse",      kind = "Binding", enabled = true},
        {title = "Burst timing",       tag = "Timing",    description = "Adjust spacing between pulses in a sequence.",        icon = "Pulse",      kind = "Timing",  enabled = true},
        {title = "Cooldown window",     tag = "Timing",    description = "Set a minimum pause between two activations.",       icon = "Clock",      kind = "Timing",  enabled = true},
        {title = "Input debounce",     tag = "Input",     description = "Ignore repeated inputs that arrive too close together.", icon = "Shield",   kind = "Timing",  enabled = false},
        {title = "Re-arm delay",        tag = "Recovery",  description = "Set the delay before the indicator is ready again.",  icon = "Reset",      kind = "Timing",  enabled = true},
        {title = "Ready indicator",     tag = "Display",  description = "Change the color of the ready state.",                icon = "Bolt",      kind = "Display", enabled = true},
        {title = "Pulse fade",         tag = "Response",  description = "Tune the fade after each input pulse.",               icon = "Pulse",     kind = "Response", enabled = false},
        {title = "Event history",      tag = "History",   description = "Limit the number of events shown on the timeline.",   icon = "Sliders",    kind = "Limits",  enabled = false},
        {title = "Reset on release",   tag = "State",     description = "Return the preview to idle when the key is released.", icon = "Reset",     kind = "Filter",  enabled = true},
    },
    { -- Visuals (5)
        {title = "Player overlay",         tag = "Primary module", description = "Choose what the player overlay displays.",  icon = "Visuals", kind = "Display",  enabled = true},
        {title = "Adaptive sizing",       tag = "Adaptive",  description = "Tune overlay appearance as targets move.",          icon = "Pulse",   kind = "Response", enabled = true},
        {title = "Visible players only",   tag = "Filter",    description = "Choose the conditions for showing a player label.", icon = "Visuals", kind = "Filter",   enabled = true},
        {title = "Highlight local target", tag = "Priority", description = "Choose which marker gets the highlight color.",     icon = "Sliders",  kind = "Filter",  enabled = false},
        {title = "Render limit",           tag = "Range",     description = "Set how far the player overlay reaches.",           icon = "Range",   kind = "Limits",   enabled = true},
        {title = "Activation binding",    tag = "Input",      description = "Assign the key and select Hold or Toggle.",         icon = "Mouse",   kind = "Binding",  enabled = false},
        {title = "Label scale",           tag = "Overlay",   description = "Adjust the size of names and distance labels.",      icon = "Pulse",   kind = "Response", enabled = true},
        {title = "Health bar size",        tag = "Overlay",   description = "Set the thickness of each player's health bar.",    icon = "Gear",    kind = "Display",  enabled = true},
        {title = "Distance fade",         tag = "Range",     description = "Fade distant labels as they approach the render limit.", icon = "Filter", kind = "Response", enabled = false},
        {title = "Edge indicators",       tag = "Display",   description = "Show a marker when a label leaves the preview area.", icon = "Range", kind = "Display",  enabled = true},
        {title = "Label duration",        tag = "Timing",    description = "Set how long a highlighted label stays visible.",    icon = "Clock",   kind = "Timing",  enabled = false},
        {title = "Color palette",         tag = "Color",     description = "Choose a tint for icons, outlines and labels.",       icon = "Palette", kind = "Display",  enabled = true},
    },
}

local MODES = {"Hold key", "Toggle key", "While aiming", "Always"}
local MODULES = {"Aim assistance", "Player overlay", "Movement", "Input timing", "Hotkeys"}
-- ============================== instance helpers ==============================

local function new(class, props, parent)
    local inst = Instance.new(class)
    if props then
        for k, v in pairs(props) do
            if k ~= "Parent" then inst[k] = v end
        end
    end
    if parent then inst.Parent = parent end
    return inst
end

local function corner(inst, r)
    return new("UICorner", {CornerRadius = UDim.new(0, r or 0)}, inst)
end

local function stroke(inst, color, transparency, thickness)
    return new("UIStroke", {
        Color = color, Transparency = transparency or 0,
        Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, inst)
end

-- ไอคอน Lucide (รูปขาว) ย้อมสีด้วย ImageColor3
local function icon(parent, name, x, y, size, color, transparency, anchor)
    if not ICONS[name] then return nil end
    return new("ImageLabel", {
        Name = "Icon_" .. name,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(x, y),
        AnchorPoint = anchor or Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(size, size),
        Image = ICONS[name],
        ImageColor3 = color or BODY,
        ImageTransparency = transparency or 0,
        ScaleType = Enum.ScaleType.Fit,
    }, parent)
end

-- ข้อความ: cy คือกึ่งกลางแนวตั้ง (เหมือนฟังก์ชัน text ของต้นฉบับ)
local function text(parent, str, x, cy, size, color, opts)
    opts = opts or {}
    return new(opts.button and "TextButton" or "TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(x, cy),
        AnchorPoint = Vector2.new(opts.align or 0, 0.5),
        Size = UDim2.new(opts.sizeX or UDim.new(0, 0), opts.sizeY or UDim.new(1, 0)),
        AutomaticSize = opts.autosize and Enum.AutomaticSize.X or nil,
        Text = str,
        TextColor3 = color,
        Font = opts.bold and FONT_BOLD or (opts.medium and FONT_MEDIUM or FONT),
        TextSize = size,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = opts.wrap or false,
        TextTransparency = opts.transparency or 0,
        RichText = false,
        LayoutOrder = opts.order or 0,
    }, parent)
end

local function tween(inst, time, props, style, dir)
    local t = TweenService:Create(inst, TweenInfo.new(
        time or .2, style or Enum.EasingStyle.Quint,
        dir or Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

-- ปุ่มแบบมี hover (จางลงเล็กน้อยเมื่อชี้) + คลิกได้
local function hoverButton(parent, x, y, w, h, cornerR, bg, transparency, onClick, opts)
    opts = opts or {}
    local btn = new("TextButton", {
        Name = opts.name or "Btn",
        BackgroundColor3 = bg or BLACK,
        BackgroundTransparency = transparency or 1,
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(w, h),
        Text = "",
        AutoButtonColor = false,
    }, parent)
    if cornerR and cornerR > 0 then corner(btn, cornerR) end
    local base = transparency or 1
    local function setHover(on)
        if opts.strokeRef then
            tween(opts.strokeRef, .12, {Transparency = on and .5 or .05})
        end
        if bg then
            tween(btn, .12, {BackgroundTransparency = on and math.max(0, base - .06) or base})
        end
    end
    btn.MouseEnter:Connect(function() setHover(true) end)
    btn.MouseLeave:Connect(function() setHover(false) end)
    if onClick then
        btn.MouseButton1Click:Connect(function()
            if opts.enabled == false then return end
            onClick(btn)
        end)
    end
    return btn
end

-- พื้นกระจก: violet diagonal gradient + sheen + vignette (สวยแบบ iOS)
local function buildGlass(win)
    local frost = new("Frame", {
        Name = "Frost",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = rgb(44, 46, 53),
        BorderSizePixel = 0,
    }, win)
    new("UIGradient", {
        Rotation = 96,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, rgb(62, 68, 79)),
            ColorSequenceKeypoint.new(.28, rgb(52, 56, 64)),
            ColorSequenceKeypoint.new(.62, rgb(42, 44, 50)),
            ColorSequenceKeypoint.new(1, rgb(24, 25, 30)),
        }),
    }, frost)
    -- เฉดฟ้าอุ่นด้านบน (โคมไฟของต้นฉบับ)
    local horizon = new("Frame", {
        Size = UDim2.new(1, 0, .62, 0),
        BackgroundColor3 = rgb(150, 170, 196),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, frost)
    new("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(1, 1, 1)),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, .84),
            NumberSequenceKeypoint.new(.5, .95),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, horizon)
    -- แสง warm มุมบนซ้าย
    local warm = new("Frame", {
        Position = UDim2.new(0, 0, 0, 0),
        Size = UDim2.new(.4, 0, .35, 0),
        BackgroundColor3 = rgb(120, 90, 70),
        BackgroundTransparency = 1,
    }, frost)
    new("UIGradient", {
        Rotation = 115,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, .82),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, warm)
    -- เงามืดด้านล่าง (silhouettes)
    local shade = new("Frame", {
        Position = UDim2.new(0, 0, .45, 0),
        Size = UDim2.new(1, 0, .55, 0),
        BackgroundColor3 = rgb(10, 11, 13),
        BackgroundTransparency = 1,
    }, frost)
    new("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(1, .72),
        }),
    }, shade)
    return frost
end
-- ============================== state ==============================
-- สถานะเดียวกับ Model ของต้นฉบับ (แอนิเมชัน/การ์ด/หน้า) แต่ sync กับ GUI แทนการวาดใหม่ทุกเฟรม

local function colmix3(a, b, t)
    return Color3.new(lerp(a.R, b.R, t), lerp(a.G, b.G, t), lerp(a.B, b.B, t))
end

local atan2 = math.atan2 or function(y, x) return math.atan(y, x) end

local function newValues(card)
    local v = {}
    v.enabled = card.enabled or false
    v.flags = {true, false, true, true, false, false, false, true}
    v.value = {.18, .68, .6, .8, .3, .62, .72, .41}
    if card.kind == "Response" then
        v.value = {.72, .73, .69, .34, .22, .33, .87, .44}
    end
    v.hue, v.saturation, v.light, v.alpha = .946, .88, .96, 1
    v.mode = 2
    v.modules = 7
    v.key = nil
    return v
end

local function newState()
    local s = {}
    s.now = {page = 2, tab = 0, focus = -1, expanded = false, expand = 0, scroll = 0, scrollTo = 0}
    s.data = {}
    for p = 1, 6 do
        s.data[p] = {}
        for i = 1, 12 do
            s.data[p][i] = newValues(Catalog.Cards[p][i])
        end
    end
    s.target, s.start, s.position = 2, 2, 2
    s.travel, s.transition = 1, 1
    s.tabX, s.tabW = 797, 90
    s.transparency = .14          -- glass intensity (0..0.34)
    s.motion = true
    s.time = 0
    s.log = {}
    s.query, s.result, s.count = "", 0, 0
    s.matching = {}
    s.info = ""
    s.popup = nil
    s.popupKind = nil
    s.bindingCard = nil
    s.request = "none"
    s.navWheel = 0
    return s
end

local function note(s, msg)
    table.insert(s.log, 1, msg)
    if #s.log > 5 then table.remove(s.log) end
end

-- ============================== window shell ==============================

local W = {}
local windows = {}

local function buildWindow(opts)
    local win = setmetatable({}, {__index = W})
    win.options = opts or {}
    win.state = newState()
    win.accent = LILAC
    win.connections = {}
    win.cardRefs = {}
    win.pageGroups = {}
    win.expandedCard = nil
    win.visible = true

    local camera = workspace.CurrentCamera
    local vw, vh = camera.ViewportSize.X, camera.ViewportSize.Y
    win.scale = clamp(math.min(vw / 1040, vh / 696, win.options.MaxScale or 1), .3, 3)
    if win.options.Scale then win.scale = clamp(win.options.Scale, .3, 3) end
    if win.options.Position then
        win.ox, win.oy = win.options.Position.X, win.options.Position.Y
    else
        win.ox = (vw - 1040 * win.scale) / 2
        win.oy = (vh - 696 * win.scale) / 2
    end

    local gui = new("ScreenGui", {
        Name = "RezeGlass",
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        DisplayOrder = 999999,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    gui.Parent = (gethui and gethui() or game:GetService("CoreGui"))
    win.gui = gui

    local root = new("Frame", {
        Name = "Window",
        Position = UDim2.fromOffset(win.ox, win.oy),
        Size = UDim2.fromOffset(1040, 696),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, gui)
    corner(root, CORNER)
    win.root = root
    new("UIScale", {Scale = win.scale}, root)

    buildGlass(root)
    stroke(root, WHITE, .883, 1)

    -- เบลอเกมข้างหลัง (glass ของจริงแบบ Roblox)
    if win.options.Blur ~= false and Lighting then
        win.blur = new("BlurEffect", {Name = "RezeGlassBlur", Size = 6}, Lighting)
    end

    -- แถบหัว/ท้าย (โดนหน้าต่างปัดมุมโค้งให้อัตโนมัติ = RoundCornersTop/Bottom)
    local top = new("Frame", {
        Size = UDim2.new(1, 0, 0, 53),
        BackgroundColor3 = BLACK,
        BackgroundTransparency = .762,
        BorderSizePixel = 0,
    }, root)
    new("Frame", {
        Position = UDim2.new(0, 6, 0, 52),
        Size = UDim2.new(1, -12, 0, 1),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = .967,
        BorderSizePixel = 0,
    }, top)
    local bottom = new("Frame", {
        Position = UDim2.new(0, 0, 0, 646),
        Size = UDim2.new(1, 0, 1, -646),
        BackgroundColor3 = BLACK,
        BackgroundTransparency = .80,
        BorderSizePixel = 0,
    }, root)
    new("Frame", {
        Position = UDim2.new(0, 6, 0, 0),
        Size = UDim2.new(1, -12, 0, 1),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = .975,
        BorderSizePixel = 0,
    }, bottom)

    win:buildRail()
    win:buildHeader()
    win:buildHeading()
    win:buildFooter()
    win:buildContent()
    win:bindInput()
    win:startLoop()
    windows[#windows + 1] = win
    return win
end

-- ============================== chrome: rail ==============================

function W.buildRail(win)
    local rail = new("Frame", {
        Name = "Rail",
        Position = UDim2.fromOffset(2, 55),
        Size = UDim2.fromOffset(265, 585),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
    }, win.root)
    win.rail = rail

    -- ส่วนโค้ง arc (122 เส้น) สร้างครั้งเดียว
    for i = 0, 121 do
        local p = -.38 + i * .00745
        local q = p + .00737
        local y1, y2 = 291 + 636 * math.sin(p), 291 + 636 * math.sin(q)
        local x1, x2 = 817 - 636 * math.cos(p), 817 - 636 * math.cos(q)
        local opacity = unit((y1 - 66) / 63) * unit((600 - y1) / 73)
        if opacity > .02 then
            local mx, my = (x1 + x2) / 2, (y1 + y2) / 2
            local len = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2) + 1.3
            local deg = math.deg(atan2(y2 - y1, x2 - x1))
            new("Frame", {
                Position = UDim2.fromOffset(mx, my),
                AnchorPoint = Vector2.new(.5, .5),
                Size = UDim2.fromOffset(len, 1.3),
                Rotation = deg,
                BackgroundColor3 = WHITE,
                BackgroundTransparency = 1 - .22 * opacity,
                BorderSizePixel = 0,
            }, rail)
            if i % 3 == 0 then
                local dot = new("Frame", {
                    Position = UDim2.fromOffset(x1, y1),
                    AnchorPoint = Vector2.new(.5, .5),
                    Size = UDim2.fromOffset(3.3, 3.3),
                    BackgroundColor3 = win.accent,
                    BackgroundTransparency = 1 - .35 * opacity,
                    BorderSizePixel = 0,
                }, rail)
                corner(dot, 2)
            end
        end
    end

    -- ป้ายหน้า 6 ชิ้น + จุด marker
    win.railPills = {}
    for i = 0, 5 do
        local page = Catalog.Pages[i + 1]
        local pill = new("TextButton", {
            Name = "Nav" .. page.name,
            BackgroundColor3 = colmix3(win.accent, WHITE, .16),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
        }, rail)
        corner(pill, 21)
        local ic = icon(pill, page.icon, 0, 22, 19, BODY)
        local label = text(pill, page.name, 0, 22, 20, BODY, {align = 1})
        label.TextXAlignment = Enum.TextXAlignment.Right
        label.TextTruncate = Enum.TextTruncate.AtEnd
        label.Size = UDim2.new(0, 90, 0, 22)
        win.railPills[i + 1] = {frame = pill, icon = ic, label = label, idx = i}
        pill.MouseButton1Click:Connect(function()
            win:railClick(i)
        end)
    end
    local marker = new("Frame", {
        Position = UDim2.fromOffset(171, 288),
        Size = UDim2.fromOffset(20, 6),
        BackgroundColor3 = colmix3(win.accent, WHITE, .18),
        BackgroundTransparency = .05,
        BorderSizePixel = 0,
    }, rail)
    corner(marker, 4)
    win.railMarker = marker
end

-- ============================== chrome: header ==============================

function W.buildHeader(win)
    text(win.root, "Features", 31, 26, 17, BODY, {transparency = .14})
    text(win.root, "/", 110, 26, 17, SOFT, {transparency = .4})
    win.crumbPage = text(win.root, Catalog.Pages[3].name, 132, 26, 17, BODY, {})

    local box = new("TextButton", {
        Position = UDim2.fromOffset(664, 10),
        Size = UDim2.fromOffset(261, 33),
        BackgroundColor3 = BLACK,
        BackgroundTransparency = .67,
        Text = "",
        AutoButtonColor = false,
    }, win.root)
    corner(box, 16)
    win.searchBox = box
    win.searchStroke = stroke(box, WHITE, .956)
    icon(box, "Search", 18, 16, 15, BODY)
    win.searchMirror = text(win.root, "", 700, 26, 17, SOFT, {})
    win.searchMirror.TextTruncate = Enum.TextTruncate.AtEnd
    win.searchMirror.Size = UDim2.new(0, 210, 0, 17)
    box.MouseButton1Click:Connect(function()
        win:openSearch()
    end)

    for i = 0, 1 do
        local x = 956 + i * 43
        local btn = new("TextButton", {
            Position = UDim2.fromOffset(x - 18, 8),
            Size = UDim2.fromOffset(36, 36),
            BackgroundColor3 = BLACK,
            BackgroundTransparency = .71,
            Text = "",
            AutoButtonColor = false,
        }, win.root)
        corner(btn, 18)
        local ic = icon(btn, i == 1 and "Gear" or "Bell", 18, 18, 16, BODY)
        if i == 1 then
            btn.MouseButton1Click:Connect(function() win:openSettings() end)
        else
            btn.MouseButton1Click:Connect(function() win:openHistory() end)
        end
        btn.MouseEnter:Connect(function()
            tween(btn, .12, {BackgroundTransparency = .57})
            tween(ic, .12, {ImageColor3 = win.accent})
        end)
        btn.MouseLeave:Connect(function()
            tween(btn, .12, {BackgroundTransparency = .71})
            tween(ic, .12, {ImageColor3 = BODY})
        end)
    end
end

-- ============================== chrome: heading (title + tabs) ==============================

function W.buildHeading(win)
    win.titleText = text(win.root, Catalog.Pages[3].name, 280, 86, 29, WHITE, {medium = true})
    win.descText = text(win.root, Catalog.Pages[3].description, 280, 113, 17, SOFT, {})
    win.descText.TextTruncate = Enum.TextTruncate.AtEnd
    win.descText.Size = UDim2.new(0, 500, 0, 17)

    local hl = new("Frame", {
        BackgroundColor3 = win.accent,
        BackgroundTransparency = .44,
        BorderSizePixel = 0,
    }, win.root)
    corner(hl, 15)
    stroke(hl, WHITE, .945)
    win.tabHighlight = hl

    win.tabButtons = {}
    for i = 0, 2 do
        local btn = new("TextButton", {
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
        }, win.root)
        local label = text(btn, "", 0, 21, 17, WHITE, {align = .5})
        label.AnchorPoint = Vector2.new(.5, .5)
        label.Position = UDim2.new(.5, 0, .5, 0)
        label.Size = UDim2.new(1, 0, 1, 0)
        label.TextXAlignment = Enum.TextXAlignment.Center
        win.tabButtons[i + 1] = {btn = btn, label = label}
        btn.MouseButton1Click:Connect(function()
            if win.state.now.tab ~= i then
                win:select(win.state.target, i)
            end
        end)
    end
    win:placeTabs()
end

function W.placeTabs(win)
    local p = Catalog.Pages[win.state.now.page + 1]
    local lab = {"General", p.middleTab, "Misc"}
    local center = {798, 894, 984}
    local w = {88, 94, 63}
    for i = 1, 3 do
        local tb = win.tabButtons[i]
        tb.label.Text = lab[i]
        tb.btn.Position = UDim2.fromOffset(center[i] - w[i] * .5, 76)
        tb.btn.Size = UDim2.fromOffset(w[i], 44)
    end
end

-- ============================== chrome: footer ==============================

function W.buildFooter(win)
    local links = {"Support", "YouTube", "Discord", "TikTok"}
    local xs = {43, 178, 300, 411}
    for i = 1, 4 do
        local btn = new("TextButton", {
            Position = UDim2.fromOffset(xs[i] - 17, 650),
            Size = UDim2.fromOffset(120, 43),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
        }, win.root)
        local ic = icon(btn, links[i], 17, 21, 16, BODY, .14)
        local label = text(btn, links[i], 34, 21, 17, BODY, {transparency = .14})
        btn.MouseEnter:Connect(function()
            tween(ic, .12, {ImageColor3 = win.accent, ImageTransparency = 0})
            tween(label, .12, {TextTransparency = 0})
        end)
        btn.MouseLeave:Connect(function()
            tween(ic, .12, {ImageColor3 = BODY, ImageTransparency = .14})
            tween(label, .12, {TextTransparency = .14})
        end)
        btn.MouseButton1Click:Connect(function()
            if i == 1 then
                win:openPopup("help", 23, 396, 395, 247)
            else
                win.state.info = links[i]
                win:openPopup("info", xs[i] - 32, 516, 352, 126)
            end
        end)
    end
    text(win.root, "v1.1", 1012, 670, 16, SOFT, {align = 1, transparency = .06})
end
-- ============================== content: pages + grid ==============================

-- ประมาณความกว้างข้อความ (ตัดสินใจว่า description ต้อง 2 บรรทัดไหม)
local function textWidth(str, size)
    local w = 0
    for i = 1, #str do
        local ch = string.byte(str, i)
        local cw
        if ch == 32 then cw = .30
        elseif ch >= 48 and ch <= 57 then cw = .54
        elseif ch >= 65 and ch <= 90 then cw = .66
        elseif ch >= 97 and ch <= 122 then cw = .50
        elseif ch == 46 or ch == 44 then cw = .27
        else cw = .36 end
        w = w + cw
    end
    return w * size
end

local function cardHeight(card)
    return (textWidth(card.description, 17) > 320) and 146 or 130
end

function W.buildContent(win)
    local content = new("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(270, 140),
        Size = UDim2.fromOffset(760, 506),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
    }, win.root)
    win.content = content
    win:showPage(2, true)
end

-- สร้าง (ครั้งเดียว) CanvasGroup ของหน้า + การ์ด 12 ใบ
function W.ensurePage(win, pageIdx)
    if win.pageGroups[pageIdx] then return win.pageGroups[pageIdx] end
    local group = new("CanvasGroup", {
        Name = "Page" .. pageIdx,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        GroupTransparency = 1,
    }, win.content)
    local container = new("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
    }, group)
    local g = {group = group, container = container, cards = {}}
    win.pageGroups[pageIdx] = g
    for i = 0, 11 do
        g.cards[i + 1] = win:buildCard(pageIdx, i, container)
    end
    win:layoutPage(pageIdx)
    return g
end

-- เรียงการ์ดตามแท็บ (ตำแหน่งเดียวกับ grid() ของต้นฉบับ)
function W.layoutPage(win, pageIdx)
    local g = win.pageGroups[pageIdx]
    if not g then return end
    local view = win.state.now
    local tab = (view.page == pageIdx) and view.tab or 0
    local top = {145, 145}
    local scroll = (view.page == pageIdx) and view.scroll or 0
    for i = 0, 11 do
        local c = g.cards[i + 1]
        if tab ~= 0 and math.floor(i / 4) ~= tab then
            c.frame.Visible = false
        else
            local h = cardHeight(Catalog.Cards[pageIdx + 1][i + 1])
            c.frame.Visible = true
            c.frame.Position = UDim2.fromOffset(280 + 374 * (i % 2), top[i % 2 + 1] - scroll)
            top[i % 2 + 1] = top[i % 2 + 1] + h + 12
        end
    end
    g.maxScroll = math.max(0, math.max(top[1], top[2]) - 647)
end

function W.showPage(win, pageIdx, instant)
    local g = win:ensurePage(pageIdx)
    g.group.Visible = true
    if win.motion and not instant then
        g.group.GroupTransparency = 1
        g.group.Position = UDim2.fromOffset(0, 38)
        tween(g.group, .43, {GroupTransparency = 0, Position = UDim2.fromOffset(0, 0)})
    else
        g.group.GroupTransparency = 0
        g.group.Position = UDim2.fromOffset(0, 0)
    end
    -- ซ่อนหน้าอื่น
    for idx, og in pairs(win.pageGroups) do
        if idx ~= pageIdx and og.group.Visible then
            if win.motion then
                tween(og.group, .3, {GroupTransparency = 1, Position = UDim2.fromOffset(0, -24)})
                task.delay(.3, function()
                    if win.pageGroups[idx] == og and win.state.now.page ~= idx then
                        og.group.Visible = false
                    end
                end)
            else
                og.group.Visible = false
            end
        end
    end
    -- อัปเดต chrome ให้ตรงหน้าใหม่
    local p = Catalog.Pages[pageIdx + 1]
    win.crumbPage.Text = p.name
    win.titleText.Text = p.name
    win.descText.Text = p.description
    win:placeTabs()
end

-- ============================== card ==============================

function W.buildCard(win, pageIdx, i, container)
    local s = win.state
    local card = Catalog.Cards[pageIdx + 1][i + 1]
    local v = s.data[pageIdx + 1][i + 1]
    local h = cardHeight(card)
    local frame = new("TextButton", {
        Name = "Card_" .. i,
        Position = UDim2.fromOffset(280 + 374 * (i % 2), 145),
        Size = UDim2.fromOffset(362, h),
        BackgroundColor3 = rgb(7, 6, 11),
        BackgroundTransparency = .705,
        Text = "",
        AutoButtonColor = false,
        ClipsDescendants = true,
    }, container)
    corner(frame, CARD_R)
    local frameStroke = stroke(frame, WHITE, .962)

    -- แสงสะท้อนเฉียงมุมขวาบน (hatch ของต้นฉบับ)
    local hatch = new("Frame", {
        Position = UDim2.new(1, -130, 0, 0),
        Size = UDim2.new(0, 130, 0, 59),
        BackgroundColor3 = win.accent,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, frame)
    new("UIGradient", {
        Rotation = 45,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, .80),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, hatch)

    local ic = icon(frame, card.icon, 30, 33, 18, win.accent)
    local title = text(frame, card.title, 52, 33, 19, WHITE, {})
    title.TextTruncate = Enum.TextTruncate.AtEnd
    title.Size = UDim2.new(0, 362 - 148, 0, 20)

    -- ไอคอนเฟืองเล็ก (ปุ่มเปิดการ์ด)
    local gear = new("TextButton", {
        Position = UDim2.new(1, -88, 0, 19),
        Size = UDim2.fromOffset(28, 28),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, frame)
    local gearIcon = icon(gear, "Gear", 14, 14, 14, colmix3(BODY, win.accent, 0))

    -- สวิตช์
    local toggle = win:makeToggle(frame, 362 - 36, 33, v, function(on)
        note(s, card.title .. (on and "   /   On" or "   /   Off"))
        if win.OnToggle then pcall(win.OnToggle, win, pageIdx, i, card.title, on) end
    end)

    -- ชิปแท็ก
    local chip = new("Frame", {
        Position = UDim2.fromOffset(20, 58),
        Size = UDim2.new(0, textWidth(card.tag, 15) + 31, 0, 23),
        BackgroundColor3 = win.accent,
        BackgroundTransparency = .887,
        BorderSizePixel = 0,
    }, frame)
    corner(chip, 11)
    icon(chip, card.icon, 11, 11, 13, win.accent)
    text(chip, card.tag, 22, 11, 15, colmix3(win.accent, WHITE, .15), {anchor = 0})

    local desc = text(frame, card.description, 20, 101, 17, SOFT, {transparency = .03, wrap = true})
    desc.Size = UDim2.new(0, 362 - 35, 0, 32)
    desc.TextYAlignment = Enum.TextYAlignment.Top
    desc.Position = UDim2.fromOffset(20, 93)

    frame.MouseButton1Click:Connect(function()
        win:expandCard(i)
    end)
    gear.MouseButton1Click:Connect(function()
        win:expandCard(i)
    end)
    frame.MouseEnter:Connect(function()
        tween(frameStroke, .12, {Transparency = .887})
    end)
    frame.MouseLeave:Connect(function()
        tween(frameStroke, .12, {Transparency = .962})
    end)

    return {
        frame = frame, title = title, icon = ic, toggle = toggle,
        height = h, index = i, page = pageIdx,
    }
end

-- ============================== expanded card ==============================

function W.expandCard(win, i)
    local s = win.state
    win:closePopup()
    if s.now.focus == i and s.now.expanded then
        win:collapseCard()
        return
    end
    s.now.focus = i
    s.now.expanded = true
    if win.expandedCard then
        win.expandedCard.canvas:Destroy()
        win.expandedCard = nil
    end
    local card = Catalog.Cards[s.now.page + 1][i + 1]
    local v = s.data[s.now.page + 1][i + 1]
    local g = win:ensurePage(s.now.page)
    local gridCard = g.cards[i + 1]

    local fromX = gridCard.frame.Position.X.Offset
    local fromY = gridCard.frame.Position.Y.Offset + s.now.scroll
    local canvas = new("CanvasGroup", {
        Name = "Expanded",
        Position = UDim2.fromOffset(fromX, fromY),
        Size = UDim2.fromOffset(362, gridCard.height),
        BackgroundColor3 = rgb(7, 6, 11),
        BackgroundTransparency = .705,
        GroupTransparency = 0,
        ClipsDescendants = true,
    }, g.container)
    corner(canvas, CARD_R)
    local cStroke = stroke(canvas, WHITE, .962)

    local hatch = new("Frame", {
        Position = UDim2.new(1, -130, 0, 0),
        Size = UDim2.new(0, 130, 0, 59),
        BackgroundColor3 = win.accent,
        BackgroundTransparency = 1,
    }, canvas)
    new("UIGradient", {
        Rotation = 45,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, .80),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, hatch)

    icon(canvas, card.icon, 30, 33, 18, win.accent)
    local title = text(canvas, card.title, 52, 33, 19, WHITE, {})
    title.TextTruncate = Enum.TextTruncate.AtEnd
    title.Size = UDim2.new(0, 736 - 148, 0, 20)

    local gear = new("TextButton", {
        Position = UDim2.new(1, -88, 0, 19),
        Size = UDim2.fromOffset(28, 28),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, canvas)
    icon(gear, "Gear", 14, 14, 14, BODY)
    gear.MouseButton1Click:Connect(function() win:collapseCard() end)

    local toggle = win:makeToggle(canvas, 736 - 36, 33, v, function(on)
        note(s, card.title .. (on and "   /   On" or "   /   Off"))
        if win.OnToggle then pcall(win.OnToggle, win, s.now.page, i, card.title, on) end
    end)

    local chip = new("Frame", {
        Position = UDim2.fromOffset(20, 58),
        Size = UDim2.new(0, textWidth(card.tag, 15) + 31, 0, 23),
        BackgroundColor3 = win.accent,
        BackgroundTransparency = .887,
    }, canvas)
    corner(chip, 11)
    icon(chip, card.icon, 11, 11, 13, win.accent)
    text(chip, card.tag, 22, 11, 15, colmix3(win.accent, WHITE, .15))

    local desc = text(canvas, card.description, 20, 101, 17, SOFT, {transparency = .03, wrap = true})
    desc.Size = UDim2.new(0, 736 - 35, 0, 32)
    desc.Position = UDim2.fromOffset(20, 93)

    -- รายละเอียด (y+115 ลงไป ถูก clip ที่ h-117 ของต้นฉบับ → ขยายเต็ม 499 ที่นี่)
    win:buildDetails(canvas, card, v)

    -- แอนิเมชันขยายจากตำแหน่งกริด
    canvas.Position = UDim2.fromOffset(fromX, fromY)
    canvas.Size = UDim2.fromOffset(362, gridCard.height)
    if win.motion then
        tween(canvas, .32, {
            Position = UDim2.fromOffset(280, 145),
            Size = UDim2.fromOffset(736, 499),
        }, Enum.EasingStyle.Quint)
    else
        canvas.Position = UDim2.fromOffset(280, 145)
        canvas.Size = UDim2.fromOffset(736, 499)
    end

    -- ซ่อนการ์ดกริดตัวเองชั่วคราว
    gridCard.frame.Visible = false
    win.expandedCard = {canvas = canvas, idx = i, gridCard = gridCard}

    -- ล็อก scroll ไว่ 0 ระหว่างขยาย
    s.now.scrollTo = 0
    s.now.scroll = 0
    g.container.Position = UDim2.fromOffset(0, 0)
end

function W.collapseCard(win)
    local s = win.state
    if not win.expandedCard then return end
    local ec = win.expandedCard
    win.expandedCard = nil
    s.now.expanded = false
    local g = win:ensurePage(s.now.page)
    if win.motion then
        tween(ec.canvas, .26, {
            Position = UDim2.fromOffset(ec.gridCard.frame.Position.X, ec.gridCard.frame.Position.Y),
            Size = UDim2.fromOffset(362, ec.gridCard.height),
            GroupTransparency = 1,
        }, Enum.EasingStyle.Quint)
        task.delay(.26, function()
            if ec.canvas then ec.canvas:Destroy() end
        end)
    else
        ec.canvas:Destroy()
    end
    ec.gridCard.frame.Visible = true
    win:layoutPage(s.now.page)
end
-- ============================== widgets ==============================

-- สวิตช์แบบ iOS (switchTrack ของต้นฉบับ)
function W.makeToggle(win, parent, cx, cy, v, onFlip)
    local track = new("TextButton", {
        Position = UDim2.fromOffset(cx - 17, cy - 9),
        Size = UDim2.fromOffset(34, 18),
        BackgroundColor3 = rgb(17, 15, 23),
        BackgroundTransparency = .14,
        Text = "",
        AutoButtonColor = false,
    }, parent)
    corner(track, 10)
    local trackStroke = stroke(track, WHITE, .945)
    local knob = new("Frame", {
        Position = UDim2.fromOffset(2, 1),
        Size = UDim2.fromOffset(13, 13),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = .35,
        BorderSizePixel = 0,
    }, track)
    corner(knob, 7)
    local function render(on, instant)
        local targetColor = on and win.accent or rgb(17, 15, 23)
        local knobX = on and 18 or 2
        if instant or not win.motion then
            track.BackgroundColor3 = targetColor
            knob.Position = UDim2.fromOffset(knobX, 1)
        else
            tween(track, .17, {BackgroundColor3 = targetColor})
            tween(knob, .17, {Position = UDim2.fromOffset(knobX, 1)})
        end
    end
    render(v.enabled, true)
    track.MouseButton1Click:Connect(function()
        v.enabled = not v.enabled
        render(v.enabled)
        if onFlip then onFlip(v.enabled) end
    end)
    return track
end

-- checkbox (17px) ที่ตำแหน่ง (x, y) = กึ่งกลางกล่องตามต้นฉบับ
function W.makeCheckbox(win, parent, x, y, v, idx, label)
    local hit = new("TextButton", {
        Position = UDim2.fromOffset(x - 4, y - 15),
        Size = UDim2.fromOffset(316, 31),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, parent)
    local box = new("Frame", {
        Position = UDim2.fromOffset(x, y - 8.5),
        Size = UDim2.fromOffset(17, 17),
        BackgroundColor3 = rgb(9, 8, 13),
        BackgroundTransparency = .40,
        BorderSizePixel = 0,
    }, hit)
    corner(box, 6)
    local boxStroke = stroke(box, WHITE, .96)
    local check = icon(hit, "Check", x + 8.5, y, 13, WHITE, 1)
    text(hit, label, x + 27, y, 18, BODY, {})
    local function render(on, instant)
        local c = on and win.accent or rgb(9, 8, 13)
        local t = on and .60 or 1
        if instant or not win.motion then
            box.BackgroundColor3 = c
            box.BackgroundTransparency = t
            if check then check.ImageTransparency = on and 0 or 1 end
        else
            tween(box, .13, {BackgroundColor3 = c, BackgroundTransparency = t})
            if check then tween(check, .13, {ImageTransparency = on and 0 or 1}) end
        end
    end
    render(v.flags[idx + 1], true)
    hit.MouseButton1Click:Connect(function()
        v.flags[idx + 1] = not v.flags[idx + 1]
        render(v.flags[idx + 1])
    end)
    return hit
end

-- slider: แก้ค่าผ่าน setter เพื่อรีเฟรช % และแจ้ง callback
function W.makeSlider(win, parent, x, y, label, w, getV, setV)
    w = w or 323
    local hit = new("TextButton", {
        Position = UDim2.fromOffset(x - 5, y + 9),
        Size = UDim2.fromOffset(w + 10, 29),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, parent)
    local lbl = text(hit, label, 5, 0, 18, BODY, {})
    lbl.Position = UDim2.fromOffset(5, 0)
    lbl.Size = UDim2.new(1, -10, 1, 0)
    lbl.TextYAlignment = Enum.TextYAlignment.Top
    local pct = text(hit, "", 0, 0, 17, SOFT, {align = 1, transparency = .13})
    pct.AnchorPoint = Vector2.new(1, 0)
    pct.Position = UDim2.new(1, -5, 0, 0)
    pct.Size = UDim2.new(0, 80, 0, 17)
    pct.TextXAlignment = Enum.TextXAlignment.Right

    local track = new("Frame", {
        Position = UDim2.fromOffset(5, 21),
        Size = UDim2.new(1, -10, 0, 6),
        BackgroundColor3 = BLACK,
        BackgroundTransparency = .38,
        BorderSizePixel = 0,
    }, hit)
    corner(track, 3)
    local fill = new("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = win.accent,
        BackgroundTransparency = .05,
        BorderSizePixel = 0,
    }, track)
    corner(fill, 3)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(13, 13),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
    }, track)
    corner(knob, 7)

    local function place(value)
        local px = clamp(value, 0, 1) * (w - 13)
        fill.Size = UDim2.new(0, clamp(value, 0, 1) * w, 1, 0)
        knob.Position = UDim2.fromOffset(clamp(value, 0, 1) * w - 6.5, -3.5)
        pct.Text = string.format("%.0f%%", value * 100)
    end
    place(getV())
    local function fromMouse()
        local rel = UserInputService:GetMouseLocation() - hit.AbsolutePosition
        return clamp((rel.X - 5) / math.max(1, hit.AbsoluteSize.X - 10), 0, 1)
    end
    hit.MouseButton1Down:Connect(function()
        local nv = fromMouse()
        place(nv)
        setV(nv)
        win.dragSlider = {hit = hit, place = place, setV = setV, fromMouse = fromMouse}
    end)
    return {hit = hit, place = place}
end

-- dropdown (โหมดเดียว หรือ multi โมดูล)
function W.makeDropdown(win, parent, x, y, title, v, multi)
    text(parent, title, x, y, 18, BODY, {})
    local field = new("TextButton", {
        Position = UDim2.fromOffset(x, y + 12),
        Size = UDim2.fromOffset(323, 33),
        BackgroundColor3 = BLACK,
        BackgroundTransparency = .73,
        Text = "",
        AutoButtonColor = false,
    }, parent)
    corner(field, INPUT_R)
    local fieldStroke = stroke(field, WHITE, .968)
    local valueText = text(field, "", 10, 16, 17, BODY, {})
    valueText.Position = UDim2.fromOffset(10, 0)
    valueText.Size = UDim2.new(1, -30, 1, 0)
    valueText.TextTruncate = Enum.TextTruncate.AtEnd
    local chev = icon(field, "Down", 0, 0, 12, BODY, 0, Vector2.new(1, .5))
    chev.Position = UDim2.new(1, -18, .5, 0)

    local function refresh()
        if multi then
            local parts = {}
            for i = 1, 5 do
                if math.floor(v.modules / 2 ^ (i - 1)) % 2 == 1 then
                    parts[#parts + 1] = MODULES[i]
                end
            end
            valueText.Text = #parts > 0 and table.concat(parts, ", ") or "None"
        else
            valueText.Text = MODES[v.mode + 1]
        end
    end
    refresh()

    field.MouseEnter:Connect(function() tween(fieldStroke, .12, {Transparency = .873}) end)
    field.MouseLeave:Connect(function() tween(fieldStroke, .12, {Transparency = .968}) end)
    field.MouseButton1Click:Connect(function()
        -- ตำแหน่งจริงบนหน้าต่าง: อิงจาก AbsolutePosition ของ field
        local ap = field.AbsolutePosition
        local wap = win.root.AbsolutePosition
        local wx = (ap.X - wap.X) / win.scale
        local wy = (ap.Y - wap.Y) / win.scale + 45
        win:openListPopup(multi and "modules" or "mode", wx, wy, 323, multi and 191 or 156, v, refresh)
    end)
    return field
end

-- ช่องจับปุ่มลัด + ปุ่ม Hold/Toggle
function W.makeKeybind(win, parent, x, y, v, cardTitle)
    text(parent, "Activation key", x, y + 143, 18, BODY, {})
    local field = new("TextButton", {
        Position = UDim2.fromOffset(x, y + 162),
        Size = UDim2.fromOffset(108, 33),
        BackgroundColor3 = BLACK,
        BackgroundTransparency = .65,
        Text = "",
        AutoButtonColor = false,
    }, parent)
    corner(field, INPUT_R)
    local fieldStroke = stroke(field, win.accent, .85)
    local keyText = text(field, "", 54, 16, 17, BODY, {align = .5})
    keyText.Position = UDim2.new(.5, 0, 0, 0)
    keyText.Size = UDim2.new(1, 0, 1, 0)
    keyText.TextXAlignment = Enum.TextXAlignment.Center
    local function refresh()
        if win.state.bindingCard == v then
            keyText.Text = "Press key"
        elseif v.key == nil then
            keyText.Text = "—"
        else
            keyText.Text = v.key
        end
    end
    refresh()
    field.MouseButton1Click:Connect(function()
        if win.state.bindingCard == v then
            win.state.bindingCard = nil
            tween(fieldStroke, .12, {Transparency = .85})
        else
            win.state.bindingCard = v
            tween(fieldStroke, .12, {Transparency = .10})
        end
        refresh()
    end)
    win.keybindRefresh = win.keybindRefresh or {}
    win.keybindRefresh[#win.keybindRefresh + 1] = {refresh = refresh, v = v, stroke = fieldStroke}

    for i = 0, 1 do
        local left = x + 117 + i * 78
        local btn = new("TextButton", {
            Position = UDim2.fromOffset(left, y + 162),
            Size = UDim2.fromOffset(74, 33),
            BackgroundColor3 = BLACK,
            BackgroundTransparency = .83,
            Text = "",
            AutoButtonColor = false,
        }, parent)
        corner(btn, 16)
        local label = text(btn, i == 1 and "Toggle" or "Hold", 37, 16, 17, BODY, {align = .5})
        label.Position = UDim2.new(.5, 0, 0, 0)
        label.Size = UDim2.new(1, 0, 1, 0)
        label.TextXAlignment = Enum.TextXAlignment.Center
        local function render(on, instant)
            local c = on and win.accent or BLACK
            local t = on and .48 or .83
            if instant or not win.motion then
                btn.BackgroundColor3 = c
                btn.BackgroundTransparency = t
            else
                tween(btn, .15, {BackgroundColor3 = c, BackgroundTransparency = t})
            end
        end
        render((v.mode == 1) == (i == 1), true)
        btn.MouseButton1Click:Connect(function()
            v.mode = i
            render((v.mode == 1) == (i == 1))
        end)
    end
end

-- วงสีเล็ก (Overlay tint)
function W.makeColorChip(win, parent, x, y, v)
    local btn = new("TextButton", {
        Position = UDim2.fromOffset(x, y + 122),
        Size = UDim2.fromOffset(45, 43),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, parent)
    local ring = new("Frame", {
        Position = UDim2.new(.5, -12, .5, -12),
        Size = UDim2.fromOffset(24, 24),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = .84,
        BorderSizePixel = 0,
    }, btn)
    corner(ring, 12)
    local disc = new("Frame", {
        Position = UDim2.new(.5, -10.5, .5, -10.5),
        Size = UDim2.fromOffset(21, 21),
        BorderSizePixel = 0,
    }, btn)
    corner(disc, 11)
    local function refresh()
        disc.BackgroundColor3 = hsvColor(v.hue, v.saturation, v.light)
        disc.BackgroundTransparency = 1 - v.alpha
    end
    refresh()
    btn.MouseButton1Click:Connect(function()
        win:openColorPicker(v, 799, 289, 216, 342, refresh)
    end)
    return btn
end

-- ============================== details ==============================

function W.buildDetails(win, parent, card, v)
    local LX, LR = 26, 386   -- 306-280 / 666-280
    local function C(idx, x, y, label)
        return win:makeCheckbox(parent, x, y, v, idx, label)
    end
    local function S(idx, x, y, label)
        return win:makeSlider(parent, x, y, label, 323,
            function() return v.value[idx] end,
            function(nv)
                v.value[idx] = nv
                if win.OnValue then pcall(win.OnValue, win, win.state.now.page, win.state.now.focus or 0, idx, nv) end
            end)
    end
    if card.kind == "Limits" or card.kind == "Filter" then
        local limits = card.kind == "Limits"
        win:makeDropdown(parent, LX, 139, "Activation mode", v, false)
        win:makeDropdown(parent, LR, 139, "Active modules", v, true)
        C(0, LX, 212, limits and "Prevent repeated actions" or "Require a match")
        C(1, LR, 212, limits and "Check input state" or "Skip empty entries")
        text(parent, limits and "Limits" or "Filter", 20, 250, 18, SOFT, {})
        C(2, LX, 289, limits and "Use custom limits" or "Include selected items")
        C(3, LR, 289, "Use profile defaults")
        S(1, LX, 320, limits and "Minimum distance" or "Lower bound")
        S(2, LR, 320, limits and "Maximum distance" or "Upper bound")
        S(3, LX, 374, limits and "Near threshold" or "Match threshold")
        S(4, LR, 374, limits and "Far threshold" or "Priority")
        C(4, LX, 434, limits and "Clamp to valid range" or "Hide duplicates")
        C(5, LR, 434, limits and "Apply range hysteresis" or "Preserve order")
        C(6, LX, 471, limits and "Scale by distance" or "Include disabled items")
        C(7, LR, 471, limits and "Invert distance test" or "Invert selection")
    elseif card.kind == "Binding" then
        win:makeKeybind(parent, LX, 0, v, card.title)
        C(0, LX, 227, "Use activation binding")
        C(1, LR, 146, "Respect cooldown")
        win:makeDropdown(parent, LR, 186, "Active modules", v, true)
        text(parent, "Activation", 20, 275, 18, SOFT, {})
        C(2, LX, 319, "While activation is held")
        C(3, LR, 319, "Reset on release")
        S(1, LX, 352, "Activation delay")
        S(2, LR, 352, "Release window")
        C(4, LX, 413, "Ignore repeated input")
        C(5, LR, 413, "Show input state")
    else
        local display = card.kind == "Display"
        local timing = card.kind == "Timing"
        local n1 = "Fade speed"
        if display then n1 = "Opacity" elseif timing then n1 = "Delay" end
        local n2 = "Overlay quality"
        if display then n2 = "Scale" elseif timing then n2 = "Duration" end
        S(1, LX, 140, n1)
        S(2, LX, 195, n2)
        text(parent, "Overlay tint", LR, 143, 18, BODY, {})
        win:makeColorChip(parent, LR + 287, 0, v)
        if display then C(4, LR, 195, "Only for this profile") end
        text(parent, "Response", 20, 250, 18, SOFT, {})
        S(3, LX, 285, "Ramp-in time")
        S(4, LR, 285, "Ramp-out time")
        S(5, LX, 341, "Minimum response")
        S(6, LR, 341, "Maximum response")
        C(0, LX, 400, "Smooth transitions")
        C(1, LR, 400, "Keep last stable value")
        S(7, LX, 431, "Acceleration")
        S(8, LR, 431, "Deceleration")
    end
end
-- ============================== popups ==============================

-- ฐานป็อปอัป: เงา + พื้น gradient + ขอบ hairline + แอนิเมชันโผล่ขึ้น
function W.openPopupBase(win, kind, x, y, w, h)
    win:closePopup()
    local s = win.state
    -- ตัวกั้กคลิกออกนอกป็อปอัป
    local blocker = new("TextButton", {
        Name = "Blocker",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 50,
    }, win.root)
    local pop = new("CanvasGroup", {
        Name = "Popup_" .. kind,
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(w, h),
        BackgroundColor3 = rgb(38, 38, 47),
        BackgroundTransparency = .018,
        GroupTransparency = 1,
        ZIndex = 60,
    }, win.root)
    corner(pop, CARD_R)
    stroke(pop, WHITE, .885)
    -- พื้น gradient ของตัวป็อปอัป
    local bg = new("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = rgb(28, 27, 34),
        BorderSizePixel = 0,
        ZIndex = 55,
    }, pop)
    new("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new(rgb(38, 38, 47), rgb(18, 17, 23)),
    }, bg)
    -- เงานุ่ม
    local shadow = new("Frame", {
        Position = UDim2.fromOffset(-6, -1),
        Size = UDim2.new(1, 12, 1, 12),
        BackgroundColor3 = BLACK,
        BackgroundTransparency = .55,
        BorderSizePixel = 0,
        ZIndex = 58,
    }, pop)
    corner(shadow, CARD_R + 6)

    if win.motion then
        pop.Position = UDim2.fromOffset(x, y + 7)
        tween(pop, .15, {GroupTransparency = 0, Position = UDim2.fromOffset(x, y)})
    else
        pop.GroupTransparency = 0
    end
    s.popup = pop
    s.popupKind = kind
    s.popupBlocker = blocker
    blocker.MouseButton1Click:Connect(function()
        -- ช่องค้นหาบนแถบหัวถือเป็นส่วนของป็อปอัป
        local localX = (UserInputService:GetMouseLocation().X - win.root.AbsolutePosition.X) / win.scale
        if kind == "search" and localX >= 662 and localX < 932 then return end
        win:closePopup()
    end)
    return pop
end

function W.closePopup(win)
    local s = win.state
    if s.popup then
        if win.motion then
            local pop = s.popup
            tween(pop, .1, {GroupTransparency = 1})
            task.delay(.1, function() pop:Destroy() end)
        else
            s.popup:Destroy()
        end
    end
    if s.popupBlocker then s.popupBlocker:Destroy() end
    s.popup = nil
    s.popupKind = nil
    s.popupBlocker = nil
    if win.searchMirror then win.searchMirror.Text = "" end
    if win.searchCaret then win.searchCaret.Visible = false end
end

-- แถวรายการของป็อปอัปลิสต์ (item ของต้นฉบับ)
local function listItem(win, parent, x, y, w, label, chosen, onClick, glyph)
    local row = new("TextButton", {
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(w, 34),
        BackgroundColor3 = win.accent,
        BackgroundTransparency = chosen and .75 or 1,
        Text = "",
        AutoButtonColor = false,
    }, parent)
    corner(row, INPUT_R)
    if chosen or glyph ~= "Check" then
        icon(row, glyph or "Check", 18, 17, 16, chosen and win.accent or SOFT)
    end
    text(row, label, 36, 17, 18, chosen and WHITE or BODY, {})
    row.MouseEnter:Connect(function()
        tween(row, .1, {BackgroundTransparency = chosen and .75 or .87})
    end)
    row.MouseLeave:Connect(function()
        tween(row, .1, {BackgroundTransparency = chosen and .75 or 1})
    end)
    if onClick then row.MouseButton1Click:Connect(onClick) end
    return row
end

-- ป็อปอัปลิสต์ (โหมด / โมดูล)
function W.openListPopup(win, kind, x, y, w, h, v, refresh)
    local pop = win:openPopupBase(kind, x, y, w, h)
    local items = (kind == "mode") and MODES or MODULES
    local count = (kind == "mode") and 4 or 5
    for i = 0, count - 1 do
        local chosen
        if kind == "mode" then
            chosen = (v.mode == i)
        else
            chosen = math.floor(v.modules / 2 ^ i) % 2 == 1
        end
        listItem(win, pop, 8, 8 + 35 * i, w - 16, items[i + 1], chosen, function()
            if kind == "mode" then
                v.mode = i
                win:closePopup()
                if refresh then refresh() end
            else
                if chosen then
                    v.modules = v.modules - 2 ^ i
                else
                    v.modules = v.modules + 2 ^ i
                end
                if refresh then refresh() end
                win:closePopup()
            end
        end)
    end
end

-- ป็อปอัปค้นหา (Ctrl+F)
function W.openSearch(win)
    local s = win.state
    local pop = win:openPopupBase("search", 566, 49, 368, 347)
    text(pop, "Search results", 17, 20, 17, SOFT, {})
    win.searchCount = text(pop, "0", 0, 20, 17, SOFT, {align = 1})
    win.searchCount.AnchorPoint = Vector2.new(1, .5)
    win.searchCount.Position = UDim2.new(1, -18, 0, 20)
    win.searchCount.Size = UDim2.new(0, 60, 0, 17)
    win.searchCount.TextXAlignment = Enum.TextXAlignment.Right
    win.searchNoMatch = text(pop, "No matching cards", 17, 56, 18, BODY, {})
    -- ช่องพิมพ์ที่มองไม่เห็น (จับ focus)
    local input = new("TextBox", {
        Position = UDim2.fromOffset(17, 40),
        Size = UDim2.fromOffset(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        TextSize = 1,
        TextTransparency = 1,
        ClearTextOnFocus = false,
        TextWrapped = false,
    }, pop)
    win.searchInput = input
    input:GetPropertyChangedSignal("Text"):Connect(function()
        s.query = input.Text
        win:refreshSearchRows()
    end)
    input.FocusLost:Connect(function()
        task.defer(function()
            if s.popupKind == "search" then input:CaptureFocus() end
        end)
    end)
    task.defer(function() input:CaptureFocus() end)
    win.searchRows = new("Frame", {
        Position = UDim2.fromOffset(8, 37),
        Size = UDim2.new(1, -16, 1, -45),
        BackgroundTransparency = 1,
    }, pop)
    s.query = ""
    s.result = 0
    win:refreshSearchRows()
end

-- คำนวณผลค้นหา (logic เดียวกับ searchResults ของต้นฉบับ)
function W.refreshSearchRows(win)
    local s = win.state
    local q = string.lower(s.query or "")
    s.count = 0
    for p = 0, 5 do
        for i = 0, 11 do
            local j = wrap(s.now.page + p)
            local card = Catalog.Cards[j + 1][i + 1]
            local line = Catalog.Pages[j + 1].name .. " " .. card.title .. " " .. card.tag
            if q == "" or string.find(string.lower(line), q, 1, true) then
                s.count = s.count + 1
                s.matching[s.count] = j * 12 + i
            end
        end
    end
    s.result = clamp(s.result, 0, math.max(0, s.count - 1))
    win.searchCount.Text = tostring(s.count)
    win.searchNoMatch.Visible = (s.count == 0)
    win.searchMirror.Text = s.query
    -- สร้างแถวใหม่
    if win.searchRows then win.searchRows:Destroy() end
    local pop = s.popup
    if not pop then return end
    win.searchRows = new("Frame", {
        Position = UDim2.fromOffset(8, 37),
        Size = UDim2.new(1, -16, 1, -45),
        BackgroundTransparency = 1,
    }, pop)
    local first = math.max(0, s.result - 6)
    local last = math.min(first + 6, s.count - 1)
    for j = first, last do
        local id = s.matching[j + 1]
        local p = math.floor(id / 12)
        local i = id % 12
        local top = (j - first) * 43
        local row = new("TextButton", {
            Position = UDim2.fromOffset(0, top),
            Size = UDim2.new(1, 0, 0, 42),
            BackgroundColor3 = win.accent,
            BackgroundTransparency = (j == s.result) and .84 or 1,
            Text = "",
            AutoButtonColor = false,
        }, win.searchRows)
        corner(row, INPUT_R)
        icon(row, Catalog.Cards[p + 1][i + 1].icon, 18, 20, 17, win.accent)
        local t1 = text(row, Catalog.Cards[p + 1][i + 1].title, 39, 20, 18, BODY, {})
        t1.TextTruncate = Enum.TextTruncate.AtEnd
        t1.Size = UDim2.new(0, 195, 0, 18)
        local t2 = text(row, Catalog.Pages[p + 1].name, 0, 20, 16, SOFT, {align = 1, transparency = .1})
        t2.AnchorPoint = Vector2.new(1, .5)
        t2.Position = UDim2.new(1, -12, 0, 20)
        t2.Size = UDim2.new(0, 90, 0, 16)
        t2.TextXAlignment = Enum.TextXAlignment.Right
        row.MouseEnter:Connect(function()
            tween(row, .1, {BackgroundTransparency = .9})
        end)
        row.MouseLeave:Connect(function()
            tween(row, .1, {BackgroundTransparency = (j == s.result) and .84 or 1})
        end)
        row.MouseButton1Click:Connect(function()
            win:select(win.state.target + wrap(p - win.state.now.page + 3) - 3, 0, i)
            win:closePopup()
        end)
    end
end

-- ป็อปอัปประวัติ
function W.openHistory(win)
    local s = win.state
    local pop = win:openPopupBase("history", 678, 52, 340, 248)
    text(pop, "Recent changes", 19, 26, 20, WHITE, {medium = true})
    if #s.log == 0 then
        text(pop, "No switches changed yet", 19, 68, 18, SOFT, {})
    end
    for i = 0, #s.log - 1 do
        icon(pop, "Check", 28, 65 + i * 38, 15, win.accent)
        local t = text(pop, s.log[i + 1], 49, 65 + i * 38, 18, BODY, {})
        t.TextTruncate = Enum.TextTruncate.AtEnd
        t.Size = UDim2.new(0, 275, 0, 18)
    end
end

-- ป็อปอัปตั้งค่า
function W.openSettings(win)
    local s = win.state
    local pop = win:openPopupBase("settings", 728, 54, 292, 266)
    icon(pop, "Sliders", 30, 27, 18, win.accent)
    text(pop, "Settings", 49, 27, 21, WHITE, {medium = true})

    -- Glass intensity → เบลอพื้นหลังเกม
    local box = {t = s.transparency / .34}
    win:makeSlider(pop, 22, 65, "Glass intensity", 248,
        function() return box.t end,
        function(nv)
            box.t = nv
            s.transparency = nv * .34
            if win.blur then
                win.blur.Size = nv * 28
            end
        end)

    -- Animations
    local row = new("TextButton", {
        Position = UDim2.fromOffset(10, 102),
        Size = UDim2.fromOffset(272, 36),
        BackgroundColor3 = win.accent,
        BackgroundTransparency = .91,
        Text = "",
        AutoButtonColor = false,
    }, pop)
    corner(row, INPUT_R)
    text(pop, "Animations", 22, 120, 18, BODY, {})
    local anim = {enabled = s.motion}
    win:makeToggle(pop, 253, 120, anim, function(on) s.motion = on end)

    new("Frame", {
        Position = UDim2.fromOffset(22, 144),
        Size = UDim2.fromOffset(248, 1),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = .915,
        BorderSizePixel = 0,
    }, pop)

    listItem(win, pop, 11, 152, 270, "Reset interface", false, function()
        win:reset()
    end, "Reset")
    listItem(win, pop, 11, 187, 270, "Minimize", false, function()
        win:closePopup()
        win:handleRequest("Minimize")
    end, "Minus")
    listItem(win, pop, 11, 222, 270, "Close Reze Glass", false, function()
        win:closePopup()
        win:handleRequest("Close")
    end, "Close")
end

-- ป็อปอัปช่วยเหลือ/ข้อมูล
function W.openPopup(win, kind, x, y, w, h)
    local pop = win:openPopupBase(kind, x, y, w, h)
    if kind == "help" then
        text(pop, "Reze Glass", 22, 29, 22, WHITE, {medium = true})
        text(pop, "Offline interface preview", 22, 56, 17, SOFT, {})
        local keys = {"Mouse wheel", "Card title", "Ctrl + F", "Esc", "Top bar"}
        local hints = {"Browse sections and cards", "Expand or collapse", "Search all cards",
                       "Back or close", "Drag the window"}
        for i = 0, 4 do
            text(pop, keys[i + 1], 22, 92 + i * 32, 18, win.accent, {})
            text(pop, hints[i + 1], 151, 92 + i * 32, 18, BODY, {})
        end
    elseif kind == "info" then
        text(pop, win.state.info, 22, 30, 22, WHITE, {medium = true})
        text(pop, "Reze Glass is an offline preview.", 22, 64, 18, BODY, {})
        text(pop, "No external account is connected.", 22, 92, 17, SOFT, {})
    end
end

-- ============================== color picker ==============================

function W.openColorPicker(win, v, x, y, w, h, refresh)
    local s = win.state
    local pop = win:openPopupBase("colorpicker", x, y, w, h)
    local PX, PY, SZ = 16, 15, 184

    -- SV square: gradient ขาว→hue แนวนอน + ดำแนวตั้ง
    local sv = new("TextButton", {
        Position = UDim2.fromOffset(PX, PY),
        Size = UDim2.fromOffset(SZ, SZ),
        BackgroundColor3 = hsvColor(v.hue, 1, 1),
        Text = "",
        AutoButtonColor = false,
    }, pop)
    corner(sv, INPUT_R)
    local svGrad = sv:FindFirstChildOfClass("UIGradient") or new("UIGradient", {
        Color = ColorSequence.new(WHITE, hsvColor(v.hue, 1, 1)),
    }, sv)
    local svDark = new("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = BLACK,
        BorderSizePixel = 0,
    }, sv)
    new("UIGradient", {
        Rotation = 90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(1, 0),
        }),
    }, svDark)
    local svKnob = new("Frame", {
        Size = UDim2.fromOffset(10, 10),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
    }, sv)
    corner(svKnob, 5)
    stroke(svKnob, BLACK, .3, 3)

    -- hue bar: 6 สี
    local hue = new("TextButton", {
        Position = UDim2.fromOffset(PX, PY + 191),
        Size = UDim2.fromOffset(SZ, 20),
        BackgroundColor3 = WHITE,
        Text = "",
        AutoButtonColor = false,
    }, pop)
    corner(hue, INPUT_R)
    new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, rgb(255, 0, 0)),
            ColorSequenceKeypoint.new(.17, rgb(255, 255, 0)),
            ColorSequenceKeypoint.new(.33, rgb(0, 255, 0)),
            ColorSequenceKeypoint.new(.5, rgb(0, 255, 255)),
            ColorSequenceKeypoint.new(.67, rgb(0, 85, 255)),
            ColorSequenceKeypoint.new(.83, rgb(170, 0, 255)),
            ColorSequenceKeypoint.new(1, rgb(255, 0, 0)),
        }),
    }, hue)
    local hueKnob = new("Frame", {
        Position = UDim2.new(0, SZ * v.hue - 6, .5, 0),
        AnchorPoint = Vector2.new(0, .5),
        Size = UDim2.fromOffset(13, 24),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
    }, hue)
    corner(hueKnob, 6)
    stroke(hueKnob, BLACK, .3, 2)

    -- alpha bar: checkerboard + tint gradient
    local alpha = new("TextButton", {
        Position = UDim2.fromOffset(PX, PY + 218),
        Size = UDim2.fromOffset(SZ, 20),
        BackgroundColor3 = WHITE,
        Text = "",
        AutoButtonColor = false,
        ClipsDescendants = true,
    }, pop)
    corner(alpha, INPUT_R)
    for row = 0, 1 do
        for col = 0, 14 do
            new("Frame", {
                Position = UDim2.fromOffset(col * (SZ / 15), row * 10),
                Size = UDim2.fromOffset(SZ / 15 + 1, 10),
                BackgroundColor3 = ((col + row) % 2 == 1) and rgb(141, 137, 150) or rgb(183, 181, 192),
                BorderSizePixel = 0,
            }, alpha)
        end
    end
    local alphaTint = new("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = hsvColor(v.hue, v.saturation, v.light),
        BorderSizePixel = 0,
    }, alpha)
    new("UIGradient", {
        Color = ColorSequence.new(Color3.new(0, 0, 0), Color3.new(0, 0, 0)),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(1, 0),
        }),
    }, alphaTint)
    local alphaKnob = new("Frame", {
        Position = UDim2.new(0, SZ * v.alpha - 6, .5, 0),
        AnchorPoint = Vector2.new(0, .5),
        Size = UDim2.fromOffset(13, 24),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
    }, alpha)
    corner(alphaKnob, 6)
    stroke(alphaKnob, BLACK, .3, 2)

    local function placeKnobs()
        svKnob.Position = UDim2.new(0, clamp(SZ * v.saturation - 5, 0, SZ - 10),
                                    0, clamp(SZ * (1 - v.light) - 5, 0, SZ - 10))
        hueKnob.Position = UDim2.new(0, SZ * v.hue - 6, .5, 0)
        alphaKnob.Position = UDim2.new(0, SZ * v.alpha - 6, .5, 0)
        svGrad.Color = ColorSequence.new(WHITE, hsvColor(v.hue, 1, 1))
        alphaTint.BackgroundColor3 = hsvColor(v.hue, v.saturation, v.light)
    end
    placeKnobs()

    -- ลาก SV / hue / alpha
    local function bindDrag(frame, apply)
        frame.MouseButton1Down:Connect(function()
            local dragging = true
            local conn
            conn = RunService.RenderStepped:Connect(function()
                if not dragging then return end
                local rel = UserInputService:GetMouseLocation() - frame.AbsolutePosition
                apply(clamp(rel.X / frame.AbsoluteSize.X, 0, 1),
                      clamp(rel.Y / frame.AbsoluteSize.Y, 0, 1))
                placeKnobs()
                if refresh then refresh() end
            end)
            local ended
            ended = UserInputService.InputEnded:Connect(function(io)
                if io.UserInputType == Enum.UserInputType.MouseButton1 then
                    dragging = false
                    conn:Disconnect()
                    ended:Disconnect()
                end
            end)
        end)
    end
    bindDrag(sv, function(fx, fy)
        v.saturation = fx
        v.light = 1 - fy
    end)
    bindDrag(hue, function(fx)
        v.hue = fx
    end)
    bindDrag(alpha, function(fx)
        v.alpha = fx
    end)

    -- พรีเซ็ต 10 สี (ชุดเดียวกับต้นฉบับ)
    local presets = {
        {245, 70, 83}, {249, 148, 133}, {243, 171, 157}, {219, 116, 155}, {162, 71, 172},
        {115, 76, 165}, {228, 40, 207}, {144, 132, 253}, {83, 175, 240}, {78, 207, 180},
    }
    for i = 1, 10 do
        local bx = PX + 15 + (i - 1) % 5 * 38
        local by = PY + 262 + math.floor((i - 1) / 5) * 38
        local disc = new("TextButton", {
            Position = UDim2.fromOffset(bx - 14, by - 14),
            Size = UDim2.fromOffset(28, 28),
            BackgroundColor3 = rgb(presets[i][1], presets[i][2], presets[i][3]),
            Text = "",
            AutoButtonColor = false,
        }, pop)
        corner(disc, 14)
        stroke(disc, WHITE, .75, 2)
        disc.MouseEnter:Connect(function() tween(disc, .1, {Size = UDim2.fromOffset(32, 32), Position = UDim2.fromOffset(bx - 16, by - 16)}) end)
        disc.MouseLeave:Connect(function() tween(disc, .1, {Size = UDim2.fromOffset(28, 28), Position = UDim2.fromOffset(bx - 14, by - 14)}) end)
        disc.MouseButton1Click:Connect(function()
            local h, sa, li = rgbToHsv(presets[i][1] / 255, presets[i][2] / 255, presets[i][3] / 255)
            v.hue, v.saturation, v.light = h, sa, li
            v.alpha = 1
            placeKnobs()
            if refresh then refresh() end
        end)
    end
end
-- ============================== select / rail / reset ==============================

function W.select(win, dest, tab, focus)
    local s = win.state
    if tab == nil then tab = 0 end
    if focus == nil then focus = -1 end
    win:closePopup()
    if win.expandedCard then win:collapseCard() end
    if dest ~= s.target then
        s.start = s.position
        s.target = dest
        s.travel = 0
    end
    s.now = {
        page = wrap(dest), tab = tab, focus = focus,
        expanded = focus >= 0, scroll = 0, scrollTo = 0,
    }
    s.transition = 0
    win:showPage(s.now.page)
    win:layoutPage(s.now.page)
end

function W.railClick(win, i)
    local s = win.state
    if i ~= s.target then
        win:select(i)
    elseif s.now.expanded then
        win:collapseCard()
    elseif s.now.tab ~= 0 then
        win:select(i)
    end
end

function W.reset(win)
    local s = win.state
    win:closePopup()
    if win.expandedCard then win:collapseCard() end
    for p = 1, 6 do
        for i = 1, 12 do
            local card = Catalog.Cards[p][i]
            s.data[p][i] = newValues(card)
        end
    end
    s.log = {}
    note(s, "Interface reset")
    win:select(2, 0, -1)
    -- รีเฟรชสวิตช์ที่สร้างค้างไว้ (สร้างหน้าใหม่ทั้งหมด)
    for idx, g in pairs(win.pageGroups) do
        g.group:Destroy()
        win.pageGroups[idx] = nil
    end
    win:showPage(2, true)
end

function W.handleRequest(win, req)
    if win.OnRequest then
        local ok, err = pcall(win.OnRequest, win, req)
        if not ok then warn("RezeGlass OnRequest error: " .. tostring(err)) end
        return
    end
    if req == "Minimize" or req == "Close" then
        win:Hide()
    end
end

-- ============================== input ==============================

local KEY_CHARS = {}
for i = 1, 26 do KEY_CHARS[string.char(64 + i)] = string.char(96 + i) end
KEY_CHARS.Zero, KEY_CHARS.One, KEY_CHARS.Two = "0", "1", "2"
KEY_CHARS.Three, KEY_CHARS.Four, KEY_CHARS.Five = "3", "4", "5"
KEY_CHARS.Six, KEY_CHARS.Seven, KEY_CHARS.Eight, KEY_CHARS.Nine = "6", "7", "8", "9"
KEY_CHARS.Space = " "
KEY_CHARS.Minus, KEY_CHARS.Equals = "-", "="
KEY_CHARS.LeftBracket, KEY_CHARS.RightBracket = "[", "]"
KEY_CHARS.Semicolon, KEY_CHARS.Quote = ";", "'"
KEY_CHARS.Comma, KEY_CHARS.Period, KEY_CHARS.Slash = ",", ".", "/"
KEY_CHARS.Backquote, KEY_CHARS.Backslash = "`", "\\"

function W.mouseLocal(win)
    local m = UserInputService:GetMouseLocation()
    local p = win.root.AbsolutePosition
    return (m.X - p.X) / win.scale, (m.Y - p.Y) / win.scale
end

function W.bindInput(win)
    local s = win.state
    local ctrlDown = false

    UserInputService.InputBegan:Connect(function(io, gp)
        if not win.visible then return end
        if io.UserInputType == Enum.UserInputType.Keyboard then
            local name = io.KeyCode.Name
            if name == "LeftControl" or name == "RightControl" then ctrlDown = true end
            -- จับปุ่มลัด
            if s.bindingCard then
                if name ~= "Escape" then
                    s.bindingCard.key = (name == "Backspace") and nil or name
                end
                s.bindingCard = nil
                for _, ref in ipairs(win.keybindRefresh or {}) do
                    ref.refresh()
                    tween(ref.stroke, .12, {Transparency = .85})
                end
                return
            end
            -- นำทางป็อปอัปค้นหา
            if s.popupKind == "search" then
                if name == "DownArrow" then
                    if s.count > 0 then
                        s.result = wrap(s.result + 1, s.count)
                        win:refreshSearchRows()
                    end
                elseif name == "UpArrow" then
                    if s.count > 0 then
                        s.result = wrap(s.result - 1, s.count)
                        win:refreshSearchRows()
                    end
                elseif name == "Return" then
                    if s.count > 0 then
                        local id = s.matching[s.result + 1]
                        win:select(s.target + wrap(math.floor(id / 12) - s.now.page + 3) - 3, 0, id % 12)
                        win:closePopup()
                    end
                end
                return
            end
            if name == "Escape" then
                if s.popup then
                    win:closePopup()
                elseif s.now.expanded then
                    win:collapseCard()
                else
                    win:handleRequest("Close")
                end
            elseif name == "F" and ctrlDown then
                win:openSearch()
            elseif name == "UpArrow" then
                win:select(s.target - 1)
            elseif name == "DownArrow" then
                win:select(s.target + 1)
            elseif name == "LeftArrow" then
                win:select(s.target, wrap(s.now.tab - 1, 3))
            elseif name == "RightArrow" then
                win:select(s.target, wrap(s.now.tab + 1, 3))
            elseif name == "Return" then
                if not s.now.expanded then
                    win:expandCard(s.now.tab * 4)
                end
            end
        elseif io.UserInputType == Enum.UserInputType.MouseButton1 then
            -- ลากหน้าต่างที่แถบหัว (โซนเดียวกับ HTCAPTION ของต้นฉบับ)
            local lx, ly = win:mouseLocal()
            if ly < 52 and lx < 646 then
                local m = UserInputService:GetMouseLocation()
                win.drag = {dx = m.X - win.ox, dy = m.Y - win.oy}
            end
        elseif io.UserInputType == Enum.UserInputType.MouseButton2 then
            if s.popup then
                win:closePopup()
            elseif s.now.expanded then
                win:collapseCard()
            end
        end
    end)

    UserInputService.InputEnded:Connect(function(io)
        if io.UserInputType == Enum.UserInputType.MouseButton1 then
            win.drag = nil
            win.dragSlider = nil
        elseif io.UserInputType == Enum.UserInputType.Keyboard then
            local name = io.KeyCode.Name
            if name == "LeftControl" or name == "RightControl" then ctrlDown = false end
        end
    end)

    UserInputService.InputChanged:Connect(function(io)
        if io.UserInputType == Enum.UserInputType.MouseWheel then
            local lx, ly = win:mouseLocal()
            local s = win.state
            if lx >= 0 and lx < 267 and ly >= 55 and ly < 640 then
                -- ราง: เปลี่ยนหน้าทีละช่วง (สะสมค่า wheel เหมือน navWheel ของต้นฉบับ)
                s.navWheel = s.navWheel - io.Position.Z
                while math.abs(s.navWheel) >= .95 do
                    local steps = (s.navWheel > 0) and 1 or -1
                    s.navWheel = s.navWheel - steps
                    win:select(s.target + steps)
                end
            elseif lx >= 267 and lx < 1031 and ly >= 140 and ly < 646 and not s.now.expanded then
                s.now.scrollTo = s.now.scrollTo - io.Position.Z * 84
            end
        elseif io.UserInputType == Enum.UserInputType.MouseMovement and win.drag then
            local m = UserInputService:GetMouseLocation()
            local cam = workspace.CurrentCamera
            local vw, vh = cam.ViewportSize.X, cam.ViewportSize.Y
            local w, h = 1040 * win.scale, 696 * win.scale
            win.ox = clamp(m.X - win.drag.dx, 60 - w, vw - 60 - w)
            win.oy = clamp(m.Y - win.drag.dy, 60 - h, vh - 60 - h)
            win.root.Position = UDim2.fromOffset(win.ox, win.oy)
        end
    end)
end

function min4(a, b) return math.min(a, b) end

-- อัปเดต slider ที่กำลังลาก (ใช้ loop เดียว ไม่ผูกต่อ slider)
function W.updateDragSlider(win)
    local ds = win.dragSlider
    if not ds then return end
    if not pcall(function() return ds.hit.AbsolutePosition end) then
        win.dragSlider = nil
        return
    end
    local nv = ds.fromMouse()
    ds.place(nv)
    ds.setV(nv)
end

-- ============================== loop ==============================

function W.startLoop(win)
    local s = win.state
    local railHover = {}
    for i = 1, 6 do railHover[i] = false end
    for i = 1, 6 do
        local pill = win.railPills[i]
        pill.frame.MouseEnter:Connect(function() railHover[i] = true end)
        pill.frame.MouseLeave:Connect(function() railHover[i] = false end)
    end

    local last = os.clock()
    local conn
    conn = RunService.RenderStepped:Connect(function()
        if not win.visible then return end
        local now = os.clock()
        local dt = clamp(now - last, .0001, .075)
        last = now
        s.time = s.time + dt
        local d = s.motion and dt or 1

        win:updateDragSlider()

        -- ตำแหน่งราง (rail) ตาม position ที่ ease แล้ว
        s.travel = unit(s.travel + d / .34)
        s.position = lerp(s.start, s.target, 1 - (1 - s.travel) ^ 3.8)
        s.transition = unit(s.transition + d / .43)
        local base = math.floor(s.position)
        for k = 1, 6 do
            win.railPills[k].frame.Visible = false
        end
        for i = base - 3, base + 5 do
            local idx = wrap(i)
            local dd = i - s.position
            local y = 291 + 82.5 * dd
            local iconX = 138 + 6.37 * dd * dd
            local vis = smooth((y - 60) / 58) * smooth((608 - y) / 64)
            if vis >= .01 then
                local pill = win.railPills[idx + 1]
                local q = 1 - smooth(math.abs(dd))
                local hover = railHover[idx + 1] and 1 or 0
                local w = 38 + 20 * q
                pill.frame.Visible = true
                pill.frame.Position = UDim2.fromOffset(iconX - w / 2, y - 22)
                pill.frame.Size = UDim2.fromOffset(w, 44)
                pill.frame.BackgroundColor3 = colmix3(win.accent, WHITE, .16)
                pill.frame.BackgroundTransparency = 1 - vis * (.92 * q + .095 * hover)
                pill.icon.Position = UDim2.new(.5, 0, .5, 0)
                pill.icon.Size = UDim2.fromOffset(19 + 1.6 * q, 19 + 1.6 * q)
                pill.icon.ImageColor3 = colmix3(BODY, INK, q)
                pill.icon.ImageTransparency = 1 - vis * (.81 + .19 * math.max(hover, q))
                -- ป้ายชื่ออยู่ใน pill จึงอ้างพิกัดสัมพัทธ์ (สิ้นสุดที่ w/2-32-7q จากกึ่งกลางไอคอน)
                pill.label.Position = UDim2.fromOffset(w / 2 - 32 - 7 * q, 22)
                pill.label.TextTransparency = 1 - vis * (.81 + .19 * math.max(hover, q))
                pill.label.Visible = true
            else
                local pill = win.railPills[idx + 1]
                if math.abs(dd) > 6 then pill.label.Visible = false end
            end
        end

        -- ไฮไลต์แท็บเลื่อนตาม (approach เหมือน tabX/tabW ของต้นฉบับ)
        local centers = {798, 894, 984}
        local widths = {88, 94, 63}
        local function appr(pos, to, rate)
            if s.motion then pos = lerp(pos, to, 1 - math.exp(-dt * rate)) end
            if math.abs(pos - to) < .0006 then pos = to end
            return pos
        end
        s.tabX = appr(s.tabX, centers[s.now.tab + 1], 21)
        s.tabW = appr(s.tabW, widths[s.now.tab + 1], 20)
        win.tabHighlight.Position = UDim2.fromOffset(s.tabX - s.tabW / 2, 82)
        win.tabHighlight.Size = UDim2.fromOffset(s.tabW, 30)

        -- เลื่อนการ์ด (approach เดียวกับ scroll ของต้นฉบับ)
        local g = win.pageGroups[s.now.page + 1]
        if g then
            if s.now.expanded then
                s.now.scrollTo = 0
            end
            s.now.scrollTo = clamp(s.now.scrollTo, 0, g.maxScroll or 0)
            s.now.scroll = appr(s.now.scroll, s.now.scrollTo, 17)
            g.container.Position = UDim2.fromOffset(0, -s.now.scroll)
        end

        -- ตัวกระพริบของช่องค้นหา
        if s.popupKind == "search" then
            if not win.searchCaret then
                win.searchCaret = new("Frame", {
                    Position = UDim2.fromOffset(700, 17),
                    Size = UDim2.fromOffset(1.3, 19),
                    BackgroundColor3 = win.accent,
                    BorderSizePixel = 0,
                }, win.root)
            end
            local w = textWidth(s.query or "", 17)
            win.searchCaret.Visible = (math.fmod(s.time, 1) < .6)
            win.searchCaret.Position = UDim2.fromOffset(700 + math.min(w, 204), 17)
        end
    end)
    win.loopConn = conn
end

-- ============================== public api ==============================

local function resolvePage(page)
    if type(page) == "string" then
        for i = 1, 6 do
            if string.lower(Catalog.Pages[i].name) == string.lower(page) then return i - 1 end
        end
        return nil
    end
    return page
end

function W.Show(win) win.visible = true win.gui.Enabled = true end
function W.Hide(win)
    win.visible = false
    win.gui.Enabled = false
    win.drag = nil
end
function W.Toggle(win) if win.visible then win:Hide() else win:Show() end end

function W.SelectPage(win, page, tab, focus)
    local p = resolvePage(page)
    if p == nil then return end
    win:select(p, tab, focus)
end

function W.IsEnabled(win, page, idx)
    local p = resolvePage(page)
    if p == nil or idx == nil then return nil end
    return win.state.data[p + 1][idx + 1].enabled
end

function W.SetEnabled(win, page, idx, enabled)
    local p = resolvePage(page)
    if p == nil or idx == nil then return end
    win.state.data[p + 1][idx + 1].enabled = enabled and true or false
end

function W.GetCardValues(win, page, idx)
    local p = resolvePage(page)
    if p == nil or idx == nil then return nil end
    return win.state.data[p + 1][idx + 1]
end

function W.Destroy(win)
    if win.loopConn then pcall(function() win.loopConn:Disconnect() end) end
    if win.blur then pcall(function() win.blur:Destroy() end) end
    if win.gui then pcall(function() win.gui:Destroy() end) end
    win.visible = false
end

-- ============================== library ==============================

local RezeGlass = {}
RezeGlass.Version = VERSION
RezeGlass.Catalog = Catalog
RezeGlass.Pages = Catalog.Pages
RezeGlass.Cards = Catalog.Cards

function RezeGlass.Create(options)
    if not pcall(function() return Instance.new("ScreenGui") end) then
        error("RezeGlass: ต้องรันใน Roblox (executor) ที่สร้าง Instance ได้")
    end
    local win = buildWindow(options)
    win.OnToggle = options and options.OnToggle
    win.OnValue = options and options.OnValue
    win.OnRequest = options and options.OnRequest
    if options and options.Page ~= nil then
        win:select(resolvePage(options.Page) or 2, options.Tab or 0, options.Focus)
    end
    return win
end

return RezeGlass
