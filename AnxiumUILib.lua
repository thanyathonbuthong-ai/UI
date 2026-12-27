--[[
    ╔══════════════════════════════════════════════════════════════════╗
    ║  AnxiumUILib  -  UI Library extracted from the Anxium script      ║
    ║  Look & animations are a 1:1 port of the original menu            ║
    ╚══════════════════════════════════════════════════════════════════╝

    local Library = loadstring(readfile("AnxiumUILib.lua"))()

    local Window = Library:CreateWindow({ Title = "ANXIUM", Version = "27092026" })
    local Visuals = Window:AddTab("Visuals")
    local Esp = Visuals:AddSection("ESP")
    Esp:AddToggle("2D Box ESP", { Color = Color3.fromRGB(160,120,255), Callback = function(v) end })
    Esp:AddSlider("Fill Rot Speed", { Min = 0.1, Max = 10, Default = 2, Callback = function(v) end })
    Esp:AddDropdown("Box Style", { Values = {"Full","Corner","Box3D"}, Default = "Full", Callback = function(v) end })

    (full API reference is at the bottom of this file / in example.lua)
]]

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local CoreGui          = game:GetService("CoreGui")
local RunService       = game:GetService("RunService")
local Lighting         = game:GetService("Lighting")
local TweenService     = game:GetService("TweenService")
local HttpService      = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer

-- ════════════════════════════════════════════════════════════════════
--  Library table / theme (values copied from the original script)
-- ════════════════════════════════════════════════════════════════════
local Library = {
    Name           = "Anxium",
    GuiName        = "AnxiumGui",
    Flags          = {},      -- Flags[flag] = current value
    Options        = {},      -- Options[flag] = element object (:Get / :Set)
    Features       = {},      -- ordered list of toggles (used by Active / Binds HUD)
    Keybinds       = {},      -- Keybinds[flag] = "KeyName"
    NotifyOnToggle = true,    -- "<name> enabled / disabled" notifications like the original
    NotifyOnColor  = true,    -- "<name> color set" notification like the original
    MenuOpen       = false,
    MenuKey        = "Insert",
    Font           = Enum.Font.GothamBold,
    FontId         = "GothamBold",
    Tabs           = {},      -- Tabs[name] = Tab object
    _conns         = {},
    _tracked       = {},
    _sliderFills   = {},
    _sectionLabels = {},
    _toggles       = {},
    _bindRows      = {},
    _tabButtons    = {},
    _tabFrames     = {},
    CurrentTab     = nil,
    _sideOrder     = 0,
}

local Theme = {
    Bg          = Color3.fromRGB(15, 17, 22),
    BgSecondary = Color3.fromRGB(20, 22, 28),
    BgTertiary  = Color3.fromRGB(28, 31, 40),
    Sidebar     = Color3.fromRGB(12, 14, 18),
    Card        = Color3.fromRGB(22, 24, 30),
    Text        = Color3.fromRGB(230, 232, 240),
    TextDim     = Color3.fromRGB(120, 125, 140),
    Accent      = Color3.fromRGB(160, 120, 255),
    AccentSoft  = Color3.fromRGB(120, 90, 210),
    ToggleOff   = Color3.fromRGB(45, 48, 58),
    ToggleOn    = Color3.fromRGB(160, 120, 255),
    Stroke      = Color3.fromRGB(40, 36, 55),
    TabActive   = Color3.fromRGB(30, 28, 42),
}
Library.Theme = Theme

-- default tab icons are Lucide icon names (https://lucide.dev/icons)
Library.TabIcons = {
    Combat   = "swords",
    Visuals  = "eye",
    Movement = "footprints",
    Settings = "settings",
    Configs  = "folder",
    Scripts  = "file-code",
}
-- used only when Lucide could not be loaded (original asset ids)
Library.TabIconsFallback = {
    Combat   = "rbxassetid://134242818164054",
    Visuals  = "rbxassetid://100033680381365",
    Movement = "rbxassetid://81589895647169",
    Settings = "rbxassetid://80758916183665",
    Configs  = "rbxassetid://74748492079329",
    Scripts  = "rbxassetid://79541605299928",
}

-- Lucide icon pack (sprite sheets, loaded once from GitHub and cached by the module)
Library.IconSource = "https://raw.githubusercontent.com/deividcomsono/lucide-roblox-direct/refs/heads/main/source.lua"

Library.FontOptions = {
    { name = "Gotham Bold",   id = "GothamBold" },
    { name = "Gotham",        id = "Gotham" },
    { name = "Gotham Medium", id = "GothamMedium" },
    { name = "Code",          id = "Code" },
    { name = "Builder Sans",  id = "BuilderSans" },
    { name = "Builder Mono",  id = "BuilderMono" },
    { name = "Roboto Mono",   id = "RobotoMono" },
    { name = "Nunito",        id = "Nunito" },
    { name = "Josefin Sans",  id = "JosefinSans" },
    { name = "Jura",          id = "Jura" },
    { name = "Ubuntu",        id = "Ubuntu" },
    { name = "Source Sans",   id = "SourceSans" },
    { name = "Arcade",        id = "Arcade" },
    { name = "Special Elite", id = "SpecialElite" },
    { name = "Fredoka One",   id = "FredokaOne" },
    { name = "Patrick Hand",  id = "PatrickHand" },
    { name = "Legacy",        id = "Legacy" },
    { name = "Highway",       id = "Highway" },
    { name = "SciFi",         id = "SciFi" },
    { name = "Cartoon",       id = "Cartoon" },
}

-- ════════════════════════════════════════════════════════════════════
--  Small helpers
-- ════════════════════════════════════════════════════════════════════
local function connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(Library._conns, c)
    return c
end

local function new(class, props, parent)
    local inst = Instance.new(class)
    if props then
        for k, v in pairs(props) do inst[k] = v end
    end
    if parent then inst.Parent = parent end
    return inst
end

local function corner(parent, radius)
    return new("UICorner", { CornerRadius = radius }, parent)
end

local function stroke(parent, color, thickness, transparency)
    return new("UIStroke", {
        Color = color, Thickness = thickness or 1, Transparency = transparency or 0,
    }, parent)
end

function Library:_Track(inst, prop)
    if not inst then return end
    prop = prop or "TextColor3"
    for _, e in ipairs(self._tracked) do
        if e.inst == inst and e.prop == prop then return end
    end
    table.insert(self._tracked, { inst = inst, prop = prop })
end

function Library.ColorToHex(col)
    local r = math.floor(col.R * 255 + 0.5)
    local g = math.floor(col.G * 255 + 0.5)
    local b = math.floor(col.B * 255 + 0.5)
    return string.format("#%02X%02X%02X", r, g, b)
end

function Library.HexToColor(str)
    if not str then return nil end
    str = tostring(str):gsub("#", ""):gsub("%s", "")
    if #str == 3 then
        str = str:sub(1,1)..str:sub(1,1)..str:sub(2,2)..str:sub(2,2)..str:sub(3,3)..str:sub(3,3)
    end
    if #str < 6 then return nil end
    local r = tonumber(str:sub(1, 2), 16)
    local g = tonumber(str:sub(3, 4), 16)
    local b = tonumber(str:sub(5, 6), 16)
    if not r or not g or not b then return nil end
    return Color3.fromRGB(r, g, b)
end

function Library.ResolveEnumFont(id)
    if typeof(id) == "EnumItem" then return id end
    local key = tostring(id or "GothamBold")
    local ok, f = pcall(function() return Enum.Font[key] end)
    if ok and f then return f end
    return Enum.Font.GothamBold
end

-- ════════════════════════════════════════════════════════════════════
--  Icons  (Lucide by name, or any rbxassetid:// / number)
--    "chevron-down" , "x" , "settings" , "rbxassetid://123" , 123
-- ════════════════════════════════════════════════════════════════════
function Library:LoadIcons()
    if self._lucideTried then return self.Lucide end
    self._lucideTried = true
    local ok, mod = pcall(function()
        return loadstring(game:HttpGet(self.IconSource))()
    end)
    if ok and type(mod) == "table" and type(mod.GetAsset) == "function" then
        self.Lucide = mod
    else
        warn("[AnxiumUILib] Lucide icons could not be loaded, falling back to asset ids / glyphs")
    end
    return self.Lucide
end

-- returns { Image, RectSize, RectOffset } or nil
function Library:GetIcon(name)
    if name == nil or name == "" then return nil end
    if typeof(name) == "number" then return { Image = "rbxassetid://" .. name } end
    name = tostring(name)
    if name:find("^rbxassetid://") or name:find("^rbxasset://") or name:find("^https?://") then
        return { Image = name }
    end
    local L = self:LoadIcons()
    if L then
        local ok, asset = pcall(L.GetAsset, name)
        if ok and asset and asset.Url then
            return { Image = asset.Url, RectSize = asset.ImageRectSize, RectOffset = asset.ImageRectOffset }
        end
    end
    return nil
end

-- puts an icon on an ImageLabel / ImageButton, returns true when something was applied
function Library:ApplyIcon(img, name, fallback)
    local d = self:GetIcon(name) or (fallback and self:GetIcon(fallback))
    if not d or not img then return false end
    img.Image = d.Image
    img.ImageRectSize = d.RectSize or Vector2.new(0, 0)
    img.ImageRectOffset = d.RectOffset or Vector2.new(0, 0)
    return true
end

function Library:CreateIcon(parent, name, props)
    props = props or {}
    local img = new("ImageLabel", {
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Size = props.Size or UDim2.fromOffset(16, 16),
        Position = props.Position or UDim2.new(0, 0, 0, 0),
        AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
        ImageColor3 = props.Color or Theme.TextDim,
        ScaleType = Enum.ScaleType.Fit, ZIndex = props.ZIndex or 1,
    }, parent)
    self:ApplyIcon(img, name, props.Fallback)
    return img
end

-- centered icon inside a button; falls back to a text glyph if icons are unavailable
function Library:GlyphIcon(btn, name, glyph, size)
    size = size or 12
    local img = new("ImageLabel", {
        Name = "Icon", BackgroundTransparency = 1, BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(size, size), ImageColor3 = Theme.Text,
        ScaleType = Enum.ScaleType.Fit, ZIndex = (btn.ZIndex or 1) + 1,
    }, btn)
    if not self:ApplyIcon(img, name) then
        img:Destroy()
        btn.Text = glyph or ""
        return nil
    end
    return img
end

-- ════════════════════════════════════════════════════════════════════
--  ScreenGui / blur / notification container
-- ════════════════════════════════════════════════════════════════════
function Library:_EnsureGui()
    if self.ScreenGui and self.ScreenGui.Parent then return self.ScreenGui end

    -- remove an old copy that has the same name
    pcall(function()
        local roots = { CoreGui }
        if gethui then table.insert(roots, gethui()) end
        for _, root in ipairs(roots) do
            local old = root:FindFirstChild(self.GuiName)
            if old then old:Destroy() end
        end
    end)

    local gui = Instance.new("ScreenGui")
    gui.Name = self.GuiName
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    local ok = pcall(function()
        if syn and syn.protect_gui then
            syn.protect_gui(gui)
            gui.Parent = CoreGui
        elseif gethui then
            gui.Parent = gethui()
        else
            gui.Parent = CoreGui
        end
    end)
    if not ok or not gui.Parent then
        gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
    self.ScreenGui = gui

    local blur = Instance.new("BlurEffect")
    blur.Name = "AnxiumMenuBlur"
    blur.Size = 0
    blur.Parent = Lighting
    self.BlurEffect = blur

    local container = new("Frame", {
        Name = "NotifContainer",
        Size = UDim2.new(0, 280, 1, -24),
        Position = UDim2.new(1, -296, 0, 12),
        BackgroundTransparency = 1,
    }, gui)
    new("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 8),
    }, container)
    self._NotifContainer = container

    return gui
end

-- ════════════════════════════════════════════════════════════════════
--  Draggable (same smoothing as the original: 0.08s Quad tween)
-- ════════════════════════════════════════════════════════════════════
function Library:MakeDraggable(uiFrame, dragHandle)
    local dragging, dragInput, dragStart, startPos
    local moveTween = nil
    dragHandle = dragHandle or uiFrame
    connect(dragHandle.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = uiFrame.Position
            if moveTween then pcall(function() moveTween:Cancel() end) moveTween = nil end
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    connect(dragHandle.InputChanged, function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    connect(UserInputService.InputChanged, function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            local goal = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
            if moveTween then pcall(function() moveTween:Cancel() end) end
            moveTween = TweenService:Create(
                uiFrame,
                TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { Position = goal }
            )
            moveTween:Play()
        end
    end)
end

-- ════════════════════════════════════════════════════════════════════
--  Notify
-- ════════════════════════════════════════════════════════════════════
function Library:Notify(title, message, duration)
    if self._suppressNotify then return end
    local icon
    if type(title) == "table" then          -- WindUI style: Notify({ Title, Content, Duration, Icon })
        local o = title
        title, message, duration, icon = o.Title, o.Content or o.Desc or o.Message, o.Duration, o.Icon
    end
    self:_EnsureGui()
    duration = duration or 2.6
    title = tostring(title or self.Name)
    message = tostring(message or "")

    local Card = new("Frame", {
        Name = "NotifCard",
        Size = UDim2.new(0, 268, 0, 48),
        BackgroundColor3 = Theme.BgSecondary,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    })
    corner(Card, UDim.new(0, 10))

    local Stroke = stroke(Card, Theme.Accent, 1, 1)
    self:_Track(Stroke, "Color")

    local AccentBar = new("Frame", {
        Name = "Accent",
        Size = UDim2.new(0, 3, 1, -10),
        Position = UDim2.new(0, 0, 0, 5),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
    }, Card)
    self:_Track(AccentBar, "BackgroundColor3")
    corner(AccentBar, UDim.new(1, 0))

    local IconBg = new("Frame", {
        Name = "IconBg",
        Size = UDim2.fromOffset(32, 32),
        Position = UDim2.new(0, 12, 0.5, -16),
        BackgroundColor3 = Theme.BgTertiary,
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
    }, Card)
    corner(IconBg, UDim.new(0, 8))

    local Icon = new("ImageLabel", {
        Name = "Icon",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(20, 20),
        Position = UDim2.new(0.5, -10, 0.5, -10),
        Image = "",
        ImageColor3 = Theme.Accent,
        ScaleType = Enum.ScaleType.Fit,
        ImageTransparency = 1,
    }, IconBg)
    self:_Track(Icon, "ImageColor3")
    self:ApplyIcon(Icon, icon or self.NotifyIcon or "bell", "rbxassetid://112102474509324")

    local TitleLbl = new("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -60, 0, 16),
        Position = UDim2.new(0, 52, 0, 8),
        Font = self.Font,
        TextSize = 12,
        TextColor3 = Theme.Accent,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = title,
        TextTransparency = 1,
    }, Card)
    self:_Track(TitleLbl, "TextColor3")

    local MsgLbl = new("TextLabel", {
        Name = "Message",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -60, 0, 16),
        Position = UDim2.new(0, 52, 0, 24),
        Font = self.Font,
        TextSize = 11,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = message,
        TextTransparency = 1,
    }, Card)

    Card.Parent = self._NotifContainer

    local tiIn = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    TweenService:Create(Card, tiIn, { BackgroundTransparency = 0.08 }):Play()
    TweenService:Create(Stroke, tiIn, { Transparency = 0.45 }):Play()
    TweenService:Create(TitleLbl, tiIn, { TextTransparency = 0 }):Play()
    TweenService:Create(MsgLbl, tiIn, { TextTransparency = 0.12 }):Play()
    TweenService:Create(Icon, tiIn, { ImageTransparency = 0 }):Play()

    task.delay(duration, function()
        if not Card or not Card.Parent then return end
        local tiOut = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
        TweenService:Create(Card, tiOut, { BackgroundTransparency = 1 }):Play()
        TweenService:Create(Stroke, tiOut, { Transparency = 1 }):Play()
        TweenService:Create(TitleLbl, tiOut, { TextTransparency = 1 }):Play()
        TweenService:Create(MsgLbl, tiOut, { TextTransparency = 1 }):Play()
        TweenService:Create(Icon, tiOut, { ImageTransparency = 1 }):Play()
        task.wait(0.3)
        pcall(function() Card:Destroy() end)
    end)
end

-- ════════════════════════════════════════════════════════════════════
--  Switch animation (toggle)
-- ════════════════════════════════════════════════════════════════════
function Library:_UpdateSwitch(state, bg, knob, featureName, instant)
    local info = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    pcall(function()
        if knob then
            knob.AnchorPoint = Vector2.new(0.5, 0.5)
            knob.Size = UDim2.new(0, 14, 0, 14)
        end
    end)
    local glow = bg and bg:FindFirstChild("SwitchGlow")
    local bgColor  = state and Theme.Accent or Theme.ToggleOff
    local knobPos  = state and UDim2.new(1, -9, 0.5, 0) or UDim2.new(0, 9, 0.5, 0)
    local glowGoal = state and { Transparency = 0.25, Thickness = 2 } or { Transparency = 0.92, Thickness = 1.5 }

    if instant then
        if bg then bg.BackgroundColor3 = bgColor end
        if knob then knob.Position = knobPos end
        if glow then glow.Transparency = glowGoal.Transparency glow.Thickness = glowGoal.Thickness end
    else
        if bg then TweenService:Create(bg, info, { BackgroundColor3 = bgColor }):Play() end
        if knob then TweenService:Create(knob, info, { Position = knobPos }):Play() end
        if glow then TweenService:Create(glow, info, glowGoal):Play() end
    end
    if featureName and Library.NotifyOnToggle then
        Library:Notify(Library.Name, featureName .. (state and " enabled" or " disabled"))
    end
    Library:UpdateActiveList()
    Library:UpdateBindList()
end

-- ════════════════════════════════════════════════════════════════════
--  Color picker popup (1:1 port of OpenRGBPicker)
-- ════════════════════════════════════════════════════════════════════
local Picker = {
    Frame = nil, Callback = nil, PreviewBtn = nil, Original = nil, Applied = false,
    H = 0.75, S = 0.55, V = 1, DraggingSV = false, DraggingHue = false,
    Selected = nil, Refresh = nil, SetFromColor = nil,
    Alpha = 0, UseAlpha = false, DraggingA = false, Layout = nil, OriginalAlpha = nil,
}

function Library:CloseColorPicker()
    if Picker.Frame then Picker.Frame.Visible = false end
    -- if the picker was closed without Apply, put the preview button back
    if Picker.PreviewBtn and Picker.Original and not Picker.Applied then
        pcall(function()
            Picker.PreviewBtn.BackgroundColor3 = Picker.Original
            if Picker.OriginalAlpha ~= nil then Picker.PreviewBtn.BackgroundTransparency = Picker.OriginalAlpha end
        end)
    end
    Picker.Callback = nil
    Picker.PreviewBtn = nil
    Picker.DraggingSV = false
    Picker.DraggingHue = false
    Picker.DraggingA = false
end

function Library:OpenColorPicker(currentColor, onApply, previewBtn, alpha)
    local gui = self:_EnsureGui()
    Picker.Callback = onApply
    Picker.PreviewBtn = previewBtn
    Picker.Applied = false
    Picker.UseAlpha = alpha ~= nil
    Picker.Alpha = alpha or 0
    Picker.OriginalAlpha = alpha

    local col0 = currentColor or Color3.fromRGB(180, 140, 255)
    Picker.Original = col0
    local h0, s0, v0 = col0:ToHSV()
    Picker.H, Picker.S, Picker.V = h0, s0, v0
    Picker.Selected = col0

    if not Picker.Frame then
        local F = new("Frame", {
            Name = "AnxiumRGBPicker",
            Size = UDim2.new(0, 230, 0, 268),
            Position = UDim2.new(0.5, -115, 0.5, -134),
            BackgroundColor3 = Color3.fromRGB(22, 22, 26),
            BorderSizePixel = 0,
            ZIndex = 120,
        }, gui)
        Picker.Frame = F
        corner(F, UDim.new(0, 8))
        stroke(F, Color3.fromRGB(55, 55, 65), 1)

        local title = new("TextLabel", {
            Name = "Title",
            Size = UDim2.new(1, -40, 0, 24),
            Position = UDim2.new(0, 10, 0, 4),
            BackgroundTransparency = 1,
            Text = "Color Picker",
            TextColor3 = Color3.fromRGB(230, 230, 235),
            TextSize = 13,
            Font = self.Font,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 121,
        }, F)

        local closeBtn = new("ImageButton", {
            Size = UDim2.new(0, 22, 0, 22),
            Position = UDim2.new(1, -28, 0, 5),
            BackgroundTransparency = 1,
            Image = "",
            ImageColor3 = Color3.fromRGB(200, 200, 210),
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 121,
        }, F)
        Library:ApplyIcon(closeBtn, "x", "rbxassetid://115678228554812")
        connect(closeBtn.MouseButton1Click, function() Library:CloseColorPicker() end)

        -- saturation / value square
        local satFrame = new("TextButton", {
            Name = "SatFrame",
            Size = UDim2.new(0, 180, 0, 160),
            Position = UDim2.new(0, 12, 0, 32),
            BackgroundColor3 = Color3.fromHSV(0.75, 1, 1),
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 121,
            ClipsDescendants = true,
        }, F)
        corner(satFrame, UDim.new(0, 4))

        local satWhite = new("Frame", {
            Name = "SatWhite", Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 122,
        }, satFrame)
        new("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(1, 1),
            }),
        }, satWhite)

        local satBlack = new("Frame", {
            Name = "SatBlack", Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 123,
        }, satFrame)
        new("UIGradient", {
            Rotation = 90,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(1, 0),
            }),
        }, satBlack)

        local svCursor = new("Frame", {
            Name = "SVCursor", Size = UDim2.new(0, 10, 0, 10),
            AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1,
            BorderSizePixel = 0, ZIndex = 125,
        }, satFrame)
        stroke(svCursor, Color3.new(1, 1, 1), 1.5)
        corner(svCursor, UDim.new(1, 0))

        -- hue strip
        local hueFrame = new("TextButton", {
            Name = "HueFrame",
            Size = UDim2.new(0, 18, 0, 160),
            Position = UDim2.new(0, 200, 0, 32),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 121,
        }, F)
        corner(hueFrame, UDim.new(0, 4))
        new("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.00, Color3.fromHSV(0, 1, 1)),
                ColorSequenceKeypoint.new(0.17, Color3.fromHSV(0.17, 1, 1)),
                ColorSequenceKeypoint.new(0.33, Color3.fromHSV(0.33, 1, 1)),
                ColorSequenceKeypoint.new(0.50, Color3.fromHSV(0.50, 1, 1)),
                ColorSequenceKeypoint.new(0.67, Color3.fromHSV(0.67, 1, 1)),
                ColorSequenceKeypoint.new(0.83, Color3.fromHSV(0.83, 1, 1)),
                ColorSequenceKeypoint.new(1.00, Color3.fromHSV(1, 1, 1)),
            }),
        }, hueFrame)

        local hueCursor = new("Frame", {
            Name = "HueCursor",
            Size = UDim2.new(1, 4, 0, 4),
            Position = UDim2.new(0.5, 0, 0, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            ZIndex = 125,
        }, hueFrame)
        stroke(hueCursor, Color3.fromRGB(30, 30, 35), 1)
        corner(hueCursor, UDim.new(0, 2))

        -- preview / hex / apply
        local preview = new("Frame", {
            Name = "Preview", Size = UDim2.new(0, 36, 0, 28),
            Position = UDim2.new(0, 12, 0, 202), BorderSizePixel = 0, ZIndex = 121,
        }, F)
        corner(preview, UDim.new(0, 5))
        stroke(preview, Color3.fromRGB(60, 60, 70), 1)

        local hexBox = new("TextBox", {
            Name = "HexBox",
            Size = UDim2.new(0, 90, 0, 28),
            Position = UDim2.new(0, 56, 0, 202),
            BackgroundColor3 = Color3.fromRGB(36, 36, 42),
            BorderSizePixel = 0,
            Text = "#B48CFF",
            TextColor3 = Color3.fromRGB(220, 220, 230),
            TextSize = 12,
            Font = self.Font,
            ClearTextOnFocus = false,
            ZIndex = 121,
        }, F)
        corner(hexBox, UDim.new(0, 5))

        local apply = new("TextButton", {
            Name = "ApplyBtn",
            Size = UDim2.new(0, 62, 0, 28),
            Position = UDim2.new(1, -74, 0, 202),
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            Text = "Apply",
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextSize = 12,
            Font = self.Font,
            ZIndex = 121,
        }, F)
        corner(apply, UDim.new(0, 5))
        self:_Track(apply, "BackgroundColor3")

        local hint = new("TextLabel", {
            Size = UDim2.new(1, -20, 0, 18),
            Position = UDim2.new(0, 12, 0, 238),
            BackgroundTransparency = 1,
            Text = "Drag on square / hue · Enter hex · Apply",
            TextColor3 = Color3.fromRGB(120, 120, 130),
            TextSize = 10,
            Font = self.Font,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 121,
        }, F)

        -- transparency bar (only shown when the element asks for Transparency)
        local alphaFrame = new("TextButton", {
            Name = "AlphaFrame", Size = UDim2.new(0, 180, 0, 12), Position = UDim2.new(0, 12, 0, 198),
            BackgroundColor3 = Color3.fromRGB(70, 70, 78), BorderSizePixel = 0, Text = "",
            AutoButtonColor = false, ZIndex = 121, Visible = false,
        }, F)
        corner(alphaFrame, UDim.new(0, 4))
        local alphaFill = new("Frame", {
            Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 122,
        }, alphaFrame)
        corner(alphaFill, UDim.new(0, 4))
        local alphaGrad = new("UIGradient", {
            Color = ColorSequence.new(Color3.new(1, 1, 1)),
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
        }, alphaFill)
        local alphaCursor = new("Frame", {
            Size = UDim2.new(0, 4, 1, 4), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
            BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 125,
        }, alphaFrame)
        stroke(alphaCursor, Color3.fromRGB(30, 30, 35), 1)
        corner(alphaCursor, UDim.new(0, 2))

        Picker.Layout = function(useAlpha)
            local dy = useAlpha and 22 or 0
            F.Size = UDim2.new(0, 230, 0, 268 + dy)
            preview.Position = UDim2.new(0, 12, 0, 202 + dy)
            hexBox.Position = UDim2.new(0, 56, 0, 202 + dy)
            apply.Position = UDim2.new(1, -74, 0, 202 + dy)
            hint.Position = UDim2.new(0, 12, 0, 238 + dy)
            alphaFrame.Visible = useAlpha and true or false
        end

        local function refreshFromHSV()
            local h, s, v = Picker.H, Picker.S, Picker.V
            local col = Color3.fromHSV(h, s, v)
            Picker.Selected = col
            satFrame.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
            preview.BackgroundColor3 = col
            hexBox.Text = Library.ColorToHex(col)
            svCursor.Position = UDim2.new(s, 0, 1 - v, 0)
            hueCursor.Position = UDim2.new(0.5, 0, h, 0)
            alphaGrad.Color = ColorSequence.new(col)
            alphaCursor.Position = UDim2.new(Picker.Alpha, 0, 0.5, 0)
            if Picker.PreviewBtn then
                pcall(function()
                    Picker.PreviewBtn.BackgroundColor3 = col
                    if Picker.UseAlpha then Picker.PreviewBtn.BackgroundTransparency = Picker.Alpha end
                end)
            end
        end
        Picker.Refresh = refreshFromHSV

        local function setFromColor(col)
            if not col then return end
            local h, s, v = col:ToHSV()
            Picker.H, Picker.S, Picker.V = h, s, v
            refreshFromHSV()
        end
        Picker.SetFromColor = setFromColor

        local function updateFromMouse(absPos, mode)
            if mode == "sv" then
                local ap, as = satFrame.AbsolutePosition, satFrame.AbsoluteSize
                if as.X <= 0 or as.Y <= 0 then return end
                Picker.S = math.clamp((absPos.X - ap.X) / as.X, 0, 1)
                Picker.V = 1 - math.clamp((absPos.Y - ap.Y) / as.Y, 0, 1)
                refreshFromHSV()
            elseif mode == "hue" then
                local ap, as = hueFrame.AbsolutePosition, hueFrame.AbsoluteSize
                if as.Y <= 0 then return end
                Picker.H = math.clamp((absPos.Y - ap.Y) / as.Y, 0, 1)
                refreshFromHSV()
            elseif mode == "alpha" then
                local ap, as = alphaFrame.AbsolutePosition, alphaFrame.AbsoluteSize
                if as.X <= 0 then return end
                Picker.Alpha = math.clamp((absPos.X - ap.X) / as.X, 0, 1)
                refreshFromHSV()
            end
        end

        connect(satFrame.MouseButton1Down, function()
            Picker.DraggingSV = true
            updateFromMouse(UserInputService:GetMouseLocation(), "sv")
        end)
        connect(hueFrame.MouseButton1Down, function()
            Picker.DraggingHue = true
            updateFromMouse(UserInputService:GetMouseLocation(), "hue")
        end)
        connect(alphaFrame.MouseButton1Down, function()
            Picker.DraggingA = true
            updateFromMouse(UserInputService:GetMouseLocation(), "alpha")
        end)
        connect(UserInputService.InputChanged, function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
            if not Picker.Frame or not Picker.Frame.Visible then return end
            if Picker.DraggingSV then
                updateFromMouse(input.Position, "sv")
            elseif Picker.DraggingHue then
                updateFromMouse(input.Position, "hue")
            elseif Picker.DraggingA then
                updateFromMouse(input.Position, "alpha")
            end
        end)
        connect(UserInputService.InputEnded, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                Picker.DraggingSV = false
                Picker.DraggingHue = false
                Picker.DraggingA = false
            end
        end)

        connect(hexBox.FocusLost, function()
            local c = Library.HexToColor(hexBox.Text)
            if c then
                setFromColor(c)
            else
                hexBox.Text = Library.ColorToHex(Picker.Selected or col0)
            end
        end)

        connect(apply.MouseButton1Click, function()
            local col = Picker.Selected or Color3.fromRGB(180, 140, 255)
            local cb = Picker.Callback
            Picker.Applied = true
            if cb then pcall(cb, col, Picker.UseAlpha and Picker.Alpha or nil) end
            if Picker.PreviewBtn then
                pcall(function() Picker.PreviewBtn.BackgroundColor3 = col end)
            end
            Library:CloseColorPicker()
        end)

        self:MakeDraggable(F, title)
        refreshFromHSV()
    end

    if Picker.Layout then Picker.Layout(Picker.UseAlpha) end
    if Picker.SetFromColor then Picker.SetFromColor(col0) end
    Picker.Frame.Visible = true
end

-- ════════════════════════════════════════════════════════════════════
--  Tabs / search / menu open-close
-- ════════════════════════════════════════════════════════════════════
local Elements = {}          -- element builders shared by Tab and Section
local WindowMethods = {}     -- methods of the object returned by CreateWindow
WindowMethods.__index = WindowMethods

function Library:SwitchTab(tabName)
    self.CurrentTab = tabName
    for name, frame in pairs(self._tabFrames) do
        frame.Visible = (name == tabName)
    end
    for name, btn in pairs(self._tabButtons) do
        local label = btn:FindFirstChild("TabLabel")
        local icon = btn:FindFirstChild("TabIcon")
        local accent = btn:FindFirstChild("ActiveAccent")
        if name == tabName then
            btn.BackgroundColor3 = Theme.TabActive
            btn.BackgroundTransparency = 0
            btn.TextColor3 = Theme.Text
            if label then label.TextColor3 = Theme.Text end
            if icon then icon.ImageColor3 = Theme.Accent end
            if accent then
                accent.Visible = true
                accent.BackgroundColor3 = Theme.Accent
            end
        else
            btn.BackgroundColor3 = Theme.TabActive
            btn.BackgroundTransparency = 1
            btn.TextColor3 = Theme.TextDim
            if label then label.TextColor3 = Theme.TextDim end
            if icon then icon.ImageColor3 = Theme.TextDim end
            if accent then
                accent.Visible = false
                accent.BackgroundColor3 = Theme.Accent
            end
        end
    end
    if self.TitleLabel then self.TitleLabel.Text = tabName end
end

function Library:ApplySearch(query)
    query = string.lower(tostring(query or "")):gsub("^%s+", ""):gsub("%s+$", "")
    local searching = query ~= ""
    self._SearchQuery = query

    for tabName, btn in pairs(self._tabButtons) do
        local scroll = self._tabFrames[tabName]
        local tabHit = (not searching) or (string.find(string.lower(tabName), query, 1, true) ~= nil)
        local anyRow = false
        if scroll then
            for _, d in ipairs(scroll:GetDescendants()) do
                if d:IsA("Frame") or d:IsA("TextButton") then
                    local st = nil
                    pcall(function() st = d:GetAttribute("AnxiumSearchText") end)
                    if st and st ~= "" then
                        local hit = (not searching) or (string.find(st, query, 1, true) ~= nil)
                        d.Visible = hit
                        if hit then anyRow = true end
                    end
                end
            end
            for _, ch in ipairs(scroll:GetChildren()) do
                if ch:IsA("Frame") and ch:FindFirstChild("GroupContent") then
                    local content = ch:FindFirstChild("GroupContent")
                    local show = not searching
                    if content then
                        for _, r in ipairs(content:GetChildren()) do
                            if r:IsA("GuiObject") and r.Visible and r:GetAttribute("AnxiumSearchText") then
                                show = true
                                break
                            end
                        end
                    end
                    if searching then ch.Visible = show or tabHit end
                    if not searching then ch.Visible = true end
                    if show then anyRow = true end
                end
            end
        end
        local showTab = (not searching) or tabHit or anyRow
        if btn then btn.Visible = showTab end
    end
end

function Library:SetMenuOpen(open)
    if not self.MainFrame then return end
    self.MenuOpen = open and true or false
    local MainFrame = self.MainFrame
    local tweenInfo = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    if self.MenuOpen then
        MainFrame.Visible = true
        MainFrame.Size = UDim2.new(0, 680, 0, 440)
        MainFrame.BackgroundTransparency = 1
        TweenService:Create(MainFrame, tweenInfo, { Size = UDim2.new(0, 720, 0, 480), BackgroundTransparency = 0 }):Play()
        TweenService:Create(self.BlurEffect, tweenInfo, { Size = 18 }):Play()
    else
        TweenService:Create(MainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
            { Size = UDim2.new(0, 680, 0, 440), BackgroundTransparency = 1 }):Play()
        TweenService:Create(self.BlurEffect, tweenInfo, { Size = 0 }):Play()
        task.delay(0.26, function()
            if not Library.MenuOpen then MainFrame.Visible = false end
        end)
    end
    if self.OnMenuToggle then pcall(self.OnMenuToggle, self.MenuOpen) end
end

function Library:ToggleMenu()
    self:SetMenuOpen(not self.MenuOpen)
end

-- ════════════════════════════════════════════════════════════════════
--  Accent (theme color) / font
-- ════════════════════════════════════════════════════════════════════
function Library:SetAccent(color, silent)
    if typeof(color) ~= "Color3" then return end
    Theme.Accent = color
    Theme.ToggleOn = color

    if self._ThemeColorBtn then pcall(function() self._ThemeColorBtn.BackgroundColor3 = color end) end
    if self.WatermarkGrad then pcall(function() self.WatermarkGrad.Color = self:_WatermarkGradient() end) end

    pcall(function()
        if self.TitleLabel then self.TitleLabel.TextColor3 = Theme.Text end
        if self.LogoLabel then self.LogoLabel.TextColor3 = Color3.fromRGB(255, 255, 255) end
        if self.VersionTag then self.VersionTag.TextColor3 = Theme.TextDim end
        if self.ToggleStroke then self.ToggleStroke.Color = Color3.fromRGB(55, 55, 65) end
        if self.ToggleButton then self.ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255) end
    end)

    pcall(function()
        for _, btn in pairs(self._tabButtons) do
            local accent = btn:FindFirstChild("ActiveAccent")
            if accent then accent.BackgroundColor3 = color end
        end
        if self.CurrentTab then self:SwitchTab(self.CurrentTab) end
    end)

    for _, lbl in ipairs(self._sectionLabels) do
        if lbl and lbl.Parent then lbl.TextColor3 = color end
    end

    for _, t in ipairs(self._toggles) do
        if t.Value == true and t.Bg and t.Bg.Parent then t.Bg.BackgroundColor3 = color end
    end

    for _, fill in ipairs(self._sliderFills) do
        if fill and fill.Parent then fill.BackgroundColor3 = color end
    end

    pcall(function()
        for _, frame in pairs(self._tabFrames) do
            if frame and frame:IsA("ScrollingFrame") then frame.ScrollBarImageColor3 = color end
        end
        if self.ActiveContainer then self.ActiveContainer.ScrollBarImageColor3 = color end
        if self.BindListContainer then self.BindListContainer.ScrollBarImageColor3 = color end
    end)

    pcall(function() self:UpdateActiveList() end)
    pcall(function() self:UpdateBindList() end)

    for _, e in ipairs(self._tracked) do
        local inst, prop = e.inst, e.prop or "TextColor3"
        if inst and inst.Parent then
            pcall(function()
                if prop == "BackgroundColor3" then
                    inst.BackgroundColor3 = color
                elseif prop == "ImageColor3" then
                    inst.ImageColor3 = color
                elseif prop == "Color" then
                    inst.Color = color
                elseif prop == "TextColor3" then
                    inst.TextColor3 = color
                elseif inst:IsA("UIStroke") then
                    inst.Color = color
                elseif inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
                    inst.ImageColor3 = color
                elseif inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
                    inst.TextColor3 = color
                elseif inst:IsA("GuiObject") then
                    inst.BackgroundColor3 = color
                end
            end)
        end
    end

    for _, d in ipairs(self._dropdowns or {}) do pcall(d._Refresh) end
    if not silent then self:Notify("Theme", "Theme color applied") end
    if self.OnAccentChanged then pcall(self.OnAccentChanged, color) end
