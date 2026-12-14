--[[
    ╔══════════════════════════════════════════════════════════════════════╗
    ║  Unnamed Enhancements — UI Library                                   ║
    ║  Standalone build of the menu UI taken from the "Unnamed             ║
    ║  Enhancements" script (Linoria-style library).                       ║
    ╚══════════════════════════════════════════════════════════════════════╝

    Credits / notice kept from the source script
      • Original script : Unnamed Enhancements  (discord.gg/H898XfAMH5)
      • Deobfuscated by : d85h
      • The source notice says: released for free, don't resell it or claim
        it as your own, keep the notice + original credits intact.
        This file only re-packages the UI part of that script as a library.
      • UI base: Linoria Library lineage (wally / Inori / violin-suzutsuki …)

    Usage
        local Library = loadstring(readfile('UE_Library.lua'))()
        -- or:  local Library = loadstring(game:HttpGet('<raw url>'))()

        local Window = Library:CreateWindow{
            Title = 'Unnamed Enhancements',
            Version = 'Rivals',
            Center = true,
            AutoShow = true,
            TabPadding = 1,
            DontFade = true,
            MenuFadeTime = 0.2,
            Size = UDim2.fromOffset(550, 650),
        }
        local Tab = Window:AddTab('main')
        local Box = Tab:AddLeftGroupbox('example')
        Box:AddToggle('MyToggle', { Text = 'hello', Default = false })
        Library:BuildSettingsTab(Window:AddTab('settings'))

    See UE_Library_Example.lua for a full demo of every element.
]]

local getgenv = getgenv or function() return _G end

-- ─────────────────────────────────────────────────────────────────────────
--  Prevent double load
-- ─────────────────────────────────────────────────────────────────────────
if getgenv().UE_LIBRARY then
    pcall(function()
        if getgenv().Library and getgenv().Library.Unload then
            getgenv().Library:Unload()
        end
    end)
end

-- ─────────────────────────────────────────────────────────────────────────
--  Small helpers (names kept from the source so the pasted code resolves)
-- ─────────────────────────────────────────────────────────────────────────
local function noop(...)
    return nil
end

local SILENT = getgenv().SILENT
local Blank

local aj, ak, al = 'Frame', 'OutlineColor', 'BindableEvent'
local frameClass, outlineColorProperty, eventClass = aj, ak, al

