--[[
    Aries UI Library  (Byte_UI)
    ------------------------------------------------------------------
    UI extracted from the original script and hardened (see CHANGES at the bottom of this comment).

    QUICK START
        local Library = loadstring(readfile("AriesUI_Library.lua"))()   -- or loadstring(game:HttpGet(URL))()
        Library.new({ Name = "User", Expiry = "Till:  Lifetime" })      -- build the window (options optional)

        local tab   = Library:Create_Tab({ name = "Main", section_name = "Automation", icon = "shield-check", section = "left" })
        local left  = tab:Create_Section("left")
        local right = tab:Create_Section("My Title", "right")

        local toggle = left:Create_Toggle({ name = "Auto Farm", flag = "AutoFarm", default = false, callback = function(v) end })
        left:Create_Slider({ name = "Speed", flag = "Speed", min = 0, max = 100, default = 50, increment = 1, suffix = "%", callback = function(v) end })
        right:Create_Dropdown({ name = "Mode", flag = "Mode", options = { "A", "B" }, default = "A", callback = function(v) end })
        right:Create_ColorPicker({ name = "Color", flag = "Color", default = Color3.fromRGB(125, 109, 247), callback = function(c) end })
        right:Create_TextBox({ name = "Name", flag = "Name", default = "", placeholder = "Enter text...", callback = function(t) end })

        toggle:Toggle(true)  toggle:GetValue()     -- controls also have SetValue/GetValue (SetColor/GetColor for colours)
        Library:Notify("Loaded", 5)                -- Library:Notify(text, duration)
        Library:SetVisible(false)                  -- hide / show (RightControl, Insert, Alt also toggle it)
        Library.Flags.AutoFarm                     -- live values, auto-saved to  Aries/<GameId>.lua
        Library:Destroy()

    Needs an executor with writefile/readfile/isfile/isfolder/makefolder/listfiles/delfile and game:HttpGet (Lucide icons).

    CHANGES vs. the original script's UI
        * content columns scroll (they used to run out of the window)         * search no longer breaks on ( [ % and finds every option
        * toggles without a flag / sliders with decimals / empty dropdowns work * Color3 flags no longer break config saving
        * saving is debounced, corrupted config files are survived               * every input handler is disconnected on Destroy / re-build
        * popups (keybind, dropdown, colour) close on outside click / tab switch / scroll and stay on screen
        * dropdown close/open race fixed, long dropdowns scroll                   * tab highlight no longer goes grey after hovering other tabs
        * Notify stacks instead of overlapping and honours the duration         * mobile button anchored on screen, no double toggle
        * presets: active preset is restored after relaunch, edits are never lost, names sanitised, list scrolls, panel stays on screen
        * binding a key no longer toggles the feature, hold-keybinds release on alt-tab
        * leftover texts from the original script ("Auto Parry", "Blatant", ...) removed
]]

repeat task.wait() until game:IsLoaded()

local ConfigFolder = "Aries"   -- folder used for saved flags & presets

local Players = game:GetService("Players")
local Player = Players.LocalPlayer
while not Player do
    task.wait()
    Player = Players.LocalPlayer
end
local playerGui = Player:WaitForChild("PlayerGui")
local RealUserInputService = game:GetService("UserInputService")

-- Instance.new that never aborts the whole build when a class does not exist on this client
-- (e.g. UIShadow on older versions): a harmless stand-in absorbs the property writes instead.
local RealInstance = Instance
local Instance = setmetatable({
    new = function(className, parent)
        local ok, instance = pcall(function()
            return RealInstance.new(className, parent)
        end)
        if ok then
            return instance
        end
        return setmetatable({}, { __index = function() return function() end end })
    end,
}, { __index = RealInstance })

local Library = { Flags = {}, Keybinds = {} }

-- every UserInputService connection made by the UI is tracked so Library:Destroy()
-- (or a second Library.new()) can disconnect them -> no stacked handlers / leaks
local TrackedConnections = {}
local function trackConnection(connection)
    table.insert(TrackedConnections, connection)
    return connection
end
local function wrapSignal(signal)
    return {
        Connect = function(_, fn) return trackConnection(signal:Connect(fn)) end,
        Once = function(_, fn) return trackConnection(signal:Once(fn)) end,
        Wait = function() return signal:Wait() end,
    }
end
local UserInputService = setmetatable({}, {
    __index = function(_, key)
        local value = RealUserInputService[key]
        if typeof(value) == "RBXScriptSignal" then
            return wrapSignal(value)
        end
        if type(value) == "function" then
            return function(_, ...) return value(RealUserInputService, ...) end
        end
        return value
    end,
})

-- auto flag names (toggles without a flag still need a unique key)
local autoFlagUsed = {}
function Library:auto_flag(prefix, name)
    local base = tostring(prefix) .. "_" .. tostring(name):gsub("[^%w_]", "_")
    local flag, n = base, 1
    while autoFlagUsed[flag] do
        n = n + 1
        flag = base .. "_" .. n
    end
    autoFlagUsed[flag] = true
    return flag
end

local function safeCall(fn, ...)
    if not fn then
        return
    end
    local ok, err = pcall(fn, ...)
    if not ok then
        warn("[UI] callback error: " .. tostring(err))
    end
end

local function sanitizeName(name)
    name = tostring(name or ""):gsub('[<>:"/\\|%?%*%c]', "_"):gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" then name = "Config" end
    return name
end

local TweenService = game:GetService("TweenService")
local window
local Is_Mobile, byteUi
local IsValidCustomIcon

Is_Mobile = UserInputService.TouchEnabled and not UserInputService.MouseEnabled

        do
            local HttpService2 = game:GetService("HttpService")
            Is_Mobile = UserInputService.TouchEnabled and not UserInputService.MouseEnabled

            window = {
                CurrentTabs = { left = nil, right = nil },
                Tabs = {},
                ActiveKeybindToggle = nil,
                WaitingForKey = false,
                Widgets = {},
            }

            if not isfolder(ConfigFolder) then
                makefolder(ConfigFolder)
            end

            if not isfolder(ConfigFolder .. "/Presets") then
                makefolder(ConfigFolder .. "/Presets")
            end

            local flagsPath = ConfigFolder .. "/" .. game.GameId .. ".lua"

            -- Color3 (and anything else JSON can't hold) is converted before encoding
            local function encodeValue(value)
                local kind = typeof(value)
                if kind == "Color3" then
                    return { __type = "Color3", R = value.R, G = value.G, B = value.B }
                elseif kind == "string" or kind == "number" or kind == "boolean" then
                    return value
                elseif kind == "table" then
                    local out = {}
                    for k, v in pairs(value) do
                        local encoded = encodeValue(v)
                        if encoded ~= nil then
                            out[k] = encoded
                        end
                    end
                    return out
                end
                return nil
            end

            local function decodeValue(value)
                if type(value) == "table" then
                    if value.__type == "Color3" then
                        return Color3.new(value.R or 0, value.G or 0, value.B or 0)
                    end
                    local out = {}
                    for k, v in pairs(value) do
                        out[k] = decodeValue(v)
                    end
                    return out
                end
                return value
            end

            Library.encode_flags = encodeValue
            Library.decode_flags = decodeValue

            Library.save_flags_now = function()
                local ok, json = pcall(function()
                    return HttpService2:JSONEncode(encodeValue(Library.Flags))
                end)
                if ok then
                    pcall(writefile, flagsPath, json)
                end
                if window.SaveActivePreset and not window.ApplyingPreset then
                    pcall(window.SaveActivePreset)
                end
            end

            -- debounced: sliders / color drags no longer hit the disk every frame
            local savePending = false
            Library.save_flags = function()
                if savePending then
                    return
                end
                savePending = true
                task.delay(0.35, function()
                    savePending = false
                    Library.save_flags_now()
                end)
            end

            Library.load_flags = function()
                if not isfile(flagsPath) then
                    Library.save_flags_now()
                    return
                end
                local ok, decoded = pcall(function()
                    return HttpService2:JSONDecode(readfile(flagsPath))
                end)
                if ok and type(decoded) == "table" then
                    Library.Flags = decodeValue(decoded)
                else
                    -- corrupted / empty file: keep a backup and start clean instead of crashing
                    pcall(writefile, flagsPath .. ".bak", tostring(readfile(flagsPath) or ""))
                    Library.Flags = {}
                    Library.save_flags_now()
                end
            end

            Library.load_flags()

            Library.save_preset = function(arg, arg2, arg3)
                local ok, json = pcall(function()
                    return HttpService2:JSONEncode(encodeValue(arg3 or {}))
                end)
                if ok then
                    pcall(writefile, ConfigFolder .. "/Presets/" .. sanitizeName(arg2) .. ".json", json)
                end
            end

            Library.load_preset = function(arg, arg2)
                local str10 = ConfigFolder .. "/Presets/" .. sanitizeName(arg2) .. ".json"
                if not isfile(str10) then
                    return nil
                end
                local ok, decoded = pcall(function()
                    return HttpService2:JSONDecode(readfile(str10))
                end)
                if ok and type(decoded) == "table" then
                    return decoded
                end
                return nil
            end
        end

do
    Library.list_presets = function()
        local list = {}

        for _, presetPath in (select(2, pcall(listfiles, ConfigFolder .. "/Presets")) or {}) do
            local match = presetPath:match("[/\\]Presets[/\\](.+)%.json")

            if match then
                table.insert(list, match)
            end
        end

        return list
    end

    Library.validate = function(arg, arg2, arg3)
        local options = arg3 or {}

        for k, passedValue in arg2 do
            if options[k] == nil then
                options[k] = passedValue
            end
        end

        return options
    end

    do
        local ok, result = pcall(function()
            return loadstring(game:HttpGet("https://raw.githubusercontent.com/mstudio45/lucide-roblox-direct/refs/heads/main/source.lua"))()
        end)

        local function fn33(arg, arg2)
            local constant = "string"
            local flag25 = typeof(arg) == constant

            if flag25 then
                flag25 = arg:match("^content://") or arg:match("^rbxasset://%x+/") or arg2 == true and arg:match("^rbxassetid://")
            end

            return flag25
        end

        IsValidCustomIcon = function(arg)
            local constant = "string"
            return typeof(arg) == constant and (arg:match("^rbxasset://textures/") or arg:match("roblox%.com/asset/%?id=") or arg:match("rbxthumb://type="))
        end

        Library.GetIcon = function(arg, arg2)
            if not ok or not result then
                return
            end
            local ok2, result2 = pcall(result.GetAsset, arg2)
            if not ok2 then
                return
            end
            return result2
        end

        Library.GetCustomIcon = function(arg, arg2)
            if not arg2 then
                return nil
            end

            if tonumber(arg2) then
                arg2 = string.format("rbxassetid://%s", tostring(arg2))
            end

            if fn33(arg2, true) then
                return { Url = arg2, ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero }
            end

            if IsValidCustomIcon(arg2) then
                return { Url = arg2, ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero, Custom = true }
            end
            local icon = Library:GetIcon(arg2)
            if icon then
                return icon
            end
            return nil
        end
    end

    do
        local oldMobile = game:GetService("CoreGui"):FindFirstChild("Mobile_Gui")
        if oldMobile then pcall(function() oldMobile:Destroy() end) end
    end

    if Is_Mobile then
        Library["1"] = Instance.new("ScreenGui", game:GetService("CoreGui"))
        Library["1"].Name = "Mobile_Gui"
        Library["1"].ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        Library["2"] = Instance.new("TextButton", Library["1"])
        Library["2"].BorderSizePixel = 0
        Library["2"].Modal = false
        Library["2"].AutoButtonColor = false
        Library["2"]["TextSize"] = 14
        Library["2"]["TextColor3"] = Color3.fromRGB(0, 0, 0)
        Library["2"].BackgroundColor3 = Color3.fromRGB(28, 29, 34)
        Library["2"]["FontFace"] = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
        Library["2"]["Size"] = UDim2.new(0, 122, 0, 38)
        Library["2"].Name = "Mobile"
        Library["2"].BorderColor3 = Color3.fromRGB(0, 0, 0)
        Library["2"].Text = ""
        Library["2"]["Position"] = UDim2.new(1, -4, 0.918, -5)
        Library["2"].AnchorPoint = Vector2.new(1, 0)
        Library.Dragging = true
        Library["3"] = Instance.new("UICorner", Library["2"])
        Library["3"]["CornerRadius"] = UDim.new(0, 13)
        Library["4"] = Instance.new("ImageLabel", Library["2"])
        Library["4"].ZIndex = 0
        Library["4"].BorderSizePixel = 0
        Library["4"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        Library["4"].ImageTransparency = 0.2
        Library["4"]["AnchorPoint"] = Vector2.new(0.5, 0.5)
        Library["4"].Image = "rbxassetid://17183270335"
        Library["4"]["Size"] = UDim2.new(0, 140, 0, 58)
        Library["4"].BorderColor3 = Color3.fromRGB(0, 0, 0)
        Library["4"].BackgroundTransparency = 1
        Library["4"].Name = "Shadow"
        Library["4"].Position = UDim2.new(0.5, 0, 0.5, 0)
        Library["5"] = Instance.new("ImageLabel", Library["2"])
        Library["5"].BorderSizePixel = 0
        Library["5"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255)
        Library["5"].AnchorPoint = Vector2.new(0.5, 0.5)
        Library["5"]["Image"] = "rbxassetid://10709810463"
        Library["5"].Size = UDim2.new(0, 15, 0, 15)
        Library["5"]["BorderColor3"] = Color3.fromRGB(0, 0, 0)
        Library["5"]["BackgroundTransparency"] = 1
        Library["5"].Name = "Icon"
        Library["5"]["Position"] = UDim2.new(0.5, 0, 0.5, 0)

        getgenv().MobileDrag = getgenv().MobileDrag or {
            Dragging = false,
            DragStart = nil,
            StartPosition = nil,
            DragInput = nil,
        }

        do
            local mobileDrag = getgenv().MobileDrag
            local UserInputService2 = RealUserInputService

            Library["2"].InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    mobileDrag.Dragging = true
                    mobileDrag.DragStart = input.Position
                    mobileDrag.StartPosition = Library["2"].Position

                    input.Changed:Connect(function()
                        if input.UserInputState == Enum.UserInputState.End then
                            mobileDrag.Dragging = false
                        end
                    end)
                end
            end)

            Library["2"].InputChanged:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                    mobileDrag.DragInput = input
                end
            end)

            UserInputService2.InputChanged:Connect(function(input)
                if input == mobileDrag.DragInput and mobileDrag.Dragging then
                    local n41 = input.Position - mobileDrag.DragStart
                    Library["2"].Position = UDim2.new(mobileDrag.StartPosition.X.Scale, mobileDrag.StartPosition.X.Offset + n41.X, mobileDrag.StartPosition.Y.Scale, mobileDrag.StartPosition.Y.Offset + n41.Y)
                end
            end)
        end

        local mobileBusy = false
        local function toggleMobileWindow()
            if mobileBusy or not window["1"] or not window["4"] then
                return
            end
            mobileBusy = true
            local target = window._targetScale or 0.8
            if window["1"].Enabled then
                if window.closePopups then pcall(window.closePopups) end
                local tween = TweenService:Create(window["4"], TweenInfo.new(0.65, Enum.EasingStyle.Back, Enum.EasingDirection.InOut), { Scale = 0 })
                tween.Completed:Once(function()
                    window["1"].Enabled = false
                    mobileBusy = false
                end)
                tween:Play()
            else
                window["1"].Enabled = true
                window["4"].Scale = 0
                local tween = TweenService:Create(window["4"], TweenInfo.new(0.65, Enum.EasingStyle.Back, Enum.EasingDirection.InOut), { Scale = target })
                tween.Completed:Once(function()
                    mobileBusy = false
                end)
                tween:Play()
            end
        end

        -- touch devices: a tap toggles (TouchTap does not fire after a drag)
        Library["2"].TouchTap:Connect(toggleMobileWindow)
        -- mouse (emulator / touch laptop): toggle on release only if the button was not dragged
        Library["2"].MouseButton1Click:Connect(function()
            if not UserInputService.TouchEnabled or UserInputService.MouseEnabled then
                toggleMobileWindow()
            end
        end)
    end

    byteUi = game:GetService("CoreGui"):FindFirstChild("Byte_UI")

    Library.new = function()
        window["1"] = Instance.new("ScreenGui", playerGui)
        window["1"].IgnoreGuiInset = true
        pcall(function()
            window["1"].ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
        end)
        window["1"].Name = "Byte_UI"
        window["1"].ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        window["1"].ResetOnSpawn = false
        window["2"] = Instance.new("Frame", window["1"])
        window["2"].BorderSizePixel = 0
        window["2"].BackgroundColor3 = Color3.fromRGB(10, 11, 16)
        window["2"].AnchorPoint = Vector2.new(0.5, 0.5)
        window["2"].Size = UDim2.new(0, 718, 0, 440)
        window["2"].Position = UDim2.new(0.5, 0, 0.5, 0)
        window["2"]["Name"] = "Main_Menu_Window"
        window["2"]:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
        window["3"] = Instance.new("UICorner", window["2"])
        window["3"].CornerRadius = UDim.new(0, 14)

        if Is_Mobile then
            window["4"] = Instance.new("UIScale", window["2"])
            window["4"].Scale = 0.8
            window._targetScale = 0.8
        else
            window["4"] = Instance.new("UIScale", window["2"])
            window["4"].Scale = 1
            window._targetScale = 1
        end

        window["5"] = Instance.new("Frame", window["2"])
        window["5"].BorderSizePixel = 0
        window["5"].BackgroundColor3 = Color3.fromRGB(14, 15, 20)
        window["5"]["Size"] = UDim2.new(0, 180, 1, -32)
        window["5"].Position = UDim2.new(-0.03755, 0, 0, 16)
        window["5"].Name = "left_panel"
        window["5"].BackgroundTransparency = 0
        window["5"]:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
        window.TabContainer = Instance.new("Frame", window["5"])
        window.TabContainer.BackgroundTransparency = 1
        window["TabContainer"].Size = UDim2.new(1, 0, 0, 274)
        window.TabContainer.Position = UDim2.new(0, 0, 0, 90)
        window["TabContainer"].Name = "TabContainer"
        local uiListLayout = Instance.new("UIListLayout", window.TabContainer)
        uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
        uiListLayout.Padding = UDim.new(0, 6)
        uiListLayout.FillDirection = Enum.FillDirection.Vertical
        window["6"] = Instance.new("UICorner", window["5"])
        window["6"].CornerRadius = UDim.new(0, 14)
        window["7"] = Instance.new("UIShadow", window["5"])
        window["7"].Transparency = 0.55
        window["7"]:SetAttribute("fadeOriginal_Transparency", 0.55)
        window["8"] = Instance.new("ImageLabel", window["5"])
        window["8"]["BorderSizePixel"] = 0
        window["8"]["ScaleType"] = Enum.ScaleType.Fit
        window["8"]["Image"] = "rbxassetid://84194878517331"
        window["8"].Size = UDim2.new(0, 144, 0, 36)
        window["8"].BackgroundTransparency = 1
        window["8"].Name = "IMG_Logo"
        window["8"].Position = UDim2.new(0, 18, 0, 14)
        window["8"]:SetAttribute("fadeOriginal_ImageTransparency", 0)
        window["8"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window["9"] = Instance.new("Frame", window["5"])
        window["9"].BorderSizePixel = 0
        window["9"].BackgroundColor3 = Color3.fromRGB(21, 21, 26)
        window["9"].Size = UDim2.new(0, 158, 0, 32)
        window["9"]["Position"] = UDim2.new(0, 0, 1, -44)
        window["9"].Name = "UserCard"
        window["9"]["BackgroundTransparency"] = 1
        window["9"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window["a"] = Instance.new("TextLabel", window["9"])
        window.a.TextTruncate = Enum.TextTruncate.AtEnd
        window.a["TextSize"] = 12
        window.a.TextXAlignment = Enum.TextXAlignment.Left
        window.a.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
        window.a["TextColor3"] = Color3.fromRGB(243, 243, 247)
        window["a"].BackgroundTransparency = 1
        window.a["Size"] = UDim2.new(0, 90, 0, 13)
        window.a.Text = "Byteverserys"
        window.a["Name"] = "Name"
        window.a.Position = UDim2.new(0, 57, 0, 0)
        window.a:SetAttribute("fadeOriginal_TextTransparency", 0)
        window["a"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window.b = Instance.new("TextLabel", window["9"])
        window["b"].TextSize = 10
        window.b["TextXAlignment"] = Enum.TextXAlignment.Left
        window.b.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
        window.b.TextColor3 = Color3.fromRGB(143, 143, 154)
        window.b.BackgroundTransparency = 1
        window.b.Size = UDim2.new(0, 96, 0, 11)
        window.b.Text = "Till:  Lifetime"
        window.b.Name = "Expiry"
        window.b["Position"] = UDim2.new(0, 57, 0, 15)
        window.b:SetAttribute("fadeOriginal_TextTransparency", 0)
        window["b"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window.c = Instance.new("ImageLabel", window["9"])
        window.c.BorderSizePixel = 0
        window["c"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255)
        window.c["Image"] = "rbxthumb://type=AvatarHeadShot&id=7329993111&w=48&h=48"
        window["c"].Size = UDim2.new(0, 32, 0, 31)
        window.c.BackgroundTransparency = 1
        window.c.Name = "IMG_Avatar"
        window.c["Position"] = UDim2.new(0.09494, 0, 0.01989, 0)
        window.c:SetAttribute("fadeOriginal_ImageTransparency", 0)
        window.c:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window.d = Instance.new("UICorner", window.c)
        window.d.CornerRadius = UDim.new(1, 0)
        window["1e"] = Instance.new("Frame", window["2"])
        window["1e"].BorderSizePixel = 0
        window["1e"].BackgroundColor3 = Color3.fromRGB(27, 27, 34)
        window["1e"].Size = UDim2.new(1, -158, 0, 62)
        window["1e"].Position = UDim2.new(0, 158, 0, 0)
        window["1e"].Name = "top_bar_content"
        window["1e"]["BackgroundTransparency"] = 1
        window["1e"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window["1f"] = Instance.new("Frame", window["1e"])
        window["1f"]["BorderSizePixel"] = 0
        window["1f"]["BackgroundColor3"] = Color3.fromRGB(14, 15, 20)
        window["1f"].Size = UDim2.new(0, 200, 0, 34)
        window["1f"].Position = UDim2.new(0, 8, 0, 23)
        window["1f"].Name = "search"
        window["1f"]["BackgroundTransparency"] = 0
        window["1f"]:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
        window["c71"] = Instance.new("UICorner", window["1f"])
        window["c71"]["CornerRadius"] = UDim.new(0, 10)
        window["21"] = Instance.new("UIStroke", window["1f"])
        window["21"].Transparency = 0.55
        window["21"].Color = Color3.fromRGB(47, 47, 58)
        window["21"]:SetAttribute("fadeOriginal_Transparency", 0.55)
        window["22"] = Instance.new("ImageLabel", window["1f"])
        window["22"].BorderSizePixel = 0
        window["22"]["ScaleType"] = Enum.ScaleType.Fit
        window["22"].ImageTransparency = 0
        window["22"].Image = "rbxassetid://109659294248163"
        window["22"].Size = UDim2.new(0, 14, 0, 14)
        window["22"].BackgroundTransparency = 1
        window["22"].Name = "IMG_SearchIcon"
        window["22"].Position = UDim2.new(0, 12, 0, 10)
        window["22"]:SetAttribute("fadeOriginal_ImageTransparency", 0)
        window["22"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window["23"] = Instance.new("TextLabel", window["1f"])
        window["23"].TextSize = 12
        window["23"].TextXAlignment = Enum.TextXAlignment.Left
        window["23"]["FontFace"] = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
        window["23"]["TextColor3"] = Color3.fromRGB(143, 143, 154)
        window["23"].BackgroundTransparency = 1
        window["23"]["Size"] = UDim2.new(0, 160, 0, 34)
        window["23"]["Text"] = "Search..."
        window["23"].Name = "Placeholder"
        window["23"].Position = UDim2.new(0, 28, 0, 0)
        window["23"]:SetAttribute("fadeOriginal_TextTransparency", 0)
        window["23"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window["24"] = Instance.new("TextBox", window["1f"])
        window["24"].SelectionStart = 1
        window["24"].Name = "Input"
        window["24"].TextXAlignment = Enum.TextXAlignment.Left
        window["24"].ZIndex = 2
        window["24"].TextSize = 12
        window["24"].TextColor3 = Color3.fromRGB(243, 243, 247)
        window["24"]["FontFace"] = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
        window["24"].ClearTextOnFocus = false
        window["24"].Size = UDim2.new(0, 160, 0, 34)
        window["24"].Position = UDim2.new(0, 28, 0, 0)
        window["24"].Text = ""
        window["24"].BackgroundTransparency = 1
        window["24"]:SetAttribute("fadeOriginal_TextTransparency", 0)
        window["24"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window["25"] = Instance.new("UIStroke", window["1f"])
        window["25"].Transparency = 1
        window["25"].Color = Color3.fromRGB(125, 109, 247)
        window["25"]:SetAttribute("fadeOriginal_Transparency", 1)
        window["26"] = Instance.new("Frame", window["1e"])
        window["26"].BorderSizePixel = 0
        window["26"].BackgroundColor3 = Color3.fromRGB(14, 15, 20)
        window["26"].Size = UDim2.new(0, 100, 0, 34)
        window["26"].AnchorPoint = Vector2.new(1, 0)
        window["26"]["Position"] = UDim2.new(1, -7, 0, 23)
        window["26"]["Name"] = "ConfigButton"
        window["26"]["BackgroundTransparency"] = 0
        window["26"]:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
        window["27"] = Instance.new("UICorner", window["26"])
        window["27"].CornerRadius = UDim.new(0, 10)
        window["28"] = Instance.new("TextLabel", window["26"])
        window["28"].AutomaticSize = Enum.AutomaticSize.X
        window["28"]["TextSize"] = 12
        window["28"].TextXAlignment = Enum.TextXAlignment.Left
        window["28"].FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
        window["28"].TextColor3 = Color3.fromRGB(243, 243, 247)
        window["28"].BackgroundTransparency = 1
        window["28"]["Size"] = UDim2.new(0, 0, 0, 34)
        window["28"].Text = "Config 1"
        window["28"].Name = "Label"
        window["28"].Position = UDim2.new(0, 12, 0, 0)
        window["28"]:SetAttribute("fadeOriginal_TextTransparency", 0)
        window["28"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window["28"]:GetPropertyChangedSignal("TextBounds"):Connect(function()
            local scale = window["4"].Scale
            if scale > 0 then
                window["26"].Size = UDim2.new(0, math.max(100, window["28"].TextBounds.X / scale + 54), 0, 34)
            end
        end)
        window["29"] = Instance.new("ImageLabel", window["26"])
        window["29"].BorderSizePixel = 0
        window["29"].ScaleType = Enum.ScaleType.Fit
        window["29"].Image = "rbxassetid://10723386277"
        window["29"]["Size"] = UDim2.new(0, 16, 0, 16)
        window["29"].BackgroundTransparency = 1
        window["29"].Name = "IMG_FolderIcon"
        window["29"].Position = UDim2.new(1, -30, 0, 9)
        window["29"]:SetAttribute("fadeOriginal_ImageTransparency", 0)
        window["29"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window["2a"] = Instance.new("TextButton", window["26"])
        window["2a"].AutoButtonColor = false
        window["2a"].ZIndex = 3
        window["2a"].BackgroundTransparency = 1
        window["2a"].Size = UDim2.new(1, 0, 1, 0)
        window["2a"].Text = ""
        window["2a"].Name = "Hit"
        window["2a"]:SetAttribute("fadeOriginal_TextTransparency", 0)
        window["2a"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window.Indicator = Instance.new("ImageLabel", window["5"])
        window.Indicator.BorderSizePixel = 0
        window.Indicator.Image = "rbxassetid://90362801488029"
        window.Indicator.Size = UDim2.new(0, 3, 0, 15)
        window.Indicator.BackgroundTransparency = 1
        window.Indicator.Name = "IMG_Indicator"
        window.Indicator.Position = UDim2.new(0, 0, 0, 93)
        window["e"] = Instance.new("Frame", window["5"])
        window.e.BorderSizePixel = 0
        window.e.BackgroundColor3 = Color3.fromRGB(23, 24, 32)
        window["e"].Size = UDim2.new(1, -26, 0, 23)
        window.e.Position = UDim2.new(0, 8, 0, 90)
        window.e.Name = "Highlight"
        window.e.Visible = true
        window["e"].ZIndex = 0
        window["e"]:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
        window.f = Instance.new("UICorner", window.e)
        window["10"] = Instance.new("UIStroke", window.e)
        window["10"].Transparency = 0.55
        window["10"].Color = Color3.fromRGB(47, 47, 58)
        window["10"]:SetAttribute("fadeOriginal_Transparency", 0.55)
        window.ef = Instance.new("Frame", window["2"])
        window["ef"].Visible = false
        window.ef.ZIndex = 60
        window.ef.BorderSizePixel = 0
        window.ef["BackgroundColor3"] = Color3.fromRGB(10, 11, 16)
        window.ef.Size = UDim2.new(0, 236, 0, 490)
        window.ef.Position = UDim2.new(0, 737, 0, 3)
        window.ef.Name = "name_config_window"
        window.ef:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
        window.ef:SetAttribute("fadeOriginal_LayoutOrder", 3)
        window["ef"]:SetAttribute("fadeIsolated", true)
        window["ef"].ClipsDescendants = true
        window.f0 = Instance.new("UICorner", window.ef)
        window.f0.CornerRadius = UDim.new(0, 12)
        window["f1"] = Instance.new("UIStroke", window.ef)
        window.f1.Transparency = 0.4
        window.f1["Color"] = Color3.fromRGB(47, 47, 58)
        window.f1:SetAttribute("fadeOriginal_Transparency", 0.4)
        window.f2 = Instance.new("ImageLabel", window["ef"])
        window.f2["ZIndex"] = 61
        window.f2.ScaleType = Enum.ScaleType.Fit
        window["f2"].ImageColor3 = Color3.fromRGB(151, 151, 162)
        window.f2.Image = "rbxassetid://70621328130295"
        window.f2.Size = UDim2.new(0, 18, 0, 18)
        window["f2"].BackgroundTransparency = 1
        window.f2["Name"] = "IMG_CloudIcon"
        window.f2.Position = UDim2.new(0, 14, 0, 15)
        window.f2:SetAttribute("fadeOriginal_ImageTransparency", 0)
        window.f2:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window.f3 = Instance.new("TextLabel", window.ef)
        window.f3["ZIndex"] = 61
        window.f3.TextSize = 14
        window.f3["TextXAlignment"] = Enum.TextXAlignment.Left
        window.f3.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
        window.f3.TextColor3 = Color3.fromRGB(243, 243, 247)
        window["f3"]["BackgroundTransparency"] = 1
        window.f3.Size = UDim2.new(0, 120, 0, 24)
        window.f3.Text = "Presets"
        window["f3"].Name = "Title"
        window.f3.Position = UDim2.new(0, 40, 0, 12)
        window.f3:SetAttribute("fadeOriginal_TextTransparency", 0)
        window["f3"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window.f4 = Instance.new("Frame", window.ef)
        window.f4.ZIndex = 61
        window["f4"].BorderSizePixel = 0
        window.f4.BackgroundColor3 = Color3.fromRGB(25, 24, 43)
        window.f4.Size = UDim2.new(0, 26, 0, 26)
        window.f4["Position"] = UDim2.new(0, 196, 0, 11)
        window.f4.Name = "AddButton"
        window.f4:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
        window["f5"] = Instance.new("UICorner", window.f4)
        window.f5.CornerRadius = UDim.new(0, 7)
        window.f6 = Instance.new("ImageLabel", window.f4)
        window["f6"]["ZIndex"] = 61
        window.f6["ScaleType"] = Enum.ScaleType.Fit
        window["f6"].ImageColor3 = Color3.fromRGB(243, 243, 247)
        window.f6["Image"] = "rbxassetid://101123124881873"
        window.f6["Size"] = UDim2.new(0, 14, 0, 14)
        window.f6["BackgroundTransparency"] = 1
        window.f6.Name = "IMG_Add"
        window.f6["Position"] = UDim2.new(0, 6, 0, 6)
        window.f6:SetAttribute("fadeOriginal_ImageTransparency", 0)
        window.f6:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window.f7 = Instance.new("TextButton", window.f4)
        window.f7.AutoButtonColor = false
        window.f7.ZIndex = 62
        window["f7"]["BackgroundTransparency"] = 1
        window.f7.Size = UDim2.new(1, 0, 1, 0)
        window.f7.Text = ""
        window.f7.Name = "Hit"
        window["f7"]:SetAttribute("fadeOriginal_TextTransparency", 0)
        window.f7:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window.f8 = Instance.new("UIStroke", window["f4"])
        window.f8.Transparency = 1
        window["f8"]["Color"] = Color3.fromRGB(85, 85, 101)
        window.f8:SetAttribute("fadeOriginal_Transparency", 1)
        window.f9 = Instance.new("Frame", window.ef)
        window.f9.ZIndex = 61
        window.f9.BorderSizePixel = 0
        window.f9.BackgroundColor3 = Color3.fromRGB(25, 24, 34)
        window.f9.Size = UDim2.new(0, 174, 0, 34)
        window.f9.Position = UDim2.new(0, 14, 0, 50)
        window["f9"].Name = "PresetSearch"
        window.f9:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
        window.fa = Instance.new("UICorner", window.f9)
        window["fb"] = Instance.new("ImageLabel", window.f9)
        window["fb"]["ZIndex"] = 56
        window["fb"].ScaleType = Enum.ScaleType.Fit
        window.fb.ImageColor3 = Color3.fromRGB(151, 151, 162)
        window.fb.Image = "rbxassetid://72296609649861"
        window.fb.Size = UDim2.new(0, 14, 0, 14)
        window.fb.BackgroundTransparency = 1
        window.fb["Name"] = "IMG_SearchIcon"
        window.fb["Position"] = UDim2.new(0, 10, 0, 10)
        window.fb:SetAttribute("fadeOriginal_ImageTransparency", 0)
        window["fb"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window["fc"] = Instance.new("TextBox", window.f9)
        window.fc.Name = "Input"
        window.fc.TextXAlignment = Enum.TextXAlignment.Left
        window.fc.PlaceholderColor3 = Color3.fromRGB(121, 121, 132)
        window.fc.ZIndex = 61
        window.fc["TextSize"] = 12
        window.fc.TextColor3 = Color3.fromRGB(243, 243, 247)
        window.fc.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
        window["fc"]["ClearTextOnFocus"] = false
        window.fc.PlaceholderText = "Search"
        window["fc"].Size = UDim2.new(0, 130, 0, 34)
        window.fc.Position = UDim2.new(0, 32, 0, 0)
        window.fc.Text = ""
        window.fc.BackgroundTransparency = 1
        window.fc:SetAttribute("fadeOriginal_TextTransparency", 0)
        window["fc"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window.fd = Instance.new("Frame", window.ef)
        window["fd"].ZIndex = 61
        window.fd.BorderSizePixel = 0
        window.fd.BackgroundColor3 = Color3.fromRGB(25, 24, 34)
        window.fd.Size = UDim2.new(0, 30, 0, 34)
        window.fd.Position = UDim2.new(0, 192, 0, 50)
        window["fd"].Name = "SortButton"
        window.fd:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
        window.fe = Instance.new("UICorner", window.fd)
        window["ff"] = Instance.new("ImageLabel", window.fd)
        window.ff.ZIndex = 61
        window["ff"].ScaleType = Enum.ScaleType.Fit
        window.ff.ImageColor3 = Color3.fromRGB(151, 151, 162)
        window.ff.Image = "rbxassetid://117405374619280"
        window.ff["Size"] = UDim2.new(0, 14, 0, 14)
        window["ff"].BackgroundTransparency = 1
        window.ff["Name"] = "IMG_SortIcon"
        window.ff["Position"] = UDim2.new(0, 8, 0, 10)
        window.ff:SetAttribute("fadeOriginal_ImageTransparency", 0)
        window["ff"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window["100"] = Instance.new("TextButton", window.fd)
        window["100"]["AutoButtonColor"] = false
        window["100"]["ZIndex"] = 62
        window["100"].BackgroundTransparency = 1
        window["100"].Size = UDim2.new(1, 0, 1, 0)
        window["100"].Text = ""
        window["100"].Name = "Hit"
        window["100"]:SetAttribute("fadeOriginal_TextTransparency", 0)
        window["100"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window["101"] = Instance.new("UIStroke", window.fd)
        window["101"]["Thickness"] = 1
        window["101"]["Color"] = Color3.fromRGB(85, 85, 101)
        window["101"]:SetAttribute("fadeOriginal_Transparency", 1)
        window["kpw"] = Instance.new("Frame", window["1"])
        window.kpw.BorderSizePixel = 0
        window.kpw.BackgroundColor3 = Color3.fromRGB(9, 10, 15)
        window.kpw["ZIndex"] = 90
        window.kpw.Size = UDim2.new(0, 150, 0, 76)
        window["kpw"].Position = UDim2.new(0, 250, 0, 200)
        window.kpw.Name = "KeybindWindow"
        window.kpw.Visible = false
        window.kpw.ClipsDescendants = true
        window.kpw:SetAttribute("fadeIsolated", true)
        window.kpw_c = Instance.new("UICorner", window.kpw)
        window.kpw_c.CornerRadius = UDim.new(0, 10)
        window.kpw_s = Instance.new("UIStroke", window["kpw"])
        window["kpw_s"]["Thickness"] = 0.45
        window.kpw_s.Color = Color3.fromRGB(48, 48, 58)
        window.kpw_sh = Instance.new("UIStroke", window["kpw"])
        window.kpw_sh.Transparency = 1
        window.kpw_sh:SetAttribute("fadeOriginal_Transparency", 1)
        window.kpw_nbf = Instance.new("Frame", window["kpw"])
        window.kpw_nbf.BorderSizePixel = 0
        window.kpw_nbf.BackgroundColor3 = Color3.fromRGB(22, 23, 31)
        window["kpw_nbf"]["ZIndex"] = 56
        window["kpw_nbf"]["Size"] = UDim2.new(0, 134, 0, 26)
        window["kpw_nbf"]["Position"] = UDim2.new(0, 8, 0, 8)
        window.kpw_nbf.Name = "NewBind"
        window.kpw_nbf_c = Instance.new("UICorner", window["kpw_nbf"])
        window.kpw_nbf_c.CornerRadius = UDim.new(0, 7)
        window.kpw_nbf_s = Instance.new("UIStroke", window["kpw_nbf"])
        window.kpw_nbf_s.Transparency = 1
        window.kpw_nbf_s.Color = Color3.fromRGB(125, 109, 247)
        window.kpw_nbf_i = Instance.new("ImageLabel", window.kpw_nbf)
        window.kpw_nbf_i.BorderSizePixel = 0
        window.kpw_nbf_i.ScaleType = Enum.ScaleType.Fit
        window.kpw_nbf_i["ImageColor3"] = Color3.fromRGB(138, 138, 148)
        window.kpw_nbf_i.Image = "rbxassetid://122878673716704"
        window.kpw_nbf_i.ZIndex = 56
        window.kpw_nbf_i.Size = UDim2.new(0, 12, 0, 12)
        window.kpw_nbf_i.BackgroundTransparency = 1
        window.kpw_nbf_i.Name = "IMG_BindIcon"
        window.kpw_nbf_i.Position = UDim2.new(0, 9, 0, 7)
        window.kpw_nbf_p = Instance.new("TextLabel", window.kpw_nbf)
        window.kpw_nbf_p.TextSize = 12
        window["kpw_nbf_p"].TextXAlignment = Enum.TextXAlignment.Left
        window.kpw_nbf_p.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
        window.kpw_nbf_p["TextColor3"] = Color3.fromRGB(138, 138, 148)
        window["kpw_nbf_p"].BackgroundTransparency = 1
        window.kpw_nbf_p.ZIndex = 56
        window.kpw_nbf_p.Size = UDim2.new(0, 82, 0, 26)
        window.kpw_nbf_p["Text"] = "New bind"
        window.kpw_nbf_p["Name"] = "Placeholder"
        window["kpw_nbf_p"].Position = UDim2.new(0, 27, 0, 0)
        window.kpw_nbf_pp = Instance.new("ImageLabel", window.kpw_nbf)
        window["kpw_nbf_pp"]["BorderSizePixel"] = 0
        window.kpw_nbf_pp["ScaleType"] = Enum.ScaleType.Fit
        window.kpw_nbf_pp.ImageColor3 = Color3.fromRGB(138, 138, 148)
        window.kpw_nbf_pp.Image = "rbxassetid://101123124881873"
        window.kpw_nbf_pp["ZIndex"] = 57
        window.kpw_nbf_pp.Size = UDim2.new(0, 12, 0, 12)
        window.kpw_nbf_pp.BackgroundTransparency = 1
        window.kpw_nbf_pp["Name"] = "IMG_Plus"
        window["kpw_nbf_pp"].Position = UDim2.new(0, 116, 0, 7)
        window.kpw_nbf_h = Instance.new("TextButton", window.kpw_nbf)
        window["kpw_nbf_h"]["AutoButtonColor"] = false
        window.kpw_nbf_h.ZIndex = 57
        window.kpw_nbf_h["BackgroundTransparency"] = 1
        window.kpw_nbf_h.Size = UDim2.new(1, 0, 1, 0)
        window.kpw_nbf_h.Text = ""
        window.kpw_nbf_h["Name"] = "Hit"
        window.kpw_tb = Instance.new("Frame", window.kpw)
        window.kpw_tb.BorderSizePixel = 0
        window.kpw_tb.BackgroundColor3 = Color3.fromRGB(41, 43, 54)
        window.kpw_tb.ZIndex = 56
        window.kpw_tb.Size = UDim2.new(0, 65, 0, 26)
        window.kpw_tb.Position = UDim2.new(0, 8, 0, 42)
        window.kpw_tb.Name = "ToggleButton"
        window.kpw_tb_c = Instance.new("UICorner", window.kpw_tb)
        window.kpw_tb_c.CornerRadius = UDim.new(0, 7)
        window.kpw_tb_s = Instance.new("UIStroke", window.kpw_tb)
        window["kpw_tb_s"].Transparency = 1
        window.kpw_tb_s.Color = Color3.fromRGB(84, 84, 100)
        window["kpw_tb_h"] = Instance.new("TextButton", window.kpw_tb)
        window["kpw_tb_h"].AutoButtonColor = false
        window["kpw_tb_h"].ZIndex = 57
        window["kpw_tb_h"]["BackgroundTransparency"] = 1
        window.kpw_tb_h.Size = UDim2.new(1, 0, 1, 0)
        window.kpw_tb_h.Text = ""
        window.kpw_tb_h.Name = "Hit"
        window.kpw_hb = Instance.new("Frame", window.kpw)
        window.kpw_hb.BorderSizePixel = 0
        window.kpw_hb.BackgroundColor3 = Color3.fromRGB(41, 43, 54)
        window.kpw_hb.ZIndex = 57
        window.kpw_hb.Size = UDim2.new(0, 65, 0, 26)
        window.kpw_hb["Position"] = UDim2.new(0, 77, 0, 42)
        window["kpw_hb"].Name = "HoldButton"
        window.kpw_hb_c = Instance.new("UICorner", window.kpw_hb)
        window["kpw_hb_c"]["CornerRadius"] = UDim.new(0, 7)
        window.kpw_hb_s = Instance.new("UIStroke", window.kpw_hb)
        window.kpw_hb_s.Transparency = 1
        window.kpw_hb_s.Color = Color3.fromRGB(84, 84, 100)
        window.kpw_hb_h = Instance.new("TextButton", window.kpw_hb)
        window.kpw_hb_h.AutoButtonColor = false
        window["kpw_hb_h"].ZIndex = 57
        window.kpw_hb_h["BackgroundTransparency"] = 1
        window.kpw_hb_h["Size"] = UDim2.new(1, 0, 1, 0)
        window.kpw_hb_h["Text"] = ""
        window.kpw_hb_h["Name"] = "Hit"
        window.kpw_ms = Instance.new("Frame", window.kpw)
        window.kpw_ms["BorderSizePixel"] = 0
        window["kpw_ms"].BackgroundColor3 = Color3.fromRGB(125, 104, 246)
        window.kpw_ms.ZIndex = 56
        window.kpw_ms["Size"] = UDim2.new(0, 65, 0, 26)
        window.kpw_ms.Position = UDim2.new(0, 8, 0, 42)
        window.kpw_ms.Name = "ModeSelection"
        window.kpw_ms_c = Instance.new("UICorner", window.kpw_ms)
        window.kpw_ms_c["CornerRadius"] = UDim.new(0, 7)
        window.kpw_tl = Instance.new("TextLabel", window.kpw)
        window.kpw_tl["TextSize"] = 12
        window.kpw_tl["TextXAlignment"] = Enum.TextXAlignment.Center
        window.kpw_tl.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
        window["kpw_tl"].TextColor3 = Color3.fromRGB(34, 29, 72)
        window.kpw_tl.BackgroundTransparency = 1
        window.kpw_tl.ZIndex = 56
        window.kpw_tl.Size = UDim2.new(0, 65, 0, 26)
        window.kpw_tl["Text"] = "Toggle"
        window.kpw_tl["Name"] = "ToggleLabel"
        window["kpw_tl"]["Position"] = UDim2.new(0, 8, 0, 42)
        window.kpw_hl = Instance.new("TextLabel", window["kpw"])
        window.kpw_hl.TextSize = 12
        window.kpw_hl.TextXAlignment = Enum.TextXAlignment.Center
        window.kpw_hl.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
        window["kpw_hl"].TextColor3 = Color3.fromRGB(244, 244, 248)
        window.kpw_hl["BackgroundTransparency"] = 1
        window.kpw_hl["ZIndex"] = 57
        window.kpw_hl.Size = UDim2.new(0, 65, 0, 26)
        window.kpw_hl.Text = "Hold"
        window["kpw_hl"].Name = "HoldLabel"
        window.kpw_hl.Position = UDim2.new(0, 77, 0, 42)

        local function fn33(arg)
            if arg.UserInputType == Enum.UserInputType.Keyboard then
                return arg.KeyCode
            end

            if arg.UserInputType == Enum.UserInputType.MouseButton1 then
                return Enum.UserInputType.MouseButton1
            end

            if arg.UserInputType == Enum.UserInputType.MouseButton2 then
                return Enum.UserInputType.MouseButton2
            end

            if arg.UserInputType == Enum.UserInputType.MouseButton3 then
                return Enum.UserInputType.MouseButton3
            end
            return nil
        end

        local function fn34(arg)
            if typeof(arg) == "EnumItem" then
                if arg.EnumType == Enum.UserInputType then
                    if arg == Enum.UserInputType.MouseButton1 then
                        return "M1"
                    end

                    if arg == Enum.UserInputType.MouseButton2 then
                        return "M2"
                    end

                    if arg == Enum.UserInputType.MouseButton3 then
                        return "M3"
                    end
                end

                return (arg.Name:gsub("Left", "L"):gsub("Right", "R"):gsub("Control", "Ctrl"):gsub("Shift", "Shf"))
            end

            return "None"
        end

        local kpwToken = 0

        window.closeKeybindPopup = function()
            window.WaitingForKey = false
            local kpw = window.kpw
            if not kpw or not kpw.Visible then
                return
            end
            kpwToken = kpwToken + 1
            local token = kpwToken
            TweenService:Create(window.kpw_nbf_s, TweenInfo.new(0.2), { Transparency = 1 }):Play()
            local tween = TweenService:Create(kpw, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.new(0, 0, 0, 0) })
            tween.Completed:Once(function()
                if token == kpwToken then
                    kpw.Visible = false
                end
            end)
            tween:Play()
        end

        window.openKeybindPopup = function(toggle)
            local kpw = window.kpw
            if not kpw then
                return
            end
            if kpw.Visible and window.ActiveKeybindToggle == toggle then
                window.closeKeybindPopup()
                return
            end
            kpwToken = kpwToken + 1
            window.ActiveKeybindToggle = toggle
            window.WaitingForKey = false
            kpw.Size = UDim2.new(0, 0, 0, 0)
            kpw.Visible = true
            local rowPos = toggle["70"].AbsolutePosition
            local rootPos = window["1"].AbsolutePosition
            local rowSize = toggle["70"].AbsoluteSize
            local px = rowPos.X - rootPos.X + rowSize.X - 52 - 20 - 5 - 150
            local py = rowPos.Y - rootPos.Y + (rowSize.Y - 76) / 2
            local screen = window["1"].AbsoluteSize
            if screen.X > 0 and screen.Y > 0 then
                px = math.clamp(px, 4, math.max(4, screen.X - 154))
                py = math.clamp(py, 4, math.max(4, screen.Y - 80))
            end
            kpw.Position = UDim2.new(0, px, 0, py)

            if toggle.Keybind then
                window.kpw_nbf_p.Text = toggle.KeybindName or "New bind"
                window["kpw_nbf_p"].TextColor3 = Color3.fromRGB(243, 243, 247)
                TweenService:Create(window.kpw_nbf_s, TweenInfo.new(0.2), { Transparency = 0 }):Play()
            else
                window.kpw_nbf_p.Text = "New bind"
                window["kpw_nbf_p"].TextColor3 = Color3.fromRGB(138, 138, 148)
                TweenService:Create(window.kpw_nbf_s, TweenInfo.new(0.2), { Transparency = 1 }):Play()
            end

            if (toggle.KeybindMode or "toggle") == "toggle" then
                window.kpw_ms.Position = UDim2.new(0, 8, 0, 42)
                window["kpw_tl"].TextColor3 = Color3.fromRGB(34, 29, 72)
                window.kpw_hl.TextColor3 = Color3.fromRGB(244, 244, 248)
            else
                window.kpw_ms.Position = UDim2.new(0, 77, 0, 42)
                window["kpw_tl"].TextColor3 = Color3.fromRGB(244, 244, 248)
                window["kpw_hl"].TextColor3 = Color3.fromRGB(34, 29, 72)
            end

            TweenService:Create(kpw, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.new(0, 150, 0, 76) }):Play()
        end

        local function isInside(gui, position)
            if not gui or not gui.Parent then
                return false
            end
            local p, sz = gui.AbsolutePosition, gui.AbsoluteSize
            return position.X >= p.X and position.X <= p.X + sz.X and position.Y >= p.Y and position.Y <= p.Y + sz.Y
        end
        window.isInside = isInside

        UserInputService.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
                return
            end
            local kpw = window.kpw
            if not kpw or not kpw.Visible or not window.ActiveKeybindToggle then
                return
            end
            if isInside(kpw, input.Position) then
                return
            end
            if isInside(window.ActiveKeybindToggle["73"], input.Position) then
                return
            end
            window.closeKeybindPopup()
        end)

        local modifierKeys = { Enum.KeyCode.LeftControl, Enum.KeyCode.RightControl, Enum.KeyCode.LeftAlt, Enum.KeyCode.RightAlt }

        window.kpw_nbf_h.MouseButton1Click:Connect(function()
            if not window.ActiveKeybindToggle then
                return
            end
            window.WaitingForKey = true
            window.kpw_nbf_p.Text = "Press a key..."
            window["kpw_nbf_p"].TextColor3 = Color3.fromRGB(125, 109, 247)
            TweenService:Create(window.kpw_nbf_s, TweenInfo.new(0.2), { Transparency = 0 }):Play()
        end)

        window.kpw_tb_h.MouseButton1Click:Connect(function()
            if not window.ActiveKeybindToggle then
                return
            end
            window.ActiveKeybindToggle.KeybindMode = "toggle"

            if Library.Keybinds[window.ActiveKeybindToggle] then
                Library.Keybinds[window.ActiveKeybindToggle].mode = "toggle"
            end

            if window.ActiveKeybindToggle.flag and Library.Flags[window.ActiveKeybindToggle.flag .. "_keybind"] then
                Library.Flags[window.ActiveKeybindToggle.flag .. "_keybind"].mode = "toggle"
                Library.save_flags()
            end

            TweenService:Create(window["kpw_ms"], TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.new(0, 8, 0, 42) }):Play()
            window.kpw_tl.TextColor3 = Color3.fromRGB(34, 29, 72)
            window.kpw_hl.TextColor3 = Color3.fromRGB(244, 244, 248)
        end)

        window.kpw_hb_h.MouseButton1Click:Connect(function()
            if not window.ActiveKeybindToggle then
                return
            end
            window.ActiveKeybindToggle.KeybindMode = "hold"

            if Library.Keybinds[window.ActiveKeybindToggle] then
                Library.Keybinds[window.ActiveKeybindToggle].mode = "hold"
            end

            if window.ActiveKeybindToggle.flag and Library.Flags[window.ActiveKeybindToggle.flag .. "_keybind"] then
                Library.Flags[window.ActiveKeybindToggle.flag .. "_keybind"].mode = "hold"
                Library.save_flags()
            end

            TweenService:Create(window.kpw_ms, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.new(0, 77, 0, 42) }):Play()
            window.kpw_tl.TextColor3 = Color3.fromRGB(244, 244, 248)
            window.kpw_hl.TextColor3 = Color3.fromRGB(34, 29, 72)
        end)

        UserInputService.InputBegan:Connect(function(input)
            if not window.WaitingForKey then
                return
            end

            window._bindingInput = input

            if input.KeyCode == Enum.KeyCode.End then
                window.WaitingForKey = false
                local activeKeybindToggle = window.ActiveKeybindToggle

                if activeKeybindToggle then
                    activeKeybindToggle.Keybind = nil
                    activeKeybindToggle.KeybindName = nil
                    Library.Keybinds[activeKeybindToggle] = nil

                    if activeKeybindToggle.flag then
                        Library.Flags[activeKeybindToggle.flag .. "_keybind"] = nil
                        Library.save_flags()
                    end

                    if activeKeybindToggle["72_text"] then
                        activeKeybindToggle["72_text"].Text = "···"
                        activeKeybindToggle["72_text"].TextColor3 = Color3.fromRGB(138, 138, 148)
                    end

                    if activeKeybindToggle["73_s"] then
                        TweenService:Create(activeKeybindToggle["73_s"], TweenInfo.new(0.2), { Transparency = 1 }):Play()
                    end
                end

                window.kpw_nbf_p.Text = "New bind"
                window.kpw_nbf_p.TextColor3 = Color3.fromRGB(138, 138, 148)
                TweenService:Create(window.kpw_nbf_s, TweenInfo.new(0.2), { Transparency = 1 }):Play()
                return
            end

            local pressedKey = fn33(input)
            if pressedKey == nil then
                return
            end

            if table.find(modifierKeys, pressedKey) then
                return
            end
            window.WaitingForKey = false
            local activeKeybindToggle = window.ActiveKeybindToggle
            if not activeKeybindToggle then
                return
            end
            activeKeybindToggle.Keybind = pressedKey
            activeKeybindToggle.KeybindName = fn34(pressedKey)

            if not activeKeybindToggle.KeybindMode then
                activeKeybindToggle.KeybindMode = "toggle"
            end

            Library.Keybinds[activeKeybindToggle] = { key = pressedKey, mode = activeKeybindToggle.KeybindMode, flag = activeKeybindToggle.flag }

            if activeKeybindToggle.flag then
                Library.Flags[activeKeybindToggle.flag .. "_keybind"] = {
                    keyName = pressedKey.Name,
                    keyType = pressedKey.EnumType == Enum.KeyCode and "KeyCode" or "UserInputType",
                    displayName = fn34(pressedKey),
                    mode = activeKeybindToggle.KeybindMode,
                }

                Library.save_flags()
            end

            window["kpw_nbf_p"].Text = fn34(pressedKey)
            window.kpw_nbf_p.TextColor3 = Color3.fromRGB(243, 243, 247)
            TweenService:Create(window.kpw_nbf_s, TweenInfo.new(0.2), { Transparency = 1 }):Play()

            if activeKeybindToggle["72_text"] then
                activeKeybindToggle["72_text"].Text = fn34(pressedKey)
                activeKeybindToggle["72_text"].TextColor3 = Color3.fromRGB(125, 109, 247)
            end

            if activeKeybindToggle["73_s"] then
                TweenService:Create(activeKeybindToggle["73_s"], TweenInfo.new(0.2), { Transparency = 0 }):Play()
            end
        end)

        UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then
                return
            end

            if window.WaitingForKey then
                return
            end

            -- the press that just assigned a key must not also trigger that key's toggle
            if window._bindingInput == input then
                window._bindingInput = nil
                return
            end
            local pressedKey = fn33(input)
            if pressedKey == nil then
                return
            end

            for k, keybind in pairs(Library.Keybinds) do
                if keybind.key == pressedKey and k.flag then
                    if keybind.mode == "toggle" then
                        -- InputBegan never repeats while a key is held, so no "held" guard is needed
                        -- (a guard could get stuck if the release event is lost, e.g. alt-tab)
                        pcall(function()
                            k:Toggle()
                        end)
                    elseif keybind.mode == "hold" then
                        k._keybindHeld = true

                        pcall(function()
                            k:Toggle(true)
                        end)
                    end
                end
            end
        end)

        UserInputService.InputEnded:Connect(function(input)
            local pressedKey = fn33(input)
            if pressedKey == nil then
                return
            end

            for k, keybind in pairs(Library.Keybinds) do
                if keybind.key == pressedKey and k.flag then
                    if keybind.mode == "toggle" then
                        k._keybindHeld = false
                    elseif keybind.mode == "hold" then
                        k._keybindHeld = false

                        pcall(function()
                            k:Toggle(false)
                        end)
                    end
                end
            end
        end)

        -- losing window focus never delivers InputEnded: release every "hold" keybind so nothing stays stuck on
        do
            local focusLost = RealUserInputService.WindowFocusReleased
            if focusLost then
                trackConnection(focusLost:Connect(function()
                    for k, keybind in pairs(Library.Keybinds) do
                        if keybind.mode == "hold" and k._keybindHeld then
                            k._keybindHeld = false
                            pcall(function()
                                k:Toggle(false)
                            end)
                        end
                    end
                end))
            end
        end

        window.cpw = Instance.new("Frame", window["1"])
        window.cpw.BorderSizePixel = 0
        window.cpw.BackgroundColor3 = Color3.fromRGB(9, 10, 15)
        window.cpw.ZIndex = 90
        window.cpw.Size = UDim2.new(0, 150, 0, 200)
        window.cpw.Position = UDim2.new(0, 500, 0, 200)
        window.cpw.Position = UDim2.new(-0.04, 1098, 0.286, 240)
        window.cpw.Name = "color_picker_window"
        window.cpw.Visible = false
        window.cpw.ClipsDescendants = true
        window.cpw:SetAttribute("fadeIsolated", true)
        window.cpw_c = Instance.new("UICorner", window.cpw)
        window.cpw_c["CornerRadius"] = UDim.new(0, 10)
        window.cpw_s = Instance.new("UIStroke", window.cpw)
        window.cpw_s.Transparency = 0.45
        window.cpw_s.Color = Color3.fromRGB(48, 48, 58)
        window.cpw_sh = Instance.new("UIShadow", window.cpw)
        window.cpw_sh.Transparency = 1
        window.cpw_sh:SetAttribute("fadeOriginal_Transparency", 1)
        window.cpw_pal = Instance.new("Frame", window.cpw)
        window.cpw_pal.BackgroundColor3 = Color3.fromRGB(0, 110, 255)
        window.cpw_pal.BorderSizePixel = 0
        window.cpw_pal.ClipsDescendants = true
        window.cpw_pal.Position = UDim2.new(0, 10, 0, 10)
        window.cpw_pal["Size"] = UDim2.new(0, 106, 0, 106)
        window.cpw_pal.ZIndex = 51
        window.cpw_pal.Name = "Palette"
        Instance.new("UICorner", window.cpw_pal).CornerRadius = UDim.new(0, 6)
        window.cpw_pal_w = Instance.new("Frame", window.cpw_pal)
        window.cpw_pal_w.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        window.cpw_pal_w.BorderSizePixel = 0
        window.cpw_pal_w.Size = UDim2.new(1, 0, 1, 0)
        window.cpw_pal_w.ZIndex = 51
        window.cpw_pal_w["Name"] = "WhiteOverlay"
        Instance.new("UICorner", window.cpw_pal_w).CornerRadius = UDim.new(0, 6)
        local numberSequence = NumberSequence.new
        local new = NumberSequenceKeypoint.new
        local constant = 1
        Instance.new("UIGradient", window.cpw_pal_w).Transparency = numberSequence({ NumberSequenceKeypoint.new(0, 0), new(constant, 1) })
        window.cpw_pal_b = Instance.new("Frame", window.cpw_pal)
        window.cpw_pal_b["BackgroundColor3"] = Color3.fromRGB(0, 0, 0)
        window.cpw_pal_b.BorderSizePixel = 0
        window.cpw_pal_b.Size = UDim2.new(1, 0, 1, 0)
        window.cpw_pal_b.ZIndex = 51
        window.cpw_pal_b.Name = "BlackOverlay"
        Instance.new("UICorner", window.cpw_pal_b).CornerRadius = UDim.new(0, 6)
        local uiGradient = Instance.new("UIGradient", window.cpw_pal_b)
        uiGradient.Rotation = 90
        local new2 = NumberSequenceKeypoint.new
        uiGradient.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), new2(1, 0) })
        window.cpw_pal_sel = Instance.new("Frame", window.cpw_pal)
        window.cpw_pal_sel["BackgroundTransparency"] = 1
        window.cpw_pal_sel["BorderSizePixel"] = 0
        window.cpw_pal_sel.Position = UDim2.new(0.9, 0, 0, 0)
        window.cpw_pal_sel["Size"] = UDim2.new(0, 10, 0, 10)
        window.cpw_pal_sel.ZIndex = 52
        window.cpw_pal_sel["Name"] = "Selector"
        Instance.new("UICorner", window.cpw_pal_sel).CornerRadius = UDim.new(0, 4)
        local instance2 = Instance.new("UIStroke", window.cpw_pal_sel)
        instance2.Color = Color3.fromRGB(255, 255, 255)
        instance2.Transparency = 0
        instance2.Thickness = 2
        window.cpw_hue = Instance.new("Frame", window.cpw)
        window.cpw_hue.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        window.cpw_hue.BorderSizePixel = 0
        window.cpw_hue.Position = UDim2.new(0, 124, 0, 10)
        window.cpw_hue.Size = UDim2.new(0, 12, 0, 106)
        window.cpw_hue.ZIndex = 51
        window.cpw_hue.Name = "HueStrip"
        Instance.new("UICorner", window.cpw_hue).CornerRadius = UDim.new(0, 5)
        local uiGradient2 = Instance.new("UIGradient", window.cpw_hue)
        local colorSequence = ColorSequence.new
        local keypoints = {}
        local keypoint = ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0))
        local keypoint2 = ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0))
        local keypoint3 = ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0))
        local keypoint4 = ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255))
        local keypoint5 = ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255))
        local keypoint6 = ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255))
        keypoints[1] = keypoint
        keypoints[2] = keypoint2
        keypoints[3] = keypoint3
        keypoints[4] = keypoint4
        keypoints[5] = keypoint5
        keypoints[6] = keypoint6

        do
            local values = table.pack(ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)))
            table.move(values, 1, values.n, 7, keypoints)
        end

        uiGradient2.Color = colorSequence(keypoints)
        uiGradient2.Rotation = 90
        window.cpw_hue_k = Instance.new("Frame", window.cpw_hue)
        window.cpw_hue_k["BackgroundColor3"] = Color3.fromRGB(255, 255, 255)
        window.cpw_hue_k.BorderSizePixel = 0
        window.cpw_hue_k.Position = UDim2.new(0, 0, 0, 0)
        window.cpw_hue_k.Size = UDim2.new(0, 12, 0, 9)
        window.cpw_hue_k["ZIndex"] = 52
        window.cpw_hue_k["Name"] = "Knob"
        Instance.new("UICorner", window.cpw_hue_k).CornerRadius = UDim.new(0, 4)
        local instance3 = Instance.new("UIStroke", window.cpw_hue_k)
        instance3.Color = Color3.fromRGB(31, 30, 38)
        instance3.Transparency = 0
        instance3.Thickness = 2
        window.cpw_alpha = Instance.new("Frame", window.cpw)
        window.cpw_alpha.BackgroundColor3 = Color3.fromRGB(42, 42, 52)
        window.cpw_alpha["BorderSizePixel"] = 0
        window.cpw_alpha.ClipsDescendants = true
        window.cpw_alpha.Position = UDim2.new(0, 10, 0, 124)
        window.cpw_alpha.Size = UDim2.new(0, 126, 0, 10)
        window.cpw_alpha.ZIndex = 51
        window.cpw_alpha.Name = "AlphaBar"
        Instance.new("UICorner", window.cpw_alpha).CornerRadius = UDim.new(0, 6)
        local imageLabel = Instance.new("ImageLabel", window.cpw_alpha)
        imageLabel.Name = "Checkers"
        imageLabel.BackgroundTransparency = 1
        imageLabel.BorderSizePixel = 0
        imageLabel.Image = "rbxassetid://18274452449"
        imageLabel.ImageColor3 = Color3.fromRGB(255, 255, 255)
        imageLabel.ImageTransparency = 0.6
        imageLabel.ScaleType = Enum.ScaleType.Tile
        imageLabel.TileSize = UDim2.new(0, 6, 0, 6)
        imageLabel.Size = UDim2.new(1, 0, 1, 0)
        imageLabel.ZIndex = 51
        window.cpw_alpha_ramp = Instance.new("Frame", window.cpw_alpha)
        window.cpw_alpha_ramp.BackgroundColor3 = Color3.fromRGB(28, 108, 221)
        window.cpw_alpha_ramp.BorderSizePixel = 0
        window.cpw_alpha_ramp.Size = UDim2.new(1, 0, 1, 0)
        window.cpw_alpha_ramp.ZIndex = 51
        window.cpw_alpha_ramp["Name"] = "Ramp"
        Instance.new("UICorner", window.cpw_alpha_ramp).CornerRadius = UDim.new(0, 6)
        local numberSequence2 = NumberSequence.new
        local new3 = NumberSequenceKeypoint.new
        local constant2 = 1
        local constant3 = 0
        Instance.new("UIGradient", window.cpw_alpha_ramp).Transparency = numberSequence2({ NumberSequenceKeypoint.new(0, 1), new3(constant2, constant3) })
        window.cpw_alpha_k = Instance.new("Frame", window.cpw_alpha)
        window.cpw_alpha_k.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        window.cpw_alpha_k.BorderSizePixel = 0
        window.cpw_alpha_k.Position = UDim2.new(0.93, 0, 0, 0)
        window.cpw_alpha_k["Size"] = UDim2.new(0, 9, 0, 10)
        window.cpw_alpha_k.ZIndex = 52
        window.cpw_alpha_k.Name = "Knob"
        Instance.new("UICorner", window.cpw_alpha_k).CornerRadius = UDim.new(0, 4)
        local instance4 = Instance.new("UIStroke", window.cpw_alpha_k)
        instance4.Color = Color3.fromRGB(30, 30, 38)
        instance4.Transparency = 0
        instance4.Thickness = 2
        window.cpw_hex = Instance.new("Frame", window.cpw)
        window.cpw_hex.BorderSizePixel = 0
        window.cpw_hex.BackgroundColor3 = Color3.fromRGB(22, 23, 31)
        window.cpw_hex.Position = UDim2.new(0, 10, 0, 142)
        window.cpw_hex.Size = UDim2.new(0, 126, 0, 24)
        window.cpw_hex.ZIndex = 51
        window.cpw_hex["Name"] = "HexField"
        Instance.new("UICorner", window.cpw_hex).CornerRadius = UDim.new(0, 6)
        window.cpw_hex_v = Instance.new("TextBox", window.cpw_hex)
        window.cpw_hex_v["BackgroundTransparency"] = 1
        window.cpw_hex_v["Position"] = UDim2.new(0, 9, 0, 0)
        window.cpw_hex_v["Size"] = UDim2.new(0, 108, 0, 24)
        window.cpw_hex_v.ZIndex = 51
        window.cpw_hex_v["FontFace"] = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
        window.cpw_hex_v.Text = "1C6CDDFF"
        window.cpw_hex_v.TextColor3 = Color3.fromRGB(244, 244, 248)
        window.cpw_hex_v["TextSize"] = 11
        window.cpw_hex_v.TextXAlignment = Enum.TextXAlignment.Left
        window.cpw_hex_v["ClearTextOnFocus"] = false
        window.cpw_hex_v.Name = "Value"
        window.ColorPickerState = { hue = 0.6, saturation = 0.87, value = 0.87, alpha = 1, isOpen = false, currentTarget = nil }
        local colorPickerState = window.ColorPickerState

        local function fn35()
            return Color3.fromHSV(colorPickerState.hue, colorPickerState.saturation, colorPickerState.value)
        end

        local function fn36()
            local color13 = fn35()
            return string.format("%02X%02X%02X%02X", math.floor(color13.R * 255 + 0.5), math.floor(color13.G * 255 + 0.5), math.floor(color13.B * 255 + 0.5), math.floor(colorPickerState.alpha * 255 + 0.5))
        end

        local function fn37()
            local sampledColor = fn35()
            TweenService:Create(window.cpw_pal, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundColor3 = Color3.fromHSV(colorPickerState.hue, 1, 1) }):Play()
            local constant4 = 0
            TweenService:Create(window.cpw_pal_sel, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.new(math.min(colorPickerState.saturation, 0.92), constant4, math.min(1 - colorPickerState.value, 0.92), 0) }):Play()
            local constant5 = 0
            TweenService:Create(window.cpw_hue_k, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.new(0, 0, math.min(colorPickerState.hue, 0.92), constant5) }):Play()
            local constant6 = 0
            local constant7 = 0
            TweenService:Create(window.cpw_alpha_k, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.new(math.min(colorPickerState.alpha, 0.93), constant6, constant7, 0) }):Play()
            TweenService:Create(window.cpw_alpha_ramp, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundColor3 = sampledColor }):Play()
            window.cpw_hex_v.Text = fn36()

            if colorPickerState.currentTarget then
                TweenService:Create(colorPickerState.currentTarget.swatch, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundColor3 = sampledColor }):Play()

                if colorPickerState.currentTarget.callback then
                    safeCall(colorPickerState.currentTarget.callback, sampledColor)
                end

                if colorPickerState.currentTarget.flag then
                    Library.Flags[colorPickerState.currentTarget.flag] = sampledColor
                    Library.save_flags()
                end
            end
        end

        local function closeColorPicker()
            colorPickerState.isOpen = false
            colorPickerState.currentTarget = nil
            TweenService:Create(window.cpw_sh, TweenInfo.new(0.2), { Transparency = 1 }):Play()
            local tween = TweenService:Create(window.cpw, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.new(0, 0, 0, 0) })

            tween.Completed:Once(function()
                window.cpw.Visible = false
            end)

            tween:Play()
        end

        window.closeColorPicker = closeColorPicker

        window.openColorPicker = function(arg, arg2, arg3)
            if window.cpw.Visible and colorPickerState.currentTarget and colorPickerState.currentTarget.swatch == arg then
                closeColorPicker()
                return
            end
            colorPickerState.isOpen = true
            colorPickerState.currentTarget = { swatch = arg, callback = arg2, flag = arg3 }
            local colorPickerState = colorPickerState
            local colorPickerState2 = colorPickerState
            local colorPickerState3 = colorPickerState
            local hue, saturation, brightness = arg.BackgroundColor3:ToHSV()
            colorPickerState.hue = hue
            colorPickerState2.saturation = saturation
            colorPickerState3.value = brightness
            colorPickerState.alpha = 1
            local absolutePosition = arg.AbsolutePosition
            local absolutePosition2 = window["1"].AbsolutePosition
            local pickerX = absolutePosition.X - absolutePosition2.X - 150 - 8
            local pickerY = absolutePosition.Y - absolutePosition2.Y - (178 - arg.AbsoluteSize.Y) / 2
            local screen = window["1"].AbsoluteSize
            if screen.X > 0 and screen.Y > 0 then
                pickerX = math.clamp(pickerX, 4, math.max(4, screen.X - 154))
                pickerY = math.clamp(pickerY, 4, math.max(4, screen.Y - 182))
            end
            window.cpw.Position = UDim2.new(0, pickerX, 0, pickerY)
            window.cpw.Size = UDim2.new(0, 0, 0, 0)
            window.cpw.Visible = true
            TweenService:Create(window.cpw_sh, TweenInfo.new(0.2), { Transparency = 0.55 }):Play()
            TweenService:Create(window.cpw, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.new(0, 150, 0, 178) }):Play()
            fn37()
        end

        local flag25 = false
        local textButton = Instance.new("TextButton", window.cpw_pal)
        textButton.AutoButtonColor = false
        textButton.ZIndex = 53
        textButton.BackgroundTransparency = 1
        textButton.Size = UDim2.new(1, 0, 1, 0)
        textButton.Text = ""
        textButton.Name = "Hit"

        local function fn38(arg)
            local absolutePosition = window.cpw_pal.AbsolutePosition
            local absoluteSize = window.cpw_pal.AbsoluteSize
            local constant4 = 0
            colorPickerState.saturation = math.clamp((arg.X - absolutePosition.X) / math.max(1, absoluteSize.X), constant4, 1)
            colorPickerState.value = 1 - math.clamp((arg.Y - absolutePosition.Y) / math.max(1, absoluteSize.Y), 0, 1)
            fn37()
        end

        textButton.MouseButton1Down:Connect(function()
            flag25 = true
            fn38(UserInputService:GetMouseLocation())
        end)

        UserInputService.InputChanged:Connect(function(input)
            if flag25 and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                fn38(input.Position)
            end
        end)

        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                flag25 = false
            end
        end)

        local flag26 = false
        local textButton2 = Instance.new("TextButton", window.cpw_hue)
        textButton2.AutoButtonColor = false
        textButton2.ZIndex = 53
        textButton2.BackgroundTransparency = 1
        textButton2.Size = UDim2.new(1, 0, 1, 0)
        textButton2.Text = ""
        textButton2.Name = "Hit"

        local function fn39(arg)
            local constant4 = 0
            colorPickerState.hue = math.clamp((arg.Y - window.cpw_hue.AbsolutePosition.Y) / math.max(1, window.cpw_hue.AbsoluteSize.Y), constant4, 0.999)
            fn37()
        end

        textButton2.MouseButton1Down:Connect(function()
            flag26 = true
            fn39(UserInputService:GetMouseLocation())
        end)

        UserInputService.InputChanged:Connect(function(input)
            if flag26 and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                fn39(input.Position)
            end
        end)

        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                flag26 = false
            end
        end)

        local flag27 = false
        local textButton3 = Instance.new("TextButton", window.cpw_alpha)
        textButton3.AutoButtonColor = false
        textButton3.ZIndex = 53
        textButton3.BackgroundTransparency = 1
        textButton3.Size = UDim2.new(1, 0, 1, 0)
        textButton3.Text = ""
        textButton3.Name = "Hit"

        local function fn40(arg)
            colorPickerState.alpha = math.clamp((arg.X - window.cpw_alpha.AbsolutePosition.X) / math.max(1, window.cpw_alpha.AbsoluteSize.X), 0, 1)
            fn37()
        end

        textButton3.MouseButton1Down:Connect(function()
            flag27 = true
            fn40(UserInputService:GetMouseLocation())
        end)

        UserInputService.InputChanged:Connect(function(input)
            if flag27 and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                fn40(input.Position)
            end
        end)

        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                flag27 = false
            end
        end)

        window.cpw_hex_v.FocusLost:Connect(function()
            local match, capture2, capture3, capture4 = window.cpw_hex_v.Text:gsub("#", ""):upper():match("^(%x%x)(%x%x)(%x%x)(%x?%x?)$")

            if match and (capture4 == "" or #capture4 == 2) then
                local tonumber = tonumber
                local constant4 = 16
                local color = Color3.fromRGB(tonumber(match, 16), tonumber(capture2, 16), tonumber(capture3, constant4))
                local colorPickerState = colorPickerState
                local colorPickerState2 = colorPickerState
                local colorPickerState3 = colorPickerState
                local hue, saturation, brightness = color:ToHSV()
                colorPickerState.hue = hue
                colorPickerState2.saturation = saturation
                colorPickerState3.value = brightness
                local colorPickerState4 = colorPickerState
                local alpha

                if capture4 ~= "" then
                    alpha = tonumber(capture4, 16) / 255
                else
                    alpha = 1
                end

                colorPickerState4.alpha = alpha
            end

            fn37()
        end)

        UserInputService.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                if window.cpw.Visible and colorPickerState.isOpen and colorPickerState.currentTarget then
                    local position = input.Position
                    local absolutePosition = window.cpw.AbsolutePosition
                    local absoluteSize = window.cpw.AbsoluteSize
                    local absolutePosition2 = colorPickerState.currentTarget.swatch.AbsolutePosition
                    local absoluteSize2 = colorPickerState.currentTarget.swatch.AbsoluteSize

                    if not (position.X >= absolutePosition.X and position.X <= absolutePosition.X + absoluteSize.X and position.Y >= absolutePosition.Y and position.Y <= absolutePosition.Y + absoluteSize.Y) and not (position.X >= absolutePosition2.X - 8 and position.X <= absolutePosition2.X + absoluteSize2.X + 8 and position.Y >= absolutePosition2.Y - 8 and position.Y <= absolutePosition2.Y + absoluteSize2.Y + 8) then
                        closeColorPicker()
                    end
                end
            end
        end)

        window["2b"] = Instance.new("Frame", window["2"])
        window["2b"]["BorderSizePixel"] = 0
        window["2b"]["BackgroundColor3"] = Color3.fromRGB(27, 27, 34)
        window["2b"].Size = UDim2.new(1, -158, 0, 22)
        window["2b"].Position = UDim2.new(0, 158, 0, 62)
        window["2b"].Name = "breadcrumb"
        window["2b"].BackgroundTransparency = 1
        window["2b"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window["2c"] = Instance.new("ImageLabel", window["2b"])
        window["2c"].BorderSizePixel = 0
        window["2c"]["ScaleType"] = Enum.ScaleType.Fit
        local icon = Library:GetIcon("chevron-right")
        local n2c = window["2c"]

        if icon then
            n2c.Image = icon.Url
            n2c.ImageRectOffset = icon.ImageRectOffset
            n2c.ImageRectSize = icon.ImageRectSize
        end

        window["2c"]["Size"] = UDim2.new(0, 15, 0, 15)
        window["2c"].BackgroundTransparency = 1
        window["2c"]["Name"] = "IMG_BreadcrumbIcon"
        window["2c"].Position = UDim2.new(0, 8, 0, 3)
        window["2c"]:SetAttribute("fadeOriginal_ImageTransparency", 0)
        window["2c"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window["2d"] = Instance.new("TextLabel", window["2b"])
        window["2d"]["TextSize"] = 12
        window["2d"]["TextXAlignment"] = Enum.TextXAlignment.Left
        window["2d"]["FontFace"] = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
        window["2d"].TextColor3 = Color3.fromRGB(143, 143, 154)
        window["2d"].BackgroundTransparency = 1
        window["2d"].Size = UDim2.new(0, 48, 0, 22)
        window["2d"].Text = ""
        window["2d"].Name = "Section"
        window["2d"].Position = UDim2.new(0, 25, 0, 0)
        window["2d"]:SetAttribute("fadeOriginal_TextTransparency", 0)
        window["2d"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window["2e"] = Instance.new("TextLabel", window["2b"])
        window["2e"]["TextSize"] = 18
        window["2e"].FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
        window["2e"].TextColor3 = Color3.fromRGB(106, 106, 117)
        window["2e"].BackgroundTransparency = 1
        window["2e"]["Size"] = UDim2.new(0, 25, 0, 26)
        window["2e"]["Text"] = ""
        window["2e"].Name = "Arrow"
        window["2e"].Position = UDim2.new(0, 72, 0, -4)
        window["2e"]:SetAttribute("fadeOriginal_TextTransparency", 0)
        window["2e"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window["2f"] = Instance.new("ImageLabel", window["2e"])
        window["2f"].BorderSizePixel = 0
        window["2f"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        window["2f"].Image = "rbxassetid://10709768347"
        window["2f"].Size = UDim2.new(0, 13, 0, 13)
        window["2f"]["BackgroundTransparency"] = 1
        window["2f"].Position = UDim2.new(0.28, 0, 0.30769, 0)
        window["2f"]:SetAttribute("fadeOriginal_ImageTransparency", 0)
        window["2f"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window["31"] = Instance.new("TextLabel", window["2b"])
        window["31"].TextSize = 12
        window["31"].TextXAlignment = Enum.TextXAlignment.Left
        window["31"].FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
        window["31"].TextColor3 = Color3.fromRGB(207, 207, 216)
        window["31"]["BackgroundTransparency"] = 1
        window["31"].Size = UDim2.new(0, 120, 0, 22)
        window["31"]["Text"] = ""
        window["31"].Name = "Element"
        window["31"]["Position"] = UDim2.new(0, 91, 0, 0)
        window["31"]:SetAttribute("fadeOriginal_TextTransparency", 0)
        window["31"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window["30"] = Instance.new("UIAspectRatioConstraint", window["2f"])
        local n2d = window["2d"]
        local n2e = window["2e"]
        local n312 = window["31"]

        local function fn41()
            local targetScale = window._targetScale or 1

            if targetScale <= 0 then
                targetScale = 1
            end

            local n41 = math.max(math.ceil(n2d.TextBounds.X / targetScale), 1)
            n2d.Size = UDim2.new(0, n41, 0, 22)
            n2d.Position = UDim2.new(0, 25, 0, 0)
            local n42 = 25 + n41 + 2
            n2e.Position = UDim2.new(0, n42, 0, -4)
            local n43 = n42 + 20 + 4
            local constant4 = 1
            n312.Size = UDim2.new(0, math.max(math.ceil(n312.TextBounds.X / targetScale), constant4), 0, 22)
            n312.Position = UDim2.new(0, n43, 0, 0)
        end

        n2d:GetPropertyChangedSignal("TextBounds"):Connect(fn41)
        n312:GetPropertyChangedSignal("TextBounds"):Connect(fn41)
        task.defer(fn41)
        window["32"] = Instance.new("TextLabel", window["2"])
        window["32"].TextSize = 13
        window["32"].TextXAlignment = Enum.TextXAlignment.Left
        window["32"]["FontFace"] = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
        window["32"].TextColor3 = Color3.fromRGB(243, 243, 247)
        window["32"].BackgroundTransparency = 1
        window["32"]["Size"] = UDim2.new(0, 200, 0, 16)
        window["32"].Text = ""
        window["32"].Name = "MainTitle"
        window["32"].Position = UDim2.new(0, 166, 0, 92)
        window["32"]:SetAttribute("fadeOriginal_TextTransparency", 0)
        window["32"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        window["33"] = Instance.new("TextLabel", window["2"])
        window["33"].TextSize = 13
        window["33"].TextXAlignment = Enum.TextXAlignment.Left
        window["33"].FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
        window["33"].TextColor3 = Color3.fromRGB(243, 243, 247)
        window["33"]["BackgroundTransparency"] = 1
        window["33"].Size = UDim2.new(0, 200, 0, 16)
        window["33"].Text = ""
        window["33"].Name = "ExtraTitle"
        window["33"].Position = UDim2.new(0, 444, 0, 92)
        window["33"]:SetAttribute("fadeOriginal_TextTransparency", 0)
        window["33"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        local UserInputService2 = UserInputService
        local n1 = window["1"]
        local n42 = window["4"]
        local toggleBusy = false

        window.SetVisible = function(arg, visible)
            if toggleBusy then
                return
            end
            local isVisible = n1.Enabled
            if visible == nil then
                visible = not isVisible
            end
            if visible == isVisible then
                return
            end
            toggleBusy = true
            local target = window._targetScale or 1

            if visible then
                n1.Enabled = true
                n42.Scale = 0
                local tween = TweenService:Create(n42, TweenInfo.new(0.65, Enum.EasingStyle.Back, Enum.EasingDirection.InOut), { Scale = target })
                tween.Completed:Once(function()
                    toggleBusy = false
                end)
                tween:Play()
            else
                if window.closePopups then
                    pcall(window.closePopups)
                end
                local tween = TweenService:Create(n42, TweenInfo.new(0.65, Enum.EasingStyle.Back, Enum.EasingDirection.InOut), { Scale = 0 })
                tween.Completed:Once(function()
                    n1.Enabled = false
                    toggleBusy = false
                end)
                tween:Play()
            end
        end

        UserInputService2.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then
                return
            end

            if input.KeyCode == Enum.KeyCode.RightControl or input.KeyCode == Enum.KeyCode.Insert or input.KeyCode == Enum.KeyCode.RightAlt or input.KeyCode == Enum.KeyCode.LeftAlt then
                window:SetVisible()
            end
        end)

        local n210 = window["2"]
        local flag28 = false
        local position = nil
        local position2 = nil

        n210.Active = true
        n210.Selectable = true

        local function fn42(arg)
            flag28 = true
            position = arg.Position
            position2 = n210.Position
        end

        local function fn43()
            flag28 = false
        end

        n210.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                fn42(input)
            end
        end)

        n210.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                fn43()
            end
        end)

        UserInputService2.InputChanged:Connect(function(input)
            if flag28 and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local n41 = input.Position - position
                n210.Position = UDim2.new(position2.X.Scale, position2.X.Offset + n41.X, position2.Y.Scale, position2.Y.Offset + n41.Y)
            end
        end)

        local function fn44(arg, arg2)
            local tween3 = TweenService:Create(arg, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), arg2)
            tween3:Play()
            return tween3
        end

        local presetClosing = false
        window["2a"].MouseButton1Click:Connect(function()
            local ef = window.ef

            if ef.Visible and not presetClosing then
                presetClosing = true
                local tween = fn44(ef, { Size = UDim2.new(0, 0, 0, 0) })
                tween.Completed:Once(function()
                    ef.Visible = false
                    presetClosing = false
                end)
                return
            end

            presetClosing = false
            if window.RefreshPresets then
                window.RefreshPresets()
            end
            local size = ef.Size
            if size.X.Offset <= 0 or size.Y.Offset <= 0 then
                size = UDim2.new(0, 236, 0, 490)
            end

            -- keep the panel on screen: beside the window if there is room, otherwise overlapping its right edge
            local scale = window._targetScale or 1
            local screen = window["1"].AbsoluteSize
            local right = window["2"].AbsolutePosition.X + (737 + 236) * scale
            if screen.X > 0 and right > screen.X - 4 then
                ef.Position = UDim2.new(0, 718 - 236 - 12, 0, 3)
            else
                ef.Position = UDim2.new(0, 737, 0, 3)
            end

            ef.Size = UDim2.new(0, 236, 0, 0)
            ef.Visible = true
            fn44(ef, { Size = size })
        end)

        local n242 = window["24"]
        local widget = window["23"]
        local n252 = window["25"]
        local n41 = 0
        local scrollingFrame = Instance.new("ScrollingFrame", window["2"])
        scrollingFrame.BorderSizePixel = 0
        scrollingFrame.BackgroundTransparency = 1
        scrollingFrame.Size = UDim2.new(0, 264, 0, 314)
        scrollingFrame.Position = UDim2.new(0, 166, 0, 118)
        scrollingFrame.ScrollBarThickness = 2
        scrollingFrame.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 90)
        scrollingFrame.ClipsDescendants = true
        scrollingFrame.Visible = false
        scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
        scrollingFrame.Name = "SearchScrollLeft"
        local uiListLayout2 = Instance.new("UIListLayout", scrollingFrame)
        uiListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
        uiListLayout2.Padding = UDim.new(0, 10)
        local scrollingFrame2 = Instance.new("ScrollingFrame", window["2"])
        scrollingFrame2.BorderSizePixel = 0
        scrollingFrame2.BackgroundTransparency = 1
        scrollingFrame2.Size = UDim2.new(0, 264, 0, 314)
        scrollingFrame2.Position = UDim2.new(0, 444, 0, 118)
        scrollingFrame2.ScrollBarThickness = 2
        scrollingFrame2.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 90)
        scrollingFrame2.ClipsDescendants = true
        scrollingFrame2.Visible = false
        scrollingFrame2.CanvasSize = UDim2.new(0, 0, 0, 0)
        scrollingFrame2.Name = "SearchScrollRight"
        local uiListLayout3 = Instance.new("UIListLayout", scrollingFrame2)
        uiListLayout3.SortOrder = Enum.SortOrder.LayoutOrder
        uiListLayout3.Padding = UDim.new(0, 10)

        uiListLayout2:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, uiListLayout2.AbsoluteContentSize.Y)
        end)

        uiListLayout3:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            scrollingFrame2.CanvasSize = UDim2.new(0, 0, 0, uiListLayout3.AbsoluteContentSize.Y)
        end)

        local function fn45(arg)
            local label = arg:FindFirstChild("Label", true)
            if label and label:IsA("TextLabel") then
                return label.Text
            end
            return arg.Name
        end

        n242.Focused:Connect(function()
            TweenService:Create(n252, TweenInfo.new(0.2), { Transparency = 0 }):Play()
        end)

        n242.FocusLost:Connect(function()
            TweenService:Create(n252, TweenInfo.new(0.2), { Transparency = 1 }):Play()
        end)

        local function rowLabelText(row)
            local label = row:FindFirstChild("Label", true)
            if label and label:IsA("TextLabel") then
                return label.Text
            end
            return nil
        end

        local function isCard(inst)
            return inst:GetAttribute("UICard") == true
        end

        local function eachEntry(fn)
            for _, tab in ipairs(window.Tabs) do
                for _, entry in ipairs(tab.AllContainers or {}) do
                    fn(tab, entry)
                end
            end
        end

        local function splitContent(content)
            local cards, titles = {}, {}
            if isCard(content) then
                cards[1] = content
            else
                for _, child in ipairs(content:GetChildren()) do
                    if child:IsA("GuiObject") then
                        if isCard(child) then
                            table.insert(cards, child)
                        else
                            table.insert(titles, child)
                        end
                    end
                end
            end
            return cards, titles
        end

        n242:GetPropertyChangedSignal("Text"):Connect(function()
            local lowered = string.lower(n242.Text)

            if lowered == "" then
                widget.Visible = true
                scrollingFrame.Visible = false
                scrollingFrame2.Visible = false

                eachEntry(function(tab, entry)
                    local content = entry.content
                    if not content then
                        return
                    end
                    if content.Parent ~= entry.container then
                        content.Parent = entry.container
                    end
                    content.Position = UDim2.new(0, 0, 0, 0)
                    local cards, titles = splitContent(content)
                    for _, title in ipairs(titles) do
                        title.Visible = true
                    end
                    for _, card in ipairs(cards) do
                        local hasRows = false
                        for _, row in ipairs(card:GetChildren()) do
                            if row:IsA("GuiObject") then
                                row.Visible = true
                                hasRows = true
                            end
                        end
                        card.Visible = hasRows
                    end
                    if not isCard(content) then
                        content.Visible = true
                    end
                    entry.container.Visible = tab == window.CurrentTabs[entry.section]
                end)
            else
                widget.Visible = false
                scrollingFrame.Visible = true
                scrollingFrame2.Visible = true
                local orderLeft, orderRight = 0, 0

                eachEntry(function(tab, entry)
                    local content = entry.content
                    if not content then
                        return
                    end
                    local cards, titles = splitContent(content)
                    local any = false

                    for _, card in ipairs(cards) do
                        local cardMatch = false
                        for _, row in ipairs(card:GetChildren()) do
                            if row:IsA("GuiObject") then
                                local text = rowLabelText(row)
                                local hit = text ~= nil and string.find(string.lower(text), lowered, 1, true) ~= nil
                                row.Visible = hit
                                cardMatch = cardMatch or hit
                            end
                        end
                        card.Visible = cardMatch
                        any = any or cardMatch
                    end

                    for _, title in ipairs(titles) do
                        title.Visible = any
                    end

                    entry.container.Visible = false

                    if any then
                        content.Visible = true
                        content.Position = UDim2.new(0, 0, 0, 0)
                        if entry.section == "right" then
                            content.Parent = scrollingFrame2
                            content.LayoutOrder = orderRight
                            orderRight = orderRight + 1
                        else
                            content.Parent = scrollingFrame
                            content.LayoutOrder = orderLeft
                            orderLeft = orderLeft + 1
                        end
                    elseif content.Parent ~= entry.container then
                        content.Parent = entry.container
                    end
                end)
            end
        end)

        local widget2 = window["ef"]
        local presetScroll = Instance.new("ScrollingFrame", widget2)
        presetScroll.Name = "PresetList"
        presetScroll.BackgroundTransparency = 1
        presetScroll.BorderSizePixel = 0
        presetScroll.Position = UDim2.new(0, 0, 0, 98)
        presetScroll.Size = UDim2.new(1, 0, 1, -106)
        presetScroll.ScrollBarThickness = 2
        presetScroll.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 90)
        presetScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        presetScroll.ClipsDescendants = true
        presetScroll.ZIndex = 61
        local fc = window.fc
        local n100 = window["100"]
        local ff = window.ff
        local f7 = window.f7
        local n282 = window["28"]
        local TweenService = game:GetService("TweenService")
        local configProfiles = { "Legit PvP", "Rage HVH" }
        local color = Color3.fromRGB(25, 24, 43)
        local color2 = Color3.fromRGB(31, 30, 39)
        local color3 = Color3.fromRGB(31, 30, 39)
        local color4 = Color3.fromRGB(150, 150, 161)
        local color5 = Color3.fromRGB(243, 243, 247)
        local color6 = Color3.fromRGB(120, 120, 131)
        local color7 = Color3.fromRGB(150, 150, 161)
        local color8 = Color3.fromRGB(120, 120, 131)
        local color9 = Color3.fromRGB(224, 82, 76)
        local color10 = Color3.fromRGB(125, 109, 247)
        local color11 = Color3.fromRGB(150, 150, 161)
        local color12 = Color3.fromRGB(125, 109, 247)
        local list = {}
        local passed = nil
        local flag29 = false
        local flag30 = true
        local imageLabel2 = Instance.new("ImageLabel")
        imageLabel2.Name = "indicator"
        imageLabel2.BackgroundTransparency = 1
        imageLabel2.BorderSizePixel = 0
        imageLabel2.Size = UDim2.new(0, 3, 0, 18)
        imageLabel2.Image = "rbxassetid://90362801488029"
        imageLabel2.ImageColor3 = color10
        imageLabel2.ZIndex = 62

        local function fn46()
            local items = {}

            for k, flagValue in Library.Flags do
                if type(flagValue) == "table" then
                    local items2 = {}

                    for k2, entry in flagValue do
                        items2[k2] = entry
                    end

                    items[k] = items2
                else
                    items[k] = flagValue
                end
            end

            return items
        end

        local function fn47(arg)
            if not arg then
                return
            end

            for k in pairs(Library.Flags) do
                if k ~= "__lastPreset" then
                    Library.Flags[k] = nil
                end
            end

            for k, passedValue in arg do
                Library.Flags[k] = passedValue
            end
        end

        local function fn48(arg)
            local items = {}

            for k, value in pairs(arg) do
                if k ~= "__lastPreset" then
                    if typeof(value) == "Color3" then
                        items[k] = { __type = "Color3", R = value.R, G = value.G, B = value.B }
                    else
                        items[k] = value
                    end
                end
            end

            return items
        end

        local function fn49(arg)
            if not arg then
                return {}
            end
            local items = {}

            for k, value in pairs(arg) do
                if type(value) == "table" and value.__type == "Color3" then
                    items[k] = Color3.new(value.R or 0, value.G or 0, value.B or 0)
                elseif type(value) == "table" and value.R ~= nil and value.G ~= nil and value.B ~= nil and value.A == nil and value.__type == nil and value.keyName == nil then
                    items[k] = Color3.new(value.R, value.G, value.B)
                else
                    items[k] = value
                end
            end

            return items
        end

        local function fn50()
            if flag30 then
                return
            end

            if passed and not window.ApplyingPreset then
                passed.flags = fn46()
            end

            for _, entry in list do
                local callResult = fn48(entry.flags or {})
                Library:save_preset(entry.name, callResult)
            end

            if passed then
                Library.Flags.__lastPreset = passed.name
            else
                Library.Flags.__lastPreset = nil
            end

            Library.save_flags()
        end

        local function refreshPresets()
            local lowered = string.lower(fc.Text or "")
            local list2 = {}

            for _, entry in list do
                if lowered == "" or string.find(string.lower(entry.name), lowered, 1, true) then
                    table.insert(list2, entry)
                end
            end

            if flag29 then
                table.sort(list2, function(arg, arg2)
                    return string.lower(arg.name) < string.lower(arg2.name)
                end)
            end

            for _, entry in list do
                entry.row.Visible = false
            end

            for k, entry in list2 do
                entry.row.Visible = true
                entry.row.Position = UDim2.new(0, 14, 0, (k - 1) * 42)
            end

            presetScroll.CanvasSize = UDim2.new(0, 0, 0, #list2 * 42)
            widget2.Size = UDim2.new(0, 236, 0, math.min(490, math.max(300, 98 + #list2 * 42 + 14)))
        end

        window.RefreshPresets = refreshPresets

        -- called by Library.save_flags: keeps the active preset file in sync with the live settings
        window.SaveActivePreset = function()
            if flag30 or not passed or window.ApplyingPreset then
                return
            end
            passed.flags = fn46()
            Library:save_preset(passed.name, fn48(passed.flags))
            -- autosaved from here on; remember which preset is active
        end

        local function fn51()
            for _, entry in list do
                local flag31 = entry == passed
                TweenService:Create(entry.row, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundColor3 = flag31 and color3 or color }):Play()
                entry.nameLabel.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", flag31 and Enum.FontWeight.SemiBold or Enum.FontWeight.Medium, Enum.FontStyle.Normal)
                entry.nameLabel.TextColor3 = flag31 and color5 or color4
                entry.editIcon.ImageColor3 = flag31 and color7 or color6
                entry.deleteIcon.ImageColor3 = flag31 and color9 or color8
            end

            if passed and imageLabel2.Parent ~= nil then
                imageLabel2.Parent = passed.row
                imageLabel2.Position = UDim2.new(0, 0, 0, 8)
                n282.Text = passed.name
            end
        end

        local function fn52(arg)
            if passed == arg then
                return
            end

            if passed then
                passed.flags = fn46()
            end

            passed = arg
            window.ApplyingPreset = true

            for k, value in pairs(Library.Flags) do
                if k ~= "__lastPreset" and type(value) == "boolean" then
                    Library.Flags[k] = false
                end
            end

            for _, widget in ipairs(window.Widgets) do
                widget()
            end

            fn47(arg.flags)

            for _, widget in ipairs(window.Widgets) do
                widget()
            end

            window.ApplyingPreset = false
            fn51()
            fn50()
        end

        local function fn53(text2, flags, arg)
            local frame = Instance.new("Frame")
            frame.Name = "Config_" .. text2:gsub("%s", "_")
            frame.Parent = presetScroll
            frame.BackgroundTransparency = 0
            frame.BackgroundColor3 = color
            frame.BorderSizePixel = 0
            frame.Position = UDim2.new(0, 14, 0, 0)
            frame.Size = UDim2.new(0, 208, 0, 34)
            frame.ZIndex = 61
            Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
            local textLabel = Instance.new("TextLabel")
            textLabel.Name = "Name"
            textLabel.Parent = frame
            textLabel.BackgroundTransparency = 1
            textLabel.Position = UDim2.new(0, 14, 0, 0)
            textLabel.Size = UDim2.new(0, 130, 0, 34)
            textLabel.ZIndex = 61
            textLabel.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
            textLabel.Text = text2
            textLabel.TextColor3 = color4
            textLabel.TextSize = 12
            textLabel.TextXAlignment = Enum.TextXAlignment.Left
            textLabel.TextTruncate = Enum.TextTruncate.AtEnd
            local imageLabel3 = Instance.new("ImageLabel")
            imageLabel3.Name = "IMG_Edit"
            imageLabel3.Parent = frame
            imageLabel3.BackgroundTransparency = 1
            imageLabel3.Position = UDim2.new(0, 150, 0, 9)
            imageLabel3.Size = UDim2.new(0, 16, 0, 16)
            imageLabel3.ZIndex = 61
            imageLabel3.Image = "rbxassetid://131819263664272"
            imageLabel3.ImageColor3 = color6
            imageLabel3.ScaleType = Enum.ScaleType.Fit
            local imageLabel4 = Instance.new("ImageLabel")
            imageLabel4.Name = "IMG_Delete"
            imageLabel4.Parent = frame
            imageLabel4.BackgroundTransparency = 1
            imageLabel4.Position = UDim2.new(0, 178, 0, 9)
            imageLabel4.Size = UDim2.new(0, 16, 0, 16)
            imageLabel4.ZIndex = 61
            imageLabel4.Image = "rbxassetid://126010725826757"
            imageLabel4.ImageColor3 = color8
            imageLabel4.ScaleType = Enum.ScaleType.Fit
            local presetRecord = { name = text2 }
            presetRecord.flags = flags or fn46()
            presetRecord.row = frame
            presetRecord.nameLabel = textLabel
            presetRecord.editIcon = imageLabel3
            presetRecord.deleteIcon = imageLabel4
            table.insert(list, presetRecord)
            local textButton4 = Instance.new("TextButton")
            textButton4.Name = "Hit_Select"
            textButton4.Parent = frame
            textButton4.AutoButtonColor = false
            textButton4.BackgroundTransparency = 1
            textButton4.Size = UDim2.new(0, 144, 1, 0)
            textButton4.Position = UDim2.new(0, 0, 0, 0)
            textButton4.ZIndex = 62
            textButton4.Text = ""

            textButton4.MouseEnter:Connect(function()
                if presetRecord ~= passed then
                    local backgroundColor = { BackgroundColor3 = color2 }
                    TweenService:Create(frame, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), backgroundColor):Play()
                end
            end)

            textButton4.MouseLeave:Connect(function()
                if presetRecord ~= passed then
                    local backgroundColor = { BackgroundColor3 = color }
                    TweenService:Create(frame, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), backgroundColor):Play()
                end
            end)

            textButton4.MouseButton1Click:Connect(function()
                fn52(presetRecord)
            end)

            local textButton5 = Instance.new("TextButton")
            textButton5.Name = "Hit_Edit"
            textButton5.Parent = frame
            textButton5.AutoButtonColor = false
            textButton5.BackgroundTransparency = 1
            textButton5.Size = UDim2.new(0, 24, 0, 24)
            textButton5.Position = UDim2.new(0, 146, 0, 5)
            textButton5.ZIndex = 63
            textButton5.Text = ""

            textButton5.MouseButton1Click:Connect(function()
                local textBox = Instance.new("TextBox")
                textBox.Parent = frame
                textBox.BackgroundColor3 = color3
                textBox.BorderSizePixel = 0
                textBox.Position = UDim2.new(0, 10, 0, 5)
                textBox.Size = UDim2.new(0, 132, 0, 24)
                textBox.ZIndex = 64
                textBox.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
                textBox.Text = presetRecord.name
                textBox.TextColor3 = color5
                textBox.TextSize = 12
                textBox.TextXAlignment = Enum.TextXAlignment.Left
                textBox.ClearTextOnFocus = false
                Instance.new("UICorner", textBox).CornerRadius = UDim.new(0, 6)
                textBox:CaptureFocus()

                textBox.FocusLost:Connect(function()
                    local name = textBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
                    if name ~= "" then
                        name = sanitizeName(name):sub(1, 24)
                    end

                    local clash = false
                    for _, other in list do
                        if other ~= presetRecord and other.name == name then
                            clash = true
                        end
                    end

                    if name ~= "" and not clash then
                        local name2 = presetRecord.name
                        presetRecord.name = name
                        textLabel.Text = name

                        if presetRecord == passed then
                            n282.Text = name
                        end

                        if name2 ~= name then
                            pcall(function()
                                delfile(ConfigFolder .. "/Presets/" .. sanitizeName(name2) .. ".json")
                            end)
                        end
                    end

                    textBox:Destroy()
                    refreshPresets()
                    fn50()
                end)
            end)

            local textButton6 = Instance.new("TextButton")
            textButton6.Name = "Hit_Delete"
            textButton6.Parent = frame
            textButton6.AutoButtonColor = false
            textButton6.BackgroundTransparency = 1
            textButton6.Size = UDim2.new(0, 24, 0, 24)
            textButton6.Position = UDim2.new(0, 174, 0, 5)
            textButton6.ZIndex = 63
            textButton6.Text = ""

            textButton6.MouseButton1Click:Connect(function()
                if #list <= 1 then
                    return
                end

                for k, entry in list do
                    if entry == presetRecord then
                        table.remove(list, k)
                        break
                    end
                end

                pcall(function()
                    delfile(ConfigFolder .. "/Presets/" .. sanitizeName(presetRecord.name) .. ".json")
                end)

                if imageLabel2.Parent == frame then
                    imageLabel2.Parent = nil
                end

                frame:Destroy()

                if passed == presetRecord then
                    passed = nil

                    if list[1] then
                        fn52(list[1])
                    else
                        n282.Text = "Config 1"
                    end
                end

                refreshPresets()
                fn50()
            end)

            if arg then
                passed = presetRecord
            end

            refreshPresets()
            fn51()
            fn50()
            return presetRecord
        end

        local presetNames = Library:list_presets()

        if #presetNames > 0 then
            table.sort(presetNames, function(arg, arg2)
                return arg < arg2
            end)

            for _, entry in presetNames do
                local loadedPreset = Library:load_preset(entry)

                if loadedPreset then
                    fn53(entry, fn49(loadedPreset), false)
                end
            end
        else
            for k, entry in configProfiles do
                fn53(entry, nil, k == 1)
            end
        end

        if #presetNames > 0 and not passed then
            local lastName = Library.Flags.__lastPreset
            for _, entry in list do
                if entry.name == lastName then
                    passed = entry
                end
            end
            passed = passed or list[1]
            if passed then
                -- the main flags file is the live state of the last active preset
                passed.flags = fn46()
            end
        end

        flag30 = false
        fn50()

        fc:GetPropertyChangedSignal("Text"):Connect(function()
            refreshPresets()
        end)

        n100.MouseButton1Click:Connect(function()
            flag29 = not flag29
            TweenService:Create(ff, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { ImageColor3 = flag29 and color12 or color11 }):Play()
            refreshPresets()
        end)

        f7.MouseButton1Click:Connect(function()
            if passed then
                passed.flags = fn46()
            end
            local str10 = "Config " .. tostring(#list + 1)
            local constant4 = 1

            local function fn54(arg)
                for _, entry in list do
                    if entry.name == arg then
                        return true
                    end
                end

                return false
            end

            local str11 = str10

            while fn54(str11) do
                constant4 += 1
                str11 = str10 .. " (" .. constant4 .. ")"
            end

            local callResult = fn53(str11, fn46(), true)
            fn52(callResult)
        end)

        window.closePopups = function()
            if window.DropdownPopup and window.DropdownPopup.Visible and window.closeDropdownPopup then
                window.closeDropdownPopup()
            end
            if window.cpw and window.cpw.Visible and window.closeColorPicker then
                window.closeColorPicker()
            end
            if window.kpw and window.kpw.Visible and window.closeKeybindPopup then
                window.closeKeybindPopup()
            end
        end

        refreshPresets()
        fn51()
        return window
    end

    Library.Create_Tab = function(arg, arg2)
        local tab = { Hover = false, Active = false, Section = "left" }

        window.CreateViewport = window.CreateViewport or function(section, name)
            local viewport = Instance.new("ScrollingFrame", window["2"])
            viewport.Name = tostring(name) .. "_viewport"
            viewport.BackgroundTransparency = 1
            viewport.BorderSizePixel = 0
            viewport.Size = UDim2.new(0, 264, 0, 314)
            viewport.Position = UDim2.new(0, section == "right" and 444 or 166, 0, 118)
            viewport.ScrollBarThickness = 2
            viewport.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 90)
            viewport.ScrollingDirection = Enum.ScrollingDirection.Y
            viewport.CanvasSize = UDim2.new(0, 0, 0, 0)
            viewport.AutomaticCanvasSize = Enum.AutomaticSize.Y
            viewport.ClipsDescendants = true
            viewport.Visible = false
            viewport:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
                if window.closePopups then
                    pcall(window.closePopups)
                end
            end)
            return viewport
        end

        local options = Library:validate({
            name = "Preview Tab",
            section_name = "General",
            section = "left",
            icon = "rbxassetid://83752373575368",
        }, arg2 or {})

        tab.Section = string.lower(tostring(options.section or "left")) == "right" and "right" or "left"
        table.insert(window.Tabs, tab)

        if not window.CurrentTabs[tab.Section] then
            window.CurrentTabs[tab.Section] = tab
        end

        if window.CurrentTabs[tab.Section] == tab then
            if tab.Section == "right" then
                window["33"].Text = options.name
            else
                window["31"].Text = options.section_name or "General"
                window["2d"].Text = options.name
                window["32"]["Text"] = options.name
            end
        end

        tab["12"] = Instance.new("Frame", window.TabContainer)
        tab["12"].BorderSizePixel = 0
        tab["12"].BackgroundColor3 = Color3.fromRGB(21, 21, 26)
        tab["12"]["Size"] = UDim2.new(1, 0, 0, 25)
        tab["12"]["Position"] = UDim2.new(0, 0, 0, 90)
        tab["12"]["Name"] = options.name
        tab["12"].BackgroundTransparency = 1
        tab["12"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        tab["13"] = Instance.new("ImageLabel", tab["12"])
        tab["13"].ZIndex = 2
        tab["13"]["BorderSizePixel"] = 0
        tab["13"].ScaleType = Enum.ScaleType.Fit
        tab["13"].ImageColor3 = Color3.fromRGB(143, 143, 154)
        local customIcon = Library:GetCustomIcon(options.icon)

        if customIcon then
            local n132 = tab["13"]
            n132.Image = customIcon.Url
            n132.ImageRectOffset = customIcon.ImageRectOffset or Vector2.zero
            n132.ImageRectSize = customIcon.ImageRectSize or Vector2.zero
        end

        tab["13"].Size = UDim2.new(0, 14, 0, 14)
        tab["13"].BackgroundTransparency = 1
        tab["13"].Name = "IMG_Icon"
        tab["13"].Position = UDim2.new(0, 22, 0, 6)
        tab["13"]:SetAttribute("fadeOriginal_ImageTransparency", 0)
        tab["13"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        tab["14"] = Instance.new("TextLabel", tab["12"])
        tab["14"]["ZIndex"] = 2
        tab["14"]["TextSize"] = 12
        tab["14"].TextXAlignment = Enum.TextXAlignment.Left
        tab["14"].FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
        tab["14"].TextColor3 = Color3.fromRGB(143, 143, 154)
        tab["14"]["BackgroundTransparency"] = 1
        tab["14"].Size = UDim2.new(1, -50, 0, 26)
        tab["14"]["Text"] = options.name
        tab["14"]["Name"] = "Label"
        tab["14"].Position = UDim2.new(0, 43, 0, 0)
        tab["14"].TextScaled = true
        local uiTextSizeConstraint = Instance.new("UITextSizeConstraint", tab["14"])
        uiTextSizeConstraint.MaxTextSize = 12
        uiTextSizeConstraint.MinTextSize = 7
        tab["14"]:SetAttribute("fadeOriginal_TextTransparency", 0)
        tab["14"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
        tab["15"] = Instance.new("TextButton", tab["12"])
        tab["15"].AutoButtonColor = false
        tab["15"].ZIndex = 3
        tab["15"]["BackgroundTransparency"] = 1
        tab["15"]["Size"] = UDim2.new(1, 0, 1, 0)
        tab["15"]["Text"] = ""
        tab["15"].Name = "Hit"
        tab["15"]:SetAttribute("fadeOriginal_TextTransparency", 0)
        tab["15"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)

        if window.CurrentTabs[tab.Section] == tab then
            if tab.Section == "right" then
                window["33"].Text = options.name
            else
                window["31"].Text = options.section_name or "General"
                window["2d"].Text = options.name
                window["32"].Text = options.name
            end
        end

        local viewport = window.CreateViewport(tab.Section, options.name)
        tab.ContentContainer = Instance.new("Frame", viewport)
        tab.ContentContainer.BorderSizePixel = 0
        tab.ContentContainer.BackgroundColor3 = Color3.fromRGB(14, 15, 20)
        tab.ContentContainer.AutomaticSize = Enum.AutomaticSize.Y
        tab.ContentContainer.Size = UDim2.new(0, 264, 0, 0)
        tab.ContentContainer.Position = UDim2.new(0, 0, 0, 0)
        tab.ContentContainer:SetAttribute("UICard", true)
        tab.ContentContainer.Name = options.name .. "_content"
        tab.ContentContainer:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
        viewport.Visible = window.CurrentTabs[tab.Section] == tab
        Instance.new("UICorner", tab.ContentContainer).CornerRadius = UDim.new(0, 10)
        local shadow = Instance.new("UIShadow", tab.ContentContainer)
        shadow.Transparency = 0.55
        shadow:SetAttribute("fadeOriginal_Transparency", 0.55)
        local layoutOrder = Enum.SortOrder.LayoutOrder
        Instance.new("UIListLayout", tab.ContentContainer).SortOrder = layoutOrder
        tab.AllContainers = { { container = viewport, content = tab.ContentContainer, section = tab.Section } }

        tab.Activate = function()
            if not tab.Active then
                local items = {}

                for _, container in tab.AllContainers do
                    items[container.section] = true
                end

                for k in pairs(items) do
                    if window.CurrentTabs[k] ~= nil and window.CurrentTabs[k] ~= tab then
                        window.CurrentTabs[k]:Deactivate()
                    end
                end

                tab.Active = true

                for _, container in tab.AllContainers do
                    window.CurrentTabs[container.section] = tab
                    container.container.Visible = true
                end
            end
        end

        tab.Deactivate = function()
            if tab.Active then
                tab.Active = false
                tab.Hover = false

                for _, container in tab.AllContainers do
                    container.container.Visible = false
                end
            end
        end

        local WHITE, HOVER_ICON, GRAY = Color3.fromRGB(255, 255, 255), Color3.fromRGB(200, 200, 200), Color3.fromRGB(143, 143, 154)

        window.RefreshTabVisuals = window.RefreshTabVisuals or function()
            for _, t in ipairs(window.Tabs) do
                local isCurrent = window.CurrentTabs[t.Section] == t
                if isCurrent then
                    t["13"].ImageColor3 = WHITE
                    t["14"].TextColor3 = WHITE
                elseif t.Hover then
                    t["13"].ImageColor3 = HOVER_ICON
                    t["14"].TextColor3 = WHITE
                else
                    t["13"].ImageColor3 = GRAY
                    t["14"].TextColor3 = GRAY
                end
            end
        end

        -- indicator + highlight follow the selected tab (pure layout maths: works before the first render, any UIScale)
        window.MoveSelection = window.MoveSelection or function(instant)
            local selected = window.SelectedTab
            if not selected or not window.Indicator or not window.e then
                return
            end
            local index = table.find(window.Tabs, selected)
            if not index then
                return
            end
            local layout = window.TabContainer:FindFirstChildOfClass("UIListLayout")
            local pad = layout and layout.Padding.Offset or 6
            local tabHeight = selected["12"].Size.Y.Offset
            local top = window.TabContainer.Position.Y.Offset + (index - 1) * (tabHeight + pad)
            local indicatorPos = UDim2.new(0, 0, 0, top + (tabHeight - window.Indicator.Size.Y.Offset) / 2)
            local highlightPos = UDim2.new(0, 8, 0, top + (tabHeight - window.e.Size.Y.Offset) / 2)
            window.e.Visible = true
            if instant then
                window.Indicator.Position = indicatorPos
                window.e.Position = highlightPos
            else
                TweenService:Create(window.Indicator, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = indicatorPos }):Play()
                TweenService:Create(window.e, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = highlightPos }):Play()
            end
        end

        -- squeeze the tab list when there are many tabs so none can overlap the user card
        do
            local layout = window.TabContainer:FindFirstChildOfClass("UIListLayout")
            local count = #window.Tabs
            if layout and count > 1 then
                local fit = math.floor((274 - 25 * count) / (count - 1))
                layout.Padding = UDim.new(0, math.clamp(fit, 0, 6))
            end
            window.TabContainer.ClipsDescendants = true
        end

        tab["15"].MouseEnter:Connect(function()
            tab.Hover = true
            window.RefreshTabVisuals()
        end)

        tab["15"].MouseLeave:Connect(function()
            tab.Hover = false
            window.RefreshTabVisuals()
        end)

        tab["15"].MouseButton1Click:Connect(function()
            if window.closePopups then
                pcall(window.closePopups)
            end

            tab:Activate()
            window.SelectedTab = tab

            if tab.Section == "right" then
                window["33"].Text = options.name
            else
                window["31"].Text = options.section_name or "General"
                window["2d"].Text = options.name
                window["32"].Text = options.name
            end

            window.RefreshTabVisuals()
            window.MoveSelection(false)
        end)

        if window.CurrentTabs[tab.Section] == tab then
            tab:Activate()
            if not window.SelectedTab then
                window.SelectedTab = tab
                if tab.Section == "right" then
                    window["33"].Text = options.name
                else
                    window["31"].Text = options.section_name or "General"
                    window["2d"].Text = options.name
                    window["32"].Text = options.name
                end
            end
        end

        window.RefreshTabVisuals()
        window.MoveSelection(true)

        tab.Create_Toggle = function(arg3, arg4)
            arg4 = arg4 or {}
            arg4.name = tostring(arg4.name or "Toggle")
            arg4.flag = arg4.flag or Library:auto_flag("toggle", arg4.name)
            local initializing = true
            local activeKeybindToggle = { State = false, flag = arg4.flag, Keybind = nil, WaitingForKey = false }
            activeKeybindToggle["70"] = Instance.new("Frame", arg4.tab and arg4.tab.ContentContainer or tab.ContentContainer)
            activeKeybindToggle["70"].BackgroundColor3 = Color3.fromRGB(39, 39, 47)
            activeKeybindToggle["70"].Size = UDim2.new(1, 0, 0, 38)
            activeKeybindToggle["70"]["Name"] = arg4.name .. "_toggle"
            activeKeybindToggle["70"].LayoutOrder = 0
            activeKeybindToggle["70"].BackgroundTransparency = 1
            activeKeybindToggle["70"]:SetAttribute("staggerBase", UDim2.new(0, 0, 0, 0))
            activeKeybindToggle["70"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
            activeKeybindToggle["71"] = Instance.new("TextLabel", activeKeybindToggle["70"])
            activeKeybindToggle["71"].TextSize = 12
            activeKeybindToggle["71"].TextXAlignment = Enum.TextXAlignment.Left
            activeKeybindToggle["71"]["FontFace"] = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
            activeKeybindToggle["71"].TextColor3 = Color3.fromRGB(143, 143, 154)
            activeKeybindToggle["71"].BackgroundTransparency = 1
            activeKeybindToggle["71"]["Size"] = UDim2.new(0, 150, 0, 38)
            activeKeybindToggle["71"].TextTruncate = Enum.TextTruncate.AtEnd
            activeKeybindToggle["71"].Text = arg4.name
            activeKeybindToggle["71"].Name = "Label"
            activeKeybindToggle["71"].Position = UDim2.new(0, 14, 0, 0)
            activeKeybindToggle["71"]:SetAttribute("fadeOriginal_TextTransparency", 0)
            activeKeybindToggle["71"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
            activeKeybindToggle["72"] = Instance.new("Frame", activeKeybindToggle["70"])
            activeKeybindToggle["72"].BorderSizePixel = 0
            activeKeybindToggle["72"].BackgroundColor3 = Color3.fromRGB(22, 23, 31)
            activeKeybindToggle["72"].AnchorPoint = Vector2.new(1, 0.5)
            activeKeybindToggle["72"].AutomaticSize = Enum.AutomaticSize.X
            activeKeybindToggle["72"].Size = UDim2.new(0, 0, 0, 22)
            activeKeybindToggle["72"].Position = UDim2.new(1, -52, 0.5, 0)
            activeKeybindToggle["72"].Name = "KeybindBadge"
            activeKeybindToggle["72"]:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
            activeKeybindToggle["72_c"] = Instance.new("UICorner", activeKeybindToggle["72"])
            activeKeybindToggle["72_c"].CornerRadius = UDim.new(0, 7)
            activeKeybindToggle["72_p"] = Instance.new("UIPadding", activeKeybindToggle["72"])
            activeKeybindToggle["72_p"].PaddingLeft = UDim.new(0, 6)
            activeKeybindToggle["72_p"].PaddingRight = UDim.new(0, 6)
            activeKeybindToggle["72_text"] = Instance.new("TextLabel", activeKeybindToggle["72"])
            activeKeybindToggle["72_text"].TextSize = 12
            activeKeybindToggle["72_text"].FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
            activeKeybindToggle["72_text"].TextColor3 = Color3.fromRGB(138, 138, 148)
            activeKeybindToggle["72_text"].BackgroundTransparency = 1
            activeKeybindToggle["72_text"].AutomaticSize = Enum.AutomaticSize.X
            activeKeybindToggle["72_text"].Size = UDim2.new(0, 0, 1, 0)
            activeKeybindToggle["72_text"].TextTruncate = Enum.TextTruncate.AtEnd
            activeKeybindToggle["72_text"]["Text"] = "···"
            activeKeybindToggle["72_text"].Name = "Text"
            activeKeybindToggle["72_max"] = Instance.new("UISizeConstraint", activeKeybindToggle["72_text"])
            activeKeybindToggle["72_max"].MaxSize = Vector2.new(48, 22)
            activeKeybindToggle["73"] = Instance.new("TextButton", activeKeybindToggle["70"])
            activeKeybindToggle["73"].AutoButtonColor = false
            activeKeybindToggle["73"]["ZIndex"] = 4
            activeKeybindToggle["73"].BackgroundTransparency = 1
            activeKeybindToggle["73"]["Size"] = UDim2.new(0, 44, 0, 26)
            activeKeybindToggle["73"]["Text"] = ""
            activeKeybindToggle["73"]["Name"] = "Keybind_Hit"

            -- the label ends before the (variable width) keybind badge
            local function fitToggleLabel()
                local badgeWidth = activeKeybindToggle["72"].AbsoluteSize.X
                local width = math.max(40, (212 - badgeWidth - 8) - 14)
                activeKeybindToggle["71"].Size = UDim2.new(0, width, 0, 38)
            end
            activeKeybindToggle["72"]:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitToggleLabel)
            fitToggleLabel()
            activeKeybindToggle["73"].Position = UDim2.new(1, -52, 0.5, 0)
            activeKeybindToggle["73"].AnchorPoint = Vector2.new(1, 0.5)
            activeKeybindToggle["73"]:SetAttribute("fadeOriginal_TextTransparency", 0)
            activeKeybindToggle["73"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
            activeKeybindToggle["73_c"] = Instance.new("UICorner", activeKeybindToggle["73"])
            activeKeybindToggle["73_c"].CornerRadius = UDim.new(0, 7)
            activeKeybindToggle["73_s"] = Instance.new("UIStroke", activeKeybindToggle["73"])
            activeKeybindToggle["73_s"].Transparency = 1
            activeKeybindToggle["73_s"]["Color"] = Color3.fromRGB(125, 109, 247)
            activeKeybindToggle["74"] = Instance.new("Frame", activeKeybindToggle["70"])
            activeKeybindToggle["74"].BorderSizePixel = 0
            activeKeybindToggle["74"]["BackgroundColor3"] = Color3.fromRGB(37, 37, 47)
            activeKeybindToggle["74"].AnchorPoint = Vector2.new(1, 0.5)
            activeKeybindToggle["74"].Size = UDim2.new(0, 30, 0, 17)
            activeKeybindToggle["74"].Position = UDim2.new(1, -12, 0.5, 0)
            activeKeybindToggle["74"].Name = "Toggle"
            activeKeybindToggle["74"]:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
            activeKeybindToggle["75"] = Instance.new("UICorner", activeKeybindToggle["74"])
            activeKeybindToggle["75"].CornerRadius = UDim.new(1, 0)
            activeKeybindToggle["76"] = Instance.new("Frame", activeKeybindToggle["74"])
            activeKeybindToggle["76"].BorderSizePixel = 0
            activeKeybindToggle["76"].BackgroundColor3 = Color3.fromRGB(64, 64, 76)
            activeKeybindToggle["76"].Size = UDim2.new(0, 13, 0, 13)
            activeKeybindToggle["76"].Position = UDim2.new(0, 2, 0, 2)
            activeKeybindToggle["76"].Name = "Knob"
            activeKeybindToggle["76"]:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
            activeKeybindToggle["77"] = Instance.new("UICorner", activeKeybindToggle["76"])
            activeKeybindToggle["77"].CornerRadius = UDim.new(1, 0)
            activeKeybindToggle["78"] = Instance.new("UIShadow", activeKeybindToggle["76"])
            activeKeybindToggle["78"].Transparency = 0.75
            activeKeybindToggle["78"]:SetAttribute("fadeOriginal_Transparency", 0.75)
            activeKeybindToggle["79"] = Instance.new("TextButton", activeKeybindToggle["70"])
            activeKeybindToggle["79"].AutoButtonColor = false
            activeKeybindToggle["79"].ZIndex = 2
            activeKeybindToggle["79"].BackgroundTransparency = 1
            activeKeybindToggle["79"].Size = UDim2.new(1, 0, 1, 0)
            activeKeybindToggle["79"]["Text"] = ""
            activeKeybindToggle["79"]["Name"] = "Hit"
            activeKeybindToggle["79"]:SetAttribute("fadeOriginal_TextTransparency", 0)
            activeKeybindToggle["79"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)

            if Library.Flags[activeKeybindToggle.flag] then
                TweenService:Create(activeKeybindToggle["74"], TweenInfo.new(0.2), { BackgroundColor3 = Color3.fromRGB(125, 109, 247) }):Play()

                TweenService:Create(activeKeybindToggle["76"], TweenInfo.new(0.2), {
                    Position = UDim2.new(0, 15, 0, 2),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                }):Play()
            else
                TweenService:Create(activeKeybindToggle["74"], TweenInfo.new(0.2), { BackgroundColor3 = Color3.fromRGB(37, 37, 47) }):Play()
                TweenService:Create(activeKeybindToggle["76"], TweenInfo.new(0.2), { Position = UDim2.new(0, 2, 0, 2), BackgroundColor3 = Color3.fromRGB(64, 64, 76) }):Play()
            end

            activeKeybindToggle.Toggle = function(arg5, arg6)
                if Library.Flags[arg5.flag] == nil then
                    Library.Flags[arg5.flag] = false
                end

                if arg6 == nil then
                    Library.Flags[arg5.flag] = not Library.Flags[arg5.flag]
                else
                    Library.Flags[arg5.flag] = arg6
                end

                if arg5._activeTweens then
                    for _, activeTween in arg5._activeTweens do
                        activeTween:Cancel()
                    end
                end

                arg5._activeTweens = {}
                local n74 = activeKeybindToggle["74"]
                local n76 = activeKeybindToggle["76"]
                if not n74 or not n76 then
                    return
                end

                if Library.Flags[arg5.flag] then
                    local tween = TweenService:Create(n74, TweenInfo.new(0.2), { BackgroundColor3 = Color3.fromRGB(125, 109, 247) })
                    local tween2 = TweenService:Create(n76, TweenInfo.new(0.2), { Position = UDim2.new(0, 15, 0, 2), BackgroundColor3 = Color3.fromRGB(255, 255, 255) })
                    tween:Play()
                    tween2:Play()
                    table.insert(arg5._activeTweens, tween)
                    table.insert(arg5._activeTweens, tween2)
                else
                    local tween = TweenService:Create(n74, TweenInfo.new(0.2), { BackgroundColor3 = Color3.fromRGB(37, 37, 47) })
                    local tween2 = TweenService:Create(n76, TweenInfo.new(0.2), { Position = UDim2.new(0, 2, 0, 2), BackgroundColor3 = Color3.fromRGB(64, 64, 76) })
                    tween:Play()
                    tween2:Play()
                    table.insert(arg5._activeTweens, tween)
                    table.insert(arg5._activeTweens, tween2)
                end

                if not window.ApplyingPreset and not initializing then
                    pcall(Library.save_flags)
                end

                -- while the control is being built only a restored/default TRUE state is announced
                if arg4.callback and (not initializing or Library.Flags[arg5.flag] == true) then
                    safeCall(arg4.callback, Library.Flags[arg5.flag])
                end
            end

            activeKeybindToggle.SetValue = function(arg5, value)
                arg5:Toggle(value == true)
            end

            activeKeybindToggle.GetValue = function()
                return Library.Flags[activeKeybindToggle.flag] == true
            end

            if Library.Flags[activeKeybindToggle.flag] == nil then
                Library.Flags[activeKeybindToggle.flag] = arg4.default == true
            end

            activeKeybindToggle:Toggle(Library.Flags[activeKeybindToggle.flag] == true)
            initializing = false

            activeKeybindToggle["79"].MouseButton1Click:Connect(function()
                activeKeybindToggle:Toggle()
            end)

            activeKeybindToggle["73"].MouseButton1Click:Connect(function()
                if window.openKeybindPopup then
                    window.openKeybindPopup(activeKeybindToggle)
                end
            end)

            activeKeybindToggle["73"].MouseButton2Click:Connect(function()
                if activeKeybindToggle.Keybind then
                    activeKeybindToggle.Keybind = nil
                    activeKeybindToggle.KeybindName = nil
                    Library.Keybinds[activeKeybindToggle] = nil

                    if activeKeybindToggle.flag then
                        Library.Flags[activeKeybindToggle.flag .. "_keybind"] = nil
                        Library.save_flags()
                    end

                    if activeKeybindToggle["72_text"] then
                        activeKeybindToggle["72_text"].Text = "···"
                        activeKeybindToggle["72_text"].TextColor3 = Color3.fromRGB(138, 138, 148)
                    end

                    if activeKeybindToggle["73_s"] then
                        local transparency = { Transparency = 1 }
                        TweenService:Create(activeKeybindToggle["73_s"], TweenInfo.new(0.2), transparency):Play()
                    end
                end
            end)

            if activeKeybindToggle.flag and Library.Flags[activeKeybindToggle.flag .. "_keybind"] then
                local savedKeybind = Library.Flags[activeKeybindToggle.flag .. "_keybind"]
                local keyCode

                if savedKeybind.keyType == "KeyCode" then
                    keyCode = Enum.KeyCode[savedKeybind.keyName]
                else
                    keyCode = nil

                    if savedKeybind.keyType == "UserInputType" then
                        keyCode = Enum.UserInputType[savedKeybind.keyName]
                    end
                end

                if keyCode then
                    activeKeybindToggle.Keybind = keyCode
                    activeKeybindToggle.KeybindName = savedKeybind.displayName or keyCode.Name
                    activeKeybindToggle.KeybindMode = savedKeybind.mode or "toggle"
                    Library.Keybinds[activeKeybindToggle] = { key = keyCode, mode = activeKeybindToggle.KeybindMode, flag = activeKeybindToggle.flag }

                    if activeKeybindToggle["72_text"] then
                        activeKeybindToggle["72_text"].Text = activeKeybindToggle.KeybindName
                        activeKeybindToggle["72_text"].TextColor3 = Color3.fromRGB(125, 109, 247)
                    end

                    if activeKeybindToggle["73_s"] then
                        activeKeybindToggle["73_s"].Transparency = 0
                    end
                end
            end

            if activeKeybindToggle.flag then
                table.insert(window.Widgets, function()
                    pcall(function()
                        activeKeybindToggle:Toggle(Library.Flags[activeKeybindToggle.flag] == true)
                    end)
                end)
            end

            return activeKeybindToggle
        end

        tab.Create_Slider = function(arg3, arg4)
            local options2 = Library:validate({ name = "Slider", min = 0, max = 100, default = 50, callback = nil, tab = nil, flag = nil }, arg4 or {})
            local sliderState = { MouseDown = false, Hover = false, Connection = nil, flag = options2.flag }

            options2.min = tonumber(options2.min) or 0
            options2.max = tonumber(options2.max) or 100
            if options2.max <= options2.min then
                options2.max = options2.min + 1
            end
            local increment = tonumber(options2.increment) or 1
            if increment <= 0 then
                increment = 1
            end
            local suffix = options2.suffix == nil and "%" or tostring(options2.suffix)

            local function snap(value)
                value = math.floor(value / increment + 0.5) * increment
                value = math.clamp(value, options2.min, options2.max)
                return math.floor(value * 1000000 + 0.5) / 1000000
            end

            local function fmt(value)
                if value == math.floor(value) then
                    return tostring(math.floor(value))
                end
                return tostring(value)
            end

            sliderState.Value = snap(tonumber(options2.default) or options2.min)
            sliderState["6c"] = Instance.new("Frame", options2.tab and options2.tab.ContentContainer or tab.ContentContainer)
            sliderState["6c"]["BorderSizePixel"] = 0
            sliderState["6c"].BackgroundColor3 = Color3.fromRGB(14, 15, 20)
            sliderState["6c"].AutomaticSize = Enum.AutomaticSize.Y
            sliderState["6c"]["Size"] = UDim2.new(0, 264, 0, 0)
            sliderState["6c"]["Position"] = UDim2.new(0, 0, 0, 0)
            sliderState["6c"]["Name"] = options2.name .. "_slider"
            sliderState["6c"]:SetAttribute("pageToken", 22)
            sliderState["6c"]:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
            sliderState["6d"] = Instance.new("UICorner", sliderState["6c"])
            sliderState["6d"].CornerRadius = UDim.new(0, 10)
            sliderState["6e"] = Instance.new("UIShadow", sliderState["6c"])
            sliderState["6e"].Transparency = 0.55
            sliderState["6e"]:SetAttribute("fadeOriginal_Transparency", 0.55)
            sliderState["6f"] = Instance.new("UIListLayout", sliderState["6c"])
            sliderState["6f"].SortOrder = Enum.SortOrder.LayoutOrder
            sliderState["7a"] = Instance.new("Frame", sliderState["6c"])
            sliderState["7a"].BorderSizePixel = 0
            sliderState["7a"]["BackgroundColor3"] = Color3.fromRGB(39, 39, 47)
            sliderState["7a"].Size = UDim2.new(1, 0, 0, 1)
            sliderState["7a"].Name = "Divider_3"
            sliderState["7a"].LayoutOrder = 3
            sliderState["7a"].BackgroundTransparency = 0
            sliderState["7a"]:SetAttribute("staggerBase", UDim2.new(0, 0, 0, 0))
            sliderState["7a"]:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
            sliderState["7b"] = Instance.new("Frame", sliderState["6c"])
            sliderState["7b"].Size = UDim2.new(1, 0, 0, 38)
            sliderState["7b"].Name = options2.name .. "_row"
            sliderState["7b"].LayoutOrder = 4
            sliderState["7b"].BackgroundTransparency = 1
            sliderState["7b"]:SetAttribute("staggerBase", UDim2.new(0, 0, 0, 0))
            sliderState["7b"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
            sliderState["7c"] = Instance.new("TextLabel", sliderState["7b"])
            sliderState["7c"].TextSize = 12
            sliderState["7c"].TextXAlignment = Enum.TextXAlignment.Left
            sliderState["7c"].FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
            sliderState["7c"]["TextColor3"] = Color3.fromRGB(143, 143, 154)
            sliderState["7c"].BackgroundTransparency = 1
            sliderState["7c"].Size = UDim2.new(0, 100, 0, 38)
            sliderState["7c"].TextTruncate = Enum.TextTruncate.AtEnd
            sliderState["7c"].Text = options2.name
            sliderState["7c"]["Name"] = "Label"
            sliderState["7c"].Position = UDim2.new(0, 14, 0, 0)
            sliderState["7c"]:SetAttribute("fadeOriginal_TextTransparency", 0)
            sliderState["7c"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
            sliderState["7d"] = Instance.new("TextLabel", sliderState["7b"])
            sliderState["7d"].TextSize = 12
            sliderState["7d"].TextXAlignment = Enum.TextXAlignment.Right
            sliderState["7d"]["FontFace"] = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
            sliderState["7d"]["TextColor3"] = Color3.fromRGB(243, 243, 247)
            sliderState["7d"]["BackgroundTransparency"] = 1
            sliderState["7d"].AnchorPoint = Vector2.new(1, 0.5)
            sliderState["7d"]["Size"] = UDim2.new(0, 49, 0, 38)
            sliderState["7d"].Text = fmt(sliderState.Value) .. suffix
            sliderState["7d"].Name = "Value"
            sliderState["7d"].Position = UDim2.new(1, -95, 0.5, 0)
            sliderState["7d"]:SetAttribute("fadeOriginal_TextTransparency", 0)
            sliderState["7d"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
            sliderState["7e"] = Instance.new("Frame", sliderState["7b"])
            sliderState["7e"]["BorderSizePixel"] = 0
            sliderState["7e"].BackgroundColor3 = Color3.fromRGB(53, 53, 63)
            sliderState["7e"].AnchorPoint = Vector2.new(1, 0.5)
            sliderState["7e"].Size = UDim2.new(0, 75, 0, 4)
            sliderState["7e"].Position = UDim2.new(1, -12, 0.5, 0)
            sliderState["7e"]["Name"] = "Slider"
            sliderState["7e"]:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
            sliderState["7f"] = Instance.new("UICorner", sliderState["7e"])
            sliderState["7f"].CornerRadius = UDim.new(0, 2)
            sliderState["80"] = Instance.new("Frame", sliderState["7e"])
            sliderState["80"].BorderSizePixel = 0
            sliderState["80"].BackgroundColor3 = Color3.fromRGB(125, 109, 247)
            local n41 = (sliderState.Value - options2.min) / (options2.max - options2.min)
            sliderState["80"].Size = UDim2.fromScale(n41, 1)
            sliderState["80"].Name = "Fill"
            sliderState["80"]:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
            sliderState["81"] = Instance.new("UICorner", sliderState["80"])
            sliderState["81"].CornerRadius = UDim.new(0, 2)
            sliderState["82"] = Instance.new("Frame", sliderState["7e"])
            sliderState["82"].BorderSizePixel = 0
            sliderState["82"].BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            sliderState["82"].AnchorPoint = Vector2.new(0.5, 0.5)
            sliderState["82"]["Size"] = UDim2.new(0, 10, 0, 10)
            sliderState["82"].Position = UDim2.new(n41, 0, 0.5, 0)
            sliderState["82"]["Name"] = "Knob"
            sliderState["82"]:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
            sliderState["83"] = Instance.new("UICorner", sliderState["82"])
            sliderState["83"].CornerRadius = UDim.new(1, 0)
            sliderState["84"] = Instance.new("UIStroke", sliderState["82"])
            sliderState["84"].Thickness = 2
            sliderState["84"].Color = Color3.fromRGB(31, 31, 39)
            sliderState["84"]:SetAttribute("fadeOriginal_Transparency", 0)
            sliderState["85"] = Instance.new("TextButton", sliderState["7b"])
            sliderState["85"].AutoButtonColor = false
            sliderState["85"].ZIndex = 3
            sliderState["85"].BackgroundTransparency = 1
            sliderState["85"].Size = UDim2.new(0, 91, 0, 26)
            sliderState["85"]["Text"] = ""
            sliderState["85"].Name = "Hit"
            sliderState["85"].Position = UDim2.new(1, -95, 0.5, -13)
            sliderState["85"]:SetAttribute("fadeOriginal_TextTransparency", 0)
            sliderState["85"]:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
            sliderState["86"] = Instance.new("Frame", sliderState["6c"])
            sliderState["86"].BorderSizePixel = 0
            sliderState["86"].BackgroundColor3 = Color3.fromRGB(39, 39, 47)
            sliderState["86"]["Size"] = UDim2.new(1, 0, 0, 1)
            sliderState["86"].Name = "Divider_5"
            sliderState["86"].LayoutOrder = 5
            sliderState["86"].BackgroundTransparency = 0
            sliderState["86"]:SetAttribute("staggerBase", UDim2.new(0, 0, 0, 0))
            sliderState["86"]:SetAttribute("fadeOriginal_BackgroundTransparency", 0)

            sliderState.SetValue = function(arg5, arg6, arg7)
                local value

                if arg6 == nil then
                    local bar = sliderState["7e"]
                    local width = math.max(1, bar.AbsoluteSize.X)
                    local ratio = math.clamp(((arg7 or UserInputService:GetMouseLocation()).X - bar.AbsolutePosition.X) / width, 0, 1)
                    value = snap((options2.max - options2.min) * ratio + options2.min)

                    -- dragging: nothing to do while the value stays on the same step
                    if value == sliderState.Value and sliderState._drawn then
                        return
                    end
                else
                    value = tonumber(arg6)
                    if value == nil then
                        return
                    end
                    value = snap(value)
                end

                sliderState._drawn = true
                sliderState.Value = value
                local ratio = (value - options2.min) / (options2.max - options2.min)
                sliderState["7d"].Text = fmt(value) .. suffix
                sliderState["82"].Position = UDim2.new(ratio, 0, 0.5, 0)
                sliderState["80"].Size = UDim2.fromScale(ratio, 1)

                if sliderState.flag then
                    Library.Flags[sliderState.flag] = value

                    if not window.ApplyingPreset then
                        Library.save_flags()
                    end
                end

                if options2.callback then
                    safeCall(options2.callback, value)
                end
            end

            sliderState.GetValue = function()
                return sliderState.Value
            end

            sliderState["85"].MouseEnter:Connect(function()
                sliderState.Hover = true
            end)

            sliderState["85"].MouseLeave:Connect(function()
                sliderState.Hover = false
            end)

            local flag25 = false

            sliderState["85"].MouseButton1Down:Connect(function()
                flag25 = true
                sliderState:SetValue(nil, UserInputService:GetMouseLocation())
            end)

            UserInputService.InputChanged:Connect(function(input)
                if flag25 and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    sliderState:SetValue(nil, input.Position)
                end
            end)

            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    flag25 = false
                end
            end)

            if sliderState.flag then
                if type(Library.Flags[sliderState.flag]) == "number" then
                    sliderState:SetValue(Library.Flags[sliderState.flag])
                else
                    Library.Flags[sliderState.flag] = sliderState.Value
                end
            end

            if sliderState.flag then
                table.insert(window.Widgets, function()
                    if type(Library.Flags[sliderState.flag]) == "number" then
                        sliderState:SetValue(Library.Flags[sliderState.flag])
                    end
                end)
            end

            return sliderState
        end

        tab.Create_Dropdown = function(arg3, arg4)
            local options2 = Library:validate({
                name = "Dropdown",
                options = { "Option 1", "Option 2", "Option 3" },
                default = nil,
                callback = nil,
                flag = nil,
                tab = nil,
            }, arg4 or {})

            local currentDropdown = {
                Selected = options2.flag and Library.Flags[options2.flag] or options2.default or options2.options[1] or "",
                flag = options2.flag,
                Open = false,
            }

            currentDropdown.d70 = Instance.new("Frame", options2.tab and options2.tab.ContentContainer or tab.ContentContainer)
            currentDropdown.d70["BackgroundColor3"] = Color3.fromRGB(39, 39, 47)
            currentDropdown.d70.Size = UDim2.new(1, 0, 0, 38)
            currentDropdown.d70.Name = options2.name .. "_dropdown"
            currentDropdown.d70.LayoutOrder = 0
            currentDropdown.d70.BackgroundTransparency = 1
            currentDropdown.d70:SetAttribute("staggerBase", UDim2.new(0, 0, 0, 0))
            currentDropdown.d70:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
            currentDropdown.d71 = Instance.new("TextLabel", currentDropdown.d70)
            currentDropdown.d71.TextSize = 12
            currentDropdown.d71.TextXAlignment = Enum.TextXAlignment.Left
            currentDropdown.d71["FontFace"] = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
            currentDropdown.d71["TextColor3"] = Color3.fromRGB(143, 143, 154)
            currentDropdown.d71.BackgroundTransparency = 1
            currentDropdown.d71["Size"] = UDim2.new(0, 150, 0, 38)
            currentDropdown.d71.TextTruncate = Enum.TextTruncate.AtEnd
            currentDropdown.d71["Text"] = options2.name
            currentDropdown.d71.Name = "Label"
            currentDropdown.d71.Position = UDim2.new(0, 14, 0, 0)
            currentDropdown.d71:SetAttribute("fadeOriginal_TextTransparency", 0)
            currentDropdown.d71:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
            currentDropdown.d72 = Instance.new("Frame", currentDropdown.d70)
            currentDropdown.d72["BorderSizePixel"] = 0
            currentDropdown.d72["BackgroundColor3"] = Color3.fromRGB(39, 39, 47)
            currentDropdown.d72.AnchorPoint = Vector2.new(1, 0.5)
            currentDropdown.d72.Size = UDim2.new(0, 80, 0, 22)
            currentDropdown.d72.Position = UDim2.new(1, -12, 0.5, 0)
            currentDropdown.d72["Name"] = "DropdownButton"
            currentDropdown.d72:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
            currentDropdown.d72_c = Instance.new("UICorner", currentDropdown.d72)
            currentDropdown.d72_c.CornerRadius = UDim.new(0, 6)
            currentDropdown.d72_sh = Instance.new("UIShadow", currentDropdown.d72)
            currentDropdown.d72_sh.Transparency = 0.55
            currentDropdown.d72_sh:SetAttribute("fadeOriginal_Transparency", 0.55)
            currentDropdown.d73 = Instance.new("TextLabel", currentDropdown.d72)
            currentDropdown.d73.TextSize = 11
            currentDropdown.d73["TextXAlignment"] = Enum.TextXAlignment.Left
            currentDropdown.d73.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
            currentDropdown.d73.TextColor3 = Color3.fromRGB(243, 243, 247)
            currentDropdown.d73.BackgroundTransparency = 1
            currentDropdown.d73.Size = UDim2.new(1, -26, 1, 0)
            currentDropdown.d73.Text = tostring(currentDropdown.Selected)
            currentDropdown.d73.Name = "Value"
            currentDropdown.d73.TextTruncate = Enum.TextTruncate.AtEnd
            currentDropdown.d73.Position = UDim2.new(0, 8, 0, 0)
            currentDropdown.d73.TextTruncate = Enum.TextTruncate.AtEnd
            currentDropdown.d73:SetAttribute("fadeOriginal_TextTransparency", 0)
            currentDropdown.d73:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
            currentDropdown.d74 = Instance.new("ImageLabel", currentDropdown.d72)
            currentDropdown.d74.BorderSizePixel = 0
            currentDropdown.d74["ScaleType"] = Enum.ScaleType.Fit
            currentDropdown.d74.Image = "rbxassetid://10709790948"
            currentDropdown.d74.ImageColor3 = Color3.fromRGB(143, 143, 154)
            currentDropdown.d74.Size = UDim2.new(0, 10, 0, 10)
            currentDropdown.d74.BackgroundTransparency = 1
            currentDropdown.d74.Name = "IMG_Caret"
            currentDropdown.d74.Position = UDim2.new(1, -15, 0, 6)
            currentDropdown.d74:SetAttribute("fadeOriginal_ImageTransparency", 0)
            currentDropdown.d74:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
            currentDropdown.d72_s = Instance.new("UIStroke", currentDropdown.d72)
            currentDropdown.d72_s.Transparency = 1
            currentDropdown.d72_s.Color = Color3.fromRGB(70, 70, 86)
            currentDropdown.d72_s:SetAttribute("fadeOriginal_Transparency", 1)
            currentDropdown.d75 = Instance.new("TextButton", currentDropdown.d72)
            currentDropdown.d75.AutoButtonColor = false
            currentDropdown.d75.ZIndex = 3
            currentDropdown.d75.BackgroundTransparency = 1
            currentDropdown.d75["Size"] = UDim2.new(1, 0, 1, 0)
            currentDropdown.d75.Text = ""
            currentDropdown.d75.Name = "Hit"
            currentDropdown.d75:SetAttribute("fadeOriginal_TextTransparency", 0)
            currentDropdown.d75:SetAttribute("fadeOriginal_BackgroundTransparency", 1)

            currentDropdown.d73:GetPropertyChangedSignal("TextBounds"):Connect(function()
                local n41 = math.clamp(math.ceil(currentDropdown.d73.TextBounds.X) + 34, 58, 150)
                TweenService:Create(currentDropdown.d72, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.new(0, n41, 0, 22) }):Play()
            end)

            if not window.DropdownPopup then
                window.DropdownPopup = Instance.new("Frame", window["1"])
                window.DropdownPopup.BorderSizePixel = 0
                window.DropdownPopup.BackgroundColor3 = Color3.fromRGB(14, 15, 20)
                window.DropdownPopup.ClipsDescendants = true
                window.DropdownPopup.ZIndex = 52
                window.DropdownPopup.Size = UDim2.new(0, 139, 0, 0)
                window.DropdownPopup.Position = UDim2.new(0, 500, 0, 200)
                window.DropdownPopup.Name = "dropdown_popup"
                window.DropdownPopup.Visible = false
                window.DropdownPopup:SetAttribute("fadeIsolated", true)
                Instance.new("UICorner", window.DropdownPopup).CornerRadius = UDim.new(0, 10)
                local uiStroke = Instance.new("UIStroke", window.DropdownPopup)
                uiStroke.Transparency = 0.4
                uiStroke.Color = Color3.fromRGB(47, 47, 58)
                uiStroke:SetAttribute("fadeOriginal_Transparency", 0.4)

                window.DropdownPopupData = {
                    window = window.DropdownPopup,
                    currentAnchor = nil,
                    currentCallback = nil,
                    currentDropdown = nil,
                }

                window.closeDropdownPopup = function()
                    local dropdownPopupData = window.DropdownPopupData

                    if dropdownPopupData.currentDropdown then
                        dropdownPopupData.currentDropdown.Open = false
                        TweenService:Create(dropdownPopupData.currentDropdown.d74, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Rotation = 0 }):Play()
                    end

                    dropdownPopupData.currentAnchor = nil
                    dropdownPopupData.currentCallback = nil
                    dropdownPopupData.currentDropdown = nil
                    local dropdownPopup = window.DropdownPopup
                    local tween = TweenService:Create(dropdownPopup, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.new(0, dropdownPopup.AbsoluteSize.X, 0, 0) })

                    window._ddToken = (window._ddToken or 0) + 1
                    local token = window._ddToken

                    tween.Completed:Once(function()
                        -- a popup opened meanwhile (another dropdown) must not be hidden by this old close animation
                        if window._ddToken == token then
                            dropdownPopup.Visible = false
                        end
                    end)

                    tween:Play()
                end

                UserInputService.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        if window.DropdownPopup.Visible and window.DropdownPopupData.currentAnchor then
                            local position = input.Position
                            local absolutePosition = window.DropdownPopup.AbsolutePosition
                            local absoluteSize = window.DropdownPopup.AbsoluteSize
                            local absolutePosition2 = window.DropdownPopupData.currentAnchor.AbsolutePosition
                            local absoluteSize2 = window.DropdownPopupData.currentAnchor.AbsoluteSize

                            if not (position.X >= absolutePosition.X and position.X <= absolutePosition.X + absoluteSize.X and position.Y >= absolutePosition.Y and position.Y <= absolutePosition.Y + absoluteSize.Y) and not (position.X >= absolutePosition2.X - 4 and position.X <= absolutePosition2.X + absoluteSize2.X + 4 and position.Y >= absolutePosition2.Y - 4 and position.Y <= absolutePosition2.Y + absoluteSize2.Y + 4) then
                                window.closeDropdownPopup()
                            end
                        end
                    end
                end)
            end

            local function fn33()
                local dropdownPopup = window.DropdownPopup
                local d72 = currentDropdown.d72
                if dropdownPopup.Visible and window.DropdownPopupData.currentAnchor == d72 then
                    window.closeDropdownPopup()
                    return
                end

                if dropdownPopup.Visible then
                    dropdownPopup.Visible = false

                    if window.DropdownPopupData.currentDropdown then
                        window.DropdownPopupData.currentDropdown.Open = false
                        window.DropdownPopupData.currentDropdown.d74.Rotation = 0
                    end
                end

                currentDropdown.Open = true
                window.DropdownPopupData.currentAnchor = d72

                window.DropdownPopupData.currentCallback = function(selected)
                    currentDropdown.Selected = selected
                    currentDropdown.d73.Text = tostring(selected)

                    if currentDropdown.flag then
                        Library.Flags[currentDropdown.flag] = selected
                        Library.save_flags()
                    end

                    if options2.callback then
                        safeCall(options2.callback, selected)
                    end
                end

                window.DropdownPopupData.currentDropdown = currentDropdown
                TweenService:Create(currentDropdown.d74, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Rotation = 180 }):Play()

                for _, child in dropdownPopup:GetChildren() do
                    if child:IsA("Frame") or child:IsA("TextButton") or child:IsA("ScrollingFrame") then
                        child:Destroy()
                    end
                end

                local n41 = 139

                for _, option in options2.options do
                    n41 = math.max(n41, #tostring(option) * 7 + 54)
                end

                local n42 = math.min(n41, 240)
                local list = {}
                local totalHeight = 12 + #options2.options * 26
                local popupHeight = math.min(totalHeight, 6 + 7 * 26 + 6)

                local listFrame = Instance.new("ScrollingFrame", dropdownPopup)
                listFrame.Name = "OptionList"
                listFrame.BackgroundTransparency = 1
                listFrame.BorderSizePixel = 0
                listFrame.Size = UDim2.new(1, 0, 1, 0)
                listFrame.ZIndex = 53
                listFrame.ScrollBarThickness = 2
                listFrame.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 90)
                listFrame.CanvasSize = UDim2.new(0, 0, 0, totalHeight)

                for k, option in options2.options do
                    local flag25 = option == currentDropdown.Selected
                    local frame = Instance.new("Frame", listFrame)
                    frame.Name = "Option_" .. tostring(option)
                    frame.BackgroundColor3 = Color3.fromRGB(39, 39, 47)
                    frame.BackgroundTransparency = flag25 and 0 or 1
                    frame.BorderSizePixel = 0
                    frame.Position = UDim2.new(0, 5, 0, 6 + (k - 1) * 26)
                    frame.Size = UDim2.new(0, n42 - 10, 0, 26)
                    frame.ZIndex = 53
                    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)

                    if flag25 then
                        local imageLabel = Instance.new("ImageLabel", frame)
                        imageLabel.Name = "IMG_Check"
                        imageLabel.AnchorPoint = Vector2.new(0, 0.5)
                        imageLabel.BackgroundTransparency = 1
                        imageLabel.Position = UDim2.new(0, 9, 0.5, 0)
                        imageLabel.Size = UDim2.new(0, 12, 0, 12)
                        imageLabel.ZIndex = 53
                        imageLabel.Image = "rbxassetid://86817768619372"
                        imageLabel.ImageColor3 = Color3.fromRGB(246, 246, 250)
                        imageLabel.ScaleType = Enum.ScaleType.Fit
                        imageLabel.ImageTransparency = 1
                    end

                    local textLabel = Instance.new("TextLabel", frame)
                    textLabel.Name = "Label"
                    textLabel.BackgroundTransparency = 1
                    textLabel.Position = UDim2.new(0, 30, 0, 0)
                    textLabel.Size = UDim2.new(0, n42 - 46, 0, 26)
                    textLabel.ZIndex = 53
                    textLabel.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", flag25 and Enum.FontWeight.SemiBold or Enum.FontWeight.Medium, Enum.FontStyle.Normal)
                    textLabel.Text = tostring(option)
                    textLabel.TextColor3 = flag25 and Color3.fromRGB(246, 246, 250) or Color3.fromRGB(132, 132, 143)
                    textLabel.TextSize = 12
                    textLabel.TextXAlignment = Enum.TextXAlignment.Left
                    textLabel.TextTransparency = 1
                    local textButton = Instance.new("TextButton", frame)
                    textButton.AutoButtonColor = false
                    textButton.ZIndex = 54
                    textButton.BackgroundTransparency = 1
                    textButton.Size = UDim2.new(1, 0, 1, 0)
                    textButton.Text = ""

                    if not flag25 then
                        textButton.MouseEnter:Connect(function()
                            TweenService:Create(frame, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundTransparency = 0 }):Play()
                        end)

                        textButton.MouseLeave:Connect(function()
                            TweenService:Create(frame, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
                        end)
                    end

                    textButton.MouseButton1Click:Connect(function()
                        local currentCallback = window.DropdownPopupData.currentCallback
                        window.closeDropdownPopup()

                        if currentCallback then
                            currentCallback(option)
                        end
                    end)

                    table.insert(list, { row = frame, label = textLabel, selected = flag25 })
                end

                local absolutePosition = d72.AbsolutePosition
                local absolutePosition2 = window["1"].AbsolutePosition
                local absoluteSize = d72.AbsoluteSize
                local n43 = popupHeight
                local popupX = absolutePosition.X - absolutePosition2.X + absoluteSize.X - n42
                local popupY = absolutePosition.Y - absolutePosition2.Y + absoluteSize.Y + 4
                local screen = window["1"].AbsoluteSize
                if screen.Y > 0 and popupY + n43 > screen.Y - 4 then
                    -- not enough room below: open upwards
                    popupY = math.max(4, absolutePosition.Y - absolutePosition2.Y - n43 - 4)
                end
                if screen.X > 0 then
                    popupX = math.clamp(popupX, 4, math.max(4, screen.X - n42 - 4))
                end
                dropdownPopup.Position = UDim2.new(0, popupX, 0, popupY)
                dropdownPopup.Size = UDim2.new(0, n42, 0, math.floor(n43 * 0.72))
                window._ddToken = (window._ddToken or 0) + 1
                dropdownPopup.Visible = true
                TweenService:Create(dropdownPopup, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.new(0, n42, 0, n43) }):Play()

                for k, entry in list do
                    task.delay(k * 0.025, function()
                        local textTransparency = { TextTransparency = 0 }
                        TweenService:Create(entry.label, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), textTransparency):Play()

                        if entry.selected then
                            local imgCheck = entry.row:FindFirstChild("IMG_Check")

                            if imgCheck then
                                TweenService:Create(imgCheck, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { ImageTransparency = 0 }):Play()
                            end
                        end
                    end)
                end
            end

            currentDropdown.d75.MouseEnter:Connect(function()
                TweenService:Create(currentDropdown.d72_s, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Transparency = 0.35 }):Play()
            end)

            currentDropdown.d75.MouseLeave:Connect(function()
                TweenService:Create(currentDropdown.d72_s, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Transparency = 1 }):Play()
            end)

            currentDropdown.d75.MouseButton1Click:Connect(function()
                fn33()
            end)

            if currentDropdown.flag then
                Library.Flags[currentDropdown.flag] = currentDropdown.Selected
            end

            currentDropdown.SetValue = function(arg5, selected)
                currentDropdown.Selected = selected
                currentDropdown.d73.Text = tostring(selected)

                if currentDropdown.flag then
                    Library.Flags[currentDropdown.flag] = selected

                    if not window.ApplyingPreset then
                        Library.save_flags()
                    end
                end

                if options2.callback then
                    safeCall(options2.callback, selected)
                end
            end

            currentDropdown.GetValue = function()
                return currentDropdown.Selected
            end

            if currentDropdown.flag then
                table.insert(window.Widgets, function()
                    if Library.Flags[currentDropdown.flag] ~= nil then
                        currentDropdown:SetValue(Library.Flags[currentDropdown.flag])
                    end
                end)
            end

            return currentDropdown
        end

        tab.Create_ColorPicker = function(arg3, arg4)
            local options2 = Library:validate({
                name = "ColorPicker",
                default = Color3.fromRGB(255, 255, 255),
                callback = nil,
                flag = nil,
                tab = nil,
            }, arg4 or {})

            local function fn33()
                if options2.flag and Library.Flags[options2.flag] then
                    local savedFlag = Library.Flags[options2.flag]
                    if typeof(savedFlag) == "table" then
                        return Color3.new(savedFlag.R or 1, savedFlag.G or 1, savedFlag.B or 1)
                    end

                    if typeof(savedFlag) == "Color3" then
                        return savedFlag
                    end
                end

                return options2.default or Color3.fromRGB(255, 255, 255)
            end

            local colorState = { Color = fn33(), flag = options2.flag }
            colorState.cp0 = Instance.new("Frame", options2.tab and options2.tab.ContentContainer or tab.ContentContainer)
            colorState.cp0["BackgroundColor3"] = Color3.fromRGB(39, 39, 47)
            colorState.cp0.Size = UDim2.new(1, 0, 0, 38)
            colorState.cp0.Name = options2.name .. "_colorpicker"
            colorState.cp0.LayoutOrder = 0
            colorState.cp0.BackgroundTransparency = 1
            colorState.cp0:SetAttribute("staggerBase", UDim2.new(0, 0, 0, 0))
            colorState.cp0:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
            colorState.cp1 = Instance.new("TextLabel", colorState.cp0)
            colorState.cp1["TextSize"] = 12
            colorState.cp1.TextXAlignment = Enum.TextXAlignment.Left
            colorState.cp1.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
            colorState.cp1.TextColor3 = Color3.fromRGB(143, 143, 154)
            colorState.cp1["BackgroundTransparency"] = 1
            colorState.cp1.Size = UDim2.new(0, 200, 0, 38)
            colorState.cp1.TextTruncate = Enum.TextTruncate.AtEnd
            colorState.cp1.Text = options2.name
            colorState.cp1["Name"] = "Label"
            colorState.cp1.Position = UDim2.new(0, 14, 0, 0)
            colorState.cp1:SetAttribute("fadeOriginal_TextTransparency", 0)
            colorState.cp1:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
            colorState.cp2 = Instance.new("Frame", colorState.cp0)
            colorState.cp2["BorderSizePixel"] = 0
            colorState.cp2.BackgroundColor3 = colorState.Color
            colorState.cp2.AnchorPoint = Vector2.new(1, 0.5)
            colorState.cp2.Size = UDim2.new(0, 16, 0, 16)
            colorState.cp2.Position = UDim2.new(1, -12, 0.5, 0)
            colorState.cp2.Name = "ColorSwatch"
            colorState.cp2:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
            Instance.new("UICorner", colorState.cp2).CornerRadius = UDim.new(0, 4)
            colorState.cp3 = Instance.new("TextButton", colorState.cp0)
            colorState.cp3.AutoButtonColor = false
            colorState.cp3.ZIndex = 3
            colorState.cp3["BackgroundTransparency"] = 1
            colorState.cp3.Size = UDim2.new(0, 24, 0, 24)
            colorState.cp3.Position = UDim2.new(1, -32, 0.5, -12)
            colorState.cp3["Text"] = ""
            colorState.cp3.Name = "Hit"
            colorState.cp3:SetAttribute("fadeOriginal_TextTransparency", 0)
            colorState.cp3:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
            colorState.cp2_s = Instance.new("UIStroke", colorState.cp2)
            colorState.cp2_s.Transparency = 1
            colorState.cp2_s.Color = Color3.fromRGB(70, 70, 86)

            colorState.cp3.MouseEnter:Connect(function()
                TweenService:Create(colorState.cp2_s, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Transparency = 0.35 }):Play()
            end)

            colorState.cp3.MouseLeave:Connect(function()
                local transparency = { Transparency = 1 }
                TweenService:Create(colorState.cp2_s, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), transparency):Play()
            end)

            colorState.cp3.MouseButton1Click:Connect(function()
                window.openColorPicker(colorState.cp2, function(color)
                    colorState.Color = color

                    if options2.callback then
                        safeCall(options2.callback, color)
                    end
                end, colorState.flag)
            end)

            if colorState.flag then
                Library.Flags[colorState.flag] = colorState.Color
            end

            colorState.SetColor = function(arg5, color)
                colorState.Color = color
                colorState.cp2.BackgroundColor3 = color

                if colorState.flag then
                    Library.Flags[colorState.flag] = color

                    if not window.ApplyingPreset then
                        Library.save_flags()
                    end
                end

                if options2.callback then
                    safeCall(options2.callback, color)
                end
            end

            colorState.GetColor = function()
                return colorState.Color
            end

            if colorState.flag then
                table.insert(window.Widgets, function()
                    local color = Library.Flags[colorState.flag]

                    if color then
                        if typeof(color) == "table" then
                            color = Color3.new(color.R or 1, color.G or 1, color.B or 1)
                        end

                        colorState:SetColor(color)
                    end
                end)
            end

            return colorState
        end

        tab.Create_TextBox = function(arg3, arg4)
            local options2 = Library:validate({
                name = "TextBox",
                default = "...",
                placeholder = "Enter text...",
                callback = nil,
                flag = nil,
                tab = nil,
                clearOnFocus = false,
                numeric = false,
            }, arg4 or {})

            local textState = { Value = options2.flag and Library.Flags[options2.flag] or options2.default or "", flag = options2.flag }
            textState.t70 = Instance.new("Frame", options2.tab and options2.tab.ContentContainer or tab.ContentContainer)
            textState.t70["BackgroundColor3"] = Color3.fromRGB(39, 39, 47)
            textState.t70["Size"] = UDim2.new(1, 0, -0.088, 57)
            textState.t70["Name"] = options2.name .. "_textbox"
            textState.t70.LayoutOrder = 0
            textState.t70.BackgroundTransparency = 1
            textState.t70:SetAttribute("staggerBase", UDim2.new(0, 0, 0, 0))
            textState.t70:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
            textState.t70_div = Instance.new("Frame", textState.t70)
            textState.t70_div.BorderSizePixel = 0
            textState.t70_div.BackgroundColor3 = Color3.fromRGB(39, 39, 47)
            textState.t70_div.Size = UDim2.new(1, 0, 0, 1)
            textState.t70_div.Position = UDim2.new(0, 0, 0, 0)
            textState.t70_div.Name = "Divider"
            textState.t70_div.BackgroundTransparency = 0
            textState.t70_div:SetAttribute("staggerBase", UDim2.new(0, 0, 0, 0))
            textState.t70_div:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
            textState.t71 = Instance.new("TextLabel", textState.t70)
            textState.t71.TextSize = 12
            textState.t71.TextXAlignment = Enum.TextXAlignment.Center
            textState.t71["FontFace"] = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
            textState.t71["TextColor3"] = Color3.fromRGB(143, 143, 154)
            textState.t71.BackgroundTransparency = 1
            textState.t71.Size = UDim2.new(1, 0, 0, 14)
            textState.t71.Text = ""
            textState.t71.Name = "Label"
            textState.t71.Position = UDim2.new(0, 0, 0, 6)
            textState.t71:SetAttribute("fadeOriginal_TextTransparency", 0)
            textState.t71:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
            textState.t72 = Instance.new("Frame", textState.t70)
            textState.t72["BorderSizePixel"] = 0
            textState.t72.BackgroundColor3 = Color3.fromRGB(39, 39, 47)
            textState.t72.Size = UDim2.new(1, -28, 0, 24)
            textState.t72.Position = UDim2.new(0, 14, 0, 12)
            textState.t72.Name = "InputFrame"
            textState.t72:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
            textState.t72_c = Instance.new("UICorner", textState.t72)
            textState.t72_c.CornerRadius = UDim.new(0, 6)
            textState.t72_sh = Instance.new("UIShadow", textState.t72)
            textState.t72_sh.Transparency = 0.55
            textState.t72_sh:SetAttribute("fadeOriginal_Transparency", 0.55)
            textState.t72_s = Instance.new("UIStroke", textState.t72)
            textState.t72_s.Transparency = 1
            textState.t72_s.Color = Color3.fromRGB(70, 70, 86)
            textState.t72_s:SetAttribute("fadeOriginal_Transparency", 1)
            textState.t73 = Instance.new("TextBox", textState.t72)
            textState.t73.TextSize = 11
            textState.t73.TextXAlignment = Enum.TextXAlignment.Center
            textState.t73.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
            textState.t73.TextColor3 = Color3.fromRGB(243, 243, 247)
            textState.t73["BackgroundTransparency"] = 1
            textState.t73.Size = UDim2.new(1, -16, 1, 0)
            textState.t73.Text = textState.Value
            textState.t73.PlaceholderText = options2.placeholder
            textState.t73.PlaceholderColor3 = Color3.fromRGB(132, 132, 143)
            textState.t73["Name"] = "Input"
            textState.t73.Position = UDim2.new(0, 8, 0, 0)
            textState.t73.TextTruncate = Enum.TextTruncate.AtEnd
            textState.t73.ClearTextOnFocus = options2.clearOnFocus
            textState.t73.ZIndex = 2

            if options2.numeric then
                textState.t73.Numeric = true
            end

            textState.t73:SetAttribute("fadeOriginal_TextTransparency", 0)
            textState.t73:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
            local flag25 = false

            textState.t73.Focused:Connect(function()
                flag25 = true
                local transparency = { Transparency = 0 }
                TweenService:Create(textState.t72_s, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), transparency):Play()
            end)

            textState.t73.FocusLost:Connect(function()
                flag25 = false
                TweenService:Create(textState.t72_s, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Transparency = 1 }):Play()
                textState.Value = textState.t73.Text

                if textState.flag then
                    Library.Flags[textState.flag] = textState.Value
                    Library.save_flags()

                end

                if options2.callback then
                    safeCall(options2.callback, textState.Value)
                end
            end)

            textState.t73.MouseEnter:Connect(function()
                TweenService:Create(textState.t72_s, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Transparency = 0.35 }):Play()
            end)

            textState.t73.MouseLeave:Connect(function()
                if not flag25 then
                    TweenService:Create(textState.t72_s, TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Transparency = 1 }):Play()
                end
            end)

            if textState.flag and Library.Flags[textState.flag] == nil then
                Library.Flags[textState.flag] = textState.Value
            end

            if textState.flag and Library.Flags[textState.flag] and Library.Flags[textState.flag] ~= "" and options2.callback then
                task.defer(function()
                    safeCall(options2.callback, Library.Flags[textState.flag])
                end)
            end

            textState.SetValue = function(arg5, value)
                value = tostring(value == nil and "" or value)
                textState.Value = value
                textState.t73.Text = value

                if textState.flag then
                    Library.Flags[textState.flag] = value

                    if not window.ApplyingPreset then
                        Library.save_flags()
                    end
                end

                if options2.callback then
                    safeCall(options2.callback, value)
                end
            end

            textState.GetValue = function()
                return textState.Value
            end

            if textState.flag then
                table.insert(window.Widgets, function()
                    if Library.Flags[textState.flag] ~= nil then
                        textState:SetValue(Library.Flags[textState.flag])
                    end
                end)
            end

            return textState
        end

        tab.Create_Section = function(arg3, arg4, arg5)
            local passed

            if arg4 == "left" or arg4 == "right" then
                passed = nil
            else
                local section = arg5 or tab.Section

                if section then
                    passed = arg4
                    arg4 = section
                else
                    passed = arg4
                    arg4 = "left"
                end
            end

            local section = { section = arg4, Tab = tab, title = passed }
            local str10 = "_wrapper_" .. arg4
            local columnX = arg4 == "right" and 444 or 166
            local columnW = 264

            local function fitHeight(frame, layout)
                local function apply()
                    frame.Size = UDim2.new(0, columnW, 0, layout.AbsoluteContentSize.Y)
                end

                layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(apply)
                apply()
            end

            if not tab[str10] then
                local viewport = window.CreateViewport(arg4, (tab["12"].Name or "Tab") .. "_" .. arg4)

                tab[str10] = Instance.new("Frame", viewport)
                tab[str10].BorderSizePixel = 0
                tab[str10].BackgroundTransparency = 1
                tab[str10].Size = UDim2.new(0, columnW, 0, 0)
                tab[str10].Position = UDim2.new(0, 0, 0, 0)
                tab[str10].Name = (tab["12"].Name or "Tab") .. "_" .. arg4 .. "_wrapper"
                local uiListLayout = Instance.new("UIListLayout", tab[str10])
                uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
                uiListLayout.Padding = UDim.new(0, 10)
                fitHeight(tab[str10], uiListLayout)

                if not window.CurrentTabs[arg4] then
                    window.CurrentTabs[arg4] = tab
                end

                viewport.Visible = window.CurrentTabs[arg4] == tab
                table.insert(tab.AllContainers, { container = viewport, content = tab[str10], section = arg4 })

                -- the tab-level card (components added straight to the tab) becomes the first card of the first column
                if tab.ContentContainer and not tab._adoptedCard then
                    tab._adoptedCard = true
                    for index = #tab.AllContainers, 1, -1 do
                        local entry = tab.AllContainers[index]
                        if entry.content == tab.ContentContainer then
                            pcall(function() entry.container:Destroy() end)
                            table.remove(tab.AllContainers, index)
                        end
                    end
                    local card = tab.ContentContainer
                    card.Parent = tab[str10]
                    card.LayoutOrder = -100
                    card.Position = UDim2.new(0, 0, 0, 0)
                    local function syncCardVisibility()
                        local hasRows = false
                        for _, child in ipairs(card:GetChildren()) do
                            if child:IsA("GuiObject") then
                                hasRows = true
                            end
                        end
                        card.Visible = hasRows
                    end
                    card.ChildAdded:Connect(syncCardVisibility)
                    syncCardVisibility()
                end
            end

            local value = tab[str10]

            if passed then
                section.MainTitle = Instance.new("TextLabel", value)
                section.MainTitle.TextSize = 13
                section.MainTitle.TextXAlignment = Enum.TextXAlignment.Left
                section.MainTitle.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
                section.MainTitle.TextColor3 = Color3.fromRGB(243, 243, 247)
                section.MainTitle.BackgroundTransparency = 1
                section.MainTitle.Size = UDim2.new(0, 200, 0, 16)
                section.MainTitle.Text = passed
                section.MainTitle.Name = "MainTitle"
                section.MainTitle:SetAttribute("fadeOriginal_TextTransparency", 0)
                section.MainTitle:SetAttribute("fadeOriginal_BackgroundTransparency", 1)
            end

            section.ContentContainer = Instance.new("Frame", value)
            section.ContentContainer.BorderSizePixel = 0
            section.ContentContainer.BackgroundColor3 = Color3.fromRGB(14, 15, 20)
            section.ContentContainer.Size = UDim2.new(0, columnW, 0, 0)
            section.ContentContainer.Name = (tab["12"].Name or "Tab") .. "_" .. arg4 .. "_content"
            section.ContentContainer:SetAttribute("UICard", true)
            section.ContentContainer:SetAttribute("fadeOriginal_BackgroundTransparency", 0)
            section.ContentContainer.Visible = true
            Instance.new("UICorner", section.ContentContainer).CornerRadius = UDim.new(0, 10)
            local shadow = Instance.new("UIShadow", section.ContentContainer)
            shadow.Transparency = 0.55
            shadow:SetAttribute("fadeOriginal_Transparency", 0.55)
            local layoutOrder2 = Enum.SortOrder.LayoutOrder
            local contentLayout = Instance.new("UIListLayout", section.ContentContainer)
            contentLayout.SortOrder = layoutOrder2
            contentLayout.Padding = UDim.new(0, 2)
            fitHeight(section.ContentContainer, contentLayout)

            section.Create_Toggle = function(arg6, arg7)
                local options2 = arg7 or {}
                options2.tab = section
                return tab:Create_Toggle(options2)
            end

            section.Create_Slider = function(arg6, arg7)
                local options2 = arg7 or {}
                options2.tab = section
                return tab:Create_Slider(options2)
            end

            section.Create_Dropdown = function(arg6, arg7)
                local options2 = arg7 or {}
                options2.tab = section
                return tab:Create_Dropdown(options2)
            end

            section.Create_ColorPicker = function(arg6, arg7)
                local options2 = arg7 or {}
                options2.tab = section
                return tab:Create_ColorPicker(options2)
            end

            section.Create_TextBox = function(arg6, arg7)
                local options2 = arg7 or {}
                options2.tab = section
                return tab:Create_TextBox(options2)
            end

            return section
        end

        return tab
    end