end

function Library:SetFont(fontId)
    fontId = tostring(fontId or "GothamBold")
    self.FontId = fontId
    self.Font = self.ResolveEnumFont(fontId)
    local font = self.Font

    local function applyTo(gui)
        if not gui then return end
        for _, d in ipairs(gui:GetDescendants()) do
            if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
                local skip = false
                pcall(function()
                    if d:GetAttribute("AnxiumFontPreview") then skip = true end
                    if d:GetAttribute("AnxiumLockFont") then skip = true end
                end)
                if not skip then pcall(function() d.Font = font end) end
            end
        end
    end
    pcall(function() applyTo(self.ScreenGui) end)
    if self.OnFontChanged then pcall(self.OnFontChanged, fontId, font) end
end

-- ════════════════════════════════════════════════════════════════════
--  Window
-- ════════════════════════════════════════════════════════════════════
function Library:CreateWindow(opts)
    opts = opts or {}
    self.Name    = opts.Name or self.Name
    self.GuiName = opts.GuiName or self.GuiName
    if opts.MenuKey then
        self.MenuKey = typeof(opts.MenuKey) == "EnumItem" and opts.MenuKey.Name or tostring(opts.MenuKey)
    end
    if opts.Font then self.FontId = tostring(opts.Font) self.Font = self.ResolveEnumFont(opts.Font) end
    if opts.Accent then Theme.Accent = opts.Accent Theme.ToggleOn = opts.Accent end
    if opts.NotifyIcon then self.NotifyIcon = opts.NotifyIcon end

    local gui = self:_EnsureGui()
    local Font = self.Font

    -- floating open button -------------------------------------------------
    local ToggleButton = new("TextButton", {
        Name = "AnxiumToggleButton",
        Size = UDim2.new(0, 128, 0, 28),
        Position = UDim2.new(0.02, 0, 0.42, 0),
        BackgroundColor3 = Color3.fromRGB(15, 17, 22),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Text = "  " .. (opts.ToggleText or "anxium"),
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 12,
        Font = Font,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClipsDescendants = true,
    }, gui)
    local ToggleIcon = new("ImageLabel", {
        Name = "ToggleIcon",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -6, 0.5, 0),
        Size = UDim2.fromOffset(20, 20),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Image = "rbxassetid://84168857053009",
        ScaleType = Enum.ScaleType.Fit,
        ZIndex = 2,
    }, ToggleButton)
    if opts.ToggleIcon then self:ApplyIcon(ToggleIcon, opts.ToggleIcon) end
    self.ToggleStroke = stroke(ToggleButton, Color3.fromRGB(55, 55, 65), 1, 0.25)
    pcall(function()
        ToggleButton.TextStrokeTransparency = 1
        ToggleButton.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    end)
    corner(ToggleButton, UDim.new(0, 6))
    self:MakeDraggable(ToggleButton)
    self.ToggleButton = ToggleButton
    if opts.HideToggleButton then ToggleButton.Visible = false end

    -- main frame -------------------------------------------------------------
    local MainFrame = new("Frame", {
        Name = "AnxiumMainFrame",
        Size = UDim2.new(0, 720, 0, 480),
        Position = UDim2.new(0.5, -360, 0.5, -240),
        BackgroundColor3 = Theme.Bg,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Visible = false,
        ClipsDescendants = true,
    }, gui)
    corner(MainFrame, UDim.new(0, 10))
    self.MainFrame = MainFrame

    -- sidebar ----------------------------------------------------------------
    local Sidebar = new("Frame", {
        Size = UDim2.new(0, 168, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = Theme.Sidebar,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
    }, MainFrame)
    corner(Sidebar, UDim.new(0, 10))
    new("Frame", {
        Size = UDim2.new(0, 12, 1, 0),
        Position = UDim2.new(1, -12, 0, 0),
        BackgroundColor3 = Theme.Sidebar,
        BorderSizePixel = 0,
    }, Sidebar)
    self.Sidebar = Sidebar

    local SidebarTop = new("Frame", {
        Name = "SidebarTop",
        Size = UDim2.new(1, 0, 0, 78),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, Sidebar)

    local LogoLabel = new("TextLabel", {
        Size = UDim2.new(1, -20, 0, 28),
        Position = UDim2.new(0, 14, 0, 10),
        BackgroundTransparency = 1,
        Text = opts.Title or "ANXIUM",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 18,
        Font = Enum.Font.GothamBlack,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, SidebarTop)
    self.LogoLabel = LogoLabel

    local SearchFrame = new("Frame", {
        Name = "SearchFrame",
        Size = UDim2.new(1, -16, 0, 30),
        Position = UDim2.new(0, 8, 0, 40),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.94,
        BorderSizePixel = 0,
    }, SidebarTop)
    corner(SearchFrame, UDim.new(0, 6))
    stroke(SearchFrame, Theme.Stroke, 1, 0.55)

    local IconSearch = new("ImageLabel", {
        Name = "IconSearch",
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 8, 0.5, 0),
        Size = UDim2.new(0, 15, 0, 15),
        Image = "",
        ImageColor3 = Theme.TextDim,
    }, SearchFrame)
    self:ApplyIcon(IconSearch, "search", "rbxassetid://71309835376233")

    local SearchBox = new("TextBox", {
        Name = "SearchBox",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Position = UDim2.new(0, 28, 0, 0),
        Size = UDim2.new(1, -32, 1, 0),
        Font = Font,
        PlaceholderText = "Search",
        PlaceholderColor3 = Theme.TextDim,
        Text = "",
        TextColor3 = Theme.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
    }, SearchFrame)
    self.SearchBox = SearchBox

    new("Frame", {
        Name = "SidebarDiv2",
        Size = UDim2.new(1, -16, 0, 1),
        Position = UDim2.new(0, 8, 0, 80),
        BackgroundColor3 = Theme.Stroke,
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
    }, Sidebar)

    local SidebarTabs = new("ScrollingFrame", {
        Name = "SidebarTabs",
        Size = UDim2.new(1, -12, 1, -150),
        Position = UDim2.new(0, 6, 0, 88),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, Sidebar)
    new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, SidebarTabs)
    self.SidebarTabs = SidebarTabs

    -- profile bar --------------------------------------------------------------
    if opts.Profile ~= false then
        local ProfileBar = new("Frame", {
            Name = "ProfileBar",
            Size = UDim2.new(1, -12, 0, 52),
            Position = UDim2.new(0, 6, 1, -58),
            BackgroundColor3 = Theme.BgTertiary,
            BackgroundTransparency = 0.25,
            BorderSizePixel = 0,
        }, Sidebar)
        corner(ProfileBar, UDim.new(0, 8))

        local ProfileAvatar = new("ImageLabel", {
            Name = "Avatar",
            Size = UDim2.new(0, 34, 0, 34),
            Position = UDim2.new(0, 8, 0.5, -17),
            BackgroundColor3 = Theme.BgTertiary,
            BorderSizePixel = 0,
            Image = "",
        }, ProfileBar)
        corner(ProfileAvatar, UDim.new(1, 0))

        new("TextLabel", {
            Size = UDim2.new(1, -52, 0, 16),
            Position = UDim2.new(0, 48, 0, 10),
            BackgroundTransparency = 1,
            Text = opts.ProfileName or LocalPlayer.DisplayName or LocalPlayer.Name,
            TextColor3 = Theme.Text,
            TextSize = 12,
            Font = Font,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, ProfileBar)
        new("TextLabel", {
            Size = UDim2.new(1, -52, 0, 14),
            Position = UDim2.new(0, 48, 0, 28),
            BackgroundTransparency = 1,
            Text = opts.ProfileSub or ("@" .. LocalPlayer.Name),
            TextColor3 = Theme.TextDim,
            TextSize = 10,
            Font = Font,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, ProfileBar)

        task.spawn(function()
            local ok, thumb = pcall(function()
                return Players:GetUserThumbnailAsync(
                    LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
            end)
            if ok and thumb and ProfileAvatar then ProfileAvatar.Image = thumb end
        end)
    end

    -- header -------------------------------------------------------------------
    local Header = new("Frame", {
        Size = UDim2.new(1, -168, 0, 44),
        Position = UDim2.new(0, 168, 0, 0),
        BackgroundColor3 = Theme.Bg,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
    }, MainFrame)
    corner(Header, UDim.new(0, 10))
    new("Frame", {
        Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 1, -12),
        BackgroundColor3 = Theme.Bg, BorderSizePixel = 0,
    }, Header)
    new("Frame", {
        Size = UDim2.new(0, 14, 1, 0), Position = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = Theme.Bg, BorderSizePixel = 0,
    }, Header)
    new("Frame", {
        Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1),
        BackgroundColor3 = Theme.Stroke, BackgroundTransparency = 0.4,
        BorderSizePixel = 0, ZIndex = 2,
    }, Header)

    self.TitleLabel = new("TextLabel", {
        Size = UDim2.new(0.5, 0, 1, 0),
        Position = UDim2.new(0, 16, 0, 0),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = Theme.Text,
        TextSize = 15,
        Font = Font,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, Header)

    self.VersionTag = new("TextLabel", {
        Size = UDim2.new(0, 120, 1, 0),
        Position = UDim2.new(1, -130, 0, 0),
        BackgroundTransparency = 1,
        Text = tostring(opts.Version or ""),
        TextColor3 = Theme.TextDim,
        TextSize = 11,
        Font = Font,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, Header)

    self:MakeDraggable(MainFrame, Header)
    self:MakeDraggable(MainFrame, LogoLabel)

    -- events -------------------------------------------------------------------
    connect(SearchBox:GetPropertyChangedSignal("Text"), function() Library:ApplySearch(SearchBox.Text) end)
    connect(SearchBox.FocusLost, function() Library:ApplySearch(SearchBox.Text) end)
    connect(ToggleButton.MouseButton1Click, function() Library:ToggleMenu() end)

    local Window = setmetatable({ Library = self, MainFrame = MainFrame, Tabs = self.Tabs }, WindowMethods)
    self.Window = Window
    return Window
end

function WindowMethods:SetOpen(v) Library:SetMenuOpen(v) end
function WindowMethods:Toggle() Library:ToggleMenu() end
function WindowMethods:SelectTab(name) Library:SwitchTab(name) end
function WindowMethods:Notify(...) Library:Notify(...) end
function WindowMethods:SetTitle(text) Library.LogoLabel.Text = tostring(text) end
function WindowMethods:SetVersion(text) Library.VersionTag.Text = tostring(text) end
function WindowMethods:SetToggleButtonVisible(v) Library.ToggleButton.Visible = v and true or false end
function WindowMethods:Destroy() Library:Unload() end

-- ════════════════════════════════════════════════════════════════════
--  Tabs and sections
-- ════════════════════════════════════════════════════════════════════
local TabMethods = {}

function WindowMethods:AddTab(name, icon, order)
    if type(name) == "table" then            -- WindUI style: Window:Tab({ Title, Icon })
        local o = name
        name, icon, order = o.Title or o.Name, o.Icon, o.Order
    end
    name = tostring(name)
    local SidebarTabs = self.TabParent or Library.SidebarTabs
    if not order then
        if self.TabParent then
            self._tabOrder = (self._tabOrder or 0) + 1
            order = self._tabOrder
        else
            Library._sideOrder = Library._sideOrder + 1
            order = Library._sideOrder
        end
    end
    local MainFrame = Library.MainFrame

    local Btn = new("TextButton", {
        Name = "Tab_" .. name,
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Theme.TabActive,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = order,
    }, SidebarTabs)
    corner(Btn, UDim.new(0, 6))

    local Accent = new("Frame", {
        Name = "ActiveAccent",
        Size = UDim2.new(0, 3, 0, 16),
        Position = UDim2.new(0, 4, 0.5, -8),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Visible = false,
    }, Btn)
    corner(Accent, UDim.new(1, 0))

    local TabIcon = new("ImageLabel", {
        Name = "TabIcon",
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.new(0, 12, 0.5, -8),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Image = "",
        ImageColor3 = Theme.TextDim,
        ScaleType = Enum.ScaleType.Fit,
    }, Btn)
    Library:ApplyIcon(TabIcon, icon or Library.TabIcons[name], Library.TabIconsFallback[name])

    new("TextLabel", {
        Name = "TabLabel",
        Size = UDim2.new(1, -36, 1, 0),
        Position = UDim2.new(0, 34, 0, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.TextDim,
        TextSize = 13,
        Font = Library.Font,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, Btn)

    connect(Btn.MouseButton1Click, function()
        local t = Library.Tabs[name]
        if t and t.Locked then return end
        Library:SwitchTab(name)
    end)

    local Scroll = new("ScrollingFrame", {
        Size = UDim2.new(1, -184, 1, -56),
        Position = UDim2.new(0, 176, 0, 52),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, MainFrame)
    new("UIListLayout", {
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, Scroll)
    new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 20) }, Scroll)

    Library._tabButtons[name] = Btn
    Library._tabFrames[name] = Scroll

    local Tab = setmetatable({
        IsTab = true, Name = name, Button = Btn, Scroll = Scroll,
        Host = Scroll, InGroup = false, _order = 0,
    }, { __index = function(_, k) return TabMethods[k] or Elements[k] end })
    self.Tabs[name] = Tab
    table.insert(self.Tabs, Tab)

    if not Library.CurrentTab then Library:SwitchTab(name) end
    return Tab
end

local SectionMethods = {}

-- Tab:AddSection("Title", { Icon = "eye", Opened = true })  or  Tab:Section({ Title = "...", Icon = "..." })
function TabMethods:AddSection(title, opts)
    local tab = self
    if type(title) == "table" then opts = title title = opts.Title end
    opts = type(opts) == "table" and opts or {}
    title = tostring(title or "Section")
    tab._order = tab._order + 1

    local card = new("Frame", {
        Name = "Group_" .. tostring(title):gsub("%s+", "_"),
        Size = UDim2.new(0.96, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Color3.fromRGB(20, 22, 28),
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        LayoutOrder = opts.Order or tab._order,
        ClipsDescendants = false,
    }, tab.Scroll)
    corner(card, UDim.new(0, 10))
    stroke(card, Color3.fromRGB(40, 42, 52), 1, 0.25)
    new("UIPadding", {
        PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
    }, card)
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5) }, card)

    local header = new("Frame", {
        Name = "GroupHeader", Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = 0,
    }, card)
    local titleX = 0
    if opts.Icon then
        Library:CreateIcon(header, opts.Icon, { Size = UDim2.fromOffset(14, 14), Position = UDim2.new(0, 0, 0.5, -7) })
        titleX = 20
    end
    local head = new("TextLabel", {
        Name = "GroupTitle",
        Size = UDim2.new(1, -(titleX + 22), 1, 0),
        Position = UDim2.new(0, titleX, 0, 0),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Theme.Text,
        TextSize = 13,
        Font = Library.Font,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, header)
    table.insert(Library._sectionLabels, head)

    local chevron = Library:CreateIcon(header, "chevron-down", {
        Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
    })
    local headBtn = new("TextButton", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 2,
    }, header)

    local content = new("Frame", {
        Name = "GroupContent",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = 1,
    }, card)
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }, content)

    local Section = setmetatable({
        IsSection = true, Name = title, Tab = tab, Card = card, Title = head,
        Host = content, InGroup = true, _order = 0, Opened = true,
        _chevron = chevron, _titleLbl = head,
    }, { __index = function(_, k)
        local v = SectionMethods[k]
        if v ~= nil then return v end
        return Elements[k]
    end })

    connect(headBtn.MouseButton1Click, function() Section:Toggle() end)
    if opts.Opened == false then Section:SetOpened(false, true) end

    tab.CurrentSection = Section   -- later tab:AddX() calls go into this section (same as the original)
    return Section
end

function SectionMethods:SetOpened(open, instant)
    self.Opened = open and true or false
    self.Host.Visible = self.Opened
    local goal = { Rotation = self.Opened and 0 or -90 }
    if instant then self._chevron.Rotation = goal.Rotation
    else TweenService:Create(self._chevron, TweenInfo.new(0.2, Enum.EasingStyle.Quint), goal):Play() end
end
function SectionMethods:Open() self:SetOpened(true) end
function SectionMethods:Close() self:SetOpened(false) end
function SectionMethods:Toggle() self:SetOpened(not self.Opened) end
function SectionMethods:SetTitle(t) self._titleLbl.Text = tostring(t) self.Name = tostring(t) end
function SectionMethods:Destroy()
    if self.Tab.CurrentSection == self then self.Tab.CurrentSection = nil end
    pcall(function() self.Card:Destroy() end)
end

-- ════════════════════════════════════════════════════════════════════
--  Element builders (shared by Tab / Section / HStack / VStack)
--  Every builder accepts BOTH call styles:
--      Section:AddToggle("Name", { ... })        (own style)
--      Section:Toggle({ Title = "Name", ... })   (WindUI style)
-- ════════════════════════════════════════════════════════════════════
local TextService = game:GetService("TextService")

local function target(self)
    if self.IsTab and self.CurrentSection then return self.CurrentSection end
    return self
end
local function nextOrder(c) c._order = c._order + 1 return c._order end
local function rowSize(c, h) return UDim2.new(c.InGroup and 1 or 0.96, 0, 0, h) end
local function tagSearch(row, name)
    pcall(function() row:SetAttribute("AnxiumSearchText", string.lower(tostring(name or ""))) end)
end
local function register(flag, obj)
    Library.Options[flag] = obj
    Library.Flags[flag] = obj.Value
end
local function label(parent, props)
    props.BackgroundTransparency = 1
    props.Font = props.Font or Library.Font
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    return new("TextLabel", props, parent)
end
local function norm(a, b)
    if type(a) == "table" then return tostring(a.Title or a.Name or "Element"), a end
    if type(b) == "function" then b = { Callback = b } end
    return tostring(a or "Element"), b or {}
end
local function pick(...)
    for i = 1, select("#", ...) do
        local v = select(i, ...)
        if v ~= nil then return v end
    end
end
local function cardBg(c, style)
    if style == "card" then return Theme.Card, 0 end
    if c.InGroup then return Color3.fromRGB(28, 31, 40), 0.15 end
    return Theme.Card, 0
end

-- base row: card + (icon) + title + (desc). o = { Reserve, Style, Corner, Stroke, StrokeT, NoIcon, TitleSize }
local function newRow(c, title, opts, baseH, o)
    o = o or {}
    local bg, tr = cardBg(c, o.Style)
    local hasDesc = opts.Desc ~= nil and tostring(opts.Desc) ~= ""
    local ctx = { c = c, baseH = baseH, reserve = o.Reserve or 12, iconX = 12 }
    local Row = new("Frame", {
        Size = rowSize(c, baseH + (hasDesc and 12 or 0)),
        BackgroundColor3 = bg, BackgroundTransparency = tr, BorderSizePixel = 0,
        LayoutOrder = nextOrder(c),
    }, c.Host)
    ctx.Row = Row
    tagSearch(Row, title)
    corner(Row, UDim.new(0, o.Corner or 6))
    if o.Stroke ~= false then
        ctx.Stroke = stroke(Row, Theme.Accent, 1, o.StrokeT or 0.82)
        Library:_Track(ctx.Stroke, "Color")
    end
    if opts.Icon and not o.NoIcon then
        ctx.IconImg = Library:CreateIcon(Row, opts.Icon, {
            Size = UDim2.fromOffset(16, 16), Position = UDim2.new(0, 12, 0.5, -8),
            Color = opts.IconColor or Theme.TextDim,
        })
        ctx.iconX = 36
    end
    ctx.Title = label(Row, { Name = "Title", Text = title, TextColor3 = Theme.Text, TextSize = o.TitleSize or 12 })
    ctx.Desc = label(Row, {
        Name = "Desc", Text = hasDesc and tostring(opts.Desc) or "", TextColor3 = Theme.TextDim,
        TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd, Visible = hasDesc,
    })
    function ctx.layout()
        local w = -(ctx.iconX + ctx.reserve)
        if ctx.Desc.Visible then
            ctx.Title.Position = UDim2.new(0, ctx.iconX, 0, 5)
            ctx.Title.Size = UDim2.new(1, w, 0, 16)
            ctx.Desc.Position = UDim2.new(0, ctx.iconX, 0, 22)
            ctx.Desc.Size = UDim2.new(1, w, 0, 14)
        else
            ctx.Title.Position = UDim2.new(0, ctx.iconX, 0, 0)
            ctx.Title.Size = UDim2.new(1, w, 1, 0)
        end
    end
    ctx.layout()
    return ctx
end

-- common methods: SetTitle / SetDesc / Lock / Unlock / Highlight / Destroy
local function decorate(obj, ctx)
    local Row = ctx.Row
    obj.Row = Row
    obj.Locked = false
    obj._ctx = ctx
    function obj:SetTitle(t)
        t = tostring(t)
        self.Name = t
        if self._setTitleText then self._setTitleText(t) else ctx.Title.Text = t end
        tagSearch(Row, t)
    end
    function obj:SetDesc(d)
        d = d ~= nil and tostring(d) or ""
        local has = d ~= ""
        ctx.Desc.Text = d
        ctx.Desc.Visible = has
        Row.Size = rowSize(ctx.c, ctx.baseH + (has and 12 or 0))
        ctx.layout()
    end
    local overlay
    function obj:Lock()
        self.Locked = true
        if not overlay then
            overlay = new("Frame", {
                Name = "LockOverlay", Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0),
                BackgroundTransparency = 0.5, BorderSizePixel = 0, Active = true, ZIndex = 20,
            }, Row)
            corner(overlay, UDim.new(0, 8))
            Library:CreateIcon(overlay, "lock", {
                Size = UDim2.fromOffset(14, 14), Position = UDim2.new(1, -26, 0.5, -7),
                Color = Theme.TextDim, ZIndex = 21,
            })
        end
        overlay.Visible = true
        if self._onLock then self._onLock(true) end
    end
    function obj:Unlock()
        self.Locked = false
        if overlay then overlay.Visible = false end
        if self._onLock then self._onLock(false) end
    end
    function obj:Highlight()
        task.spawn(function()
            local st = stroke(Row, Theme.Accent, 2, 1)
            local ti = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            TweenService:Create(st, ti, { Transparency = 0 }):Play()
            task.wait(0.7)
            TweenService:Create(st, ti, { Transparency = 1 }):Play()
            task.wait(0.25)
            pcall(function() st:Destroy() end)
        end)
    end
    function obj:Destroy()
        pcall(function() Row:Destroy() end)
        if self.Flag then Library.Options[self.Flag] = nil Library.Flags[self.Flag] = nil end
        for _, list in ipairs({ Library.Features, Library._toggles }) do
            for i, f in ipairs(list) do if f == self then table.remove(list, i) break end end
        end
        Library:UpdateActiveList()
        Library:UpdateBindList()
    end
    if ctx.opts and ctx.opts.Locked then obj:Lock() end
end

-- ── Toggle (switch or checkbox, optional color button) ───────────────
function Elements:AddToggle(a, b)
    local name, opts = norm(a, b)
    local c = target(self)
    local flag = opts.Flag or name
    local isCheck = (opts.Type == "Checkbox")
    local hasColor = opts.Color ~= nil
    local ctx = newRow(c, name, opts, 34, { Reserve = (isCheck and 44 or 62) + (hasColor and 34 or 0) })
    ctx.opts = opts
    local Row = ctx.Row

    local obj = { Type = "Toggle", Name = name, Flag = flag, Value = false,
                  Color = opts.Color, Bindable = opts.Bindable ~= false }

    -- whole-row click (sits under every other control)
    local RowBtn = new("TextButton", {
        Name = "RowButton", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, ZIndex = 0,
    }, Row)

    if hasColor then
        local colBtn = new("TextButton", {
            Name = "ColorBtn", Size = UDim2.new(0, 22, 0, 22),
            Position = UDim2.new(1, isCheck and -62 or -82, 0.5, -11),
            BackgroundColor3 = opts.Color, BorderSizePixel = 0, Text = "", ZIndex = 2,
        }, Row)
        corner(colBtn, UDim.new(0, 5))
        stroke(colBtn, Color3.fromRGB(70, 70, 80), 1)
        obj.ColorBtn = colBtn
        connect(colBtn.MouseButton1Click, function()
            Library:OpenColorPicker(obj.Color or Theme.Accent, function(col)
                obj.Color = col
                colBtn.BackgroundColor3 = col
                if opts.ColorCallback then pcall(opts.ColorCallback, col) end
                if Library.NotifyOnColor then Library:Notify("Color", name .. " color set") end
            end, colBtn)
        end)
    end

    local paint
    if isCheck then
        local box = new("TextButton", {
            Name = "SwitchBg", Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -12, 0.5, 0), BackgroundColor3 = Theme.ToggleOff,
            BorderSizePixel = 0, Text = "", AutoButtonColor = false, TextColor3 = Color3.new(1, 1, 1),
            TextSize = 13, Font = Library.Font, TextTransparency = 1, ZIndex = 2,
        }, Row)
        corner(box, UDim.new(0, 5))
        local glow = stroke(box, Theme.Accent, 1.5, 0.92)
        glow.Name = "SwitchGlow"
        Library:_Track(glow, "Color")
        local img = Library:GlyphIcon(box, "check", "✓", 12)
        if img then img.ImageColor3 = Color3.new(1, 1, 1) img.ImageTransparency = 1 end
        obj.Bg, obj.Knob, obj.Button = box, img, box
        connect(box.MouseButton1Click, function() obj:Set(not obj.Value) end)
        paint = function(state, instant)
            local ti = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            local bgc = state and Theme.Accent or Theme.ToggleOff
            local g = state and { Transparency = 0.25, Thickness = 2 } or { Transparency = 0.92, Thickness = 1.5 }
            local t = state and 0 or 1
            if instant then
                box.BackgroundColor3 = bgc glow.Transparency = g.Transparency glow.Thickness = g.Thickness
                if img then img.ImageTransparency = t else box.TextTransparency = t end
            else
                TweenService:Create(box, ti, { BackgroundColor3 = bgc }):Play()
                TweenService:Create(glow, ti, g):Play()
                if img then TweenService:Create(img, ti, { ImageTransparency = t }):Play()
                else TweenService:Create(box, ti, { TextTransparency = t }):Play() end
            end
        end
    else
        local SwitchBg = new("Frame", {
            Name = "SwitchBg", Size = UDim2.new(0, 36, 0, 18), AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -12, 0.5, 0), BackgroundColor3 = Theme.ToggleOff,
            BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 2,
        }, Row)
        corner(SwitchBg, UDim.new(1, 0))
        local swGlow = stroke(SwitchBg, Theme.Accent, 1.5, 0.92)
        swGlow.Name = "SwitchGlow"
        Library:_Track(swGlow, "Color")
        local SwitchKnob = new("Frame", {
            Name = "SwitchKnob", Size = UDim2.new(0, 14, 0, 14), AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0, 9, 0.5, 0), BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BorderSizePixel = 0, ZIndex = 2,
        }, SwitchBg)
        corner(SwitchKnob, UDim.new(1, 0))
        local Button = new("TextButton", {
            Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 3,
        }, SwitchBg)
        obj.Bg, obj.Knob, obj.Button = SwitchBg, SwitchKnob, Button
        connect(Button.MouseButton1Click, function() obj:Set(not obj.Value) end)
        paint = function(state, instant)
            Library:_UpdateSwitch(state, SwitchBg, SwitchKnob, nil, instant)
        end
    end

    function obj:Set(v, silent)
        v = v and true or false
        self.Value = v
        Library.Flags[flag] = v
        paint(v, silent)
        local notifyName = (not silent) and opts.Notify ~= false and name or nil
        if isCheck then
            Library:_UpdateSwitch(v, nil, nil, notifyName, true)
        elseif notifyName and Library.NotifyOnToggle then
            Library:Notify(Library.Name, notifyName .. (v and " enabled" or " disabled"))
        end
        if not silent and opts.Callback then pcall(opts.Callback, v) end
    end
    function obj:Get() return self.Value end
    function obj:Toggle() self:Set(not self.Value) end
    function obj:SetColor(col)
        self.Color = col
        if self.ColorBtn then self.ColorBtn.BackgroundColor3 = col end
        if opts.ColorCallback then pcall(opts.ColorCallback, col) end
    end

    connect(RowBtn.MouseButton1Click, function() obj:Set(not obj.Value) end)

    decorate(obj, ctx)
    table.insert(Library._toggles, obj)
    table.insert(Library.Features, obj)
    register(flag, obj)
    if pick(opts.Default, opts.Value, false) == true then
        obj.Value = true
        Library.Flags[flag] = true
        paint(true, true)
        Library:_UpdateSwitch(true, nil, nil, nil, true)
        if opts.Callback and opts.FireDefault ~= false then task.defer(pcall, opts.Callback, true) end
    end
    if opts.Keybind then
        Library.Keybinds[flag] = typeof(opts.Keybind) == "EnumItem" and opts.Keybind.Name or tostring(opts.Keybind)
    end
    Library:_OnFeatureAdded(obj)
    return obj