-- executor "base64" global fallback (used by SaveManager export / import)
local base64 = getgenv().base64
if type(base64) ~= 'table' or not base64.encode or not base64.decode then
    local alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
    local crypt_ = getgenv().crypt or (getgenv().syn and getgenv().syn.crypt)

    local function pureEncode(data)
        return ((data:gsub('.', function(x)
            local r, b = '', x:byte()
            for i = 8, 1, -1 do
                r = r .. (b % 2 ^ i - b % 2 ^ (i - 1) > 0 and '1' or '0')
            end
            return r
        end) .. '0000'):gsub('%d%d%d?%d?%d?%d?', function(x)
            if #x < 6 then
                return ''
            end
            local c = 0
            for i = 1, 6 do
                c = c + (x:sub(i, i) == '1' and 2 ^ (6 - i) or 0)
            end
            return alphabet:sub(c + 1, c + 1)
        end) .. ({ '', '==', '=' })[#data % 3 + 1])
    end

    local function pureDecode(data)
        data = string.gsub(data, '[^' .. alphabet .. '=]', '')
        return (data:gsub('.', function(x)
            if x == '=' then
                return ''
            end
            local r, f = '', (alphabet:find(x, 1, true) - 1)
            for i = 6, 1, -1 do
                r = r .. (f % 2 ^ i - f % 2 ^ (i - 1) > 0 and '1' or '0')
            end
            return r
        end):gsub('%d%d%d?%d?%d?%d?%d?%d?', function(x)
            if #x ~= 8 then
                return ''
            end
            local c = 0
            for i = 1, 8 do
                c = c + (x:sub(i, i) == '1' and 2 ^ (8 - i) or 0)
            end
            return string.char(c)
        end))
    end

    base64 = {
        encode = (crypt_ and crypt_.base64encode) or getgenv().base64_encode or (crypt_ and crypt_.base64 and crypt_.base64.encode) or pureEncode,
        decode = (crypt_ and crypt_.base64decode) or getgenv().base64_decode or (crypt_ and crypt_.base64 and crypt_.base64.decode) or pureDecode,
    }
end

-- shared state used by the pasted builders (was `rivals` in the source)
local rivals = { flag4 = false, v184 = nil }

-- (source lines 22337-22355)
local function removeRegistryEntry(ag, ah)
    if getmetatable(ag) ~= nil or getmetatable(ah) ~= nil then
        for ai = #ag, 1, -1 do
            if ag[ai] == ah then
                table.remove(ag, ai)
            end
        end

        return
    end

    local ai = table.find(ag, ah)

    while ai do
        table.remove(ag, ai)

        ai = table.find(ag, ah, ai)
    end
end

-- (source lines 22616-22628)
local function createPairIterator(ah, ai, ...)
    local aj = ah(function(...)
        ai()

        for aj, ak in ...do
            ai(true, aj, ak)
        end
    end)

    aj(...)

    return aj
end


local CommonCallbacks = {}

-- ─────────────────────────────────────────────────────────────────────────
--  Builders  (verbatim from the source, lines 14-8012)
-- ─────────────────────────────────────────────────────────────────────────
local Builders = {
    createMainColorGradientUpdater = function(a)
        return function()
            return ColorSequence.new{
                ColorSequenceKeypoint.new(0, a:GetDarkerColor(a.MainColor)),
                ColorSequenceKeypoint.new(1, a.MainColor),
            }
        end
    end,
    createWindowDragHandler = function(a, b, c, d, e, g, h)
        return function(j)
            if j.UserInputType == Enum.UserInputType.MouseButton1 or j.UserInputType == Enum.UserInputType.Touch then
                if a == true and b.CantDragForced == true then
                    return
                end

                local k = Vector2.new(c.X - d.AbsolutePosition.X, c.Y - d.AbsolutePosition.Y)

                if k.Y > (e or 40) then
                    return
                end

                while g:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                    d.Position = UDim2.new(0, c.X - k.X + (d.Size.X.Offset * d.AnchorPoint.X), 0, c.Y - k.Y + (d.Size.Y.Offset * d.AnchorPoint.Y))

                    h:Wait()
                end
            end
        end
    end,
    createSaturationValueDragHandler = function(a, b, c, d, e, g)
        return function(h)
            if a.IsDragging then
                return
            end
            if h.UserInputType == Enum.UserInputType.MouseButton1 or h.UserInputType == Enum.UserInputType.Touch then
                local j, k = true

                if h.UserInputType == Enum.UserInputType.Touch then
                    k = h.Changed:Connect(function()
                        if h.UserInputState == Enum.UserInputState.End then
                            j = false
                        end
                    end)
                end

                while j and ((h.UserInputType == Enum.UserInputType.MouseButton1 and b:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)) or h.UserInputType == Enum.UserInputType.Touch) do
                    local l, m, n, o, p, q = (h.UserInputType == Enum.UserInputType.MouseButton1) and c.X or h.Position.X, (h.UserInputType == Enum.UserInputType.MouseButton1) and c.Y or h.Position.Y, d.AbsolutePosition.X, d.AbsolutePosition.X + d.AbsoluteSize.X, d.AbsolutePosition.Y, d.AbsolutePosition.Y + d.AbsoluteSize.Y
                    local r, s = math.clamp(l, n, o), math.clamp(m, p, q)

                    e.Sat = (r - n) / (o - n)
                    e.Vib = 1 - ((s - p) / (q - p))

                    e:Display()
                    g:Wait()
                end

                if k then
                    k:Disconnect()
                end

                a:AttemptSave()
            end
        end
    end,
    createHueDragHandler = function(a, b, c, d, e, g)
        return function(h)
            if a.IsDragging then
                return
            end
            if h.UserInputType == Enum.UserInputType.MouseButton1 or h.UserInputType == Enum.UserInputType.Touch then
                local j, k = true

                if h.UserInputType == Enum.UserInputType.Touch then
                    k = h.Changed:Connect(function()
                        if h.UserInputState == Enum.UserInputState.End then
                            j = false
                        end
                    end)
                end

                while j and ((h.UserInputType == Enum.UserInputType.MouseButton1 and b:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)) or h.UserInputType == Enum.UserInputType.Touch) do
                    local m, n, o = (h.UserInputType == Enum.UserInputType.MouseButton1) and c.Y or h.Position.Y, d.AbsolutePosition.Y, d.AbsolutePosition.Y + d.AbsoluteSize.Y
                    local p = math.clamp(m, n, o)

                    e.Hue = ((p - n) / (o - n))

                    e:Display()
                    g:Wait()
                end

                if k then
                    k:Disconnect()
                end

                a:AttemptSave()
            end
        end
    end,
    createSlider = function(a, b, c, d, e, g, h)
        return function(j, k, m, n)
            assert(m.Default, 'AddSlider: Missing default value.')
            assert(m.Text, 'AddSlider: Missing slider text.')
            assert(m.Min, 'AddSlider: Missing minimum value.')
            assert(m.Max, 'AddSlider: Missing maximum value.')
            assert(m.Rounding, 'AddSlider: Missing rounding value.')

            local o, p, q = {}, {
                Value = m.Default,
                Min = m.Min,
                Max = m.Max,
                Rounding = m.Rounding,
                MaxSize = 232,
                Type = 'Slider',
                Callback = m.Callback or noop,
                Increment = m.Increment,
                Idx = k,
                ChangedFuncs = {},
                Parent = n,
            }, n and n.Outer or j.Container

            if not m.Compact then
                local r = g:CreateLabel{
                    Size = UDim2.new(1, 0, 0, 10),
                    Position = n and UDim2.new(1, 4, 0, -12) or UDim2.new(),
                    TextSize = 14,
                    Text = m.Text,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Bottom,
                    ZIndex = 5,
                    Parent = q,
                }

                table.insert(o, r)
                table.insert(o, j:AddBlank(3))
            end

            local r = n and n.HolderFrame or g:Create('Frame', {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -6, 0, 13),
                ZIndex = 5,
                Parent = q,
            })

            p.HolderFrame = r

            local s = n and n.Layout or g:Create('UIGridLayout', {
                CellSize = UDim2.fromScale(1, 1),
                CellPadding = UDim2.new(0, 6, 0, 0),
                FillDirection = Enum.FillDirection.Vertical,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = r,
            })

            p.Layout = s

            local t = g:Create('Frame', {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 5,
                Parent = r,
            })

            p.Frame = t

            local u = #r:GetChildren() - 1

            if u > 1 then
                local v = 6 * (u - 1) / u

                s.CellPadding = UDim2.new(0, if u % 2 == 1 then 7 else 6, 0, 0)
                s.CellSize = UDim2.new(1 / u, -v, 1, 0)
            end

            local v = g:Create('Frame', {
                BackgroundColor3 = Color3.new(0, 0, 0),
                BorderColor3 = Color3.new(0, 0, 0),
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 5,
                Parent = t,
            })

            v:GetPropertyChangedSignal'AbsoluteSize':Connect(function()
                p.MaxSize = v.AbsoluteSize.X - 2
            end)

            p.Outer = v

            g:AddToRegistry(v, {
                BorderColor3 = 'Black',
            })

            local x = g:Create('Frame', {
                BackgroundColor3 = g.MainColor,
                BorderColor3 = g.OutlineColor,
                BorderMode = Enum.BorderMode.Inset,
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 6,
                Parent = v,
            })

            g:AddToRegistry(x, {
                BackgroundColor3 = 'MainColor',
                BorderColor3 = 'OutlineColor',
            })

            local y = g:Create('Frame', {
                BackgroundColor3 = g.AccentColor,
                BorderColor3 = g.AccentColorDark,
                Size = UDim2.new(0, 0, 1, 0),
                ZIndex = 7,
                Parent = x,
            })

            g:AddToRegistry(y, {
                BackgroundColor3 = 'AccentColor',
                BorderColor3 = 'AccentColorDark',
            })

            local z = g:Create('Frame', {
                BackgroundColor3 = g.AccentColor,
                BorderSizePixel = 0,
                Position = UDim2.new(1, 0, 0, 0),
                Size = UDim2.new(0, 1, 1, 0),
                ZIndex = 8,
                Parent = y,
            })

            g:AddToRegistry(z, {
                BackgroundColor3 = 'AccentColor',
            })

            local A = g:CreateLabel{
                Size = UDim2.new(1, 0, 1, 0),
                TextSize = 14,
                Text = 'Infinite',
                ZIndex = 9,
                Parent = x,
            }

            g:OnHighlight(v, v, {
                BorderColor3 = 'AccentColor',
            }, {
                BorderColor3 = 'Black',
            })

            if type(m.Tooltip) == 'string' then
                g:AddToolTip(m.Tooltip, v)
            end

            local B

            function p.UpdateColors(C)
                y.BackgroundColor3 = g.AccentColor
                y.BorderColor3 = g.AccentColorDark
            end
            function p.Display(C)
                local D = m.Suffix or ''

                if m.Compact then
                    A.Text = m.Text .. ': ' .. p.Value .. D
                elseif m.HideMax then
                    A.Text = string.format('%s', p.Value .. D)
                else
                    A.Text = string.format('%s/%s', p.Value .. D, p.Max .. D)
                end

                local E = g:MapValue(p.Value, p.Min, p.Max, 0, 1)

                if B then
                    B:Cancel()
                end

                B = c:Create(y, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Size = UDim2.new(E, 0, 1, 0),
                })

                B:Play()

                z.Visible = not (E == 1 or E == 0)
            end
            function p.OnChanged(C, D)
                table.insert(p.ChangedFuncs, D)
                D(p.Value)
            end

            local function roundValue(C)
                if p.Increment then
                    return tonumber(string.format('%.10f', math.round(C / p.Increment) * p.Increment))
                elseif p.Rounding == 0 then
                    return math.floor(C)
                end

                return tonumber(string.format('%.' .. p.Rounding .. 'f', C))
            end

            function p.GetValueFromXOffset(C, D)
                return roundValue(g:MapValue(D, 0, p.MaxSize, p.Min, p.Max)) + 0
            end
            function p.Remove(C)
                for D, E in o do
                    E:Destroy()
                end

                a[k] = nil

                p.HolderFrame:Destroy()
                table.clear(p)
                j:Resize()
            end
            function p.SetValue(C, D)
                local E = tonumber(D)

                if not E then
                    return
                end

                E = math.clamp(E, p.Min, p.Max)
                p.Value = E

                p:Display()
                g:SafeCallback(p.Callback, p.Value)

                for F, G in C.ChangedFuncs do
                    g:SafeCallback(G, E)
                end
            end
            function p.AddSlider(C, D, E)
                return h.AddSlider(j, D, E, p)
            end

            x.InputBegan:Connect(function(C)
                if g.IsDragging then
                    return
                end
                if C.UserInputType == Enum.UserInputType.MouseButton1 and not g:MouseIsOverOpenedFrame() then
                    local D, E = e.X, y.Size.X.Offset
                    local F = D - (y.AbsolutePosition.X + E)

                    while b:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                        local G = math.clamp(E + (e.X - D) + F, 0, p.MaxSize)
                        local H, I = p:GetValueFromXOffset(G), p.Value

                        p.Value = H

                        p:Display()

                        if H ~= I then
                            g:SafeCallback(p.Callback, p.Value)

                            for J, K in p.ChangedFuncs do
                                g:SafeCallback(K, H)
                            end
                        end

                        d:Wait()
                    end

                    g:AttemptSave()
                end
                if C.UserInputType == Enum.UserInputType.Touch and not g:MouseIsOverOpenedFrame() then
                    local D, E = C.Position.X, y.Size.X.Offset
                    local F, G = D - (y.AbsolutePosition.X + E), true
                    local H = C.Changed:Connect(function()
                        if C.UserInputState == Enum.UserInputState.End then
                            G = false
                        end
                    end)

                    while G do
                        local I = math.clamp(E + (C.Position.X - D) + F, 0, p.MaxSize)
                        local J, K = p:GetValueFromXOffset(I), p.Value

                        p.Value = J

                        p:Display()

                        if J ~= K then
                            g:SafeCallback(p.Callback, p.Value)

                            for L, M in p.ChangedFuncs do
                                g:SafeCallback(M, J)
                            end
                        end

                        d:Wait()
                    end

                    if H then
                        H:Disconnect()
                    end

                    g:AttemptSave()
                end
            end)

            if g.FlagCopying then
                local C = g:AddContextMenu(x)

                C:AddOption('Copy Flag', function()
                    pcall(setclipboard, p.Idx)
                    task.wait()
                    g:Notify('Copied flag to clipboard!', 2)
                    C:Hide()
                end)
            end

            p:Display()

            if not n then
                table.insert(o, j:AddBlank(m.BlankSize or 6))
                j:Resize()
            end

            a[k] = p

            return p
        end
    end,
    createDependencyBox = function(a, b)
        return function(c)
            local d, e = {Dependencies = {}}, c.Container
            local g = a:Create(frameClass, {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                Visible = false,
                Parent = e,
            })
            local h = a:Create(frameClass, {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Visible = true,
                Parent = g,
            })
            local j = a:Create('UIListLayout', {
                FillDirection = Enum.FillDirection.Vertical,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = h,
            })

            do
                function d.Resize(k)
                    g.Size = UDim2.new(1, 0, 0, j.AbsoluteContentSize.Y)

                    c:Resize()
                end

                j:GetPropertyChangedSignal'AbsoluteContentSize':Connect(function()
                    d:Resize()
                end)
                g:GetPropertyChangedSignal'Visible':Connect(function()
                    d:Resize()
                end)

                function d.Update(k)
                    local m = false

                    for n, o in next, d.Dependencies do
                        if o[1].Value == o[2] then
                            m = true

                            break
                        end
                    end

                    g.Visible = m

                    d:Resize()
                end
                function d.SetupDependencies(k, m)
                    for n, o in next, m do
                        assert(type(o) == 'table', 'SetupDependencies: Dependency is not of type `table`.')
                        assert(o[1], 'SetupDependencies: Dependency is missing element argument.')
                        assert(o[2] ~= nil, 'SetupDependencies: Dependency is missing value argument.')
                    end

                    d.Dependencies = m

                    d:Update()
                end
                function d.Remove(k)
                    table.remove(a.DependencyBoxes, table.find(a.DependencyBoxes, d))
                    table.clear(d)
                    g:Destroy()
                    c:Resize()
                end

                d.Container = h

                setmetatable(d, b)
                table.insert(a.DependencyBoxes, d)
            end

            return d
        end
    end,
    createColorPicker = function(a, b, c, d, e, g)
        return function(h, j, k)
            local m = h.TextLabel

            assert(k.Default, 'AddColorPicker: Missing default value.')

            local n = {
                Value = k.Default,
                Transparency = k.Transparency or 0,
                Type = 'ColorPicker',
            }

            n.Title = type(k.Title) == 'string' and k.Title or 'Color picker'
            n.HasTransparency = not not k.Transparency
            n.Callback = k.Callback or noop
            n.Parent = h
            n.Idx = j
            n.SetHSVFromRGB = function(o, p)
                local q, r, s = Color3.toHSV(p)

                n.Hue = q
                n.Sat = r
                n.Vib = s
            end

            n:SetHSVFromRGB(n.Value)

            local o = g:Create(frameClass, {
                BackgroundColor3 = n.Value,
                BorderColor3 = g:GetDarkerColor(n.Value),
                BorderMode = Enum.BorderMode.Inset,
                Size = UDim2.new(0, 28, 0, 14),
                ZIndex = 6,
                Parent = m,
            })

            g:Create('ImageLabel', {
                BorderSizePixel = 0,
                Size = UDim2.new(0, 27, 0, 13),
                ZIndex = 5,
                Image = 'http://www.roblox.com/asset/?id=12977615774',
                Visible = not not k.Transparency,
                Parent = o,
            })

            local p = g:Create('ImageButton', {
                Name = 'Color',
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderColor3 = Color3.new(0, 0, 0),
                Position = UDim2.fromOffset(o.AbsolutePosition.X, o.AbsolutePosition.Y + 18),
                Size = UDim2.fromOffset(230, k.Transparency and 271 or 253),
                Visible = false,
                ZIndex = 15,
                Parent = e,
                Image = '',
                Active = false,
                AutoButtonColor = false,
            })

            o:GetPropertyChangedSignal'AbsolutePosition':Connect(function()
                p.Position = UDim2.fromOffset(o.AbsolutePosition.X, o.AbsolutePosition.Y + 18)
            end)

            local q = g:Create(frameClass, {
                BackgroundColor3 = g.BackgroundColor,
                BorderColor3 = g.OutlineColor,
                BorderMode = Enum.BorderMode.Inset,
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 16,
                Parent = p,
            })
            local r, s = g:Create(frameClass, {
                BackgroundColor3 = g.AccentColor,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 2),
                ZIndex = 17,
                Parent = q,
            }), g:Create(frameClass, {
                BorderColor3 = Color3.new(0, 0, 0),
                Position = UDim2.new(0, 4, 0, 25),
                Size = UDim2.new(0, 200, 0, 200),
                ZIndex = 17,
                Parent = q,
            })
            local t = g:Create(frameClass, {
                BackgroundColor3 = g.BackgroundColor,
                BorderColor3 = g.OutlineColor,
                BorderMode = Enum.BorderMode.Inset,
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 18,
                Parent = s,
            })
            local u = g:Create('ImageLabel', {
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 18,
                Image = 'rbxassetid://4155801252',
                Parent = t,
            })
            local v = g:Create('ImageLabel', {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.new(0, 6, 0, 6),
                BackgroundTransparency = 1,
                Image = 'http://www.roblox.com/asset/?id=9619665977',
                ImageColor3 = Color3.new(0, 0, 0),
                ZIndex = 19,
                Parent = u,
            })

            g:Create('ImageLabel', {
                Size = UDim2.new(0, v.Size.X.Offset - 2, 0, v.Size.Y.Offset - 2),
                Position = UDim2.new(0, 1, 0, 1),
                BackgroundTransparency = 1,
                Image = 'http://www.roblox.com/asset/?id=9619665977',
                ZIndex = 20,
                Parent = v,
            })

            local x = g:Create(frameClass, {
                BorderColor3 = Color3.new(0, 0, 0),
                Position = UDim2.new(0, 208, 0, 25),
                Size = UDim2.new(0, 15, 0, 200),
                ZIndex = 17,
                Parent = q,
            })
            local y = g:Create(frameClass, {
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 18,
                Parent = x,
            })
            local z, A = g:Create(frameClass, {
                BackgroundColor3 = Color3.new(1, 1, 1),
                AnchorPoint = Vector2.new(0, 0.5),
                BorderColor3 = Color3.new(0, 0, 0),
                Size = UDim2.new(1, 0, 0, 1),
                ZIndex = 18,
                Parent = y,
            }), g:Create(frameClass, {
                BorderColor3 = Color3.new(0, 0, 0),
                Position = UDim2.fromOffset(4, 228),
                Size = UDim2.new(0.5, -6, 0, 20),
                ZIndex = 18,
                Parent = q,
            })
            local B = g:Create(frameClass, {
                BackgroundColor3 = g.MainColor,
                BorderColor3 = g.OutlineColor,
                BorderMode = Enum.BorderMode.Inset,
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 18,
                Parent = A,
            })

            g:Create('UIGradient', {
                Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(212, 212, 212)),
                },
                Rotation = 90,
                Parent = B,
            })

            local C = g:Create('TextBox', {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 5, 0, 0),
                Size = UDim2.new(1, -5, 1, 0),
                Font = g.Font,
                PlaceholderColor3 = Color3.fromRGB(190, 190, 190),
                PlaceholderText = 'Hex color',
                Text = '#FFFFFF',
                TextColor3 = g.FontColor,
                TextSize = 14,
                TextStrokeTransparency = 0,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 20,
                Parent = B,
            })

            g:ApplyTextStroke(C)

            local D, E = g:Create(A:Clone(), {
                Position = UDim2.new(0.5, 2, 0, 228),
                Size = UDim2.new(0.5, -6, 0, 20),
                Parent = q,
            }), {
                Text = '255, 255, 255',
                PlaceholderText = 'RGB color',
                TextColor3 = g.FontColor,
            }
            local F, G, H, I = (g:Create(D.Frame:FindFirstChild'TextBox', E))

            if k.Transparency then
                G = g:Create(frameClass, {
                    BorderColor3 = Color3.new(0, 0, 0),
                    Position = UDim2.fromOffset(4, 251),
                    Size = UDim2.new(1, -8, 0, 15),
                    ZIndex = 19,
                    Parent = q,
                })
                H = g:Create(frameClass, {
                    BackgroundColor3 = n.Value,
                    BorderColor3 = g.OutlineColor,
                    BorderMode = Enum.BorderMode.Inset,
                    Size = UDim2.new(1, 0, 1, 0),
                    ZIndex = 19,
                    Parent = G,
                })

                g:AddToRegistry(H, {BorderColor3 = outlineColorProperty})
                g:Create('ImageLabel', {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    Image = 'http://www.roblox.com/asset/?id=12978095818',
                    ZIndex = 20,
                    Parent = H,
                })

                I = g:Create(frameClass, {
                    BackgroundColor3 = Color3.new(1, 1, 1),
                    AnchorPoint = Vector2.new(0.5, 0),
                    BorderColor3 = Color3.new(0, 0, 0),
                    Size = UDim2.new(0, 1, 1, 0),
                    ZIndex = 21,
                    Parent = H,
                })
            end

            g:CreateLabel{
                Size = UDim2.new(1, 0, 0, 14),
                Position = UDim2.fromOffset(5, 5),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextSize = 14,
                Text = n.Title,
                TextWrapped = false,
                ZIndex = 16,
                Parent = q,
            }

            local J = g:AddContextMenu(o)

            J:AddOption('Make gradient', function()
                local K = {}

                for L, M in h.Addons do
                    if M.Type == 'ColorPicker' then
                        table.insert(K, M)
                    end
                end

                if #K < 3 then
                    J:Hide()

                    return g:Notify('not enough colors for a gradient.', 2)
                end

                local L, M = K[1].Value, K[#K].Value

                for N = 2, #K - 1 do
                    local O = K[N]

                    O:SetValueRGB(L:Lerp(M, N / #K), O.Transparency)
                end

                g:Notify('created gradient!', 2)
                J:Hide()
            end)
            J:AddOption('Match color', function()
                local K = {}

                for L, M in h.Addons do
                    if M.Type == 'ColorPicker' then
                        table.insert(K, M)
                    end
                end
                for L, M in K do
                    M:SetValueRGB(n.Value, M.Transparency)
                end

                g:Notify('matched all colors!', 2)
                J:Hide()
            end)
            J:AddOption('Copy color', function()
                g.ColorClipboard = n

                g:Notify('Copied color!', 2)
                J:Hide()
            end)
            J:AddOption('Paste color', function()
                if not g.ColorClipboard then
                    return g:Notify('You have not copied a color!', 2)
                end

                n:SetValueRGB(g.ColorClipboard.Value, g.ColorClipboard.Transparency)
                J:Hide()
            end)

            if g.FlagCopying then
                J:AddOption('Copy Flag', function()
                    pcall(setclipboard, n.Idx)
                    task.wait()
                    g:Notify('Copied flag to clipboard!', 2)
                    J:Hide()
                end)
            end

            g:AddToRegistry(q, {
                BackgroundColor3 = 'BackgroundColor',
                BorderColor3 = outlineColorProperty,
            })
            g:AddToRegistry(r, {
                BackgroundColor3 = 'AccentColor',
            })
            g:AddToRegistry(t, {
                BackgroundColor3 = 'BackgroundColor',
                BorderColor3 = outlineColorProperty,
            })
            g:AddToRegistry(B, {
                BackgroundColor3 = 'MainColor',
                BorderColor3 = outlineColorProperty,
            })
            g:AddToRegistry(D.Frame, {
                BackgroundColor3 = 'MainColor',
                BorderColor3 = outlineColorProperty,
            })
            g:AddToRegistry(F, {
                TextColor3 = 'FontColor',
            })
            g:AddToRegistry(C, {
                TextColor3 = 'FontColor',
            })

            local K = {}

            for L = 0, 1, 0.1 do
                table.insert(K, ColorSequenceKeypoint.new(L, Color3.fromHSV(L, 1, 1)))
            end

            g:Create('UIGradient', {
                Color = ColorSequence.new(K),
                Rotation = 90,
                Parent = y,
            })
            C.FocusLost:Connect(function(L)
                if L then
                    local M, N = pcall(Color3.fromHex, C.Text)

                    if M and typeof(N) == 'Color3' then
                        n.Hue, n.Sat, n.Vib = Color3.toHSV(N)
                    end
                end

                n:Display()
            end)
            F.FocusLost:Connect(function(L)
                if L then
                    local M, N, O = F.Text:match'(%d+),%s*(%d+),%s*(%d+)'

                    if M and N and O then
                        n.Hue, n.Sat, n.Vib = Color3.toHSV(Color3.fromRGB(M, N, O))
                    end
                end

                n:Display()
            end)

            function n.Display(L)
                n.Value = Color3.fromHSV(n.Hue, n.Sat, n.Vib)
                u.BackgroundColor3 = Color3.fromHSV(n.Hue, 1, 1)

                g:Create(o, {
                    BackgroundColor3 = n.Value,
                    BackgroundTransparency = n.Transparency,
                    BorderColor3 = g:GetDarkerColor(n.Value),
                })

                if H then
                    H.BackgroundColor3 = n.Value
                    I.Position = UDim2.new(1 - n.Transparency, 0, 0, 0)
                end

                v.Position = UDim2.new(n.Sat, 0, 1 - n.Vib, 0)
                z.Position = UDim2.new(0, 0, n.Hue, 0)
                C.Text = '#' .. n.Value:ToHex()
                F.Text = table.concat({
                    math.floor(n.Value.R * 255),
                    math.floor(n.Value.G * 255),
                    math.floor(n.Value.B * 255),
                }, ', ')

                g:SafeCallback(n.Callback, n.Value)
                g:SafeCallback(n.Changed, n.Value)
            end
            function n.OnChanged(L, M)
                n.Changed = M

                M(n.Value)
            end

            local L = false

            function n.Show(M)
                L = true

                for N, O in next, g.OpenedFrames do
                    if N.Name == 'Color' then
                        N.Visible = false
                        g.OpenedFrames[N] = nil
                    end
                end

                p.Visible = true
                g.OpenedFrames[p] = true
            end
            function n.Hide(M)
                L = false
                p.Visible = false
                g.OpenedFrames[p] = nil
            end
            function n.SetValue(M, N, O)
                local P = Color3.fromHSV(N[1], N[2], N[3])

                n.Transparency = O or 0

                n:SetHSVFromRGB(P)
                n:Display()
            end
            function n.Remove(M)
                a[j] = nil

                table.clear(n)
            end
            function n.SetValueRGB(M, N, O)
                n.Transparency = O or 0

                n:SetHSVFromRGB(N)
                n:Display()
            end

            u.InputBegan:Connect(CommonCallbacks.createSaturationValueDragHandler(g, b, d, u, n, c))
            y.InputBegan:Connect(CommonCallbacks.createHueDragHandler(g, b, d, y, n, c))
            o.InputBegan:Connect(function(M)
                if g.IsDragging then
                    return
                end
                if M.UserInputType == Enum.UserInputType.MouseButton1 or M.UserInputType == Enum.UserInputType.Touch then
                    if not g:MouseIsOverOpenedFrame() then
                        if p.Visible then
                            n:Hide()
                        else
                            n:Show()
                        end
                    end
                elseif M.UserInputType == Enum.UserInputType.MouseButton2 and not g:MouseIsOverOpenedFrame() then
                    n:Hide()
                end
            end)

            if H then
                H.InputBegan:Connect(function(M)
                    if g.IsDragging then
                        return
                    end
                    if M.UserInputType == Enum.UserInputType.MouseButton1 or M.UserInputType == Enum.UserInputType.Touch then
                        local N, O = true

                        if M.UserInputType == Enum.UserInputType.Touch then
                            O = M.Changed:Connect(function()
                                if M.UserInputState == Enum.UserInputState.End then
                                    N = false
                                end
                            end)
                        end

                        while N and ((M.UserInputType == Enum.UserInputType.MouseButton1 and b:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)) or M.UserInputType == Enum.UserInputType.Touch) do
                            local P, R, S = (M.UserInputType == Enum.UserInputType.MouseButton1) and d.X or M.Position.X, H.AbsolutePosition.X, H.AbsolutePosition.X + H.AbsoluteSize.X
                            local U = math.clamp(P, R, S)

                            n.Transparency = 1 - ((U - R) / (S - R))

                            n:Display()
                            c:Wait()
                        end

                        if O then
                            O:Disconnect()
                        end

                        g:AttemptSave()
                    end
                end)
            end

            local M = function()
                if not L then
                    return
                end

                local M, N = p.AbsolutePosition, p.AbsoluteSize

                if d.X < M.X or d.X > M.X + N.X or d.Y < (M.Y - 20 - 1) or d.Y > M.Y + N.Y then
                    n:Hide()
                end
            end

            for N, O in {
                Enum.UserInputType.MouseButton1,
                Enum.UserInputType.MouseButton2,
            }do
                g:BindToInput(O, M)
            end

            n:Display()

            n.DisplayFrame = o
            a[j] = n
            h.Addons = h.Addons or {}

            table.insert(h.Addons, n)

            if h.ToggleRegion then
                h.ColorPickerCount = h.ColorPickerCount + 1

                if h.ColorPickerCount > 2 then
                    h.ToggleRegion.Size = h.ToggleRegion.Size - UDim2.new(0, 32, 0, 0)
                end
            end

            return h
        end
    end,
    createButton = function(a)
        return function(b, c, d)
            local e = if typeof(c) == 'table'then c else{
                Text = c,
                Func = d,
            }

            assert(typeof(e.Func) == 'function', 'AddButton: `Func` callback is missing.')

            local g = b.Container

            local function createButtonFrames(h)
                local j = a:Create(frameClass, {
                    BackgroundColor3 = Color3.new(0, 0, 0),
                    BorderColor3 = Color3.new(0, 0, 0),
                    Size = UDim2.new(1, -4, 0, 20),
                    ZIndex = 5,
                })
                local k = a:Create(frameClass, {
                    BackgroundColor3 = a.MainColor,
                    BorderColor3 = a.OutlineColor,
                    BorderMode = Enum.BorderMode.Inset,
                    Size = UDim2.new(1, 0, 1, 0),
                    ZIndex = 6,
                    Parent = j,
                })
                local m = a:CreateLabel{
                    Size = UDim2.new(1, 0, 1, -1),
                    TextSize = 14,
                    Text = h.Text,
                    ZIndex = 6,
                    Parent = k,
                }

                a:Create('UIGradient', {
                    Color = ColorSequence.new{
                        ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(212, 212, 212)),
                    },
                    Rotation = 90,
                    Parent = k,
                })
                a:AddToRegistry(j, {
                    BorderColor3 = 'Black',
                })
                a:AddToRegistry(k, {
                    BackgroundColor3 = 'MainColor',
                    BorderColor3 = outlineColorProperty,
                })
                a:OnHighlight(j, j, {BorderColor3 = outlineColorProperty}, {
                    BorderColor3 = 'Black',
                })

                return j, k, m
            end
            local function connectButton(h)
                local function waitForClick(j, k, m)
                    local n, o = Instance.new(eventClass), false
                    local p = j:Once(function(...)
                        local p = typeof(m) == 'function' and not not m(...)

                        if o then
                            return
                        end

                        o = true

                        n:Fire(p)
                    end)

                    task.delay(k, function()
                        if not o then
                            o = true

                            p:Disconnect()
                            n:Fire(false)
                        end
                    end)

                    local q = n.Event:Wait()

                    p:Disconnect()
                    n:Destroy()

                    return q
                end
                local function acceptClick(j)
                    if not a:MouseIsOverOpenedFrame(j) then
                        if j.UserInputType == Enum.UserInputType.MouseButton1 then
                            return true
                        end
                        if j.UserInputType == Enum.UserInputType.Touch then
                            return true
                        end

                        return false
                    end

                    return false
                end

                h.Outer.InputBegan:Connect(function(j)
                    if acceptClick(j) then
                        if not h.Locked then
                            if not h.DoubleClick then
                                a:SafeCallback(h.Func)

                                return
                            end

                            a:RemoveFromRegistry(h.Label)
                            a:AddToRegistry(h.Label, {
                                TextColor3 = 'RiskColor',
                            })

                            h.Label.TextColor3 = a.RiskColor
                            h.Label.Text = 'Are you sure?'
                            h.Locked = true

                            local k = waitForClick(h.Outer.InputBegan, 1, acceptClick)

                            a:RemoveFromRegistry(h.Label)
                            a:AddToRegistry(h.Label, {
                                TextColor3 = 'FontColor',
                            })

                            h.Label.TextColor3 = a.FontColor
                            h.Label.Text = h.Text

                            task.defer(rawset, h, 'Locked', false)

                            if k then
                                a:SafeCallback(h.Func)
                            end

                            return
                        end

                        return
                    end
                end)
            end

            local h, j, k = createButtonFrames(e)

            e.Outer = h
            e.Inner = j
            e.Label = k
            e.Outer.Parent = g

            connectButton(e)

            e.AddTooltip = function(m, n)
                if typeof(n) == 'string' then
                    a:AddToolTip(n, m.Outer)
                end

                return m
            end

            do
                function e.AddButton(m, ...)
                    local n = typeof(select(1, ...)) == 'table' and select(1, ...) or {
                        Text = select(1, ...),
                        Func = select(2, ...),
                    }

                    assert(typeof(n.Func) == 'function', 'AddButton: `Func` callback is missing.')

                    m.Outer.Size = UDim2.new(0.5, -2, 0, 20)
                    n.Outer, n.Inner, n.Label = createButtonFrames(n)
                    n.Outer.Position = UDim2.new(1, 3, 0, 0)
                    n.Outer.Size = UDim2.new(1, -3, 1, 0)
                    n.Outer.Parent = m.Outer

                    function n.AddTooltip(o, p)
                        if typeof(p) == 'string' then
                            a:AddToolTip(p, o.Outer)
                        end

                        return n
                    end

                    if typeof(n.Tooltip) == 'string' then
                        n:AddTooltip(n.Tooltip)
                    end

                    connectButton(n)

                    return n
                end

                local m = {}

                function e.Remove(n)
                    for o, p in m do
                        p:Destroy()
                    end

                    e.Outer:Destroy()
                    table.clear(e)
                    b:Resize()
                end

                if typeof(e.Tooltip) == 'string' then
                    e:AddTooltip(e.Tooltip)
                end

                table.insert(m, b:AddBlank(5))
                b:Resize()
            end

            return e
        end
    end,
    initializeThemeManager = function(a, b)
        return function()
            local c = cloneref or function(c)
                return c
            end
            local d = c(game:GetService'HttpService')

            a.Folder = ''
            a.Library = nil
            a.BuiltInThemes = {
                Default = {
                    1,
                    d:JSONDecode'{\n\t\t\t\t"FontColor":"ffffff",\n\t\t\t\t"MainColor":"131313",\n\t\t\t\t"AccentColor":"a2cdff",\n\t\t\t\t"BackgroundColor":"151515",\n\t\t\t\t"OutlineColor":"212121",\n\t\t\t\t"RiskColor":"ff7425",\n\n\t\t\t\t"ItemType":"Unnamed Enhancements",\n\t\t\t\t"SwordColor":"ffffff",\n\t\t\t\t"SwordTransparency":"0",\n\t\t\t\t"SwordReflectance":"0",\n\t\t\t\t"SwordSpeed":"0.15",\n\t\t\t\t"SwordMaterial":"Neon",\n\n\t\t\t\t"Contrast":"0",\n\t\t\t\t"Saturation":"0",\n\t\t\t\t"Brightness":"0",\n\n\t\t\t\t"BackColor":"000000",\n\t\t\t\t"BlurSize":"15",\n\t\t\t\t"BackTransparency":"0.7"\n\t\t\t}',
                },
                ['Tokyo Night'] = {
                    1,
                    d:JSONDecode'{\n\t\t\t\t"FontColor":"ffffff",\n\t\t\t\t"MainColor":"191925",\n\t\t\t\t"AccentColor":"6956cb",\n\t\t\t\t"BackgroundColor":"15151e",\n\t\t\t\t"OutlineColor":"272727",\n\t\t\t\t"RiskColor":"fb5f5f",\n\n\t\t\t\t"ItemType":"Unnamed Enhancements",\n\t\t\t\t"SwordColor":"ffffff",\n\t\t\t\t"SwordTransparency":"0",\n\t\t\t\t"SwordReflectance":"0",\n\t\t\t\t"SwordSpeed":"0.15",\n\t\t\t\t"SwordMaterial":"Neon",\n\n\t\t\t\t"Contrast":"0",\n\t\t\t\t"Saturation":"0",\n\t\t\t\t"Brightness":"0",\n\n\n\t\t\t\t"BackColor":"000000",\n\t\t\t\t"BlurSize":"15",\n\t\t\t\t"BackTransparency":"0.7"\n\t\t\t}',
                },
                Nord = {
                    1,
                    d:JSONDecode'{\n\t\t\t\t"FontColor":"ffffff",\n\t\t\t\t"MainColor":"1c1e20",\n\t\t\t\t"AccentColor":"9effc8",\n\t\t\t\t"BackgroundColor":"1c1e20",\n\t\t\t\t"OutlineColor":"24282d",\n\t\t\t\t"RiskColor":"ff7a00",\n\n\t\t\t\t"ItemType":"Unnamed Enhancements",\n\t\t\t\t"SwordColor":"ffffff",\n\t\t\t\t"SwordTransparency":"0",\n\t\t\t\t"SwordReflectance":"0",\n\t\t\t\t"SwordSpeed":"0.15",\n\t\t\t\t"SwordMaterial":"Neon",\n\n\t\t\t\t"Contrast":"0",\n\t\t\t\t"Saturation":"0",\n\t\t\t\t"Brightness":"0",\n\n\n\t\t\t\t"BackColor":"000000",\n\t\t\t\t"BlurSize":"15",\n\t\t\t\t"BackTransparency":"0.7"\n\t\t\t}',
                },
                Skeet = {
                    1,
                    d:JSONDecode'{\n\t\t\t\t"FontColor":"ffffff",\n\t\t\t\t"MainColor":"131313",\n\t\t\t\t"AccentColor":"81ff54",\n\t\t\t\t"BackgroundColor":"151515",\n\t\t\t\t"OutlineColor":"2a2a2a",\n\t\t\t\t"RiskColor":"e50000",\n\n\t\t\t\t"ItemType":"Unnamed Enhancements",\n\t\t\t\t"SwordColor":"ffffff",\n\t\t\t\t"SwordTransparency":"0",\n\t\t\t\t"SwordReflectance":"0",\n\t\t\t\t"SwordSpeed":"0.15",\n\t\t\t\t"SwordMaterial":"Neon",\n\n\t\t\t\t"Contrast":"0",\n\t\t\t\t"Saturation":"0",\n\t\t\t\t"Brightness":"0",\n\n\n\t\t\t\t"BackColor":"000000",\n\t\t\t\t"BlurSize":"15",\n\t\t\t\t"BackTransparency":"0.7"\n\t\t\t}',
                },
                Fatality = {
                    1,
                    d:JSONDecode'{\n\t\t\t\t"FontColor":"ffffff",\n\t\t\t\t"MainColor":"181537",\n\t\t\t\t"AccentColor":"ca0756",\n\t\t\t\t"BackgroundColor":"201c46",\n\t\t\t\t"OutlineColor":"39335a",\n\t\t\t\t"RiskColor":"e50000",\n\n\t\t\t\t"ItemType":"Unnamed Enhancements",\n\t\t\t\t"SwordColor":"ffffff",\n\t\t\t\t"SwordTransparency":"0",\n\t\t\t\t"SwordReflectance":"0",\n\t\t\t\t"SwordSpeed":"0.15",\n\t\t\t\t"SwordMaterial":"Neon",\n\n\t\t\t\t"Contrast":"0",\n\t\t\t\t"Saturation":"0",\n\t\t\t\t"Brightness":"0",\n\n\n\t\t\t\t"BackColor":"000000",\n\t\t\t\t"BlurSize":"15",\n\t\t\t\t"BackTransparency":"0.7"\n\t\t\t}',
                },
                Neverlose = {
                    1,
                    d:JSONDecode'{\n\t\t\t\t"FontColor":"ffffff",\n\t\t\t\t"MainColor":"0c1014",\n\t\t\t\t"AccentColor":"01a3f1",\n\t\t\t\t"BackgroundColor":"0c0f14",\n\t\t\t\t"OutlineColor":"191919",\n\t\t\t\t"RiskColor":"e50000",\n\n\t\t\t\t"ItemType":"Unnamed Enhancements",\n\t\t\t\t"SwordColor":"ffffff",\n\t\t\t\t"SwordTransparency":"0",\n\t\t\t\t"SwordReflectance":"0",\n\t\t\t\t"SwordSpeed":"0.15",\n\t\t\t\t"SwordMaterial":"Neon",\n\n\t\t\t\t"Contrast":"0",\n\t\t\t\t"Saturation":"0",\n\t\t\t\t"Brightness":"0",\n\n\n\t\t\t\t"BackColor":"000000",\n\t\t\t\t"BlurSize":"15",\n\t\t\t\t"BackTransparency":"0.7"\n\t\t\t}',
                },
                Onetap = {
                    1,
                    d:JSONDecode'{\n\t\t\t\t"FontColor":"ffffff",\n\t\t\t\t"MainColor":"1e1d22",\n\t\t\t\t"AccentColor":"faa614",\n\t\t\t\t"BackgroundColor":"18181c",\n\t\t\t\t"OutlineColor":"313033",\n\t\t\t\t"RiskColor":"e50000",\n\n\t\t\t\t"ItemType":"Unnamed Enhancements",\n\t\t\t\t"SwordColor":"ffffff",\n\t\t\t\t"SwordTransparency":"0",\n\t\t\t\t"SwordReflectance":"0",\n\t\t\t\t"SwordSpeed":"0.15",\n\t\t\t\t"SwordMaterial":"Neon",\n\n\t\t\t\t"Contrast":"0",\n\t\t\t\t"Saturation":"0",\n\t\t\t\t"Brightness":"0",\n\n\n\t\t\t\t"BackColor":"000000",\n\t\t\t\t"BlurSize":"15",\n\t\t\t\t"BackTransparency":"0.7"\n\t\t\t}',
                },
                Imgui = {
                    1,
                    d:JSONDecode'{\n\t\t\t\t"FontColor":"ffffff",\n\t\t\t\t"MainColor":"151617",\n\t\t\t\t"AccentColor":"406ba8",\n\t\t\t\t"BackgroundColor":"151617",\n\t\t\t\t"OutlineColor":"242424",\n\t\t\t\t"RiskColor":"e50000",\n\n\t\t\t\t"ItemType":"Unnamed Enhancements",\n\t\t\t\t"SwordColor":"ffffff",\n\t\t\t\t"SwordTransparency":"0",\n\t\t\t\t"SwordReflectance":"0",\n\t\t\t\t"SwordSpeed":"0.15",\n\t\t\t\t"SwordMaterial":"Neon",\n\n\t\t\t\t"Contrast":"0",\n\t\t\t\t"Saturation":"0",\n\t\t\t\t"Brightness":"0",\n\n\n\t\t\t\t"BackColor":"000000",\n\t\t\t\t"BlurSize":"15",\n\t\t\t\t"BackTransparency":"0.7"\n\t\t\t}',
                },
                Iniuria = {
                    1,
                    d:JSONDecode'{\n\t\t\t\t"FontColor":"ffffff",\n\t\t\t\t"MainColor":"1e1d1e",\n\t\t\t\t"AccentColor":"c41275",\n\t\t\t\t"BackgroundColor":"1e1d1e",\n\t\t\t\t"OutlineColor":"33252b",\n\t\t\t\t"RiskColor":"e50000",\n\n\t\t\t\t"ItemType":"Unnamed Enhancements",\n\t\t\t\t"SwordColor":"ffffff",\n\t\t\t\t"SwordTransparency":"0",\n\t\t\t\t"SwordReflectance":"0",\n\t\t\t\t"SwordSpeed":"0.15",\n\t\t\t\t"SwordMaterial":"Neon",\n\n\t\t\t\t"Contrast":"0",\n\t\t\t\t"Saturation":"0",\n\t\t\t\t"Brightness":"0",\n\n\n\t\t\t\t"BackColor":"000000",\n\t\t\t\t"BlurSize":"15",\n\t\t\t\t"BackTransparency":"0.7"\n\t\t\t}',
                },
                Primordial = {
                    1,
                    d:JSONDecode'{\n\t\t\t\t"FontColor":"ffffff",\n\t\t\t\t"MainColor":"181818",\n\t\t\t\t"AccentColor":"d7a6b0",\n\t\t\t\t"BackgroundColor":"1f1f1f",\n\t\t\t\t"OutlineColor":"2a2a2a",\n\t\t\t\t"RiskColor":"e50000",\n\n\t\t\t\t"ItemType":"Unnamed Enhancements",\n\t\t\t\t"SwordColor":"ffffff",\n\t\t\t\t"SwordTransparency":"0",\n\t\t\t\t"SwordReflectance":"0",\n\t\t\t\t"SwordSpeed":"0.15",\n\t\t\t\t"SwordMaterial":"Neon",\n\n\t\t\t\t"Contrast":"0",\n\t\t\t\t"Saturation":"0",\n\t\t\t\t"Brightness":"0",\n\n\n\t\t\t\t"BackColor":"000000",\n\t\t\t\t"BlurSize":"15",\n\t\t\t\t"BackTransparency":"0.7"\n\t\t\t}',
                },
                Monolith = {
                    1,
                    d:JSONDecode'{\n\t\t\t\t"FontColor":"ffffff",\n\t\t\t\t"MainColor":"141115",\n\t\t\t\t"AccentColor":"c707bd",\n\t\t\t\t"BackgroundColor":"171417",\n\t\t\t\t"OutlineColor":"272427",\n\t\t\t\t"RiskColor":"e50000",\n\n\t\t\t\t"ItemType":"Unnamed Enhancements",\n\t\t\t\t"SwordColor":"ffffff",\n\t\t\t\t"SwordTransparency":"0",\n\t\t\t\t"SwordReflectance":"0",\n\t\t\t\t"SwordSpeed":"0.15",\n\t\t\t\t"SwordMaterial":"Neon",\n\n\t\t\t\t"Contrast":"0",\n\t\t\t\t"Saturation":"0",\n\t\t\t\t"Brightness":"0",\n\n\n\t\t\t\t"BackColor":"000000",\n\t\t\t\t"BlurSize":"15",\n\t\t\t\t"BackTransparency":"0.7"\n\t\t\t}',
                },
                V3rmillion = {
                    1,
                    d:JSONDecode'{\n\t\t\t\t"FontColor":"ffffff",\n\t\t\t\t"MainColor":"202020",\n\t\t\t\t"AccentColor":"cd1818",\n\t\t\t\t"BackgroundColor":"202020",\n\t\t\t\t"OutlineColor":"2a2a2a",\n\t\t\t\t"RiskColor":"e50000",\n\n\t\t\t\t"ItemType":"Unnamed Enhancements",\n\t\t\t\t"SwordColor":"ffffff",\n\t\t\t\t"SwordTransparency":"0",\n\t\t\t\t"SwordReflectance":"0",\n\t\t\t\t"SwordSpeed":"0.15",\n\t\t\t\t"SwordMaterial":"Neon",\n\n\t\t\t\t"Contrast":"0",\n\t\t\t\t"Saturation":"0",\n\t\t\t\t"Brightness":"0",\n\n\n\t\t\t\t"BackColor":"000000",\n\t\t\t\t"BlurSize":"15",\n\t\t\t\t"BackTransparency":"0.7"\n\t\t\t}',
                },
                Dark = {
                    1,
                    d:JSONDecode'{\n\t\t\t\t"FontColor":"ffffff",\n\t\t\t\t"MainColor":"0a0a0a",\n\t\t\t\t"AccentColor":"5945ff",\n\t\t\t\t"BackgroundColor":"0a0a0a",\n\t\t\t\t"OutlineColor":"171717",\n\t\t\t\t"RiskColor":"e50000",\n\n\t\t\t\t"ItemType":"Unnamed Enhancements",\n\t\t\t\t"SwordColor":"ffffff",\n\t\t\t\t"SwordTransparency":"0",\n\t\t\t\t"SwordReflectance":"0",\n\t\t\t\t"SwordSpeed":"0.15",\n\t\t\t\t"SwordMaterial":"Neon",\n\n\t\t\t\t"Contrast":"0",\n\t\t\t\t"Saturation":"0",\n\t\t\t\t"Brightness":"0",\n\n\n\t\t\t\t"BackColor":"000000",\n\t\t\t\t"BlurSize":"15",\n\t\t\t\t"BackTransparency":"0.7"\n\t\t\t}',
                },
            }

            function a.ApplyTheme(e, g)
                if not g then
                    return
                end

                local h = e:GetCustomTheme(g)
                local j = h or e.BuiltInThemes[g]

                if not j then
                    return
                end
                if e.Library.InnerVideoBackground ~= nil then
                    e.Library.InnerVideoBackground.Visible = false
                end

                local k = j[2]

                for m, n in next, h or k do
                    if m:find'Color' then
                        e.Library[m] = Color3.fromHex(n)

                        if b[m] then
                            b[m]:SetValueRGB(Color3.fromHex(n))
                        end
                    else
                        e.Library[m] = n

                        if b[m] then
                            b[m]:SetValue(n)
                        end
                    end
                end

                e:ThemeUpdate()
            end
            function a.ThemeUpdate(e)
                if e.Library.InnerVideoBackground ~= nil then
                    e.Library.InnerVideoBackground.Visible = false
                end

                local g = {
                    'Contrast',
                    'Saturation',
                    'Brightness',
                    'BlurSize',
                    'FontColor',
                    'RiskColor',
                    'MainColor',
                    'AccentColor',
                    'BackgroundColor',
                    outlineColorProperty,
                    'SwordColor',
                    'ItemType',
                    'BackTransparency',
                    'BackColor',
                    'SwordTransparency',
                    'SwordReflectance',
                    'SwordMaterial',
                    'SwordSpeed',
                }

                for h, j in next, g do
                    if b and b[j] then
                        e.Library[j] = b[j].Value
                    end
                end

                e.Library.AccentColorDark = e.Library:GetDarkerColor(e.Library.AccentColor)

                e.Library:UpdateColorsUsingRegistry()
            end
            function a.LoadDefault(e)
                local g, h, j = 'Default', isfile(e.Folder .. '/themes/default.txt') and readfile(e.Folder .. '/themes/default.txt'), true

                if h then
                    if e.BuiltInThemes[h] then
                        g = h
                    elseif e:GetCustomTheme(h) then
                        g = h
                        j = false
                    end
                elseif e.BuiltInThemes[e.DefaultTheme] then
                    g = e.DefaultTheme
                end
                if j then
                    b.ThemeManager_ThemeList:SetValue(g)
                else
                    e:ApplyTheme(g)
                end
            end
            function a.SaveDefault(e, g)
                writefile(e.Folder .. '/themes/default.txt', g)
            end
            function a.Delete(e, g)
                if not g then
                    return false, 'no config file is selected'
                end

                local h = e.Folder .. '/themes/' .. g

                if not isfile(h) then
                    return false, 'invalid file'
                end

                local j = pcall(delfile, h)

                if not j then
                    return false, 'delete file error'
                end

                return true
            end
            function a.GetCustomTheme(e, g)
                if not g then
                    return
                end

                local h = e.Folder .. '/themes/' .. g

                if not isfile(h) then
                    return nil
                end

                local j = readfile(h)
                local k, m = pcall(d.JSONDecode, d, j)

                if not k then
                    return nil
                end

                return m
            end
            function a.SaveCustomTheme(e, g)
                if not g or g:gsub(' ', '') == '' then
                    return e.Library:Notify('Invalid file name for theme (empty)', 3)
                end

                local j, k = {}, {
                    'Contrast',
                    'Saturation',
                    'Brightness',
                    'BlurSize',
                    'FontColor',
                    'RiskColor',
                    'MainColor',
                    'AccentColor',
                    'BackgroundColor',
                    outlineColorProperty,
                    'ItemType',
                    'SwordColor',
                    'BackTransparency',
                    'BackColor',
                    'SwordTransparency',
                    'SwordReflectance',
                    'SwordMaterial',
                    'SwordSpeed',
                }

                for m, n in next, k do
                    if b[n] then
                        if not n:find'Color' then
                            j[n] = b[n].Value
                        else
                            j[n] = b[n].Value:ToHex()
                        end
                    end
                end

                writefile(e.Folder .. '/themes/' .. g, d:JSONEncode(j))
            end
            function a.ReloadCustomThemes(e)
                local g, j = listfiles(e.Folder .. '/themes'), {}

                for k = 1, #g do
                    local m = g[k]

                    if m:sub(-5) == '.json' then
                        local n = m:find('.json', 1, true)
                        local o = m:sub(n, n)

                        while o ~= '/' and o ~= '\\' and o ~= '' do
                            n = n - 1
                            o = m:sub(n, n)
                        end

                        if o == '/' or o == '\\' then
                            table.insert(j, m:sub(n + 1))
                        end
                    end
                end

                return j
            end
            function a.SetLibrary(e, g)
                e.Library = g
            end
            function a.BuildFolderTree(e)
                local g, j = {}, e.Folder:split'/'

                for k = 1, #j do
                    g[#g + 1] = table.concat(j, '/', 1, k)
                end

                table.insert(g, e.Folder .. '/themes')

                for k = 1, #g do
                    local m = g[k]

                    if not isfolder(m) then
                        makefolder(m)
                    end
                end
            end
            function a.SetFolder(e, g)
                e.Folder = g

                e:BuildFolderTree()
            end
            function a.CreateGroupBox(e, g)
                assert(e.Library, 'Must set ThemeManager.Library first!')

                return g:AddLeftTabbox()
            end
            function a.ApplyToTab(e, g)
                assert(e.Library, 'Must set ThemeManager.Library first!')

                local j = e:CreateGroupBox(g)

                e:CreateThemeManager(j)
            end
            function a.ApplyToGroupbox(e, g)
                assert(e.Library, 'Must set ThemeManager.Library first!')
                e:CreateThemeManager(g)
            end

            getgenv().ThemeManager = a
        end
    end,
    installSettingsControls = function(a, b, c)
        return function()
            local d, e = cloneref, game
            local g = e.GetService
            local j = d(g(e, 'HttpService'))

            b.CreateThemeManager = function(k, m)
                local n = m:AddTab'Themes'

                n:AddLabel'Main Color':AddColorPicker('MainColor', {
                    Default = k.Library.MainColor,
                })
                n:AddLabel'Accent Color':AddColorPicker('AccentColor', {
                    Default = k.Library.AccentColor,
                })
                n:AddLabel'Background Color':AddColorPicker('BackgroundColor', {
                    Default = k.Library.BackgroundColor,
                })
                n:AddLabel'Outline Color':AddColorPicker(outlineColorProperty, {
                    Default = k.Library.OutlineColor,
                })
                n:AddLabel'Text Color':AddColorPicker('FontColor', {
                    Default = k.Library.FontColor,
                })
                n:AddLabel'Risk Text Color':AddColorPicker('RiskColor', {
                    Default = k.Library.RiskColor,
                })

                local o = {}

                for p in next, k.BuiltInThemes, nil do
                    table.insert(o, p)
                end

                table.sort(o, function(p, q)
                    local r, s = k.BuiltInThemes[p][1], k.BuiltInThemes[q][1]

                    if r ~= s then
                        return r < s
                    end
                    if p == 'Default' then
                        return q ~= 'Default'
                    end
                    if q == 'Default' then
                        return false
                    end

                    return p < q
                end)
                n:AddDropdown('ThemeManager_ThemeList', {
                    Text = 'Theme list',
                    Values = o,
                    Default = k.DefaultTheme or 'Default',
                })
                n:AddButton('Set Default', function()
                    k:SaveDefault(a.ThemeManager_ThemeList.Value)

                    local p = k.Library
                    local q, r, s = p.Notify, string.format, a.ThemeManager_ThemeList.Value
                    local t = r('Set default theme to %q', s)

                    q(p, t)
                end)

                local p = false

                a.ThemeManager_ThemeList:OnChanged(function()
                    if p then
                        k:ApplyTheme(a.ThemeManager_ThemeList.Value)
                    end
                end)

                p = true

                n:AddInput('ThemeManager_CustomThemeName', {
                    Text = 'Custom theme name',
                })
                n:AddButton('Create theme', function()
                    local q = a.ThemeManager_CustomThemeName.Value

                    if q == '' then
                        local r = k.Library

                        return r:Notify'Failed to create theme: invalid name'
                    end
                    if q then
                        k:SaveCustomTheme(q .. '.json')

                        local r = a.ThemeManager_CustomThemeList
                        local s, t = r.SetValues, k.ReloadCustomThemes

                        s(r, t(k))
                        a.ThemeManager_CustomThemeList:SetValue(nil)

                        local u = k.Library
                        local v, x = u.Notify, string.format
                        local y = x('Created theme %q', q)

                        v(u, y)

                        return
                    end

                    return k.Library:Notify'Failed to create theme: invalid name'
                end)
                n:AddDropdown('ThemeManager_CustomThemeList', {
                    Text = 'Custom themes',
                    Values = k:ReloadCustomThemes(),
                    AllowNull = true,
                    Default = 1,
                })
                n:AddButton('Load theme', function()
                    k:ApplyTheme(a.ThemeManager_CustomThemeList.Value)
                end)
                n:AddButton('Overwrite Theme', function()
                    k:SaveCustomTheme(a.ThemeManager_CustomThemeList.Value)
                end):AddButton('Delete Theme', function()
                    local q = a.ThemeManager_CustomThemeList.Value
                    local r, s = k:Delete(q)

                    if r then
                        local t = k.Library
                        local u, v = t.Notify, string.format
                        local x = v('Deleted theme %q', q)

                        u(t, x)

                        local y = a.ThemeManager_CustomThemeList
                        local z, A = y.SetValues, k.ReloadCustomThemes

                        z(y, A(k))
                        a.ThemeManager_CustomThemeList:SetValue(nil)

                        return
                    end

                    return k.Library:Notify('Failed to delete theme: ' .. s)
                end)
                n:AddButton('Set Default', function()
                    if (a.ThemeManager_CustomThemeList.Value ~= nil) and (a.ThemeManager_CustomThemeList.Value ~= '') then
                        k:SaveDefault(a.ThemeManager_CustomThemeList.Value)

                        local q = k.Library
                        local r, s, t = q.Notify, string.format, a.ThemeManager_CustomThemeList.Value
                        local u = s('Set default theme to %q', t)

                        r(q, u)
                    end
                end):AddButton('Reset Default', function()
                    if not pcall(delfile, k.Folder .. '/themes/default.txt') then
                        return k.Library:Notify'Failed to reset default: delete file error'
                    end

                    k.Library:Notify'Removed default theme'
                end)
                n:AddButton('Refresh', function()
                    local q = a.ThemeManager_CustomThemeList
                    local r, s = q.SetValues, k.ReloadCustomThemes

                    r(q, s(k))
                    a.ThemeManager_CustomThemeList:SetValue(nil)
                end)

                local q = m:AddTab'Background'

                q:AddLabel'Item Color':AddColorPicker('SwordColor', {
                    Default = k.Library.SwordColor,
                })
                q:AddDropdown('ItemType', {
                    Values = {
                        'None',
                        'Sword',
                        'Cross',
                        'Heart',
                        'Catholic Cross',
                        'Orthodox Cross',
                        'Unnamed Enhancements',
                    },
                    Default = 'Unnamed Enhancements',
                    Multi = false,
                    Text = 'Item',
                })
                q:AddSlider('SwordTransparency', {
                    Text = 'Transparency',
                    Default = 0,
                    Min = 0,
                    Max = 1,
                    Rounding = 2,
                }):AddSlider('SwordReflectance', {
                    Text = 'Reflectance',
                    Default = 0,
                    Min = 0,
                    Max = 1,
                    Rounding = 2,
                })
                q:AddSlider('SwordSpeed', {
                    Text = 'Speed',
                    Default = 0.15,
                    Min = 0.1,
                    Max = 1,
                    Rounding = 2,
                })
                q:AddDropdown('SwordMaterial', {
                    Values = {
                        'ForceField',
                        'Neon',
                        'Plastic',
                        'SmoothPlastic',
                        'Wood',
                        'WoodPlanks',
                        'Marble',
                        'Slate',
                        'Concrete',
                        'Granite',
                        'Brick',
                        'Pebble',
                        'Cobblestone',
                        'Rock',
                        'Sandstone',
                        'Basalt',
                        'CrackedLava',
                        'Limestone',
                        'Pavement',
                        'CorrodedMetal',
                        'DiamondPlate',
                        'Foil',
                        'Metal',
                        'Grass',
                        'LeafyGrass',
                        'Sand',
                        'Fabric',
                        'Snow',
                        'Mud',
                        'Ground',
                        'Asphalt',
                        'Salt',
                        'Ice',
                        'Glacier',
                        'Glass',
                    },
                    Default = 'Neon',
                    Multi = false,
                    Text = 'Material',
                })
                q:AddDivider()
                q:AddLabel'Background Color':AddColorPicker('BackColor', {
                    Default = k.Library.BackColor,
                })
                q:AddSlider('BackTransparency', {
                    Text = 'Transparency',
                    Default = 0.7,
                    Min = 0,
                    Max = 1,
                    Rounding = 2,
                }):AddSlider('BlurSize', {
                    Text = 'Blur',
                    Default = 15,
                    Min = 0,
                    Max = 50,
                    Rounding = 0,
                })
                q:AddSlider('Contrast', {
                    Text = 'Contrast',
                    Default = 0,
                    Min = -10,
                    Max = 10,
                    Rounding = 1,
                }):AddSlider('Saturation', {
                    Text = 'Saturation',
                    Default = 0,
                    Min = -10,
                    Max = 10,
                    Rounding = 1,
                })
                q:AddSlider('Brightness', {
                    Text = 'Brightness',
                    Default = 0,
                    Min = -1,
                    Max = 1,
                    Rounding = 1,
                })
                b:LoadDefault()

                local r = function()
                    k:ThemeUpdate()
                end

                for s, t in {
                    a.BackgroundColor,
                    a.MainColor,
                    a.AccentColor,
                    a.OutlineColor,
                    a.FontColor,
                    a.RiskColor,
                    a.ItemType,
                    a.SwordColor,
                    a.SwordTransparency,
                    a.SwordReflectance,
                    a.SwordSpeed,
                    a.SwordMaterial,
                    a.BlurSize,
                    a.Contrast,
                    a.Saturation,
                    a.Brightness,
                    a.BackColor,
                    a.BackTransparency,
                }do
                    if t.ChangedFuncs then
                        table.insert(t.ChangedFuncs, r)
                    else
                        t.Changed = r
                    end
                end

                k:ThemeUpdate()
            end
            c.BuildConfigSection = function(k, m)
                assert(k.Library, 'Must set SaveManager.Library')

                local n = m:AddRightGroupbox'Configuration'

                n:AddInput('SaveManager_ConfigName', {
                    Text = 'Config name',
                })
                n:AddDropdown('SaveManager_ConfigList', {
                    Text = 'Config list',
                    Values = k:RefreshConfigList(),
                    AllowNull = true,
                })
                n:AddButton('Create config', function()
                    local o = a.SaveManager_ConfigName.Value

                    if o:gsub(' ', '') == '' then
                        return k.Library:Notify('Invalid config name (empty)', 2)
                    end

                    local p, q = k:Save(o)

                    if p then
                        local r = k.Library
                        local s, t = r.Notify, string.format
                        local u = t('Created config %q', o)

                        s(r, u)

                        local v = a.SaveManager_ConfigList
                        local x, y = v.SetValues, k.RefreshConfigList

                        x(v, y(k))
                        a.SaveManager_ConfigList:SetValue(nil)

                        return
                    end

                    return k.Library:Notify('Failed to save config: ' .. q)
                end):AddButton('Load config', function()
                    local o = a.SaveManager_ConfigList.Value
                    local p, q = k:Load(o)

                    if p then
                        local r = k.Library
                        local s, t = r.Notify, string.format
                        local u = t('Loaded config %q', o)

                        s(r, u)

                        return
                    end

                    return k.Library:Notify('Failed to load config: ' .. q)
                end)
                n:AddButton{
                    Text = 'Overwrite config',
                    DoubleClick = true,
                    Func = function()
                        local o = a.SaveManager_ConfigList.Value
                        local p, q = k:Save(o)

                        if not p then
                            return k.Library:Notify('Failed to overwrite config: ' .. q)
                        end

                        local r = k.Library
                        local s, t = r.Notify, string.format
                        local u = t('Overwrote config %q', o)

                        s(r, u)
                    end,
                }:AddButton{
                    Text = 'Delete config',
                    DoubleClick = true,
                    Func = function()
                        local o = a.SaveManager_ConfigList.Value
                        local p, q = k:Delete(o)

                        if p then
                            local r = k.Library
                            local s, t = r.Notify, string.format
                            local u = t('Deleted config %q', o)

                            s(r, u)

                            local v = a.SaveManager_ConfigList
                            local x, y = v.SetValues, k.RefreshConfigList

                            x(v, y(k))
                            a.SaveManager_ConfigList:SetValue(nil)

                            return
                        end

                        return k.Library:Notify('Failed to delete config: ' .. q)
                    end,
                }
                n:AddButton('Refresh list', function()
                    local o = a.SaveManager_ConfigList
                    local p, q = o.SetValues, k.RefreshConfigList

                    p(o, q(k))
                    a.SaveManager_ConfigList:SetValue(nil)
                end)
                n:AddButton('Set autoload', function()
                    local o = a.SaveManager_ConfigList.Value

                    if not o then
                        return
                    end

                    writefile(k.Folder .. '/settings/autoload.txt', o)
                    c.AutoloadLabel:SetText('Current autoload config: ' .. o)

                    local p = k.Library
                    local q, r = p.Notify, string.format
                    local s = r('Set %q to auto load', o)

                    q(p, s)
                end):AddButton('Remove autoload', function()
                    if isfile(k.Folder .. '/settings/autoload.txt') then
                        delfile(k.Folder .. '/settings/autoload.txt')
                    end

                    c.AutoloadLabel:SetText'Current autoload config: none'
                    k.Library:Notify'removed autoload'
                end)

                c.AutoloadLabel = n:AddLabel('Current autoload config: none', true)

                if isfile(k.Folder .. '/settings/autoload.txt') then
                    c.AutoloadLabel:SetText('Current autoload config: ' .. readfile(k.Folder .. '/settings/autoload.txt'))
                end

                n:AddDivider()
                n:AddInput('SaveManager_ConfigTextInput', {
                    Placeholder = 'Paste config here...',
                    Text = 'Import from clipboard',
                    Default = '',
                    Callback = function(o)
                        if o ~= '' then
                            a.SaveManager_ConfigTextInput:SetValue''

                            local p, q = pcall(function()
                                local p, q = j.JSONDecode, base64.decode

                                return p(j, q(o))
                            end)

                            if not p then
                                p, q = pcall(function()
                                    return j:JSONDecode(o)
                                end)
                            end
                            if p then
                                local r

                                if type(q) == 'table' then
                                    if q.objects then
                                        local s, t = k:Load(q)

                                        if s then
                                            k.Library:Notify'Loaded copied config!'

                                            return
                                        end

                                        return k.Library:Notify('Failed to load config: ' .. t)
                                    end

                                    r = k.Library

                                    return r:Notify'Failed to load paste config, did you copy it properly?'
                                end

                                r = k.Library

                                return r:Notify'Failed to load paste config, did you copy it properly?'
                            end

                            return k.Library:Notify'Failed to load paste config, did you copy it properly?'
                        end
                    end,
                })
                n:AddButton('Copy config to clipboard', function()
                    local o = a.SaveManager_ConfigList.Value
                    local p, q = k:Save(o, true)

                    if p then
                        local r, s = setclipboard, base64.encode

                        r(s(q))

                        local t = k.Library
                        local u, v = t.Notify, string.format
                        local x = v('copied config %q', o)

                        u(t, x)

                        return
                    end

                    return k.Library:Notify('Failed to copy config: ' .. q)
                end)
                c:SetIgnoreIndexes{
                    'SaveManager_ConfigList',
                    'SaveManager_ConfigName',
                    'SaveManager_ConfigTextInput',
                }
            end
        end
    end,
    initializeSaveManager = function(a, b, c)
        return function()
            local d = cloneref or function(d)
                return d
            end
            local e, g, j, k = d(game:GetService'HttpService'), isfolder, isfile, listfiles

            c.Folder = ''
            c.Ignore = {}
            c.Parser = {
                Toggle = {
                    Save = function(m, n)
                        return {
                            type = 'Toggle',
                            idx = m,
                            value = n.Value,
                        }
                    end,
                    Load = function(m, n)
                        if a[m] then
                            a[m]:SetValue(n.value)
                        end
                    end,
                },
                Slider = {
                    Save = function(m, n)
                        return {
                            type = 'Slider',
                            idx = m,
                            value = tostring(n.Value),
                        }
                    end,
                    Load = function(m, n)
                        if b[m] then
                            b[m]:SetValue(n.value)
                        end
                    end,
                },
                Dropdown = {
                    Save = function(m, n)
                        return {
                            type = 'Dropdown',
                            idx = m,
                            value = n.Value,
                            mutli = n.Multi,
                        }
                    end,
                    Load = function(m, n)
                        if b[m] then
                            b[m]:SetValue(n.value)
                        end
                    end,
                },
                ColorPicker = {
                    Save = function(m, n)
                        return {
                            type = 'ColorPicker',
                            idx = m,
                            value = n.Value:ToHex(),
                            transparency = n.Transparency,
                        }
                    end,
                    Load = function(m, n)
                        if b[m] then
                            b[m]:SetValueRGB(Color3.fromHex(n.value), n.transparency)
                        end
                    end,
                },
                KeyPicker = {
                    Save = function(m, n)
                        return {
                            type = 'KeyPicker',
                            idx = m,
                            mode = n.Mode,
                            key = n.Value,
                        }
                    end,
                    Load = function(m, n)
                        if b[m] then
                            b[m]:SetValue{
                                n.key,
                                n.mode,
                            }
                        end
                    end,
                },
                Input = {
                    Save = function(m, n)
                        return {
                            type = 'Input',
                            idx = m,
                            text = n.Value,
                        }
                    end,
                    Load = function(m, n)
                        if b[m] and type(n.text) == 'string' then
                            b[m]:SetValue(n.text)
                        end
                    end,
                },
            }

            function c.BuildFolderTree(m)
                local n = {
                    m.Folder,
                    m.Folder .. '/settings',
                    m.Folder .. '/themes',
                }

                for o = 1, #n do
                    local p = n[o]

                    if not g(p) then
                        makefolder(p)
                    end
                end
            end
            function c.CheckFolderTree(m)
                if not g(m.Folder) then
                    c:BuildFolderTree()
                    task.wait()
                end
            end
            function c.SetIgnoreIndexes(m, n)
                for o, p in next, n do
                    m.Ignore[p] = true
                end
            end
            function c.SetFolder(m, n)
                m.Folder = n

                m:BuildFolderTree()
            end
            function c.Save(m, n, o)
                if not n then
                    return false, 'no config file is selected'
                end

                c:CheckFolderTree()

                local p, q = m.Folder .. '/settings/' .. n .. '.json', {objects = {}}

                for r, s in next, a do
                    if m.Ignore[r] then
                        continue
                    end

                    table.insert(q.objects, m.Parser[s.Type].Save(r, s))
                end
                for r, s in next, b do
                    if not m.Parser[s.Type] then
                        continue
                    end
                    if m.Ignore[r] then
                        continue
                    end

                    table.insert(q.objects, m.Parser[s.Type].Save(r, s))
                end

                local r, s = pcall(e.JSONEncode, e, q)

                if not r then
                    return false, 'failed to encode data'
                end
                if not o then
                    writefile(p, s)
                end

                return true, s
            end
            function c.Load(m, n)
                if not n then
                    return false, 'no config file is selected'
                end

                local o = n

                if type(n) ~= 'table' then
                    m:CheckFolderTree()

                    local p = m.Folder .. '/settings/' .. n .. '.json'

                    if not j(p) then
                        return false, 'invalid file'
                    end

                    local q, r = pcall(e.JSONDecode, e, readfile(p))

                    if not q then
                        return false, 'decode error'
                    end

                    o = r
                end
                if type(o) ~= 'table' or type(o.objects) ~= 'table' then
                    return false, 'invalid config data'
                end

                for p, q in o.objects do
                    if type(q) == 'table' and not m.Ignore[q.idx] then
                        local r = m.Parser[q.type]

                        if r then
                            task.spawn(function()
                                if not m.Ignore[q.idx] then
                                    r.Load(q.idx, q)
                                end
                            end)
                        end
                    end
                end

                return true
            end
            function c.Delete(m, n)
                if not n then
                    return false, 'no config file is selected'
                end

                local o = m.Folder .. '/settings/' .. n .. '.json'

                if not j(o) then
                    return false, 'invalid file'
                end

                local p = pcall(delfile, o)

                if not p then
                    return false, 'delete file error'
                end

                return true
            end
            function c.IgnoreThemeSettings(m)
                m:SetIgnoreIndexes{
                    'ThemeManager_ThemeList',
                    'ThemeManager_CustomThemeList',
                    'ThemeManager_CustomThemeName',
                    'VideoLink',
                    'Brightness',
                    'Contrast',
                    'Saturation',
                    'Brightness',
                    'BlurSize',
                    'FontColor',
                    'RiskColor',
                    'MainColor',
                    'AccentColor',
                    'BackgroundColor',
                    outlineColorProperty,
                    'SwordColor',
                    'ItemType',
                    'BackTransparency',
                    'BackColor',
                    'SwordTransparency',
                    'SwordReflectance',
                    'SwordMaterial',
                    'SwordSpeed',
                }
            end
            function c.RefreshConfigList(m)
                local n, o = k(m.Folder .. '/settings'), {}

                for p = 1, #n do
                    local q = n[p]

                    if q:sub(-5) == '.json' then
                        local r = q:find('.json', 1, true)
                        local s, t = r, q:sub(r, r)

                        while t ~= '/' and t ~= '\\' and t ~= '' do
                            r = r - 1
                            t = q:sub(r, r)
                        end

                        if t == '/' or t == '\\' then
                            table.insert(o, q:sub(r + 1, s - 1))
                        end
                    end
                end

                return o
            end
            function c.SetLibrary(m, n)
                m.Library = n
            end
            function c.LoadAutoloadConfig(m)
                c:CheckFolderTree()

                if j(m.Folder .. '/settings/autoload.txt') then
                    local n = readfile(m.Folder .. '/settings/autoload.txt')
                    local o, p = m:Load(n)

                    if not o then
                        return m.Library:Notify('Failed to load autoload config: ' .. p)
                    end
                    if not SILENT then
                        m.Library:Notify(string.format('Auto loaded config %q', n))
                    end
                end
            end

            getgenv().SaveManager = c
        end
    end,
    createFrame = function(a)
        return function(b)
            local c = a:Create(frameClass, {
                BackgroundColor3 = Color3.new(0, 0, 0),
                BorderColor3 = Color3.new(0, 0, 0),
                Size = UDim2.new(1, -4, 0, 100),
                ZIndex = 5,
                Parent = b.Container,
            })
            local e, g, j, k, m, n, o = a:Create(frameClass, {
                BackgroundColor3 = a.MainColor,
                BorderColor3 = a.OutlineColor,
                BorderMode = Enum.BorderMode.Inset,
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 6,
                Parent = c,
            }), a.Create, {}, ColorSequence.new, {}, ColorSequenceKeypoint.new, Color3.new
            local p = o(1, 1, 1)
            local q, r, s = n(0, p), ColorSequenceKeypoint.new, Color3.fromRGB
            local t = s(212, 212, 212)
            local u = r(1, t)

            do
                local v = table.pack(q, u)

                table.move(v, 1, v.n, 1, m)
            end

            j.Color = k(m)
            j.Rotation = 90
            j.Parent = e

            g(a, 'UIGradient', j)
            a:AddToRegistry(c, {
                BorderColor3 = 'Black',
            })
            a:AddToRegistry(e, {
                BackgroundColor3 = 'MainColor',
                BorderColor3 = outlineColorProperty,
            })
            a:OnHighlight(c, c, {BorderColor3 = outlineColorProperty}, {
                BorderColor3 = 'Black',
            })

            local v = {}

            do
                function v.SetSize(x, y)
                    c.Size = UDim2.new(1, -4, 0, y)

                    b:Resize()
                end
                function v.GetOuter(x)
                    return c
                end
                function v.GetInner(x)
                    return e
                end
                function v.GetSize(x)
                    return e.AbsoluteSize
                end

                local x = {}

                table.insert(x, b:AddBlank(5))
                b:Resize()
            end

            return v
        end
    end,
    initializeLibrary = function(a, b, c, e, g, j, k, m, n, o, p, q, r, s, t, u, v)
        return function()
            rivals.fn16 = function()
                local x = g:GetPlayers()

                for y = 1, #x do
                    x[y] = x[y].Name
                end

                table.sort(x, function(y, z)
                    return y < z
                end)

                return x
            end
            rivals.fn17 = function()
                local x = o:GetTeams()

                for y = 1, #x do
                    x[y] = x[y].Name
                end

                table.sort(x, function(y, z)
                    return y < z
                end)

                return x
            end

            function b.SafeCallback(x, y, ...)
                if not y then
                    return
                end
                if not b.NotifyOnError then
                    return y(...)
                end

                local z, A = pcall(y, ...)

                if not z then
                    local B, C = A:find':%d+: '

                    if not C then
                        return b:Notify(A)
                    end

                    return b:Notify(A:sub(C + 1), 3)
                end
            end
            function b.AttemptSave(x)
                if b.SaveManager then
                    b.SaveManager:Save()
                end
            end
            function b.Create(x, y, z)
                local A = y

                if typeof(y) == 'string' then
                    A = Instance.new(y)
                end

                for B, C in next, z do
                    local D, E = pcall(function()
                        A[B] = C
                    end)

                    if not D then
                        e(E)
                    end
                end

                return A
            end
            function b.EnableFlagCopying(x, y)
                b.FlagCopying = y
            end
            function b.ApplyTextStroke(x, y)
                y.TextStrokeTransparency = 1

                return b:Create('UIStroke', {
                    Color = Color3.new(0, 0, 0),
                    Thickness = 1,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Parent = y,
                })
            end
            function b.CreateLabel(x, y, z)
                local A = b:Create('TextLabel', {
                    BackgroundTransparency = 1,
                    Font = b.Font,
                    TextColor3 = b.FontColor,
                    TextSize = 16,
                    TextStrokeTransparency = 0,
                })

                b:ApplyTextStroke(A)
                b:AddToRegistry(A, {
                    TextColor3 = 'FontColor',
                }, z)

                return b:Create(A, y)
            end
            function b.MakeDraggable(x, y, z, A)
                y.Active = true

                y.InputBegan:Connect(CommonCallbacks.createWindowDragHandler(A, b, r, y, z, m, u))
            end

            local x = Instance.new('ScreenGui', c)

            function b.MakeDraggableOutline(y, z, A, B)
                z.Active = true

                z.InputBegan:Connect(function(C)
                    if C.UserInputType == Enum.UserInputType.MouseButton1 then
                        if B == true and b.CantDragForced == true then
                            return
                        end

                        local D = Vector2.new(r.X - z.AbsolutePosition.X, r.Y - z.AbsolutePosition.Y)

                        if D.Y > (A or 40) then
                            return
                        end

                        local E = b:Create(frameClass, {
                            Parent = x,
                            AnchorPoint = z.AnchorPoint,
                            BackgroundTransparency = 1,
                            Size = z.Size,
                            Position = z.Position,
                        })
                        local F = b:Create('UIStroke', {
                            Parent = E,
                            Color = b.AccentColor or Color3.new(0, 0, 0),
                        })

                        b.IsDragging = true

                        while m:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
                            E.Position = UDim2.new(0, r.X - D.X + (z.Size.X.Offset * z.AnchorPoint.X), 0, r.Y - D.Y + (z.Size.Y.Offset * z.AnchorPoint.Y))
                            F.Color = b.AccentColor or Color3.new(0, 0, 0)

                            u:Wait()
                        end

                        z.Position = E.Position

                        E:Destroy()

                        b.IsDragging = false
                    end
                    if C.UserInputType == Enum.UserInputType.Touch then
                        if B == true and b.CantDragForced == true then
                            return
                        end

                        local D = Vector2.new(C.Position.X - z.AbsolutePosition.X, C.Position.Y - z.AbsolutePosition.Y)

                        if D.Y > (A or 40) then
                            return
                        end

                        local E = b:Create(frameClass, {
                            Parent = x,
                            AnchorPoint = z.AnchorPoint,
                            BackgroundTransparency = 1,
                            Size = z.Size,
                            Position = z.Position,
                        })
                        local F = b:Create('UIStroke', {
                            Parent = E,
                            Color = b.AccentColor or Color3.new(0, 0, 0),
                        })

                        b.IsDragging = true

                        local G, H = true

                        H = C.Changed:Connect(function()
                            if C.UserInputState == Enum.UserInputState.End then
                                G = false
                            end
                        end)

                        while G do
                            E.Position = UDim2.new(0, C.Position.X - D.X + (z.Size.X.Offset * z.AnchorPoint.X), 0, C.Position.Y - D.Y + (z.Size.Y.Offset * z.AnchorPoint.Y))
                            F.Color = b.AccentColor or Color3.new(0, 0, 0)

                            u:Wait()
                        end

                        z.Position = E.Position

                        if H then
                            H:Disconnect()
                        end

                        E:Destroy()

                        b.IsDragging = false
                    end
                end)
            end
            function b.MakeDraggableUsingParent(y, z, A, B, C)
                z.Active = true

                if b.IsMobile == false then
                    z.InputBegan:Connect(CommonCallbacks.createWindowDragHandler(C, b, r, A, B, m, u))
                else
                    b:MakeDraggable(A, B, C)
                end
            end
            function b.MakeResizable(y, z, A)
                z.Active = true

                local B, C, D = 25, 0.5, b:Create(frameClass, {
                    SizeConstraint = Enum.SizeConstraint.RelativeXX,
                    BackgroundColor3 = Color3.new(0, 0, 0),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Size = UDim2.new(0, 30, 0, 30),
                    Position = UDim2.new(1, -30, 1, -30),
                    Visible = true,
                    ClipsDescendants = true,
                    ZIndex = 1,
                    Parent = z,
                })
                local E = b:Create('ImageButton', {
                    BackgroundColor3 = b.AccentColor,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Size = UDim2.new(2, 0, 2, 0),
                    Position = UDim2.new(1, -30, 1, -30),
                    ZIndex = 2,
                    Parent = D,
                })
                local F = b:Create('UICorner', {
                    CornerRadius = UDim.new(0.5, 0),
                    Parent = E,
                })

                b:AddToRegistry(E, {
                    BackgroundColor3 = 'AccentColor',
                })

                D.Size = UDim2.fromOffset(B, B)
                D.Position = UDim2.new(1, -B, 1, -B)
                A = A or b.MinSize

                local G, H, I = (b:Create('UIStroke', {
                    Color = b.AccentColor or Color3.new(0, 0, 0),
                }))

                G.Color = b.AccentColor or Color3.new(0, 0, 0)

                local function f(L)
                    E.Position = UDim2.new()
                    E.Size = UDim2.new(2, 0, 2, 0)
                    E.Parent = D
                    E.BackgroundTransparency = L
                    F.Parent = E
                    H = nil

                    if I then
                        G.Parent = nil
                        z.Size = I.Size

                        I:Destroy()
                    end
                end

                if b.IsMobile ~= true then
                    E.MouseButton1Down:Connect(function()
                        if H then
                            return
                        end

                        H = Vector2.new(r.X - (z.AbsolutePosition.X + z.AbsoluteSize.X), r.Y - (z.AbsolutePosition.Y + z.AbsoluteSize.Y))
                        I = b:Create(frameClass, {
                            Parent = x,
                            AnchorPoint = z.AnchorPoint,
                            BackgroundTransparency = 1,
                            Size = z.Size,
                            Position = z.Position,
                        })
                        G.Parent = I
                        E.BackgroundTransparency = 1
                        E.Size = UDim2.fromOffset(b.ScreenGui.AbsoluteSize.X, b.ScreenGui.AbsoluteSize.Y)
                        E.Position = UDim2.new()
                        F.Parent = nil
                        E.Parent = b.ScreenGui
                    end)
                    E.MouseMoved:Connect(function()
                        if not H then
                            return
                        end

                        local L = Vector2.new(r.X - H.X, r.Y - H.Y)
                        local M = Vector2.new(math.clamp(L.X - z.AbsolutePosition.X, A.X, math.huge), math.clamp(L.Y - z.AbsolutePosition.Y, A.Y, math.huge))

                        I.Size = UDim2.fromOffset(M.X, M.Y)
                    end)
                    E.MouseButton1Up:Connect(function()
                        f(C)
                    end)
                else
                    E.InputBegan:Connect(function(L)
                        if L.UserInputType ~= Enum.UserInputType.Touch then
                            return
                        end
                        if H then
                            return
                        end

                        H = Vector2.new(L.Position.X - (z.AbsolutePosition.X + z.AbsoluteSize.X), L.Position.Y - (z.AbsolutePosition.Y + z.AbsoluteSize.Y))
                        I = b:Create(frameClass, {
                            Parent = x,
                            AnchorPoint = z.AnchorPoint,
                            BackgroundTransparency = 1,
                            Size = z.Size,
                            Position = z.Position,
                        })
                        G.Parent = I
                    end)
                    E.InputChanged:Connect(function(L)
                        if L.UserInputType ~= Enum.UserInputType.Touch then
                            return
                        end
                        if not H then
                            return
                        end

                        local M = Vector2.new(L.Position.X - H.X, L.Position.Y - H.Y)
                        local N = Vector2.new(math.clamp(M.X - z.AbsolutePosition.X, A.X, math.huge), math.clamp(M.Y - z.AbsolutePosition.Y, A.Y, math.huge))

                        I.Size = UDim2.fromOffset(N.X, N.Y)
                    end)
                    E.InputEnded:Connect(function(L)
                        if L.UserInputType ~= Enum.UserInputType.Touch then
                            return
                        end

                        f(C)
                    end)
                end

                f(C)
            end
            function b.AddToolTip(y, z, A)
                local C, D = b:GetTextBounds(z, b.Font, 14)
                local E = b:Create(frameClass, {
                    BackgroundColor3 = b.MainColor,
                    BorderColor3 = b.OutlineColor,
                    Size = UDim2.fromOffset(C + 5, D + 4),
                    ZIndex = 100,
                    Parent = b.ScreenGui,
                    Visible = false,
                })
                local F = b:CreateLabel{
                    Position = UDim2.fromOffset(3, 1),
                    Size = UDim2.fromOffset(C, D),
                    TextSize = 14,
                    Text = z,
                    TextColor3 = b.FontColor,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = E.ZIndex + 1,
                    Parent = E,
                }

                b:AddToRegistry(E, {
                    BackgroundColor3 = 'MainColor',
                    BorderColor3 = outlineColorProperty,
                })
                b:AddToRegistry(F, {
                    TextColor3 = 'FontColor',
                })

                local G = false

                A.MouseEnter:Connect(function()
                    if b:MouseIsOverOpenedFrame() then
                        return
                    end

                    G = true
                    E.Position = UDim2.fromOffset(r.X + 15, r.Y + 12)
                    E.Visible = true

                    while G do
                        j.Heartbeat:Wait()

                        E.Position = UDim2.fromOffset(r.X + 15, r.Y + 12)
                    end
                end)
                A.MouseLeave:Connect(function()
                    G = false
                    E.Visible = false
                end)

                if rivals.v184 then
                    rivals.v184:GetPropertyChangedSignal'Visible':Connect(function()
                        if rivals.v184.Visible == false then
                            G = false
                            E.Visible = false
                        end
                    end)
                end
            end
            function b.OnHighlight(y, z, A, C, D, E)
                local function Q()
                    local F = b.RegistryMap[A]

                    for G, H in next, D do
                        A[G] = b[H] or H

                        if F and F.Properties[G] then
                            F.Properties[G] = H
                        end
                    end
                end
                local function i()
                    if E and not E() then
                        Q()

                        return
                    end

                    local F = b.RegistryMap[A]

                    for G, H in next, C do
                        A[G] = b[H] or H

                        if F and F.Properties[G] then
                            F.Properties[G] = H
                        end
                    end
                end

                z.MouseEnter:Connect(function()
                    i()
                end)
                z.MouseMoved:Connect(function()
                    i()
                end)
                z.MouseLeave:Connect(function()
                    Q()
                end)
            end
            function b.MouseIsOverOpenedFrame(y)
                for z, A in next, b.OpenedFrames do
                    local C, D = z.AbsolutePosition, z.AbsoluteSize

                    if r.X >= C.X and r.X <= C.X + D.X and r.Y >= C.Y and r.Y <= C.Y + D.Y then
                        return true
                    end
                end
            end
            function b.IsMouseOverFrame(y, z)
                local A, C = z.AbsolutePosition, z.AbsoluteSize

                if r.X >= A.X and r.X <= A.X + C.X and r.Y >= A.Y and r.Y <= A.Y + C.Y then
                    return true
                end
            end
            function b.UpdateDependencyBoxes(y)
                for z, A in next, b.DependencyBoxes do
                    A:Update()
                end
            end
            function b.MapValue(y, z, A, C, D, E)
                return (1 - ((z - A) / (C - A))) * D + ((z - A) / (C - A)) * E
            end
            function b.GetTextBounds(y, z, A, C, D)
                local E = k:GetTextSize(z, C, A, D or Vector2.new(1920, 1080))

                return E.X, E.Y
            end
            function b.GetDarkerColor(y, z)
                local A, C, D = Color3.toHSV(z)

                return Color3.fromHSV(A, C, D / 1.5)
            end

            b.AccentColorDark = b:GetDarkerColor(b.AccentColor)

            function b.AddToRegistry(y, z, A, C)
                local D = #b.Registry + 1
                local E = {
                    Instance = z,
                    Properties = A,
                    Idx = D,
                }

                table.insert(b.Registry, E)

                b.RegistryMap[z] = E

                if C then
                    table.insert(b.HudRegistry, E)
                end
            end
            function b.RemoveFromRegistry(y, z)
                local A = b.RegistryMap[z]

                if not A then
                    return
                end

                removeRegistryEntry(b.Registry, A)
                removeRegistryEntry(b.HudRegistry, A)

                b.RegistryMap[z] = nil
            end
            function b.UpdateColorsUsingRegistry(y)
                for z, A in next, b.Registry do
                    for C, D in next, A.Properties do
                        if typeof(D) == 'string' then
                            A.Instance[C] = b[D]
                        elseif typeof(D) == 'function' then
                            A.Instance[C] = D()
                        end
                    end
                end
            end
            function b.GiveSignal(y, z)
                table.insert(b.Signals, z)
            end
            function b.Unload(y)
                for z = #b.Signals, 1, -1 do
                    local A = table.remove(b.Signals, z)

                    A:Disconnect()
                end

                if b.OnUnload then
                    b.OnUnload()
                end

                p:UnbindAction'Freeze'
                s:Destroy()
                t:Destroy()
                q:Destroy()
                a:Destroy()
            end
            function b.CreateEvent(y, z)
                y.Events[z] = Instance.new(eventClass)
            end
            function b.FireEvent(y, z, ...)
                y.Events[z]:Fire(...)
            end
            function b.OnEvent(y, z)
                return y.Events[z].Event
            end
            function b.OnUnload(y, z)
                b.OnUnload = z
            end

            local y = {}

            function b.BindToInput(z, A, C)
                y[A] = y[A] or {}

                table.insert(y[A], C)
            end

            b:GiveSignal(m.InputBegan:Connect(function(z, ...)
                if not rivals.flag4 then
                    return
                end

                local A = y[z.KeyCode] or y[z.UserInputType]

                if A then
                    for C, D in pairs(A)do
                        task.spawn(D, z, ...)
                    end
                end
            end))

            function b.AddContextMenu(z, A, C)
                local D = {Visible = false}

                D.Options = {}
                D.Container = b:Create('ImageButton', {
                    BorderColor3 = Color3.new(),
                    ZIndex = 14,
                    Visible = false,
                    Parent = a,
                    Image = '',
                    Active = false,
                    AutoButtonColor = false,
                })
                D.Inner = b:Create(frameClass, {
                    BackgroundColor3 = b.BackgroundColor,
                    BorderColor3 = b.OutlineColor,
                    BorderMode = Enum.BorderMode.Inset,
                    Size = UDim2.fromScale(1, 1),
                    ZIndex = 15,
                    Parent = D.Container,
                })

                b:Create('UIListLayout', {
                    Name = 'Layout',
                    HorizontalAlignment = Enum.HorizontalAlignment.Left,
                    FillDirection = Enum.FillDirection.Vertical,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = D.Inner,
                })
                b:Create('UIPadding', {
                    Name = 'Padding',
                    PaddingLeft = UDim.new(0, 0),
                    Parent = D.Inner,
                })

                local function i()
                    D.Container.Position = UDim2.fromOffset((A.AbsolutePosition.X + A.AbsoluteSize.X) + 4, A.AbsolutePosition.Y + 1)
                end
                local function T()
                    local E = 60

                    for F, G in next, D.Inner:GetChildren()do
                        if G:IsA'TextLabel' then
                            E = math.max(E, G.TextBounds.X)
                        end
                    end

                    D.Container.Size = UDim2.fromOffset(E + 8, D.Inner.Layout.AbsoluteContentSize.Y + 4)
                end

                local E = false

                (C or A).InputBegan:Connect(function(F)
                    if F.UserInputType == Enum.UserInputType.MouseButton1 and not b:MouseIsOverOpenedFrame() then
                        return D:Hide()
                    end
                    if F.UserInputType == Enum.UserInputType.MouseButton2 and not b:MouseIsOverOpenedFrame() then
                        return D:Show()
                    end
                end)
                b:BindToInput(Enum.UserInputType.MouseButton1, function()
                    if E and not b:IsMouseOverFrame(D.Container) then
                        D:Hide()
                    end
                end)
                b:BindToInput(Enum.UserInputType.MouseButton2, function()
                    if E and not b:IsMouseOverFrame(D.Container) and not b:IsMouseOverFrame(A) then
                        D:Hide()
                    end
                end)
                task.spawn(i)
                task.spawn(T)
                b:AddToRegistry(D.Inner, {
                    BackgroundColor3 = 'BackgroundColor',
                    BorderColor3 = outlineColorProperty,
                })

                function D.Show(F)
                    i()
                    T()

                    E = true

                    for G, H in next, b.OpenedFrames do
                        if G.Name == 'Color' then
                            G.Visible = false
                            b.OpenedFrames[G] = nil
                        end
                    end

                    F.Container.Visible = true
                    b.OpenedFrames[D.Container] = true
                end
                function D.Hide(F)
                    E = false
                    F.Container.Visible = false

                    task.wait()

                    b.OpenedFrames[D.Container] = nil
                end
                function D.AddOption(F, G, H)
                    if type(H) ~= 'function' then
                        H = noop
                    end

                    local I = b:CreateLabel{
                        Active = false,
                        Size = UDim2.new(1, 0, 0, 15),
                        TextSize = 13,
                        Text = G,
                        ZIndex = 16,
                        Parent = F.Inner,
                        TextXAlignment = Enum.TextXAlignment.Center,
                    }

                    b:OnHighlight(I, I, {
                        TextColor3 = 'AccentColor',
                    }, {
                        TextColor3 = 'FontColor',
                    })
                    I.InputBegan:Connect(function(L)
                        if L.UserInputType ~= Enum.UserInputType.MouseButton1 then
                            return
                        end

                        H()
                    end)

                    return I
                end

                return D
            end

            b:GiveSignal(a.DescendantRemoving:Connect(function(z)
                if b.RegistryMap[z] then
                    b:RemoveFromRegistry(z)
                end
            end))

            function b.SetWatermarkVisibility(z, A)
                b.Watermark.Visible = A
            end
            function b.SetWatermark(z, A)
                local C, D = b:GetTextBounds(A, b.Font, 14)

                b.Watermark.Size = UDim2.new(0, C + 15, 0, (D * 1.5) + 3)
                b.WatermarkText.Text = A
            end

            local z, A, C, D = {
                BarPosition = {
                    Top = UDim2.new(0, -1, 0, 0),
                    Left = UDim2.new(0, -1, 0, -1),
                    Right = UDim2.new(1, -2, 0, -1),
                    Bottom = UDim2.new(0, -1, 1, -2),
                },
                BarSize = {
                    Top = UDim2.new(1, 3, 0, 2),
                    Left = UDim2.new(0, 3, 1, 2),
                    Right = UDim2.new(0, 3, 1, 2),
                    Bottom = UDim2.new(1, 3, 0, 2),
                },
            }, b.NotificationStyle, string.char, math.max
            local E, F = function()
                local E = A.OverrideColor

                if E then
                    return E()
                end

                return b.MainColor, b.AccentColor, b.OutlineColor, b.FontColor
            end

            do
                local G = b:Create(frameClass, {
                    BorderColor3 = Color3.new(0, 0, 0),
                    Position = UDim2.new(0, 100, 0, 10),
                    ClipsDescendants = true,
                    ZIndex = 100,
                })
                local H = b:Create(frameClass, {
                    BorderMode = Enum.BorderMode.Inset,
                    Size = UDim2.new(1, 0, 1, 0),
                    ZIndex = 101,
                    Parent = G,
                    Name = 'inner',
                })
                local I = b:Create(frameClass, {
                    BackgroundColor3 = Color3.new(1, 1, 1),
                    BorderSizePixel = 0,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    ZIndex = 102,
                    Parent = H,
                    Name = 'inner',
                })

                b:Create('UIGradient', {
                    Rotation = -90,
                    Parent = I,
                })
                b:CreateLabel{
                    Position = UDim2.new(0, 4, 0, 0),
                    Size = UDim2.new(1, -4, 1, 0),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextSize = 14,
                    ZIndex = 103,
                    Name = 'label',
                    Parent = I,
                }
                b:Create(frameClass, {
                    BorderSizePixel = 0,
                    ZIndex = 104,
                    Name = 'bar',
                    Parent = G,
                })

                F = G
            end

            function b.CreatePopout(G, H)
                if type(H.Title) ~= 'string' then
                    H.Title = 'No title'
                end
                if typeof(H.Position) ~= 'UDim2' then
                    H.Position = UDim2.fromOffset(175, 50)
                end

                local I = Instance.new'ScreenGui'

                v(I)

                I.ZIndexBehavior = Enum.ZIndexBehavior.Global
                I.Parent = c
                I.DisplayOrder = (H.ZIndex or 0) + 19

                if H.Center then
                    H.AnchorPoint = Vector2.new(0.5, 0.5)
                    H.Position = UDim2.fromScale(0.5, 0.5)
                end

                local L, M = {}, b:Create(frameClass, {
                    AnchorPoint = H.AnchorPoint,
                    BackgroundColor3 = Color3.new(0, 0, 0),
                    BorderSizePixel = 0,
                    Position = H.Position,
                    Size = UDim2.fromOffset(H.Size.X, H.Size.Y),
                    Visible = H.AutoShow,
                    ZIndex = 1,
                    Parent = I,
                })

                if not H.RemoveTopbar then
                    b:MakeDraggableOutline(M, 25)
                end

                local N = b:Create(frameClass, {
                    BackgroundColor3 = b.MainColor,
                    BorderColor3 = b.OutlineColor,
                    BorderMode = Enum.BorderMode.Inset,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    ZIndex = 1,
                    Parent = M,
                })

                b:AddToRegistry(N, {
                    BackgroundColor3 = 'MainColor',
                    BorderColor3 = outlineColorProperty,
                })

                if not H.RemoveTopbar then
                    b:CreateLabel{
                        Position = UDim2.new(0, 0, 0, 0),
                        Size = UDim2.new(1, 0, 0, 25),
                        Text = H.Title or '',
                        TextXAlignment = Enum.TextXAlignment.Center,
                        ZIndex = 1,
                        Font = b.Font,
                        Parent = N,
                    }

                    local O = b:Create('TextLabel', {
                        BackgroundTransparency = 1,
                        Font = b.Font,
                        TextColor3 = b.AccentColor,
                        TextSize = 16,
                        TextStrokeTransparency = 0,
                        Position = UDim2.new(0, -8, 0, 0),
                        Size = UDim2.new(1, 0, 0, 25),
                        Text = H.Version or '',
                        RichText = true,
                        TextXAlignment = Enum.TextXAlignment.Right,
                        ZIndex = 1,
                        Parent = N,
                    })

                    b:AddToRegistry(O, {
                        TextColor3 = 'AccentColor',
                    })
                end

                local O, P = H.RemoveTopbar and 8 or 25, H.RemoveTopbar and -16 or -33
                local R = b:Create(frameClass, {
                    BackgroundColor3 = b.BackgroundColor,
                    BorderColor3 = b.OutlineColor,
                    Position = UDim2.new(0, 8, 0, O),
                    Size = UDim2.new(1, -16, 1, P),
                    ZIndex = 1,
                    Parent = N,
                })

                b:AddToRegistry(R, {
                    BackgroundColor3 = 'BackgroundColor',
                    BorderColor3 = outlineColorProperty,
                })

                local S = b:Create(frameClass, {
                    BackgroundColor3 = b.BackgroundColor,
                    BorderColor3 = Color3.new(0, 0, 0),
                    BorderMode = Enum.BorderMode.Inset,
                    Position = UDim2.new(0, 0, 0, 0),
                    Size = UDim2.new(1, 0, 1, 0),
                    ZIndex = 1,
                    Parent = R,
                })

                b:AddToRegistry(S, {
                    BackgroundColor3 = 'BackgroundColor',
                })

                local U = b:Create(frameClass, {
                    BackgroundColor3 = b.BackgroundColor,
                    BorderColor3 = b.OutlineColor,
                    Position = UDim2.new(0, 8, 0, 8),
                    Size = UDim2.new(1, -16, 1, -16),
                    ZIndex = 2,
                    Visible = true,
                    Parent = S,
                })
                local V = b:Create(frameClass, {
                    BackgroundTransparency = 1,
                    Parent = U,
                    Size = UDim2.fromScale(1, 1),
                    Position = UDim2.fromOffset(2, 2),
                })

                b:Create('UIListLayout', {
                    Padding = UDim.new(0, 0),
                    FillDirection = Enum.FillDirection.Vertical,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    HorizontalAlignment = Enum.HorizontalAlignment.Left,
                    Parent = V,
                })
                b:AddToRegistry(U, {
                    BackgroundColor3 = 'BackgroundColor',
                    BorderColor3 = outlineColorProperty,
                })
                b:AddToRegistry(V, {
                    BackgroundColor3 = 'MainColor',
                    BorderColor3 = outlineColorProperty,
                })

                L.Holder = M
                L.Container = V

                function L.Resize(W)
                    local X = 0

                    for Y, Z in next, V:GetChildren()do
                        if (not Z:IsA'UIListLayout') and Z.Visible then
                            X = X + Z.AbsoluteSize.Y
                        end
                    end

                    M.Size = UDim2.fromOffset(H.Size.X, 16 + X + (V.AbsolutePosition.Y - M.AbsolutePosition.Y))
                end
                function L.Toggle(W)
                    M.Visible = not M.Visible
                end
                function L.GetSize(W)
                    return V.AbsoluteSize
                end

                V:GetPropertyChangedSignal'AbsoluteSize':Connect(function()
                    task.wait()
                    L:Resize()
                end)
                L:Resize()
                setmetatable(L, n)

                return L
            end

            local G, H, I = UDim2.new, ColorSequence.new, ColorSequenceKeypoint.new

            function b.Notify(L, M, P)
                local R, U = b:GetTextBounds(M, b.Font, 14)

                U = U + 7

                local V, W, X, Y, Z = A.Transparency, E()
                local aa = F:Clone()

                aa.BackgroundColor3 = W
                aa.Name = C(256 - D(1, #M % 256))
                aa.Size = G(0, 0, 0, U)
                aa.Transparency = V

                local ab = aa.inner

                ab.BackgroundColor3 = W
                ab.BorderColor3 = Y
                ab.Transparency = V

                local ac = ab.inner

                ac.Transparency = V

                local ad = ac.UIGradient

                ad.Color = H{
                    I(0, b:GetDarkerColor(W)),
                    I(1, W),
                }

                local ae = ac.label

                ae.Text = M
                ae.TextColor3 = Z

                local af = aa.bar

                af.BackgroundColor3 = X
                af.Size = z.BarSize[A.BarSide] or G(0, 3, 1, 2)
                af.Position = z.BarPosition[A.BarSide]
                aa.Parent = b.NotificationArea

                pcall(aa.TweenSize, aa, UDim2.new(0, R + 8 + 4, 0, U), 'Out', 'Quad', 0.4, true)
                task.spawn(function()
                    wait(P or 5)
                    pcall(aa.TweenSize, aa, UDim2.new(0, 0, 0, U), 'Out', 'Quad', 0.4, true)
                    wait(0.4)
                    aa:Destroy()
                end)
            end
            function b.IsVisible(aa)
                return rivals.flag4
            end

            b:CreateEvent'VisibilityChanged'
        end
    end,
    createToggle = function(a, aa, ac, af)
        return function(b, c, e)
            local g = {}

            assert(e.Text, 'AddInput: Missing `Text` string.')

            local j, k, m, n = {}, {
                Value = e.Default or false,
                Type = 'Toggle',
                Visible = typeof(e.Visible) ~= 'boolean' and true or e.Visible,
            }, (e.Callback)

            g.createCallback9 = function(o, p, q, r, s, t, u, v, x, z, A, C, D, E)
                return function()
                    function E.Display(F)
                        x.BackgroundColor3 = E.Value and z.AccentColor or z.MainColor
                        x.BorderColor3 = E.Value and z.AccentColorDark or z.OutlineColor
                        z.RegistryMap[x].Properties.BackgroundColor3 = E.Value and 'AccentColor' or 'MainColor'
                        z.RegistryMap[x].Properties.BorderColor3 = E.Value and 'AccentColorDark' or outlineColorProperty
                    end

                    E.UpdateColors = E.Display

                    function E.OnChanged(F, G)
                        table.insert(E.ChangedFuncs, G)
                        G(E.Value)
                    end
                    function E.SetValue(F, G)
                        if E.SettingValue then
                            return
                        end

                        E.SettingValue = true
                        G = not not G
                        E.Value = G

                        E:Display()

                        for H, I in next, E.Addons do
                            if I.Type == 'KeyPicker' and I.SyncToggleState then
                                I.Toggled = G

                                I:Update()
                            end
                        end

                        z:SafeCallback(E.Callback, G)

                        for H, I in E.ChangedFuncs do
                            z:SafeCallback(I, G)
                        end

                        z:UpdateDependencyBoxes()

                        E.SettingValue = false
                    end
                    function E.SetVisible(F, G)
                        E.Visible = G
                        A.Visible = E.Visible

                        if Blank then
                            Blank.Visible = E.Visible
                        end

                        p:Resize()
                    end
                    function E.Remove(F)
                        for G, H in u do
                            H:Destroy()
                        end

                        t[v] = nil

                        q:Destroy()
                        table.clear(E)
                        p:Resize()
                    end

                    o.InputBegan:Connect(function(F)
                        if z.IsDragging then
                            return
                        end
                        if (F.UserInputType == Enum.UserInputType.MouseButton1 and not z:MouseIsOverOpenedFrame()) or F.UserInputType == Enum.UserInputType.Touch then
                            E:SetValue(not E.Value)
                            z:AttemptSave()
                        end
                    end)

                    if z.FlagCopying then
                        local F = z:AddContextMenu(A, o)

                        F:AddOption('Copy Flag', function()
                            pcall(setclipboard, E.Idx)
                            task.wait()
                            z:Notify('Copied flag to clipboard!', 2)
                            F:Hide()
                        end)
                    end
                    if E.Risky then
                        z:RemoveFromRegistry(D)

                        D.TextColor3 = z.RiskColor

                        z:AddToRegistry(D, {
                            TextColor3 = 'RiskColor',
                        })
                    end

                    E:Display()
                    table.insert(u, p:AddBlank(s.BlankSize or 7))
                    p:Resize()

                    E.ColorPickerCount = 0
                    E.ToggleRegion = o
                    E.TextLabel = D
                    E.Container = r

                    setmetatable(E, C)

                    t[v] = E

                    z:UpdateDependencyBoxes()
                end
            end

            if m then
                local o = {}

                k.Callback = m
                k.Addons = {}
                k.ChangedFuncs = {}
                k.SettingValue = false
                k.Risky = e.Risky
                k.Scrambled = e.Scrambled
                k.Idx = c

                local p = b.Container
                local q = ac:Create(frameClass, {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, -25, 0, 13),
                    Visible = k.Visible,
                    ZIndex = 5,
                    Parent = p,
                })
                local r = ac:Create(frameClass, {
                    BackgroundColor3 = Color3.new(0, 0, 0),
                    BorderColor3 = Color3.new(0, 0, 0),
                    Size = UDim2.new(0, 13, 0, 13),
                    Visible = k.Visible,
                    ZIndex = 5,
                    Parent = q,
                })

                ac:AddToRegistry(r, {
                    BorderColor3 = 'Black',
                })

                local s = ac:Create(frameClass, {
                    BackgroundColor3 = ac.MainColor,
                    BorderColor3 = ac.OutlineColor,
                    BorderMode = Enum.BorderMode.Inset,
                    Size = UDim2.new(1, 0, 1, 0),
                    ZIndex = 6,
                    Parent = r,
                })

                ac:AddToRegistry(s, {
                    BackgroundColor3 = 'MainColor',
                    BorderColor3 = outlineColorProperty,
                })

                local t = ac:CreateLabel{
                    Size = UDim2.new(1, 0, 1, 0),
                    Position = UDim2.new(0, 19, 0, 0),
                    TextSize = 14,
                    Text = e.Text,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 6,
                    Parent = q,
                }

                ac:Create('UIListLayout', {
                    Padding = UDim.new(0, 4),
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Right,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = t,
                })

                local u = ac:Create(frameClass, {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 170, 1, 0),
                    ZIndex = 8,
                    Parent = r,
                })

                ac:OnHighlight(u, r, {BorderColor3 = outlineColorProperty}, {
                    BorderColor3 = 'Black',
                })

                local v, x

                function o.createCallback32(z, A, C, D)
                    return function()
                        local E, F, G, H, I, L, M, P

                        if rivals.flag4 then
                            if aa[z] then
                                if not D.hovered then
                                    D.progress = math.max(D.progress - D.speed, 0)
                                else
                                    D.progress = math.min(D.progress + D.speed, 1)
                                end

                                local R, U = {}, #A.Text
                                local V, W, X, Y, Z = math.floor(D.progress * U), 1, U + 0, 0

                                while true do
                                    Y += 1

                                    if Y <= X then
                                        local ag = Y
                                        local ah = A.Text:sub(ag, ag)

                                        if not (ag <= V) then
                                            local ai, aj, ak, al, am, an = {}

                                            function ai.run101()
                                                while true do
                                                    aj = string.char
                                                    ak = math.random
                                                    al = table.pack(ak(33, 126))
                                                    E = (if al.n >= 4 then al[4]else E)
                                                    F = (if al.n >= 5 then al[5]else F)
                                                    G = (if al.n >= 6 then al[6]else G)
                                                    H = (if al.n >= 7 then al[7]else H)
                                                    I = (if al.n >= 8 then al[8]else I)
                                                    L = (if al.n >= 9 then al[9]else L)
                                                    M = (if al.n >= 10 then al[10]else M)
                                                    P = (if al.n >= 11 then al[11]else P)
                                                    R[ag] = aj(table.unpack(al, 1, al.n))
                                                    am = nil

                                                    while true do
                                                        Y += W

                                                        if Y <= X then
                                                            ag = Y
                                                            an = A.Text:sub(ag, ag)

                                                            if ag <= V then
                                                                E = nil
                                                                F = nil
                                                                G = nil
                                                                H = nil
                                                                I = nil
                                                                L = nil
                                                                M = nil
                                                                P = nil
                                                                R[ag] = an
                                                            elseif an == ' ' then
                                                                R[ag] = ' '
                                                            else
                                                                am = 1

                                                                break
                                                            end
                                                        else
                                                            break
                                                        end
                                                    end

                                                    if am == 1 then
                                                        continue
                                                    end

                                                    break
                                                end
                                            end

                                            if ah == ' ' then
                                                local ao

                                                while true do
                                                    R[ag] = ' '

                                                    local ap

                                                    while true do
                                                        Y += 1

                                                        if Y <= X then
                                                            ag = Y
                                                            Z = A.Text:sub(ag, ag)

                                                            if ag <= V then
                                                                R[ag] = Z
                                                            else
                                                                ap = 1

                                                                break
                                                            end
                                                        else
                                                            break
                                                        end
                                                    end

                                                    if ap == 1 then
                                                        if Z == ' ' then
                                                            continue
                                                        else
                                                            ao = 1

                                                            break
                                                        end
                                                    end

                                                    break
                                                end

                                                if ao == 1 then
                                                    ai.run101()
                                                end
                                            else
                                                ai.run101()
                                            end

                                            C.Text = table.concat(R)

                                            return
                                        end

                                        R[ag] = ah
                                    else
                                        break
                                    end
                                end

                                C.Text = table.concat(R)

                                return
                            end

                            x:Disconnect()

                            x = nil

                            return
                        end
                    end
                end

                if typeof(e.Tooltip) == 'string' then
                    ac:AddToolTip(e.Tooltip, u)

                    if k.Scrambled then
                        v = {
                            hovered = false,
                            progress = 0,
                            speed = 0.02,
                        }

                        u.MouseEnter:Connect((function(ag)
                            return function()
                                ag.hovered = true
                            end
                        end)(v))
                        u.MouseLeave:Connect((function(ag)
                            return function()
                                ag.hovered = false
                            end
                        end)(v))

                        x = nil
                        x = a.RenderStepped:Connect(o.createCallback32(c, e, t, v))
                    end

                    n = g.createCallback9(u, b, q, p, e, aa, j, c, s, ac, r, af, t, k)
                elseif not k.Scrambled then
                    n = g.createCallback9(u, b, q, p, e, aa, j, c, s, ac, r, af, t, k)
                else
                    v = {
                        hovered = false,
                        progress = 0,
                        speed = 0.02,
                    }

                    u.MouseEnter:Connect((function(ag)
                        return function()
                            ag.hovered = true
                        end
                    end)(v))
                    u.MouseLeave:Connect((function(ag)
                        return function()
                            ag.hovered = false
                        end
                    end)(v))

                    x = nil
                    x = a.RenderStepped:Connect(o.createCallback32(c, e, t, v))
                    n = g.createCallback9(u, b, q, p, e, aa, j, c, s, ac, r, af, t, k)

                    n()

                    return k
                end
            else
                local ag = {}

                k.Callback = noop
                k.Addons = {}
                k.ChangedFuncs = {}
                k.SettingValue = false
                k.Risky = e.Risky
                k.Scrambled = e.Scrambled
                k.Idx = c

                local ah = b.Container
                local ai = ac:Create(frameClass, {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, -25, 0, 13),
                    Visible = k.Visible,
                    ZIndex = 5,
                    Parent = ah,
                })
                local aj = ac:Create(frameClass, {
                    BackgroundColor3 = Color3.new(0, 0, 0),
                    BorderColor3 = Color3.new(0, 0, 0),
                    Size = UDim2.new(0, 13, 0, 13),
                    Visible = k.Visible,
                    ZIndex = 5,
                    Parent = ai,
                })

                ac:AddToRegistry(aj, {
                    BorderColor3 = 'Black',
                })

                local ak = ac:Create(frameClass, {
                    BackgroundColor3 = ac.MainColor,
                    BorderColor3 = ac.OutlineColor,
                    BorderMode = Enum.BorderMode.Inset,
                    Size = UDim2.new(1, 0, 1, 0),
                    ZIndex = 6,
                    Parent = aj,
                })

                ac:AddToRegistry(ak, {
                    BackgroundColor3 = 'MainColor',
                    BorderColor3 = outlineColorProperty,
                })

                local al = ac:CreateLabel{
                    Size = UDim2.new(1, 0, 1, 0),
                    Position = UDim2.new(0, 19, 0, 0),
                    TextSize = 14,
                    Text = e.Text,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 6,
                    Parent = ai,
                }

                ac:Create('UIListLayout', {
                    Padding = UDim.new(0, 4),
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Right,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = al,
                })

                local am = ac:Create(frameClass, {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 170, 1, 0),
                    ZIndex = 8,
                    Parent = aj,
                })

                ac:OnHighlight(am, aj, {BorderColor3 = outlineColorProperty}, {
                    BorderColor3 = 'Black',
                })

                local an, ao

                function ag.createCallback33(ap, o, p, q)
                    return function()
                        local r, s, t, u, v, x, z, A

                        if rivals.flag4 then
                            if aa[ap] then
                                if not q.hovered then
                                    q.progress = math.max(q.progress - q.speed, 0)
                                else
                                    q.progress = math.min(q.progress + q.speed, 1)
                                end

                                local C, D = {}, #o.Text
                                local E, F, G, H, I = math.floor(q.progress * D), 1, D + 0, 0

                                while true do
                                    H += 1

                                    if H <= G then
                                        local L = H
                                        local M = o.Text:sub(L, L)

                                        if not (L <= E) then
                                            local P, R, U, V, W, X = {}

                                            function P.run102()
                                                while true do
                                                    R = string.char
                                                    U = math.random
                                                    V = table.pack(U(33, 126))
                                                    r = (if V.n >= 4 then V[4]else r)
                                                    s = (if V.n >= 5 then V[5]else s)
                                                    t = (if V.n >= 6 then V[6]else t)
                                                    u = (if V.n >= 7 then V[7]else u)
                                                    v = (if V.n >= 8 then V[8]else v)
                                                    x = (if V.n >= 9 then V[9]else x)
                                                    z = (if V.n >= 10 then V[10]else z)
                                                    A = (if V.n >= 11 then V[11]else A)
                                                    C[L] = R(table.unpack(V, 1, V.n))
                                                    W = nil

                                                    while true do
                                                        H += F

                                                        if H <= G then
                                                            L = H
                                                            X = o.Text:sub(L, L)

                                                            if L <= E then
                                                                r = nil
                                                                s = nil
                                                                t = nil
                                                                u = nil
                                                                v = nil
                                                                x = nil
                                                                z = nil
                                                                A = nil
                                                                C[L] = X
                                                            elseif X == ' ' then
                                                                C[L] = ' '
                                                            else
                                                                W = 1

                                                                break
                                                            end
                                                        else
                                                            break
                                                        end
                                                    end

                                                    if W == 1 then
                                                        continue
                                                    end

                                                    break
                                                end
                                            end

                                            if M == ' ' then
                                                local Y

                                                while true do
                                                    C[L] = ' '

                                                    local Z

                                                    while true do
                                                        H += 1

                                                        if H <= G then
                                                            L = H
                                                            I = o.Text:sub(L, L)

                                                            if L <= E then
                                                                C[L] = I
                                                            else
                                                                Z = 1

                                                                break
                                                            end
                                                        else
                                                            break
                                                        end
                                                    end

                                                    if Z == 1 then
                                                        if I == ' ' then
                                                            continue
                                                        else
                                                            Y = 1

                                                            break
                                                        end
                                                    end

                                                    break
                                                end

                                                if Y == 1 then
                                                    P.run102()
                                                end
                                            else
                                                P.run102()
                                            end

                                            p.Text = table.concat(C)

                                            return
                                        end

                                        C[L] = M
                                    else
                                        break
                                    end
                                end

                                p.Text = table.concat(C)

                                return
                            end

                            ao:Disconnect()

                            ao = nil

                            return
                        end
                    end
                end

                if typeof(e.Tooltip) == 'string' then
                    ac:AddToolTip(e.Tooltip, am)

                    if k.Scrambled then
                        an = {
                            hovered = false,
                            progress = 0,
                            speed = 0.02,
                        }

                        am.MouseEnter:Connect((function(ap)
                            return function()
                                ap.hovered = true
                            end
                        end)(an))
                        am.MouseLeave:Connect((function(ap)
                            return function()
                                ap.hovered = false
                            end
                        end)(an))

                        ao = nil
                        ao = a.RenderStepped:Connect(ag.createCallback33(c, e, al, an))
                    end

                    n = g.createCallback9(am, b, ai, ah, e, aa, j, c, ak, ac, aj, af, al, k)
                elseif not k.Scrambled then
                    n = g.createCallback9(am, b, ai, ah, e, aa, j, c, ak, ac, aj, af, al, k)
                else
                    an = {
                        hovered = false,
                        progress = 0,
                        speed = 0.02,
                    }

                    am.MouseEnter:Connect((function(ap)
                        return function()
                            ap.hovered = true
                        end
                    end)(an))
                    am.MouseLeave:Connect((function(ap)
                        return function()
                            ap.hovered = false
                        end
                    end)(an))

                    ao = nil
                    ao = a.RenderStepped:Connect(ag.createCallback33(c, e, al, an))
                    n = g.createCallback9(am, b, ai, ah, e, aa, j, c, ak, ac, aj, af, al, k)

                    n()

                    return k
                end
            end

            n()

            return k
        end
    end,
    createDropdown = function(a, aa, ac, af, ag)
        return function(ah, ai, aj)
            local ak = {}

            if aj.SpecialType == 'Player' then
                aj.Values = rivals.fn16()
                aj.AllowNull = true
            elseif aj.SpecialType == 'Team' then
                aj.Values = rivals.fn17()
                aj.AllowNull = true
            end

            assert(aj.Values, 'AddDropdown: Missing dropdown value list.')

            local al, am, an = assert, aj.AllowNull, {}

            if am then
                al(am, 'AddDropdown: Missing default value. Pass `AllowNull` as true if this was intentional.')

                if not aj.Text then
                    aj.Compact = true
                end

                an.tbl104 = {}
                an.tbl105 = {
                    Illegal = aj.Illegal,
                }
                an.v831 = nil
                an.v832 = nil
                an.v833 = nil
                an.v834 = nil
                an.v835 = nil
                an.v836 = nil
                an.v837 = nil
                an.v838 = nil
            else
                an.v831 = nil
                an.v832 = nil
                an.v833 = nil
                an.v834 = nil
                an.v835 = nil
                an.v836 = nil
                an.v837 = nil
                an.v838 = nil

                al(aj.Default, 'AddDropdown: Missing default value. Pass `AllowNull` as true if this was intentional.')

                if not aj.Text then
                    aj.Compact = true
                end

                an.tbl104 = {}
                an.tbl105 = {
                    Illegal = aj.Illegal,
                }
            end

            an.tbl105.Values = aj.Values
            an.tbl105.Value = aj.Multi and {}
            an.tbl105.Multi = aj.Multi
            an.tbl105.Type = 'Dropdown'
            an.tbl105.SpecialType = aj.SpecialType

            local ao = aj.Callback

            if ao then
                an.tbl105.Callback = ao
            else
                an.tbl105.Callback = noop
            end

            an.tbl105.Idx = ai

            local ap, b = ah.Container, 0

            if not aj.Compact then
                local c = ag:CreateLabel{
                    Size = UDim2.new(1, 0, 0, 10),
                    TextSize = 14,
                    Text = aj.Text,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Bottom,
                    ZIndex = 5,
                    ClipsDescendants = false,
                    Parent = ap,
                }

                table.insert(an.tbl104, c)

                local e, g = table.insert, ah.AddBlank
                local j = table.pack(g(ah, 3))

                an.v831 = if j.n + 12 - 1 >= 37 then j[26]else an.v831
                an.v832 = if j.n + 12 - 1 >= 38 then j[27]else an.v832
                an.v833 = if j.n + 12 - 1 >= 39 then j[28]else an.v833
                an.v834 = if j.n + 12 - 1 >= 40 then j[29]else an.v834
                an.v835 = if j.n + 12 - 1 >= 41 then j[30]else an.v835
                an.v836 = if j.n + 12 - 1 >= 42 then j[31]else an.v836
                an.v837 = if j.n + 12 - 1 >= 43 then j[32]else an.v837
                an.v838 = if j.n + 12 - 1 >= 44 then j[33]else an.v838

                e(an.tbl104, table.unpack(j, 1, j.n))
            end

            local c, e, g = next, ap:GetChildren()
            local j = (function(j, ...)
                return createPairIterator(coroutine.wrap, j, ...)
            end)(coroutine.yield, c, e, g)
            local k, m, n = j()

            ak.createCallback8 = function(o, p, q, r, s, t, u, v, x, z, A, C, D, E)
                return function()
                    local function w()
                        r.Position = UDim2.fromOffset(A.AbsolutePosition.X, A.AbsolutePosition.Y + A.Size.Y.Offset + 1)
                    end
                    local function _(F)
                        local G = F or math.clamp(#q.Values * 20, 0, o * 20) + 1

                        r.Size = UDim2.fromOffset(A.AbsoluteSize.X + 0.5, G)
                    end

                    w()
                    _()
                    A:GetPropertyChangedSignal'AbsolutePosition':Connect(w)

                    local F = E:Create(frameClass, {
                        BackgroundColor3 = E.MainColor,
                        BorderColor3 = E.OutlineColor,
                        BorderMode = Enum.BorderMode.Inset,
                        BorderSizePixel = 0,
                        Size = UDim2.new(1, 0, 1, 0),
                        ZIndex = 21,
                        Parent = r,
                    })

                    E:AddToRegistry(F, {
                        BackgroundColor3 = 'MainColor',
                        BorderColor3 = outlineColorProperty,
                    })

                    local G = E:Create('ScrollingFrame', {
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        CanvasSize = UDim2.new(0, 0, 0, 0),
                        Size = UDim2.new(1, 0, 1, 0),
                        ZIndex = 21,
                        Parent = F,
                        TopImage = 'rbxasset://textures/ui/Scroll/scroll-middle.png',
                        BottomImage = 'rbxasset://textures/ui/Scroll/scroll-middle.png',
                        ScrollingDirection = Enum.ScrollingDirection.Y,
                        ScrollBarThickness = E.IsMobile and 15 or 3,
                        ScrollBarImageColor3 = E.AccentColor,
                    })

                    E:AddToRegistry(G, {
                        ScrollBarImageColor3 = 'AccentColor',
                    })
                    E:Create('UIListLayout', {
                        Padding = UDim.new(0, 0),
                        FillDirection = Enum.FillDirection.Vertical,
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        Parent = G,
                    })

                    function q.Display(H)
                        local I, L = q.Values, ''

                        if C.Multi then
                            for M, P in next, I do
                                if q.Value[P] then
                                    L = L .. P .. ', '
                                end
                            end

                            L = L:sub(1, #L - 2)
                        else
                            L = q.Value or ''
                        end

                        x.Text = (L == '' and '...' or L)
                    end
                    function q.GetActiveValues(H)
                        if not C.Multi then
                            return q.Value and 1 or 0
                        end

                        local I = {}

                        for L, M in next, q.Value do
                            table.insert(I, L)
                        end

                        return I
                    end

                    local H = {}

                    function q.BuildDropdownList(I)
                        local L = q.Values

                        table.clear(H)

                        for M, P in next, G:GetChildren()do
                            if not P:IsA'UIListLayout' then
                                P:Destroy()
                            end
                        end

                        local M = 0

                        for P, R in next, L do
                            local U = {}

                            M = M + 1

                            local V = E:Create('ImageButton', {
                                BackgroundColor3 = E.MainColor,
                                BorderColor3 = E.OutlineColor,
                                BorderMode = Enum.BorderMode.Middle,
                                Size = UDim2.new(1, -1, 0, 20),
                                ZIndex = 23,
                                Active = true,
                                Parent = G,
                                Image = '',
                                Active = false,
                                AutoButtonColor = false,
                            })

                            E:AddToRegistry(V, {
                                BackgroundColor3 = 'MainColor',
                                BorderColor3 = outlineColorProperty,
                            })

                            local W = E:CreateLabel{
                                Active = false,
                                Size = UDim2.new(1, -6, 1, 0),
                                Position = UDim2.new(0, 6, 0, 0),
                                TextSize = 14,
                                Text = R,
                                TextXAlignment = Enum.TextXAlignment.Left,
                                ZIndex = 25,
                                Parent = V,
                            }

                            E:OnHighlight(V, V, {
                                BorderColor3 = outlineColorProperty,
                                ZIndex = 24,
                            }, {
                                BorderColor3 = outlineColorProperty,
                                ZIndex = 23,
                            })

                            local X

                            if C.Multi then
                                X = q.Value[R]
                            else
                                X = q.Value == R
                            end

                            function U.UpdateButton(Y)
                                if C.Multi then
                                    X = q.Value[R]
                                else
                                    X = q.Value == R
                                end

                                W.TextColor3 = X and E.AccentColor or E.FontColor
                                E.RegistryMap[W].Properties.TextColor3 = X and 'AccentColor' or 'FontColor'
                            end

                            W.InputBegan:Connect(function(Y)
                                if Y.UserInputType == Enum.UserInputType.MouseButton1 or Y.UserInputType == Enum.UserInputType.Touch then
                                    local Z = not X

                                    if not (q:GetActiveValues() == 1 and not Z and not C.AllowNull) then
                                        if C.Multi then
                                            X = Z

                                            if X then
                                                q.Value[R] = true
                                            else
                                                q.Value[R] = nil
                                            end
                                        else
                                            X = Z

                                            if X then
                                                q.Value = R
                                            else
                                                q.Value = nil
                                            end

                                            for aq, ar in next, H do
                                                ar:UpdateButton()
                                            end
                                        end

                                        U:UpdateButton()
                                        q:Display()
                                        E:UpdateDependencyBoxes()
                                        E:SafeCallback(q.Callback, q.Value)
                                        E:SafeCallback(q.Changed, q.Value)
                                        E:AttemptSave()
                                    end
                                end
                            end)
                            U:UpdateButton()

                            H[V] = U
                        end

                        q:Display()

                        G.CanvasSize = UDim2.fromOffset(0, (M * 20) + 1)
                        G.Visible = false
                        G.Visible = true

                        local aq = math.clamp(M * 20, 0, o * 20) + 1

                        _(aq)
                    end
                    function q.SetValues(aq, ar)
                        if ar then
                            q.Values = ar
                        end

                        q:BuildDropdownList()
                    end
                    function q.OpenDropdown(aq)
                        if E.IsMobile then
                            E.CanDrag = false
                        end

                        r.Visible = true
                        E.OpenedFrames[r] = true
                        v.Rotation = 90

                        _()
                    end
                    function q.CloseDropdown(aq)
                        if E.IsMobile then
                            E.CanDrag = true
                        end

                        r.Visible = false
                        E.OpenedFrames[r] = nil
                        v.Rotation = 0
                    end
                    function q.OnChanged(aq, ar)
                        q.Changed = ar

                        ar(q.Value)
                    end
                    function q.SetValue(aq, ar)
                        if q.Multi then
                            local I = {}

                            for M, P in next, ar do
                                if q.Illegal or table.find(q.Values, M) then
                                    I[M] = true
                                end
                            end

                            q.Value = I
                        else
                            if not ar then
                                q.Value = nil
                            elseif q.Illegal or table.find(q.Values, ar) then
                                q.Value = ar
                            end
                        end

                        for I, M in next, H do
                            M:UpdateButton()
                        end

                        q:Display()
                        E:SafeCallback(q.Callback, q.Value)
                        E:SafeCallback(q.Changed, q.Value)
                    end
                    function q.Remove(aq)
                        for ar, I in t do
                            I:Destroy()
                        end

                        p[z] = nil

                        A:Destroy()
                        table.clear(q)
                    end

                    A.InputBegan:Connect(function(aq)
                        if E.IsDragging then
                            return
                        end
                        if (aq.UserInputType == Enum.UserInputType.MouseButton1 and not E:MouseIsOverOpenedFrame()) or aq.UserInputType == Enum.UserInputType.Touch then
                            if r.Visible then
                                q:CloseDropdown()
                            else
                                q:OpenDropdown()
                            end
                        end
                    end)
                    u.InputBegan:Connect(function(aq)
                        if E.IsDragging then
                            return
                        end
                        if aq.UserInputType == Enum.UserInputType.MouseButton1 or aq.UserInputType == Enum.UserInputType.Touch then
                            local ar, I = r.AbsolutePosition, r.AbsoluteSize

                            if s.X < ar.X or s.X > ar.X + I.X or s.Y < (ar.Y - 20 - 1) or s.Y > ar.Y + I.Y then
                                q:CloseDropdown()
                            end
                        end
                    end)

                    if E.FlagCopying then
                        local aq = E:AddContextMenu(A)

                        aq:AddOption('Copy Flag', function()
                            pcall(setclipboard, q.Idx)
                            task.wait()
                            E:Notify('Copied flag to clipboard!', 2)
                            aq:Hide()
                        end)
                    end

                    q:BuildDropdownList()
                    q:Display()

                    local aq = {}

                    if typeof(C.Default) == 'string' then
                        local ar = table.find(q.Values, C.Default)

                        if ar then
                            table.insert(aq, ar)
                        end
                    elseif typeof(C.Default) == 'table' then
                        for ar, I in next, C.Default do
                            local M = table.find(q.Values, I)

                            if M then
                                table.insert(aq, M)
                            end
                        end
                    elseif typeof(C.Default) == 'number' and q.Values[C.Default] ~= nil then
                        table.insert(aq, C.Default)
                    end
                    if next(aq) then
                        for ar = 1, #aq do
                            local I = aq[ar]

                            if C.Multi then
                                q.Value[q.Values[I] ] = true
                            else
                                q.Value = q.Values[I]
                            end
                            if not C.Multi then
                                break
                            end
                        end

                        for ar, I in next, H do
                            I:UpdateButton()
                        end

                        q:Display()
                    end

                    table.insert(t, D:AddBlank(C.BlankSize or 5))
                    D:Resize()

                    p[z] = q
                end
            end

            if k then
                local aq, ar = n

                while aq:IsA'UIListLayout' do
                    local o, p, q = j()

                    if o then
                        aq = q
                    else
                        ar = 1

                        break
                    end
                end

                if ar == 1 then
                    an.tween7 = ag:Create(frameClass, {
                        BackgroundColor3 = Color3.new(0, 0, 0),
                        BorderColor3 = Color3.new(0, 0, 0),
                        Size = UDim2.new(1, -4, 0, 20),
                        ZIndex = 5,
                        Parent = ap,
                    })

                    ag:AddToRegistry(an.tween7, {
                        BorderColor3 = 'Black',
                    })

                    an.tween8 = ag:Create(frameClass, {
                        BackgroundColor3 = ag.MainColor,
                        BorderColor3 = ag.OutlineColor,
                        BorderMode = Enum.BorderMode.Inset,
                        Size = UDim2.new(1, 0, 1, 0),
                        ZIndex = 6,
                        Parent = an.tween7,
                    })

                    ag:AddToRegistry(an.tween8, {
                        BackgroundColor3 = 'MainColor',
                        BorderColor3 = outlineColorProperty,
                    })

                    an.v856 = ag
                    an.create2 = ag.Create
                    an.tbl106 = {}
                    an.colorSequence4 = ColorSequence.new
                    an.tbl107 = {}
                    an.new14 = ColorSequenceKeypoint.new
                    an.color7 = Color3.new
                    an.v857 = table.pack(an.color7(1, 1, 1))
                    an.v879 = an.new14(0, table.unpack(an.v857, 1, an.v857.n))
                    an.new15 = ColorSequenceKeypoint.new
                    an.color8 = Color3.fromRGB
                    an.v880 = table.pack(an.color8(212, 212, 212))
                    an.v906 = table.pack(an.new15(1, table.unpack(an.v880, 1, an.v880.n)))

                    do
                        local o = table.pack(an.v879, table.unpack(an.v906, 1, an.v906.n))

                        table.move(o, 1, o.n, 1, an.tbl107)
                    end

                    an.tbl106.Color = an.colorSequence4(an.tbl107)
                    an.tbl106.Rotation = 90
                    an.tbl106.Parent = an.tween8

                    an.create2(an.v856, 'UIGradient', an.tbl106)

                    an.v907 = ag:CreateLabel{
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.new(1, -16, 0.5, 0),
                        Size = UDim2.new(0, 12, 0, 12),
                        BackgroundTransparency = 1,
                        TextXAlignment = Enum.TextXAlignment.Center,
                        ZIndex = 7,
                        TextSize = 13,
                        Text = '>',
                        Parent = an.tween8,
                    }
                    an.v908 = ag:CreateLabel{
                        Position = UDim2.new(0, 5, 0, -1),
                        Size = UDim2.new(1, -5, 1, 0),
                        TextSize = 14,
                        Text = '...',
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextWrapped = true,
                        ZIndex = 7,
                        Parent = an.tween8,
                    }

                    ag:OnHighlight(an.tween7, an.tween7, {BorderColor3 = outlineColorProperty}, {
                        BorderColor3 = 'Black',
                    })

                    if typeof(aj.Tooltip) == 'string' then
                        ag:AddToolTip(aj.Tooltip, an.tween7)
                    end

                    an.n36 = 8

                    local o, p, q = ag.Create, {}, Color3

                    p.BackgroundColor3 = q.new(0, 0, 0)
                    p.BorderColor3 = Color3.new(0, 0, 0)
                    p.ZIndex = 20
                    p.Visible = false
                    p.Parent = af
                    an.tween9 = o(ag, frameClass, p)
                    an.v909 = ak.createCallback8(an.n36, a, an.tbl105, an.tween9, ac, an.tbl104, aa, an.v907, an.v908, ai, an.tween7, aj, ah, ag)
                else
                    while true do
                        b += aq.Size.Y.Offset

                        local o

                        while true do
                            local p, q, r = j()

                            if p then
                                aq = r

                                if not aq:IsA'UIListLayout' then
                                    o = 1

                                    break
                                end
                            else
                                break
                            end
                        end

                        if o == 1 then
                            continue
                        end

                        break
                    end

                    local o

                    o = ag:Create(frameClass, {
                        BackgroundColor3 = Color3.new(0, 0, 0),
                        BorderColor3 = Color3.new(0, 0, 0),
                        Size = UDim2.new(1, -4, 0, 20),
                        ZIndex = 5,
                        Parent = ap,
                    })

                    ag:AddToRegistry(o, {
                        BorderColor3 = 'Black',
                    })

                    local p

                    p = ag:Create(frameClass, {
                        BackgroundColor3 = ag.MainColor,
                        BorderColor3 = ag.OutlineColor,
                        BorderMode = Enum.BorderMode.Inset,
                        Size = UDim2.new(1, 0, 1, 0),
                        ZIndex = 6,
                        Parent = o,
                    })

                    ag:AddToRegistry(p, {
                        BackgroundColor3 = 'MainColor',
                        BorderColor3 = outlineColorProperty,
                    })
                    ag:Create('UIGradient', {
                        Color = ColorSequence.new{
                            ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
                            ColorSequenceKeypoint.new(1, Color3.fromRGB(212, 212, 212)),
                        },
                        Rotation = 90,
                        Parent = p,
                    })

                    do
                        local q, r = ag:CreateLabel{
                            AnchorPoint = Vector2.new(0, 0.5),
                            Position = UDim2.new(1, -16, 0.5, 0),
                            Size = UDim2.new(0, 12, 0, 12),
                            BackgroundTransparency = 1,
                            TextXAlignment = Enum.TextXAlignment.Center,
                            ZIndex = 7,
                            TextSize = 13,
                            Text = '>',
                            Parent = p,
                        }, ag:CreateLabel{
                            Position = UDim2.new(0, 5, 0, -1),
                            Size = UDim2.new(1, -5, 1, 0),
                            TextSize = 14,
                            Text = '...',
                            TextXAlignment = Enum.TextXAlignment.Left,
                            TextWrapped = true,
                            ZIndex = 7,
                            Parent = p,
                        }

                        ag:OnHighlight(o, o, {BorderColor3 = outlineColorProperty}, {
                            BorderColor3 = 'Black',
                        })

                        if typeof(aj.Tooltip) == 'string' then
                            ag:AddToolTip(aj.Tooltip, o)
                        end

                        local s = ag:Create(frameClass, {
                            BackgroundColor3 = Color3.new(0, 0, 0),
                            BorderColor3 = Color3.new(0, 0, 0),
                            ZIndex = 20,
                            Visible = false,
                            Parent = af,
                        })

                        an.v909 = ak.createCallback8(8, a, an.tbl105, s, ac, an.tbl104, aa, q, r, ai, o, aj, ah, ag)
                    end
                end
            else
                an.tween7 = ag:Create(frameClass, {
                    BackgroundColor3 = Color3.new(0, 0, 0),
                    BorderColor3 = Color3.new(0, 0, 0),
                    Size = UDim2.new(1, -4, 0, 20),
                    ZIndex = 5,
                    Parent = ap,
                })

                ag:AddToRegistry(an.tween7, {
                    BorderColor3 = 'Black',
                })

                an.tween8 = ag:Create(frameClass, {
                    BackgroundColor3 = ag.MainColor,
                    BorderColor3 = ag.OutlineColor,
                    BorderMode = Enum.BorderMode.Inset,
                    Size = UDim2.new(1, 0, 1, 0),
                    ZIndex = 6,
                    Parent = an.tween7,
                })

                ag:AddToRegistry(an.tween8, {
                    BackgroundColor3 = 'MainColor',
                    BorderColor3 = outlineColorProperty,
                })

                an.v856 = ag
                an.create2 = ag.Create
                an.tbl106 = {}
                an.colorSequence4 = ColorSequence.new
                an.tbl107 = {}
                an.new14 = ColorSequenceKeypoint.new
                an.color7 = Color3.new
                an.v857 = table.pack(an.color7(1, 1, 1))
                an.v879 = an.new14(0, table.unpack(an.v857, 1, an.v857.n))
                an.new15 = ColorSequenceKeypoint.new
                an.color8 = Color3.fromRGB
                an.v880 = table.pack(an.color8(212, 212, 212))
                an.v906 = table.pack(an.new15(1, table.unpack(an.v880, 1, an.v880.n)))

                do
                    local aq = table.pack(an.v879, table.unpack(an.v906, 1, an.v906.n))

                    table.move(aq, 1, aq.n, 1, an.tbl107)
                end

                an.tbl106.Color = an.colorSequence4(an.tbl107)
                an.tbl106.Rotation = 90
                an.tbl106.Parent = an.tween8

                an.create2(an.v856, 'UIGradient', an.tbl106)

                an.v907 = ag:CreateLabel{
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(1, -16, 0.5, 0),
                    Size = UDim2.new(0, 12, 0, 12),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    ZIndex = 7,
                    TextSize = 13,
                    Text = '>',
                    Parent = an.tween8,
                }
                an.v908 = ag:CreateLabel{
                    Position = UDim2.new(0, 5, 0, -1),
                    Size = UDim2.new(1, -5, 1, 0),
                    TextSize = 14,
                    Text = '...',
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextWrapped = true,
                    ZIndex = 7,
                    Parent = an.tween8,
                }

                ag:OnHighlight(an.tween7, an.tween7, {BorderColor3 = outlineColorProperty}, {
                    BorderColor3 = 'Black',
                })

                if typeof(aj.Tooltip) == 'string' then
                    ag:AddToolTip(aj.Tooltip, an.tween7)
                end

                an.n36 = 8
                an.tween9 = ag:Create(frameClass, {
                    BackgroundColor3 = Color3.new(0, 0, 0),
                    BorderColor3 = Color3.new(0, 0, 0),
                    ZIndex = 20,
                    Visible = false,
                    Parent = af,
                })
                an.v909 = ak.createCallback8(an.n36, a, an.tbl105, an.tween9, ac, an.tbl104, aa, an.v907, an.v908, ai, an.tween7, aj, ah, ag)
            end

            an.v909()

            return an.tbl105
        end
    end,
    createWindow = function(a, aa, ac, af, ag, ah, ai, aj, ak, al)
        return function(...)
            local am, an, ao = {}, {}, {}

            if not (select('#', ...) < 2) then
                ao.v = (select(30, ...))
                ao.v830 = (select(31, ...))
                ao.v831 = (select(32, ...))
                ao.v832 = (select(33, ...))
                ao.v833 = (select(34, ...))

                local ap, aq = table.pack(...), table.pack()

                table.move(ap, 2, select('#', ...), 1, aq)
                table.move(aq, 1, select('#', ...) - 1, 1, an)
            end

            local ap, aq = {
                AnchorPoint = Vector2.zero,
            }, typeof

            function am.createCallback234(ar)
                return function()
                    ak.CantDragForced = not ak.CantDragForced
                    ar.Text = ak.CantDragForced and 'Unlock UI' or 'Lock UI'
                end
            end

            am.createCallback25 = function(ar, b, c, e)
                return function(g, j)
                    local k, m, n = {
                        Groupboxes = {},
                        Tabboxes = {},
                    }, ak:Create(frameClass, {
                        BackgroundColor3 = ak.BackgroundColor,
                        BorderSizePixel = 2,
                        BorderColor3 = ak.OutlineColor,
                        Size = UDim2.new(0, ak:GetTextBounds(j, ak.Font, 16) + 8 + 4, 0.75, 0),
                        ZIndex = 1,
                        Parent = b,
                    }), ak.Create
                    local o = n(ak, frameClass, {
                        BackgroundColor3 = ak.AccentColor,
                        BorderSizePixel = 0,
                        Position = UDim2.new(0, 0, 0, 0),
                        Size = UDim2.new(1, 0, 0, 1),
                        ZIndex = 104,
                        Visible = j == 'Combat' or false,
                        Parent = m,
                    })

                    ak:AddToRegistry(o, {
                        BackgroundColor3 = 'AccentColor',
                    })

                    local p = ak:Create(frameClass, {
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, 0, 1, 0),
                        ZIndex = 2,
                        Parent = m,
                    })
                    local q = ak:Create('UIStroke', {
                        Color = Color3.fromRGB(0, 0, 0),
                        Thickness = 1,
                        LineJoinMode = Enum.LineJoinMode.Miter,
                        Parent = p,
                    })

                    ak:AddToRegistry(m, {
                        BackgroundColor3 = 'BackgroundColor',
                        BorderColor3 = outlineColorProperty,
                    })

                    local r, s = ak:CreateLabel{
                        Position = UDim2.new(0, 0, 0, 0),
                        Size = UDim2.new(1, 0, 1, -1),
                        Text = j,
                        TextColor3 = ak:GetDarkerColor(ak.FontColor),
                        ZIndex = 1,
                        Parent = m,
                    }, ak:Create(frameClass, {
                        Name = 'TabFrame',
                        BackgroundTransparency = 1,
                        Position = UDim2.new(0, 0, 0, 0),
                        Size = UDim2.new(1, 0, 1, 0),
                        Visible = false,
                        ZIndex = 2,
                        Parent = e,
                    })
                    local t = ak:Create(frameClass, {
                        BackgroundColor3 = ak.BackgroundColor,
                        BorderColor3 = Color3.fromRGB(248, 51, 51),
                        BorderMode = Enum.BorderMode.Inset,
                        Position = UDim2.new(0, 8, 0, 7),
                        Size = UDim2.new(1, -14, 0, 0),
                        ZIndex = 2,
                        Parent = s,
                        Visible = false,
                    })
                    local u = ak:Create(frameClass, {
                        BackgroundColor3 = Color3.fromRGB(117, 22, 17),
                        BorderColor3 = Color3.new(),
                        Size = UDim2.new(1, -2, 1, -2),
                        Position = UDim2.new(0, 1, 0, 1),
                        ZIndex = 4,
                        Parent = t,
                    })

                    ak:Create(frameClass, {
                        BackgroundColor3 = Color3.fromRGB(255, 75, 75),
                        BorderSizePixel = 0,
                        Size = UDim2.new(1, 0, 0, 2),
                        ZIndex = 5,
                        Parent = u,
                    })

                    local v = ak:Create('TextLabel', {
                        BackgroundTransparency = 1,
                        Font = ak.Font,
                        TextStrokeTransparency = 0,
                        Size = UDim2.new(1, 0, 0, 18),
                        Position = UDim2.new(0, 4, 0, 2),
                        TextSize = 14,
                        Text = 'Text',
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextColor3 = Color3.fromRGB(255, 55, 55),
                        ZIndex = 5,
                        Parent = u,
                    })

                    ak:ApplyTextStroke(v).Color = Color3.fromRGB(174, 3, 3)

                    local x = ak:CreateLabel{
                        Position = UDim2.new(0, 4, 0.35, 0),
                        Size = UDim2.new(1, -4, 0, 15),
                        TextSize = 14,
                        Text = 'Text',
                        TextWrapped = true,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextYAlignment = Enum.TextYAlignment.Top,
                        ZIndex = 5,
                        Parent = u,
                    }

                    ak:Create(frameClass, {
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, 0, 0, 5),
                        Visible = true,
                        ZIndex = 1,
                        Parent = u,
                    })

                    local z, A = ak:Create('ScrollingFrame', {
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        Position = UDim2.new(0, 7, 0, 7),
                        Size = UDim2.new(0.5, -10, 1, -14),
                        CanvasSize = UDim2.new(0, 0, 0, 0),
                        BottomImage = '',
                        TopImage = '',
                        ScrollBarThickness = 0,
                        ZIndex = 2,
                        Parent = s,
                    }), ak:Create('ScrollingFrame', {
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        Position = UDim2.new(0.5, 5, 0, 7),
                        Size = UDim2.new(0.5, -10, 1, -14),
                        CanvasSize = UDim2.new(0, 0, 0, 0),
                        BottomImage = '',
                        TopImage = '',
                        ScrollBarThickness = 0,
                        ZIndex = 2,
                        Parent = s,
                    })

                    ak:Create('UIListLayout', {
                        Padding = UDim.new(0, 8),
                        FillDirection = Enum.FillDirection.Vertical,
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        HorizontalAlignment = Enum.HorizontalAlignment.Center,
                        Parent = z,
                    })
                    ak:Create('UIListLayout', {
                        Padding = UDim.new(0, 8),
                        FillDirection = Enum.FillDirection.Vertical,
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        HorizontalAlignment = Enum.HorizontalAlignment.Center,
                        Parent = A,
                    })

                    k.AddGroupbox = function(C, D)
                        local E, G, H, I = {}, ak.Create, {
                            BackgroundColor3 = ak.BackgroundColor,
                            BorderColor3 = ak.OutlineColor,
                            BorderMode = Enum.BorderMode.Inset,
                            Size = UDim2.new(1, 0, 0, 509),
                            ZIndex = 2,
                        }, D.Side == 1 and z

                        H.Parent = I or A

                        local M = G(ak, frameClass, H)

                        ak:AddToRegistry(M, {
                            BackgroundColor3 = 'BackgroundColor',
                            BorderColor3 = outlineColorProperty,
                        })

                        local P = ak:Create(frameClass, {
                            BackgroundColor3 = ak.BackgroundColor,
                            BorderColor3 = Color3.new(0, 0, 0),
                            Size = UDim2.new(1, -2, 1, -2),
                            Position = UDim2.new(0, 1, 0, 1),
                            ZIndex = 4,
                            Parent = M,
                        })

                        ak:AddToRegistry(P, {
                            BackgroundColor3 = 'BackgroundColor',
                        })
                        ak:AddToRegistry(ak:Create(frameClass, {
                            BackgroundColor3 = ak.AccentColor,
                            BorderSizePixel = 0,
                            Size = UDim2.new(1, 0, 0, 2),
                            ZIndex = 5,
                            Parent = P,
                        }), {
                            BackgroundColor3 = 'AccentColor',
                        })
                        ak:CreateLabel{
                            Size = UDim2.new(1, 0, 0, 18),
                            Position = UDim2.new(0, 4, 0, 2),
                            TextSize = 14,
                            Text = D.Name,
                            TextXAlignment = Enum.TextXAlignment.Center,
                            ZIndex = 5,
                            Parent = P,
                        }

                        local R = ak:Create(frameClass, {
                            BackgroundTransparency = 1,
                            Position = UDim2.new(0, 4, 0, 20),
                            Size = UDim2.new(1, -4, 1, -20),
                            ZIndex = 1,
                            Parent = P,
                        })

                        ak:Create('UIListLayout', {
                            FillDirection = Enum.FillDirection.Vertical,
                            SortOrder = Enum.SortOrder.LayoutOrder,
                            Parent = R,
                        })

                        do
                            function E.Resize(U)
                                local V = 0

                                for W, X in next, E.Container:GetChildren()do
                                    if (not X:IsA'UIListLayout') and X.Visible then
                                        V = V + X.Size.Y.Offset
                                    end
                                end

                                M.Size = UDim2.new(1, 0, 0, 20 + V + 2 + 2)
                            end

                            local U = k.Groupboxes

                            function E.Remove(V)
                                table.clear(V)
                                M:Destroy()

                                U[D.Name] = nil
                            end

                            E.Container = R

                            setmetatable(E, al)
                            E:AddBlank(3)
                            E:Resize()

                            U[D.Name] = E
                        end

                        return E
                    end
                    k.AddTabbox = function(C, D)
                        local E, G = {Tabs = {}}, ak.Create
                        local H = G(ak, frameClass, {
                            BackgroundColor3 = ak.BackgroundColor,
                            BorderColor3 = ak.OutlineColor,
                            BorderMode = Enum.BorderMode.Inset,
                            Size = UDim2.new(1, 0, 0, 0),
                            ZIndex = 2,
                            Parent = D.Side == 1 and z or A,
                        })

                        ak:AddToRegistry(H, {
                            BackgroundColor3 = 'BackgroundColor',
                            BorderColor3 = outlineColorProperty,
                        })

                        local I = ak:Create(frameClass, {
                            BackgroundColor3 = ak.BackgroundColor,
                            BorderColor3 = Color3.new(0, 0, 0),
                            Size = UDim2.new(1, -2, 1, -2),
                            Position = UDim2.new(0, 1, 0, 1),
                            ZIndex = 4,
                            Parent = H,
                        })

                        ak:AddToRegistry(I, {
                            BackgroundColor3 = 'BackgroundColor',
                        })

                        local M = ak:Create(frameClass, {
                            BackgroundTransparency = 1,
                            Position = UDim2.new(0, 0, 0, 0),
                            Size = UDim2.new(1, 0, 0, 18),
                            ZIndex = 5,
                            Parent = I,
                        })

                        ak:Create('UIListLayout', {
                            FillDirection = Enum.FillDirection.Horizontal,
                            HorizontalAlignment = Enum.HorizontalAlignment.Left,
                            SortOrder = Enum.SortOrder.LayoutOrder,
                            Parent = M,
                        })

                        local P = k.Tabboxes

                        function E.Remove(R)
                            H:Destroy()
                            table.clear(E)

                            P[D.Name or ''] = nil
                        end
                        function E.AddTab(R, U, V)
                            local W, X = {}, ak:Create(frameClass, {
                                BackgroundColor3 = ak.MainColor,
                                BorderSizePixel = 1,
                                BorderColor3 = Color3.fromRGB(0, 0, 0),
                                Size = UDim2.new(0.5, 0, 1, 0),
                                ZIndex = 6,
                                Parent = M,
                            })
                            local Y = ak:Create(frameClass, {
                                BackgroundColor3 = ak.AccentColor,
                                BorderSizePixel = 0,
                                Position = UDim2.new(0, 0, 0, 0),
                                Size = UDim2.new(1, 0, 0, 1),
                                ZIndex = 8,
                                Visible = V or false,
                                Parent = X,
                            })

                            ak:AddToRegistry(Y, {
                                BackgroundColor3 = 'AccentColor',
                            })

                            local Z = V and UDim2.new(1, -1, 1, 0) or UDim2.new(1, 0, 1, 0)
                            local as = ak:Create(frameClass, {
                                BackgroundTransparency = 0,
                                BackgroundColor3 = ak.MainColor,
                                BorderSizePixel = 1,
                                BorderColor3 = ak.OutlineColor,
                                BorderMode = Enum.BorderMode.Inset,
                                Size = Z,
                                ZIndex = 7,
                                Parent = X,
                            })

                            ak:AddToRegistry(X, {
                                BackgroundColor3 = 'MainColor',
                            })
                            ak:AddToRegistry(as, {
                                BackgroundColor3 = 'MainColor',
                                BorderColor3 = outlineColorProperty,
                            })
                            ak:CreateLabel{
                                Size = UDim2.new(1, 0, 1, 0),
                                TextSize = 14,
                                Text = U,
                                TextXAlignment = Enum.TextXAlignment.Center,
                                ZIndex = 7,
                                Parent = X,
                            }

                            local at = ak:Create(frameClass, {
                                BackgroundColor3 = ak.BackgroundColor,
                                BorderSizePixel = 0,
                                Position = UDim2.new(0, 0, 1, 0),
                                Size = UDim2.new(1, 0, 0, 1),
                                Visible = false,
                                ZIndex = 9,
                                Parent = X,
                            })

                            ak:AddToRegistry(at, {
                                BackgroundColor3 = 'BackgroundColor',
                            })

                            local au = ak:Create(frameClass, {
                                BackgroundTransparency = 1,
                                Position = UDim2.new(0, 4, 0, 20),
                                Size = UDim2.new(1, -4, 1, -20),
                                ZIndex = 1,
                                Visible = false,
                                Parent = I,
                            })

                            ak:Create('UIListLayout', {
                                FillDirection = Enum.FillDirection.Vertical,
                                SortOrder = Enum.SortOrder.LayoutOrder,
                                Parent = au,
                            })

                            function W.Show(av)
                                for aw, ax in next, E.Tabs do
                                    ax:Hide()
                                end

                                au.Visible = true
                                at.Visible = true
                                as.Visible = false
                                Y.Visible = true
                                X.BackgroundColor3 = ak.BackgroundColor
                                ak.RegistryMap[X].Properties.BackgroundColor3 = 'BackgroundColor'

                                W:Resize()
                            end
                            function W.Hide(av)
                                au.Visible = false
                                at.Visible = false
                                as.Visible = true
                                Y.Visible = false
                                X.BackgroundColor3 = ak.MainColor
                                ak.RegistryMap[X].Properties.BackgroundColor3 = 'MainColor'
                            end
                            function W.Resize(av)
                                local aw = 0

                                for ax, ay in next, E.Tabs do
                                    aw = aw + 1
                                end
                                for ax, ay in next, M:GetChildren()do
                                    if not ay:IsA'UIListLayout' then
                                        ay.Size = UDim2.new(1 / aw, 0, 1, 0)
                                    end
                                end

                                if not au.Visible then
                                    return
                                end

                                local ax = 0

                                for ay, az in next, W.Container:GetChildren()do
                                    if (not az:IsA'UIListLayout') and az.Visible then
                                        ax = ax + az.Size.Y.Offset
                                    end
                                end

                                H.Size = UDim2.new(1, 0, 0, 20 + ax + 2 + 2)
                            end

                            X.InputBegan:Connect(function(av)
                                if (av.UserInputType == Enum.UserInputType.MouseButton1 and not ak:MouseIsOverOpenedFrame()) or av.UserInputType == Enum.UserInputType.Touch then
                                    W:Show()
                                    W:Resize()
                                end
                            end)

                            W.Container = au
                            E.Tabs[U] = W

                            setmetatable(W, al)
                            W:AddBlank(3)
                            W:Resize()

                            if #M:GetChildren() == 2 then
                                W:Show()
                            end

                            return W
                        end

                        k.Tabboxes[D.Name or ''] = E

                        return E
                    end

                    if ak.IsMobile then
                        local as = {
                            Left = tick(),
                            Right = tick(),
                        }

                        z:GetPropertyChangedSignal'CanvasPosition':Connect(function()
                            ak.CanDrag = false

                            local at = tick()

                            as.Left = at

                            task.wait(0.15)

                            if as.Left == at then
                                ak.CanDrag = true
                            end
                        end)
                        A:GetPropertyChangedSignal'CanvasPosition':Connect(function()
                            ak.CanDrag = false

                            local at = tick()

                            as.Right = at

                            task.wait(0.15)

                            if as.Right == at then
                                ak.CanDrag = true
                            end
                        end)
                    end

                    for as, at in next, {z, A}do
                        at:WaitForChild'UIListLayout':GetPropertyChangedSignal'AbsoluteContentSize':Connect(function()
                            at.CanvasSize = UDim2.fromOffset(0, at.UIListLayout.AbsoluteContentSize.Y)
                        end)
                    end

                    function k.Resize(as)
                        if t.Visible == true then
                            local at = 10

                            for au, av in next, u:GetChildren()do
                                if (not av:IsA'UIListLayout') and av.Visible then
                                    at = at + av.Size.Y.Offset
                                end
                            end

                            t.Size = UDim2.new(1, -10, 0, at)
                            at = at + 10
                            z.Position = UDim2.new(0, 7, 0, 7 + at)
                            z.Size = UDim2.new(0.5, -10, 1, -14 - at)
                            A.Position = UDim2.new(0.5, 5, 0, 7 + at)
                            A.Size = UDim2.new(0.5, -10, 1, -14 - at)
                        else
                            z.Position = UDim2.new(0, 7, 0, 7)
                            z.Size = UDim2.new(0.5, -10, 1, -14)
                            A.Position = UDim2.new(0.5, 5, 0, 7)
                            A.Size = UDim2.new(0.5, -10, 1, -14)
                        end
                    end
                    function k.UpdateWarningBox(as, at)
                        if typeof(at.Visible) == 'boolean' then
                            t.Visible = at.Visible

                            k:Resize()
                        end
                        if typeof(at.Title) == 'string' then
                            v.Text = at.Title
                        end
                        if typeof(at.Text) == 'string' then
                            x.Text = at.Text

                            local au = select(2, ak:GetTextBounds(at.Text, ak.Font, 14, Vector2.new(x.AbsoluteSize.X, math.huge)))

                            x.Size = UDim2.new(1, -4, 0, au)

                            k:Resize()
                        end
                    end
                    function k.ShowTab(as)
                        ak.ActiveTab = j

                        for at, au in next, ar.Tabs do
                            au:HideTab()
                        end

                        ak.RegistryMap[m].Properties.BackgroundColor3 = 'BackgroundColor'
                        m.BackgroundColor3 = ak.MainColor
                        s.Visible = true
                        q.Color = Color3.fromRGB(0, 0, 0)
                        r.TextColor3 = ak.FontColor
                        o.Visible = true

                        k:Resize()
                    end
                    function k.HideTab(as)
                        m.BackgroundColor3 = ak.BackgroundColor
                        ak.RegistryMap[m].Properties.BackgroundColor3 = 'MainColor'
                        q.Color = Color3.fromRGB(25, 25, 25)
                        r.TextColor3 = ak:GetDarkerColor(ak.FontColor)
                        o.Visible = false
                        s.Visible = false
                    end
                    function k.SetLayoutOrder(as, at)
                        m.LayoutOrder = at

                        c:ApplyLayout()
                    end
                    function k.GetSides(as)
                        return {
                            Left = z,
                            Right = A,
                        }
                    end
                    function k.AddLeftGroupbox(as, at)
                        return as:AddGroupbox{
                            Side = 1,
                            Name = at,
                        }
                    end
                    function k.AddRightGroupbox(as, at)
                        return as:AddGroupbox{
                            Side = 2,
                            Name = at,
                        }
                    end
                    function k.AddLeftTabbox(as, at)
                        return k:AddTabbox{
                            Name = at,
                            Side = 1,
                        }
                    end
                    function k.AddRightTabbox(as, at)
                        return k:AddTabbox{
                            Name = at,
                            Side = 2,
                        }
                    end
                    function k.Remove(as)
                        table.clear(k)
                        s:Destroy()
                        m:Destroy()

                        ar.Tabs[j] = nil
                    end

                    m.InputBegan:Connect(function(as)
                        if ak.IsDragging then
                            return
                        end
                        if as.UserInputType == Enum.UserInputType.MouseButton1 or as.UserInputType == Enum.UserInputType.Touch then
                            k:ShowTab()
                        end
                    end)
                    t:GetPropertyChangedSignal'Visible':Connect(function()
                        k:Resize()
                    end)

                    ak.TotalTabs = ak.TotalTabs + 1

                    if ak.TotalTabs == 1 then
                        k:ShowTab()
                    end

                    ar.Tabs[j] = k

                    return k
                end
            end
            am.createCallback72 = function(ar, as, at, au, av, ax, ay, az, b, c, e)
                return function()
                    local g = false

                    function e.Toggle(j)
                        g = not g
                        e.Toggled = g
                        rivals.flag4 = g

                        e:FireEvent('VisibilityChanged', rivals.flag4)

                        b.Modal = g

                        if g then
                            au.Visible = true

                            local k = game:GetService'GuiService'

                            task.spawn(function()
                                local m, n = az.MouseIconEnabled, Instance.new('ImageLabel', av)

                                n.Image = 'http://www.roblox.com/asset/?id=4292970642'
                                n.BackgroundTransparency = 1
                                n.ZIndex = 125

                                local o = Instance.new('ImageLabel', av)

                                o.Image = 'http://www.roblox.com/asset/?id=4292970642'
                                o.ImageColor3 = Color3.new()
                                o.BackgroundTransparency = 1
                                o.ZIndex = 124
                                n.Size, o.Size = UDim2.fromOffset(17, 17), UDim2.fromOffset(19, 19)
                                n.Rotation, o.Rotation = -45, -45

                                while g and av.Parent do
                                    az.MouseIconEnabled = false

                                    local p = az:GetMouseLocation()
                                    local q = UDim2.fromOffset(p.X, p.Y - k:GetGuiInset().Y - 1)

                                    n.ImageColor3 = e.AccentColor
                                    n.Position, o.Position = q, q - UDim2.fromOffset(1, 1)

                                    at:Wait()
                                end

                                az.MouseIconEnabled = m

                                n:Destroy()
                                o:Destroy()
                            end)
                        end

                        for k, m in ay do
                            task.spawn(function()
                                if m.Type == 'Dropdown' then
                                    m:CloseDropdown()
                                elseif m.Type == 'KeyPicker' then
                                    m:SetModePickerVisibility(false)
                                elseif m.Type == 'ColorPicker' then
                                    m:Hide()
                                end
                            end)
                        end

                        if g and e.BlockInput then
                            ar:BindAction('Freeze', function()
                                return Enum.ContextActionResult.Sink
                            end, false, table.unpack(Enum.PlayerActions:GetEnumItems()))
                        else
                            ar:UnbindAction'Freeze'
                        end

                        as.Enabled = g
                        c.Enabled = g
                        ax.Enabled = g
                        au.Visible = g
                    end

                    e:GiveSignal(az.InputBegan:Connect(function(j, k)
                        if typeof(e.ToggleKeybind) == 'table' and e.ToggleKeybind.Type == 'KeyPicker' then
                            if j.UserInputType == Enum.UserInputType.Keyboard and j.KeyCode.Name == e.ToggleKeybind.Value then
                                task.spawn(e.Toggle)
                            end
                        elseif j.KeyCode == Enum.KeyCode.RightControl or (j.KeyCode == Enum.KeyCode.Insert and not k) then
                            task.spawn(e.Toggle)
                        end
                    end))
                end
            end

            if select('#', ...) < 2 then
                if aq() == 'table' then
                    ap = select(2, ...)
                else
                    ap.Title = an[1]
                    ap.AutoShow = an[2] or false
                end

                rivals.flag4 = ap.AutoShow

                if typeof(ap.Title) ~= 'string' then
                    ap.Title = 'No title'
                end

                ap.TabPadding = 8

                if typeof(ap.ShowCustomCursor) == 'boolean' then
                    ak.ShowCustomCursor = ap.ShowCustomCursor
                else
                    ak.ShowCustomCursor = true
                end
                if typeof(ap.Position) ~= 'UDim2' then
                    ap.Position = UDim2.fromOffset(175, 50)
                end

                local ar, as, at, au, av, ax, ay, az, b, c, e, g, j, k, m, n, o, p, q, r, s, t, u, v, x, z, A, C, D = {}, {}

                function as.run27()
                    if ak.IsMobile then
                        s = ak:Create(frameClass, {
                            BorderColor3 = Color3.new(0, 0, 0),
                            Position = UDim2.new(0.008, 0, 0.018, 0),
                            Size = UDim2.new(0, 77, 0, 30),
                            ZIndex = 200,
                            Visible = true,
                            Parent = ag,
                        })
                        t = ak:Create(frameClass, {
                            BackgroundColor3 = ak.MainColor,
                            BorderColor3 = ak.AccentColor,
                            BorderMode = Enum.BorderMode.Inset,
                            Size = UDim2.new(1, 0, 1, 0),
                            ZIndex = 201,
                            Parent = s,
                        })

                        ak:AddToRegistry(t, {
                            BorderColor3 = 'AccentColor',
                        })

                        u = ak:Create(frameClass, {
                            BackgroundColor3 = Color3.new(1, 1, 1),
                            BorderSizePixel = 0,
                            Position = UDim2.new(0, 1, 0, 1),
                            Size = UDim2.new(1, -2, 1, -2),
                            ZIndex = 202,
                            Parent = t,
                        })

                        local E = ak:Create('UIGradient', {
                            Color = ColorSequence.new{
                                ColorSequenceKeypoint.new(0, ak:GetDarkerColor(ak.MainColor)),
                                ColorSequenceKeypoint.new(1, ak.MainColor),
                            },
                            Rotation = -90,
                            Parent = u,
                        })

                        ak:AddToRegistry(E, {
                            Color = CommonCallbacks.createMainColorGradientUpdater(ak),
                        })

                        v = ak:Create('TextButton', {
                            Position = UDim2.new(0, 5, 0, 0),
                            Size = UDim2.new(1, -4, 1, 0),
                            BackgroundTransparency = 1,
                            Font = ak.Font,
                            Text = 'Toggle UI',
                            TextColor3 = ak.FontColor,
                            TextSize = 14,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            TextStrokeTransparency = 0,
                            ZIndex = 203,
                            Parent = u,
                        })

                        ak:MakeDraggableUsingParent(v, s)
                        v.MouseButton1Down:Connect(function()
                            ak:Toggle()
                        end)

                        ao.tween8 = ak:Create(frameClass, {
                            BorderColor3 = Color3.new(0, 0, 0),
                            Position = UDim2.new(0.008, 0, 0.075, 0),
                            Size = UDim2.new(0, 77, 0, 30),
                            ZIndex = 200,
                            Visible = true,
                            Parent = ag,
                        })
                        x = ak:Create(frameClass, {
                            BackgroundColor3 = ak.MainColor,
                            BorderColor3 = ak.AccentColor,
                            BorderMode = Enum.BorderMode.Inset,
                            Size = UDim2.new(1, 0, 1, 0),
                            ZIndex = 201,
                            Parent = ao.tween8,
                        })

                        ak:AddToRegistry(x, {
                            BorderColor3 = 'AccentColor',
                        })

                        ao.tween9 = ak:Create(frameClass, {
                            BackgroundColor3 = Color3.new(1, 1, 1),
                            BorderSizePixel = 0,
                            Position = UDim2.new(0, 1, 0, 1),
                            Size = UDim2.new(1, -2, 1, -2),
                            ZIndex = 202,
                            Parent = x,
                        })

                        local G = ak:Create('UIGradient', {
                            Color = ColorSequence.new{
                                ColorSequenceKeypoint.new(0, ak:GetDarkerColor(ak.MainColor)),
                                ColorSequenceKeypoint.new(1, ak.MainColor),
                            },
                            Rotation = -90,
                            Parent = ao.tween9,
                        })

                        ak:AddToRegistry(G, {
                            Color = CommonCallbacks.createMainColorGradientUpdater(ak),
                        })

                        z = ak
                        A = ak.Create
                        C = {}
                        D = UDim2.new
                        C.Position = D(0, 5, 0, 0)
                        C.Size = UDim2.new(1, -4, 1, 0)
                        C.BackgroundTransparency = 1
                        C.Font = ak.Font
                        C.Text = 'Lock UI'
                        C.TextColor3 = ak.FontColor
                        C.TextSize = 14
                        C.TextXAlignment = Enum.TextXAlignment.Left
                        C.TextStrokeTransparency = 0
                        C.ZIndex = 203
                        C.Parent = ao.tween9
                        ao.tween10 = A(z, 'TextButton', C)

                        ak:MakeDraggableUsingParent(ao.tween10, ao.tween8)
                        ao.tween10.MouseButton1Down:Connect(am.createCallback234(ao.tween10))
                    end
                end
                function ar.run15()
                    ay = ak.IsMobile and UDim2.new(0, 550, 0.8, 0) or ap.Size
                    ap.Size = ay
                    ap.Position = UDim2.new(0.5, -ap.Size.X.Offset / 2, 0.5, -ap.Size.Y.Offset / 2)

                    if ak.IsMobile then
                        ap.Position = UDim2.new(0.5, -ap.Size.X.Offset / 2, 0, -ap.Size.Y.Offset / 2)
                    end

                    ao.window = {Tabs = {}}
                    ao.tween7 = ak:Create(frameClass, {
                        AnchorPoint = ap.AnchorPoint,
                        BackgroundColor3 = Color3.new(0, 0, 0),
                        BorderSizePixel = 0,
                        Position = ap.Position,
                        Size = ap.Size,
                        Visible = false,
                        ZIndex = 1,
                        Parent = ag,
                    })
                    rivals.v184 = ao.tween7

                    ak:MakeDraggableOutline(ao.tween7, 25, true)
                    ak:MakeResizable(ao.tween7, ak.MinSize)

                    az = ak:Create(frameClass, {
                        BackgroundColor3 = ak.MainColor,
                        BorderColor3 = ak.AccentColor,
                        BorderMode = Enum.BorderMode.Inset,
                        Position = UDim2.new(0, 1, 0, 0),
                        Size = UDim2.new(1, 0, 1, 0),
                        ZIndex = 1,
                        Parent = ao.tween7,
                    })

                    ak:AddToRegistry(az, {
                        BackgroundColor3 = 'MainColor',
                        BorderColor3 = outlineColorProperty,
                    })

                    at = ak
                    au = ak.CreateLabel
                    b = {
                        Position = UDim2.new(0, 0, 0, 0),
                        Size = UDim2.new(1, 0, 0, 25),
                    }
                    c = ap.Title or ''
                    b.Text = c
                    b.FontSize = 6
                    b.TextXAlignment = Enum.TextXAlignment.Center
                    b.ZIndex = 1
                    b.Parent = az
                    b.RichText = true
                    av = au(at, b)
                    e = ak
                    ax = ak.Create
                    g = {
                        BackgroundTransparency = 1,
                        Font = ak.Font,
                        TextColor3 = ak.AccentColor,
                        TextSize = 16,
                        TextStrokeTransparency = 0,
                        Position = UDim2.new(0, -8, 0, 0),
                        Size = UDim2.new(1, 0, 0, 25),
                    }
                    j = ap.Version or ''
                    g.Text = j
                    g.RichText = true
                    g.TextXAlignment = Enum.TextXAlignment.Right
                    g.ZIndex = 1
                    g.Parent = az

                    ak:AddToRegistry(ax(e, 'TextLabel', g), {
                        TextColor3 = 'AccentColor',
                    })

                    k = ak:Create(frameClass, {
                        BackgroundColor3 = ak.BackgroundColor,
                        BorderColor3 = ak.OutlineColor,
                        Position = UDim2.new(0, 8, 0, 25),
                        Size = UDim2.new(1, -16, 1, -33),
                        ZIndex = 1,
                        Parent = az,
                    })

                    ak:AddToRegistry(k, {
                        BackgroundColor3 = 'BackgroundColor',
                        BorderColor3 = outlineColorProperty,
                    })

                    m = ak:Create(frameClass, {
                        BackgroundColor3 = ak.BackgroundColor,
                        BorderColor3 = Color3.new(0, 0, 0),
                        BorderMode = Enum.BorderMode.Inset,
                        Position = UDim2.new(0, 0, 0, 0),
                        Size = UDim2.new(1, 0, 1, 0),
                        ZIndex = 1,
                        Parent = k,
                    })

                    ak:AddToRegistry(m, {
                        BackgroundColor3 = 'BackgroundColor',
                    })

                    n = ak:Create('ScrollingFrame', {
                        ScrollingDirection = Enum.ScrollingDirection.X,
                        CanvasSize = UDim2.new(0, 0, 2, 0),
                        HorizontalScrollBarInset = Enum.ScrollBarInset.Always,
                        AutomaticCanvasSize = Enum.AutomaticSize.XY,
                        ScrollBarThickness = 0,
                        BackgroundTransparency = 1,
                        Position = UDim2.new(0, 8 - ap.TabPadding, 0, 4),
                        Size = UDim2.new(1, -10, 0, 29),
                        ZIndex = 1,
                        Parent = m,
                    })
                    o = ak:Create('UIListLayout', {
                        Padding = UDim.new(0, ap.TabPadding),
                        FillDirection = Enum.FillDirection.Horizontal,
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        VerticalAlignment = Enum.VerticalAlignment.Center,
                        Parent = n,
                    })

                    ak:Create('UIPadding', {
                        PaddingTop = UDim.new(0, 1),
                        Parent = n,
                    })
                    ak:Create(frameClass, {
                        BackgroundColor3 = ak.BackgroundColor,
                        BorderColor3 = ak.OutlineColor,
                        Size = UDim2.new(0, 0, 0, 0),
                        LayoutOrder = -1,
                        BackgroundTransparency = 1,
                        ZIndex = 1,
                        Parent = n,
                    })
                    ak:Create(frameClass, {
                        BackgroundColor3 = ak.BackgroundColor,
                        BorderColor3 = ak.OutlineColor,
                        Size = UDim2.new(0, 0, 0, 0),
                        LayoutOrder = 9999999,
                        BackgroundTransparency = 1,
                        ZIndex = 1,
                        Parent = n,
                    })

                    p = ak:Create(frameClass, {
                        BackgroundColor3 = ak.MainColor,
                        BorderColor3 = Color3.fromRGB(0, 0, 0),
                        Position = UDim2.new(0, 8, 0, 38),
                        Size = UDim2.new(1, -16, 1, -47),
                        ZIndex = 2,
                        Parent = m,
                    })

                    ak:AddToRegistry(ak:Create(frameClass, {
                        BackgroundColor3 = ak.MainColor,
                        BorderColor3 = ak.OutlineColor,
                        BorderSizePixel = 2,
                        Position = UDim2.new(0, 8, 0, 38),
                        Size = UDim2.new(1, -16, 1, -47),
                        ZIndex = 1,
                        Parent = m,
                    }), {
                        BackgroundColor3 = 'MainColor',
                        BorderColor3 = outlineColorProperty,
                    })
                    ak:AddToRegistry(p, {
                        BackgroundColor3 = 'MainColor',
                    })

                    ao.window.SetWindowTitle = (function(G)
                        return function(H, I)
                            G.Text = I
                        end
                    end)(av)
                    ao.window.AddTab = am.createCallback25(ao.window, n, o, p)
                    q = ak:Create('TextButton', {
                        BackgroundTransparency = 1,
                        Size = UDim2.new(0, 0, 0, 0),
                        Visible = true,
                        Text = '',
                        Modal = false,
                        Parent = ag,
                    })
                    r = am.createCallback72(af, ai, ac, ao.tween7, ag, ah, a, aa, q, aj, ak)

                    r()
                    as.run27()
                end

                if typeof(ap.Size) == 'UDim2' then
                    ar.run15()
                else
                    ap.Size = UDim2.fromOffset(550, 600)

                    if not ak.IsMobile then
                        ar.run15()
                    else
                        local G, H, I, M, P, R, U, V, W, X = {}, (tonumber(workspace.CurrentCamera.ViewportSize.Y) - 35)

                        function G.run20()
                            if ak.IsMobile then
                                ao.tween12 = ak:Create(frameClass, {
                                    BorderColor3 = Color3.new(0, 0, 0),
                                    Position = UDim2.new(0.008, 0, 0.018, 0),
                                    Size = UDim2.new(0, 77, 0, 30),
                                    ZIndex = 200,
                                    Visible = true,
                                    Parent = ag,
                                })
                                ao.tween13 = ak:Create(frameClass, {
                                    BackgroundColor3 = ak.MainColor,
                                    BorderColor3 = ak.AccentColor,
                                    BorderMode = Enum.BorderMode.Inset,
                                    Size = UDim2.new(1, 0, 1, 0),
                                    ZIndex = 201,
                                    Parent = ao.tween12,
                                })

                                ak:AddToRegistry(ao.tween13, {
                                    BorderColor3 = 'AccentColor',
                                })

                                ao.tween14 = ak:Create(frameClass, {
                                    BackgroundColor3 = Color3.new(1, 1, 1),
                                    BorderSizePixel = 0,
                                    Position = UDim2.new(0, 1, 0, 1),
                                    Size = UDim2.new(1, -2, 1, -2),
                                    ZIndex = 202,
                                    Parent = ao.tween13,
                                })

                                local Y = ak:Create('UIGradient', {
                                    Color = ColorSequence.new{
                                        ColorSequenceKeypoint.new(0, ak:GetDarkerColor(ak.MainColor)),
                                        ColorSequenceKeypoint.new(1, ak.MainColor),
                                    },
                                    Rotation = -90,
                                    Parent = ao.tween14,
                                })

                                ak:AddToRegistry(Y, {
                                    Color = CommonCallbacks.createMainColorGradientUpdater(ak),
                                })

                                ao.tween15 = ak:Create('TextButton', {
                                    Position = UDim2.new(0, 5, 0, 0),
                                    Size = UDim2.new(1, -4, 1, 0),
                                    BackgroundTransparency = 1,
                                    Font = ak.Font,
                                    Text = 'Toggle UI',
                                    TextColor3 = ak.FontColor,
                                    TextSize = 14,
                                    TextXAlignment = Enum.TextXAlignment.Left,
                                    TextStrokeTransparency = 0,
                                    ZIndex = 203,
                                    Parent = ao.tween14,
                                })

                                ak:MakeDraggableUsingParent(ao.tween15, ao.tween12)
                                ao.tween15.MouseButton1Down:Connect(function()
                                    ak:Toggle()
                                end)

                                ao.tween8 = ak:Create(frameClass, {
                                    BorderColor3 = Color3.new(0, 0, 0),
                                    Position = UDim2.new(0.008, 0, 0.075, 0),
                                    Size = UDim2.new(0, 77, 0, 30),
                                    ZIndex = 200,
                                    Visible = true,
                                    Parent = ag,
                                })
                                ao.tween16 = ak:Create(frameClass, {
                                    BackgroundColor3 = ak.MainColor,
                                    BorderColor3 = ak.AccentColor,
                                    BorderMode = Enum.BorderMode.Inset,
                                    Size = UDim2.new(1, 0, 1, 0),
                                    ZIndex = 201,
                                    Parent = ao.tween8,
                                })

                                ak:AddToRegistry(ao.tween16, {
                                    BorderColor3 = 'AccentColor',
                                })

                                ao.tween9 = ak:Create(frameClass, {
                                    BackgroundColor3 = Color3.new(1, 1, 1),
                                    BorderSizePixel = 0,
                                    Position = UDim2.new(0, 1, 0, 1),
                                    Size = UDim2.new(1, -2, 1, -2),
                                    ZIndex = 202,
                                    Parent = ao.tween16,
                                })
                                ao.v913 = ak
                                ao.create3 = ak.Create
                                ao.tbl108 = {}
                                ao.colorSequence5 = ColorSequence.new
                                ao.tbl109 = {}
                                ao.new16 = ColorSequenceKeypoint.new
                                ao.v914 = ak
                                ao.getDarkerColor2 = ak.GetDarkerColor
                                ao.mainColor3 = ak.MainColor
                                ao.v915 = table.pack(ao.getDarkerColor2(ao.v914, ao.mainColor3))
                                ao.v939 = ao.new16(0, table.unpack(ao.v915, 1, ao.v915.n))
                                ao.new17 = ColorSequenceKeypoint.new
                                ao.mainColor4 = ak.MainColor
                                ao.v940 = table.pack(ao.new17(1, ao.mainColor4))

                                do
                                    local aA = table.pack(ao.v939, table.unpack(ao.v940, 1, ao.v940.n))

                                    table.move(aA, 1, aA.n, 1, ao.tbl109)
                                end

                                ao.tbl108.Color = ao.colorSequence5(ao.tbl109)
                                ao.tbl108.Rotation = -90
                                ao.tbl108.Parent = ao.tween9

                                ak:AddToRegistry(ao.create3(ao.v913, 'UIGradient', ao.tbl108), {
                                    Color = CommonCallbacks.createMainColorGradientUpdater(ak),
                                })

                                z = ak
                                A = ak.Create
                                C = {}
                                D = UDim2.new
                                C.Position = D(0, 5, 0, 0)
                                C.Size = UDim2.new(1, -4, 1, 0)
                                C.BackgroundTransparency = 1
                                C.Font = ak.Font
                                C.Text = 'Lock UI'
                                C.TextColor3 = ak.FontColor
                                C.TextSize = 14
                                C.TextXAlignment = Enum.TextXAlignment.Left
                                C.TextStrokeTransparency = 0
                                C.ZIndex = 203
                                C.Parent = ao.tween9
                                ao.tween10 = A(z, 'TextButton', C)

                                ak:MakeDraggableUsingParent(ao.tween10, ao.tween8)
                                ao.tween10.MouseButton1Down:Connect(am.createCallback234(ao.tween10))
                            end
                        end

                        if H >= 200 then
                            if H <= 600 then
                                local aA, Y

                                ap.Size = UDim2.fromOffset(550, H)

                                do
                                    local aB

                                    if not ak.IsMobile then
                                        aB = ap.Size
                                    else
                                        aB = UDim2.new(0, 550, 0.8, 0) or ap.Size
                                    end

                                    ap.Size = aB
                                end

                                ap.Position = UDim2.new(0.5, -ap.Size.X.Offset / 2, 0.5, -ap.Size.Y.Offset / 2)

                                if ak.IsMobile then
                                    ap.Position = UDim2.new(0.5, -ap.Size.X.Offset / 2, 0, -ap.Size.Y.Offset / 2)
                                end

                                ao.window = {Tabs = {}}
                                ao.tween7 = ak:Create(frameClass, {
                                    AnchorPoint = ap.AnchorPoint,
                                    BackgroundColor3 = Color3.new(0, 0, 0),
                                    BorderSizePixel = 0,
                                    Position = ap.Position,
                                    Size = ap.Size,
                                    Visible = false,
                                    ZIndex = 1,
                                    Parent = ag,
                                })
                                rivals.v184 = ao.tween7

                                ak:MakeDraggableOutline(ao.tween7, 25, true)
                                ak:MakeResizable(ao.tween7, ak.MinSize)

                                local aB = ak:Create(frameClass, {
                                    BackgroundColor3 = ak.MainColor,
                                    BorderColor3 = ak.AccentColor,
                                    BorderMode = Enum.BorderMode.Inset,
                                    Position = UDim2.new(0, 1, 0, 0),
                                    Size = UDim2.new(1, 0, 1, 0),
                                    ZIndex = 1,
                                    Parent = ao.tween7,
                                })

                                ak:AddToRegistry(aB, {
                                    BackgroundColor3 = 'MainColor',
                                    BorderColor3 = outlineColorProperty,
                                })

                                aA = ak:CreateLabel{
                                    Position = UDim2.new(0, 0, 0, 0),
                                    Size = UDim2.new(1, 0, 0, 25),
                                    Text = ap.Title or '',
                                    FontSize = 6,
                                    TextXAlignment = Enum.TextXAlignment.Center,
                                    ZIndex = 1,
                                    Parent = aB,
                                    RichText = true,
                                }

                                ak:AddToRegistry(ak:Create('TextLabel', {
                                    BackgroundTransparency = 1,
                                    Font = ak.Font,
                                    TextColor3 = ak.AccentColor,
                                    TextSize = 16,
                                    TextStrokeTransparency = 0,
                                    Position = UDim2.new(0, -8, 0, 0),
                                    Size = UDim2.new(1, 0, 0, 25),
                                    Text = ap.Version or '',
                                    RichText = true,
                                    TextXAlignment = Enum.TextXAlignment.Right,
                                    ZIndex = 1,
                                    Parent = aB,
                                }), {
                                    TextColor3 = 'AccentColor',
                                })

                                local aC = ak:Create(frameClass, {
                                    BackgroundColor3 = ak.BackgroundColor,
                                    BorderColor3 = ak.OutlineColor,
                                    Position = UDim2.new(0, 8, 0, 25),
                                    Size = UDim2.new(1, -16, 1, -33),
                                    ZIndex = 1,
                                    Parent = aB,
                                })

                                ak:AddToRegistry(aC, {
                                    BackgroundColor3 = 'BackgroundColor',
                                    BorderColor3 = outlineColorProperty,
                                })

                                Y = ak:Create(frameClass, {
                                    BackgroundColor3 = ak.BackgroundColor,
                                    BorderColor3 = Color3.new(0, 0, 0),
                                    BorderMode = Enum.BorderMode.Inset,
                                    Position = UDim2.new(0, 0, 0, 0),
                                    Size = UDim2.new(1, 0, 1, 0),
                                    ZIndex = 1,
                                    Parent = aC,
                                })

                                ak:AddToRegistry(Y, {
                                    BackgroundColor3 = 'BackgroundColor',
                                })

                                local aD = ak:Create('ScrollingFrame', {
                                    ScrollingDirection = Enum.ScrollingDirection.X,
                                    CanvasSize = UDim2.new(0, 0, 2, 0),
                                    HorizontalScrollBarInset = Enum.ScrollBarInset.Always,
                                    AutomaticCanvasSize = Enum.AutomaticSize.XY,
                                    ScrollBarThickness = 0,
                                    BackgroundTransparency = 1,
                                    Position = UDim2.new(0, 8 - ap.TabPadding, 0, 4),
                                    Size = UDim2.new(1, -10, 0, 29),
                                    ZIndex = 1,
                                    Parent = Y,
                                })
                                local aE = ak:Create('UIListLayout', {
                                    Padding = UDim.new(0, ap.TabPadding),
                                    FillDirection = Enum.FillDirection.Horizontal,
                                    SortOrder = Enum.SortOrder.LayoutOrder,
                                    VerticalAlignment = Enum.VerticalAlignment.Center,
                                    Parent = aD,
                                })

                                ak:Create('UIPadding', {
                                    PaddingTop = UDim.new(0, 1),
                                    Parent = aD,
                                })
                                ak:Create(frameClass, {
                                    BackgroundColor3 = ak.BackgroundColor,
                                    BorderColor3 = ak.OutlineColor,
                                    Size = UDim2.new(0, 0, 0, 0),
                                    LayoutOrder = -1,
                                    BackgroundTransparency = 1,
                                    ZIndex = 1,
                                    Parent = aD,
                                })
                                ak:Create(frameClass, {
                                    BackgroundColor3 = ak.BackgroundColor,
                                    BorderColor3 = ak.OutlineColor,
                                    Size = UDim2.new(0, 0, 0, 0),
                                    LayoutOrder = 9999999,
                                    BackgroundTransparency = 1,
                                    ZIndex = 1,
                                    Parent = aD,
                                })

                                local aF = ak:Create(frameClass, {
                                    BackgroundColor3 = ak.MainColor,
                                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                                    Position = UDim2.new(0, 8, 0, 38),
                                    Size = UDim2.new(1, -16, 1, -47),
                                    ZIndex = 2,
                                    Parent = Y,
                                })

                                ak:AddToRegistry(ak:Create(frameClass, {
                                    BackgroundColor3 = ak.MainColor,
                                    BorderColor3 = ak.OutlineColor,
                                    BorderSizePixel = 2,
                                    Position = UDim2.new(0, 8, 0, 38),
                                    Size = UDim2.new(1, -16, 1, -47),
                                    ZIndex = 1,
                                    Parent = Y,
                                }), {
                                    BackgroundColor3 = 'MainColor',
                                    BorderColor3 = outlineColorProperty,
                                })
                                ak:AddToRegistry(aF, {
                                    BackgroundColor3 = 'MainColor',
                                })

                                ao.window.SetWindowTitle = (function(aG)
                                    return function(aH, aI)
                                        aG.Text = aI
                                    end
                                end)(aA)
                                ao.window.AddTab = am.createCallback25(ao.window, aD, aE, aF)

                                do
                                    local aG = ak:Create('TextButton', {
                                        BackgroundTransparency = 1,
                                        Size = UDim2.new(0, 0, 0, 0),
                                        Visible = true,
                                        Text = '',
                                        Modal = false,
                                        Parent = ag,
                                    })

                                    ao.v857 = am.createCallback72(af, ai, ac, ao.tween7, ag, ah, a, aa, aG, aj, ak)
                                end

                                am.createCallback72(af, ai, ac, ao.tween7, ag, ah, a, aa, ao.tween11, aj, ak)()
                                G.run20()
                            else
                                ap.Size = UDim2.fromOffset(550, 350)

                                if not ak.IsMobile then
                                    ao.size = ap.Size
                                    ap.Size = ao.size
                                    ap.Position = UDim2.new(0.5, -ap.Size.X.Offset / 2, 0.5, -ap.Size.Y.Offset / 2)

                                    if ak.IsMobile then
                                        ap.Position = UDim2.new(0.5, -ap.Size.X.Offset / 2, 0, -ap.Size.Y.Offset / 2)
                                    end

                                    ao.window = {Tabs = {}}
                                    ao.tween7 = ak:Create(frameClass, {
                                        AnchorPoint = ap.AnchorPoint,
                                        BackgroundColor3 = Color3.new(0, 0, 0),
                                        BorderSizePixel = 0,
                                        Position = ap.Position,
                                        Size = ap.Size,
                                        Visible = false,
                                        ZIndex = 1,
                                        Parent = ag,
                                    })
                                    rivals.v184 = ao.tween7

                                    ak:MakeDraggableOutline(ao.tween7, 25, true)
                                    ak:MakeResizable(ao.tween7, ak.MinSize)

                                    ao.tween17 = ak:Create(frameClass, {
                                        BackgroundColor3 = ak.MainColor,
                                        BorderColor3 = ak.AccentColor,
                                        BorderMode = Enum.BorderMode.Inset,
                                        Position = UDim2.new(0, 1, 0, 0),
                                        Size = UDim2.new(1, 0, 1, 0),
                                        ZIndex = 1,
                                        Parent = ao.tween7,
                                    })

                                    ak:AddToRegistry(ao.tween17, {
                                        BackgroundColor3 = 'MainColor',
                                        BorderColor3 = outlineColorProperty,
                                    })

                                    I = ak
                                    M = ak.CreateLabel
                                    P = {
                                        Position = UDim2.new(0, 0, 0, 0),
                                        Size = UDim2.new(1, 0, 0, 25),
                                        Text = ap.Title or '',
                                        FontSize = 6,
                                        TextXAlignment = Enum.TextXAlignment.Center,
                                        ZIndex = 1,
                                        Parent = ao.tween17,
                                        RichText = true,
                                    }
                                    R = ap.Title or ''
                                    P.Text = ap.Title or ''
                                    P.FontSize = 6
                                    P.TextXAlignment = Enum.TextXAlignment.Center
                                    P.ZIndex = 1
                                    P.Parent = ao.tween17
                                    P.RichText = true
                                    ao.v941 = ak:CreateLabel{
                                        Position = UDim2.new(0, 0, 0, 0),
                                        Size = UDim2.new(1, 0, 0, 25),
                                        Text = ap.Title or '',
                                        FontSize = 6,
                                        TextXAlignment = Enum.TextXAlignment.Center,
                                        ZIndex = 1,
                                        Parent = ao.tween17,
                                        RichText = true,
                                    }
                                    U = ak
                                    V = ak.Create
                                    W = {
                                        BackgroundTransparency = 1,
                                        Font = ak.Font,
                                        TextColor3 = ak.AccentColor,
                                        TextSize = 16,
                                        TextStrokeTransparency = 0,
                                        Position = UDim2.new(0, -8, 0, 0),
                                        Size = UDim2.new(1, 0, 0, 25),
                                        Text = ap.Version or '',
                                        RichText = true,
                                        TextXAlignment = Enum.TextXAlignment.Right,
                                        ZIndex = 1,
                                        Parent = ao.tween17,
                                    }
                                    X = ap.Version or ''
                                    W.Text = ap.Version or ''
                                    W.RichText = true
                                    W.TextXAlignment = Enum.TextXAlignment.Right
                                    W.ZIndex = 1
                                    W.Parent = ao.tween17

                                    ak:AddToRegistry(ak:Create('TextLabel', {
                                        BackgroundTransparency = 1,
                                        Font = ak.Font,
                                        TextColor3 = ak.AccentColor,
                                        TextSize = 16,
                                        TextStrokeTransparency = 0,
                                        Position = UDim2.new(0, -8, 0, 0),
                                        Size = UDim2.new(1, 0, 0, 25),
                                        Text = ap.Version or '',
                                        RichText = true,
                                        TextXAlignment = Enum.TextXAlignment.Right,
                                        ZIndex = 1,
                                        Parent = ao.tween17,
                                    }), {
                                        TextColor3 = 'AccentColor',
                                    })

                                    ao.tween18 = ak:Create(frameClass, {
                                        BackgroundColor3 = ak.BackgroundColor,
                                        BorderColor3 = ak.OutlineColor,
                                        Position = UDim2.new(0, 8, 0, 25),
                                        Size = UDim2.new(1, -16, 1, -33),
                                        ZIndex = 1,
                                        Parent = ao.tween17,
                                    })

                                    ak:AddToRegistry(ao.tween18, {
                                        BackgroundColor3 = 'BackgroundColor',
                                        BorderColor3 = outlineColorProperty,
                                    })

                                    ao.tween19 = ak:Create(frameClass, {
                                        BackgroundColor3 = ak.BackgroundColor,
                                        BorderColor3 = Color3.new(0, 0, 0),
                                        BorderMode = Enum.BorderMode.Inset,
                                        Position = UDim2.new(0, 0, 0, 0),
                                        Size = UDim2.new(1, 0, 1, 0),
                                        ZIndex = 1,
                                        Parent = ao.tween18,
                                    })

                                    ak:AddToRegistry(ao.tween19, {
                                        BackgroundColor3 = 'BackgroundColor',
                                    })

                                    ao.tween20 = ak:Create('ScrollingFrame', {
                                        ScrollingDirection = Enum.ScrollingDirection.X,
                                        CanvasSize = UDim2.new(0, 0, 2, 0),
                                        HorizontalScrollBarInset = Enum.ScrollBarInset.Always,
                                        AutomaticCanvasSize = Enum.AutomaticSize.XY,
                                        ScrollBarThickness = 0,
                                        BackgroundTransparency = 1,
                                        Position = UDim2.new(0, 8 - ap.TabPadding, 0, 4),
                                        Size = UDim2.new(1, -10, 0, 29),
                                        ZIndex = 1,
                                        Parent = ao.tween19,
                                    })
                                    ao.tween21 = ak:Create('UIListLayout', {
                                        Padding = UDim.new(0, ap.TabPadding),
                                        FillDirection = Enum.FillDirection.Horizontal,
                                        SortOrder = Enum.SortOrder.LayoutOrder,
                                        VerticalAlignment = Enum.VerticalAlignment.Center,
                                        Parent = ao.tween20,
                                    })

                                    ak:Create('UIPadding', {
                                        PaddingTop = UDim.new(0, 1),
                                        Parent = ao.tween20,
                                    })
                                    ak:Create(frameClass, {
                                        BackgroundColor3 = ak.BackgroundColor,
                                        BorderColor3 = ak.OutlineColor,
                                        Size = UDim2.new(0, 0, 0, 0),
                                        LayoutOrder = -1,
                                        BackgroundTransparency = 1,
                                        ZIndex = 1,
                                        Parent = ao.tween20,
                                    })
                                    ak:Create(frameClass, {
                                        BackgroundColor3 = ak.BackgroundColor,
                                        BorderColor3 = ak.OutlineColor,
                                        Size = UDim2.new(0, 0, 0, 0),
                                        LayoutOrder = 9999999,
                                        BackgroundTransparency = 1,
                                        ZIndex = 1,
                                        Parent = ao.tween20,
                                    })

                                    ao.tween22 = ak:Create(frameClass, {
                                        BackgroundColor3 = ak.MainColor,
                                        BorderColor3 = Color3.fromRGB(0, 0, 0),
                                        Position = UDim2.new(0, 8, 0, 38),
                                        Size = UDim2.new(1, -16, 1, -47),
                                        ZIndex = 2,
                                        Parent = ao.tween19,
                                    })

                                    ak:AddToRegistry(ak:Create(frameClass, {
                                        BackgroundColor3 = ak.MainColor,
                                        BorderColor3 = ak.OutlineColor,
                                        BorderSizePixel = 2,
                                        Position = UDim2.new(0, 8, 0, 38),
                                        Size = UDim2.new(1, -16, 1, -47),
                                        ZIndex = 1,
                                        Parent = ao.tween19,
                                    }), {
                                        BackgroundColor3 = 'MainColor',
                                        BorderColor3 = outlineColorProperty,
                                    })
                                    ak:AddToRegistry(ao.tween22, {
                                        BackgroundColor3 = 'MainColor',
                                    })

                                    ao.window.SetWindowTitle = (function(aA)
                                        return function(aB, aC)
                                            aA.Text = aC
                                        end
                                    end)(ao.v941)
                                    ao.window.AddTab = am.createCallback25(ao.window, ao.tween20, ao.tween21, ao.tween22)
                                    ao.tween11 = ak:Create('TextButton', {
                                        BackgroundTransparency = 1,
                                        Size = UDim2.new(0, 0, 0, 0),
                                        Visible = true,
                                        Text = '',
                                        Modal = false,
                                        Parent = ag,
                                    })

                                    am.createCallback72(af, ai, ac, ao.tween7, ag, ah, a, aa, ao.tween11, aj, ak)()
                                    G.run20()
                                else
                                    ay = UDim2.new(0, 550, 0.8, 0) or ap.Size
                                    ap.Size = ay
                                    ap.Position = UDim2.new(0.5, -ap.Size.X.Offset / 2, 0.5, -ap.Size.Y.Offset / 2)

                                    if ak.IsMobile then
                                        ap.Position = UDim2.new(0.5, -ap.Size.X.Offset / 2, 0, -ap.Size.Y.Offset / 2)
                                    end

                                    ao.window = {Tabs = {}}
                                    ao.tween7 = ak:Create(frameClass, {
                                        AnchorPoint = ap.AnchorPoint,
                                        BackgroundColor3 = Color3.new(0, 0, 0),
                                        BorderSizePixel = 0,
                                        Position = ap.Position,
                                        Size = ap.Size,
                                        Visible = false,
                                        ZIndex = 1,
                                        Parent = ag,
                                    })
                                    rivals.v184 = ao.tween7

                                    ak:MakeDraggableOutline(ao.tween7, 25, true)
                                    ak:MakeResizable(ao.tween7, ak.MinSize)

                                    az = ak:Create(frameClass, {
                                        BackgroundColor3 = ak.MainColor,
                                        BorderColor3 = ak.AccentColor,
                                        BorderMode = Enum.BorderMode.Inset,
                                        Position = UDim2.new(0, 1, 0, 0),
                                        Size = UDim2.new(1, 0, 1, 0),
                                        ZIndex = 1,
                                        Parent = ao.tween7,
                                    })

                                    ak:AddToRegistry(az, {
                                        BackgroundColor3 = 'MainColor',
                                        BorderColor3 = outlineColorProperty,
                                    })

                                    at = ak
                                    au = ak.CreateLabel
                                    b = {
                                        Position = UDim2.new(0, 0, 0, 0),
                                        Size = UDim2.new(1, 0, 0, 25),
                                    }
                                    c = ap.Title or ''
                                    b.Text = c
                                    b.FontSize = 6
                                    b.TextXAlignment = Enum.TextXAlignment.Center
                                    b.ZIndex = 1
                                    b.Parent = az
                                    b.RichText = true
                                    av = au(at, b)
                                    e = ak
                                    ax = ak.Create
                                    g = {
                                        BackgroundTransparency = 1,
                                        Font = ak.Font,
                                        TextColor3 = ak.AccentColor,
                                        TextSize = 16,
                                        TextStrokeTransparency = 0,
                                        Position = UDim2.new(0, -8, 0, 0),
                                        Size = UDim2.new(1, 0, 0, 25),
                                    }
                                    j = ap.Version or ''
                                    g.Text = j
                                    g.RichText = true
                                    g.TextXAlignment = Enum.TextXAlignment.Right
                                    g.ZIndex = 1
                                    g.Parent = az

                                    ak:AddToRegistry(ax(e, 'TextLabel', g), {
                                        TextColor3 = 'AccentColor',
                                    })

                                    k = ak:Create(frameClass, {
                                        BackgroundColor3 = ak.BackgroundColor,
                                        BorderColor3 = ak.OutlineColor,
                                        Position = UDim2.new(0, 8, 0, 25),
                                        Size = UDim2.new(1, -16, 1, -33),
                                        ZIndex = 1,
                                        Parent = az,
                                    })

                                    ak:AddToRegistry(k, {
                                        BackgroundColor3 = 'BackgroundColor',
                                        BorderColor3 = outlineColorProperty,
                                    })

                                    m = ak:Create(frameClass, {
                                        BackgroundColor3 = ak.BackgroundColor,
                                        BorderColor3 = Color3.new(0, 0, 0),
                                        BorderMode = Enum.BorderMode.Inset,
                                        Position = UDim2.new(0, 0, 0, 0),
                                        Size = UDim2.new(1, 0, 1, 0),
                                        ZIndex = 1,
                                        Parent = k,
                                    })

                                    ak:AddToRegistry(m, {
                                        BackgroundColor3 = 'BackgroundColor',
                                    })

                                    n = ak:Create('ScrollingFrame', {
                                        ScrollingDirection = Enum.ScrollingDirection.X,
                                        CanvasSize = UDim2.new(0, 0, 2, 0),
                                        HorizontalScrollBarInset = Enum.ScrollBarInset.Always,
                                        AutomaticCanvasSize = Enum.AutomaticSize.XY,
                                        ScrollBarThickness = 0,
                                        BackgroundTransparency = 1,
                                        Position = UDim2.new(0, 8 - ap.TabPadding, 0, 4),
                                        Size = UDim2.new(1, -10, 0, 29),
                                        ZIndex = 1,
                                        Parent = m,
                                    })
                                    o = ak:Create('UIListLayout', {
                                        Padding = UDim.new(0, ap.TabPadding),
                                        FillDirection = Enum.FillDirection.Horizontal,
                                        SortOrder = Enum.SortOrder.LayoutOrder,
                                        VerticalAlignment = Enum.VerticalAlignment.Center,
                                        Parent = n,
                                    })

                                    ak:Create('UIPadding', {
                                        PaddingTop = UDim.new(0, 1),
                                        Parent = n,
                                    })
                                    ak:Create(frameClass, {
                                        BackgroundColor3 = ak.BackgroundColor,
                                        BorderColor3 = ak.OutlineColor,
                                        Size = UDim2.new(0, 0, 0, 0),
                                        LayoutOrder = -1,
                                        BackgroundTransparency = 1,
                                        ZIndex = 1,
                                        Parent = n,
                                    })
                                    ak:Create(frameClass, {
                                        BackgroundColor3 = ak.BackgroundColor,
                                        BorderColor3 = ak.OutlineColor,
                                        Size = UDim2.new(0, 0, 0, 0),
                                        LayoutOrder = 9999999,
                                        BackgroundTransparency = 1,
                                        ZIndex = 1,
                                        Parent = n,
                                    })

                                    p = ak:Create(frameClass, {
                                        BackgroundColor3 = ak.MainColor,
                                        BorderColor3 = Color3.fromRGB(0, 0, 0),
                                        Position = UDim2.new(0, 8, 0, 38),
                                        Size = UDim2.new(1, -16, 1, -47),
                                        ZIndex = 2,
                                        Parent = m,
                                    })

                                    ak:AddToRegistry(ak:Create(frameClass, {
                                        BackgroundColor3 = ak.MainColor,
                                        BorderColor3 = ak.OutlineColor,
                                        BorderSizePixel = 2,
                                        Position = UDim2.new(0, 8, 0, 38),
                                        Size = UDim2.new(1, -16, 1, -47),
                                        ZIndex = 1,
                                        Parent = m,
                                    }), {
                                        BackgroundColor3 = 'MainColor',
                                        BorderColor3 = outlineColorProperty,
                                    })
                                    ak:AddToRegistry(p, {
                                        BackgroundColor3 = 'MainColor',
                                    })

                                    ao.window.SetWindowTitle = (function(aA)
                                        return function(aB, aC)
                                            aA.Text = aC
                                        end
                                    end)(av)
                                    ao.window.AddTab = am.createCallback25(ao.window, n, o, p)
                                    q = ak:Create('TextButton', {
                                        BackgroundTransparency = 1,
                                        Size = UDim2.new(0, 0, 0, 0),
                                        Visible = true,
                                        Text = '',
                                        Modal = false,
                                        Parent = ag,
                                    })
                                    r = am.createCallback72(af, ai, ac, ao.tween7, ag, ah, a, aa, q, aj, ak)

                                    r()
                                    as.run27()
                                end
                            end
                        else
                            ap.Size = UDim2.fromOffset(550, 350)

                            if not ak.IsMobile then
                                ao.size = ap.Size
                                ap.Size = ao.size
                                ap.Position = UDim2.new(0.5, -ap.Size.X.Offset / 2, 0.5, -ap.Size.Y.Offset / 2)

                                if ak.IsMobile then
                                    ap.Position = UDim2.new(0.5, -ap.Size.X.Offset / 2, 0, -ap.Size.Y.Offset / 2)
                                end

                                ao.window = {Tabs = {}}
                                ao.tween7 = ak:Create(frameClass, {
                                    AnchorPoint = ap.AnchorPoint,
                                    BackgroundColor3 = Color3.new(0, 0, 0),
                                    BorderSizePixel = 0,
                                    Position = ap.Position,
                                    Size = ap.Size,
                                    Visible = false,
                                    ZIndex = 1,
                                    Parent = ag,
                                })
                                rivals.v184 = ao.tween7

                                ak:MakeDraggableOutline(ao.tween7, 25, true)
                                ak:MakeResizable(ao.tween7, ak.MinSize)

                                ao.tween17 = ak:Create(frameClass, {
                                    BackgroundColor3 = ak.MainColor,
                                    BorderColor3 = ak.AccentColor,
                                    BorderMode = Enum.BorderMode.Inset,
                                    Position = UDim2.new(0, 1, 0, 0),
                                    Size = UDim2.new(1, 0, 1, 0),
                                    ZIndex = 1,
                                    Parent = ao.tween7,
                                })

                                ak:AddToRegistry(ao.tween17, {
                                    BackgroundColor3 = 'MainColor',
                                    BorderColor3 = outlineColorProperty,
                                })

                                I = ak
                                M = ak.CreateLabel
                                P = {
                                    Position = UDim2.new(0, 0, 0, 0),
                                    Size = UDim2.new(1, 0, 0, 25),
                                }
                                R = ap.Title or ''
                                P.Text = R
                                P.FontSize = 6
                                P.TextXAlignment = Enum.TextXAlignment.Center
                                P.ZIndex = 1
                                P.Parent = ao.tween17
                                P.RichText = true
                                ao.v941 = M(I, P)
                                U = ak
                                V = ak.Create
                                W = {
                                    BackgroundTransparency = 1,
                                    Font = ak.Font,
                                    TextColor3 = ak.AccentColor,
                                    TextSize = 16,
                                    TextStrokeTransparency = 0,
                                    Position = UDim2.new(0, -8, 0, 0),
                                    Size = UDim2.new(1, 0, 0, 25),
                                }
                                X = ap.Version or ''
                                W.Text = X
                                W.RichText = true
                                W.TextXAlignment = Enum.TextXAlignment.Right
                                W.ZIndex = 1
                                W.Parent = ao.tween17

                                ak:AddToRegistry(V(U, 'TextLabel', W), {
                                    TextColor3 = 'AccentColor',
                                })

                                ao.tween18 = ak:Create(frameClass, {
                                    BackgroundColor3 = ak.BackgroundColor,
                                    BorderColor3 = ak.OutlineColor,
                                    Position = UDim2.new(0, 8, 0, 25),
                                    Size = UDim2.new(1, -16, 1, -33),
                                    ZIndex = 1,
                                    Parent = ao.tween17,
                                })

                                ak:AddToRegistry(ao.tween18, {
                                    BackgroundColor3 = 'BackgroundColor',
                                    BorderColor3 = outlineColorProperty,
                                })

                                ao.tween19 = ak:Create(frameClass, {
                                    BackgroundColor3 = ak.BackgroundColor,
                                    BorderColor3 = Color3.new(0, 0, 0),
                                    BorderMode = Enum.BorderMode.Inset,
                                    Position = UDim2.new(0, 0, 0, 0),
                                    Size = UDim2.new(1, 0, 1, 0),
                                    ZIndex = 1,
                                    Parent = ao.tween18,
                                })

                                ak:AddToRegistry(ao.tween19, {
                                    BackgroundColor3 = 'BackgroundColor',
                                })

                                ao.tween20 = ak:Create('ScrollingFrame', {
                                    ScrollingDirection = Enum.ScrollingDirection.X,
                                    CanvasSize = UDim2.new(0, 0, 2, 0),
                                    HorizontalScrollBarInset = Enum.ScrollBarInset.Always,
                                    AutomaticCanvasSize = Enum.AutomaticSize.XY,
                                    ScrollBarThickness = 0,
                                    BackgroundTransparency = 1,
                                    Position = UDim2.new(0, 8 - ap.TabPadding, 0, 4),
                                    Size = UDim2.new(1, -10, 0, 29),
                                    ZIndex = 1,
                                    Parent = ao.tween19,
                                })
                                ao.tween21 = ak:Create('UIListLayout', {
                                    Padding = UDim.new(0, ap.TabPadding),
                                    FillDirection = Enum.FillDirection.Horizontal,
                                    SortOrder = Enum.SortOrder.LayoutOrder,
                                    VerticalAlignment = Enum.VerticalAlignment.Center,
                                    Parent = ao.tween20,
                                })

                                ak:Create('UIPadding', {
                                    PaddingTop = UDim.new(0, 1),
                                    Parent = ao.tween20,
                                })
                                ak:Create(frameClass, {
                                    BackgroundColor3 = ak.BackgroundColor,
                                    BorderColor3 = ak.OutlineColor,
                                    Size = UDim2.new(0, 0, 0, 0),
                                    LayoutOrder = -1,
                                    BackgroundTransparency = 1,
                                    ZIndex = 1,
                                    Parent = ao.tween20,
                                })
                                ak:Create(frameClass, {
                                    BackgroundColor3 = ak.BackgroundColor,
                                    BorderColor3 = ak.OutlineColor,
                                    Size = UDim2.new(0, 0, 0, 0),
                                    LayoutOrder = 9999999,
                                    BackgroundTransparency = 1,
                                    ZIndex = 1,
                                    Parent = ao.tween20,
                                })

                                ao.tween22 = ak:Create(frameClass, {
                                    BackgroundColor3 = ak.MainColor,
                                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                                    Position = UDim2.new(0, 8, 0, 38),
                                    Size = UDim2.new(1, -16, 1, -47),
                                    ZIndex = 2,
                                    Parent = ao.tween19,
                                })

                                ak:AddToRegistry(ak:Create(frameClass, {
                                    BackgroundColor3 = ak.MainColor,
                                    BorderColor3 = ak.OutlineColor,
                                    BorderSizePixel = 2,
                                    Position = UDim2.new(0, 8, 0, 38),
                                    Size = UDim2.new(1, -16, 1, -47),
                                    ZIndex = 1,
                                    Parent = ao.tween19,
                                }), {
                                    BackgroundColor3 = 'MainColor',
                                    BorderColor3 = outlineColorProperty,
                                })
                                ak:AddToRegistry(ao.tween22, {
                                    BackgroundColor3 = 'MainColor',
                                })

                                ao.str100 = 'SetWindowTitle'
                                ao.window[ao.str100] = (function(aA)
                                    return function(aB, aC)
                                        aA.Text = aC
                                    end
                                end)(ao.v941)
                                ao.str101 = 'AddTab'
                                ao.window[ao.str101] = am.createCallback25(ao.window, ao.tween20, ao.tween21, ao.tween22)
                                ao.tween11 = ak:Create('TextButton', {
                                    BackgroundTransparency = 1,
                                    Size = UDim2.new(0, 0, 0, 0),
                                    Visible = true,
                                    Text = '',
                                    Modal = false,
                                    Parent = ag,
                                })
                                ao.v857 = am.createCallback72(af, ai, ac, ao.tween7, ag, ah, a, aa, ao.tween11, aj, ak)

                                ao.v857()
                                G.run20()
                            else
                                ap.Size = UDim2.new(0, 550, 0.8, 0) or ap.Size
                                ap.Position = UDim2.new(0.5, -ap.Size.X.Offset / 2, 0.5, -ap.Size.Y.Offset / 2)

                                if ak.IsMobile then
                                    ap.Position = UDim2.new(0.5, -ap.Size.X.Offset / 2, 0, -ap.Size.Y.Offset / 2)
                                end

                                ao.window = {Tabs = {}}
                                ao.tween7 = ak:Create(frameClass, {
                                    AnchorPoint = ap.AnchorPoint,
                                    BackgroundColor3 = Color3.new(0, 0, 0),
                                    BorderSizePixel = 0,
                                    Position = ap.Position,
                                    Size = ap.Size,
                                    Visible = false,
                                    ZIndex = 1,
                                    Parent = ag,
                                })
                                rivals.v184 = ao.tween7

                                ak:MakeDraggableOutline(ao.tween7, 25, true)
                                ak:MakeResizable(ao.tween7, ak.MinSize)

                                az = ak:Create(frameClass, {
                                    BackgroundColor3 = ak.MainColor,
                                    BorderColor3 = ak.AccentColor,
                                    BorderMode = Enum.BorderMode.Inset,
                                    Position = UDim2.new(0, 1, 0, 0),
                                    Size = UDim2.new(1, 0, 1, 0),
                                    ZIndex = 1,
                                    Parent = ao.tween7,
                                })

                                ak:AddToRegistry(az, {
                                    BackgroundColor3 = 'MainColor',
                                    BorderColor3 = outlineColorProperty,
                                })

                                av = ak:CreateLabel{
                                    Position = UDim2.new(0, 0, 0, 0),
                                    Size = UDim2.new(1, 0, 0, 25),
                                    Text = ap.Title or '',
                                    FontSize = 6,
                                    TextXAlignment = Enum.TextXAlignment.Center,
                                    ZIndex = 1,
                                    Parent = az,
                                    RichText = true,
                                }
                                e = ak
                                ax = ak.Create

                                ak:AddToRegistry(ax(e, 'TextLabel', {
                                    BackgroundTransparency = 1,
                                    Font = ak.Font,
                                    TextColor3 = ak.AccentColor,
                                    TextSize = 16,
                                    TextStrokeTransparency = 0,
                                    Position = UDim2.new(0, -8, 0, 0),
                                    Size = UDim2.new(1, 0, 0, 25),
                                    Text = ap.Version or '',
                                    RichText = true,
                                    TextXAlignment = Enum.TextXAlignment.Right,
                                    ZIndex = 1,
                                    Parent = az,
                                }), {
                                    TextColor3 = 'AccentColor',
                                })

                                k = ak:Create(frameClass, {
                                    BackgroundColor3 = ak.BackgroundColor,
                                    BorderColor3 = ak.OutlineColor,
                                    Position = UDim2.new(0, 8, 0, 25),
                                    Size = UDim2.new(1, -16, 1, -33),
                                    ZIndex = 1,
                                    Parent = az,
                                })

                                ak:AddToRegistry(k, {
                                    BackgroundColor3 = 'BackgroundColor',
                                    BorderColor3 = outlineColorProperty,
                                })

                                m = ak:Create(frameClass, {
                                    BackgroundColor3 = ak.BackgroundColor,
                                    BorderColor3 = Color3.new(0, 0, 0),
                                    BorderMode = Enum.BorderMode.Inset,
                                    Position = UDim2.new(0, 0, 0, 0),
                                    Size = UDim2.new(1, 0, 1, 0),
                                    ZIndex = 1,
                                    Parent = k,
                                })

                                ak:AddToRegistry(m, {
                                    BackgroundColor3 = 'BackgroundColor',
                                })

                                n = ak:Create('ScrollingFrame', {
                                    ScrollingDirection = Enum.ScrollingDirection.X,
                                    CanvasSize = UDim2.new(0, 0, 2, 0),
                                    HorizontalScrollBarInset = Enum.ScrollBarInset.Always,
                                    AutomaticCanvasSize = Enum.AutomaticSize.XY,
                                    ScrollBarThickness = 0,
                                    BackgroundTransparency = 1,
                                    Position = UDim2.new(0, 8 - ap.TabPadding, 0, 4),
                                    Size = UDim2.new(1, -10, 0, 29),
                                    ZIndex = 1,
                                    Parent = m,
                                })
                                o = ak:Create('UIListLayout', {
                                    Padding = UDim.new(0, ap.TabPadding),
                                    FillDirection = Enum.FillDirection.Horizontal,
                                    SortOrder = Enum.SortOrder.LayoutOrder,
                                    VerticalAlignment = Enum.VerticalAlignment.Center,
                                    Parent = n,
                                })

                                ak:Create('UIPadding', {
                                    PaddingTop = UDim.new(0, 1),
                                    Parent = n,
                                })
                                ak:Create(frameClass, {
                                    BackgroundColor3 = ak.BackgroundColor,
                                    BorderColor3 = ak.OutlineColor,
                                    Size = UDim2.new(0, 0, 0, 0),
                                    LayoutOrder = -1,
                                    BackgroundTransparency = 1,
                                    ZIndex = 1,
                                    Parent = n,
                                })
                                ak:Create(frameClass, {
                                    BackgroundColor3 = ak.BackgroundColor,
                                    BorderColor3 = ak.OutlineColor,
                                    Size = UDim2.new(0, 0, 0, 0),
                                    LayoutOrder = 9999999,
                                    BackgroundTransparency = 1,
                                    ZIndex = 1,
                                    Parent = n,
                                })

                                p = ak:Create(frameClass, {
                                    BackgroundColor3 = ak.MainColor,
                                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                                    Position = UDim2.new(0, 8, 0, 38),
                                    Size = UDim2.new(1, -16, 1, -47),
                                    ZIndex = 2,
                                    Parent = m,
                                })

                                ak:AddToRegistry(ak:Create(frameClass, {
                                    BackgroundColor3 = ak.MainColor,
                                    BorderColor3 = ak.OutlineColor,
                                    BorderSizePixel = 2,
                                    Position = UDim2.new(0, 8, 0, 38),
                                    Size = UDim2.new(1, -16, 1, -47),
                                    ZIndex = 1,
                                    Parent = m,
                                }), {
                                    BackgroundColor3 = 'MainColor',
                                    BorderColor3 = outlineColorProperty,
                                })
                                ak:AddToRegistry(p, {
                                    BackgroundColor3 = 'MainColor',
                                })

                                ao.window.SetWindowTitle = (function(aA)
                                    return function(aB, aC)
                                        aA.Text = aC
                                    end
                                end)(av)
                                ao.window.AddTab = am.createCallback25(ao.window, n, o, p)
                                q = ak:Create('TextButton', {
                                    BackgroundTransparency = 1,
                                    Size = UDim2.new(0, 0, 0, 0),
                                    Visible = true,
                                    Text = '',
                                    Modal = false,
                                    Parent = ag,
                                })

                                am.createCallback72(af, ai, ac, ao.tween7, ag, ah, a, aa, q, aj, ak)()
                                as.run27()
                            end
                        end
                    end
                end
            else
                ao.v = if select('#', ...) >= 28 then select(28, ...)else ao.v
                ao.v830 = if select('#', ...) >= 29 then select(29, ...)else ao.v830
                ao.v831 = if select('#', ...) >= 30 then select(30, ...)else ao.v831
                ao.v832 = if select('#', ...) >= 31 then select(31, ...)else ao.v832
                ao.v833 = if select('#', ...) >= 32 then select(32, ...)else ao.v833

                local ar, as = table.pack(...), table.pack()

                table.move(ar, 2, select('#', ...), 1, as)

                if aq(table.unpack(as, 1, select('#', ...) - 1)) == 'table' then
                    ap = select(2, ...)
                else
                    ap.Title = an[1]
                    ap.AutoShow = an[2] or false
                end

                rivals.flag4 = ap.AutoShow

                if typeof(ap.Title) ~= 'string' then
                    ap.Title = 'No title'
                end

                ap.TabPadding = 8

                if typeof(ap.ShowCustomCursor) == 'boolean' then
                    ak.ShowCustomCursor = ap.ShowCustomCursor
                else
                    ak.ShowCustomCursor = true
                end
                if typeof(ap.Position) ~= 'UDim2' then
                    ap.Position = UDim2.fromOffset(175, 50)
                end
                if typeof(ap.Size) == 'UDim2' then
                    ao.size = ak.IsMobile and UDim2.new(0, 550, 0.8, 0) or ap.Size
                else
                    ap.Size = UDim2.fromOffset(550, 600)

                    if not ak.IsMobile then
                        ao.size = ak.IsMobile and UDim2.new(0, 550, 0.8, 0) or ap.Size
                    else
                        local at = tonumber(workspace.CurrentCamera.ViewportSize.Y) - 35

                        if at >= 200 then
                            if at <= 600 then
                                ap.Size = UDim2.fromOffset(550, at)
                            else
                                ap.Size = UDim2.fromOffset(550, 350)
                            end
                        else
                            ap.Size = UDim2.fromOffset(550, 350)
                        end
                        if not ak.IsMobile then
                            ao.size = ap.Size
                        else
                            ao.size = UDim2.new(0, 550, 0.8, 0) or ap.Size
                        end
                    end
                end

                ap.Size = ao.size
                ap.Position = UDim2.new(0.5, -ap.Size.X.Offset / 2, 0.5, -ap.Size.Y.Offset / 2)

                if ak.IsMobile then
                    ap.Position = UDim2.new(0.5, -ap.Size.X.Offset / 2, 0, -ap.Size.Y.Offset / 2)
                end

                ao.window = {Tabs = {}}
                ao.tween7 = ak:Create(frameClass, {
                    AnchorPoint = ap.AnchorPoint,
                    BackgroundColor3 = Color3.new(0, 0, 0),
                    BorderSizePixel = 0,
                    Position = ap.Position,
                    Size = ap.Size,
                    Visible = false,
                    ZIndex = 1,
                    Parent = ag,
                })
                rivals.v184 = ao.tween7

                ak:MakeDraggableOutline(ao.tween7, 25, true)
                ak:MakeResizable(ao.tween7, ak.MinSize)

                ao.tween17 = ak:Create(frameClass, {
                    BackgroundColor3 = ak.MainColor,
                    BorderColor3 = ak.AccentColor,
                    BorderMode = Enum.BorderMode.Inset,
                    Position = UDim2.new(0, 1, 0, 0),
                    Size = UDim2.new(1, 0, 1, 0),
                    ZIndex = 1,
                    Parent = ao.tween7,
                })

                ak:AddToRegistry(ao.tween17, {
                    BackgroundColor3 = 'MainColor',
                    BorderColor3 = outlineColorProperty,
                })

                ao.v941 = ak:CreateLabel{
                    Position = UDim2.new(0, 0, 0, 0),
                    Size = UDim2.new(1, 0, 0, 25),
                    Text = ap.Title or '',
                    FontSize = 6,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    ZIndex = 1,
                    Parent = ao.tween17,
                    RichText = true,
                }

                ak:AddToRegistry(ak:Create('TextLabel', {
                    BackgroundTransparency = 1,
                    Font = ak.Font,
                    TextColor3 = ak.AccentColor,
                    TextSize = 16,
                    TextStrokeTransparency = 0,
                    Position = UDim2.new(0, -8, 0, 0),
                    Size = UDim2.new(1, 0, 0, 25),
                    Text = ap.Version or '',
                    RichText = true,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    ZIndex = 1,
                    Parent = ao.tween17,
                }), {
                    TextColor3 = 'AccentColor',
                })

                ao.tween18 = ak:Create(frameClass, {
                    BackgroundColor3 = ak.BackgroundColor,
                    BorderColor3 = ak.OutlineColor,
                    Position = UDim2.new(0, 8, 0, 25),
                    Size = UDim2.new(1, -16, 1, -33),
                    ZIndex = 1,
                    Parent = ao.tween17,
                })

                ak:AddToRegistry(ao.tween18, {
                    BackgroundColor3 = 'BackgroundColor',
                    BorderColor3 = outlineColorProperty,
                })

                ao.tween19 = ak:Create(frameClass, {
                    BackgroundColor3 = ak.BackgroundColor,
                    BorderColor3 = Color3.new(0, 0, 0),
                    BorderMode = Enum.BorderMode.Inset,
                    Position = UDim2.new(0, 0, 0, 0),
                    Size = UDim2.new(1, 0, 1, 0),
                    ZIndex = 1,
                    Parent = ao.tween18,
                })

                ak:AddToRegistry(ao.tween19, {
                    BackgroundColor3 = 'BackgroundColor',
                })

                ao.tween20 = ak:Create('ScrollingFrame', {
                    ScrollingDirection = Enum.ScrollingDirection.X,
                    CanvasSize = UDim2.new(0, 0, 2, 0),
                    HorizontalScrollBarInset = Enum.ScrollBarInset.Always,
                    AutomaticCanvasSize = Enum.AutomaticSize.XY,
                    ScrollBarThickness = 0,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 8 - ap.TabPadding, 0, 4),
                    Size = UDim2.new(1, -10, 0, 29),
                    ZIndex = 1,
                    Parent = ao.tween19,
                })
                ao.tween21 = ak:Create('UIListLayout', {
                    Padding = UDim.new(0, ap.TabPadding),
                    FillDirection = Enum.FillDirection.Horizontal,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Parent = ao.tween20,
                })

                ak:Create('UIPadding', {
                    PaddingTop = UDim.new(0, 1),
                    Parent = ao.tween20,
                })
                ak:Create(frameClass, {
                    BackgroundColor3 = ak.BackgroundColor,
                    BorderColor3 = ak.OutlineColor,
                    Size = UDim2.new(0, 0, 0, 0),
                    LayoutOrder = -1,
                    BackgroundTransparency = 1,
                    ZIndex = 1,
                    Parent = ao.tween20,
                })
                ak:Create(frameClass, {
                    BackgroundColor3 = ak.BackgroundColor,
                    BorderColor3 = ak.OutlineColor,
                    Size = UDim2.new(0, 0, 0, 0),
                    LayoutOrder = 9999999,
                    BackgroundTransparency = 1,
                    ZIndex = 1,
                    Parent = ao.tween20,
                })

                ao.tween22 = ak:Create(frameClass, {
                    BackgroundColor3 = ak.MainColor,
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Position = UDim2.new(0, 8, 0, 38),
                    Size = UDim2.new(1, -16, 1, -47),
                    ZIndex = 2,
                    Parent = ao.tween19,
                })

                ak:AddToRegistry(ak:Create(frameClass, {
                    BackgroundColor3 = ak.MainColor,
                    BorderColor3 = ak.OutlineColor,
                    BorderSizePixel = 2,
                    Position = UDim2.new(0, 8, 0, 38),
                    Size = UDim2.new(1, -16, 1, -47),
                    ZIndex = 1,
                    Parent = ao.tween19,
                }), {
                    BackgroundColor3 = 'MainColor',
                    BorderColor3 = outlineColorProperty,
                })
                ak:AddToRegistry(ao.tween22, {
                    BackgroundColor3 = 'MainColor',
                })

                ao.str100 = 'SetWindowTitle'
                ao.window.SetWindowTitle = (function(at)
                    return function(au, av)
                        at.Text = av
                    end
                end)(ao.v941)
                ao.str101 = 'AddTab'
                ao.window.AddTab = am.createCallback25(ao.window, ao.tween20, ao.tween21, ao.tween22)
                ao.tween11 = ak:Create('TextButton', {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 0, 0, 0),
                    Visible = true,
                    Text = '',
                    Modal = false,
                    Parent = ag,
                })
                ao.v857 = am.createCallback72(af, ai, ac, ao.tween7, ag, ah, a, aa, ao.tween11, aj, ak)

                am.createCallback72(af, ai, ac, ao.tween7, ag, ah, a, aa, ao.tween11, aj, ak)()

                if ak.IsMobile then
                    ao.tween12 = ak:Create(frameClass, {
                        BorderColor3 = Color3.new(0, 0, 0),
                        Position = UDim2.new(0.008, 0, 0.018, 0),
                        Size = UDim2.new(0, 77, 0, 30),
                        ZIndex = 200,
                        Visible = true,
                        Parent = ag,
                    })
                    ao.tween13 = ak:Create(frameClass, {
                        BackgroundColor3 = ak.MainColor,
                        BorderColor3 = ak.AccentColor,
                        BorderMode = Enum.BorderMode.Inset,
                        Size = UDim2.new(1, 0, 1, 0),
                        ZIndex = 201,
                        Parent = ao.tween12,
                    })

                    ak:AddToRegistry(ao.tween13, {
                        BorderColor3 = 'AccentColor',
                    })

                    ao.tween14 = ak:Create(frameClass, {
                        BackgroundColor3 = Color3.new(1, 1, 1),
                        BorderSizePixel = 0,
                        Position = UDim2.new(0, 1, 0, 1),
                        Size = UDim2.new(1, -2, 1, -2),
                        ZIndex = 202,
                        Parent = ao.tween13,
                    })
                    ao.v858 = ak
                    ao.create2 = ak.Create
                    ao.tbl106 = {}
                    ao.colorSequence4 = ColorSequence.new
                    ao.tbl107 = {}
                    ao.new14 = ColorSequenceKeypoint.new
                    ao.v859 = ak
                    ao.getDarkerColor = ak.GetDarkerColor
                    ao.mainColor = ak.MainColor
                    ao.v860 = table.pack(ao.getDarkerColor(ao.v859, ao.mainColor))
                    ao.v889 = ao.new14(0, table.unpack(ao.v860, 1, ao.v860.n))
                    ao.new15 = ColorSequenceKeypoint.new
                    ao.mainColor2 = ak.MainColor
                    ao.v890 = table.pack(ao.new15(1, ao.mainColor2))

                    do
                        local at = table.pack(ao.v889, table.unpack(ao.v890, 1, ao.v890.n))

                        table.move(at, 1, at.n, 1, ao.tbl107)
                    end

                    ao.tbl106.Color = ao.colorSequence4(ao.tbl107)
                    ao.tbl106.Rotation = -90
                    ao.tbl106.Parent = ao.tween14

                    ak:AddToRegistry(ao.create2(ao.v858, 'UIGradient', ao.tbl106), {
                        Color = CommonCallbacks.createMainColorGradientUpdater(ak),
                    })

                    ao.tween15 = ak:Create('TextButton', {
                        Position = UDim2.new(0, 5, 0, 0),
                        Size = UDim2.new(1, -4, 1, 0),
                        BackgroundTransparency = 1,
                        Font = ak.Font,
                        Text = 'Toggle UI',
                        TextColor3 = ak.FontColor,
                        TextSize = 14,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextStrokeTransparency = 0,
                        ZIndex = 203,
                        Parent = ao.tween14,
                    })

                    ak:MakeDraggableUsingParent(ao.tween15, ao.tween12)
                    ao.tween15.MouseButton1Down:Connect(function()
                        ak:Toggle()
                    end)

                    ao.tween8 = ak:Create(frameClass, {
                        BorderColor3 = Color3.new(0, 0, 0),
                        Position = UDim2.new(0.008, 0, 0.075, 0),
                        Size = UDim2.new(0, 77, 0, 30),
                        ZIndex = 200,
                        Visible = true,
                        Parent = ag,
                    })
                    ao.tween16 = ak:Create(frameClass, {
                        BackgroundColor3 = ak.MainColor,
                        BorderColor3 = ak.AccentColor,
                        BorderMode = Enum.BorderMode.Inset,
                        Size = UDim2.new(1, 0, 1, 0),
                        ZIndex = 201,
                        Parent = ao.tween8,
                    })

                    ak:AddToRegistry(ao.tween16, {
                        BorderColor3 = 'AccentColor',
                    })

                    ao.tween9 = ak:Create(frameClass, {
                        BackgroundColor3 = Color3.new(1, 1, 1),
                        BorderSizePixel = 0,
                        Position = UDim2.new(0, 1, 0, 1),
                        Size = UDim2.new(1, -2, 1, -2),
                        ZIndex = 202,
                        Parent = ao.tween16,
                    })
                    ao.v913 = ak
                    ao.create3 = ak.Create
                    ao.tbl108 = {}
                    ao.colorSequence5 = ColorSequence.new
                    ao.tbl109 = {}
                    ao.new16 = ColorSequenceKeypoint.new
                    ao.v914 = ak
                    ao.getDarkerColor2 = ak.GetDarkerColor
                    ao.mainColor3 = ak.MainColor
                    ao.v915 = table.pack(ao.getDarkerColor2(ao.v914, ao.mainColor3))
                    ao.v939 = ao.new16(0, table.unpack(ao.v915, 1, ao.v915.n))
                    ao.new17 = ColorSequenceKeypoint.new
                    ao.mainColor4 = ak.MainColor
                    ao.v940 = table.pack(ao.new17(1, ao.mainColor4))

                    do
                        local at = table.pack(ao.v939, table.unpack(ao.v940, 1, ao.v940.n))

                        table.move(at, 1, at.n, 1, ao.tbl109)
                    end

                    ao.tbl108.Color = ao.colorSequence5(ao.tbl109)
                    ao.tbl108.Rotation = -90
                    ao.tbl108.Parent = ao.tween9

                    ak:AddToRegistry(ao.create3(ao.v913, 'UIGradient', ao.tbl108), {
                        Color = CommonCallbacks.createMainColorGradientUpdater(ak),
                    })

                    ao.tween10 = ak:Create('TextButton', {
                        Position = UDim2.new(0, 5, 0, 0),
                        Size = UDim2.new(1, -4, 1, 0),
                        BackgroundTransparency = 1,
                        Font = ak.Font,
                        Text = 'Lock UI',
                        TextColor3 = ak.FontColor,
                        TextSize = 14,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextStrokeTransparency = 0,
                        ZIndex = 203,
                        Parent = ao.tween9,
                    })

                    ak:MakeDraggableUsingParent(ao.tween10, ao.tween8)
                    ao.tween10.MouseButton1Down:Connect(am.createCallback234(ao.tween10))
                end
            end
            if ap.AutoShow then
                task.spawn(ak.Toggle)
            end

            ao.window.Holder = ao.tween7
            ak.Window = ao.window

            return ao.window
        end
    end,
    createKeyPicker = function(a, aa, ac, af)
        return function(ag, ah, ai)
            local aj, ak = ag, ag.TextLabel

            ai.Default = ai.Default or '...'
            ai.Mode = ai.Mode or 'Always'

            if ai.Modes and not table.find(ai.Modes, ai.Mode) then
                ai.Mode = ai.Modes[1] or 'Toggle'
            end

            local al = {
                Value = ai.Default,
                Toggled = false,
                Mode = ai.Mode,
                Type = 'KeyPicker',
                Callback = ai.Callback or noop,
                ChangedCallback = ai.ChangedCallback or noop,
                NoUI = ai.NoUI,
                SyncToggleState = ai.SyncToggleState or false,
                Parent = aj,
                Connections = {},
                Idx = ah,
            }

            if al.SyncToggleState then
                ai.Modes = {
                    'Toggle',
                }
                ai.Mode = 'Toggle'
            end

            local am = af:Create('Frame', {
                BackgroundColor3 = Color3.new(0, 0, 0),
                BorderColor3 = Color3.new(0, 0, 0),
                Size = UDim2.new(0, 28, 0, 15),
                ZIndex = 6,
                Parent = ak,
            })
            local an = af:Create('Frame', {
                BackgroundColor3 = af.BackgroundColor,
                BorderColor3 = af.OutlineColor,
                BorderMode = Enum.BorderMode.Inset,
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 7,
                Parent = am,
            })

            af:AddToRegistry(an, {
                BackgroundColor3 = 'BackgroundColor',
                BorderColor3 = 'OutlineColor',
            })

            local ao, ap, aq, ar = af:CreateLabel{
                Size = UDim2.new(1, 0, 1, 0),
                TextSize = 13,
                Text = ai.Default,
                TextWrapped = true,
                ZIndex = 8,
                Parent = an,
            }, af:CreateLabel({
                TextXAlignment = Enum.TextXAlignment.Left,
                Size = UDim2.new(1, 0, 0, 18),
                TextSize = 13,
                Visible = false,
                ZIndex = 110,
                Parent = af.KeybindContainer,
            }, true), ai.Modes or {
                'Always',
                'Toggle',
                'Hold',
            }, af:AddContextMenu(am)

            function al.SetModePickerVisibility(as, at)
                if at then
                    ar:Show()
                else
                    ar:Hide()
                end
            end

            local as = {}

            for at, au in aq do
                local av

                av = ar:AddOption(au, function()
                    al.Mode = au
                    av.TextColor3 = af.AccentColor

                    for ax, ay in as do
                        if ay ~= av then
                            ay.TextColor3 = ax == al.Mode and af.AccentColor or af.FontColor
                        end
                    end

                    af:AttemptSave()
                end)

                av:GetPropertyChangedSignal'TextColor3':Connect(function()
                    if au == al.Mode then
                        av.TextColor3 = af.AccentColor
                    else
                        av.TextColor3 = af.FontColor
                    end
                end)

                as[au] = av
            end

            ar:AddOption('Copy Flag', function()
                pcall(setclipboard, al.Idx)
                task.wait()
                af:Notify('Copied flag to clipboard!', 2)
                ar:Hide()
            end)

            for at, au in as do
                au.TextColor3 = at == al.Mode and af.AccentColor or af.FontColor
            end

            local at = function(at)
                local au = al.Mode

                au = au ~= 'Always' and al.Override and 'Override' or au
                ap.Text = string.format('[%s] %s (%s)', al.Value, ai.Text, au)
                ap.Visible = true
                ap.TextColor3 = at and af.AccentColor or af.FontColor
                af.RegistryMap[ap].Properties.TextColor3 = at and 'AccentColor' or 'FontColor'
            end

            function al.Update(au)
                if not al.NoUI then
                    local av, ax = af.KeypickerListMode, al:GetState()

                    if av == 'Active' and al.Parent.Type == 'Toggle' and (not ax or not al.Parent.Value) then
                        ap.Visible = false
                    elseif av == 'Toggled' and al.Parent.Type == 'Toggle' and not al.Parent.Value then
                        ap.Visible = false
                    else
                        at(ax)
                    end
                else
                    ap.Visible = false
                end

                local av, ax = 0, 0

                for ay, az in next, af.KeybindContainer:GetChildren()do
                    if az:IsA'TextLabel' and az.Visible then
                        av = av + 18

                        if az.TextBounds.X > ax then
                            ax = az.TextBounds.X
                        end
                    end
                end

                af.KeybindFrame.Size = UDim2.new(0, math.max(ax + 10, 210), 0, av + 23)
                af.KeybindFrame.Visible = af.KeypickerListVisible and (av ~= 0)
            end
            function al.OverrideState(au, av)
                if au.Override == av then
                    return
                end

                au.Override = av
                al.Toggled = false

                al:Update()
            end

            local au, av, ax, ay, az = aa.IsMouseButtonPressed, aa.IsKeyDown, Enum.UserInputType.MouseButton1, Enum.UserInputType.MouseButton2, Enum.KeyCode

            function al.GetState(aA)
                local aB = al.Mode

                if aB == 'Always' then
                    return true
                end

                local aC = al.Value

                if aC == '...' then
                    return false
                end

                local aD

                if aB == 'Hold' then
                    if aC == 'MB1' or aC == 'MB2' then
                        aD = aC == 'MB1' and au(aa, ax) or aC == 'MB2' and au(aa, ay)
                    else
                        aD = av(aa, az[aC])
                    end
                else
                    aD = al.Toggled
                end
                if aD and aA.Override then
                    al:OverrideState(false)
                end

                return aD or aA.Override
            end
            function al.SetValue(aA, aB)
                local aC, aD = aB[1], aB[2]

                ao.Text = aC
                al.Value, al.Mode = aC, aD

                for aE, aF in as do
                    aF.TextColor3 = aE == al.Mode and af.AccentColor or af.FontColor
                end

                al:Update()
            end
            function al.OnClick(aA, aB)
                al.Clicked = aB
            end
            function al.OnChanged(aA, aB)
                al.Changed = aB

                aB(al.Value)
            end

            if aj.Addons then
                table.insert(aj.Addons, al)
            end

            function al.DoClick(aA)
                if al.Override then
                    al.Override = false
                    al.Toggled = false
                end
                if aj.Type == 'Toggle' and al.SyncToggleState then
                    aj:SetValue(not aj.Value)
                end

                af:SafeCallback(al.Callback, al.Toggled)
                af:SafeCallback(al.Clicked, al.Toggled)
            end
            function al.SetupConnection(aA, aB)
                table.insert(aA.Connections, aB)
                af:GiveSignal(aB)
            end

            local aA, aB = false, false

            function al.Remove(aC)
                if aB then
                    return
                end

                aB = true
                a[ah] = nil
                aA = false

                for aD, aE in al.Connections do
                    aE:Disconnect()
                end

                al:SetModePickerVisibility(false)
                ar.Container:Destroy()
                table.clear(al)
                am:Destroy()
                ap:Destroy()
            end

            local aC = {
                [Enum.KeyCode.Escape] = true,
                [Enum.KeyCode.Backspace] = true,
            }

            am.InputBegan:Connect(function(aD)
                if not aB and not aA and aD.UserInputType == Enum.UserInputType.MouseButton1 and not af:MouseIsOverOpenedFrame() then
                    aA = true
                    ao.Text = ''

                    local aE = ''

                    task.spawn(function()
                        while aA do
                            if aE == '...' then
                                aE = ''
                            end

                            aE = aE .. '.'
                            ao.Text = aE

                            wait(0.4)
                        end
                    end)
                    wait(0.2)

                    if not aA then
                        return
                    end

                    local aF

                    aF = aa.InputBegan:Connect(function(aG)
                        local aH

                        if aG.UserInputType == Enum.UserInputType.Keyboard then
                            aH = aC[aG.KeyCode] and '...' or aG.KeyCode.Name
                        elseif aG.UserInputType == Enum.UserInputType.MouseButton1 then
                            aH = 'MB1'
                        elseif aG.UserInputType == Enum.UserInputType.MouseButton2 then
                            aH = 'MB2'
                        end

                        aA = false
                        ao.Text = aH
                        al.Value = aH

                        af:SafeCallback(al.ChangedCallback, aG.KeyCode or aG.UserInputType)
                        af:SafeCallback(al.Changed, aG.KeyCode or aG.UserInputType)
                        af:AttemptSave()
                        aF:Disconnect()
                    end)

                    al:SetupConnection(aF)
                end
            end)
            al:SetupConnection(aa.InputBegan:Connect(function(aD, aE)
                if not aA and not aE then
                    if al.Mode == 'Toggle' then
                        local aF = al.Value

                        if aF == 'MB1' or aF == 'MB2' then
                            if aF == 'MB1' and aD.UserInputType == Enum.UserInputType.MouseButton1 or aF == 'MB2' and aD.UserInputType == Enum.UserInputType.MouseButton2 then
                                al.Toggled = not al.Toggled

                                al:DoClick()
                            end
                        elseif aD.UserInputType == Enum.UserInputType.Keyboard then
                            if aD.KeyCode.Name == aF then
                                al.Toggled = not al.Toggled

                                al:DoClick()
                            end
                        end
                    end

                    al:Update()
                end
            end))
            al:SetupConnection(aa.InputEnded:Connect(function(aD)
                if not aA then
                    al:Update()
                end
            end))
            al:Update()

            a[ah] = al

            return ag
        end
    end,
}

