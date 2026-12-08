--[[
    CysenseUI Library  (v1.0.0)  -- Roblox Luau ModuleScript
    Faithful UI-only conversion of the "Cysense v2.4.0.0" interface library.
    Target runtime : Roblox Studio LocalScript/ModuleScript (client). Executor adapters are optional.
    Only UI presentation lives here. Callbacks are YOUR integration points.
    See README.md / AUDIT.md for what was verified and what was not.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")

local Library = {}
Library.Version = "1.0.0"

-- Exact asset ids from the source (unverified outside the original environment)
local ASSET = {
    Resize = "rbxassetid://97880448391331",
    Check = "rbxassetid://108016671469439",
    DropdownIcon = "rbxassetid://113229176886493",
    Search = "rbxassetid://71197946135150",
    ListScrollbar = "rbxassetid://136419474381965",
    PlayerScrollbar = "rbxassetid://86918736894927",
    Cursor = "rbxassetid://76631660114196",
    NoAvatar = "rbxassetid://98200387761744",
    Gear = "rbxassetid://5359861128",
}

local function opt(t, a, b, default)
    local v = t[a]
    if v == nil then v = t[b] end
    if v == nil then return default end
    return v
end

local function keyName(key)
    local s = tostring(key)
    s = string.gsub(s, "Enum%.", "")
    s = string.gsub(s, "KeyCode%.", "")
    s = string.gsub(s, "UserInputType%.", "")
    return s
end

function Library.new(options)
    options = options or {}
    local lib = {}
    lib.Destroyed = false

    ---------------------------------------------------------------- state
    lib.MenuKeybind = tostring(options.MenuKeybind or Enum.KeyCode.RightControl)
    lib.UserInterface = {}
    lib.Flags = {}
    lib.SetFlags = {}
    lib.Tween = { Time = 0.2, Style = Enum.EasingStyle.Quad, Direction = Enum.EasingDirection.Out }
    lib.FadeSpeed = 0.2
    lib.Folders = { Directory = "Cysense", Configs = "Cysense/Configs", Themes = "Cysense/Themes", Assets = "Cysense/Assets" }
    lib.Persistence = options.Persistence -- optional adapter
    lib.Settings = { AutoConfig = "", AutoTheme = "" }
    lib.YieldPerElement = options.YieldPerElement == true
    lib.CustomCursor = options.CustomCursor ~= false
    lib.Pages = {}
    lib.Sections = {}
    lib.ThemeMap = {}
    lib.ThemeItems = {}
    lib.CopiedColor = nil
    lib.OpenFrames = {}
    lib.CurrentPage = nil
    lib.SearchItems = {}
    lib.Colorpickers = {}
    lib.KeyList = nil
    lib.Font = options.Font or Font.fromEnum(Enum.Font.Code)

    lib.Theme = {
        Background = Color3.fromRGB(17, 16, 14),
        Border = Color3.fromRGB(12, 12, 12),
        Inline = Color3.fromRGB(24, 23, 20),
        HoveredElement = Color3.fromRGB(45, 43, 37),
        PageBackground = Color3.fromRGB(30, 28, 25),
        Outline = Color3.fromRGB(24, 23, 20),
        Element = Color3.fromRGB(36, 34, 30),
        Gradient = Color3.fromRGB(208, 208, 208),
        Text = Color3.fromRGB(235, 235, 235),
        TextStroke = Color3.fromRGB(0, 0, 0),
        PlaceholderText = Color3.fromRGB(185, 185, 185),
        Accent = Color3.fromRGB(255, 228, 136),
        AccentTransparency = 0,
        ElementTransparency = 0,
        BackgroundTransparency = 0,
        HoveredElementTransparency = 0,
        PageBackgroundTransparency = 0,
        InlineTransparency = 0,
        Font = lib.Font,
        WindowBackground = "rbxassetid://0",
    }
    if type(options.Theme) == "table" then
        for k, v in pairs(options.Theme) do
            if lib.Theme[k] ~= nil and typeof(lib.Theme[k]) == typeof(v) then lib.Theme[k] = v end
        end
    end

    local connections, threads, tweens = {}, {}, setmetatable({}, { __mode = "k" })
    local popups = {} -- open floating frames (for outside-click checks)

    local player = Players.LocalPlayer
    local mouse = player and player:GetMouse()
    local camera = workspace.CurrentCamera

    ---------------------------------------------------------------- lifecycle utils
    function lib:Connect(signal, callback, name)
        local rec = { Name = name or ("Connection" .. (#connections + 1)), Callback = callback }
        rec.Connection = signal:Connect(callback)
        table.insert(connections, rec)
        return rec
    end
    function lib:Disconnect(name)
        for _, rec in ipairs(connections) do
            if rec.Name == name and rec.Connection then rec.Connection:Disconnect() break end
        end
    end
    function lib:Thread(fn)
        local th = task.spawn(fn)
        table.insert(threads, th)
        return th
    end
    function lib:SafeCall(fn, ...)
        if type(fn) ~= "function" then return false end
        local ok, err = pcall(fn, ...)
        if not ok then warn("[CysenseUI] callback error: " .. tostring(err)) end
        return ok, err
    end
    local flagCounter = 0
    function lib:NextFlag()
        flagCounter = flagCounter + 1
        return string.format("flag_number_%s_%s", flagCounter, HttpService:GenerateGUID(false))
    end
    local function flagAlpha(name)
        local f = lib.Flags[name]
        return f and f.Alpha or 0
    end
    local function round(x, step)
        local inv = 1 / (step or 1)
        return math.floor(x * inv + 1e-7) / inv
    end
    local function escapePattern(s) return (string.gsub(s, "[%(%)%.%%%+%-%*%?%[%]%^%$]", "%%%1")) end
    local function mouseOver(el, dx, dy)
        local inst = el.Instance or el
        local m = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
        m = Vector2.new(m.X + (dx or 0), m.Y + (dy or 0))
        local p, s = inst.AbsolutePosition, inst.AbsoluteSize
        return m.X >= p.X and m.X <= p.X + s.X and m.Y >= p.Y and m.Y <= p.Y + s.Y
    end
    local function anyPopupHovered(except)
        for el in pairs(popups) do
            if el ~= except and el.Instance and el.Instance.Parent and mouseOver(el) then return true end
        end
        return false
    end

    ---------------------------------------------------------------- tween / fade
    local function playTween(inst, info, goal)
        local rec = { Item = inst, Goal = goal }
        rec.Tween = TweenService:Create(inst, info or TweenInfo.new(lib.Tween.Time, lib.Tween.Style, lib.Tween.Direction), goal)
        rec.Info = info
        tweens[rec.Tween] = true
        rec.Tween:Play()
        return rec
    end
    local function fadeProps(a)
        if a:IsA("Frame") then return { "BackgroundTransparency" }
        elseif a:IsA("TextLabel") or a:IsA("TextButton") then return { "TextTransparency", "BackgroundTransparency" }
        elseif a:IsA("ImageLabel") or a:IsA("ImageButton") then return { "BackgroundTransparency", "ImageTransparency" }
        elseif a:IsA("ScrollingFrame") then return { "BackgroundTransparency", "ScrollBarImageTransparency" }
        elseif a:IsA("TextBox") then return { "TextTransparency", "BackgroundTransparency" }
        elseif a:IsA("UIStroke") then return { "Transparency" } end
        return nil
    end
    local function fadeItem(inst, prop, show, time)
        local orig = inst[prop]
        inst[prop] = show and 1 or orig
        local rec = playTween(inst, TweenInfo.new(time or lib.Tween.Time, lib.Tween.Style, lib.Tween.Direction), { [prop] = show and orig or 1 })
        rec.Tween.Completed:Once(function()
            if not show then
                task.wait()
                pcall(function() inst[prop] = orig end)
            end
        end)
        return rec
    end
    -- fades root + all descendants; returns last tween record (or nil)
    local function fadeTree(root, show, time)
        local list = root:GetDescendants()
        table.insert(list, root)
        local last
        for _, d in ipairs(list) do
            local props = fadeProps(d)
            if props then
                for _, p in ipairs(props) do last = fadeItem(d, p, show, time) end
            end
        end
        return last
    end

    ---------------------------------------------------------------- theme
    function lib:AddToTheme(el, props)
        local inst = el.Instance or el
        local item = { Item = inst, Properties = props }
        for k, v in pairs(props) do
            if type(v) == "string" then
                local tv = lib.Theme[v]
                if tv ~= nil then inst[k] = tv end
            else
                inst[k] = v()
            end
        end
        table.insert(lib.ThemeItems, item)
        lib.ThemeMap[inst] = item
    end
    function lib:ChangeItemTheme(el, props)
        local inst = el.Instance or el
        local item = lib.ThemeMap[inst]
        if not item then return end
        for k, v in pairs(props) do item.Properties[k] = v end
    end
    function lib:ChangeTheme(key, value)
        lib.Theme[key] = value
        for _, item in ipairs(lib.ThemeItems) do
            for k, v in pairs(item.Properties) do
                if type(v) == "string" and v == key then
                    if item.Item.Parent ~= nil or true then pcall(function() item.Item[k] = value end) end
                elseif type(v) == "function" then
                    pcall(function() item.Item[k] = v() end)
                end
            end
        end
    end

    ---------------------------------------------------------------- element wrapper
    local El = {}
    El.__index = El
    local function newEl(class, props)
        local e = setmetatable({ Instance = Instance.new(class), Class = class }, El)
        for k, v in pairs(props) do e.Instance[k] = v end
        return e
    end
    function El:AddToTheme(p) if self.Instance then lib:AddToTheme(self, p) end end
    function El:ChangeItemTheme(p) if self.Instance then lib:ChangeItemTheme(self, p) end end
    function El:Connect(ev, cb, name)
        if self.Instance and self.Instance[ev] then return lib:Connect(self.Instance[ev], cb, name) end
    end
    function El:Tween(info, goal)
        if self.Instance then return playTween(self.Instance, info, goal) end
    end
    function El:OnHover(cb) if self.Instance then return lib:Connect(self.Instance.MouseEnter, cb) end end
    function El:OnHoverLeave(cb) if self.Instance then return lib:Connect(self.Instance.MouseLeave, cb) end end
    function El:Clean()
        if self.Instance then self.Instance:Destroy() end
    end
    function El:Border(kind)
        local color = (kind == "Border" and lib.Theme.Border) or (kind == "Outline" and lib.Theme.Outline)
        local s = newEl("UIStroke", { Parent = self.Instance, Color = color, Thickness = 1, LineJoinMode = Enum.LineJoinMode.Miter })
        s:AddToTheme({ Color = kind })
        return s
    end
    -- NOTE (source quirk preserved): source looked up Theme["Text Stroke"] which does not exist,
    -- so stroke colour stays default black and is not theme-bound.
    function El:TextBorder()
        return newEl("UIStroke", { Parent = self.Instance, Thickness = 1, Transparency = 0.6, LineJoinMode = Enum.LineJoinMode.Miter })
    end
    function El:MakeDraggable()
        local inst = self.Instance
        inst.Active = true
        local dragging, startPos, startUDim, endConn = false, nil, nil, nil
        self:Connect("InputBegan", function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                startPos = input.Position
                startUDim = inst.Position
                if endConn then return end
                endConn = input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                        endConn:Disconnect()
                        endConn = nil
                    end
                end)
            end
        end)
        lib:Connect(UserInputService.InputChanged, function(input)
            if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) and dragging then
                local d = input.Position - startPos
                self:Tween(TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
                    { Position = UDim2.new(startUDim.X.Scale, startUDim.X.Offset + d.X, startUDim.Y.Scale, startUDim.Y.Offset + d.Y) })
            end
        end)
    end
    function El:MakeResizeable(minSize, maxSize)
        local inst = self.Instance
        local resizing, offset, endConn = false, UDim2.new(), nil
        local handle = newEl("ImageButton", { Parent = inst, Image = ASSET.Resize, AnchorPoint = Vector2.new(1, 1),
            BorderColor3 = Color3.fromRGB(0, 0, 0), Size = UDim2.new(0, 25, 0, 25), Position = UDim2.new(1, -4, 1, -4),
            BorderSizePixel = 0, BackgroundTransparency = 1, ZIndex = 5, AutoButtonColor = false, Visible = true })
        handle:AddToTheme({ ImageColor3 = "Accent" })
        handle:Connect("InputBegan", function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                resizing = true
                offset = inst.Size - UDim2.new(0, input.Position.X, 0, input.Position.Y)
                if endConn then return end
                endConn = input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        resizing = false
                        endConn:Disconnect()
                        endConn = nil
                    end
                end)
            end
        end)
        lib:Connect(UserInputService.InputChanged, function(input)
            if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) and resizing then
                local f = offset + UDim2.new(0, input.Position.X, 0, input.Position.Y)
                f = UDim2.new(0, math.clamp(f.X.Offset, minSize.X, maxSize.X), 0, math.clamp(f.Y.Offset, minSize.Y, maxSize.Y))
                playTween(inst, TweenInfo.new(0.17, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = f })
            end
        end)
    end
    function El:Tooltip(info)
        if not self.Instance or type(info) ~= "table" or type(info.Text) ~= "string" then return end
        local host = self.Instance
        local S = {}
        S.Tooltip = newEl("Frame", { Parent = lib.Holder.Instance, Size = UDim2.new(0, 0, 0, 25),
            Position = UDim2.new(0, host.AbsolutePosition.X, 0, host.AbsolutePosition.Y), BorderColor3 = Color3.fromRGB(12, 12, 12),
            BorderSizePixel = 2, AutomaticSize = Enum.AutomaticSize.XY, BackgroundTransparency = 1, BackgroundColor3 = Color3.fromRGB(14, 17, 15) })
        S.Tooltip:AddToTheme({ BackgroundColor3 = "Background", BorderColor3 = "Border" })
        S.UIStroke = newEl("UIStroke", { Parent = S.Tooltip.Instance, Color = Color3.fromRGB(0, 0, 0), Thickness = 1, Transparency = 1, LineJoinMode = Enum.LineJoinMode.Miter })
        S.UIStroke:AddToTheme({ Color = "Outline" })
        newEl("UIPadding", { Parent = S.Tooltip.Instance, PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 6), PaddingRight = UDim.new(0, 5), PaddingLeft = UDim.new(0, 5) })
        S.Title = newEl("TextLabel", { Parent = S.Tooltip.Instance, FontFace = lib.Font, TextColor3 = Color3.fromRGB(202, 243, 255),
            BorderColor3 = Color3.fromRGB(0, 0, 0), Text = info.Text, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
            TextTransparency = 1, BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.XY, TextSize = 9, BackgroundColor3 = Color3.fromRGB(255, 255, 255) })
        S.Title:AddToTheme({ TextColor3 = "Accent" })
        S.UIStroke2 = S.Title:TextBorder()
        S.UIStroke2.Instance.Transparency = 1
        S.Description = newEl("TextLabel", { Parent = S.Tooltip.Instance, FontFace = lib.Font, TextColor3 = Color3.fromRGB(235, 235, 235),
            BorderColor3 = Color3.fromRGB(0, 0, 0), Text = info.Description or "", Position = UDim2.new(0, 0, 0, 15), BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0, TextTransparency = 1, AutomaticSize = Enum.AutomaticSize.XY,
            TextSize = 9, BackgroundColor3 = Color3.fromRGB(255, 255, 255) })
        S.Description:AddToTheme({ TextColor3 = "Text" })
        S.UIStroke3 = S.Description:TextBorder()
        S.UIStroke3.Instance.Transparency = 1
        local follow
        lib:Connect(host.MouseEnter, function()
            local m = UserInputService:GetMouseLocation()
            S.Tooltip.Instance.Position = UDim2.new(0, m.X + 8, 0, m.Y - 32)
            S.Tooltip:Tween(nil, { BackgroundTransparency = flagAlpha("BackgroundTheme") })
            S.Title:Tween(nil, { TextTransparency = 0 })
            S.Description:Tween(nil, { TextTransparency = flagAlpha("TextTheme") })
            S.UIStroke:Tween(nil, { Transparency = flagAlpha("OutlineTheme") })
            S.UIStroke2:Tween(nil, { Transparency = 0 })
            S.UIStroke3:Tween(nil, { Transparency = 0 })
            if follow then follow:Disconnect() end
            follow = RunService.RenderStepped:Connect(function()
                local mm = UserInputService:GetMouseLocation()
                S.Tooltip:Tween(nil, { Position = UDim2.new(0, mm.X + 8, 0, mm.Y - 35) })
            end)
        end)
        lib:Connect(host.MouseLeave, function()
            S.Tooltip:Tween(nil, { BackgroundTransparency = 1 })
            S.Title:Tween(nil, { TextTransparency = 1 })
            S.Description:Tween(nil, { TextTransparency = 1 })
            S.UIStroke:Tween(nil, { Transparency = 1 })
            S.UIStroke2:Tween(nil, { Transparency = 1 })
            S.UIStroke3:Tween(nil, { Transparency = 1 })
            if follow then follow:Disconnect() follow = nil end
        end)
        lib:Connect(host.Destroying, function() if follow then follow:Disconnect() follow = nil end end)
    end

    ---------------------------------------------------------------- style helpers (exact source values)
    local WHITE = Color3.fromRGB(255, 255, 255)
    local function gradient(el)
        local g = newEl("UIGradient", { Parent = el.Instance, Rotation = -165, Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(208, 208, 208)) }) })
        g:AddToTheme({ Color = function()
            return ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(1, lib.Theme.Gradient) })
        end })
        return g
    end
    local function outlineStroke(el) -- Color(42,49,45) / Outline
        local s = newEl("UIStroke", { Parent = el.Instance, Color = Color3.fromRGB(42, 49, 45), LineJoinMode = Enum.LineJoinMode.Miter, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
        s:AddToTheme({ Transparency = "OutlineTransparency", Color = "Outline" })
        return s
    end
    local function borderStroke(el) -- Color(12,12,12) / Border
        local s = newEl("UIStroke", { Parent = el.Instance, Color = Color3.fromRGB(12, 12, 12), LineJoinMode = Enum.LineJoinMode.Miter, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
        s:AddToTheme({ Transparency = "BorderTransparency", Color = "Border" })
        return s
    end
    local function text(parent, str, props, noBorder)
        local p = { Parent = parent.Instance or parent, FontFace = lib.Font, TextColor3 = Color3.fromRGB(235, 235, 235),
            BorderColor3 = Color3.fromRGB(0, 0, 0), Text = str, BackgroundTransparency = 1, BorderSizePixel = 0, TextSize = 9,
            BackgroundColor3 = WHITE }
        for k, v in pairs(props or {}) do p[k] = v end
        local e = newEl("TextLabel", p)
        e:AddToTheme({ TextColor3 = "Text" })
        if not noBorder then e:TextBorder() end
        return e
    end
    local function hoverElement(host, target)
        host:OnHover(function()
            target:ChangeItemTheme({ BackgroundColor3 = "HoveredElement", BorderColor3 = "Border" })
            target:Tween(nil, { BackgroundColor3 = lib.Theme.HoveredElement })
        end)
        host:OnHoverLeave(function()
            target:ChangeItemTheme({ BackgroundColor3 = "Element", BorderColor3 = "Border" })
            target:Tween(nil, { BackgroundColor3 = lib.Theme.Element })
        end)
    end
    local function elementFrame(class, props)
        local p = { BorderColor3 = Color3.fromRGB(12, 12, 12), BorderSizePixel = 2, BackgroundColor3 = Color3.fromRGB(30, 36, 31) }
        for k, v in pairs(props) do p[k] = v end
        local e = newEl(class, p)
        e:AddToTheme({ BackgroundTransparency = "ElementTransparency", BackgroundColor3 = "Element", BorderColor3 = "Border" })
        gradient(e)
        outlineStroke(e)
        return e
    end
    local function registerSearch(page, element, name)
        local list = lib.SearchItems[page]
        if list then table.insert(list, { Element = element, Name = name }) end
    end
    local function yieldElement() if lib.YieldPerElement then task.wait() end end

    ---------------------------------------------------------------- parent / holders
    local function resolveParent()
        if type(options.ParentResolver) == "function" then return options.ParentResolver() end
        assert(player, "CysenseUI must be created from a client context (LocalPlayer missing)")
        return player:WaitForChild("PlayerGui")
    end
    local assetCache = {}
    local function asset(name)
        if assetCache[name] ~= nil then return assetCache[name] or nil end
        local v
        if type(options.AssetResolver) == "function" then
            local ok, r = pcall(options.AssetResolver, name)
            if ok then v = r end
        elseif type(options.Assets) == "table" then v = options.Assets[name] end
        assetCache[name] = v or false
        return v
    end
    local guiParent = resolveParent()
    lib.Holder = newEl("ScreenGui", { Parent = guiParent, Name = "CysenseUI", ZIndexBehavior = Enum.ZIndexBehavior.Global, DisplayOrder = 2, ResetOnSpawn = false })
    lib.UnusedHolder = newEl("ScreenGui", { Parent = guiParent, Name = "CysenseUI_Unused", ZIndexBehavior = Enum.ZIndexBehavior.Global, Enabled = false, ResetOnSpawn = false })
    lib.NotifHolder = newEl("Frame", { Parent = lib.Holder.Instance, BackgroundTransparency = 1, Size = UDim2.new(0, 0, 1, 0),
        BorderColor3 = Color3.fromRGB(0, 0, 0), BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = WHITE })
    newEl("UIListLayout", { Parent = lib.NotifHolder.Instance, VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder })
    newEl("UIPadding", { Parent = lib.NotifHolder.Instance, PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingLeft = UDim.new(0, 12) })

    -- shared floating-popup open/close (used by dropdown, colorpicker, keybind, settings)
    local function popupToggle(state, holder, open, onDone)
        -- state = {Busy=bool}; holder = El
        local last = fadeTree(holder.Instance, open, lib.FadeSpeed)
        if last then
            last.Tween.Completed:Once(function()
                if lib.Destroyed then return end
                state.Busy = false
                if onDone then onDone() end
            end)
        else
            state.Busy = false
            if onDone then onDone() end
        end
    end

    ---------------------------------------------------------------- components (Q)
    local Q = {}

    local function columnScrolls(parent, count, store)
        for i = 1, count do
            local s = newEl("ScrollingFrame", { Parent = parent.Instance, ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0), Active = true,
                AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 0, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0),
                BackgroundColor3 = WHITE, BorderColor3 = Color3.fromRGB(0, 0, 0), BorderSizePixel = 0, CanvasSize = UDim2.new(0, 0, 0, 0) })
            newEl("UIPadding", { Parent = s.Instance, PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2), PaddingRight = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2) })
            newEl("UIListLayout", { Parent = s.Instance, Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder })
            store[i] = s
        end
    end
    local GLOW = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.193, 0.8687499761581421),
        NumberSequenceKeypoint.new(0.504, 0.96875), NumberSequenceKeypoint.new(1, 1) })

    function Q.WindowPage(a)
        local n = { Active = false, SubPages = {}, Items = {}, Window = a.Window, ColumnsData = {} }
        local U = {}
        U.Inactive = newEl("TextButton", { Parent = a.Parent.Instance, FontFace = lib.Font, TextColor3 = Color3.fromRGB(0, 0, 0),
            BorderColor3 = Color3.fromRGB(12, 12, 12), Text = "", AutoButtonColor = false, BackgroundTransparency = 0.6000000238418579,
            Size = UDim2.new(1, 0, 0, 25), BorderSizePixel = 2, TextSize = 14, BackgroundColor3 = Color3.fromRGB(25, 30, 26) })
        U.Inactive:AddToTheme({ BackgroundTransparency = "PageBackgroundTransparency", BackgroundColor3 = "PageBackground", BorderColor3 = "Border" })
        U.ButtonBorder = newEl("UIStroke", { Parent = U.Inactive.Instance, Color = Color3.fromRGB(61, 60, 65), Transparency = 0.6,
            LineJoinMode = Enum.LineJoinMode.Miter, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
        U.ButtonBorder:AddToTheme({ Transparency = "OutlineTransparency", Color = "Outline" })
        U.Liner = newEl("Frame", { Parent = U.Inactive.Instance, BackgroundTransparency = 1, BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(0, 1, 1, 0), BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(25, 30, 26) })
        U.Liner:AddToTheme({ BackgroundColor3 = "Accent" })
        U.Text = text(U.Inactive, a.Name, { AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(0, 0, 0, 15),
            Position = UDim2.new(0, 8, 0.5, 0), AutomaticSize = Enum.AutomaticSize.X })
        U.Glow = newEl("Frame", { Parent = U.Inactive.Instance, BackgroundTransparency = 1, BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(0, 20, 1, 0), BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(25, 30, 26) })
        U.Glow:AddToTheme({ BackgroundColor3 = "Accent" })
        U.GlowGradient = newEl("UIGradient", { Parent = U.Glow.Instance, Transparency = GLOW })
        U.Page = newEl("Frame", { Parent = a.ContentHolder.Instance, BackgroundTransparency = 1, Visible = false,
            BorderColor3 = Color3.fromRGB(0, 0, 0), Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = WHITE })
        if a.SubPages then
            U.SubPages = newEl("Frame", { Parent = U.Page.Instance, Size = UDim2.new(0, 0, 0, 35), BorderColor3 = Color3.fromRGB(42, 49, 45),
                BorderSizePixel = 2, AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.fromRGB(20, 24, 21) })
            U.SubPages:AddToTheme({ BackgroundTransparency = "PageBackgroundTransparency", BackgroundColor3 = "PageBackground", BorderColor3 = "Outline" })
            U.SubPages:Border("Border")
            newEl("UIPadding", { Parent = U.SubPages.Instance, PaddingRight = UDim.new(0, 7), PaddingLeft = UDim.new(0, 7) })
            newEl("UIListLayout", { Parent = U.SubPages.Instance, VerticalAlignment = Enum.VerticalAlignment.Center,
                FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder })
            U.Columns = newEl("Frame", { Parent = U.Page.Instance, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 51),
                BorderColor3 = Color3.fromRGB(42, 49, 45), Size = UDim2.new(1, 0, 1, -51), BorderSizePixel = 0, BackgroundColor3 = WHITE })
        else
            newEl("UIListLayout", { Parent = U.Page.Instance, FillDirection = Enum.FillDirection.Horizontal, HorizontalFlex = Enum.UIFlexAlignment.Fill,
                Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder })
            columnScrolls(U.Page, a.Columns, n.ColumnsData)
        end
        n.Items = U

        local busy = false
        function n:Turn(on)
            if busy then return end
            n.Active = on
            busy = true
            U.Page.Instance.Visible = on
            U.Page.Instance.Parent = on and a.ContentHolder.Instance or lib.UnusedHolder.Instance
            if on then
                U.Inactive:Tween(nil, { BackgroundTransparency = flagAlpha("PageBackgroundTheme") })
                U.ButtonBorder:Tween(nil, { Transparency = 0 })
                U.Glow:Tween(nil, { BackgroundTransparency = 0 })
                U.Liner:Tween(nil, { BackgroundTransparency = 0 })
                U.Text:Tween(nil, { Position = UDim2.new(0, 13, 0.5, 0) })
            else
                U.Inactive:Tween(nil, { BackgroundTransparency = math.clamp(flagAlpha("PageBackgroundTheme") + 0.6, 0, 1) })
                U.ButtonBorder:Tween(nil, { Transparency = 0.6 })
                U.Glow:Tween(nil, { BackgroundTransparency = 1 })
                U.Liner:Tween(nil, { BackgroundTransparency = 1 })
                U.Text:Tween(nil, { Position = UDim2.new(0, 8, 0.5, 0) })
            end
            local rec = fadeItem(U.Page.Instance, "BackgroundTransparency", on, a.Window.FadeTime)
            rec.Tween.Completed:Once(function() busy = false end)
        end
        U.Inactive:Connect("MouseButton1Down", function()
            for _, p in ipairs(a.Window.Pages) do
                if p == n and n.Active then return end
                p:Turn(p == n)
            end
        end)
        U.Inactive:OnHover(function()
            U.Inactive:ChangeItemTheme({ BackgroundColor3 = "HoveredElement", BorderColor3 = "Border" })
            U.Inactive:Tween(nil, { BackgroundColor3 = lib.Theme.HoveredElement })
        end)
        U.Inactive:OnHoverLeave(function()
            U.Inactive:ChangeItemTheme({ BackgroundColor3 = "PageBackground", BorderColor3 = "Border" })
            U.Inactive:Tween(nil, { BackgroundColor3 = lib.Theme.PageBackground })
        end)
        if #a.Window.Pages == 0 then n:Turn(true) end
        table.insert(a.Window.Pages, n)
        return n, U
    end

    function Q.WindowSubPage(a)
        local n = { Active = false, ColumnsData = {} }
        local U = {}
        U.Inactive = newEl("TextButton", { Parent = a.Page.Items.SubPages.Instance, FontFace = lib.Font, TextColor3 = Color3.fromRGB(0, 0, 0),
            BorderColor3 = Color3.fromRGB(12, 12, 12), Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(0, 0, 0, 20),
            BorderSizePixel = 2, AutomaticSize = Enum.AutomaticSize.X, TextSize = 14, BackgroundColor3 = Color3.fromRGB(25, 30, 26) })
        U.Inactive:AddToTheme({ BackgroundTransparency = "PageBackgroundTransparency", BackgroundColor3 = "PageBackground", BorderColor3 = "Border" })
        U.ButtonBorder = newEl("UIStroke", { Parent = U.Inactive.Instance, Color = Color3.fromRGB(61, 60, 65), Transparency = 1,
            LineJoinMode = Enum.LineJoinMode.Miter, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
        U.ButtonBorder:AddToTheme({ Transparency = "OutlineTransparency", Color = "Outline" })
        U.Text = text(U.Inactive, a.Name, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 0, 0, 15),
            Position = UDim2.new(0.5, -5, 0.5, 0), AutomaticSize = Enum.AutomaticSize.X })
        newEl("UIPadding", { Parent = U.Text.Instance, PaddingRight = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8) })
        newEl("UIPadding", { Parent = U.Inactive.Instance, PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 12) })
        U.Glow = newEl("Frame", { Parent = U.Inactive.Instance, BackgroundTransparency = 1, Position = UDim2.new(0, -18, 0, -2),
            BorderColor3 = Color3.fromRGB(0, 0, 0), Size = UDim2.new(0, 20, 1, 2), BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(202, 243, 255) })
        U.Glow:AddToTheme({ BackgroundColor3 = "Accent" })
        newEl("UIGradient", { Parent = U.Glow.Instance, Transparency = GLOW })
        U.Liner = newEl("Frame", { Parent = U.Inactive.Instance, BackgroundTransparency = 1, Position = UDim2.new(0, -18, 0, -2),
            BorderColor3 = Color3.fromRGB(0, 0, 0), Size = UDim2.new(0, 1, 1, 2), BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(202, 243, 255) })
        U.Liner:AddToTheme({ BackgroundColor3 = "Accent" })
        U.Page = newEl("Frame", { Parent = a.Page.Items.Columns.Instance, BackgroundTransparency = 1, Position = UDim2.new(0, -2, 0, -2),
            BorderColor3 = Color3.fromRGB(0, 0, 0), Size = UDim2.new(1, 2, 1, 0), BorderSizePixel = 0, Visible = false, BackgroundColor3 = WHITE })
        newEl("UIListLayout", { Parent = U.Page.Instance, FillDirection = Enum.FillDirection.Horizontal, HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder })
        columnScrolls(U.Page, a.Columns, n.ColumnsData)

        local busy = false
        lib.SearchItems[n] = {}
        function n:Turn(on)
            if busy then return end
            n.Active = on
            busy = true
            U.Page.Instance.Visible = on
            U.Page.Instance.Parent = on and a.Page.Items.Columns.Instance or lib.UnusedHolder.Instance
            if on then
                U.Inactive:Tween(nil, { BackgroundTransparency = flagAlpha("PageBackgroundTheme") })
                U.ButtonBorder:Tween(nil, { Transparency = 0 })
                U.Liner:Tween(nil, { BackgroundTransparency = 0 })
                U.Glow:Tween(nil, { BackgroundTransparency = 0 })
                U.Text:Tween(nil, { Position = UDim2.new(0.5, 0, 0.5, 0) })
                lib.CurrentPage = n
            else
                U.Inactive:Tween(nil, { BackgroundTransparency = 1 })
                U.ButtonBorder:Tween(nil, { Transparency = 1 })
                U.Liner:Tween(nil, { BackgroundTransparency = 1 })
                U.Glow:Tween(nil, { BackgroundTransparency = 1 })
                U.Text:Tween(nil, { Position = UDim2.new(0.5, -5, 0.5, 0) })
            end
            local last = fadeTree(U.Page.Instance, on, a.Window.FadeTime)
            if last then last.Tween.Completed:Once(function() busy = false end) else busy = false end
        end
        U.Inactive:Connect("MouseButton1Down", function()
            for _, sp in ipairs(a.Page.SubPages) do sp:Turn(sp == n) end
        end)
        if #a.Page.SubPages == 0 then n:Turn(true) end
        table.insert(a.Page.SubPages, n)
        return n
    end

    ---- Toggle
    function Q.Toggle(a)
        local n = { Value = false, Flag = a.Flag }
        local U = {}
        U.Toggle = newEl("TextButton", { Parent = a.Parent.Instance, FontFace = lib.Font, TextColor3 = Color3.fromRGB(0, 0, 0),
            BorderColor3 = Color3.fromRGB(0, 0, 0), Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 12),
            BorderSizePixel = 0, TextSize = 14, BackgroundColor3 = WHITE })
        U.Indicator = newEl("Frame", { Parent = U.Toggle.Instance, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
            BorderColor3 = Color3.fromRGB(12, 12, 12), Size = UDim2.new(0, 12, 0, 12), BorderSizePixel = 2, BackgroundColor3 = Color3.fromRGB(30, 36, 31) })
        U.Indicator:AddToTheme({ BackgroundTransparency = "ElementTransparency", BackgroundColor3 = "Element", BorderColor3 = "Border" })
        outlineStroke(U.Indicator)
        gradient(U.Indicator)
        U.Check = newEl("ImageLabel", { Parent = U.Indicator.Instance, ImageColor3 = Color3.fromRGB(0, 0, 0), ScaleType = Enum.ScaleType.Fit,
            ImageTransparency = 1, BorderColor3 = Color3.fromRGB(0, 0, 0), AnchorPoint = Vector2.new(0.5, 0.5), Image = ASSET.Check,
            BackgroundTransparency = 1, Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(1, 2, 1, 2), BorderSizePixel = 0, BackgroundColor3 = WHITE })
        U.Text = text(U.Toggle, a.Name, { Size = UDim2.new(0, 0, 0, 15), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 22, 0.5, 0),
            TextXAlignment = Enum.TextXAlignment.Left, AutomaticSize = Enum.AutomaticSize.X })
        U.SubElements = newEl("Frame", { Parent = U.Toggle.Instance, BorderColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 1,
            Position = UDim2.new(0, U.Text.Instance.TextBounds.X + 30, 0, 0), Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0,
            AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = WHITE })
        newEl("UIListLayout", { Parent = U.SubElements.Instance, VerticalAlignment = Enum.VerticalAlignment.Center,
            FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
        U.Text.Instance:GetPropertyChangedSignal("TextBounds"):Once(function()
            U.SubElements.Instance.Position = UDim2.new(0, U.Text.Instance.TextBounds.X + 30, 0, 0)
        end)
        if a.Tooltip then
            U.TooltipThing = text(U.SubElements, "(?)", { Size = UDim2.new(0, 0, 0, 15), AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 22, 0.5, 0), TextTransparency = 0.4, TextXAlignment = Enum.TextXAlignment.Left, AutomaticSize = Enum.AutomaticSize.X })
            U.TooltipThing:Tooltip({ Text = a.Tooltip.Name, Description = a.Tooltip.Description })
        end

        function n:Get() return n.Value end
        function n:SetText(s) U.Text.Instance.Text = tostring(s) end
        function n:Set(v, fire)
            n.Value = v
            lib.Flags[n.Flag] = v
            task.spawn(function()
                if lib.Destroyed then return end
                if n.Value then
                    U.Indicator:ChangeItemTheme({ BackgroundColor3 = "Accent", BorderColor3 = "Border" })
                    U.Indicator:Tween(nil, { BackgroundColor3 = lib.Theme.Accent })
                    task.wait(0.05)
                    if lib.Destroyed then return end
                    U.Check:Tween(TweenInfo.new(lib.Tween.Time, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { ImageTransparency = 0, Size = UDim2.new(1, 2, 1, 2) })
                else
                    U.Indicator:ChangeItemTheme({ BackgroundColor3 = "Element", BorderColor3 = "Border" })
                    U.Indicator:Tween(nil, { BackgroundColor3 = lib.Theme.Element })
                    task.wait(0.05)
                    if lib.Destroyed then return end
                    U.Check:Tween(TweenInfo.new(lib.Tween.Time, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { ImageTransparency = 1, Size = UDim2.new(0, 0, 0, 0) })
                end
            end)
            if a.Callback and fire ~= false then lib:SafeCall(a.Callback, n.Value) end
        end
        function n:SetVisibility(v) U.Toggle.Instance.Visible = v end

        registerSearch(a.Page, U.Toggle, a.Name)
        U.Toggle:Connect("MouseButton1Down", function() n:Set(not n.Value) end)
        U.Toggle:OnHover(function()
            if n.Value then return end
            U.Indicator:ChangeItemTheme({ BackgroundColor3 = "HoveredElement", BorderColor3 = "Border" })
            U.Indicator:Tween(nil, { BackgroundColor3 = lib.Theme.HoveredElement })
        end)
        U.Toggle:OnHoverLeave(function()
            if n.Value then return end
            U.Indicator:ChangeItemTheme({ BackgroundColor3 = "Element", BorderColor3 = "Border" })
            U.Indicator:Tween(nil, { BackgroundColor3 = lib.Theme.Element })
        end)
        if a.Default ~= nil then n:Set(a.Default) end
        lib.SetFlags[n.Flag] = function(v) n:Set(v) end
        lib.UserInterface[a.Flag] = n
        return n, U
    end

    ---- Button (row of buttons)
    function Q.Button(a)
        local n, U = {}, {}
        U.Button = newEl("Frame", { Parent = a.Parent.Instance, BackgroundTransparency = 1, BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, 0, 0, 0), BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = WHITE })
        newEl("UIListLayout", { Parent = U.Button.Instance, FillDirection = Enum.FillDirection.Horizontal, HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
        function n:Add(label, callback)
            local f, G = {}, {}
            G.NewButton = elementFrame("TextButton", { Parent = U.Button.Instance, FontFace = lib.Font, TextColor3 = Color3.fromRGB(0, 0, 0),
                Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 20), TextSize = 14 })
            G.Text = text(G.NewButton, label, { Size = UDim2.new(1, 0, 1, 0) })
            function f:Press()
                G.NewButton:ChangeItemTheme({ BackgroundColor3 = "Accent", BorderColor3 = "Border" })
                G.NewButton:Tween(nil, { BackgroundColor3 = lib.Theme.Accent })
                lib:SafeCall(callback)
                task.wait(0.1)
                if lib.Destroyed then return end
                G.NewButton:ChangeItemTheme({ BackgroundColor3 = "Element", BorderColor3 = "Border" })
                G.NewButton:Tween(nil, { BackgroundColor3 = lib.Theme.Element })
            end
            function f:SetVisibility(v) G.NewButton.Instance.Visible = v end
            registerSearch(a.Page, G.NewButton, label)
            hoverElement(G.NewButton, G.NewButton)
            G.NewButton:Connect("MouseButton1Down", function() f:Press() end)
            return f
        end
        function n:SetVisibility(v) U.Button.Instance.Visible = v end
        return n, U
    end

    ---- Slider
    function Q.Slider(a)
        local suffix = a.Suffix or ""
        local range = a.Max - a.Min
        local function frac(v) if range == 0 then return 0 end return (v - a.Min) / range end
        local n = { Value = a.Multi and { a.Min or 0, a.Max or 0 } or 0, Flag = a.Flag, Sliding = false, SlidingHandle = nil }
        local U = {}
        U.Slider = newEl("Frame", { Parent = a.Parent.Instance, BackgroundTransparency = 1, BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, 0, 0, 28), BorderSizePixel = 0, BackgroundColor3 = WHITE })
        U.Text = text(U.Slider, a.Name, { Size = UDim2.new(0, 0, 0, 15), AutomaticSize = Enum.AutomaticSize.X })
        U.RealSlider = newEl("TextButton", { Parent = U.Slider.Instance, AutoButtonColor = false, Text = "", AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 0, 1, 0), BorderColor3 = Color3.fromRGB(12, 12, 12), Size = UDim2.new(1, 0, 0, 10), BorderSizePixel = 2,
            BackgroundColor3 = Color3.fromRGB(30, 36, 31) })
        U.RealSlider:AddToTheme({ BackgroundTransparency = "ElementTransparency", BackgroundColor3 = "Element", BorderColor3 = "Border" })
        gradient(U.RealSlider)
        outlineStroke(U.RealSlider)
        U.Accent = newEl("Frame", { Parent = U.RealSlider.Instance, BorderColor3 = Color3.fromRGB(0, 0, 0), Size = UDim2.new(a.Multi and 0 or 0.5, 0, 1, 0),
            Position = UDim2.new(0, 0, 0, 0), BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(202, 243, 255), ZIndex = 1 })
        U.Accent:AddToTheme({ BackgroundColor3 = "Accent" })
        gradient(U.Accent)
        local function dragger(name, parent, size, pos, anchor, z)
            U[name] = newEl("Frame", { Parent = parent.Instance, AnchorPoint = anchor, Position = pos, BorderColor3 = Color3.fromRGB(42, 49, 45),
                Size = size, BorderSizePixel = 2, BackgroundColor3 = Color3.fromRGB(14, 17, 15), ZIndex = z })
            U[name]:AddToTheme({ BackgroundTransparency = "BackgroundTransparency", BackgroundColor3 = "Background", BorderColor3 = "Outline" })
            borderStroke(U[name])
        end
        if not a.Multi then
            dragger("Dragger", U.Accent, UDim2.new(0, 3, 1, 3), UDim2.new(1, 0, 0.5, 0), Vector2.new(1, 0.5), 1)
        else
            dragger("MinDragger", U.RealSlider, UDim2.new(0, 4, 1, 4), UDim2.new(0.25, 0, 0.5, 0), Vector2.new(0.5, 0.5), 10)
            dragger("MaxDragger", U.RealSlider, UDim2.new(0, 4, 1, 4), UDim2.new(0.75, 0, 0.5, 0), Vector2.new(0.5, 0.5), 10)
        end
        U.Value = text(U.Slider, a.Multi and string.format("0%s - 0%s", suffix, suffix) or "50%", { AnchorPoint = Vector2.new(1, 0),
            Size = UDim2.new(0, 0, 0, 15), Position = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.X })

        local quart = function() return TweenInfo.new(lib.Tween.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out) end
        function n:Get() return n.Value end
        function n:SetVisibility(v) U.Slider.Instance.Visible = v end
        function n:Set(v, fire)
            if a.Multi then
                if type(v) ~= "table" then v = { v, v } end
                local lo = round(math.clamp(v[1] or a.Min, a.Min, a.Max), a.Decimals)
                local hi = round(math.clamp(v[2] or a.Max, a.Min, a.Max), a.Decimals)
                if lo > hi then lo, hi = hi, lo end
                n.Value = { lo, hi }
                lib.Flags[n.Flag] = n.Value
                local H, O = frac(lo), frac(hi)
                U.Accent:Tween(quart(), { Position = UDim2.new(H, 0, 0, 0), Size = UDim2.new(O - H, 0, 1, 0) })
                U.MinDragger:Tween(quart(), { Position = UDim2.new(H, 0, 0.5, 0) })
                U.MaxDragger:Tween(quart(), { Position = UDim2.new(O, 0, 0.5, 0) })
                U.Value.Instance.Text = string.format("%s%s - %s%s", tostring(lo), suffix, tostring(hi), suffix)
            else
                if type(v) == "table" then v = v[1] or a.Min end
                n.Value = round(math.clamp(v, a.Min, a.Max), a.Decimals)
                lib.Flags[n.Flag] = n.Value
                U.Accent:Tween(quart(), { Size = UDim2.new(frac(n.Value), 0, 1, 0) })
                U.Value.Instance.Text = string.format("%s%s", tostring(n.Value), suffix)
            end
            if a.Callback and fire ~= false then lib:SafeCall(a.Callback, n.Value) end
        end

        local track = U.RealSlider.Instance
        local function pos(input) return math.clamp((input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), -1, 2) end
        local endConn
        U.RealSlider:Connect("InputBegan", function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                local f = pos(input)
                local val = (range * f) + a.Min
                if a.Multi then
                    local G, H = frac(n.Value[1]), frac(n.Value[2])
                    n.SlidingHandle = (math.abs(f - G) < math.abs(f - H)) and "Min" or "Max"
                    n.Sliding = true
                    if n.SlidingHandle == "Min" then n:Set({ val, n.Value[2] }) else n:Set({ n.Value[1], val }) end
                else
                    n.Sliding = true
                    n:Set(val)
                end
                if endConn then return end
                endConn = input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        n.Sliding = false
                        n.SlidingHandle = nil
                        endConn:Disconnect()
                        endConn = nil
                    end
                end)
            end
        end)
        lib:Connect(UserInputService.InputChanged, function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                if n.Sliding then
                    local val = (range * pos(input)) + a.Min
                    if a.Multi then
                        if n.SlidingHandle == "Min" then n:Set({ val, n.Value[2] }) elseif n.SlidingHandle == "Max" then n:Set({ n.Value[1], val }) end
                    else
                        n:Set(val)
                    end
                end
            end
        end)
        U.Slider:OnHover(function()
            U.RealSlider:ChangeItemTheme({ BackgroundColor3 = "HoveredElement", BorderColor3 = "Border" })
            U.RealSlider:Tween(nil, { BackgroundColor3 = lib.Theme.HoveredElement })
        end)
        U.Slider:OnHoverLeave(function()
            U.RealSlider:ChangeItemTheme({ BackgroundColor3 = "Element", BorderColor3 = "Border" })
            U.RealSlider:Tween(nil, { BackgroundColor3 = lib.Theme.Element })
        end)
        if a.Default ~= nil then
            n:Set(a.Default)
        elseif a.Multi then
            local mid, q = (a.Max + a.Min) / 2, (a.Max - a.Min) / 4
            n:Set({ mid - q, mid + q })
        end
        lib.SetFlags[n.Flag] = function(v) n:Set(v) end
        lib.UserInterface[a.Flag] = n
        return n, U
    end

    ---- Label
    function Q.Label(a)
        local o, n = {}, {}
        n.Label = newEl("Frame", { Parent = a.Parent.Instance, BackgroundTransparency = 1, BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, 0, 0, 20), BorderSizePixel = 0, BackgroundColor3 = WHITE })
        n.Text = text(n.Label, a.Name, { Size = UDim2.new(0, 0, 0, 15), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
            TextXAlignment = Enum.TextXAlignment.Left, AutomaticSize = Enum.AutomaticSize.X })
        n.SubElements = newEl("Frame", { Parent = n.Label.Instance, BorderColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 1,
            Position = UDim2.new(0, n.Text.Instance.TextBounds.X + 8, 0, 0), Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0,
            AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = WHITE })
        newEl("UIListLayout", { Parent = n.SubElements.Instance, VerticalAlignment = Enum.VerticalAlignment.Center,
            FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
        n.Text.Instance:GetPropertyChangedSignal("TextBounds"):Once(function()
            n.SubElements.Instance.Position = UDim2.new(0, n.Text.Instance.TextBounds.X + 8, 0, 0)
        end)
        function o:SetText(s) n.Text.Instance.Text = tostring(s) end
        function o:SetVisibility(v) n.Label.Instance.Visible = v end
        return o, n
    end

    ---- Dropdown
    function Q.Dropdown(a)
        local o = { Flag = a.Flag, Value = {}, Options = {}, IsOpen = false }
        local n = {}
        n.Dropdown = newEl("Frame", { Parent = a.Parent.Instance, BackgroundTransparency = 1, BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, 0, 0, 40), BorderSizePixel = 0, BackgroundColor3 = WHITE })
        n.Text = text(n.Dropdown, a.Name, { Size = UDim2.new(0, 0, 0, 15), AutomaticSize = Enum.AutomaticSize.X })
        n.RealDropdown = elementFrame("TextButton", { Parent = n.Dropdown.Instance, AutoButtonColor = false, Text = "", AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 20) })
        n.Value = text(n.RealDropdown, "--", { AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(1, -25, 0, 15),
            TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.new(0, 8, 0.5, 0) })
        n.Icon = newEl("ImageLabel", { Parent = n.RealDropdown.Instance, ImageColor3 = Color3.fromRGB(202, 243, 255), ScaleType = Enum.ScaleType.Fit,
            BorderColor3 = Color3.fromRGB(0, 0, 0), AnchorPoint = Vector2.new(1, 0.5), Image = ASSET.DropdownIcon, BackgroundTransparency = 1,
            Position = UDim2.new(1, -2, 0.5, 0), Size = UDim2.new(0, 20, 0, 20), BorderSizePixel = 0, BackgroundColor3 = WHITE })
        n.Icon:AddToTheme({ ImageColor3 = "Accent" })
        n.OptionHolder = newEl("Frame", { Parent = lib.UnusedHolder.Instance, Visible = false, BorderColor3 = Color3.fromRGB(12, 12, 12), BorderSizePixel = 2,
            Position = UDim2.new(0, 0, 1, 8), Size = UDim2.new(1, 0, 0, 25), ZIndex = 5, AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Color3.fromRGB(20, 24, 21), Transparency = 0 })
        n.OptionHolder:AddToTheme({ BackgroundTransparency = "InlineTransparency", BackgroundColor3 = "Inline", BorderColor3 = "Border" })
        outlineStroke(n.OptionHolder)
        newEl("UIPadding", { Parent = n.OptionHolder.Instance, PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5), PaddingRight = UDim.new(0, 5), PaddingLeft = UDim.new(0, 8) })
        newEl("UIListLayout", { Parent = n.OptionHolder.Instance, Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder })

        function o:Get() return o.Value end
        local state, follow = { Busy = false }, nil
        function o:SetOpen(open)
            if state.Busy then return end
            o.IsOpen = open
            state.Busy = true
            if open then
                n.OptionHolder.Instance.Visible = true
                n.OptionHolder.Instance.Parent = lib.Holder.Instance
                n.Icon:Tween(nil, { Rotation = -90 })
                popups[n.OptionHolder] = true
                if follow then follow:Disconnect() end
                follow = RunService.RenderStepped:Connect(function()
                    local r = n.RealDropdown.Instance
                    n.OptionHolder.Instance.Position = UDim2.new(0, r.AbsolutePosition.X, 0, r.AbsolutePosition.Y + r.AbsoluteSize.Y + 5)
                    n.OptionHolder.Instance.Size = UDim2.new(0, r.AbsoluteSize.X, 0, 0)
                end)
            else
                popups[n.OptionHolder] = nil
                n.Icon:Tween(nil, { Rotation = 0 })
            end
            popupToggle(state, n.OptionHolder, open, function()
                n.OptionHolder.Instance.Visible = o.IsOpen
                if not o.IsOpen and follow then follow:Disconnect() follow = nil end
                task.wait(0.2)
                if lib.Destroyed then return end
                n.OptionHolder.Instance.Parent = (not o.IsOpen) and lib.UnusedHolder.Instance or lib.Holder.Instance
            end)
        end
        function o:SetVisibility(v) n.Dropdown.Instance.Visible = v end
        local function refreshText()
            if a.Multi then
                n.Value.Instance.Text = #o.Value > 0 and table.concat(o.Value, ", ") or "--"
            else
                n.Value.Instance.Text = o.Value or "--"
            end
        end
        function o:Set(v, fire)
            if a.Multi then
                if type(v) ~= "table" then return end
                o.Value = {}
                lib.Flags[o.Flag] = o.Value
                for _, opt_ in pairs(o.Options) do opt_.Selected = false opt_:Toggle("Inactive") end
                for _, name in ipairs(v) do
                    local f = o.Options[name]
                    if f then
                        table.insert(o.Value, name)
                        f.Selected = true
                        f:Toggle("Active")
                    end
                end
                refreshText()
            else
                if not o.Options[v] then return end
                o.Value = v
                lib.Flags[o.Flag] = v
                for _, opt_ in pairs(o.Options) do
                    local sel = opt_ == o.Options[v]
                    opt_.Selected = sel
                    opt_:Toggle(sel and "Active" or "Inactive")
                end
                refreshText()
            end
            if a.Callback and fire ~= false then lib:SafeCall(a.Callback, o.Value) end
        end
        function o:Add(name)
            local B = newEl("TextButton", { Parent = n.OptionHolder.Instance, FontFace = lib.Font, TextColor3 = Color3.fromRGB(235, 235, 235),
                BorderColor3 = Color3.fromRGB(0, 0, 0), Text = name, AutoButtonColor = false, BorderSizePixel = 0, BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 15), ZIndex = 5, TextSize = 9, BackgroundColor3 = WHITE })
            B:AddToTheme({ TextColor3 = "Text" })
            local T = { Button = B, Name = name, Selected = false }
            function T:Toggle(s)
                if s == "Active" then
                    T.Button:ChangeItemTheme({ TextColor3 = "Accent" })
                    T.Button:Tween(nil, { TextColor3 = lib.Theme.Accent })
                else
                    T.Button:ChangeItemTheme({ TextColor3 = "Text" })
                    T.Button:Tween(nil, { TextColor3 = lib.Theme.Text })
                end
            end
            function T:Set()
                T.Selected = not T.Selected
                if a.Multi then
                    local idx = table.find(o.Value, T.Name)
                    if idx then table.remove(o.Value, idx) else table.insert(o.Value, T.Name) end
                    T:Toggle(idx and "Inactive" or "Active")
                    lib.Flags[o.Flag] = o.Value
                    refreshText()
                else
                    if T.Selected then
                        o.Value = T.Name
                        lib.Flags[o.Flag] = T.Name
                        T:Toggle("Active")
                        for _, other in pairs(o.Options) do
                            if other ~= T then other.Selected = false other:Toggle("Inactive") end
                        end
                        n.Value.Instance.Text = T.Name
                    else
                        o.Value = nil
                        lib.Flags[o.Flag] = nil
                        T:Toggle("Inactive")
                        n.Value.Instance.Text = "--"
                    end
                end
                if a.Callback then lib:SafeCall(a.Callback, o.Value) end
            end
            T.Button:Connect("MouseButton1Down", function() T:Set() end)
            o.Options[T.Name] = T
            return T
        end
        function o:Remove(name)
            if not o.Options[name] then return end
            o.Options[name].Button:Clean()
            o.Options[name] = nil
        end
        function o:Refresh(list)
            for _, T in pairs(table.clone(o.Options)) do o:Remove(T.Name) end
            for _, name in ipairs(list) do o:Add(name) end
        end
        n.RealDropdown:Connect("MouseButton1Down", function() o:SetOpen(not o.IsOpen) end)
        hoverElement(n.Dropdown, n.RealDropdown)
        lib:Connect(UserInputService.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                if not o.IsOpen then return end
                if mouseOver(n.OptionHolder) then return end
                o:SetOpen(false)
            end
        end)
        for _, name in ipairs(a.Items or {}) do o:Add(name) end
        if a.Default ~= nil then o:Set(a.Default) end
        lib.SetFlags[o.Flag] = function(v) o:Set(v) end
        lib.UserInterface[a.Flag] = o
        return o, n
    end

    ---- Textbox
    function Q.Textbox(a)
        local Z = { Flag = a.Flag, Value = "" }
        local n = {}
        n.Textbox = newEl("Frame", { Parent = a.Parent.Instance, BackgroundTransparency = 1, BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, 0, 0, 40), BorderSizePixel = 0, BackgroundColor3 = WHITE })
        n.Text = text(n.Textbox, a.Name, { Size = UDim2.new(0, 0, 0, 15), AutomaticSize = Enum.AutomaticSize.X })
        n.Background = elementFrame("Frame", { Parent = n.Textbox.Instance, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 20) })
        n.Input = newEl("TextBox", { Parent = n.Background.Instance, FontFace = lib.Font, PlaceholderColor3 = Color3.fromRGB(185, 185, 185),
            PlaceholderText = a.Placeholder, TextSize = 9, Size = UDim2.new(1, 0, 1, 0), ClipsDescendants = true, BorderColor3 = Color3.fromRGB(0, 0, 0),
            Text = "", TextColor3 = Color3.fromRGB(235, 235, 235), BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.new(0, 0, 0, 0), ClearTextOnFocus = false, BorderSizePixel = 0, BackgroundColor3 = WHITE })
        n.Input:AddToTheme({ TextColor3 = "Text", PlaceholderColor3 = "PlaceholderText" })
        n.Input:TextBorder()
        newEl("UIPadding", { Parent = n.Input.Instance, PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) })
        function Z:Get() return Z.Value end
        function Z:SetVisibility(v) n.Textbox.Instance.Visible = v end
        function Z:Set(v, fire)
            if a.Numeric then
                if (not tonumber(v)) and string.len(tostring(v)) > 0 then v = Z.Value end
            end
            v = tostring(v)
            Z.Value = v
            n.Input.Instance.Text = v
            lib.Flags[Z.Flag] = v
            if a.Callback and fire ~= false then lib:SafeCall(a.Callback, v) end
        end
        if a.Finished then
            n.Input:Connect("FocusLost", function(enter) if enter then Z:Set(n.Input.Instance.Text) end end)
        else
            n.Input.Instance:GetPropertyChangedSignal("Text"):Connect(function() Z:Set(n.Input.Instance.Text) end)
        end
        if a.Default ~= nil then Z:Set(a.Default) end
        lib.SetFlags[Z.Flag] = function(v) Z:Set(v) end
        lib.UserInterface[a.Flag] = Z
        return Z, n
    end

    ---- Searchbox (list with filter)
    function Q.Searchbox(a)
        local Z = { Flag = a.Flag, Value = {}, Options = {}, IsOpen = false }
        local n = {}
        n.Listbox = newEl("Frame", { Parent = a.Parent.Instance, BackgroundTransparency = 1, BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, 0, 0, 185), BorderSizePixel = 0, BackgroundColor3 = WHITE })
        n.Search = newEl("Frame", { Parent = n.Listbox.Instance, BackgroundTransparency = 0.4000000059604645, Size = UDim2.new(0, 0, 0, 20),
            BorderColor3 = Color3.fromRGB(12, 12, 12), BorderSizePixel = 2, AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.fromRGB(14, 17, 15) })
        n.Search:AddToTheme({ BorderColor3 = "Border", BackgroundTransparency = "BackgroundTransparency", BackgroundColor3 = "Background" })
        local ss = newEl("UIStroke", { Parent = n.Search.Instance, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.4000000059604645,
            Color = Color3.fromRGB(42, 49, 45), LineJoinMode = Enum.LineJoinMode.Miter })
        ss:AddToTheme({ Transparency = "OutlineTransparency", Color = "Outline" })
        n.Icon = newEl("ImageLabel", { Parent = n.Search.Instance, ScaleType = Enum.ScaleType.Fit, BorderColor3 = Color3.fromRGB(0, 0, 0),
            AnchorPoint = Vector2.new(0, 0.5), Image = ASSET.Search, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.new(0, 16, 0, 16), BorderSizePixel = 0, BackgroundColor3 = WHITE })
        n.Icon:AddToTheme({ ImageColor3 = "Text" })
        n.Input = newEl("TextBox", { Parent = n.Search.Instance, FontFace = lib.Font, TextColor3 = Color3.fromRGB(235, 235, 235),
            BorderColor3 = Color3.fromRGB(0, 0, 0), Text = "", Size = UDim2.new(0, 0, 1, 0), Position = UDim2.new(0, 22, 0, 0), BorderSizePixel = 0,
            BackgroundTransparency = 1, PlaceholderColor3 = Color3.fromRGB(185, 185, 185), AutomaticSize = Enum.AutomaticSize.X,
            PlaceholderText = "search..", TextSize = 9, BackgroundColor3 = WHITE })
        n.Input:AddToTheme({ TextColor3 = "Text", PlaceholderColor3 = "PlaceholderText" })
        n.Input:TextBorder()
        newEl("UIPadding", { Parent = n.Search.Instance, PaddingRight = UDim.new(0, 5), PaddingLeft = UDim.new(0, 3) })
        n.RealListbox = newEl("Frame", { Parent = n.Listbox.Instance, ClipsDescendants = true, BorderColor3 = Color3.fromRGB(12, 12, 12),
            Size = UDim2.new(1, 0, 1, -28), SelectionGroup = true, Position = UDim2.new(0, 0, 0, 28), Selectable = true, Active = true,
            BorderSizePixel = 2, BackgroundColor3 = Color3.fromRGB(30, 36, 31) })
        n.RealListbox:AddToTheme({ BackgroundTransparency = "ElementTransparency", BackgroundColor3 = "Element", BorderColor3 = "Border" })
        outlineStroke(n.RealListbox)
        gradient(n.RealListbox)
        -- NOTE: source dump had CanvasPosition=(0,57); treated as a capture artifact and omitted.
        n.List = newEl("ScrollingFrame", { Parent = n.RealListbox.Instance, Active = true, AutomaticCanvasSize = Enum.AutomaticSize.Y, BorderSizePixel = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0), ScrollBarImageColor3 = Color3.fromRGB(202, 243, 255), MidImage = ASSET.ListScrollbar,
            BorderColor3 = Color3.fromRGB(0, 0, 0), ScrollBarThickness = 2, Size = UDim2.new(1, -12, 1, -10), Position = UDim2.new(0, 3, 0, 5),
            TopImage = ASSET.ListScrollbar, BottomImage = ASSET.ListScrollbar, BackgroundTransparency = 1, BackgroundColor3 = WHITE })
        n.List:AddToTheme({ ScrollBarImageColor3 = "Accent" })
        newEl("UIListLayout", { Parent = n.List.Instance, Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder })
        newEl("UIPadding", { Parent = n.List.Instance, PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 5) })

        function Z:Get() return Z.Value end
        function Z:SetVisibility(v) n.Listbox.Instance.Visible = v end
        function Z:Set(v, fire)
            if a.Multi then
                if type(v) ~= "table" then return end
                Z.Value = v
                lib.Flags[Z.Flag] = v
                for _, name in pairs(v) do
                    local T = Z.Options[name]
                    if T then T.Selected = true T:Toggle("Active") end
                end
            else
                local S = Z.Options[v]
                if not S then return end
                Z.Value = v
                lib.Flags[Z.Flag] = v
                for _, T in pairs(Z.Options) do
                    T.Selected = (T == S)
                    T:Toggle(T == S and "Active" or "Inactive")
                end
            end
            if a.Callback and fire ~= false then lib:SafeCall(a.Callback, Z.Value) end
        end
        function Z:Add(name)
            local B = newEl("TextButton", { Parent = n.List.Instance, FontFace = lib.Font, TextColor3 = Color3.fromRGB(235, 235, 235),
                BorderColor3 = Color3.fromRGB(0, 0, 0), Text = name, AutoButtonColor = false, BorderSizePixel = 0, BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 20), ZIndex = 1, TextSize = 9, BackgroundColor3 = WHITE })
            B:AddToTheme({ TextColor3 = "Text" })
            B:TextBorder()
            local S = { Button = B, Name = name, Selected = false }
            function S:Toggle(s)
                if s == "Active" then
                    S.Button:ChangeItemTheme({ TextColor3 = "Accent" })
                    S.Button:Tween(nil, { TextColor3 = lib.Theme.Accent })
                else
                    S.Button:ChangeItemTheme({ TextColor3 = "Text" })
                    S.Button:Tween(nil, { TextColor3 = lib.Theme.Text })
                end
            end
            function S:Set()
                S.Selected = not S.Selected
                if a.Multi then
                    if type(Z.Value) ~= "table" then Z.Value = {} end
                    local idx = table.find(Z.Value, S.Name)
                    if idx then table.remove(Z.Value, idx) else table.insert(Z.Value, S.Name) end
                    S:Toggle(idx and "Inactive" or "Active")
                    lib.Flags[Z.Flag] = Z.Value
                else
                    if S.Selected then
                        Z.Value = S.Name
                        lib.Flags[Z.Flag] = S.Name
                        S:Toggle("Active")
                        for _, T in pairs(Z.Options) do
                            if T ~= S then T.Selected = false T:Toggle("Inactive") end
                        end
                    else
                        Z.Value = nil
                        lib.Flags[Z.Flag] = nil
                        S:Toggle("Inactive")
                    end
                end
                if a.Callback then lib:SafeCall(a.Callback, Z.Value) end
            end
            S.Button:Connect("MouseButton1Down", function() S:Set() end)
            Z.Options[S.Name] = S
            return S
        end
        function Z:Remove(name)
            if not Z.Options[name] then return end
            Z.Options[name].Button:Clean()
            Z.Options[name] = nil
        end
        function Z:Refresh(list)
            for _, T in pairs(table.clone(Z.Options)) do Z:Remove(T.Name) end
            for _, name in ipairs(list) do Z:Add(name) end
        end
        hoverElement(n.Listbox, n.Listbox)
        local function applyFilter()
            local q = string.lower(n.Input.Instance.Text)
            for _, T in pairs(Z.Options) do
                T.Button.Instance.Visible = (q == "") or (string.find(string.lower(T.Name), q, 1, true) ~= nil)
            end
        end
        n.Input.Instance:GetPropertyChangedSignal("Text"):Connect(applyFilter)
        for _, name in ipairs(a.Items or {}) do Z:Add(name) end
        if a.Default ~= nil then Z:Set(a.Default) end
        lib.SetFlags[Z.Flag] = function(v) Z:Set(v) end
        lib.UserInterface[a.Flag] = Z
        return Z, n
    end

    ---- Colorpicker -------------------------------------------------------------
    local HUE_SEQ = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)), ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
        ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
        ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)), ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)) })

    function Q.ColorpickerTab(a)
        if not a.Pages then return end
        local tab = { Name = a.Name, Active = false }
        local n = {}
        n.Inactive = newEl("TextButton", { Parent = a.PageHolder.Instance, FontFace = lib.Font, TextColor3 = Color3.fromRGB(235, 235, 235),
            BorderColor3 = Color3.fromRGB(0, 0, 0), Text = tab.Name, AutoButtonColor = false, Size = UDim2.new(1, 0, 1, 0), BorderSizePixel = 0,
            TextSize = 9, BackgroundColor3 = Color3.fromRGB(20, 24, 21), BackgroundTransparency = 0.5 })
        n.Inactive:AddToTheme({ BackgroundTransparency = "InlineTransparency", BackgroundColor3 = "Inline" })
        n.Inactive:TextBorder()
        n.PageContent = newEl("Frame", { Parent = a.ContentHolder.Instance, Visible = false, BackgroundTransparency = 1,
            BorderColor3 = Color3.fromRGB(0, 0, 0), Size = UDim2.new(1, 0, 1, 0), BorderSizePixel = 0, BackgroundColor3 = WHITE })
        function tab:Turn(on)
            tab.Active = on
            if on then
                n.PageContent.Instance.Visible = true
                n.PageContent.Instance.Parent = a.ContentHolder.Instance
                n.Inactive:ChangeItemTheme({ BackgroundColor3 = "Background" })
                n.Inactive:Tween(nil, { BackgroundColor3 = lib.Theme.Background })
            else
                n.PageContent.Instance.Visible = false
                n.PageContent.Instance.Parent = lib.UnusedHolder.Instance
                n.Inactive:ChangeItemTheme({ BackgroundColor3 = "Inline" })
                n.Inactive:Tween(nil, { BackgroundColor3 = lib.Theme.Inline })
            end
        end
        n.Inactive:Connect("MouseButton1Down", function()
            for _, t in ipairs(a.Stack) do t:Turn(t == tab) end
        end)
        if #a.Stack == 0 then tab:Turn(true) end
        table.insert(a.Stack, tab)
        return tab, n
    end

    -- Saturation / Value overlays. Source used downloaded PNGs; when no asset is supplied we
    -- use UIGradient equivalents (ASSUMED equivalent, see AUDIT.md).
    local function overlay(parent, name, size, pos, z)
        local id = asset(name)
        local e = newEl("ImageLabel", { Parent = parent.Instance, BorderColor3 = Color3.fromRGB(0, 0, 0), Image = id or "", BackgroundTransparency = 1,
            Size = size, Position = pos, ZIndex = z, BorderSizePixel = 0, BackgroundColor3 = WHITE })
        if not id then
            e.Instance.BackgroundTransparency = 0
            if name == "Saturation" then
                e.Instance.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                newEl("UIGradient", { Parent = e.Instance, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }) })
            else
                e.Instance.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                newEl("UIGradient", { Parent = e.Instance, Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }) })
            end
        end
        return e
    end
    local function buildPalette(U, parent, palSub, hueW, alphaH)
        U.Palette = newEl("TextButton", { Parent = parent.Instance, FontFace = lib.Font, TextColor3 = Color3.fromRGB(0, 0, 0), BorderColor3 = Color3.fromRGB(42, 49, 45),
            Text = "", AutoButtonColor = false, Position = UDim2.new(0, 8, 0, 8), Size = UDim2.new(1, -palSub, 1, -palSub), BorderSizePixel = 2,
            TextSize = 14, BackgroundColor3 = Color3.fromRGB(157, 175, 255) })
        U.Palette:AddToTheme({ BorderColor3 = "Outline" })
        borderStroke(U.Palette)
        U.Saturation = overlay(U.Palette, "Saturation", UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0), 2)
        U.Value = overlay(U.Palette, "Value", UDim2.new(1, 2, 1, 0), UDim2.new(0, -1, 0, 0), 3)
        U.PaletteDragger = newEl("Frame", { Parent = U.Palette.Instance, Position = UDim2.new(0, 8, 0, 8), ZIndex = 5, BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(0, 2, 0, 2), BorderSizePixel = 0, BackgroundColor3 = WHITE })
        borderStroke(U.PaletteDragger)
        U.Hue = newEl("Frame", { Parent = parent.Instance, Active = true, BorderColor3 = Color3.fromRGB(42, 49, 45), AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -8, 0, 8), Size = UDim2.new(0, hueW, 1, -16), Selectable = true, BorderSizePixel = 2, BackgroundColor3 = WHITE })
        U.Hue:AddToTheme({ BorderColor3 = "Outline" })
        borderStroke(U.Hue)
        U.HueInline = newEl("TextButton", { Parent = U.Hue.Instance, Text = "", AutoButtonColor = false, BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, 0, 1, 0), BorderSizePixel = 0, BackgroundColor3 = WHITE })
        newEl("UIGradient", { Parent = U.HueInline.Instance, Rotation = 90, Color = HUE_SEQ })
        U.HueDragger = newEl("Frame", { Parent = U.Hue.Instance, BorderColor3 = Color3.fromRGB(0, 0, 0), Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, BackgroundColor3 = WHITE })
        borderStroke(U.HueDragger)
        U.Alpha = newEl("TextButton", { Parent = parent.Instance, FontFace = lib.Font, TextColor3 = Color3.fromRGB(0, 0, 0), BorderColor3 = Color3.fromRGB(42, 49, 45),
            Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -8), Size = UDim2.new(1, -palSub, 0, alphaH),
            BorderSizePixel = 2, TextSize = 14, BackgroundColor3 = Color3.fromRGB(157, 175, 255) })
        U.Alpha:AddToTheme({ BorderColor3 = "Outline" })
        borderStroke(U.Alpha)
        -- Checkers needs an image asset (supply Assets.Checkers); no substitute is invented.
        U.Checkers = newEl("ImageLabel", { Parent = U.Alpha.Instance, ScaleType = Enum.ScaleType.Tile, BorderColor3 = Color3.fromRGB(0, 0, 0),
            TileSize = UDim2.new(0, 6, 0, 6), Image = asset("Checkers") or "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ZIndex = 2,
            BorderSizePixel = 0, BackgroundColor3 = WHITE })
        newEl("UIGradient", { Parent = U.Checkers.Instance, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.37, 0.5), NumberSequenceKeypoint.new(1, 0) }) })
        U.AlphaDragger = newEl("Frame", { Parent = U.Alpha.Instance, ZIndex = 5, BorderColor3 = Color3.fromRGB(0, 0, 0), Size = UDim2.new(0, 1, 1, 0),
            BorderSizePixel = 0, BackgroundColor3 = WHITE })
        borderStroke(U.AlphaDragger)
    end

    function Q.Colorpicker(Z)
        local a = { IsOpen = false, Hue = 0, Saturation = 0, Value = 0, Alpha = 0, Color = Color3.fromRGB(255, 255, 255), HexValue = "ffffff",
            Pages = Z.Pages and {} or nil, Flag = Z.Flag }
        local U = {}
        U.ColorpickerButton = newEl("TextButton", { Parent = Z.Parent.Instance, FontFace = lib.Font, TextColor3 = Color3.fromRGB(0, 0, 0),
            BorderColor3 = Color3.fromRGB(12, 12, 12), Text = "", AutoButtonColor = false, Position = UDim2.new(0, -123, 0, 0), Size = UDim2.new(0, 15, 0, 15),
            BorderSizePixel = 2, TextSize = 14, BackgroundColor3 = Color3.fromRGB(157, 175, 255) })
        U.ColorpickerButton:AddToTheme({ BorderColor3 = "Border" })
        outlineStroke(U.ColorpickerButton)
        U.ColorpickerButtonInline = newEl("Frame", { Parent = U.ColorpickerButton.Instance, Position = UDim2.new(0, 1, 0, 1), BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, -2, 1, -2), BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(157, 175, 255) })
        gradient(U.ColorpickerButtonInline)
        U.ColorpickerWindow = newEl("TextButton", { Parent = lib.UnusedHolder.Instance, Text = "", AutoButtonColor = false, Position = UDim2.new(0, 12, 0, 12),
            BorderColor3 = Color3.fromRGB(12, 12, 12), Size = UDim2.new(0, 266, 0, 258), BorderSizePixel = 2, BackgroundColor3 = Color3.fromRGB(14, 17, 15) })
        U.ColorpickerWindow:AddToTheme({ BorderColor3 = "Border", BackgroundTransparency = "BackgroundTransparency", BackgroundColor3 = "Background" })
        outlineStroke(U.ColorpickerWindow)
        if Z.Pages then
            U.Pages = newEl("Frame", { Parent = U.ColorpickerWindow.Instance, BackgroundTransparency = 1, BorderColor3 = Color3.fromRGB(0, 0, 0),
                Size = UDim2.new(1, 0, 0, 20), BorderSizePixel = 0, BackgroundColor3 = WHITE })
            newEl("UIListLayout", { Parent = U.Pages.Instance, FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder,
                HorizontalFlex = Enum.UIFlexAlignment.Fill })
            U.Content = newEl("Frame", { Parent = U.ColorpickerWindow.Instance, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 25),
                BorderColor3 = Color3.fromRGB(0, 0, 0), Size = UDim2.new(1, 0, 1, -25), BorderSizePixel = 0, BackgroundColor3 = WHITE })
        else
            U.ColorpickerWindow.Instance.Size = UDim2.new(0, 171, 0, 168)
            buildPalette(U, U.ColorpickerWindow, 41, 15, 15)
        end
        local tabArgs = function(name) return { ContentHolder = U.Content, Pages = a.Pages, PageHolder = U.Pages, Stack = a.Pages, Name = name } end
        local tabColor, tabColorItems = Q.ColorpickerTab(tabArgs("Color"))
        local tabAnim, tabAnimItems = Q.ColorpickerTab(tabArgs("Animations"))
        local tabOther, tabOtherItems = Q.ColorpickerTab(tabArgs("Other"))
        local baseAlpha = a.Alpha
        if tabColor then buildPalette(U, tabColorItems.PageContent, 46, 20, 20) end

        -- Animations tab ---------------------------------------------------------
        local kf1Label, kf1, kf2Label, kf2, speed, animDrop, animDropItems, kf1Items, kf2Items, speedItems
        local animRec, animMode, animRestore
        local function stopAnim()
            if animRec then animRec.Connection:Disconnect() animRec = nil end
            if animRestore then local r = animRestore animRestore = nil r() end
        end
        local function runAnim(fn)
            animRec = lib:Connect(RunService.Heartbeat, function()
                if lib.Destroyed then return end
                fn(math.abs(math.sin(os.clock() * (speed.Value / 25))))
            end)
        end
        if tabAnim then
            animDrop, animDropItems = Q.Dropdown({ Parent = tabAnimItems.PageContent, Name = "Animations", Items = { "Rainbow", "Fade", "Fade alpha", "Linear" },
                Default = nil, Flag = a.Flag .. "Animation", Multi = false, Callback = function(mode)
                    stopAnim()
                    animMode = mode
                    local function layout(v1, v2, y)
                        kf1Label:SetVisibility(v1)
                        kf2Label:SetVisibility(v2)
                        speedItems.Slider.Instance.Position = UDim2.new(0, 8, 0, y)
                    end
                    if mode == "Rainbow" then
                        layout(false, false, 45)
                        local F = a.Color
                        animRestore = function() a:Set(F, a.Alpha) end
                        runAnim(function(t) a:Set(Color3.fromHSV(t, 1, 1), a.Alpha) end)
                    elseif mode == "Fade" then
                        layout(true, false, 65)
                        local F = a.Color
                        animRestore = function() a:Set(F, a.Alpha) end
                        runAnim(function(t) a:Set(kf1.Color:Lerp(Color3.fromRGB(0, 0, 0), t), a.Alpha) end)
                    elseif mode == "Fade alpha" then
                        layout(false, false, 45)
                        animRestore = function() a:Set(a.Color, baseAlpha) end
                        runAnim(function(t) a:Set(a.Color, t) end)
                    elseif mode == "Linear" then
                        layout(true, true, 85)
                        local F = a.Color
                        animRestore = function() a:Set(F, a.Alpha) end
                        runAnim(function(t) a:Set(kf1.Color:Lerp(kf2.Color, t), a.Alpha) end)
                    end
                end })
            animDropItems.Dropdown.Instance.Position = UDim2.new(0, 8, 0, 0)
            animDropItems.Dropdown.Instance.Size = UDim2.new(1, -16, 0, 40)
            kf1Label, kf1Items = Q.Label({ Parent = tabAnimItems.PageContent, Name = "Keyframe 1" })
            kf1Items.Label.Instance.Position = UDim2.new(0, 8, 0, 45)
            kf1Items.Label.Instance.Size = UDim2.new(1, -16, 0, 20)
            kf2Label, kf2Items = Q.Label({ Parent = tabAnimItems.PageContent, Name = "Keyframe 2" })
            kf2Items.Label.Instance.Position = UDim2.new(0, 8, 0, 65)
            kf2Items.Label.Instance.Size = UDim2.new(1, -16, 0, 20)
            kf1 = Q.Colorpicker({ Parent = kf1Items.SubElements, Alpha = 0, Pages = false, Default = Color3.fromRGB(255, 255, 255), Flag = a.Flag .. "AnimationKeyframe1" })
            kf2 = Q.Colorpicker({ Parent = kf2Items.SubElements, Alpha = 0, Pages = false, Default = Color3.fromRGB(0, 0, 0), Flag = a.Flag .. "AnimationKeyframe2" })
            speed, speedItems = Q.Slider({ Parent = tabAnimItems.PageContent, Name = "Speed", Flag = a.Flag .. "AnimationSpeed", Min = 0, Max = 100,
                Decimals = 0.1, Default = 20, Suffix = "%" })
            speedItems.Slider.Instance.Position = UDim2.new(0, 8, 0, 85)
            speedItems.Slider.Instance.Size = UDim2.new(1, -16, 0, 28)
        end

        -- Other tab ------------------------------------------------------------
        if tabOther then
            local P = tabOtherItems.PageContent
            U.CurrentColor = newEl("Frame", { Parent = P.Instance, Position = UDim2.new(0, 8, 0, 8), BorderColor3 = Color3.fromRGB(42, 49, 45),
                Size = UDim2.new(1, -16, 0, 50), BorderSizePixel = 2, BackgroundColor3 = Color3.fromRGB(157, 175, 255) })
            U.CurrentColor:AddToTheme({ BorderColor3 = "Outline" })
            borderStroke(U.CurrentColor)
            newEl("UIGradient", { Parent = U.CurrentColor.Instance, Rotation = 82, Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(154, 154, 154)) }) })
            local function info(name, str, y)
                U[name] = newEl("TextLabel", { Parent = P.Instance, FontFace = lib.Font, TextColor3 = Color3.fromRGB(235, 235, 235), BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Text = str, Size = UDim2.new(1, -16, 0, 15), Position = UDim2.new(0, 8, 0, y), BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0, RichText = true, TextSize = 9, BackgroundColor3 = WHITE })
            end
            info("RGBColor", "RGB:", 65)
            info("HEXColor", "HEX:", 85)
            info("HSVColor", "HSV:", 105)
            local btn, btnItems = Q.Button({ Parent = tabOtherItems.PageContent })
            btnItems.Button.Instance.Position = UDim2.new(0, 8, 0, 145)
            btnItems.Button.Instance.Size = UDim2.new(1, -16, 0, 20)
            btn:Add("Copy", function() lib.CopiedColor = a.Color end)
            btn:Add("Paste", function() if lib.CopiedColor then a:Set(lib.CopiedColor) end end)
        end

        -- open / close -----------------------------------------------------------
        local state = { Busy = false }
        function a:SetOpen(open)
            if state.Busy then return end
            a.IsOpen = open
            state.Busy = true
            if open then
                U.ColorpickerWindow.Instance.Visible = true
                U.ColorpickerWindow.Instance.Parent = lib.Holder.Instance
                local b = U.ColorpickerButton.Instance
                U.ColorpickerWindow.Instance.Position = UDim2.new(0, b.AbsolutePosition.X, 0, b.AbsolutePosition.Y + b.AbsoluteSize.Y + 5)
                popups[U.ColorpickerWindow] = true
            else
                popups[U.ColorpickerWindow] = nil
            end
            popupToggle(state, U.ColorpickerWindow, open, function()
                U.ColorpickerWindow.Instance.Visible = a.IsOpen
                task.wait(0.2)
                if lib.Destroyed then return end
                U.ColorpickerWindow.Instance.Parent = (not a.IsOpen) and lib.UnusedHolder.Instance or lib.Holder.Instance
            end)
        end

        function a:Update(skipAlphaBar, fire)
            a.Color = Color3.fromHSV(a.Hue, a.Saturation, a.Value)
            a.HexValue = a.Color:ToHex()
            lib.Flags[a.Flag] = { Alpha = a.Alpha, Color = a.HexValue }
            U.ColorpickerButton:Tween(nil, { BackgroundColor3 = a.Color })
            U.ColorpickerButtonInline:Tween(nil, { BackgroundColor3 = a.Color })
            if tabOther then
                U.CurrentColor:Tween(nil, { BackgroundColor3 = a.Color })
                local r, g, b = math.floor(a.Color.R * 255 + 0.5), math.floor(a.Color.G * 255 + 0.5), math.floor(a.Color.B * 255 + 0.5)
                U.RGBColor.Instance.Text = "RGB: " .. r .. ", " .. g .. ", " .. b
                U.HSVColor.Instance.Text = string.format("HSV: %d, %d, %d", math.floor(a.Hue * 360 + 0.5), math.floor(a.Saturation * 100 + 0.5), math.floor(a.Value * 100 + 0.5))
                U.HEXColor.Instance.Text = "HEX: #" .. a.HexValue
            end
            U.Palette:Tween(nil, { BackgroundColor3 = Color3.fromHSV(a.Hue, 1, 1) })
            U.Alpha:Tween(nil, { BackgroundColor3 = a.Color })
            if Z.Callback then lib:SafeCall(Z.Callback, a.Color, a.Alpha) end
        end
        local quart = function() return TweenInfo.new(lib.Tween.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out) end
        function a:Set(c, alpha)
            if typeof(c) == "table" then
                alpha = c[4]
                c = Color3.fromRGB(c[1], c[2], c[3])
            elseif typeof(c) == "string" then
                c = Color3.fromHex(c)
            end
            a.Hue, a.Saturation, a.Value = c:ToHSV()
            a.Alpha = alpha or 0
            local px = math.clamp(1 - a.Saturation, 0, 0.99)
            local py = math.clamp(1 - a.Value, 0, 0.99)
            U.PaletteDragger:Tween(quart(), { Position = UDim2.new(px, 0, py, 0) })
            U.HueDragger:Tween(quart(), { Position = UDim2.new(0, 0, math.clamp(a.Hue, 0, 0.995), 0) })
            U.AlphaDragger:Tween(quart(), { Position = UDim2.new(math.clamp(a.Alpha, 0, 0.995), 0, 0, 0) })
            a:Update(true, true)
        end

        U.ColorpickerButton:Connect("MouseButton1Down", function() a:SetOpen(not a.IsOpen) end)

        local drag = { Palette = false, Hue = false, Alpha = false }
        local conns = {}
        function a:SlidePalette(input)
            if not input or not drag.Palette then return end
            local p, s = U.Palette.Instance.AbsolutePosition, U.Palette.Instance.AbsoluteSize
            a.Saturation = math.clamp(1 - (input.Position.X - p.X) / s.X, 0, 1)
            a.Value = math.clamp(1 - (input.Position.Y - p.Y) / s.Y, 0, 1)
            local fx = math.clamp((input.Position.X - p.X) / s.X, 0, 0.99)
            local fy = math.clamp((input.Position.Y - p.Y) / s.Y, 0, 0.99)
            U.PaletteDragger:Tween(quart(), { Position = UDim2.new(fx, 0, fy, 0) })
            a:Update(false, true)
        end
        function a:SlideHue(input)
            if not input or not drag.Hue then return end
            local p, s = U.Hue.Instance.AbsolutePosition, U.Hue.Instance.AbsoluteSize
            a.Hue = math.clamp((input.Position.Y - p.Y) / s.Y, 0, 1)
            U.HueDragger:Tween(quart(), { Position = UDim2.new(0, 0, math.clamp((input.Position.Y - p.Y) / s.Y, 0, 0.995), 0) })
            a:Update(false, true)
        end
        function a:SlideAlpha(input)
            if not input or not drag.Alpha then return end
            local p, s = U.Alpha.Instance.AbsolutePosition, U.Alpha.Instance.AbsoluteSize
            a.Alpha = math.clamp((input.Position.X - p.X) / s.X, 0, 1)
            U.AlphaDragger:Tween(quart(), { Position = UDim2.new(math.clamp((input.Position.X - p.X) / s.X, 0, 0.995), 0, 0, 0) })
            a:Update(true, true)
        end
        local function bind(item, key, slide)
            item:Connect("InputBegan", function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    drag[key] = true
                    slide(a, input)
                    if conns[key] then return end
                    conns[key] = input.Changed:Connect(function()
                        if input.UserInputState == Enum.UserInputState.End then
                            drag[key] = false
                            conns[key]:Disconnect()
                            conns[key] = nil
                        end
                    end)
                end
            end)
        end
        bind(U.Palette, "Palette", a.SlidePalette)
        bind(U.HueInline, "Hue", a.SlideHue)
        bind(U.Alpha, "Alpha", a.SlideAlpha)
        lib:Connect(UserInputService.InputChanged, function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                if drag.Palette then a:SlidePalette(input) end
                if drag.Hue then a:SlideHue(input) end
                if drag.Alpha then a:SlideAlpha(input) end
            end
        end)
        lib:Connect(UserInputService.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                if not a.IsOpen then return end
                if mouseOver(U.ColorpickerWindow) then return end
                if kf1 and kf2 and (mouseOver(kf1.Window) or mouseOver(kf2.Window)) then return end
                if anyPopupHovered(U.ColorpickerWindow) then return end
                a:SetOpen(false)
            end
        end)
        a.Window = U.ColorpickerWindow
        if Z.Default ~= nil then a:Set(Z.Default, Z.Alpha) end
        lib.Colorpickers[a] = a
        lib.SetFlags[a.Flag] = function(c, alpha) a:Set(c, alpha) end
        lib.UserInterface[Z.Flag] = a
        return a, U
    end

    ---- Keybind ---------------------------------------------------------------
    function Q.Keybind(Z)
        local a = { IsOpen = false, Key = "", Value = "", Flag = Z.Flag, Mode = "", Toggled = false, Picking = false }
        local entry
        if lib.KeyList then entry = lib.KeyList:Add("", "", "") end
        local U = {}
        U.KeyButton = newEl("TextButton", { Parent = Z.Parent.Instance, FontFace = lib.Font, TextColor3 = Color3.fromRGB(235, 235, 235), TextTransparency = 0.4000000059604645,
            Text = "MB2", AutoButtonColor = false, Size = UDim2.new(0, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
            BorderColor3 = Color3.fromRGB(0, 0, 0), AutomaticSize = Enum.AutomaticSize.X, TextSize = 9, BackgroundColor3 = WHITE })
        U.KeyButton:AddToTheme({ TextColor3 = "Text" })
        U.KeyButton:TextBorder()
        U.KeybindWindow = newEl("Frame", { Parent = lib.UnusedHolder.Instance, Position = UDim2.new(0.007692307699471712, 0, 0.35323384404182434, 0),
            BorderColor3 = Color3.fromRGB(12, 12, 12), Size = UDim2.new(0, 70, 0, 90), BorderSizePixel = 2, BackgroundColor3 = Color3.fromRGB(14, 17, 15) })
        U.KeybindWindow:AddToTheme({ BackgroundTransparency = "BackgroundTransparency", BackgroundColor3 = "Background", BorderColor3 = "Border" })
        local function modeButton(name, y, transparent)
            local p = { Parent = U.KeybindWindow.Instance, FontFace = lib.Font, TextColor3 = Color3.fromRGB(235, 235, 235), BorderColor3 = Color3.fromRGB(0, 0, 0),
                Text = name, AutoButtonColor = false, Position = UDim2.new(0, 8, 0, y), Size = UDim2.new(1, -16, 0, 20), BorderSizePixel = 0, TextSize = 9,
                BackgroundColor3 = Color3.fromRGB(202, 243, 255) }
            if transparent then p.BackgroundTransparency = 1 end
            U[name] = newEl("TextButton", p)
            U[name]:AddToTheme({ BackgroundColor3 = "Accent", TextColor3 = "Text" })
            U[name]:TextBorder()
        end
        modeButton("Toggle", 8, false)
        outlineStroke(U.KeybindWindow)
        modeButton("Hold", 38, true)
        modeButton("Always", 68, true)
        local modes = { Toggle = U.Toggle, Hold = U.Hold, Always = U.Always }

        local function syncList()
            if entry then
                entry:SetText(a.Value, Z.Name, a.Mode)
                entry:SetStatus(a.Toggled)
            end
        end
        local function flag() lib.Flags[a.Flag] = { Mode = a.Mode, Key = a.Key, Toggled = a.Toggled } end
        function a:Get() return a.Key, a.Mode, a.Toggled end
        function a:SetVisibility(v) U.KeyButton.Instance.Visible = v end
        local function isCleared(item)
            local nm = item.Name
            return nm == "Backspace" or nm == "Delete" or nm == "MouseButton1" or nm == "Escape"
        end
        function a:SetMode(m)
            for name, b in pairs(modes) do b:Tween(nil, { BackgroundTransparency = (name == m) and 0 or 1 }) end
            flag()
            if Z.Callback then lib:SafeCall(Z.Callback, a.Toggled) end
            syncList()
        end
        function a:Set(v, fire)
            if typeof(v) == "EnumItem" then
                if isCleared(v) then
                    a.Key, a.Value = "None", "None"
                    U.KeyButton.Instance.Text = "None"
                    a.Picking = false
                    return
                end
                a.Key = tostring(v)
                a.Value = keyName(v)
                U.KeyButton.Instance.Text = a.Value
                flag()
                if Z.Callback and fire ~= false then lib:SafeCall(Z.Callback, a.Toggled) end
                syncList()
            elseif type(v) == "table" then
                a.Key = tostring(v.Key)
                a.Mode = v.Mode or "Toggle"
                a:SetMode(a.Mode)
                a.Value = keyName(v.Key)
                U.KeyButton.Instance.Text = a.Value
                if Z.Callback then lib:SafeCall(Z.Callback, a.Toggled) end
                syncList()
            elseif table.find({ "Toggle", "Hold", "Always" }, v) then
                a.Mode = v
                a:SetMode(a.Mode)
                if Z.Callback then lib:SafeCall(Z.Callback, a.Toggled) end
                syncList()
            end
            a.Picking = false
        end
        local state = { Busy = false }
        function a:SetOpen(open)
            if state.Busy then return end
            a.IsOpen = open
            state.Busy = true
            if open then
                U.KeybindWindow.Instance.Visible = true
                U.KeybindWindow.Instance.Parent = lib.Holder.Instance
                local b = U.KeyButton.Instance
                U.KeybindWindow.Instance.Position = UDim2.new(0, b.AbsolutePosition.X, 0, b.AbsolutePosition.Y + b.AbsoluteSize.Y + 5)
                popups[U.KeybindWindow] = true
            else
                popups[U.KeybindWindow] = nil
            end
            popupToggle(state, U.KeybindWindow, open, function()
                U.KeybindWindow.Instance.Visible = a.IsOpen
                task.wait(0.2)
                if lib.Destroyed then return end
                U.KeybindWindow.Instance.Parent = (not a.IsOpen) and lib.UnusedHolder.Instance or lib.Holder.Instance
            end)
        end
        function a:Press(p)
            if a.Mode == "Toggle" then a.Toggled = not a.Toggled
            elseif a.Mode == "Hold" then a.Toggled = p
            elseif a.Mode == "Always" then a.Toggled = true end
            flag()
            if Z.Callback then lib:SafeCall(Z.Callback, a.Toggled) end
            syncList()
        end
        U.KeyButton:Connect("MouseButton1Click", function()
            a.Picking = true
            U.KeyButton.Instance.Text = "."
            lib:Thread(function()
                local i = 1
                while a.Picking and not lib.Destroyed do
                    if i == 4 then i = 1 end
                    U.KeyButton.Instance.Text = (i == 1 and ".") or (i == 2 and "..") or "..."
                    i = i + 1
                    task.wait(0.5)
                end
            end)
            local pick
            pick = UserInputService.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Keyboard then a:Set(input.KeyCode)
                elseif input.UserInputType ~= Enum.UserInputType.Touch then a:Set(input.UserInputType) end
                pick:Disconnect()
            end)
        end)
        U.KeyButton:Connect("MouseButton2Down", function() a:SetOpen(not a.IsOpen) end)
        local function matches(input) return tostring(input.KeyCode) == a.Key or tostring(input.UserInputType) == a.Key end
        lib:Connect(UserInputService.InputBegan, function(input, processed)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                if a.IsOpen and not mouseOver(U.KeybindWindow) then a:SetOpen(false) end
            end
            if processed or a.Value == "None" then return end
            if matches(input) then
                if a.Mode == "Toggle" then a:Press() else a:Press(true) end
            end
        end)
        lib:Connect(UserInputService.InputEnded, function(input)
            if a.Value == "None" then return end
            if matches(input) then
                if a.Mode == "Hold" then a:Press(false) elseif a.Mode == "Always" then a:Press(true) end
            end
        end)
        for name, b in pairs(modes) do
            b:Connect("MouseButton1Down", function() a.Mode = name a:SetMode(name) end)
        end
        if Z.Default ~= nil then a:Set({ Key = Z.Default, Mode = Z.Mode or "Toggle" }) end
        lib.SetFlags[a.Flag] = function(v) a:Set(v) end
        lib.UserInterface[Z.Flag] = a
        return a, U
    end

    ---------------------------------------------------------------- Watermark / KeybindList / Notification
    function lib:Watermark(str)
        local Z, g = {}, {}
        g.Watermark = newEl("Frame", { Parent = lib.Holder.Instance, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12),
            BorderColor3 = Color3.fromRGB(12, 12, 12), BorderSizePixel = 2, AutomaticSize = Enum.AutomaticSize.XY, BackgroundColor3 = Color3.fromRGB(14, 17, 15) })
        g.Watermark:AddToTheme({ BackgroundTransparency = "BackgroundTransparency", BackgroundColor3 = "Background", BorderColor3 = "Border" })
        g.Watermark:MakeDraggable()
        outlineStroke(g.Watermark)
        newEl("UIPadding", { Parent = g.Watermark.Instance, PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 7), PaddingRight = UDim.new(0, 5), PaddingLeft = UDim.new(0, 5) })
        g.Text = text(g.Watermark, str, { RichText = true, Position = UDim2.new(0, 0, 0, 2), TextXAlignment = Enum.TextXAlignment.Left, AutomaticSize = Enum.AutomaticSize.XY })
        g.Liner = newEl("Frame", { Parent = g.Watermark.Instance, Position = UDim2.new(0, -5, 0, -5), BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, 10, 0, 1), BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(202, 243, 255) })
        g.Liner:AddToTheme({ BackgroundColor3 = "Accent" })
        function Z:SetVisibility(v) g.Watermark.Instance.Visible = v end
        function Z:Set(s) g.Text.Instance.Text = s end
        return Z
    end

    function lib:KeybindList()
        local P, Z = {}, {}
        lib.KeyList = P
        Z.KeybindList = newEl("Frame", { Parent = lib.Holder.Instance, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 55),
            BorderColor3 = Color3.fromRGB(12, 12, 12), Size = UDim2.new(0, 116, 0, 32), BorderSizePixel = 2, BackgroundColor3 = Color3.fromRGB(14, 17, 15) })
        Z.KeybindList:AddToTheme({ BackgroundTransparency = "BackgroundTransparency", BackgroundColor3 = "Background", BorderColor3 = "Border" })
        Z.KeybindList:MakeDraggable()
        outlineStroke(Z.KeybindList)
        Z.Title = text(Z.KeybindList, "Keybinds", { Size = UDim2.new(0, 0, 0, 20), Position = UDim2.new(0, 0, 0, -4), AutomaticSize = Enum.AutomaticSize.X })
        newEl("UIPadding", { Parent = Z.KeybindList.Instance, PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8) })
        Z.Liner = newEl("Frame", { Parent = Z.KeybindList.Instance, Position = UDim2.new(0, 0, 0, 15), BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(202, 243, 255) })
        Z.Liner:AddToTheme({ BackgroundColor3 = "Accent" })
        Z.Content = newEl("Frame", { Parent = Z.KeybindList.Instance, BorderColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 1,
            Position = UDim2.new(0, 0, 0, 32), Size = UDim2.new(1, 0, 0, 0), BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = WHITE })
        newEl("UIListLayout", { Parent = Z.Content.Instance, SortOrder = Enum.SortOrder.LayoutOrder })
        function P:Add(g, a, n)
            local U = text(Z.Content, "" .. g .. " - " .. a .. " (" .. n .. ")", { Size = UDim2.new(0, 0, 0, 15), AutomaticSize = Enum.AutomaticSize.X,
                TextTransparency = 1, Visible = false })
            function U:SetText(g2, a2, n2) U.Instance.Text = "" .. g2 .. " - " .. a2 .. " (" .. n2 .. ")" end
            function U:SetStatus(on)
                if on then
                    U.Instance.Visible = true
                    U:Tween(nil, { TextTransparency = 0 })
                else
                    U:Tween(nil, { TextTransparency = 1 })
                    U.Instance.Visible = false
                end
            end
            return U
        end
        function P:SetVisibility(v) Z.KeybindList.Instance.Visible = v end
        return P
    end

    function lib:Notification(title, description, duration)
        duration = duration or 5
        local a = {}
        a.Notification = newEl("Frame", { Parent = lib.NotifHolder.Instance, Size = UDim2.new(0, 0, 0, 25), BorderColor3 = Color3.fromRGB(12, 12, 12),
            BorderSizePixel = 2, AutomaticSize = Enum.AutomaticSize.XY, BackgroundColor3 = Color3.fromRGB(14, 17, 15), BackgroundTransparency = flagAlpha("BackgroundTheme") })
        a.Notification:AddToTheme({ BackgroundTransparency = "BackgroundTransparency", BackgroundColor3 = "Background", BorderColor3 = "Border" })
        a.UIStroke1 = newEl("UIStroke", { Parent = a.Notification.Instance, Color = Color3.fromRGB(42, 49, 45), LineJoinMode = Enum.LineJoinMode.Miter, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
        a.UIStroke1:AddToTheme({ Transparency = "OutlineTransparency", Color = "Outline" })
        newEl("UIPadding", { Parent = a.Notification.Instance, PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 12), PaddingRight = UDim.new(0, 5), PaddingLeft = UDim.new(0, 5) })
        a.Title = text(a.Notification, tostring(title), { TextXAlignment = Enum.TextXAlignment.Left, AutomaticSize = Enum.AutomaticSize.XY }, true)
        a.UIStroke2 = a.Title:TextBorder()
        a.Description = text(a.Notification, tostring(description), { TextTransparency = 0.4000000059604645, Position = UDim2.new(0, 0, 0, 15),
            TextXAlignment = Enum.TextXAlignment.Left, AutomaticSize = Enum.AutomaticSize.XY }, true)
        a.UIStroke3 = a.Description:TextBorder()
        a.Liner = newEl("Frame", { Parent = a.Notification.Instance, Position = UDim2.new(0, 0, 1, 8), BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(202, 243, 255) })
        a.Liner:AddToTheme({ BackgroundColor3 = "Accent" })
        -- measure natural size (layout may need a frame or two)
        local size = a.Notification.Instance.AbsoluteSize
        local tries = 0
        while size.X == 0 and tries < 10 and not lib.Destroyed do
            RunService.Heartbeat:Wait()
            size = a.Notification.Instance.AbsoluteSize
            tries = tries + 1
        end
        if lib.Destroyed then return end
        for _, e in pairs(a) do
            local i = e.Instance
            if i:IsA("Frame") then i.BackgroundTransparency = 1
            elseif i:IsA("TextLabel") then i.TextTransparency = 1
            elseif i:IsA("UIStroke") then i.Transparency = 1 end
        end
        a.Notification.Instance.AutomaticSize = Enum.AutomaticSize.Y
        lib:Thread(function()
            for key, e in pairs(a) do
                local i = e.Instance
                if i:IsA("Frame") then e:Tween(nil, { BackgroundTransparency = flagAlpha("BackgroundTheme") })
                elseif i:IsA("TextLabel") and key ~= "Description" then e:Tween(nil, { TextTransparency = 0 })
                elseif i:IsA("TextLabel") and key == "Description" then e:Tween(nil, { TextTransparency = 0.4 })
                elseif i:IsA("UIStroke") then e:Tween(nil, { Transparency = flagAlpha("OutlineTheme") }) end
            end
            a.Notification:Tween(nil, { Size = UDim2.new(0, size.X, 0, 0) })
            a.Liner:Tween(TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = UDim2.new(0, 0, 0, 1) })
            task.delay(duration + 0.1, function()
                if lib.Destroyed then return end
                for _, e in pairs(a) do
                    local i = e.Instance
                    if i:IsA("Frame") then e:Tween(nil, { BackgroundTransparency = 1 })
                    elseif i:IsA("TextLabel") then e:Tween(nil, { TextTransparency = 1 })
                    elseif i:IsA("UIStroke") then e:Tween(nil, { Transparency = 1 }) end
                end
                a.Notification:Tween(nil, { Size = UDim2.new(0, 0, 0, 0) })
                task.wait(0.5)
                if not lib.Destroyed then a.Notification:Clean() end
            end)
        end)
    end

    ---------------------------------------------------------------- Window
    local WindowMT = { __index = lib }
    local function thumbnail(userId)
        local ok, img = pcall(function()
            return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
        end)
        return ok and img or ""
    end

    function lib:Window(opts)
        opts = opts or {}
        local g = { Logo = opt(opts, "Logo", "logo", ""), FadeTime = opt(opts, "FadeTime", "fadetime", 0.4),
            Size = opt(opts, "Size", "size", UDim2.new(0, 751, 0, 539)), Pages = {}, Items = {}, IsOpen = false }
        local Z = {}
        local vp = camera and camera.ViewportSize or Vector2.new(1920, 1080)
        Z.Window = newEl("ImageLabel", { Parent = lib.Holder.Instance, AnchorPoint = Vector2.new(0, 0),
            Position = UDim2.new(0, vp.X / 3.3, 0, vp.Y / 3.3), BorderColor3 = Color3.fromRGB(12, 12, 12), Size = g.Size, Image = "rbxassetid://0",
            BorderSizePixel = 2, BackgroundColor3 = Color3.fromRGB(14, 17, 15) })
        Z.Window:AddToTheme({ Image = "WindowBackground", BackgroundTransparency = "BackgroundTransparency", BackgroundColor3 = "Background", BorderColor3 = "Border" })
        Z.Window:MakeDraggable()
        Z.Window:MakeResizeable(Vector2.new(g.Size.X.Offset, g.Size.Y.Offset), Vector2.new(9999, 9999))
        Z.UIStroke = Z.Window:Border("Outline")

        Z.Side = newEl("Frame", { Parent = Z.Window.Instance, Position = UDim2.new(0, 12, 0, 12), BorderColor3 = Color3.fromRGB(42, 49, 45),
            Size = UDim2.new(0, 200, 1, -24), BorderSizePixel = 2, BackgroundColor3 = Color3.fromRGB(20, 24, 21), Transparency = 0 })
        Z.Side:AddToTheme({ BackgroundTransparency = "InlineTransparency", BackgroundColor3 = "Inline", BorderColor3 = "Outline" })
        Z.Side:Border("Border")
        Z.Window.Instance.Visible = false
        Z.Logo = newEl("ImageLabel", { Parent = Z.Side.Instance, ImageColor3 = Color3.fromRGB(202, 243, 255), ScaleType = Enum.ScaleType.Fit,
            BorderColor3 = Color3.fromRGB(0, 0, 0), AnchorPoint = Vector2.new(0.5, 0), Image = "rbxassetid://" .. tostring(g.Logo), BackgroundTransparency = 1,
            Position = UDim2.new(0.5, 0, 0, -25), Size = UDim2.new(0, 150, 0, 150), BorderSizePixel = 0, BackgroundColor3 = WHITE })
        Z.Logo:AddToTheme({ ImageColor3 = "Accent" })
        Z.Search = newEl("Frame", { Parent = Z.Side.Instance, BorderColor3 = Color3.fromRGB(12, 12, 12), AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 0.4000000059604645, Position = UDim2.new(0, 6, 1, -6), Size = UDim2.new(0, 0, 0, 20), BorderSizePixel = 2,
            AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.fromRGB(14, 17, 15) })
        Z.Search:AddToTheme({ BackgroundTransparency = "BackgroundTransparency", BackgroundColor3 = "Background", BorderColor3 = "Border" })
        Z.SearchStroke = Z.Search:Border("Outline")
        Z.Icon = newEl("ImageLabel", { Parent = Z.Search.Instance, ScaleType = Enum.ScaleType.Fit, BorderColor3 = Color3.fromRGB(0, 0, 0),
            AnchorPoint = Vector2.new(0, 0.5), Image = ASSET.Search, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.new(0, 16, 0, 16), BorderSizePixel = 0, BackgroundColor3 = WHITE })
        Z.Input = newEl("TextBox", { Parent = Z.Search.Instance, FontFace = lib.Font, CursorPosition = -1, TextColor3 = Color3.fromRGB(235, 235, 235),
            BorderColor3 = Color3.fromRGB(0, 0, 0), Text = "", Size = UDim2.new(0, 0, 1, 0), Position = UDim2.new(0, 22, 0, 0), BorderSizePixel = 0,
            BackgroundTransparency = 1, PlaceholderColor3 = Color3.fromRGB(185, 185, 185), AutomaticSize = Enum.AutomaticSize.X, PlaceholderText = "..",
            TextSize = 9, BackgroundColor3 = WHITE })
        Z.Input:AddToTheme({ TextColor3 = "Text", PlaceholderColor3 = "PlaceholderText" })
        Z.Input:TextBorder()
        newEl("UIPadding", { Parent = Z.Search.Instance, PaddingRight = UDim.new(0, 5), PaddingLeft = UDim.new(0, 3) })
        Z.Pages = newEl("Frame", { Parent = Z.Side.Instance, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 100),
            BorderColor3 = Color3.fromRGB(0, 0, 0), Size = UDim2.new(1, 0, 1, -135), BorderSizePixel = 0, BackgroundColor3 = WHITE })
        newEl("UIPadding", { Parent = Z.Pages.Instance, PaddingRight = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8) })
        newEl("UIListLayout", { Parent = Z.Pages.Instance, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
        Z.Avatar = newEl("ImageLabel", { Parent = Z.Side.Instance, BorderColor3 = Color3.fromRGB(0, 0, 0), AnchorPoint = Vector2.new(1, 1), Image = "",
            BackgroundTransparency = 1, Position = UDim2.new(1, -6, 1, -6), Size = UDim2.new(0, 25, 0, 25), BorderSizePixel = 0, BackgroundColor3 = WHITE })
        Z.Avatar:Border("Outline").Instance.LineJoinMode = Enum.LineJoinMode.Round
        newEl("UICorner", { Parent = Z.Avatar.Instance, CornerRadius = UDim.new(1, 0) })
        if player then
            task.spawn(function()
                local img = thumbnail(player.UserId)
                if not lib.Destroyed then Z.Avatar.Instance.Image = img end
            end)
        end
        Z.Content = newEl("Frame", { Parent = Z.Window.Instance, BackgroundTransparency = 1, Position = UDim2.new(0, 226, 0, 12),
            BorderColor3 = Color3.fromRGB(0, 0, 0), Size = UDim2.new(1, -238, 1, -24), BorderSizePixel = 0, BackgroundColor3 = WHITE })
        Z.MouseBackground = newEl("Frame", { Parent = lib.Holder.Instance, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 0),
            BorderColor3 = Color3.fromRGB(0, 0, 0), Size = UDim2.new(0, 16, 0, 16), BorderSizePixel = 0, ZIndex = 9999, BackgroundColor3 = WHITE })
        Z.MouseImage = newEl("ImageLabel", { Parent = Z.MouseBackground.Instance, BorderColor3 = Color3.fromRGB(0, 0, 0), Image = ASSET.Cursor,
            BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), BorderSizePixel = 0, ZIndex = 9999, BackgroundColor3 = WHITE })
        Z.MouseImage:AddToTheme({ ImageColor3 = "Accent" })
        newEl("UIGradient", { Parent = Z.MouseImage.Instance, Rotation = 90, Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(99, 108, 117)) }) })
        if lib.CustomCursor then UserInputService.MouseIconEnabled = false else Z.MouseBackground.Instance.Visible = false end
        g.Items = Z

        local busy = false
        Z.Input:Connect("Focused", function()
            Z.Search:Tween(nil, { BackgroundTransparency = 0 })
            Z.SearchStroke:Tween(nil, { Transparency = 0 })
        end)
        Z.Input:Connect("FocusLost", function()
            Z.Search:Tween(nil, { BackgroundTransparency = 0.4 })
            Z.SearchStroke:Tween(nil, { Transparency = 0.4 })
        end)
        Z.Input:OnHover(function()
            Z.Search:ChangeItemTheme({ BackgroundColor3 = "HoveredElement", BorderColor3 = "Border" })
            Z.Search:Tween(nil, { BackgroundColor3 = lib.Theme.HoveredElement })
        end)
        Z.Input:OnHoverLeave(function()
            Z.Search:ChangeItemTheme({ BackgroundColor3 = "Background", BorderColor3 = "Border" })
            Z.Search:Tween(nil, { BackgroundColor3 = lib.Theme.Background })
        end)
        lib:Connect(RunService.RenderStepped, function()
            if not lib.CustomCursor then return end
            local m = UserInputService:GetMouseLocation()
            local inset = GuiService:GetGuiInset()
            Z.MouseBackground.Instance.Position = UDim2.new(0, m.X - 1, 0, m.Y - inset.Y + 2)
        end)

        local oldSizes = {}
        local filterToken = 0
        local function applyFilter()
            local items = lib.SearchItems[lib.CurrentPage]
            if not items then return end
            filterToken = filterToken + 1
            local token = filterToken
            local q = string.lower(Z.Input.Instance.Text)
            local info = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            for _, it in ipairs(items) do
                local el = it.Element
                if el.Instance and el.Instance.Parent then
                    if q == "" or string.find(string.lower(it.Name), q, 1, true) then
                        el.Instance.Visible = true
                        if oldSizes[el] then el:Tween(info, { Size = oldSizes[el] }) end
                    else
                        if not oldSizes[el] then oldSizes[el] = el.Instance.Size end
                        local os_ = oldSizes[el]
                        el:Tween(info, { Size = UDim2.new(os_.X.Scale, os_.X.Offset, 0, 0) })
                        task.delay(0.1, function()
                            if token == filterToken and el.Instance and el.Instance.Parent then el.Instance.Visible = false end
                        end)
                    end
                end
            end
        end
        Z.Input.Instance:GetPropertyChangedSignal("Text"):Connect(applyFilter)
        Z.Input:Connect("Focused", applyFilter)

        function g:SetOpen(open)
            if busy then return end
            g.IsOpen = open
            busy = true
            if open then Z.Window.Instance.Visible = true end
            local last = fadeTree(Z.Window.Instance, open, lib.FadeSpeed)
            local function finish()
                if lib.Destroyed then return end
                busy = false
                Z.Window.Instance.Visible = g.IsOpen
                if lib.CustomCursor then
                    Z.MouseBackground.Instance.Visible = g.IsOpen
                    UserInputService.MouseIconEnabled = not g.IsOpen
                end
            end
            if last then last.Tween.Completed:Once(finish) else finish() end
        end
        function g:Toggle() g:SetOpen(not g.IsOpen) end
        lib:Connect(UserInputService.InputBegan, function(input)
            if tostring(input.KeyCode) == lib.MenuKeybind or tostring(input.UserInputType) == lib.MenuKeybind then g:SetOpen(not g.IsOpen) end
        end)
        g:SetOpen(true)
        return setmetatable(g, WindowMT)
    end

    function lib:Page(opts)
        opts = opts or {}
        local g = { Window = self, Name = opt(opts, "Name", "name", "Page"), Columns = opt(opts, "Columns", "columns", 2),
            SubPages = opt(opts, "SubPages", "subpages", false) }
        lib.SearchItems[g] = {}
        local P = Q.WindowPage({ Name = g.Name, ContentHolder = g.Window.Items.Content, Stack = g.Window.Pages, Parent = g.Window.Items.Pages,
            Columns = g.Columns, SubPages = g.SubPages, FadeTime = g.Window.FadeTime, Window = g.Window })
        return setmetatable(P, lib.Pages)
    end
    lib.Pages.__index = lib.Pages
    function lib.Pages.SubPage(self, opts)
        opts = opts or {}
        local g = { Window = self.Window, Page = self, Name = opt(opts, "Name", "name", "SubPage"), Columns = opt(opts, "Columns", "columns", 2) }
        local P = Q.WindowSubPage({ Page = g.Page, Name = g.Name, Columns = g.Columns, Window = g.Page.Window })
        return setmetatable(P, lib.Pages)
    end
    function lib.Pages.Section(self, w)
        w = w or {}
        local W = { Window = self.Window, Page = self, Name = opt(w, "Name", "name", "Section"), Side = opt(w, "Side", "side", 1), Items = {} }
        local P = {}
        P.Section = newEl("Frame", { Parent = W.Page.ColumnsData[W.Side].Instance, Size = UDim2.new(1, 0, 0, 25), BorderColor3 = Color3.fromRGB(42, 49, 45),
            BorderSizePixel = 2, AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Color3.fromRGB(20, 24, 21), Transparency = 0 })
        P.Section:AddToTheme({ BackgroundTransparency = "InlineTransparency", BackgroundColor3 = "Inline", BorderColor3 = "Outline" })
        P.Section:Border("Border")
        P.Liner = newEl("Frame", { Parent = P.Section.Instance, BorderColor3 = Color3.fromRGB(0, 0, 0), Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(202, 243, 255) })
        P.Liner:AddToTheme({ BackgroundColor3 = "Accent" })
        P.Glow = newEl("Frame", { Parent = P.Section.Instance, BorderColor3 = Color3.fromRGB(0, 0, 0), Size = UDim2.new(1, 0, 0, 15), BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(202, 243, 255) })
        P.Glow:AddToTheme({ BackgroundColor3 = "Accent" })
        newEl("UIGradient", { Parent = P.Glow.Instance, Rotation = 90, Transparency = GLOW })
        P.Text = text(P.Section, W.Name, { Size = UDim2.new(0, 0, 0, 15), Position = UDim2.new(0, 6, 0, 5), AutomaticSize = Enum.AutomaticSize.X })
        newEl("UIPadding", { Parent = P.Section.Instance, PaddingBottom = UDim.new(0, 8) })
        P.Content = newEl("Frame", { Parent = P.Section.Instance, BorderColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 1,
            Position = UDim2.new(0, 10, 0, 26), Size = UDim2.new(1, -20, 0, 0), BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = WHITE })
        newEl("UIListLayout", { Parent = P.Content.Instance, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
        W.Items = P
        return setmetatable(W, lib.Sections)
    end

    ---------------------------------------------------------------- Section methods
    local S = lib.Sections
    S.__index = S
    local function noop() end
    local function hide(ctrl, w) if w and w.Visible == false then ctrl:SetVisibility(false) end end

    function S:Toggle(w)
        yieldElement()
        w = w or {}
        local W = { Window = self.Window, Page = self.Page, Section = self, Name = opt(w, "Name", "name", "Toggle"), Tooltip = opt(w, "ToolTip", "tooltip", nil),
            Flag = opt(w, "Flag", "flag", nil) or lib:NextFlag(), Default = opt(w, "Default", "default", false), Callback = opt(w, "Callback", "callback", noop) }
        local Z, g = Q.Toggle({ Name = W.Name, Parent = W.Section.Items.Content, Tooltip = W.Tooltip, Flag = W.Flag, Default = W.Default, Page = W.Page, Callback = W.Callback })
        function Z:Colorpicker(b)
            b = b or {}
            return Q.Colorpicker({ Parent = g.SubElements, Pages = true, Page = W.Page, Flag = opt(b, "Flag", "flag", nil) or lib:NextFlag(),
                Default = opt(b, "Default", "default", Color3.fromRGB(255, 255, 255)), Alpha = opt(b, "Alpha", "alpha", 0), Callback = opt(b, "Callback", "callback", noop) })
        end
        function Z:Keybind(b)
            b = b or {}
            return Q.Keybind({ Name = W.Name, Parent = g.SubElements, Page = W.Page, Flag = opt(b, "Flag", "flag", nil) or lib:NextFlag(),
                Default = opt(b, "Default", "default", Enum.KeyCode.RightShift), Mode = opt(b, "Mode", "mode", "Toggle"), Callback = opt(b, "Callback", "callback", noop) })
        end
        function Z:Settings(b)
            b = b or {}
            local pop = { IsOpen = false, Sections = {} }
            local btn = newEl("TextButton", { Parent = g.SubElements.Instance, FontFace = lib.Font, TextColor3 = Color3.fromRGB(235, 235, 235), Text = "",
                AutoButtonColor = false, Size = UDim2.new(0, 15, 0, 15), BackgroundTransparency = 1, BorderSizePixel = 0, BorderColor3 = Color3.fromRGB(0, 0, 0), BackgroundColor3 = WHITE })
            local gear = newEl("ImageLabel", { Parent = btn.Instance, Image = ASSET.Gear, ImageColor3 = lib.Theme.Text, BackgroundTransparency = 1, ImageTransparency = 0.4,
                Size = UDim2.new(1, 0, 1, 0), BorderSizePixel = 0, BorderColor3 = Color3.fromRGB(0, 0, 0), BackgroundColor3 = WHITE })
            gear:AddToTheme({ ImageColor3 = "Text" })
            local frame = newEl("TextButton", { Parent = lib.UnusedHolder.Instance, Size = UDim2.new(0, 180, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                BorderColor3 = Color3.fromRGB(12, 12, 12), BorderSizePixel = 2, BackgroundColor3 = Color3.fromRGB(14, 17, 15), Visible = false, Text = "", AutoButtonColor = false })
            frame:AddToTheme({ BackgroundTransparency = "BackgroundTransparency", BackgroundColor3 = "Background", BorderColor3 = "Border" })
            outlineStroke(frame)
            local head = newEl("Frame", { Parent = frame.Instance, Size = UDim2.new(1, 0, 0, 20), BorderSizePixel = 0, BorderColor3 = Color3.fromRGB(0, 0, 0), BackgroundColor3 = Color3.fromRGB(20, 23, 20) })
            head:AddToTheme({ BackgroundTransparency = "InlineTransparency", BackgroundColor3 = "Inline" })
            local line = newEl("Frame", { Parent = head.Instance, Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0,
                BorderColor3 = Color3.fromRGB(0, 0, 0), BackgroundColor3 = Color3.fromRGB(202, 243, 255) })
            line:AddToTheme({ BackgroundColor3 = "Accent" })
            text(head, W.Name, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.new(1, -8, 0, 12), TextXAlignment = Enum.TextXAlignment.Left })
            local content = newEl("Frame", { Parent = frame.Instance, BackgroundTransparency = 1, Position = UDim2.new(0, 8, 0, 26), Size = UDim2.new(1, -16, 0, 0),
                BorderSizePixel = 0, BorderColor3 = Color3.fromRGB(0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = WHITE })
            newEl("UIListLayout", { Parent = content.Instance, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
            newEl("UIPadding", { Parent = content.Instance, PaddingBottom = UDim.new(0, 8) })
            local state = { Busy = false }
            function pop:SetOpen(open)
                if state.Busy then return end
                pop.IsOpen = open
                state.Busy = true
                if open then
                    frame.Instance.Visible = true
                    frame.Instance.Parent = lib.Holder.Instance
                    frame.Instance.Position = UDim2.new(0, btn.Instance.AbsolutePosition.X, 0, btn.Instance.AbsolutePosition.Y + btn.Instance.AbsoluteSize.Y + 5)
                    for other in pairs(lib.OpenFrames) do if other ~= pop then other:SetOpen(false) end end
                    lib.OpenFrames[pop] = pop
                    popups[frame] = true
                    gear:ChangeItemTheme({ ImageColor3 = "Accent" })
                    gear:Tween(nil, { ImageColor3 = lib.Theme.Accent, ImageTransparency = 0 })
                else
                    lib.OpenFrames[pop] = nil
                    popups[frame] = nil
                    gear:ChangeItemTheme({ ImageColor3 = "Text" })
                    gear:Tween(nil, { ImageColor3 = lib.Theme.Text, ImageTransparency = 0.4 })
                end
                popupToggle(state, frame, open, function()
                    frame.Instance.Visible = pop.IsOpen
                    frame.Instance.Parent = (not pop.IsOpen) and lib.UnusedHolder.Instance or lib.Holder.Instance
                end)
            end
            lib:Connect(UserInputService.InputBegan, function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    if not pop.IsOpen then return end
                    if mouseOver(frame) then return end
                    if anyPopupHovered(frame) then return end
                    for other in pairs(lib.OpenFrames) do if other ~= pop then return end end
                    pop:SetOpen(false)
                end
            end)
            btn:Connect("MouseButton1Down", function() pop:SetOpen(not pop.IsOpen) end)
            btn:OnHover(function() if not pop.IsOpen then gear:Tween(nil, { ImageColor3 = lib.Theme.PlaceholderText }) end end)
            btn:OnHoverLeave(function() if not pop.IsOpen then gear:Tween(nil, { ImageColor3 = lib.Theme.Text }) end end)
            local inner = setmetatable({ Window = W.Window, Page = W.Page, Items = { Content = content } }, lib.Sections)
            local K = {}
            for _, m in ipairs({ "Toggle", "Slider", "Dropdown", "Label", "Textbox", "Button" }) do
                K[m] = function(_, ...) return inner[m](inner, ...) end
            end
            return K
        end
        hide(Z, w)
        return Z
    end

    function S:Button(w)
        yieldElement()
        local P = Q.Button({ Parent = self.Items.Content, Page = self.Page })
        hide(P, w)
        return P
    end

    function S:Slider(w)
        yieldElement()
        w = w or {}
        local W = { Name = opt(w, "Name", "name", "Slider"), Flag = opt(w, "Flag", "flag", nil) or lib:NextFlag(), Min = opt(w, "Min", "min", 0),
            Decimals = opt(w, "Decimals", "decimals", 1), Suffix = opt(w, "Suffix", "suffix", ""), ToolTip = opt(w, "ToolTip", "tooltip", nil),
            Max = opt(w, "Max", "max", 100), Default = opt(w, "Default", "default", 0), Multi = opt(w, "Multi", "multi", false), Callback = opt(w, "Callback", "callback", noop) }
        assert(W.Min <= W.Max, "Slider Min must be <= Max")
        local P, Z = Q.Slider({ Name = W.Name, Parent = self.Items.Content, Flag = W.Flag, Min = W.Min, Page = self.Page, Decimals = W.Decimals,
            Suffix = W.Suffix, Max = W.Max, Default = W.Default, Multi = W.Multi, Callback = W.Callback })
        if W.ToolTip then Z.Slider:Tooltip({ Text = W.ToolTip.Name, Description = W.ToolTip.Description }) end
        registerSearch(self.Page, Z.Slider, W.Name)
        hide(P, w)
        return P
    end

    function S:Dropdown(w)
        yieldElement()
        w = w or {}
        local W = { Name = opt(w, "Name", "name", "Dropdown"), Flag = opt(w, "Flag", "flag", nil) or lib:NextFlag(), Items = opt(w, "Items", "items", {}),
            Default = opt(w, "Default", "default", nil), ToolTip = opt(w, "ToolTip", "tooltip", nil), Multi = opt(w, "Multi", "multi", false), Callback = opt(w, "Callback", "callback", noop) }
        local P, Z = Q.Dropdown({ Name = W.Name, Parent = self.Items.Content, Flag = W.Flag, Items = W.Items, Page = self.Page, Default = W.Default, Multi = W.Multi, Callback = W.Callback })
        if W.ToolTip then Z.Dropdown:Tooltip({ Text = W.ToolTip.Name, Description = W.ToolTip.Description }) end
        registerSearch(self.Page, Z.Dropdown, W.Name)
        hide(P, w)
        return P
    end

    function S:Label(name, tip)
        yieldElement()
        local Zn = name or "Label"
        local w, K = Q.Label({ Name = Zn, Parent = self.Items.Content, Page = self.Page })
        if tip then K.Label:Tooltip({ Text = tip.Name, Description = tip.Description }) end
        local page = self.Page
        function w:Colorpicker(c)
            c = c or {}
            local p = Q.Colorpicker({ Parent = K.SubElements, Pages = true, Page = page, Flag = opt(c, "Flag", "flag", nil) or lib:NextFlag(),
                Default = opt(c, "Default", "default", Color3.fromRGB(255, 255, 255)), Alpha = opt(c, "Alpha", "alpha", 0), Callback = opt(c, "Callback", "callback", noop) })
            if c.Visible == false then w:SetVisibility(false) end
            return p
        end
        function w:Keybind(c)
            c = c or {}
            local p = Q.Keybind({ Name = Zn, Parent = K.SubElements, Page = page, Flag = opt(c, "Flag", "flag", nil) or lib:NextFlag(),
                Default = opt(c, "Default", "default", Enum.KeyCode.RightShift), Mode = opt(c, "Mode", "mode", "Toggle"), Callback = opt(c, "Callback", "callback", noop) })
            if c.Visible == false then p:SetVisibility(false) end
            return p
        end
        registerSearch(self.Page, K.Label, Zn)
        return w
    end

    function S:Textbox(w)
        yieldElement()
        w = w or {}
        local W = { Name = opt(w, "Name", "name", "Textbox"), Flag = opt(w, "Flag", "flag", nil) or lib:NextFlag(), Default = opt(w, "Default", "default", ""),
            Numeric = opt(w, "Numeric", "numeric", false), Finished = opt(w, "Finished", "finished", false), Placeholder = opt(w, "Placeholder", "placeholder", "..."),
            ToolTip = opt(w, "ToolTip", "tooltip", nil), Callback = opt(w, "Callback", "callback", noop) }
        local P, Z = Q.Textbox({ Name = W.Name, Placeholder = W.Placeholder, Parent = self.Items.Content, Flag = W.Flag, Page = self.Page, Default = W.Default,
            Numeric = W.Numeric, Finished = W.Finished, Callback = W.Callback })
        if W.ToolTip then Z.Textbox:Tooltip({ Text = W.ToolTip.Name, Description = W.ToolTip.Description }) end
        registerSearch(self.Page, Z.Textbox, W.Name)
        hide(P, w)
        return P
    end

    function S:Searchbox(w)
        yieldElement()
        w = w or {}
        local W = { Name = opt(w, "Name", "name", "Searchbox"), Flag = opt(w, "Flag", "flag", nil) or lib:NextFlag(), Items = opt(w, "Items", "items", {}),
            Default = opt(w, "Default", "default", nil), Multi = opt(w, "Multi", "multi", false), Callback = opt(w, "Callback", "callback", noop) }
        local P, Z = Q.Searchbox({ Parent = self.Items.Content, Flag = W.Flag, Items = W.Items, Page = self.Page, Default = W.Default, Multi = W.Multi, Callback = W.Callback })
        registerSearch(self.Page, Z.Listbox, W.Name)
        hide(P, w)
        return P
    end

    ---------------------------------------------------------------- Playerlist (UI only)
    -- Game-specific stat lines were removed from the source; supply options.InfoProvider(player) -> string? instead.
    function lib.Pages.Playerlist(self, opts)
        opts = opts or {}
        local g = { Window = self.Window, Page = self, CurrentPlayer = nil, SearchQuery = "", Players = {}, Buttons = {}, Statuses = {} }
        local P = {}
        local layout = g.Page.Items.Page.Instance:FindFirstChildOfClass("UIListLayout")
        if layout then layout:Destroy() end
        P.Playerlist = newEl("Frame", { Parent = g.Page.Items.Page.Instance, Position = UDim2.new(0, 0, 0, 1), BorderColor3 = Color3.fromRGB(42, 49, 45),
            Size = UDim2.new(1, 0, 0, 460), BorderSizePixel = 2, BackgroundColor3 = Color3.fromRGB(20, 24, 21), Transparency = 0 })
        P.Playerlist:AddToTheme({ BackgroundTransparency = "InlineTransparency", BackgroundColor3 = "Inline", BorderColor3 = "Outline" })
        local function plStroke(el, themed)
            local s = newEl("UIStroke", { Parent = el.Instance, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter,
                Color = Color3.fromRGB(202, 243, 255), Thickness = 1 })
            s:AddToTheme(themed)
        end
        plStroke(P.Playerlist, { Transparency = "BorderTransparency", Color = "Border" })
        P.SearchContainer = newEl("Frame", { Parent = P.Playerlist.Instance, Position = UDim2.new(0, 8, 0, 8), BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, -16, 0, 30), BorderSizePixel = 2, BackgroundColor3 = Color3.fromRGB(14, 17, 15) })
        P.SearchContainer:AddToTheme({ BackgroundTransparency = "BackgroundTransparency", BackgroundColor3 = "Background", BorderColor3 = "Border" })
        plStroke(P.SearchContainer, { Transparency = "OutlineTransparency", Color = "Outline" })
        P.SearchBox = newEl("TextBox", { Parent = P.SearchContainer.Instance, FontFace = lib.Font, TextColor3 = Color3.fromRGB(235, 235, 235), BorderColor3 = Color3.fromRGB(0, 0, 0),
            Text = "", PlaceholderText = "Search players...", PlaceholderColor3 = Color3.fromRGB(150, 150, 150), BackgroundTransparency = 1, Size = UDim2.new(1, -10, 1, -4),
            Position = UDim2.new(0, 5, 0, 2), BorderSizePixel = 0, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, BackgroundColor3 = WHITE })
        P.SearchBox:AddToTheme({ TextColor3 = "Text" })
        P.RealPlayerlist = newEl("Frame", { Parent = P.Playerlist.Instance, Position = UDim2.new(0, 8, 0, 46), BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, -16, 0, 175), BorderSizePixel = 2, BackgroundColor3 = Color3.fromRGB(14, 17, 15) })
        P.RealPlayerlist:AddToTheme({ BackgroundTransparency = "BackgroundTransparency", BackgroundColor3 = "Background", BorderColor3 = "Border" })
        plStroke(P.RealPlayerlist, { Transparency = "OutlineTransparency", Color = "Outline" })
        P.PlayerHolder = newEl("ScrollingFrame", { Parent = P.RealPlayerlist.Instance, Active = true, AutomaticCanvasSize = Enum.AutomaticSize.Y, BorderSizePixel = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0), ScrollBarImageColor3 = Color3.fromRGB(202, 243, 255), MidImage = ASSET.PlayerScrollbar, BorderColor3 = Color3.fromRGB(0, 0, 0),
            ScrollBarThickness = 2, Size = UDim2.new(1, -16, 1, -8), BackgroundTransparency = 1, Position = UDim2.new(0, 8, 0, 4), BottomImage = ASSET.PlayerScrollbar,
            TopImage = ASSET.PlayerScrollbar, BackgroundColor3 = WHITE })
        P.PlayerHolder:AddToTheme({ ScrollBarImageColor3 = "Accent" })
        newEl("UIListLayout", { Parent = P.PlayerHolder.Instance, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder })
        newEl("UIPadding", { Parent = P.PlayerHolder.Instance, PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2), PaddingRight = UDim.new(0, 12), PaddingLeft = UDim.new(0, 2) })
        P.PlayerAvatar = newEl("ImageLabel", { Parent = P.Playerlist.Instance, BorderColor3 = Color3.fromRGB(0, 0, 0), AnchorPoint = Vector2.new(0, 1), Image = ASSET.NoAvatar,
            BackgroundTransparency = 1, Position = UDim2.new(0, 8, 1, -75), Size = UDim2.new(0, 65, 0, 65), BorderSizePixel = 0, BackgroundColor3 = WHITE })
        P.PlayerInfo = text(P.Playerlist, "???", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 0, 15), Position = UDim2.new(0, 80, 1, -143), ZIndex = 2,
            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top })

        function g:FilterPlayers()
            local q = string.lower(g.SearchQuery)
            for name, o in pairs(g.Players) do
                o.PlayerButton.Instance.Visible = q == "" or string.find(string.lower(name), q, 1, true) ~= nil
                    or (o.Player.DisplayName ~= nil and string.find(string.lower(o.Player.DisplayName), q, 1, true) ~= nil)
            end
        end
        function g:AddButton(b)
            b = b or {}
            local d, o = {}, {}
            local idx = #g.Buttons
            o.NewButton = elementFrame("TextButton", { Parent = P.Playerlist.Instance, FontFace = lib.Font, TextColor3 = Color3.fromRGB(0, 0, 0), Text = "",
                AutoButtonColor = false, Size = UDim2.new(0, 120, 0, 20), Position = UDim2.new(0, 8 + (idx % 4) * 126, 0, 410 + math.floor(idx / 4) * 26), TextSize = 14 })
            o.Text = text(o.NewButton, b.Name, { Size = UDim2.new(1, 0, 1, 0) })
            function d:Press()
                o.NewButton:ChangeItemTheme({ BackgroundColor3 = "Accent", BorderColor3 = "Border" })
                o.NewButton:Tween(nil, { BackgroundColor3 = lib.Theme.Accent })
                if g.Player then lib:SafeCall(b.Callback, g.Player) else lib:Notification("Error", "Select a player first.", 5) end
                task.wait(0.1)
                if lib.Destroyed then return end
                o.NewButton:ChangeItemTheme({ BackgroundColor3 = "Element", BorderColor3 = "Border" })
                o.NewButton:Tween(nil, { BackgroundColor3 = lib.Theme.Element })
            end
            registerSearch(b.Page, o.NewButton, b.Name)
            hoverElement(o.NewButton, o.NewButton)
            o.NewButton:Connect("MouseButton1Down", function() d:Press() end)
            table.insert(g.Buttons, d)
            return d
        end
        P.SearchBox:Connect("Changed", function(prop)
            if prop == "Text" then g.SearchQuery = P.SearchBox.Instance.Text g:FilterPlayers() end
        end)
        local _, X = Q.Dropdown({ Parent = P.Playerlist, Name = "Status", Flag = "PlayerlistStatus", Items = { "Neutral", "Priority", "Friendly" }, Default = "Neutral",
            Multi = false, Callback = function(v)
                if g.Player and g.Players[g.Player.Name] then
                    local row = g.Players[g.Player.Name].PlayerStatus
                    if v == "Priority" then row:Tween(nil, { TextColor3 = Color3.fromRGB(235, 76, 48) }) row.Instance.Text = "Priority"
                    elseif v == "Friendly" then row:Tween(nil, { TextColor3 = Color3.fromRGB(134, 235, 56) }) row.Instance.Text = "Friendly"
                    else row:Tween(nil, { TextColor3 = lib.Theme.Text }) row.Instance.Text = "Neutral" end
                    g.Statuses[g.Player.Name] = row.Instance.Text
                end
            end })
        X.Dropdown.Instance.AnchorPoint = Vector2.new(1, 1)
        X.Dropdown.Instance.Position = UDim2.new(1, -8, 1, -90)
        X.Dropdown.Instance.Size = UDim2.new(0, 200, 0, 40)

        function g:Add(plr)
            local i = {}
            i.NewPlayer = newEl("TextButton", { Parent = P.PlayerHolder.Instance, FontFace = lib.Font, TextColor3 = Color3.fromRGB(0, 0, 0), BorderColor3 = Color3.fromRGB(0, 0, 0),
                Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20), BorderSizePixel = 0, TextSize = 14, BackgroundColor3 = WHITE })
            i.NewPlayer:AddToTheme({ TextColor3 = "Text" })
            i.Name = text(i.NewPlayer, plr.DisplayName .. (plr.DisplayName ~= plr.Name and (" - (@" .. plr.Name .. ")") or ""),
                { TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(0.3499999940395355, 0, 0, 15) }, true)
            local teamName = plr.Team and plr.Team.Name or "None"
            local teamColor = plr.TeamColor and BrickColor.new(tostring(plr.TeamColor)).Color or Color3.new(1, 1, 1)
            i.Team = newEl("TextLabel", { Parent = i.NewPlayer.Instance, FontFace = lib.Font, TextColor3 = teamColor, BorderColor3 = Color3.fromRGB(0, 0, 0), Text = teamName,
                AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 1, Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.new(0.3499999940395355, 0, 0, 15),
                BorderSizePixel = 0, TextSize = 9, BackgroundColor3 = WHITE })
            i.Status = newEl("TextLabel", { Parent = i.NewPlayer.Instance, FontFace = lib.Font, TextColor3 = Color3.fromRGB(235, 235, 235), BorderColor3 = Color3.fromRGB(0, 0, 0),
                Text = "Neutral", Size = UDim2.new(0.3499999940395355, 0, 0, 15), BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Right,
                Position = UDim2.new(0.6499999761581421, 0, 0, 0), BorderSizePixel = 0, TextSize = 9, BackgroundColor3 = WHITE })
            i.Liner = newEl("Frame", { Parent = i.NewPlayer.Instance, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -1), BorderColor3 = Color3.fromRGB(0, 0, 0),
                Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(42, 49, 45) })
            i.Liner:AddToTheme({ BackgroundTransparency = "OutlineTransparency", BackgroundColor3 = "Outline" })
            if plr == player then
                i.Status.Instance.TextColor3 = lib.Theme.Accent
                i.Status.Instance.Text = "LocalPlayer"
                i.Status:AddToTheme({ TextColor3 = "Accent" })
            end
            local d = { Name = plr.Name, Selected = false, PlayerButton = i.NewPlayer, PlayerName = i.Name, PlayerTeam = i.Team, PlayerStatus = i.Status, Player = plr }
            function d:Toggle(s)
                if s == "Active" then
                    i.Name:ChangeItemTheme({ TextColor3 = "Accent" })
                    i.Name:Tween(nil, { TextColor3 = lib.Theme.Accent })
                else
                    i.Name:ChangeItemTheme({ TextColor3 = "Text" })
                    i.Name:Tween(nil, { TextColor3 = lib.Theme.Text })
                end
            end
            function d:Set()
                d.Selected = not d.Selected
                if d.Selected then
                    g.Player = d.Player
                    for _, o in pairs(g.Players) do o.Selected = false o:Toggle("Inactive") end
                    d.Selected = true
                    d:Toggle("Active")
                    local info = g.Player.DisplayName .. (g.Player.DisplayName ~= g.Player.Name and (" - (@" .. g.Player.Name .. ") - ") or " - ")
                        .. tostring(g.Player.UserId) .. "\n" .. "Account Age: " .. tostring(g.Player.AccountAge) .. " days"
                    if type(opts.InfoProvider) == "function" then
                        local ok, extra = pcall(opts.InfoProvider, g.Player)
                        if ok and type(extra) == "string" and extra ~= "" then info = info .. "\n" .. extra end
                    end
                    P.PlayerInfo.Instance.Text = info
                    local selected = g.Player
                    task.spawn(function()
                        local img = thumbnail(selected.UserId)
                        if not lib.Destroyed and g.Player == selected then P.PlayerAvatar.Instance.Image = img end
                    end)
                else
                    g.Player = nil
                    d:Toggle("Inactive")
                    P.PlayerAvatar.Instance.Image = ASSET.NoAvatar
                    P.PlayerInfo.Instance.Text = "None"
                end
                if opts.Callback then lib:SafeCall(opts.Callback, g.Player, d.PlayerStatus.Instance.Text, d.PlayerTeam.Instance.Text) end
            end
            i.NewPlayer:Connect("MouseButton1Down", function() d:Set() end)
            g.Players[plr.Name] = d
            g:FilterPlayers()
            return d
        end
        function g:Remove(name)
            if g.Players[name] then g.Players[name].PlayerButton:Clean() end
            g.Players[name] = nil
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= player then g:Add(plr) end
        end
        lib:Connect(Players.PlayerRemoving, function(plr) if g.Players[plr.Name] then g:Remove(plr.Name) end end)
        lib:Connect(Players.PlayerAdded, function(plr) g:Add(plr) end)
        return g
    end

    ---------------------------------------------------------------- Config / theme serialization
    function lib:GetConfig()
        local out = {}
        pcall(function()
            for k, v in pairs(lib.Flags) do
                if type(v) == "table" and v.Key then out[k] = { Key = tostring(v.Key), Mode = v.Mode }
                elseif type(v) == "table" and v.Color then out[k] = { Color = "#" .. v.Color, Alpha = v.Alpha }
                else out[k] = v end
            end
        end)
        return HttpService:JSONEncode(out)
    end
    local function applyFlags(json, themeOnly)
        local data = HttpService:JSONDecode(json)
        local ok, err = pcall(function()
            for k, v in pairs(data) do
                local setter = lib.SetFlags[k]
                if setter and v ~= lib.Flags[k] then
                    if type(v) == "table" and v.Key and not themeOnly then setter(v)
                    elseif type(v) == "table" and v.Color then setter(v.Color, v.Alpha)
                    else setter(v) end
                end
            end
        end)
        task.wait(lib.Tween.Time + 0.05)
        for k, v in pairs(lib.Theme) do lib:ChangeTheme(k, v) end
        return ok, err
    end
    function lib:LoadConfig(json) return applyFlags(json, false) end
    function lib:GetTheme()
        local out = {}
        pcall(function()
            for k, v in pairs(lib.Flags) do
                if type(v) == "table" and v.Color and string.find(k, "Theme") then out[k] = { Color = "#" .. v.Color, Alpha = v.Alpha } end
            end
            out.BackgroundID = lib.Flags.BackgroundID
        end)
        return HttpService:JSONEncode(out)
    end
    function lib:LoadTheme(json) return applyFlags(json, true) end

    -- Optional persistence adapter (executor file APIs are NOT used by default)
    local function listNames(folder)
        local pers = lib.Persistence
        if not pers or type(pers.List) ~= "function" then return {} end
        local ok, files = pcall(pers.List, folder)
        if not ok then return {} end
        local names = {}
        for i, f in ipairs(files) do
            local s = string.gsub(string.gsub(f, "\\", "/"), "^.*/", "")
            names[i] = s
        end
        return names
    end
    local function refreshList(folder, searchbox)
        if not searchbox then return end
        local names = listNames(folder)
        local current = {}
        for name in pairs(searchbox.Options) do table.insert(current, name) end
        table.sort(current)
        local sorted = table.clone(names)
        table.sort(sorted)
        local changed = #sorted ~= #current
        if not changed then for i = 1, #sorted do if sorted[i] ~= current[i] then changed = true break end end end
        if changed then searchbox:Refresh(names) end
    end
    function lib:RefreshConfigsList(searchbox) refreshList(lib.Folders.Configs, searchbox) end
    function lib:RefreshThemesList(searchbox) refreshList(lib.Folders.Themes, searchbox) end
    function lib:DeleteConfig(name)
        local p = lib.Persistence
        if p and p.Delete then p.Delete(lib.Folders.Configs .. "/" .. name) end
    end
    function lib:DeleteTheme(name)
        local p = lib.Persistence
        if p and p.Delete then p.Delete(lib.Folders.Themes .. "/" .. name) end
    end

    ---------------------------------------------------------------- teardown
    function lib:Unload()
        if lib.Destroyed then return end
        lib.Destroyed = true
        for _, rec in ipairs(connections) do
            if rec.Connection then pcall(function() rec.Connection:Disconnect() end) end
        end
        table.clear(connections)
        for _, th in ipairs(threads) do pcall(task.cancel, th) end
        table.clear(threads)
        for tw in pairs(tweens) do pcall(function() tw:Cancel() end) end
        lib.Holder:Clean()
        lib.UnusedHolder:Clean()
        UserInputService.MouseIconEnabled = true
    end
    lib.Destroy = lib.Unload

    return lib
end

return Library