end

-- ── Button ───────────────────────────────────────────────────────────
-- Style "Row" (default, WindUI-like) | "Accent" (full accent bar, like the original menu)
-- Title, Desc, Icon, IconAlign (Right|Left), IconColor, Color, Justify (Between|Center|Left|Right),
-- Locked, LockedTitle, Callback
function Elements:AddButton(a, b)
    local text, opts = norm(a, b)
    local c = target(self)

    if opts.Style == "Accent" then
        local Row = new("Frame", {
            Size = rowSize(c, 36), BackgroundColor3 = Theme.Card, BorderSizePixel = 0,
            LayoutOrder = nextOrder(c),
        }, c.Host)
        tagSearch(Row, text)
        corner(Row, UDim.new(0, 8))
        Library:_Track(stroke(Row, Theme.Accent, 1, 0.82), "Color")
        local Btn = new("TextButton", {
            Name = "ConfigAction", Size = UDim2.new(1, -16, 0, 28), Position = UDim2.new(0, 8, 0.5, -14),
            BackgroundColor3 = opts.Color or Theme.Accent, BorderSizePixel = 0,
            Text = text, TextColor3 = Color3.fromRGB(255, 255, 255), TextSize = 13, Font = Library.Font,
        }, Row)
        corner(Btn, UDim.new(0, 6))
        if not opts.Color then Library:_Track(Btn, "BackgroundColor3") end
        local ctx = { Row = Row, c = c, baseH = 36, Title = Btn, Desc = Instance.new("TextLabel"),
                      layout = function() end, opts = opts }
        local obj = { Type = "Button", Name = text, Button = Btn }
        connect(Btn.MouseButton1Click, function()
            if not obj.Locked and opts.Callback then pcall(opts.Callback) end
        end)
        function obj:SetText(t) self:SetTitle(t) end
        decorate(obj, ctx)
        return obj
    end

    local justify = opts.Justify or "Between"
    local iconAlign = opts.IconAlign or "Right"
    local hasIcon = opts.Icon ~= nil
    local ctx = newRow(c, text, opts, 34, { Reserve = 12, NoIcon = true })
    ctx.opts = opts
    local Row = ctx.Row

    local baseColor = Row.BackgroundColor3
    if opts.Color then
        Row.BackgroundColor3, Row.BackgroundTransparency = opts.Color, 0
        baseColor = opts.Color
        ctx.Title.TextColor3 = Color3.new(1, 1, 1)
        ctx.Desc.TextColor3 = Color3.new(1, 1, 1)
        if ctx.Stroke then ctx.Stroke.Color = opts.Color ctx.Stroke.Transparency = 0.5 end
    end

    local Icon
    if hasIcon then
        Icon = Library:CreateIcon(Row, opts.Icon, {
            Size = UDim2.fromOffset(16, 16), Position = UDim2.new(1, -28, 0.5, -8),
            Color = opts.IconColor or (opts.Color and Color3.new(1, 1, 1)) or Theme.TextDim, ZIndex = 2,
        })
    end

    local function arrange()
        local align = (justify == "Center") and Enum.TextXAlignment.Center
            or (justify == "Right") and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
        ctx.Title.TextXAlignment = align
        ctx.Desc.TextXAlignment = align
        if not Icon then ctx.iconX, ctx.reserve = 12, 12 ctx.layout() return end
        if justify == "Between" then
            Icon.AnchorPoint = Vector2.new(0, 0)
            if iconAlign == "Left" then
                ctx.iconX, ctx.reserve = 36, 12
                Icon.Position = UDim2.new(0, 12, 0.5, -8)
            else
                ctx.iconX, ctx.reserve = 12, 40
                Icon.Position = UDim2.new(1, -28, 0.5, -8)
            end
            ctx.layout()
        elseif justify == "Center" then
            ctx.iconX, ctx.reserve = 12, 12
            ctx.layout()
            local tw = TextService:GetTextSize(ctx.Title.Text, 12, Library.Font, Vector2.new(1000, 100)).X
            local off = tw / 2 + 14
            Icon.AnchorPoint = Vector2.new(0.5, 0.5)
            Icon.Position = UDim2.new(0.5, iconAlign == "Left" and -off or off, 0.5, 0)
        else
            ctx.iconX, ctx.reserve = 36, 12
            ctx.layout()
            Icon.AnchorPoint = Vector2.new(0, 0)
            Icon.Position = UDim2.new(0, 12, 0.5, -8)
        end
    end
    arrange()

    local Click = new("TextButton", {
        Name = "ClickArea", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, ZIndex = 3,
    }, Row)

    local obj = { Type = "Button", Name = text, Button = Click, Icon = Icon }
    local originalTitle = text

    connect(Click.MouseEnter, function()
        TweenService:Create(Row, TweenInfo.new(0.12), { BackgroundColor3 = baseColor:Lerp(Color3.new(1, 1, 1), 0.07) }):Play()
    end)
    connect(Click.MouseLeave, function()
        TweenService:Create(Row, TweenInfo.new(0.12), { BackgroundColor3 = baseColor }):Play()
    end)
    connect(Click.MouseButton1Click, function()
        if obj.Locked then return end
        local st = ctx.Stroke
        if st then
            st.Transparency = 0.1
            TweenService:Create(st, TweenInfo.new(0.35, Enum.EasingStyle.Quint), { Transparency = opts.Color and 0.5 or 0.82 }):Play()
        end
        if opts.Callback then pcall(opts.Callback) end
    end)

    decorate(obj, ctx)
    obj._setTitleText = function(t) originalTitle = t ctx.Title.Text = t arrange() end
    obj._onLock = function(locked)
        if opts.LockedTitle then ctx.Title.Text = locked and opts.LockedTitle or originalTitle arrange() end
    end
    function obj:SetText(t) self:SetTitle(t) end
    if opts.Locked then obj:Lock() end
    return obj