end

local NotificationGui, NotificationList, NotificationTemplate

local function ensureNotificationGui()
    if NotificationGui and NotificationGui.Parent and NotificationList and NotificationList.Parent then
        return
    end

    NotificationGui = Instance.new("ScreenGui")
    NotificationGui.Name = "Zenthra Notification"
    NotificationGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    NotificationGui.ResetOnSpawn = false
    NotificationGui.Parent = playerGui

    NotificationList = Instance.new("Frame", NotificationGui)
    NotificationList.Name = "Notifications"
    NotificationList.Size = UDim2.new(0, 230, 1, -32)
    NotificationList.Position = UDim2.new(1, -16, 1, -16)
    NotificationList.AnchorPoint = Vector2.new(1, 1)
    NotificationList.BackgroundTransparency = 1
    NotificationList.ZIndex = 10
    local uiListLayout = Instance.new("UIListLayout", NotificationList)
    uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    uiListLayout.Padding = UDim.new(0, 8)

    NotificationTemplate = Instance.new("Frame")
    NotificationTemplate.Size = UDim2.fromOffset(230, 52)
    NotificationTemplate.BackgroundTransparency = 1
    NotificationTemplate.ZIndex = 10
    local frame = Instance.new("Frame", NotificationTemplate)
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundColor3 = Color3.fromRGB(35, 35, 38)
    frame.ZIndex = 10
    frame.Position = UDim2.fromOffset(260, 0)
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
    local frame2 = Instance.new("Frame", frame)
    frame2.Position = UDim2.fromOffset(12, 14)
    frame2.Size = UDim2.fromOffset(24, 24)
    frame2.BackgroundColor3 = Color3.fromRGB(47, 47, 50)
    frame2.ZIndex = 11
    Instance.new("UICorner", frame2).CornerRadius = UDim.new(0, 6)
    local textLabel = Instance.new("TextLabel", frame2)
    textLabel.BackgroundTransparency = 1
    textLabel.Size = UDim2.fromScale(1, 1)
    textLabel.Font = Enum.Font.GothamBold
    textLabel.Text = "i"
    textLabel.TextSize = 12
    textLabel.TextColor3 = Color3.fromRGB(236, 236, 236)
    textLabel.ZIndex = 12
    local textLabel2 = Instance.new("TextLabel", frame)
    textLabel2.Name = "Message"
    textLabel2.BackgroundTransparency = 1
    textLabel2.Position = UDim2.fromOffset(46, 12)
    textLabel2.Size = UDim2.new(1, -58, 0, 14)
    textLabel2.Font = Enum.Font.GothamBold
    textLabel2.Text = ""
    textLabel2.TextSize = 12
    textLabel2.TextColor3 = Color3.fromRGB(236, 236, 236)
    textLabel2.TextXAlignment = Enum.TextXAlignment.Left
    textLabel2.TextTruncate = Enum.TextTruncate.AtEnd
    textLabel2.ZIndex = 11
    local frame3 = Instance.new("Frame", frame)
    frame3.Name = "track"
    frame3.Position = UDim2.fromOffset(46, 34)
    frame3.Size = UDim2.new(1, -60, 0, 3)
    frame3.BackgroundColor3 = Color3.fromRGB(56, 56, 59)
    frame3.BorderSizePixel = 0
    frame3.ZIndex = 11
    Instance.new("UICorner", frame3).CornerRadius = UDim.new(0, 2)
    local frame4 = Instance.new("Frame", frame3)
    frame4.Name = "fill"
    frame4.Size = UDim2.fromScale(1, 1)
    frame4.BackgroundColor3 = Color3.fromRGB(236, 236, 236)
    frame4.BorderSizePixel = 0
    frame4.ZIndex = 12
    Instance.new("UICorner", frame4).CornerRadius = UDim.new(0, 2)