CommonCallbacks.createMainColorGradientUpdater = Builders.createMainColorGradientUpdater
CommonCallbacks.createWindowDragHandler = Builders.createWindowDragHandler
CommonCallbacks.createSaturationValueDragHandler = Builders.createSaturationValueDragHandler
CommonCallbacks.createHueDragHandler = Builders.createHueDragHandler

-- ─────────────────────────────────────────────────────────────────────────
--  Extra element factories (verbatim from the source)
-- ─────────────────────────────────────────────────────────────────────────
local am = {}

-- (source lines 22775-22838)
function am.createTextLabel(az, aA)
    return function(aB, aC, aD)
        local aE = aB.Container
        local aF = az:CreateLabel{
            Size = UDim2.new(1, -4, 0, 15),
            TextSize = 14,
            Text = aC,
            TextWrapped = aD or false,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 5,
            Parent = aE,
            RichText = true,
        }

        if aD then
            local aG = select(2, az:GetTextBounds(aC, az.Font, 14, Vector2.new(aF.AbsoluteSize.X, math.huge)))

            aF.Size = UDim2.new(1, -4, 0, aG)
        else
            az:Create('UIListLayout', {
                Padding = UDim.new(0, 4),
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = aF,
            })
        end

        local aG, aH = {}, {
            TextLabel = aF,
            Container = aE,
        }

        function aH.SetText(aI, b)
            aF.Text = b

            if aD then
                local c = select(2, az:GetTextBounds(b, az.Font, 14, Vector2.new(aF.AbsoluteSize.X, math.huge)))

                aF.Size = UDim2.new(1, -4, 0, c)
            end

            aB:Resize()
        end
        function aH.Remove(aI)
            for b, c in aG do
                c:Destroy()
            end

            aF:Destroy()
            table.clear(aH)
            aB:Resize()
        end

        if not aD then
            setmetatable(aH, aA)
        end

        table.insert(aG, aB:AddBlank(5))
        aB:Resize()

        return aH
    end