end

-- ── Slider ───────────────────────────────────────────────────────────
-- Title, Desc, Value = {Min, Max, Default} (or Min / Max / Default), Step, Icons = {From, To},
-- IsTextbox, Locked, Flag, Callback
function Elements:AddSlider(a, b)
    local name, opts = norm(a, b)
    local c = target(self)
    local vt = type(opts.Value) == "table" and opts.Value or {}
    local minVal = pick(opts.Min, vt.Min, 0)
    local maxVal = pick(opts.Max, vt.Max, 100)
    local step = opts.Step
    local flag = opts.Flag or name
    local isBox = opts.IsTextbox == true
    local ctx = newRow(c, name, opts, 48, { Reserve = isBox and 76 or 12, Corner = 9, StrokeT = 0.84 })
    ctx.opts = opts
    local Row = ctx.Row

    local function span() return math.max(maxVal - minVal, 1e-6) end
    local function decimals()
        if step then
            local d = tostring(step):match("%.(%d+)")
            return d and #d or 0
        end
        local sp = maxVal - minVal
        local needFloat = (minVal % 1 ~= 0) or (maxVal % 1 ~= 0) or sp <= 10
        if not needFloat then return 0 end
        return sp <= 1 and 3 or (sp <= 20 and 2 or 1)
    end
    local function formatValue(v)
        local d = decimals()
        return d == 0 and tostring(math.floor(v + 0.5)) or string.format("%." .. d .. "f", v)
    end
    local function quantize(raw)
        local v = raw
        if step and step > 0 then v = math.floor((raw - minVal) / step + 0.5) * step + minVal end
        local mult = 10 ^ decimals()
        v = math.floor(v * mult + 0.5) / mult
        return math.clamp(v, minVal, maxVal)
    end

    local defaultVal = math.clamp(pick(opts.Default, vt.Default, minVal), minVal, maxVal)
    local obj = { Type = "Slider", Name = name, Flag = flag, Value = quantize(defaultVal) }

    local ValueBox
    local function refreshTitle()
        ctx.Title.Text = isBox and obj.Name or (obj.Name .. "  " .. formatValue(obj.Value))
        if ValueBox then ValueBox.Text = formatValue(obj.Value) end
    end

    local hasIcons = type(opts.Icons) == "table"
    local barX = hasIcons and 34 or 12
    local SliderBar = new("Frame", {
        Size = UDim2.new(1, -(barX * 2), 0, 5), Position = UDim2.new(0, barX, 1, -14),
        BackgroundColor3 = Theme.BgTertiary, BorderSizePixel = 0,
    }, Row)
    corner(SliderBar, UDim.new(1, 0))
    if hasIcons then
        if opts.Icons.From then Library:CreateIcon(Row, opts.Icons.From, { Size = UDim2.fromOffset(14, 14), Position = UDim2.new(0, 12, 1, -19) }) end
        if opts.Icons.To then Library:CreateIcon(Row, opts.Icons.To, { Size = UDim2.fromOffset(14, 14), Position = UDim2.new(1, -26, 1, -19) }) end
    end

    local rel0 = (obj.Value - minVal) / span()
    local SliderFill = new("Frame", {
        Size = UDim2.new(rel0, 0, 1, 0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0,
    }, SliderBar)
    table.insert(Library._sliderFills, SliderFill)
    corner(SliderFill, UDim.new(1, 0))
    new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(0.35, Theme.Accent),
            ColorSequenceKeypoint.new(1, Theme.Accent),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.15),
            NumberSequenceKeypoint.new(0.4, 0),
            NumberSequenceKeypoint.new(1, 0.05),
        }),
        Rotation = 0,
    }, SliderFill)

    local Knob = new("Frame", {
        Name = "SliderKnob", Size = UDim2.fromOffset(9, 9), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(rel0, 0, 0.5, 0), BackgroundColor3 = Color3.fromRGB(245, 245, 250),
        BorderSizePixel = 0, ZIndex = 2,
    }, SliderBar)
    corner(Knob, UDim.new(1, 0))
    Library:_Track(stroke(Knob, Theme.Accent, 1), "Color")

    if isBox then
        ValueBox = new("TextBox", {
            Size = UDim2.new(0, 54, 0, 18), Position = UDim2.new(1, -66, 0, 6),
            BackgroundColor3 = Theme.BgTertiary, BorderSizePixel = 0, Text = formatValue(obj.Value),
            TextColor3 = Theme.Text, TextSize = 11, Font = Library.Font, ClearTextOnFocus = false,
        }, Row)
        corner(ValueBox, UDim.new(0, 5))
    end

    local function apply(value, silent)
        local rel = math.clamp((value - minVal) / span(), 0, 1)
        SliderFill.Size = UDim2.new(rel, 0, 1, 0)
        Knob.Position = UDim2.new(rel, 0, 0.5, 0)
        obj.Value = value
        Library.Flags[flag] = value
        refreshTitle()
        if not silent and opts.Callback then opts.Callback(value) end
    end

    local dragging = false
    local function fromInput(input)
        local barSize = math.max(SliderBar.AbsoluteSize.X, 1)
        local relX = math.clamp((input.Position.X - SliderBar.AbsolutePosition.X) / barSize, 0, 1)
        apply(quantize(minVal + span() * relX))
    end
    connect(SliderBar.InputBegan, function(input)
        if obj.Locked then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            fromInput(input)
        end
    end)
    connect(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    connect(UserInputService.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            fromInput(input)
        end
    end)
    if ValueBox then
        connect(ValueBox.FocusLost, function()
            local n = tonumber(ValueBox.Text)
            if n then apply(quantize(n)) else ValueBox.Text = formatValue(obj.Value) end
        end)
    end

    function obj:Set(v, silent) apply(quantize(tonumber(v) or minVal), silent) end
    function obj:Get() return self.Value end
    function obj:SetMin(v) minVal = v apply(quantize(math.max(self.Value, v)), true) end
    function obj:SetMax(v) maxVal = v apply(quantize(math.min(self.Value, v)), true) end

    decorate(obj, ctx)
    obj._setTitleText = function(t) obj.Name = t refreshTitle() end
    refreshTitle()
    register(flag, obj)
    return obj
end

-- ── Dropdown (single or Multi, optional search bar) ──────────────────
-- Title, Desc, Values, Value/Default (string or table for Multi), Multi, AllowNone,
-- SearchBarEnabled, Popup (floating list), MaxHeight, Locked, Callback, NotifyTitle
function Elements:AddDropdown(a, b)
    local name, opts = norm(a, b)
    local c = target(self)
    local flag = opts.Flag or name
    local multi = opts.Multi == true
    local allowNone = opts.AllowNone == true
    local searchEnabled = opts.SearchBarEnabled == true or opts.Search == true
    local maxHeight = opts.MaxHeight or 220
    local popup = opts.Popup == true or c.Flex == true
    local width = c.InGroup and 1 or 0.96
    Library._dropdowns = Library._dropdowns or {}

    local obj = { Type = "Dropdown", Name = name, Flag = flag, Values = opts.Values or {},
                  Multi = multi, Expanded = false, Value = nil }

    -- selection state: selected[v] = true
    local selected = {}
    local function initSelection(v)
        selected = {}
        if type(v) == "table" then
            for _, x in ipairs(v) do selected[x] = true end
        elseif v ~= nil then
            selected[v] = true
        end
    end
    local initial = pick(opts.Default, opts.Value)
    if initial == nil and not multi and not allowNone then initial = obj.Values[1] end
    initSelection(multi and (type(initial) == "table" and initial or (initial ~= nil and { initial } or {})) or initial)

    local function computeValue()
        if multi then
            local out = {}
            for _, v in ipairs(obj.Values) do if selected[v] then out[#out + 1] = v end end
            return out
        end
        for _, v in ipairs(obj.Values) do if selected[v] then return v end end
        return nil
    end
    local function countSelected()
        local n = 0
        for _, v in ipairs(obj.Values) do if selected[v] then n = n + 1 end end
        return n
    end
    obj.Value = computeValue()

    local function valueText()
        if multi then
            local list = obj.Value
            if #list == 0 then return "None" end
            local s = table.concat(list, ", ")
            if #s > 24 then s = tostring(list[1]) .. "  +" .. (#list - 1) end
            return s
        end
        return obj.Value ~= nil and tostring(obj.Value) or "None"
    end

    local ctx = newRow(c, name, opts, 34, { Style = "card", Corner = 8, Stroke = false, Reserve = 36 })
    ctx.opts = opts
    local HeaderRow = ctx.Row
    HeaderRow.Name = "DropdownHeader_" .. name

    local function refreshHeader() ctx.Title.Text = obj.Name .. "  ·  " .. valueText() end

    local HeaderBtn = new("TextButton", {
        Name = "ClickArea", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, ZIndex = 3,
    }, HeaderRow)

    local ArrowImg = new("ImageLabel", {
        Name = "Arrow", Size = UDim2.fromOffset(16, 16), Position = UDim2.new(1, -26, 0.5, -8),
        BackgroundTransparency = 1, ImageColor3 = Theme.TextDim, ScaleType = Enum.ScaleType.Fit, ZIndex = 2,
    }, HeaderRow)
    local ArrowFallback = label(HeaderRow, {
        Size = UDim2.fromOffset(18, 18), Position = UDim2.new(1, -26, 0.5, -9), ZIndex = 2,
        Text = "▼", TextColor3 = Theme.TextDim, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Center,
        Visible = false,
    })
    local function setArrow(up)
        local ok = Library:ApplyIcon(ArrowImg, up and "chevron-up" or "chevron-down")
        ArrowImg.Visible = ok
        ArrowFallback.Visible = not ok
        ArrowFallback.Text = up and "▲" or "▼"
    end
    setArrow(false)

    local ListFrame = new("Frame", {
        Name = "DropdownList_" .. name,
        Size = UDim2.new(width, 0, 0, 0),
        BackgroundColor3 = Theme.BgSecondary, BorderSizePixel = 0, ClipsDescendants = true,
        Visible = false, ZIndex = popup and 60 or 1,
        LayoutOrder = popup and 0 or nextOrder(c),
    }, popup and Library.ScreenGui or c.Host)
    corner(ListFrame, UDim.new(0, 8))
    if popup then Library:_Track(stroke(ListFrame, Theme.Accent, 1, 0.7), "Color") end

    local searchH = searchEnabled and 32 or 0
    local SearchBox
    if searchEnabled then
        local sf = new("Frame", {
            Size = UDim2.new(1, -8, 0, 26), Position = UDim2.fromOffset(4, 4),
            BackgroundColor3 = Theme.BgTertiary, BorderSizePixel = 0, ZIndex = popup and 61 or 1,
        }, ListFrame)
        corner(sf, UDim.new(0, 6))
        Library:CreateIcon(sf, "search", { Size = UDim2.fromOffset(13, 13), Position = UDim2.new(0, 8, 0.5, -6), ZIndex = popup and 62 or 1 })
        SearchBox = new("TextBox", {
            Size = UDim2.new(1, -30, 1, 0), Position = UDim2.fromOffset(26, 0), BackgroundTransparency = 1,
            Text = "", PlaceholderText = "Search...", PlaceholderColor3 = Theme.TextDim, TextColor3 = Theme.Text,
            TextSize = 11, Font = Library.Font, TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false, ZIndex = popup and 62 or 1,
        }, sf)
    end

    local ListScroll = new("ScrollingFrame", {
        Size = UDim2.new(1, -8, 1, -(8 + searchH)), Position = UDim2.fromOffset(4, 4 + searchH),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = popup and 61 or 1,
    }, ListFrame)
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, ListScroll)
    new("UIPadding", {
        PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4),
        PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4),
    }, ListScroll)

    local buttons, checks = {}, {}
    local function visibleCount()
        local n = 0
        for _, bt in pairs(buttons) do if bt.Visible then n = n + 1 end end
        return n
    end
    local function listHeight()
        return math.min(28 * math.max(visibleCount(), 1) + 16 + searchH, maxHeight)
    end
    local function place()
        if popup then
            local hp, hs = HeaderBtn.AbsolutePosition, HeaderBtn.AbsoluteSize
            ListFrame.Position = UDim2.fromOffset(hp.X, hp.Y + hs.Y + 4)
            ListFrame.Size = UDim2.fromOffset(hs.X, obj.Expanded and listHeight() or 0)
        else
            ListFrame.Size = UDim2.new(width, 0, 0, obj.Expanded and listHeight() or 0)
        end
    end

    local function refresh()
        refreshHeader()
        for v, bt in pairs(buttons) do
            if bt.Parent then
                local on = selected[v] == true
                bt.BackgroundColor3 = on and Theme.Accent or Theme.BgTertiary
                bt.TextColor3 = on and Color3.fromRGB(255, 255, 255) or Theme.Text
                local ck = checks[v]
                if ck then ck.ImageTransparency = (multi and on) and 0 or 1 end
            end
        end
    end
    obj._Refresh = refresh

    local function fire(silent)
        obj.Value = computeValue()
        Library.Flags[flag] = obj.Value
        refresh()
        if silent then return end
        local cbv = obj.Value
        if multi then cbv = table.clone(obj.Value) end
        if opts.Callback then pcall(opts.Callback, cbv) end
        if opts.NotifyTitle then
            Library:Notify(opts.NotifyTitle, (opts.NotifyPrefix or (name .. ": ")) .. (multi and table.concat(obj.Value, ", ") or tostring(obj.Value)))
        end
    end

    local function choose(v)
        if obj.Locked then return end
        if multi then
            if selected[v] then
                if not allowNone and countSelected() <= 1 then return end
                selected[v] = nil
            else
                selected[v] = true
            end
        else
            if selected[v] then
                if not allowNone then return end
                selected[v] = nil
            else
                selected = { [v] = true }
            end
        end
        fire(false)
        if not multi and popup then obj:SetExpanded(false) end
    end

    local function build()
        for _, bt in pairs(buttons) do bt:Destroy() end
        buttons, checks = {}, {}
        for i, v in ipairs(obj.Values) do
            local bt = new("TextButton", {
                Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = Theme.BgTertiary, BorderSizePixel = 0,
                Text = "  " .. tostring(v), TextColor3 = Theme.Text, TextSize = 12, Font = Library.Font,
                TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, LayoutOrder = i,
                ZIndex = popup and 62 or 1,
            }, ListScroll)
            corner(bt, UDim.new(0, 6))
            buttons[v] = bt
            if multi then
                local ck = Library:CreateIcon(bt, "check", {
                    Size = UDim2.fromOffset(14, 14), Position = UDim2.new(1, -22, 0.5, -7),
                    Color = Color3.new(1, 1, 1), ZIndex = popup and 63 or 2,
                })
                ck.ImageTransparency = 1
                checks[v] = ck
            end
            connect(bt.MouseButton1Click, function() choose(v) end)
        end
        refresh()
        place()
    end

    if SearchBox then
        connect(SearchBox:GetPropertyChangedSignal("Text"), function()
            local q = string.lower(SearchBox.Text)
            for v, bt in pairs(buttons) do
                bt.Visible = q == "" or string.find(string.lower(tostring(v)), q, 1, true) ~= nil
            end
            place()
        end)
    end

    function obj:SetExpanded(state)
        if self.Locked and state then return end
        self.Expanded = state and true or false
        ListFrame.Visible = self.Expanded
        setArrow(self.Expanded)
        place()
    end
    function obj:Set(v, silent)
        if multi then
            initSelection(type(v) == "table" and v or { v })
        else
            initSelection(type(v) == "table" and v[1] or v)
        end
        fire(silent)
    end
    obj.Select = obj.Set
    function obj:Get() return self.Value end
    function obj:SetValues(list, keep)
        self.Values = list
        if keep then
            for v in pairs(selected) do if not table.find(list, v) then selected[v] = nil end end
        else
            selected = {}
            if not multi and not allowNone and list[1] ~= nil then selected[list[1]] = true end
        end
        build()
        self.Value = computeValue()
        Library.Flags[flag] = self.Value
        refreshHeader()
    end
    obj.Refresh = obj.SetValues

    connect(HeaderBtn.MouseButton1Click, function() obj:SetExpanded(not obj.Expanded) end)

    if popup then
        connect(UserInputService.InputBegan, function(input)
            if not obj.Expanded then return end
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
            local p = input.Position
            local function inside(g)
                local ap, as = g.AbsolutePosition, g.AbsoluteSize
                return p.X >= ap.X and p.X <= ap.X + as.X and p.Y >= ap.Y and p.Y <= ap.Y + as.Y
            end
            if not inside(ListFrame) and not inside(HeaderBtn) then obj:SetExpanded(false) end
        end)
    end

    obj.Header, obj.List = HeaderRow, ListFrame
    decorate(obj, ctx)
    obj._setTitleText = function(t) obj.Name = t refreshHeader() end
    local baseDestroy = obj.Destroy
    function obj:Destroy() pcall(function() ListFrame:Destroy() end) baseDestroy(self) end
    table.insert(Library._dropdowns, obj)
    build()
    register(flag, obj)
    return obj