end

local notificationOrder = 0

-- Library:Notify("text", duration)        or        Library:Notify("text", nil, duration)
Library.Notify = function(arg, text2, arg2, arg3)
    local duration = tonumber(arg3) or tonumber(arg2) or 4
    if duration <= 0 then
        duration = 4
    end

    ensureNotificationGui()
    notificationOrder = notificationOrder + 1

    local clone = NotificationTemplate:Clone()
    clone.LayoutOrder = notificationOrder
    clone.Visible = true
    clone.Parent = NotificationList

    local frame5 = clone:FindFirstChildOfClass("Frame")
    local message = frame5:FindFirstChild("Message")
    if message then
        message.Text = tostring(text2 == nil and "" or text2)
    end
    local track = frame5:FindFirstChild("track")
    track = track and track:FindFirstChild("fill")

    if track then
        TweenService:Create(track, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 1, 0) }):Play()
    end

    TweenService:Create(frame5, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(0, 0) }):Play()

    task.delay(duration, function()
        local tween = TweenService:Create(frame5, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromOffset(260, 0) })
        tween:Play()

        tween.Completed:Once(function()
            local tween2 = TweenService:Create(clone, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(230, 0) })
            tween2:Play()

            tween2.Completed:Once(function()
                clone:Destroy()
            end)
        end)
    end)