end

-- (source lines 23113-23183)
function am.createCallback124(az)
    return function(aA)
        local aB, aC, aD, aE = aA.Container, {
            Type = 'Divider',
        }, {}, aA.AddBlank
        local aF = table.pack(aE(aA, 2))

        do
            local aG = table.pack(table.unpack(aF, 1, aF.n))

            table.move(aG, 1, aG.n, 1, aD)
        end

        local aG = az:Create(aj, {
            BackgroundColor3 = Color3.new(0, 0, 0),
            BorderColor3 = Color3.new(0, 0, 0),
            Size = UDim2.new(1, -4, 0, 5),
            ZIndex = 5,
            Parent = aB,
        })
        local aH = az:Create(aj, {
            BackgroundColor3 = az.MainColor,
            BorderColor3 = az.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 6,
            Parent = aG,
        })

        az:AddToRegistry(aG, {
            BorderColor3 = 'Black',
        })
        az:AddToRegistry(aH, {
            BackgroundColor3 = 'MainColor',
            BorderColor3 = ak,
        })

        local aI, b = table.insert, aA.AddBlank

        aI(aD, b(aA, 9))
        aA:Resize()

        aC.Remove = function()
            local c = (function(c, ...)
                return createPairIterator(coroutine.wrap, c, ...)
            end)(coroutine.yield, aD, nil, nil)
            local e, g, j = c()

            if e then
                local k = j

                while true do
                    k:Destroy()

                    local m, n, o = c()

                    if m then
                        k = o
                    else
                        break
                    end
                end
            end

            aG:Destroy()
            aA:Resize()
        end

        return aC
    end