end

-- ── Input (single line or Textarea) ──────────────────────────────────
-- Title, Desc, Value, Placeholder, Type ("Input"|"Textarea"), Icon, ClearTextOnFocus,
-- Inline (label left / box right), Locked, Callback(text, enterPressed)
function Elements:AddTextBox(a, b)
    local name, opts = norm(a, b)
    local c = target(self)
    local flag = opts.Flag or name
    local area = opts.Type == "Textarea"
    local obj = { Type = "TextBox", Name = name, Flag = flag, Value = tostring(pick(opts.Default, opts.Value, "")) }
    local hasDesc = opts.Desc ~= nil and tostring(opts.Desc) ~= ""
    local boxH = area and 70 or 24

    local ctx, Row, Box
    if opts.Inline and not area then
        ctx = newRow(c, name, opts, 40, { Style = "card", Corner = 8, Stroke = false, Reserve = 184 })
        ctx.opts = opts
        Row = ctx.Row
        Row.BackgroundColor3, Row.BackgroundTransparency = Theme.BgSecondary, 0.45
        Box = new("TextBox", {
            Size = UDim2.new(0, 160, 0, 26), Position = UDim2.new(1, -172, 0.5, -13),
            BackgroundColor3 = Theme.BgTertiary, BorderSizePixel = 0, Text = obj.Value,
            PlaceholderText = opts.Placeholder or "", TextColor3 = Theme.Text, PlaceholderColor3 = Theme.TextDim,
            TextSize = 12, Font = Library.Font, ClearTextOnFocus = opts.ClearTextOnFocus == true,
        }, Row)
        corner(Box, UDim.new(0, 6))
    else
        ctx = newRow(c, name, opts, 56 + (area and (boxH - 24) or 0), { Style = "card", Corner = 9, Stroke = false, Reserve = 12 })
        ctx.opts = opts
        Row = ctx.Row
        Row.BackgroundColor3, Row.BackgroundTransparency = Theme.BgSecondary, 0.45
        -- title sits on top, box below
        function ctx.layout()
            local w = -(ctx.iconX + 12)
            ctx.Title.Position = UDim2.new(0, ctx.iconX, 0, 6)
            ctx.Title.Size = UDim2.new(1, w, 0, 18)
            ctx.Desc.Position = UDim2.new(0, ctx.iconX, 0, 22)
            ctx.Desc.Size = UDim2.new(1, w, 0, 14)
        end
        ctx.layout()
        local Bg = new("Frame", {
            Name = "InputBg", Size = UDim2.new(1, -24, 0, boxH), Position = UDim2.new(0, 12, 0, hasDesc and 40 or 26),
            BackgroundColor3 = Theme.BgTertiary, BorderSizePixel = 0,
        }, Row)
        corner(Bg, UDim.new(0, 6))
        ctx.InputBg = Bg
        local textX = 6
        if opts.Icon then
            -- icon inside the box instead of the row's left side
            if ctx.IconImg then ctx.IconImg:Destroy() ctx.iconX = 12 ctx.layout() end
            Library:CreateIcon(Bg, opts.Icon, { Size = UDim2.fromOffset(14, 14), Position = UDim2.new(0, 8, 0, area and 8 or 5) })
            textX = 28
        end
        Box = new("TextBox", {
            Size = UDim2.new(1, -(textX + 6), 1, area and -8 or 0), Position = UDim2.new(0, textX, 0, area and 4 or 0),
            BackgroundTransparency = 1, Text = obj.Value, PlaceholderText = opts.Placeholder or "",
            PlaceholderColor3 = Theme.TextDim, TextColor3 = Theme.Text, TextSize = 12, Font = Library.Font,
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = area and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
            MultiLine = area, TextWrapped = area, ClearTextOnFocus = opts.ClearTextOnFocus == true,
        }, Bg)
    end
    obj.Box = Box

    -- descriptions grow the row by 12 px in decorate/SetDesc; keep the box below the text
    local origSetDesc
    connect(Box.FocusLost, function(enter)
        obj.Value = Box.Text
        Library.Flags[flag] = Box.Text
        if opts.Callback then pcall(opts.Callback, Box.Text, enter) end
    end)
    function obj:Set(text, silent)
        Box.Text = tostring(text)
        self.Value = Box.Text
        Library.Flags[flag] = Box.Text
        if not silent and opts.Callback then pcall(opts.Callback, Box.Text, false) end
    end
    function obj:Get() return self.Value end
    function obj:SetPlaceholder(t) Box.PlaceholderText = tostring(t) end

    decorate(obj, ctx)
    if ctx.InputBg then
        origSetDesc = obj.SetDesc
        function obj:SetDesc(d)
            origSetDesc(self, d)
            ctx.InputBg.Position = UDim2.new(0, 12, 0, ctx.Desc.Visible and 40 or 26)
        end
    end
    obj._onLock = function(l) Box.TextEditable = not l end
    register(flag, obj)
    return obj
end

-- ── Paragraph ────────────────────────────────────────────────────────
-- Title, Desc, Image, ImageSize, Thumbnail, ThumbnailSize, Color, Buttons = {{Title, Icon, Callback}}
function Elements:AddParagraph(a, b)
    local title, opts = norm(a, b)
    local c = target(self)
    local Row = new("Frame", {
        Size = UDim2.new(c.InGroup and 1 or 0.96, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = opts.Color or (c.InGroup and Color3.fromRGB(28, 31, 40) or Theme.Card),
        BackgroundTransparency = opts.Color and 0.75 or (c.InGroup and 0.15 or 0), BorderSizePixel = 0,
        LayoutOrder = nextOrder(c),
    }, c.Host)
    tagSearch(Row, title .. " " .. tostring(opts.Desc or ""))
    corner(Row, UDim.new(0, 8))
    Library:_Track(stroke(Row, opts.Color or Theme.Accent, 1, 0.82), "Color")
    new("UIPadding", {
        PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
    }, Row)
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, Row)

    local order = 0
    local function nxt() order = order + 1 return order end

    if opts.Thumbnail then
        local ts = opts.ThumbnailSize or 120
        local th = new("ImageLabel", {
            Size = UDim2.new(1, 0, 0, ts), BackgroundColor3 = Theme.BgTertiary, BorderSizePixel = 0,
            ScaleType = Enum.ScaleType.Crop, LayoutOrder = nxt(),
        }, Row)
        corner(th, UDim.new(0, 6))
        Library:ApplyIcon(th, opts.Thumbnail)
    end

    local head = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, LayoutOrder = nxt() }, Row)
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8),
        VerticalAlignment = Enum.VerticalAlignment.Top, SortOrder = Enum.SortOrder.LayoutOrder }, head)
    if opts.Image then
        local isz = opts.ImageSize or 28
        local im = new("ImageLabel", {
            Size = UDim2.fromOffset(isz, isz), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit,
            ImageColor3 = opts.ImageColor or Theme.Accent, LayoutOrder = 1,
        }, head)
        Library:ApplyIcon(im, opts.Image)
    end
    local textHolder = new("Frame", { Size = UDim2.new(1, opts.Image and -((opts.ImageSize or 28) + 8) or 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2 }, head)
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, textHolder)
    local TitleLbl = label(textHolder, {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = title,
        TextColor3 = Theme.Text, TextSize = 13, TextWrapped = true, LayoutOrder = 1,
    })
    local DescLbl = label(textHolder, {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = tostring(opts.Desc or ""),
        TextColor3 = Theme.TextDim, TextSize = 11, TextWrapped = true, LayoutOrder = 2,
        Visible = opts.Desc ~= nil and tostring(opts.Desc) ~= "",
    })

    if type(opts.Buttons) == "table" and #opts.Buttons > 0 then
        local bar = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, LayoutOrder = nxt() }, Row)
        new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
            Wraps = true, SortOrder = Enum.SortOrder.LayoutOrder }, bar)
        for i, def in ipairs(opts.Buttons) do
            local bt = new("TextButton", {
                Size = UDim2.new(0, 0, 0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Accent,
                BorderSizePixel = 0, Text = "", AutoButtonColor = true, LayoutOrder = i,
            }, bar)
            corner(bt, UDim.new(0, 6))
            Library:_Track(bt, "BackgroundColor3")
            new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, bt)
            new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
                VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, bt)
            if def.Icon then
                local ic = Library:CreateIcon(bt, def.Icon, { Size = UDim2.fromOffset(13, 13), Color = Color3.new(1, 1, 1) })
                ic.LayoutOrder = 1
            end
            local tl = label(bt, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
                Text = tostring(def.Title or "Button"), TextColor3 = Color3.new(1, 1, 1), TextSize = 11, LayoutOrder = 2 })
            connect(bt.MouseButton1Click, function() if def.Callback then pcall(def.Callback) end end)
        end
    end

    local obj = { Type = "Paragraph", Name = title, Row = Row, Locked = false }
    function obj:SetTitle(t) TitleLbl.Text = tostring(t) self.Name = tostring(t) end
    function obj:SetDesc(d) DescLbl.Text = tostring(d or "") DescLbl.Visible = d ~= nil and tostring(d) ~= "" end
    function obj:Lock() self.Locked = true end
    function obj:Unlock() self.Locked = false end
    function obj:Highlight()
        task.spawn(function()
            local st = stroke(Row, Theme.Accent, 2, 1)
            TweenService:Create(st, TweenInfo.new(0.18), { Transparency = 0 }):Play()
            task.wait(0.7)
            TweenService:Create(st, TweenInfo.new(0.25), { Transparency = 1 }):Play()
            task.wait(0.3)
            pcall(function() st:Destroy() end)
        end)
    end
    function obj:Destroy() pcall(function() Row:Destroy() end) end
    return obj
end

-- ── Colorpicker (optional Transparency) ──────────────────────────────
-- Title, Desc, Default/Value (Color3), Transparency (true | number), Locked, Callback(color, transparency)
function Elements:AddColor(a, b)
    local name, opts = norm(a, b)
    local c = target(self)
    local flag = opts.Flag or name
    local alphaOn = opts.Transparency ~= nil and opts.Transparency ~= false
    local ctx = newRow(c, name, opts, 34, { Style = "card", Corner = 8, Stroke = false, Reserve = 52 })
    ctx.opts = opts
    local Row = ctx.Row

    local obj = { Type = "Color", Name = name, Flag = flag,
                  Value = pick(opts.Default, opts.Value, Theme.Accent),
                  Transparency = alphaOn and (type(opts.Transparency) == "number" and opts.Transparency or 0) or nil }

    local colBtn = new("TextButton", {
        Name = "ColorBtn", Size = UDim2.new(0, 22, 0, 22), Position = UDim2.new(1, -34, 0.5, -11),
        BackgroundColor3 = obj.Value, BackgroundTransparency = obj.Transparency or 0,
        BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 2,
    }, Row)
    corner(colBtn, UDim.new(0, 5))
    stroke(colBtn, Color3.fromRGB(70, 70, 80), 1)
    obj.Button = colBtn

    function obj:Set(col, alpha, silent)
        if type(alpha) == "boolean" then silent, alpha = alpha, nil end
        self.Value = col
        colBtn.BackgroundColor3 = col
        if alphaOn then
            if alpha ~= nil then self.Transparency = alpha end
            colBtn.BackgroundTransparency = self.Transparency or 0
        end
        Library.Flags[flag] = col
        if not silent and opts.Callback then pcall(opts.Callback, col, self.Transparency) end
    end
    function obj:Get() return self.Value, self.Transparency end

    connect(colBtn.MouseButton1Click, function()
        if obj.Locked then return end
        Library:OpenColorPicker(obj.Value, function(col, alpha) obj:Set(col, alpha) end, colBtn, alphaOn and (obj.Transparency or 0) or nil)
    end)

    decorate(obj, ctx)
    register(flag, obj)
    return obj
end

-- ── Code block (copy button + light Lua highlighting) ────────────────
local LUA_KW = {}
for w in ("and break do else elseif end false for function goto if in local nil not or repeat return then true until while continue"):gmatch("%S+") do LUA_KW[w] = true end
local LUA_BI = {}
for w in ("print warn error pcall xpcall require loadstring game workspace script task wait spawn delay tick time typeof type tostring tonumber pairs ipairs next select table string math Instance Vector2 Vector3 CFrame Color3 UDim UDim2 Enum setmetatable getmetatable"):gmatch("%S+") do LUA_BI[w] = true end

