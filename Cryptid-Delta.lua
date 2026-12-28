--[[
    CRYPTID UI  v1.0 (Delta build)  -  a field journal for Matcha and Delta, drawn with Drawing in its own window (it does not use Matcha's own menu)

    LOAD      Run this whole file directly in Delta (it has the input shims built in):
              -- works on Delta / Synapse-style executors; on Matcha use
              loadstring(httpget("https://raw.githubusercontent.com/Leox385/Cryptid-UI/main/Cryptid.lua"))()
              local Cryptid = _G.Cryptid                     -- Matcha's loadstring does not return values

    USE       The API matches UI.* from the Matcha docs (ui-binding); just write Cryptid instead of UI:
                  Cryptid.AddTab("My script", function(tab)
                      local sec = tab:Section("General", "Left")          -- Left and Right are the two pages of the journal
                      sec:Toggle("on", "Enabled", false, function(v) print(v) end)
                      sec:Keybind("on_kb", 0x46, "hold")
                      sec:SliderInt("range", "Range", 1, 500, 120)
                  end, "compass")

    CONTROLS  Right Shift ............ open / close the journal (change it in Settings)
              Folded corner .......... close: the journal shuts and floats. Its eye follows the mouse
              Closed journal ......... click = open, drag = move. Each firefly is an active toggle
              Click on a number ...... type the exact value of a slider
              Right click on a key ... keybind mode (toggle, hold, always, click)
              Long pages ............. drag the paper or use Page Up / Page Down (Matcha has no mouse wheel)
              Move the mouse around .. the lamp under it reveals what was written in invisible ink

    Set _G.CryptidConfig before loading to change any of these defaults, for example:
        _G.CryptidConfig = { Title = "My hub", Theme = "Blacklight", ToggleKey = 0x2D }

    Letters: "Fredericka the Great" (Tart Workshop) and "Patrick Hand" (Patrick Wagesreiter), SIL Open Font License 1.1.
    An original design inspired by mystery cartoons; not affiliated with any show.
]]

local CFG = {
    Title     = "Cryptid",
    ToggleKey = 0xA1,        -- Right Shift (Windows virtual-key code)
    Theme     = "Journal",   -- Journal, Fieldwork, Blacklight, Pines, Oddity, Dusk
    Scale     = 1,           -- extra size on top of the automatic fit to the screen
    Keyboard  = "US",        -- layout used when typing: "US" or "ES"
    Intro     = true,        -- opening animation on load
    Ambient   = true,        -- fireflies, blinking eyes and candle light
    Secrets   = true,        -- ciphered titles and drawings in invisible ink
    Block     = true,        -- ask Matcha to keep the mouse away from the game while it is over the journal
    Save      = true,        -- remember values in workspace/<Folder>/config.json
    Folder    = "Cryptid",   -- give each script its own folder so their settings never mix
    Settings  = true,        -- include the Settings tab
}
if type(_G.CryptidConfig) == "table" then
    for k, v in pairs(_G.CryptidConfig) do if type(CFG[k]) == type(v) then CFG[k] = v end end
    _G.CryptidConfig = nil
end

if type(_G.Cryptid) == "table" and _G.Cryptid.Unload then pcall(_G.Cryptid.Unload) end

local Players     = game:GetService("Players")
local RunService  = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Mouse       = Players.LocalPlayer:GetMouse()

---- Delta compatibility shims -----------------------------------------------
---- This UI was written for Matcha, whose globals iskeypressed / ismouse1pressed /
---- ismouse2pressed / setrobloxinput / base64decode do not exist in Delta.
---- Everything lives in one do-block so the 200-local limit is not hit.
local SHIM = (function()
    local UIS = game:GetService("UserInputService")
    local no_img = false   -- set true if the executor refuses Drawing Image Data

    -- Matcha exposes base64decode as a global; Delta does not. Use the executor's
    -- crypt library when present, otherwise decode it ourselves.
    local b64t = {}
    do
        local A = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        for i = 1, #A do b64t[A:byte(i)] = i - 1 end
    end
    local function b64decode(s)
        local out = {}
        s = s:gsub("[^%w%+%/=]", "")
        for i = 1, #s - 3, 4 do
            local c1, c2, c3, c4 = s:byte(i, i + 3)
            local n = (b64t[c1] or 0) * 262144 + (b64t[c2] or 0) * 4096 + (b64t[c3] or 0) * 64 + (b64t[c4] or 0)
            out[#out + 1] = string.char((n // 65536) % 256)
            if c3 ~= 61 then out[#out + 1] = string.char((n // 256) % 256) end
            if c4 ~= 61 then out[#out + 1] = string.char(n % 256) end
        end
        return table.concat(out)
    end
    local b64 = base64decode or (type(crypt) == "table" and crypt.base64decode) or b64decode

    if not table.find then
        function table.find(t, v) for i, x in ipairs(t) do if x == v then return i end end end
    end
    if not task then
        task = {
            spawn = function(f, ...) local ok, e = pcall(f, ...); if not ok then warn("[Cryptid] " .. tostring(e)) end end,
            defer = function(f, ...) local ok, e = pcall(f, ...); if not ok then warn("[Cryptid] " .. tostring(e)) end end,
            wait = function() end,
        }
    end

    -- Roblox KeyCode name -> Windows virtual-key code
    local NAMEVK = {
        BackSpace = 0x08, Tab = 0x09, Return = 0x0D, Escape = 0x1B, Space = 0x20,
        PageUp = 0x21, PageDown = 0x22, End = 0x23, Home = 0x24,
        Left = 0x25, Up = 0x26, Right = 0x27, Down = 0x28,
        Insert = 0x2D, Delete = 0x2E, CapsLock = 0x14, NumLock = 0x90,
        Minus = 0xBD, Equals = 0xBB, Comma = 0xBC, Period = 0xBE, Slash = 0xBF,
        BackSlash = 0xDC, Semicolon = 0xBA, Quote = 0xDE, Backquote = 0xC0,
        LeftBracket = 0xDB, RightBracket = 0xDD, KeypadEnter = 0x0D,
        Zero = 0x30, One = 0x31, Two = 0x32, Three = 0x33, Four = 0x34, Five = 0x35,
        Six = 0x36, Seven = 0x37, Eight = 0x38, Nine = 0x39,
        A = 0x41, B = 0x42, C = 0x43, D = 0x44, E = 0x45, F = 0x46, G = 0x47,
        H = 0x48, I = 0x49, J = 0x4A, K = 0x4B, L = 0x4C, M = 0x4D, N = 0x4E,
        O = 0x4F, P = 0x50, Q = 0x51, R = 0x52, S = 0x53, T = 0x54, U = 0x55,
        V = 0x56, W = 0x57, X = 0x58, Y = 0x59, Z = 0x5A,
        KeypadZero = 0x60, KeypadOne = 0x61, KeypadTwo = 0x62, KeypadThree = 0x63,
        KeypadFour = 0x64, KeypadFive = 0x65, KeypadSix = 0x66, KeypadSeven = 0x67,
        KeypadEight = 0x68, KeypadNine = 0x69, KeypadMultiply = 0x6A, KeypadPlus = 0x6B,
        KeypadMinus = 0x6D, KeypadPeriod = 0x6E, KeypadDivide = 0x6F,
        F1 = 0x70, F2 = 0x71, F3 = 0x72, F4 = 0x73, F5 = 0x74, F6 = 0x75,
        F7 = 0x76, F8 = 0x77, F9 = 0x78, F10 = 0x79, F11 = 0x7A, F12 = 0x7B,
        LeftShift = 0xA0, RightShift = 0xA1, LeftControl = 0xA2, RightControl = 0xA3,
        LeftAlt = 0xA4, RightAlt = 0xA5, LeftMeta = 0x5B, RightMeta = 0x5C,
    }
    local KVK = {}
    pcall(function()
        for _, k in ipairs(Enum.KeyCode:GetEnumItems()) do
            local vk = NAMEVK[k.Name]; if vk then KVK[k] = vk end
        end
    end)
    local MOUSEVK = {
        [Enum.UserInputType.MouseButton1] = 0x01,
        [Enum.UserInputType.MouseButton2] = 0x02,
        [Enum.UserInputType.MouseButton3] = 0x04,
        [Enum.UserInputType.Touch] = 0x01,    -- taps count as left click (Delta on Android)
    }
    local PRESSED = {}
    UIS.InputBegan:Connect(function(input)
        local t = input.UserInputType
        local vk = (t == Enum.UserInputType.Keyboard) and KVK[input.KeyCode] or MOUSEVK[t]
        if vk then PRESSED[vk] = true end
    end)
    UIS.InputEnded:Connect(function(input)
        local t = input.UserInputType
        local vk = (t == Enum.UserInputType.Keyboard) and KVK[input.KeyCode] or MOUSEVK[t]
        if vk then PRESSED[vk] = nil end
    end)

    -- use the executor's own polling when it exists (Matcha), otherwise the event table
    local ikp = iskeypressed or iskeydown or is_key_pressed or function(vk)
        return PRESSED[vk] == true
    end
    local im1 = ismouse1pressed or function() return PRESSED[0x01] == true end
    local im2 = ismouse2pressed or function() return PRESSED[0x02] == true end

    -- Matcha's setrobloxinput; on Delta an invisible full-screen layer catches
    -- clicks so the game does not receive them while the mouse is over the journal
    local blockGui
    local sri = setrobloxinput or function(allowGame)
        if allowGame then
            if blockGui then blockGui.Enabled = false end
            return
        end
        if not blockGui then
            blockGui = Instance.new("ScreenGui")
            blockGui.Name = "CryptidMouseBlock"
            blockGui.IgnoreGuiInset = true
            blockGui.DisplayOrder = 999999
            blockGui.ResetOnSpawn = false
            local btn = Instance.new("TextButton")
            btn.BackgroundTransparency = 1
            btn.Text = ""
            btn.Size = UDim2.new(1, 0, 1, 0)
            btn.Parent = blockGui
            local ok, parent = pcall(function() return gethui and gethui() or game:GetService("CoreGui") end)
            if not ok or not parent then parent = Players.LocalPlayer:WaitForChild("PlayerGui") end
            pcall(function() blockGui.Parent = parent end)
            if not blockGui.Parent then blockGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") end
        end
        blockGui.Enabled = true
    end

    return {
        iskeypressed = ikp, ismouse1pressed = im1, ismouse2pressed = im2,
        setrobloxinput = sri, base64decode = b64,
        get_noimg = function() return no_img end,
        set_noimg = function(v) no_img = v end,
    }
end)()
local iskeypressed, ismouse1pressed, ismouse2pressed = SHIM.iskeypressed, SHIM.ismouse1pressed, SHIM.ismouse2pressed
local setrobloxinput, base64decode = SHIM.setrobloxinput, SHIM.base64decode
---- end of shims --------------------------------------------------------------

local floor, max, min, abs, sqrt = math.floor, math.max, math.min, math.abs, math.sqrt
local sin, cos, exp, pi = math.sin, math.cos, math.exp, math.pi
local V2, RGB, char = Vector2.new, Color3.fromRGB, string.char
local random = math.random

---------------------------------------------------------------- artwork: { materials, PNG without a palette }
local ASSETS = {
    pageL = { "P72", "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" },
    pageR = { "P72", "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" },
    cover = { "L36G20G18l8", "iVBORw0KGgoAAAANSUhEUgAAAIQAAACqCAMAAABbPBfTAAAAUnRSTlP//////////////////////////////////////////////////////////////////////////////////////////////////wAgQGCAn7/f87mT8AAAHaZJREFUeNqlXFmTHMdxzqzZmV1YCvHAQex9AQtSVshHhERKD3bID3qQIvyX9WJLdliWKFImCRDXYhfYBUCAOmgHp3u60pVnVQ8oESSHBLDb092VnZV3ftn4MwCcTJ4jINRPSsO7yB/+hcoH5MfyL2H5PyEBn0/Ef/F3WM5JE8zlBMoZ7dpyFuSc+VSclK8PJuUXwPgP4NVh4Fv9DCZ/qgflg4WGD8rZiS8mIQIhyUIk35cFeGmmDYRAISglOYMKJcnoL6eREZEm5Xa7iZaoAPiboRAhNMgRDBryTSVZnzfLOqk8lVIhRDjJfMSW5MNZzk7KB6bVKC9EMNX7L/AC4MKAP/9Twjgky5YHer+cS0YS6KMlvgezW1dzksmIcJoyCQuTUie8UDoLn5ikG4UXZE+Ntqdr+K+f+i2SHp4A/GptZWCKlYa4hz4V7w3q05AyXJmDpAsy23hjZKN8P/mQnvu94IXsGl/xrTSROw39YugWoDT8AkS8cs7KTfsoc8qts+68nmJ08slZTjFhznzCkCGu42/Lo70/pMRnLLph6Afh1iSd8y0WeXW2kvKiEFdoULJD5JTb/GjCEFQexxb4AXl2OQVCqew8lWRSRgkVvOJ0BfPAB/+Q5PphNZVPeawJ0q+YBuG+rY8minpHZascwdFJVcVDSoULyLdW+VZNZypsxUFZkUSzZR3d2P9WypMvb5ICbitCFZQidP4EFcYQ9J10WilYWqhAWxEyH08qXbqrCfNvwLUiGcMxgbNB76sUAnZdz//JZ1H+lN97k2O7CTak+L7w2b9lXsiKKqz4DlO1WE3FtPUXVt6jvOhgrWgH79Z2MFdVgeJZ5a+TssKuH6BQaeOFScYj+V35fFn+Ze16I6OsuDIr2pOTPnXXLxb9Bfg9mnnOKmHGdrdLDQ38zTbt7JoxF8tkltNoAKNBNYn5d7k+02MAXnElGSdk14fMZvUmi89iDrO1iRjbDbinxopUIlUFhTgC158t+flUVImycd4NBjqL1FipjMj33+f7TlbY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" },
    cTL = { "G24l8", "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAMAAACdt4HsAAAAIHRSTlP///////////////////////////////8AIEBggJ+/3wLIhGwAAANVSURBVHja5ZfbUhsxDIYl24EyQMKhlND3f7NetNOZ0imd9iK7squT9xCSbLK5rAMTstnvtyzJvxdcw2CEEPB70QH2koH84yMgf8IYS9vmp41+2Qvw9Z+gaKegEsJD5WXEJPzDBsYC6Q3lrQq4FCvIZcQ+hhSB2ny38aBr8JdvfpvMIkuRXx1yvQ+T44ScofJVIP5+rXeAanS0S/RpSpCpLDcwEki/PGFO+GI9gAHP65f4bzcwEoivNeGjlA1D0OwUCBHa4fwmEH7Id54/K9pIwnSL1gk4/0NeBRalFq5kHlulNzm9KPM3eTXkpYzpW11xzkVvE9XaDhac5X+BRPA44jkC/FpvbTY5XCxiadpR5X16778tngWiJ6g0Tby+SinFSITjNGhhJH562uJdQOIl5nUtARLlDtN+koUlyd/zNs/b5wuYQgs33nTYIhUrZuimV379jmcBe+f8By+gTFdg1A7MI9f/5T0P2rIWw7XmG2U5f+3Pjk97eQi1zSyRuZRh9SwI5gNlWO/iubk8gEK44vu1lyjRpW8h0eFlNi192slD6HdsIUalFTO1aDHJdYmfctnDAy48A8Clu0ZZR6aQL6J6l7x4fu7fhz18jQClI8qflni00Aashojc15lgLw94qdEW6wQpIGZIi6Dpk33BUlv7b0vggwmogu3EkGI1At1XI/94L3CF1Qi6tA3qz+uicnOAFz/wHW9ThlDLKv4zzWsj9cbhPeWNJP7b5sO8RtB7T6/Q+dftYV4MpbowjBWC+sdygofgdrMdAxq/muJrBL19Wvsr39D9JK+uPDxK/HAx/32c5v1kwr6Q6OdPd35P5qDuxm5+9S/a5X+HIhge4MqX9VE8uPsNHgJCkvPjWF42MXRpAOz841heIvDDywrp/POxPAsUMySbXv2T9vrX7iWUfhW6/gxPx/OaxNJ94PODTeXxBF6W4HZi+4/jvz+Fh5BzfaZT/xw8fx0dQfZzKKr/LE/jbQnmP8rfnshXAd1/edp/9gjwoxE/P9CM+WsE9vw3Y35rpILGL2fwtp2D+u9qDq8C5t93s3gRMP5hHi+PecLTx5k8IB/lfP6v5/Jc/1P8a6crE+WX+bzuxs9n8CxwHs+tfB4P4Uwewpl894/n/yzwDwicFhbC0cJQAAAAAElFTkSuQmCC" },
    cTR = { "G24l8", "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAMAAACdt4HsAAAAIHRSTlP///////////////////////////////8AIEBggJ+/3wLIhGwAAANDSURBVHja7ZbJctswDIbBxTxmmh4y7vL+j9a9zeK0U0ckUCyktsSxJV1LxYntCT4CIPATbg+80ncfoyuFgB+kuoA/yXL26LohRITRcgqA9EsIuahhJYARxLS3lz9wLTvNAJDufAxQ8rC/eMAAs3eVIB/k66s8B0B68MFDLjiLYLCsL7EnuO5wBoB0cEzocgPUBFTfXYsEDEBwVWYA9sGFQD1h4oARxNxJnpXwJs8AQvABlQDU0uQGgNkbQH5dlxkA0j0Ej1kJFsHUAdtfI9D1FmcASLdMoK6gWpObZkBPhc+l2dP+OAdA+gmSh0KzDNr+qGTnfQXgPs8BXJN8FlSMMA6AVy7OO6425D3quqE5ANJXPgvIOAWIAzkHF/g9/emUIIG8y88AkL64EJUwVK8AShcoeHlPh27ntG3o4/E5ANJnFyNwuJMKoo4weu81F7cu2nHQ/gUAE3zYMQHGBURPvgQfnJed70q0kqb3LwEkirgDRBgOAPDpmIIQxCw/cNUr4cOLAM6k7wnWPgNAQs+H4OzrEwBI34IRtIA03GPIQXIghHsKtbDoBADSj8AKw71d7TkHWPokHiDWvjgJEI3aRfZBj0ue8uSxHuNv8gFqZ58EiEbtOOXFWpOT0GVPWkh/SRyoyTkNEI3i/yOpf607JoAnJzVa7d3rANYoH62DagOXrDomiajl9ToA0iMXP2AeCS01Wakd/jqgElRhmpDBcFXwD50BmNJS7rClspo3B855UHWyKu1g7/oIzgJMJ5Uwta85xLMA1knRsKaT0F9VZ0p5ppOcB25vGrxvgAs8EJ0Upc12o1aJ8fWOuwjQdFIIvcg5u6IuA6jCmNKOdHaBB40gOgmDTi/wQAg+yAwzBGGaWC4FiMqp0tLkEPFiD0TleAri3oSR/RIPbBJTtR8uWsIlAK4oneVUJ21OwSUhaFV7u7OgRbDMgzbLodakOLAYUGc5VKWVkbQsBYjCRFE5k1lc7IEqLatcUX1YBWjzpGj1OoAQTOU4h6sA/TxZ1gJYJ1nlhLC0kEb1AELoVgP47m6ElQCeHyphLUB0UgmrAaxRMplvAMg8yT5sAED6xIQtACVsAghhG0AI2wCQtgLgPwDgH1OZhqopAIjhAAAAAElFTkSuQmCC" },
    cBL = { "G24l8", "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAMAAACdt4HsAAAAIHRSTlP///////////////////////////////8AIEBggJ+/3wLIhGwAAAMzSURBVHja7ZfZchQxDEUl2dNQkLBMiiIP8P9/BiEsYUkqxYxbRovdyyST6eWVrkxVHlrHknx17cZLWPcQ/AdQsxbwaSWBcCWB1hJoLYFyCPR5BYGSEPBqOQFhsyHm/H63WEhtCzGGb81yJRqBfjTLpeyEn83yWWAj/GqWARAxKyHQ72aRlPUBJ/xpFgJICAlEDwsIngGCVkFxQQ4FIIiWARfkQFqAAQphbid1GiXaqhACEczUgy0PmgAIodVO3jTzADpQ5eE2ZcnhezNTSJWQM6d9DgRfm1klQMkhC4BTYqniuplTAmKNzyKHJA5D+KWZUULNP3sSTpjsUdpEyPZnOZQ+THc5KsuXaCO0MhdxKoEspq5eWmkEmtYH6hpQfgYRgjjMpN2kWjsPcrDZjBuaoigaFG+hYLoWAsZNmKBqytD13+P9tDDCFJ+kvgAYxJvLKeHkdFO//DjeZjOe9ijqJAB5EO8eZS5325zMAPpNZDkmjeNebR71NAGfY0VI49iYMRSXQZLZhsTnu1NK9PikC1LI+wTV5VjSedonsfFp0nhNR1gtsojIW4lSAvCe3+xOzIIsJMu/jEGeCFEWLj5lThvg+NlNrl7VHpwFoqC/ltj3AdUn20wBj94f+mnU+qVp+oSYzebQfdIc5pjL0YcqHzjTM0YzQLzHqiYwl+PjLkdFPuhb3510bpQuMifA4w5DnIty4M5jdOkX/m/nUVKFiOPR2yBx2U4i9lZY1v3y1eWOEYg/Fv1HuHUC5Jhl913aA5+UyXqkCrnmlfkJm/bO3mdIgbq1y3RIGUp42EkHWAM3QrhPKbVtCHnk0yUJcbnwwCfxEuJV7T1rG3yChh0ob0qOKBN+sTsEwLOrunHYS7gH2M5Yn4UgebzdHbryvotH1SEUbQ+t1p3TvXrsk/o6X7hs/KaRDw4qryBD73Kj6bb12m13R/BzMo+8voq13idH/uAnU3p9UDqPE6jjYmdWGDlt+W5sz7ddBhbOPEqgI+iNlIY51A9P/vtqcMaperhjdH5tKapXD+5y2H+9yyjfQB7YfD3qeqd3wYhdyHxud4eAcmu87uNhNOrlVo26khLeGeEfrLCzyZ5MCMEAAAAASUVORK5CYII=" },
    cBR = { "G24l8", "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAMAAACdt4HsAAAAIHRSTlP///////////////////////////////8AIEBggJ+/3wLIhGwAAAMlSURBVHja7VdrT1sxDHWc1BIb2zQmTf2w/f9/NmCMxxgIoeYx23Huo1B6H1+JeiV61XN8nNjHwW1h3UJ4J1hLQCsJ6BeuxDtci8e1+BUEdI7el+UEdOEYHxcT0CUGxi8moD8+BEhpaSHRDVb8QgK6a/hlBPRX8XlpL9A9esEX59wSAvpX8eBk4QI8nz9ExuMiAo4fUPRXAbMJJL6DnAw+m4DuDW8bMJeA7oDbLyfVL8/MbqRb2b/EeBAJMDcFuub4JdYCUg7+zCCgK0BfdjGX0vCzCol+s/4cY2aCYvFhRgp06VD6nwugNAbZBpzuP4YXcOmzwDn+pflb/KKfqQoYH7j+k+GVw0TgZP8zPGgCLZEyyZXpSvwjpgaG9kxUQNe4Uf+AQfzc9gIn1K/fBCd4qRtQmsFW4CT/U7yrL3q4fsPj/qd47Z2OAfok8Lj/hNp/I4ZexNsE9KD+1fynY2gUcOQY6UH9p/pvRebaS1ZJRxSw/wWn/mMOVuIuxrhLDX6kkMT/OGhu/gVxVzyKpFj6fcC3/I9/XJKen1CkHHwgOjlhqtLO4jAB3YBH0y/ew1ICBM8rfGQR3VngwfnvPJYk/lfN02VMHvlSw88pZOvmgwTsX80/qnfybwNjeQmDgyPdqP6V1b+g1ZB7kjHgvUyTU2gl9QNf9w8wfKmH3Q2yOo1c1XQwBTp3Ppj/dW3j3AcRUv98BKurkvEgfuBfVUTNR5PPiFbVrxDQRfWfhq+lC86XoBvHzwME64ufLwnE/xiv4aTyOx3oI+iX/Jg23jrr5TWPrnz1r/GSdL1PiVvhifGb1l3cp9v9+Sn+n7rB0ZbGy9XYeMJadtu4R0C3XL+Mz9WuXM8A1s+yG10jbZ/32pn9z/y3ucbA//SllKJdDHjt9lxZ/c/8q/4eyt4oKtDEMP5bHhNI/7f7X4ceU5iO2p9naTxYxD+9zR8r9JGEPByJjP8Sx5NJ4qPcHwf4gQSph2w1KevsUxr/31jvX6k7P4C+Y9VJa0m1ifb5uUWyY9T7v4tpILal7Kyb22k6+Jr6PI1A56+T9wVK3js6NbTG8F2kDI/+P5lkylwHAy9gAAAAAElFTkSuQmCC" },
    eye0 = { "I16S16", "iVBORw0KGgoAAAANSUhEUgAAAFgAAAA8CAMAAADVLo1KAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABbElEQVR42u2W2ZaEIAxEFdkJ5P//dlC7PZQLbv00h3rrllySIkS7rqmpqampqampqakJJYNXv0KpvvhFzBz1e6qwidkXf0QeFU3/DusnTAlWPCuZ59jBfxgCnEkv0TJ8ACRWZRB/0VbcxuolOmzdtLyg3XD7xD6Ruw0wLNvmgq6eY6+LqHBUq45crNKnlggdioBYuwqA5uiO4UI5WJvOroFlVArOqEEAUtkQV8vcaXWJk+c90aS09yhkR8R5wr7rTeTLGnvI4H3bO+Sc0XQG0qVL2Hl49XyWcr7bcWk/S3VodPK7Nrtnq+BslkFjwm7mKWyGTaw6kUN63GfsAuM8zdknIu+MFONATB0OXll3wuA+BA8t7Cm7o4cbOSxIQr0Y6zCHvBFVwMQwfjSzPgKrVYcJtGbzwlo3tTgCo01j7I1Xm4fY1QFQvQ9OwBaK5bIgM3bMY7DAHpF4SR+DFdoWGaa/sr/6rHH0r7/a/gDoDSBR2YJAiQAAAABJRU5ErkJggg==" },
    eye1 = { "I16S16", "iVBORw0KGgoAAAANSUhEUgAAAFgAAAA8CAMAAADVLo1KAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABMElEQVR42u2V22KDIAxAK4KEEOFxlq36/385dV5iVdp1fVvOG0qOgQS8XARBEARBEARB2KI9uqp8i6rUfERxIHj7J7kyMIgse1THBbT6JWnlZgmwxybE2HXdLPdg1K8S9eEncFDg5mUBo3l1x0DO5vVKGeuQ5oApHO+nLWomHyBCBAAzY/sBoqeaT1oD7VEGfplxb8/BI/zJEjVx9SP9bmZtMg29Uz/HoK1yBan6qk3J3J7wtWxZkG2dPmGjoGZptyfKlu+W131CRcZrpg8bXPew/UrXj6ZpUuq6lFLTXD9vmxoEUONSbUaMSxsWFe0LdFDY2k0HFSJlxMDbu7D+qPysWQj0SewDMFrwJ81GLtYvX1duXF1pACmws44wXrFE77mzC2WdUrz0hfzIBOHf8A3HHTh2ZXb8GwAAAABJRU5ErkJggg==" },
    eye2 = { "I16S16", "iVBORw0KGgoAAAANSUhEUgAAAFgAAAA8CAMAAADVLo1KAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABM0lEQVR42u2V246DIBCGKxWlHEoiKIiHff+3XAwesK1t7boXm53vytH4OSH/jKcTAAAAAAAAAPxhEhRIjpSmTMgVgr8Bo7cQQrI0FnN5IHkkFvIrZq9q/TKJxFjcPP0YKen6lJGQv+L1oSBj08ZYjxvwVddvKIb7zllblVopZaYjzB9EA7Ggtmqk9oVWM/473VIp/7AdL+2kZWgjdTyoXdCVvv3I5Luqo7IaW9Bu0gr8LNBB3ZrCo3URU5pVqcuiUKabtdmLWaFjfppKFc9RdrZKjl+PISJT+Hpn9IZU26ZfQs/SN0cc0yX2XVObSuvQvtalMa7t41G6ErRnJWX8bqbuMjuc7CXdv+5y9mBi45nnJP147RG2sR/4Bf90wZ4xofw6G6+ckux8+I8ggT8iAPxLvgHMc02Fy6OnnwAAAABJRU5ErkJggg==" },
    eye3 = { "I16S16", "iVBORw0KGgoAAAANSUhEUgAAAFgAAAA8CAMAAADVLo1KAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABYElEQVR42u2W25ZDMBSGhYRIdmIaFZk49P3fsjRtmU4oOneT78rC+vysfRBFgUAgEAgEAoE14jjGxIGH409tCaGUcZDFbwBYnpG9T4hJlnNRbEFwSpItziRl4Fdc7viuQZ6u2TEFv2uF6WYpAHujMrlH6PdLlqKXsLDs7AYaO9GMJ/pFOyNzMbw6+86auirfcK60MbbtftqzmVhM2q4x+qz2cq5q27rXKOhMTIQc1aYq1XFql5i91K4LbY5re683ihC9feZeH9Lq3vOBn6G5U9eH0xZ8ocnHqhvVRp22U5pHOQiy0n0u9aXR26xKN09tuj4tMLvXtK3e5Vb101oA2TDcqLi3S/utl+Sltt3UcBxvHJyETa3YWqOHHlRfAyd16zbbzttY0j1zGaXwbh65gZzj3RsEZXxpMj3mMMVH1xOmfGF3QE7Qh7tvWH1stvgkMJomf7ipUTyCwi9LIPAvuQJF5V9m8CyauAAAAABJRU5ErkJggg==" },
    eye4 = { "I16S16", "iVBORw0KGgoAAAANSUhEUgAAAFgAAAA8CAMAAADVLo1KAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAACPklEQVR42u2X23aDIBREAwIiIlTjrUaT///LCmiijShg35p5yYqXvYbhcMDL5SMvwQghTAjBCEH4V1CAcLwWjsB5bERmnLKrbJs/J9kzFkevAABE+ioKR0NiGzlEJ9DARGt5GyAdSLDdHVMajb1NRw5jVWMintWH3dyoyUU+8RLX/JRp9zgU1/npMTMC3LnIa5bdyIoLPevShQyI89CeQi6v4BgHLP3jl2Acha3+w/R2xoTx5Y8EVjawlNR+1ys5IbHePjCljHEuJeeMJdS0O2TuhohIKRIu5IZEmozXkzC/cbrJXNAT1/UJWAqnmmdL6OOXFrfSuYJBktozp+OTCbhgZkVu8VMVNdlNBusBujDXcJGk6ifeWZsb1KHv2qaqyqtWWVV1292Gd+OC2JcPFWtq39ZXq8rmu1+ys9gyk2CN7duyONa1ub3Ygm7mKxbUri7cVbXDE03eC+2FvflQJ+PtfULzdQ9D2Yy9t0WYym6yvaoNPmFvZR6uou7fyJk0ZvNTKhoVyKoF4kwodHOKW2usZL9q2Jiuw7HDY4uryljnPFRfIaom7Oayhmkg+ulW2hocMtUxNLkH1kyZwmY7Owoyrh+do+28mstXZuTg8MHMWrl/l/lhBN1sVnKH/Q/SbFovfVsVtgDqubfpXu961sPs2TnuYzuuVaMzvOKq+vGqXwrqcw4AhB9tI7rJZgnyP67EqW2TmjYNTlHomQXR1LL38wSf/T4dD0JscWwRnNGg7zD7QU4JXD766KP/qB/Tond8QRB5FAAAAABJRU5ErkJggg==" },
    eye5 = { "I16S16", "iVBORw0KGgoAAAANSUhEUgAAAFgAAAA8CAMAAADVLo1KAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAACeklEQVR42u2X2YKrIBBEZY0gyGjiErf8/1+OK2KCCzpP96beJjHHouiGHs/7JwURJvTWilKCIfgr6sA0RDG8TAVY0wjGCOHJ+jX2hKWL9QNEug/JeTReXThA9DwaDmtGK1/3aHxiI9EmdkJTV9OA7GGnrNxM9zHgI6XYvt6BDG+25wHj0Gb6eBzQbpcqxeyLQ4e3bTQBFl58pfhiBVBvBzrol4wx8BCug4GUsxN0iKtjYDMJQtSB4dyCTAkjjt2cATXe3qaK2r72uVCzQsG6R6CZOKC7tQGJ8UT74wXToAetf2JWh0unYBYuaK/X4k/hUMFc6BeDm5yB75q+YbNPwMUGmKmxDiBbhS7hYswDCBVsJax6MuQf1Kauik5V/Q4XeOAuIv9QuyVyxGpkmSX3pdK8bAx0gDz+1jyfEssIyuwe23XPyhndcsXOTpJwxpZpvK201Ohwu9xgoLFNHh9R1oxosdXVNNTYND6qpBrRt9Vu1nYdsJ0e1WjaHgcSk90sjhyVND06tFUcnuw+nbGd8sG0b+X2KTyic4qHPPgK9xmdV9qTA2Dh1o+fK4rLnvzWby03j34uqjdt5ixV1xFXuVHanVCLq5zIsEOnl7hJbds+KPuQz6OnBvw45IDf51wll7DWvu5OoHNojQ1Wzjg8VEeduWxjnNUjVm7cIXhw/SoO2o6SYjqSJd258/nQLM3zEe2WV9Hom48cGLJ8OR5zVZ7EawGkz8q49fDB+YJwfT81VZGnj/bUHXjxPUnzojKv6dB3mYIAFdtjxThYSIY9V4FbsDMJCd+dOm2lHyi7BCNX/6lGpJ1jQ2OM5T5F3t8JwE7A++qrr/5H/QLfUoofUMYKTwAAAABJRU5ErkJggg==" },
    eye6 = { "I16S16", "iVBORw0KGgoAAAANSUhEUgAAAFgAAAA8CAMAAADVLo1KAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAACt0lEQVR42u2Y2bKrIBBFI4IDoO0QjRrj+f+/vAwimBPnvNyqsx9SZUItt90Ndud22ytP6vZVeT4mQagVEIy+g0fYMK0CfJmNHKfCN0LiQ1/738ASXzlkqfsQ5217ZKSaLwDQdEty3rUfhjEPMbL+AYhzW0x5GKBzdqlLumGA0LkkkIol+Ex0SQx8RoLIuaSQyFXBoUgjGUF0CwH8Gdhx7AEw8RRi4YFw4PEZsfHok4hSBkBpbIoh0L9J0/4Brs6KcoUjQZyJxwJOAbBO4u5Ai5VkDBwHSOCTUsohteVDtpgRVVzjgFivP5OmryIn04IcsRUwg9ifipPwd+YbPQ1tbfohJCtgkRFTPz5fpFp2QqbwAcRrZSZsKK5HZ9jh2dRVKXWvm+fgoDmasrFaHFTfOEgdbFeX76raYUKrUAvDfL0ixErkMYt9VsVn3VuD5lgZ3qgMYTmydpuyWNHDoEOyZVhEObXBbYot1YMms40Iy6wxg22LPWqM6S3DfOT2Zb5P5VOT10OM05H7yPer1uR4fX8o7qvMj6h8KTRd5aro5kfVKjLb4D6y43ooMveW9obcvWV2RvdhiRxc4mZZuUD2x7Tl2VkVr08Z9BLF7c9zsyzvJTn+dUTIE+cK15BnO4UobpddlCKnbjvAJbfNrkuS3TAnAjw0+VVs1ctydvcJSVKJrq9hx50974xQoqqtvub204nhRbrgqkvYj+cyYmfRE5YtNIiY6+33OJLG4vEascnKYY+1659up+286swbNQk2WkI6nkbtfct3XnfD1LiQHV13lIzv076piqUA1G1v+yG2d2IgdOpYhr5r6rt4H2teUVZ10/VuA5dGR0YcL+DrPeHYcSbx0fFGsEO21Mea1j46TjWp/DUn2HmBXB2o5WTDUzslcBpdm6TfI4OkvvyPxZ/+9Kf/RP8AUGKeHX0MbS4AAAAASUVORK5CYII=" },
    lens = { "G28l8", "iVBORw0KGgoAAAANSUhEUgAAAHQAAAB0CAMAAABjROYVAAAAJHRSTlP/////////////////////////////////////ACBAYICfv98GuJKMAAAHnklEQVR42r2aa1fbOBCGZ2QnJSlQSLj1QD/s//9Ru4H27O5poWFLS4ltaWc08i0OlmzHOCQ5CbEevzOjkTQy3sDbHyr8p4ioFL0Mh2KIUlT0uKV3d4rR9BgTSurUytGKF3q71ro32AONolsHwuKtPPdjlu0divGdaKMHypv93tg/Oa5Ss0+oIpFow4eDx1ILnQaMETbCZab3BcXYBg5HLCJWrIoinbEWTcdlV7WvQNmwjOQ+IspOTW5WhCerHJgr2PN0OBQnq6JbUsunoqriSb6gZ+Ya6jv87WViBkKjzzmSWq0RDeQv1g4vfE3UZ/nzMhsEnbA3uXsC6AVoU0GZytNe2IZ+xGLpi/OkP1RMq1imIKvyzNaTsCki2VjTx4tgE29DmSkyybC64shtpabIWBnbWFutphcUp38xM6KrX7jIlIYOtftovb2uWBlRK2Qqad2YHlBhRtSIkyktz7fTLJniseDSRRjyBZkYzsOoNai1LbtT5zLpmL+SYKPoeyFWgTImo1POgixcg06bzFlLklPROhdLYx/YYeds03EQdzFUYc6nSUti1cnRwhmZjcuXi/eTblBO8OzPknmw8eRyvTmxTIYaOpdae4i6QPGzDZCSOZ8GZNT0w9JpTTVY6ho7QCfMjErmbBM0ZOnNAkRsarUiTMKhsQ0iLLrnQXBWSxYywOrE2CHiIQ6F4p0NIhrBHLPDYJUuJIvoBOwg4TVwDo2tQyEflw86DZDpUsbWTEvSjsOgiiOXjSupZ9ZtUIb0TIJ4QwamMW+tgqCRNS6cuu6ZQMcjuZBgehEDRyFQvEX6NadbS02h85HaqRoNrXbs93hVoLGdgoEz7oHuDtVnEku/jZ3jxAFQmoaxUGfcHkJJ6qUNJmqDvfroh0YgQnsb1xmYpT5z9vd4tYBS6Mo4NdP9oPpCMhMHMPqheGuFngqt3/LEnWhA/+LhtT2UlDydULrOue4L1Vc2gEkqH8oLRTuptubtLdSdSrNg61QVoJSsK2E0FArmyWrwQHFl12USRvMhy/orIwc31+ZUgiq7EHOTBT0EqvPpI6/rVLtSyH26F6ixs1JAj1KQ9RdH3uGQ+gWYa0f1OFXlpYRT69NBQul0u2D90ahONKFSq6muIfpLLewL8NgGtQMMVs8aCHULnhapCsqSyV6g+YTHY95KxWQgE/K0Br5B3Dodh6usGxmh3bzy770hg9YyI9GwpWEFlZrfPnxqchiCP3oljHCovCA/bZl3D9Bmp92l9MYWFnF/UBkmj1rNK1f0ZFOhGhqWzDz15RklSd64UXw9SCquKqGo25VWy+RqqFCTR5NXaRm4g6GFao/S68K+xjwOgUr1XRx12K5UpOIzukVj7yMSppR5NPihkHeaoVCX2/xQa1mZhprvvb2qVqYyYPmg5qMNpRfJ0dEAoWwwse574wu4rJjC0dFXqrqFitAMgqAGNxJ4cT+onIbLUChcWalKgv2hFzVeWZ0uMOcB/Tm15X9MJYD7GFjdlUK9q3lp31wKVckEOO5tXCVTgZkJyVx2FW0wk1gKKtrWDt7iYGaIRwuovpQikJaufd9RayyRq86cUB2Wo1OZr6hewRTf1Yzrrc/kUHMuXjWqu9aCuRTogQmEcvGJN1fQDYod/DrJmWdypr/4VfYOLkJy+R9FK3ydBvUcNb11zHM3pfRXMytbJNE919Mj3uqQcQfO0lDTOiZX+t75SyUVNdm53TQDFaGkfuMVq6YN5iygPFNtNTknaEbUWLnh/99vk7ZV/OTLqs4E+Nl5BwonX7nWHIFJZD+PW7h6ddtrVayAbQxxuTjJsmXaDQo4/cp+VUhn58sSel7t2OC7K+Z79GHpmBuEEGpjK5Op5FXQm1IsPa9rW5mrcjqdy7RMnt4FUJubtt+4sk6xZF7snmhlj3ZrVzw37TJfgicGhHqRZp2gRL2XrWKK4N/a7ohvb0pXtokdMu+fOTXTV5npAKUM8yB7/+RZ86x37v07wyIuy0rDzPyoUvVNqjtAIVqjw1Irv4wYuS5VkIvKypZyQlyn6k9JByiZ+IEriu5+DvNkTI0r984sKotvmNsd4gbV7Dbya7eRrOUuErlzhVv6YYpFkVsLlshil2ybqv946QAFJCxzlb1jpqXCALxJVuh5t96ifso8abDWXnJ0YovjWZammW6WQAxnTP52Nq1svqdifPp5FEXK9oEOSkXto6sGu1pf5Xak3L3zrduCnt3/ixjedITaBLvGvPzVLIK9b6Zl9mqN+jHrDJXbWNZFpQmLisbh7hvb8BdsUT+RH0xHqIDp8ViUTo7abuGbPm5TmzGM4XdIoqu9eSbSP6FJvdFB0bu7g2jtLc/q4/wSKzGsoC808Eh2UceGltm5pH6OxoZmJ03q3/+8m2CfQOpQCEDVGsMjKCWt6eaw6dc/1ajQ0sa78/BY0LK+vSOGR4PqZjR9icaGvhbDaqzodXrUazE8mlIy8O4YxlGhUBQ8atR4bCicNKl3k7GhO2KYqCND0x0xrMaMXhfDqP6rx/BlMrJSMnCW1GP4MoHRodsxfJrAm0CrMXycwBtByxg+SeCtoEUe/pDAm0H1y9zO1o4TeDsor8eOS+ZbQXlmWjDhf/q2VZU2J6JlAAAAAElFTkSuQmCC" },
    seal = { "A30x8", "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" },
    fold = { "P40p8", "iVBORw0KGgoAAAANSUhEUgAAAFQAAABUCAMAAAArteDzAAAAMHRSTlP/////////////////////////////////////////////////////ACBAYICfv988MU/5AAABWElEQVR42rXXSXbCMBBFUY9Mj9MMSYAEkoFz2P/2cJU7SZbMQfXyF3BHVYNXlIvlar3ebLbb3W6/r6rqRfYqexv2/tyK+h/Uov7j1Qa94aqgB1pVlFYF/aBVQT9pVVFaFfRIq4KeaFVRWhX0TKuCftGqorQq6DetKkqrgl5oVdArrSpKq4L+0KqitNqisCroL60qSqstCqsdyqo9iqoDSqojCqoOyql6/LTafhSsdm/Kqh3Kqj2KqgNKqiMKqg7KqS6KqR5KqT4KqQHKqCGKqBOUUKcooEZQuxpDzWoUtapx1KgmUJuaQk1qErWoadSgzqD56hyarc6iueo8mqk+QPPUR2iW2ocEqg4hQapjSICqExKc6oYEpnohQal+SEBqEBKM6qKY6qGU6qOQGqCMGqKIOkEJdYoCagS1qzHUrEZRqxpHjWoCtakp1KQKyq5RG5ReuShqfuUd4XLH4ie9cEkAAAAASUVORK5CYII=" },
    tape = { "T16", "iVBORw0KGgoAAAANSUhEUgAAAIQAAAAoBAMAAADNtE8BAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAACWUlEQVR42q2Wq3JWMRCAT6Hl0pnOoDCYegwaDB5ETVEIEK1pn6CDqGeYwWOYQcD8B9NCC5xEIFBkj0eQd2E3191c/oPoqiSz+bLXJMNwBXL3kMt+R55FhQM3zRteIuIzeDGKybQaw2jlRelKyW/7jYitFoKJJ4QNUCH2yJOnjAFiN5tpYMJmv4hw29q/MFuhwnRMOtFa0mQy08LpMGzYILAgXotOs5mAC2jFThMxF0daITCnpZ/kyZuWEXO5NMfdVljxhwgbDumc1ixc86Jn4Ay9g4hjni0d4qdZAnW9OYQYCeYCEUe6VRS8BrQbQsIZhlaXiLiG47qsnDmhRDWrKO3RrnodbZeCcdSqSY6AAmFiA2jjjBi21QJCR8QqOGio6mMPvceEqD4ihcU42wUiNSSm5NZ/IvzBEB2JiqfkyZMFRGz/VZERJ1+JsJncyup0XEodR5QNr6bHiDjJfuUrIjc6JESqMqH6EREP2whRVuKWke59IE9qR7oIXRBQ092/r7OCYkaLdLSJSPhEhPtMPWqPwnZfVIFh5LU6niPiXTePOZ4MaeTFPP5AxI1FROdunxziBXnyaD1Cr0V8IcLNphV5WESwQCiyolnT/OicyKrkMcwTIu5VCIw6SARUT5OKjXfG60K8O8KRjitUPt9daVWHyU16zXuLQoTn6ULmCNMrah9E2e2vgj7TXEKMLDDfEHE9Idp5dDaxup6CEdpPHwzuLTJlV0HjW5ATwTv7wt3gzdBpKBGdkL7Flwg6CD6CbmIVvUVb6Q+2n79s6W92WMmB/K7tXcWX8R9xJs7wRl+HnwAAAABJRU5ErkJggg==" },
    pin = { "A28k8", "iVBORw0KGgoAAAANSUhEUgAAADwAAAA8CAMAAAANIilAAAAAJHRSTlP/////////////////////////////////////ACBAYICfv98GuJKMAAACYElEQVR42u2X227cIBCGAdvrSlWktte9SDbv/1SRIuUiqiL1sN0F/g4z+AA2sJu7ViXyBnn9+R/mBKu/qvcPo/7Dfz+sjdHvgs0wwjvnMQ7mRrgf3fnEM/w6ncf+BrgbL6c4hQLw/efYXQsPdkKFpevtx3AdfDjPU8CDh8Lb4Rr48HueksOCy1gb3w5teMhYa4n3gX8dWnC32EwLDoreOmahXrsGvA5KR4OyBM6yNtDX4f6UfCWDcMfaL30V3hqmKUfD6tltXQ02ibCSKFGKK4jdz6YCZ29mtSCuCfbBZ11NOYYI8l9CRFeg+U1G6yLMVrMKs5iGmux+IjsKsJ4F6c/5mJvz8pXMdQUO+exlxLTmlce5rqZnNHS2WaWfmbRJ8zE8wKIr3fkDOZ3AiAm9lKJcHmKVqpj9QTTUHKOJ9VH+fu3ZDGY9pZH4KrJsmFflOLu4Jji34kNmU5qEua9kmP8oCUV1tGRIiDgLAsfJZL0XKjdVgrdSxD60Ex9ZuJrDlL2LpRBqmHoQtyFwadB4RL2TWPF32Gc8sUEfmsqB428bbcjdSRka3qbC+sNM2Idm97x8Eu3QQaY2JPlx9O2+ffksCSG01lNXOLprdozLlyWfly3nwe1uwtk5jKRM/4I0Px/tOv+lhgpwaNnPK/bokBReGZ5SqDNPUgt+7ahUuAirvRNFJlw4VmB5oHbX7DzRGmgcaDhYeXvbvNkU3ovcCCRfFZVXNNayG7ZyiJPn501js4wCjDWez9E6xCHbAwDsBsOUTW7fN61Y1m6aqr8adypnWqQOw62H9a3D/oXfGH8AIvlrS2Jn3PcAAAAASUVORK5CYII=" },
    under = { "I16", "iVBORw0KGgoAAAANSUhEUgAAAUoAAAAWBAMAAABUPMgOAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAAB6ElEQVR42u1Vy07CQBQFlq7QRNcwYFwLceNOfCxcghf9AcGtixr8ANqR+AHK3qS9snELhKWJMOAPVP0ASfwCWm8L1SryMFiNSc+u08mdc+fccyYQ8DElQssHpYromEJocurPWCwwQsTNap9jRRBqeC3Ei+lG766YCo9oBgoKZNj4w1gMgLHv3lJZOMcLVDkneh1zIkRV5TKkXZ0FFs9df5EKXVodElC1qBPiWX7dftuDXIKEtZzcSg6zjgMx6UM8mTOi1ywOmK7PWKnbvICEVSsUz5bqk44lkWtCtEllXbTsy+VYH9eNcWXpP2f+FrpqJjJqcoEj2YeaaFpiWnPxzvxmiKWOF9amMmKthqhx+RAgz7Ezs3TV4up3PbdWKNHYKGn7a6XhzICcDo+0wY5bzJ5wOdMQmgIsSmVjUCgP1NNb1C51CLkCV2Av+hNJQdUyU5iXrdkbHdmC7FPCOOvzwydsnw3sZ0sqkT62x1QupT9EVJZLG54HY2wL4MjOwocuZYTGlZM8L1Xux88rxc5Jjjt9mLeeclxq/IzLjIiHJINf5onx+DKZl15FDbHe9+jzsad3uUs0DV300SK5YbPvGganrmAxu/YGW15Db6rS+9MdYtuQ8PzBDo4NFsjKAKlowIcPHz7+I14BUFx64RH/j4cAAAAASUVORK5CYII=" },
    stroke = { "I16", "iVBORw0KGgoAAAANSUhEUgAAAeAAAAAMBAMAAABIC3PrAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAAB1ElEQVR42u1UTU7CUBDWGpcmhhPAAy9AgmuDwQMIr3IBavemhoVbymsvIOIFysAFVDyAdIDEdSMX8OcCQp3+4F+h6oJEDd+mafvNm5nvfTMrK0ss8c+xyhhLxhGkDOc8P4OSCCKlNK8CgKWl5h+Rq0IXbdD3N2PybHGZEqWi9W3GllcQfvZ8DIVXhc5LVG6h3By4HsZ2SyiKKkzw0EX/6z1eAuDQDWCfFllQQYLlZAHoRnBvVdhbmkzZxJH3+fE9xwGhFcMWElQrImVpGNAdvR1D0rSERjLLou2nf7YtUeGKMACuYIqWEMJoD17Dxj2rXlcqnO+yEKFiJ+5CMUGqlzT7guUgPrkLxuRmhxrecP8mHkii0U+Dbqnhdd8kkx45QlfC+08XuKySQaD/0aJ4RcbRuY/Dqjimh2pef74p7JHBOnjnvfUsoZPRpnOAAGfGmdEEaOPHoFHgBqhPHZgulM3hjFuyrVopOx1jaW8Wx3XIU1Rn1mOxg/NQl+eLoyBIbdT35873tulPhWNp2XmctYNmBxFEJZ+MWYU5nv30m8kkaaNWCmdLSkWXUabcxL6D0NAClYssevSWCm3qr+bPOF1CPros015o6tt7W/pibS+xxC/CC16bRSq6zsIRAAAAAElFTkSuQmCC" },
    circled = { "I16", "iVBORw0KGgoAAAANSUhEUgAAAQQAAABMBAMAAAB5WtSMAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAAEBElEQVR42mNgGAWjYDgAJiUlJQUwixHIMlJSoq/trl1r3v/HAKdXpCjQyfZz/3GD2zNSjWjiDibV0IqOjo7OVfhsRwN/z5yiVqgwhXURbfHf06uAYM975FAJosBuRiXV0I7VOK3/u7M1FJQeGZVMgUFUFhpqpCQA06lauRdJ4amOEDJCw7RrzXncnv1zekWrEaHAi5iDbMKfXa0GpHg/Epv1d1a2hSgpCZLiEeGwTmSfnEwiViPreizZrZTshCWcsRZuzg3iQoLtPnI0rmgPDaa40BHphhvYTIx6eMj9me5EtVzNAnfEMSISwjqoe6cKULVoYemBuuEFwSgVhTjhOPWLOJYqSBT/CsAfBlHgYuV3IU1Kd0a3OeAYTsCjhnke2J3bBBhoBZgi9////68Jd3YEJ8VXgbSt6cyAjliMQ04DFFd/p9C8tmWs+f9/CVYZK3AyNGCgAwBadRiLcDQooRTRqdGj9f//IgxBH1B2MWCgF7D+/y8BQwhYaAgw0A/k//+JKiABdMFPerqAgfn8/wKUgguYF34rMNAVcP//ihoqmFFD86x5/i9SsHMAo+EQ3Tsi+v8bEJx6YGYQoLsTOP5/RJTLwEAooH93jPH9Fzhb7///bwPRJZz/A8EckEBgYIj/Ba8/gSlhQDrG+r+R8sOBgXEC3Oc8//8bDIgT/OFFtPz/3wMzQtH/BVFEfB0YJ5x/gHDCxwFxARsiH+r/vzAgTpD9y4BICxsGxAn7EfHP93/BQLiAE6mW4h6YYmH9b+Rk8WAAXKCL7HHG/5/p7wKO97+Rmwf9P+juAtb3qHlA7h+92yvi99Haz6z/J9DXBRrvMZoH6+lbQkcBW2lP0cR4/tGxAc/U9x9Lj4Hx/BP6JcT9oN5zA4a4zP8E+iXE/1i71Yzn6dSX0gSP4jzD3rv6Tg8XxIBdgKPzWv//OX0SIu5RP+b7NO/bi0EGVY8J4O5e0XaEg7kaMqSLbxzHhpbjPExZ4PHMf8sECKaVpTSJDNVusAP+LlMgJr2+cqC6A9whkwFEOABaffyj7vA3owckEf5bTmTBwwoaA//dQj1HuO+HDL9vJyFwLUCO/rei1IgqDtgHccAOB7JC7v+ZVWRNrMGBSiXEoNdtpOd15NmxW60k6hdSDQ0HzamuAY9nn5qRqkhmGspCmuw81UpkWDC5Vq65jzSNmWpIWVnWgzxBd2p6iBL2JKoMnkgGextlTvVWCRWStOgczEnoM6dWdaQaQQ1ncuvag30m9d92ahUuIl33cUzWntm958x9XFO5REcckak6vKMLPBF+9j3hOfM7Z1atbA+mYdNHyCS8A+SalR3toaHOJqHpnfAZ9X+nVpQG0XcRByIPKLuGhhgpMoyC4QAAFl7Yf3oDZT0AAAAASUVORK5CYII=" },
    blot = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADwAAAA8BAMAAADI0sRBAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABu0lEQVR42t1Vvy9DURR+r7SqhE4qInQmTUej+guYDAZKDDb8BYwSkYp/ALGIQTvYicRkqNH2WEySlxCl7Ws/5732vXvuj/4BnKG95349937nfuecWtY/sb6tq8uNXmDsEL4tmdGxaoA+Zo3oDDp2YkRnfejdpY99AzpB+811yz4CPP30BIXVg+1V4EtLiFj9dILsMlBU4O0wlizuoiajSbqwEHk5NXUKPhOeXcWHdDPQ4P4kPO4OA3fS47oSuTWgIF22iCfmVeXDLGsA3+wscK8bkGa/lZmSzbOHHwJeFHgQr9F6VCHup+7Wo3UeOFZFKCHL8tpR4SkRUTKUV1KwJQW1AoiJXElrvXqcloBbBjgKgfqmwWZNwA29I0QyVGYa3C80NMEJwdY1wKkmU0+HR4TEZQO1/Cer07YG7wmJp/W2sG4rTHsmfph2kWmvPVuKi0SCV5Ra8+QWa6alWnKkJjwF7rmfk9rAL2VOPqmWD93eiMgkHNSV6eAAb911xtGYUibAQ7BacU0K0sTB84I9d03fbX0u+hMntHPDYIs7IXpjHIvjbge96DGQM/7I9XZ7TnN7+WAz/Vf+en4BNO4O8LefoW4AAAAASUVORK5CYII=" },
    quill = { "I16", "iVBORw0KGgoAAAANSUhEUgAAAFQAAABUBAMAAADuRQ3yAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAADPUlEQVR42t1WTU8TURSdaWmLfNYFmhiU2ZqoGBcsBRcmxoU0LkyMRvAPWOIeh5hgIlFLXLhxURaGBUZbjAsTFwV3YnQkxoVuRhHjioxQCm0pc3wfM3TGvpm+NXfRdl7PvHvvOffe9xRlv5l6RhI48NTCaRnghQKITTQHxl5S4BrGmiIvUuCby1GMNgFGHwK7syTMptBDBuxZjYWBVCjyuIVvQ07E4dDrwDP3dxxDIaTfgX1376k1hNfII+Bx/bENWuCeGeCV57kDgZveAn47CbF8uu0g5AmgmuTMGtP0a7gWgIwThRxydI7RqwHQHPDVTWeRfRsVMbIXqMxx92aNxaFiW8wTkTPFHQ47m8axKYSeBN5Fq5z4HZ5cO9aFm1qoJBNlHvMMX+vD54BIJ5T2MtvLTUZ33/FbASVF6dpiMbulbwjLtQ20iPoJ/KwrGClsYQlksEo+R4pKC2xt7/UdUYvwDTLrhKh5d7FPSOtRlKmkuR9x1AXShVzlcI3yYuTTnkxMEQExVPr/Uuh9/PIsirI6hoX0BoWajk68rneE/rVskfEwXV8cRrER2UJSNTZpRREJ1IGpT6iNUVGmG6GdWFaoWCP2kHrVoDOIJOQh2GNppCIE2oqVwxyI1zTULUGoZo3ssakWaj0WA36/yd7Pi3qqRJjZuIT5hIXdpXvnWAdYIv8dpCwJs4ybPa4O0OAbbJBUKuHb73BEOLCzRBVSL1V/U4j4V6wqUzHvb4pFYQGWqDT+li+IklIS+EnypaFFrkw9fzuXYv1VVIS9kid/rSotDxip9ijrNOEM7sSoavxJxjj971Ms0pJwVnRD6yXuEybw4QmjP2IGnAF9tmrYlPqD7sqNgAGk9FfbUfYuHIEdcFoMbqex4K1eE1+UICi8B4maRdAAVgZtX7/rnC5xrPA28bj/jPmfrPrhoI6zDgiGLrs/e3KeU1NgupOUep4oW7sdgoxwvqMvqP6zWthJ3cEnb+zj2tKkFn5R0CuyV6mIqIcD/O8mZaHZFVlks4uMx06VpS+IxoIsMuRy0kDqlnxSM9JJ2bL+VaMkn5S0/4y0qNGgydBoXTI3aadSqvKVKi1qa026UhPSTO1L+wcrQ66Tbcz2bQAAAABJRU5ErkJggg==" },
    burst = { "I16", "iVBORw0KGgoAAAANSUhEUgAAAHgAAAB4BAMAAADLSivhAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAADgElEQVR42u2YTWhTQRDHXzZJDWlTilKoiG08eNBDk7NQ7UUQFFvEg4LSogeRgpUWxItWELUUIRXFk9KigihievRki4hgD00FUTxIrPWj4uH5WRub5O+L7sdrm/d2s+tJO6eE3d+b3ZnZ2dmxrH9NjpnA9+sM4OxRAxgjJvBnE/ibCfzDALZ/GsCZvAE8Cv4zFK8UToMjze2Vwim08kVUDHeAISEkK4W3gMVnDRTDfCX/1YRT7DOqdu9jhBXDMP01lFOE2/jEKIMD+C7GSdpn/00YpL+qGBx2H5GdBR/NUR7SQQZHXYczglkfOATuIZvCtWh3Rc6wf1S+ZhPpvESRD1aj4Ou1NsyzKKG775gr8+XyUs3XHaNBkppaOuYhBBijVqYHI9UpFM9KPN3tdmtJBlyKOyVwlG+aSp1QLM9Mo0Wvr/IAcktsvmeByeIeB7xsjIeBC66/J+MekwY9jATp5dLkZeoqoJCUJkQvU7cAOf90EcRDr6HAEPDUF47M+Hw4A552KpcVNvJxbboBeKt/v6y2DRZuNRhdjA3ZYQM6dFpl1qpd2grqr+CBJhroAt5rsiQNzGhWd2QUeK5bGXajeEnXVuTlvVZrWQylK4v8+JmkHuyEjSPFG1pw8PxvGpoPA7Ln9p3xy3XLHvzbsv54/7nd6/TY4B+XfryplQI32aD8AR3dhycorpfiydZD/QO3zib/d/8H9k4UOzXZsJMRCpp1xYaS9zVvv+0lt7/TY/eV2Gd6iWR/Kf1d1NO7w2E/KLxyN/aWLcI/9qooacSjJTu7+vigYrnjVBT6CXazSZFIssA1bdoxT1G/NjiCxa+uBXLCtxlFnKLeW3WLpPIldzHlWbIDcdnJve41NISctj3WAJNlB3oUYE9zZOQOisDrnZqaljdJvJ6LVqIgC+qALcy1bXFojchXzUuaF/R77awZIHt31+IN9zedG/7CTSnxf9sc31iM9i0jOZ4IJOuuF0bp+EThPH96zypHS2aEmYF9MF1UTSKEPbQjvIPXqHybR5h5wrwlE8ZXRTiW5xUMP6Fp1WYe7yUREXJrpe0ZpoV3mMVOg3iidlXj1WKzO9I3pwRXCX2pMVfnRslZNaLt1S1gYis97BNCR0LAVvOkCpwSz/+YCybTSsEp4jjigq24UnCKLimptIER1ixKF0a21l04b1ALRqcM4KDBqpfFR34BnhWEIkfDzeAAAAAASUVORK5CYII=" },
    glow = { "V64", "iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAMAAADVRocKAAAAP3RSTlMABAgMEBQYHCAkKC0xNTk9QUVJTVFVWV1hZWltcXV5fYKGio6SlpqeoqaqrrK2ur7CxsrO0tfb3+Pn6+/z9/vEK56PAAACwElEQVR42u2agbKjIAxFvfb/P1mzCgSSENDZbZh9M68V7Fh6DzehVqHYgh/4BfwsADem7wO8ZvQ1wLgNfQHw1ID+7fMYtaS3CLx6E/PO098BMNhLSXpE4OENPI4imiMwPY4RRKnSjIAnfXRh0mGhBwJeyMNrSKoaI/CoD+tC9Z6eCBgcMvLGhOy5QtALgNSHTzD6NCNgrq8gXMv4pG1GwEAfLgHKgNYnn+ABlDhsnEx0yEAeAFq/7kYAoT8iYKoPBVCjSABoRoCfAPEUVuT3gAE9QxPgGtDqJkgyQB2js4CJPlcqD5uKf8+whB5wCwnpxrA5ILPdVWYMANJArrgIEzUDTboUtmEIGtACVPUbpPSAthb/XPiFGUwWYAOU5RvFOmjayoQNEjwD7AAKUwlCv+5EJrQFuAaqfHuRjvIwbbriVUEYCx2gylfpvWWi5KBF/1QYkQcXkCMk41/1q4Uco9btSpCpljHCyEAPgMgBOQDfQgdQhF2UHnCK0iXaAYgIye7vjZG6kMcQK5/GRBcjTCKUdfdSXSVn4ZbI8mepjAdlwQEUxM4G+Im9AoryyZCCKENpCjDjp4g3Qvog6yuE8dADuhSwft1SkLYUoKxeGYJgkyABygInIInn6j6WQnQLp9IIjNDnPBcgM1D1GXO9e4uxfkfYyAfYHO9Ai3/W/mTK1TBrH0zhPNwIJ8seoOZAGCiEKwu568d5WgstCxNAl2PR/0+qt6R+GA9dll8CmMD6n88FOI5GKNn+fwHfD1F4kqOGafgXbdGpIvhkF366XvSDE/WTGf6jv+SyJfbCK/zSccnFb+zle/gNSPwtVPhNYPxtbPiNePxUQvhkSPx0TviEVPyUWvykYPy0ZvjEbPzUcvzkePz0fvwCRfwSy4JFovhlrviFugVLjQsWSxcs9y5YsF6x5L7iTwO/f9z4yYA/jpMsu+CyCnwAAAAASUVORK5CYII=" },
    spark = { "F48", "iVBORw0KGgoAAAANSUhEUgAAAEgAAABICAMAAABiM0N1AAAAL3RSTlMABQsQFhshJisxNjxBR0xRV1xiZ21yd32CiI2SmJ2jqK6zuL7Dyc7U2d7k6e/0+p9Oez4AAAFpSURBVHja7dfJboMwEAbgeN8wAjkHEDdQzrz/29WQEBmitgb+nspc4PRpvM/cbldc8WMQckG/OiCJUEow+UTobE5kjhk6YZElGHv/nnJSiJxgCGWMkqMUSSHOU4gcdibooLRiKBOCUXpkdKkyQVKy599OaeswpdgRacswrjVnWyofWhjGhTFiklgq7XY459JaGT87pXS1ZkYI5ZwS4k1lDi5J6OVI7b2WLyk/pbUTGaVMVRmlZiqVchNaHG2LEAqrEyknpQ0klXG+btvaOxOl3VDqlKHp+yaUn1J2QnG9tCvv3TCOQ3cvnZ7WLjOlbULWh+4xxnh0wdvslFY7aJpnU9TNMM4xNHVhphlf7abvkGUXzoh1vgptP76ib0PlnX1iqfZXEGxo0MkGLj9sQ6KPCODQwq4R9MUGuGphlz/uOcI9kLAnG1dE4MoaXKGFK/1wxSiuPAYW7LgWAtnUINssYON3ddlX/Of4ArriH9FJXlSzAAAAAElFTkSuQmCC" },
    shadow = { "K48", "iVBORw0KGgoAAAANSUhEUgAAAGAAAABICAMAAAA+uQBRAAAAL3RSTlMABQsQFhshJisxNjxBR0xRV1xiZ21yd32CiI2SmJ2jqK6zuL7Dyc7U2d7k6e/0+p9Oez4AAAGESURBVHja7ZkBj8IgDIUt+/8/GSrQ10J2XvSKJbmEgovO5H3r66ajo0dw0J+/+CX4Yx1aOmB+J0fYRT5p/oGg2yfCxnn4jM1rAE3Dq6/jFaDqtrkI4PaaCENK1L8AAOMO6PpJAD6CHHqNMhPI9CWA8GYg8khjBlTR1NUTbHIBGIA2NQey+iYbCxZVbR2oNJlBKWE6TUKBS8GESWT6VRuMBYugXgorQQFJAB1CyWlR8x4hOQAgBo1YsKhMISmQJtDiMgA5TyKRzkbAr+fQv6QQzgzE/jwIdSeZQxfGKiBjwCMyhwbAVQQrwQAUA7QzqGr3Wd+0E9VVg5pB8yf3KacqAD0DQSwDMgiSwgBcRuge+QDikGZggIQaK8F3LbNm0CaqXLj/udwBvgtBLoMb4MEHcAAHcAAHcAAHcAD/BhB+47Xh1nHDzW/07Xv4AiR6CRW9CAxfxsYvxMNbCfHNkPB2TnxDKrylFt8UjG9rxjdm41vL8c3x+Pb+hgcUGx6xbHhI9OV4AkkpqIV3xkUPAAAAAElFTkSuQmCC" },
    fadeR = { "K48", "iVBORw0KGgoAAAANSUhEUgAAAEAAAAACCAMAAADfJyqLAAAAL3RSTlMABQsQFhshJisxNjxBR0xRV1xiZ21yd32CiI2SmJ2jqK6zuL7Dyc7U2d7k6e/0+p9Oez4AAAAiSURBVHjaY9T7DwT//v9HooCAAYmGYAYIAYZQBMaMlBoAAKdfWAMw9rDjAAAAAElFTkSuQmCC" },
    fadeL = { "K48", "iVBORw0KGgoAAAANSUhEUgAAAEAAAAACCAMAAADfJyqLAAAAL3RSTlMABQsQFhshJisxNjxBR0xRV1xiZ21yd32CiI2SmJ2jqK6zuL7Dyc7U2d7k6e/0+p9Oez4AAAAeSURBVHjaY2QAAkYIBiMohBBwzIhEMzIyIVOUGgAAFaUAX2Kd4/0AAAAASUVORK5CYII=" },
    svw = { "W48", "iVBORw0KGgoAAAANSUhEUgAAADAAAAACCAMAAAApbq8TAAAAL3RSTlMABQsQFhshJisxNjxBR0xRV1xiZ21yd32CiI2SmJ2jqK6zuL7Dyc7U2d7k6e/0+p9Oez4AAAAQSURBVHjaY9T/TxpgJFUDANnEXgN9eICdAAAAAElFTkSuQmCC" },
    svb = { "K48", "iVBORw0KGgoAAAANSUhEUgAAAAIAAAAwCAMAAAAM2luwAAAAL3RSTlMABQsQFhshJisxNjxBR0xRV1xiZ21yd32CiI2SmJ2jqK6zuL7Dyc7U2d7k6e/0+p9Oez4AAAAQSURBVHjaY2JgYGJkHDwIADYDAL8XAYqPAAAAAElFTkSuQmCC" },
    hue = { "H64", "iVBORw0KGgoAAAANSUhEUgAAAEAAAAACCAMAAADfJyqLAAAAAXRSTlP/beQ36wAAAA9JREFUeNpjZGCkEFBqAAAhBACBumZxPgAAAABJRU5ErkJggg==" },
    woods = { "I12", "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" },
    h_moons = { "V12", "iVBORw0KGgoAAAANSUhEUgAAAIgAAACIBAMAAADOlL5hAAAAC3RSTlMAFy5GXXSLornR6P4zYhMAAAQ1SURBVHja7VnPTxNREN5dKFK4VMEocKloINpLvRm8rMT4i0s1UVQuFQwauKCJqbiXqiHG9EKMqKUXjBqNe5FSYHfnn/Pte7PtzDZNancPGncu3bd973vzvpmdb7bVtMQSSyyxxP5x63saA0j6IAaQucMYQCpuDCDgRMcwwJk8FQ2ivwa+fYvmx3oV3OXlW5GP04iD2L0eF14m13a9RzqhQPLkV28gA7DWGqxukm+OdQ+iv82StCeAWi3Tm1vjeTJ4nlS1xBL7e00/M5ttv3vm0fPSw2y3ENdsAG8jVC70e1Ix2u53wFiRsyEk3qsC4GNp3QYnz6cfm69Wn4UdvA9oRXr3LMCGP9NYAYetmJNzXZNhDAYYQAuqYcMrvLzB1MfAyS71TxdiuSUEd8QCqg/n4GtzhgXl1hcpAVD1BfYwwxx5iltvUkfcDBGAQ7apI0IhUL60blrwTn6OAVkmRvRsFapFmu2TNy1QCi2tctTaGvVZdDc0sOPspHNydJKEcxy3ZC6L0WeuirTZSavRDIZT7LbgqS1zzP8c8Dyo0XEfgKn4bmj6Y819oNmNgBoyTbdD3cAC1VZB0abyDzILoAEswQ5Gn+brEbVGb96YwGnKLmLHcRGWwRW54WGaphh1OUVrJd+iYY+R4iJVMpkNC/J4n4VUnbFWaLl2wHgGRaTlydVDSMUwfXB0RBzpEB5dMSs8buDiIDgFmtnFtubN48FSE4YOECTgyqS8mm3NG/AqsUZb/2E8zhxdN9gOYrPECUAGFcgQEstA0u0gvMlvetLA+QUEKVBPim0gTziImpCu40NSRk6KlBOSWiflE18rcmKV/8O7GLsdjM4ajQ5JrVV5EOabHsQqt4PjINRl9nJBHhtHTjNZsmHqreLOFQe52ekQi9SifHBNVpXr+JyaQYXJKm7qjLhyuEOmEZ7Ar1NYRkSMi6pG7LNyEnq7SIdyTUHm8FRHU6AYtl3mr8dlL8fSxD7EYq7K35Sr2Q6WHV67NhmItc94VYtnwPTb/W0Ry5yKOa8FFtdUA90NGJCJOS0YqP0oaeCZQVLw0jYOrB6OsZHKnAu+ZAhJ1T7d9A+iKssC5Nl5HMJKjQpInx/IPtEECL3qtyHIz4OM3K3MKnNLRpt5EVSNwum7oheRNB1fb+r/9/P6lM3yyVfcQND1CnVSZKK0rVDbcl02Mw/YPSFN8Dq4ZAJiyZ5gsa3NmXr78+OlUOcjehx47+92AjymZMZ89c1Sly9hsn9yliavAryM0Axew3bma6SecvSFj/Eho0WzkTvLs0mDnlhi/6P1s1o42RuIxd4vtsn17e5B2I98BlFoA7Jdg8wUmXYTxSn1SNDAH+ze0dKQj4gwul7djgqiq58KnkVSDKHj0najuXKlVIHuf/voaDkvhmdgIo5/EIZj+Achnn9VBupxFIasllhiiSX2T9lvkTqxHKKLLQAAAAAASUVORK5CYII=" },
    h_track = { "V12", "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" },
    h_stag = { "V12", "iVBORw0KGgoAAAANSUhEUgAAAIgAAACIBAMAAADOlL5hAAAAC3RSTlMAFy5GXXSLornR6P4zYhMAAAUGSURBVHja7Zi/j+NEFMfHztqJk8YgAVLS5E5C4nCTAumE3ATudNLhJpQoTYACkJtQAEWaHB1ykxV0bu5OCOnkJpvf8fvnmBkn63mO7SQv24AyxSpe2x+/H99582YYu47ruI7r+H+OGzvzj8cnvvhU+e2M8T19lf9O9lssbKe/G3N8z5rnQ7LsG1AgtS2+6b3Oh4QDfF0DxTZDJeY8vB9+xsIWKBdaNEQhyTDT2MX4Rh954N+pV9W1cmEov02YYIs3yK4lupqp8UEWo9BqgC6r2C7VOR9FHDqqkTAvjIKmxpwFOB3Snxc7JQCKAgtkPgz5trlGfiMHIun3u71dWKSu/EJLopqzQgjrx/xPZed8CF2sUfmiK8n9cTHEEkExtzu9xlgB5ipVatgphhjAjbUSfx1YYogmod6dDHIaV/2zZ6GNM8D9bix33kwyYgyEe65ImZGm+yPg492vXyqcaMpNkJmtwoGw3VsR2BXWqwvJiNO5FPLgebMkNwdzvSbet4QRVirDmz92lDTUI/6mP5WOQS8L0WXYhYENpOX3+n8+f/ZIETCPx0jEopkN636a6yL2GMIcHD2f3w0mMqw59aIuTAl4jh0MaUwxhEcsHIoJkGMI08UMdZYHEAvPD4+HDThklFHrfSpeSS1mILUMJJZOG5BfhiuwbWtRj7lrrGXsjgd2hafFizv5xc+FBfMnzMMQrZuBtA3oGPC2YCWqRDBoLrOQzPCgy2v8aGsXPfApbD6Ij0J69fjloc5SywO4ha63KYcM+GT4ueSJSjDzXx+FBOsvyldo21n1SyE+fAdvjq3zVfBLISP4AQbHIHxylkJC6Betj+hTZRANIFwd71sc2Ja1Q7y4vDkOMUshJod0T2ihwhIl8SUD1qf0YQ6UON2CgxJf5Pa48KYLcfsUCPenOD/9gjqSo+xiU/yygGHRFkdltDyxw9VeFqaxelzyac2GWUGtONUQmYP8yvXk1IgkDQQMc+U6Z2cM/35p0h4/Smvwtn0OpLZbrfUfI95bfJ8wwtKqmDMCaYoeJE3BP7J0wt9n7oASU/xdZ8Ff53ac50wSlRUnxb88f/ET9wi+DeCczKTTcBhs5VqpfyOt+Z2wpXsC8b08P+eMv0gbw6+UGeTDktFGMFFktiJCIiUbYWyTGJUtqpldEsRcogI9JEGsWcnG7dTRmiLZTEkQd/IAEH+MIHc0mQweABI+AERDs9agxaSC5GXSIPgQwixYRI6ug7i8LEiCBdzKkaZxA0FYaf9UCtlHRRf9hk2D6HGSID3s8drWIUDqPDvhxk52W7bYGJAC2+alaCKDOhNVaUCA1LjYKrLxssQuq0GqSqb49CdCcebX0rshSbGiFHx8WX3UcUG0SDHR8OSvkrIjzydUCGnNGC0wpE2B+MvCs8rTB97aWjGpxjpo3lobEqSBvm3R2gJclSxag1JD+ajPSRATKaNOKtS8Ng+KT4Vok8ehtRYsUj1wx8TGT82q36NB+qpQwjYNojZ7Ok31Qm1JMMWGp0rtYw2+/uqvkiNrZ0aEaHzp1OC3SNSVgJgcsXR2xJZnLITXoUL6PChJV9/cUhmsJZa+92WpnJMhtf3Jww2QQyJ2X+2dSTYZwqKdBeGKzuCpWVyyO0hGMzm38egJTs4M3oqO9hJvxEY9Fq3O7UUQvlFfVKKLvJGhhQDmlzHEkTNA70II+xAuNkQI7vzDisPxtMeu4788/gXviczw4GBbyQAAAABJRU5ErkJggg==" },
    h_beam = { "V12", "iVBORw0KGgoAAAANSUhEUgAAAIgAAACIBAMAAADOlL5hAAAAC3RSTlMAFy5GXXSLornR6P4zYhMAAATXSURBVHja7Vg9b9tGGCYlURKlJR3cINEiq7GLhIsTJEULL4rttEW1pDXQFtYioLKEQIuXmna0CCgQxdFiIG0shovTDq3NJf7QB/n+uZK0eOJ9iLxTlw46QIB0FJ+7e9/nee69k6RFW7RFW7RFWzRJkh83D43u9q3/gPDk0AK/jYrzQnxjAmrD+eayFIJw25/zYHwJzqvN0vIn/py+cAHL4hg78G4t9DNpwkAY4zv4He9QAPYEMe7DW7LrAYzFYqswkpEw4VgIpO2s0Z13YCyCkWXmUzbhuQBIyy6ysS/5iXoPbH2/vlGkpzLiCu1nz5oG4qhjmO5Hrz/yn/zoy8jpNzYikeSfcKJPm2FY4Z8n2zMxUj30r76uH+Ewdn+/0WgeBVh/r7ExksE0/qn70Ug8buh6Y2uj5LVbyBte3PzNZqO0vGdn3fpyXNxKW00XiKmkn90pbPM6j/wtQI2xGIDfxAT6kYEN10LCSMIVo9d01kRA7sAFU/wB1xV7Npvk1zd/UizosB73wP7e/5ZnxQx5hO9Mq256mElwweHdhvslxxDr6uSVlPds5aVLhr/Yo3zqa+Nk99mrybI/hMIY6HdLWnnjk20WG5YmpLZ/fej91FD85VUYTji4cqMNZ7azKEg9J/XNrZ2xYZyfI+05fb1xMJGGXY7UsQXx7aweYyuJrw9Dyj048uZhdHc3H5Vcqzl6f2bsx4vLx3nSNCynX3+4KInIyJAdf8wBUiUF9Ea8yklRKmzVhEEeAGkvlVNhkJ5D9mhXohhJGJJd+aEoSIbeu1VHFKRA11ZpEC1lK/QbKRBNT9tmbCrHgiAWYxcyLwU5DxNS7IRoWhVMTzpYfztEuYJgetQgrr3n4bSLFebaKIhDLUxAsci2LhkgUk+M+FZANWwF6yMxHwiSgnFOBRFLUQeIYPNzdj3YhRM4cU0RS0GJTeD8qghEVnaCtSfwt3ICkVXQ+Lfx6k4R4GwWjV+5ICTFX9fl0asmUfL2+I+B66cow87cjl/toDLPxDVX4LcUNOmsXcU1l+W3FKuGdom7uMMpNjdNUAmqDdI2kZ4it/yCRFYvyaSavOmZbjDtC/Kt1gdOkBySrnUsVXG6aby3DpqNgrNHvpXjJX5riIJTltQxsVROszaDtKZdNaccolrgM+sEOg6pnvJ7uCVafJxV0GC+EAv4/Nt8NxcqctK8R7r8HlEucJl1AdFE9jFx4Wp81x9VPJQqHoQ88+xHaxg30sw1sdiPc5QmmSFRzF0JZdiLSmk5TbJtIJRhSfrcP1r+gD/m2TYyob2yPTmB/RL2CZuLJlMHWTp4fwNTC60WuGiCsUm+DyZ2+AQec6uMZ1RegTx5dNwbkBaFG2Sb4x5TJq808sTI63DKkeEOGaMyMbN4tuXIJWtER5qDKBXCRO+1wGOc0S2j9cabgYmkkmrqeuiirzO9SotLT2oaVw29f27095+GgtSJDcne9AbDODe6uy0ypRnmlRTmSBQfNRIkEXeZJluUvCgQyRzFbcPXNEgn2j8ZITmNBynESLBKF970crIxhm/Sg9CHWyU6x0mGbRWoycnROWa5sEYTNPrwpDLG0OgVRh+e8gzD0eiEZiNzzBhVKowZW1NUjguMjSnPIPlXUWaQZhAgJ3pDwNxWi9KiLdr/pv0LEZkzHpNgMFYAAAAASUVORK5CYII=" },
    h_lake = { "V12", "iVBORw0KGgoAAAANSUhEUgAAAIgAAACIBAMAAADOlL5hAAAAC3RSTlMAFy5GXXSLornR6P4zYhMAAATkSURBVHja7VjPc9NGFLZk4cTJJZNMpoAvqvGkM+TiTKGdkguYTGjrS1sgEHwxbXA60YVQhoTmkrYDDONLhpYfQZeUFmhGl8R24kjvn2Ml7a5W0traSD4VvUOkWKtP771973vvbSaTSiqppJJKKh+BSGMDABnaHATI3iBAWoMA6QwAJHeYGGJi7ooptj2l60sV7kr5V7Dl5dVIiKyz0nykhh/lAcuR2h9DbgLsvkYLrR/DgXa+sfzQQbnbH+QCHF1CUFcMgFXecwUq5+YqEcaA6aqq6GBd5Cw4ARcjPTJNNVUM4O1mLhpEMrr0/iRAPRbIMDD5pUGHZ853USA1yw0QxdZhCCye06I0kaDt3ozsObZxXpCgHAGSJ16Qy649HPJoRoV9zfT9Owtb4TXjERgy/B3Y7xgMdCpgb5WnSZRsBKKrCccn1KzvHenMDRAI8aCctojjx+d/fu0QAnHWPWEQDQfJZzrhjTYh1q5wWcK5h2KMCInwginM49iaIWTGkwaSO5e8gBEFmT4k0RHktCkdHqmCLtl3r7oZSlwk+4Iu2cT81w6CICdZdSEQQhT5cJhKVcFig15WsUvCEVYQLXvTmIE0DhPl26KhhgOqyQmsbF0QRMeEaiQo+wq0MKfsxwcZhh2cyjvxQUjVUmJwiEdIeGdz0XWlT7wCSb9ybJAcHBHfxG9UR+AAx5UZ3yWzZGdHuvFBNJJ2owm6Q50U0NEEAUurQ6GVBATzXyF+1MskTDKFvSSxhu9G95KYk2Ham6Qg+QRMQMvucILdocUm1xkAiOKP2NLCkioOQlJGZhNQXuFPCr1AqAIsFWhuc7AqCnJA78pMDwfWy6fojyBPAd2UjbrX6EMXvT7pnxRK12Z6gtDw0Da9AuCOLeykINle+qNX7tBCUaMhW4PfCIkf+L202gOEfr/aotaQXmCIEsUF19P8JkHxprpqm3J3y6OsN3gZwPs11K5s8UGo1VWi+mnvt2lcC2bBbsWyOncmY0ehKlmgmcw3HHtkw/USMq/cf7KbJbFrtNgGfcvpgw6Jy3ciQMyQm2x7Os7AUCfLD7jmlIMdU94aCxZI/YhGpDXGc6zqfRRfO74pFaWU7G1Xnlf2s17ajWIQ7a6/uJWROkxGcDZZtkJd5C77vHgWOS3PJPhZHhW/Z8x3QOSWry2395itsAqPRT/FGi2sLWNNxhhYW96pBXZC7M13XzvLA0wm49GlO9WHVqSi6qX57lP0yu1A14GlG/q6TNSdQm+9sCcbSQPzB3RZ9J952En3S0aeR34JZswXRpmZQxBM5cwKmO5vt6DLhFIN4HdyoPSPz4JF94FDOBCc1qQN+Jf1Kg5x6ZaPjZQm3KNs9N/aQ4zxJuOdv5BvSE1ytOOoaNFAndSt2769nbhpYxx6Nnxiu8GRb9mTGKSi9T3GMMgd4+b5tSU2pb4CeG4r8A3AMzY7kHfvo3XSl4ZIMVpE1ebJchPgr/Ak92odYf0pUoim3BALVodJHHlvBZun+fXtB+E6lbULDzxPej48sXBnJpPK8drZ843LSf0u29loHqNJ40+kjliPly4XYyO5J8uBUxznjKl0vXGtUhS0dPzcXGN9G0HsPlbpIdU6PWMCa/unONqtQECexdgvWwvr1YPGsh448ToWSunzIm4bHZwXauI4Kqa5lEoq/z/5AAOpH9qYkTiaAAAAAElFTkSuQmCC" },
    h_shroom = { "V12", "iVBORw0KGgoAAAANSUhEUgAAAIgAAACIBAMAAADOlL5hAAAAC3RSTlMAFy5GXXSLornR6P4zYhMAAAUvSURBVHja7VjNTxtHFF+vbbDNxaIhreoLMa5Q2AsiaZXWl4YASrsXGiKq1hdUiknrC41af8QX1KgQyxf6odBlL7RqQmAvBIPt3ffPdWZ2vTuzWXvGjir1sO8A3q/fvvfm937vzUpSaKGFFlpooYUWWmihhfafmZxbLhaXFtNvA/EdOHb4xagY13Xw7Pn0SBizBtBmfjo8ROQr9KBWIVYlKNawIUU+QqHszTtHcQRRGxaFQJzcdY6mjrrfA/w9i1CGiCjeBOg+6B2NA/wsfQamdN0AUzi7Y+jmTZcZER0eo39NWJXeBWgLYsQMZjkT8Lv970CSbgL8JgZSghf0oWISp2Q4J9dgXgTjPeikpWjt8BPrB3JcuLLPExDZEAoIpWAVZcDanHNeqtpPyTgckuUdPkgCWvhW5MXn8BqfyABZ1yTGxo6JuFIClFSli30yyO1jYCKOTel2anBAXLKMYUecPKiWAwunGsCvzh1zcMEDUUgiCh37t/3uJi6cl8iRSOOXNHKlwwPRiQ95HBMKv1cElf1NxOPGoY79UYBD2xjs2ln8R5Ki0PUtG8wYXRzxBmdtLJK+KNKgpTpJj2tJgKdoqdB143gwSMaJt0AEhGFEBi7xHxRKgZPZvPPyKBa1ji/lL7IfGNgTpTUYRO29JK5Dl62S94lzGDh1KQgiSVlfm4gTEMyWJIezamsQlxFbSPY5nijd/m1KfqT9SK4mWjwdaHObXeRrHu9vwslAlEhu24Bj3nvuQKefdskfbh/hJrbJ14KPwfpp4QZzama5uF2p2T2VkvDBKLZZWvnbe9ncSpXqyK8eiLaMO9DHxCGQXXvie9o6w37dHbIVv7Ne6wVh7a2houOVf19ylcrF4tai03V2RgORCjuUWI0Kkj+m9HtUEEo3EiODpLyST42aWClhUrK26rs4mb0hNqeAy3CVbXvyl5gAr0Smr5j3+hLTa6Z6HHosQBQvmzqkWaE8QQzM1UUyZU8T5JdFnW6CaReRXBeY4Yxz1yeTHj7MeTfgFhdE74FE6R6kUkHM8acvFyROTzZ6m05bSxhkjAKRGYlVrfQoIHFmSZLcenBXhwYZhz8YLh2LgsQYEHjpLWyUmxTX1SgFEsWS/439O/fIgEseYzfcX23fXur5YnaGFJA4iMQMr9eatIjv8EDc0jWYaSJy34Xo8io56oE0fSNJzHbmcE1AClxOl/xzTbO9sqUeCOmJu5QFPwigeVc5EFI2T/jb/kjRCfVcAGTcExGl7cdHJwqvg5+bY8ZfM0j4nZJB9Cj1mZjU6YDJGAuRb1Mwgdle78N4lRZ19corXdO/GUGh6H3IWqDLvHlB8Y6VDRUXr9EPZJfiJV3l+oZvpt1F1wOG4hTKh3osBTfx/F/MvbhZRINAlA1mLHc2YcGZraOKiAcVMGaxQp2vW8HFaIPMI3UKACmhhGdo8blisnXBgkwjrgTwpISWfaJL8ekiYE9G9eYJCGAsLrKkF0KBlZuIQZcb3mMqQRqd7+AW6T3k23TmOwxPMEhAFWdMLOXeApv+mlulVw4DBSgjrjdvrsn4cx8xqBylLAwUMFiMmbi9eanzR5y3ssRu3cqm8SSWefOjweRKzcLfwirVhnZ2qpUNeHp7aX1rKZu9vb6NLjToD3egmQto+XxtOPYEhrYzODrT9ryBX6a+7f25tZCWJu/3f9jae7i0XO094XFCbhiWpmnPKsV7070SfsNONWzltbSzj1uvNp7tlwfuXmbxNsPcX8vhjFSKD7Nv8zU1tNBC+7/bvw0PpeSm/cT5AAAAAElFTkSuQmCC" },
    h_stars = { "V12", "iVBORw0KGgoAAAANSUhEUgAAAIgAAACIBAMAAADOlL5hAAAAC3RSTlMAFy5GXXSLornR6P4zYhMAAANpSURBVHja7VjNaxNBHN2PfNj2EqF+YC8RbKnmsiIIpZfQg9D2kh5EsJeqKEgugYJFc0n14GEvoSBU99IqFktO27RNdt8/5+ymts1mZjK/zJ5k33XJy/y+3vvNGEaGDBkyZMggQy4Nks1qCiSdmj6HiRRI8hCEc59wEBcN7gc7VCe5AZwLTlhS5ZhvAihzP60oHwQRvpX10voyZgnGsdyUfbSaSiSF0BF/tD0ES9h5O+4gM2iN/v+/AngIqwWMD3qa0wbrg8PlGMeGoUJi7Y+W29u6iKXPmjUXTFQRCxGJ5aIX5cI6n3BaGInZHHAYxuuJSIpsbu1LjgnhYu+ZN77BJJh993HQX46OGGKArk4s9guPUYTfP+vN3BQj2dLVw2Wgry3MHQTaJlEU6SEF68CZvlfhuKvLkQee+7ok9xAYZV2SOrSDiQrc0iYpiKyKgrkUmsRo4pA4aVWOvFKjmWlwJpjarXNtjiQ1iCSVg9HVKihRSfzRCSam1cghLI8UuEqeEuwmU0KVtKcu09JXCRk44fvqj6pYjhmOr0uyLZibaQjEodCJSf7UhgbHEewwvtD7I/wa+sdQNJUt8YIa7gw7TEWU1ycSv/SNxSHfrp/S1ecT69glnF/1qEcV1yLCO1Gkq/h9wbJgoU3teZyY8a9XcTRgcRfIFty8/MVSvN+xaq1RtcTEVTkXEW5HhuNS98QCrlXidgdHZVbyU/L0XU8iW3v7ayDrwObw0NvxEARviLYdJO0mxk+abXeTNh4h3KWlJDFS1jzj2KN2yUhLeFTvs9HjpLpFLfAhZ806oEZT41g5rddyvEV1KgiI0XBU3XpAmz+XO/MmyYfz4B/c9Wl6xJ+n5FphfhEZX9RWfAWrJA9o90T5qBUE0TCjS3rXY9H4tkXRMO1W7FkTviga1j6Ke7CFvvBKZKpeltZkyuPCUWt4Bkd81VFyr2grCSXjoDKD5np0kq81obUGSr0a40S8sigsfndjjp4jzqxKUm55zFxKkiuxUqfYUjmeVuyUzpn8Fqm0lje78vVJ6d102ZcruNIMTrXljw3ad+Ios/oXWrYd6L8TjOkAVXg9fY5ZD9jf0Lvjvx+8juk+ezC5+bCiF435UKZZhPeGFBoF5Ns1b8i30+iTagokrpMCSb2cAsmjkpEhQ4b/Fn8B2htcj0fsZmEAAAAASUVORK5CYII=" },
    h_rose = { "V12", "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" },
    i_home = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABfklEQVR42s3UPU8CQRAG4BM5voRALNWC+AOMja2xtDCRRNESG2tstLCRxmTVxs5SayrsTVCiCYUJ1v4JlAgiHvc6cwvc7BkSKuMmt+ztc7MzNwQs6z+NRH2cVFGj+bh8lQmGAG6OZ7wE5Jr2vqw0ze8mxIEmUGN5M6WIzjztFuAETovAXaMaaHRxb8gmFxZn6eBGQqjpZAZVPJmyhAf+sEl6KBkh33qxyucdGCGVwSMNkpwP4WGI1wnc+lIQSU8AZ9S4GHVFxENXozv2KXIu+EF0dE/IFGUa1FN14cg34A55qyQe4RpyDix7hfVmAUNKG8jyam4vFBRryz9ZyLTo23gJe7Ku1NF+QGz0PaZR4sWlEIdbBP2KYdHECEsU/ec7FltIjLtjo0XXxBLnPo0kKiShpa0lZkiHS2pTKRW+q4wkSZvUiA8Senzmt7R0iqSQ1FC8FGmRJ41uPr+DrrpAXZ0WDTHHJJIKiPjmGga8Gj+flV11VlbqcHsx+8f/Qj/acz0IW4cDbwAAAABJRU5ErkJggg==" },
    i_sliders = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAAB1ElEQVR42r2Uv07CUBTG2wL+hchq4tBRExOYjJP4BvAGdXDH2YnVRIUnEN4AEh8ANxOXEhNnmAxbiwjWSvm859zbcoW40qGnze/ec7/zndMaxhov6yXP8dReJjuo8QL0+PVosWAPHQoZfPBru5OQEgYUNhVxBwmpwqewhRG/en5C6nJxTNRWTrxExglx+dl8QMDqMdEIPZ8BeF0hYo/lRcCcNuFLI+KcLGon+2gRCf4qKM1IMEnBd0KaVE81IBfoCC/U6hGG1QMykBK5sxiYdfKt+kNnTXViNoFhXph3YThcmAtFDsCF5BDeAE8sKNEsrrmdooCiRjLATMCOcByy+jZs1dC5bXXFAakuwqKUKpufI6UFupldboxYoZEyqDomZht4Z7IrshldWaIfS63J7mN4C54RJm0in1yox3JJTt+n0cLzPaQLDgE23utRiihveVJ3xosTkwPb1Lc6KrzpsI9HORqthFzFMyrHGw3KFlLDFCnEpMYKKkLUuSIRh5TogygX4R0i5bYzU95WOEHs7DJJk9RGTEJF2Opj4C35FgJFbDnei9mpyqHcWCXORO3Jy1ZqZKyIsUzKI51kNVKQH2YqWiHpooyXhlQw/e/HcV1Z52/qFzLqOCSd+GYpAAAAAElFTkSuQmCC" },
    i_gear = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAACHUlEQVR42r1UPWsUURS9s+4GTRZme4MM2wSJaBrBzq1tso3pxDTW0V+QwcYg4qwgCoLsYqnIprLdGMQqMJDKRjbqCqkclTXuJpM5nvtmMvOia6m3GLjvvPtxzr1vRP6RXVpbu9OcBJwAbX8SMq0IvL8ijd+PHZEqDreAppSOh618JjIURYLYhiqA7+K7hPDngY8Wch446GGHyLsISIpiTn8/ZPUN6ZousJcjM1ifNVdXeBz3gOW8fixOGN8Smeqz4AxYMbPFxJPKgmklfMPc7DKzk3httcOYD7nTjvU79/yxUmnbSlThi8yrop5y+2kz7ciUaXjA1Fi3UzflesplgTc6R4O5uxUlUkoBbDjA6EYq3Rn6Yx3CM7kG/BAy5VdN03TE1bpOhAMJ6I8y5BVZLlI2kVUkctrkMNqgaXBf1QBE6tJNYwLczJELjFGy4wxJb7cMYiYQHMUAm+IagQP24jx50S+Qw9o04pqUdRGqVm+0ZTLdXeqC0l6mu53NACpVqg63ozuu1zN5Shd7+CYV7gYSMouGhaClSKd4lsADemHi2UulApSvNlJvYIWwr9TmbmuDjWLw23Llod65p6er+ehcsmCDuzVNiz0nNLnVTgGf2mZHlTSeWhvSS8c5lPDP7aWFPODglJVfEGLQwMWIK/D13PHHOovYqyLh9R0uYst+jC9bRmLtovxo8gvuTHjb6Y5O/FXcx5f3b+W/2y+Ag5O3KwlLOwAAAABJRU5ErkJggg==" },
    i_eye = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAAB2UlEQVR42uVTu0pDQRDdm6vBN2msjHJ7FW0EGzGNjRYRsVAIKGKvrWIhKpJK/YPYCEaQCH6AD7BQhGChlj4K0Sr4iK8k9zgzu/fGBwGxdZqd2TM7c+bsrlK/sbKkUwIZwVUJJIWXPyDZkshTSeRBO0Mex4Yzj9uurOVeBu1wjtUx445J3OT36+bczjTIcvMUJ/wzVXhVMRg7D9nArEGsDGbg220YOZ/UhGzlFwd7pi7Yu/aRal2GXXuJ3IiPNFJ045VeBvo9wCJa7yEvstNF+cLQbIaPD9tpqQC2DLIDEayL53GEkCEX1D2D8GjZGTNQG2hS1ojNDYkoz0ZirMq4uYE+cfk4Vy2jGWmpBCZ9yRKieivwSEudtG3SjGul3IUkq6hIXyPnqY6rVAAoaO3uJVkQSo8oC4wrtSwd2jRSIRw1NTqTFZ7vSko/aTmzEhQcJsh+QI9aTuUc7oC7OLG5lGTdLQHsiY5io7STxonS5PEmIdubXKSrHxxVxYq+C3FI+0dzC1EwI4uq4pTCFrjedRMH7BM0vbHA82c+vRB+O3PGD6T09ZlvSJ3cNXkJ9aniO2Rr5uaFZDy+Sev2lw8SK77Rg29/pzej9/NzP76VPbRxfLQ+HlL/zz4AB+9Ym36y5oEAAAAASUVORK5CYII=" },
    i_crosshair = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABq0lEQVR42qWUPU8CQRCG9w4ExI/QmGhihNhYWGBjLY2t0Fga7Cz9BeZsjI0JdjYmWJhYQmsFRhMa4xlLLc6YaGKFAhFQuNedPTx3ga2Y4m5un/2YfWfmGBvRDnVgDCsaEsK2hkRwrCVlDVnGa2rY+EwJ3CqxATBbhbB2Pwr1APCmAqMA384UMk9Dtx75UYgNvKdM1JfsvkVRoMVPRo0FOWpKJIsuSeZ8MhbmixL/xMEVvfLP/LEBFCUpXTFtjiQIVFH3ySS+pK130fb9JO4lMgHX9y3sSyQghVBQk2kj47uucu3c3xbmqtPdTAjxaMRYLPRIxFP5gYKvcTno8/GEZqY9HRtUOzWKUxjlfYGczgXFcMprJ3zHP7uXIu3rO7asFAvSUj+YjFKQZUnqokTGpXvHpfWMTUt7R/EtJ6ujKEUHGQeeIg1pWgkv4gDaJqwcmoTL7zMleiHtJpRAKXdxCsqsNhV5LeCGryySp7YKVUzFQtncU8Ik2/LK04GSXlHY+V5VXw90iXEkwLmmtVqp4d2Yw4emTy0tyWp7e62v3ZiUJt0/JPQUG/GX9gstDQKxEMscXAAAAABJRU5ErkJggg==" },
    i_bolt = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABXUlEQVR42qWUPU7DQBCF1wYLAuanoOTHFwDnBklBH6TItKRBlKGkCxVQIkRv6jQcAQ6AZHECBD2KFIXf2HmMNwTviucqU1n+5Nl5895aqWnL666WkAMcl5A73HAwB5yWNUOLghkAdUp2hAQMOE9C6CfrAlJKEiFDBhaAGN+MxEhX8MlVDkJ8ENIQ/SHeqMqhCjH4T7aBvpA+Hbmlavi6OD+M9qsGqCAfWDaqyzytDTzqKXS921uWFn7+OrXs24TW6JycNQPVTi2XcT95dvFi6R/9hcY3fZWTC4kdY6tOD7gqhnm29i/tHrrX42Z7BVn+laHjEZsW+RMiYfOs1c32ChLaWVzbjaLoKMlPSDLi3a2QCnNIjKiqDi4pCTxjF0ZJdGssCDlxe/T+uBhtIGPNPGQJnSy3ouTKzZcFXi1Cp4TU0jglpLbAxSgJKN2MvvJpyf+jYQbAnvq1PvUf7Qchi+OdT9hAyQAAAABJRU5ErkJggg==" },
    i_globe = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAACDklEQVR42r1UTU8TURS9tFSwRDIxGlZGUli5sO5YSliwtCSEhF35AwY2LtxYJTE2cYFhC5HEmCANCcSlC1u+Fprq8AMgTfzYSQZRwSmdOd775jKdTnGpdzGTd89799xz5r4h+leRmBg5N9+5CKAx2w701WBiJw6kFAC2YxQ2wnjWgtxhiruS5qNefwS4ALj903gLbK0BXyLINFyrw2lcBY6TXHe4SQ9/jLrwiZbgW93A5xC5jddEvZiha8BDyjGsQEcNe9V9eXwAvo50AuuKdKMlPAe/FLmJeHiKLLkLtWj+ABgLEGeXaCDvF4vFJ5PAI6I5JUpxU9zfb9OMMSeL7wa5CLFj7qdZlFERAUELlxomdWgWBfA7DVOArtcNWcUscjgSGfXAAd6QGcXOeMYSih+CmDKUPw2b9vdseNXqRxWUR3v4Svo3JHam8epx7owHVUcyb1aK98bz0ltWe8uK0hR2tetD2esGejBFlJS9YoV4UMBx4IH4l8CJWdjiW1m3pc3bMRKS4AIJaOmU8A3aKJVWWSPHvkyDOv+0FtOjw7jWJtTVr51rQ44U6QFeZK4ALyceAO9LPKQzZxfBHLfZ/wIPYcLBaTij7OkmC/cuO6yKbdwIkTSXnueaq0DlBjtoNe9CmaF3hvs+okdkfCJRt6J3LvqNplrvaVPtfPwv8Vxn/ZwfwhB39m35Fv3v+ANpIvxZLXXUvwAAAABJRU5ErkJggg==" },
    i_user = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABaklEQVR42r2Uv0vDQBTHk6hFrNgMrooEBwdrV7cGVwdFlzrV/hddRMVd3RzjXyD6D1gRFAQhOjmJVhDcClq0NU2+XnJ3MXmXrH1D3uU+9+Pde987TRu+TTc3ssEqgNssMIHQrlWguxEZmAqZBD5Wll9wpZAj9NnwcfxQYADboXcCdf/fyM9gnZAptCNfwDEhFZzyEPFASF2sYuAzhxThK8SOfAkgpMqDZoSGXcK5GDFQzsN3dpQkjMITqaCxaS1csG8Zykm1JfgNbaGjBM3W6QDPrEBvaukWo8r5cxlFPWQg2M+UyNb9XSNHVoZlZfbXLkOFHCj9I2fgdkNz0IK0tOR0JwYI7HQG4J9sWvO1UI/ddAKe+BH1HYbs5JT3hCTxmJjimYl6oB//FEVBua0BcfLqXjKaArAn226bFPFVtMaEbv71+iXVEVC1fEu190gKITsqVC6uDLtKb+CunFOml2m2m/tmmEN8n/4A5RPC2SbrVPAAAAAASUVORK5CYII=" },
    i_drop = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABfklEQVR42rVUMVLCQBTdEHBQguQCjmlsJY01VLbqeAByAQdnPEAo7WLtWHiDUNky2llxA6NewBlFQEjy3A3J5icsJdtsdt/sf++//38Y29baic83IG38bEBGiEwlsAvgUYn0ODJTAVXgDegqkAPER8CHAhnjk7kIlfw2a6g0uJgwpgXrGji/w7cOUPbhGH+JQeBsZf5hsvtlDXuIMu24K+WfBtGBXwpUcmKvaGsDi+yzCQwKwaQrNeC7oMwhVVrkQI1KPQMsQjOlnIToEO80ADn1qMPal/BW5uAQOT7m5NsmSJ+IGwk1MvMOUSqQuixZCyDRLGZEKsTjfu5LrhZionrAjLR0AglJpkNWl73RJtoMbi8v0XVm3IwYMhdky27KOiGGxCZvBSyTU0Bd9IS9Vyu11UJRm8m0nd6sSEEaQUdo5u8LDdzHSzbGkIml53SuNZ88T20IL0TjucBzsX31MfB6ex+AlC2Lxy/FWtrrE/zA7+MnSzXdlZNLc1t/rn9+ZdtGtrwlhgAAAABJRU5ErkJggg==" },
    i_key = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABbklEQVR42s1UsU7CUBS9LQgYQToSYwyLK5D4ATK5iiEuOpTRwUQHFzc/gT+Q1QniD6BuTmhi4ohxMi4NRkCh9HhfkaR9vZ31LE16envePee0RP8TW3HEGmoykXRwITM2UBSJNDCSRy6BpkgsA9PYkds4FdcSmZO4kWTsyDYwE5cx+gBeJeIYuOt7wlBWqZTwEGXK6mCmMwne26xbcy9bRKVACEtdtqRGCZb/JjJ7lQVh9vgW3EpJXULR7MLHyPH2gWGAMB384prNCcpvAM9F49DXSGEc8n1i+V4yQwengZcBHf+AkfjT8CzjaI+ojYZuyZhX9KrsgJZ/Hh+cCj75kUfdrJcV3AO1HL505mYVRRudvF4ansmiYaNZhqvrDDLKgIod2p+Rw9joqca2/VUDyGBGBcetmmE35x60yLRoHRhoGXcxZVsS/WjTOf33+g5LRUqTWsQzlLrsoyF9mApPQjcLinoTm548vzr7o3/PD0eG66kgHPT0AAAAAElFTkSuQmCC" },
    i_folder = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABOElEQVR42mNgGIZAyDWja9WZRRjirPf/g8EfAXQZvv9QsAFdhh8m8xND5q+SaWhGx/7//xPQZOR/gynu//+/h1Z0dJSGBivBZH6BKcb7/xHgEFhI/wdEhR2SzC8UGVYkmT9gEf9vUGPng8TenjkLl4n/CpVhDg2C2M3x/x9E5gu6P9j+/wfT9Z+BIaekpIQIHKCNYE7/X7jFb86cOXN69+41//8rgGTO/8cCAkAy67HJNIBlvgEDpSw0NKyiaw08HMBBeP4TkrOUwjpWrd4N1YMiAwZMMJnPWGQWgOj7X3DJ/P9Khsw3LDIbwNQPKsksAAc5hgwjThkGiAwbThmO/3862kNDjBQxTOOAx8mZXSs7gGDVmf/oMshgATwB/gWmgLvocRrhpARL4kKm4Z2rzwAj9pfAEC0+AISuPxLgjeroAAAAAElFTkSuQmCC" },
    i_bell = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABUklEQVR42r3UMUvDQBQH8CRWkapY+gGsmyCiHezioh/BpQgirYuuSic3Mx4uzUfoIughCi4OCimIm5CPoB9ASJHWakn7N5q0fa+5A0XwDeFxv1zu5d0lhvHHKGQ0MI66Ribx+h+ycIlORQU7+IqHJCwhivtRSIWD3Uc/vNojcgCcZgxzG/jgMAFcfyeLgMNkHe04K+GdyRM24szykWfv2Brky6yvc6SiMbwROe6SnbkKiLhtVg25jbVyBpuD3MIzkTRbtM7EIU3TiYUGk5pGptkcXptNpElklnabNSTHhHZ+hUmHSJlJwKRGpEekygR6mSf7QypNM6mSM+dGFWQLW0JI6Q3P3BTQKooLD8Nw+lMS0Yi7loxoj02F7EZPW7uV8kyIveL+kTiRUp6Lym/+FVnVoHkTHhXvUCEWXu78xBfX7woC5Z8n5aJnq5c3V/M/KvMTHaryuxlL6OoAAAAASUVORK5CYII=" },
    i_check = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAAA2UlEQVR42mNgGAGAsQOXjMx/Bxxazv8XwKXlKw7Dzv9vwC7B8f8PDi3x/w/isP/+PwXsMpz/v+A0LAGXYT8ZcBm2AYeMPy77Ge5/xWnYBFwu+4tDgun9JxQugsnzvwBZZv0hBPMXqnP+B0BZ7P8vooUHzNv+/w3QXPp/IZjB8v8bRiT+AXtc7/8CjIj//wjs5L8CGOH7HxRaMv8/YXhQ7///J9hTBtP7//8dOLGmDN3//x/Xgy3DkiyBIAF7uvz//zf2UN7/H6thQMD9H1eaQQ9mZJcrDO/iAgCJCl6ECC3K4AAAAABJRU5ErkJggg==" },
    i_info = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABpElEQVR42r2Uu0oDQRSGN5eNmzGKlYgibqFgIcFHiLVFgo2NYMTGTt9AG0vx8gKxlCDmDYzYaeOlsLBSKxVhVbzEJO7vbOac2UsCVnqKnZnzzeWfM+esYfyRxZfKe4udwLgDafeTbWAayhpRNAi2r74QSDqa4DJElj3XdXnfm+AG97Ok42HK07che28BsgpcUXdOIn9REqjpwSZwoQdZuLZ/YQd1Pajg1mtiKgITQI5AgpYI2LTonIggNRmaO48PIiPYUkJOeGZTa7bDQde6q/VIECtYa7UxvEdIHkck7TlCevHSalM0w7c0ibWwSyc/EUlRsASdJx22juNKiFgoaNI6oJuJYGL+SgQrECiqTheUS7BqTdKkwMINO4p8UxU4E68RbXl8U2g/+T5EquxxmiypwNeh/Uv0lgkiPeADOegGzSihQQHM8LZntjpOJ5zJaTRGW/ivX8GdEUxYP7GH4eYCOR4YyNyrcT0NAceB583qWuiXWR0sunhV1k9OlbFbCOVEyiu20/Kh/G5H0mWACtXdaat688ADjwudfhWjs+szxv/bD0OQARIu/kg/AAAAAElFTkSuQmCC" },
    i_warn = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABlElEQVR42sVTvU7CUBi9EBWwYPoCImncISbOmvgAqMldXHB0K6NxERepE7wBuqmLzC71AWrAJ2B2Iv5AFKXH+1eo7e1o/Iam7bk93/nOd0rIX1V6Pwkpo5KAtPCQiIwT2gzhl7RIDsClFqkyZKRFegyZ6oAM8Aw0NEgROBviVavZN218aTQDn6QA7MaQZTCmReBJp5kN47IPNZpLAo+6ugRMyAYxEHN1lbXJopKO29AC2itokw6mZlSzb5bR5fM2oprHpMZ6ZBCxYYt3ttEnZBCxweWaxbarv21gs3+oHDDefggpiDEEkhryQ7M6FQloiWXbwgxV7BxPTQ11djXCacjJhyq25WhvoXD6fPA1mJJ6rvtOmmXIN8Zc94JiTu0FTgV+5yXZrOyZ3zW8y5uTQ0X3rTQPlMyMSjwLuGyUDVaSZ2tVdF2leRSsQvliKHo3mDnlXgV7nMhsxP+ajrCuCN/zbm+cc0otywzy0hZmhGvq3V836QFepOua4lqy3mMCIsSs02PHcZqU7liWtUmPLurk/+sH/CUdGXCAMB8AAAAASUVORK5CYII=" },
    i_x = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABEUlEQVR42uVSTQ7BQBQev4kgsWfRA4j0CC4gtbDGDXoFB5BwAz8n4ARCYu0Ikoq1DaKl/UzLdN604wRm0bzpl+/nvTeM/cHpybKtAB0Yosz7XQIUATO+HFyCTODJSwu7uC4BW4nkgFhvhsAgChZcSXFonAKwFhSoSW345pdyVZvjUc9aSpgVQx0l+vdgbENCMpkWqzpwT4+xDDwPkWTqcCUtJSLpKSxzAW7afTU4xdMB2WOoNtIgffxIwMeDPdKzCUfKTazECgRlGn6DWgIZfCxsZdXfzUWj5KSninCDk7CbJ9r3DeH3oEgF8bOy1Q1N8KrJkI7y3BbE8iWRKtXOXcgqBgGVbmIl66XSwrjN/uq8AZqYprXxYIbhAAAAAElFTkSuQmCC" },
    i_search = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABiUlEQVR42r2UPU8CQRCGx/PAD1SutLC4xsTCyJUWJvILlMZW+AEmaqzs7Cz1H0BtjGdtjKiNxgYbGxuUaGKHUSCC3r3ufe8cR8sUdzP73O7M7Lt7REO25UvrYS8JbMGxO60PLMKzpzhIIbBKjGyLseeTK/H81eJTrF3xXmgC14wsAQeuMwv0GKnizffWgIIEVNgGqfu6cJUmXiUyhRYpVa+sIn4ksopjkcrKO/4kbKm6skVU9wApLFG9Q2nc+IEpNauIpBlLC5t+kfqs0Ew7iHL4CskYSpR9DKKsKDSwceik6hFpMyI3N4hM4zv00zAkksOntG0liRzhPApkIUea2IkiM+ogtm9FSa0iuqzQQpQTDaZcuNw615RMOx+0xoQjyqDnph2twRcwLLWGD9FtynTOYpdNmgPsi1NnXMy6ZajsH973CfENW0+tuaCribMnCeQKeybAve5UA+T5qZ/fMIKFW8mXT2RisvAr00gm4s78aclopf/qRVvSoYFF6APQJtdCXu9weL+of7cd3kIfLLtKAAAAAElFTkSuQmCC" },
    i_play = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABIUlEQVR42tXTPU4CQRQH8LcgWbSyJTRTEwoOQOEBNOECJl6ASDgAuhcAbrBwAoIXMOoBppDWgoZ2GxMN7O7fGXY3O7O86eVVb/JL5uO9N0T/JBpjB3gyFbz4wK9T8MkfowRzp8TCsRvww0gT+FK0ZmUxAZIbVryQu7oWqr0Cb6zQhUQyYIX86GS/XKgFfNhymQt1gKUlV4XQLRDwQkOkI1uei/wJacCLNzUWWh7KBof4NqV8YkNia0qvyFWR4p4potzLOEZLkd4DG7s6edYH9teWJFmiCpcO7IrG2bWiasv9THTvdtWpOsojcBCcdNX4jCqdq2nRQ/dOjNTlySE6lISVl+QR4Y4dRCKp5zrgPsNKwQs5ZMN/upnrN1L7IOiM4g9wJsDIxL8qUQAAAABJRU5ErkJggg==" },
    i_trash = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABfklEQVR42sVUvUoDQRCe20vAIkqild3611jIir36DFoKkjewsxPvPbTwCWIqO+0VYqwEkUuusTWLIIbg3Tj3k3V3Vktxj2Pn9vu+2Zlh5gD+ewXGEnJhZXMpeDzllPoIizXxxHMlgJ/Gh++WH8y+PXWhl5036pzSwIt8G05sTe14L8BQ3d70Y329uP6qDX0H2bqLKmSDI/g+jWD14KQj9nsVcStLXraNvzHA8jQP1FY+krZBhYRVJsIrRujWwCIIwF80ga9puXJhiCJuAhxFdKIdhoSwpQDabbISdk8Iu0SYJ8vWaFBkSYCmIMtGksKS1bfrTZE3RYHkGmARlJnk74Nzj6QnoOytLjMRgFEnXsZTvh1bCrXyMMmA91tYMjVHsqJaWGk006Q5olOGZBCoFEak6XveQE6AmvQs4iOCGMFaaV8i0yh4dtklgmAVgSMtsGprdQrC+LBw28eOcoZsaPe7Ux3tT/0PSOog3W8Ar5wIZj7o8kF8H+vB3/yRvgAm/aXrWfmjvgAAAABJRU5ErkJggg==" },
    i_star = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABgElEQVR42s1UMU4CQRT9rEIIonAAE9HKqAWxtZAT6BZaqhTW6glMPIHcgNgZQrKcQNRYoQkWhspkLUyszAZMIMDCc2Z2lt2d7PRM9WbeZv77/71ZonlaKTevYXK40jDLeNQwa/jTMGcYahgLUw3jAGYskURTIyGDPY2EFTeJUby0AasUOwWrS9X4KTgN2sdT5Ghj3ZNWpiyA1/vzgj9itv1s1eqsBod8tUqCycqtS5RwJP4SzJLcfTC8Wau/cdbrONEGOse7gd4UXFlpFdEOD/HswybCahcRuJ4BJoUZc4lG8Nkt8O3jdORq3kfZg0YblXDRA6DroVP0IwMybPR8YxVfq7JtcgbKoG3/9qZinsHDkTjiMpX8MHF5usYL78ZU0jGmEyb9jplXiaYD/W0+76mZ86XMhjj0rBjvKMmqimPuzK8SbpsTnZSwNCJuQRBEohaKISbN9j8cXHAmLI6FZCTcMqxZPEiGZFKSD4JV7IWH83ATuvhd87623OKc/IX+AYpx8izvJofPAAAAAElFTkSuQmCC" },
    i_shield = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABsklEQVR42rWUPUsDQRCGJ5tETGJxjVp6hYVdrK38ARbaiiD+AcU2CEGxsBBFsI8i1qm0NY1YJqKIVoqNdkZRyOe97ufd7X2AjcuRmZtn593Nzs4R/duoLKWAFeDSSYizA/DRW4yB8SbAH3g7djyzLGJsS6RdhMFEXevMPHN07cdz+/z1xglWezBLi3nH/jyuizvlFoDBWkh6som+8orouir5TAXyzYFySmgoZ2yoszYEYXzHpFIoy/QJOJ4i3FMBl+Y1IUP0mDXJBENYwCKEjJqboubECQtYqCrypK03bZldjGiOv4NIjmdNTVknaxPEclwyaiyFDC0REXN8wlyL5EhXAS1z+nrkDaGGJm0ZIZomU9wyvqQ9xI+0NXxqMoautKv4lktDXgyh1qURWbIXpVYgOjFLXuFWmCm0hanC86tRRk+ptsTOgI5/bo+UF/l9EvpzRE/BP6hjIAT2+A/7AELdVQLuzf2Ekg72gCPpjPJOaIVJkQc2RYF4Q3r2KVZ5ZJtYjc94tU8+K9rrnDclhm6kWgXocRq7EQsKvCVclnUBOm4CyfC2fncTvzuZyu6fPly/d9zCld4n500AAAAASUVORK5CYII=" },
    i_moon = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABtklEQVR42s2Uv07CUBTGS6EBhCibQU0sJCbEAYmJJkYHZwclJro4SOIDODk5wODgYIIvYHR0Et8AdXNSF9eqk1ujIJZS+Dxtb++ttJuLZ+lpf73nz3dOK0n/xsav3sLBDmCEghUAbdedOPWDOAGsun697SfnBL6Z3/RHHQHuccNu9F5OkAasOZQcd02j4zUPKMBT1XR9OyGuPVIEVK3l+ic6cJkR+Y0oTyOhz7PIwGtCxNYtf2W1FMpSsOppIDPKSiPbbXGyD1Mag8qD8/xSEx06p4aoCXzQmXIQxIBHIrUgSQAXUlr0Iyxp65TEZ5CkQDmUsImmYfeihxRHhB7WhcBDpMhnOkzifA9sm1GZoCVHCbEZMb3F+qm44ysLJQ2mgb1hUaDLwCzwxXR7sS/rwLMj8xLfkYb7hvwAmHv5xTMCA/fwBnrONQtuBpen4jjLnDARo9wrUEBYx2IV6+izCUcWtjapZr49U8Ct6D8LMZGIhj5fHUXztWz3741HoVQdEUDWvC4L5A180kqTVJN5ML9td4m7X6OoBrrk8Zoe6A5PPcbQe3Ad5EP6pqyj0H9CJJ/764/oB6MfHFsd2PpuAAAAAElFTkSuQmCC" },
    i_sun = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABtUlEQVR42q2UPU/CUBSGL18FQU1jQlhMbHAjRplcZXURNNGVOriqcTYG46CJJv4EGXVCV5cikwMJurjW+AdAoxGl9PV+1HJb7WDwHXrSPveej3tOLyFDKhwEQq16AInjLYAk/odsdgNICKjIZFFzywDeJRLFIPkWoFOj4IW9LaHqkkmI1cclvqWvDiLVANd3EU9SDiMsh4wBa4cFLcjpbSEfB9N+VGTjKnJADE4srVbxFZUC7GsTniBCp7B1Ej6DrfpARKyOQirGdZZntiyqlbSAT26T6A7O/uLocJmGeXW89slus9m8peFYtpZqoCMWmsjw9KusZqqSibtvMsO/dFhzqApwCM0xx7880oZS80CAZ04U9CJt7oV2NKtxJ6Kfo9SmV9c2VqQ+WOT3esrAFTUxwD+n40B/naQNHsAjBY6sH2ddc8i9H8znnC3ZVsPXhMs9Tiop2JpMiqiHTsAmZAy48cRnCyeyYowsVW4178E0exjyJrpum8+3zs/HaSLTHD4IPwA2A+E2bJdMibFQxM8yi55LoudOHjqvwGz8/BtLAddCwjvrkpLQ/kxiVuCNpA57pX0B8FgUry0ufikAAAAASUVORK5CYII=" },
    i_code = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABc0lEQVR42t1U7VHCQBDdoARUBArwqwFn6CB0AB1AB8QKcMYCQgfSQexArCB0oKMFMKiIH4Tn7e4lJDApQPdH7i4ve++9vb0Q/f0o3RQhx7goQAboFyARrqm59a7cYhqgX/vMA074xDDQrWOcQy5lfWCQCuKsijLWvKzBaHvESwbp4Z2HBkDUwbqdSUGXRw8xURVYZFKWdvwxz3ukroxY1TMESz4FPlJhK52EQleapUkRHpLJXOnwJetDlWwCmPDgAhjxJMBbyjeyhZUkI7mdFy9JPhtfWiVVNpokTZnGKqMjscPRUcbI7k71xPwelOEk2c5T0fxGvTqRlTBIjiaCOVuScjzbEvStQevUlCOWw59BeyBIfDHBnRj9llUlTSHal6lrpfU2KcztcxfMde9NCrtfcDHGqoc/SyMw5W6otBC5jnONBk+kudjq4OGUBlK1M22jzP1oUiAVOV+1dto9fJVqXu1ehHBSdK1u/SLE+Qe/E/oFjZrJViXG9jcAAAAASUVORK5CYII=" },
    i_refresh = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABXElEQVR42mNgoC1gPIVLhvW/ALoQS9fZO8sdGNj/G6BJaLz/DwR/Czn+B6BKSPyHgL9e/xNQJJjvQ2X+//tfgCITDxS7tQoi3YDqoP+/AoEu9nqPLuP//48CkGJSiQHKLEC25T/E8PNg05BleP9/BVFM/zFk5kP94LEPJBOAbNgPGFMotKIFSQvP/wM4AjEeI6hg4PxPHBIs/z/hkOHCaQ0ferjDgf1/BRwy9f/QjYd5b/4fNBl/mC/W/0KTgQUWw3l0mf2waN2Pbho88tb/Q/c5zLR+NFdz/IcJxKOlFt7/MEP40UIn/j8shLkhcY0IengIs/z/iyzBjpQS9qMkMfv/CBf5IxvH9P7/NyRn/nOAc/z+/5+AHBxfkTyDHPcy//8vhCbw+/9RfMe4//+/QnD2AkocRksK///vSE1fC6SeoQWvLyxjXcPIv9GQvNiCJTWodp3Z1arAMCQAAEbSzKW4Y4NUAAAAAElFTkSuQmCC" },
    i_lock = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABT0lEQVR42mNgGAAggENc4/z/1wHYJDj+A8FfLFKM60Ey/39iynD/h4AFGDL1//8GMnr///8Dw7D//zcCqfj//xUw7P8LcjMLpnG8/7+D6f7/H9Fk5KEicv+/oMno/78AprmgehHA//8BqH3ojouHyrBikVkAlfmGQ4b5/1cMexrANNP/Tyjhv6O0/v/U0NAQF9fQ/z9WrVkED5n3/1HBH5gM6390AJNhhgm8ffcOFHvv/8Oj/f//Ve0hSnBr++HhzYjQjibDhFOG+f9fNBkDuNugMnMKwFQ+hgwHNGTi4TLsUBkuaDjHw+3hgLoAFmvYZL4SLcMJlUG4ABY6XNDkh5BhwJD5gkOG6f9DaPwiyTiAGaoQ8+2RZQJQUyWMxYNPpjUUDJSUMGQQ4N+dM/exy6CkEAyZnyj5HQTOrJrRERpqrKSAFL1/T68oNaJl8QQAKtIdHZw/WEIAAAAASUVORK5CYII=" },
    i_clock = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABv0lEQVR42r2UO0sDQRDH7y6JymkkoLZ6jSAimg8gaCuINtqIoKWNqNiJYFoLSdBaTGNrRLBOsLFQDFjaKCIYbE7jIzFc7u8+Zu8V60xxuzu/ndmZ2dnTtHZLbOcOuNluBTM2hFynImAZSl7DYBa+XAVBF9c4WTh9u2wyHSBFtq5YSTjC+scH3QzUU1oHvthiA1j1SIG5stg4zD9xG9/BU3J8cpDm33G4FpEp5VryGFDyz89JIjUrqEsQB4+JiYF3MZpASk0+ichRt5ERkyHlzFBBZfFEbmERoRx7acsJGhoROtmkSVE58UiCQrLxESE6XJmFSswjbDORh0yImLeANAVp4rKuvNrKhoIzgBeZDkXAiJchNkWxcS/WZZxS1WOPwlpfoqIUxEZ1U+ciU6nZox1cJuGwMieRposr+S2xzjtnQibKdlQDbbTGI2ko5/VIw9oUq2674V7upOvhOedDZNALtifYlfxaPB+GHWpl0+9EbR61UJP7zhPAobcYQzMQ0BzcLV7BvCjQc8CBUYZ7xEyr2oiNphV9Wm/7+D1m40U47VHvMdaib1uhSqrl2Q+cMb17+e+/on9xwWr7D0r7AwjyJc5bNymYAAAAAElFTkSuQmCC" },
    i_pulse = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABM0lEQVR42tWUP04CURDGB1AR/3IEEg8AtYV4BApJ6JDCGm6AldluvQGWJhZrbWViKUYPYLLeQNCg7rLyOe9hg37T61T73i+78803MyvyH2ItqxgkxKVBYow4WAZeOdkA3jipAgknAyCjIPcMgJIVBdg3BMToMVIH9nipA2SreOIC3gt44Q6MJWalrgNnEibcgZrUPwnpYyqyhQprwUSkhMbCZb51caf1PzgZx3puBUFwcuDejuBD68/hWqQ4P34ouZ8/lt03Ry6Zj1SPux75UiLtahuPw+HVecdn2mk2j7yqUHk0Y+a1E82V0o5nKmDCyDa0T2NGNlGrqn/U18Pwhw/fUcJp7Av7FUXcOGdp/1JjUPMAlyYCcGne3YY13DNju7rWPuigGNul9li7unRb/kN/my9zQ6wQ7ZoR4QAAAABJRU5ErkJggg==" },
    i_wifi = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABMUlEQVR42mNgGL5ASElJAYswS9X5/0DwZ7kjqjhj1Pv/MLBNAEmCqe8/EviJMJNp/n8U8B0u0w/i3kxVUlKJWAOW2giV0AGy/zZBOSK9IHdArGIFMQMQlnoC+QdhZv0NQHao1v//v0A0G1BJAaofbP7/dwBS/v//b0L3dv//DUBy/v+nEKdnnft/qwUiw3y+AUjG/wQ7hGU/2L0vIL5kAgcMWIJxPdSXv9AD1Q8eAM/QQhopbBagyAAd+P93q5JKJjAqfiNLMAMlnoPtY+pF1cQDlICxY/5/QTHsJyK68j4hycj9NsCRNhgVCCQeJRwKWPf//7cUmwQzOFUdwiLjD0wJEef/YXEKOMCY92/AlFkJiQyFAc1AOQ04JNj+/8AhwwFJmtgCDil7oIGogkFVbgAAu5nDeMNJO8QAAAAASUVORK5CYII=" },
    i_tree = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABj0lEQVR42pVUr0/DQBi9DdhPSBDYjSGQjIY/APCIzUygIMGAGhIHBlIHCQa3BFnEcEjmgSxDYhqYXVgCjMF+Pe6uXa+9uybjE+13eX3vvu991yNkosiFAfnhfAhyj1oIUkdXD0wD0O+Upcitfpt+iFwCjTxGOrkNGHQnTXURu0PIDn5UJI0LQuLApoKUB+xZwasMTOGNvVIYKJ5hl+9Wx4nizM01e2fwKTcDrrP1BMlwhvQ5FTgMkvZtLlOlSDGIzDjfZtDbkypY52IkqrQasdFwGnb6EpECDJ7EZbvLnpXVICna9uxPB0mzYzHekt/UY9+YsxgIF2itPeuSp7H2u3+wadq5K7/KUjHYObZ0XFlkWc9D4oJDD0kLz6KC5W2g6aQFyYQCRm7ZMQxzwSPdFHbUAhRhccJXAKN8iVWFnTwNhZAkfn2Ub385Ve9kUcqdaT3arKvWg3V1PnaRjkAJw9VVozietBwvitrIMk9La0teLQulI9M0z0oruv/KnXk3FOn8G0niI+yyOjAmuuz+AEvoHeHxS+DrAAAAAElFTkSuQmCC" },
    i_book = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABwklEQVR42s3UsUsCURgA8HdngtiZBjV3FrW6R2AETQ0WDRYENhYRReDSohVODTXVEgVFVBbk0hbYGl0YtdVgf0CgZqKl8vXe9967O83meoN8nz9977vv7jtC/sHqDkcnfWbmmLswjLMVFrblAKB+onMYZBldszTWeFhbZzADYuVp4pXJESFDMoZ3u8ChC/98d50FKFIJAPhJbzhNv8zQAzfYpmkocWGJgkfUxrGOS7sQMkZlmYcHULELicGTiLZQQlTUcEJnv9lukAiAksETgpASsiTFyQ6v+oLwICQihZzfU0oF8MotCWEF6lQmbkmwoTaFRgUhgaaqA9itVtJjihfKQqaTOzrLLSnxXrMeV/UWUnez6ynbRBNSU9ktgLhdivhZI2RgLwd5S9ox0qDKEnV+2BK3kC/zXCkuIRWRd/yQssg9pjixT7xCXlGzFBtqxXKw65rZYQ0+RKSgeMy7Yu1LxNN781NyBZSUeX2mZLk8J0+jOoqsn2RsT/ztBJUK6Vqlg2UkxW5iXbngc0EmBezEm8EH7QWs9Sr37d8UUwjVxIi/s29Ut+bYsY9w3GrGFymstR7/GDz+8mJQd31/8Dr6Bi0zfQEbf1yAAAAAAElFTkSuQmCC" },
    i_track = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABgElEQVR42sWUO07DQBCGN05MHoCSliYKBRISEuEUtICgDw01uQHcIKGgoQF6ROAESU2B4QQRJVXAVgBbJj/r2VlsZ+0S8UvWrPV557lrIf5BW3mg/JVHamEeWUI+yQu0jEO1WGErFq6VraNP1hp7TOqhJndkN+EyWcQpkyfaMsEVkxI8Jm8qEbR06GHI5D0yl4grbquk6uTfBl5+SQXPKuuINKGTjzT2VQCXnCWb1KaYRCzAS3aZKqlFuVXB9bIGU+KjaPuskSTN6NWayIp7mKaaWaQ2WPKJG8DquPqT70aaVKdi/REPe3YqM1JrA1Kz7o0xPRuksGEMdAd4PdgeRImnVRjDl58XHeNkVYAuFRbPRpfKfSzzfGMd41N5VRNPaKjmKRfuHIFO6uQjDeRUuF0dP01K0JE7gdGBfjYpgs+n6M15K0CfWGcuA+EgYLeeUSnO1GkfGbcKs/NV2RzsCqMgqYsJgqz5kO4NYjkE/Ixbat9KELQyb/Da0f6f/Z5+AANKx7F4jdtUAAAAAElFTkSuQmCC" },
    i_lamp = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABk0lEQVR42rXUMU/CQBQH8AMlqVUUjIMbTRNWIdEdNycTozHRCR1cnFxMGIwwKdEBv4GMiIMmDo4YJxOHmvgBqomTSxUEEWv/vivU5K5lcOASuKS/3vW9d69lbFBjrbIZDIuAsxEEEdD4CpIZLlgKkFNchfdxEyBWh+lJ1P0QQtug3ZoBa9zH4McfXbgr6PQJjcal/BgTuF7dtvwpjQC3NE3TIk2UFL7dOQuciFLCszsrwJMoJna8EOtSnt72piR0K/3P0s+QJAKbsWHM9xGVZ2nizS8JNHj5HgRRuOR50SAdkcIvWg7SJGVBVBIFd5Q/UPBJFMuUvyxjaLOMw4wPZklNEiXJ26zWpHxEmUCLlWxmcdEkaVLQ65R/zScNlnGP+gIxQRJ0t0p9rdFBMWnNOwsZeOGFkIXqqL7SRllbFq+OKUmif3VMSK04ivLC0fn92UF6XOo3BXu9Fj3+FGUI2Z60HqUenVO6EPSmTuWq1cqu9p+PQTJXLBYPt1b8i6xeBE5Blpr3ZvmETeq6Ho/HBvTl+gXVVQliAtRQlAAAAABJRU5ErkJggg==" },
    i_compass = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAACIUlEQVR42rVUv09TURS+r1CKrTEvTBijdNRAQkJC4gYLc7toHEzK4CKDQEJITExK3Jgw/AN0kJGUjfGh/8CrDjo4PBpNxMRYVIjl9b33ec65t7fvka6c4f767j0/vnPOVera5HF56PHI8wP82BgC3O+Apbd+FbgNI8nrLDDKLwKNbWWQVWC/XEP8xAOitB/jwK5SNUTKeQV8SyF7eE9jBSGNL4BFCxTQc2kq4iONzh7+WmQBDZmXGFdjiF0D5IIopblM9hpmXcSfAXAzcQu4MJsa1gaB+agqPza7IB6QR/FUyW5Vdnn7WICI1be0Zpz0gSaR84FmnBuf32gg7zFty6w/lIMdE3OBGP0cJHIko/KhAyNVb0fxTwlPchnQ/iJaVyW0eT0lceSA7TVxZIsv05Db1CzkyWqX401IqQdKziydtAzCofpddjcUToAzg/SYYbJwRwK5a5AR4Nc7pe6RhckOjjlDj+qCkAeHnNbEJcAQNiU3VAe/Ge8+MK5IwUiGPN4XERJwaZLp6bzUQf6ypwhNPZEBWc0yi80UQAp0xkpAO8eqbAVWNHsc0OUYcOrazAaaPSYbc51PA+AG+oVBbLQnUnVVR7/KSkKPFdL81SwdaBrsE8OEVietMcebGcuEfo/vLlmmu5PZ3qLGwuniLTScFVpdpIzmpX19fOGGzPScmoaVeDnbwk/7QFS92vYPfen5oyHfiDP/8uez8nV9XP8B50JmJv+/0oAAAAAASUVORK5CYII=" },
    i_flask = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABk0lEQVR42mNgoBEIxCHOGP131Zkz93c6YMjw/IeAAxgyvFCZCRgyTPP/3/t37v9PLBbl/zcAGvkLi0z//wC8Mn9IkplPQOY3VtMKcLqggYELh8wEnDILGDiwyuz/vwEo8xdTguU/0B7m//8TsMWCAsjIh1gCFGSFzP8fGFF6//9nIMUM1okCOP4DHQAE9UAXogL9//8dINZ9wXAzJCyZ0cMU6OaviMhASx/QRCP7/wJa0PxvgrDY/n9DcTMoPf2dBnbweZQA4oKktb/LnRgY64HxhAD2/5HBQxQ3I8A/5NTI+v//T0bVzL0giVeB+5ECiAdqApNqqBEDgz9S2o5HiRae/5/g7PPwqBQGh8cvJGuAwch1HOiv9wFghQ4IaxaAjBdgYAL7xR+evfzB0WUPlGGIAPG5YaEL9A0oitmXIAIeFhP//19EjZPz/6H5ECMprYf6len/f+SszqQS8R+qh+H9/z9nTq8Cgj17zpwBh90vRLShgUdQGW50iV/wII0+c2pFa6ixs4lraFhHe2qIALlFFwBYKCGRFsJwiwAAAABJRU5ErkJggg==" },
    i_ghost = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABsklEQVR42s2UPU8CQRCGj0PkS/R6JaHSyug/0MLCxkhjDY21/AETEmNiB9pqAqWx8ExsbAxoSTDwD7Q2JkfkQ4jHjTN7d3uzpzZWbrG8e8/e3ryzM2jaPxrb9zC9y/8ADoGGc/YN7IA3yiGQwGfTdgdne10lNXCO8GfZBOgrIAlOSQgdt+Q4qcCjp6IWNBmIwkTqLIwZyUBVah2AHVex2bYDFnhEiScDL8xMVbE2kHreMZRwghAKE8Wc9SmlqdpuOMEm/OTMmzjxuo4bwZAH4zIFRZRx+KCE+IZiZCAFJRHXmMimDLPsvyNIDfKcJMRSnGZKkhLp2HeT9s5JmiVqJUfEX8+F7j4gGVctttutnEvqHllwSQXLoxkmdZ/cuKSpksTV5Ynhkq5H1pSaINKTpKvmmpGeQjpkV4yNX0kB1ZZChgFJUo1ELvAi9KdTTgY1yn4aRlSi9jMjNposYUx4ZeRXErGAYRqnfgzC5BygA6/g7ITJBAPCxml4HclIUVsCLNosPr21AmJSTLqFn8fJNnb5O6RWR6JDHrRZkCWfda+FRrxlkAu/NSJ7ap/rx3/9G/oCnXQrHoPUlBsAAAAASUVORK5CYII=" },
    i_map = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABxUlEQVR42r2UO0sDQRCA5zYX1KB42FjYXKViYwoRFYT0IkgKC7GIP8HKxspaBEVLxULsNII/IKlMuqSIxM7rNIXkQBC9PMbdnd29PZPagXCz883rZm8C8M/CDvxYP4liMF3CSCNWRCxosINcopzU3RLXr8meukIp3S0NiKSXa6ikf6SAJA7Ze8QqBCQZkdrLLH6qnNjdJjImspzDKIbOoQRRNk0kg9jKiUcAMN9GfPfBJTKO6EmHsuim/cYPTBAGDoAgTPbfCVqhfl9l4g5kMjNisRKaUfXJ4Olz8GfEmlhZnHzA3VjsRDHux8PMnW/XAVUn4208JjvQ4oCblU4D2TriV07WoWxfdYCngB8GsgEnS6ZO4k0KogvOWVwlNOWcoV3DZjUUGSXpJeo0Vteb9WRvZsSNhUDF9M187cSGoJmB8mPGiNaFBY4VY4LsO02QlC7Khnhzi50NKdIDO0ZKPn0jL10ZhMcihmLL+GfbFKGR3Dn0JSnDCu1Dywf84U0UUQ5sEp8vhZl/0tjJ4TfMvSKeEZFyOyUSdjE65o9TMCTa49qu3rx96mKCqxfU7BotlgJ8MapZs/s1s+HxdEnc+4r3z39Rv0c8FxG00JCEAAAAAElFTkSuQmCC" },
    i_skull = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAACIElEQVR42r1Uv2tTURi9L2na9IemdHBoRbIIHbQJBZcuxkFwsuniYiEBB8dmURCEiCCCDs9/QIxbqcKrg1OH1MElpby6CpJ2dHo1P0yTPnM89/a+n9FJ8Ax5N/fc933nO993nxD/HZcfvWts3hvdT72GwvdsjFh0oHEapdIIcBImEjbcZ8uzc9deSupDiLnth79gA25AJDHwg6eawLbPLKESHJsPZ7J74aQmUNDLcdRiOg/08jyiJdTxU69K/WjVS746ux1lJoD8WZk45M/9NfXHuJkVhqO1SgGGBbyVhAU3Lyxd0SRPXKIp7qxMAXRESUYhZlCkHILa6Q2GIocfismgmAQaDtoMjB2gnEFLMTkUx6nzOvpiGj1aUAsxaVpVwikDH/J5HDCVCe6afGcGx5Lx8uTwKgHsAZ/EFPpzTexuaG0Z7LIC4sb7B6rdZa+ecxR1lRu9abTlCZcRKrrSgTDqGJZz6C/IMZiENj8lDUzcKYgqd+5++0j9ntfMqZ+qhUYTXc1sUDMxxkiyHxehT0rjKFh6ThUcpKbXHvbGwa+C7BNk7dXw7KxCDdzK5vOsWDgzXWOM4/4lmKlBqPNXZL9k3IeyQ7Xo9LXE489s6baNyFjyMrQoLV9Fp+4Xo/GmPQU8sdC14ozZ+SvTJVOz0TVjeYR5sg58dUZuoyrjj/dUeeIhlie9s+8xR/FPRRLD5VuNF1uN7MhXZPHpP3+gfgMzKIvCjErhVwAAAABJRU5ErkJggg==" },
    i_mushroom = { "I16", "iVBORw0KGgoAAAANSUhEUgAAADIAAAAyBAMAAADsEZWCAAAAD3RSTlMAESIzRFVmd4iZqrvM3e5GKvWZAAABw0lEQVR42tVUvS8DcRj+Xeuoa8n5CzRNfEQiDJgkFQkJS0VyJkk7MCHEIDYWIhYisUikJIR0KRuTstOZRcwk1Ec17fUev4+767ljNHiWe9/3yft7n/cjR8i/QNNiKnU8oXriLRfgKM27iGnY2PpGzLBQ+XxtJ0u/cw6il/rGoTq+T8gwUKwQ1SwhQXw81gac2EySZiQIkaEzL15JqqUpp/QrPReYWwWMmMwG8Em6qNGa4P4sHgThpykJBZf24woKwqgDteKW5xulSiAmsQTs0RfNsjEjTB3R0j0MlcRoKY40lkkHMsyUgTwhAZpndjBHQnhlZhBcSoNZvl1XSQ0+mFkPmu9AmKnlcjqATvdKhJw4DM+ysrroGAcuwicYOhvc9jmJ5izKFgPjyK7VswsIBVGxY+NsMhKJDKyzpaLIhy1fwwV92zqgoWdn/HHFcVi+qXszXMaVS6c0uI671Gq/bI3P2QOPBX5kMnydXkbit6T8+lrwB8bPY4rY5jfIfPcKXjxMLT+/AN48TIhfkmwdigNRXSgseZhkXmwTYY/oHCGRbi2NTRej4OlGDDXnYhrtLbx7pFlwtypp2phGMbag/snP5gujTygxEm6GqwAAAABJRU5ErkJggg==" },
}
-- letters: { em, cap height, "code,w,h,x,y,advance;...", 4-bit pixels }
local LETTERS = {
    body = { 30, 20, "32,0,0,0,0,6.90;33,5,22,1,-22,7.41;34,8,8,0,-24,9.09;35,14,16,0,-15,13.71;36,14,24,1,-22,15.21;37,19,20,0,-20,19.29;38,16,21,0,-20,15.90;39,5,8,0,-27,4.92;40,9,27,1,-24,10.02;41,9,27,1,-24,10.92;42,12,11,0,-22,12.12;43,14,14,0,-14,14.40;44,6,7,0,-4,6.06;45,12,4,0,-9,12.12;46,5,5,1,-4,6.42;47,13,25,0,-23,12.69;48,14,22,0,-21,13.44;49,11,21,0,-20,10.89;50,15,22,0,-21,14.04;51,14,21,0,-20,13.44;52,11,22,0,-21,11.25;53,13,21,0,-20,12.69;54,12,21,0,-20,11.97;55,16,22,-1,-21,14.85;56,13,22,0,-21,12.99;57,11,22,0,-21,11.01;58,5,14,1,-13,6.96;59,5,16,1,-13,6.96;60,12,15,0,-15,11.88;61,13,9,2,-14,17.16;62,12,15,0,-15,12.00;63,12,22,0,-22,11.04;64,16,16,0,-15,16.50;65,15,21,0,-20,14.64;66,14,22,1,-21,15.21;67,16,21,0,-20,16.44;68,15,23,0,-21,14.25;69,14,21,0,-20,13.26;70,14,21,-1,-20,11.25;71,15,22,0,-21,14.40;72,14,22,0,-21,14.04;73,5,21,1,-20,7.05;74,11,22,0,-21,11.10;75,16,22,0,-21,15.69;76,11,21,0,-20,11.16;77,18,22,0,-21,17.85;78,16,22,0,-21,15.96;79,17,22,0,-21,16.68;80,14,21,0,-20,14.43;81,19,22,0,-21,19.65;82,14,22,0,-21,13.62;83,14,22,0,-21,13.77;84,16,21,-1,-20,14.04;85,16,22,0,-21,16.50;86,17,22,1,-21,16.86;87,19,22,0,-21,18.48;88,18,22,0,-21,18.03;89,14,22,0,-21,13.26;90,16,22,0,-21,15.21;91,8,26,1,-23,9.09;92,13,25,0,-23,12.60;93,8,26,0,-23,8.88;94,9,5,1,-22,11.10;95,17,3,0,-1,17.13;96,7,7,0,-21,6.60;97,12,16,0,-15,11.76;98,12,23,0,-22,12.36;99,13,16,0,-15,11.64;100,12,23,0,-22,11.70;101,13,16,-1,-15,11.94;102,12,23,0,-22,10.77;103,12,25,1,-15,13.35;104,13,23,0,-22,12.60;105,6,21,0,-20,6.72;106,10,27,-4,-19,7.05;107,13,23,0,-22,12.45;108,9,23,0,-22,7.98;109,20,16,0,-15,20.40;110,12,16,1,-15,13.56;111,13,16,0,-15,12.09;112,14,25,0,-15,12.84;113,14,25,0,-15,13.89;114,12,16,0,-15,11.55;115,11,16,1,-15,11.55;116,13,23,-1,-22,10.32;117,13,16,0,-15,12.00;118,14,16,-1,-15,12.00;119,14,16,0,-15,13.89;120,13,16,0,-15,13.44;121,14,25,-1,-15,12.69;122,13,15,0,-14,12.84;123,9,25,1,-23,10.17;124,5,25,0,-23,5.28;125,10,25,0,-23,9.84;126,16,6,0,-17,15.87;225,12,22,0,-21,11.76;233,13,22,-1,-21,11.94;237,6,22,0,-21,6.72;243,13,22,0,-21,12.09;250,13,22,0,-21,12.00;252,13,20,0,-19,12.00;241,12,21,1,-20,13.56;231,13,22,0,-15,11.64;193,15,28,0,-27,14.64;201,14,28,0,-27,13.26;205,7,28,0,-27,7.05;211,17,28,0,-27,16.68;218,16,28,0,-27,16.50;220,16,26,0,-25,16.50;209,16,27,0,-26,15.96;199,16,27,0,-20,16.44;191,12,22,0,-15,11.25;161,5,22,1,-15,6.42;176,7,8,0,-22,6.96;183,6,5,0,-10,6.00;215,13,12,1,-14,14.70;8211,13,4,0,-9,12.60;8212,19,4,0,-9,19.44;8217,6,7,0,-23,6.60;8216,5,7,0,-23,5.70;8220,9,8,1,-24,9.45;8221,9,7,0,-24,9.09;8230,14,5,1,-4,17.13;8226,7,6,2,-10,10.56;171,13,11,1,-13,14.34;187,13,12,1,-13,15.24;186,9,11,0,-20,8.97;170,9,12,0,-21,8.67;8364,17,21,-1,-21,14.43;224,12,22,0,-21,11.76;232,13,22,-1,-21,11.94;236,7,22,0,-21,6.72;242,13,22,0,-21,12.09;249,13,22,0,-21,12.00;226,12,21,0,-20,11.76;234,13,21,-1,-20,11.94;238,10,21,-2,-20,6.72;244,13,21,0,-20,12.09;251,13,21,0,-20,12.00;228,12,20,0,-19,11.76;235,13,20,-1,-19,11.94;239,10,20,-2,-19,6.72;246,13,20,0,-19,12.09;227,12,21,0,-20,11.76;245,13,21,0,-20,12.09", "BacSv8Qs/ELPwyz8Mc/THP0xv9Ma/CGvshr8IZ/CCPwgj8IG6QAAAAAAAAEgCO5xv/gI7mADMAAgAAAHuBajGelL1hr7XPca+1z3K/pe9iz5XuUK9hzBAAAAEQARAAAABuwj3TAAABr8JuxAAAAs+ij8IATe/////ZEa///////VBojfvM+ocgAI+0LegQAAHPgl7FAACf/////1AD7/////+hA7//////kQAq+0bPcAAAK/gE3lAAABrUBNwgAAAAEAAyAAAAAAAoggAAAAAATMUAAAAAKH7neEAAA3v///yFACjf////+TBs/Vv4Gf5in+Q8+AHPY8+hPfgAAQPPgTz3AAACz6hc9wAAAI/8rfcAAAAG7//5YQAAABjv/8gwAAAAbv//ogAAAH/Vv/kQAAB+0xv8QBAAj8IG7mTKII+yBN93/6SPsgXfc9/7v8R7/UA8///u/+gAAXz//+tAAAABr7MAAAAAAI+AAAAAAEz/5gAAG+UAAI////gACv9wAE7////SBO/EAAn/shz9QK/oEAG/wgCP1G76MAAr+hAa/Ez8UAACv7I7/5n+gQAAGf///9bfogAAAD3//+Wv1QAAAAA9/8Nu+RAAAAAAAAA8+zAAAAAAAAAZ/nGe/oEAAAAF36Tf//+QAAACv9W////9MAABn/hu/UBu5wAAfvso/lAD33AAXf5gj/gCv+YAK/+hBu////wgBe/UACz///5QAD32AAAq7/xAAAAAfv+yAAAAAAjv//wgAAAAPP///4AAAABe/Tj/oQAAAF74BN/CAAAATfgUz7EAAAAc+knvcAAAAAj8nfwgAAAABt//sQAAAAF6//oQAAAAF8///FAWkwBM/nbvoiv6EZ/3Aa/5fvoRv8IAPP3P1QHPwgAF3/6BAa/mAALP+hAAbv1Bbf/8MAAb////++9wAAPf//+lz7EAADvv6iGfkQAAABMgAAEAACUgGfoRr7Ea+xG/oSz5Ea6AA4IAAAGfsQAAn/ogAF78YAAc/oEAB/+iAALPxAAAf/gQABv8QAACz6IAAE74EAAF73AAAG/nAAAH/3AAAH/3AAAH73AAAH/3AAAG75EAAE37EAACz9MAABn+YAAAbvoQAAK/5QAABt/UAAAZ/8MAACn/oQAAOvsgAAAmMAXvcAAAPP5wAABt/lAAAZ78IAABn/gAAATPwgAAGf5QAAB++AAABM+hAAAr/CAAAq/DAAAa/TAAAZ/DAAAa/TAAAa/TAAAa/CAAAs+yAAA9+hAABu5wAAG/xAAAf/kQAD38QAAa/3EAB/+iAATfxQAAbdYAAABFEAAAAAAARzAAACQSr4EAAa6lz7v7Eb/83//7EDz///+yAATP/+cQADrv/8pAAZ/////XAI+5/u/5EAAI/CJRAAAE6gAAAAAACfgAAAAAADz6EAAAAABN+hAAAAAATvoQAAAAAEz6EAAAJned/Id1A6///////VTf//////4xz//////3AAAAXvgQAAAAAF74EAAAAABe+AAAAAAAXvcAAAAAAD7SAAAAAlIAGvkAK/oQPPkAfvcBv9MAr4AAn/////wT3/////5Tv/////wwN3d3d3MBZzBc+Sj/1F36EBIAAAAAAAAGcQAAAAAG7VAAAAABv7IAAAAATfgQAAAACfxAAAAAAt+RAAAAAH/WAAAAABv6IAAAAATfgQAAAACfxAAAAAAs+RAAAAAG7mAAAAABr7IAAAAAPfcAAAAACPxAAAAAAc+RAAAAAF7mAAAAABr7IAAAAAPfcQAAAACPxAAAAAAc+RAAAAAF7mAAAAABr7IAAAAAK9cAAAAAAEUQAAAAAAAAAAIgAAAAABff/WAAAAGv///mAAAH7////CAALP+xLf9wAH79IAXvsQGf+AACz9QCv+QAAa/mA9/CAACP+AXvsQAAf/gV76EAAF76Fe+hAABe+hXvoQAAbvoV77IAAH/4BN/TAACP9wLP9wACv+UBr/wwBu/CAG7/tF3/kQAb/////VAABN////kQAABL7/2RAAAAACNCAAAAAAAG76EAAAbv+xAABO//oQAE7//6EATf/O+hA9/7fvoSz/xV76F+/XBe+hTMcQXvkQEQAF74EAAABe+BAAAAXvkQAAAF76EAAABe+hAAAAXvoQAAAF76EAAABe+hAAAAXvoQAAAF76EAAAA95wAAAAAjEAAAAAIxAAAAAAS+//wwAAAX7////UAABN/////7EABO/kAZ/+UAAFYQABv/cAAAAAAAj/gAAAAAABn+cAAAAAACr9UAAAAAAG37IAAAAAA6/nAAAAAAOv+iAAAAADr/owAAAAA6/7QAAAAAWv+1AAAAAEv/tAAAAAA7/7UAAAAAGv+2AAABEATf//////+gf///////+xPP/////+tgABM0RERDEAABjf/9YAAATP////oQAa/////+YAPf+iBe/5EAfFAAB/+hAAAAAAfvkQAAAAAq/4AAAAADrv1AAAAEvf/5EAAACP//1xAAAASrz/+RAAAAABjf1QAAAAABn/kQAAAAAF76EAAAAABu+RGvoQAAn/cCz/5gB+/UAZ//////kQA6////+yAAAozv/pIAAAAAEzEAAAAAIQAAAAG/wQAAAE38IAAAB++hAAABn/gQAAAa/3AAAAG/5gABICz+UAf+c9/UAI/nTPwwGP50z9MBj/dO/WRK/3Pf////5hz////+UCz////lAAAAGv5QAAABr+UAAAAa/lAAAAGv5QAAABr+UAAAAI/UAAAAATIAjv///skgG//////3Ar//////cCz6ESRqgQPfoQAAAAA9/BAAAAACz+7/6BAALP////5AAa/////9MAWYh4nf+gAAAAA579MAAAAAO/5QAAAAAq/2AAAAABr+YAAAAALP5SznAAB//DXv+zF+/5E8/////8QAff///9YAADrf/sQAAAAAIxAAAAAAACv4AAAAAZ/3AAAABe+yAAAAG/5gAAAAbvogAAABv9YAAAAG76IAAAAa/WAAAAA9+yAAAABv/v/7IAGf////5ALP////+xPf6CKN/UTfoQAZ/lXvgQAI/lTfoQAr/ULP5gK//CGv////+ABd////sgAX3//ZIAAAJWQQAAACEAAAAAAAAI/+y4UgAAABr/////2BAAAnq97//7IAAAAAAUjPwgAAAAAAAs+xAAAAAAACz6EAAAAAAAPfpDEAAAPf////+hAABe/////7EAAB3////+UAAAAABu9wAAAAAAAH/3AAAAAAAAfvYAAAAAAAB+5gAAAAAAAI/lAAAAAAAAj+UAAAAAAACP5QAAAAAAAI/lAAAAAAAAj+QAAAAAAABuwgAAAAAAAAIQAAAAAAIyAAAAAX3//ZEAAb////+zAG7/////kRj/ogGf+yCf0wACz8IH/WAAbPsQLPpzev9gAG78m/+gAACP//+hAAADr//oEAADr/3/2BACn+gq/8UAXfkQK/+RGfxAAEz8Ib+iAAGv1Cz8IAAa/kG/+yAH79MH//////oQK/////sgABnv/9ggAAABMxAAAAAAEjEAAAKd//wwAr////shn////+Y8/8MI/3XvoAB+93/3AAfvde+AAH73Pf1Sjf9xr/////cD3////3AD3/y/9wAAAAj/cAAAAH/3AAAAB+9wAAAAfvcAAAAH/3AAAAB/9wAAAAf+cAAAAF7nAAAAA9wwAAAAAhAFdAS/kn7+VN/CADEAAAAAAAAAAAAAAVlQS/s17+Us/CAjEAR0A6+jfv5V78ICMQAAAAAAAAAAAAABZ0Bs+zj/5T3+UF3DK+gDuRAAAAAAAQAAAAADv6EAAABt/7EAACrv/FAABM//sgAAbP/oEAAX3/1QAABt/7IAAABu/ZIAAAAH7/tQAAAATf/IIAAAAr/+pAAAAAfv+3AAAAA9/7IAAAABv5ABZ2VURWYgjv/////nGv//////YG//////sQAAAAAAAACP/////+Qc//////9yz//////kAjMyIREAAAEQAAAAACz7QAAAABv/1hAAAAKv/rMAAAAH7/xgAAAAPP/YEAAAAZ/+gQAAAAXf5wAAADrv5gAABb/+kAABfP/lAAA57/wgABe//oAAACv/0wAAAAn6EAAAAAACipYgAAFq3/20ABaf///5MDr////+cE3/YBn/oS32AAPPwQEwABe/sQAAAon/YAAAF3/8EAABaP/jAAADj/4wAAAG3+QAAAAY/4AAAAAK/nEAAAAG/6IAAAABz9EAAAAAFiAAAAAAAiAAAAABd3QAAAACn9YAAAABz/YAAAAATrEAAAAAAAAjIAAAAAAErf/9kQAAAa7////8IAAr//////+RAr/+z//678IH78j//+afwxv8bv//17+xPfivo27t/4BO57/////6EE3nn////rtwLPw7//+2z9IH/+cQW77/oQGv//////1gABn/////1xAAAFvv/9ggAAAAAAExAAAAAAABn9MAAAAAAI//sQAAAABO//1AAAAAGv6M+QAAAAPftZ/CAAAAf/gX7lAAABr8QF35AAADz6ECv7EAAG7nABn9QAAJ/7Uxf+cAAr//////kQBN/c3v//sQBu51Z4nPwwGfwwAAGf5QG/sgAACP9wPPkQAABu+hXvgAAABN+xf+cAAAAr/Dj+UAAAAa/kf9MAAAAH7UEyAAAAAAMgAAASMyAAAAAZ3//tcQABnv///+cAA8/////7EAbvwgBe/TAH/mAACP5ACP5QAAfuQAj/cAAZ/DAI/3ADnfsQCP/LrP/VAAj//////FAI///+7//FCP6nZES/+hj+UAAALPw4/lAAABr+R/5QAAAa/kfvcAAATv0373ABS//7F///////5wbv/////oEF7///7ZIAAAEjIQAAAAAAAAXP//6SAAAE3/////5AAH7//////UAF7/65ZFeVABv/xQAAAAAAXv1gAAAAAACP+hAAAAAAAa/mAAAAAAACz9QAAAAAAALPwwAAAAAAAr/DAAAAAAACz9QAAAAAAAG/5QAAAAAAAZ/4AAAAAAAAf/wgAAAAAAA8/5AAAAbdIAn/+hA67/0wAr//////2BAATP///+tRAAACnv/aUQAAAAAAIQAAAAABEAAAAAAAGf60AAAAAAPf//xAAAAAPf7f/5EAAAPPx43/sgAAPPwhi/+yAATPwQFr/6EATPoQAGz+cATvoQABjvwgTfoQAAO/5wTPwgAAGO+hPPwgAABM/CPfsgAAAr/UPPwgAAAZ/lK/0wAAAZ/lK/1AAAAZ/UGv5QAAAb/CGf9wACbf+RG///////1AGP/////9UABt///+yTAABL+lRDEAAAAYhAAAAAAAAE7/////+xGv//////wxr/7////nAa/TAAAAAAGvwwAAAAABr8MAAAAAAa/DAAAAAAGv2Xd3dAACv/////xQAt//////UACf////+gAAj+UAAAAAAI/lAAAAAACP5QAAAAAAfuUAAAAAAH7lAAAAAAB+5QAAAAAAj//////BAI//////wwB+/////5EAE0REREMAAs//////+QXv//////0z3//////8IF76REQzAABN+BAAAAAATPgQAAAAAEz4EAAAAABM+BAAAAAATP////9gAEz/////gQBM/////lAATPgQAAAAADz4EAAAAAA8+BAAAAAAPPkQAAAAADz6EAAAAAA8+hAAAAAAPPoQAAAAADz6EAAAAAAb+AAAAAAAATEAAAAAAAAAAAEiAAAAAAF87/2jAAADv////8QABM/////+cAK//7UkvuUAj/6AAAAAACz/oQAAAAAG78MAAAAAAJ/5EAAAAAAa/mAAIhAAAb/UAI7+owAr/DAa///UAs/DAF7//4Aa/kAAAJ/6EZ/3AAAD38IG77EAAE38IDz/cAAI/7IBj/5gGO/7IAK//////7IABM///938EAADvv62v6EAAAASEAExAAAAAAAAIgA94wAAB/5Af+UAAAj+UH7lAAAI/lB+5QAACP5QfuUAAAj+UI/lAAAI/lCP5QAACP5Qj+UAAAj+UI/pd1RK/lCP//////5Rj//////+UY/83////lCP5QAAB+5Qj+UAAAj+UI/lAAAI/lB+5QAACP5Qf/cAAAj+QG7nAAAI/EBe+AAAGPwwTfcAAAj8IBUwAAAAEABewRz9Ma/TGvwxr8Ma/DGvwxr8Ma/EGvxBr8Qa/kGv5Br8Qa/EGvwxr9Mb/TK/siz5ECMQAAAAABIQAAAAK/sQAAAD37IAAAAr/CAAAAK/0wAAABr8QAAAAZ/lAAAAGf5QAAAAfuYAAAAH/3AAAABu5wAAAAXucAAAAF7nAUEABe5y33AAXudO+QAG/3PPwgCP5Sv/kT79MY7///+yAq///+YAAq3/1hAAACVRAAABEAAAAAEgAG7SAAAAXucBv9QAAAK/9wGv5QAAGP/DAZ/3AABd/nABj+cAA8/7EACP+AAa/8MAAH74AZ/+YAAAf/go7+gAAAB/+Z7/kQAAAF7+//+iAAAAXv////oQAABe/+me/nAAAE3+gRr/1AAATPsQAs/7IAA8/CAAXf9wADz8IAAZ/8QAPfwgAAPP+RA9/CAAAH79QD36EAAAGv5gPecAAAAD3UACEAAAAAASAs/SAAAATP1AAAAE78MAAABe/DAAAAXvsgAAAF78IAAABe+hAAAAXvoQAAAF75EAAABe+BAAAAf/gAAAAH/nAAAAB/5wAAAAf+cAAAAH7nAAAAB++AAAAAfvkAAAAH//////Z//////4Tf////xANEREMgAAAAAAAAAAACAATsEAAAAAG/cBr+UAAAAAfvgBr+YAAAABv/gRr/cAAAAF3/gRr/kQAAAZ//gRr/wgAABN//oRr/+BAAPP//oRr//pRa7/zvoRr//////7fvoRr+7///+yXvoRr+au/9UAXvoRr+UAAAAAXvoRr+QAAAAAXvoRr+QAAAAAXvoRr+QAAAAAXvoRr+UAAAAAXvoRr+UAAAAAXvoRr+UAAAAAXvoRr+QAAAAAXvkRr7IAAAAATeYAExAAAAAAAhAAAAAAAAABIAAAAAAAABz6EBVAAAAAPPsgfsYAAAA8+yCP/WAAADz7II//xQAAPPsgj//6IAA9+yCP7f6BAD37IY/n38QAPPshj+Vu+RAr+yGf5Rr9YCv8Ma/lA9+yK/0xr+QAj/cs/TGvxAAs/Ez9Ma/DAAfvm/0xv8MAAr/c/TLP0wAAbv78Mr/CAAAa//wyv8IAAAXf/UPPoQAAAa/9Qb+hAAAATPsQAhAAAAABMQAAAAASMQAAAAAAKN7/6zAAAABd/////UAAAE3//////DAAG//5IAbv+QAE3+UAAATvwwCP+QAAABr+YBr+UAAAAH/4As/DAAAABe+hK/sgAAAATfsSv7IAAAAEz8Es/DAAAABN+xGv5QAAAAXvoQj/gAAAAH/5AG78IAAAGv9gA8/mAAAD39QAGf/TAAGv+xAATf/VA7/+QAABjv////6AAAABr////6EAAAABe//8YAAAAAAAEzEAAAAAKu///YEAAI/////+YAGf/////9UBr+UAKO/5Ea/kAABO+yGv1AAALPwhr8QAAEz8Ia/kAAGO+xGv6neK3/cBr//////SAa//////UAGv/u/+ogABr+UAAAAAAa/3AAAAAAGf9wAAAAABj/cAAAAAAI/3AAAAAACP5wAAAAAAf/cAAAAAAF7kAAAAAAACIAAAAAAAAAAAATIAAAAAAAABjf/9owAAAAADz////+gQAAAD3//////5AAABv/1AAY//5gAAbvwQAAAs/8IAG/5AAAAALP9gBN+xAAAAAG/6EH/4AAAAAAHPwxn+YAAAAAAI/lGv5QAAAAAAf/Ya/lAAAAIABe9xr+UAACrJIF7mGf5wAATv6Sf9QH/5EAAa/9ivwgPPxAAAK//d+AAZ/5IAADz//TAATf2SAABd/7MAAG3/uYeu//+iAABt/////b7+YAAAO+//2BCO1AAAAAJWQQAAIgAAABMgAAAAA63//ZEAAG7////+YAK//////+YDz8MAF+/7FM+hAAA9/DPPoQAAKvwjz6EAAGz4A8+hACe/sQPPoSeu/CADz8mt/7EAA9///+YAAAPf/9gQAAAD3//7UAAAA9/e/9YQAAPfo7/+cQAD36EZ/+gQA9+hAY7+gAK/oQAI79QCv6EAAa/5Er6BAABM6AA2EAAAA0EAAAACMhAAAABM7//9YQAZ/////+gQj//////7Is/+YAGO+xTv0wAAABAE76MAAAAAA8/JMAAAAAGf/IiGIAAAOt//2pggAAF6vf/9pAAAATR5z/ogAAAAAXv9QAAAAAAY/nAAAAAAB+5wAAAAABn/YGxgAAA9/lPf/oIG3/wjv//////4AFv/////oQABe+//2RAAAAASMxAAAa////////9k7////////4PP///////+UBNESO+AAAAAAAAH/4AAAAAAAAf+cAAAAAAAB+5wAAAAAAAH7nAAAAAAAAfucAAAAAAAB+5wAAAAAAAH7nAAAAAAAAfucAAAAAAAB+5wAAAAAAAH74AAAAAAAAfvgAAAAAAAB/+AAAAAAAAH/4AAAAAAAAf/gAAAAAAABe+AAAAAAAAF34AAAAAAAAFVEAAAAAAAAAAAABEATsEAAAAH7TGvwwAAABn+Qs+yAAAAGP5iz7IAAAAH/3PPoQAAAAbvg9+hAAAABe+E35EAAAAF74XvgQAAAAXvhe+hAAAABe+E36EAAAAF74PPwgAAAAbvgr/kAAAAB/9xn/gAAAAI/mBu/TAAABr9QDz/oAAATvsgGP/4AAG/9wACv/+hGv+yAABd/////VAAAAbf///mAAAAAEvv60AAAAAAACMQAAAAAAAAAAAAARABEAAAAAAG7STfgAAAAAPfsn78IAAAAJ/4A8/3AAAAPfwwGf+xAAAH76EAXf5gAAGv5wABr/oQACz8QAAF39QABe+hAAAr/5EAj/gAAAB+/DAb/VAAAAK/9wPPsgAAAAj/sm75EAAAAEz+aP5wAAAAAZ/7v9QAAAAABd/u+xAAAAAAK///gAAAAAAAfv/VAAAAAAAEz/sgAAAAAAAZ/5EAAAAAAABuxQAAAAAAAAFCAAAAAAAAAAAAAAABEBvkAAAAAAAD3lbvgAAAAAAAf+Ze+AAAAAAACP5V75EAAAAAAZ/UTPoQAAAAABr8M8+xAAAAAALPsiz7IAAAAAA9+hGv0wACcgAE74Ea/UADz6EAbvcBn+UBr/wwCP5QCP5gTf/3Aa/EAH/3Gf7vsSv7IAXvlM+7/UPPoQBN+p/Wfvlu+AADz8z6Es/a/mAALP/+YAj/79QAAa//sgA8//sgAAj/9wAAj/+hAABO/CAAAs/4AAABvnAAAAXdQAAAARAAAAABEAAAAAAAAAAAABEAASAAAAAAA95gTfgAAAAAGv5wbv1AAAAAbvsgO/+hAAADz9YAB+/nAAAa/pEAAa/8MAB++yAAAEz/kQXv1QAAABjv1Tz+gAAAAAKv/M/6EAAAAABd//+yAAAAAAAZ//tAAAAAAAAG7/sgAAAAAAA9//+AAAAAAALP7P/VAAAAACv/pL/7IAAAAb/7IG3/kQAAGf+zABn/5gAAn/xAAAK//EAF79UAAABd/4AG7GAAAAAY7VAAQwAAAAAAMgAAEQAAAAARBusgAAAF7Cj/gAAAPPw038MAAZ/oEa/5EAbfogBd/DA7/DAAGv+Rj+YAAAXf2M+hAAABr/39UAAAAE3/+RAAAAAI/9UAAAAAA8+xAAAAAALPoQAAAAACz6EAAAAAAs+hAAAAAALPoQAAAAACz6EAAAAAAr+hAAAAAALPoQAAAAABv6EAAAAAAa+RAAAAAAASEAAAAAIzMhAAAAABjv//7suEEAPP///////nAc////////sQAAABEkff+AAAAAAABL+zAAAAAAAr/WAAAAAAAa/oEAAD3tqL/6IAAAfv/////jAABM/////+cAAAF87///sgAAACn/sQAAAAABr/ogAAAAABnvswAAAAAAXftAAAAAAAG/5gAAAAAABe+iAAAAAAAJ///////+MBz///////9wK///////60ADdmVEREQxACv//pFu///Cfv//cH/nAAB/+AAAf/gAAH/4AAB/+AAAf/gAAH/4AAB/+AAAf/gAAH/4AABu+AAAXvgAAF73AABe5wAAXucAAF7nAABe5wAAXucAAF7nAABe//0wXv/+cE3/6zACNDEAKDAAAAAAB/0wAAAAAE33AAAAAAGvsQAAAAAG7lAAAAAAK/oQAAAAAI/TAAAAAAPPgAAAAAAZ/CAAAAAAbuYAAAAAAr+hAAAAAAj9MAAAAABN+AAAAAABr7IAAAAABu5QAAAAACv6EAAAAAGfwwAAAAAF33AAAAAAGvsQAAAAAH/lAAAAAAPPoQAAAAAZ/DAAAAAAXfcAAAAAAb+RAAAAAAJjAAjv/7Is///2B+//9wAAfvcAAH73AAB+9wAAfvcAAH73AAB+9wAAf/cAAH/3AAB/9wAAf/cAAH/3AAB/9wAAf/cAAH/3AAB/9wAAf/cAAH/3AAB/9wAAf/cC3//3Bu//9wKu/9QAATMgACnJIABJr7lASd//2Cfv1+/VTrED3SAb/////////jXv////////907////////9QBQgAAXcQABe+yABr/owA8/7EAS/sQAAMgAAAAIgAgAAO+/+36ECz////8MJ/////8Ms/6Mp/9NO+hACz9N/5wACv8J+5QABr8J/5QACz9N+5gAD38Nu+QAH/9RN/kBu/+Ur/////+UG7///z/cBbf/sv+YAATMgN2EWhAAAAAAr+hAAAAA9+hAAAAA9+hAAAAA9+hAAAAA9+hAAAAA8+hAAAAAr+hAAAAAr///rIAAr////5gAr/////UAs/CBu/6Es+yAD38Mc/CAAj+Ua/TAAbvca/TAAbvca/TAAj+Ua/TAD38Ia/TF+/4Aa/////DAa////1QAE3//aMAAAATMQAAAAAAATEAAAABjO/+ogAEz////nACz////+QAj/+hBbYAPP+AAAAABu/CAAAAAI/5EAAAAAj/gQAAAAB++hAAAAAF78IAADcgLP+hF9/6EY/////9cALP///9gQADrv/aQAAAACMxAAAAAAAABHMAAAAAKvkQAAAAK/oQAAAAK/oQAAAAK/oQAAAAK/wQAAAAK/wgAAABXPwgACnf//sgBM////sgKv////sgf/5gXv0yv+UAGvw036EAGPw274AACP1H7nAAGP5X/4AAGv5W77EAPf5U3/kTz/5Rr/////5gPP////9gA77/y+1QAAIyAWUQAAATEAAAAAbv/9UAAAbv///oAAG/////wwBe/UA9/kAI/4A6/8IBj/////kAGP////sQAI///9YAAAf/gQAAEQBe+xAAXMQCv+cUr/+AB/////+yACv///+yAAA6/+yBAAAAA2MQAAAAAWd3QQAAB8//twAAK///+hAAPP//+QAAPPoCQQAAXucAAAAAXucAAAATfucAAAbf////oQn/////wQPP///+cAAAXvgAAAAAXvgQAAAATvoQAAAAPPoQAAAAPfoQAAAAK/wgAAAALPsgAAAAG/sgAAAAGvsgAAAAGvwgAAAAGvoQAAAAATEAAAAAABIQAAABbP/9cAAZ7///5QB+////+hLP+hB+/CXvwQAb/Tj/cAAY/kj+UAAI/lj+UAAI/lj+cAAZ/UbvsgAa/ULP/FGO/lB+/////lAZ/////lABjf/s7lAAASIX/3AAAAAH/3AAAAAH/nAAAAAH/nABAAAI/nCP6CAt/mHP/////DKO////6BBJnf/rcgAAN6pzAAA2MAAAAAAq+RAAAAAD37IAAAAAPfwwAAAAAr/TAAAAACv8MAAAAALPxAAAAAAc/EEiEAABv+zf/qIAGv////+yAa//////cBj/1QG/+hCP+RAE38IH/4EALP0wf/kQAs/DB/+hABv8QF76EAG/wwXvoQAs/TBe+hACz8IE37EAK/wgPPoQA9+hAs+QAC34AAIxAAAjAAABEAB+6AGv+xB92BAWYQAVMABu1wB/+hB/+hB/+RB/+BBu+BBe+BBe+BBe+BBe+BBM+BA8+BA8+BA85wAFQAAAAE35EAAAj/0wAABc6RAAABdyAAAAACEAAAAb/CAAABv9MAAAGv1AAAAZ/lAAABj+UAAAGP9gAAAI/3AAAAj/cAAACP9wAAAI/3AAAAj/cAAACP5gAAAI/lAAABj+UAAAGf5AAAAa/TAAACz8IHxQTfsU78Ov+AXf///lAr///6EALP/6EAA4UAAAAAAq+hAAAAACv6EAAAAAK/oQAAAAAr+hAAAAACz6EAAAAALPoQAAAAAs+hAAASABz7EABN5gG/wgA8/mAa+yAr/7IBr7IZ/+UAGvxI7/kAAa/b7/wgABn////oAAGP//3/xAAY//o6/5EAj/kQTP1ACP5QAZ/4AI/lAATfsQfuUAAa/TB+wwAAbsIBMQAAACIAAlMAAAK/oQAATfwQAAXvsQAAXvoQAAXvoQAAXvoQAAXvoQAAXvkQAAXvgQAAXvgQAAXvgQAAXvgQAATvgQAATPkQAAPPoQAAPfsQAALPw02hK/58/UGf///UBM//+RAY3+owAAJVEAAAAAEhAAACIAAAAVSe/qMY3/6RACrs///7rv//+RA8/////t////5QLP/TBO/+YE3/kRr/gACf+xAD38Ia/3AAf/gAAa/UGf5gAF74AACP5Qj/cABe5wAAbvcH73AAXucAAF7nB+5wAF7nAABe5wfucABu5wAAXucH/4AAf+cAAF7nBe9wAH/nAAB/5gXtQABe1QAAbsIAIgAAAiAAAAIQFpMAEgAATOhs/9YAXv3v//1AXv////+QXv/pWf+xXv+RA8/DTv5QAa/lTP0wAI/lTPsgAH/2PPsgAH/3PfwgAF73PfsQAF73PfoQAF73K/oQAF7lLPgQAF7TAjEAAAMgAAABIQAAAAF9/+ogAAGP///6EABd////+AAa/8IJ/8MDz9MAGv5gTfkQAH/4Be9wAAXvgV74AABe+BTvkQAG74As/TAAj+YBn/xBbvwwBN////+QAAfv///CAAAG3/6zAAAAABMgAAABIQEiAAAAGvqu/+owACz87///wwA9//////kQPf/DAq/8MD39MAAb/mA9/BAAB/+APfwQAAXvkT38EAAF76E9/BAABu+RPfwQABr/cD3+cAK//UA9//////kQPf////+yAD39z/7YEAA9/CIzEAAAPfwQAAAAAD38EAAAAAA9/BAAAAAAPfwQAAAAAD38EAAAAAA9/BAAAAAAPfsQAAAAACvYEAAAAAAGcQAAAAAAAAABIQAAAAAXz//qMAABjv///9QABu/////8IBr/gAPP/3A9+xAAG/+RXvkQAAbvsW74AAADz8Ju+BAAAs/TXvsQAAPfwzz+QAAJ/8Ma/+QBn//EBt/////v5AGe///8z+UABs/+yK/lAAACMxGf5QAAAAAAj+YAAAAAAH73AAAAAAB/9wAAAAAAj/cAAAAAAI/3AAAAAACP9wAAAAABj+YAAAAAAY+jAAAAAABJQANSAAEhABr6Jb7/sxr8nf//5gj9z///wgbv/+kwAATf/mAAAAPP+xAAAALP+AAAAAK/9wAAAAGv5QAAAAGv5QAAAAGv5QAAAAGP5QAAAAGP5QAAAABuswAAAAAVMAAAAAABMgAAACrv/rggPP///+gX/////6GP+ABM5Qj8YAAAAF3ohSAAAY38mIUQAEeaz6YAAAAXz6EAAAA8/CPcYQj/wY/////5Bd////0wBc//6yAAAAIgAAAAAAWCAAAAAAS+cAAAAABe+AAAAAAF7nAAAAAAXucAAAAABe5wAAAAAF7nAAAAAkfulWcwGf/////7E9//////wQn/////5QAABN+BAAAAADz4EAAAAAPfoQAAAAA8+hAAAAACv7EAAAAALPsgAAAAAa/CAAAAABr8MAAAAACP1AAAAAAH/lAAAAAAXtUAAAAAACIAAAABIAAAAQACv4AAGvgATvgQA8+hBe+AADz6EF7nAAPfoQf+cAA9+hB/5wACz8IH/4AAK/sgb/kQAb/DBe+xABv8MDz9MAj/1AG/9jz//lAI////vvcAPP//ut+RAF3+pDvpEAASEAF4IAARAAAAFSAG7CAAAZ6yGf+AAATPsQbvwwAH7nACv/gQGvwwAH78ME35EAAr/4F+5QAAB+/Er8IAAAK/+s+hAAAAfv3vcAAAACz//UAAAAAI//sgAAAABN/4EAAAAAG/5gAAAAAAfsMAAAAAABMgAAACEAAAAAEQbsIAAABdsY/TAAAAf8OPwwAAAH/lfsQAAABe5X/lAAAAXuVu5wAAAF7lTvkTzEBe5D37Ov+zfsMr/Z3/+Z/CGf/f7v3PsQf//7r//4AE3/1U3/5QAb/6Ea/7IABuwwBN5QAAAhAAAhAAABIQAAARACv7EAA95QLP5gAa/mAY/7IH77EALP+F39QAAG79z/gAAAGv//sgAAAEz/wwAAAAbv+hAAAAXf/+cAAATP7O/DAAGv+Sv/oQB/+yBd/oAs/WABj/whz6EAAZ+hABAAAAAQAAEQAAAAIAB/0wAAG/wRn/cAAD38IG77EABu+hAr/UAAn/gAGP+AAb/VAATfwgPfsgABr+UG75EAAG76Gf5wAAA8/Fv9QAAAGf+9+hAAAATf3vgAAAABr//VAAAAAG7/sgAAAAAr/5EAAAAAGv5gAAAAADz8MAAAAABu+RAAAAABr+YAAAAAA8/DAAAAAAbvoQAAAAAZ/nAAAAAAGvwwAAAAABj5EAAAAAACYgAAAALP////6RBe//////kD7//////CAlMRAJ/6EAAAADj9cAAAAWnukgAAAov8kgAAA677ggAAA6/pYQAAAp/YMAAAAG75MBNqcBn//////2CP/////8QCrv//7bYAABNEQxAAAAADZ1EAGN/9cATf//gAXv/9IAPPoQAAG/sgAAGvwwAAGv0wAAK/0gABfvoAAW3+QABM/3AACP+zAAA9/5EAAF79UAAAn/kQAATfsQAAK/oQAAPPgAAAbeUAABj9MAABr+YAABr//9MAXv/9QABM/6EABDAH2iK/0yz9Ms/TLP0yz9Ms/TLP0yz9Ms/TLP0yz9Ms/TLP0yz9Ms/TLP0yz9Ms/TLP0yz9Ms/THPwgvmAAFWUQAAGe/8UAAc//+xAAX//8IAAAPPoQAABc+AAAAG73AAAAb+cAAABe+RAAAC38UAAACP+0AAABz/sgAABt/kAAA6/7EAAY/9MAACv+YAAAPPsgAAAs+hAAABr6EAAACPwwAAAH7VAAABn+cAB+//5gAI///SAALf+yAAAAR4cwAAN1EEmN/IhBaeszev///Yif/iWv///////4Bf/2BN///3ABv2AAGO/CAAAAABiiAAAAAE34AAAAAr/VAAAAG/+RAAAAf/swAAAAOaMAAAAAACIAIAADvv/t+hAs/////DCf/////DLP+jKf/TTvoQAs/Tf+cAAr/CfuUAAa/Cf+UAAs/TfuYAA9/DbvkAB//UTf5Abv/lK//////lBu///8/3AW3/7L/mAAEzIDdhAAAAFTAAAAAAGOswAAAABc/BAAAABL/mAAAAAr/5EAAAABrZEAAAAAABMQAAAABu//1QAABu///+gAAb/////DAF79QD3+QAj/gDr/wgGP////+QAY////+xAAj///1gAAB/+BAAARAF77EABcxAK/5xSv/4AH/////7IAK////7IAADr/7IEAAAADYxAAAAF5IAXfgCv9Ub/5F/+yA7swABUwAG7XAH/6EH/6EH/5EH/4EG74EF74EF74EF74EF74EEz4EDz4EDz4EDznAAVAAAAAGJIAAAAABe+AAAAAAr/VAAAAAa/5EAAAAH/7IAAAAAOaMAAAAAAAEhAAAAAX3/6iAAAY////oQAF3////4ABr/wgn/wwPP0wAa/mBN+RAAf/gF73AABe+BXvgAAF74FO+RAAbvgCz9MACP5gGf/EFu/DAE3////5AAB+///8IAAAbf/rMAAAAAEyAAAAAAAVQQAAAAAH7EAAAAAEv9MAAAADr/cAAAABr/sQAAAAGesQAAAAEgAAABAAK/gAAa+ABO+BADz6EF74AAPPoQXucAA9+hB/5wAD36EH/nAALPwgf/gAAr+yBv+RABv8MF77EAG/wwPP0wCP/UAb/2PP/+UAj///++9wA8//+635EAXf6kO+kQABIQAXggAK9wG/kAAG/8Je/TAAbekkv5IAAolQFXQAABIAAAAQACv4AAGvgATvgQA8+hBe+AADz6EF7nAAPfoQf+cAA9+hB/5wACz8IH/4AAK/sgb/kQAb/DBe+xABv8MDz9MAj/1AG/9jz//lAI////vvcAPP//ut+RAF3+pDvpEAASEAF4IAABIQAAAAGO/nXqEAbf///9MAj////7EAPbGf+yABaTABIAAEzobP/WAF797//9QF7/////kF7/6Vn/sV7/kQPPw07+UAGv5Uz9MACP5Uz7IAB/9jz7IAB/9z38IABe9z37EABe9z36EABe9yv6EABe5Sz4EABe0wIxAAADIAAAABMQAAAAF87/6iAAS////+cAK/////5QCP/7IFuAA8/5AAAAAG79IAAAAAj/oQAAAACP+BAAAAAH/5EAAAAAbvogAAJRA9/FAVh5cQv/l4a/+QBP/////jAAf////CAAAEz/2UAAAAAc+6dAAAABX//WAAABioWfcAAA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sV78Fe/CTPohR0ABanEBjP2BS//7Ne//wz6TvSHf/7AI//UAG/gAABEABHhgF96CGv/BB/9wXsIAAAXcFu/CAAfvoin/oQfvxQAq/6bvtgAAO///tQAAAEv/tQAAAATv/4AAAATvy/+AAATv12v/oQHP5xBa/6BM2CAAWvshVhAAADdhCP/////3A9//////sT3/////+RAjREREQxAI//////////4z3//////////4PP/////////+cCRFVmd3ZlVEMQGvgALPoQPfkQf/cBv9QBv5AAEgABvlA9+AK/kRr8II/4A95gAiAAIQEgAF7Sr5AH/Fz6EG7Wr6EE34n8QCz8jvkQfsO/gAARABAAAlIEUQGPpL1gGvxc9wK/tt9gXfqf5Bn+fPwQf5HOQAFnMCdyBHQFz5OO1zr6OP/Wz/pu/3Xfop/lPPwgEgABEAAgAF78ID3/+RXv/8I8//oQbftAADMgAAAFiBBKgQAWfsI47CAoj/o475AXn/w479EFn/wnz+MAfvsTv+QACP6FPfpAAD7+lZ/6UAA+/oOv+lAALf1An/oQACzSAa+QAXYQOGEAAG7HFuxxAATfxk79cgAI/7Rv/oIAGv+ifv6BABv/gV78MABs+ha/1ABr/ma/+hBs/oXP+xA8/nGP+xAE3nAI+yAAAiAAAAAAAAXf5wAF7//4Ab///8NM+Qb+Ze1ALPdewwK/hO1gK/cs+6vuQI///8EB3//0AAK/5AAAAAABEAGu/vwRv///003///w3/UCP04+hBew4+hB/xI/SG/5G7///5Sz///5Qbf695gATIVUQAAAAAAEzEAAAAAACnf/+xQAAAAbf////oQAACO/////4AAAEz/+BACMQAAGf/TAAAAAAAF39MAAAAAADef/Id3QQAAGO/////9gQAAn//////6AAAD7/////9QAABe/////+YAABr//////5EAAF7/////5gAAAAf9cQAAAAAAAC37UAAAAAAAAI/8YAAAAAAAAb/+pURlAAAAAs/////lAAAAAb////5AAAAAAF3//VAAAAFTAAAAAAjrMAAAAAj/ogAAAALP6iAAAABN/5EAAAADz5EAAAACMxIAADvv/t+hAs/////DCf/////DLP+jKf/TTvoQAs/Tf+cAAr/CfuUAAa/Cf+UAAs/TfuYAA9/DbvkAB//UTf5Abv/lK//////lBu///8/3AW3/7L/mAAEzIDdhAAAzAAAAAAAs5wAAAAACz8QAAAAAB+/FAAAAABr/xAAAAAAq7UAAAAABMyAAAABu//1QAABu///+gAAb/////DAF79QD3+QAj/gDr/wgGP////+QAY////+xAAj///1gAAB/+BAAARAF77EABcxAK/5xSv/4AH/////7IAK////7IAADr/7IEAAAADYxAAAVMAAI6jAAj/kgAs/ZIAXv6AAF36EBVEEAbtcAB/+hAH/6EAf/kQB/+BAG74EAXvgQBe+BAF74EAXvgQBM+BADz4EAPPgQA85wAAVAAAABUwAAAAAAjqMAAAAACP+iAAAAADz+ogAAAABN/5EAAAAATPkAAAAAATQQAAABff/qIAABj///+hAAXf////gAGv/CCf/DA8/TABr+YE35EAB/+AXvcAAF74Fe+AAAXvgU75EABu+ALP0wAI/mAZ/8QW78MATf////kAAH7///wgAABt/+swAAAAATIAAAAAJAAAAAAAG/gQAAAAAb/VAAAAAAbvxgAAAAAZ/9UAAAAAGe5gAAASAAIxEAAr+AABr4AE74EAPPoQXvgAA8+hBe5wAD36EH/nAAPfoQf+cAAs/CB/+AACv7IG/5EAG/wwXvsQAb/DA8/TAI/9QBv/Y8//5QCP///773ADz//7rfkQBd/qQ76RAAEhABeCAAAF76EAAAGO//wgAAjv//+xABr/c9/TAASzABhgAAAAIgAgAAO+/+36ECz////8MJ/////8Ms/6Mp/9NO+hACz9N/5wACv8J+5QABr8J/5QACz9N+5gAD38Nu+QAH/9RN/kBu/+Ur/////+UG7///z/cBbf/sv+YAATMgN2EAAAj8MAAAABv//nAAABr///5gAATv1J/4AAAYkQBaIAAAABMQAAAABu//1QAABu///+gAAb/////DAF79QD3+QAj/gDr/wgGP////+QAY////+xAAj///1gAAB/+BAAARAF77EABcxAK/5xSv/4AH/////7IAK////7IAADr/7IEAAAADYxAAAAAF35EAAY7/+yAI7///sRr/dN/TBKMAGGAAAVMAAAAG7XAAAAf/oQAAB/+hAAAH/5EAAAf/gQAABu+BAAAF74EAAAXvgQAABe+BAAAF74EAAATPgQAAA8+BAAADz4EAAAPOcAAAAFQAAAAAXvoQAAABnv/8IAAAjv//+xAAGv5z39MAAFswAYYAAAAAEhAAAAAX3/6iAAAY////oQAF3////4ABr/wgn/wwPP0wAa/mBN+RAAf/gF73AABe+BXvgAAF74FO+RAAbvgCz9MACP5gGf/EFu/DAE3////5AAB+///8IAAAbf/rMAAAAAEyAAAAAABu1AAAAAGf/+kQAAGf///oAAA8/lfvoQAAeyAEtAAAEgAAABAAK/gAAa+ABO+BADz6EF74AAPPoQXucAA9+hB/5wAD36EH/nAALPwgf/gAAr+yBv+RABv8MF77EAG/wwPP0wCP/UAb/2PP/+UAj///++9wA8//+635EAXf6kO+kQABIQAXggAAf7EH/CAC3+Ut/mADv6Qq+0ABaGEEhhAAAAIgAgAAO+/+36ECz////8MJ/////8Ms/6Mp/9NO+hACz9N/5wACv8J+5QABr8J/5QACz9N+5gAD38Nu+QAH/9RN/kBu/+Ur/////+UG7///z/cBbf/sv+YAATMgN2EAA1EANiAABc+RXfoQAI/7F//BAAXuYCzlAAAAATEAAAAAbv/9UAAAbv///oAAG/////wwBe/UA9/kAI/4A6/8IBj/////kAGP////sQAI///9YAAAf/gQAAEQBe+xAAXMQCv+cUr/+AB/////+yACv///+yAAA6/+yBAAAAA2MQAAB/sQn8Et/lPf5jv6Qq+0F3QASGEAAVMAAAAG7XAAAAf/oQAAB/+hAAAH/5EAAAf/gQAABu+BAAAF74EAAAXvgQAABe+BAAAF74EAAATPgQAAA8+BAAADz4EAAAPOcAAAAFQAAAA5UAFUEAAp+zKvxQAE3+U9/lAAG/sQn7EAAAABIQAAAAF9/+ogAAGP///6EABd////+AAa/8IJ/8MDz9MAGv5gTfkQAH/4Be9wAAXvgV74AABe+BTvkQAG74As/TAAj+YBn/xBbvwwBN////+QAAfv///CAAAG3/6zAAAAABMgAAAAB/0waxAAj//U72AD3////mAE36r//CABuxG/wgAAAAIgAgAAO+/+36ECz////8MJ/////8Ms/6Mp/9NO+hACz9N/5wACv8J+5QABr8J/5QACz9N+5gAD38Nu+QAH/9RN/kBu/+Ur/////+UG7///z/cBbf/sv+YAATMgN2EAACEAEQAABL/oLNQAA6//ye5gAE3////jAALvaP/6AAAJkCv6EAAAF9/+ogAAGP///6EABd////+AAa/8IJ/8MDz9MAGv5gTfkQAH/4Be9wAAXvgV74AABe+BTvkQAG74As/TAAj+YBn/xBbvwwBN////+QAAfv///CAAAG3/6zAAAAABMgAAAA==" },
    disp = { 48, 37, "32,0,0,0,0,17.44;33,11,38,0,-37,11.53;34,11,15,0,-36,10.27;35,27,37,-1,-36,25.22;36,30,45,0,-40,29.16;37,27,38,0,-37,26.95;38,35,38,0,-37,33.61;39,4,15,0,-36,4.08;40,21,45,-1,-41,16.08;41,19,45,-4,-41,14.16;42,19,20,0,-37,19.12;43,24,23,-1,-27,21.80;44,10,16,0,-7,9.28;45,17,4,-1,-17,14.91;46,9,9,0,-8,9.05;47,18,37,-1,-36,15.84;48,27,39,0,-37,27.14;49,22,38,0,-37,20.48;50,24,39,0,-37,24.52;51,25,38,0,-37,25.83;52,25,37,-1,-36,23.30;53,25,39,0,-38,25.64;54,25,39,1,-37,26.48;55,24,38,1,-37,23.48;56,26,39,0,-37,25.64;57,25,38,0,-37,25.27;58,9,30,0,-29,9.05;59,10,38,0,-29,9.28;60,14,17,-1,-24,13.22;61,22,9,-1,-20,19.78;62,15,17,0,-24,13.22;63,20,38,0,-37,18.05;64,39,40,-1,-38,37.27;65,37,38,-5,-36,28.69;66,38,38,-1,-36,37.27;67,33,38,0,-37,32.62;68,43,37,-3,-36,38.58;69,37,39,-2,-37,36.56;70,37,38,-4,-37,30.47;71,39,39,0,-37,36.38;72,46,39,-3,-37,39.52;73,24,38,-3,-37,18.42;74,29,38,-1,-37,23.58;75,44,38,-2,-37,36.80;76,40,37,-2,-37,38.20;77,49,38,-2,-37,44.16;78,42,37,-3,-36,35.39;79,37,39,0,-37,36.89;80,38,37,-2,-36,34.69;81,38,48,0,-37,37.55;82,41,38,-3,-37,36.80;83,29,38,1,-37,30.23;84,37,38,-1,-37,34.50;85,42,38,-4,-37,33.70;86,39,39,-7,-37,23.95;87,55,39,-7,-38,41.72;88,42,38,-5,-37,32.02;89,45,38,-8,-37,27.28;90,36,39,-4,-37,32.16;91,15,44,2,-40,15.70;92,18,37,-1,-36,15.84;93,14,44,-1,-40,14.25;94,18,13,-1,-36,16.27;95,37,5,-1,-3,35.11;96,9,8,14,-36,36.94;97,27,26,1,-24,26.91;98,29,39,-3,-37,25.92;99,24,27,0,-25,23.72;100,28,39,1,-37,26.81;101,23,27,1,-25,24.05;102,22,38,-1,-37,16.78;103,25,41,0,-29,24.19;104,31,38,-2,-36,27.75;105,19,37,-1,-36,15.84;106,18,50,-5,-37,14.81;107,32,37,-2,-36,25.45;108,19,37,-1,-36,15.23;109,43,27,-1,-25,40.36;110,30,25,0,-25,28.17;111,28,26,-1,-25,26.20;112,28,37,-2,-25,26.20;113,30,38,-1,-26,25.88;114,24,25,-2,-24,20.48;115,20,26,1,-24,20.58;116,19,36,-1,-35,17.91;117,31,25,-2,-25,26.39;118,28,26,-4,-25,19.69;119,39,27,-3,-25,32.11;120,28,26,-3,-25,20.48;121,27,37,-3,-25,19.69;122,24,26,-1,-25,22.83;123,14,46,0,-40,13.50;124,5,37,3,-36,10.22;125,14,45,0,-40,13.69;126,22,7,-1,-19,19.88;225,27,37,1,-35,26.91;233,23,37,1,-35,24.05;237,19,36,-1,-35,15.84;243,28,36,-1,-35,26.20;250,31,35,-2,-35,26.39;252,31,35,-2,-35,26.39;241,30,33,0,-33,28.17;231,24,36,0,-25,23.72;193,37,49,-5,-47,28.69;201,37,49,-2,-47,36.56;205,24,49,-3,-48,18.42;211,37,49,0,-47,36.89;218,42,48,-4,-47,33.70;209,42,45,-3,-44,35.39;191,20,38,-2,-37,18.05;161,11,38,0,-37,11.53;183,10,9,0,-23,9.98;226,27,35,1,-33,26.91;234,23,35,1,-33,24.05;244,28,35,-1,-34,26.20;227,27,35,1,-33,26.91;245,28,34,-1,-33,26.20", "AAAVYgAAACrvoQAAG//+UAAE3//7EAGv7//0AG3///+QGu////4wLe///9IBn/7/7RAH7//vsQBu///7EAPe7/5wACr/7/UAAG///SAAAu/+oQAAHO/3AAABz/9AAAAI/9IAAAB/+xAAAAf/kAAAAG/2AAAABf9QAAAAXuQAAAAE7CAAAAA9sQAAAALrEAAAAByhAAAAAaoQAAAAAzAAAAAAAAAAAAAlYwAAAY//6BAAT//v4wAI////gAB+///5AATe/a9wABz//9IAAAKcggABQwABIQHPcAG/oSznABv5Es5gAr+QPeYAPPkG/2AD35Bv9gA96ATucALNQD3mACzUAb5gAb5QG+UAG+QBzkABrlAb5AAa5gLdIAG+YBhQAASCAAAAAAAAARAAAAAAAAAAAAAAAALdMAAAAGyBAAAAAAAAbvgAAAAs/nAAAAAAABn/kAAABN/EAAAAAAABr+gAAAB++QAAAAAAACv9UAAAGf1QAAAAAAACz8IAAAG/sgAAAAAAADz6EAAAPPkAAAAAAAAH7oAAAATecAAAAAAAAZ/DAAAAftUAAAAAAAAr+hAAABr8MAAAABNozv/rhURFz6QQAATP7//v7///7//+7u0gPf//////////////wwBJuazet3iJzN/t3voQAAAAG9MAAAAb+xAAAAAAAALsEAAABN6AAAAAAAAAXpAAAABu1QAAAAAAAAfnAAAAB+0wAAAAAAAAnmAAAAB+wgAAAAAAABzSAAAAGfsQAAAAAAAD6xAAAAG/oQAAAAAAAG6hAAAALOgAAAAAATRK6ERDIAXdUhJUABrv7//u7u7u7+7+//YAXO7+7/7v////////oQAABetEREVp3riIdlIAAACOkAAAAF3DAAAAAAAAK+YAAAAI6yAAAAAAAATeUAAAAa+RAAAAAAAAfsIAAAAr6AAAAAAAAAn6EAAAA91AAAAAAAABvoAAAABesQAAAAAAAD3UAAAAGfoQAAAAAAAD3SAAAALOcAAAAAAAAB2xAAAAG+MAAAAAAAABdgAAAAAjEAAAAAAAAAAAAAAABEAAAAAAAAAAAAAAAAAALdIAAAAAAAAAAAAAAAAAPdMAAAAAAAAAAAAAABSsztYQAAAAAAAAAAAAGe/////6YQAAAAAAAAADz+2Fbdm+/oEAAAAAAAAr/oEALNIBTP4wAAAAAAGP+xAALdIAAD34EAAAAAX/4gAAPcIAAAGuUAAAABv/5AAALcIAAAGOoQAAAG7v5wAALdEAAr7/1AAAAa/u5gAALcEALv7/+xAAA+/v/SAAPbEAf////BAAAt///+cQLbEBn9//+xAAA9///v/VPbEBn5z/9wAABu///v///rEAHP//cQAAAu////////0wAVdBAAAAAa/////////8cwAAAAAAAE7//////////pQwAAAAAAf+d7///////+/jAAAAAAGf+8//7Oz///79MQAAAAAc///c3t7/7f///SAAAAAATf/////szv///4EAAAAAADn//n3/7v///+YAAAAAAAAnz////+3/7/4gAAAAAAAAjt3/7/////9wAAASAAAAfmA7//7///+xAE3/xQAAfmAFrO////+xBd///lAAjlAAAp7///+hGv///9IAjmAAACz9//+hG/////cAfnAAAAXf//+xPe////kAboAAAD3+7/9wG////+UAbpAAABff//4wB9///nAAfnAAAG7v6/oQAt/5QAAAjmAAAZ7vzsIAAF/7IAAAnlAAAr/v/kAAABrvwwABrlACfe7+1QAAAABd/6QRrkKO7v7+YAAAAAACjv/u7u7///6SAAAAAAAAACjN397u23IAAAAAAAAAAAACvnAAAAAAAAAAAAAAAAACvnAAAAAAAAAAAAAAAAABvmAAAAAAAAAAAAAAAAAC3kAAAAAAAAAAAAAAAAAAEQAAAAAAAAAAAAAAAAAAAAAAADIAAAAAABjd62EAAAGO6AAAAABO/+7v10RZ//+AAAAALf+RGv////zf0wAAABz/oQAt/oQgXfoQAAAI/9IAAH/+QBv9YAAAAs77EAACz/oTz8IAAABO/7EAABnv4m3oAAAAB//6EAAAfv9Z/UAAAACP7qEAAAjv+8+hAAAAGv/7IAACzv+91QAAAAGu7vgAAE7/2uoQAAAAAa/+wgAF/+fNMAAAAAACz/4wAb/7frEAAAAAAALf/XSO6iv5EAAAAAAAAr///+cT3TAAAAAAAAAAJXdBAH6AAAAAAAAAAAAAAAAa5AAAAAAAAAAAAAAAAtwQAAAAAAAAAAAAAABvkAAAAAAAAAAAAAAALeMAAAAAAAAAAAAAAAf5AAAAAAAAAAAAAAABvkAAEyAAAAAAAAAAAD6xGN//5xAAAAAAAAAI5xv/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AAAABuoQAAAAAAAALOQAAAAAAAAAAkEAAAAAAAAAAAAAAAABNRAAAAAAAAAAAAAAF979xyAAAAAAAAAAACvv7+//oQAAAAAAAAGd/9UCn+/DAAAAAAAAbv77EALv/+UAAAAAAF3v/pAACP//0gAAAAA97//5EABv/u1AAAAAGf//+xAABO///BAAAAjv//+hAAA8///oAAACz///+QAAAb///9IAAF3v/s9wAAAJ/+/vYAAZ/vsY+RAAAI/v7/0gBd78II5QAAAG7v//0gCO5gMY4wAAAF////9gBvsize4wAAAD7///5wGult//4wAAAF7////3b+r///0gAAAH/////SHO////0gAAAI/////BLe////0gAAAa//797SHP/v/d4gAAAZ7t6//CGv//vf4gAAAs7P/u/RGv//c64wAAAb/+3q7SCf/6OL4gAAA9/+///BGv/mK/0gAAHP3//+7BCfyt7M0QAAGf/+/m2xCO7/6N0gAABu7MyO+gBe////0QAATvkY//9gAa////0gAAK/+/6L4wAF///c0gAABu//tvoQABz+re5AAACf/6ruMAAAX//+4wAAB/nP/5AAAAGfle4wAAGv//7CAAAAAsuP9QAAHO//5gAAAAAG/J+AAAPv//kQAAAAABn3zSAAj+77EAAAAAAAGf/5EX3v6BAAAAAAAAAY//7f77MAAAAAAAAAAAPf7tQAAAAAAAAAAAAAATQxAAAAAAAAAAAAAAAAAEMAAAAAAAAAAAAG7SAAAAAAAAAAJb39xgAAABRWet///u/TAAAC3/////7v/SAAAAGuu+/////8EAAAAAAALP7v++0gAAAAAAA87///7iAAAAAAAD3//W39IAAAAAABr/+Dzt0gAAAAAACP6Hn//0AAAAAAAa/77//tMAAAAAAABP////0gAAAAAAAE7///7TAAAAAAAATv///rEAAAAAAAB+3v/v0QAAAAAAAE/////BAAAAAAAATe7v7ucAAAAAAAA+78vv5gAAAAAAAD7+7//BAAAAAAAAjs3+rLEAAAAAAABN/mAbsQAAAAAAAC3TAE3TAAAAAAAALtIX7sIAAAAAAABfoRffsQAAAAAAAD6gF9+hAAAAAAAAbvvv75AAAAAAAAG///2fgAAAAAAAA97ov/+QAAAAAAAAjv3/36EAAAAAAABd77WvoQAAAAAAAa/d///SAAAAAAABj////9IAAAAAAAGf7/3f0QAAAAAAGu7/3//3QAAAAAKu//7v/+7mRTA67////+/+////sV/8mEVCIlRHuYuBAAAAAAE0UgAAAAAAAAAAAq///u7sMAAAAAACn/uInf//1gAAAAA9+iAAAt///DAAAALfkQAAAZ7/3pEAAC34EAAAAE3afeUAAa+hAAAAABv6TPkAA+kAAAAAABrv/+1QCPQAAAAAAAnv/+5gGuMAAAAAAAnv//6yG+hDAAAAAAn//t7DLO//wgAAAAn//J3TGv/v/CAAAAn/km3SGf/v/4AAABvuy53SBu7//sEAACzoUi3BAs/9znAAAF7EXN6hAF7//SAAAF7G7t5gAAXe9QAAA8/9/+0wAAASAAAAGv6u/+gAAAAAAAADz////7EAAAAAAABu/c//6iAAAAAAAV3//u/rUQAAAAAAK////sgwAAAAAAADz/61IAAAAAAAAAAs/sQAAAAAAEowAALP5xAAAAAAAH5gAAn7EAAAAAAAAH6AACzkAAAAAAAAAH6AAG6hAAAAAAAAAZ5wAa68yWEAAAAAF91QAa////7su5Zr3/0wAr/qae/+//////wgAt1QAE3u/v///+wgAtwgAAn+7///3ucAAtwQAATf////7rEAAtwgAAPu/////lAAAFQAAABN/v/v5wAAAAAAAAACrv/sMAAAAAAAAAAAA4YwAAAAAAAAAAABAAAAAAAAAAAAAASv/u26gQAAAAAAADv/ya3//6QQAAAAAE7kAABP///9MAAAAG7TAAAJ/////CAAAH7lAAAATf////sQAC3+1QAAAt/////mAAf///YAABbe////cACP///SAAAI7////BAI/v/+MAACzv///9EATv//wQAAGf/+//sQA9//0wAAAb/u/++AAAFYYQAAABv+/+/1AAAAAAAAACru///8EAAAAAAAABr////+UAAAAAAAAAGe////cAAAAAApzbvf/v/sQAAAAAAb////7///gQAAAAAAfu2XRt/u3+YAAAAAAAAAAAn//t/4AAAAAAAAAAAt/M//5AAAAAAAAAACz////3AAAAAAAAAAGv////wQABRRAAAAAH/////iAY7/1QAAABnu///+MH7v//kQAABe///+9E7////2AAAZ/u//7lXu////cAABn/+u//Ve////0gAAAb6///0h3+/v5AAAABz/7//BCP/tggAAAAPO///4AE/6AAAAAAA+///+IAHPsQAAAAAH////cAAF7lAAAAABz+//wgAAFd9QAAABj/7/sgAAAALfxRADr+//gQAAAAACr//d///qMAAAAAAAAASt2ndCAAAAAAAAAAAAAAAAZwAAAAAAAAAAAAAALOYQAAAAAAAAAAAAAt/jAAAAAAAAAAAAAJ/5EAAAAAAAAAAAAD3+YAAAAAAAAAAAACz/5wAAAAAAAAAAABr/73AAAAAAAAAAAAfu//kAAAAAAAAAAAju/62QAAAAAAAAAATe/r/5AAAAAAAAAAK//s//kAAAAAAAAAGe/t//+gAAAAAAAABO7////9MAAAAAAAAt7P////gAAAAAAAAZ6T7///9QAAAAAAAF7Cb////1AAAAAAAD3kBO///+cAAAAAAAn3AC3/+96AAAAAAAPdIALf6d/3AAAAAACecAAt/O7vYAAAAAA+wgAC3/yv+hAAAAAa5gAATvlu/qEAAAAE6hAAGfzP//oQAAACvlAAAE/v//+3qZQAbu7u793v//////+xGv////7/7//+///9IZ7d3//+/v//+3mYUQAAAAABr+///5AAAAAAAAAACO////kAAAAAAAAAABv//++QAAAAAAAAAAG//+75AAAAAAAAAAGO7//+UAAAAAAAAAB/7///9QAAAAAAAAAAbu///4EAAAAAACWL7u////7bmEAAAD7/7u/+//////oQAABYZDEAJlRXV1YwAAAAAAAAAAAAAAA1EAAAA2IAAAAAAAAt0gAAAa/CAAAAAAA86AAAABv/24mpm97e/DAAAAK//////////8IAAABN/+/+ionv/9UAAAAI//73KO///+gAAAABv/7+677//vsgAAAAHftL7///7+swAAAAAu9gJUfO7sUQAAAAAD3UAAAAAAAAAAAAAATcIAAAAAAAAAAAAABesQAAAAAAAAAAAAAG6hAAAAAAAAAAAAAAbpEAJHdTIAAAAAAABukq/u//7tUAAAAAAJ68/9yc7+/+YAAAABr+/XEAAq///5EAAAG//EAAAAPf//6BAAAr/DAAAAAa///8MAACzmAAAAAAfv//6hAALdIAAAAAB+7//tQAAZkQAAAAAF7///+QAAAAAAAAAAX////sMAAAAAAAAAGP////5gAAIwAAAAAt///v/mACruwwAAABjt///9QBr//+cAAALf7///0gTf/v7kAAAd////+xGf/v/vcAAC7////6Eb7/7/5gAAT/////kRr/7//kAAB/////1QHf///mAAAa/////CAF7/yDAAAF7v///oAAGv5wAAABrv//7oEAAD39YAAAbe7v/oAAAAAq7+2Zzv3u/oEAAAAABd7/////6TAAAAAAAAA1d4dVMAAAAAAAAAAAAAFY3u2SAAAAAAAAAAPP/97/5AAAAAAAABr/7pIATeYAAAAAADz+/mAABM/WAAAAAC3//mAAK//v0gAAACv//6EAG////2AAAAj/79MAA+/v7fYAAAT///sQAG7+/v1QAAGv/v9gAAf//+/CAABu7//3AAAF3//UAAAH////cAAAAUcwAAABv//+5AAAAAAAAAAATe///lAAAAAAAAAAXf7///QAJonJQQAAB+7+vc9mvv///8IAAI/9ON7u/93v///2AAXtIZ//6zACz///0wA95I7/+hAAAt///7EE7+7//VAAABn///9QPP/v/+QAAAAs/v/3Aa/v//5QAAACv+//sRv////1AAAAG+7//RLP////YAAAAc///9GP////+AAAABzv/v0jzv///mAAAAHP///SGv////kAAAAb/v/9IC3///6AAAABz//+0gG////rEAAAG/7//DAI7//+wQAAAs7//qEAPe///SAAAC7+rvcAAb/v/+MAAAX87/1QAAb///9QAABv//7CAAA+///3AAAa//7mAAAAfu//4wAD3oz6EAAAAc///4EBv//6IAAAAAPv3N/Kz+/mAAAAAAAF//3v//7DAAAAAAAAA77/7uggAAAAAAAAAAAjRDAAAAAAAAXGAAbMogAAAAAAJBbrJ9///VAAAAAAfjTtz+7//+ogAAABrjLP/+//7/0gAAAF7BG///////9wAAAa+hK/7//////4EABN+QLP7v//////0xbv9gXe/v/u7////+/+5ATu7rlBA2zv//7voQTv5QAAAAATepXeMAPeYAAAAAAAABn4AAPcIAAAAAAAAE7CAAHMEAAAAAAABN5AAACeIAAAAAAAPOcAAABMMAAAAAABrqEAAAAAAAAAAAAY7CAAAAAAAAAAAABd1QAAAAAAAAAAAALPoQAAAAAAAAAAABz+UAAAAAAAAAAAAG/9EAAAAAAAAAAAAs/6AAAAAAAAAAAAB//2AAAAAAAAAAAAPv/0AAAAAAAAAAABr//kAAAAAAAAAAAF7v7CAAAAAAAAAAAJ7++yAAAAAAAAAAAt///CAAAAAAAAAABe///iAAAAAAAAAAGv/+z4EAAAAAAAAAPf///4AAAAAAAAAAj////3AAAAAAAAAD3v///1AAAAAAAAACv//+/5AAAAAAAAAAX//v/jAAAAAAAAABr/y//iAAAAAAAAABbf2N+xAAAAAAAAAABM//5AAAAAAAAAAAABaoEAAAAAAAAAAAAAAVeGMAAAAAAAAAAAA7////1hAAAAAAAAAp79lUWe/CAAAAAAADz+gQAAA6/UAAAAAATf1AAAAAAs+xAAAAAs75AAAAAACP+hAAAAfv5QAAAAAAPv5AAABN/vQAAAAAABz/kQAAfv/jAAAAAAAa/9MAAr/v+QAAAAAAGe/UAAPf//5QAAAAAAXf1QAG7v//1AAAAAAF7uYABN/+/++AAAAACO/TAALOnav+7XEAAAn/sQABv+vu/+/+pBAb/VAAAI7/3pn//v/qjeoQAABf6eis3//////DAAAAf//v/P///q///TAAAALf/+///8XP///jAAAAff3///l+////9wAABN/u///s//////0QAD3u1AN8////////QAG//pEAABSd/u///8IH//5gAAAAAq7////CG//uQAAAAAAH7///0izv+xAAAAAAAb///tId/+0gAAAAAABf///SLf/7EAAAAAAALeve0hz//RAAAAAAABvXjqEa//wgAAAAAAAJ+v9gCP/tIAAAAAAACf/+MAb//lAAAAAAABv++QABv/+hAAAAAABN7uQAAF3/1xAAAAABv/6AAAAY//+BAAAAOu/pEAAAACz/+zAABd/9UAAAAAAAXe/t3M79gQAAAAAAAAFJzd7scgAAAAAAAAAAAAABIAAAAAAAAAAAAEz/7aQQAAAAAAAAAX3//+/+ggAAAAAAAq7//GSN/+UAAAAAAr7/6hAALf/VAAAAAa7+6yAAAa//+AAAAH7/7pAAABr+/6EAAE3/7+cAAAbu//4gADz+7/wQAAAo7//4AAfu7++hAAAAPf/84wA+/+/4AAAAB////1AD7//vkAAAAb//6/gAX/6d9wAAAAb//v+hBv/f74AAAAPu7v/7EI/d7/0wAAAZ////0hr6rd+RAAAG7////SGvvr74AAAAfu///+IF/f//gAAABO7///4gX///+gAAABr//K/iBv/v7+IAAALO////YE7+7/+hAABd/v//4gLP///uQAAa/+///jAF7////oAE3////9IAf+///P7c397///0gAAOu7//v/sWv///CAAAASu7u7XEs7//8EAAAAAE0MAABr///oQAAAAAAAAAAPf//9gAAABMxAAAAA9///SAAAG//6RAAAE3v/5AAAE3+/+QAAAXf7fYAACv+//9QAAB+580gAAbv//7lAAAc789wAABu7//9IAAF3/+xAAABz+/+YAACzv/CAAAAA+/sMAACn//CAAAAAAPP2CBN///SAAAAAAADzv////+yAAAAAAAAAVm8ynUQAAAAAAABIQAAGd/6MAf//vcBv///407///9l///+9S7///wQfv7+QAF8yTAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAAF+75EAj///sS7///9T3///927///9z3v+t0wf//+cAAnyTAAAAEhAAAD3/kQAC3//4EAf//+wgG////2Aa/+vvUAT//vwgAG7/kQAAATIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA1IAAAXf/oEAfv/+5gPf7//7Fe///vsW7/7/+QGv7//5ABjt7/gAAACf9QAAAZ/CAAAB36EAAAPuQAAALOUAAAPfYAAALvgQAABLUAAAAAAAAAAAJRAAAAAAAs6AAAAAAp7+YAAAAW3/xQAAABrvxxAAAAXP6jAAAAPO/nEAAABt/qIAAAAH77IAAAAAB+/FAAAAAABd/bMAAAAAAp7+kgAAAAADnv1hAAAAAAXf6zAAAAAAK+/YEAAAAABM75AAAAAAADggAAAAAAFXdUMzMAG+ze3d7////u/lAFzv7u/////u7uoQACMAEjMgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADZnic3f7t3ekQCf/////v/////SACjLh3d1Roh3djAAQwAAAAAAAG/qMAAAAAACnf6iAAAAAAAp79UAAAAAAAXP2iAAAAAAAZ7+kgAAAAAAO+/DAAAAAAADz+gQAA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AAABrjAAAAAAAAG//v79cQAAAAAAPcIAAAAAAAAa/v///2AAAAAAG/5gAAAAAAAAfu////QAAAABbf79upgwAAAAO/7v///8QwSd///t7/3FAAW6v+7v/+///9JahTEAAAAAAAKt3K3t2610QyEAAAAAAAAAAAAAAAATEAAAAAAAJ4h1Z4m825uYh3VDEAAAAAAAAF7//////////////+7aUQAAAAAAIzR9/v/+/qMAFXvv//6yAAAAAAAAHP//7+6hAAABbu//7sIAAAAAAG7+/+/8IAAAAAB+/v/TAAAAAAHP///v/BAAAAAALf//6iAAAAABr////+cAAAAAAC3//u/kAAAAAqzv///9MAAAAAA9//3fsQAAAAAF////7SAAAAAAK/7v/6EAAAAABu////wgAAAAAATf///CAAAAAAbu///9MAAAAAAD3+//wQAAAAAs/v///oAAAAAAAt//3bEAAAAAG/////+AAAAAABnv/++AAAAAABzv///8EAAAAABN//7+cAAAAAAs/////SAAAAAAPf//5hAAAAAAXf7///sQAAAAAc//6yAAAAAAAC7////7M0ZUR87+/nEAAAAAAABN////////////7clAAAAAAAAAPv/////ty4ZEbO//1yAAAAAAAC3////9YAAAAAG////qMAAAAABO/u//7UAAAAAAPf///+MAAAAAfv/v//sQAAAAAAX////9IAAAAC7f///5AAAAAAABv////5EAAAAu///+/mAAAAAAAF/////5AAAAPv////0wAAAAAACP////9AAAAs/v/+/8IAAAAAAATv///fQAAAG+/+//6AAAAAAAAE7////3AAAAbv//7vgAAAAAAABO/v//9AAAAC7/7//7IAAAAAAAX////+MAAABu/////pAAAAAAAG7////iAAAAT/////5QAAAAAAKf/8r/sQAAAC7////9IAAAAAA9/v3//2AAAAA9/v///SAAAAAAPe7//9QAAAAAPf////oQAAAAAG3v//wwAAAAAI//////pzAAAVv+//+yAAAWiJnv///////ty97//v7mAAAAXv/+7///7c3KvM7u//2kAAAAABNFZAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAASAAAAABIAAAAAAAAAACjP//+BAAAb0gAAAAAAAAPO/oRGrvgQAb4gAAAAAAAZ//sgAAAY+hBd0gAAAAAAPf/+QAAAAAb7XPwwAAAAAE7//DAAAAAABO//wgAAAAA9//6AAAAAAAAF3v1AAAAALP//wgAAAAAAABv/0wAAABr//uoQAAAAAAAAGu5AAAAY7v/ukQAAAAAAAAB+0wAABu7///sQAAAAAAAAAs0wAAGv///+QAAAAAAAAAAb5AAAPf///tMAAAAAAAAAAa5gACv////tIAAAAAAAAAAH5wACz/7//8IAAAAAAAAAAG5wAF3+///8EAAAAAAAAAAE5wAJ7////6EAAAAAAAAAABYwAb/////6EAAAAAAAAAAAAAAc////75EAAAAAAAAAAAAAAu/////6EAAAAAAAAAAAAAAu/////nAAAAAAAAAAAAAAAt/v//74AAAAAAAAAAAAAAAc/+///7EAAAAAAAAAAARiAa/v/b/3AAAAAAAAAAAE36EJ/+/tvrEAAAAAAAAAAI/6EI//55/6EAAAAAAAAAAJ/oAG/67+78MAAAAAAAAAAH7VAC7c/+/+MAAAAAAAAAAE3UAAj+///ucAAAAAAAAAAE3SAAGv////sQAAAAAAAAAE6hAABu////0gAAAAAAAAAE5wAAAlr/7f5AAAAAAAAAAb4wAAAAG/zv+BAAAAAAAAA+gAAAAAAs+37mEAAAAAAALdIAAAAAACz///gAAAAAAC3lAAAAAAAAGP//swAAAABe9gAAAAAAAAADru//ys3N76IAAAAAAAAAAAADaJzdyrgwAAAABZuoibyq7+3dypiHeHQQAAAAAAAAAF/////+///+7/7////+yCAAAAAAAAADRErv/////pQSEAPe//6jAAAAAAAAAAAV3////7EAAAAATP/v1RAAAAAAAAAATf/v//cAAAAAAG7//+YAAAAAAAAAB+/v/+5wAAAAAACf7//VAAAAAAAAAH7u//7pEAAAAAACz/7/2SAAAAAAAACP////wgAAAAAABu//7voQAAAAAAAI////+yAAAAAAABv+/u/mAAAAAAAE3/7v/lAAAAAAAAGv/+//cAAAAAAAj+////oQAAAAAAAZ///t/kAAAAAAAs////6yAAAAAAAAf/+z3dUAAAAAAB3////9MAAAAAAACO/u3/5wAAAAAALf////wgAAAAAAAG7+7//pEAAAAAAb7///7TAAAAAAAAGv//7u0wAAAAAG3////oAAAAAAAAAI//3v+xAAAAABv+////kAAAAAAAAAXt7//9IAAAAAAt/+//+xAAAAAAAAA+7///4gAAAAABr+/+/9QAAAAAAAAJ/+/v/mEAAAAAGv////oQAAAAAAAAbv/+//6hAAAAAZ///u+xAAAAAAAABu/////FAAAAABr//+/7EAAAAAAAAH/////WAAAAAAGe7u//wgAAAAAAAAbv//3sIAAAAAAJ////+0EAAAAAAAGv//vPkQAAAAAAnu////4gAAAAAAAJ///v6QAAAAAAK/////sgAAAAAAACz+//+yAAAAAALf///99wAAAAAAAALf7v75AAAAAAAt7//njpAAAAAAAABe/+78QAAAAAAAPP/kr+0wAAAAAAAH7//+YAAAAAAAG/+n7//VAAAAAAABr///sgAAAAAAAFz9///5EAAAAAAAPP//sgAAAAAAAAGf////cAAAAAAACO//0wAAAAAAAAAa/v7/9wAAAAAABt//wgAAAAAAAAADz+7//4EAAAAABt/+kQAAAAAAAAE0v+6/+//XVDISfe/pEAAAAAAAAZ7//+7v/////////+1hAAAAAAAAABiodTIAAAAAABNFZTEAAAAAAAAAAAAAAAAAAAAAABIzRERERkRYYQA83f7e///u7u/////////v/7EDvd7+/+/v/+2oiHVFnP////sgAAAhXe7///sgAAAAAF3+//+yAAAAAb/////UAAAAAAA87//9MAAAAAfv/+77IAAAAAAAK///sQAAAABu/v7/0gAAAAAAAE3++xAAAAAH7v///SAAAACIAAB+/7EAAAABn/7+7/UAAAAd0QACz/sQAAAALe//2++AAAAC2xAAB+/BAAAAAZ/v6O/4AAAALpAAADz7EAAAAAn/xt/uMAAAA+kAAABesQAAAAG/7+//0wAAAD5wAAABzRAAAAAc/////YEAAAT3AAAALdIAAAAAn/7+//0gAACOcAAAAtsQAAAAPP7+7+1QAAA95QAAAAMwAAAAA97////nAAFt/6EAAAAAAAAAABn///7tu83e//oQAAAAAAAAAAGf/v////////+gAAAAAAAAAACO7//9/VA53+/7EAAAABEAAAAa/////ucAAs//sQAAABriAAAAGu/////CAAPf+xAAAAG+MAAAAI7///7nAAAF79IAAAAb4gAAAAb/////4gAAGf4wAAABv0AAAABf///u5gAAACzTAAAAHMEAAAAH//7//lAAAAGuQAAAAtsQAAABn93v/uYAAAAH5QAAAD6hAAAACO////4wAAAAjmAAAAXqEAAAAZ7v///UAAAAA2IAAAGvkAAAACzv7v/tQAAAAAAAAAA++xAAAACf/a3/1AAAAAAAAAAa/rEAAAAJ7O/+/SAAAAAAAAAH//0gAAAAfv/+/tMAAAAAAAAH//7mAAAAB+7+7voQAAAAAABL7//+cAAAA7/v//+hAAAAAlnf/v//5QAAA8///+/rZ4rM3/////7//kGO/u///+///////////+/v/uQu/u//7t7d3d3d3d3d/+7u/t1AAAAAAAAAAAAAAAAAABIQABAAAAAAAAAAAAAAABAAE0dmZjIzABnd7u7u7tzN3d7//u7///7u5gGN/t3v/////t3dzN7v/v///6EAAAAb/////6IQAAAG3f//7/sQAAABnv7//9QAAAAAADz///+RAAAAB9///v5QAAAAAABu///7EAAAAE3////4AAAAAAAAPv3/sQAAAATv////sQAAACUQAF///SAAAAAb///+/TAAAAb2AAGv/6EAAAAY7+/v79IAAACOMAAG7vkAAAABvv7//+0wAAAJ4wAALf+hAAAAAJ/+/v77EAABviAAAJ77EAAAAAju///+UAAAPdIAAAX/sQAAAABu//7/0gAACOwgAAAb+RAAAAAH7////SAAB+/BAAAAjpEAAAAAjuzP/8EABd/8EAAAA+gAAAAALf////sQBN/uwgAAAAAAAAAAAD3//v/t3+/v+xAAAAAAAAAAAALf//7+3v//78IAAAAAAAAAAABN7+/vwzSd//oQAAAAAAAAAAAD7////SAAfe6xAAAAAAAAAAAAPe////gAAE77EAAAAAAAAAAAAu/+7f0wAACOsQAAAAAAAAAAAZ/sv971AAAD3CAAAAAAAAAAAAf976z9IAAAHNIAAAAAAAAAAAB//67/wgAAAa4wAAAAAAAAAAAb/v//7TAAAAjkAAAAAAAAAAAAf/7v/7EAAAB/UAAAAAAAAAAATf3u//0wAAADowAAAAAAAAAAAq/v7//BAAAAAAAAAAAAAAAAABr////+MAAAAAAAAAAAAAAAAACP////wgAAAAAAAAAAAAAAAABc/+///BAAAAAAAAAAAAAAAAAu/v/939IAAAAAAAAAAAAAAAABrv/L///EEAAAAAAAAAAAAAACTf/+/+///t7/+QAAAAAAAWnf/////////+7u7FAAAAAAAC3+25iKh3d1VlRDAAAAAAAAAAAAAAAAAAAAJ6YxAAAAAAAAAAAAAAAAAAAAA8////5AAAAAeRAAAAAAAAAAADzuwwJZ79UAABvSAAAAAAAAAABN/WEAAAKO9wAC3UAAAAAAAAADvf5wAAAAABz2AI7TAAAAAAAAAr//sQAAAAAALfQ9/SAAAAAAAAG//+UAAAAAAABO3P/iAAAAAAABnv/8IAAAAAAAAI///SAAAAAAAb7/7mAAAAAAAAAC3//SAAAAAAB+///kAAAAAAAAABfv+xAAAAAALP//6xAAAAAAAAAAG/+xAAAAABjv/v/SAAAAAAAAAAB++xAAAAAF3/7v/CAAAAAAAAAAAs+QAAAAAc//7+/CAAAAAAAAAAAH6hAAAAAs///v5wAAAAAAAAAAAG6hAAAACe////1AAAAAAAAAAAAD1wAAAACO////0wAAAAAAAAAAAAEAAAAAGf////5QAAAAAAAAAAJDICNEMQTf//7/5QAAAAOKzdzP/v/v///kTf7+//4wAAAAb/7t/v7/7//ZhhLP////1QAAAAABAs///f/+ogAALf///v1QAAAAAAAb7//v/cYAAAK////+5gAAAAAAAa7u/+//UAAALP7///6AAAAAAAACz////lAAAAGv///++AAAAAAAACv/7//kAAAAGO//3/+hAAAAAAAY3+///UAAAABN7v//+xAAAAAAAt/v//70AAAAAs/v/v7ZUAAAAAAX3////1AAAAAH7e/v/+UAAAAAAC3/7//1AAAAAD3+///6EAAAAAAG3v7/7nAAAAAAj/+FfsIAAAAAAb/v///VAAAAAAG/cCvvkQAAAAAE39z/7lAAAAAABO/O//sQAAAAAH7v///1AAAAAAAE7/7v1gAAAABd7GW+/mAAAAAAABfv7+7TAAAALOgQAE3mAAAAAAAAAp3s38QAAW7pEAAAjmAAAAAAAAAATe//7Jnf1QAAAAb1AAAAAAAAAAADeIzv+nMAAAAAOkAAAAAAAAAAAAAAACEAAAAAAAAAAAAAAAACNFl1ZkMRAAAAABNonO39yYhmdqkgj//////////+3sEa7v/////v/////kBsyJz/2v////7bcU7+/////////shCAAAAAb/e////kgAAAkR77+3///+RAAAAAAABr/////oQAAAAAABfrf///TAAAAAAAACf/67/5QAAAAAAAC3s7v/oAAAAAAAAAK/q///iAAAAAAAAHP7///YAAAAAAAABzZ///+YAAAAAAAAK///74wAAAAAAAAHP////4gAAAAAAAAj93f7jAAAAAAAAAa5M/n3BAAAAAAAACP++/9IAAAAAAAAAn7/TfsEAAAAAAAAI6///4gAAAAAAAACP+2Xv4gAAAAAAAAn////SAAAAAAAAAZ6G/q/jAAAAAAAAG//8z8EAAAAAAAAAf1nrzvkAAAAAAAAa/Wf/0QAAAAAAAABvzr//4wAAAAAAAAnSbv+xAAAAAAAAAI/c///5AAAAAAAACebf/9IAAAAAAAABrs///+MAAAAAAAAJ////wQAAAAAAAABf/r/u5QI1Z3h2VFv///+xAAAAAAAAAF/M/f7u7f///////////9MAAAAAAAAAX/2P/v3LhkRERniN/f//9QAAAAAAAABe0i3/5gAAAAAAAAn//7/BAAAAAAAAAG/6v+/+MAAAAAAAG//b/4AAAAAAAAAAb////+UAAAAAAAAb7M/+gAAAAAAAAABv//+e5QAAAAAAABz//v+AAAAAAAAAAF7/5872AAAAAAAALP2+/5AAAAAAAAAAX/6//8IAAAAAAAA+2///cAAAAAAAAABO2f/f5wAAAAAAAC3//v9wAAAAAAAAAF7v7v/SAAAAAAAALf/a33AAAAAAAAAAjv////YAAAAAAAAtxDGfYAAAAAAAAAB+7///0gAAAAAAAC3jG/+yAAAAAAAAAF7//H3iAAAAAAAAP/ff/sIAAAAAAAAAfu/c/+MAAAAAAABe7/3/oQAAAAAAAAB///95+BAAAAAAAE7//4zkAAAAAAAAAI7/5T39IAAAAAAAfv/9SugAAAAAAAABr/6c3OoQAAAAAAPP/nXf/TAAAAAAAX7+xt+H7EESAAAUr/+zrvvf7uZUAEjN//3N//////+BW+//7v////////4hv////924h4iIiTHO7Jm87MyYh3d4dAATREQxAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIAAWi6FP/t3d3L7+7////+Ur//7u/v///u10QxAAABJI/////+YAAAAAAAAG7////7EAAAAAAAAD7////6EAAAAAAAADv/7//8EAAAAAAAAAX9///8EAAAAAAAAAT////7EAAAAAAAAAXu7//7EAAAAAAAAAf/z//5AAAAAAAAAAno3//3AAAAAAAAAAn////2AAAAAAAAAAn////6EAAAAAAAABv//v/6EAAAAAAAABrs7//9IAAAAAAAAAjv///pAAAAAAAAAAnu/+/5AAAAAAAAAAn/7v/5AAAAAAAAABv//3n4AAAAAAAAABz/xBjrEAAAAAAAACzqRkn7EAAAAAAAAB3s+0v4AAAAAAAAABz/k176EAAAAAAAAC3lf//3EQAAAAAAAB3Lyt///SAAAAAAABv+bP//9gAAAAAAACzo3/nvYAAAAAAAABz+/Dn9IAAAAAAAABv/pd/+QAAAAAAAACznb8nuQAAAAAAAABzs54/+UAAAAAAAABv8ff3+MAAAAAAAAb/q67/+cAAAAAAABv7/ef7uYAAAAAACfe77nei/+1RDADzv////////////gCrKdEQyAjEkZleYQAAAAAAAAAAAAAAAJFYgAAAE7/7u//7d7u7u//sQAABd7d3v/+7+/+3IdiAAAAAAAAGv////+yAAAAAAAAAAAALP/H7/5AAAAAAAAAAAAAnqn//oEAAAAAAAAAAAAJ/cSP4wAAAAAAAAAAAACfkW7/kQAAAAAAAAAAABrkjv/4AAAAAAAAAAAAAb/v3P9AAAAAAAAAAAAAHf55//UAAAAAAAAAAAAD7Fz//lAAAAAAAAAAAAA+nf//9xAAAAAAAAAAAAT/++/P5AAAAAAAAAAAAF/q/+/nAAAAAAAAAAAAB+nv//+BAAAAAAAAAAAAf////+sQAAAAAAAAAAAJ7v/q72AAAAAAAAAAAAB//3f/+AAAAAAAAAAAACz+af//gAAAAAAAAAAAAt5u///rEAAAAAAAAAAAGv////+hAAAAAAAAAAABv9/+3/pAAAAAABZ0EAAJ//m///cAAAAAK+/sMACO2N/t9wAAAAAs//7+MAjq/VjuQAAAABn//974AH/9Sv7iAAAABN/v//+xB/g8//0wAAAAfv////0Qf779z8EAAAAG7v//z7EG7+qf+hAAAABO//1t5QGv1q//cAAAAAHP/+/6EAf43//TAAAAAAbsi6QAAI/v/tYAAAAAACz4AAAAHP7v0wAAAAAAAD3pEAJa7u6BAAAAAAAAAE7/7u7//VAAAAAAAAAAACne//7XIAAAAAAAAAAAAAE3dBAAAAAAAAAAAAJDEAASMSMhNprMUAAAAUZ3dURFEABO//7u7/7u7////7Eu/u7////u/lAAA3eM7u///+/YMBMQGO/v/9/+7aYQAAAAABv//u/9QAAAAAAAKv///DAAAAAAAAAG/////4AAAAAAAAjv79QAAAAAAAAAA+////wgAAAAAAAH7uogAAAAAAAAAALvy//9IAAAAAAAGv6BAAAAAAAAAAAE78///iAAAAAAACzqEAAAAAAAAAAALf////4gAAAAAAK/oQAAAAAAAAAAABj////+MAAAAAAZ+RAAAAAAAAAAAAAC3///7kAAAAAD36EAAAAAAAAAAAAAAt///t9QAAAAXucQAAAAAAAAAAAAAAPv3///YAAABu5QAAAAAAAAAAAAAAAC7///74AAAF/4AAAAAAAAAAAAAAAABf////+gAATv/nEAAAAAAAAAAAAAAG7//nr/gAA97//BAAAAAAAAAAAAAABM7qnf/3ADz///+RAAAAAAAAAAAAAAHfm///+QPf3v7/wQAAAAAAAAAAAAAAb//P//lM/v/v7vYAAAAAAAAAAAAAAF/v///+/////v/9IAAAAAAAAAAAAABf////39i//Z7f/3AAAAAAAAAAAAAAb+/9jvxAb/7////TAAAAAAAAAAAAAG//ld/pEAfv/e//+QAAAAAAAAAAAACO2M/M9gACnsz//+5gAAAAAAAAAAAAj97q2/UAAAr+/9//wgAAAAAAAAAAAE75r9r0AAAF//lN/+gAAAAAAAAAAAB/zfq95QAAAb6Cv//usgAAAAAAAAAAPv2O//QAAABv/878/8IAAAAAAAAAAC6r/+/1AAAALf/6Sv73AAAAAAAAAAAu/8//9gAAAAf/mO3f/SAAAAAAAAAAPez///QAAAAC3++o/+5gAAAAAAAAAC3////1AAAAAI7u/+//wgAAAAAAAAGe7///5AAAAAAs/r3///YAAAAAAAA9/////+UAAAAAX//////9QAAAAAABn+7/7v/+YAAAABn+///+38EAAAAErv/v///v78ZUECne///+nt78ZEIE3v/u/////////jA97/7v///u///9Ir3u3LmGandkVkIAAjMTRHiIm8zblRABVWVlQyAAAAAAAjIAAAAAAAAAAAn////+/u7t3+3/+xAAAAAAAAAAAniK7////+7v3ahyAAAAAAAAAAAAAAB+//////y3AAAAAAAAAAAAAAAAABv+/73+7+UAAAAAAAAAAAAAAAAAAs+57/7lAAAAAAAAAAAAAAAAAAACzu/c/ukQAAAAAAAAAAAAAAAAAAHP+t/+/TAAAAAAAAAAAAAAAAAAAd/P//7VAAAAAAAAAAAAAAAAAAAC3/++/8IAAAAAAAAAAAAAAAAAAAPeye/+wwAAAAAAAAAAAAAAAAAAA+vf7++hAAAAAAAAAAAAAAAAAAAE7/rv77EAAAAAAAAAAAAAAAAAAAXtvv/+9wAAAAAAAAAAAAAAAAAABf//7//TAAAAAAAAAAAAAAAAAAAE7///78IAAAAAAAAAAAAAAAAAAAPf7P//sQAAAAAAAAAAAAAAAAAABO7P///CAAAAAAAAAAAAAAAAAAAE3///7rEAAAAAAAAAAAAAAAAAAAn+/q7/sQAAAAAAAAAAABAAAAAACO/Z+06xAAAAAAAAAAAC2AAAAAA+/u+BPqEAAAAAAAAAAAPqEAAAAAbv5hS+oQAAAAAAAAAAA+kAAAAALP79r++hAAAAAAAAAAAF9wAAAAAF3////4AAAAAAAAAAABrmAAAAAAju////YAAAAAAAAAAALOYAAAAAGv7//v+QAAAAAAAAAABO+hAAAAACzv927nAAAAAAAAAAAc/6EAAAAAG/+7/v0wAAAAAAAAAE7/sQAAAAAs7e/+5gAAAAAAAAACz/+yAAAAABv////lAAAAAAAAABjv/9QAAAAATe///ukAAAAAAAAAjv7/wgAAAALP7/7e/TAAAAAAAAPP783kAAAAAr7+rvzuQAAAAAAAXv/+/tMAAAN77rnvzv/UAAAAADnu/8v+5Qbf//////////7aqImt//7v/+/kGd7KiJm5aIi97////t3c3d3u7qECVDIAAAAAAAAAAAAAAAAAATRXZZuJiFED7//+7u7u7ugAAAAAAAAAjv////////9gBL/u/v7v//+RAAAAAAAABu///u/+p2ViAAAAbf//7v/8EAAAAAAAAa/+////sQAAAAAAAH7/7e//5QAAAAAAACz+///t+RAAAAAAAAG/7////mAAAAAAAAX///7P/+MAAAAAAAAG7d////wQAAAAAAGv7+rP//gAAAAAAAAAPqr////TAAAAAABO//3/775gAAAAAAAAAtx+3P/+QAAAAAAG9l7//9r1AAAAAAAAAC3H7///+QAAAAABriTv///vUAAAAAAAAALdOv7//7EAAAAALrEt/73/9QAAAAAAAAAuso7//+5gAAAACPUD7q7//2AAAAAAAAAD6xbv///pEAAAAK4gG////+YAAAAAAAAALcEZ/u//5QAAAC7BAs7////SAAAAAAAAAt0gTe///1AAAAPoABv////mAAAAAAAAABzSAb////kAAACeQATu///+QAAAAAAAAAG+MAj////iAAAc0QAu////9AAAAAAAAAAa5ABe///+MAAC6hAC3v///jAAAAAAAAAAnkAE7///+AAAb2AALf///tQAAAAAAAAACeQAX//+3tIAGuMABO7v//0gAAAAAAAAAH5QAq/t//5QA+sQAC7+7v/SAAAAAAAAAAfnAAj////7EG9gAAXt///sIAAAAAAAAABfcAAo////6SrjAAA+///+0gAAAAAAAAAE6QAAbv///8TcEAACzv+++xAAAAAAAAAATqEAAb////6vgAAALrZs/8IAAAAAAAAABOsQAAbv////9AAAA+c67foQAAAAAAAAAE2xAAA9////+xAAAD7Ouv/TAAAAAAAAAAPdIAABr////4AAAATua//4AAAAAAAAAAAs0gAAGP/+/+QAAABerPvvgAAAAAAAAAABzTAAAAn9//wQAAAG/93/5wAAAAAAAAAAG+UAAAA+/+9gAAAAjtv//mAAAAAAAAAAAb5QAAABvnrkAAAABv/O//cAAAAAAAAAACznAAAABfjsEAAAAr7N/P9wAAAAAAAAAAXfoQAAAC3/gAAAAD7////4AAAAAAAAAATf/pEAAACf1AAAAALO/3SfwhACVRAUaIvf//7M3DAD3CABNHvf////7+7v//QD7////u7+7sMAHMEATv/t7v/u7u3dynMABXdTIyIAEgAAABEAAWdTEAABEAAAAAAAAkRGZFVEMQAAAAAAfduIicuauImBHP///////CAAAAAAnu/////////TA4vv/u//75EAAAAAACW/7///6FMQAAAp////7fcAAAAAAAAs//77EAAAAAAAn////t4wAAAAAAAG3+/CAAAAAAAAXv///v/BAAAAAAACv/+xAAAAAAAAGv/////7EAAAAAAAGv+hAAAAAAAAB+/////+UAAAAAAACP+QAAAAAAAAB+///e/+6iAAAAAABO+gAAAAAAAABv/v/////4AAAAAAAu+QAAAAAAAABP+G7/3//sIAAAAAAt+gAAAAAAAAA/9xj/////wgAAAAAc+hAAAAAAAAA+9wTv////+hAAAAAJ+hAAAAAAAAA++QLP///+/mAAAAAG6hAAAAAAAAA++AGp3v///8IAAAAF6hAAAAAAAAA95QACnv////cAAAAF6RAAAAAAAAA95gAABt7///4wAAAE6QAAAAAAAAA85gAAAa/////kAAAE6hAAAAAAAAA85wAAABr////8IAAD6QAAAAAAAAA91QAAABr+////oQAD6QAAAAAAAAAt0wAAAAGv/83/+AAD6QAAAAAAAAAswgAAAAAq/u///lAE6QAAAAAAAAAtwQAAAAAF3////9MF6AAAAAAAAAAtwQAAAAAAju////+H5wAAAAAAAAAtwQAAAAAABv///v+m6AAAAAAAAAAtwQAAAAAAAa/9r//+6xAAAAAAAAAtwgAAAAAAACv8/////CAAAAAAAAAtwgAAAAAAAALP6//v+xAAAAAAAAA90gAAAAAAAABe7+zv+xAAAAAAAABO5wAAAAAAAAAb/a///BAAAAAAAABv/SAAAAAAAAACnv/u/RAAAAAAAACf/0AAAAAAAAAAGf/v+xAAAAAAAAK/77EAAAAAAAAAAZ7/+xAAAAAAAAbf7+kQAAAAAAAAACz/+xAAAAATRZ3//u/JQAAAAAAAAALP+xAAAAb////u7/7vwQAAAAAAAAA++QAAAAKYiGQzIVQlMAAAAAAAAAAF6AAAAAAAAAAAAAAAATV2QQAAAAAAAAAAAAAAAAAAS97//9tQAAAAAAAAAAAAAAAUvv/u7O//+BAAAAAAAAAAAAKO/+2iAAPe/v6jAAAAAAAAABn/79+hAAAG3+//1RAAAAAAAAj//v/TAAAAGv///voQAAAAABjv///WAAAAAD3//+7XIAAAAAfv///nAAAAAAGe///v9wAAAAPP7/3sIAAAAAAD3+d57jAAAACP78z+YAAAAAAAGfuf//oQAAA+//3+5wAAAAAAAC7////5AAAZ7qS/+yAAAAAAAAK//7v/cAAD7tfP7qEAAAAAAAAZ/q///kAAf3v//uoQAAAAAAAF773//+MAHOz//+wgAAAAAAAAKP////9gAu////+AAAAAAAAAAC7////6ED6c///2AAAAAAAAAAG////e0gb///yfUAAAAAAAAAAb////+RB///hv9QAAAAAAAAABz/vP/3AZ/6bf/qEAAAAAAAAALerv2vgG7pTP/+gAAAAAAAAAAu///d+RG+I97v9QAAAAAAAAAC75n//TAG6O5s/2AAAAAAAAAAPv///9MAT/ht//0gAAAAAAAABO////oQAt7P//7lAAAAAAAAAF////5wABv/7//+MAAAAAAAAAj9v//TAACO////5QAAAAAAAAG/3//7EAAE7////TAAAAAAAAAt///+YAAALf///+QAAAAAAAAD7///4gAAAJ//185QAAAAAAAAfv//+hAAAATv/r/7EAAAAAAAHP///TAAAAAF7/6N5AAAAAAAA9///mAAAAAABv/Y76EAAAAAAa///7EAAAAAAAXu6b+BAAAAAF3//8IAAAAAAAAF///vgQAAADz+/7IAAAAAAAAAA8/838QQAp7//6EAAAAAAAAAAAGe///uuu///DAAAAAAAAAAAAAAI43+///+1xAAAAAAAAAAAAAAAAAAOe77MAAAAAAAAABN7e/+3d7d7+7u3buoUxAAAAAAbe3u7+/+/u3/7//////9cQAAAAIwAH7/////5UVXnf//7/6hAAAAAAAZ7/zv/6EAAAf/////+hAAAAAAB+7v3/+RAAAE7//+//+AAAAAAATv+t++0wAAAATv////9QAAAAAE7K/+75EAAAAC3////+wQAAAAAu/8bP+QAAAAAY7/////QAAAAAfsW//+kQAAAAb//////2AAAAAa+6/+/5AAAAAD7+3///9wAAAAAc////+hAAAAAY3v//xecAAAAALez///kAAAAAAI/v/9bsIAAAAC3////nAAAAAABO//3+/CAAAAA93f///lAAAAAAX////9MAAAAALf////oQAAAAAH////+xAAAAAC7////7EAAAAAHP////UAAAAAA+//zv9gAAAAAE7//v/BAAAAAALv+t//kQAAABbf//79QAAAAAAF7r7f/1AAABjf///+owAAAAAABO/q6p/ty7ze7+7u1hAAAAAAAALf/VBP7u/+7v/tlAAAAAAAAAAD73Fc70ABMQEiAAAAAAAAAAAACftL//9gAAAAAAAAAAAAAAAAAAbv////YAAAAAAAAAAAAAAAAAAD3v///mAAAAAAAAAAAAAAAAAAA+////9AAAAAAAAAAAAAAAAAAALv////UAAAAAAAAAAAAAAAAAAD7////0AAAAAAAAAAAAAAAAAABO///+5AAAAAAAAAAAAAAAAAAAPd3//+IAAAAAAAAAAAAAAAAAAC3////iAAAAAAAAAAAAAAAAAABN///r4wAAAAAAAAAAAAAAAAAAXu////QAAAAAAAAAAAAAAAAAAH/////4EAAAAAAAAAAAAAAkR73u/+7v/8iHdRAAAAAAAAAD7//u7///7/7v///jAAAAAAAAAYmFREREMQAAIxI0UQAAAAAAAAAAAAAAAAAAAkeHQQAAAAAAAAAAAAAAAAAAW97///6kAAAAAAAAAAAAAAABbP/tto3v/8QAAAAAAAAAAAAAKv/8YQABXv//9gAAAAAAAAAABt/u6AAAABr+//+RAAAAAAAAAF3u/qMAAAAb//+e+RAAAAAAAAfv//xAAAAAPf/v///boQAAAAB+//79QAAAABn/7////6EAAAAD7+//wwAAAAACTO/mfv/BAAAAGv/9/iAAAAAAAALdWv//oAAAAG7quM+AAAAAAAABvs///+MAAACviv/8EAAAAAAAAH/////6IAAC3r///BAAAAAAAABf/////UAABe////oQAAAAAAAALf7v//sQAAn////7EAAAAAAAAB3/7//9IAAc////6xAAAAAAAAAb7e///2AALf7/7PsQAAAAAAAACf7//8/SAG//vv/9IAAAAAAAAAn+////oQTf+5//+hAAAAAAAAAH7f7v/5ADz//u//sQAAAAAAAAB//s7/+QAD/////8EAAAAAAAAAf7z///oAAu////+xAAAAAAAAAG/f7v/8IALe/v//0gAAAAAAAAGO/t//6RAAn+///9IAAAAAAAAF7r3///MAAG7f///SAAAAAAAABu/////SAAA+////9wAAAAAAAAB+7v/fwgAAHN///vgAAAAAAAABn//63mAAABr////6EAAkZSAAAJ/9jvwgAAAH////+hAG7//qMALOtt/3AAAABu////4xr/mN/+YC24//wQAAAAGu7//+Ju+AGu/+Rf3//TAAAAAATf/f37r+MAfu/9zv7+QAAAAAAALf/+7u/RAs////7/9gAAAAAAAAK/xL//4gGe///u/UAAAAAAAAAAF//+3+gAPf/+yoIAAASSAAAAAAA8/b79Un/9/+UAAAAs5wAAAAAAAX7//+7+///oAAAAPPsQAAAAAAABWc7/7///+xAAACz7EAAAAAAAAAAAAa////2BAAAr+xAAAAAAAAAAAAGv///u2RAAGvoQAAAAAAAAAAABv////+0gABrnAAAAAAAAAAAAAZ////7+5wAt0wAAAAAAAAAAAAAs7////+lZ74AAAAAAAAAAAAAACP7+53/v//4gAAAAAAAAAAAAAAGv/Zpe/t/kAAAAAAAAAAAAAAAAF9/9jqnrEAAAAAAAAAAAAAAAAAAo3//+YQAAAAAAAAAAAAAAAAAAAAIzEAAAAAAAAAAAAAAAAAAAACIxAAAAAAAAAAA+7d7+3u//7e/////upiAAAAAAAAK93/7s7////tqYrO///8lAAAAAAAAAAX/////9IAAAAr////9gAAAAAAAAB//+z//4AAAALf///d9AAAAAAAABnfyf//sQAAAAK//+rv5QAAAAAAABv////+QAAAAAPf//+uwQAAAAAAAa/u//+xAAAAAD3//c/+UAAAAAAACf////oQAAAAAZ//Wv35AAAAAAACr/3br9IAAAAATuld+K+hAAAAAACP+8RM/UAAAAAAXs/Uv/gAAAAAAAKP/J/+6QAAAAAF7+nv73AAAAAAAAf63//8IAAAAALOrP//4wAAAAAAAI/////iAAAAAD7u//vqEAAAAAAACP/v//kAAAAAB+///uwgAAAAAAABr////5AAAAACz/7+/jAAAAAAAAAb////+gAAAAPP7+77MAAAAAAAAAHP///vtDATe9797togAAAAAAAAAC3/7////+////7+ggAAAAAAAAAAAu/u//+2nM253u/+gQAAAAAAAAAAPe///f9QAAAC3//ukQAAAAAAAAAD7////5EAAAAZ///voQAAAAAAAABv/////CAAAAHO///9QAAAAAAAAAf/////oQAAABjf//7mAAAAAAAAAE7u7v/8EAAAAD3///+QAAAAAAAABP////6AAAAAAc////oQAAAAAAAAPv3v/vUAAAAAG+7//7EAAAAAAAAD7////2AAAAABv97/+xAAAAAAAAAt/+/u6AAAAAAb/f//wSzUAAAAAALv7+//cAAAAACf///8Jd+hAAAAAC3/7//7EAAAAAf83//SXfkAAAAAAs/p7/+AAAAAAF7/7v4zz5EAAAAAbrn///cAAAAAAu/u/+g95gAAAAAZ7/7//5AAAAAAG////urcIAAAA43/yP1+/lAAAAAATe///u+RAGvf7/7//7z//9uYhBAAXfy+/7EAG/7u7e/u/////u//4wAAXv/9ogAAAhAAAAEiEAAjEAAAAAAAJohAAAAAAAAAACMyAAAAABUgAAAAAABb7u/togAABOsQAAAAA77tzM3f1QABrpAAAAAZ79oQAAF+/DKu5wAAAAfvwgAAAAAa/u/+cAAAAb/UAAAAAAAG7/74AAAAXfwgAAAAAAAb/++xAAAZ/9EAAAAAAAA8/vwQAATv/jAAAAAAAABt/8IAAH///UAAAAAAAACO7SAACv/f+iAAAAAAAATv4gABz////EAAAAAAAAftMAA97u///7MAAAAAACyxAALPvf////pCAAAAAAAAABr////////8dBAAAAAAAC3//////v7v/+l4YQAAAa////////7//v/9IAAAX//////t/v//nf78IAACvv7v/+n///6+///6EAA93//+////6c////70AAAE2J/v/v+27////u+hAALGAAbJ3v7///////0gAC3BAAAASu7/////7/UAAs5gAAAAG//v////77EATekQAAACqEz+/////BAH7/UAAAAAABz//v//0gHP/jAAAAAAACr/7//9IBn/9gAAAAAAACbP/4rRAH/foQAAAAAAAAJ///0gG//+UQAAAAAAAAjv76EBnsrtQAAAAAAAAF7/+AAZ///CAAAAAAAAAZ/+UAG/zv+BAAAAAAAALP/TAAj//e9wAAAAAAAa/9QAAE79MZ/CAAAAAATesgAAAtwgAF7qUQACbf+BAAAAGlAAAFz//t7/+zAAAAAAAAAAAAFYnMlRAAAAAAAAAxI0MiMhABVWaXVZndl4UACe7u7f7v////////////7+/jAI/+7u/++679///8Ra7////+YAb//+/+YAHP3P//oQB+///v6ABf3f77IAAc/////BAAbv///rEH/u/8IAABr////+IAA77/7ucBr//vUAAAHP6+/v4wAABt7/9AK//P0gAAAc/v/+/jAAACz+/nAG//9wAAAF/////+MAAACf7/QAft/SAAAALO7v/d4wAAADz/9QB+z5AAAAAt/////jAAAAB+/kAJ6+QAAAAAn////+IAAAAF7/UAn90QAAAACP///v4gAAAALf4wB//BAAAAAJ/8///jAAAAAb/iAI/2AAAAAAf////+MAAAAAj+IAf/QAAAAAGv7//s5AAAAABOwQBNkQAAAAAF7//p3nAAAAABzBAAAAAAAAAAn+/3z+IAAAAAAiAAAAAAAAAABv/mrN4gAAAAAAAAAAAAAAAAAD7m26/SAAAAAAAAAAAAAAAAAATqE0nuIAAAAAAAAAAAAAAAAABOcr//0wAAAAAAAAAAAAAAAAAZ+t//7CAAAAAAAAAAAAAAAAABf4v//6EAAAAAAAAAAAAAAAAAA+/v//wQAAAAAAAAAAAAAAAAAD7////jAAAAAAAAAAAAAAAAAAXu///5EAAAAAAAAAAAAAAAAAAt/u/v5AAAAAAAAAAAAAAAAAAF7u//+hAAAAAAAAAAAAAAAAAAPv///8EAAAAAAAAAAAAAAAAAA+///ewgAAAAAAAAAAAAAAAAAJ/f7//RAAAAAAAAAAAAAAAAAAn+/v/8EAAAAAAAAAAAAAAAAAGv////wQAAAAAAAAAAAAAAAAKv7////5UgAAAAAAAAAAA73e7v7///v//+/9cAAAAAAAAa7u7u7u/////u7/5wAAAAAAAAAAAAACNERERERWdRAAAAAAIzEjIAATZmiJqCABVSNEZmRFZkAa7v/+7u7v/////mAI//////7//9IH/s7u/v7//uyIikADe97v///dtzAAAABO/////8IAAAAAAAPe/vwwAAAAAAAb/////lAAAAAAAAB976EAAAAAAAAK/7RJ7UAAAAAAAAAb/kAAAAAAAAAb9gLP/kAAAAAAAAAH7CAAAAAAAABf0kz/7UAAAAAAAAAD3SAAAAAAAAAb/f/M7TAAAAAAAAABvkAAAAAAAAAK//rP/iAAAAAAAAAAfmAAAAAAAAAK/lvv/SAAAAAAAAAAToAAAAAAAAAK6Kr//kAAAAAAAAAAPqEAAAAAAAAH2P///mAAAAAAAAAALrEAAAAAAAAJ/////jAAAAAAAAAALcEAAAAAAAAI/////kAAAAAAAAAALMIAAAAAAAAG7+z//jAAAAAAAAAALNIAAAAAAAAG7v///nAAAAAAAAAALNIAAAAAAAAD7////kAAAAAAAAAAG9IAAAAAAAAF7/+t/iAAAAAAAAAAG+MAAAAAAAAE/8vv/CAAAAAAAAAAG+MAAAAAAAAa/I7//kAAAAAAAAAAG9IAAAAAAAA+/P///jAAAAAAAAAAG9IAAAAAAAAH/////SAAAAAAAAAAG9IAAAAAAAAG/////jAAAAAAAAAAHNEAAAAAAAAG7////BAAAAAAAAAALcEAAAAAAAAJ/////BAAAAAAAAAALbEAAAAAAAAJ/+7//SAAAAAAAAAAPqEAAAAAAAAK////7SAAAAAAAAAATpEAAAAAAAAI/////jAAAAAAAAAAboAAAAAAAAAD7////0AAAAAAAAABrmAAAAAAAAABz+///lAAAAAAAAAE3TAAAAAAAAAAb////3AAAAAAAAA86AAAAAAAAAAAHPze/7EAAAAAAAK+wwAAAAAAAAAAAs++7ukQAAAAADz9UAAAAAAAAAAAAC3////VAAABS+/GEAAAAAAAAAAAAABM/u/+3d3u/9YAAAAAAAAAAAAAAAACrd/+///dtAAAAAAAAAAAAAAAAAAAABWKzKgwAAAAAAAAAABKlkQzEAAAJHZDEAanQyExEjMxCP////////7v//sQn///7u7/7tIDRY7////+/thoQAFL/v////7GAAAAX9QSju5wAAAAAAbf/u/9UAAAAAG+UZ//wQAAAAAAAs/+6yAAAAAACPp9//4gAAAAAAAG/+cAAAAAAAA+////9gAAAAAAAF/4AAAAAAAAA97///+hAAAAAAAF7SAAAAAAAAAs///+/TAAAAAAAH6QAAAAAAAAAF7////5AAAAAAAb4wAAAAAAAAAI7v7//7EAAAAAA+sQAAAAAAAAAC3////+QAAAAABfcAAAAAAAAAABr7z///cAAAAAG+MAAAAAAAAAAAfu////sQAAAAPsEAAAAAAAAAAAfv////9wAAAAboAAAAAAAAAAAABf////+xAAABvjAAAAAAAAAAAAAb/////1AAAC3SAAAAAAAAAAAAAF7////7EAAF6hAAAAAAAAAAAAAC7//v7+QAAJ5AAAAAAAAAAAAAAD7v///vgAAt0gAAAAAAAAAAAAACr/////wQBekQAAAAAAAAAAAAAAPv////5AGuYAAAAAAAAAAAAAAACf///+5gLcIAAAAAAAAAAAAAAAA+//7/+ybpAAAAAAAAAAAAAAAABu/v///6vmAAAAAAAAAAAAAAAACP//7/7/7TAAAAAAAAAAAAAAAAAE/f//7f+xAAAAAAAAAAAAAAAAACz//9/+6AAAAAAAAAAAAAAAAAAAn/zP//4wAAAAAAAAAAAAAAAAAALf///+sQAAAAAAAAAAAAAAAAAAGv7f/9UAAAAAAAAAAAAAAAAAAABf7//9IAAAAAAAAAAAAAAAAAAAA+///5AAAAAAAAAAAAAAAAAAAAAs6/zjAAAAAAAAAAAAAAAAAAAAAI//7BAAAAAAAAAAAAAAAAAAAAAC3r9wAAAAAAAAAAAAAAAAAAAAAAb/4wAAAAAAAAAAAAAAAAAAAAAAGvsQAAAAAAAAAAAAAAAAAAAAAAAWMAAAAAAAAAAAAAAAAAIQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAK93c7t7d3N/JMAJnQAAjAAE1YgA6mbu5dDJFIs7u///+//7/+xG//u/u7u/u/+Qa/////+7/+QARf//+//79UwAEze//3//+3aUQKc3/7/7/+yAAAX7////+QAAAAATv////oQAAAABN////gQAAAACP///+wgAAAAAa///+/CAAAAAAGv/9cQAAAAAD7////SAAAAAAXu///8IAAAAAAb/vkQAAAAAALe//zPQAAAAAAc////5QAAAAAAn/0gAAAAAAAF////+hAAAAAAbv///pAAAAAABP9AAAAAAAAAHP///+MAAAAAA9////sQAAAAAF+xAAAAAAAAAJ////9gAAAAABr5n//SAAAAAAjlAAAAAAAAAC3v///7EAAAAACf///+UAAAAAHcEAAAAAAAAAKv/v//4wAAAAAt/v//5wAAAABfcAAAAAAAAAABv///7nEAAAAF//7+/6EAAAAb4wAAAAAAAAAAB+//ye+AAAAAjr/v//sgAAAC6xAAAAAAAAAAAC3rjv/SAAAAHNbv///jAAAAX3AAAAAAAAAAAAGtn///YAAAA+os7/7PgAAACeMAAAAAAAAAAAAF7/+8+xAAAI9hv9///jAAAdwQAAAAAAAAAAAALf+c/+MAABziB+//7vkQAE+AAAAAAAAAAAAAAI/O//+AAAToAE7///+xAAjjAAAAAAAAAAAAAALv///+MAGuMALv///+QAHNIAAAAAAAAAAAAAAH////+AAdwQAt7v//9gA+sQAAAAAAAAAAAAAAPv/77tIF9wAAn//+/8EG9gAAAAAAAAAAAAAAAc/u//5An0AABN////0hvjAAAAAAAAAAAAAAAAj////5HOIAABv////2LrEAAAAAAAAAAAAAAABe////6voAAABe////x+gAAAAAAAAAAAAAAAABz/7P//9gAAABz////+5QAAAAAAAAAAAAAAAACP7////DAAAACf/////TAAAAAAAAAAAAAAAAAH/////6EAAAAF7///77IAAAAAAAAAAAAAAAAALO///+YAAAAALf///+YAAAAAAAAAAAAAAAAAAG7v//4wAAAAAb////5QAAAAAAAAAAAAAAAAAAbv//7iAAAAAAXv7v7TAAAAAAAAAAAAAAAAAAAa///9IAAAAABN3O/5EAAAAAAAAAAAAAAAAAAAXv//wQAAAAABv/7uYAAAAAAAAAAAAAAAAAAAAt/9+QAAAAAABu7/0QAAAAAAAAAAAAAAAAAAAAj/zoAAAAAAAC3Z+xAAAAAAAAAAAAAAAAAAAAAs7+QAAAAAAAG//3AAAAAAAAAAAAAAAAAAAAABr+kQAAAAAAAE3+gAAAAAAAAAAAAAAAAAAAAAAjMQAAAAAAAAAjIAAAAAAAAAAAFGRYiId3iLl4m2AAbN3Kma+4m6MAPv//////////7qEC3//u//////gAATRFzv7////YIAAAE1z//+/YQSEAAAAAjv7f///SAAAAAATe//oQAAAAAAAAb//////SAAAAAAG//7IAAAAAAAAAEm/////6EAAAAALP/DAAAAAAAAAAABv/////gAAAAAPf1AAAAAAAAAAAABn/7v//YAAAABn9YAAAAAAAAAAAAAf/////+hAAAE3UAAAAAAAAAAAAAAAZ/7rP/UAABd6BAAAAAAAAAAAAAAAG/9///9MAPPoQAAAAAAAAAAAAAAAY//////gSz8IAAAAAAAAAAAAAAAAAb////+1K/UAAAAAAAAAAAAAAAAAAPf7v///t5gAAAAAAAAAAAAAAAAAAXf/v////wgAAAAAAAAAAAAAAAAAAAG7e/L78MAAAAAAAAAAAAAAAAAAAABr/rH3/wgAAAAAAAAAAAAAAAAAAAAPrvd//5gAAAAAAAAAAAAAAAAAAAACP/v//+QAAAAAAAAAAAAAAAAAAAAAt/v/r7jAAAAAAAAAAAAAAAAAAAAAG7/c9/8MAAAAAAAAAAAAAAAAAAAAt/mFv//4gAAAAAAAAAAAAAAAAAAGv/+v///0wAAAAAAAAAAAAAAAAAAj5Jv7f//5iAAAAAAAAAAAAAAAAAD7SA8//7//uMAAAAAAAAAAAAAAAAs9QADz+/+/7IAAAAAAAAAAAAAAALPgQAAb///7+gAAAAAAAAAAAAAAAf7EAAACf////cAAAAAAAAAAAAAAE7iAAAAAs/+3/0gAAAAAAAAAAAAAb9QAAAAAG7L//+hAAAAAAAAAAAAK/wgAAAAABzv///UAAAAAAAAAAADz/sQAAAAAAb//+/6EAAAAAAAAAGN//wgAAAAAAHP/+//kQAAAAAAADv/7/5wAAAAAAGv//7/9gAAAAABOd/v/v/rYxAAAAGv79vqz6MAAAGN7/////////sQbN7v/87//+7dzGGdybqIhkRleIQAjv7/7v///e7d/2AAAAAAAAAAAAAAAhEzEAECACEAEQAhABMjRDNDJFRVQgAFQAABIiI0ACMAfu7v/u/////v7/+QAt7d7u7u7u7//STe3e/+///+/+3acwAZ3e/u7/7/7qqBAAABnu/9///YEAAAAAAW7+/+/6IAAAAAAAGv////5wAAAAAAAAPf7/+iAAAAAAAAAr/////TAAAAAAAAG///sQAAAAAAAAAE7////nAAAAAAAAGu/9IAAAAAAAAAAAjv//7+QAAAAAAAHP/jAAAAAAAAAAAALP/f//wQAAAAAAPv5QAAAAAAAAAAAAB+////6BAAAAAAjtYAAAAAAAAAAAAAA9/////UAAAAAD3VAAAAAAAAAAAAAAAF7///78UAAAAa6RAAAAAAAAAAAAAAAC3/////sQAABvwgAAAAAAAAAAAAAAAALP/v//5wAALOUAAAAAAAAAAAAAAAAALf/v///iABrpEAAAAAAAAAAAAAAAAABd7u7//5EG7CAAAAAAAAAAAAAAAAAAAH7s////dM5QAAAAAAAAAAAAAAAAAAAE3////v3foQAAAAAAAAAAAAAAAAAAAALP/////8MAAAAAAAAAAAAAAAAAAAAAB//t///5EAAAAAAAAAAAAAAAAAAAAAAs7///7nAAAAAAAAAAAAAAAAAAAAAAAG3/7//pEAAAAAAAAAAAAAAAAAAAAAAF7v///7EAAAAAAAAAAAAAAAAAAAAAAD7////kAAAAAAAAAAAAAAAAAAAAAAABv//v/0AAAAAAAAAAAAAAAAAAAAAAABz/u7voAAAAAAAAAAAAAAAAAAAAAAADzoro71AAAAAAAAAAAAAAAAAAAAAAAb/L///nAAAAAAAAAAAAAAAAAAAAAAAC3////3AAAAAAAAAAAAAAAAAAAAAAADzv///4AAAAAAAAAAAAAAAAAAAAAAAa//7u/oAAAAAAAAAAAAAAAAAAAAAAAG783+/mAAAAAAAAAAAAAAAAAAAAAAAC7s///kAAAAAAAAAAAAAAAAAAAAAAAC3//I3VAAAAAAAAAAAAAAAAAAAAAAA47+oo/mAAAAAAAAAAAAAAAAAAA4is/v/v/d/+3MyoIAAAAAAAAAAAAAGv/+7v7d3d3u7/7vYAAAAAAAAAAAAAATMhAAAAAAADMgAiAAAAAAAAAAAAA1EAAAAAAAAAAAAAAAAAAAAAb+nchVeIiHd4zbzN7d3CAAAALP///////////v///t/BAAAALf////50RERF7/7+/+0wAAAALf///rMAAAAI7v/v/usQAAAAXv/v6BAAAAA+////76EAAAABn//+gQAAAALP/////nAAAAABnu/8EAAAACv//v/u6yAAAAAAX/7lAAAAAY7////v1gAAAAAAf/6xAAAABu/////6IAAAAAAAf/9wAAAAfuvf//+xAAAAAAAAf/4wAAAAf///w6+AAAAAAAAAj/oQAAABru/WO/0wAAAAAAAAj/YAAAAF3/+4/7EAAAAAAAAAj+MAAAA+/////nAAAAAAAAAALcEAAAG/////+hAAAAAAAAAAAiAAAAj/////4wAAAAAAAAAAAAAAAE7/////cAAAAAAAAAAAAAAAAr//7835EAAAAAAAAAAAAAAAGu7v6e+yAAAAAAAAAAAAAAAAjv//3v9QAAAAAZsgAAAAAAAE3//q7/oAAAAAAs6AAAAAAAAa//7HftMAAAAABu6AAAAAAABu//YE7mAAAAAACP9gAAAAAAPv/Zdt6AAAAAAAGv9wAAAAABr3nWv/0wAAAAAAHP+hAAAAAF61r//+UAAAAAAAT/+RAAAAAc/////6EAAAAAABr+5gAAAACO/+///VAAAAAAAD3/6AAAAATv///+6QAAAAAAAI//9gAAABv/////0wAAAAAAAb//+AAAAG7d/ey+gAAAAAAAB+/v5wAAA9/v///rIAAAAAAAXf//9gAAG/////7TAAAAAAFI39//+AAAX97///+RAAAAAAf+//6t9gABvs7///5REjZ4iK7/7vrv9QAp///u////////////////5QG//+3d3biHeGQyJFVCNpzKswAkUxAAAAAAAAAAAAAAAAAAAAAAAAE1eGVRAWve3e///jAt////7ulRAu///9QAAAAu///6UAAAAt////sQAAA+///mEAAABP7P/BAAAABv///BAAAABv//+xAAAABf///BAAAABv///SAAAAB///7SAAAAB////SAAAAB/7//iAAAAB////iAAAAB////iAAAALe///SAAAAGO///jAAAACP///SAAAABe/+/1AAAACPzv/TAAAAA+///BAAAABe7//BAAAABv7f+xAAAABO/86xAAAAG/7/6xAAAABe//+xAAAAB+7/+hAAAABP//+hAAAABP//+xAAAABf//+xAAAABf///BAAAABN/97BAAAABu2c+xAAAAA+//+xAAAABu//6xAAAACP//6hAAAAAt//+RAAAAAt//+hAAAAAd///SAAAAAc7/3tuIhhAZ///////BAEmKhWZ2QgBFIAAAAAAAAALPwQAAAAAAAAGf1AAAAAAAAAA96RAAAAAAAAAZ/TAAAAAAAAADznAAAAAAAAAAnpAAAAAAAAAAPdMAAAAAAAAAGucAAAAAAAAABusQAAAAAAAAA90wAAAAAAAAAZ5wAAAAAAAAAE7CAAAAAAAAABvlAAAAAAAAAAbqEAAAAAAAAALdIAAAAAAAAAGuUAAAAAAAAAB+oQAAAAAAAAAs0wAAAAAAAAAJ6AAAAAAAAAAE7CAAAAAAAAABvjAAAAAAAAAAjoAAAAAAAAAAPcIAAAAAAAAAGuYAAAAAAAAABewgAAAAAAAAAb5gAAAAAAAAAG6hAAAAAAAAACzTAAAAAAAAABrnAAAAAAAAAAXsEAAAAAAAAALNMAAAAAAAAACecAAAAAAAAABN0wAAAAAAAAAb5QAAAAAAAAAG6xAAAAAAAAABQgAQAAAAAAAF7cyXZ3UxBN//////9QAWiM7v7+MAAAAb///1AAAAB//O0wAAAAjv/+MAAAAI//7TAAAAB///kAAAAAj3f7EAAAAJ5o+AAAAAGv+uoQAAABr+/5AAAAAK/P6RAAAAG///kAAAABr//8EAAAAa//+xAAAAGe//0gAAAAr//8EAAAAJ7//RAAAACf+b0QAAAAf+WtEAAAAH///BAAAACP/d0gAAAAn93dIAAAAJ///jAAAAGv//4wAAABvv/+MAAAAa///jAAAACv7/9AAAAAn//fQAAAAJ///1AAAACP/+9gAAAAfv7eYAAAAI///lAAAAG//+9AAAABv//vUAAAAZ/nj1AAAAj+cE5wAAAZ7/7/kBNYzf///7Fu//////+hPe3uyZlWMAAAAQAAAAAAAAAAeRAAAAAAAAAEzmAAAAAAAAAr/8QAAAAAAAGu3vwgAAAAAAjuiu+xAAAAAE37Ib/pEAAAAs/TAE39cAAAGv+RAAfvxQAAjvwgAAGe/CAF3+gAAAA8/rEb/rIAAAAH39ME3SAAAAABjpEAEQAAAAAAAAAAAAAAAAACNEREMgAAABMjMSAF/+3d3c3/7/7u7u7u7u7+/+7mbv/////////////////////qI9/t3d3u7szM3dzbh4ic/sy0AAEgAAAAAAAAAAAAAAAAAAAAAAAAA3MAB+7/wgBt/++AAG3//RAAfe/1AABu/8IAAG7+cAAATNUAAAADWZZXUQAAAAAAAAAAS+/////pQQAAAAAAAI7+10dW7//CAAAAAAF+/WAAABz//4AAAAAAbu/+cQABv//uYAAAAC3///9wACv//+YAAAAD7///+xAI7v/ugAAAABv///+AAH7///kQAAAATe//wQAZ///+xQAAAABL7qEAAZ7/i+1wAAAAAAEQAAAI///+kQAAAAAAAAJGne/qfvsQAAAAACru7/7u6a//gAAAAAF+///EEI7//+YAAAAAn+z+6RAa/v/+YAAiAC7//+oQAI///+gAHNII///uoQAI///+wgLNUs/4n+kgAJ///vwQLNVu+jLPoQAI7//uYAG+Q+003+kQAF3u/+cAG+Ms5I3ugAAH7//+cALMIZ////kAAt/u//gAPsECz//vsQHPrum/whn1AAO/7/5o74F+/v/c6hAAAY7///5wAX7u/+wgAAAAAnmqMAAABN+1EAAAAAAAAAEgAAAAAAAAAAAAE1jNzv9AAAAAAAAAABv///7u//gAAAAAAAAAADq5jv///4AAAAAAAAAAAAAAj///+gAAAAAAAAAAAAAE//vvkAAAAAAAAAAAAABu7//4AAAAAAAAAAAAAAbv//+hAAAAAAAAAAAAAD7//+sQAAAAAAAAAAAABO///lAAAAAAAAAAAAAC38nO5wAAAAAAAAAAAAAX7s/+cAAAAAAAAAAAAAB+/G31AAAAAAAAAAAAAAbsIp/SFt/6MAAAAAAAAG6QB+k8/+7+1xAAAAAACfoQPrz8dG7/6RAAAAABrpID7+wwAI7/6AAAAAAI/7ff/UAABt7/5QAAAACf/f/ukAAAPv/+wgAAAAn///7VAAACvv/+QAAAAJ/+//0wAAAD79roAAAAGf//7rEAAAA97/+xAAABv+///BAAAALO/+0wAAAb///u9wAAABz//9IAAAG/78ntQAAAAs/+7iAAABv/3f/BAAAALP//0gAAAb/+e/sQAAAD3/78EAAAGuld/8EAAABf/++hAAABrt/+/BAAAAXv/+cAAABN////0gAAAs//7lAAAAbf///uUAAAXe/+wgAAABr////VAAABv//5EAAAAJ////1AAAAt7e5AAAAACO7v/+YAAAbv/qEAAAAAf//e/6EAAb/u0gAAAAAF76KO/XIAjv7kAAAAAABuwwAr7+7v/8MAAAAAAAPqEAAEnN24MAAAAAAAABYwAAAAAAAAAAAAAAAAAAAAATRDEAAAAAAAAAACff//wgAAAAAAAAGd/qeL/WAAAAAAADzvxAABr/gQAAAAA9/+cAAALf5QAAAAfv/9QAAATf/BAAAD3/36EAAZ7+/kAAAc/v/lAABe7//oAABe///jAAGv7//6EAGv/s75EAXe///5AATe3v+xAAGe7u7UAAbv///DAAAr/+1QABr////4AAABNEMAAAjv//+hAAAAAAAAAAnv//+xAAAAAAAkEAfv/+7TAAAAAAG/kQXu///TAAAAAAPPwQTe///WIAAAAAPfwQPe////YAAAAATvoAGf//78QAAAAAbuUAA+7//+0gAAAAjpEAAG7//ugAAAAE7jAAABn+7vwgAABO5QAAAAGO/v7FEBj+QAAAAAADv//u7e/TAAAAAAAAA77+3cggAAAAAAAAAAATEAAAAAAAAAAAAAAAAAAAASAAAAAAAAAa3N7u7c3e+QAAAAAAABn+7u3u/u/7EAAAAAAAAAEyBu////wgAAAAAAAAAAAF3/7/7CAAAAAAAAAAAAK////sIAAAAAAAAAAAAa/v/usgAAAAAAAAAAABr///7CAAAAAAAAAAAAGu//78IAAAAAAAAAAAAb////0wAAAAAAAAAAABzs///BAAAAAAAAAAAACejv/5AAAAAAAAAAAAAJ////kAAAAAAAADjMgwf//v+AAAAAAAAq7/7/d+///4AAAAAABu/9Qkr87v7egAAAAABu/uoQAa///v5wAAAABN/u5wAAXf///lAAAAA8/v/TAAAZ/u//kAAAAr7//7EAAATv//5AAAAa7//+YAAAA8//7kAAAE3+//9AAAACzv/+IAAAK/78/jAAAALP/d9AAAAt7f79IAAABd/a3lAAAI/c//4wAAABvv3eUAAAbv///SAAAACO7+5QAACf7//+MAAAAa7+73AAAI7v//9gAAAAjv7+cAAATf/X7mAAAACf7/+AAAAb/O/9MAAAAH7/7pAAAE7//+5AAAABr9l+oQAAGu///3AAAAGvyu+xAAABv///5AAAA8/v/pAAAABf///CAAAZ////oQAAAAX///QAAF797//EAAAAAa/v/SAE7o3+7v2XMAAATf///t/kff/////TAAAWz///7ECO7d7u/tMAAAADi4YgAAAAAAAAAAAAAAACaIEAAAAAAAAAADvv/+2TAAAAAAADv//tzf/nAAAAAAbv7+gQPu/qIAAAAu/v+xABr//1AAABr//+gAAb///SAABN7/+yAACP7/9wAD3v/+QAAAbu//wQBe7r7SAAAa//7tIAflb/wQAAAt///0Ab1N/6AAAALf//5wLdz/+QAAABz//vgC3///pERERt/t/0A+////////////0gj/2C3EREREZzIhAG7VE+sQAAAAAAjUAuwm37EAAAAAAc+hTu3v/CAAAAAAHPsQX//v9gAAAAABr6ED3///cAAAAAAa5QAs/v/8EAAAAALdIABe///SAAAAAJ+AAAB/6p+RAAABr7EAAABf+s+xADnvkQAAAAAs/v/97/5QAAAAAAAX3v/ukwAAAAAAAAAAASAAAAAAAAAAAAAAADne+2IAAAAAAAAI7+7u/oEAAAAAAZ/+oUz/5gAAAAAZ//013/79IAAAAH7/+ir+//9QAAAD3//5G////1AAABzv//Yc/v/9IAAAG///5wXf7+UAAABu//73ACvrMAAAAH3/7/5gAAAAAAAAjv//6hAAAAAAAACP///5AAAAAAAAAa////6hAAAAACNEv////qZjAAAB3//////+7/0gAAB7z+/u/v7cuCAAAAABr//u6QAAAAAAAAGv//7nAAAAAAAAAb///ugAAAAAAAABr//8+xAAAAAAAAG//8XqAAAAAAAAAb/5E+sQAAAAAAAAjsQE+xAAAAAAAAB/2mz7EAAAAAAAAI+s//kQAAAAAAAATv//7BAAAAAAAABe///7EAAAAAAAAE3v+usQAAAAAAABr/++/BAAAAAAAABu6v/uUAAAAAAAAH/s//wwAAAAAAAAXv///SAAAAAAAABe///tIAAAAAAAAF7///5QAAAAAAAAfu///2AAAAAAFHrf////11UQAABe/////////8EAABWLzMuXVmRGQAAAAAAAAAAAAAAAIgAAAAAAAAAAAAAF3uogAAAAAAAAAAAH3+77EAAAAAAAAAACz///wgAAAAAAAAAAXt3//TAAAAAAI0MjSPYoykAAAAACvv/u///pIAAAAAAE3/3O3f7v+yAAAAADz+5gACnv//0wAAAG3/+hAAAa///rIAADz+/oAAAAbv/+5AAAjv/+YAAABN//7lAAG+//5gAAAC3v/+kAAt///3AAAALP//6hAD3//+oQAABN///7EAPv//7CAAAE3///oQA9///uUAAAPf//9wABr/7/5wAABu///iAABt/u/6EAAs///lAAAATP7d4wAa///kAAAAGO/+78dc/u7DAAAAK/6Yzv///v1QAAAAK//pECRndUIAAAAABu/+9AAAAAAAAAAAAH7+/YREMhAAAAAAAAfv/+////7/7u2zAABe//u/v+7/////6jACv/ptaf////////4wBt7/6/////////7TAAPf7v////6v/f/+kQADz/3v/+7//v///BACrv7d3t7e3f/+/8ED7//CACAAACRN/usRz/7UAAAAAAAAX/6hTv7+QAAAAAAAAb/4Bv7ekQAAAAAAABv9IF///SAAAAAAAAPegAG//+UAAAAAAAS/oQACv//VEAAAABjvoQAAADz///7d3v/+gQAAAAAANr3u7dyWIAAAAAAAAAABRRAAAAAAAAAAAALe3e7+7/cAAAAAAAAAAAAq3u////9gAAAAAAAAAAAAAAjv//34AAAAAAAAAAAAAAAr///+MAAAAAAAAAAAAAAAj93/4wAAAAAAAAAAAAAACf/M/iAAAAAAAAAAAAAAAI6svuUAAAAAAAAAAAAAACztNf4gAAAAAAAAAAAAAACf9Rr2AAAAAAAAAAAAAAAH+Rf+cAAAAAAAAAAAAAAAf6Kf4wAAAAAAAAAAAAAACPqrvlAAWqUgAAAAAAAAAH5n3+QBn///pyAAAAAAAAj///5Br9Vv/vsQAAAAAACf///2r6ED7//9MAAAAAAH//7v36EALf7f/nEAAAAAf////tIAA97ETvkQAAAACO//7ukQAAj8OP+hAAAAAa/93/0wAALeitrtMAAAAAn/nf7oAAA8///eoQAAAACOvv/7IAAAXv7P/9IAAAAI//Zv+AAABOyf//oQAAABr/3t/3AAAD7///oQAAAACfzWj7IAAAPey/+QAAAAAH/9bv+AAABPqP/3AAAAAAf9v//CAAAE/v//UAAAAAB/7v/lAAAAPf7/9wAAAAAH7///wQAAA+zv/nAAAAAAjv//9wAAAD////cAAAAACf///0AAAAPe/+5QAAAAAb/v/+QAAAA+///4AAAAAC3///5AAAAD7///cAAAAAHP///1AAAAT///+hAAAABu7P//sREBSviujdIBEDne/+/v/+/X7//u3f/+5xv+7/3cus3JKczczLy87lATMiIAAAAAAAAAAAAAAAAAAAAE3rMAAAAAAAADz//WAAAAAAABn//uwQAAAAAALf///2AAAAAAA9//zPQAAAAAAD3///sQAAAAAAA8//wgAAAAAAAAFaggAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABI0QyI3kgAAAD7/7v///5AAAAFoid////sQAAAAAAHP//7UAAAAAAAs/9nsIAAAAAAE7///wQAAAAAAB///7UAAAAAAAI///9MAAAAAAEzv/v/SAAAAAAf/+j32AAAAAAAa+hPrEAAAAAAD3pq+sQAAAAAAG+vM6hAAAAAAAa6T35AAAAAAABvqz/gAAAAAAAHP/q+AAAAAAAAc6FrpAAAAAAAB35ffYAAAAAAAHP//9wAAAAAAAd///3AAAAAAAF3v//gAAAAAABn//+/jAAAAForv///v10QgHP/////+7//+MEqXRGVGVEWIcQAAAAAAAAExAAAAAAAAAr//kgAAAAAAGv7v9gAAAAAAXv/s7RAAAAAAfv/+/jAAAAAAj////BAAAAAATv//5QAAAAAAGv/+YAAAAAAAABMxAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABI0QxFXUQAABf/+7+7/5wAAAqmc7///6AAAAAAD7v/++xAAAAAEzv/u5QAAAAAAPf/v7UAAAAAAG//u+yAAAAAALP/++QAAAAAALO/u+xAAAAAAb/7v+xAAAAAAnv7/+xAAAAAAjv//+xAAAAAAj///+hAAAAAATv///CAAAAABru//+xAAAAACz////SAAAAAALv///BAAAAAAPv///SAAAAAAb+//+xAAAAAAPv//+xAAAAAAj////CAAAAAAXv///SAAAAAALf//+QAAAAAALP//+hAAAAAAj///9wAAAAAATv//6AAAAAABr+7u6QAAIzEATv/v9gAX3/0wLf/+5AGO//+hG/7u4wTf/+/BLP//0QHP///STv//YAGv//1gf//6EACO/9cV3/+yAAAX3/yt//oQAAAAJs7+2TAAAAAAAAMyAAAAAAAnnO3d7tQAAAAAAAAAAAABv//////CAAAAAAAAAAAAACRs7/7/9gAAAAAAAAAAAAAAAG7//9IAAAAAAAAAAAAAAAA97//SAAAAAAAAAAAAAAAAHP//0QAAAAAAAAAAAAAAAC7//7EAAAAAAAAAAAAAAAAc/+/SAAAAAAAAAAAAAAAAHf//0gAAAAAAAAAAAAAAAH7//tMAAAAAAAAAAAAAAACO/9/RAAAAAAAAAAAAAAAAPe//0gAAAAAAAAAAAAAAAC3//7EAFr3d7sibuBAAAAA97//BABrv/u///vkAAAAALf//wQAAGO7/6yAAAAAAAE3v/9IAAAG//EAAAAAAAABO///RAAABv7IAAAAAAAAALe/N4gAABO1AAAAAAAAAAC74v9IAAC3kAAAAAAAAAACP//7TAAPeYAAAAAAAAAABvv//0gA+/oAAAAAAAAAAAG7//+IE7//SAAAAAAAAAABv///Sbv/u5wAAAAAAAAAAb/7/59/+//wgAAAAAAAAAG/+//3v7//+UAAAAAAAAABf//797/7/36EAAAAAAAAAX///5Cbv+F7SAAAAAAAAAE7//+IBvpz/+AAAAAAAAABe7v/0AE////4wAAAAAAAAPv/f/oAa////wgAAAAAAAF7q//wwBN6/7tMAAAAAAAA+7//mAAB/zf7oAAAAAAAAPf//6AAAG////SAAAAAAAD7//+sgAC3/+8+zAAAAAACP7v/vxmQY7qXf/oQgAVnO////7//4jv//////+hTv+4d3iKz9koymV2RnipQAIQABRBAAAAAAb//v///9IAAAAmnf/u//4wAAAAAAK//v/RAAAAAAAb///9MAAAAAAAnv//0gAAAAAACP///6EAAAAAAb7//tQAAAAAAAn///wQAAAAAAB////iAAAAAAAI///+IAAAAAABv///9gAAAAAAb+///5AAAAAAAb///8IAAAAAAAn/7/0QAAAAAATe///BAAAAAABf//3+MAAAAAABr///0gAAAAAAGv///iAAAAAAA87//9IAAAAAAK/+/+4wAAAAAATe7P/SAAAAAABO///+IAAAAAAAnv//0wAAAAAACv///7EAAAAAAZ////gAAAAAABr//v+BAAAAAAGvyf/pEAAAAAAJ6///5gAAAAAAj///+yAAAAAAB////1AAAAAAAI////cAAAAAAAn+/+0gAAAAAAG////YIAAAAVau7+7v/c3JEs//7//c3e//wRaHQQAAAAI0MQAAAAAAAAAAAAIgAAAAABV3QQAAAAABeonN3e6BBc///HIAA77//+tAAAAALf//7//7Of6u///mAb667//9YQAAAAAE7/7///kQju//5Z5AA9///tIAAAABfu/+7vogAt/mz+9wABr+rfsQAAAAGP/v//sQABzt/9/DAACuv972AAAAABr///6QAAG//v7+YAAJ/5v/oQAAAAHP/++hAAAb/v/uwQAAj+//+QAAAAAs///5AAABr///6BAACO///8EAAAAC3///cAAACO7/74AAAt///uwgAAAALe7/+QAAAZ///uYAAAj/yf/SAAAAA+z//5AAABr/6+5wAAGvrP/5EAAAAF7///sQAACv//7lAAAE7///YAAAAATv/O+hAAAa/778EAAAj/+p6AAAAABO///5AAAAjv/+oQAAGv+l7mAAAAAF7///kAAACP///CAAAG+5/vYAAAAAXf3/7CAAAI//7dQAAAT//N5AAAAABO7//5EAAAb///0gAABe7//lAAAAACz///5QAAGv3v7SAAAG///+gAAAAALf//7pEAAb///tIAAALv/+0wAAAAAt///qEAAAju/+0wAABO///BAAAAAD3//+kAAAB+//7TAAAa///9IAAAABru//6xAAAH7///gAADz//e/VAAABXv6VbehRA67////6Eb7/7vzu79I9///v/v//wq/u////oRfM7u/v/uoRZ3nemO+1MQAAA6ggAAAAAAAAAAEAAAABEAWSAAAAAAAAAAAAAAAAAAAAAAAAAAABIQATaaphAAAAAH//////+Sj////tQAAAAGze///v/u/XXf//9gAAAAA83v/+7/cQGf/+7jAAAAAD3v///3AABd+638IAAAABr////SAAAK7v/rEAAAABz///1gAAAa///8QAAAAE3v//0gAAAc//7voQAAAE7///sQAAAJ///9MAAAABzu/+0gAAAb/d/8EAAAABv///0gAAAa//jNIAAAABv/3++AAAAH/mr+cQAAABz//vsQAAAI5L//wQAAAI7u3/wgAAAJ///9YgAAAF7///wwAAAr/e//+AAAABv///wQAAB///vvkQAAABz/7fwwAAAJ/nnv0gAAABv////jAAAI+d/+YAAAABv/xc5gAAAF///9IAAAABv+je0gAAAJ///uQAAAABr///5AAAAI///+YAAAAAn///5gAAAs/f/fQAAAAY7///+zEAA97v//owEBvu/v/v//sTzv7/7+/v+CvuzM3d3dcW7c3N3MvKcgAAAAAAS+7clBAAAAAAAAAAAEzv/u7/1hAAAAAAAAAH//6zJJ7/6iAAAAAAAY7//8EAGv//gQAAAAAF7v/WEAAE3//mEAAAAG///pEAAALP/f+xAAADz///YAAAAb///8MAACv///9gAAABn/5c+QACz+///4AAAAKv58zrEALP///8IAAABe/9n/4gAb//x+5gAAAATue9r7EF7+YW74AAAAA+/97/YBr6hI/+ogAAAG7v7u9wA++9+++hAAAAf/613nAE7//O/5EAAABO9079IALv/v/9cAAAA++6//sQAc////7CAAABj/+e9wABv////nAAAABO/M/BAAGO/+/+sQAAAF///3AAABr///6CAAAAj/rOMAAAAt////sQAAG+mvgQAAAATv//5AAAB/mvsQAAAAAD3+7DAABP//0gAAAAAAAq//1xKP/+cQAAAAAAAABK7///11EAAAAAAAAAAAAUjLcwAAAAAAACIBNXmogwBc/rcxAAAC3//////6Kv/e7/9QAAGc3f////vPohr///kQAAAF3/////cAA+///nAAAAjv////wQABv///4wAAB+///u/kAAB/+u72AAACv+/+/TAAAH7u3eoQAAHP///vcAAALf3P+hAAAa/+/vsgAAAs7vruMAAAjv//9wAAACz//e5AAALP///8QAAAPOzv/1AAAG7///+AAAAt3f//UAAAfu//7XAAACz//89gAABe////kQAATu//3mAAAF////+hAAA+///+QAAAb//77UEAAI7v/+wQAABv/77/+hAE3+/p6xAAAF7///5AAACP/+3mAAAAT//u79IAAI7+vtIAAABvzf/uUAAF77becAAAAG///+5wAAK/nPsQAAAAX///77EAAI/fwwAAAAB+////9xABv/1AAAAAAH7/7/7eyIvvwwAAAAAAXtnN74nv/8YQAAAAAABfrP7uUAIxAAAAAAAAAF7+3/5AAAAAAAAAAAAAfsn/3lAAAAAAAAAAAABf///+QAAAAAAAAAAAAH7v/+1QAAAAAAAAAAAAT//v/kAAAAAAAAAAAABOyv/+QAAAAAAAAAAAAE/f/b5wAAAAAAAAAAAAf97Un9ZFUQAAAAAAJmvv7t////+xAAAAAACP/93duIh3UxAAAAAAAANBAAAAAAAAAAAAAAAAAAAAAAJ73KQAAABTAAAAAAAAAX7///61AATpAAAAAAAAPP/qe9/+YCzoAAAAAAAF//5wADz/5Z7nAAAAAABO//wQAAXf/+/oAAAAAAPv//gQAATe///UAAAAAAj//v9QAAbf/u+yAAAAAD7//9QAAAju/u+yAAAAAG7//8IAABrv/+/EAAAAAb/vz+QAAAG////oAAAABv7u/3AAAACP//7TAAAABOrvrnAAABrv7v/kAAAABfzljseyAa////7UAAAABv/f/+5xAEiu7//SAAAAPf/+vucAABz////4AAABr/+7/9UAAAa+///7EAAAFO//76EAAAfe7//7EAAAAt/s/+QAABv/7//8IAAAAt/v/8IAAALf//76EAAAAb////wQAATe//7mAAAAAG//7+QAAAjv//7lAAAAABz///9wAD7////3EAAAAAbv7f+QAH7v7//vkAAAAABd7N9wBN6c///3AAAAAAACr//tzukq/97TAAAAAAAAFd7u7DAI///iAAAAAAAAAAEjEAAJ///2AAAAAAAAAAAAAAAt7//nAAAAAAAAAAAAAAAa///lAAAAAAAAAAAAAAAb/+7TAAAAAAAAAAAAAAAb///rIAAAAAAAAAAAAAAc//7qEAAAAAAAAAAAAAAc///1AAAAAAAAAAAAAAAs/+75EAAAAAAAAAAAABSu/+/8QjMAAAAAAAAEre7/////7v5QAAAAAAAK/t3c79zM7u5QAAAAAAABIAAAAAAAEzIAATEUZYveMBfetAAAPf/v//7/fP/+/UAAFXvv//7//8nP/8IAAABt///v1zz/7/UAAAAa//7+kV3///oQAAAE/97+YF7/+usQAAAG7+/7EC7+3uUAAAAb/+3sIAb//3AAAAAG/HzsIAA5gwAAAAAt+//9IAAAAAAAAAAa7//+MAAAAAAAAAAb/v/+MAAAAAAAAAAs//y+MAAAAAAAAABO/8z9IAAAAAAAAAAc///v0gAAAAAAAAB+/+rvsQAAAAAAAAHP///9MAAAAAAAAABN////sQAAAAAAAAAt7v79YAAAAAAAAAAt7//9EAAAAAAAAAGe//79IAAAAAAAAAGv7//+MAAAAAAAFIzf//7uoQAAAAAC3///7///7u/4AAABjLmazJiInO/6EAAAAAG+7qQAAFYAAAAZ7u//9gTrEAAAbtYAJ97u+hAAAs6AAAA8/+gAAAjsIAAABN72AAA8+RAAAAGv5wAAfvkQAAAAPfkQAb/8MAAAAAbnAALf/+xyAAAAEQABr////t7BAAAAAK///u7/7v+xAABv+o//7/7/5gAAPe7//+////0wAAjv///////vwgBLWb/v///7/9IAjoAAFa7v/v3kAa/VAAAAKe7Z9wLP1QAAAAFe//sRv+gAAAAACf/3Ar/6EAAAAAbv+ALP/SAAAAAG7+YC3/+BAAAACP/CAt6q/mAAAEz+gALbEE7+lEfP1wABcwACrv//7EAAAAAAAAFXhzAAAAAAAAABuAAAAAAAAAAAPpAAAAAAAAAAA+gAAAAAAAAAAF5gAAAAAAAAAAb2AAAAAAAAAAGvkAAAAAAAAAAt+gAAAAAAAAAG/6EAAAAAAAAC3/wQAAAAAAABr//BAAAAAAADru/9IAAAAAAZ7///6HdkMQFc7v//3///7oA+/v///+7d3KUAJEv/zfwgAAAAAAGvzf/BAAAAAAAE7//5EAAAAAAAXv/vkAAAAAAABv//6QAAAAAAAG7/74AAAAAAAAXv//cAAAAAAABO7/+AAAAAAAAJ/f/oAAAAAAAAX//+cAAE1QAAAu//+AABz6EAAE7//6EALf0wABn/7ukQAb/VAABO//+xAAr+UAABz//7EACf4wAALP//0gAJ/SAAAb///TAAnpEAAAjv/uYAGeYAAAA8///CAb4gAAAATP7v6Z+xAAAAAF3///+iAAAAAAABNXUgAAAAAAAAASAAAAAAACMQAAAVjN3v/+5AGt7+7+/lAAABr/7+7/71Ab7/7+/+cQAAABNu/+/9IAA4///v/SAAAAACzv//4wAAK////6EAAAAAn+//+xAAAE////sQAAAAAr///8EAAAPv//9QAAAAAAb///4wAABO///0AAAAAABf///BAAAD7///QAAAAAAG///8IAAAPv//9AAAAAABv///0gAABP+2j6EAAAAACP/+7oAAAD7XffkAAAAAAJ/v/+MAAAb8v/9gAAAAAC3///5QAAA+/GblAAAAAABv///kAAAC6xGvoQAAAAAF/v/+UAAAXuQ55gAAAAAAXv//0gAAHP2+/2AAAAAABf///SAAAW3/3/UAAAAAAY7/z+IAABz///9wAAAAABv+/s4wAAGe///0AAAAAAAb//7lAABe7v//QAAAAAAAX///cABO7v//+hAAAAAAAH7/6yNu5c///udEYgAAAABt7+7/wxv//////kAAAAAAFJ7bQAGeyoi8lzABi5h1V4rfwga4rd3u2hGv//////3TCO/+3v/qEASe////+hAAXf7/6CAAAAf////kAAACv/xQAAAAAb///9QAAAB+6AAAAAAATv//4wAAAH/SAAAAAAAc///4AAAAnnAAAAAAAAj///+hAAHNIAAAAAAABO///4AAA+kAAAAAAAABz//+0gAH9QAAAAAAAACfzK7nABzBAAAAAAAAAE7/3/wgPpAAAAAAAAAAHP///oJ/QAAAAAAAAAAE7t7+++wQAAAAAAAAAALf//7u5gAAAAAAAAAAAJ/d/+/CAAAAAAAAAAAATv//76EAAAAAAAAAAAAa/f/+gAAAAAAAAAAAAAPv//5wAAAAAAAAAAAAAb/u6RAAAAAAAAAAAAAAn//jAAAAAAAAAAAAAAA+/8EAAAAAAAAAAAAAABr/YAAAAAAAAAAAAAAABv4wAAAAAAAAAAAAAAAByxAAAAAAAAAAAAAAAAAhAAAAAAAAABIQATIAEgAAAAAAABEAAAERNDE9/u7/7u7uos3d3dze0xnu7u7ukb7v7//+7ugr7////+shju//7cUBJt////wQABTf///XEAAF3+kQAAAE3///0gAABu//71AAACv8IAAAABv///+AAAA97/7oAAACzmAAAAAAf////SAAAb///8EAAC3BAAAAAAj+///0AAAa//zeYAAH+QAAAAAACf///3AAAa///ucAAb5AAAAAAABv///5AAA8/u//oQA+oQAAAAAAHP///9IACP////wgB/YAAAAAAABd7f/+UALdn////CLdIAAAAAAAAb////kAbpPf///Uj4EAAAAAAAAD3//+sRvTGv///U3jAAAAAAAAABn///5D6hCe7v/5+hAAAAAAAAAAPf//6o5QA+7//+5AAAAAAAAAAALP///+4wBO7//vsgAAAAAAAAAABN7/7vwQBO///ecAAAAAAAAAAAAt///voQAJ///tMAAAAAAAAAAAAJ///+cAAE7v/7EAAAAAAAAAAAAG7/79QAACz//lAAAAAAAAAAAAAG7u78IAAAX+/CAAAAAAAAAAAAABj//rEAAALf+QAAAAAAAAAAAAAALe/pAAAAGv9QAAAAAAAAAAAAAAGv3mAAAABfsgAAAAAAAAAAAAAAA9/CAAAAACEAAAAAAAAAAAAAAAAZ6AAAAAAAAAAAAAAAAAAAAAABI0MgAAAAAQAAGN3f3d//79Jv/v//oQAa7v/+7v/pURje/rgwAAA0nu///TAAAc/2AAAAAAAr/u/vkQAC77EAAAAAAAjv///lAAfsIAAAAAAAAY7///0gLOYAAAAAAAAAPf///6GvgAAAAAAAAAAI7v//6fwgAAAAAAAAAAXv7v//9gAAAAAAAAAAAH7/+9/XAAAAAAAAAAAACf///+YAAAAAAAAAAAAE7t/+5gAAAAAAAAAAAACP7//9IAAAAAAAAAAAACz///+xAAAAAAAAAAAAXf/+//UAAAAAAAAAAALP7////jAAAAAAAAAAGenf//79UAAAAAAAAABesj7///+xAAAAAAAABN1QA9///fsgAAAAAAA86RAAj//v/kAAAAAAAb/DAAAc////oQAAAABc/6EAAAb///7+ogAAGO//sQAAAF7v//7acQbf///sIABe///v///iGd3M7t5QADVEVBAAAiACRERERGZzEBaHeHQxA+/+7/////oC7////6EEe+7//v2mIAJ/7+20AAAZ////1gAAAZ/pEAAAAE7v//4wAAAI+yAAAABN/v//9wAAAZ6AAAAAB+3v///CAAAt1AAAAAAALf///kAAB+sgAAAAAACP///5AAGugAAAAAAABO7v/9IALeUAAAAAAAAc///+MATsIAAAAAAAAJ/+zfwgbpAAAAAAAAAH/v//wRr1AAAAAAAAAb////4i3CAAAAAAAAABv//++m6QAAAAAAAAABz/19//9wAAAAAAAAAAPfjc7+5AAAAAAAAAAAB/////sQAAAAAAAAAAAt///ugAAAAAAAAAAAAH7v/+QAAAAAAAAAAAAF7//sIAAAAAAAAAAAABv//6EAAAAAAAAAAAAAju/rEAAAAAAAAAAAAAPf/mAAAAAAAAAAAAAAGf/CAAAAAAAAAAAAAAB96AAAAAAAAAAAAAAABd1AAAAAAAAAAAAAAABesgAAAAAAAAABVSAACPYAAAAAAAAAGu//0gG+MAAAAAAAAAfv7/0gX8EAAAAAAAAE3v//4wrkAAAAAAAAAF3//u407CAAAAAAAAAD3+3uqN5wAAAAAAAAACz//v7+kQAAAAAAAAABfe/v/qIAAAAAAAAAAAAFvLcwAAAAAAAAAAAAAVhkZ4iHdUaIiIMAAs////////////kAAb/u/GRHje7u//kAAc/+cAAAbu///+MAAd/5EAACz//+/oAAAt/BAAAI7///+xAAAs1AAAA8////swAAAtwQAALP/v/9MAAAAtsQAAj////4AAAAAtsQAD7///+xAAAAAtoQAa////9QAAAAAcgACPu+/+kQAAAAAAAAPv7+/7EAAVIAAAABr/7//CAAA+kAAAAG////9AAABekAAAA9///+cAAAB+kQAAGf///7EAAAGvkAAATu///UAAAALvoQAB3///+hAAAAX/sQAH////0wAAACz/sQBP///uYAAAAY7voQG////5EAAABd//oAf///7UAAABbf/eoS3+/+/szv/s7///kD3v/u/////cyomJQAEyMQAAAAAAAAAAAAAAAAAVhyAAAABc7/5wAAAG///mEAAALf/9YAAAAI///UAAAATv//5AAAAC3//7EAAAA+//+xAAAATf//wQAAAAn//9IAAAAI/+7iAAAAB+U65AAAAAbkb+MAAAAG///0AAAABO/f4wAAAAX//+MAAAAE///jAAAABO6s4gAAAAb9/7EAAAAc//9AAAAAHf/3AAAABM//kQAAAb//+hAAAAGf//+hAAAAAc5u+RAAAAf///9QAAACr///sQAAAE///8EAAAA+//+xAAAATv7PsQAAAF64f6EAAABvm/+xAAABv//+oQAAAF///7EAAABf//+xAAAAPv//sQAAAZ7v/6EAAAG///+hAAAATv//0gAAACzv/6EAAAAc7//VAAAABv//5gAAAAGv2/gAAAAAK//9UgAAAABL7/wQAAAAABNUACpgHPoSv6Eb+AK+cC3kAc0wLNQCzTAt0wLNICzCAtwgLcIC3CAtwQLNICzSAswgLcID3CAtwgLcID3CA9wgXrEG6RBekQXqEF6hBeoQXqEF6QB+kQbpAI9wA5MAAZ2oUgAAAAGO///TAAAAAW7//SAAAAAt//+QAAAALedvwQAAABvTTeUAAAAJ+Uv1AAAAG/++9wAAABr8z/kAAAAc///oAAAAPe//9QAAAE7v/+QAAABu7H3lAAAAbv6u5AAAAC3v/tIAAAAt///WAAAAGu//4wAAAAn//+MAAAAG7//jAAAAAs//5gAAAABd//wwAAAACO7/+RAAAAGu/+4gAAAY7//TAAABru/9MAAABO7P/CAAAAHP/+YAAAAC3v73AAAAAu+r9wAAAALv3/gAAAAC7//6EAAAAu7/+xAAAAPf7v0gAAAD3//9QAAAGN///BAAAD3+//0gAAAW3+/8EAAAAb/+/BAAAAG/+esQAAAF3//4AAAAB+/99QAAAALfvrEAAAAJ/N4wAAAnvv/VAAAAX/yXMAAAAAAAABEAAAAAAAAAABfO7uswAAAAJAAX7////9gQAATsEY/ric3v/9hEbPkS3UAAAVvv//7+wgFBAAAAACru/+cQAAAAAAAAABNDEAAAAAAAAAABI3cQAAAAAAAAAAAAAt//9wAAAAAAAAAAAAG///9wAAAAAAAAAAAAPf/rgQAAAAAAAAAAABr//3EAAAAAAAAAAAAF7f1QAAAAAAAAAAAAAJ/9QAAAAAAAAAAAAAAt2jAAAAAAAAAAAAAAAWUQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAANZlldRAAAAAAAAAABL7////+lBAAAAAAAAjv7XR1bv/8IAAAAAAX79YAAAHP//gAAAAABu7/5xAAG//+5gAAAALf///3AAK///5gAAAAPv///7EAju/+6AAAAAG////4AAfv//+RAAAABN7//BABn///7FAAAAAEvuoQABnv+L7XAAAAAAARAAAAj///6RAAAAAAAAAkad7+p++xAAAAAAKu7v/u7pr/+AAAAAAX7//8QQjv//5gAAAACf7P7pEBr+//5gACIALv//6hAAj///6AAc0gj//+6hAAj///7CAs1Sz/if6SAAn//+/BAs1W76Ms+hAAjv/+5gAb5D7TTf6RAAXe7/5wAb4yzkje6AAAfv//5wAswhn///+QAC3+7/+AA+wQLP/++xAc+u6b/CGfUAA7/v/mjvgX7+/9zqEAABjv///nABfu7/7CAAAAACeaowAAAE37UQAAAAAAAAAAIVhAAAAAAAAAAAB///0gAAAAAAAAAE7//9IAAAAAAAAACf/ttAAAAAAAAAAE3//DAAAAAAAAAAG+7qIAAAAAAAAAAD3/kQAAAAAAAAAAB+txAAAAAAAAAAAARzAAAAAAAAAAAAAAAAAAAAAAAAAAAAACaIEAAAAAAAAAADvv/+2TAAAAAAADv//tzf/nAAAAAAbv7+gQPu/qIAAAAu/v+xABr//1AAABr//+gAAb///SAABN7/+yAACP7/9wAD3v/+QAAAbu//wQBe7r7SAAAa//7tIAflb/wQAAAt///0Ab1N/6AAAALf//5wLdz/+QAAABz//vgC3///pERERt/t/0A+////////////0gj/2C3EREREZzIhAG7VE+sQAAAAAAjUAuwm37EAAAAAAc+hTu3v/CAAAAAAHPsQX//v9gAAAAABr6ED3///cAAAAAAa5QAs/v/8EAAAAALdIABe///SAAAAAJ+AAAB/6p+RAAABr7EAAABf+s+xADnvkQAAAAAs/v/97/5QAAAAAAAX3v/ukwAAAAAAAAAAASAAAAAAAAAAAAAAACFIUAAAAAAAAG///iAAAAAAAD7//+MAAAAAAAf/7rQAAAAAAAPf/9QAAAAAAAGu7rIAAAAAAAAt/6IAAAAAAAAF64EAAAAAAAAANzAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEjRDIjeSAAAAPv/u////kAAAAWiJ3///+xAAAAAAAc///tQAAAAAACz/2ewgAAAAAATv///BAAAAAAAH///tQAAAAAAAj///0wAAAAAATO/+/9IAAAAAB//6PfYAAAAAABr6E+sQAAAAAAPemr6xAAAAAAAb68zqEAAAAAABrpPfkAAAAAAAG+rP+AAAAAAAAc/+r4AAAAAAABzoWukAAAAAAAHfl99gAAAAAAAc///3AAAAAAAB3///cAAAAAAAXe//+AAAAAAAGf//7+MAAAAWiu///+/XRCAc//////7v//4wSpdEZUZURYhxAAAAAAAAAAKZ34AAAAAAAAAAAAAALO//0gAAAAAAAAAAAAB9//+RAAAAAAAAAAAAAa//6AAAAAAAAAAAAAAI7/9gAAAAAAAAAAAAACzv5AAAAAAAAAAAAAAAXf0wAAAAAAAAAAAAAACfogAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEvu3JQQAAAAAAAAAABM7/7u/9YQAAAAAAAAB//+sySe/+ogAAAAAAGO///BABr//4EAAAAABe7/1hAABN//5hAAAABv//6RAAACz/3/sQAAA8///2AAAAG////DAAAr////YAAAAZ/+XPkAAs/v//+AAAACr+fM6xACz////CAAAAXv/Z/+IAG//8fuYAAAAE7nva+xBe/mFu+AAAAAPv/e/2Aa+oSP/qIAAABu7+7vcAPvvfvvoQAAAH/+td5wBO//zv+RAAAATvdO/SAC7/7//XAAAAPvuv/7EAHP///+wgAAAY//nvcAAb////5wAAAATvzPwQABjv/v/rEAAABf//9wAAAa///+ggAAAI/6zjAAAALf///7EAABvpr4EAAAAE7//+QAAAf5r7EAAAAAA9/uwwAAT//9IAAAAAAAKv/9cSj//nEAAAAAAAAASu///9dRAAAAAAAAAAAAFIy3MAAAAAAAAAAAAAAAAAIVhAAAAAAAAAAAAAAAAAf//9IAAAAAAAAAAAAAAATv//0gAAAAAAAAAAAAAACf/ttAAAAAAAAAAAAAAABN//wwAAAAAAAAAAAAAAAb7uogAAAAAAAAAAAAAAAD3/kQAAAAAAAAAAAAAAAAfrcQAAAAAAAAAAAAAAAABHMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABIAAAAAAAIxAAABWM3e//7kAa3v7v7+UAAAGv/v7v/vUBvv/v7/5xAAAAE27/7/0gADj//+/9IAAAAALO///jAAAr////oQAAAACf7//7EAAAT///+xAAAAACv///wQAAA+///1AAAAAABv///jAAAE7///QAAAAAAF///8EAAAPv//9AAAAAAAb///wgAAA+///0AAAAAAG////SAAAE/7aPoQAAAAAI//7ugAAAPtd9+QAAAAAAn+//4wAABvy//2AAAAAALf///lAAAD78ZuUAAAAAAG///+QAAALrEa+hAAAAAAX+//5QAABe5DnmAAAAAABe///SAAAc/b7/YAAAAAAF///9IAABbf/f9QAAAAABjv/P4gAAHP///3AAAAAAG/7+zjAAAZ7///QAAAAAABv//uUAAF7u//9AAAAAAABf//9wAE7u///6EAAAAAAAfv/rI27lz//+50RiAAAAAG3v7v/DG//////+QAAAAAAUnttAAZ7KiLyXMAAAAAAAAAAAAAARAAAAAAAAAAAATNgAAAXf+xAAAAAAAAAATv/5AAXv7+IAAAAAAAAAG///0wCP//+xAAAAAAAAAr///VAa///+MAAAAAAAABnv/7MBnv/PwQAAAAAAAAA5zMcABaz/5AAAAAAAAAAAOsgQAAO+xQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABIAAAAAAAIxAAABWM3e//7kAa3v7v7+UAAAGv/v7v/vUBvv/v7/5xAAAAE27/7/0gADj//+/9IAAAAALO///jAAAr////oQAAAACf7//7EAAAT///+xAAAAACv///wQAAA+///1AAAAAABv///jAAAE7///QAAAAAAF///8EAAAPv//9AAAAAAAb///wgAAA+///0AAAAAAG////SAAAE/7aPoQAAAAAI//7ugAAAPtd9+QAAAAAAn+//4wAABvy//2AAAAAALf///lAAAD78ZuUAAAAAAG///+QAAALrEa+hAAAAAAX+//5QAABe5DnmAAAAAABe///SAAAc/b7/YAAAAAAF///9IAABbf/f9QAAAAABjv/P4gAAHP///3AAAAAAG/7+zjAAAZ7///QAAAAAABv//uUAAF7u//9AAAAAAABf//9wAE7u///6EAAAAAAAfv/rI27lz//+50RiAAAAAG3v7v/DG//////+QAAAAAAUnttAAZ7KiLyXMAAAAAAAApumIAAZwgAAAAAAAAAATP/+2ES/wQAAAAAAAAAD3////979MAAAAAAAAABt/////v/DAAAAAAAAAAPecWvv//5wAAAAAAAAAAnVAAAo7+YAAAAAAAAAAAAAAAAAEhAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEhABNpqmEAAAAAf//////5KP///+1AAAAAbN7//+/+79dd///2AAAAADze//7v9xAZ//7uMAAAAAPe////cAAF37rfwgAAAAGv///9IAAAru/+sQAAAAHP///WAAABr///xAAAAATe///SAAABz//u+hAAAATv//+xAAAAn///0wAAAAHO7/7SAAABv93/wQAAAAG////SAAABr/+M0gAAAAG//f74AAAAf+av5xAAAAHP/++xAAAAjkv//BAAAAju7f/CAAAAn///1iAAAAXv///DAAACv97//4AAAAG////BAAAH//+++RAAAAHP/t/DAAAAn+ee/SAAAAG////+MAAAj53/5gAAAAG//FzmAAAAX///0gAAAAG/6N7SAAAAn//+5AAAAAGv///kAAAAj///5gAAAACf///mAAACz9/99AAAABjv///7MQAD3u//+jAQG+7+/+//+xPO/v/v7+/4K+7Mzd3d1xbtzc3cy8pyAAAAAAABNEMQAAAAAAAAAAJ9///CAAAAAAAAAZ3+p4v9YAAAAAAAPO/EAAGv+BAAAAAD3/5wAAAt/lAAAAB+//1AAABN/8EAAAPf/foQABnv7+QAABz+/+UAAF7v/+gAAF7//+MAAa/v//oQAa/+zvkQBd7///kABN7e/7EAAZ7u7tQABu///8MAACv/7VAAGv////gAAAE0QwAACO///6EAAAAAAAAACe///7EAAAAAACQQB+//7tMAAAAAAb+RBe7//9MAAAAAA8/BBN7//9YgAAAAA9/BA97///9gAAAABO+gAZ///vxAAAAABu5QAD7v//7SAAAACOkQAAbv/+6AAAAATuMAAAGf7u/CAAAE7lAAAAAY7+/sUQGP5AAAAAAAO//+7t79MAAAAAAAADvu/dyCAAAAAAAAAABt6RAAAAAAAAAAAAPPxlMAAAAAAAAAABru7/6yAAAAAAAAAE3//+76EAAAAAAAACrKZEfdQAAAAAAAACAAAAXeYAAAAAAACOYAAEz9MAAAAAAAGf7Kre/pEAAAAAAAAp3v//5xAAAAAAAAAAJs7YIAAAAAAAAAAAAAAAAAARFFAAAAAAAAAAAAAAAAAAAAAt//9gAAAAAAAAAAAAAAAAAAAa///2AAAAAAAAAAAAAAAAAAAD3/65EAAAAAAAAAAAAAAAAAABv//3EAAAAAAAAAAAAAAAAAAAXu7VAAAAAAAAAAAAAAAAAAAACv60AAAAAAAAAAAAAAAAAAAAAsyzAAAAAAAAAAAAAAAAAAAAAChRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAasQAAAAAAAAAAAAAAAAAAAAAI/4AAAAAAAAAAAAAAAAAAAAAD7/wQAAAAAAAAAAAAAAAAAAAAn//1AAAAAAAAAAAAAAAAAAAALO//oAAAAAAAAAAAAAAAAAAABe///CEAAAAAAAAAAAAAAAAAAa///P5QAAAAAAAAAAAAAAAAAF3+7//CAAAAAAAAAAAAAAAAABr93//9UgAAAAAAAAAAAAAAAAG/7//+/6EAAAAAAAAAAAAAAAA9///u/nMAAAAAAAAAAAAAAAAG7e////oQAAAAAAAAAAAAAAABvojv/t/0AAAAAAAAAAAAAAAALdNO///8IxAAAAAAAAAAAAAACOoRzv/+/uQAAAAAAAAAAAAAAs1QCP//yvkgAAAAAAAAAAAAAE7CAZ//99/+MAAAAAAAAAAAAAnnAC3/+7//wgAAAAAAAAAAAAG+QAAI+5//6RAAAAAAAAAAAAAuwQAAPu///+tQAAAAAAAAAAAG+AAAAc///u/3AAAAAAAAAAAAnkAAAC3/////UAAAAAAAAAAAG+IAAAA8/u7O/SAAAAAAAAAAAt7//v///v+//7EAAAAAAAAAAG/ZisqIif/v//2UAAAAAAAAABvjAAAAAC3e//7/sQAAAAAAAALsEAAAAAG////9YwAAAAAAAABvgAAAAAAI////+RAAAAAAAAAb4gAAAAAALO///oAAAAAAAAAC6hAAAAAAAJ/+//oQAAAAAAAAb2AAAAAAAAT////jAAAAAAAAGuMAAAAAAAAb/+/v1xAAAAAAA9wgAAAAAAABr+////YAAAAAAb/mAAAAAAAAB+7///9AAAAAFt/v26mDAAAAA7/u////xDBJ3//+3v/cUABbq/7u//7///0lqFMQAAAAAAAq3cre3brXRDIQAAAAAAAAAAAAAAABMQAAAAAAAAAAAAAAAAAAAAAYibkQAAAAAAAAAAAAAAAAAAAZ7//0AAAAAAAAAAAAAAAAAAAE3//9IAAAAAAAAAAAAAAAAAAAjv/6IAAAAAAAAAAAAAAAAAAAPf/6EAAAAAAAAAAAAAAAAAAAGf/4EAAAAAAAAAAAAAAAAAAAAs/mAAAAAAAAAAAAAAAAAAAAAF7EAAAAAAAAAAAAAAAAAAAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABIzRERERkRYYQA83f7e///u7u/////////v/7EDvd7+/+/v/+2oiHVFnP////sgAAAhXe7///sgAAAAAF3+//+yAAAAAb/////UAAAAAAA87//9MAAAAAfv/+77IAAAAAAAK///sQAAAABu/v7/0gAAAAAAAE3++xAAAAAH7v///SAAAACIAAB+/7EAAAABn/7+7/UAAAAd0QACz/sQAAAALe//2++AAAAC2xAAB+/BAAAAAZ/v6O/4AAAALpAAADz7EAAAAAn/xt/uMAAAA+kAAABesQAAAAG/7+//0wAAAD5wAAABzRAAAAAc/////YEAAAT3AAAALdIAAAAAn/7+//0gAACOcAAAAtsQAAAAPP7+7+1QAAA95QAAAAMwAAAAA97////nAAFt/6EAAAAAAAAAABn///7tu83e//oQAAAAAAAAAAGf/v////////+gAAAAAAAAAACO7//9/VA53+/7EAAAABEAAAAa/////ucAAs//sQAAABriAAAAGu/////CAAPf+xAAAAG+MAAAAI7///7nAAAF79IAAAAb4gAAAAb/////4gAAGf4wAAABv0AAAABf///u5gAAACzTAAAAHMEAAAAH//7//lAAAAGuQAAAAtsQAAABn93v/uYAAAAH5QAAAD6hAAAACO////4wAAAAjmAAAAXqEAAAAZ7v///UAAAAA2IAAAGvkAAAACzv7v/tQAAAAAAAAAA++xAAAACf/a3/1AAAAAAAAAAa/rEAAAAJ7O/+/SAAAAAAAAAH//0gAAAAfv/+/tMAAAAAAAAH//7mAAAAB+7+7voQAAAAAABL7//+cAAAA7/v//+hAAAAAlnf/v//5QAAA8///+/rZ4rM3/////7//kGO/u///+///////////+/v/uQu/u//7t7d3d3d3d3d/+7u/t1AAAAAAAAAAAAAAAAAABIQABAAAAAAAAAAAAEhRhAAAAAAAAAAACz//4AAAAAAAAAAAJ///4AAAAAAAAAAAt/+uiAAAAAAAAAACf//kQAAAAAAAAAAPu/nAAAAAAAAAAAAj/xQAAAAAAAAAAABzLUAAAAAAAAAAAABhhAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIAAWi6FP/t3d3L7+7////+Ur//7u/v///u10QxAAABJI/////+YAAAAAAAAG7////7EAAAAAAAAD7////6EAAAAAAAADv/7//8EAAAAAAAAAX9///8EAAAAAAAAAT////7EAAAAAAAAAXu7//7EAAAAAAAAAf/z//5AAAAAAAAAAno3//3AAAAAAAAAAn////2AAAAAAAAAAn////6EAAAAAAAABv//v/6EAAAAAAAABrs7//9IAAAAAAAAAjv///pAAAAAAAAAAnu/+/5AAAAAAAAAAn/7v/5AAAAAAAAABv//3n4AAAAAAAAABz/xBjrEAAAAAAAACzqRkn7EAAAAAAAAB3s+0v4AAAAAAAAABz/k176EAAAAAAAAC3lf//3EQAAAAAAAB3Lyt///SAAAAAAABv+bP//9gAAAAAAACzo3/nvYAAAAAAAABz+/Dn9IAAAAAAAABv/pd/+QAAAAAAAACznb8nuQAAAAAAAABzs54/+UAAAAAAAABv8ff3+MAAAAAAAAb/q67/+cAAAAAAABv7/ef7uYAAAAAACfe77nei/+1RDADzv////////////gCrKdEQyAjEkZleYQAAAAAAAAAAAABIUYQAAAAAAAAAAAAAAAAAAABv//6AAAAAAAAAAAAAAAAAAAAf///kQAAAAAAAAAAAAAAAAAAHP/rsgAAAAAAAAAAAAAAAAAAB///ogAAAAAAAAAAAAAAAAAAAt79gQAAAAAAAAAAAAAAAAAAAG/8YAAAAAAAAAAAAAAAAAAAABrbYAAAAAAAAAAAAAAAAAAAAAF3IAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAE1dkEAAAAAAAAAAAAAAAAAAEve///bUAAAAAAAAAAAAAAAFL7/7uzv//gQAAAAAAAAAAACjv/togAD3v7+owAAAAAAAAAZ/+/foQAABt/v/9UQAAAAAAAI//7/0wAAABr///76EAAAAAAY7///1gAAAAA9///u1yAAAAAH7///5wAAAAABnv//7/cAAAADz+/97CAAAAAAA9/nee4wAAAAj+/M/mAAAAAAABn7n//6EAAAPv/9/ucAAAAAAAAu////+QAAGe6kv/sgAAAAAAACv/+7/3AAA+7Xz+6hAAAAAAAAGf6v//5AAH97//7qEAAAAAAABe+9///jABzs///sIAAAAAAAACj/////YALv////gAAAAAAAAAAu////+hA+nP//9gAAAAAAAAABv///3tIG///8n1AAAAAAAAAAG/////kQf//4b/UAAAAAAAAAAc/7z/9wGf+m3/6hAAAAAAAAAC3q79r4Bu6Uz//oAAAAAAAAAALv//3fkRviPe7/UAAAAAAAAAAu+Z//0wBujubP9gAAAAAAAAAD7////TAE/4bf/9IAAAAAAAAATv///6EALez//+5QAAAAAAAABf///+cAAb/+///jAAAAAAAAAI/b//0wAAjv///+UAAAAAAAABv9//+xAABO////0wAAAAAAAALf///mAAAC3////kAAAAAAAAA+///+IAAACf/9fOUAAAAAAAAH7///oQAAAE7/6/+xAAAAAAABz///0wAAAABe/+jeQAAAAAAAPf//5gAAAAAAb/2O+hAAAAAAGv//+xAAAAAAAF7um/gQAAAABd///CAAAAAAAABf//74EAAAA8/v+yAAAAAAAAAAPP/N/EEAKe//+hAAAAAAAAAAABnv//7rrv//wwAAAAAAAAAAAAACON/v///tcQAAAAAAAAAAAAAAAAADnu+zAAAAAAAAAAAAAAAAAAAAAAAAABiJuRAAAAAAAAAAAAAAAAAAAAAAAa7//zAAAAAAAAAAAAAAAAAAAAAABd///CAAAAAAAAAAAAAAAAAAAAAAGf/+ogAAAAAAAAAAAAAAAAAAAAAATf/5EAAAAAAAAAAAAAAAAAAAAAABrv5wAAAAAAAAAAAAAAAAAAAAAAAC3+YAAAAAAAAAAAAAAAAAAAAAAAAG6zAAAAAAAAAAAAAAAAAAAAAAAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACMxIyAAE2ZoiaggAVUjRGZkRWZAGu7//u7u7/////5gCP/////+///SB/7O7v7+//7siIpAA3ve7///3bcwAAAATv/////CAAAAAAAD3v78MAAAAAAAG/////5QAAAAAAAAfe+hAAAAAAAACv+0Se1AAAAAAAAAG/5AAAAAAAAAG/YCz/5AAAAAAAAAB+wgAAAAAAAAX9JM/+1AAAAAAAAAA90gAAAAAAAAG/3/zO0wAAAAAAAAAb5AAAAAAAAACv/6z/4gAAAAAAAAAH5gAAAAAAAACv5b7/0gAAAAAAAAAE6AAAAAAAAACuiq//5AAAAAAAAAAD6hAAAAAAAAB9j///5gAAAAAAAAAC6xAAAAAAAACf////4wAAAAAAAAAC3BAAAAAAAACP////5AAAAAAAAAACzCAAAAAAAABu/s//4wAAAAAAAAACzSAAAAAAAABu7///5wAAAAAAAAACzSAAAAAAAAA+////5AAAAAAAAAABvSAAAAAAAABe//rf4gAAAAAAAAABvjAAAAAAAABP/L7/wgAAAAAAAAABvjAAAAAAAAGvyO//5AAAAAAAAAABvSAAAAAAAAPvz///4wAAAAAAAAABvSAAAAAAAAB/////0gAAAAAAAAABvSAAAAAAAABv////4wAAAAAAAAABzRAAAAAAAABu////wQAAAAAAAAAC3BAAAAAAAACf////wQAAAAAAAAAC2xAAAAAAAACf/u//0gAAAAAAAAAD6hAAAAAAAACv///+0gAAAAAAAAAE6RAAAAAAAACP////4wAAAAAAAAAG6AAAAAAAAAA+////9AAAAAAAAAAa5gAAAAAAAAAc/v//5QAAAAAAAABN0wAAAAAAAAAG////9wAAAAAAAAPOgAAAAAAAAAABz83v+xAAAAAAACvsMAAAAAAAAAAALPvu7pEAAAAAA8/VAAAAAAAAAAAAAt////1QAAAUvvxhAAAAAAAAAAAAAATP7v/t3d7v/WAAAAAAAAAAAAAAAAAq3f/v//3bQAAAAAAAAAAAAAAAAAAAAVisyoMAAAAAAAAAAAAAAAAAAAAAABe7cwAAbUAAAAAAAAAAAAAAAAAAAr7//aRI3jAAAAAAAAAAAAAAAAAAG/////3e1QAAAAAAAAAAAAAAAAAD3/7//+/9UAAAAAAAAAAAAAAAAAAr+hSu///6EAAAAAAAAAAAAAAAAABvgQABbf6BAAAAAAAAAAAAAAAAAAAAAAAAACEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAkRGZFVEMQAAAAAAfduIicuauImBHP///////CAAAAAAnu/////////TA4vv/u//75EAAAAAACW/7///6FMQAAAp////7fcAAAAAAAAs//77EAAAAAAAn////t4wAAAAAAAG3+/CAAAAAAAAXv///v/BAAAAAAACv/+xAAAAAAAAGv/////7EAAAAAAAGv+hAAAAAAAAB+/////+UAAAAAAACP+QAAAAAAAAB+///e/+6iAAAAAABO+gAAAAAAAABv/v/////4AAAAAAAu+QAAAAAAAABP+G7/3//sIAAAAAAt+gAAAAAAAAA/9xj/////wgAAAAAc+hAAAAAAAAA+9wTv////+hAAAAAJ+hAAAAAAAAA++QLP///+/mAAAAAG6hAAAAAAAAA++AGp3v///8IAAAAF6hAAAAAAAAA95QACnv////cAAAAF6RAAAAAAAAA95gAABt7///4wAAAE6QAAAAAAAAA85gAAAa/////kAAAE6hAAAAAAAAA85wAAABr////8IAAD6QAAAAAAAAA91QAAABr+////oQAD6QAAAAAAAAAt0wAAAAGv/83/+AAD6QAAAAAAAAAswgAAAAAq/u///lAE6QAAAAAAAAAtwQAAAAAF3////9MF6AAAAAAAAAAtwQAAAAAAju////+H5wAAAAAAAAAtwQAAAAAABv///v+m6AAAAAAAAAAtwQAAAAAAAa/9r//+6xAAAAAAAAAtwgAAAAAAACv8/////CAAAAAAAAAtwgAAAAAAAALP6//v+xAAAAAAAAA90gAAAAAAAABe7+zv+xAAAAAAAABO5wAAAAAAAAAb/a///BAAAAAAAABv/SAAAAAAAAACnv/u/RAAAAAAAACf/0AAAAAAAAAAGf/v+xAAAAAAAAK/77EAAAAAAAAAAZ7/+xAAAAAAAAbf7+kQAAAAAAAAACz/+xAAAAATRZ3//u/JQAAAAAAAAALP+xAAAAb////u7/7vwQAAAAAAAAA++QAAAAKYiGQzIVQlMAAAAAAAAAAF6AAAAAAAAAAAAEu1AAAAAAAAAAj+79MAAAAAAAAt3935AAAAAAAAX/zP7SAAAAAAAF/+//0gAAAAAABP3//7EAAAAAAAG//+wwAAAAAAAAF92yAAAAAAAAAAAlAAAAAAAAAAAAXlAAAAAAAAAAAC2QAAAAAAAAAAAtkAAAAAAAAAAAX3AAAAAAAAAAAJ5QAAAAAAAAAAbsIAAAAAAAAAA+1gAAAAAAAAAG7pEAAAAAAAAAbtkQAAAAAAAAGv2hAAAAAAAAA9/7IAAAAAAAAF7/5QAAAAAAAAPv/6IAAAAAAAAt//5wAAAAAAAAn9//sQAAAAAAAs7//VAAAAAAAAP//e0wAAG/5gAF3N/7EAAa7P9QB/zv+QAALv//sQb///kAAD7//9Ia///3AAAs///iA+//+gAABe7v4gGv//0gAAGJvqEAT//+MAAAAJ6AABn//5AAAALcIAABr//kAAAZ9wAAABff/UAF38IAAAABW+7//+gQAAAAAAAn39kgAAAAAWggAAAE7//EAAG/z/+QAC7//vwgAu7//uIACf///CAAS///YAAAW7cgAAAAAAAAAAAAEAAAAAA8MAAAAAPmAAAAAE+AAAAABekAAAAAbqEAAAAJ+xAAAAG/wQAAABz9EAAAAu/SAAAATv0gAAAG7+IAAACv/1AAAB3/5wAAA+7/gAAAf//8EAAa///TAAHP/9+xAD3v//oQBe/v/9MAX//97SAG/v/++AGf////wwTv//79QBz///xxAG///7IAAs/+xwAABc/JEAAAKbcQAAAAEQAAACr+owABrv/9QAf///+hGv///9Ib7///0hr//e6RBN/u7UAAF+xxAAAAAAAALdcQAAAAAAAAAAAAABr//TAAAAAAAAAAAAAH7v/+cAAAAAAAAAAAPf28///BAAAAAAAAAG7rMFy+73AAAAAAAAAc5gAAA673AAAAAAAAACEAAAAAbUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAANZlldRAAAAAAAAAABL7////+lBAAAAAAAAjv7XR1bv/8IAAAAAAX79YAAAHP//gAAAAABu7/5xAAG//+5gAAAALf///3AAK///5gAAAAPv///7EAju/+6AAAAAG////4AAfv//+RAAAABN7//BABn///7FAAAAAEvuoQABnv+L7XAAAAAAARAAAAj///6RAAAAAAAAAkad7+p++xAAAAAAKu7v/u7pr/+AAAAAAX7//8QQjv//5gAAAACf7P7pEBr+//5gACIALv//6hAAj///6AAc0gj//+6hAAj///7CAs1Sz/if6SAAn//+/BAs1W76Ms+hAAjv/+5gAb5D7TTf6RAAXe7/5wAb4yzkje6AAAfv//5wAswhn///+QAC3+7/+AA+wQLP/++xAc+u6b/CGfUAA7/v/mjvgX7+/9zqEAABjv///nABfu7/7CAAAAACeaowAAAE37UQAAAAAAAAAt1xAAAAAAAAAAABr//TAAAAAAAAAAB+7//nAAAAAAAAA9/bz//8EAAAAAAG7rMFy+73AAAAAAHOYAAAOu9wAAAAAAIQAAAABtQAAAAAAAAAAAAAAAAAAAAAAAAmiBAAAAAAAAAAA77//tkwAAAAAAA7//7c3/5wAAAAAG7+/oED7v6iAAAALv7/sQAa//9QAAAa///oAAG///0gAATe//sgAAj+//cAA97//kAAAG7v/8EAXu6+0gAAGv/+7SAH5W/8EAAALf//9AG9Tf+gAAAC3//+cC3c//kAAAAc//74At///6REREbf7f9APv///////////9II/9gtxERERGcyIQBu1RPrEAAAAAAI1ALsJt+xAAAAAAHPoU7t7/wgAAAAABz7EF//7/YAAAAAAa+hA9///3AAAAAAGuUALP7//BAAAAAC3SAAXv//0gAAAACfgAAAf+qfkQAAAa+xAAAAX/rPsQA575EAAAAALP7//e/+UAAAAAAAF97/7pMAAAAAAAAAAAEgAAAAAAAAAAAAAAAAfYEAAAAAAAAAAAAAAATv/mAAAAAAAAAAAAAALe///CAAAAAAAAAAAAb/3N//5QAAAAAAAAABr9cSjM/9IAAAAAAAAAXrQAAEjf0gAAAAAAAAASAAAAACuRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAS+7clBAAAAAAAAAAAEzv/u7/1hAAAAAAAAAH//6zJJ7/6iAAAAAAAY7//8EAGv//gQAAAAAF7v/WEAAE3//mEAAAAG///pEAAALP/f+xAAADz///YAAAAb///8MAACv///9gAAABn/5c+QACz+///4AAAAKv58zrEALP///8IAAABe/9n/4gAb//x+5gAAAATue9r7EF7+YW74AAAAA+/97/YBr6hI/+ogAAAG7v7u9wA++9+++hAAAAf/613nAE7//O/5EAAABO9079IALv/v/9cAAAA++6//sQAc////7CAAABj/+e9wABv////nAAAABO/M/BAAGO/+/+sQAAAF///3AAABr///6CAAAAj/rOMAAAAt////sQAAG+mvgQAAAATv//5AAAB/mvsQAAAAAD3+7DAABP//0gAAAAAAAq//1xKP/+cQAAAAAAAABK7///11EAAAAAAAAAAAAUjLcwAAAAAAAAAAAAATQQAAAYMAAAAAAAAATv/+cAG+gAAAAAAAAG7////+/sMAAAAAAABu7f//7/6yAAAAAAAAXumtvv//tAAAAAAAAD72AAO93rUAAAAAAAABUwAAADmTAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADWZZXUQAAAAAAAAAAS+/////pQQAAAAAAAI7+10dW7//CAAAAAAF+/WAAABz//4AAAAAAbu/+cQABv//uYAAAAC3///9wACv//+YAAAAD7///+xAI7v/ugAAAABv///+AAH7///kQAAAATe//wQAZ///+xQAAAABL7qEAAZ7/i+1wAAAAAAEQAAAI///+kQAAAAAAAAJGne/qfvsQAAAAACru7/7u6a//gAAAAAF+///EEI7//+YAAAAAn+z+6RAa/v/+YAAiAC7//+oQAI///+gAHNII///uoQAI///+wgLNUs/4n+kgAJ///vwQLNVu+jLPoQAI7//uYAG+Q+003+kQAF3u/+cAG+Ms5I3ugAAH7//+cALMIZ////kAAt/u//gAPsECz//vsQHPrum/whn1AAO/7/5o74F+/v/c6hAAAY7///5wAX7u/+wgAAAAAnmqMAAABN+1EAAAAAAAAABauEEABNcAAAAAAAAAGN/v7FR+9gAAAAAAAACe////7u+BAAAAAAAAK+////7/6BAAAAAAAAGOwine///CAAAAAAAAA9ogABTO6yAAAAAAAAAAAAAAAAIgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEvu3JQQAAAAAAAAAABM7/7u/9YQAAAAAAAAB//+sySe/+ogAAAAAAGO///BABr//4EAAAAABe7/1hAABN//5hAAAABv//6RAAACz/3/sQAAA8///2AAAAG////DAAAr////YAAAAZ/+XPkAAs/v//+AAAACr+fM6xACz////CAAAAXv/Z/+IAG//8fuYAAAAE7nva+xBe/mFu+AAAAAPv/e/2Aa+oSP/qIAAABu7+7vcAPvvfvvoQAAAH/+td5wBO//zv+RAAAATvdO/SAC7/7//XAAAAPvuv/7EAHP///+wgAAAY//nvcAAb////5wAAAATvzPwQABjv/v/rEAAABf//9wAAAa///+ggAAAI/6zjAAAALf///7EAABvpr4EAAAAE7//+QAAAf5r7EAAAAAA9/uwwAAT//9IAAAAAAAKv/9cSj//nEAAAAAAAAASu///9dRAAAAAAAAAAAAFIy3MAAAAAAA" },
    cipher = { 48, 37, "76,34,40,0,-38,34;77,34,40,0,-38,34;78,34,40,0,-38,34;79,34,40,0,-38,34;80,34,40,0,-38,34;81,34,40,0,-38,34;82,34,40,0,-38,34;83,34,40,0,-38,34;84,34,40,0,-38,34;85,34,40,0,-38,34;86,34,40,0,-38,34;87,34,40,0,-38,34;88,34,40,0,-38,34;89,34,40,0,-38,34;90,34,40,0,-38,34;65,34,40,0,-38,34;66,34,40,0,-38,34;67,34,40,0,-38,34;68,34,40,0,-38,34;69,34,40,0,-38,34;70,34,40,0,-38,34;71,34,40,0,-38,34;72,34,40,0,-38,34;73,34,40,0,-38,34;74,34,40,0,-38,34;75,34,40,0,-38,34", "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKrIAAAAAAAAAAAAAAAAAAAC/+wAAAAAAAAAAAAAAAAAAAN/7AAAAAAAAAAAAAAAAAAAG//8QAAAAAAAAAAAAAAAAAAz//3AAAAAAAAAAAAAAAAAAX///wAAAAAAAAAAAAAAAAADf/5/zAAAAAAAAAAAAAAAABf/7DvoAAAAAAAAAAAAAAAAN//YI/xAAAAAAAAAAAAAAAF//8gHvcAAAAAAAAAAAAAAAz//AAI/gAAAAAAAAAAAAAAX//4AAL/UAAAAAAAAAAAAADP//IAAM/AAAAAAAAAAAAABf//wAAAb/QAAAAAAAAAAAAN//9wAAAO+wAAAAAAAAAAAG///yAAAAj/QAAAAAAAAAAA3//8AAAAAv+wAAAAAAAAAAf///YAAAAAv/UAAAAAAAAAHv//4Qb+QABf/QAAAAAAAAB///+QH//gAA7/cAAAAAAAAe///yAf//AACP/hAAAAAAAH///6AAr/gAAB//kAAAAAAA3///IAACIAAACv/yAAAAAAb///oAAAAAAAAE//oAAAAADf//8gAAAAAAAADP/yAAAABP//+gAAAAAAAAAG//oAAAAK///yAAAAAAAAAAH//xAAAB///5AAAAAAAAAAAK//gAAAb///QiIAAAAAAAIiX//QAAC///////////////////QAAP//////////////////+AAA7//////////////////1AABv//7MuqqqqqqpmpiYiFAAAAEyAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAATAAAAAAAAAAAAAAAAAAAAAJ0AAAAAAAAAAAAAAAAAAAAArQAAAAAAAAAAAAAAAAAAAATfZBAAAAAAAAAAAAAAAAA67////GAAAAAAAAAAAAAAGv///////UAAAAAAAAAAAATv////////+AAAAAAAAAAAT///////////kAAAAAAAAAL////////////4AAAAAAAAHf//6Dj/Fb////9AAAAAAACP//oQCv8ABd///8AAAAAAAv//kAAL/xAAHP//9QAAAAAJ//kAAAz/IAAB3//7AAAAAB7/wAAADv8wAAA///8AAAAAT/9AAAAP/1AAAAr//0AAAACf/AAAAB//cAAABP//UAAAAL/2AAAAL/+AAAAA//+AAAAAz/MAAAAv/6AAAADP/3AAAADf8gAAAF//sAAAAK//QAAAAM/yAAAAX//AAAAAT/oAAAAAv/QAAABf/9AAAABf9QAAAACP+AAAAI//8AAAAL/xAAAAAE/9EAAAj//wAAAE/6AAAAAADf+AAACP//AAAA3/MAAAAAAH//QAAI//8AAAv/sAAAAAAADf/kAAr//wAAv/8gAAAAAAAD//+ACv//AEz/9QAAAAAAAABv//17//9K//9gAAAAAAAAAAT/////////9gAAAAAAAAAAAD3///////5QAAAAAAAAAAAAAH3/////gQAAAAAAAAAAAAAAAEr//lAAAAAAAAAAAAAAAAAAA//7AAAAAAAAAAAAAAAAAAAA//kAAAAAAAAAAAAAAAAAAACv9gAAAAAAAAAAAAAAAAAAAF/yAAAAAAAAAAAAAAAAAAAAAyAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACWJqoYwAAAAAAAAAAAAAAF8//////6TAAAAAAAAAAAAf/////7///+gAAAAAAAAACz//+hBAAFIv/UAAAAAAAAC7//4AAAAAAABUAAAAAAAAC7//0AAAAAAAAAAAAAAAAAB3//0AAAovf/aYAAAAAAAAAr//3AAK//////+UAAAAAAAX//8AAX////////6AAAAAADf//UAb////+zN//+AAAAABv//0AX///+kAAAn7/AAAAAM//9wHf//9QAAAAAZgAAAAC///zCP//9gAAAAAAAAAAAAb//+AN//+wAAAAAAAAAAAACv//oC///1AAAAAAAAAAAAAM//+AX///IAAAAAAAAAAAAA7//3Bv//8AAAAAAAAAAAAAD///gG///yAAAAAAAAAAAAAM//+AX///QAAAAAAAAAAAAAz//4Av//+QAAAAAAAAAAAACv//sA3//+EAAAAAAAAAAAAH///xCP//+AAAAAAAAAAAAAH///YC////YAAAAAB6EAAAAL///ACP///3AAAAO/8gAAAAT///UAz////YVYz/+gAAAAAL///iAe////////+wAAAAAAHv//sAG///////+gAAAAAAAE///7EAbf////1AAAAAAAAABv///CAASKqoMAAAAAAAAAAAb///5wAAAAAAAAAAAAAAAAAG////6EEAJHnfQAAAAAAAAAA9//////////+QAAAAAAAAAAGP////////+xAAAAAAAAAAAAGN//////xQAAAAAAAAAAAAAABHq8uXMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGsoSJFiKrM3////MsgAAAADP///////////////9AAAAAv////////////////9QAAAC/////////////////1AAAAD/////////////////UAAAAP//xVVXeIiHVVXv//9QAAAA//+QAAAAAAAACf///1AAAAD//4AAAAAAAABv+///UAAAAP//UAAAAAAAA//A3/8gAAAA3/9AAAAAAAAu/BDP/yAAAADP/yAAAAAAAc/BAK//EAAAAM//AAAAAAAM/iAAn/8AAAAAz/4AAAAAAL/0AACP/QAAAACv/AAAAAAK/0AAAI/8AAAAAK/8AAAAAK/1AAAAb/oAAAAAr/oAAAAL/4AAAABf+gAAAACf+gAAAL/5AAAAAF/4AAAAAI/6AAAb/8AAAAAAX/cAAAAAj/gAAs/9EAAAAABf9gAAAACP+AAd/+IAAAAAAF/1AAAAAI/4Au//YAAAAAAAX/UAAAAAj/gu//gAAAAAAABf9QAAAACP+u//oAAAAAAAAF/1AAAAAI////wQAAAAAAAAX/UAAAAAr///4gAAAAAAAABf9QAAAACv//9SNDNDMiIiI3/1AAAAAK////////////////YAAAAAz///////////////9AAAAABv///////////+3KpQAAAAAAEiI0VVVVQiIgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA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4AAAAAAAAAAAAAAAAAAAAc9gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAleIhjAAAAAAAAAAAAAAAAW//////oIAAAAAAAAAAAAG3////////4AAAAAAAAAAAr///////////SAAAAAAAAAu///+rP/c////5AAAAAAAAu///WAK/8Ao////MAAAAAAu//+hAAz/0AAs///RAAAAAM//+AAADP/wAACv//gAAAAH//+gAAAM//AAAAv//iAAAB7//hAAAAz/8AAAAe//cAAAf//2AAAADP/wAAAAX//QAADP//EAAAAK/9AAAAAM//EAAf//wAAAAAr/wAAAAAj/9AAE///azMy6rf/nVVVVWP/1AAX///////////////////UABf//////////////////9QAF///iIiIiJ/+yIiIiIc/xAAP///QAAAAE/6AAAAAAz+AAAO//+gAAAAL/gAAAAAH/wAAAr///MAAAAP+AAAAABf9wAABf///AAAAA74AAAAAM/yAAAA3///kAAADPgAAAAH/6AAAABf///5AAAK9gAAAF/+IAAAAAr///+hAAr1AAAH//YAAAAAAM////1QCPUAA8//YAAAAAAAHP////2K9ljP//YAAAAAAAABz//////////+YAAAAAAAAAAI/////////7IAAAAAAAAAAAAp//////+1AAAAAAAAAAAAAAAVm8y6YgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABe+QAAAAAAAAAAAAAAAAAABv//YAAAAAAAAAAAAAAAAAA///+gAAAAAAAAAAAAAAAAAe///+IAAAAAAAAAAAAAAAAM////+gAAAAAAAAAAAAAAAJ//////YAAAAAAAAAAAAAAF////r//xAAAAAAAAAAAAAD////sE//wAAAAAAAAAAAABz///4QBP/4AAAAAAAAAAAAr///9AAAX/9AAAAAAAAAAAf///+AAAAG/+IAAAAAAAAAP///+gB1AACP/AAAAAAAAAHv///BANoAAAr/sAAAAAAAC////BAC/AAAAL/5AAAAAACP///RAAT8AAAAHP9gAAAABf///iAAB/4AAAAC7/YAAAAu///iAAAJ/wAAAAAu/2AAAK///SAAAAv/AAAAAAb/8AAAz//xAAAADP8AAAAACf/QAAB///gAAAAP/xAAAACP/zAAAAr//zAAAA//EAAABv/4AAAAAL//4QAAD/8AAABv/7AAAAAAC//6AAAP/wAABf/9EAAAAAAAv/+AAAz+AABP//MAAAAAAAAc//UACvwAAu//YAAAAAAAAAHP/zAExQAd//kAAAAAAAAAAC7/0QAAAM//sAAAAAAAAAAAAu/8EAAI//4QAAAAAAAAAAAAT/+wAF//8wAAAAAAAAAAAAAG//gC//9QAAAAAAAAAAAAAACf/3z/+AAAAAAAAAAAAAAAAAz////AAAAAAAAAAAAAAAAAAd///RAAAAAAAAAAAAAAAAAAP//zAAAAAAAAAAAAAAAAAAAG/lAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAyAAAAAAAAAAAAAAAAAAAACPoAAAAAAAAAAAAAAAAAAACf8wAAAAAAAAAAAAAAAAAACP9gAAAAAAAAAAAAAAAAAACP+gAAAAAAAAAAAAAAAAAACP/AAAAAAAAAAAAAAAAAAABv/hAAAAAAAAAAAAAAAAAACP/0AAAAAAAAAAAAAAAAAACf/2AAAAAAAAAAAAAAAAAAC//4AAAAAAAAAAAAAAAAAAHP/8AAAAAAAAAAAAAAAAAALP/+EAAAAAAAAAAAAAAAAALv//QAAAAAAAAAAAAAAAAAT///YAAAAAAAAAAAAAAAAAT////MqqiHVTEAAAAAAAAAL////////////4AAAAAAAABf////////////9AAAAAAAAC/////////////3AAAAAAAABu////////////IAAAAAAAAAAiVXiaqs////QAAAAAAAAAAAAAAAAAv///QAAAAAAAAAAAAAAAAAr///QAAAAAAAAAAAAAAAAAf///QAAAAAAAAAAAAAAAAAX//+IAAAAAAAAAAAAAAAAAP//+IAAAAAAAAAAAAAAAAALv/+IAAAAAAAAAAAAAAAAADP//QAAAAAAAAAAAAAAAAACv//UAAAAAAAAAAAAAAAAAB///YAAAAAAAAAAAAAAAAABf//cAAAAAAAAAAAAAAAAAAe//kAAAAAAAAAAAAAAAAAAK//kAAAAAAAAAAAAAAAAAAD//cAAAAAAAAAAAAAAAAAAAP+UAAAAAAAAAAAAAAAAAAAACEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIjVVVVVTIAAAAAAAAABIrO//////////yRAAAAAADP//////////////sAAAAAAM//////////////9wAAAAAABZ3/////////yoUQAAAAAAAAAAI1Wv//MgAAAAAAAAAAAAAAAAAJ//8QAAAAAAAAAAAAAAAAAAr//yAAAAAAAAAAAAAAAAAADP//QAAAAAAAAAAAAAAAAAAM//9QAAAAAAAAAAAAAAAAAAz//1AAAAAAAAAAAAAAAAAADP//UAAAAAAAAAAAAAAAAAAM//9QAAAVEAAAAAAAAAAAAAz//1AABP/iAAAAAAAC3BAADP//UAAM//sAAAAAAAj/UAAL//9QAAz//AAAAAAAA/4gAAr//1AAB//1AAAAAAAAAAAACP//UAAAWFAAAAAAAAAAAAAH//9QAAAAAAAAAAAAAAAAAAX//1AAAAAAAAAAAAAAAAAAA///UAAAAAAAAAAAAAAAAAAB//9QAAAAAAAAAAAAAAAAAADv/1AAAAAAAAAAAAAAAAAAAM//UAAAAAAAAAAAAAAAAAAAr/8wAAAAAAAAAAAAAAAAAACP/yAAAAAAAAAAAAAAAAAAAF//EAAAAAAAAAAAAAAAAAAAT/4AAAAAAAAAAAAAAAAAAAAP+wAAAAAAAAAAAAAAAAAAAAv4AAAAAAAAAAAAAAAAAAAAAmAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABSAAAAAAAAAAAAB/oAAAAAAvoAAAAAAAAAAAAO/0AAAAAF+wAAAAAAAAAAAC//gAAAAAX8AAAAAAAAAAAAX/+gAAAABvwAAAAAAjAAAABf/8AAAAAG/AAAAABf+gAAAH//wAAAAAb8AAAAAL//AAAAj//AAAAABfwAAAAAn/0AAACP/9AAAAAF/AAAAAAYogAAAG//wAAAAAX8AAAAAAAAAAAAX//AAAAABf8AAAAAAAAAAABf/8AAAAAC/wAAAAAAAAAAAF//wAAAAAL/AAAAAAAAAAAAT//AAAAAAv8gAAAAAAAAAAAv/7AAAAAC/yAAAAAAAAAAAC//oAAAAAL/QAAAAAAAAAAAH/+wAAAAAv9gAAAAAAAAAAAP/6AAAAAA/6AAAAAAAAAAAB//oAAAAADf4QAAAAAAAAAAT/+AAAAAAJ/4AAAAAAAAAACP/1AAAAAAT/8gAAAAAAAAAf//EAAAAAAN/8AAAAAAAAAK//oAAAAAAAX//CAAAAAAAK//8gAAAAAAAL//5wAAAABM//+AAAAAAAAALv//6WVFjP//+gAAAAAAAAAC3/////////+wAAAAAAAAAAAb////////9wAAAAAAAAAAAABc//////ogAAAAAAAAAAAAAAAnqrqFEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAASkAAAAAAGlAAAAAAAAAAAAP/4AAAAAAv4gAAAAAAAAAAC//wAAAAAA34AAAAAAAAAAAv/8AAAAAACP8QAAAAAAAAAI//kAAAAAAC/2AAAAAAAAAA7/9QAAAAAAC/wAAAAAAAAAP//xAAAAAAAF/0AAAAAAAACP/6AAAAAAAADvoAAAAAAAAM//UAAAAAAAAI/xAAAAAAAC//0AAAAAAAAAL/cAAAAAAAb/+AAAAAAAAAAM/AAAAAAAC//yAAAAAAAAAAb/QAAAAAAv/5AAAAAAAAAAAe+gAAAAAH//MAAAAAAAAAAAr/IAAAAAz/wAAAAAAAAAAABf+AAAAAL/9QAAAAAAAAAAAA7+EAAACP/QAAAAAAAAAAAACf9wAAAN/4AAAAAAAAAAAAAE/9EAAD//IAAAAAAAAAAAAADv9gAAn/sAAAAAAAAAAAAAAI/9AADv9gAAAAAAAAAAAAAAL/9gBf/xAAAAAAAAAAAAAAAM/9AK/7AAAAAAAAAAAAAAAAX/9h//cAAAAAAAAAAAAAAAAO/8X/8gAAAAAAAAAAAAAAAAj//v/QAAAAAAAAAAAAAAAAAv///4AAAAAAAAAAAAAAAAAAr///QAAAAAAAAAAAAAE1eIiv//9VVVQQAAAAAAAADP///////////9AAAAAAAAAJ3////////uy6UAAAAAAAAAAAAREC36AAAAAAAAAAAAAAAAAAAAACAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARSAAAAAAAAAAAAAAAAAAAF7//DAAAAAAAAAAAAAAAAAJ////9gAAAAAAAAAAAAAAAH//////YAAAAAAAAAAAAAAD//o17//0AAAAAAAAAAAAAAz/YAAu//0QAAAAAAAAAAAAb/UAAAX//5AAAAAAAAAAAADPUAAAAJ//9AAAAAA1AAAAALUAAAAAHv/8AAAAA/9AAAAAAAAAAAAF//+QAAAu/yAAAAAAAAAAAAC///UAAc/8AAAAAAAAAAAAAB7//0Ac//UAAAAAAAAAAAAABP//++//wAAAAAAAAAKIQAAAb/////4gAAAAAAAAr//8MAAF////4gAAAAAAAAv////kAAA6//oQAAAAAAAAn/+a//8gAAACAAAAAAAAAAP/4wB//9EAAAAAAAAAAAAAC/8gAAn/+gAAAAAAAAAAAABP9gAAAN//QAAAAAAyAAAAAK+gAAAAP//AAAAABPsAAAAAvAAAAAAJ//gAAAAu9QAAAAAAAAAAAAHv/zAAAd/QAAAAAAAAAAAAAF//4gAL/1AAAAAAAAAAAAAACf/+RN/6AAAAAAAAAAAAAAAAv////8EAAAAAAAAAAAAAAAAJ///8EAAAAAAAAAAAAAAAAABJzHAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAJVaIqqzMzv////9wAAAAAAv///////////////IAAAAADP//////////////8QAAAAAC//ZVV4iqrMzN//9wAAAAAABf/RAAAAAAAAz/+wAAAAAAAAn/wAAAAAAAj//RAAAAAAAAAM/6AAAAAAP//zAAAAAAAAAALv+QAAAADf/3AAAAAAAAAAAE//UAAACf/6AAAAAAAAAAAACf/zAABf/+EAAAAAAAAAAAAAz/4gAu//QAAAAAAAAAAAAAA//8EM//gAAAAAAAAAAAAAAAf/+6//wAAAAAAAAAAAAAAAAL////8gAAAAAAAAAAAAAAAALv//9wAAAAAAAAAAAAAAAAAG///AAAAAAAAAAAAAAAAAAAz//6AAAAAAAAAAAAAAAAAAr///9QAAAAAAAAAAAAAAAAf////+IAAAAAAAAAAAAAAAT///v/+wAAAAAAAAAAAAAALv//oM//YAAAAAAAAAAAAAHf//8gLv/yAAAAAAAAAAAADP//9gAF//wAAAAAAAAAAACP///AAACf/5AAAAAAAAAABv///zAAAAz/9QAAAAAAAABP///4AAAAAc//IAAAAAAAAd///8AAAAAALv/BAAAAAAAM////IAAAAAAD//oAAAAAAJ//////zLqqqIjf/4AAAAAB////////////////8AAAAAL////////////////AAAAAAL///////////MqIZRAAAAAAGv/+zLqYZSIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPBAAAAAAAAAAAAAIcAAAAACPUAAAAAIAAAAAAH/1AAAAAJ9wAAAAX1AAAAAAr/kAAAAAr4AAAACPkAAAAADP/AAAAADPoAAAAK/AAAAAAM//AAAAAO+gAAAAz/EAAAAAz/8gAAAB/7AAAADP9AAAAADP/yAAAAP/sAAAAN/2AAAAAM//UAAABf/AAAAA//kAAAAAr/9QAAAI/8AAAAD//AAAAACv/3AAAAr/0AAAAf/8AAAAAI//4wAADP/wAAAJ//wAAAAAL///kwAO//AABc//+QAAAAAJ////65//+Jz////zAAAAAACv/////////////4AAAAAAAAbv///////////4AAAAAAAAACjf/////////DAAAAAAAAAAAAR77////rgwAAAAAAAAAAAAAACP//cQAAAAAAAAAAAAAAAAAI//9QAAAAAAAAAAAAAAAAAAr//1AAAAAAAAAAAAAAAAAACv//UAAAAAAAAAAAAAAAAAAK//9gAAAAAAAAAAAAAAAAAAr//3AAAAAAAAAAAAAAAAAACv//UAAAAAAAAAAAAAAAAAAK//9QAAAAAAAAAAAAAAAAAAn//0AAAAAAAAAAAAAAAAAACP//IAAAAAAAAAAAAAAAAAAG//8AAAAAAAAAAAAAAAAAAAT//AAAAAAAAAAAAAAAAAAAAf/4AAAAAAAAAAAAAAAAAAAAv/IAAAAAAAAAAAAAAAAAAAAXMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACAAAAAAAAAAAAIkVomrzP///2AAAAAAAAG+////////////8wAAAAAAAb7////////////2AAAAAAAAAAJVeKrN//////IAAAAAAAAAAAAAAAACb///sAAAAAAAAAAAAAAAAADP//8wAAAAAAAAAAAAAAAAB///+gAAAAAAAAAAAAAAAAAu///yAAAAAAAAAAAAAAAAAK///4AAAAAAAAAAAAAAAAAF///9EAAAAAAAAAAAAAAAAB7///QAAAAAAAAAAAAAAAAAn///kAAAAAAAAAAAAAAAAAP///wAAAAAAAAAAAAAAAAADf//8wAAAAAAAAAAAABHiqq///+kIAAAAAAAAAAADP//////////gAAAAAAAAAAf//////////+gAAAAAAAAAAj////////slRAAAAAAAAAAAANX///4MgAAAAAAAAAAAAAAAAb//6AAAAAAAAAAAAAAAAAAHv/9EAAAAAAAAAAAAAAAAACv//QAAAAAAAAAAAAAAAAABf//kAAAAAAAAAAAAAAAAAAd//wQAAAAAAAAAAAAAAAAAK//8wAAAAAAAAAAAAAAAAAG//+AAAAAAAAAAAAAAAAAAC///AAAAAAAAAAAAAAAAAAB3//4VoiIZUIAAAAAAAAAAAr///////////yEAAAAAAAAL/////////////8AAAAAAAAf////////////yAAAAAAAAAb/////3MqYZSAAAAAAAAAAAAIRAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA==" },
}

---------------------------------------------------------------- helpers
local function round(v) return floor(v + 0.5) end
local function clamp(v, a, b) if v < a then return a elseif v > b then return b end return v end
local function lerp(a, b, t) return a + (b - a) * t end
local function inside(px, py, x, y, w, h) return px >= x and px < x + w and py >= y and py < y + h end
local function smooth(t) t = clamp(t, 0, 1) return t * t * (3 - 2 * t) end
local function easeOut(t) t = 1 - clamp(t, 0, 1) return 1 - t * t * t end
local function easeIO(t)
    t = clamp(t, 0, 1)
    if t < 0.5 then return 4 * t * t * t end
    local u = 2 - 2 * t
    return 1 - u * u * u / 2
end
local function trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
-- rest: with nothing moving, the interface is only refreshed a few times per second
local Q = { on = true, till = 0, beat = 0, seen = 0, cost = 0, mx = 0, my = 0, over = false }
-- eases a value towards its target; the second result tells whether it is still moving
local function approach(v, target, dt, rate)
    if v == target then return v, false end
    Q.on = true
    v = v + (target - v) * (1 - exp(-rate * dt))
    if abs(v - target) < 0.004 then v = target end
    return v, true
end
-- spring with an exact solution: stable at any frame rate
local function spring(x, eps) return { x = x, v = 0, e = eps or 0.002 } end
local function pull(s, target, w, z, dt)
    if s.x == target and s.v == 0 then return false end
    Q.on = true
    local d, v = s.x - target, s.v
    if z >= 1 then
        local c, e = v + w * d, exp(-w * dt)
        s.x, s.v = target + (d + c * dt) * e, (v - w * c * dt) * e
    else
        local wd = w * sqrt(1 - z * z)
        local e, c, si = exp(-z * w * dt), cos(wd * dt), sin(wd * dt)
        local b = (v + z * w * d) / wd
        s.x, s.v = target + e * (d * c + b * si), e * (v * c - (z * w * b + wd * d) * si)
    end
    if abs(s.x - target) < s.e and abs(s.v) < s.e * w then s.x, s.v = target, 0 end
    return true
end
local function snap(s, x) s.x, s.v = x, 0 end

local function fire(cb, a, b, c, d)
    if type(cb) ~= "function" then return end
    task.spawn(function()
        local ok, e = pcall(cb, a, b, c, d)
        if not ok then warn("[Cryptid] error in your callback: " .. tostring(e)) end
    end)
end

---------------------------------------------------------------- color and themes
local CC = {}
local function C(r, g, b)
    r, g, b = floor(r + 0.5), floor(g + 0.5), floor(b + 0.5)
    local k = r * 65536 + g * 256 + b
    local c = CC[k]
    if not c then c = { r = r, g = g, b = b, k = k, c = RGB(r, g, b) }; CC[k] = c end
    return c
end
local function hex(s) return C(tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16)) end
local function mix(a, b, t)
    if t <= 0.02 then return a elseif t >= 0.98 then return b end
    t = floor(t * 24 + 0.5) / 24
    return C(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t)
end
local K = { black = hex("000000"), white = hex("FFFFFF"), fly = hex("EDF58A"), good = hex("3FA65A"), warn = hex("E6A324"), bad = hex("D9323C") }
local THEMES = {}
local function list(s) local o = {} for h in s:gmatch("%x+") do o[#o + 1] = hex(h) end return o end
do
-- name, dark page, paper, ink, soft ink, accent, foil, leather, invisible ink, lamp, card and its opacity
local function add(name, dark, P, ink, soft, A, G, L, uv, lamp, card, ca)
    local t = { name = name, dark = dark, P = list(P), ink = hex(ink), soft = hex(soft), A = list(A), G = list(G), L = list(L),
        uv = hex(uv), lamp = hex(lamp), card = hex(card), ca = ca }
    t.acc, t.gold, t.paper = t.A[3], t.G[3], t.P[4]
    t.sclera = dark and t.P[1] or hex("F9F0D6")
    t.cream = dark and t.G[4] or hex("F8EBCB")
    t.cloth = {}
    for i, c in ipairs(list("9A2E22 3F6443 2F5570 A06A1C 5D3C60 2D6B66")) do t.cloth[i] = dark and mix(c, t.L[2], 0.5) or c end
    THEMES[#THEMES + 1] = t
    THEMES[name] = t
end
add("Journal", false, "5A3D1E B08C56 E3CD9C F6E8C6", "2A1B10", "6E5535", "3E0A08 8E1F19 B8321F F59A7E", "4A2B08 A9742A E2B354 FFF0B8", "1C0807 4A1512 7A2A20 B4593F", "0B8F86", "5B3DF0", "FFF8E2", 0.50)
add("Fieldwork", false, "3E4A38 8E9B7E D0D8B8 EEF3DE", "18281F", "55664F", "06251E 14584A 1F7F66 9FE3C6", "4A3A08 9C8230 D8BE5E FFF6C4", "07120F 14302A 28524A 5E9484", "9A2FA8", "7A3CFF", "FBFDEF", 0.52)
add("Blacklight", true, "05041A 120E3A 1D1756 352C90", "C9FBF2", "8A90D2", "2A0838 8A1FA0 E04BFF FFC2FF", "0B3B46 1E9BA8 5FF0E6 E8FFFD", "04030F 0C0926 191246 3B2F8C", "7CFFEA", "8A4BFF", "3A3292", 0.42)
add("Pines", true, "08100B 13211A 20352A 3A5946", "ECF3D8", "9DB596", "3B1E06 A0560F F08A24 FFD29A", "3A3410 8F8030 DCCB62 FFFBD0", "050A06 112015 1E3927 4B7A55", "A6FFB4", "35C07A", "3C5E4A", 0.42)
add("Oddity", true, "050505 100F0D 1C1A15 34302A", "FFE15A", "B39F5E", "04222B 0C7F99 1FD0F0 C8FAFF", "4A3A00 B08E00 FFD91F FFF9C0", "020202 0C0B07 1A180F 4A431C", "4DEBFF", "2E7BFF", "34302A", 0.55)
add("Dusk", true, "1C0A20 371736 552649 824064", "FFEBD6", "D7A3A6", "4A1208 C2411C FF7A3D FFD2A6", "4A1F10 B86A34 FFB36B FFF0D8", "0E0412 240A2A 411847 84406F", "FFD98A", "FF4F8B", "7C4163", 0.42)
end
local T = THEMES[CFG.Theme] or THEMES[1]

---------------------------------------------------------------- textures: the theme palette is inserted into each PNG
local texture, compose, tinted, codes, FONT, CH
do
local band, bxor, rsh, byte = bit32.band, bit32.bxor, bit32.rshift, string.byte
local CRC = {}
for i = 0, 255 do
    local c = i
    for _ = 1, 8 do if c % 2 == 1 then c = bxor(0xEDB88320, rsh(c, 1)) else c = rsh(c, 1) end end
    CRC[i] = c
end
local function crc(s, open)
    local c = 4294967295
    for i = 1, #s do c = bxor(CRC[band(bxor(c, byte(s, i)), 255)], rsh(c, 8)) end
    return open and c or bxor(c, 4294967295)
end
local function u32(n) return char(floor(n / 16777216) % 256, floor(n / 65536) % 256, floor(n / 256) % 256, n % 256) end
local function stops(st, t)
    t = clamp(t, 0, 1) * (#st - 1)
    local i = min(floor(t), #st - 2)
    local a, b, f = st[i + 1], st[i + 2], t - i
    return a.r + (b.r - a.r) * f, a.g + (b.g - a.g) * f, a.b + (b.b - a.b) * f
end
local GRAD = { F = list("B33A08 FF8A1E FFD66B FFFBE8"), ["1"] = list("0C2E14 1F6B33 3FA65A B6F0C0"), ["2"] = list("4A2A04 A8660C E6A324 FFE9A8"), ["3"] = list("3E0508 961420 D9323C FFA9A0") }
local FLAT = { K = K.black, W = K.white, k = K.black, y = K.fly, T = hex("E2CC80") }
local PICK = {
    I = function() return T.ink end, V = function() return T.uv end, v = function() return T.lamp end, a = function() return T.acc end, g = function() return T.gold end,
    o = function() return T.cream end, l = function() return T.L[1] end, x = function() return T.A[1] end, p = function() return T.P[1] end, s = function() return T.soft end,
}
local function tone(l, t)
    if l == "H" then local c = Color3.fromHSV(t % 1, 1, 1) return c.R * 255, c.G * 255, c.B * 255 end
    if l == "S" then return stops({ T.sclera, T.ink }, t) end
    local g = GRAD[l] or (l == "P" or l == "A" or l == "G" or l == "L") and T[l]
    if g then return stops(g, t) end
    local c = FLAT[l] or PICK[l]()
    return c.r, c.g, c.b
end
local function dress(head, tail, colors)
    local body = "PLTE" .. colors
    return head .. u32(#colors) .. body .. u32(crc(body)) .. tail
end
local TEX = {}
-- ov replaces the first material, for example the color of an icon
function texture(name, ov)
    local a = ASSETS[name]
    local set = TEX[name]
    if not set then
        set = { raw = base64decode(a[2]), mats = {} }
        for l, n in a[1]:gmatch("(%a)(%d+)") do set.mats[#set.mats + 1] = { l, tonumber(n) } end
        TEX[name] = set
    end
    local key = (ov or "") .. ":" .. T.name
    local data = set[key]
    if data then return data end
    local out = {}
    for i, m in ipairs(set.mats) do
        local l, n = i == 1 and ov or m[1], m[2]
        for k = 0, n - 1 do
            local r, g, b = tone(l, k / (n - 1))
            out[#out + 1] = char(clamp(round(r), 0, 255), clamp(round(g), 0, 255), clamp(round(b), 0, 255))
        end
    end
    data = dress(set.raw:sub(1, 33), set.raw:sub(34), table.concat(out))
    set[key] = data
    return data
end

-- text: whole words are assembled into one 4-bit PNG (Matcha has no handwritten font)
FONT = {}
for name, f in pairs(LETTERS) do
    local F = { em = f[1], cap = f[2], data = base64decode(f[4]), g = {}, key = name .. ":" }
    local at = 0
    for c, w, h, x, y, a in f[3]:gmatch("(%d+),(%d+),(%d+),(-?%d+),(-?%d+),([%d%.]+)") do
        w, h = tonumber(w), tonumber(h)
        F.g[tonumber(c)] = { w = w, h = h, x = tonumber(x), y = tonumber(y), a = tonumber(a), p = at }
        at = at + floor((w * h + 1) / 2)
    end
    FONT[name] = F
end
local CODES, nCodes = {}, 0
CH = {}
for i = 32, 126 do CH[i] = char(i) end
function codes(s)
    local o = CODES[s]
    if o then return o end
    o = {}
    local i, n = 1, #s
    while i <= n do
        local b = byte(s, i)
        local len = b < 128 and 1 or (b >= 240 and 4 or (b >= 224 and 3 or 2))
        local c = b
        if len > 1 then
            c = b % (len == 2 and 32 or (len == 3 and 16 or 8))
            for k = 1, len - 1 do c = c * 64 + (byte(s, i + k) or 128) % 64 end
        end
        if not CH[c] then CH[c] = s:sub(i, i + len - 1) end
        o[#o + 1] = c
        i = i + len
    end
    nCodes = nCodes + 1
    if nCodes > 1500 then CODES, nCodes = {}, 1 end
    CODES[s] = o
    return o
end
local TRNS
do
    local a = {}
    for i = 0, 15 do a[i + 1] = char(i * 17) end
    local b = "tRNS" .. table.concat(a)
    TRNS = u32(16) .. b .. u32(crc(b))
end
local IEND = u32(0) .. "IEND" .. u32(crc("IEND"))
local px, row = {}, {}
local spread = table.unpack or unpack
-- the pixels of a letter that have ink, unpacked the first time it is used
local function dots(F, g)
    local gx, gy, gv, n, at = {}, {}, {}, 0, g.p
    for k = 0, g.w * g.h - 1 do
        local b = byte(F.data, at + floor(k / 2) + 1)
        if k % 2 == 0 then b = rsh(b, 4) else b = b % 16 end
        if b > 0 then n = n + 1; gx[n], gy[n], gv[n] = k % g.w + g.x + 1, floor(k / g.w) + g.y, b end
    end
    g.dx, g.dy, g.dv = gx, gy, gv
end
function compose(s, F)
    local x, x0, x1, y0, y1, gl = 0, 1e9, -1e9, 1e9, -1e9, {}
    for _, c in ipairs(codes(s)) do
        local g = F.g[c]
        if g then
            if g.w > 0 then
                local at = round(x)
                gl[#gl + 1] = { g, at }
                x0, x1, y0, y1 = min(x0, at + g.x), max(x1, at + g.x + g.w), min(y0, g.y), max(y1, g.y + g.h)
            end
            x = x + g.a
        end
    end
    if #gl == 0 then return nil end
    local W, H = x1 - x0, y1 - y0
    W = W + W % 2
    for i = 1, W * H do px[i] = 0 end
    for _, e in ipairs(gl) do
        local g, off = e[1], e[2] - x0
        if not g.dv then dots(F, g) end
        local gx, gy, gv = g.dx, g.dy, g.dv
        for i = 1, #gv do
            local at, v = (gy[i] - y0) * W + gx[i] + off, gv[i]
            if v > px[at] then px[at] = v end
        end
    end
    -- PNG with uncompressed data: header, rows and both checksums in a single pass
    local len = H * (W / 2 + 1)
    local start = "IDAT\120\1\1" .. char(len % 256, floor(len / 256), 255 - len % 256, 255 - floor(len / 256))
    local out, A1, B1, c = {}, 1, 0, crc(start, true)
    for r = 0, H - 1 do
        local o, k = r * W, 1
        row[1] = 0
        B1 = B1 + A1
        c = bxor(CRC[band(c, 255)], rsh(c, 8))
        for i = 1, W, 2 do
            local v = px[o + i] * 16 + px[o + i + 1]
            k = k + 1
            row[k] = v
            A1 = A1 + v
            B1 = B1 + A1
            c = bxor(CRC[band(bxor(c, v), 255)], rsh(c, 8))
        end
        A1, B1 = A1 % 65521, B1 % 65521
        out[r + 1] = char(spread(row, 1, k))
    end
    local sum = u32(B1 * 65536 + A1)
    for i = 1, 4 do c = bxor(CRC[band(bxor(c, byte(sum, i)), 255)], rsh(c, 8)) end
    local ih = "IHDR" .. u32(W) .. u32(H) .. "\4\3\0\0\0"
    return { w = W, h = H, x = x0, y = y0, head = "\137PNG\r\n\26\n" .. u32(13) .. ih .. u32(crc(ih)),
        tail = TRNS .. u32(len + 11) .. start .. table.concat(out) .. sum .. u32(bxor(c, 4294967295)) .. IEND,
        set = {}, key = (#codes(s) > 1 and "T" or "t") .. F.key .. s }
end
function tinted(e, c)
    local d = e.set[c.k]
    if not d then d = dress(e.head, e.tail, char(c.r, c.g, c.b):rep(16)); e.set[c.k] = d end
    return d
end
end

---------------------------------------------------------------- text measures
local OX, OY, S, A = 0, 0, 1, 1            -- window origin and scale, global opacity
local textW, can, prevC, nextC, fit, wrap
do
local WC, WCn = {}, 0
-- does the journal's handwriting have every letter of this text? otherwise Matcha's own font is used
function can(s, font)
    local g = FONT[font].g
    for _, c in ipairs(codes(s)) do if not g[c] then return false end end
    return true
end
function textW(s, size, font)
    font = font or "body"
    local key = font .. s
    local u = WC[key]
    if not u then
        local F = FONT[font]
        u = 0
        if can(s, font) then for _, c in ipairs(codes(s)) do u = u + F.g[c].a end u = u / F.em
        else u = #codes(s) * 0.44 end
        if WCn > 900 then WC, WCn = {}, 0 end
        WC[key] = u; WCn = WCn + 1
    end
    return u * size
end
function prevC(s, i)
    if i <= 0 then return 0 end
    i = i - 1
    while i > 0 do
        local b = s:byte(i + 1)
        if b < 128 or b >= 192 then break end
        i = i - 1
    end
    return i
end
function nextC(s, i)
    if i >= #s then return #s end
    i = i + 1
    while i < #s do
        local b = s:byte(i + 1)
        if b < 128 or b >= 192 then break end
        i = i + 1
    end
    return i
end
local FIT, nFit = {}, 0
function fit(s, w, size, font)
    if textW(s, size, font) <= w then return s end
    local key = s .. "|" .. floor(w) .. "|" .. size .. "|" .. (font or "body")
    local r = FIT[key]
    if r then return r end
    local n = #s
    while n > 0 and textW(s:sub(1, n) .. "...", size, font) > w do n = prevC(s, n) end
    r = s:sub(1, n) .. "..."
    nFit = nFit + 1
    if nFit > 400 then FIT, nFit = {}, 1 end
    FIT[key] = r
    return r
end
function wrap(s, w, size, font)
    local out = {}
    for para in (s .. "\n"):gmatch("(.-)\n") do
        local line = ""
        for word in para:gmatch("%S+") do
            local try = line == "" and word or (line .. " " .. word)
            if line ~= "" and textW(try, size, font) > w then out[#out + 1] = line; line = word else line = try end
        end
        out[#out + 1] = line
    end
    return out
end
end

---------------------------------------------------------------- retained drawing: objects are recycled and only what changes is written
-- Remove() is never called: Matcha may crash if objects are deleted while it paints. They are kept for the next load.
local FREE = _G.__CryptidFree or {}
_G.__CryptidFree = FREE
local cur, curN, curZ = nil, 0, 0
local scopes = {}

local function newScope()
    local s = { list = {}, on = false }
    scopes[s] = true
    return s
end
local function release(e)
    if e.v then e.o.Visible = false; e.v = false end
    -- images of whole words are kept by word; past a limit they go to a common pile and are reused for any other
    if e.key:byte(1) == 84 then
        if (FREE.words or 0) < 400 then FREE.words = (FREE.words or 0) + 1 else e.key = "T*" end
    end
    local f = FREE[e.key]
    if not f then f = {}; FREE[e.key] = f end
    f[#f + 1] = e
end
local function take(key, kind)
    local i = curN + 1
    curN = i
    local list = cur.list
    local e = list[i]
    if not e or e.key ~= key then
        if e then release(e) end
        local f, word = FREE[key], key:byte(1) == 84
        if f and #f > 0 then
            e = f[#f]; f[#f] = nil
            if word then FREE.words = FREE.words - 1 end
        elseif word and FREE["T*"] and #FREE["T*"] > 0 then
            f = FREE["T*"]
            e = f[#f]; f[#f] = nil
            e.key = key
        else
            local o = Drawing.new(kind)
            e = { o = o, key = key }
            o.Visible = false
            if kind == "Square" then o.Filled = true
            elseif kind == "Text" then o.Outline = false
            elseif kind == "Circle" then o.Filled = key == "disc"; o.NumSides = 48 end
        end
        list[i] = e
    end
    local z = curZ + i
    if e.z ~= z then pcall(function() e.o.ZIndex = z end); e.z = z end
    return e, e.o
end
local function begin(s, z) cur, curN, curZ = s, 0, z; s.on = true end
local function finish()
    local list = cur.list
    for i = #list, curN + 1, -1 do release(list[i]); list[i] = nil end
end
local function hide(s)
    if not s.on then return end
    s.on = false
    for _, e in ipairs(s.list) do if e.v then e.o.Visible = false; e.v = false end end
end
local function drop(s)
    s.on = false
    for i = #s.list, 1, -1 do release(s.list[i]); s.list[i] = nil end
end
-- opacity and visibility; returns false when there is nothing to paint
local function shade(e, a)
    a = floor(clamp(a * A, 0, 1) * 255 + 0.5)
    if a == 0 then
        if e.v then e.o.Visible = false; e.v = false end
        return false
    end
    if e.a ~= a then
        if not pcall(function() e.o.Transparency = 1 - a / 255 end) then e.o.Transparency = a / 255 end
        e.a = a
    end
    return true
end
local function show(e) if not e.v then e.o.Visible = true; e.v = true end end
local function tint(e, c) if e.c ~= c.k then pcall(function() e.o.Color = c.c end); e.c = c.k end end

local function rectPx(x0, y0, w, h, c, r, a)
    local e, o = take("sq", "Square")
    if w < 0.5 or h < 0.5 then a = 0 end
    if not shade(e, a) then return end
    r = min(round(r), floor(min(w, h) / 2))
    if e.r ~= r then
        if not pcall(function() o.Corner = r end) then
            if not pcall(function() o.Rounding = r end) then pcall(function() o.Thickness = r end) end
        end
        e.r = r
    end
    tint(e, c)
    if e.x ~= x0 or e.y ~= y0 then o.Position = V2(x0, y0); e.x, e.y = x0, y0 end
    if e.w ~= w or e.h ~= h then o.Size = V2(w, h); e.w, e.h = w, h end
    show(e)
end
local function rect(x, y, w, h, c, r, a)
    local x0, y0 = round(OX + x * S), round(OY + y * S)
    local pw, ph = 0, 0
    if w > 0 then pw = max(1, round(OX + (x + w) * S) - x0) end
    if h > 0 then ph = max(1, round(OY + (y + h) * S) - y0) end
    rectPx(x0, y0, pw, ph, c, (r or 0) * S, a or 1)
end
-- fallback for letters outside the handwriting
local F_SYS = (Drawing.Fonts or {}).System or 1
local function native(s, x, cy, size, c, align, a)
    local e, o = take("tx", "Text")
    if s == "" then a = 0 end
    if not shade(e, a or 1) then return end
    if align == 2 then x = x - textW(s, size) end
    local fs = max(8, round(size * 0.8 * S))
    if e.t ~= s then o.Text = s; e.t = s end
    if e.f ~= F_SYS then o.Font = F_SYS; e.f = F_SYS end
    if e.fs ~= fs then o.Size = fs; e.fs = fs end
    local cen = align == 1
    if e.cen ~= cen then o.Center = cen; e.cen = cen end
    tint(e, c)
    local px, py = round(OX + x * S), OY + cy * S
    py = round(cen and py or py - fs / 2)
    if e.x ~= px or e.y ~= py then o.Position = V2(px, py); e.x, e.y = px, py end
    show(e)
end
local INK, OLD, nInk, budget, pending = { body = {}, disp = {}, cipher = {} }, { body = {}, disp = {}, cipher = {} }, 0, 0, false
-- one image per text. cy is the middle of the capital letters; align: nil left, 1 center, 2 right
local function label(s, x, cy, size, c, font, align, a, loose)
    font = font or "body"
    if s == "" then local e = take("none", "Image"); shade(e, 0) return end
    if SHIM.get_noimg() then return native(s, x, cy, size, c, align, a) end
    if not can(s, font) then return native(s, x, cy, size, c, align, a) end
    local t = INK[font][s]
    if t == nil then
        t = OLD[font][s]
        if t ~= nil then INK[font][s] = t; nInk = nInk + 1 end
    end
    if t == nil then
        -- a few new texts per frame, so opening a tab never stalls
        if budget <= 0 then pending = true; local e = take("none", "Image"); shade(e, 0) return end
        t = compose(s, FONT[font]) or false
        budget = budget - (t and t.w * t.h or 50)
        nInk = nInk + 1
        if nInk > 500 then OLD, INK, nInk = INK, { body = {}, disp = {}, cipher = {} }, 1 end
        INK[font][s] = t
    end
    if not t then local e = take("none", "Image"); shade(e, 0) return end
    local e, o = take(t.key, "Image")
    -- the picture is sent even while it is still invisible, so nothing piles up when it appears
    local d = tinted(t, c)
    if e.d ~= d then
        if SHIM.get_noimg() then e.d = d
        elseif pcall(function() o.Data = d end) then SHIM.set_noimg(false); e.d = d
        else SHIM.set_noimg(true); e.d = d end
    end
    if not shade(e, a or 1) then return end
    local F = FONT[font]
    local k = size * S / F.em
    if align then x = x - textW(s, size, font) * (align == 1 and 0.5 or 1) end
    local px, py = OX + x * S + t.x * k, OY + cy * S + (F.cap / 2 + t.y) * k
    if not loose then px = round(px) end
    py = round(py)
    if e.x ~= px or e.y ~= py then o.Position = V2(px, py); e.x, e.y = px, py end
    local w, h = t.w * k, t.h * k
    if e.w ~= w or e.h ~= h then o.Size = V2(w, h); e.w, e.h = w, h end
    show(e)
end
-- one image per letter: for numbers and anything that changes all the time
local function write(s, x, cy, size, c, font, align, a)
    font = font or "body"
    if not can(s, font) then return native(s, x, cy, size, c, align, a) end
    if align then x = x - textW(s, size, font) * (align == 1 and 0.5 or 1) end
    local F = FONT[font]
    for _, k in ipairs(codes(s)) do
        if k ~= 32 then label(CH[k], x, cy, size, c, font, nil, a, true) end
        x = x + F.g[k].a * size / F.em
    end
end
local IKEY = {}
for k in pairs(ASSETS) do IKEY[k] = "I:" .. k end
local function imagePx(name, x, y, w, h, a, ov)
    local e, o = take(IKEY[name], "Image")
    if w < 0.5 or h < 0.5 then a = 0 end
    if not shade(e, a) then return end
    local d = texture(name, ov)
    if e.d ~= d then
        if SHIM.get_noimg() then e.d = d
        elseif pcall(function() o.Data = d end) then SHIM.set_noimg(false); e.d = d
        else SHIM.set_noimg(true); e.d = d end
    end
    if e.x ~= x or e.y ~= y then o.Position = V2(x, y); e.x, e.y = x, y end
    if e.w ~= w or e.h ~= h then o.Size = V2(w, h); e.w, e.h = w, h end
    show(e)
end
local function image(name, x, y, w, h, a, ov) imagePx(name, OX + x * S, OY + y * S, w * S, h * S, a or 1, ov) end
local function halo(name, cx, cy, d, a, ov) image(name, cx - d / 2, cy - d / 2, d, d, a, ov) end
local function icon(name, cx, cy, d, a, ov)
    local p = round(d * S)
    imagePx("i_" .. name, round(OX + cx * S - p / 2), round(OY + cy * S - p / 2), p, p, a or 1, ov)
end
local function circlePx(key, cx, cy, r, c, a, th)
    local e, o = take(key, "Circle")
    if r < 0.3 then a = 0 end
    if not shade(e, a) then return end
    tint(e, c)
    if e.x ~= cx or e.y ~= cy then o.Position = V2(cx, cy); e.x, e.y = cx, cy end
    if e.rad ~= r then o.Radius = r; e.rad = r end
    if th and e.th ~= th then o.Thickness = th; e.th = th end
    show(e)
end
local function disc(cx, cy, r, c, a) circlePx("disc", OX + cx * S, OY + cy * S, r * S, c, a or 1) end
local function ring(cx, cy, r, c, a, th) circlePx("ring", OX + cx * S, OY + cy * S, r * S, c, a or 1, max(1, round((th or 1) * S))) end
local function line(x1, y1, x2, y2, c, th, a)
    local e, o = take("ln", "Line")
    if not shade(e, a or 1) then return end
    x1, y1, x2, y2 = OX + x1 * S, OY + y1 * S, OX + x2 * S, OY + y2 * S
    th = max(1, round((th or 1) * S))
    tint(e, c)
    if e.x ~= x1 or e.y ~= y1 then o.From = V2(x1, y1); e.x, e.y = x1, y1 end
    if e.w ~= x2 or e.h ~= y2 then o.To = V2(x2, y2); e.w, e.h = x2, y2 end
    if e.th ~= th then o.Thickness = th; e.th = th end
    show(e)
end
-- frame drawn with a ruler: the strokes run past the corners
local function frame(x, y, w, h, c, a, o)
    o = o or 3
    line(x - o, y + 0.4, x + w + o * 0.6, y - 0.4, c, 1.3, a)
    line(x + w - 0.4, y - o * 0.8, x + w + 0.5, y + h + o * 0.7, c, 1.3, a)
    line(x + w + o, y + h, x - o * 0.7, y + h + 0.6, c, 1.3, a)
    line(x + 0.4, y + h + o, x - 0.3, y - o * 0.5, c, 1.3, a)
end

---------------------------------------------------------------- state
local WIN_W, WIN_H, SPINE = 880, 568, 440
local TOP, BOT = 104, 522                             -- visible content area
local LX, RX, COL = 44, 472, 364                      -- the two columns
local INNER = COL - 28                                -- usable width inside a card
local BW, BH = 58, 75                                 -- closed journal
local F_REG, F_BOLD = "body", "body"

local alive = true
local vp = { X = 1280, Y = 720 }
local State = { open = false, m = 0, winX = nil, winY = nil, orbX = nil, orbY = nil, tab = 1, scale = CFG.Scale }
local tabs, byId, saved = {}, {}, {}
local mx, my = 0, 0                                   -- mouse in pixels
local ux, uy = 0, 0                                   -- mouse in window units
local cap, pop, edit, listen = nil, nil, nil, nil     -- drag, popover, text edit, key being captured
local toasts, hotkeys, binds = {}, {}, {}
local full, saveAt, now = true, nil, tick()
local tabT = 9
local stats = { fps = 60, ms = 0, start = tick() }

local SC = {}
for _, n in ipairs({ "aura", "base", "cover", "lamp", "rail", "head", "foot", "bar", "flip", "pop", "tip", "keys", "flies" }) do SC[n] = newScope() end

local function touch() full = true end
local function changed() if CFG.Save then saveAt = now + 0.8 end end

local function save()
    saveAt = nil
    if not CFG.Save then return end
    local vals = {}
    for id, w in pairs(byId) do if w.dump then vals[id] = w:dump() end end
    for id, v in pairs(saved) do if vals[id] == nil and not byId[id] then vals[id] = v end end
    pcall(function()
        writefile(CFG.Folder .. "/config.json", HttpService:JSONEncode({
            values = vals, theme = T.name, scale = State.scale, key = CFG.ToggleKey,
            intro = CFG.Intro, ambient = CFG.Ambient, secrets = CFG.Secrets, block = CFG.Block,
            winX = State.winX and State.winX / vp.X, winY = State.winY and State.winY / vp.Y,
            orbX = State.orbX and State.orbX / vp.X, orbY = State.orbY and State.orbY / vp.Y,
        }))
    end)
end

local KIND = { info = { "info" }, good = { "check", "1" }, warn = { "warn", "2" }, bad = { "x", "3" } }
local TOAST_W = 300
local function notify(title, msg, kind, secs)
    local t = { title = tostring(title or ""), kind = KIND[kind] and kind or "info", life = secs or 4, born = now, x = spring(1), y = nil, sc = newScope() }
    t.lines = (msg == nil or msg == "") and {} or wrap(tostring(msg), TOAST_W - 78, 16.5, F_REG)
    t.h = max(60, 50 + #t.lines * 19)
    toasts[#toasts + 1] = t
    if #toasts > 5 then toasts[1].life = 0 end
end

-- where an eye at (x, y) in pixels is looking: two steps from -1 to 1, rounded so it only repaints when it matters
local function look(x, y)
    local dx, dy = mx - x, my - y
    local d = sqrt(dx * dx + dy * dy) + 1
    local k = min(1, d / (190 * S)) / d
    return round(dx * k * 14) / 14, round(dy * k * 14) / 14
end

---------------------------------------------------------------- key names
local keyName, toVK
do
local VK = {
    [0x01] = "Left click", [0x02] = "Right click", [0x04] = "Middle click", [0x05] = "Mouse 4", [0x06] = "Mouse 5", [0x08] = "Backspace", [0x09] = "Tab",
    [0x0D] = "Enter", [0x10] = "Shift", [0x11] = "Ctrl", [0x12] = "Alt", [0x14] = "Caps Lock", [0x1B] = "Esc", [0x20] = "Space",
    [0x21] = "Page Up", [0x22] = "Page Down", [0x23] = "End", [0x24] = "Home", [0x25] = "Left", [0x26] = "Up", [0x27] = "Right", [0x28] = "Down",
    [0x2D] = "Insert", [0x2E] = "Delete", [0xA0] = "Left Shift", [0xA1] = "Right Shift", [0xA2] = "Left Ctrl", [0xA3] = "Right Ctrl", [0xA4] = "Left Alt", [0xA5] = "Right Alt",
}
for i = 0x30, 0x39 do VK[i] = char(i) end
for i = 0x41, 0x5A do VK[i] = char(i) end
for i = 1, 12 do VK[0x6F + i] = "F" .. i end
for i = 0, 9 do VK[0x60 + i] = "Num " .. i end
function keyName(vk) return (not vk or vk == 0) and "None" or VK[vk] or ("Key " .. vk) end
function toVK(k)
    if type(k) == "number" then return k end
    if k == nil then return 0 end
    local ok, v = pcall(function() return k.Value end)
    return ok and tonumber(v) or tonumber(k) or 0
end
end

---------------------------------------------------------------- text editing
local endEdit, startEdit, pollEdit, editText
do
local CH = {}
for i = 0x41, 0x5A do CH[i] = { char(i + 32), char(i) } end
CH[0x20] = { " ", " " }
for i = 0, 9 do CH[0x60 + i] = { tostring(i), tostring(i) } end
CH[0x6A] = { "*", "*" }; CH[0x6B] = { "+", "+" }; CH[0x6D] = { "-", "-" }; CH[0x6E] = { ".", "." }; CH[0x6F] = { "/", "/" }
local LAYOUT = {
    ES = {
        [0x30] = { "0", "=" }, [0x31] = { "1", "!", "|" }, [0x32] = { "2", '"', "@" }, [0x33] = { "3", "·", "#" }, [0x34] = { "4", "$", "~" },
        [0x35] = { "5", "%" }, [0x36] = { "6", "&" }, [0x37] = { "7", "/" }, [0x38] = { "8", "(" }, [0x39] = { "9", ")" },
        [0xBA] = { "`", "^", "[" }, [0xBB] = { "+", "*", "]" }, [0xBC] = { ",", ";" }, [0xBD] = { "-", "_" }, [0xBE] = { ".", ":" },
        [0xBF] = { "ç", "Ç", "}" }, [0xC0] = { "ñ", "Ñ" }, [0xDB] = { "'", "?" }, [0xDC] = { "º", "ª", "\\" }, [0xDD] = { "¡", "¿" },
        [0xDE] = { "´", "¨", "{" }, [0xE2] = { "<", ">" },
    },
    US = {
        [0x30] = { "0", ")" }, [0x31] = { "1", "!" }, [0x32] = { "2", "@" }, [0x33] = { "3", "#" }, [0x34] = { "4", "$" },
        [0x35] = { "5", "%" }, [0x36] = { "6", "^" }, [0x37] = { "7", "&" }, [0x38] = { "8", "*" }, [0x39] = { "9", "(" },
        [0xBA] = { ";", ":" }, [0xBB] = { "=", "+" }, [0xBC] = { ",", "<" }, [0xBD] = { "-", "_" }, [0xBE] = { ".", ">" },
        [0xBF] = { "/", "?" }, [0xC0] = { "`", "~" }, [0xDB] = { "[", "{" }, [0xDC] = { "\\", "|" }, [0xDD] = { "]", "}" },
        [0xDE] = { "'", '"' }, [0xE2] = { "\\", "|" },
    },
}
for vk, v in pairs(LAYOUT[CFG.Keyboard] or LAYOUT.US) do CH[vk] = v end
local WATCH, keyPrev, repVK, repT = { 0x08, 0x0D, 0x1B, 0x23, 0x24, 0x25, 0x27, 0x2E }, {}, nil, 0
for vk in pairs(CH) do WATCH[#WATCH + 1] = vk end

function endEdit(ok)
    if not edit then return end
    local e = edit
    edit = nil
    e.w.dirty = true
    if ok ~= false then e.done(e.text) end
end
function startEdit(w, str, done, allow)
    if edit then endEdit() end
    edit = { w = w, text = str, caret = #str, done = done, allow = allow, from = 0, t0 = now }
    for _, vk in ipairs(WATCH) do keyPrev[vk] = iskeypressed(vk) end
    repVK = nil
    w.dirty = true
end
local function editKey(vk, shift, ctrl, alt)
    local e = edit
    local s, c = e.text, e.caret
    local ins
    if ctrl and not alt then
        if vk == 0x43 then pcall(setclipboard, s)
        elseif vk == 0x56 and type(getclipboard) == "function" then
            local ok, v = pcall(getclipboard)
            if ok and type(v) == "string" then ins = v:gsub("[\r\n]+", " ") end
        elseif vk == 0x41 then e.text, e.caret = "", 0 end
    elseif vk == 0x1B then return endEdit(false)
    elseif vk == 0x0D then return endEdit()
    elseif vk == 0x08 then if c > 0 then local p = prevC(s, c); e.text, e.caret = s:sub(1, p) .. s:sub(c + 1), p end
    elseif vk == 0x2E then if c < #s then e.text = s:sub(1, c) .. s:sub(nextC(s, c) + 1) end
    elseif vk == 0x25 then e.caret = prevC(s, c)
    elseif vk == 0x27 then e.caret = nextC(s, c)
    elseif vk == 0x24 then e.caret = 0
    elseif vk == 0x23 then e.caret = #s
    elseif CH[vk] then ins = CH[vk][alt and 3 or (shift and 2 or 1)] end
    if ins and (not e.allow or ins:match(e.allow)) then
        e.text, e.caret = s:sub(1, c) .. ins .. s:sub(c + 1), c + #ins
    end
    e.t0 = now
    e.w.dirty = true
end
function pollEdit()
    local shift, ctrl = iskeypressed(0x10), iskeypressed(0x11)
    local alt = iskeypressed(0xA5) or (ctrl and iskeypressed(0x12))
    for _, vk in ipairs(WATCH) do
        local d = iskeypressed(vk)
        if d and not keyPrev[vk] then
            keyPrev[vk] = d
            repVK, repT = vk, now + 0.38
            editKey(vk, shift, ctrl, alt)
            if not edit then return end
        end
        keyPrev[vk] = d
    end
    if repVK then
        if not keyPrev[repVK] then repVK = nil
        elseif now >= repT then repT = now + 0.033; editKey(repVK, shift, ctrl, alt) end
    end
end
-- draws an editable field, with the quill at the caret
function editText(w, shown, x, cy, room, size, c, font, align, a)
    if edit and edit.w == w then
        local e = edit
        local from = min(e.from, e.caret)
        while textW(e.text:sub(from + 1, e.caret), size, font) > room do from = nextC(e.text, from) end
        e.from = from
        local to = #e.text
        while to > from and textW(e.text:sub(from + 1, to), size, font) > room do to = prevC(e.text, to) end
        local s = e.text:sub(from + 1, to)
        local x0 = align == 2 and x - textW(s, size, font) or x
        write(s, x0, cy, size, T.ink, font, nil, a)
        local cx = x0 + textW(e.text:sub(from + 1, e.caret), size, font) + 0.5
        rect(cx, cy - size * 0.46, 1.4, size * 0.92, T.acc, 0, ((now - e.t0) * 1.8) % 2 < 1.1 and a or 0)
        local p = max(0, 1 - (now - e.t0) / 0.16)
        image("quill", cx - 1 + 3 * sin(p * 9), cy + 8 - 36 - 5 * sin(pi * p), 36, 36, a)
    else
        write(fit(shown, room, size, font), x, cy, size, c, font, align, a)
    end
end
end

---------------------------------------------------------------- popovers (lists, color)
local function openPop(p)
    if edit then endEdit() end
    p.t, p.hv, p.shut = spring(0), spring(p.sel or 1), false
    p.scroll = 0
    if pop then drop(SC.pop) end
    pop = p
end
local function closePop() if pop then pop.shut = true end end
local ROW_H, MAX_ROWS = 30, 7
-- right, y: bottom right corner of the control, in window units
local function openList(right, y, w, items, sel, pick)
    if #items == 0 then return end
    local h = min(#items, MAX_ROWS) * ROW_H + 12
    local py = y + 6
    if OY + (py + h) * S > vp.Y - 8 then py = y - h - 38 end
    openPop({ kind = "list", x = right - w, y = py, w = w, h = h, items = items, sel = sel, pick = pick,
        up = py < y })
    pop.scroll = clamp(sel - 4, 0, max(0, #items - MAX_ROWS))
end
local function openColor(right, y, acc)
    local w, h = 224, 224
    local py = y + 6
    if OY + (py + h) * S > vp.Y - 8 then py = max((8 - OY) / S, y - h - 34) end
    openPop({ kind = "color", x = right - w, y = py, w = w, h = h, acc = acc })
end

---------------------------------------------------------------- controls
local W, Cryptid, setTheme, clearTab, toHSV, marker = {}, {}, nil, nil, nil, nil
do
local Base = {}
Base.__index = Base
function Base:GetValue() return self.value end
function Base:SetValue(v) self.value = v; self.dirty = true; changed() end
function Base:tick(dt, hot)
    local a, b
    self.hv, a = approach(self.hv, hot and 1 or 0, dt, 20)
    if self.move then b = self:move(dt, hot) end
    return a or b
end
local function class(t)
    t.__index = t
    return setmetatable(t, Base)
end
local function set(w, v, silent)
    if w.value == v then return end
    w.value = v
    w.dirty, Q.on = true, true
    changed()
    if not silent then fire(w.cb, v) end
end
-- a marker stroke behind the text under the mouse
function marker(x, cy, w, hv, a) rect(x - 5, cy - 10, (w + 10) * hv, 20, T.gold, 3, a * (T.dark and 0.16 or 0.34) * min(1, hv * 3)) end
local function rowLabel(self, x, cy, room, a)
    local s = fit(self.label, room - (self.tip and 20 or 0), 19)
    local w = textW(s, 19)
    marker(x, cy, w, self.hv, a)
    label(s, x, cy, 19, T.ink, nil, nil, a)
    if self.tip then icon("info", x + w + 13, cy, 14, a * (0.45 + 0.45 * self.hv)) end
end

-- Toggle: an eye that opens, follows the mouse and blinks
W.Toggle = class({ h = 42 })
function W.Toggle:dump() return self.value end
function W.Toggle:SetValue(v) v = v == true; if self.value ~= v then self.burst = v and 0 or 1 end; set(self, v) end
function W.Toggle:move(dt)
    local m = pull(self.s, self.value and 1 or 0, 22, 0.78, dt)
    if self.burst < 1 then self.burst = min(1, self.burst + dt / 0.4); m = true end
    if self.value and not self.bare and self.ex then
        if CFG.Ambient then
            if now > (self.nb or 0) then if self.nb then self.bl = 0 end self.nb = now + 2.5 + random() * 7 end
        end
        if (self.bl or 1) < 1 then self.bl = min(1, self.bl + dt / 0.17); m = true end
        local lx, ly = look(self.ex, self.ey)
        if lx ~= self.lx or ly ~= self.ly then self.lx, self.ly = lx, ly; m = true end
    end
    for _, acc in ipairs(self.acc) do if acc:accTick(dt) then m = true end end
    return m
end
function W.Toggle:draw(x, y, W, a)
    local cy, bare = y + 21, self.bare
    local ey = cy + 2
    local room = W - (bare and 0 or 54)
    for i = 1, #self.acc do room = room - self.acc[i].aw - 9 end
    rowLabel(self, x, cy, room, a)
    if not bare then
        local t = clamp(self.s.x, 0, 1)
        local o = t * (1 - ((self.bl or 1) < 1 and sin(pi * self.bl) or 0))
        local ex = x + W - 22
        self.ex, self.ey = OX + ex * S, OY + ey * S
        halo("glow", ex, ey, 74, a * (T.dark and 0.55 or 0.42) * t, "g")
        image("eye" .. round(o * 6), ex - 22, ey - 18, 44, 30, a * (0.62 + 0.38 * max(t, self.hv)))
        local r = 6.3 * smooth((o - 0.30) / 0.6)
        local ix, iy = ex + (self.lx or 0) * 6 * t, ey - 3 + 2.6 * (1 - o) + (self.ly or 0) * 1.7 * t
        disc(ix, iy, r, T.ink, a)
        disc(ix, iy, r - 1, T.acc, r > 1 and a or 0)
        disc(ix, iy, r * 0.46, T.dark and T.P[1] or T.ink, a)
        disc(ix - r * 0.34, iy - r * 0.36, r * 0.20, K.white, a * 0.9)
        local p = self.burst
        halo("burst", ex, ey - 3, 40 + 34 * easeOut(p), a * (1 - p) * (p > 0 and 1 or 0), "a")
    end
    local ax = x + W - (bare and -9 or 44)
    for i = #self.acc, 1, -1 do
        local acc = self.acc[i]
        ax = ax - 9 - acc.aw
        acc.ax = ax - x
        acc:accDraw(ax, cy, a)
    end
end
function W.Toggle:press(lx, ly, btn, x, y)
    for _, acc in ipairs(self.acc) do
        if acc.ax and lx >= acc.ax - 3 and lx < acc.ax + acc.aw + 3 then return acc:accPress(btn, x + acc.ax + acc.aw, y + 33, self) end
    end
    if self.bare then return self.acc[1] and self.acc[1]:accPress(btn, x + self.acc[1].ax + self.acc[1].aw, y + 33) end
    if btn == 1 then self:SetValue(not self.value) end
end

-- Keybind: a typewriter key in the toggle row
local MODES = { "toggle", "hold", "always", "click" }
local MODE_NAME = { toggle = "Toggle", hold = "Hold", always = "Always", click = "Click" }
W.Keybind = class({ h = 40, aw = 34 })
function W.Keybind:dump() return { key = self.key, mode = self.mode } end
function W.Keybind:IsEnabled() return self.value end
function W.Keybind:GetKey() return self.key end
function W.Keybind:GetKeyName() return self.key == 0 and "none" or keyName(self.key):lower() end
function W.Keybind:GetType() return self.mode end
function W.Keybind:SetKey(vk)
    self.key = toVK(vk)
    self.name = self.key == 0 and "-" or keyName(self.key)
    self.aw = max(28, textW(self.name, 16) + 18)
    self.host.dirty = true
    if self.onKey then self.onKey(self.key) end
    changed()
end
function W.Keybind:SetType(m)
    if MODE_NAME[m] then self.mode = m; self.value = false; self.host.dirty = true; changed() end
end
function W.Keybind:AddToHotkey(label, toggleId) self.hot = { label = label or self.id, toggle = toggleId }; return self end
function W.Keybind:RemoveFromHotkey() self.hot = nil end
function W.Keybind:accTick(dt)
    local a, m
    self.lit, a = approach(self.lit, (listen == self or self.value) and 1 or 0, dt, 22)
    m = listen == self
    return a or m
end
function W.Keybind:accDraw(x, cy, a)
    local on = listen == self
    local dn = 1.8 * self.lit
    rect(x - 0.5, cy - 11, self.aw + 1, 26, T.L[1], 13, a * 0.85)
    rect(x, cy - 13 + dn, self.aw, 26, T.G[2], 13, a)
    rect(x + 0.8, cy - 12.6 + dn, self.aw - 1.6, 24, T.G[3], 12, a)
    rect(x + 2.2, cy - 11 + dn, self.aw - 4.4, 22, mix(T.dark and T.P[4] or hex("F6EACB"), T.acc, self.lit), 11, a)
    label(on and "..." or self.name, x + self.aw / 2, cy + dn, 16, self.lit > 0.5 and (T.dark and T.P[1] or T.cream) or T.ink, nil, 1, a * (on and 0.65 + 0.35 * sin(now * 9) or 1))
end
function W.Keybind:accPress(btn, right, y)
    if btn == 1 then
        listen = listen ~= self and self or nil
        if listen then self.armed = false end
    elseif not self.fixed then
        local names, sel = {}, 1
        for i, m in ipairs(MODES) do names[i] = MODE_NAME[m]; if m == self.mode then sel = i end end
        openList(right, y, 124, names, sel, function(i) self:SetType(MODES[i]) end)
    end
    self.host.dirty = true
end

-- Color: a drop of ink in the toggle row
function toHSV(r, g, b)
    local mx_, mn = max(r, g, b), min(r, g, b)
    local d, h = mx_ - mn, 0
    if d > 0 then
        if mx_ == r then h = ((g - b) / d) % 6 elseif mx_ == g then h = (b - r) / d + 2 else h = (r - g) / d + 4 end
    end
    return h / 6, mx_ == 0 and 0 or d / mx_, mx_
end
W.ColorPick = class({ aw = 24 })
function W.ColorPick:dump() return { self.r, self.g, self.b, self.al } end
function W.ColorPick:sync()
    local c = Color3.fromHSV(clamp(self.hue, 0, 0.9999), self.sat, self.val)
    self.r, self.g, self.b = c.R, c.G, c.B
    self.col = C(self.r * 255, self.g * 255, self.b * 255)
    self.value = c
    self.host.dirty = true
    changed()
    fire(self.emit)
end
function W.ColorPick:GetValue() return self.value, self.al end
function W.ColorPick:SetValue(c, al)
    self.hue, self.sat, self.val = toHSV(c.R, c.G, c.B)
    self.al = al or self.al
    self:sync()
end
function W.ColorPick:accTick() return pop and pop.acc == self end
function W.ColorPick:accDraw(x, cy, a)
    disc(x + 12, cy, 9.4, T.paper, a * 0.9)
    disc(x + 12, cy, 9.4, self.col, a * (0.2 + 0.8 * self.al))
    disc(x + 9, cy - 3.4, 2, K.white, a * 0.55)
    halo("blot", x + 12, cy, 30, a * 0.95)
end
function W.ColorPick:accPress(btn, right, y) if btn == 1 then openColor(right, y, self) end end

-- Slider: a ruler read with a brass magnifying glass
W.Slider = class({ h = 62 })
function W.Slider:dump() return self.value end
function W.Slider:frac(v) return self.hi == self.lo and 0 or (clamp(v, self.lo, self.hi) - self.lo) / (self.hi - self.lo) end
function W.Slider:snapTo(v)
    v = clamp(tonumber(v) or self.value, self.lo, self.hi)
    local q = 10 ^ self.dec
    return floor(v * q + 0.5) / q
end
function W.Slider:SetValue(v) set(self, self:snapTo(v)) end
function W.Slider:move(dt, hot)
    local m = false
    if self.drag then
        if self.f.x ~= self.dragF then snap(self.f, self.dragF); m = true end
    else m = pull(self.f, self:frac(self.value), 30, 0.8, dt) end
    if pull(self.act, self.drag and 1 or (hot and 0.16 or 0), 22, 0.62, dt) then m = true end
    self.over = self.act.x > 0.2 and 4000 or 0
    return m or (edit and edit.w == self)
end
function W.Slider:draw(x, y, W, a)
    local f, act = clamp(self.f.x, 0, 1), clamp(self.act.x, 0, 1.2)
    local ty, kx = y + 39, x + W * f
    rowLabel(self, x, y + 14, W - 90, a)
    local shown = self.fmt:format(self.value)
    editText(self, shown, x + W, y + 14, 84, 20, self.drag and T.acc or T.ink, F_REG, 2, a)
    for i = 0, 20 do
        local big = i % 5 == 0
        rect(x + (W - 1) * i / 20, ty + 4, 1, big and 9 or 5, T.ink, 0, a * (big and 0.55 or 0.30))
    end
    image("stroke", x - 3, ty - 4.5, W + 6, 9, a * 0.85)
    rect(x, ty - 2, kx - x, 4, T.acc, 2, a)
    -- the lens: at rest it marks the point; while dragging it grows and shows the ruler and the number
    local r = 8.5 + 13.5 * act
    local ly, big = ty - 7 * act, clamp(act * 1.6 - 0.5, 0, 1)
    disc(kx + 1.5, ly + 3 + 3 * act, r + 1.5, K.black, a * 0.16)
    disc(kx, ly, r * 0.97, T.dark and T.P[3] or hex("FFFBEC"), a * (0.90 + 0.08 * big))
    disc(kx, ly, 3.1 * (1 - big), T.acc, a)
    if big > 0 then
        local by = ly + r * 0.42
        local span = sqrt(max(0, (r * 0.86) ^ 2 - (r * 0.42) ^ 2))
        rect(kx - span, by - 1.6, span, 3.2, T.acc, 0, a * big)
        rect(kx, by - 1, span, 2, T.ink, 0, a * big * 0.8)
        local g = f * 40
        for i = floor(g) - 3, floor(g) + 4 do
            local dx = (i - g) * 7
            rect(kx + dx - 0.5, by + 2, 1, i % 5 == 0 and 6 or 4, T.ink, 0, (i >= 0 and i <= 40 and abs(dx) < span - 1) and a * big * 0.7 or 0)
        end
        local sz = min(20, 20 * (r * 1.62) / max(1, textW(shown, 20)))
        write(shown, kx, ly - r * 0.24, sz, T.ink, F_REG, 1, a * big)
    end
    local k = r / 19
    image("lens", kx - 23 * k, ly - 23 * k, 58 * k, 58 * k, a)
end
function W.Slider:press(lx, ly, btn, x, y, W)
    if btn ~= 1 then return end
    local shown = self.fmt:format(self.value)
    if ly < 26 and lx > W - max(46, textW(shown, 20) + 12) then
        startEdit(self, tostring(self.value), function(s) self:SetValue((s:gsub(",", "."))) end, "^[%d%.,%-]+$")
        return
    end
    if edit and edit.w == self then endEdit(false) end
    local function put()
        self.dragF = clamp((ux - x) / W, 0, 1)
        set(self, self:snapTo(self.lo + (self.hi - self.lo) * self.dragF))
        self.dirty = true
    end
    self.drag = true
    put()
    return { move = put, up = function() self.drag = false; self.dirty = true end }
end

-- Button: the main one is a leather label with gold letters; the others fill with pencil strokes
W.Button = class({ h = 50 })
W.Button.Primary = function(self) self.primary = true; self.dirty = true; return self end
function W.Button:move(dt, hot)
    local m = pull(self.s, self.down and 1 or 0, 34, 0.55, dt)
    if hot and not self.was then self.sweep = 0 end
    self.was = hot
    if self.sweep < 1 then self.sweep = min(1, self.sweep + dt / 0.55); m = true end
    if self.rip < 1 then self.rip = min(1, self.rip + dt / 0.5); m = true end
    if self.hold then
        local p = self.prog
        if self.down and not self.done then
            self.prog = min(1, p + dt / self.hold)
            if self.prog == 1 then self.done = true; self.rip = 0; self.rx = self.lastW / 2; fire(self.cb) end
        elseif p > 0 and not self.down then self.prog = max(0, p - dt / 0.25) end
        if self.prog ~= p then m = true end
    end
    return m
end
function W.Button:draw(x, y, W, a)
    local hv, sq = self.hv, clamp(self.s.x, 0, 1.2)
    local bw, bh = self.bw or W, self.bh or 38
    self.lastW = bw
    local bx, by, w, h = x + bw * 0.012 * sq, y + 5 + 1.6 * sq, bw - bw * 0.024 * sq, bh - 1.2 * sq
    local cy = by + h / 2
    local name = self.label
    if self.hold and self.down and not self.done then name = "Keep holding..." end
    if self.primary then
        rect(bx + 1, by + 3.5 - 2 * sq, w, h, K.black, 6, a * 0.30)
        rect(bx, by, w, h, mix(T.L[2], T.L[3], 0.35 + 0.65 * hv), 6, a)
        local gx = clamp(ux, bx + h * 0.9, bx + w - h * 0.9)
        image("glow", gx - h * 0.9, by, h * 1.8, h, a * 0.42 * hv, "g")
        for i = 0, 1 do
            local o, q = 3 + i * 2.6, i == 0 and 0.85 or 0.30
            rect(bx + o, by + o, w - o * 2, 1, T.gold, 0, a * q); rect(bx + o, by + h - o - 1, w - o * 2, 1, T.gold, 0, a * q)
            rect(bx + o, by + o, 1, h - o * 2, T.gold, 0, a * q); rect(bx + w - o - 1, by + o, 1, h - o * 2, T.gold, 0, a * q)
        end
        local s = fit(name, w - 40, 20)
        label(s, bx + w / 2, cy, 20, hv > 0.5 and T.G[4] or T.gold, nil, 1, a)
        local tw = textW(s, 20) / 2 + 16
        for i = -1, 1, 2 do icon("tree", bx + w / 2 + i * tw, cy, 15, a * 0.9 * min(1, (w / 2 - tw) / 12), hv > 0.5 and "o" or "g") end
    else
        rect(bx, by, w, h, T.card, 2, a * (0.35 + 0.3 * hv))
        if hv > 0.02 then
            -- pencil hatching, clipped to the box
            local gap, reach = 11, (w + h) * easeOut(hv)
            for k = 0, floor((w + h) / gap) do
                local d = k * gap + 4
                local x0, y0, x1, y1 = d - h, h, d, 0
                if x0 < 0 then x0, y0 = 0, d end
                if x1 > w then x1, y1 = w, d - w end
                line(bx + x0 + 1, by + y0 - 1, bx + x1 - 1, by + y1 + 1, T.ink, 1, (d < reach and y0 > y1 + 2) and a * (0.16 + 0.20 * sq) or 0)
            end
        end
        frame(bx, by, w, h, T.ink, a * 0.85)
        label(fit(name, w - 20, 20), bx + w / 2, cy, 20, T.ink, nil, 1, a)
        if self.hold then
            -- the frame is a fuse: the spark burns it all the way around
            local per, p = 2 * (w + h), self.prog
            local d = p * per
            local s1, s2, s3, s4 = clamp(d, 0, w), clamp(d - w, 0, h), clamp(d - w - h, 0, w), clamp(d - 2 * w - h, 0, h)
            rect(bx, by - 1.5, s1, 3, T.acc, 1, a); rect(bx + w - 1.5, by, 3, s2, T.acc, 1, a)
            rect(bx + w - s3, by + h - 1.5, s3, 3, T.acc, 1, a); rect(bx - 1.5, by + h - s4, 3, s4, T.acc, 1, a)
            local lx, ly = bx + s1 - s3, by + s2 - s4
            local on = (p > 0 and p < 1) and a or 0
            local q = 34 + 10 * sin(now * 47) + 6 * sin(now * 31)
            halo("glow", lx, ly, q * 1.7, on * 0.8, "F"); halo("spark", lx, ly, q, on)
            for i = 1, 3 do
                local u = (now * (1.9 + i * 0.4) + i * 0.37) % 1
                disc(lx + sin(i * 2.4 + floor(now * 2)) * 16 * u, ly - 6 * u + 26 * u * u, 1.4 * (1 - u), K.warn, on)
            end
        end
    end
    local p = self.rip
    ring(bx + clamp(self.rx, 0, w), cy, 4 + 30 * easeOut(p), self.primary and T.gold or T.ink, a * 0.6 * (1 - p), 1.5)
    if self.hold then
        local st = self.done and 1 - easeOut((self.rip - 0) / 0.35) or 0
        halo("seal", bx + w - 24, cy, 38 + 40 * st, self.done and a * (1 - st * 0.7) or 0)
        icon("check", bx + w - 24, cy, 18, self.done and a * (1 - st) or 0, "o")
    end
end
function W.Button:press(lx, ly, btn, x, y)
    if btn ~= 1 or lx > self.lastW then return end
    self.down, self.done, self.rip, self.rx = true, false, 0, lx
    self.dirty = true
    return { up = function(hit)
        self.down = false
        self.dirty = true
        if hit and not self.hold then fire(self.cb) end
    end }
end

local function fieldLabel(w, x, y, W, a)
    local fw = w.wide and W or max(150, floor(W * 0.54))
    if not w.wide then rowLabel(w, x, y + 23, W - fw - 14, a) end
    return x + W - fw, fw
end

-- Dropdown: a folded strip of paper
W.Combo = class({ h = 48 })
function W.Combo:dump() return self.value end
function W.Combo:GetText() return self.items[self.value + 1] or "" end
function W.Combo:GetItems() local o = {}; for i, v in ipairs(self.items) do o[i] = v end return o end
function W.Combo:SetValue(i, silent)
    i = clamp(floor(tonumber(i) or 0), 0, max(0, #self.items - 1))
    if self.value == i then return end
    self.value, self.dirty = i, true
    changed()
    if not silent then fire(self.cb, i, self:GetText()) end
end
function W.Combo:Add(v) self.items[#self.items + 1] = tostring(v); self.dirty = true end
function W.Combo:Remove(v)
    for i, it in ipairs(self.items) do
        if it == v then
            table.remove(self.items, i)
            if self.value >= i or self.value >= #self.items then self.value = max(0, self.value - 1) end
            break
        end
    end
    self.dirty = true
end
function W.Combo:Clear() self.items = {}; self.value = 0; self.dirty = true end
function W.Combo:move(dt)
    return pull(self.o, (pop and pop.owner == self and not pop.shut) and 1 or 0, 24, 0.75, dt)
end
function W.Combo:draw(x, y, W, a)
    local o = clamp(self.o.x, 0, 1)
    local fx, fw = fieldLabel(self, x, y, W, a)
    rect(fx + 1, y + 10, fw, 30, K.black, 2, a * 0.20)
    rect(fx, y + 7, fw, 31, mix(T.card, T.gold, 0.12 * self.hv), 2, a * (T.dark and 0.85 or 0.95))
    rect(fx, y + 7, 5, 31, T.acc, 1, a * (0.75 + 0.25 * o))
    label(fit(self:GetText(), fw - 46, 18), fx + 14, y + 22.5, 18, T.ink, nil, nil, a)
    local cx, cy, d = fx + fw - 17, y + 22.5, 3 * (1 - 2 * self.o.x)
    line(cx - 6, cy - d, cx, cy + d, T.ink, 1.6, a); line(cx, cy + d, cx + 6, cy - d, T.ink, 1.6, a)
    self.fw = fw
end
function W.Combo:press(lx, ly, btn, x, y, W)
    if btn ~= 1 then return end
    openList(x + W, y + 36, self.fw or 140, self.items, self.value + 1, function(i) self:SetValue(i - 1) end)
    if pop then pop.owner = self end
end

-- Text field: a ruled line and a quill
W.Input = class({ h = 48 })
function W.Input:dump() return self.value end
function W.Input:SetValue(s) set(self, tostring(s)) end
function W.Input:move() return edit and edit.w == self end
function W.Input:draw(x, y, W, a)
    local on = edit and edit.w == self
    local fx, fw = fieldLabel(self, x, y, W, a)
    local empty = self.value == "" and not on
    rect(fx, y + 8, fw, 28, T.card, 2, a * (0.25 + 0.25 * self.hv + (on and 0.4 or 0)))
    image("stroke", fx - 2, y + 32, fw + 4, 8, a * (on and 1 or 0.7), on and "a" or nil)
    editText(self, empty and "write here" or self.value, fx + 8, y + 22, fw - 22, 18, empty and T.soft or T.ink, F_REG, nil, a)
    if not on then icon("code", fx + fw - 12, y + 22, 1, 0) end
end
function W.Input:press(lx, ly, btn)
    if btn == 1 and not (edit and edit.w == self) then startEdit(self, self.value, function(s) self:SetValue(s) end) end
end

-- Text, spacer, live stats, graph and theme picker
W.Label = class({ still = true })
function W.Label:SetText(s) self.src = tostring(s); self.w0 = nil; self.dirty = true end
function W.Label:measure(W)
    if self.w0 == W then return end
    self.w0 = W
    self.lines = wrap(self.src, W, 17.5, F_REG)
    self.h = #self.lines * 21 + 8
end
function W.Label:draw(x, y, W, a)
    for i, l in ipairs(self.lines) do label(l, x, y + 4 + (i - 0.5) * 21, 17.5, T.soft, nil, nil, a) end
end
W.Space = class({ h = 18, still = true })
function W.Space:draw(x, y, W, a)
    image("stroke", x + 20, y + 6, W - 40, 5, a * 0.35)
    for i = -1, 1 do disc(x + W / 2 + i * 9, y + 8.5, i == 0 and 2.4 or 1.5, T.ink, a * 0.7) end
end

W.Stats = class({ h = 70, still = true, span = true })
function W.Stats:move()
    if now < self.at then return false end
    self.at = now + 0.25
    local m = false
    for i, it in ipairs(self.items) do
        local ok, v = pcall(it[2])
        v = ok and tostring(v) or "-"
        if self.vals[i] ~= v then self.vals[i] = v; m = true end
    end
    return m
end
function W.Stats:draw(x, y, W, a)
    local n = #self.items
    local two = W > 500
    local left = two and floor((n + 1) / 2) or n
    for i, it in ipairs(self.items) do
        local side = i > left
        local k, cnt = side and i - left or i, side and n - left or left
        local cw = (two and INNER or W) / cnt
        local cx = x + (side and RX - LX or 0) + (k - 1) * cw
        write(fit(self.vals[i] or "-", cw - 16, 36, "disp"), cx, y + 21, 36, T.ink, "disp", nil, a)
        label(fit(it[1], cw - 14, 17), cx, y + 53, 17, T.soft, nil, nil, a)
        rect(cx - 13, y + 8, 1, 50, T.ink, 0, k > 1 and a * 0.25 or 0)
    end
end
W.Graph = class({ h = 128, still = true, zs = 150, span = true })
function W.Graph:move()
    if now < self.at then return false end
    self.at = now + self.every
    local ok, v = pcall(self.fn)
    v = ok and tonumber(v) or 0
    if not self.born then
        self.born = true
        for i = 1, #self.pts do self.pts[i] = v end
    end
    table.remove(self.pts, 1)
    self.pts[#self.pts + 1] = v
    return true
end
function W.Graph:draw(x, y, W, a)
    local n, hi = #self.pts, self.top
    for _, v in ipairs(self.pts) do if v * 1.2 > hi then hi = v * 1.2 end end
    local gy, gh = y + 32, self.h - 42
    label(self.label, x, y + 13, 18, T.ink, nil, nil, a)
    write(self.fmt:format(self.pts[n]), x + textW(self.label, 18) + 14, y + 12, 23, T.acc, "disp", nil, a)
    for i = 0, 4 do rect(x, gy + gh * i / 4, W, 1, T.ink, 0, a * (i == 4 and 0.45 or 0.13)) end
    local cols = floor(W / 38)
    for i = 0, cols do rect(x + (W - 1) * i / cols, gy, 1, gh, T.ink, 0, a * 0.10) end
    local room = W - 14
    local step = room / (n - 1)
    local px, py
    for i, v in ipairs(self.pts) do
        local cx, cy = x + (i - 1) * step, gy + gh - gh * clamp(v / hi, 0, 1)
        if px then line(px, py, cx, cy, T.acc, 2, a * (0.30 + 0.70 * i / n)) end
        px, py = cx, cy
    end
    -- the quill that is writing it
    disc(px, py, 2.4, T.acc, a)
    image("quill", px - 2, py - 33, 36, 36, a)
end

W.Picker = class({ h = 118, span = true })
function W.Picker:move(dt)
    local m = false
    for i, th in ipairs(THEMES) do
        local s = self.s[i]
        local over = self.over == i and self.hv > 0
        if pull(s, th == T and 1 or (over and 0.45 or 0), 20, 0.6, dt) then m = true end
    end
    return m
end
local function pickX(i, W)
    local n = #THEMES
    if W <= 500 then return W * (i - 0.5) / n end
    local h = floor((n + 1) / 2)
    return i <= h and INNER * (i - 0.5) / h or RX - LX + INNER * (i - h - 0.5) / (n - h)
end
function W.Picker:draw(x, y, W, a)
    local keep = T
    for i, th in ipairs(THEMES) do
        local s = clamp(self.s[i].x, 0, 1.1)
        local cx, cy, k = x + pickX(i, W), y + 46 - 5 * s, 1 + 0.10 * s
        local w, h = 60 * k, 77 * k
        halo("glow", cx, cy, 150, a * 0.55 * s, "g")
        rect(cx - w / 2 + 3, cy - h / 2 + 5 + 3 * s, w, h, K.black, 4, a * 0.28)
        T = th
        rect(cx - w / 2 + 1.5, cy - h / 2 + 1.5, w, h, th.P[3], 3, a)
        image("cover", cx - w / 2, cy - h / 2, w, h, a)
        disc(cx + w * 0.076, cy - h * 0.065, w * 0.135, th.acc, a)
        disc(cx + w * 0.076, cy - h * 0.065, w * 0.06, K.black, a)
        T = keep
        local tw = textW(th.name, 18)
        image("circled", cx - tw / 2 - 12, y + 93, tw + 24, 27, a * s, "a")
        label(th.name, cx, y + 106, 18, T.ink, nil, 1, a * (0.65 + 0.35 * s))
    end
end
function W.Picker:hover(lx, ly, W)
    local best, bd = 1, 1e9
    for i = 1, #THEMES do local d = abs(lx - pickX(i, W)) if d < bd then best, bd = i, d end end
    self.over = best
end
function W.Picker:press(lx, ly, btn, x, y, W) if btn == 1 then self:hover(lx, ly, W); setTheme(THEMES[self.over].name) end end

---------------------------------------------------------------- sections and tabs (same API as Matcha's UI.*)
local Section = {}
Section.__index = Section
local function add(sec, w, cls)
    if sec.skip then return byId[w.id] or setmetatable(w, cls) end
    w.hv, w.dirty, w.sc = 0, true, newScope()
    setmetatable(w, cls)
    if w.id then byId[w.id] = w end
    local page = sec.items[sec.page + 1]
    page[#page + 1] = w
    sec.last = w
    return w
end
local function args(...)
    local cb, rest = nil, {}
    for i = 1, select("#", ...) do
        local v = select(i, ...)
        if type(v) == "function" then cb = v elseif v ~= nil then rest[#rest + 1] = v end
    end
    return cb, rest
end
local function initial(id, default)
    local v = saved[id]
    if v ~= nil and type(v) == type(default) then return v end
    return default
end
function Section:Toggle(id, label, ...)
    local cb, r = args(...)
    local v = initial(id, r[1] == true)
    return add(self, { id = id, label = label or id, value = v, cb = cb, s = spring(v and 1 or 0), burst = 1, acc = {} }, W.Toggle)
end
local function attach(sec, w, cls)
    if sec.skip then return byId[w.id] or setmetatable(w, cls) end
    local host = sec.last
    if not host or not host.acc then host = sec:Toggle(w.id .. "_row", w.id) end
    w.host = host
    setmetatable(w, cls)
    byId[w.id] = w
    host.acc[#host.acc + 1] = w
    host.dirty = true
    return w
end
function Section:Keybind(id, key, mode)
    local w = attach(self, { id = id, mode = MODE_NAME[mode] and mode or "hold", value = false, lit = 0, key = 0 }, W.Keybind)
    if self.skip then return w end
    local s = saved[id]
    if type(s) == "table" then key, w.mode = tonumber(s.key) or key, MODE_NAME[s.mode] and s.mode or w.mode end
    w:SetKey(key)
    binds[#binds + 1] = w
    return w
end
local function newColor(sec, id, r, g, b, al, emit)
    local s = saved[id]
    if type(s) == "table" and tonumber(s[4]) then r, g, b, al = s[1], s[2], s[3], s[4] end
    r, g, b, al = tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1, tonumber(al) or 1
    local w = attach(sec, { id = id, r = r, g = g, b = b, al = al }, W.ColorPick)
    if sec.skip then return w end
    w.hue, w.sat, w.val = toHSV(r, g, b)
    w.col = C(r * 255, g * 255, b * 255)
    w.value = Color3.new(r, g, b)
    w.emit = emit and function() emit(w) end
    return w
end
function Section:ColorPicker(id, ...)
    local cb, r = args(...)
    return newColor(self, id, r[1], r[2], r[3], r[4], cb and function(w) cb(w.value, w.al) end)
end
function Section:ColorPicker2(id1, c1, id2, c2, cb)
    local a, b
    local function emit() if cb and a and b then cb(a.value, a.al, b.value, b.al) end end
    a = newColor(self, id1, c1[1], c1[2], c1[3], c1[4], emit)
    b = newColor(self, id2, c2[1], c2[2], c2[3], c2[4], emit)
    return a, b
end
local function slider(sec, id, label, lo, hi, def, fmt, dec, cb)
    local w = { id = id, label = label or id, lo = lo, hi = hi, fmt = fmt, dec = dec, cb = cb, drag = false, dragF = 0 }
    local v = W.Slider.snapTo({ lo = lo, hi = hi, dec = dec, value = lo }, initial(id, tonumber(def) or lo))
    w.value = v
    local f = W.Slider.frac(w, v)
    w.f, w.act = spring(f, 0.0005), spring(0)
    return add(sec, w, W.Slider)
end
function Section:SliderInt(id, label, lo, hi, ...)
    local cb, r = args(...)
    return slider(self, id, label, lo, hi, r[1], "%.0f", 0, cb)
end
function Section:SliderFloat(id, label, lo, hi, ...)
    local cb, r = args(...)
    local fmt = type(r[1]) == "string" and r[1] or (type(r[2]) == "string" and r[2]) or "%.2f"
    return slider(self, id, label, lo, hi, type(r[1]) == "number" and r[1] or nil, fmt, tonumber(fmt:match("%.(%d+)f")) or 2, cb)
end
function Section:Combo(id, label, items, ...)
    local cb, r = args(...)
    local list = {}
    for i, v in ipairs(items or {}) do list[i] = tostring(v) end
    local v = clamp(floor(initial(id, tonumber(r[1]) or 0)), 0, max(0, #list - 1))
    return add(self, { id = id, label = label or id, items = list, value = v, cb = cb, o = spring(0) }, W.Combo)
end
function Section:Button(label, ...)
    local cb, r = args(...)
    return add(self, { label = label, cb = cb, bw = r[2] and tonumber(r[1]), bh = tonumber(r[2]), h = (tonumber(r[2]) or 38) + 12,
        s = spring(0), sweep = 1, rip = 1, rx = 0, lastW = 0, prog = 0 }, W.Button)
end
function Section:HoldButton(label, secs, cb)
    local w = self:Button(label, cb)
    w.hold = secs or 1
    return w
end
function Section:InputText(id, label, ...)
    local cb, r = args(...)
    return add(self, { id = id, label = label or id, value = initial(id, tostring(r[1] or "")), cb = cb }, W.Input)
end
function Section:Text(s) return add(self, { src = tostring(s) }, W.Label) end
function Section:Tip(s) if not self.skip and self.last then self.last.tip = tostring(s); self.last.dirty = true end end
function Section:Spacing() return add(self, {}, W.Space) end
function Section:Stats(items) return add(self, { items = items, vals = {}, at = 0 }, W.Stats) end
function Section:Graph(label, fn, o)
    o = o or {}
    local pts = {}
    for i = 1, 48 do pts[i] = 0 end
    return add(self, { label = label, fn = fn, pts = pts, at = 0, every = o.every or 0.2, top = o.top or 60, fmt = o.format or "%.0f", h = o.height or 128 }, W.Graph)
end
function Section:Themes()
    local s = {}
    for i, th in ipairs(THEMES) do s[i] = spring(th == T and 1 or 0) end
    return add(self, { s = s }, W.Picker)
end

local Tab = {}
Tab.__index = Tab
function Tab:Section(name, side, pages, maxH)
    self.n = self.n + 1
    local sec = self.secs[self.n]
    if not sec then
        sec = setmetatable({ name = name or "", side = side or "Left", pages = pages, maxH = maxH, items = {}, sc = newScope(),
            y = spring(0, 0.05), hh = spring(0, 0.05), pt = 9, fresh = true, bar = spring(0, 0.05), bw = spring(0, 0.05) }, Section)
        self.secs[self.n] = sec
        for i = 1, max(1, pages and #pages or 1) do sec.items[i] = {} end
    end
    -- the tab function runs once per page to collect the controls of each one
    local count = #sec.items
    sec.page, sec.skip, sec.last = self.pass, self.pass >= count, nil
    if self.pass >= count then sec.page = 0 end
    self.passes = max(self.passes, count)
    return sec
end

local GUESS = {
    { "home", "home", "main", "start" }, { "gear", "setting", "config", "option" }, { "crosshair", "aim", "combat", "target" },
    { "eye", "esp", "visual", "render" }, { "user", "player", "character" }, { "map", "world", "teleport", "map" },
    { "drop", "color", "theme" }, { "sliders", "control", "misc" }, { "bolt", "auto", "farm" }, { "code", "script" },
    { "lamp", "light" }, { "tree", "forest", "wood" }, { "ghost", "stealth", "invis" }, { "skull", "kill" }, { "flask", "test", "lab" },
}
local function guessIcon(name)
    name = name:lower()
    for _, g in ipairs(GUESS) do for i = 2, #g do if name:find(g[i], 1, true) then return g[1] end end end
    return "star"
end

function clearTab(t)
    for _, sec in ipairs(t.secs) do
        drop(sec.sc)
        for _, page in ipairs(sec.items) do for _, w in ipairs(page) do drop(w.sc) end end
    end
end
function Cryptid.RemoveTab(name)
    for i, t in ipairs(tabs) do
        if t.name == name then
            clearTab(t)
            for _, sec in ipairs(t.secs) do
                for _, page in ipairs(sec.items) do
                    for _, w in ipairs(page) do
                        scopes[w.sc] = nil
                        if w.id then byId[w.id] = nil end
                        for _, acc in ipairs(w.acc or {}) do
                            byId[acc.id] = nil
                            for k = #binds, 1, -1 do if binds[k] == acc then table.remove(binds, k) end end
                        end
                    end
                end
                scopes[sec.sc] = nil
            end
            table.remove(tabs, i)
            if State.tab > i or State.tab > #tabs then State.tab = max(1, State.tab - 1) end
            tabT = 0
            touch()
            return true
        end
    end
    return false
end
function Cryptid.AddTab(name, fn, iconName, opts)
    Cryptid.RemoveTab(name)
    local t = setmetatable({ name = name, secs = {}, n = 0, pass = 0, passes = 1, hv = 0, on = 0, scroll = spring(0, 0.05), want = 0,
        icon = ASSETS["i_" .. tostring(iconName)] and iconName or guessIcon(name), sub = opts and opts.sub, last = opts and opts.last }, Tab)
    repeat
        t.n = 0
        local ok, e = pcall(fn, t)
        if not ok then warn("[Cryptid] tab " .. name .. ": " .. tostring(e)); break end
        t.pass = t.pass + 1
    until t.pass >= t.passes
    for _, sec in ipairs(t.secs) do sec.page, sec.skip = 0, false end
    local at = #tabs + 1
    while at > 1 and tabs[at - 1].last and not t.last do at = at - 1 end
    table.insert(tabs, at, t)
    if State.started and #tabs > 1 then
        if State.picked then if at <= State.tab then State.tab = State.tab + 1 end
        elseif State.tab ~= 1 or at == 1 then
            for i, o in ipairs(tabs) do if o ~= t and (i ~= 1) then clearTab(o) end end
            State.tab, State.jump, tabT = 1, true, 0
        end
    end
    touch()
    return t
end
function Cryptid.GetValue(id)
    local w = byId[id]
    if w then return w:GetValue() end
    return nil
end
function Cryptid.SetValue(id, ...) local w = byId[id]; if w then w:SetValue(...) end end
function Cryptid.Notify(title, msg, kind, secs) notify(title, msg, kind, secs) end

function setTheme(name)
    local th = THEMES[name]
    if not th or th == T then return end
    T = th
    State.flash = 0
    touch(); changed()
end
Cryptid.SetTheme = setTheme
end

---------------------------------------------------------------- open, close, scale
local orb = { hv = 0, k = 1, vx = 0, vy = 0, lid = spring(1), bl = 1, nb = 0, seen = tick(), x = 0, y = 0 }
local function fitWindow()
    S = clamp(min(vp.X / 1650, vp.Y / 930), 0.62, 2.2) * State.scale
    local w, h = WIN_W * S, WIN_H * S
    State.winX = State.winX or (vp.X - w) / 2 + 50 * S
    State.winY = State.winY or (vp.Y - h) / 2
    State.winX = clamp(State.winX, 60 - w, vp.X - 60)
    State.winY = clamp(State.winY, 0, max(0, vp.Y - 60))
    State.orbX = clamp(State.orbX or 60 * S, 44 * S, vp.X - 44 * S)
    State.orbY = clamp(State.orbY or vp.Y * 0.36, 54 * S, vp.Y - 54 * S)
    touch()
end
local function setOpen(v)
    if State.open == v then return end
    State.open = v
    if not v then
        if edit then endEdit() end
        listen = nil
        closePop()
    end
end
function Cryptid.Open() setOpen(true) end
function Cryptid.Minimize() setOpen(false) end
function Cryptid.Toggle() setOpen(not State.open) end
function Cryptid.IsOpen() return State.open end
local function goTab(i)
    if i == State.tab or not tabs[i] then return end
    if edit then endEdit() end
    listen = nil
    closePop()
    local old, dir = tabs[State.tab], i > State.tab and 1 or -1
    if State.flip then clearTab(State.flip.old) end
    -- the page that is not turning stays until the other one covers it
    for _, sec in ipairs(old.secs) do
        if State.m < 1 or sec.side ~= (dir == 1 and "Left" or "Right") then
            drop(sec.sc)
            for _, page in ipairs(sec.items) do for _, w in ipairs(page) do drop(w.sc) end end
        end
    end
    State.tab, State.picked = i, true
    tabT = 9
    if State.m >= 1 then State.flip = { t = 0, dir = dir, old = old } end
    touch()
end
function Cryptid.SelectTab(name) for i, t in ipairs(tabs) do if t.name == name then goTab(i) end end end

---------------------------------------------------------------- painting: the journal, closed, opening and open
local intro = nil
local drawBase, drawOrb, drawFlies
do
-- in pixels: the closed journal on its way to being the right half of the open one, and the angle of its cover
local function half(e)
    local cx, cy = State.orbX, State.orbY
    if intro then cx, cy = vp.X / 2, vp.Y / 2 + intro.y end
    local g = easeIO(e / 0.52)
    local w0, h0 = BW * orb.k * S, BH * orb.k * S
    local x, y = lerp(cx - w0 / 2, State.winX + SPINE * S, g), lerp(cy - h0 / 2, State.winY, g) - sin(pi * g) * 34 * S
    return round(x), round(y), lerp(w0, (WIN_W - SPINE) * S, g), lerp(h0, WIN_H * S, g), g, pi * easeIO((e - 0.28) / 0.72)
end

function drawBase(e)
    local x, y, w, h, g, th = half(e)
    local open = max(0, -cos(th))
    local u, v = w / 440, h / 568                      -- pixels per unit
    local lw = open * w
    local x0, W = x - lw, lw + w
    local a0 = A
    A = 1
    begin(SC.base, 1000)
    imagePx("shadow", x0 - 84 * u, y - 60 * v, W + 168 * u, h + 150 * v, 0.80)
    -- ribbon
    local rl = 30 * v * smooth((e - 0.75) / 0.25)
    rectPx(round(x + 20 * u), round(y + h - 8 * v), max(1, round(6 * u)), rl + 8 * v, T.acc, 0, 1)
    rectPx(round(x + 20 * u) + max(1, round(6 * u)), round(y + h - 8 * v), max(1, round(6 * u)), rl, T.acc, 0, 1)
    -- leather, gold line and brass corners
    rectPx(round(x0), y, round(W), round(h), T.L[1], 13 * u, 1)
    rectPx(round(x0 + 1.4 * u), y + 1.4 * v, round(W - 2.8 * u), round(h - 2.8 * v), T.L[2], 12 * u, 1)
    rectPx(round(x0 + 2.6 * u), y + 2.6 * v, round(W - 5.2 * u), round(h - 5.2 * v), mix(T.L[2], T.L[3], 0.6), 11 * u, 1)
    local c = 40 * u
    imagePx("cTR", x + w - c + 2 * u, y - 2 * v, c, c, 1)
    imagePx("cBR", x + w - c + 2 * u, y + h - c + 2 * v, c, c, 1)
    imagePx("cTL", x0 - 2 * u, y - 2 * v, c * open, c, open > 0.05 and 1 or 0)
    imagePx("cBL", x0 - 2 * u, y + h - c + 2 * v, c * open, c, open > 0.05 and 1 or 0)
    -- the block of pages
    local pw = 428 * u
    for i = 3, 1, -1 do
        local q = i * 1.7
        local col = i % 2 == 1 and mix(T.P[2], T.P[1], 0.35) or T.P[3]
        rectPx(round(x - pw * open - q * u * open), round(y + (10 + q * 0.7) * v), round(pw * (1 + open) + q * u * (1 + open)), round(548 * v), col, 2 * u, 1)
    end
    imagePx("pageL", x - pw * open, y + 10 * v, pw * open, 548 * v, 1)
    imagePx("pageR", x, y + 10 * v, pw, 548 * v, 1)
    local ia = smooth((e - 0.75) / 0.25)
    imagePx("woods", x - pw, y + 494 * v, pw * 2, 64 * v, ia * (T.dark and 0.16 or 0.20))
    imagePx("glow", x - pw, y - 120 * v, pw * 2, 620 * v, ia * (T.dark and 0.10 or 0.22), "o")
    A = a0
    finish()
end

function drawOrb(e, dt)
    local x, y, w, h, g, th = half(e)
    local c = cos(th)
    if c <= 0.01 then hide(SC.aura); hide(SC.cover) return end
    local a0 = A
    A = 1
    local hv = orb.hv * (1 - g)
    -- eyelids: it falls asleep if nobody moves, and blinks
    if mx ~= orb.x or my ~= orb.y or hv > 0.1 or e > 0 then orb.x, orb.y, orb.seen = mx, my, now end
    local want = now - orb.seen < 9 and 0.82 + 0.18 * orb.hv or 0
    if intro then want = intro.lid end
    pull(orb.lid, want, 15, 0.8, dt)
    if CFG.Ambient and now > orb.nb then orb.bl = orb.nb > 0 and 0 or 1; orb.nb = now + 2 + random() * 5 end
    if orb.bl < 1 then orb.bl, Q.on = min(1, orb.bl + dt / 0.18), true end
    local o = clamp(orb.lid.x, 0, 1) * (1 - (orb.bl < 1 and sin(pi * orb.bl) or 0))

    begin(SC.aura, 900)
    local d = h * (2.1 + 0.25 * hv)
    local br = CFG.Ambient and 0.05 * sin(now * 1.7) or 0
    imagePx("glow", x + w / 2 - d / 2, y + h / 2 - d / 2, d, d, (0.34 + br + 0.45 * hv) * (1 - g), "g")
    finish()

    begin(SC.cover, 1100)
    local cw = w * c * (1 - 0.15 * hv)
    local sk = h * (0.055 * sin(th) + 0.022 * hv)
    imagePx("glow", x + w * 0.62, y - h * 0.05, w * 0.6, h * 1.1, 0.9 * hv, "o")
    imagePx("cover", x, y - sk, cw, h + sk * 2, 1)
    local kx = cw / w
    local q = w * 0.445 / 44                           -- pixels per eye unit
    local ex, ey = x + cw * 76 / 132, y - sk + (h + sk * 2) * 74 / 170 + 2 * q
    imagePx("eye" .. round(o * 6), ex - 22 * q * kx, ey - 18 * q, 44 * q * kx, 30 * q, 1, "g")
    local lx, ly = look(ex, ey)
    if intro then lx, ly = intro.lx, 0 end
    local r = 6.6 * q * smooth((o - 0.30) / 0.6)
    local ix, iy = ex + lx * 6.2 * q * kx, ey + (2.6 * (1 - o) - 3 + ly * 1.7) * q
    circlePx("disc", ix, iy, r, T.L[1], 1)
    circlePx("disc", ix, iy, r * 0.86, T.acc, 1)
    circlePx("disc", ix, iy, r * 0.44, K.black, 1)
    circlePx("disc", ix - r * 0.32, iy - r * 0.34, r * 0.20, K.white, 0.9)
    rectPx(round(x), round(y - sk), round(cw), round(h + sk * 2), K.black, 5 * w / 132, 0.42 * sin(th))
    finish()
    A = a0
end

-- one firefly per active toggle: around the closed journal, or over the trees when it is open
function drawFlies(e)
    local n = 0
    for _, w in pairs(byId) do if w.acc and w.value and not w.own then n = n + 1 end end
    n = min(n, 10)
    if n == 0 or intro then hide(SC.flies) return end
    local t = CFG.Ambient and now or 0
    local a0, p = A, smooth(e)
    A = 1
    begin(SC.flies, 1500)
    for i = 1, n do
        local an = t * (0.55 + 0.06 * (i % 4)) + i * 2.4
        local rr = (0.92 + 0.16 * sin(t * 0.7 + i * 1.7)) * S
        local x0, y0 = State.orbX + cos(an) * 46 * rr, State.orbY + sin(an * 1.13) * 54 * rr
        local x1 = State.winX + (56 + 768 * ((i * 0.618) % 1) + 22 * sin(t * 0.31 + i)) * S
        local y1 = State.winY + (518 + 17 * sin(t * 0.43 + i * 2.1)) * S
        local x, y = lerp(x0, x1, p), lerp(y0, y1, p)
        local a = 0.62 + 0.38 * sin(t * 1.7 + i * 1.9)
        local d = 26 * S
        imagePx("glow", x - d / 2, y - d / 2, d, d, a * (T.dark and 0.9 or 1), "y")
        circlePx("disc", x, y, 1.7 * S, K.fly, a)
    end
    finish()
    A = a0
end
end

---------------------------------------------------------------- painting: tabs, titles, pages
local function railY(i) return 92 + (i - 1) * min(45, 420 / max(1, #tabs)) end
local drawRail, drawHead, drawContent, drawLamp, drawFlip
local hotW = nil
do
local titleT, titleTab, foldHv, footHv = 9, nil, 0, 0
local LINES = { "KEEP THE LAMP LIT", "COUNT THE PINES TWICE", "IT ALWAYS BLINKS FIRST", "THE LAKE KEEPS SECRETS", "BURY THIS PAGE", "ASK THE OWL AT DUSK", "NOT ALL DOORS ARE DOORS", "FOLLOW THE THIRD TRAIL" }

function drawRail(dt, live)
    local moving = false
    for i, t in ipairs(tabs) do
        local hot = live and abs(uy - railY(i)) < 19 and ux > -130 and ux < 6
        t.hot = hot
        local a, b
        t.hv, a = approach(t.hv, hot and 1 or 0, dt, 20)
        t.on, b = approach(t.on, i == State.tab and 1 or 0, dt, 16)
        moving = moving or a or b
    end
    if not (full or moving) then return end
    begin(SC.rail, 950)
    for i, t in ipairs(tabs) do
        local y, k = railY(i), max(t.on, t.hv * 0.55)
        local x = -114 - 14 * k
        local col = mix(T.cloth[(i - 1) % #T.cloth + 1], K.black, 0.30 * (1 - k))
        rect(x + 2, y - 14, 146, 34, K.black, 5, 0.28)
        rect(x, y - 17, 146, 34, col, 5)
        rect(x + 4, y - 13.5, 136, 1, T.cream, 0, 0.30); rect(x + 4, y + 12.5, 136, 1, T.cream, 0, 0.30); rect(x + 4, y - 13, 1, 26, T.cream, 0, 0.30)
        rect(x, y - 17, 4, 34, T.gold, 2, t.on)
        icon(t.icon, x + 19, y, 20, 0.80 + 0.20 * k, "o")
        label(fit(t.name, 74, 18), x + 34, y, 18, T.cream, nil, nil, 0.82 + 0.18 * k)
    end
    finish()
end

-- title in cipher that translates itself letter by letter
local function decode(s, x, cy, size, c, font, t, a, wide)
    local F, C2 = FONT[font], FONT.cipher
    for i, k in ipairs(codes(s)) do
        local g = F.g[k]
        local adv = max(g and g.a * size / F.em or 0, wide or 0)
        local up = (k >= 97 and k <= 122) and k - 32 or k
        local e = C2.g[up]
        if e and i > t then
            local z = size * 0.82
            label(CH[up], x + (adv - e.a * z / C2.em) / 2, cy, z, i > t + 1 and c or T.acc, "cipher", nil, a, true)
        elseif k ~= 32 then label(CH[k], x + (wide and (adv - g.a * size / F.em) / 2 or 0), cy, size, c, font, nil, a, true) end
        x = x + adv
    end
end

function drawHead(dt, live)
    local f = State.flip
    local tab = (f and f.dir == 1 and not f.land) and f.old or tabs[State.tab]
    if titleTab ~= tab then titleTab, titleT = tab, CFG.Secrets and 0 or 9 end
    local size = 44 + 14 * foldHv
    local hot = (live or (cap and cap.min)) and ux > 868 - size and ux < 872 and uy > 6 and uy < 10 + size
    local a, b
    State.minHot = hot
    foldHv, a = approach(foldHv, hot and 1 or 0, dt, 16)
    local over = live and ux > 540 and ux < 770 and uy > 534 and uy < 558
    footHv, b = approach(footHv, over and 1 or 0, dt, 4.5)
    local name = tab and tab.name or ""
    local last = #codes(name) * 0.045 + 0.35
    if titleT < last then titleT = titleT + dt; a, Q.on = true, true end
    if full or a then
        begin(SC.head, 1400)
        local s = fit(name, 340, 40, "disp")
        if titleT < last and can(s, "disp") then decode(s, LX, 50, 40, T.ink, "disp", (titleT - 0.30) / 0.045, 1)
        else label(s, LX, 50, 40, T.ink, "disp") end
        local e = easeOut(titleT / 0.45)
        image("under", LX - 6, 67, (min(340, textW(s, 40, "disp")) + 26) * e, 10, 0.9 * e, "a")
        label(fit(tab and tab.sub or "", 350, 17.5), LX, 87, 17.5, T.soft, nil, nil, e)
        label(fit(CFG.Title, 300, 27, "disp"), RX, 47, 27, T.ink, "disp")
        label(keyName(CFG.ToggleKey) .. " opens and closes this journal", RX, 75, 16.5, T.soft)
        local sz = 44 + 14 * foldHv
        image("fold", 868 - sz, 10, sz, sz, 1)
        label("Close", 860 - sz, 28, 18, T.acc, nil, 2, foldHv)
        finish()
    end
    if full or b then
        begin(SC.foot, 1420)
        local n = (titleTab and table.find(tabs, titleTab) or State.tab) * 2
        write(tostring(n - 1), LX, 546, 17, T.soft)
        write(tostring(n), RX + COL, 546, 17, T.soft, nil, 2)
        if CFG.Secrets then
            local s = LINES[(n / 2 - 1) % #LINES + 1]
            decode(s, 654 - #s * 5.1, 546, 14, T.soft, "body", footHv * (#s + 2) - 1, 0.55 + 0.35 * footHv, 10.2)
        end
        finish()
    end
end

-- opacity of a row leaving through the top or the bottom (Drawing has no clipping)
local function edge(y, h)
    local a = 1
    if y < TOP - 4 then a = 1 - (TOP - 4 - y) / (h * 0.6) end
    if y + h > BOT + 4 then a = min(a, 1 - (y + h - BOT - 4) / (h * 0.6)) end
    return clamp(a, 0, 1)
end

local FULL = RX + COL - LX
-- places every control of a section; in a full section the small ones are shared between the two pages
local function arrange(sec, h)
    local wait = nil
    for _, w in ipairs(sec.items[sec.page + 1]) do
        local wide = sec.w > 500
        w.left, w.rw = 14, (wide and not w.span) and INNER or sec.w - 28
        if w.measure then w:measure(w.rw) end
        if wide and not w.span then
            if wait then
                w.left, w.ry = 14 + RX - LX, wait.ry
                h = wait.ry + max(wait.h, w.h)
                wait = nil
            else w.ry = h; h = h + w.h; wait = w end
        else wait = nil; w.ry = h; h = h + w.h end
    end
    return h
end

function drawContent(dt, live)
    local tab = tabs[State.tab]
    if not tab then return end
    if tabT < 0.5 then tabT = tabT + dt; touch() end

    -- 1) layout
    local yL, yR = 0, 0
    for si, sec in ipairs(tab.secs) do
        local side = sec.side
        sec.x, sec.w = side == "Right" and RX or LX, side == "Full" and FULL or COL
        local head = (sec.name ~= "" and 46 or 14) + (sec.pages and 34 or 0)
        local h = arrange(sec, head) + 12
        local y
        if side == "Full" then y = max(yL, yR) elseif side == "Right" then y = yR else y = yL end
        if sec.fresh then sec.fresh = false; snap(sec.y, y); snap(sec.hh, h) end
        if pull(sec.y, y, 26, 0.9, dt) then touch() end
        if pull(sec.hh, h, 26, 0.9, dt) then touch() end
        if side ~= "Right" then yL = y + h + 17 end
        if side ~= "Left" then yR = y + h + 17 end
    end
    local over = max(0, max(yL, yR) - 17 - (BOT - TOP))
    tab.over = over
    if not (cap and cap.scroll) then tab.want = clamp(tab.want, 0, over) end
    if pull(tab.scroll, tab.want, (cap and cap.scroll) and 60 or 18, 1, dt) then touch() end
    local base = TOP - tab.scroll.x

    -- 2) control under the mouse
    hotW = cap and cap.w or nil
    if live and ux >= 30 and ux < 868 and uy >= TOP - 4 and uy < BOT + 4 then
        for _, sec in ipairs(tab.secs) do
            if ux >= sec.x and ux < sec.x + sec.w then
                local sy = base + sec.y.x
                for _, w in ipairs(sec.items[sec.page + 1]) do
                    local lx, ly = ux - sec.x - w.left, uy - sy - w.ry
                    if not w.still and ly >= 0 and ly < w.h and lx >= -6 and lx < w.rw + 6 then
                        hotW = w
                        if w.hover then w:hover(lx, ly, w.rw) end
                    end
                end
            end
        end
    end

    -- 3) drawing: only what changes
    local f, z = State.flip, 3000
    local enter = easeOut(tabT / 0.3)
    for si, sec in ipairs(tab.secs) do
        local sy, sh = base + sec.y.x, sec.hh.x
        if sec.pt < 0.5 then sec.pt = sec.pt + dt; touch() end
        -- while a page turns, the side where it lands stays blank
        local e = enter
        if f and not f.land and sec.side ~= (f.dir == 1 and "Right" or "Left") then e = 0 end
        local pg = false
        if sec.pages then
            local px = 0
            for i, name in ipairs(sec.pages) do
                local pw = textW(name, 18) + 26
                if i == sec.page + 1 then
                    if sec.bw.x == 0 then snap(sec.bar, px); snap(sec.bw, pw) end
                    pg = pull(sec.bar, px, 24, 0.75, dt)
                    pg = pull(sec.bw, pw, 24, 0.9, dt) or pg
                end
                px = px + pw + 2
            end
        end
        if full or pg then
            begin(sec.sc, 2000 + si * 30)
            local y0, y1 = max(sy, TOP - 10), min(sy + sh, BOT + 6)
            local ch = y1 - y0
            local ca = ch > 6 and e or 0
            rect(sec.x + 2, y0 + 3, sec.w, ch, K.black, 3, ca * 0.13)
            rect(sec.x, y0, sec.w, ch, T.card, 3, ca * T.ca)
            rect(sec.x, y0, sec.w, 1, T.ink, 0, ca * 0.10); rect(sec.x, y1 - 1, sec.w, 1, T.ink, 0, ca * 0.22)
            local ta = edge(sy + 8, 26) * e
            local pin = (si + State.tab) % 3 == 0
            local da = sy > TOP - 8 and e or 0
            if pin then image("pin", sec.x + sec.w - 34, sy - 9, 30, 30, da)
            else image("tape", sec.x + (si % 2 == 0 and sec.w - 104 or sec.w / 2 - 38), sy - 12, 76, 23, da * 0.92) end
            label(fit(sec.name, sec.w - 60, 25, "disp"), sec.x + 14, sy + 24, 25, T.ink, "disp", nil, ta)
            image("stroke", sec.x + 10, sy + 37, sec.name ~= "" and min(sec.w - 30, textW(sec.name, 25, "disp") + 40) or 0, 7, ta * 0.55)
            if sec.pages then
                local ty = sy + (sec.name ~= "" and 60 or 28)
                local pa = edge(ty - 13, 26) * e
                image("circled", sec.x + 8 + sec.bar.x, ty - 16, sec.bw.x, 32, pa, "a")
                local px = 0
                for i, name in ipairs(sec.pages) do
                    local pw = textW(name, 18) + 26
                    label(name, sec.x + 8 + px + pw / 2, ty, 18, i == sec.page + 1 and T.ink or T.soft, nil, 1, pa)
                    px = px + pw + 2
                end
            end
            finish()
        end
        for i, w in ipairs(sec.items[sec.page + 1]) do
            local awake = w:tick(dt, w == hotW)
            if awake and not w.still then Q.on = true end
            local z0 = z + (w.over or 0)
            z = z + (w.zs or 60)
            if full or awake or w.dirty then
                w.dirty = false
                local pe = easeOut((sec.pt - i * 0.014) / 0.18)
                local x, y = sec.x + w.left, sy + w.ry + (1 - pe) * 14
                -- while the section grows, rows outside of it wait
                local grow = clamp((sy + sh - (y + w.h) + 14) / 14, 0, 1)
                local a = edge(y, w.h) * e * pe * grow
                w.sx, w.sy, w.sw = x, y, w.rw
                begin(w.sc, z0)
                w:draw(x, y, w.rw, a)
                finish()
            end
        end
    end

    -- 4) the ribbon that marks how far down the page is
    if full then
        begin(SC.bar, 1450)
        local H, on = BOT - TOP, over > 1 and enter or 0
        local th = max(40, H * H / (H + over))
        rect(853, TOP, 1, H, T.ink, 0, on * 0.25)
        rect(851, TOP + (H - th) * (over > 0 and tab.scroll.x / over or 0), 5, th, T.acc, 1, on * 0.9)
        finish()
    end
end

-- the lamp under the mouse and what it reveals
local HIDDEN = { "moons", "track", "stag", "beam", "lake", "shroom", "stars", "rose" }
local SLOTS = { { 138, 226, 150 }, { 318, 352, 170 }, { 126, 470, 140 }, { 566, 232, 160 }, { 752, 356, 170 }, { 590, 470, 140 } }
function drawLamp(active)
    begin(SC.lamp, 2900)
    local on = active and smooth(min(ux, uy, WIN_W - ux, WIN_H - uy) / 60) or 0
    if State.flip then on = 0 end
    halo("glow", ux, uy, 330, on * (T.dark and 0.30 or 0.17), "v")
    if CFG.Secrets then
        for i, s in ipairs(SLOTS) do
            local d = sqrt((ux - s[1]) ^ 2 + (uy - s[2]) ^ 2)
            halo("h_" .. HIDDEN[(State.tab * 3 + i * 5) % #HIDDEN + 1], s[1], s[2], s[3], on * 0.85 * smooth(1 - (d - 30) / 150))
        end
    end
    finish()
end

-- a sheet that really turns: vertical strips that bend, rise and catch the light
function drawFlip(dt)
    local f = State.flip
    if not f then return end
    f.n = f.n or (stats.fps < 50 and 11 or 22)
    local NS = f.n
    f.t = f.t + dt / 0.46
    if f.t >= 0.94 and not f.land then f.land = true; clearTab(f.old); touch() end
    if f.t >= 1.16 then State.flip = nil; hide(SC.flip); touch() return end
    local t = clamp(f.t, 0, 1)
    t = lerp(t, smooth(t), 0.7)
    local th, up = pi * t, sin(pi * t)
    local fade = 1 - smooth((f.t - 0.98) / 0.18)
    begin(SC.flip, 9000)
    local sw = 330 * up
    image("fadeR", SPINE, 10, sw, 548, 0.42 * up)
    image("fadeL", SPINE - sw, 10, sw, 548, 0.42 * up)
    local px, pz, dw = 0, 0, 428 / NS
    local pen = 0.16 * smooth(up * 2)
    for j = 1, NS do
        local u = (j - 0.5) / NS
        local an = clamp(th + 1.25 * up * (u - 0.55), 0, pi)
        local nx, nz = px + cos(an) * dw, pz + sin(an) * dw
        local a, b = min(px, nx), max(px, nx)
        if f.dir < 0 then a, b = -b, -a end
        local rise = 0.085 * (pz + nz) / 2
        local s = 0.30 + 0.70 * abs(cos(an - 0.35 * f.dir)) - 0.22 * exp(-u * 9)
        rect(SPINE + a - 0.4, 10 - rise, b - a + 0.8, 548 + rise * 2, mix(T.P[2], mix(T.P[3], T.P[4], 0.5), clamp(s, 0.03, 0.97)), 0, fade)
        -- worn edges and lines of writing, enough for the eye to follow the bend
        rect(SPINE + a, 10 - rise, b - a + 0.5, 5, T.P[1], 0, 0.22 * fade); rect(SPINE + a, 553 + rise, b - a + 0.5, 5, T.P[1], 0, 0.22 * fade)
        local k = 1 + rise / 274
        for r = 1, 7 do
            local on = u > 0.10 and u < (r % 3 == 0 and 0.55 or 0.90) and (j * 7 + r * 5) % 6 ~= 0
            rect(SPINE + a, 284 + (r * 58 - 232) * k, b - a + 0.3, 2.2, T.ink, 0, on and pen * fade or 0)
        end
        px, pz = nx, nz
    end
    -- the edge of the sheet
    rect(SPINE + (f.dir < 0 and -px or px) - 0.7, 10 - 0.085 * pz, 1.4, 548 + 0.17 * pz, T.P[1], 0, 0.5 * fade)
    finish()
end
end

---------------------------------------------------------------- painting: popover, notes, tooltip and hotkeys
local function sheet(x, y, w, h, a)
    image("shadow", x - 24, y - 14, w + 48, h + 42, a * 0.60)
    rect(x, y, w, h, mix(T.P[2], T.P[1], 0.4), 3, a)
    rect(x + 1, y + 1, w - 2, h - 2, mix(T.P[3], T.P[4], T.dark and 0.35 or 0.75), 2, a)
end
local function drawPop(dt)
    if not pop then return end
    local p = pop
    if p.shut then
        p.t.x = p.t.x - dt / 0.11
        if p.t.x <= 0 then drop(SC.pop); pop = nil; touch() return end
    else pull(p.t, 1, 26, 0.78, dt) end
    local t = clamp(p.t.x, 0, 1)
    local x, w = p.x, p.w
    local h = p.h * (p.shut and 1 or (0.35 + 0.65 * p.t.x))
    local y = p.up and p.y + p.h - h or p.y
    begin(SC.pop, 10000)
    local a0 = A
    A = A * (p.shut and t or min(1, t * 1.8))
    sheet(x, y, w, h, 1)
    if p.kind == "list" then
        local rows = min(#p.items, MAX_ROWS)
        local over = nil
        if inside(ux, uy, x, y + 6, w, rows * ROW_H) then over = floor((uy - y - 6) / ROW_H) + 1 + p.scroll end
        p.over = over
        local target = (over or p.sel) - p.scroll
        pull(p.hv, target, 32, 0.8, dt)
        rect(x + 5, y + 7 + (clamp(p.hv.x, 1, rows) - 1) * ROW_H, w - 10, ROW_H - 2, T.gold, 3, (over or (p.sel > p.scroll and p.sel <= p.scroll + rows)) and (T.dark and 0.20 or 0.45) or 0)
        for i = 1, rows do
            local idx = i + p.scroll
            local ry = y + 6 + (i - 0.5) * ROW_H
            local ra = (ry + 12 < y + h) and clamp(t * 2.2 - i * 0.12, 0, 1) or 0
            icon("check", x + 17, ry, 16, idx == p.sel and ra or 0, "a")
            label(fit(p.items[idx], w - 42, 18), x + 31, ry, 18, T.ink, nil, nil, ra)
            -- fold between rows
            rect(x + 4, y + 6 + i * ROW_H, w - 8, 1, T.ink, 0, (i < rows and ry + ROW_H < y + h) and 0.12 * ra or 0)
        end
        if #p.items > rows then
            local H = rows * ROW_H
            local th = max(18, H * rows / #p.items)
            rect(x + w - 5, y + 6 + (H - th) * p.scroll / (#p.items - rows), 3, th, T.acc, 1, 0.8)
        end
    else
        local c = p.acc
        local sx, sy, sw, sh = x + 12, y + 12, w - 24, 122
        local hc = Color3.fromHSV(clamp(c.hue, 0, 0.9999), 1, 1)
        local ra = clamp(t * 2 - 0.6, 0, 1)
        rect(sx, sy, sw, sh, C(hc.R * 255, hc.G * 255, hc.B * 255), 0, ra)
        image("svw", sx, sy, sw, sh, ra)
        image("svb", sx, sy, sw, sh, ra)
        frame(sx, sy, sw, sh, T.ink, ra * 0.8, 2)
        halo("blot", sx + sw * c.sat, sy + sh * (1 - c.val), 20, ra, c.val > 0.55 and "k" or "W")
        image("hue", sx, sy + sh + 12, sw, 10, ra)
        disc(sx + sw * c.hue, sy + sh + 17, 7.5, T.ink, ra)
        disc(sx + sw * c.hue, sy + sh + 17, 5.5, C(hc.R * 255, hc.G * 255, hc.B * 255), ra)
        rect(sx, sy + sh + 32, sw, 10, T.P[2], 0, ra)
        for i = 0, 11 do rect(sx + sw * i / 12, sy + sh + 32, sw / 12, 10, c.col, 0, ra * (i + 0.5) / 12) end
        disc(sx + sw * c.al, sy + sh + 37, 7.5, T.ink, ra)
        disc(sx + sw * c.al, sy + sh + 37, 5.5, c.col, ra)
        disc(sx + 10, sy + sh + 65, 9, c.col, ra)
        halo("blot", sx + 10, sy + sh + 65, 28, ra)
        write(string.format("#%02X%02X%02X", c.col.r, c.col.g, c.col.b), sx + 32, sy + sh + 65, 18, T.ink, nil, nil, ra)
        write(string.format("%d%%", round(c.al * 100)), sx + sw, sy + sh + 65, 18, T.soft, nil, 2, ra)
    end
    A = a0
    finish()
end

local function pressPop()
    local p = pop
    if p.shut then return nil end
    if not inside(ux, uy, p.x, p.y, p.w, p.h) then closePop() return {} end
    if p.kind == "list" then
        local s0, y0, moved = p.scroll, uy, false
        return {
            move = function()
                if abs(uy - y0) > 6 then moved = true end
                if moved then p.scroll = clamp(s0 - round((uy - y0) / ROW_H), 0, max(0, #p.items - MAX_ROWS)) end
            end,
            up = function()
                if not moved and p.over and p.items[p.over] then
                    p.sel = p.over
                    p.pick(p.over)
                    closePop()
                end
            end,
        }
    end
    local c = p.acc
    local sx, sy, sw, sh = p.x + 12, p.y + 12, p.w - 24, 122
    local part = uy < sy + sh + 6 and 1 or (uy < sy + sh + 27 and 2 or (uy < sy + sh + 50 and 3 or 0))
    if part == 0 then return {} end
    local function move()
        local fx = clamp((ux - sx) / sw, 0, 1)
        if part == 1 then c.sat, c.val = fx, 1 - clamp((uy - sy) / sh, 0, 1)
        elseif part == 2 then c.hue = fx
        else c.al = fx end
        c:sync()
    end
    move()
    return { move = move }
end

local function drawToasts(dt)
    local ox, oy, s0, a0 = OX, OY, S, A
    OX, OY, A = 0, 0, 1
    local y = vp.Y / S - 22
    for i = #toasts, 1, -1 do
        local t = toasts[i]
        local left = t.life - (now - t.born)
        if left <= 0 then t.out = true end
        pull(t.x, t.out and 1 or 0, t.out and 20 or 17, t.out and 1 or 0.72, dt)
        if t.out and t.x.x > 0.97 then
            drop(t.sc); scopes[t.sc] = nil
            table.remove(toasts, i)
        else
            y = y - t.h
            t.y = t.y or spring(y, 0.05)
            pull(t.y, y, 20, 0.85, dt)
            local x = vp.X / S - TOAST_W - 24 + t.x.x * (TOAST_W + 70)
            local ty, a = t.y.x, clamp(1.4 - t.x.x * 1.4, 0, 1)
            local kind = KIND[t.kind]
            t.px, t.py = x, ty
            begin(t.sc, 12000 + (i % 40) * 30)
            sheet(x, ty, TOAST_W, t.h, a)
            -- the seal is stamped just after the note arrives
            local st = 1 + 0.9 * (1 - easeOut((now - t.born - 0.10) / 0.22))
            local sa = a * smooth((now - t.born - 0.08) / 0.12)
            halo("seal", x + 31, ty + 28, 47 * st, sa, kind[2])
            icon(kind[1], x + 31, ty + 28, 19 * st, sa, "o")
            label(fit(t.title, TOAST_W - 78, 21), x + 62, ty + 23, 21, T.ink, nil, nil, a)
            for k, l in ipairs(t.lines) do label(l, x + 62, ty + 26 + k * 19, 16.5, T.soft, nil, nil, a) end
            -- burning fuse
            local fw = (TOAST_W - 28) * clamp(left / t.life, 0, 1)
            local fy = ty + t.h - 6
            rect(x + 12, fy, fw, 2, T.ink, 1, a * 0.75)
            local q = 26 + 7 * sin(now * 43 + i) + 4 * sin(now * 29)
            halo("glow", x + 12 + fw, fy + 1, q * 1.7, a * 0.75, "F")
            halo("spark", x + 12 + fw, fy + 1, q, a)
            finish()
            y = y - 12
        end
    end
    OX, OY, S, A = ox, oy, s0, a0
end

local drawTip, drawHotkeys
do
local tipFor, tipT = nil, 0
function drawTip(dt)
    if hotW ~= tipFor then tipFor, tipT = hotW, 0; hide(SC.tip) end
    if not (tipFor and tipFor.tip) or cap or pop then hide(SC.tip); tipT = 0 return end
    tipT = tipT + dt
    if tipT < 0.28 then return end
    local e = easeOut((tipT - 0.28) / 0.14)
    if tipFor.tipL ~= tipFor.tip then tipFor.tipL, tipFor.tipW = tipFor.tip, wrap(tipFor.tip, 220, 17, F_REG) end
    local lines, w = tipFor.tipW, 0
    for _, l in ipairs(lines) do w = max(w, textW(l, 17, F_REG)) end
    local h = #lines * 20 + 14
    local x, y = ux + 14, uy + 18 + (1 - e) * 6
    if OX + (x + w + 34) * S > vp.X then x = ux - w - 42 end
    begin(SC.tip, 13000)
    rect(x + 2, y + 3, w + 32, h, K.black, 4, e * 0.35)
    rect(x, y, w + 32, h, T.L[1], 4, e * 0.97)
    rect(x + 3, y + 3, w + 26, 1, T.gold, 0, e * 0.5); rect(x + 3, y + h - 4, w + 26, 1, T.gold, 0, e * 0.5)
    disc(x + 10, y + h / 2, 2.6, T.gold, e)
    for i, l in ipairs(lines) do label(l, x + 20, y + 7 + (i - 0.5) * 20, 17, T.cream, nil, nil, e) end
    finish()
end

function drawHotkeys(dt)
    local n = 0
    for _, k in ipairs(binds) do
        local h = k.hot
        if h then
            local tg = h.toggle and byId[h.toggle]
            local on = (not tg) or tg.value == true
            h.t = approach(h.t or 0, on and 1 or 0, dt, 16)
            if h.t > 0 then n = n + 1 end
        end
    end
    if n == 0 then hide(SC.keys) return end
    local ox, oy, a0 = OX, OY, A
    State.keysX = clamp(State.keysX or vp.X - 214 * S, 0, vp.X - 60)
    State.keysY = clamp(State.keysY or 90 * S, 0, vp.Y - 60)
    OX, OY, A = State.keysX, State.keysY, 1
    begin(SC.keys, 500)
    local H = 46
    for _, k in ipairs(binds) do if k.hot then H = H + 26 * k.hot.t end end
    State.keysH = H
    sheet(0, 0, 192, H, 0.96)
    label("Hotkeys", 14, 21, 23, T.ink, "disp")
    image("stroke", 10, 33, 96, 6, 0.55)
    image("pin", 160, -8, 30, 30, 1)
    local y = 40
    for _, k in ipairs(binds) do
        local h = k.hot
        if h and h.t > 0 then
            local a = h.t * h.t
            marker(14, y + 9, textW(fit(h.label, 104, 17), 17), k.value and 1 or 0, a)
            label(fit(h.label, 104, 17), 14, y + 9, 17, k.value and T.ink or T.soft, nil, nil, a)
            label(fit(k.name, 66, 16), 178, y + 9, 16, k.value and T.acc or T.soft, nil, 2, a)
            y = y + 26 * h.t
        end
    end
    finish()
    OX, OY, A = ox, oy, a0
end
end

---------------------------------------------------------------- input
local pressAny, pollKeys
do
local function onBook(x, y) return inside(x, y, 0, 0, WIN_W, WIN_H) or (inside(x, y, -130, railY(1) - 22, 130, railY(#tabs) - railY(1) + 44)) end
State.onBook = onBook
local function pressWindow(btn)
    local tab = tabs[State.tab]
    if btn == 1 then
        if State.minHot then return { min = true, up = function() if State.minHot then setOpen(false) end end } end
        for i, t in ipairs(tabs) do if t.hot then goTab(i) return {} end end
    end
    if ux < 0 then return {} end
    if hotW then
        local w = hotW
        local c = w.press and w:press(ux - w.sx, uy - w.sy, btn, w.sx, w.sy, w.sw)
        w.dirty = true
        c = c or {}
        c.w = w
        if c.up then
            local up = c.up
            c.up = function() up(inside(ux, uy, w.sx, w.sy, w.sw, w.h)) end
        end
        return c
    end
    if btn ~= 1 then return {} end
    -- pages of a section
    if tab and ux > 30 and uy > TOP - 4 and uy < BOT + 4 then
        for _, sec in ipairs(tab.secs) do
            if sec.pages then
                local ty = TOP - tab.scroll.x + sec.y.x + (sec.name ~= "" and 60 or 28)
                local px = sec.x + 8
                for i, name in ipairs(sec.pages) do
                    local pw = textW(name, 18) + 26
                    if inside(ux, uy, px, ty - 15, pw, 30) then
                        if sec.page ~= i - 1 then
                            for _, w in ipairs(sec.items[sec.page + 1]) do drop(w.sc) end
                            sec.page, sec.pt = i - 1, 0
                            touch()
                        end
                        return {}
                    end
                    px = px + pw + 2
                end
            end
        end
        if tab.over > 1 then
            local y0, w0, vel, last, lt = uy, tab.want, 0, uy, now
            local bar = ux > 838
            return { scroll = true,
                move = function()
                    if bar then tab.want = clamp(w0 + (uy - y0) * (tab.over + BOT - TOP) / (BOT - TOP), 0, tab.over)
                    else
                        local w = w0 - (uy - y0)
                        if w < 0 then w = w * 0.35 elseif w > tab.over then w = tab.over + (w - tab.over) * 0.35 end
                        tab.want = w
                        if now > lt then vel = lerp(vel, (last - uy) / (now - lt), 0.5); last, lt = uy, now end
                    end
                end,
                up = function() if not bar and now - lt < 0.08 then tab.want = tab.want + vel * 0.16 end end }
        end
    end
    -- drag the journal from its header, margins or footer
    local dx, dy = State.winX - mx, State.winY - my
    return { move = function()
        State.winX = round(clamp(mx + dx, 60 - WIN_W * S, vp.X - 60))
        State.winY = round(clamp(my + dy, 0, vp.Y - 60))
    end, up = changed }
end

function State.onOrb(k)
    local w, h = BW * S * k, BH * S * k
    return inside(mx, my, State.orbX - w / 2, State.orbY - h / 2, w, h)
end
function pressAny(btn)
    if edit then
        local w = edit.w
        if hotW ~= w or pop then endEdit() end
    end
    if listen and btn == 1 and not (hotW and hotW == listen.host) then listen.host.dirty = true; listen = nil end
    local tx, ty = mx / S, my / S
    for i = #toasts, 1, -1 do
        local t = toasts[i]
        if t.px and inside(tx, ty, t.px, t.py, TOAST_W, t.h) then t.out = true return {} end
    end
    if intro then return nil end
    if pop and State.m >= 1 then local c = pressPop(); if c then return c end end
    if State.m > 0.98 and State.open then
        if State.flip then return onBook(ux, uy) and {} or nil end
        if onBook(ux, uy) then return pressWindow(btn) end
    elseif not State.open and State.m < 0.3 and btn == 1 and State.onOrb(1.15) then
        local dx, dy, x0, y0, moved = State.orbX - mx, State.orbY - my, mx, my, false
        local lx, ly, lt = mx, my, now
        orb.vx, orb.vy = 0, 0
        return { orb = true,
            move = function(dt)
                if abs(mx - x0) + abs(my - y0) > 6 then moved = true end
                if moved then State.orbX, State.orbY = mx + dx, my + dy end
                if now > lt then
                    orb.vx, orb.vy = lerp(orb.vx, (mx - lx) / (now - lt), 0.4), lerp(orb.vy, (my - ly) / (now - lt), 0.4)
                    lx, ly, lt = mx, my, now
                end
            end,
            up = function() if not moved then setOpen(true) else State.throw = true; changed() end end }
    end
    if State.keysX and SC.keys.on and btn == 1 and inside(mx, my, State.keysX, State.keysY, 192 * S, State.keysH * S) then
        local dx, dy = State.keysX - mx, State.keysY - my
        return { move = function() State.keysX, State.keysY = mx + dx, my + dy end }
    end
    return nil
end

local keyWas, bindWas = false, {}
local MOUSE_KEYS = { 0x02, 0x04, 0x05, 0x06 }
function pollKeys(active)
    if listen then
        local k = listen
        -- waits for every key to be released before accepting the new one
        local got = nil
        for vk = 0x08, 0xDE do
            if vk ~= 0x10 and vk ~= 0x11 and vk ~= 0x12 and iskeypressed(vk) then got = vk break end
        end
        if not got then for _, vk in ipairs(MOUSE_KEYS) do if iskeypressed(vk) then got = vk break end end end
        if not got then k.armed = true
        elseif k.armed then
            listen = nil
            k:SetKey(got == 0x1B and (k.fixed and k.key or 0) or got)
            keyWas, bindWas[k] = true, true
        end
        return
    end
    if edit then if active then pollEdit() end keyWas = true return end
    local d = active and iskeypressed(CFG.ToggleKey) or false
    if d and not keyWas and not intro then setOpen(not State.open) end
    keyWas = d
    for _, k in ipairs(binds) do
        if not k.fixed then
            local p = active and k.key ~= 0 and iskeypressed(k.key) or false
            local was, v = bindWas[k], k.value
            if k.mode == "hold" then v = p
            elseif k.mode == "always" then v = true
            elseif k.mode == "toggle" then if p and not was then v = not v end
            else v = p and not was end
            bindWas[k] = p
            if v ~= k.value then k.value = v; k.host.dirty, Q.on = true, true end
        end
    end
    local tab = tabs[State.tab]
    if tab and State.m >= 1 and tab.over and tab.over > 1 and inside(ux, uy, 0, 0, WIN_W, WIN_H) then
        if iskeypressed(0x22) then tab.want = min(tab.over, tab.want + 14) elseif iskeypressed(0x21) then tab.want = max(0, tab.want - 14) end
    end
end
end

---------------------------------------------------------------- main loop
local step
do
local last, vpAt, frames, fpsAt = tick(), 0, 0, tick()
local sent = nil
local down1, down2 = false, false
local seen = {}
function step()
    now = tick()
    budget = stats.fps < 50 and 3500 or 6000
    local dt = clamp(now - last, 0.0005, 0.05)
    last = now
    frames = frames + 1
    if now - fpsAt >= 0.5 then
        stats.fps, stats.ms = frames / (now - fpsAt), Q.cost / frames * 1000
        frames, fpsAt, Q.cost = 0, now, 0
    end
    if now >= vpAt then
        vpAt = now + 0.5
        local v = workspace.CurrentCamera.ViewportSize
        if v.X > 50 and (v.X ~= vp.X or v.Y ~= vp.Y or not State.winX) then
            if State.winX and State.fitted then State.winX, State.winY = State.winX / vp.X * v.X, State.winY / vp.Y * v.Y end
            vp = { X = v.X, Y = v.Y }
            State.fitted = true
            fitWindow()
        end
    end

    -- input
    mx, my = Mouse.X, Mouse.Y
    OX, OY = State.winX, State.winY
    ux, uy = (mx - OX) / S, (my - OY) / S
    local okA, active = pcall(isrbxactive)
    active = not okA or active == true
    local d1, d2 = active and ismouse1pressed() or false, active and ismouse2pressed() or false
    if d1 and not down1 then cap = pressAny(1)
    elseif d1 and cap and cap.move then cap.move(dt)
    elseif not d1 and down1 then local c = cap; cap = nil; if c then Q.on = true; if c.up then c.up() end end end
    if d2 and not down2 then if State.m >= 1 and State.open then pressAny(2) end end
    down1, down2 = d1, d2
    pollKeys(active)
    if not alive then return end
    OX, OY = State.winX, State.winY
    ux, uy = (mx - OX) / S, (my - OY) / S

    -- keep the mouse away from the game while it is over the interface
    local overUI = CFG.Block and active and (edit ~= nil or cap ~= nil or pop ~= nil or (State.m >= 1 and State.onBook(ux, uy)))
    if sent ~= overUI and type(setrobloxinput) == "function" then sent = overUI; pcall(setrobloxinput, not overUI) end

    -- full speed while something moves or the mouse is on the interface; otherwise it rests.
    -- input is read on every frame either way, so waking up takes no time
    local over = (State.m > 0 and inside(ux, uy, -140, -20, WIN_W + 160, WIN_H + 40)) or (State.m < 1 and max(abs(mx - State.orbX), abs(my - State.orbY)) < 100 * S)
    local moved = (mx ~= Q.mx or my ~= Q.my) and (over or Q.over)
    Q.mx, Q.my, Q.over = mx, my, over
    if full or moved or cap or pop or edit or listen or #toasts > 0 or State.m ~= (State.open and 1 or 0) or State.flip then Q.till = now + 0.5
    elseif Q.on then Q.till = max(Q.till, now + 0.1) end
    Q.on = false
    if not (intro or (active and now < Q.till)) then
        if now < Q.beat then return end
        dt = clamp(now - Q.seen, 0.0005, 0.05)
    end
    Q.seen, Q.beat = now, now + (not active and 0.1 or (stats.fps < 50 and 0.08 or 0.033))

    -- intro: the journal falls on the table, wakes up, looks around and opens
    if intro then
        intro.t = intro.t + dt
        local t = intro.t
        local fall = clamp(t / 0.30, 0, 1)
        local b = clamp((t - 0.30) / 0.22, 0, 1)
        intro.y = -(vp.Y * 0.62) * (1 - fall * fall) - 26 * S * sin(pi * b) * (t > 0.30 and 1 or 0)
        intro.lid = t > 0.52 and 1 or 0
        intro.lx = t < 0.70 and 0 or (t < 0.90 and -0.95 or 0.95)
        orb.k = 2.7
        orb.bl, orb.nb = 1, now + 2
        touch()
        if t > 1.12 then
            if not State.open then setOpen(true) end
            if State.m >= 1 then intro = nil; orb.k = 1 end
        end
    end

    -- opening and closing
    local target = State.open and 1 or 0
    if State.m ~= target then
        if target == 1 then State.m = min(1, State.m + dt / 0.62) else State.m = max(0, State.m - dt / 0.46) end
        touch()
    end
    local m = State.m

    -- closed journal: inertia and edge magnet
    if m < 0.5 and not intro then
        local a
        orb.hv, a = approach(orb.hv, ((active and State.onOrb(1.15)) or (cap and cap.orb)) and 1 or 0, dt, 14)
        if State.throw and not (cap and cap.orb) then
            local side = 60 * S
            State.sx = State.sx or { x = State.orbX, v = orb.vx, e = 0.1, to = (State.orbX + orb.vx * 0.18 < vp.X / 2) and side or vp.X - side }
            State.sy = State.sy or { x = State.orbY, v = orb.vy, e = 0.1, to = clamp(State.orbY + orb.vy * 0.18, 70 * S, vp.Y - 70 * S) }
            local p = pull(State.sx, State.sx.to, 11, 0.7, dt)
            local q = pull(State.sy, State.sy.to, 11, 0.8, dt)
            State.orbX, State.orbY = State.sx.x, State.sy.x
            if not p and not q then State.throw, State.sx, State.sy = nil, nil, nil; changed() end
        elseif State.throw then State.throw, State.sx, State.sy = nil, nil, nil end
    end

    -- if the whole window moves everything is repainted; otherwise only what is alive
    if seen.x ~= OX or seen.y ~= OY or seen.s ~= S or seen.t ~= T or seen.ox ~= State.orbX or seen.oy ~= State.orbY then
        seen.x, seen.y, seen.s, seen.t, seen.ox, seen.oy = OX, OY, S, T, State.orbX, State.orbY
        touch()
    end
    if full then drawBase(m) end
    drawOrb(m, dt)
    drawFlies(m)
    if m > 0 then
        -- the text of the page is prepared while the cover opens
        A = smooth((m - 0.80) / 0.20)
        local live = m >= 1 and State.open and active and not cap and not pop and not intro and not State.flip
        drawRail(dt, live)
        drawHead(dt, live)
        drawContent(dt, live)
        drawLamp(active and State.open and m >= 1)
        full = false
        drawFlip(dt)
        drawPop(dt)
        drawTip(dt)
        A = 1
        State.shown = true
    elseif State.shown then
        State.shown = false
        for _, n in ipairs({ "rail", "lamp", "head", "foot", "bar", "tip", "flip" }) do hide(SC[n]) end
        if pop then drop(SC.pop); pop = nil end
        if State.flip then clearTab(State.flip.old); State.flip = nil end
        local tab = tabs[State.tab]
        if tab then for _, sec in ipairs(tab.secs) do hide(sec.sc); for _, w in ipairs(sec.items[sec.page + 1]) do hide(w.sc); w.hv = 0 end end end
        full = false
    else full = false end
    drawHotkeys(dt)
    if #toasts > 0 then drawToasts(dt) end
    if pending then pending = false; touch() end

    if saveAt and now > saveAt and not cap then save() end
end
end

---------------------------------------------------------------- load and unload
pcall(function()
    if not CFG.Save then return end
    makefolder(CFG.Folder)
    if not isfile(CFG.Folder .. "/config.json") then return end
    local c = HttpService:JSONDecode(readfile(CFG.Folder .. "/config.json"))
    saved = type(c.values) == "table" and c.values or {}
    T = THEMES[c.theme] or T
    State.scale = clamp(tonumber(c.scale) or State.scale, 0.7, 1.5)
    CFG.ToggleKey = tonumber(c.key) or CFG.ToggleKey
    if c.intro ~= nil then CFG.Intro = c.intro == true end
    if c.ambient ~= nil then CFG.Ambient = c.ambient == true end
    if c.secrets ~= nil then CFG.Secrets = c.secrets == true end
    if c.block ~= nil then CFG.Block = c.block == true end
    local v = workspace.CurrentCamera.ViewportSize
    vp = { X = v.X, Y = v.Y }
    if tonumber(c.winX) then State.winX, State.winY = c.winX * v.X, c.winY * v.Y end
    if tonumber(c.orbX) then State.orbX, State.orbY = c.orbX * v.X, c.orbY * v.Y end
end)

local busy, dying, mine = false, false, nil
function Cryptid.Unload()
    if not alive then return end
    if busy then dying = true return end
    if saveAt then save() end
    alive = false
    if _G.__CryptidStep == mine then _G.__CryptidStep = nil end
    if type(setrobloxinput) == "function" then pcall(setrobloxinput, true) end
    for s in pairs(scopes) do drop(s) end
    if _G.Cryptid == Cryptid then _G.Cryptid = nil end
    print("[Cryptid] unloaded")
end
Cryptid.Stats = stats
_G.Cryptid = Cryptid

if CFG.Settings then
    Cryptid.AddTab("Settings", function(tab)
        local look = tab:Section("Cover", "Full")
        look:Themes()

        local win = tab:Section("Journal", "Left")
        local sc = win:SliderInt("cryptid_scale", "Size", 70, 150, 100)
        sc.dump = false
        sc.value = round(State.scale * 100)
        snap(sc.f, sc:frac(sc.value))
        -- applied on release: resizing while dragging would move the slider itself
        local press = W.Slider.press
        sc.press = function(self, ...)
            local c = press(self, ...)
            if c then
                local up = c.up
                c.up = function() up(); State.scale = self.value / 100; fitWindow(); changed() end
            end
            return c
        end
        sc.cb = function(v) if not sc.drag then State.scale = v / 100; fitWindow() end end
        local mk = win:Toggle("cryptid_key_row", "Open and close", true)
        mk.own, mk.bare, mk.dump = true, true, false
        local kb = win:Keybind("cryptid_key", CFG.ToggleKey, "toggle")
        kb.fixed, kb.dump = true, false
        kb:SetKey(CFG.ToggleKey)
        kb.onKey = function(vk) CFG.ToggleKey = vk; touch() end
        win:Tip("Click it, then press the new key. Esc cancels.")
        win:HoldButton("Burn the journal", 0.9, function() Cryptid.Unload() end)
        win:Tip("Hold it until the fuse burns out. It unloads the interface; your settings stay saved.")

        local fx = tab:Section("Strange things", "Right")
        local function opt(id, label, key, tip)
            local t = fx:Toggle(id, label, CFG[key], function(v) CFG[key] = v; touch() end)
            t.own, t.dump, t.value = true, false, CFG[key]
            snap(t.s, CFG[key] and 1 or 0)
            fx:Tip(tip)
        end
        opt("cryptid_ambient", "Living details", "Ambient", "Fireflies and eyes that blink. Turn it off and an idle journal costs almost nothing.")
        opt("cryptid_secrets", "Invisible ink", "Secrets", "Ciphered titles and drawings that only show up under the lamp.")
        opt("cryptid_intro", "Opening scene", "Intro", "The journal falls, wakes up and opens. It takes a little over a second.")
        opt("cryptid_block", "Shield the mouse", "Block", "Asks Matcha to keep the mouse away from the game while it is over the journal.")
    end, "gear", { last = true, sub = "How the journal looks and behaves" })
end

local failed = 0
mine = function()
    if not alive then return end
    busy = true
    local t0 = os.clock()
    local ok, e = pcall(step)
    Q.cost = Q.cost + os.clock() - t0
    busy = false
    if dying then return Cryptid.Unload() end
    if ok then failed = 0 return end
    A = 1
    failed = failed + 1
    if failed == 1 then warn("[Cryptid] " .. tostring(e)) end
    if failed > 60 then warn("[Cryptid] stopped after repeated errors"); Cryptid.Unload() end
end
_G.__CryptidStep = mine
local function start()
    State.started, State.fitted = true, true
    local v = workspace.CurrentCamera.ViewportSize
    if v.X > 50 then vp = { X = v.X, Y = v.Y } end
    fitWindow()
    if CFG.Intro then intro = { t = 0, y = -vp.Y, lid = 0, lx = 0 }; orb.k = 2.7; orb.lid.x = 0 else State.open = true end
    tabT = 0
    -- the connection is reused between loads instead of being disconnected
    if not _G.__CryptidConn then
        _G.__CryptidConn = RunService.RenderStepped:Connect(function()
            local f = _G.__CryptidStep
            if f then f() end
        end)
    end
end

start()
print("[Cryptid] ready: " .. keyName(CFG.ToggleKey) .. " opens and closes the journal")