end

-- (source lines 23741-23745)
function am.createEventDispatcher(az)
    return function(aA, aB, ...)
        return az[aB](...)
    end
end

-- (source lines 24074-24086)
function am.createBlankControlFactory(az)
    return function(aA, aB, aC)
        local aD = aA.Container

        return az:Create(aj, {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, aB),
            Visible = typeof(aC) ~= 'boolean' and true or aC,
            ZIndex = 1,
            Parent = aD,
        })
    end
end

-- (source lines 25617-25810)
function am.createTextInput(az, aA, aB)
    return function(aC, aD, aE)
        assert(aE.Text, 'AddInput: Missing `Text` string.')
        assert(aE.ClearTextOnFocus == nil, 'do not use ClearTextOnFocus, use Clear instead')

        local aF, aG = {}, {
            Value = aE.Default or '',
            Numeric = aE.Numeric or false,
            Finished = aE.Finished or false,
            Type = 'Input',
            Callback = aE.Callback or noop,
            Idx = aD,
        }

        aE.Clear = aE.Clear ~= false

        local aH = aC.Container
        local aI = aB:CreateLabel{
            Size = UDim2.new(1, 0, 0, 15),
            TextSize = 14,
            Text = aE.Text,
            TextXAlignment = Enum.TextXAlignment[aE.Center and 'Center' or 'Left'],
            ZIndex = 5,
            Parent = aH,
        }

        table.insert(aF, aI)
        table.insert(aF, aC:AddBlank(1))

        local b = aB:Create(aj, {
            BackgroundColor3 = Color3.new(0, 0, 0),
            BorderColor3 = Color3.new(0, 0, 0),
            Size = UDim2.new(1, -4, 0, 20),
            ZIndex = 5,
            Parent = aH,
        })
        local c = aB:Create(aj, {
            BackgroundColor3 = aB.MainColor,
            BorderColor3 = aB.OutlineColor,
            BorderMode = Enum.BorderMode.Inset,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 6,
            Parent = b,
        })

        aB:AddToRegistry(c, {
            BackgroundColor3 = 'MainColor',
            BorderColor3 = ak,
        })
        aB:OnHighlight(b, b, {BorderColor3 = ak}, {
            BorderColor3 = 'Black',
        })

        if typeof(aE.Tooltip) == 'string' then
            aB:AddToolTip(aE.Tooltip, b)
        end

        aB:Create('UIGradient', {
            Color = ColorSequence.new{
                ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(212, 212, 212)),
            },
            Rotation = 90,
            Parent = c,
        })

        local e = aB:Create(aj, {
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Position = UDim2.new(0, 5, 0, 0),
            Size = UDim2.new(1, -5, 1, 0),
            ZIndex = 7,
            Parent = c,
        })
        local g = aB:Create('TextBox', {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.fromScale(5, 1),
            Font = aB.Font,
            PlaceholderColor3 = Color3.fromRGB(190, 190, 190),
            PlaceholderText = aE.Placeholder or '',
            Text = aE.Default or '',
            TextColor3 = aB.FontColor,
            TextSize = 14,
            TextStrokeTransparency = 0,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = aE.Clear,
            ZIndex = 7,
            Parent = e,
        })

        aB:ApplyTextStroke(g)

        function aG.SetValue(j, k)
            k = tostring(k or '')

            if aE.MaxLength and #k > aE.MaxLength then
                k = k:sub(1, aE.MaxLength)
            end
            if aG.Numeric and k:len() > 0 and not tonumber(k) then
                k = aG.Value
            end

            aG.Value = k
            g.Text = k

            aB:SafeCallback(aG.Callback, k)
            aB:SafeCallback(aG.Changed, k)
        end
        function aG.Remove(j)
            for k, m in aF do
                m:Destroy()
            end

            az[aD] = nil

            b:Destroy()
            table.clear(aG)
            aC:Resize()
        end

        if aG.Finished then
            g.FocusLost:Connect(function()
                aG:SetValue(g.Text)
                aB:AttemptSave()
            end)
        else
            g:GetPropertyChangedSignal'Text':Connect(function()
                aG:SetValue(g.Text)
                aB:AttemptSave()
            end)
        end

        local function updateScrollPosition()
            local j, k = 2, e.AbsoluteSize.X

            if not g:IsFocused() or g.TextBounds.X <= k - 2 * j then
                g.Position = UDim2.new(0, j, 0, 0)

                return
            end

            local m = g.CursorPosition

            if m == -1 then
                return
            end

            local n = string.sub(g.Text, 1, m - 1)
            local o = aA:GetTextSize(n, g.TextSize, g.Font, Vector2.new(math.huge, math.huge)).X
            local p = g.Position.X.Offset + o

            if p < j then
                g.Position = UDim2.fromOffset(j - o, 0)
            elseif p > k - j - 1 then
                g.Position = UDim2.fromOffset(k - o - j - 1, 0)
            end
        end

        task.spawn(updateScrollPosition)
        g:GetPropertyChangedSignal'Text':Connect(updateScrollPosition)
        g:GetPropertyChangedSignal'CursorPosition':Connect(updateScrollPosition)
        g.FocusLost:Connect(updateScrollPosition)
        g.Focused:Connect(updateScrollPosition)

        if aB.FlagCopying then
            local j = aB:AddContextMenu(b)

            j:AddOption('Copy Flag', function()
                pcall(setclipboard, aG.Idx)
                task.wait()
                aB:Notify('Copied flag to clipboard!', 2)
                j:Hide()
            end)
        end

        aB:AddToRegistry(g, {
            TextColor3 = 'FontColor',
        })

        function aG.OnChanged(j, k)
            aG.Changed = k

            k(aG.Value)
        end

        table.insert(aF, aC:AddBlank(5))
        aC:Resize()

        az[aD] = aG

        return aG
    end