local function escRich(s) return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
local function highlightLua(src)
    local out, i, n = {}, 1, #src
    local function add(txt, col)
        txt = escRich(txt)
        out[#out + 1] = col and ('<font color="' .. col .. '">' .. txt .. '</font>') or txt
    end
    while i <= n do
        local ch = src:sub(i, i)
        if src:sub(i, i + 1) == "--" then
            local e = src:find("\n", i, true) or (n + 1)
            add(src:sub(i, e - 1), "#6a7a8a") i = e
        elseif ch == '"' or ch == "'" then
            local j = i + 1
            while j <= n do
                local cj = src:sub(j, j)
                if cj == "\\" then j = j + 2 elseif cj == ch or cj == "\n" then break else j = j + 1 end
            end
            add(src:sub(i, j), "#a5d6a7") i = j + 1
        elseif ch:match("%d") then
            local num = src:match("^%d[%w%.]*", i)
            add(num, "#ffb86c") i = i + #num
        elseif ch:match("[%a_]") then
            local w = src:match("^[%w_]+", i)
            add(w, LUA_KW[w] and "#c792ea" or (LUA_BI[w] and "#82aaff" or nil)) i = i + #w
        else
            add(ch) i = i + 1
        end
    end
    return table.concat(out)
end

-- Title, Code, OnCopy, Height, Highlight (default true)
function Elements:AddCode(a, b)
    local title, opts = norm(a, b)
    local c = target(self)
    local code = tostring(opts.Code or "")
    local lines = select(2, code:gsub("\n", "\n")) + 1
    local bodyH = math.clamp(lines * 14 + 16, 40, opts.Height or 160)
    local Row = new("Frame", {
        Size = rowSize(c, 38 + bodyH), BackgroundColor3 = Theme.BgSecondary, BackgroundTransparency = 0.15,
        BorderSizePixel = 0, LayoutOrder = nextOrder(c),
    }, c.Host)
    tagSearch(Row, title)
    corner(Row, UDim.new(0, 8))
    Library:_Track(stroke(Row, Theme.Accent, 1, 0.84), "Color")
    label(Row, { Size = UDim2.new(1, -52, 0, 22), Position = UDim2.new(0, 12, 0, 4), Text = title,
        TextColor3 = Theme.TextDim, TextSize = 11 })

    local copyBtn = new("TextButton", {
        Name = "CopyBtn", Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -32, 0, 5),
        BackgroundColor3 = Theme.BgTertiary, BorderSizePixel = 0, Text = "", AutoButtonColor = true,
    }, Row)
    corner(copyBtn, UDim.new(0, 6))
    local copyIcon = Library:GlyphIcon(copyBtn, "copy", "⧉", 13)

    local Body = new("ScrollingFrame", {
        Size = UDim2.new(1, -16, 0, bodyH), Position = UDim2.new(0, 8, 0, 30),
        BackgroundColor3 = Color3.fromRGB(13, 15, 19), BorderSizePixel = 0, ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Accent, CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.XY, ScrollingDirection = Enum.ScrollingDirection.XY,
    }, Row)
    corner(Body, UDim.new(0, 6))
    new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, Body)
    local CodeLbl = new("TextLabel", {
        Size = UDim2.new(0, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.XY, BackgroundTransparency = 1,
        Font = Enum.Font.Code, TextSize = 12, TextColor3 = Color3.fromRGB(220, 224, 232), RichText = true,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
        Text = "", TextWrapped = false,
    }, Body)
    -- keep the code font when the menu font is changed
    pcall(function() CodeLbl:SetAttribute("AnxiumLockFont", true) end)

    local obj = { Type = "Code", Name = title, Row = Row, Code = code }
    local function render()
        CodeLbl.Text = (opts.Highlight == false) and escRich(obj.Code) or highlightLua(obj.Code)
    end
    render()
    function obj:SetCode(text) self.Code = tostring(text) render() end
    function obj:SetTitle(t) self.Name = tostring(t) end
    function obj:Destroy() pcall(function() Row:Destroy() end) end

    connect(copyBtn.MouseButton1Click, function()
        pcall(function() (setclipboard or toclipboard or function() end)(obj.Code) end)
        if opts.OnCopy then pcall(opts.OnCopy, obj.Code) end
        if copyIcon then
            Library:ApplyIcon(copyIcon, "check")
            task.delay(1.2, function() if copyIcon.Parent then Library:ApplyIcon(copyIcon, "copy") end end)
        end
        Library:Notify(Library.Name, "Copied to clipboard", 1.5)
    end)
    return obj
end

-- ── Divider / Space / Image ──────────────────────────────────────────
function Elements:AddDivider()
    local c = target(self)
    local Row = new("Frame", {
        Size = rowSize(c, 9), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = nextOrder(c),
    }, c.Host)
    new("Frame", {
        Size = UDim2.new(1, -8, 0, 1), Position = UDim2.new(0, 4, 0.5, 0),
        BackgroundColor3 = Theme.Stroke, BackgroundTransparency = 0.35, BorderSizePixel = 0,
    }, Row)
    return { Type = "Divider", Row = Row, Destroy = function() Row:Destroy() end }
end

function Elements:AddSpace(a)
    local c = target(self)
    local cols = 1
    if type(a) == "table" then cols = a.Columns or 1 elseif type(a) == "number" then cols = a end
    local Row = new("Frame", {
        Size = rowSize(c, 8 * cols), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = nextOrder(c),
    }, c.Host)
    return { Type = "Space", Row = Row, Destroy = function() Row:Destroy() end }
end

-- Image (Lucide name / rbxassetid), AspectRatio ("16:9" | number), Radius, Color
function Elements:AddImage(a, b)
    local _, opts = norm(a, b)
    local c = target(self)
    local ratio = opts.AspectRatio or "16:9"
    if type(ratio) == "string" then
        local w, h = ratio:match("^(%d+%.?%d*):(%d+%.?%d*)$")
        ratio = (w and h) and (tonumber(w) / tonumber(h)) or (16 / 9)
    end
    local img = new("ImageLabel", {
        Size = UDim2.new(c.InGroup and 1 or 0.96, 0, 0, 120),
        BackgroundColor3 = Theme.BgTertiary, BorderSizePixel = 0, ScaleType = Enum.ScaleType.Crop,
        ImageColor3 = opts.Color or Color3.new(1, 1, 1), LayoutOrder = nextOrder(c),
    }, c.Host)
    -- height follows the width (aspect ratio)
    local function fit()
        local w = img.AbsoluteSize.X
        if w > 0 then
            local h = math.floor(w / ratio + 0.5)
            if img.Size.Y.Offset ~= h then img.Size = UDim2.new(img.Size.X.Scale, img.Size.X.Offset, 0, h) end
        end
    end
    connect(img:GetPropertyChangedSignal("AbsoluteSize"), fit)
    task.defer(fit)
    corner(img, UDim.new(0, opts.Radius or 8))
    Library:ApplyIcon(img, opts.Image)
    local obj = { Type = "Image", Row = img }
    function obj:Set(i) Library:ApplyIcon(img, i) end
    function obj:Destroy() img:Destroy() end
    return obj
end

-- ── ProgressBar ──────────────────────────────────────────────────────
-- Title, Desc, Value, Min (0), Max (100), Callback
function Elements:AddProgressBar(a, b)
    local name, opts = norm(a, b)
    local c = target(self)
    local minV, maxV = opts.Min or 0, opts.Max or 100
    local ctx = newRow(c, name, opts, 40, { Corner = 8, Reserve = 56, StrokeT = 0.84 })
    ctx.opts = opts
    local Row = ctx.Row
    local obj = { Type = "ProgressBar", Name = name, Value = pick(opts.Value, opts.Default, minV) }

    local Pct = label(Row, { Size = UDim2.fromOffset(44, 18), Position = UDim2.new(1, -56, 0, 6),
        Text = "0%", TextColor3 = Theme.TextDim, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right })
    local Bar = new("Frame", {
        Size = UDim2.new(1, -24, 0, 5), Position = UDim2.new(0, 12, 1, -12),
        BackgroundColor3 = Theme.BgTertiary, BorderSizePixel = 0,
    }, Row)
    corner(Bar, UDim.new(1, 0))
    local Fill = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0 }, Bar)
    corner(Fill, UDim.new(1, 0))
    table.insert(Library._sliderFills, Fill)

    local function apply(v, instant)
        v = math.clamp(v, minV, maxV)
        obj.Value = v
        local rel = (v - minV) / math.max(maxV - minV, 1e-6)
        Pct.Text = math.floor(rel * 100 + 0.5) .. "%"
        if instant then Fill.Size = UDim2.new(rel, 0, 1, 0)
        else TweenService:Create(Fill, TweenInfo.new(0.25, Enum.EasingStyle.Quint), { Size = UDim2.new(rel, 0, 1, 0) }):Play() end
    end
    function obj:Set(v, silent)
        apply(tonumber(v) or minV, false)
        if not silent and opts.Callback then pcall(opts.Callback, obj.Value) end
    end
    function obj:Get() return self.Value end
    apply(obj.Value, true)
    decorate(obj, ctx)
    return obj
end