end

-- ===== small convenience wrappers (do not change the UI itself) =====
do
    local rawNew = Library.new

    local function resetWindowState()
        for k in pairs(window) do
            window[k] = nil
        end
        window.CurrentTabs = { left = nil, right = nil }
        window.Tabs = {}
        window.ActiveKeybindToggle = nil
        window.WaitingForKey = false
        window.Widgets = {}
    end

    local function disconnectAll()
        for _, connection in ipairs(TrackedConnections) do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(TrackedConnections)
    end

    --- Library.new({ Name = "User", Expiry = "Till:  Lifetime", Avatar = "rbxthumb://...", Logo = "rbxassetid://...", Config = "Config 1" })
    Library.new = function(opts)
        -- building twice never stacks windows / handlers: the old one is removed first
        if window["1"] then
            pcall(function() window["1"]:Destroy() end)
        end
        disconnectAll()
        resetWindowState()
        local stale = playerGui:FindFirstChild("Byte_UI")
        if stale then
            pcall(function() stale:Destroy() end)
        end

        rawNew()

        if type(opts) == "table" then
            if opts.Name then window.a.Text = opts.Name end
            if opts.Expiry then window.b.Text = opts.Expiry end
            if opts.Avatar then window.c.Image = opts.Avatar end
            if opts.Logo then window["8"].Image = opts.Logo end
            if opts.Config then window["28"].Text = opts.Config end
        end
        return window
    end

    function Library:GetWindow()
        return window
    end

    function Library:SetVisible(visible)
        if window.SetVisible then
            window:SetVisible(visible)
        end
    end

    function Library:Destroy()
        disconnectAll()
        if window["1"] then
            pcall(function() window["1"]:Destroy() end)
        end
        resetWindowState()
        if Library["1"] then
            pcall(function() Library["1"]:Destroy() end)
        end
        if NotificationGui then
            pcall(function() NotificationGui:Destroy() end)
            NotificationGui = nil
        end
    end
end

return Library