end


-- ─────────────────────────────────────────────────────────────────────────
--  Services
-- ─────────────────────────────────────────────────────────────────────────
local cloneref = cloneref or function(x)
    return x
end

local UserInputService = cloneref(game:GetService'UserInputService')
local TextService = cloneref(game:GetService'TextService')
local CoreGui = cloneref(game:GetService'CoreGui')
local Teams = cloneref(game:GetService'Teams')
local Players = cloneref(game:GetService'Players')
local RunService = cloneref(game:GetService'RunService')
local TweenService = cloneref(game:GetService'TweenService')
local ContextActionService = cloneref(game:GetService'ContextActionService')
local RenderStepped = RunService.RenderStepped
local Mouse = cloneref(Players.LocalPlayer:GetMouse())

local protectGui = protectgui or (syn and syn.protect_gui) or noop

local Toggles = {}
local Options = {}

-- ─────────────────────────────────────────────────────────────────────────
--  ScreenGui + sword viewport (menu background) + screen effects
-- ─────────────────────────────────────────────────────────────────────────
local ScreenGui = Instance.new'ScreenGui'

protectGui(ScreenGui)

ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
ScreenGui.Parent = CoreGui
ScreenGui.DisplayOrder = 20

local SwordGui = game:GetObjects'rbxassetid://93615626116769'[1]
local BlurEffect = Instance.new'BlurEffect'
local ColorCorrectionEffect = Instance.new'ColorCorrectionEffect'