-- ── HStack / VStack (WindUI: horizontal / vertical element groups) ───
local function makeStack(self, horizontal, opts)
    local c = target(self)
    opts = opts or {}
    local holder = new("Frame", {
        Name = horizontal and "HStack" or "VStack",
        Size = UDim2.new(c.InGroup and 1 or 0.96, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = nextOrder(c),
    }, c.Host)
    new("UIListLayout", {
        FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
        Padding = UDim.new(0, opts.Gap or (horizontal and 6 or 4)),
        SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Top,
    }, holder)
    if horizontal then
        connect(holder.ChildAdded, function(ch)
            if ch:IsA("GuiObject") then
                pcall(function() new("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }, ch) end)
            end
        end)
    end
    local stack = setmetatable({
        IsStack = true, Host = holder, InGroup = true, _order = 0, Flex = horizontal or c.Flex, Holder = holder,
    }, { __index = Elements })
    function stack:Destroy() pcall(function() holder:Destroy() end) end
    return stack
end
function Elements:AddHStack(opts) return makeStack(self, true, opts) end
function Elements:AddVStack(opts) return makeStack(self, false, opts) end
-- ── Button grid (icon buttons, like Save / Create / Load ...) ────────
-- buttons = { {Text=, Callback=, Color=, Icon=}, ... }   (3 per row)
function Elements:AddButtonGrid(buttons)
    local c = target(self)
    local rows = math.max(math.ceil(#buttons / 3), 1)
    local Holder = new("Frame", {
        Name = "ConfigBtnRow",
        Size = rowSize(c, rows * 30 + (rows - 1) * 6 + 6),
        BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = nextOrder(c),
    }, c.Host)
    new("UIGridLayout", {
        CellSize = UDim2.new(0.32, -4, 0, 30),
        CellPadding = UDim2.new(0.02, 0, 0, 6),
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, Holder)

    local made = {}
    for i, def in ipairs(buttons) do
        local color = def.Color or Theme.BgSecondary
        local iconId = def.Icon
        local b = new("TextButton", {
            BackgroundColor3 = color, BorderSizePixel = 0, Text = "",
            AutoButtonColor = true, LayoutOrder = i,
        }, Holder)
        corner(b, UDim.new(0, 8))
        if def.Accent then Library:_Track(b, "BackgroundColor3") end
        if iconId and iconId ~= "" then
            local ic = new("ImageLabel", {
                Name = "Icon", BackgroundTransparency = 1, Size = UDim2.fromOffset(14, 14),
                Position = UDim2.new(0, 10, 0.5, -7), Image = "", ImageColor3 = Theme.Text,
                ScaleType = Enum.ScaleType.Fit,
            }, b)
            Library:ApplyIcon(ic, iconId)
        end
        label(b, {
            Name = "Label", Size = UDim2.new(1, iconId and -30 or -12, 1, 0),
            Position = UDim2.new(0, iconId and 28 or 6, 0, 0), Text = def.Text,
            TextColor3 = Theme.Text, TextSize = 12, TextYAlignment = Enum.TextYAlignment.Center,
        })
        connect(b.MouseButton1Click, function() if def.Callback then pcall(def.Callback) end end)
        made[i] = b
    end
    return made
end

-- ── Label / hint text ────────────────────────────────────────────────
function Elements:AddLabel(text, opts)
    local c = target(self)
    opts = opts or {}
    local lbl = label(c.Host, {
        Size = UDim2.new(1, -20, 0, opts.Height or 28),
        Text = text, TextColor3 = Theme.TextDim, TextSize = opts.TextSize or 11,
        TextWrapped = true, LayoutOrder = nextOrder(c),
    })
    local obj = { Type = "Label", Label = lbl }
    function obj:Set(t) lbl.Text = tostring(t) end
    return obj
end

-- ── List box (config list style) ─────────────────────────────────────
function Elements:AddListBox(title, opts)
    local c = target(self)
    opts = opts or {}
    local obj = { Type = "ListBox", Items = opts.Items or {}, Selected = opts.Selected }

    local ListRow = new("Frame", {
        Name = "ConfigListRow",
        Size = rowSize(c, opts.Height or 168),
        BackgroundColor3 = Theme.BgSecondary, BackgroundTransparency = 0.45,
        BorderSizePixel = 0, ClipsDescendants = true, LayoutOrder = nextOrder(c),
    }, c.Host)
    corner(ListRow, UDim.new(0, 8))
    label(ListRow, {
        Size = UDim2.new(1, -16, 0, 22), Position = UDim2.new(0, 12, 0, 4),
        Text = title, TextColor3 = Theme.Text, TextSize = 12,
    })
    local scroll = new("ScrollingFrame", {
        Name = "ConfigListScroll",
        Size = UDim2.new(1, -16, 1, -30), Position = UDim2.new(0, 8, 0, 26),
        BackgroundColor3 = Color3.fromRGB(24, 24, 28), BackgroundTransparency = 0.25,
        BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, ListRow)
    corner(scroll, UDim.new(0, 6))
    new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
    new("UIPadding", {
        PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4),
        PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4),
    }, scroll)
    obj.Row, obj.Scroll = ListRow, scroll

    local function rebuild()
        for _, ch in ipairs(scroll:GetChildren()) do
            if ch:IsA("TextButton") or ch:IsA("TextLabel") then ch:Destroy() end
        end
        if #obj.Items == 0 then
            label(scroll, {
                Size = UDim2.new(1, -8, 0, 28), Text = opts.EmptyText or "Nothing here yet",
                TextColor3 = Theme.TextDim, TextSize = 11,
            })
            return
        end
        for i, item in ipairs(obj.Items) do
            local selected = (item == obj.Selected)
            local row = new("TextButton", {
                Name = "Item_" .. tostring(item),
                Size = UDim2.new(1, -8, 0, 28),
                BackgroundColor3 = selected and Color3.fromRGB(55, 45, 80) or Theme.BgTertiary,
                BackgroundTransparency = 0.15,
                BorderSizePixel = 0,
                Text = "  " .. tostring(item),
                TextColor3 = selected and Theme.Accent or Theme.Text,
                TextSize = 12, Font = Library.Font,
                TextXAlignment = Enum.TextXAlignment.Left,
                LayoutOrder = i,
            }, scroll)
            corner(row, UDim.new(0, 6))
            connect(row.MouseButton1Click, function()
                obj.Selected = item
                rebuild()
                if opts.Callback then pcall(opts.Callback, item) end
            end)
            connect(row.MouseButton2Click, function()
                obj.Selected = item
                rebuild()
                if opts.OnRightClick then pcall(opts.OnRightClick, item) end
            end)
        end
    end
    function obj:SetItems(list, keepSelection)
        self.Items = list
        if not keepSelection or not table.find(list, self.Selected) then self.Selected = nil end
        rebuild()
    end
    function obj:Select(item) self.Selected = item rebuild() end
    function obj:Get() return self.Selected end
    rebuild()
    return obj
end

-- ════════════════════════════════════════════════════════════════════
--  Keybinds: element, per-feature bind rows, bind search
-- ════════════════════════════════════════════════════════════════════
Library._keybindElems = {}

local function keyToString(k)
    if k == nil then return nil end
    if typeof(k) == "EnumItem" then return k.Name end
    k = tostring(k)
    return k ~= "" and k or nil
end

local function keyLabelText(k) return k and ("[" .. k .. "]") or "[-]" end

-- generic "key  [Set] [x]" row (Menu Key and custom keybinds)
-- Title, Desc, Value/Default (key), Menu (big row, resets to Insert), Locked,
-- Callback: key pressed (or, with Menu = true, key changed), CallbackOnChange: key changed,
-- OnPress / OnRelease
function Elements:AddKeybind(a, b)
    local name, opts = norm(a, b)
    local c = target(self)
    local flag = opts.Flag or name
    local big = opts.Menu == true

    local ctx = newRow(c, name, opts, big and 34 or 32, {
        Style = "card", Corner = big and 9 or 6, Stroke = false, Reserve = 160, TitleSize = big and 13 or 12,
    })
    ctx.opts = opts
    local Row = ctx.Row

    local default = keyToString(pick(opts.Default, opts.Value)) or (big and "Insert" or nil)
    local KeyLbl = new("TextButton", {
        Name = "KeyLbl", Size = UDim2.new(0, 70, 0, 22), Position = UDim2.new(1, -150, 0.5, -11),
        BackgroundColor3 = Theme.BgTertiary, BorderSizePixel = 0, AutoButtonColor = false,
        Text = keyLabelText(default), TextColor3 = Theme.TextDim, TextSize = 11, Font = Library.Font,
    }, Row)
    corner(KeyLbl, UDim.new(0, 5))

    local SetBtn = new("TextButton", {
        Name = "SetBindBtn", Size = UDim2.new(0, 44, 0, 22), Position = UDim2.new(1, -72, 0.5, -11),
        BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Text = "Set",
        TextColor3 = Color3.fromRGB(255, 255, 255), TextSize = 11, Font = Library.Font,
    }, Row)
    Library:_Track(SetBtn, "BackgroundColor3")
    corner(SetBtn, UDim.new(0, 5))

    local ClrBtn = new("TextButton", {
        Size = UDim2.new(0, 22, 0, 22), Position = UDim2.new(1, -24, 0.5, -11),
        BackgroundColor3 = Theme.BgTertiary, BorderSizePixel = 0, Text = "",
        TextColor3 = Theme.Text, TextSize = 14, Font = Library.Font,
    }, Row)
    corner(ClrBtn, UDim.new(0, 5))
    Library:GlyphIcon(ClrBtn, "x", "×")

    local pressCb = opts.OnPress or ((not big) and opts.Callback or nil)
    local changeCb = opts.CallbackOnChange or (big and opts.Callback or nil)

    local obj = { Type = "Keybind", Name = name, Flag = flag, Label = KeyLbl, Value = default,
                  OnPress = pressCb, OnRelease = opts.OnRelease }

    function obj:Set(key, silent)
        key = keyToString(key)
        if big and not key then key = "Insert" end
        self.Value = key
        KeyLbl.Text = keyLabelText(key)
        Library.Flags[flag] = key
        if big then Library.MenuKey = key end
        if not silent and changeCb then pcall(changeCb, key) end
    end
    function obj:Get() return self.Value end

    function obj:_Finish(keyName)
        if keyName == "Escape" then
            KeyLbl.Text = keyLabelText(self.Value)
            Library:Notify(big and "Menu" or "Binds", "Bind cancelled")
        elseif keyName == "Backspace" or keyName == "Delete" then
            self:Set(nil)
            Library:Notify(big and "Menu" or "Binds", big and "Menu key reset to [Insert]" or (name .. " bind cleared"))
        else
            self:Set(keyName)
            Library:Notify(big and "Menu" or "Binds", big and ("Open key: [" .. keyName .. "]") or (name .. " → [" .. keyName .. "]"))
        end
    end

    local function startWaiting()
        if obj.Locked then return end
        Library._waiting = { obj = obj, ignore = tick() + (big and 0.25 or 0.2) }
        KeyLbl.Text = "[...]"
        Library:Notify(big and "Menu" or "Binds",
            big and "Press a key for menu open (Esc = cancel)" or ("Press a key for " .. name .. " (Esc cancel, Backspace clear)"))
    end
    connect(SetBtn.MouseButton1Click, startWaiting)
    connect(KeyLbl.MouseButton1Click, startWaiting)
    connect(ClrBtn.MouseButton1Click, function()
        if obj.Locked then return end
        obj:Set(nil)
        Library:Notify(big and "Menu" or "Binds", big and "Menu key reset to [Insert]" or (name .. " bind cleared"))
    end)

    if big then Library.MenuKey = default end
    decorate(obj, ctx)
    table.insert(Library._keybindElems, obj)
    register(flag, obj)
    return obj
end

-- bind row for a toggle (feature)
function Library:SetFeatureKeybind(flag, keyName)
    if keyName == nil or keyName == "" then
        self.Keybinds[flag] = nil
    else
        for f, k in pairs(self.Keybinds) do   -- one key = one feature
            if k == keyName and f ~= flag then self.Keybinds[f] = nil end
        end
        self.Keybinds[flag] = keyName
    end
    self:RefreshBindKeyLabels()
    self:UpdateBindList()
end

function Library:RefreshBindKeyLabels()
    for _, e in ipairs(self._bindRows) do
        if e.Label and e.Label.Parent then e.Label.Text = keyLabelText(self.Keybinds[e.Flag]) end
    end
end

function Library:_AddBindRow(container, flag)
    local obj = self.Options[flag]
    local name = obj and obj.Name or tostring(flag)

    local Row = new("Frame", {
        Size = rowSize(container, 32), BackgroundColor3 = Theme.Card, BackgroundTransparency = 0,
        BorderSizePixel = 0, LayoutOrder = nextOrder(container),
    }, container.Host)
    corner(Row, UDim.new(0, 6))
    label(Row, {
        Size = UDim2.new(0.5, 0, 1, 0), Position = UDim2.new(0, 10, 0, 0),
        Text = name, TextColor3 = Theme.Text, TextSize = 12,
    })
    local KeyLbl = new("TextLabel", {
        Name = "KeyLbl", Size = UDim2.new(0, 70, 0, 22), Position = UDim2.new(1, -150, 0.5, -11),
        BackgroundColor3 = Theme.BgTertiary, BorderSizePixel = 0,
        Text = keyLabelText(self.Keybinds[flag]), TextColor3 = Theme.TextDim, TextSize = 11, Font = self.Font,
    }, Row)
    corner(KeyLbl, UDim.new(0, 5))
    local SetBtn = new("TextButton", {
        Name = "SetBindBtn", Size = UDim2.new(0, 44, 0, 22), Position = UDim2.new(1, -72, 0.5, -11),
        BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Text = "Set",
        TextColor3 = Color3.fromRGB(255, 255, 255), TextSize = 11, Font = self.Font,
    }, Row)
    self:_Track(SetBtn, "BackgroundColor3")
    corner(SetBtn, UDim.new(0, 5))
    local ClrBtn = new("TextButton", {
        Size = UDim2.new(0, 22, 0, 22), Position = UDim2.new(1, -24, 0.5, -11),
        BackgroundColor3 = Theme.BgTertiary, BorderSizePixel = 0, Text = "",
        TextColor3 = Theme.Text, TextSize = 14, Font = self.Font,
    }, Row)
    corner(ClrBtn, UDim.new(0, 5))
    Library:GlyphIcon(ClrBtn, "x", "×")

    local proxy = {}
    function proxy:_Finish(keyName)
        if keyName == "Escape" then
            Library:Notify("Binds", "Bind cancelled")
        elseif keyName == "Backspace" or keyName == "Delete" then
            Library:SetFeatureKeybind(flag, nil)
            Library:Notify("Binds", name .. " bind cleared")
        else
            Library:SetFeatureKeybind(flag, keyName)
            Library:Notify("Binds", name .. " → [" .. keyName .. "]")
        end
    end
    connect(SetBtn.MouseButton1Click, function()
        Library._waiting = { obj = proxy, ignore = tick() + 0.2 }
        Library:Notify("Binds", "Press a key for " .. name .. " (Esc cancel, Backspace clear)")
    end)
    connect(ClrBtn.MouseButton1Click, function()
        Library:SetFeatureKeybind(flag, nil)
        KeyLbl.Text = "[-]"
        Library:Notify("Binds", name .. " bind cleared")
    end)
    table.insert(self._bindRows, { Row = Row, Flag = flag, Name = name:lower(), Label = KeyLbl })
end

function Library:_OnFeatureAdded(obj)
    if self._bindHost and obj.Bindable then self:_AddBindRow(self._bindHost, obj.Flag) end
    self:UpdateActiveList()
    self:UpdateBindList()
end

-- search box + one bind row for each toggle (existing and future ones)
function Elements:AddBindList(opts)
    local c = target(self)
    opts = opts or {}

    local searchRow = new("Frame", {
        Size = rowSize(c, 34), BackgroundColor3 = Theme.Card, BorderSizePixel = 0,
        LayoutOrder = nextOrder(c),
    }, c.Host)
    corner(searchRow, UDim.new(0, 8))
    local searchBox = new("TextBox", {
        Name = "BindSearchBox",
        Size = UDim2.new(1, -20, 1, -8), Position = UDim2.new(0, 10, 0, 4),
        BackgroundTransparency = 1, BorderSizePixel = 0, Font = Library.Font,
        PlaceholderText = "Search binds...", PlaceholderColor3 = Theme.TextDim, Text = "",
        TextColor3 = Theme.Text, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
    }, searchRow)
    connect(searchBox:GetPropertyChangedSignal("Text"), function()
        local q = string.lower(tostring(searchBox.Text or ""):gsub("^%s+", ""):gsub("%s+$", ""))
        for _, e in ipairs(Library._bindRows) do
            if e.Row then
                if q == "" then
                    e.Row.Visible = true
                else
                    local key = string.lower(tostring(Library.Keybinds[e.Flag] or ""))
                    e.Row.Visible = (string.find(e.Name or "", q, 1, true) ~= nil) or (string.find(key, q, 1, true) ~= nil)
                end
            end
        end
    end)

    Library._bindHost = c
    for _, f in ipairs(Library.Features) do
        if f.Bindable then Library:_AddBindRow(c, f.Flag) end
    end
end

-- ════════════════════════════════════════════════════════════════════
--  Global input
-- ════════════════════════════════════════════════════════════════════
connect(UserInputService.InputBegan, function(input, gameProcessed)
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    local keyCode = input.KeyCode
    if not keyCode or keyCode == Enum.KeyCode.Unknown then return end
    local keyName = keyCode.Name

    local w = Library._waiting
    if w then
        if tick() < (w.ignore or 0) then return end
        Library._waiting = nil
        w.obj:_Finish(keyName)
        return
    end

    if gameProcessed then return end

    if Library.MainFrame and keyName == (Library.MenuKey ~= "" and Library.MenuKey or "Insert") then
        Library:ToggleMenu()
    end

    for flag, kn in pairs(Library.Keybinds) do
        if kn == keyName then
            local o = Library.Options[flag]
            if o and o.Set then o:Set(not o.Value) end
            break
        end
    end
    for _, kb in ipairs(Library._keybindElems) do
        if kb.Value == keyName and kb.OnPress then pcall(kb.OnPress) end
    end
end)

connect(UserInputService.InputEnded, function(input)
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    local keyName = input.KeyCode and input.KeyCode.Name
    for _, kb in ipairs(Library._keybindElems) do
        if kb.Value == keyName and kb.OnRelease then pcall(kb.OnRelease) end
    end
end)

-- ════════════════════════════════════════════════════════════════════
--  HUD: Active modules list + Binds list (same frame layout as original)
-- ════════════════════════════════════════════════════════════════════
local HUD_W, HUD_H = 180, 148

local function makeHudFrame(name, position, titleText, iconId)
    local gui = Library:_EnsureGui()
    local Frame = new("Frame", {
        Name = name, Size = UDim2.new(0, HUD_W, 0, HUD_H), Position = position,
        BackgroundColor3 = Theme.Bg, BackgroundTransparency = 0.05, BorderSizePixel = 0,
        ClipsDescendants = true, Visible = false,
    }, gui)
    corner(Frame, UDim.new(0, 10))
    local st = stroke(Frame, Theme.Stroke, 1, 0.35)
    st.Name = "MenuStroke"
    Library:_Track(st, "Color")

    local Header = new("Frame", {
        Name = "Header", Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = Theme.Sidebar,
        BackgroundTransparency = 0, BorderSizePixel = 0,
    }, Frame)

    local titleX, titleW = 12, -20
    if iconId then
        local hudIcon = new("ImageLabel", {
            Name = "BindListIcon", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0),
            Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, BorderSizePixel = 0,
            Image = "", ScaleType = Enum.ScaleType.Fit,
        }, Header)
        Library:ApplyIcon(hudIcon, iconId)
        titleX, titleW = 32, -40
    end
    label(Header, {
        Size = UDim2.new(1, titleW, 1, 0), Position = UDim2.new(0, titleX, 0, 0),
        Text = titleText, TextColor3 = Theme.Text, TextSize = 13, TextStrokeTransparency = 1,
    })
    local bar = new("Frame", {
        Name = "AccentBar", Size = UDim2.new(0, 3, 1, -8), Position = UDim2.new(0, 0, 0, 4),
        BackgroundColor3 = Theme.Accent, BorderSizePixel = 0,
    }, Header)
    Library:_Track(bar, "BackgroundColor3")
    corner(bar, UDim.new(1, 0))

    local Container = new("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -28), Position = UDim2.new(0, 0, 0, 28),
        BackgroundColor3 = Theme.BgSecondary, BackgroundTransparency = 0.15, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, Frame)
    new("UIListLayout", { HorizontalAlignment = Enum.HorizontalAlignment.Left, Padding = UDim.new(0, 1) }, Container)
    new("UIPadding", {
        PaddingLeft = UDim.new(0, 10), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4),
    }, Container)

    Library:MakeDraggable(Frame, Header)
    return Frame, Container
end

-- opts: Title, Position (UDim2), Enabled
function Library:CreateActiveList(opts)
    opts = opts or {}
    local Frame, Container = makeHudFrame("ActiveFeaturesFrame",
        opts.Position or UDim2.new(0, 16, 0.38, -100), opts.Title or "Active")
    self.ActiveListFrame, self.ActiveContainer = Frame, Container
    self._activeEnabled = opts.Enabled == true
    self:UpdateActiveList()
    return Frame
end

function Library:SetActiveListVisible(v)
    self._activeEnabled = v and true or false
    self:UpdateActiveList()
end

function Library:UpdateActiveList()
    local Frame, Container = self.ActiveListFrame, self.ActiveContainer
    if not Frame then return end
    if not self._activeEnabled then Frame.Visible = false return end
    Frame.Visible = true
    for _, child in ipairs(Container:GetChildren()) do
        if child:IsA("TextLabel") then child:Destroy() end
    end
    for _, f in ipairs(self.Features) do
        if f.Value == true then
            label(Container, {
                Size = UDim2.new(1, -10, 0, 16), Text = f.Name,
                TextColor3 = Color3.fromRGB(230, 230, 240), TextSize = 12,
            })
        end
    end
    Frame.Size = UDim2.new(0, HUD_W, 0, HUD_H)
end

function Library:CreateBindList(opts)
    opts = opts or {}
    local Frame, Container = makeHudFrame("BindListFrame",
        opts.Position or UDim2.new(0, 16, 0.38, 80), opts.Title or "Binds",
        opts.Icon or "keyboard")
    self.BindListFrame, self.BindListContainer = Frame, Container
    self._bindListEnabled = opts.Enabled == true
    self:UpdateBindList()
    return Frame
end

function Library:SetBindListVisible(v)
    self._bindListEnabled = v and true or false
    self:UpdateBindList()
end

function Library:UpdateBindList()
    local Frame, Container = self.BindListFrame, self.BindListContainer
    if not Frame then return end
    if not self._bindListEnabled then Frame.Visible = false return end
    Frame.Visible = true
    for _, child in ipairs(Container:GetChildren()) do
        if child:IsA("Frame") or child:IsA("TextLabel") then child:Destroy() end
    end

    local count = 0
    local function addRow(displayName, keyName, on)
        count = count + 1
        local row = new("Frame", {
            Name = "BindRow", Size = UDim2.new(1, -8, 0, 18), BackgroundTransparency = 1, BorderSizePixel = 0,
        }, Container)
        label(row, {
            Size = UDim2.new(1, -56, 1, 0), BorderSizePixel = 0, Text = displayName,
            TextColor3 = on and Color3.fromRGB(245, 245, 245) or Theme.TextDim, TextSize = 11,
            TextTruncate = Enum.TextTruncate.AtEnd, TextStrokeTransparency = 1,
        })
        label(row, {
            Size = UDim2.new(0, 52, 1, 0), Position = UDim2.new(1, -52, 0, 0), BorderSizePixel = 0,
            Text = tostring(keyName), TextColor3 = on and Theme.Accent or Theme.TextDim, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Right, TextStrokeTransparency = 1,
        })
    end

    local shown = {}
    for _, f in ipairs(self.Features) do
        local kn = self.Keybinds[f.Flag]
        if kn and kn ~= "" then
            shown[f.Flag] = true
            addRow(f.Name, kn, f.Value == true)
        end
    end
    for flag, kn in pairs(self.Keybinds) do
        if not shown[flag] and kn and kn ~= "" then
            local o = self.Options[flag]
            addRow(o and o.Name or tostring(flag), kn, o and o.Value == true)
        end
    end
    if count == 0 then
        label(Container, {
            Size = UDim2.new(1, -10, 0, 16), Text = "No binds set", TextColor3 = Theme.TextDim, TextSize = 11,
        })
    end
    Frame.Size = UDim2.new(0, HUD_W, 0, HUD_H)
end

-- ════════════════════════════════════════════════════════════════════
--  Watermark (logo | title | fps | link | config name)
-- ════════════════════════════════════════════════════════════════════
function Library:_WatermarkGradient()
    local a = Theme.Accent or Color3.fromRGB(160, 120, 255)
    local mid = Color3.new(a.R + (1 - a.R) * 0.45, a.G + (1 - a.G) * 0.45, a.B + (1 - a.B) * 0.45)
    return ColorSequence.new({
        ColorSequenceKeypoint.new(0, a),
        ColorSequenceKeypoint.new(0.55, mid),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
    })
end

-- opts: Title, Link, ConfigName, Position ("Center"|"Left"|"Right"), LogoUrl, LogoFile, Icons = {fps,link,cfg}
function Library:CreateWatermark(opts)
    opts = opts or {}
    local gui = self:_EnsureGui()
    local WM = { H = 28, PAD = 6, LOGO = 26, W = 318, Position = opts.Position or "Center",
                 Title = opts.Title or "ANXIUM", Link = opts.Link == nil and "t.me/AnxiumHub" or opts.Link,
                 Config = opts.ConfigName or "default" }
    local icons = opts.Icons or {}
    self.Watermark = WM

    local Frame = new("Frame", {
        Name = "WatermarkFrame", Size = UDim2.fromOffset(WM.W, WM.H),
        Position = UDim2.new(0.5, -math.floor(WM.W / 2), 0, 10),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.05,
        BorderSizePixel = 0, ClipsDescendants = false,
    }, gui)
    stroke(Frame, Color3.fromRGB(0, 0, 0), 1, 0.35)
    corner(Frame, UDim.new(0, 8))
    WM.Frame = Frame

    WM.Logo = new("ImageLabel", {
        Name = "Logo", Size = UDim2.fromOffset(WM.LOGO, WM.LOGO),
        Position = UDim2.new(0, WM.PAD, 0.5, -math.floor(WM.LOGO / 2)),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScaleType = Enum.ScaleType.Fit, Image = "",
    }, Frame)
    pcall(function() WM.Logo.ResampleMode = Enum.ResamplerMode.Pixelated end)
    corner(WM.Logo, UDim.new(0, 4))

    local function wmLabel(name, text)
        return new("TextLabel", {
            Name = name, BackgroundTransparency = 1, Text = text,
            TextColor3 = Color3.fromRGB(255, 255, 255), TextSize = 12, Font = self.Font,
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
        }, Frame)
    end
    local function wmIcon(name, image)
        local img = new("ImageLabel", {
            Name = name, BackgroundTransparency = 1, Size = UDim2.fromOffset(14, 14),
            Image = "", ScaleType = Enum.ScaleType.Fit,
        }, Frame)
        Library:ApplyIcon(img, image)
        return img
    end

    WM.TitleLabel = wmLabel("WatermarkTitle", WM.Title)
    WM.FpsLabel   = wmLabel("WatermarkFps", "fps: --")
    WM.TgLabel    = wmLabel("WatermarkTg", WM.Link or "")
    WM.CfgLabel   = wmLabel("WatermarkCfg", WM.Config)
    WM.FpsIcon = wmIcon("FpsIcon", icons.Fps  or "gauge")
    WM.TgIcon  = wmIcon("TgIcon",  icons.Link or "send")
    WM.CfgIcon = wmIcon("CfgIcon", icons.Cfg  or "folder-cog")

    self.WatermarkGrad = new("UIGradient", { Color = self:_WatermarkGradient() }, WM.TgLabel)

    function WM:Layout()
        local h, pad, logo, gap, icon = self.H, self.PAD, self.LOGO, 6, 14
        local x = pad + logo + 8
        self.Logo.Size = UDim2.fromOffset(logo, logo)
        self.Logo.Position = UDim2.new(0, pad, 0.5, -math.floor(logo / 2))
        self.TitleLabel.Size = UDim2.fromOffset(56, h)
        self.TitleLabel.Position = UDim2.fromOffset(x, 0)
        self.TitleLabel.Text = self.Title
        x = x + 56 + gap

        self.FpsIcon.Position = UDim2.new(0, x, 0.5, -math.floor(icon / 2))
        x = x + icon + 3
        self.FpsLabel.Size = UDim2.fromOffset(64, h)
        self.FpsLabel.Position = UDim2.fromOffset(x, 0)
        x = x + 64 + gap

        local showLink = self.Link and self.Link ~= ""
        self.TgIcon.Visible, self.TgLabel.Visible = showLink and true or false, showLink and true or false
        if showLink then
            self.TgIcon.Position = UDim2.new(0, x, 0.5, -math.floor(icon / 2))
            x = x + icon + 3
            self.TgLabel.Size = UDim2.fromOffset(110, h)
            self.TgLabel.Position = UDim2.fromOffset(x, 0)
            self.TgLabel.Text = self.Link
            x = x + 110 + gap
        end

        self.CfgIcon.Position = UDim2.new(0, x, 0.5, -math.floor(icon / 2))
        x = x + icon + 3
        local cfgName = tostring(self.Config or "none")
        self.CfgLabel.Text = cfgName
        self.CfgLabel.Size = UDim2.fromOffset(math.clamp(#cfgName * 7 + 8, 40, 140), h)
        self.CfgLabel.Position = UDim2.fromOffset(x, 0)
        x = x + self.CfgLabel.Size.X.Offset + pad

        self.W = math.max(x, 280)
        self.Frame.Size = UDim2.fromOffset(self.W, h)
    end

    function WM:UpdatePosition()
        self:Layout()
        local pos, w, y = self.Position, self.W, 10
        if pos == "Left" then
            self.Frame.Position = UDim2.new(0, 12, 0, y)
        elseif pos == "Right" then
            self.Frame.Position = UDim2.new(1, -(w + 12), 0, y)
        else
            self.Frame.Position = UDim2.new(0.5, -math.floor(w / 2), 0, y)
        end
    end
    function WM:SetPosition(p) self.Position = p self:UpdatePosition() end
    function WM:SetConfigName(n) self.Config = n self:UpdatePosition() end
    function WM:SetVisible(v) self.Frame.Visible = v and true or false end

    -- fps counter
    local frames, last = 0, tick()
    connect(RunService.RenderStepped, function()
        frames = frames + 1
        local now = tick()
        if now - last >= 0.5 then
            local fps = math.floor(frames / (now - last) + 0.5)
            last, frames = now, 0
            local shown = Library.FakeFps or fps
            WM.FpsLabel.Text = "fps: " .. tostring(shown)
        end
    end)

    -- logo (downloaded once and cached to disk, like the original)
    local logoUrl = opts.LogoUrl
    if logoUrl == nil then logoUrl = "https://raw.githubusercontent.com/AnxiumClient/png/main/photo_2026-09-13_13-05-41.jpg" end
    if logoUrl then
        local logoFile = opts.LogoFile or "Anxium_wm_logo.jpg"
        task.spawn(function()
            local asset = nil
            pcall(function()
                if typeof(getcustomasset) == "function" then
                    local onDisk = false
                    if typeof(isfile) == "function" then pcall(function() onDisk = isfile(logoFile) end) end
                    if not onDisk and typeof(writefile) == "function" then
                        local ok, body = pcall(function() return game:HttpGet(logoUrl) end)
                        if ok and body and #body > 0 then pcall(writefile, logoFile, body) end
                    end
                    local okA, a = pcall(function() return getcustomasset(logoFile) end)
                    if okA and a then asset = a end
                end
            end)
            if not asset then asset = logoUrl end
            if WM.Logo then WM.Logo.Image = tostring(asset) end
        end)
    end

    WM:UpdatePosition()
    task.defer(function() task.wait(0.1) pcall(function() WM:UpdatePosition() end) end)
    return WM
end

-- ════════════════════════════════════════════════════════════════════
--  Target HUD (avatar + name + health bar + info line)
-- ════════════════════════════════════════════════════════════════════
-- opts: Color (Color3), Position (UDim2)
function Library:CreateTargetHud(opts)
    opts = opts or {}
    local gui = self:_EnsureGui()
    local color = opts.Color or Color3.fromRGB(180, 140, 255)
    local HUD = { Visible = false, _tweens = {}, _thumbs = {}, _lastUserId = nil }

    local Frame = new("Frame", {
        Name = "AnxiumTargetHud", Size = UDim2.new(0, 240, 0, 78),
        Position = opts.Position or UDim2.new(0.5, 130, 0.5, 40),
        BackgroundColor3 = Theme.Bg, BackgroundTransparency = 1, BorderSizePixel = 0,
        Visible = false, ClipsDescendants = true,
    }, gui)
    local Stroke = stroke(Frame, color, 1, 1)
    corner(Frame, UDim.new(0, 12))
    self:MakeDraggable(Frame)

    local Avatar = new("ImageLabel", {
        Name = "TargetAvatar", Size = UDim2.new(0, 54, 0, 54), Position = UDim2.new(0, 12, 0.5, -27),
        BackgroundColor3 = Color3.fromRGB(40, 40, 50), BorderSizePixel = 0,
        ImageTransparency = 0, BackgroundTransparency = 0, ScaleType = Enum.ScaleType.Crop,
        ResampleMode = Enum.ResamplerMode.Pixelated, Image = "", ZIndex = 5, ClipsDescendants = true,
    }, Frame)
    corner(Avatar, UDim.new(0, 10))
    local AvatarStroke = stroke(Avatar, color, 1.5, 0.3)

    local NameLabel = label(Frame, {
        Name = "TargetName", Size = UDim2.new(1, -80, 0, 20), Position = UDim2.new(0, 76, 0, 12),
        Text = "Target", TextColor3 = Theme.Text, TextSize = 14, TextTransparency = 1,
    })
    local HealthBg = new("Frame", {
        Name = "HealthBg", Size = UDim2.new(1, -88, 0, 8), Position = UDim2.new(0, 76, 0, 38),
        BackgroundColor3 = Theme.BgTertiary, BorderSizePixel = 0, BackgroundTransparency = 1,
    }, Frame)
    corner(HealthBg, UDim.new(0, 4))
    local HealthFill = new("Frame", {
        Name = "HealthFill", Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0, BackgroundTransparency = 1,
    }, HealthBg)
    corner(HealthFill, UDim.new(0, 4))
    local HealthGrad = new("UIGradient", { Name = "HealthGrad", Rotation = 0 }, HealthFill)
    local InfoLabel = label(Frame, {
        Name = "TargetInfo", Size = UDim2.new(1, -88, 0, 16), Position = UDim2.new(0, 76, 0, 52),
        Text = "100 / 100  ·  0m", TextColor3 = Theme.TextDim, TextSize = 11, TextTransparency = 1,
    })

    local function gradFrom(a)
        local light = Color3.new(math.clamp(a.R + (1 - a.R) * 0.55, 0, 1), math.clamp(a.G + (1 - a.G) * 0.55, 0, 1), math.clamp(a.B + (1 - a.B) * 0.55, 0, 1))
        local dark = Color3.new(math.clamp(a.R * 0.35, 0, 1), math.clamp(a.G * 0.35, 0, 1), math.clamp(a.B * 0.35, 0, 1))
        return ColorSequence.new({
            ColorSequenceKeypoint.new(0, light), ColorSequenceKeypoint.new(0.5, a), ColorSequenceKeypoint.new(1, dark),
        })
    end
    function HUD:SetColor(c)
        Stroke.Color = c AvatarStroke.Color = c
        HealthGrad.Color = gradFrom(c)
        HealthFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    end
    HUD:SetColor(color)

    local function cancel()
        for _, tw in ipairs(HUD._tweens) do if tw then tw:Cancel() end end
        HUD._tweens = {}
    end

    function HUD:Show()
        if self.Visible then return end
        self.Visible = true
        cancel()
        Frame.Visible = true
        Frame.Size = UDim2.new(0, 228, 0, 72)
        Frame.BackgroundTransparency = 1
        Stroke.Transparency = 1
        Avatar.ImageTransparency = 1
        NameLabel.TextTransparency = 1
        InfoLabel.TextTransparency = 1
        HealthBg.BackgroundTransparency = 1
        HealthFill.BackgroundTransparency = 1
        local info = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        local t = self._tweens
        table.insert(t, TweenService:Create(Frame, info, { Size = UDim2.new(0, 240, 0, 78), BackgroundTransparency = 0.12 }))
        table.insert(t, TweenService:Create(Stroke, info, { Transparency = 0.35 }))
        table.insert(t, TweenService:Create(Avatar, info, { ImageTransparency = 0, BackgroundTransparency = 0 }))
        table.insert(t, TweenService:Create(NameLabel, info, { TextTransparency = 0 }))
        table.insert(t, TweenService:Create(InfoLabel, info, { TextTransparency = 0 }))
        table.insert(t, TweenService:Create(HealthBg, info, { BackgroundTransparency = 0 }))
        table.insert(t, TweenService:Create(HealthFill, info, { BackgroundTransparency = 0 }))
        for _, tw in ipairs(t) do tw:Play() end
        task.delay(0.35, function() if HUD.Visible then Avatar.ImageTransparency = 0 end end)
    end

    function HUD:Hide()
        if not self.Visible then return end
        self.Visible = false
        cancel()
        local info = TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
        local t = self._tweens
        table.insert(t, TweenService:Create(Frame, info, { BackgroundTransparency = 1 }))
        table.insert(t, TweenService:Create(Stroke, info, { Transparency = 1 }))
        table.insert(t, TweenService:Create(Avatar, info, { ImageTransparency = 1 }))
        table.insert(t, TweenService:Create(NameLabel, info, { TextTransparency = 1 }))
        table.insert(t, TweenService:Create(InfoLabel, info, { TextTransparency = 1 }))
        table.insert(t, TweenService:Create(HealthBg, info, { BackgroundTransparency = 1 }))
        table.insert(t, TweenService:Create(HealthFill, info, { BackgroundTransparency = 1 }))
        for _, tw in ipairs(t) do tw:Play() end
        task.delay(0.28, function()
            if not HUD.Visible then
                Frame.Visible = false
                Frame.Size = UDim2.new(0, 240, 0, 78)
            end
        end)
    end

    local function setAvatar(userId)
        userId = tonumber(userId) or userId
        if HUD._thumbs[userId] then Avatar.Image = HUD._thumbs[userId] Avatar.ImageTransparency = 0 return end
        local url = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. userId .. "&width=150&height=150&format=png"
        Avatar.Image = url
        Avatar.ImageTransparency = 0
        HUD._thumbs[userId] = url
        task.spawn(function()
            local ok, thumb = pcall(function()
                return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
            end)
            if ok and type(thumb) == "string" and #thumb > 0 then
                HUD._thumbs[userId] = thumb
                if HUD._lastUserId == userId then Avatar.Image = thumb Avatar.ImageTransparency = 0 end
            end
        end)
    end

    -- data = { Name=, Health=, MaxHealth=, Distance= (studs), UserId=, Info= (optional custom text) }
    function HUD:Update(data)
        data = data or {}
        if data.UserId and self._lastUserId ~= data.UserId then
            self._lastUserId = data.UserId
            setAvatar(data.UserId)
        end
        if data.Name then NameLabel.Text = tostring(data.Name) end
        local maxHp = math.max(data.MaxHealth or 100, 1)
        local hp = math.clamp(data.Health or maxHp, 0, maxHp)
        HealthFill.Size = UDim2.new(hp / maxHp, 0, 1, 0)
        InfoLabel.Text = data.Info or (math.floor(hp) .. " / " .. math.floor(maxHp) .. "  ·  " .. math.floor((data.Distance or 0) * 0.28) .. "m")
    end

    HUD.Frame = Frame
    self.TargetHud = HUD
    return HUD
end

-- ════════════════════════════════════════════════════════════════════
--  Config (flags <-> table / file)
-- ════════════════════════════════════════════════════════════════════
local function enc(v)
    if typeof(v) == "Color3" then return { __c = { v.R, v.G, v.B } } end
    return v
end
local function dec(v)
    if type(v) == "table" and v.__c then return Color3.new(v.__c[1], v.__c[2], v.__c[3]) end
    return v
end

function Library:GetConfig()
    local data = { Flags = {}, ToggleColors = {}, Alpha = {}, Keybinds = {}, Accent = enc(Theme.Accent), MenuKey = self.MenuKey }
    for flag, obj in pairs(self.Options) do
        if obj.Type ~= "Keybind" or not obj.Row then data.Flags[flag] = enc(obj.Value) end
        if obj.Type == "Toggle" and obj.Color then data.ToggleColors[flag] = enc(obj.Color) end
        if obj.Type == "Color" and obj.Transparency ~= nil then data.Alpha[flag] = obj.Transparency end
    end
    for flag, key in pairs(self.Keybinds) do data.Keybinds[flag] = key end
    return data
end

function Library:LoadConfig(data)
    if type(data) ~= "table" then return false end
    self._suppressNotify = true
    if data.Accent then self:SetAccent(dec(data.Accent), true) end
    for flag, v in pairs(data.Flags or {}) do
        local obj = self.Options[flag]
        if obj and obj.Set then
            if obj.Type == "Color" and data.Alpha and data.Alpha[flag] ~= nil then
                pcall(function() obj:Set(dec(v), data.Alpha[flag]) end)
            else
                pcall(function() obj:Set(dec(v)) end)
            end
        end
    end
    for flag, v in pairs(data.ToggleColors or {}) do
        local obj = self.Options[flag]
        if obj and obj.SetColor then pcall(function() obj:SetColor(dec(v)) end) end
    end
    self.Keybinds = {}
    for flag, key in pairs(data.Keybinds or {}) do self.Keybinds[flag] = key end
    if data.MenuKey then
        self.MenuKey = data.MenuKey
        for _, kb in ipairs(self._keybindElems) do
            if kb.Row and kb.Row.Parent and kb.Name:lower():find("menu") then pcall(function() kb:Set(data.MenuKey, true) end) end
        end
    end
    self._suppressNotify = false
    self:RefreshBindKeyLabels()
    self:UpdateActiveList()
    self:UpdateBindList()
    return true
end

function Library:SaveConfig(path)
    if typeof(writefile) ~= "function" then return false end
    return pcall(writefile, path, HttpService:JSONEncode(self:GetConfig()))
end

function Library:LoadConfigFile(path)
    if typeof(readfile) ~= "function" then return false end
    local ok, body = pcall(readfile, path)
    if not ok then return false end
    local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
    if not ok2 then return false end
    return self:LoadConfig(data)
end

-- ════════════════════════════════════════════════════════════════════
--  Cleanup
-- ════════════════════════════════════════════════════════════════════
function Library:Unload()
    for _, c in ipairs(self._conns) do pcall(function() c:Disconnect() end) end
    self._conns = {}
    if self.ScreenGui then pcall(function() self.ScreenGui:Destroy() end) end
    if self.BlurEffect then pcall(function() self.BlurEffect:Destroy() end) end
    self.ScreenGui, self.BlurEffect, self.MainFrame = nil, nil, nil
end


-- ════════════════════════════════════════════════════════════════════
--  Dialog / Popup (modal windows)
-- ════════════════════════════════════════════════════════════════════
-- opts = { Title, Content, Icon, Buttons = { {Title, Icon, Variant = "Primary"|"Secondary"|"Tertiary", Callback} },
--          CloseOnOutside }
local function buildModal(opts, centered)
    opts = opts or {}
    local gui = Library:_EnsureGui()
    local overlay = new("TextButton", {
        Name = "AnxiumDialog", Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Active = true, ZIndex = 300,
    }, gui)
    local box = new("Frame", {
        Size = UDim2.new(0, centered and 300 or 340, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
        BackgroundColor3 = Theme.Bg, BorderSizePixel = 0, ZIndex = 301,
    }, overlay)
    corner(box, UDim.new(0, 12))
    Library:_Track(stroke(box, Theme.Accent, 1, 0.6), "Color")
    local scale = new("UIScale", { Scale = 0.92 }, box)
    new("UIPadding", { PaddingTop = UDim.new(0, 16), PaddingBottom = UDim.new(0, 14),
        PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }, box)
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10),
        HorizontalAlignment = centered and Enum.HorizontalAlignment.Center or Enum.HorizontalAlignment.Left }, box)

    local order = 0
    local function nxt() order = order + 1 return order end

    if centered then
        if opts.Icon then
            local ic = Library:CreateIcon(box, opts.Icon, { Size = UDim2.fromOffset(36, 36), Color = Theme.Accent })
            ic.LayoutOrder = nxt()
            Library:_Track(ic, "ImageColor3")
        end
        label(box, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = tostring(opts.Title or ""),
            TextColor3 = Theme.Text, TextSize = 16, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center,
            LayoutOrder = nxt() })
    else
        local head = new("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = nxt() }, box)
        local x = 0
        if opts.Icon then
            local ic = Library:CreateIcon(head, opts.Icon, { Size = UDim2.fromOffset(18, 18), Position = UDim2.new(0, 0, 0.5, -9), Color = Theme.Accent })
            Library:_Track(ic, "ImageColor3")
            x = 26
        end
        label(head, { Size = UDim2.new(1, -x, 1, 0), Position = UDim2.new(0, x, 0, 0), Text = tostring(opts.Title or ""),
            TextColor3 = Theme.Text, TextSize = 15 })
    end
    if opts.Content and tostring(opts.Content) ~= "" then
        label(box, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = tostring(opts.Content),
            TextColor3 = Theme.TextDim, TextSize = 12, TextWrapped = true, LayoutOrder = nxt(),
            TextXAlignment = centered and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left })
    end

    local obj = { Frame = box, Overlay = overlay }
    function obj:Close()
        if self.Closed then return end
        self.Closed = true
        local ti = TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
        TweenService:Create(overlay, ti, { BackgroundTransparency = 1 }):Play()
        TweenService:Create(scale, ti, { Scale = 0.92 }):Play()
        task.delay(0.22, function() pcall(function() overlay:Destroy() end) end)
    end

    local buttons = opts.Buttons
    if type(buttons) ~= "table" or #buttons == 0 then buttons = { { Title = "OK", Variant = "Primary" } } end
    local bar = new("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = nxt() }, box)
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8),
        HorizontalAlignment = centered and Enum.HorizontalAlignment.Center or Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, bar)
    for i, def in ipairs(buttons) do
        local variant = def.Variant or (i == #buttons and "Primary" or "Secondary")
        local bt = new("TextButton", {
            Size = UDim2.new(0, 0, 0, 30), AutomaticSize = Enum.AutomaticSize.X, BorderSizePixel = 0,
            BackgroundColor3 = variant == "Primary" and Theme.Accent or Theme.BgTertiary,
            BackgroundTransparency = variant == "Tertiary" and 1 or 0, Text = "", AutoButtonColor = true, LayoutOrder = i,
        }, bar)
        corner(bt, UDim.new(0, 7))
        if variant == "Primary" then Library:_Track(bt, "BackgroundColor3") end
        if variant == "Tertiary" then stroke(bt, Theme.Stroke, 1, 0.2) end
        new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, bt)
        new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
            VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, bt)
        if def.Icon then
            local ic = Library:CreateIcon(bt, def.Icon, { Size = UDim2.fromOffset(13, 13), Color = Color3.new(1, 1, 1) })
            ic.LayoutOrder = 1
        end
        label(bt, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, Text = tostring(def.Title or "Button"),
            TextColor3 = variant == "Primary" and Color3.new(1, 1, 1) or Theme.Text, TextSize = 12, LayoutOrder = 2 })
        connect(bt.MouseButton1Click, function()
            if def.Callback then pcall(def.Callback) end
            if def.Close ~= false then obj:Close() end
        end)
    end

    if opts.CloseOnOutside then
        connect(overlay.MouseButton1Click, function() obj:Close() end)
    end
    local ti = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    TweenService:Create(overlay, ti, { BackgroundTransparency = 0.5 }):Play()
    TweenService:Create(scale, ti, { Scale = 1 }):Play()
    return obj