BlurEffect.Parent = workspace.CurrentCamera
ColorCorrectionEffect.Parent = workspace.CurrentCamera
SwordGui.DisplayOrder = 2
SwordGui.Enabled = false
ColorCorrectionEffect.Enabled = false
BlurEffect.Enabled = false
SwordGui.Parent = CoreGui

getgenv().Toggles = Toggles
getgenv().Options = Options

-- ─────────────────────────────────────────────────────────────────────────
--  Library table
-- ─────────────────────────────────────────────────────────────────────────
local Library = {
    Registry = {},
    RegistryMap = {},
    HudRegistry = {},
    FontColor = Color3.fromRGB(255, 255, 255),
    MainColor = Color3.fromRGB(24, 24, 24),
    BackgroundColor = Color3.fromRGB(14, 14, 14),
    AccentColor = Color3.fromRGB(71, 119, 182),
    OutlineColor = Color3.fromRGB(31, 31, 31),
    RiskColor = Color3.fromRGB(255, 0, 0),
    Contrast = 0,
    Saturation = 0,
    Brightness = 0,
    ItemType = 'Unnamed Enhancements',
    BackColor = Color3.new(),
    SwordColor = Color3.fromRGB(255, 255, 255),
    SwordMaterial = 'Neon',
    SwordTransparency = 0,
    SwordReflectance = 0,
    SwordSpeed = 0.15,
    BlurSize = 15,
    Black = Color3.new(0, 0, 0),
    Font = Enum.Font.RobotoMono,
    OpenedFrames = {},
    DependencyBoxes = {},
    NotificationStyle = {
        Transparency = 0,
        BarSide = 'Left',
    },
    KeypickerListVisible = true,
    KeypickerListMode = 'All',
    Events = {},
    Signals = {},
    ScreenGui = ScreenGui,
    ActiveTab = nil,
    Toggled = false,
    MinSize = Vector2.new(550, 300),
    IsMobile = false,
    DevicePlatform = Enum.Platform.None,
    IsDragging = false,
    CanDrag = true,
    CantDragForced = false,
    BlockInput = false,
    NotificationsDisabled = false,
    ShowToggleFrameInKeybinds = false,
    TotalTabs = 0,
}

pcall(function()
    Library.DevicePlatform = UserInputService:GetPlatform()
end)

Library.IsMobile = Library.DevicePlatform == Enum.Platform.Android or Library.DevicePlatform == Enum.Platform.IOS

if Library.IsMobile then
    Library.MinSize = Vector2.new(550, 200)
end

local LabelMeta = {}
local GroupboxMeta = {}

-- default (silent) logger the library uses for warnings
local function libraryWarn(message, a, b)
    if a == nil and b == nil then
        warn('[Unnamed Enhancements] ' .. tostring(message))
    end
end

-- core methods: Create, AddToRegistry, Notify, MakeDraggable, SetTheme …
Builders.initializeLibrary(ScreenGui, Library, CoreGui, libraryWarn, Players, RunService, TextService, UserInputService, GroupboxMeta, Teams, ContextActionService, SwordGui, Mouse, BlurEffect, ColorCorrectionEffect, RenderStepped, protectGui)()

-- ─────────────────────────────────────────────────────────────────────────
--  Element mixins (AddToggle / AddSlider / AddDropdown …)
-- ─────────────────────────────────────────────────────────────────────────
local LabelMixin = {
    AddColorPicker = Builders.createColorPicker(Options, UserInputService, RenderStepped, Mouse, ScreenGui, Library),
    AddKeyPicker = Builders.createKeyPicker(Options, UserInputService, ScreenGui, Library),
}

LabelMeta.__index = LabelMixin
LabelMeta.__namecall = am.createEventDispatcher(LabelMixin)

local GroupboxMixin = {
    AddBlank = am.createBlankControlFactory(Library),
    AddLabel = am.createTextLabel(Library, LabelMeta),
    AddButton = Builders.createButton(Library),
    AddFrame = Builders.createFrame(Library),
    AddDivider = am.createCallback124(Library),
    AddInput = am.createTextInput(Options, TextService, Library),
}

GroupboxMixin.AddToggle = Builders.createToggle(RunService, Toggles, Library, LabelMeta)
GroupboxMixin.AddSlider = Builders.createSlider(Options, UserInputService, TweenService, RenderStepped, Mouse, Library, GroupboxMixin)
GroupboxMixin.AddDropdown = Builders.createDropdown(Options, UserInputService, Mouse, ScreenGui, Library)
GroupboxMixin.AddDependencyBox = Builders.createDependencyBox(Library, GroupboxMeta)

GroupboxMeta.__index = GroupboxMixin
GroupboxMeta.__namecall = am.createEventDispatcher(GroupboxMixin)

-- ─────────────────────────────────────────────────────────────────────────
--  Notification area
-- ─────────────────────────────────────────────────────────────────────────
Library.NotificationAreaHolder = Library:Create('Frame', {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 0, 0, 39),
    Size = UDim2.new(0, 2560, 0, 200),
    ZIndex = 100,
    Parent = ScreenGui,
})
Library.NotificationArea = Library:Create('Frame', {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 0, 0, 1),
    Size = UDim2.new(1, 0, 1, 0),
    ZIndex = 100,
    Parent = Library.NotificationAreaHolder,
})

Library:Create('UIListLayout', {
    Padding = UDim.new(0, 4),
    FillDirection = Enum.FillDirection.Vertical,
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = Library.NotificationArea,
})

-- ─────────────────────────────────────────────────────────────────────────
--  Watermark
-- ─────────────────────────────────────────────────────────────────────────
local WatermarkOuter = Library:Create('Frame', {
    BorderColor3 = Color3.new(0, 0, 0),
    Position = UDim2.new(0, 100, 0, -25),
    Size = UDim2.new(0, 213, 0, 20),
    ZIndex = 200,
    Visible = false,
    Parent = ScreenGui,
})
local WatermarkInner = Library:Create('Frame', {
    BackgroundColor3 = Library.MainColor,
    BorderColor3 = Library.AccentColor,
    BorderMode = Enum.BorderMode.Inset,
    Size = UDim2.new(1, 0, 1, 0),
    ZIndex = 201,
    Parent = WatermarkOuter,
})

Library:AddToRegistry(WatermarkInner, {
    BorderColor3 = 'AccentColor',
})

local WatermarkFrame = Library:Create('Frame', {
    BackgroundColor3 = Color3.new(1, 1, 1),
    BorderSizePixel = 0,
    Position = UDim2.new(0, 1, 0, 1),
    Size = UDim2.new(1, -2, 1, -2),
    ZIndex = 202,
    Parent = WatermarkInner,
})

Library:AddToRegistry(Library:Create('UIGradient', {
    Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Library:GetDarkerColor(Library.MainColor)),
        ColorSequenceKeypoint.new(1, Library.MainColor),
    },
    Rotation = -90,
    Parent = WatermarkFrame,
}), {
    Color = Builders.createMainColorGradientUpdater(Library),
})

local WatermarkLabel = Library:CreateLabel{
    Position = UDim2.new(0, 5, 0, 0),
    Size = UDim2.new(1, -4, 1, 0),
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 203,
    Parent = WatermarkFrame,
}

Library.Watermark = WatermarkOuter
Library.WatermarkText = WatermarkLabel

Library:MakeDraggable(Library.Watermark)

-- ─────────────────────────────────────────────────────────────────────────
--  Keybind list
-- ─────────────────────────────────────────────────────────────────────────
local KeybindOuter = Library:Create('Frame', {
    AnchorPoint = Vector2.new(0, 0.5),
    BorderColor3 = Color3.new(0, 0, 0),
    Position = UDim2.new(0, 10, 0.5, 0),
    Size = UDim2.new(0, 210, 0, 20),
    Visible = false,
    ZIndex = 100,
    Parent = ScreenGui,
})
local KeybindInner = Library:Create('Frame', {
    BackgroundColor3 = Library.MainColor,
    BorderColor3 = Library.OutlineColor,
    BorderMode = Enum.BorderMode.Inset,
    Size = UDim2.new(1, 0, 1, 0),
    ZIndex = 101,
    Parent = KeybindOuter,
})

Library:AddToRegistry(KeybindInner, {
    BackgroundColor3 = 'MainColor',
    BorderColor3 = 'OutlineColor',
}, true)
Library:AddToRegistry(KeybindOuter, {
    BackgroundColor3 = 'MainColor',
}, true)
Library:AddToRegistry(Library:Create('Frame', {
    BackgroundColor3 = Library.AccentColor,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 2),
    ZIndex = 102,
    Parent = KeybindInner,
}), {
    BackgroundColor3 = 'AccentColor',
}, true)
Library:CreateLabel{
    Size = UDim2.new(1, 0, 0, 20),
    Position = UDim2.fromOffset(5, 2),
    TextXAlignment = Enum.TextXAlignment.Center,
    Text = 'Keybinds',
    ZIndex = 104,
    Parent = KeybindInner,
}

local KeybindContainer = Library:Create('Frame', {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 1, -20),
    Position = UDim2.new(0, 0, 0, 20),
    ZIndex = 1,
    Parent = KeybindInner,
})

Library:Create('UIListLayout', {
    FillDirection = Enum.FillDirection.Vertical,
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = KeybindContainer,
})
Library:Create('UIPadding', {
    PaddingLeft = UDim.new(0, 5),
    Parent = KeybindContainer,
})

Library.KeybindFrame = KeybindOuter
Library.KeybindContainer = KeybindContainer

Library:MakeDraggable(KeybindOuter)

-- ─────────────────────────────────────────────────────────────────────────
--  Window builder
-- ─────────────────────────────────────────────────────────────────────────
Library.CreateWindow = Builders.createWindow(Options, UserInputService, RenderStepped, ContextActionService, ScreenGui, SwordGui, BlurEffect, ColorCorrectionEffect, Library, GroupboxMeta)

Library:AddToRegistry(BlurEffect, {
    Size = 'BlurSize',
})
Library:AddToRegistry(ColorCorrectionEffect, {
    Brightness = 'Brightness',
    Contrast = 'Contrast',
    Saturation = 'Saturation',
})
Library:AddToRegistry(SwordGui.ViewportFrame, {
    BackgroundColor3 = 'BackColor',
    BackgroundTransparency = 'BackTransparency',
})
Library:AddToRegistry(SwordGui.ViewportFrame.ViewportFrame, {
    ImageColor3 = 'SwordColor',
})

local SwordViewport = SwordGui.ViewportFrame.ViewportFrame

for _, swordPart in next, SwordViewport:GetChildren() do
    Library:AddToRegistry(swordPart, {
        Transparency = 'SwordTransparency',
        Reflectance = 'SwordReflectance',
        Material = 'SwordMaterial',
    })
end

-- spinning sword shown behind the menu
local currentSword
RunService.RenderStepped:Connect(function(deltaTime)
    if rivals.flag4 then
        local itemName = Library.ItemType

        if itemName == 'Unnamed Enhancements - Cracked' then
            itemName = 'Unnamed Enhancements'
        end

        local sword = SwordViewport:FindFirstChild(itemName)

        if sword == nil and itemName == 'Unnamed Enhancements' then
            sword = SwordViewport:FindFirstChild'Unnamed Enhancements - Cracked'
        end
        if sword ~= currentSword then
            if currentSword then
                currentSword.Position = Vector3.new(0, 1000, 0)
            end
            if sword then
                sword.Position = Vector3.new(0, 10, 10)
            end
            if itemName == 'Unnamed Enhancements' then
                sword.Rotation = Vector3.new(-40, 0, 0)
            end

            currentSword = sword
        end
        if currentSword then
            currentSword.CFrame = currentSword.CFrame * CFrame.Angles(0, Library.SwordSpeed / 10 * deltaTime * 60, 0)
        end
    end
end)

-- keep "Player" / "Team" dropdowns up to date
local function updatePlayerDropdowns()
    local playerNames = rivals.fn16()

    for _, option in next, Options do
        if option.Type == 'Dropdown' and option.SpecialType == 'Player' then
            option:SetValues(playerNames)
        end
    end
end

Library:GiveSignal(Players.PlayerAdded:Connect(updatePlayerDropdowns))
Library:GiveSignal(Players.PlayerRemoving:Connect(updatePlayerDropdowns))

getgenv().Library = Library
getgenv().UE_LIBRARY = true

-- ─────────────────────────────────────────────────────────────────────────
--  ThemeManager + SaveManager (the "Themes / Background / Configuration"
--  panels of the settings tab)
-- ─────────────────────────────────────────────────────────────────────────
local ThemeManagerState = {}
local SaveManagerState = {}

Builders.initializeSaveManager(Toggles, Options, SaveManagerState)()
Builders.initializeThemeManager(ThemeManagerState, Options)()
Builders.installSettingsControls(Options, ThemeManagerState, SaveManagerState)()

local ThemeManager = getgenv().ThemeManager
local SaveManager = getgenv().SaveManager

ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
ThemeManager:SetFolder'unnamed/themes'
SaveManager:SetFolder'unnamed/rivals'

ThemeManager.BuiltInThemes.Default = {
    1,
    {
        BackgroundColor = '141414',
        MainColor = '181818',
        AccentColor = '4777b6',
        OutlineColor = '1f1f1f',
        FontColor = 'ffffff',
    },
}

SaveManager:SetIgnoreIndexes{
    'INVISIBLE_IGNORE_ME_THANKS',
    'community_selected_config',
}

Library.ThemeManager = ThemeManager
Library.SaveManager = SaveManager
Library.Toggles = Toggles
Library.Options = Options

-- ─────────────────────────────────────────────────────────────────────────
--  Library:BuildSettingsTab(tab, settings)
--
--  Builds the settings tab exactly like the source script:
--      left  : [Menu | Notifications]  tabbox
--      right : Configuration groupbox
--      left  : [Themes | Background]   tabbox
--      right : community configs groupbox  (optional)
--      right : lua groupbox                (optional)
--
--  settings = {
--      CommunityConfigs = { ['name'] = '<json string>' , … },  -- optional
--      Lua = true,                                             -- optional
--  }
-- ─────────────────────────────────────────────────────────────────────────
function Library:BuildSettingsTab(tab, settings)
    settings = settings or {}

    local settingsLeftTabbox = tab:AddLeftTabbox()

    local function refreshKeyPickers()
        for _, option in next, Options do
            if option.Type == 'KeyPicker' then
                pcall(option.Update, option)
            end
        end
    end

    -- ── Menu ────────────────────────────────────────────────────────────
    local Menu = settingsLeftTabbox:AddTab'Menu'

    Menu:AddLabel'Menu bind':AddKeyPicker('MenuKeybind', {
        Default = 'RightShift',
        NoUI = true,
        Text = 'Menu keybind',
        Modes = {
            'Toggle',
        },
    })
    Menu:AddToggle('KeybindMenu', {
        Text = 'Keybind Menu',
        Default = true,
        Tooltip = 'Shows Keybinds',
        Callback = function(value)
            Library.KeypickerListVisible = value

            refreshKeyPickers()
        end,
    })
    Menu:AddSlider('KeybindMenuTransparency', {
        Text = 'Menu Transparency',
        Default = 100,
        Min = 0,
        Max = 100,
        Suffix = '%',
        Rounding = 0,
        Compact = true,
        Callback = function(value)
            local transparency, frame = 1 - value / 100, Library.KeybindFrame.Frame

            Library.KeybindFrame.Transparency = transparency
            frame.Transparency = transparency
        end,
    })
    Menu:AddDropdown('KeybindMenuValue', {
        Values = {
            'Active',
            'Toggled',
            'All',
        },
        Default = 2,
        Multi = false,
        Text = 'Keybind Menu Mode',
        Callback = function(value)
            Library.KeypickerListMode = value

            refreshKeyPickers()
        end,
    })

    -- ── Notifications ───────────────────────────────────────────────────
    local notificationArea = Library.NotificationArea
    local notificationAreaHolder = Library.NotificationAreaHolder or Library.NotificationArea
    local Notifications = settingsLeftTabbox:AddTab'Notifications'

    Notifications:AddToggle('NotificationClips', {
        Text = 'Clip Descendants',
        Default = true,
        Tooltip = 'if enabled, will hide notifications past a certain point',
    }):OnChanged(function(value)
        (notificationAreaHolder or notificationArea).ClipsDescendants = value
    end)

    local clipDependency = Notifications:AddDependencyBox()

    clipDependency:SetupDependencies{
        {
            Toggles.NotificationClips,
            true,
        },
    }
    clipDependency:AddSlider('NotificationClipsDistance', {
        Text = 'Clip Past Distance',
        Default = 200,
        Min = 100,
        Max = 1000,
        Suffix = 'px',
        Rounding = 0,
        Compact = true,
        Callback = function(value)
            notificationAreaHolder.Size = UDim2.new(0, 2560, 0, value)
        end,
    })

    local NotificationColors = Notifications:AddToggle('NotificationColors', {
        Text = 'Force Color',
        Default = false,
        Tooltip = 'forces the notification colors based on the config, not the theme',
    })
    local colorNames = {
        'Main',
        'Accent',
        'Outline',
        'Font',
    }
    local colorPickers = {}

    for index, colorName in ipairs(colorNames) do
        NotificationColors = NotificationColors:AddColorPicker('NotificationColors' .. colorName, {
            Default = Library[colorName .. 'Color'],
            Title = colorName .. ' Color',
        })
        colorPickers[index] = Options['NotificationColors' .. colorName]
    end

    local forcedColors = {}

    for index, picker in ipairs(colorPickers) do
        forcedColors[index] = picker.Value
    end

    local function getForcedColors()
        return unpack(forcedColors)
    end

    for index, picker in ipairs(colorPickers) do
        picker:OnChanged(function(value)
            forcedColors[index] = value
        end)
    end

    Toggles.NotificationColors:OnChanged(function(enabled)
        local style = Library.NotificationStyle

        if not enabled then
            style.OverrideColor = nil
        else
            style.OverrideColor = getForcedColors
        end
    end)

    local colorsDependency = Notifications:AddDependencyBox()

    colorsDependency:SetupDependencies{
        {
            Toggles.NotificationColors,
            true,
        },
    }
    colorsDependency:AddButton{
        Text = 'copy colors',
        Tooltip = 'copys the colors from your current theme',
        DoubleClick = true,
        Func = function()
            Options.NotificationColorsMain:SetValueRGB(Library.MainColor)
            Options.NotificationColorsAccent:SetValueRGB(Library.AccentColor)
            Options.NotificationColorsOutline:SetValueRGB(Library.OutlineColor)
            Options.NotificationColorsFont:SetValueRGB(Library.FontColor)
        end,
    }

    Notifications:AddSlider('NotificationPositionX', {
        Text = 'Position X',
        Default = 50,
        Min = 0,
        Max = 100,
        Suffix = '%',
        Rounding = 0,
        Compact = true,
    }):AddSlider('NotificationPositionY', {
        Text = 'Position Y',
        Default = 60,
        Min = 0,
        Max = 100,
        Suffix = '%',
        Rounding = 0,
        Compact = true,
    })
    Notifications:AddSlider('NotificationTransparency', {
        Text = 'Transparency',
        Default = 25,
        Min = 0,
        Max = 100,
        Suffix = '%',
        Rounding = 0,
        Compact = true,
    }):OnChanged(function(value)
        Library.NotificationStyle.Transparency = 1 - value / 100
    end)

    local function updateNotificationPosition()
        notificationAreaHolder.Position = UDim2.new(Options.NotificationPositionX.Value / 100, 0, Options.NotificationPositionY.Value / 100, 39)
    end

    Options.NotificationPositionX:OnChanged(updateNotificationPosition)
    Options.NotificationPositionY:OnChanged(updateNotificationPosition)

    Notifications:AddDropdown('NotificationAnchorStyle', {
        Values = {
            'Left',
            'Right',
            'Center',
        },
        Default = 3,
        Multi = false,
        Text = 'Alignment',
        Tooltip = 'how the text is positioned',
    }):OnChanged(function(value)
        Library.NotificationArea.UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment[value]

        if value == 'Center' then
            notificationAreaHolder.AnchorPoint = Vector2.new(0.5, 0)
        elseif value == 'Left' then
            notificationAreaHolder.AnchorPoint = Vector2.new(0, 0)
        elseif value == 'Right' then
            notificationAreaHolder.AnchorPoint = Vector2.new(1, 0)
        end
    end)
    Notifications:AddDropdown('NotificationBarStyle', {
        Values = {
            'Left',
            'Right',
            'Top',
            'Bottom',
        },
        Default = 4,
        Multi = false,
        Text = 'Bar Side',
    }):OnChanged(function(value)
        Library.NotificationStyle.BarSide = value
    end)
    Notifications:AddDropdown('NotificationStyleSortOrder', {
        Values = {
            'Text Length',
            'Default',
        },
        Default = 2,
        Multi = false,
        Text = 'Sort Order',
    }):OnChanged(function(value)
        notificationArea.UIListLayout.SortOrder = Enum.SortOrder[value == 'Text Length' and 'Name' or 'LayoutOrder']
    end)

    local notificationCounter = 0.5

    Notifications:AddButton('Send Notification', function()
        notificationCounter = math.max(notificationCounter % 1073741824, 0.5) * 2

        Library:Notify('test notification (' .. notificationCounter .. ')', 3)
    end)

    Library.KeypickerListMode = 'Toggled'
    Library.KeybindFrame.Visible = false
    Library.ToggleKeybind = Options.MenuKeybind

    -- ── Configuration / Themes / Background ─────────────────────────────
    pcall(function()
        SaveManager:BuildConfigSection(tab)
    end)
    pcall(function()
        ThemeManager:ApplyToTab(tab)
    end)

    -- ── community configs ───────────────────────────────────────────────
    local communityNames = {}
    local communityConfigs = settings.CommunityConfigs

    if communityConfigs then
        for name in next, communityConfigs do
            table.insert(communityNames, name)
        end

        table.sort(communityNames)

        local communityGroup = tab:AddRightGroupbox'community configs'
        local HttpService = cloneref(game:GetService'HttpService')

        communityGroup:AddDropdown('community_selected_config', {
            Values = communityNames,
            Default = 1,
            Text = 'config list',
        })
        communityGroup:AddButton('load config', function()
            local selected = Options.community_selected_config.Value
            local json = communityConfigs[selected]

            if selected and json then
                local ok, decoded = pcall(HttpService.JSONDecode, HttpService, json)

                if ok then
                    SaveManager:Load(decoded)

                    return Library:Notify(string.format('Loaded config: %q', selected))
                end

                return Library:Notify(string.format('Failed to load community config: %q', selected))
            end

            return Library:Notify(string.format('Failed to load community config: %q', selected or 'none'))
        end)
    end

    -- ── lua ─────────────────────────────────────────────────────────────
    if settings.Lua ~= false then
        local luaLabel = tab:AddRightGroupbox'lua':AddLabel'in development'

        luaLabel.TextLabel.TextXAlignment = Enum.TextXAlignment.Center
        luaLabel.TextLabel.TextTransparency = 0.5
    end
end

return Library