end
function Library:Dialog(opts) return buildModal(opts, false) end
function Library:Popup(opts) return buildModal(opts, true) end

-- ════════════════════════════════════════════════════════════════════
--  Tab / Window extras (WindUI-style API)
-- ════════════════════════════════════════════════════════════════════
function TabMethods:Select() Library:SwitchTab(self.Name) end
function TabMethods:SetTitle(t)
    local lbl = self.Button:FindFirstChild("TabLabel")
    if lbl then lbl.Text = tostring(t) end
    if Library.CurrentTab == self.Name and Library.TitleLabel then Library.TitleLabel.Text = tostring(t) end
end
function TabMethods:Lock()
    self.Locked = true
    local lbl = self.Button:FindFirstChild("TabLabel")
    if lbl then lbl.TextTransparency = 0.5 end
end
function TabMethods:Unlock()
    self.Locked = false
    local lbl = self.Button:FindFirstChild("TabLabel")
    if lbl then lbl.TextTransparency = 0 end
end
function TabMethods:ScrollToTheElement(el)
    local row = type(el) == "table" and el.Row or el
    if typeof(row) ~= "Instance" then return end
    local y = row.AbsolutePosition.Y - self.Scroll.AbsolutePosition.Y + self.Scroll.CanvasPosition.Y
    TweenService:Create(self.Scroll, TweenInfo.new(0.3, Enum.EasingStyle.Quint), { CanvasPosition = Vector2.new(0, math.max(y - 8, 0)) }):Play()
end
function TabMethods:Destroy()
    pcall(function() self.Button:Destroy() self.Scroll:Destroy() end)
    Library._tabButtons[self.Name], Library._tabFrames[self.Name] = nil, nil
    Library.Tabs[self.Name] = nil
    for i, t in ipairs(Library.Tabs) do if t == self then table.remove(Library.Tabs, i) break end end
    if Library.CurrentTab == self.Name then
        Library.CurrentTab = nil
        local nextTab = Library.Tabs[1]
        if nextTab then Library:SwitchTab(nextTab.Name) end
    end
end

function WindowMethods:SetToggleKey(key) Library.MenuKey = keyToString(key) or "Insert" end
function WindowMethods:Dialog(opts) return Library:Dialog(opts) end
function WindowMethods:Popup(opts) return Library:Popup(opts) end

local function nextSideOrder(self)
    if self.TabParent then
        self._tabOrder = (self._tabOrder or 0) + 1
        return self._tabOrder
    end
    Library._sideOrder = Library._sideOrder + 1
    return Library._sideOrder
end

function WindowMethods:Divider()
    local parent = self.TabParent or Library.SidebarTabs
    local wrap = new("Frame", { Size = UDim2.new(1, 0, 0, 9), BackgroundTransparency = 1, BorderSizePixel = 0,
        LayoutOrder = nextSideOrder(self) }, parent)
    new("Frame", { Size = UDim2.new(1, -16, 0, 1), Position = UDim2.new(0, 8, 0.5, 0),
        BackgroundColor3 = Theme.Stroke, BackgroundTransparency = 0.45, BorderSizePixel = 0 }, wrap)
    return wrap
end

-- sidebar group: Window:AddTabSection("Main"):AddTab("Home", "house")
function WindowMethods:AddTabSection(a, b)
    local title, opts = norm(a, b)
    local group = new("Frame", {
        Name = "TabSection_" .. title, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = nextSideOrder(self),
    }, self.TabParent or Library.SidebarTabs)
    new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, group)
    local head = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = 0,
    }, group)
    local titleLbl = label(head, { Size = UDim2.new(1, -30, 1, 0), Position = UDim2.new(0, 8, 0, 0),
        Text = string.upper(title), TextColor3 = Theme.TextDim, TextSize = 10 })
    local chev = Library:CreateIcon(head, "chevron-down", { Size = UDim2.fromOffset(13, 13),
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0) })
    local holder = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = 1 }, group)
    new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, holder)

    local TS = setmetatable({ TabParent = holder, Tabs = self.Tabs, _tabOrder = 0, Group = group },
        { __index = WindowMethods })
    local open = opts.Opened ~= false
    function TS:SetOpened(v)
        open = v and true or false
        holder.Visible = open
        TweenService:Create(chev, TweenInfo.new(0.2, Enum.EasingStyle.Quint), { Rotation = open and 0 or -90 }):Play()
    end
    function TS:Toggle() self:SetOpened(not open) end
    function TS:SetTitle(t) titleLbl.Text = string.upper(tostring(t)) end
    function TS:Destroy() pcall(function() group:Destroy() end) end
    connect(head.MouseButton1Click, function() TS:Toggle() end)
    TS:SetOpened(open)
    return TS
end

-- header tags: Window:Tag({ Title = "v2", Icon = "bug", Color = Color3 })
function WindowMethods:Tag(opts)
    opts = type(opts) == "table" and opts or { Title = tostring(opts) }
    local header = Library.TitleLabel and Library.TitleLabel.Parent
    if not header then return end
    if not Library._tagHolder then
        local holder = new("Frame", {
            Name = "Tags", Size = UDim2.new(0.5, 0, 1, 0), AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -138, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
        }, header)
        new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
            HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder }, holder)
        Library._tagHolder = holder
    end
    local color = opts.Color or Theme.Accent
    local tag = new("Frame", {
        Size = UDim2.new(0, 0, 0, 20), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = color,
        BackgroundTransparency = 0.82, BorderSizePixel = 0, LayoutOrder = #Library._tagHolder:GetChildren(),
    }, Library._tagHolder)
    corner(tag, UDim.new(0, 6))
    local tstroke = stroke(tag, color, 1, 0.55)
    new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, tag)
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4),
        VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, tag)
    local icon
    if opts.Icon then
        icon = Library:CreateIcon(tag, opts.Icon, { Size = UDim2.fromOffset(12, 12), Color = color })
        icon.LayoutOrder = 1
    end
    local tl = label(tag, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
        Text = tostring(opts.Title or "Tag"), TextColor3 = color:Lerp(Color3.new(1, 1, 1), 0.35), TextSize = 11, LayoutOrder = 2 })
    local obj = {}
    function obj:SetTitle(t) tl.Text = tostring(t) end
    function obj:SetColor(c)
        tag.BackgroundColor3 = c tstroke.Color = c
        tl.TextColor3 = c:Lerp(Color3.new(1, 1, 1), 0.35)
        if icon then icon.ImageColor3 = c end
    end
    function obj:SetIcon(i) if icon then Library:ApplyIcon(icon, i) end end
    function obj:Destroy() tag:Destroy() end
    return obj
end

-- ════════════════════════════════════════════════════════════════════
--  WindUI-style aliases  (Tab:Toggle{...}, Window:Tab{...}, Tab:Section{...})
-- ════════════════════════════════════════════════════════════════════
Elements.AddInput    = Elements.AddTextBox
Elements.AddColorpicker = Elements.AddColor
Elements.AddColorPicker = Elements.AddColor
Elements.Toggle      = Elements.AddToggle
Elements.Button      = Elements.AddButton
Elements.Slider      = Elements.AddSlider
Elements.Dropdown    = Elements.AddDropdown
Elements.Input       = Elements.AddTextBox
Elements.TextBox     = Elements.AddTextBox
Elements.Keybind     = Elements.AddKeybind
Elements.Colorpicker = Elements.AddColor
Elements.ColorPicker = Elements.AddColor
Elements.Color       = Elements.AddColor
Elements.Paragraph   = Elements.AddParagraph
Elements.Code        = Elements.AddCode
Elements.Divider     = Elements.AddDivider
Elements.Space       = Elements.AddSpace
Elements.Image       = Elements.AddImage
Elements.ProgressBar = Elements.AddProgressBar
Elements.HStack      = Elements.AddHStack
Elements.VStack      = Elements.AddVStack
Elements.Group       = Elements.AddHStack
Elements.Label       = Elements.AddLabel
Elements.ButtonGrid  = Elements.AddButtonGrid
Elements.ListBox     = Elements.AddListBox
Elements.BindList    = Elements.AddBindList
TabMethods.Section   = TabMethods.AddSection
WindowMethods.Tab    = WindowMethods.AddTab
WindowMethods.Section = WindowMethods.AddTabSection


return Library
