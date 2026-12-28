-- Deobfuscated (BlackAir:Main AST VM)

local v_2 = ((((type(cloneref) == "function") and cloneref)) or function(v_1)
    return v_1
end)
local v_3 = ((((type(compareinstances) == "function") and compareinstances)) or nil)
local v_4
v_4 = function(v_5, v_6)
    if ((v_5 == nil) or (v_6 == nil)) then
        return false
    end
    if (v_5 == v_6) then
        return true
    end
    if v_3 then
        local v_7, v_8 = pcall(v_3, v_5, v_6)
        if v_7 then
            return (v_8 == true)
        end
    end
    return false
end
local v_9 = v_2(game:GetService("Players"))
local v_10 = v_2(game:GetService("RunService"))
local v_11 = v_2(game:GetService("UserInputService"))
local v_12 = v_2(game:GetService("ReplicatedStorage"))
local v_13 = v_2(game:GetService("Lighting"))
local v_14 = v_2(game:GetService("GuiService"))
local v_15 = v_9.LocalPlayer
local v_16 = ((((type(getgenv) == "function") and getgenv())) or _G)
local v_17 = { "Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "FogEnd", "GlobalShadows", "ExposureCompensation", "EnvironmentDiffuseScale", "EnvironmentSpecularScale" }
local v_18
v_18 = function()
    local v_19 = { keys = {}, atmosphere = nil, corrections = {}, enabled = {} }
    for v_20, v_21 in ipairs(v_17) do
        local v_22, v_23 = pcall(function()
            return v_13[v_21]
        end)
        if v_22 then
            v_19.keys[v_21] = v_23
        end
    end
    local v_24 = v_13:FindFirstChildOfClass("Atmosphere")
    if v_24 then
        v_19.atmosphere = { Density = v_24.Density, Haze = v_24.Haze, Glare = v_24.Glare }
    end
    for v_25, v_26 in ipairs(v_13:GetChildren()) do
        if v_26:IsA("ColorCorrectionEffect") then
            v_19.corrections[v_26] = { Brightness = v_26.Brightness, Contrast = v_26.Contrast, Saturation = v_26.Saturation, TintColor = v_26.TintColor }
            v_19.enabled[v_26] = v_26.Enabled
        end
    end
    return v_19
end
local v_27
v_27 = function(v_28)
    if (not v_28) then
        return
    end
    for v_29, v_30 in pairs(v_28.keys) do
        pcall(function()
            v_13[v_29] = v_30
        end)
    end
    local v_31 = v_13:FindFirstChildOfClass("Atmosphere")
    if (v_31 and v_28.atmosphere) then
        pcall(function()
            v_31.Density = v_28.atmosphere.Density
            v_31.Haze = v_28.atmosphere.Haze
            v_31.Glare = v_28.atmosphere.Glare
        end)
    end
    for v_32, v_33 in pairs(v_28.corrections) do
        if v_32.Parent then
            pcall(function()
                v_32.Brightness = v_33.Brightness
                v_32.Contrast = v_33.Contrast
                v_32.Saturation = v_33.Saturation
                v_32.TintColor = v_33.TintColor
            end)
        end
    end
    for v_34, v_35 in pairs((v_28.enabled or {})) do
        if v_34.Parent then
            pcall(function()
                v_34.Enabled = v_35
            end)
        end
    end
end
local v_36 = Color3.fromRGB(215, 215, 215)
local v_37
v_37 = function(v_38)
    if (type(v_38) ~= "table") then
        return nil
    end
    v_38.keys = (v_38.keys or {})
    if (((v_38.keys.Brightness or 0)) >= 3) then
        v_38.keys.Brightness = 1
    end
    if (v_38.keys.Ambient == v_36) then
        v_38.keys.Ambient = Color3.fromRGB(255, 255, 255)
    end
    if (v_38.keys.OutdoorAmbient == v_36) then
        v_38.keys.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
    end
    if (((v_38.keys.FogEnd or 0)) > 100000) then
        v_38.keys.FogEnd = 900
    end
    if (v_38.keys.GlobalShadows == false) then
        v_38.keys.GlobalShadows = true
    end
    if (v_38.keys.ExposureCompensation == 0.8) then
        v_38.keys.ExposureCompensation = 0
    end
    if v_38.atmosphere then
        if (v_38.atmosphere.Density == 0) then
            v_38.atmosphere.Density = 0.4
        end
        if (v_38.atmosphere.Haze == 0) then
            v_38.atmosphere.Haze = 1.5
        end
    end
    return v_38
end
local v_39 = v_37(v_16.__forestLightBase)
if (not v_39) then
    v_39 = v_37(v_18())
    v_16.__forestLightBase = v_39
end
v_27(v_39)
;(function()
    local v_40 = v_12:FindFirstChild("Systems")
    local v_41
    v_41 = function()
        local v_42 = v_16.__forestHub
        if v_42 then
            pcall(function()
                if v_42.state then
                    v_42.state.running = false
                    v_42.state.travelNoclip = false
                    v_42.state.farmNoclipOwned = false
                end
            end)
            pcall(function()
                v_42.unload()
            end)
        end
        v_16.__forestHub = nil
        v_16.__forestSanityOrig = nil
        if (type(restorefunction) == "function") then
            pcall(function()
                local v_43 = (v_40 and v_40:FindFirstChild("Player"))
                local v_44 = (v_43 and v_43:FindFirstChild("SanityModifiers"))
                if v_44 then
                    local v_45, v_46 = pcall(require, v_44)
                    if ((v_45 and (type(v_46) == "table")) and (type(v_46.StaminaDrain) == "function")) then
                        restorefunction(v_46.StaminaDrain)
                    end
                    if ((v_45 and (type(v_46) == "table")) and (type(v_46.StaminaRegen) == "function")) then
                        restorefunction(v_46.StaminaRegen)
                    end
                    if ((v_45 and (type(v_46) == "table")) and (type(v_46.SprintSpeed) == "function")) then
                        restorefunction(v_46.SprintSpeed)
                    end
                end
                if (UI and UI.Toast) then
                    pcall(restorefunction, UI.Toast)
                end
            end)
        end
        for v_47, v_48 in ipairs(workspace:GetChildren()) do
            local v_49 = v_48.Name
            if ((type(v_49) == "string") and (((string.sub(v_49, 1, 7) == "forest_") or (string.sub(v_49, 1, 4) == "svc_")))) then
                pcall(function()
                    v_48:Destroy()
                end)
            end
        end
        local v_50 = { v_15:FindFirstChild("PlayerGui"), v_2(game:GetService("CoreGui")) }
        if (type(gethui) == "function") then
            local v_51, v_52 = pcall(gethui)
            if (v_51 and (typeof(v_52) == "Instance")) then
                table.insert(v_50, v_52)
            end
        end
        for v_53, v_54 in ipairs(v_50) do
            if v_54 then
                for v_55, v_56 in ipairs(v_54:GetChildren()) do
                    local v_57 = v_56.Name
                    if ((type(v_57) == "string") and (((v_57 == "forest_hub") or (string.sub(v_57, 1, 4) == "svc_")))) then
                        pcall(function()
                            v_56:Destroy()
                        end)
                    end
                end
            end
        end
        local v_58 = v_15.Character
        if v_58 then
            for v_59, v_60 in ipairs(v_58:GetDescendants()) do
                if (v_60:IsA("BasePart") and (((v_60.Name == "forest_anchor") or ((v_60.Parent and (v_60.Parent.Name == "forest_anchor")))))) then
                    pcall(function()
                        v_60:Destroy()
                    end)
                end
            end
            local v_61 = v_58:FindFirstChildOfClass("Humanoid")
            if v_61 then
                if v_61.Sit then
                    pcall(function()
                        v_61.Sit = false
                    end)
                end
                if (v_58:GetAttribute("Ragdolled") == true) then
                    pcall(function()
                        v_58:SetAttribute("Ragdolled", false)
                    end)
                end
            end
        end
    end
    v_41()
end)()
do
    local v_62 = { workspace:FindFirstChild("Animals"), workspace:FindFirstChild("Beasts"), workspace:FindFirstChild("Bandits") }
    local v_63 = workspace:FindFirstChild("Ghosts")
    if v_63 then
        table.insert(v_62, v_63:FindFirstChild("Normal"))
        table.insert(v_62, v_63:FindFirstChild("Boss"))
    end
    for v_64, v_65 in ipairs(v_62) do
        if v_65 then
            for v_66, v_67 in ipairs(v_65:GetChildren()) do
                local v_68 = v_67:FindFirstChild("HumanoidRootPart")
                if (v_68 and v_68.Anchored) then
                    pcall(function()
                        v_68.Anchored = false
                    end)
                end
            end
        end
    end
end
local v_69 = {}
local v_70 = v_12:FindFirstChild("Systems")
local v_71 = (v_70 and v_70:FindFirstChild("Combat"))
local v_72 = (v_71 and v_71:FindFirstChild("Remotes"))
local v_73 = (v_72 and v_72:FindFirstChild("SwordHit"))
local v_74 = (v_72 and v_72:FindFirstChild("SwordSwing"))
local v_75 = (v_72 and v_72:FindFirstChild("GunFire"))
local v_76 = nil
do
    local v_77 = (v_71 and v_71:FindFirstChild("SwordConfig"))
    if v_77 then
        local v_78, v_79 = pcall(require, v_77)
        if (v_78 and (type(v_79) == "table")) then
            v_76 = v_79
        end
    end
end
local v_80 = 100000
do
    local v_81 = (v_71 and v_71:FindFirstChild("GunConfig"))
    if v_81 then
        local v_82, v_83 = pcall(require, v_81)
        if ((v_82 and (type(v_83) == "table")) and (type(v_83.SeedMax) == "number")) then
            v_80 = v_83.SeedMax
        end
    end
end
local v_84 = { running = true, char = nil, hum = nil, hrp = nil, connections = {}, esp = {}, hooks = {}, sanityConns = {}, baseMaxHealth = 100, swingGen = 0, noclipActive = false, collideOriginal = {}, travelPose = nil, travelNoclip = false, lastFarmPos = nil, godGraceUntil = 0, playerFiring = 0, farmNoclipOwned = false, dodges = 0, retreating = false, exitVoted = false, autoTask = "idle", dryHunt = {}, logBuf = {}, logFileAt = 0, routePhase = "idle", routeCycles = 0, routeStartedAt = 0, needAmmo = false, lobbyBusy = false, lastKeyPress = 0, safeBlocked = false, safeUntil = 0, adminFlag = nil, adminUntil = 0, emergencyStopped = false, savedChests = {}, openedChests = setmetatable({}, { __mode = "k" }), openedChestPos = {}, ghostManualOff = false, CollectionService = v_2(game:GetService("CollectionService")), chestSaveAt = 0, farmHostileEngaged = false, farmAttackWindow = false, ghostDefending = false, lastHostileCueAt = 0, ncTicks = 0, ncSeen = 0, ncStallSince = 0, ncCheckAt = 0, lastCombatTelemetryAt = 0, syntheticClicks = {}, lastEquipAt = 0, adminKicked = false, adminRankCache = {} }
v_84.recordCombatInput = function(v_85)
    local v_86 = os.clock()
    v_84.lastCombatTelemetryAt = v_86
    local v_87 = v_84.syntheticClicks
    if v_87 then
        v_87[((#v_87) + 1)] = { t = v_86, kind = (v_85 or "attack") }
        if ((#v_87) > 12) then
            table.remove(v_87, 1)
        end
    end
end
local v_88 = {}
v_84.firePromptZero = function(v_89, v_90, v_91)
    if (v_89 and (v_89.ClassName == "ProximityPrompt")) then
        v_90 = (v_90 or 1)
        local v_92 = v_89.HoldDuration
        local v_93, v_94 = pcall(function()
            return v_89.MaxActivationDistance
        end)
        pcall(function()
            if (v_89.MaxActivationDistance < 16) then
                v_89.MaxActivationDistance = 16
            end
        end)
        if v_91 then
            v_89.HoldDuration = 0
        end
        for v_95 = 1, v_90, 1 do
            v_89:InputHoldBegin()
            if (not v_91) then
                task.wait(v_89.HoldDuration)
            end
            v_89:InputHoldEnd()
        end
        v_89.HoldDuration = v_92
        if (v_93 and v_94) then
            pcall(function()
                v_89.MaxActivationDistance = v_94
            end)
        end
        return true
    else
        error("userdata<ProximityPrompt> expected")
    end
end
local v_96 = { auraOn = false, auraRange = 9, auraInterval = 0.16, auraMax = 4, auraFast = true, auraLead = (-1), silentOn = false, silentFov = 180, autoShoot = false, gunRange = 400, gunRate = 0.12, farmAnimals = false, farmGhosts = false, farmBoss = false, farmPop = false, farmPreta = false, farmSaming = false, farmKong = false, farmGiftBoss = false, farmBandits = false, bossDodge = true, dodgeRange = 42, dodgeDistance = 70, farmStandoff = 8, farmUnder = true, farmDepth = 8, farmUnderStand = 1.0, shrineBoss = "Pop", autoShrine = false, autoEvent = false, autoQuest = false, questType = "Khmer (KhmerDagger)", farmEscapeDist = 130, farmHeight = 2, farmRange = 1500, farmRate = 0.12, farmMax = 4, farmGod = true, farmFast = true, travelPose = "Sit", digOn = false, digRange = 300, digRate = 0.2, digFov = 360, infStamina = false, infFood = false, sanityLock = false, sanityValue = 100, godMode = false, bypassFall = true, godHp = 50000, ghostWard = false, wardRadius = 60, wardStep = 80, speedBoost = false, walkSpeed = 36, jumpPower = 50, infJump = false, noclip = false, espOn = false, hideAnimalEsp = false, bossEsp = false, ghostEsp = false, beastEsp = false, animalEsp = false, monkEsp = false, chestEsp = false, oreEsp = false, treeEsp = false, homeEsp = false, espHighlight = true, espRange = 350, fullbright = false, clockLock = false, clockHour = 0, autoLoop = false, autoMaster = false, autoHunt = true, autoMine = true, autoChop = true, autoCraft = false, dayHunt = 2, dayIron = 3, dayWood = 1, nightHunt = 3, nightIron = 1, nightWood = 2, woodLow = 8, chopRange = 900, mineRange = 900, chopSwings = 10, craftItem = "Firewood", craftKeep = 1, autoEquipWeapon = false, weaponAnimal = "Machete", weaponBoss = "Machete", lowHpOn = false, lowHpPct = 35, healResumePct = 80, autoCampfire = false, fireFuelMin = 0.3, bossEvade = false, evadeRange = 60, evadeStep = 30, ghostDefend = true, ghostDefendRange = 40, exitOn = false, exitDay = 5, profileAutoSave = true, profileAutoLoad = true, profileSlot = "main", hubUrl = "", lobbyPlaceId = 0, routeLoop = false, routeSessionMin = 25, routeAutoExit = true, nightGhostFirst = false, ghostFirstRange = 400, sellMeat = true, sellWood = false, sellIron = false, buyAmmo = true, ammoBuyCount = 2, rollPerk = false, perkRolls = 1, upgradeWeapon = false, upgradeItem = "Machete", gunFarm = false, gunMode = "gun", silentAim = false, ghostBlock = true, dashOnCharge = true, autoEat = false, eatAt = 40, autoBandage = false, noCooldown = false, dashNoCooldown = false, noCamShake = false, autoStat = false, autoStatId = "MaxHealth", autoSpark = false, autoGrill = false, autoChest = false, autoGiftBox = false, autoCub = false, cubFeedAt = 60, autoWildCub = false, autoPossess = true, bypassPossess = true, bypassTelemetry = true, bypassKillAura = true, blockNetBeat = false, blockInputTape = false, blockControlState = false, adminDetect = true, adminKick = true, safeMode = false, safeRange = 80, autoReconnect = false, tracerOn = false, friendEsp = false, espScale = 1, streamHide = true, lowLagMode = ((v_11.TouchEnabled and (not v_11.KeyboardEnabled))), drawEsp = false, waBoxEsp = true, waBoxStyle = "Corner", waBoxThickness = 1, waHealthEsp = true, waSkeletonEsp = false, waTracerOrigin = "Bottom", waEspFps = 60, waRainbow = false, chestMemory = false, uiScale = 1 }
local v_97 = 120
local v_98 = "forest_hub/hub.log"
local v_99
v_99 = function(...)
    local v_100 = select("#", ...)
    local v_101 = table.create(v_100)
    for v_102 = 1, v_100, 1 do
        v_101[v_102] = tostring(select(v_102, ...))
    end
    local v_103 = ((((type(os.date) == "function") and os.date("%H:%M:%S"))) or string.format("%.0f", os.clock()))
    local v_104 = (v_103 .. (" " .. table.concat(v_101, " ")))
    v_84.logBuf[((#v_84.logBuf) + 1)] = v_104
    if ((#v_84.logBuf) > v_97) then
        table.remove(v_84.logBuf, 1)
    end
end
local v_105 = {}
do
    local v_106
    if (type(gethui) == "function") then
        local v_107, v_108 = pcall(gethui)
        if (v_107 and (typeof(v_108) == "Instance")) then
            v_106 = v_108
        end
    end
    if (not v_106) then
        pcall(function()
            v_106 = game:GetService("CoreGui")
        end)
    end
    if ((not v_106) and v_15) then
        v_106 = v_15:FindFirstChild("PlayerGui")
    end
    local v_109 = string.format("%x", math.random(0, 0xFFFFFF))
    v_105.token = v_109
    local v_110 = Instance.new("ScreenGui")
    v_110.Name = ("svc_" .. v_109)
    v_110.ResetOnSpawn = false
    v_110.IgnoreGuiInset = true
    v_110.DisplayOrder = 999
    v_110.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    if v_106 then
        pcall(function()
            v_110.Parent = v_106
        end)
    end
    v_105.gui = v_110
    if v_84 then
        v_84.stealthGui = v_110
    end
end
v_105.randomName = function(v_111)
    return string.format("%s_%s", (v_111 or "n"), string.format("%x", math.random(0, 0xFFFFFF)))
end
local v_112
v_112 = function(v_113)
    if (not v_113) then
        return nil
    end
    if v_113:IsA("BasePart") then
        return v_113
    end
    if v_113:IsA("Model") then
        if v_113.PrimaryPart then
            return v_113.PrimaryPart
        end
        for v_114, v_115 in ipairs(v_113:GetDescendants()) do
            if v_115:IsA("BasePart") then
                return v_115
            end
        end
        return nil
    end
    for v_116, v_117 in ipairs(v_113:GetChildren()) do
        if v_117:IsA("BasePart") then
            return v_117
        end
        if v_117:IsA("Model") then
            local v_118 = (v_117.PrimaryPart or v_117:FindFirstChildWhichIsA("BasePart"))
            if v_118 then
                return v_118
            end
        end
    end
    return nil
end
local v_119 = { { path = { "Animals" }, kind = "animal" }, { path = { "Ghosts", "Normal" }, kind = "ghost" }, { path = { "Ghosts", "Boss" }, kind = "boss" }, { path = { "Beasts" }, kind = "beast" }, { path = { "Bandits" }, kind = "bandit" } }
local v_120 = {}
local v_121
v_121 = function()
    local v_122 = {}
    for v_123, v_124 in ipairs(v_119) do
        local v_125 = v_120[v_123]
        if ((not v_125) or (not v_125.Parent)) then
            v_125 = workspace
            for v_126, v_127 in ipairs(v_124.path) do
                v_125 = (v_125 and v_125:FindFirstChild(v_127))
                if (not v_125) then
                    break
                end
            end
            v_120[v_123] = v_125
        end
        if v_125 then
            v_122[((#v_122) + 1)] = { folder = v_125, kind = v_124.kind }
        end
    end
    return v_122
end
v_84.targetPartOf = function(v_128)
    if (not v_128) then
        return nil
    end
    return ((((v_128:FindFirstChild("HumanoidRootPart") or v_128:FindFirstChild("RootPart")) or v_128:FindFirstChild("KrasueHead")) or v_128.PrimaryPart) or v_128:FindFirstChildWhichIsA("BasePart"))
end
local v_129
v_129 = function(v_130, v_131)
    if v_130 then
        local v_132 = v_130:GetAttribute("CF")
        if (typeof(v_132) == "CFrame") then
            if ((v_131 and v_131.Parent) and (((v_132.Position - v_131.Position)).Magnitude > 3.5)) then
                return v_131.Position
            end
            return v_132.Position
        end
    end
    return ((v_131 and v_131.Position) or nil)
end
v_84.isProtectedModel = function(v_133)
    if (not v_133) then
        return true
    end
    if (v_133:GetAttribute("NoDamage") == true) then
        return true
    end
    local v_134 = v_84.CollectionService
    if v_134 then
        for v_135, v_136 in ipairs({ "ShopNPC", "EnhanceNPC", "PerkNPC", "CodeNPC", "NoDamage", "LocName" }) do
            if v_134:HasTag(v_133, v_136) then
                return true
            end
        end
    end
    return false
end
v_84.isMonkModel = function(v_137)
    if ((not v_137) or (not v_137:IsA("Model"))) then
        return false
    end
    if (v_137:GetAttribute("MonkName") ~= nil) then
        return true
    end
    local v_138 = string.lower(v_137.Name)
    if (string.find(v_138, "monk", 1, true) and (not string.find(v_138, "outfit", 1, true))) then
        return true
    end
    local v_139 = v_84.CollectionService
    if (v_139 and v_139:HasTag(v_137, "LocName")) then
        return true
    end
    return false
end
v_84.collectMonks = function(v_140)
    local v_141 = v_84.monkCache
    if (not v_141) then
        v_141 = { at = 0, allList = {}, hostileList = {} }
        v_84.monkCache = v_141
    end
    local v_142 = os.clock()
    if ((v_142 - v_141.at) < 0.4) then
        return ((v_140 and v_141.allList) or v_141.hostileList)
    end
    local v_143, v_144, v_145 = {}, {}, {}
    local v_146
    v_146 = function(v_147)
        if (((not v_147) or (not v_147:IsA("Model"))) or v_145[v_147]) then
            return
        end
        if (not v_84.isMonkModel(v_147)) then
            return
        end
        local v_148 = (((v_84.CollectionService and v_84.CollectionService:HasTag(v_147, "LocName"))) or v_84.isProtectedModel(v_147))
        local v_149 = (((v_147:FindFirstChild("HumanoidRootPart") or v_147.PrimaryPart) or v_147:FindFirstChild("Head")) or v_147:FindFirstChildWhichIsA("BasePart"))
        local v_150 = v_147:FindFirstChildOfClass("Humanoid")
        if (v_149 and ((v_148 or ((v_150 and (v_150.Health > 0)))))) then
            v_145[v_147] = true
            local v_151 = { model = v_147, part = v_149, hum = v_150, isQuest = v_148 }
            v_143[((#v_143) + 1)] = v_151
            if (not v_148) then
                v_144[((#v_144) + 1)] = v_151
            end
        end
    end
    local v_152 = workspace:FindFirstChild("Bandits")
    if v_152 then
        for v_153, v_154 in ipairs(v_152:GetChildren()) do
            if v_154:IsA("Model") then
                v_146(v_154)
            end
        end
    end
    local v_155 = workspace:FindFirstChild("Ghosts")
    if v_155 then
        for v_156, v_157 in ipairs({ "Normal", "Boss" }) do
            local v_158 = v_155:FindFirstChild(v_157)
            if v_158 then
                for v_159, v_160 in ipairs(v_158:GetChildren()) do
                    if v_160:IsA("Model") then
                        v_146(v_160)
                    end
                end
            end
        end
    end
    for v_161, v_162 in ipairs(workspace:GetChildren()) do
        if v_162:IsA("Model") then
            v_146(v_162)
        end
    end
    if v_84.CollectionService then
        for v_163, v_164 in ipairs(v_84.CollectionService:GetTagged("LocName")) do
            if (v_164:IsA("Model") and v_164:IsDescendantOf(workspace)) then
                v_146(v_164)
            end
        end
    end
    v_141.at = v_142
    v_141.allList = v_143
    v_141.hostileList = v_144
    return ((v_140 and v_143) or v_144)
end
local v_165
v_165 = function()
    local v_166 = v_15.Character
    local v_167 = (v_166 and v_166:FindFirstChild("HumanoidRootPart"))
    if (not v_167) then
        return {}
    end
    local v_168 = v_84.animalPoolCache
    if (not v_168) then
        v_168 = { at = 0, root = nil, list = {} }
        v_84.animalPoolCache = v_168
    end
    local v_169 = os.clock()
    local v_170 = ((v_96.lowLagMode and 0.25) or 0.12)
    if ((v_168.root == v_167) and (((v_169 - v_168.at)) < v_170)) then
        return v_168.list
    end
    local v_171 = {}
    local v_172 = {}
    local v_173
    v_173 = function(v_174, v_175)
        if (((not v_174) or (not v_174:IsA("Model"))) or v_172[v_174]) then
            return
        end
        if v_84.isProtectedModel(v_174) then
            return
        end
        if ((v_175 == "animal") and v_174:GetAttribute("Amb")) then
            return
        end
        local v_176 = v_84.targetPartOf(v_174)
        local v_177 = v_174:FindFirstChildOfClass("Humanoid")
        if ((v_176 and v_177) and (v_177.Health > 0)) then
            v_172[v_174] = true
            local v_178 = (v_129(v_174, v_176) or v_176.Position)
            local v_179 = (v_178 - v_167.Position)
            local v_180 = Vector3.new(v_179.X, 0, v_179.Z)
            table.insert(v_171, { model = v_174, part = v_176, hum = v_177, pos = v_178, offset = v_179, flat = v_180, dist = v_180.Magnitude, kind = v_175 })
        end
    end
    for v_181, v_182 in ipairs(v_121()) do
        for v_183, v_184 in ipairs(v_182.folder:GetChildren()) do
            if v_184:IsA("Model") then
                v_173(v_184, v_182.kind)
            elseif (v_182.kind == "bandit") then
                for v_185, v_186 in ipairs(v_184:GetChildren()) do
                    if v_186:IsA("Model") then
                        v_173(v_186, "bandit")
                    end
                end
            end
        end
    end
    for v_187, v_188 in ipairs(v_84.collectMonks(false)) do
        v_173(v_188.model, "bandit")
    end
    if v_84.CollectionService then
        for v_189, v_190 in ipairs(v_84.CollectionService:GetTagged("GiftBoss")) do
            if (v_190:IsA("Model") and v_190:IsDescendantOf(workspace)) then
                v_173(v_190, "boss")
            end
        end
    end
    for v_191, v_192 in ipairs(workspace:GetChildren()) do
        if (v_192:IsA("Model") and (not v_172[v_192])) then
            if (v_192:GetAttribute("KongPhase") ~= nil) then
                v_173(v_192, "boss")
            else
                local v_193 = string.lower(v_192.Name)
                if (string.find(v_193, "kong", 1, true) or string.find(v_193, "khanom", 1, true)) then
                    v_173(v_192, "boss")
                end
            end
        end
    end
    table.sort(v_171, function(v_194, v_195)
        return (v_194.dist < v_195.dist)
    end)
    v_168.at = v_169
    v_168.root = v_167
    v_168.list = v_171
    return v_171
end
local v_196 = { Size = Vector3.new(6, 6, 6), Offset = Vector3.new(0, 0, (-3)) }
local v_197
v_197 = function()
    local v_198 = v_15.Character
    local v_199 = (v_198 and v_198:FindFirstChildWhichIsA("Tool"))
    return ((v_199 and v_199.Name) or "Machete")
end
local v_200
v_200 = function(v_201)
    local v_202 = v_196
    if (v_76 and (type(v_76.HitboxFor) == "function")) then
        local v_203, v_204 = pcall(v_76.HitboxFor, (v_201 or v_197()))
        if (((v_203 and (type(v_204) == "table")) and (typeof(v_204.Size) == "Vector3")) and (typeof(v_204.Offset) == "Vector3")) then
            v_202 = v_204
        end
    end
    return v_202
end
local v_205
v_205 = function(v_206, v_207)
    local v_208 = v_15.Character
    local v_209 = (v_208 and v_208:FindFirstChild("HumanoidRootPart"))
    if (not v_209) then
        return {}
    end
    local v_210 = (v_206 or 9)
    local v_211 = (v_207 or 8)
    local v_212 = v_84.hitScanPool
    if (not v_212) then
        local v_213 = OverlapParams.new()
        v_213.FilterType = Enum.RaycastFilterType.Exclude
        v_213.MaxParts = 512
        v_212 = { params = v_213, char = nil, targetKind = {}, inBox = {}, added = {} }
        v_84.hitScanPool = v_212
    end
    local v_214 = v_121()
    local v_215 = v_212.targetKind
    local v_216 = v_212.inBox
    local v_217 = v_212.added
    table.clear(v_215)
    for v_218, v_219 in ipairs(v_214) do
        for v_220, v_221 in ipairs(v_219.folder:GetChildren()) do
            v_215[v_221] = v_219.kind
        end
    end
    for v_222, v_223 in ipairs(v_84.collectMonks(false)) do
        v_215[v_223.model] = "bandit"
    end
    local v_224 = v_200(v_197())
    if (v_212.char ~= v_208) then
        v_212.char = v_208
        v_212.params.FilterDescendantsInstances = { v_208 }
    end
    table.clear(v_216)
    local v_225, v_226 = pcall(function()
        return workspace:GetPartBoundsInBox((v_209.CFrame * CFrame.new(v_224.Offset)), v_224.Size, v_212.params)
    end)
    if (v_225 and (type(v_226) == "table")) then
        for v_227, v_228 in ipairs(v_226) do
            local v_229 = v_228
            while (v_229 and (v_229 ~= workspace)) do
                if v_215[v_229] then
                    v_216[v_229] = true
                    break
                end
                v_229 = v_229.Parent
            end
        end
    end
    local v_230 = v_209.CFrame.LookVector
    local v_231 = Vector3.new(v_230.X, 0, v_230.Z)
    v_231 = (((v_231.Magnitude > 0.01) and v_231.Unit) or Vector3.new(0, 0, (-1)))
    local v_232 = {}
    table.clear(v_217)
    local v_233
    v_233 = function(v_234, v_235)
        if (((not v_234) or (not v_234:IsA("Model"))) or v_217[v_234]) then
            return
        end
        if v_84.isProtectedModel(v_234) then
            return
        end
        if ((v_235 == "animal") and v_234:GetAttribute("Amb")) then
            return
        end
        local v_236 = v_84.targetPartOf(v_234)
        local v_237 = v_234:FindFirstChildOfClass("Humanoid")
        if ((v_236 and v_237) and (v_237.Health > 0)) then
            v_217[v_234] = true
            local v_238 = (((v_129(v_234, v_236) or v_236.Position)) - v_209.Position)
            local v_239 = Vector3.new(v_238.X, 0, v_238.Z)
            local v_240 = v_239.Magnitude
            local v_241 = (((v_216[v_234] == true) and (v_240 <= (v_210 + 0.01))) and (math.abs(v_238.Y) <= v_211))
            if (((not v_241) and (v_240 <= v_210)) and (math.abs(v_238.Y) <= v_211)) then
                if (((v_235 ~= "animal") or (v_240 < 1.5)) or (v_239.Unit:Dot(v_231) > 0.3)) then
                    v_241 = true
                end
            end
            if v_241 then
                table.insert(v_232, { model = v_234, part = v_236, hum = v_237, offset = v_238, flat = v_239, dist = v_240, kind = v_235 })
            end
        end
    end
    for v_242, v_243 in ipairs(v_214) do
        for v_244, v_245 in ipairs(v_243.folder:GetChildren()) do
            if v_245:IsA("Model") then
                v_233(v_245, v_243.kind)
            elseif (v_243.kind == "bandit") then
                for v_246, v_247 in ipairs(v_245:GetChildren()) do
                    if v_247:IsA("Model") then
                        v_233(v_247, "bandit")
                    end
                end
            end
        end
    end
    for v_248, v_249 in ipairs(v_84.collectMonks(false)) do
        v_233(v_249.model, "bandit")
    end
    table.sort(v_232, function(v_250, v_251)
        return (v_250.dist < v_251.dist)
    end)
    return v_232
end
local v_252
v_252 = function()
    local v_253 = v_15.Character
    local v_254 = (v_253 and v_253:FindFirstChild("HumanoidRootPart"))
    if (not v_254) then
        return { "no character / no HumanoidRootPart" }
    end
    local v_255 = {}
    local v_256 = v_254.CFrame.LookVector
    local v_257 = Vector3.new(v_256.X, 0, v_256.Z)
    v_257 = (((v_257.Magnitude > 0.01) and v_257.Unit) or Vector3.new(0, 0, (-1)))
    local v_258 = v_200(v_197())
    table.insert(v_255, string.format("root %.0f %.0f %.0f | facing %.2f %.2f | box %.0fx%.0fx%.0f @ z%.1f", v_254.Position.X, v_254.Position.Y, v_254.Position.Z, v_257.X, v_257.Z, v_258.Size.X, v_258.Size.Y, v_258.Size.Z, v_258.Offset.Z))
    local v_259 = {}
    local v_260 = OverlapParams.new()
    v_260.FilterType = Enum.RaycastFilterType.Exclude
    v_260.FilterDescendantsInstances = { v_253 }
    v_260.MaxParts = 512
    local v_261, v_262 = pcall(function()
        return workspace:GetPartBoundsInBox((v_254.CFrame * CFrame.new(v_258.Offset)), v_258.Size, v_260)
    end)
    if (v_261 and (type(v_262) == "table")) then
        for v_263, v_264 in ipairs(v_262) do
            local v_265 = v_264
            while (v_265 and (v_265 ~= workspace)) do
                if (v_265:IsA("Model") and v_265:FindFirstChildOfClass("Humanoid")) then
                    v_259[v_265] = true
                    break
                end
                v_265 = v_265.Parent
            end
        end
    end
    for v_266, v_267 in ipairs(v_121()) do
        local v_268 = v_267.folder:GetChildren()
        table.insert(v_255, string.format("[%s] %s -> %d children", v_267.kind, v_267.folder:GetFullName(), (#v_268)))
        for v_269, v_270 in ipairs(v_268) do
            local v_271 = v_270:FindFirstChild("HumanoidRootPart")
            local v_272 = v_270:FindFirstChildOfClass("Humanoid")
            local v_273
            if (not v_271) then
                v_273 = "no HumanoidRootPart"
            elseif (not v_272) then
                v_273 = "no Humanoid"
            elseif (v_272.Health <= 0) then
                v_273 = string.format("dead hp=%.0f", v_272.Health)
            elseif (not v_271.CanQuery) then
                v_273 = "CanQuery = false"
            elseif v_270:GetAttribute("Amb") then
                v_273 = "Amb attribute set"
            else
                local v_274 = (((v_129(v_270, v_271) or v_271.Position)) - v_254.Position)
                local v_275 = Vector3.new(v_274.X, 0, v_274.Z)
                local v_276 = v_275.Magnitude
                local v_277 = (((v_276 > 0.01) and v_275.Unit:Dot(v_257)) or 1)
                local v_278 = ((((v_267.kind == "animal") and (v_276 <= 9)) and (math.abs(v_274.Y) <= 8)) and (((v_276 < 1.5) or (v_277 > 0.3))))
                if v_259[v_270] then
                    v_273 = string.format("IN BOX d=%.1f dy=%.1f dot=%.2f hp=%.0f", v_276, v_274.Y, v_277, v_272.Health)
                elseif v_278 then
                    v_273 = string.format("IN BOX (animal reach) d=%.1f dy=%.1f dot=%.2f hp=%.0f", v_276, v_274.Y, v_277, v_272.Health)
                else
                    v_273 = string.format("OUT BOX d=%.1f dy=%.1f dot=%.2f hp=%.0f", v_276, v_274.Y, v_277, v_272.Health)
                end
            end
            table.insert(v_255, ("  " .. (v_270.Name .. (" :: " .. v_273))))
        end
    end
    return v_255
end
local v_279
v_279 = function(v_280, v_281, v_282, v_283)
    if (v_283 >= 359) then
        return true
    end
    local v_284 = (v_280 - v_281)
    local v_285 = Vector3.new(v_284.X, 0, v_284.Z)
    local v_286 = Vector3.new(v_282.X, 0, v_282.Z)
    if ((v_285.Magnitude < 0.05) or (v_286.Magnitude < 0.05)) then
        return true
    end
    local v_287 = math.deg(math.acos(math.clamp(v_286.Unit:Dot(v_285.Unit), (-1), 1)))
    return (v_287 <= (v_283 * 0.5))
end
local v_288
v_288 = function()
    local v_289 = workspace.CurrentCamera
    local v_290 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
    if v_289 then
        return v_289.CFrame.LookVector
    end
    if v_290 then
        return v_290.CFrame.LookVector
    end
    return Vector3.new(0, 0, (-1))
end
local v_291 = { swings = 0, slots = 0, farms = 0, travels = 0, digs = 0, shots = 0 }
local v_292 = { Sit = { R15 = "rbxassetid://2506281703", R6 = "rbxassetid://178130996" }, Climb = { R15 = "rbxassetid://180436334", R6 = "rbxassetid://180436148" } }
local v_293 = { Sit = Enum.HumanoidStateType.Seated, Climb = Enum.HumanoidStateType.Climbing }
local v_294 = nil
local v_295 = nil
local v_296 = {}
local v_297
v_297 = function()
    for v_298, v_299 in pairs(v_296) do
        pcall(function()
            v_299.track:Destroy()
        end)
        pcall(function()
            v_299.anim:Destroy()
        end)
    end
    v_296 = {}
    v_294 = nil
    v_295 = nil
end
local v_300
v_300 = function()
    if v_294 then
        pcall(function()
            v_294:Stop(0.12)
        end)
        v_294 = nil
    end
    v_295 = nil
end
local v_301
v_301 = function(v_302)
    if ((v_295 == v_302) and v_294) then
        return
    end
    v_300()
    local v_303 = v_292[v_302]
    if (not v_303) then
        return
    end
    local v_304 = v_15.Character
    local v_305 = (v_304 and v_304:FindFirstChildOfClass("Humanoid"))
    if ((not v_305) or (v_305.Health <= 0)) then
        return
    end
    local v_306 = v_305:FindFirstChildOfClass("Animator")
    if (not v_306) then
        v_306 = Instance.new("Animator")
        v_306.Parent = v_305
    end
    local v_307 = (if (v_305.RigType == Enum.HumanoidRigType.R15) then v_303.R15 else v_303.R6)
    local v_308 = v_296[v_302]
    if (v_308 and ((((v_308.id ~= v_307) or (v_308.animator ~= v_306)) or (v_308.animator.Parent ~= v_305)))) then
        pcall(function()
            v_308.track:Destroy()
        end)
        pcall(function()
            v_308.anim:Destroy()
        end)
        v_296[v_302] = nil
        v_308 = nil
    end
    if (not v_308) then
        local v_309 = Instance.new("Animation")
        v_309.AnimationId = v_307
        local v_310, v_311 = pcall(function()
            return v_306:LoadAnimation(v_309)
        end)
        if ((not v_310) or (not v_311)) then
            v_309:Destroy()
            return
        end
        v_311.Priority = Enum.AnimationPriority.Action4
        v_311.Looped = true
        v_308 = { id = v_307, anim = v_309, track = v_311, animator = v_306 }
        v_296[v_302] = v_308
    end
    pcall(function()
        v_308.track:Play(0.16)
    end)
    v_294 = v_308.track
    v_295 = v_302
end
local v_312
v_312 = function(v_313)
    if ((not v_313) or (v_313 == "None")) then
        return
    end
    v_84.travelPose = v_313
    v_301(v_313)
end
local v_314
v_314 = function()
    v_84.travelPose = nil
    v_84.poseToken = (((v_84.poseToken or 0)) + 1)
    v_300()
    local v_315 = v_15.Character
    local v_316 = (v_315 and v_315:FindFirstChildOfClass("Humanoid"))
    if (v_316 and v_316.Sit) then
        pcall(function()
            v_316.Sit = false
        end)
        pcall(function()
            v_316:ChangeState(Enum.HumanoidStateType.GettingUp)
        end)
    end
end
local v_317 = nil
local v_318
v_318 = function()
    if v_317 then
        pcall(function()
            v_317:Destroy()
        end)
        v_317 = nil
    end
end
local v_319
v_319 = function()
    if (v_317 and v_317.Parent) then
        return
    end
    local v_320 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
    if (not v_320) then
        return
    end
    local v_321 = Instance.new("BodyVelocity")
    v_321.Name = "forest_anchor"
    v_321.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    v_321.Velocity = Vector3.zero
    v_321.Parent = v_320
    v_317 = v_321
end
local v_322 = { "tree", "canopy", "leaf", "leaves", "bush", "foliage", "branch", "trunk", "plant", "vine" }
local v_323
v_323 = function(v_324)
    local v_325 = string.lower(v_324.Name)
    for v_326, v_327 in ipairs(v_322) do
        if string.find(v_325, v_327, 1, true) then
            return true
        end
    end
    return false
end
local v_328
v_328 = function(v_329, v_330)
    local v_331 = Vector3.new(v_329.X, (((v_330 or v_329.Y)) + 6), v_329.Z)
    local v_332 = RaycastParams.new()
    v_332.FilterType = Enum.RaycastFilterType.Exclude
    local v_333 = v_15.Character
    if v_333 then
        v_332.FilterDescendantsInstances = { v_333 }
    end
    local v_334 = workspace:Raycast(v_331, (Vector3.new(0, (-1), 0) * 420), v_332)
    if (not v_334) then
        return nil
    end
    if v_323(v_334.Instance) then
        for v_335 = 1, 3, 1 do
            local v_336 = (v_334.Position + Vector3.new(0, (-1), 0))
            local v_337 = workspace:Raycast(v_336, (Vector3.new(0, (-1), 0) * 420), v_332)
            if (not v_337) then
                return nil
            end
            if (not v_323(v_337.Instance)) then
                return v_337.Position
            end
            v_334 = v_337
        end
        return nil
    end
    return v_334.Position
end
v_84.travelTarget = function(v_338, v_339)
    if (((v_338.X ~= v_338.X) or (v_338.Y ~= v_338.Y)) or (v_338.Z ~= v_338.Z)) then
        return nil
    end
    if v_339 then
        local v_340 = Vector3.new((v_339.X - v_338.X), 0, (v_339.Z - v_338.Z))
        if (v_340.Magnitude > 0.05) then
            return CFrame.lookAt(v_338, Vector3.new(v_339.X, v_338.Y, v_339.Z))
        end
        return CFrame.new(v_338, (v_338 + Vector3.new(0, 0, (-1))))
    end
    return CFrame.new(v_338)
end
v_84.sitSeat = function(v_341, v_342)
    if (not v_341) then
        return false
    end
    if (not v_341.Sit) then
        pcall(function()
            v_341.Sit = true
        end)
    end
    local v_343 = (os.clock() + ((v_342 or 0.10)))
    while (os.clock() < v_343) do
        if (v_341.Sit and (v_341:GetState() == Enum.HumanoidStateType.Seated)) then
            break
        end
        task.wait(0.015)
    end
    if (not v_341.Sit) then
        pcall(function()
            v_341.Sit = true
        end)
    end
    return (v_341.Sit == true)
end
local v_344
v_344 = function(v_345, v_346, v_347, v_348)
    local v_349 = v_84.travelTarget(v_346, v_347)
    if (not v_349) then
        return false
    end
    local v_350 = v_345.Parent
    local v_351 = (v_350 and v_350:FindFirstChildOfClass("Humanoid"))
    if v_348 then
        if (v_351 and (not v_351.Sit)) then
            pcall(function()
                v_351.Sit = true
            end)
            v_10.Heartbeat:Wait()
        end
        v_345.CFrame = v_349
        v_345.AssemblyLinearVelocity = Vector3.zero
        v_345.AssemblyAngularVelocity = Vector3.zero
        return true
    end
    if v_351 then
        if v_351.Sit then
            v_351.Sit = false
        end
        local v_352 = v_351:GetState()
        if (((((v_352 == Enum.HumanoidStateType.Seated) or (v_352 == Enum.HumanoidStateType.FallingDown)) or (v_352 == Enum.HumanoidStateType.PlatformStanding)) or (v_352 == Enum.HumanoidStateType.Climbing)) or (v_352 == Enum.HumanoidStateType.Swimming)) then
            pcall(function()
                v_351:ChangeState(Enum.HumanoidStateType.GettingUp)
            end)
            pcall(function()
                v_351:ChangeState(Enum.HumanoidStateType.Freefall)
            end)
        end
    end
    v_345.CFrame = v_349
    v_345.AssemblyLinearVelocity = Vector3.zero
    v_345.AssemblyAngularVelocity = Vector3.zero
    return true
end
v_84.sitWarpOnce = function(v_353, v_354, v_355, v_356)
    if (not v_353) then
        return false
    end
    local v_357 = v_84.travelTarget(v_354, v_355)
    if (not v_357) then
        return false
    end
    local v_358 = v_353.Parent
    local v_359 = (v_358 and v_358:FindFirstChildOfClass("Humanoid"))
    local v_360
    v_360 = function()
        v_353.CFrame = v_357
        v_353.AssemblyLinearVelocity = Vector3.zero
        v_353.AssemblyAngularVelocity = Vector3.zero
    end
    if v_359 then
        pcall(function()
            v_359.Sit = true
        end)
        v_10.Heartbeat:Wait()
        v_10.Heartbeat:Wait()
    end
    v_360()
    local v_361 = math.clamp((v_356 or 0.12), 0.12, 1.5)
    local v_362 = (os.clock() + v_361)
    local v_363 = 0
    while (os.clock() < v_362) do
        local v_364 = (v_353.Position - v_357.Position)
        if ((Vector2.new(v_364.X, v_364.Z).Magnitude > 1.5) and (v_363 < 8)) then
            v_363 += 1
            if v_359 then
                pcall(function()
                    v_359.Sit = true
                end)
            end
            v_360()
        end
        v_10.Heartbeat:Wait()
    end
    if v_359 then
        pcall(function()
            v_359.Sit = false
        end)
        pcall(function()
            v_359:ChangeState(Enum.HumanoidStateType.GettingUp)
        end)
    end
    task.wait(0.06)
    return true
end
local v_365
v_365 = function()
    local v_366 = v_15.Character
    local v_367 = (v_366 and v_366:FindFirstChild("HumanoidRootPart"))
    local v_368 = (v_366 and v_366:FindFirstChildOfClass("Humanoid"))
    if v_368 then
        pcall(function()
            v_368.Sit = false
        end)
    end
    if (not v_367) then
        return
    end
    local v_369 = v_328((v_367.Position + Vector3.new(0, 120, 0)), (v_367.Position.Y + 120))
    if v_369 then
        v_367.CFrame = CFrame.new((v_369 + Vector3.new(0, 3.5, 0)))
        v_367.AssemblyLinearVelocity = Vector3.zero
        v_367.AssemblyAngularVelocity = Vector3.zero
    end
end
local v_370 = 0.22
local v_371 = { "machete", "dagger", "sword", "axe", "pickaxe", "scythe", "blade", "muay", "fists", "gunblade" }
local v_372
v_372 = function(v_373)
    if (not v_373) then
        return false
    end
    if v_76 then
        if ((type(v_76.Tools) == "table") and v_76.Tools[v_373.Name]) then
            return true
        end
        if ((type(v_76.ToolOverrides) == "table") and v_76.ToolOverrides[v_373.Name]) then
            return true
        end
    end
    local v_374 = string.lower(v_373.Name)
    for v_375, v_376 in ipairs(v_371) do
        if string.find(v_374, v_376, 1, true) then
            return true
        end
    end
    return false
end
local v_377
v_377 = function()
    local v_378 = v_15.Character
    if (not v_378) then
        return nil
    end
    local v_379 = v_378:FindFirstChildWhichIsA("Tool")
    if v_379 then
        return v_379
    end
    if (not v_96.autoEquipWeapon) then
        return nil
    end
    local v_380 = v_15:FindFirstChild("Backpack")
    if (not v_380) then
        return nil
    end
    local v_381 = v_378:FindFirstChildOfClass("Humanoid")
    local v_382
    for v_383, v_384 in ipairs(v_380:GetChildren()) do
        if ((v_384:IsA("Tool") and v_384:FindFirstChild("Handle")) and v_372(v_384)) then
            if string.find(string.lower(v_384.Name), "machete", 1, true) then
                v_382 = v_384
                break
            end
            v_382 = (v_382 or v_384)
        end
    end
    if (v_382 and v_381) then
        pcall(function()
            v_381:EquipTool(v_382)
        end)
        v_84.lastEquipAt = os.clock()
        task.wait(0.15)
        return v_382
    end
    return v_379
end
local v_385
v_385 = function(v_386)
    local v_387 = v_15.Character
    if (not v_387) then
        return nil
    end
    local v_388 = v_387:FindFirstChildWhichIsA("Tool")
    if v_388 then
        if ((not v_386) or string.find(string.lower(v_388.Name), v_386, 1, true)) then
            return v_388
        end
    end
    local v_389 = v_15:FindFirstChild("Backpack")
    if (not v_389) then
        return v_388
    end
    for v_390, v_391 in ipairs(v_389:GetChildren()) do
        if (v_391:IsA("Tool") and (((not v_386) or string.find(string.lower(v_391.Name), v_386, 1, true)))) then
            local v_392 = v_387:FindFirstChildOfClass("Humanoid")
            if v_392 then
                pcall(function()
                    v_392:EquipTool(v_391)
                end)
                v_84.lastEquipAt = os.clock()
                task.wait(0.12)
            end
            return v_391
        end
    end
    return v_388
end
local v_393 = { combo = 0, busyUntil = 0, nextAt = 0, lastIndex = 1, lastLead = 0.25 }
local v_394
v_394 = function(v_395)
    local v_396 = v_197()
    local v_397, v_398, v_399, v_400, v_401
    if v_76 then
        local v_402, v_403 = pcall(v_76.HitsFor, v_396)
        if ((v_402 and (type(v_403) == "table")) and ((#v_403) > 0)) then
            v_397 = v_403
        end
        local v_404, v_405 = pcall(v_76.SlashSpeedFor, v_396)
        if ((v_404 and (type(v_405) == "number")) and (v_405 > 0)) then
            v_398 = v_405
        end
        if ((type(v_76.Tools) == "table") and (type(v_76.Tools[v_396]) == "table")) then
            v_399 = tonumber(v_76.Tools[v_396].MinInterval)
        end
        v_400 = tonumber(v_76.FinalCooldown)
        v_401 = tonumber(v_76.EquipDelay)
    end
    v_397 = (v_397 or { { HitTime = 0.38, Duration = 0.98, Damage = 22 } })
    v_398 = (v_398 or 1.5)
    local v_406 = (((((math.max(v_395, 1) - 1)) % (#v_397))) + 1)
    local v_407 = v_397[v_406]
    local v_408 = math.max((((v_407.Speed or 1)) * v_398), 0.01)
    local v_409 = (((v_407.HitTime or 0.38)) / v_408)
    local v_410 = (((v_407.Duration or 0.98)) / v_408)
    return v_406, v_407, v_409, v_410, (#v_397), (v_400 or 0.7), v_399, (v_401 or 0.5)
end
local v_411
v_411 = function(v_412, v_413, v_414, v_415, v_416, v_417, v_418)
    if v_96.bypassKillAura then
        local v_419 = (math.random(0, 18) / 1000)
        local v_420 = (math.max((v_417 or 0.06), v_412) + (v_419 * 0.5))
        local v_421 = math.max((v_420 + 0.06), v_413)
        if (((v_414 and v_415) and (v_414 >= v_415)) and (((v_416 or 0)) > 0)) then
            v_421 = (v_421 + v_416)
        end
        if ((v_417 and (v_417 > 0)) and v_418) then
            v_420 = math.max(v_417, math.min(v_412, v_420))
            v_421 = math.max((v_420 + 0.04), v_417)
            if (((v_414 and v_415) and (v_414 >= v_415)) and (((v_416 or 0)) > 0)) then
                v_421 = (v_421 + (v_416 * 0.5))
            end
        end
        return v_420, (v_421 + v_419)
    end
    local v_422 = v_96.auraLead
    if ((type(v_422) == "number") and (v_422 >= 0)) then
        return (v_422 / 1000), v_413
    elseif ((v_418 or v_96.auraFast) or v_96.noCooldown) then
        return 0.04, math.min(v_413, 0.16)
    end
    return v_412, v_413
end
local v_423
v_423 = function()
    v_84.swingGen = (((v_84.swingGen or 0)) + 1)
    v_84.swingToken = (((v_84.swingToken or 0)) + 1)
    local v_424 = v_15.Character
    if (v_424 and (v_424:GetAttribute("Attacking") ~= nil)) then
        pcall(function()
            v_424:SetAttribute("Attacking", nil)
        end)
    end
end
local v_425
v_425 = function(v_426, v_427)
    if ((type(v_426) ~= "table") or ((#v_426) == 0)) then
        return false
    end
    local v_428 = 0
    for v_429, v_430 in ipairs(v_426) do
        if ((type(v_430) == "userdata") and v_430.Parent) then
            v_428 += 1
        end
    end
    if (v_428 == 0) then
        return false
    end
    local v_431 = v_15.Character
    local v_432 = (v_431 and v_431:FindFirstChildOfClass("Humanoid"))
    if (((not v_431) or (not v_432)) or (v_432.Health <= 0)) then
        return false
    end
    if v_96.bypassKillAura then
        if ((v_431:GetAttribute("Ragdolled") == true) or (v_431:GetAttribute("SkillCasting") == true)) then
            return false
        end
        local v_433 = v_431:FindFirstChildWhichIsA("Tool")
        if ((not v_433) or (v_433:FindFirstChild("GunClient") ~= nil)) then
            return false
        end
    end
    local v_434 = (v_393.combo + 1)
    local v_435, v_436, v_437, v_438, v_439, v_440, v_441, v_442 = v_394(v_434)
    if (v_96.bypassKillAura and (((os.clock() - ((v_84.lastEquipAt or 0)))) < ((v_442 or 0.5)))) then
        return false
    end
    v_393.combo = v_434
    local v_443, v_444 = v_411(v_437, v_438, v_435, v_439, v_440, v_441, v_427)
    v_393.lastIndex = v_435
    v_393.lastLead = v_443
    local v_445 = v_84.swingGen
    v_84.swingToken = (((v_84.swingToken or 0)) + 1)
    local v_446 = v_84.swingToken
    if v_431 then
        pcall(function()
            v_431:SetAttribute("Attacking", v_435)
        end)
    end
    if v_84.recordCombatInput then
        v_84.recordCombatInput("melee")
    end
    if v_74 then
        pcall(function()
            v_74:FireServer(v_435)
        end)
    end
    task.delay(v_444, function()
        if (v_84.swingToken ~= v_446) then
            return
        end
        local v_447 = v_15.Character
        if (v_447 and (v_447:GetAttribute("Attacking") == v_435)) then
            pcall(function()
                v_447:SetAttribute("Attacking", nil)
            end)
        end
    end)
    task.delay(v_443, function()
        if (v_84.swingGen ~= v_445) then
            return
        end
        if (not v_15.Character) then
            return
        end
        local v_448 = {}
        local v_449 = workspace:FindFirstChild("Animals")
        local v_450 = {}
        for v_451, v_452 in ipairs(v_426) do
            if ((type(v_452) == "userdata") and v_452.Parent) then
                local v_453 = v_452:FindFirstChildOfClass("Humanoid")
                if v_453 then
                    if (v_453.Health > 0) then
                        table.insert(v_448, v_452)
                    end
                else
                    table.insert(v_448, v_452)
                end
            end
        end
        if ((#v_448) == 0) then
            return
        end
        if v_449 then
            for v_454, v_455 in ipairs(v_448) do
                if ((v_455.Parent == v_449) and ((#v_450) < 4)) then
                    table.insert(v_450, v_455)
                end
            end
        end
        local v_456 = ((v_73 ~= nil) and pcall(function()
            v_73:FireServer(v_435, v_450)
        end))
        if v_456 then
            v_291.swings += 1
            v_291.slots += (#v_448)
        end
    end)
    v_393.busyUntil = (os.clock() + v_444)
    return true
end
local v_457 = {}
v_457.find = function(v_458)
    local v_459 = v_15.Character
    if (not v_459) then
        return nil
    end
    local v_460 = string.lower(tostring((v_458 or "")))
    if (v_460 == "") then
        return v_377()
    end
    local v_461 = v_459:FindFirstChildWhichIsA("Tool")
    if ((v_461 and v_461:FindFirstChild("Handle")) and string.find(string.lower(v_461.Name), v_460, 1, true)) then
        return v_461
    end
    local v_462 = v_15:FindFirstChild("Backpack")
    if v_462 then
        for v_463, v_464 in ipairs(v_462:GetChildren()) do
            if ((v_464:IsA("Tool") and v_464:FindFirstChild("Handle")) and string.find(string.lower(v_464.Name), v_460, 1, true)) then
                return v_464
            end
        end
    end
    return nil
end
v_457.equip = function(v_465, v_466)
    local v_467 = v_15.Character
    local v_468 = (v_467 and v_467:FindFirstChildWhichIsA("Tool"))
    if ((not v_466) and (not v_96.autoEquipWeapon)) then
        return v_468
    end
    local v_469
    if (v_465 == "animal") then
        v_469 = v_96.weaponAnimal
    elseif (v_465 == "wood") then
        v_469 = "machete"
    else
        v_469 = v_96.weaponBoss
    end
    local v_470 = v_457.find(v_469)
    if (not v_470) then
        v_470 = (v_457.find("machete") or v_377())
    end
    if ((v_470 and v_467) and (v_470.Parent ~= v_467)) then
        local v_471 = v_467:FindFirstChildOfClass("Humanoid")
        if v_471 then
            pcall(function()
                v_471:EquipTool(v_470)
            end)
            v_84.lastEquipAt = os.clock()
            task.wait(0.12)
        end
    end
    return v_470
end
v_457.isGun = function(v_472)
    return ((v_472 ~= nil) and (v_472:FindFirstChild("GunClient") ~= nil))
end
v_457.gunFireAt = function(v_473, v_474, v_475)
    local v_476 = v_15.Character
    local v_477 = (v_476 and v_476:FindFirstChild("Head"))
    if (((not v_473) or (not v_477)) or (not v_474)) then
        return false
    end
    if (not v_75) then
        return false
    end
    local v_478 = (((v_475 and v_129(v_475, v_474))) or v_474.Position)
    local v_479 = (v_478 - v_477.Position)
    if (v_479.Magnitude < 0.5) then
        return false
    end
    if v_84.recordCombatInput then
        v_84.recordCombatInput("gun")
    end
    pcall(function()
        v_75:FireServer(v_473, v_479.Unit, math.random(1, v_80))
    end)
    v_291.shots += 1
    return true
end
v_457.meleeOrGun = function(v_480, v_481, v_482)
    local v_483 = v_457.equip(v_480)
    if (not v_483) then
        return false
    end
    if v_457.isGun(v_483) then
        return v_457.gunFireAt(v_483, v_482, ((v_482 and v_482.Parent) or nil))
    end
    return v_425(v_481)
end
task.spawn(function()
    while v_84.running do
        if (not ((v_96.auraOn and v_15.Character))) then
            task.wait(0.2)
            continue
        end
        local v_484 = os.clock()
        if (v_484 < v_393.nextAt) then
            task.wait(math.min(0.05, math.max(0.02, (v_393.nextAt - v_484))))
            continue
        end
        local v_485 = v_15.Character:FindFirstChild("HumanoidRootPart")
        if v_485 then
            if (not v_15.Character:FindFirstChildWhichIsA("Tool")) then
                v_377()
            end
            local v_486 = {}
            for v_487, v_488 in ipairs(v_205(v_96.auraRange, 8)) do
                table.insert(v_486, v_488.model)
                if ((#v_486) >= math.clamp(v_96.auraMax, 1, 4)) then
                    break
                end
            end
            local v_489 = ((v_96.auraFast == true) or (v_96.noCooldown == true))
            local v_490, v_491 = pcall(v_425, v_486, v_489)
            if (v_490 and v_491) then
                if (v_489 and (not v_96.bypassKillAura)) then
                    v_393.nextAt = (os.clock() + math.min(math.max(0.06, (v_96.auraInterval or 0.16)), 0.11))
                else
                    v_393.nextAt = v_393.busyUntil
                end
            end
        end
        task.wait(((((v_96.auraFast or v_96.noCooldown)) and 0.015) or 0.03))
    end
end)
local v_492 = nil
local v_493 = {}
local v_494
v_494 = function(v_495, v_496)
    if ((v_495 == "boss") and v_96.farmBoss) then
        return true
    end
    if (type(v_496) == "string") then
        local v_497 = string.lower(v_496)
        if (v_96.farmPop and (((v_497 == "pop") or (string.sub(v_497, 1, 4) == "pop_")))) then
            return true
        end
        if (v_96.farmPreta and string.find(v_497, "preta", 1, true)) then
            return true
        end
        if (v_96.farmKong and ((string.find(v_497, "kong", 1, true) or string.find(v_497, "khanom", 1, true)))) then
            return true
        end
        if (v_96.farmGiftBoss and string.find(v_497, "gift", 1, true)) then
            return true
        end
        if (v_96.farmSaming and (((string.find(v_497, "saming", 1, true) or string.find(v_497, "suea", 1, true)) or string.find(v_497, "tiger", 1, true)))) then
            return true
        end
        if (v_96.farmBoss and ((((string.find(v_497, "saming", 1, true) or string.find(v_497, "suea", 1, true)) or string.find(v_497, "kong", 1, true)) or string.find(v_497, "khanom", 1, true)))) then
            return true
        end
    end
    if (v_495 == "ghost") then
        return v_96.farmGhosts
    end
    if (v_495 == "beast") then
        return v_96.farmSaming
    end
    if (v_495 == "bandit") then
        return v_96.farmBandits
    end
    return v_96.farmAnimals
end
local v_498
v_498 = function()
    return ((((((((v_96.farmAnimals or v_96.farmGhosts) or v_96.farmBoss) or v_96.farmPop) or v_96.farmPreta) or v_96.farmSaming) or v_96.farmKong) or v_96.farmGiftBoss) or v_96.farmBandits)
end
local v_499 = { boss = 1, ghost = 2, beast = 3, animal = 4, bandit = 4 }
local v_500
v_500 = function()
    local v_501 = {}
    local v_502 = os.clock()
    local v_503 = (tonumber(v_96.farmRange) or 400)
    for v_504, v_505 in ipairs(v_165()) do
        local v_506 = v_493[v_505.model]
        if (v_506 and ((v_502 - v_506) < 25)) then
            v_506 = true
        elseif v_506 then
            v_493[v_505.model] = nil
            v_506 = false
        end
        local v_507 = (v_505.model:GetAttribute("Dissolving") == true)
        local v_508 = (((((v_505.kind == "boss") or (v_505.kind == "beast"))) and math.max(v_503, 4500)) or v_503)
        if (((v_494(v_505.kind, (v_505.model and v_505.model.Name)) and (v_505.dist <= v_508)) and (not v_506)) and (not v_507)) then
            table.insert(v_501, v_505)
        end
    end
    table.sort(v_501, function(v_509, v_510)
        local v_511, v_512 = (v_499[v_509.kind] or 9), (v_499[v_510.kind] or 9)
        if (v_511 ~= v_512) then
            return (v_511 < v_512)
        end
        return (v_509.dist < v_510.dist)
    end)
    return v_501
end
local v_513
v_513 = function()
    if v_84.farmNoclipOwned then
        v_96.noclip = false
        v_84.farmNoclipOwned = false
    end
end
v_84.farmSafeGroundY = function(v_514, v_515, v_516)
    local v_517 = RaycastParams.new()
    v_517.FilterType = Enum.RaycastFilterType.Exclude
    local v_518 = v_15.Character
    if v_518 then
        v_517.FilterDescendantsInstances = { v_518 }
    end
    local v_519 = Vector3.new(v_514, v_516, v_515)
    for v_520 = 1, 12, 1 do
        local v_521 = workspace:Raycast(v_519, (Vector3.new(0, (-1), 0) * 4000), v_517)
        if (not v_521) then
            return nil
        end
        if (not v_323(v_521.Instance)) then
            return v_521.Position.Y
        end
        v_519 = (v_521.Position + Vector3.new(0, (-1), 0))
    end
    return nil
end
v_84.farmSafeEscapePoint = function(v_522, v_523, v_524, v_525)
    local v_526 = (v_522.Position.X - v_523.X)
    local v_527 = (v_522.Position.Z - v_523.Z)
    local v_528 = math.sqrt(((v_526 * v_526) + (v_527 * v_527)))
    if (v_528 < 0.8) then
        local v_529 = ((math.random() * math.pi) * 2)
        v_526, v_527, v_528 = math.cos(v_529), math.sin(v_529), 1
    end
    local v_530 = math.atan2(v_527, v_526)
    local v_531 = (math.max(v_522.Position.Y, 0) + 500)
    local v_532
    for v_533, v_534 in ipairs({ 0, 0.45, (-0.45), 0.9, (-0.9), 1.5, (-1.5), math.pi }) do
        local v_535 = (v_530 + v_534)
        local v_536 = (v_523.X + (math.cos(v_535) * v_524))
        local v_537 = (v_523.Z + (math.sin(v_535) * v_524))
        local v_538 = v_84.farmSafeGroundY(v_536, v_537, v_531)
        local v_539
        if v_538 then
            v_539 = Vector3.new(v_536, ((v_525 and ((v_538 - 6))) or ((v_538 + 3))), v_537)
        else
            v_539 = Vector3.new(v_536, (v_522.Position.Y + (((v_525 and 0) or 2))), v_537)
        end
        if (not v_532) then
            v_532 = v_539
        end
        local v_540 = (v_539.X - v_523.X)
        local v_541 = (v_539.Z - v_523.Z)
        if ((math.sqrt(((v_540 * v_540) + (v_541 * v_541))) >= (v_524 * 0.86)) and (((not v_538) or (math.abs((v_538 - v_522.Position.Y)) <= 220)))) then
            return v_539
        end
    end
    return (v_532 or Vector3.new((v_522.Position.X + (math.cos(v_530) * v_524)), (v_522.Position.Y + 2), (v_522.Position.Z + (math.sin(v_530) * v_524))))
end
local v_542 = {}
do
    local v_543 = (v_70 and v_70:FindFirstChild("Ghosts"))
    local v_544 = (v_543 and v_543:FindFirstChild("GhostConfig"))
    if v_544 then
        local v_545, v_546 = pcall(require, v_544)
        if ((v_545 and (type(v_546) == "table")) and (type(v_546.Ghosts) == "table")) then
            v_542 = v_546.Ghosts
        end
    end
end
local v_547 = { M1 = { Range = 7, HitReach = 7 }, M2 = { Range = 12, HitReach = 12 }, Skill = { Type = "Smash", Range = 36, Radius = 32 } }
local v_548
v_548 = function(v_549)
    if (v_549 and (v_549:GetAttribute("KongPhase") ~= nil)) then
        return v_547
    end
    local v_550 = (v_549 and v_549.Name)
    if (type(v_550) ~= "string") then
        return nil
    end
    local v_551 = string.lower(v_550)
    if (string.find(v_551, "kong", 1, true) or string.find(v_551, "khanom", 1, true)) then
        return v_547
    end
    local v_552 = v_542[v_550]
    if v_552 then
        return v_552
    end
    return v_542[string.gsub(v_550, "_%d+$", "")]
end
local v_553 = { Idle = true, Run = true, Walk = true, Walk2 = true, Idle2 = true, Turn = true, Equip = true, Fall = true, Jump = true, Land = true }
local v_554 = { M1 = "melee", M2 = "melee", Ready = "ready", Skill = "skill" }
local v_555 = setmetatable({}, { __mode = "k" })
local v_556
v_556 = function(v_557)
    if ((not v_557) or (type(v_557.Animations) ~= "table")) then
        return nil
    end
    local v_558 = v_555[v_557]
    if v_558 then
        return v_558
    end
    v_558 = {}
    for v_559, v_560 in pairs(v_557.Animations) do
        if ((((type(v_560) == "string") and (v_560 ~= "")) and (not v_553[v_559])) and (not string.find(v_559, "Hit", 1, true))) then
            v_558[((#v_558) + 1)] = { key = v_559, id = v_560, mode = (v_554[v_559] or "skill") }
        end
    end
    v_555[v_557] = v_558
    return v_558
end
local v_561
v_561 = function(v_562, v_563)
    if ((type(v_563) ~= "string") or (v_563 == "")) then
        return false
    end
    local v_564 = v_562.Animation
    local v_565 = (v_564 and v_564.AnimationId)
    if (type(v_565) ~= "string") then
        return false
    end
    if ((v_565 == v_563) or (v_565 == (("rbxassetid://" .. v_563)))) then
        return true
    end
    return (string.find(v_565, v_563, 1, true) ~= nil)
end
local v_566
v_566 = function(v_567, v_568, v_569)
    for v_570, v_571 in ipairs({ v_567, v_568 }) do
        if v_571 then
            local v_572, v_573 = pcall(v_571.GetAttributes, v_571)
            if (v_572 and (type(v_573) == "table")) then
                for v_574, v_575 in pairs(v_573) do
                    if ((v_575 == true) and (type(v_574) == "string")) then
                        local v_576 = string.lower(v_574)
                        if string.find(v_576, "charg", 1, true) then
                            return "skill", v_574
                        elseif ((((string.find(v_576, "cast", 1, true) or string.find(v_576, "skill", 1, true)) or string.find(v_576, "attack", 1, true)) or string.find(v_576, "frenzy", 1, true)) or string.find(v_576, "grab", 1, true)) then
                            return "melee", v_574
                        end
                    end
                end
            end
        end
    end
    local v_577 = (v_568 and v_568:FindFirstChildOfClass("Animator"))
    if v_577 then
        local v_578 = v_556(v_569)
        if v_578 then
            for v_579, v_580 in ipairs(v_577:GetPlayingAnimationTracks()) do
                for v_581, v_582 in ipairs(v_578) do
                    if v_561(v_580, v_582.id) then
                        return v_582.mode, v_582.key
                    end
                end
            end
        end
    end
    for v_583, v_584 in ipairs({ "Screem", "RoarAttachment", "ReadyDust" }) do
        local v_585 = v_567:FindFirstChild(v_584, true)
        if v_585 then
            local v_586 = false
            if ((v_585:IsA("ParticleEmitter") or v_585:IsA("Beam")) or v_585:IsA("Trail")) then
                v_586 = v_585.Enabled
            else
                for v_587, v_588 in ipairs(v_585:GetDescendants()) do
                    if ((((v_588:IsA("ParticleEmitter") or v_588:IsA("Beam")) or v_588:IsA("Trail"))) and v_588.Enabled) then
                        v_586 = true
                        break
                    end
                end
            end
            if v_586 then
                return (((v_584 == "ReadyDust") and "ready") or "skill"), v_584
            end
        end
    end
    return nil
end
local v_589
v_589 = function(v_590, v_591)
    if v_590 then
        local v_592 = 0
        if (type(v_590.M1) == "table") then
            v_592 = math.max(v_592, (v_590.M1.Range or 0), (v_590.M1.HitReach or 0))
        end
        if (type(v_590.M2) == "table") then
            v_592 = math.max(v_592, (v_590.M2.Range or 0), (v_590.M2.HitReach or 0))
        end
        if (v_592 > 0) then
            return (v_592 + 1.5)
        end
    end
    if (v_591 == "ghost") then
        return 8
    end
    return 12
end
local v_593
v_593 = function(v_594)
    if ((not v_594) or (type(v_594.Skill) ~= "table")) then
        return 0
    end
    local v_595 = v_594.Skill
    if (v_595.Type == "Charge") then
        return math.min(math.max(65, (((v_595.Range or 0)) + 8)), 140)
    end
    local v_596 = math.max((v_595.Radius or 0), (v_595.Range or 0))
    if (v_596 > 0) then
        return math.min((v_596 + 8), 140)
    end
    return 0
end
v_84.farmDangerNear = function(v_597, v_598, v_599)
    local v_600 = v_84.dangerCache
    if (not v_600) then
        v_600 = { at = 0, key = "", res = nil }
        v_84.dangerCache = v_600
    end
    local v_601 = os.clock()
    local v_602 = math.min((v_598 or 95), 140)
    local v_603 = string.format("%d_%d_%d_%s", math.floor((v_597.X * 0.5)), math.floor((v_597.Z * 0.5)), v_602, ((v_599 and "1") or "0"))
    if ((v_600.key == v_603) and (((v_601 - v_600.at)) < 0.08)) then
        return v_600.res
    end
    local v_604
    for v_605, v_606 in ipairs(v_121()) do
        if (((v_606.kind == "ghost") or (v_606.kind == "boss")) or (v_606.kind == "beast")) then
            for v_607, v_608 in ipairs(v_606.folder:GetChildren()) do
                local v_609 = v_84.targetPartOf(v_608)
                local v_610 = v_608:FindFirstChildOfClass("Humanoid")
                if (((v_609 and v_610) and (v_610.Health > 0)) and (v_608:GetAttribute("Dissolving") ~= true)) then
                    local v_611 = (v_129(v_608, v_609) or v_609.Position)
                    local v_612 = ((v_611 - v_597)).Magnitude
                    if (v_612 <= v_602) then
                        local v_613 = v_548(v_608)
                        local v_614 = v_589(v_613, v_606.kind)
                        local v_615 = v_593(v_613)
                        local v_616 = v_566(v_608, v_610, v_613)
                        local v_617
                        if ((v_616 == "skill") or (v_616 == "ready")) then
                            local v_618 = ((v_613 and v_613.Skill) and (v_613.Skill.Type == "Charge"))
                            if (v_612 <= math.max(v_615, 45)) then
                                v_617 = ((v_618 and "charge") or "cast")
                            end
                        elseif (v_616 == "melee") then
                            if (v_612 <= (v_614 + 1.5)) then
                                v_617 = "melee"
                            end
                        elseif ((not v_599) and (v_612 <= v_614)) then
                            v_617 = "melee"
                        end
                        if (((((not v_617) and v_613) and v_613.Skill) and (v_613.Skill.Type == "Charge")) and (v_612 <= v_615)) then
                            local v_619 = v_609.AssemblyLinearVelocity
                            local v_620 = (v_597 - v_611)
                            if (((v_619.Magnitude > 26) and (v_620.Magnitude > 0.5)) and (v_620.Unit:Dot(v_619.Unit) > 0.45)) then
                                v_617 = "charge"
                            end
                        end
                        if (v_617 and (((not v_604) or (v_612 < v_604.dist)))) then
                            v_604 = { model = v_608, part = v_609, hum = v_610, dist = v_612, why = v_617, def = v_613, mode = v_616 }
                        end
                    end
                end
            end
        end
    end
    v_600.at = v_601
    v_600.key = v_603
    v_600.res = v_604
    return v_604
end
local v_621
v_621 = function()
    return (((v_84.emergencyStopped == true) or (v_84.safeBlocked == true)) or (v_84.adminFlag ~= nil))
end
local v_622
v_622 = function()
    return ((v_84.emergencyStopped == true) or (v_84.adminFlag ~= nil))
end
local v_623
v_623 = function()
    local v_624 = (v_84.lastFarmPos ~= nil)
    if (v_492 and (coroutine.status(v_492) ~= "dead")) then
        pcall(task.cancel, v_492)
    end
    v_492 = nil
    v_84.farmAttackWindow = false
    v_84.farmAttackUntil = 0
    v_84.godGraceUntil = (os.clock() + 2.5)
    local v_625 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
    if (v_624 and v_625) then
        v_423()
        v_84.travelNoclip = true
        v_344(v_625, v_84.farmSafeEscapePoint(v_625, v_84.lastFarmPos, 170), nil, true)
        v_318()
    else
        v_318()
    end
    v_84.lastFarmPos = nil
    v_84.farmHostileEngaged = false
    v_84.farmHasTarget = false
    v_84.farmHitAt = nil
    v_314()
    v_84.travelNoclip = false
    v_513()
end
local v_626 = RaycastParams.new()
v_626.FilterType = Enum.RaycastFilterType.Exclude
local v_627
v_627 = function()
    v_623()
    local v_628
    v_628 = task.spawn(function()
        local v_629 = 0
        local v_630 = nil
        while ((v_84.running and v_498()) and (not v_621())) do
            local v_631 = v_15.Character
            local v_632 = (v_84.hum or ((v_631 and v_631:FindFirstChildOfClass("Humanoid"))))
            local v_633 = (v_84.hrp or ((v_631 and v_631:FindFirstChild("HumanoidRootPart"))))
            if ((((not v_632) or (not v_633)) or (v_632.Health <= 0)) or v_84.retreating) then
                v_84.farmAttackWindow = false
                v_84.farmHostileEngaged = false
                v_84.farmHasTarget = false
                task.wait(0.25)
            else
                local v_634 = nil
                if v_630 then
                    local v_635, v_636, v_637 = v_630.model, v_630.part, v_630.hum
                    if ((((((((v_635 and v_635.Parent) and v_636) and v_636.Parent) and v_637) and (v_637.Health > 0)) and (v_635:GetAttribute("Dissolving") ~= true)) and (not v_493[v_635])) and v_494(v_630.kind, v_635.Name)) then
                        local v_638 = (v_129(v_635, v_636) or v_636.Position)
                        local v_639 = ((v_638 - v_633.Position)).Magnitude
                        local v_640 = (((((v_630.kind == "boss") or (v_630.kind == "beast"))) and math.max((v_96.farmRange or 400), 4500)) or math.max((v_96.farmRange or 400), 300))
                        if (v_639 <= v_640) then
                            v_630.pos = v_638
                            v_630.dist = v_639
                            v_634 = v_630
                        end
                    end
                end
                if (not v_634) then
                    v_630 = v_500()[1]
                    v_634 = v_630
                end
                if (not v_634) then
                    v_84.farmHostileEngaged = false
                    v_84.farmHasTarget = false
                    v_84.farmAttackWindow = false
                    task.wait(0.2)
                else
                    v_84.farmHasTarget = true
                    v_84.farmHostileEngaged = (((v_634.kind == "ghost") or (v_634.kind == "boss")) or (v_634.kind == "beast"))
                    local v_641 = (((v_634.kind == "animal") and "animal") or "boss")
                    local v_642 = v_631:FindFirstChildOfClass("Tool")
                    local v_643 = v_642
                    if v_96.autoEquipWeapon then
                        local v_644 = (((v_641 == "animal") and v_96.weaponAnimal) or v_96.weaponBoss)
                        if ((not v_642) or ((((type(v_644) == "string") and (v_644 ~= "")) and (not string.find(string.lower(v_642.Name), string.lower(v_644), 1, true))))) then
                            v_643 = v_457.equip(v_641)
                        end
                    elseif (v_643 and (not v_457.isGun(v_643))) then
                        local v_645 = string.lower(v_643.Name)
                        if ((((((v_645 == "shovel") or (v_645 == "pickaxe")) or (v_645 == "treasure map")) or string.find(v_645, "meat", 1, true)) or (v_645 == "wood")) or (v_645 == "bandage")) then
                            v_643 = nil
                        else
                            v_84.lastCombatTool = v_643
                        end
                    elseif v_643 then
                        v_84.lastCombatTool = v_643
                    end
                    if ((not v_643) and (not v_96.autoEquipWeapon)) then
                        if (not v_84.farmWeaponWarned) then
                            v_84.farmWeaponWarned = true
                            v_99("farm · ถืออาวุธในมือก่อนฟาร์ม (หรือเปิด 'ถืออาวุธอัตโนมัติ')")
                        end
                        v_84.farmAttackWindow = false
                        task.wait(0.35)
                        continue
                    end
                    v_84.farmWeaponWarned = false
                    v_84.travelNoclip = true
                    v_319()
                    v_312("Sit")
                    local v_646 = ((v_643 ~= nil) and v_457.isGun(v_643))
                    local v_647 = (((v_96.farmUnder == true) and (v_634.kind ~= "bandit")) and (not v_646))
                    local v_648 = (((v_96.farmFast == true) or (v_96.auraFast == true)) or (v_96.noCooldown == true))
                    local v_649 = math.clamp((v_96.farmDepth or 8), 3.5, 18)
                    local v_650 = os.clock()
                    local v_651 = nil
                    if (not v_647) then
                        v_651 = v_84.farmDangerNear(v_633.Position, ((v_646 and 50) or 95), ((v_647 or v_648) or v_646))
                    elseif (v_96.bossDodge and (v_634.kind == "boss")) then
                        local v_652 = v_84.farmDangerNear(v_633.Position, 65, true)
                        if (v_652 and (((v_652.why == "charge") or (v_652.why == "cast")))) then
                            v_651 = v_652
                        end
                    end
                    local v_653 = (((((not v_648)) and ((not v_646))) and ((not v_647))) and (((v_650 - ((v_84.lastHostileCueAt or 0))) < 0.55)))
                    local v_654 = ((((not v_648)) and ((not v_647))) and (((((v_84.farmHitAt or 0)) > 0) and ((v_650 - v_84.farmHitAt) < 0.9))))
                    if ((v_651 or v_653) or v_654) then
                        v_84.farmAttackWindow = false
                        local v_655 = ((((v_651 and v_651.part) and v_651.part.Position) or v_129(v_634.model, v_634.part)) or v_634.part.Position)
                        local v_656 = Vector3.new((v_633.Position.X - v_655.X), 0, (v_633.Position.Z - v_655.Z))
                        if (v_656.Magnitude < 90) then
                            local v_657 = math.max(105, (v_96.farmEscapeDist or 130))
                            if (v_651 and (v_651.why == "charge")) then
                                v_657 = math.max(v_657, 150)
                            end
                            v_344(v_633, v_84.farmSafeEscapePoint(v_633, v_655, v_657, v_647), nil, true)
                        end
                        task.wait(((v_648 and 0.1) or (((v_647 and 0.25) or 0.14))))
                    else
                        local v_658 = (v_129(v_634.model, v_634.part) or v_634.part.Position)
                        if (((not v_634.model.Parent) or (not v_634.part.Parent)) or (v_634.hum.Health <= 0)) then
                            v_630 = nil
                            task.wait(0.05)
                        else
                            local v_659 = (v_633.Position.X - v_658.X)
                            local v_660 = (v_633.Position.Z - v_658.Z)
                            local v_661 = math.sqrt(((v_659 * v_659) + (v_660 * v_660)))
                            if (v_661 < 0.1) then
                                v_659, v_660, v_661 = 1, 0, 1
                            end
                            local v_662, v_663 = (v_659 / v_661), (v_660 / v_661)
                            local v_664, v_665
                            if v_646 then
                                local v_666 = 42
                                local v_667 = (v_658.X + (v_662 * v_666))
                                local v_668 = (v_658.Z + (v_663 * v_666))
                                local v_669 = v_84.farmSafeGroundY(v_667, v_668, (v_658.Y + 60))
                                v_664 = Vector3.new(v_667, math.max((v_658.Y + 2), (((v_669 or v_658.Y)) + 3.5)), v_668)
                                v_665 = v_664
                            elseif v_647 then
                                local v_670 = math.clamp(v_649, 3.5, 5.6)
                                local v_671 = v_634.model:GetAttribute("CF")
                                local v_672 = ((((((typeof(v_671) == "CFrame") and (math.abs((v_671.Position.X - v_658.X)) < 12)) and (math.abs((v_671.Position.Z - v_658.Z)) < 12))) and math.min(v_658.Y, v_671.Position.Y)) or v_658.Y)
                                local v_673 = (v_672 - v_670)
                                local v_674 = math.clamp((v_96.farmUnderStand or 1.0), 0.2, 1.8)
                                v_665 = Vector3.new((v_658.X + (v_662 * v_674)), v_673, (v_658.Z + (v_663 * v_674)))
                                v_664 = v_665
                            else
                                local v_675 = (((v_634.kind == "bandit") and math.clamp((v_96.farmStandoff or 8), 3.0, 8.2)) or math.clamp((v_96.farmStandoff or 8), 3.5, 8.2))
                                local v_676 = v_84.farmSafeGroundY((v_658.X + (v_662 * v_675)), (v_658.Z + (v_663 * v_675)), (v_658.Y + 40))
                                local v_677 = (((v_634.kind == "bandit") and math.max(v_658.Y, ((v_676 and ((v_676 + 1.5))) or v_658.Y))) or ((v_658.Y - 0.5)))
                                v_664 = Vector3.new((v_658.X + (v_662 * v_675)), v_677, (v_658.Z + (v_663 * v_675)))
                                v_665 = v_664
                            end
                            v_84.farmAttackWindow = true
                            v_84.farmAttackUntil = (os.clock() + 0.9)
                            v_84.lastFarmPos = v_658
                            if (((v_633.Position - v_665)).Magnitude > 1.5) then
                                v_344(v_633, v_665, v_658, true)
                            else
                                if (v_632 and (not v_632.Sit)) then
                                    v_632.Sit = true
                                end
                                v_633.CFrame = v_84.travelTarget(v_665, v_658)
                                v_633.AssemblyLinearVelocity = Vector3.zero
                                v_633.AssemblyAngularVelocity = Vector3.zero
                            end
                            local v_678 = nil
                            if v_646 then
                                local v_679 = v_84.farmDangerNear(v_664, 48, true)
                                if (v_679 and (((v_679.why == "charge") or (v_679.why == "cast")))) then
                                    v_678 = v_679
                                end
                            elseif (not v_647) then
                                local v_680 = v_84.farmDangerNear(v_664, 70, true)
                                if (v_680 and ((((v_680.why == "charge") or (v_680.why == "cast")) or (((not v_96.farmGod) and (v_680.why == "melee")))))) then
                                    v_678 = v_680
                                end
                            elseif (v_96.bossDodge and (v_634.kind == "boss")) then
                                local v_681 = v_84.farmDangerNear(v_665, 55, true)
                                if (v_681 and (((v_681.why == "charge") or (v_681.why == "cast")))) then
                                    v_678 = v_681
                                end
                            end
                            local v_682 = v_634.hum.Health
                            local v_683, v_684, v_685, v_686 = v_394((v_393.combo + 1))
                            local v_687 = (v_678 ~= nil)
                            if (not v_687) then
                                if v_646 then
                                    local v_688 = v_643:GetAttribute("Mag")
                                    local v_689 = (v_72 and v_72:FindFirstChild("GunReload"))
                                    if (((type(v_688) == "number") and (v_688 <= 0)) and v_689) then
                                        pcall(function()
                                            v_689:FireServer(v_643, 1)
                                        end)
                                        task.wait(0.85)
                                    else
                                        local v_690 = ((v_634.model:FindFirstChild("Head") or v_634.model:FindFirstChild("KrasueHead")) or v_634.part)
                                        v_457.gunFireAt(v_643, v_690, v_634.model)
                                        v_291.farms += 1
                                        local v_691 = (((v_88.gunIntervalFor and v_88.gunIntervalFor(v_643))) or math.max(((v_96.bypassKillAura and 0.22) or 0.08), (v_96.gunRate or 0.12)))
                                        task.wait(v_691)
                                    end
                                elseif v_647 then
                                    v_393.combo += 1
                                    local v_692, v_693, v_694, v_695, v_696
                                    v_683, v_684, v_692, v_693, v_694, v_695, v_696 = v_394(v_393.combo)
                                    v_685, v_686 = v_411(v_692, v_693, v_683, v_694, v_695, v_696, v_648)
                                    local v_697 = os.clock()
                                    if v_631 then
                                        pcall(function()
                                            v_631:SetAttribute("Attacking", v_683)
                                        end)
                                    end
                                    if v_84.recordCombatInput then
                                        v_84.recordCombatInput("melee")
                                    end
                                    if v_74 then
                                        pcall(function()
                                            v_74:FireServer(v_683)
                                        end)
                                    end
                                    local v_698 = math.clamp(v_649, 3.5, 5.6)
                                    local v_699 = math.clamp((v_96.farmUnderStand or 1.0), 0.2, 1.8)
                                    local v_700 = (v_697 + (((v_96.bypassKillAura and v_685) or (((v_648 and 0.05) or math.max(0.05, v_685))))))
                                    while (((((os.clock() < v_700) and v_84.running) and v_498()) and v_634.model.Parent) and (v_634.hum.Health > 0)) do
                                        local v_701 = (v_129(v_634.model, v_634.part) or v_634.part.Position)
                                        local v_702 = v_634.model:GetAttribute("CF")
                                        local v_703 = ((((((typeof(v_702) == "CFrame") and (math.abs((v_702.Position.X - v_701.X)) < 12)) and (math.abs((v_702.Position.Z - v_701.Z)) < 12))) and math.min(v_701.Y, v_702.Position.Y)) or v_701.Y)
                                        local v_704 = Vector3.new((v_701.X + (v_662 * v_699)), (v_703 - v_698), (v_701.Z + (v_663 * v_699)))
                                        if (v_632 and (not v_632.Sit)) then
                                            v_632.Sit = true
                                        end
                                        if v_633.Parent then
                                            v_633.CFrame = v_84.travelTarget(v_704, v_701)
                                            v_633.AssemblyLinearVelocity = Vector3.zero
                                            v_633.AssemblyAngularVelocity = Vector3.zero
                                        end
                                        v_10.Heartbeat:Wait()
                                    end
                                    if (((v_84.running and v_498()) and v_634.model.Parent) and (v_634.hum.Health > 0)) then
                                        local v_705 = (v_129(v_634.model, v_634.part) or v_634.part.Position)
                                        local v_706 = v_634.model:GetAttribute("CF")
                                        local v_707 = ((((((typeof(v_706) == "CFrame") and (math.abs((v_706.Position.X - v_705.X)) < 12)) and (math.abs((v_706.Position.Z - v_705.Z)) < 12))) and math.min(v_705.Y, v_706.Position.Y)) or v_705.Y)
                                        local v_708 = Vector3.new((v_705.X + (v_662 * v_699)), (v_707 - v_698), (v_705.Z + (v_663 * v_699)))
                                        if (v_632 and (not v_632.Sit)) then
                                            v_632.Sit = true
                                        end
                                        if v_633.Parent then
                                            v_633.CFrame = v_84.travelTarget(v_708, v_705)
                                            v_633.AssemblyLinearVelocity = Vector3.zero
                                            v_633.AssemblyAngularVelocity = Vector3.zero
                                        end
                                        if v_73 then
                                            if (v_634.kind == "animal") then
                                                pcall(function()
                                                    v_73:FireServer(v_683, { v_634.model })
                                                end)
                                            else
                                                pcall(function()
                                                    v_73:FireServer(v_683, {})
                                                end)
                                            end
                                            v_291.swings += 1
                                            v_291.farms += 1
                                            v_291.slots += 1
                                        end
                                    end
                                    if v_631 then
                                        pcall(function()
                                            v_631:SetAttribute("Attacking", nil)
                                        end)
                                    end
                                    local v_709 = ((v_96.bypassKillAura and v_686) or (((v_648 and 0.06) or 0.14)))
                                    while ((((os.clock() - v_697) < v_709) and v_84.running) and v_498()) do
                                        if ((v_634.model.Parent and (v_634.hum.Health > 0)) and v_633.Parent) then
                                            local v_710 = (v_129(v_634.model, v_634.part) or v_634.part.Position)
                                            local v_711 = Vector3.new((v_710.X + (v_662 * v_699)), (v_710.Y - v_698), (v_710.Z + (v_663 * v_699)))
                                            v_633.CFrame = v_84.travelTarget(v_711, v_710)
                                            v_633.AssemblyLinearVelocity = Vector3.zero
                                            v_633.AssemblyAngularVelocity = Vector3.zero
                                        end
                                        v_10.Heartbeat:Wait()
                                    end
                                else
                                    local v_712 = {}
                                    if (v_634.model.Parent and (v_634.hum.Health > 0)) then
                                        table.insert(v_712, v_634.model)
                                    end
                                    for v_713, v_714 in ipairs(v_205(9, 12)) do
                                        if ((v_714.model ~= v_634.model) and v_494(v_714.kind, (v_714.model and v_714.model.Name))) then
                                            table.insert(v_712, v_714.model)
                                            if ((#v_712) >= math.max(1, math.min((v_96.farmMax or 4), 4))) then
                                                break
                                            end
                                        end
                                    end
                                    if (not v_648) then
                                        v_10.Heartbeat:Wait()
                                    end
                                    if (((#v_712) > 0) and v_425(v_712, v_648)) then
                                        if ((((v_634.kind == "bandit") and v_643) and (v_643.Parent == v_631)) and (not v_457.isGun(v_643))) then
                                            pcall(function()
                                                v_643:Activate()
                                            end)
                                        end
                                        v_291.farms += 1
                                        local v_715 = os.clock()
                                        local v_716 = (v_715 + (((v_648 and 0.075) or ((v_685 + 0.08)))))
                                        while (os.clock() < v_716) do
                                            v_84.farmAttackUntil = (os.clock() + 0.6)
                                            if ((v_634.model.Parent and v_634.part.Parent) and v_633.Parent) then
                                                local v_717 = (v_129(v_634.model, v_634.part) or v_634.part.Position)
                                                local v_718 = ((((v_634.kind == "bandit")) and math.clamp((v_96.farmStandoff or 8), 3.0, 8.2)) or math.clamp((v_96.farmStandoff or 8), 3.5, 8.2))
                                                local v_719 = (v_633.Position.X - v_717.X)
                                                local v_720 = (v_633.Position.Z - v_717.Z)
                                                local v_721 = math.sqrt(((v_719 * v_719) + (v_720 * v_720)))
                                                local v_722, v_723 = (((v_721 > 0.1) and ((v_719 / v_721))) or v_662), (((v_721 > 0.1) and ((v_720 / v_721))) or v_663)
                                                local v_724 = ((((v_634.kind == "bandit")) and v_664.Y) or ((v_717.Y - 0.5)))
                                                local v_725 = Vector3.new((v_717.X + (v_722 * v_718)), v_724, (v_717.Z + (v_723 * v_718)))
                                                v_633.CFrame = v_84.travelTarget(v_725, v_717)
                                                v_633.AssemblyLinearVelocity = Vector3.zero
                                                v_633.AssemblyAngularVelocity = Vector3.zero
                                            end
                                            if (((not v_648)) and (((((v_84.lastHostileCueAt or 0)) >= (v_715 - 0.04)) or (((v_84.farmHitAt or 0)) >= (v_715 - 0.02))))) then
                                                v_423()
                                                v_687 = true
                                                break
                                            elseif v_96.bossDodge then
                                                local v_726 = v_84.farmDangerNear(v_633.Position, 65, true)
                                                if (v_726 and (((v_726.why == "charge") or (v_726.why == "cast")))) then
                                                    v_423()
                                                    v_687 = true
                                                    break
                                                end
                                            end
                                            v_10.Heartbeat:Wait()
                                        end
                                    else
                                        v_687 = true
                                    end
                                end
                            end
                            if (v_687 or ((((((not v_647)) and ((not v_646))) and ((not v_648))) and ((not v_96.farmGod))))) then
                                v_84.farmAttackWindow = false
                                v_84.farmAttackUntil = 0
                                local v_727 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
                                if v_727 then
                                    local v_728 = math.clamp((v_96.farmEscapeDist or 130), 50, 400)
                                    if (v_634.kind == "boss") then
                                        v_728 = math.max(v_728, 160)
                                    end
                                    v_344(v_727, v_84.farmSafeEscapePoint(v_727, v_658, v_728, v_647), nil, true)
                                end
                                if (v_84.running and (not v_687)) then
                                    task.wait(0.04)
                                end
                            end
                            local v_729 = ((v_634.model.Parent and v_634.hum.Health) or 0)
                            local v_730 = (((((v_634.kind == "boss") or (v_634.kind == "beast"))) and 12) or 5)
                            if (((v_729 <= 0) or (not v_634.model.Parent)) or (v_634.model:GetAttribute("Dissolving") == true)) then
                                v_630 = nil
                                v_629 = 0
                            elseif (v_729 < v_682) then
                                v_629 = 0
                            elseif (not v_687) then
                                v_629 += 1
                                if (v_629 >= v_730) then
                                    v_493[v_634.model] = os.clock()
                                    v_630 = nil
                                    v_629 = 0
                                end
                            end
                            task.wait(((v_648 and 0.03) or math.max(0.12, (v_96.farmRate or 0.12))))
                        end
                    end
                end
            end
        end
        v_84.farmAttackWindow = false
        v_84.farmAttackUntil = 0
        v_84.farmHostileEngaged = false
        v_84.farmHasTarget = false
        v_84.travelNoclip = false
        v_318()
        v_314()
    end)
    v_492 = v_628
end
local v_731
v_731 = function()
    if (v_84.loadingConfig or (not v_84.running)) then
        return
    end
    if (v_498() and (not v_621())) then
        if (not ((v_492 and (coroutine.status(v_492) ~= "dead")))) then
            v_627()
            local v_732 = {}
            if v_96.farmAnimals then
                v_732[((#v_732) + 1)] = "สัตว์"
            end
            if v_96.farmGhosts then
                v_732[((#v_732) + 1)] = "ผี"
            end
            if v_96.farmBoss then
                v_732[((#v_732) + 1)] = "บอส"
            end
            if v_96.farmSaming then
                v_732[((#v_732) + 1)] = "Saming"
            end
            v_99(("farm · start " .. table.concat(v_732, "/")))
        end
    else
        if (v_492 and (coroutine.status(v_492) ~= "dead")) then
            v_623()
            v_99("farm · stop")
        end
    end
end
local v_733
v_733 = function(v_734, v_735)
    local v_736 = v_84.hrp
    if ((not v_736) or (not v_736.Parent)) then
        return
    end
    local v_737 = v_736.CFrame.RightVector
    v_737 = (((v_737.Magnitude > 0.01) and v_737.Unit) or Vector3.new(1, 0, 0))
    local v_738 = v_736.CFrame.LookVector
    local v_739 = Vector3.new(v_738.X, 0, v_738.Z)
    v_739 = (((v_739.Magnitude > 0.01) and v_739.Unit) or Vector3.new(0, 0, (-1)))
    local v_740 = (v_736.Position + (v_737 * ((v_735 * ((v_734 or 1))))))
    v_84.sitWarpOnce(v_736, v_740, (v_740 + v_739), 0.08)
    v_84.dodges += 1
end
local v_741
v_741 = function(v_742, v_743)
    local v_744 = v_84.hrp
    if (not v_744) then
        return nil
    end
    local v_745, v_746
    for v_747, v_748 in ipairs(v_121()) do
        if (((v_748.kind == "boss") or (v_748.kind == "beast")) or (((v_748.kind == "ghost") and (not v_743)))) then
            for v_749, v_750 in ipairs(v_748.folder:GetChildren()) do
                local v_751 = v_84.targetPartOf(v_750)
                local v_752 = v_750:FindFirstChildOfClass("Humanoid")
                if (((v_751 and v_752) and (v_752.Health > 0)) and (v_750:GetAttribute("Dissolving") ~= true)) then
                    local v_753 = (v_129(v_750, v_751) or v_751.Position)
                    local v_754 = ((v_753 - v_744.Position)).Magnitude
                    if ((v_754 <= v_742) and (((not v_746) or (v_754 < v_746)))) then
                        v_745, v_746 = v_750, v_754
                    end
                end
            end
        end
    end
    return v_745, v_746
end
local v_755 = 0
local v_756
v_756 = function(v_757)
    if (not ((v_96.bossDodge or v_96.ghostWard))) then
        return
    end
    if ((os.clock() - v_755) < 0.3) then
        return
    end
    local v_758 = (v_84.hrp or ((v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))))
    if (not v_758) then
        return
    end
    v_755 = os.clock()
    v_423()
    local v_759 = v_741(500)
    local v_760 = (v_759 and v_84.targetPartOf(v_759))
    local v_761 = ((v_760 and v_760.Position) or ((v_758.Position + (v_758.CFrame.LookVector * 25))))
    local v_762 = math.clamp((v_96.dodgeDistance or 70), 35, 260)
    v_84.sitWarpOnce(v_758, v_84.farmSafeEscapePoint(v_758, v_761, v_762, (v_96.farmUnder and v_498())), nil, 0.08)
    v_84.dodges = (((v_84.dodges or 0)) + 1)
    v_99("dodge ?", v_757)
end
local v_763 = { { "Samin.Fx", "samin-fx" }, { "Samin.Shot", "samin-shot" }, { "Samin.Say", "samin-say" }, { "Bandit.Shot", "bandit-shot" }, { "Ghosts.PretaVFX.Play", "preta-vfx" }, { "Ghosts.PopSlashFx", "ghost-slash" }, { "Ghosts.PopSlamFx", "ghost-slam" }, { "Ghosts.PopWarpFx", "ghost-warp" }, { "Ghosts.PopDashFx", "ghost-dash" }, { "Ghosts.PopPhaseFx", "ghost-phase" }, { "Kong.KongFx", "kong-fx" }, { "Kong.KongSmashCut", "kong-smash" }, { "Kong.KongWaveFx", "kong-wave" }, { "Kong.KongFling", "kong-fling" }, { "Combat.MuaySmashFx", "muay-smash" }, { "Skills.AkomSkillFx", "akom-fx" }, { "Skills.AkomSkillHit", "akom-hit" }, { "Possession.PossessionEvent", "possession" } }
local v_764
v_764 = function(v_765, v_766)
    local v_767 = v_765
    for v_768 in string.gmatch(v_766, "[^%.]+") do
        if (not v_767) then
            return nil
        end
        v_767 = v_767:FindFirstChild(v_768)
    end
    return v_767
end
local v_769 = 0
for v_770, v_771 in ipairs(v_763) do
    local v_772 = v_764(v_70, v_771[1])
    if (v_772 and v_772:IsA("RemoteEvent")) then
        v_769 += 1
        table.insert(v_84.connections, v_772.OnClientEvent:Connect(function()
            if (not v_84.running) then
                return
            end
            local v_773, v_774 = v_741(170)
            if (not v_773) then
                return
            end
            if (((v_774 or 999)) > 60) then
                return
            end
            if (not ((((((((v_96.farmBoss or v_96.farmGhosts) or v_96.farmSaming) or v_96.farmAnimals) or v_96.autoLoop) or v_96.bossEvade) or v_96.godMode) or v_96.ghostWard))) then
                return
            end
            v_84.lastHostileCueAt = os.clock()
            if (v_96.bossDodge and (not v_84.retreating)) then
                v_756(v_771[2])
            end
        end))
    end
end
local v_775 = OverlapParams.new()
v_775.FilterType = Enum.RaycastFilterType.Exclude
v_775.MaxParts = 24
task.spawn(function()
    while v_84.running do
        local v_776 = (v_96.bossDodge or v_96.ghostWard)
        local v_777 = (((((((v_96.farmBoss or v_96.farmGhosts) or v_96.farmSaming) or v_96.farmAnimals) or v_96.autoLoop) or v_96.bossEvade) or v_96.godMode) or v_96.ghostWard)
        if ((not ((v_776 and v_777))) or v_84.retreating) then
            task.wait(0.25)
            continue
        end
        local v_778 = ((v_96.lowLagMode and 0.10) or 0.06)
        if ((not v_84.farmHasTarget) and (not v_741(130))) then
            v_778 = 0.22
        end
        task.wait(v_778)
        if ((v_776 and v_777) and (not v_84.retreating)) then
            local v_779 = v_84.hrp
            if (v_779 and v_779.Parent) then
                local v_780 = (v_84.farmAttackWindow and (os.clock() < ((v_84.farmAttackUntil or 0))))
                local v_781 = (v_84.farmHasTarget and (v_96.farmUnder == true))
                local v_782 = v_84.farmDangerNear(v_779.Position, ((v_781 and 65) or 95), (v_780 or v_781))
                if (v_782 and ((((not v_781) or (v_782.why == "charge")) or (v_782.why == "cast")))) then
                    v_756(v_782.why)
                elseif ((not v_780) and (not v_781)) then
                    local v_783 = false
                    local v_784, v_785 = v_741((v_96.dodgeRange or 42))
                    if ((v_784 and v_785) and (v_785 <= ((v_96.dodgeRange or 42)))) then
                        v_756("proximity")
                        v_783 = true
                    end
                    if (not v_783) then
                        v_775.FilterDescendantsInstances = ((v_15.Character and { v_15.Character }) or {})
                        local v_786 = workspace:GetPartBoundsInRadius(v_779.Position, 26, v_775)
                        for v_787, v_788 in ipairs(v_786) do
                            if (not v_788.Anchored) then
                                local v_789 = v_788.AssemblyLinearVelocity
                                if (v_789.Magnitude > 30) then
                                    local v_790 = (v_788.Position - v_779.Position)
                                    if ((v_790.Magnitude > 1) and (v_790.Unit:Dot(v_789.Unit) < (-0.4))) then
                                        v_756("projectile")
                                        break
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end)
local v_791
v_791 = function(v_792)
    local v_793 = workspace:FindFirstChild("Map_Forest")
    if (not v_793) then
        return
    end
    local v_794 = os.clock()
    local v_795 = v_84.rockCache
    if (((not v_795) or ((v_794 - ((v_84.rockCacheAt or 0))) >= 15)) or ((#v_795) == 0)) then
        v_795 = {}
        v_84.rockCache = v_795
        v_84.rockCacheAt = v_794
        local v_796 = ((((v_76 and (type(v_76.RockFolders) == "table")) and v_76.RockFolders)) or { MossyBoulders = true, MossyRockClusters = true, RocksDesign = true })
        local v_797 = {}
        local v_798
        v_798 = function(v_799)
            for v_800, v_801 in ipairs(v_799:GetChildren()) do
                if v_801:IsA("Folder") then
                    v_798(v_801)
                elseif (((v_801:IsA("Model") or v_801:IsA("BasePart"))) and (not v_797[v_801])) then
                    v_797[v_801] = true
                    v_795[((#v_795) + 1)] = v_801
                end
            end
        end
        for v_802, v_803 in ipairs(v_793:GetDescendants()) do
            if (v_803:IsA("Folder") and v_796[v_803.Name]) then
                v_798(v_803)
            end
        end
        if ((#v_795) == 0) then
            for v_804, v_805 in ipairs(v_793:GetChildren()) do
                if (v_805:IsA("Folder") and string.find(string.lower(v_805.Name), "caveore", 1, true)) then
                    for v_806, v_807 in ipairs(v_805:GetChildren()) do
                        local v_808 = v_807:FindFirstChild("RocksDesign")
                        if v_808 then
                            v_798(v_808)
                        end
                    end
                end
            end
        end
    end
    for v_809 = 1, (#v_795), 1 do
        local v_810 = v_795[v_809]
        if (v_810 and v_810.Parent) then
            v_792(v_810)
        end
    end
end
local v_811
v_811 = function(v_812, v_813)
    if ((not v_812) or (not v_812.Parent)) then
        return nil
    end
    local v_814
    v_814 = function(v_815)
        if (not ((((v_815 and v_815:IsA("BasePart")) and (v_815.Transparency < 0.95)) and (v_815.CanQuery ~= false)))) then
            return false
        end
        if (v_76 and (type(v_76.IsStone) == "function")) then
            return (v_76.IsStone(v_815) == true)
        end
        return (v_815.Material == Enum.Material.Slate)
    end
    if v_812:IsA("BasePart") then
        if (not v_814(v_812)) then
            return nil
        end
        if v_813 then
            local v_816 = v_812.CFrame:PointToObjectSpace(v_813)
            local v_817 = (v_812.Size * 0.5)
            local v_818 = (v_812.CFrame * Vector3.new(math.clamp(v_816.X, (-v_817.X), v_817.X), math.clamp(v_816.Y, (-v_817.Y), v_817.Y), math.clamp(v_816.Z, (-v_817.Z), v_817.Z)))
            return v_812, v_818
        end
        return v_812, v_812.Position
    end
    if (not v_812:IsA("Model")) then
        return nil
    end
    if v_813 then
        local v_819, v_820, v_821
        for v_822, v_823 in ipairs(v_812:GetDescendants()) do
            if v_814(v_823) then
                local v_824 = v_823.CFrame:PointToObjectSpace(v_813)
                local v_825 = (v_823.Size * 0.5)
                local v_826 = (v_823.CFrame * Vector3.new(math.clamp(v_824.X, (-v_825.X), v_825.X), math.clamp(v_824.Y, (-v_825.Y), v_825.Y), math.clamp(v_824.Z, (-v_825.Z), v_825.Z)))
                local v_827 = Vector3.new((v_826.X - v_813.X), 0, (v_826.Z - v_813.Z)).Magnitude
                if ((((v_827 > 12) or (math.abs((v_826.Y - v_813.Y)) < 4.5))) and (((not v_821) or (v_827 < v_821)))) then
                    v_819, v_820, v_821 = v_823, v_826, v_827
                end
            end
        end
        if v_819 then
            return v_819, v_820
        end
    end
    local v_828 = v_812:FindFirstChild("Root")
    if v_814(v_828) then
        return v_828, v_828.Position
    end
    if (v_812.PrimaryPart and v_814(v_812.PrimaryPart)) then
        return v_812.PrimaryPart, v_812.PrimaryPart.Position
    end
    for v_829, v_830 in ipairs(v_812:GetDescendants()) do
        if v_814(v_830) then
            return v_830, v_830.Position
        end
    end
    return nil
end
local v_831
v_831 = function(v_832, v_833)
    local v_834, v_835 = v_811(v_832, v_833)
    if v_834 then
        return (v_835 or v_834.Position)
    end
    return nil
end
local v_836
v_836 = function()
    local v_837 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
    if (not v_837) then
        return {}
    end
    local v_838 = v_288()
    local v_839 = {}
    v_791(function(v_840)
        local v_841 = v_811(v_840)
        if v_841 then
            local v_842 = ((v_841.Position - v_837.Position)).Magnitude
            if ((v_842 <= v_96.digRange) and v_279(v_841.Position, v_837.Position, v_838, v_96.digFov)) then
                table.insert(v_839, { instance = v_840, part = v_841, dist = v_842 })
            end
        end
    end)
    table.sort(v_839, function(v_843, v_844)
        return (v_843.dist < v_844.dist)
    end)
    return v_839
end
local v_845 = nil
local v_846
v_846 = function()
    if (v_845 and (coroutine.status(v_845) ~= "dead")) then
        pcall(task.cancel, v_845)
    end
    v_845 = nil
    v_84.travelNoclip = false
    v_318()
    v_314()
    v_365()
    local v_847 = v_15.Character
    local v_848 = (v_847 and v_847:FindFirstChildOfClass("Humanoid"))
    if (v_847 and (v_847:GetAttribute("Attacking") ~= nil)) then
        pcall(function()
            v_847:SetAttribute("Attacking", nil)
        end)
    end
    local v_849 = (v_84.preDigTool or v_84.lastCombatTool)
    if ((((v_849 and v_849.Parent) and v_847) and v_848) and (v_849.Parent ~= v_847)) then
        pcall(function()
            v_848:EquipTool(v_849)
        end)
    end
    v_84.preDigTool = nil
end
local v_850
v_850 = function()
    local v_851 = v_15.Character
    local v_852 = (v_851 and v_851:FindFirstChildOfClass("Tool"))
    if v_852 then
        local v_853 = string.lower(v_852.Name)
        if ((v_853 ~= "pickaxe") and (v_853 ~= "shovel")) then
            v_84.preDigTool = v_852
            v_84.lastCombatTool = v_852
        end
    end
    v_846()
    if v_852 then
        local v_854 = string.lower(v_852.Name)
        if ((v_854 ~= "pickaxe") and (v_854 ~= "shovel")) then
            v_84.preDigTool = v_852
        end
    end
    v_845 = task.spawn(function()
        while (v_84.running and v_96.digOn) do
            local v_855 = v_15.Character
            local v_856 = (v_855 and v_855:FindFirstChildOfClass("Humanoid"))
            local v_857 = (v_855 and v_855:FindFirstChild("HumanoidRootPart"))
            if (((not v_856) or (not v_857)) or (v_856.Health <= 0)) then
                task.wait(0.4)
            elseif (not ((v_88.hasPickaxe and v_88.hasPickaxe()))) then
                if (not v_84.pickWarned) then
                    v_84.pickWarned = true
                    v_99("dig · no pickaxe in bag — equip/buy Pickaxe first")
                end
                task.wait(1.0)
            elseif ((v_96.ghostDefend and v_88.defendNearbyGhosts) and v_88.defendNearbyGhosts(v_857, v_855)) then
            else
                v_84.pickWarned = false
                local v_858, v_859 = pcall(function()
                    return (v_88.mineOnce and v_88.mineOnce())
                end)
                if (v_858 and v_859) then
                    v_291.digs += 1
                    task.wait(math.max(0.12, (v_96.digRate or 0.2)))
                else
                    task.wait(0.45)
                end
            end
        end
    end)
end
local v_860
v_860 = function()
    local v_861 = v_15.Character
    local v_862 = (v_861 and v_861:FindFirstChildWhichIsA("Tool"))
    if (v_862 and v_862:FindFirstChild("GunClient")) then
        return v_862
    end
    local v_863 = v_15:FindFirstChild("Backpack")
    if v_863 then
        for v_864, v_865 in ipairs(v_863:GetChildren()) do
            if (v_865:IsA("Tool") and v_865:FindFirstChild("GunClient")) then
                return v_865
            end
        end
    end
    return nil
end
local v_866
v_866 = function()
    local v_867 = v_15.Character
    local v_868 = (v_867 and v_867:FindFirstChild("HumanoidRootPart"))
    if (not v_868) then
        return nil
    end
    local v_869 = v_288()
    for v_870, v_871 in ipairs(v_165()) do
        local v_872 = ((v_871.pos or v_129(v_871.model, v_871.part)) or v_871.part.Position)
        if (((v_871.dist <= v_96.gunRange) and (math.abs(v_871.offset.Y) <= 80)) and v_279(v_872, v_868.Position, v_869, v_96.silentFov)) then
            local v_873 = v_871.model:FindFirstChild("Head")
            return { entry = v_871, part = (v_873 or v_871.part), pos = v_872 }
        end
    end
    return nil
end
local v_874 = "Ammo_Shells"
pcall(function()
    local v_875 = v_70.Combat:FindFirstChild("GunConfig")
    if v_875 then
        local v_876, v_877 = pcall(require, v_875)
        if ((v_876 and (type(v_877) == "table")) and (type(v_877.For) == "function")) then
            local v_878 = v_877.For("Double Barrel")
            if ((type(v_878) == "table") and (type(v_878.AmmoAttr) == "string")) then
                v_874 = v_878.AmmoAttr
            end
        end
    end
end)
local v_879
v_879 = function(v_880)
    local v_881 = v_880:GetAttribute("Mag")
    if (type(v_881) == "number") then
        return (v_881 > 0)
    end
    local v_882 = v_15:GetAttribute(v_874)
    if ((type(v_882) == "number") and (v_882 > 0)) then
        return true
    end
    local v_883 = v_15:GetAttribute(("Carry_" .. v_874))
    if ((type(v_883) == "number") and (v_883 > 0)) then
        return true
    end
    return ((v_881 == nil) and (v_882 == nil))
end
task.spawn(function()
    local v_884 = 0
    while v_84.running do
        if (not ((v_96.autoShoot or v_96.silentOn))) then
            task.wait(0.25)
            continue
        end
        task.wait(0.05)
        if (os.clock() >= v_884) then
            local v_885 = v_860()
            if v_885 then
                if ((v_885.Parent ~= v_15.Character) and v_96.autoEquipWeapon) then
                    local v_886 = (v_15.Character and v_15.Character:FindFirstChildOfClass("Humanoid"))
                    if v_886 then
                        pcall(function()
                            v_886:EquipTool(v_885)
                        end)
                        task.wait(0.2)
                    end
                end
                if (v_885.Parent == v_15.Character) then
                    local v_887 = (v_96.autoShoot or (((os.clock() - v_84.playerFiring) < 0.2)))
                    if (v_887 and v_879(v_885)) then
                        local v_888 = v_866()
                        if v_888 then
                            local v_889 = v_15.Character:FindFirstChild("Head")
                            if v_889 then
                                local v_890 = (((v_888.pos or v_888.part.Position)) - v_889.Position)
                                if (v_890.Magnitude > 1) then
                                    if v_84.recordCombatInput then
                                        v_84.recordCombatInput("gun")
                                    end
                                    if v_75 then
                                        pcall(function()
                                            v_75:FireServer(v_885, v_890.Unit, math.random(1, v_80))
                                        end)
                                    end
                                    v_291.shots += 1
                                end
                            end
                        end
                        local v_891 = (((v_88.gunIntervalFor and v_88.gunIntervalFor(v_885))) or math.max(((v_96.bypassKillAura and 0.22) or 0.06), (v_96.gunRate or 0.2)))
                        v_884 = (os.clock() + v_891)
                    else
                        v_884 = (os.clock() + 0.25)
                    end
                end
            end
        end
    end
end)
local v_892 = { animal = { fill = Color3.fromRGB(180, 60, 255), outline = Color3.fromRGB(220, 160, 255), offset = Vector3.new(0, 3.2, 0), text = "#d7a8ff" }, ghost = { fill = Color3.fromRGB(90, 235, 255), outline = Color3.fromRGB(190, 250, 255), offset = Vector3.new(0, 3.4, 0), text = "#9ff4ff" }, boss = { fill = Color3.fromRGB(255, 80, 80), outline = Color3.fromRGB(255, 180, 180), offset = Vector3.new(0, 4.2, 0), text = "#ff9d9d" }, beast = { fill = Color3.fromRGB(255, 140, 60), outline = Color3.fromRGB(255, 210, 160), offset = Vector3.new(0, 3.6, 0), text = "#ffb680" }, bandit = { fill = Color3.fromRGB(240, 90, 200), outline = Color3.fromRGB(255, 180, 235), offset = Vector3.new(0, 3.2, 0), text = "#ffb0e8" }, chest = { fill = Color3.fromRGB(255, 185, 60), outline = Color3.fromRGB(255, 230, 160), offset = Vector3.new(0, 2.6, 0), text = "#ffcf6b" }, ore = { fill = Color3.fromRGB(255, 120, 40), outline = Color3.fromRGB(255, 210, 150), offset = Vector3.new(0, 2.2, 0), text = "#ffb070" }, tree = { fill = Color3.fromRGB(70, 220, 90), outline = Color3.fromRGB(180, 255, 190), offset = Vector3.new(0, 3.0, 0), text = "#8dffa0" }, home = { fill = Color3.fromRGB(60, 220, 150), outline = Color3.fromRGB(170, 255, 210), offset = Vector3.new(0, 8, 0), text = "#7ef0bf" }, merchant = { fill = Color3.fromRGB(255, 230, 80), outline = Color3.fromRGB(255, 250, 190), offset = Vector3.new(0, 4.0, 0), text = "#fff09a" }, friend = { fill = Color3.fromRGB(120, 255, 140), outline = Color3.fromRGB(210, 255, 215), offset = Vector3.new(0, 3.4, 0), text = "#b6ffb0" } }
local v_893
v_893 = function()
    return ((((((((((v_96.espOn or v_96.bossEsp) or v_96.ghostEsp) or v_96.beastEsp) or v_96.animalEsp) or v_96.monkEsp) or v_96.chestEsp) or v_96.homeEsp) or v_96.oreEsp) or v_96.treeEsp) or v_96.friendEsp)
end
v_84.drawPool = (v_84.drawPool or {})
do
    local v_894 = (((((Drawing ~= nil) and (((type(Drawing) == "table") or (type(Drawing) == "userdata"))))) and Drawing) or nil)
    if (v_894 and (type(v_894.new) == "function")) then
        local v_896, v_897 = pcall(function()
            local v_895 = v_894.new("Text")
            if v_895 then
                v_895.Visible = false
                if (type(v_895.Remove) == "function") then
                    v_895:Remove()
                elseif (type(v_895.Destroy) == "function") then
                    v_895:Destroy()
                end
                return true
            end
        end)
        v_84.hasDrawing = (v_896 and (v_897 == true))
        v_84.drawingLib = ((v_84.hasDrawing and v_894) or nil)
    end
end
local v_898
v_898 = function(v_899, v_900)
    if (not v_899) then
        return
    end
    pcall(function()
        v_899.Visible = false
    end)
    local v_901 = v_84.drawPool
    if (((not v_900) and v_901) and ((#v_901) < 220)) then
        v_901[((#v_901) + 1)] = v_899
    else
        pcall(function()
            if (type(v_899.Remove) == "function") then
                v_899:Remove()
            elseif (type(v_899.Destroy) == "function") then
                v_899:Destroy()
            end
        end)
    end
end
local v_902
v_902 = function(v_903, v_904)
    local v_905 = v_84.drawingLib
    if (not v_905) then
        return nil
    end
    local v_906 = v_84.drawPool
    local v_907 = (((v_906 and (((#v_906) > 0))) and table.remove(v_906)) or nil)
    if (not v_907) then
        local v_909, v_910 = pcall(function()
            local v_908 = v_905.new("Text")
            pcall(function()
                v_908.Font = 2
            end)
            v_908.Center = true
            v_908.Outline = true
            v_908.OutlineColor = Color3.new(0, 0, 0)
            v_908.Visible = false
            return v_908
        end)
        if ((not v_909) or (not v_910)) then
            return nil
        end
        v_907 = v_910
    end
    pcall(function()
        v_907.Color = v_903
        v_907.Size = math.floor((13 * ((v_904 or 1))))
        v_907.Visible = false
        v_907.Text = ""
    end)
    return v_907
end
local v_911
v_911 = function(v_912)
    if (not v_912) then
        return
    end
    pcall(function()
        v_912.Visible = false
    end)
    pcall(function()
        if (type(v_912.Remove) == "function") then
            v_912:Remove()
        elseif (type(v_912.Destroy) == "function") then
            v_912:Destroy()
        end
    end)
end
local v_913
v_913 = function(v_914)
    if (not v_914) then
        return
    end
    if v_914.waBox then
        for v_915, v_916 in pairs(v_914.waBox) do
            v_911(v_916)
        end
        v_914.waBox = nil
    end
    if v_914.waHealth then
        for v_917, v_918 in pairs(v_914.waHealth) do
            v_911(v_918)
        end
        v_914.waHealth = nil
    end
    if v_914.waSkeleton then
        for v_919, v_920 in pairs(v_914.waSkeleton) do
            v_911(v_920)
        end
        v_914.waSkeleton = nil
    end
end
local v_921
v_921 = function(v_922)
    for v_923, v_924 in pairs(v_84.esp) do
        if v_924.draw then
            v_898(v_924.draw, v_922)
        end
        v_913(v_924)
        if v_924.highlight then
            pcall(function()
                v_924.highlight:Destroy()
            end)
        end
        if v_924.billboard then
            pcall(function()
                v_924.billboard:Destroy()
            end)
        end
    end
    v_84.esp = {}
    v_84.hlCount = 0
    if (v_922 and v_84.drawPool) then
        for v_925 = (#v_84.drawPool), 1, (-1) do
            v_898(v_84.drawPool[v_925], true)
            v_84.drawPool[v_925] = nil
        end
    end
end
local v_926
v_926 = function(v_927, v_928)
    if (((not v_928) or (not v_927:IsA("Model"))) or v_928.streamPinned) then
        return
    end
    if ((not v_96.streamHide) or v_96.lowLagMode) then
        return
    end
    pcall(function()
        if (v_927.ModelStreamingMode ~= Enum.ModelStreamingMode.Persistent) then
            v_928.streamPrev = v_927.ModelStreamingMode
            v_927.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
        end
        v_928.streamPinned = true
    end)
end
local v_929
v_929 = function()
    for v_930, v_931 in pairs(v_84.esp) do
        if (v_931.streamPrev ~= nil) then
            local v_932 = v_931.streamPrev
            v_931.streamPrev = nil
            v_931.streamPinned = false
            pcall(function()
                if (v_930 and v_930.Parent) then
                    v_930.ModelStreamingMode = v_932
                end
            end)
        end
    end
end
local v_933
v_933 = function(v_934)
    local v_935 = v_84.esp[v_934]
    if v_935 then
        if (v_935.streamPrev ~= nil) then
            local v_936 = v_935.streamPrev
            pcall(function()
                if (v_934 and v_934.Parent) then
                    v_934.ModelStreamingMode = v_936
                end
            end)
        end
        if v_935.draw then
            v_898(v_935.draw, false)
        end
        v_913(v_935)
        if v_935.highlight then
            if v_935.highlight.Parent then
                v_84.hlCount = math.max(0, (((v_84.hlCount or 1)) - 1))
            end
            pcall(function()
                v_935.highlight:Destroy()
            end)
        end
        if v_935.billboard then
            pcall(function()
                v_935.billboard:Destroy()
            end)
        end
        v_84.esp[v_934] = nil
    end
end
local v_937 = { ghost = true, boss = true, beast = true, bandit = true, friend = true, merchant = true, animal = true, chest = true }
local v_938
v_938 = function()
    return (v_84.hlCount or 0)
end
local v_939 = { animal = true, ghost = true, boss = true, beast = true, bandit = true, friend = true, merchant = true }
local v_940
v_940 = function()
    local v_941 = 0
    for v_942, v_943 in pairs(v_84.esp) do
        if ((v_943.waBox or v_943.waHealth) or v_943.waSkeleton) then
            v_941 += 1
        end
    end
    return v_941
end
local v_944
v_944 = function(v_945, v_946, v_947)
    local v_948 = (v_892[v_947] or v_892.animal)
    local v_949 = math.clamp((tonumber(v_96.espScale) or 1), 0.5, 2)
    local v_950 = ((v_84.hasDrawing == true) and (v_96.drawEsp == true))
    local v_951 = v_84.drawingLib
    local v_952 = ((((v_951 ~= nil) and (v_939[v_947] == true)) and (((v_96.waBoxEsp or v_96.waHealthEsp) or v_96.waSkeletonEsp))) and (v_940() < (((v_96.lowLagMode and 8) or 16))))
    local v_953 = nil
    if (v_952 and v_96.waBoxEsp) then
        local v_954 = (v_96.waBoxStyle or "Corner")
        local v_955 = (((v_954 == "Full") and { "Left", "Right", "Top", "Bottom" }) or ((((v_954 == "ThreeD") and { "TopLeft", "TopRight", "BottomLeft", "BottomRight", "Left", "Right", "Top", "Bottom", "C1", "C2", "C3", "C4" }) or { "TopLeft", "TopRight", "BottomLeft", "BottomRight", "Left", "Right", "Top", "Bottom" })))
        local v_960, v_961 = pcall(function()
            local v_956 = {}
            for v_957, v_958 in ipairs(v_955) do
                local v_959 = v_951.new("Line")
                v_959.Visible = false
                v_959.Color = v_948.fill
                v_959.Thickness = math.clamp((tonumber(v_96.waBoxThickness) or 1), 1, 5)
                v_956[v_958] = v_959
            end
            return v_956
        end)
        if (v_960 and v_961) then
            v_953 = v_961
        end
    end
    local v_962 = nil
    if ((v_952 and v_96.waHealthEsp) and ((v_945:IsA("Model") and (v_945:FindFirstChildOfClass("Humanoid") ~= nil)))) then
        local v_966, v_967 = pcall(function()
            local v_963 = v_951.new("Square")
            v_963.Visible = false
            v_963.Filled = false
            v_963.Color = Color3.new(0, 0, 0)
            v_963.Thickness = 1
            local v_964 = v_951.new("Square")
            v_964.Visible = false
            v_964.Filled = true
            v_964.Color = Color3.fromRGB(0, 255, 0)
            local v_965 = v_951.new("Text")
            v_965.Visible = false
            v_965.Center = false
            v_965.Outline = true
            v_965.OutlineColor = Color3.new(0, 0, 0)
            v_965.Size = math.max(11, math.floor((12 * v_949)))
            v_965.Color = Color3.fromRGB(160, 255, 160)
            pcall(function()
                v_965.Font = 2
            end)
            return { Outline = v_963, Fill = v_964, Text = v_965 }
        end)
        if (v_966 and v_967) then
            v_962 = v_967
        end
    end
    local v_968 = nil
    if ((v_952 and v_96.waSkeletonEsp) and v_945:IsA("Model")) then
        local v_973, v_974 = pcall(function()
            local v_969 = {}
            for v_970, v_971 in ipairs({ "Head", "UpperSpine", "LeftShoulder", "LeftUpperArm", "LeftLowerArm", "RightShoulder", "RightUpperArm", "RightLowerArm", "LeftHip", "LeftUpperLeg", "LeftLowerLeg", "RightHip", "RightUpperLeg", "RightLowerLeg" }) do
                local v_972 = v_951.new("Line")
                v_972.Visible = false
                v_972.Color = v_948.outline
                v_972.Thickness = 1.5
                v_972.Transparency = 1
                v_969[v_971] = v_972
            end
            return v_969
        end)
        if (v_973 and v_974) then
            v_968 = v_974
        end
    end
    if v_950 then
        local v_975 = v_902(v_948.fill, v_949)
        if v_975 then
            return { draw = v_975, waBox = v_953, waHealth = v_962, waSkeleton = v_968, part = v_946, model = v_945, kind = v_947, offset = v_948.offset, lastHp = (-1), lastDist = (-1), lastTitle = nil }
        end
    end
    local v_976 = (if (v_945:IsA("Model") or v_945:IsA("BasePart")) then v_945 else v_946)
    local v_977 = v_84.stealthGui
    local v_978 = nil
    local v_979 = ((v_96.lowLagMode and 12) or 26)
    if (((v_96.espHighlight ~= false) and v_937[v_947]) and (v_938() < v_979)) then
        v_978 = Instance.new("Highlight")
        v_978.Name = v_105.randomName("hl")
        v_978.FillColor = v_948.fill
        v_978.FillTransparency = 0.72
        v_978.OutlineColor = v_948.outline
        v_978.OutlineTransparency = 0
        v_978.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        v_978.Adornee = v_976
        v_978.Parent = (v_977 or v_945)
        if v_978.Parent then
            v_84.hlCount = (((v_84.hlCount or 0)) + 1)
        end
    end
    local v_980 = Instance.new("BillboardGui")
    v_980.Name = v_105.randomName("bb")
    v_980.Size = UDim2.fromOffset(math.floor((210 * v_949)), math.floor((40 * v_949)))
    v_980.StudsOffset = v_948.offset
    v_980.AlwaysOnTop = true
    v_980.MaxDistance = ((((((v_947 == "chest") or (v_947 == "home")) or (v_947 == "friend"))) and 10000) or 1500)
    v_980.Adornee = v_946
    v_980.Parent = (v_977 or v_946)
    local v_981 = Instance.new("TextLabel")
    v_981.Name = "Info"
    v_981.BackgroundTransparency = 1
    v_981.Size = UDim2.fromScale(1, 1)
    v_981.Font = Enum.Font.GothamMedium
    v_981.TextSize = math.floor((13 * v_949))
    v_981.TextColor3 = Color3.fromRGB(235, 225, 225)
    v_981.TextStrokeTransparency = 0.35
    v_981.RichText = true
    v_981.Text = ""
    v_981.Parent = v_980
    return { highlight = v_978, billboard = v_980, label = v_981, waBox = v_953, waHealth = v_962, waSkeleton = v_968, part = v_946, model = v_945, kind = v_947, offset = v_948.offset }
end
local v_982 = {}
v_84.chestFolderCache = (v_84.chestFolderCache or { digs = nil, localDigs = nil, bdrops = nil, animals = nil })
v_84.worldChestScanAt = (v_84.worldChestScanAt or 0)
v_84.getDigSites = function()
    local v_983 = {}
    for v_984, v_985 in ipairs(workspace:GetChildren()) do
        if ((v_985.Name == "DigSite") and v_985:IsA("Model")) then
            v_983[((#v_983) + 1)] = v_985
        end
    end
    local v_986 = workspace:FindFirstChild("LocalDigSites")
    if v_986 then
        for v_987, v_988 in ipairs(v_986:GetChildren()) do
            v_983[((#v_983) + 1)] = v_988
        end
    end
    local v_989 = workspace:FindFirstChild("DigSites")
    if v_989 then
        for v_990, v_991 in ipairs(v_989:GetChildren()) do
            v_983[((#v_983) + 1)] = v_991
        end
    end
    return v_983
end
local v_992
v_992 = function(v_993)
    if ((not v_993) or (not v_993.Parent)) then
        return
    end
    if v_993:IsA("ProximityPrompt") then
        local v_994 = string.lower(v_993.Name)
        local v_995 = string.lower((tostring(v_993.ActionText) .. (" " .. tostring(v_993.ObjectText))))
        local v_996 = ((((((((((v_994 == "digprompt") or string.find(v_995, "chest", 1, true)) or string.find(v_995, "treasure", 1, true)) or string.find(v_995, "loot", 1, true)) or string.find(v_995, "crate", 1, true)) or string.find(v_995, "gift", 1, true)) or string.find(v_995, "หีบ", 1, true)) or string.find(v_995, "สมบัติ", 1, true)) or string.find(v_995, "ของขวัญ", 1, true)) or string.find(v_995, "กล่อง", 1, true))
        if (not v_996) then
            return
        end
        local v_997 = (v_993:FindFirstAncestorOfClass("Model") or v_993.Parent)
        if (((v_997 and (v_997 ~= workspace)) and v_997.Parent) and (not v_997:FindFirstChildOfClass("Humanoid"))) then
            local v_998 = string.lower(v_997.Name)
            if (not ((((((string.find(v_998, "campfire", 1, true) or string.find(v_998, "craft", 1, true)) or string.find(v_998, "sleep", 1, true)) or string.find(v_998, "roast", 1, true)) or string.find(v_998, "merchant", 1, true)) or string.find(v_998, "monk", 1, true)))) then
                v_982[v_997] = true
            end
        end
        return
    end
    if (not ((v_993:IsA("Model") or v_993:IsA("BasePart")))) then
        return
    end
    local v_999 = v_993.Name
    if string.find(v_999, "__", 1, true) then
        return
    end
    local v_1000 = v_84.chestFolderCache
    local v_1001 = v_1000.hunterCamp
    if ((not v_1001) or (v_1001.Parent ~= workspace)) then
        v_1001 = workspace:FindFirstChild("HunterCamp")
        v_1000.hunterCamp = v_1001
    end
    if (v_1001 and (((v_993 == v_1001) or v_993:IsDescendantOf(v_1001)))) then
        return
    end
    if (string.sub(v_999, 1, 3) == "HP_") then
        return
    end
    local v_1002 = v_1000.digs
    if ((not v_1002) or (v_1002.Parent ~= workspace)) then
        v_1002 = workspace:FindFirstChild("DigSites")
        v_1000.digs = v_1002
    end
    local v_1003 = v_1000.localDigs
    if ((not v_1003) or (v_1003.Parent ~= workspace)) then
        v_1003 = workspace:FindFirstChild("LocalDigSites")
        v_1000.localDigs = v_1003
    end
    local v_1004 = v_1000.bdrops
    if ((not v_1004) or (v_1004.Parent ~= workspace)) then
        v_1004 = workspace:FindFirstChild("BanditDrops")
        v_1000.bdrops = v_1004
    end
    local v_1005 = ((((((v_999 == "DigSite") and (v_993.Parent == workspace))) or ((((v_1002 ~= nil) and (v_993 ~= v_1002)) and v_993:IsDescendantOf(v_1002)))) or ((((v_1003 ~= nil) and (v_993 ~= v_1003)) and v_993:IsDescendantOf(v_1003)))) or ((((v_1004 ~= nil) and (v_993 ~= v_1004)) and v_993:IsDescendantOf(v_1004))))
    if (not v_1005) then
        local v_1006 = string.lower(v_999)
        if (not ((((string.find(v_1006, "chest", 1, true) or string.find(v_1006, "treasure", 1, true)) or string.find(v_1006, "crate", 1, true)) or string.find(v_1006, "loot", 1, true)))) then
            return
        end
    end
    if v_993:FindFirstChildOfClass("Humanoid") then
        return
    end
    local v_1007 = v_1000.animals
    if ((not v_1007) or (v_1007.Parent ~= workspace)) then
        v_1007 = workspace:FindFirstChild("Animals")
        v_1000.animals = v_1007
    end
    if (v_1007 and v_993:IsDescendantOf(v_1007)) then
        return
    end
    if v_982[v_993] then
        return
    end
    v_982[v_993] = true
    if ((not ((v_96.chestMemory and v_84.running))) or (not v_993:IsA("Model"))) then
        return
    end
    local v_1008 = v_112(v_993)
    if (not v_1008) then
        return
    end
    local v_1009 = table.concat({ v_993.Name, string.format("%.0f", v_1008.Position.X), string.format("%.0f", v_1008.Position.Y), string.format("%.0f", v_1008.Position.Z) }, "|")
    if v_84.savedChests[v_1009] then
        return
    end
    local v_1010 = { key = v_1009, name = v_993.Name, x = v_1008.Position.X, y = v_1008.Position.Y, z = v_1008.Position.Z }
    v_84.savedChests[v_1009] = v_1010
    local v_1011 = v_84.savedChestList
    if (not v_1011) then
        v_1011 = {}
        v_84.savedChestList = v_1011
    end
    if ((#v_1011) < 400) then
        v_1011[((#v_1011) + 1)] = v_1010
    end
    local v_1012 = os.clock()
    if (((v_1012 - ((v_84.chestSaveAt or 0))) > 5) and (type(v_84.saveChestMemory) == "function")) then
        v_84.chestSaveAt = v_1012
        pcall(v_84.saveChestMemory)
    end
end
v_84.scanWorldChests = function(v_1013)
    local v_1014 = os.clock()
    local v_1015 = ((v_96.lowLagMode and 10) or 5)
    if ((not v_1013) and ((v_1014 - ((v_84.worldChestScanAt or 0))) < v_1015)) then
        return
    end
    v_84.worldChestScanAt = v_1014
    for v_1016, v_1017 in ipairs(v_84.getDigSites()) do
        v_992(v_1017)
    end
    local v_1018 = v_84.chestScanSkip
    if (not v_1018) then
        v_1018 = { Terrain = true, Camera = true, Animals = true, Ghosts = true, Beasts = true, Bandits = true, NPCs = true, Npcs = true, JungleForest = true, ForestReplacements = true, JungleDensify = true, RocksDesign = true, HauntedProps = true, Grass = true, Water = true, Effects = true, VFX = true, TreeWalls = true, UpTree = true, HunterCamp = true, ChristmasVillage = true, Debris = true, Particles = true }
        v_84.chestScanSkip = v_1018
    end
    local v_1019 = workspace:GetChildren()
    local v_1020 = 1
    while (v_1020 <= (#v_1019)) do
        if ((v_1020 % 200) == 0) then
            task.wait()
        end
        local v_1021 = v_1019[v_1020]
        v_1020 += 1
        if ((v_1021 and v_1021.Parent) and (not v_1018[v_1021.Name])) then
            if ((v_1021:IsA("ProximityPrompt") or v_1021:IsA("Model")) or v_1021:IsA("BasePart")) then
                v_992(v_1021)
            end
            if (v_1021:IsA("Folder") or v_1021:IsA("Model")) then
                local v_1022 = v_1021.Name
                if (not string.find(string.lower(v_1022), "caveore", 1, true)) then
                    for v_1023, v_1024 in ipairs(v_1021:GetChildren()) do
                        if ((v_1024:IsA("Folder") or v_1024:IsA("Model")) or v_1024:IsA("ProximityPrompt")) then
                            v_1019[((#v_1019) + 1)] = v_1024
                        end
                    end
                end
            end
        end
    end
end
table.insert(v_84.connections, workspace.ChildAdded:Connect(function(v_1025)
    if (not v_84.running) then
        return
    end
    if (((v_1025.Name == "DigSites") or (v_1025.Name == "LocalDigSites")) or (v_1025.Name == "BanditDrops")) then
        task.defer(function()
            if ((not v_84.running) or (not v_1025.Parent)) then
                return
            end
            for v_1026, v_1027 in ipairs(v_1025:GetDescendants()) do
                v_992(v_1027)
            end
        end)
        table.insert(v_84.connections, v_1025.DescendantAdded:Connect(function(v_1028)
            if v_84.running then
                v_992(v_1028)
            end
        end))
    elseif (v_1025.Name == "DigSite") then
        task.defer(function()
            if (v_84.running and v_1025.Parent) then
                v_992(v_1025)
                for v_1029, v_1030 in ipairs(v_1025:GetDescendants()) do
                    v_992(v_1030)
                end
            end
        end)
    elseif (v_96.chestEsp or v_96.autoChest) then
        v_992(v_1025)
    end
end))
for v_1031, v_1032 in ipairs({ "DigSites", "LocalDigSites", "BanditDrops" }) do
    local v_1033 = workspace:FindFirstChild(v_1032)
    if v_1033 then
        table.insert(v_84.connections, v_1033.DescendantAdded:Connect(function(v_1034)
            if v_84.running then
                v_992(v_1034)
            end
        end))
    end
end
v_84.isPosOpened = function(v_1035)
    if (typeof(v_1035) ~= "Vector3") then
        return false
    end
    for v_1036, v_1037 in ipairs(v_84.openedChestPos) do
        if (((v_1037 - v_1035)).Magnitude <= 8) then
            return true
        end
    end
    return false
end
v_84.isChestAvailable = function(v_1038, v_1039)
    if ((not v_1038) or (not v_1038.Parent)) then
        return false
    end
    if v_84.openedChests[v_1038] then
        return false
    end
    local v_1040 = { "Opened", "Dug", "Looted", "Claimed", "Used", "Empty", "IsOpen", "Open" }
    local v_1041 = v_1038
    for v_1042 = 1, 2, 1 do
        if (not v_1041) then
            break
        end
        for v_1043, v_1044 in ipairs(v_1040) do
            if (v_1041:GetAttribute(v_1044) == true) then
                v_84.openedChests[v_1038] = true
                return false
            end
        end
        v_1041 = ((v_1041:IsA("BasePart") and v_1041:FindFirstAncestorOfClass("Model")) or nil)
    end
    local v_1045 = v_112(v_1038)
    if (v_1045 and v_84.isPosOpened(v_1045.Position)) then
        v_84.openedChests[v_1038] = true
        return false
    end
    local v_1046, v_1047, v_1048 = 0, false, false
    local v_1049
    v_1049 = function(v_1050)
        v_1046 += 1
        if v_1050.Enabled then
            v_1047 = true
        else
            local v_1051 = string.lower(tostring(v_1050.ActionText))
            if (((string.sub(v_1051, 1, 4) == "open") or (string.sub(v_1051, 1, 5) == "claim")) or string.find(v_1051, "เปิด", 1, true)) then
                v_1048 = true
            end
        end
    end
    if v_1038:IsA("ProximityPrompt") then
        v_1049(v_1038)
    else
        for v_1052, v_1053 in ipairs(v_1038:GetDescendants()) do
            if v_1053:IsA("ProximityPrompt") then
                v_1049(v_1053)
            end
        end
    end
    if v_1047 then
        return true
    end
    if (v_1048 and (v_1046 > 0)) then
        local v_1054 = v_1038:FindFirstChild("Chest", true)
        if (((v_1054 and (v_1054:GetAttribute("Opened") == true))) or (v_1038:GetAttribute("Looted") == true)) then
            v_84.openedChests[v_1038] = true
            return false
        end
    end
    if v_1039 then
        local v_1055 = workspace:FindFirstChild("LocalDigSites")
        local v_1056 = workspace:FindFirstChild("DigSites")
        local v_1057 = workspace:FindFirstChild("BanditDrops")
        if (((((((v_1038.Name == "DigSite") and (v_1038.Parent == workspace))) or ((v_1055 and v_1038:IsDescendantOf(v_1055)))) or ((v_1056 and v_1038:IsDescendantOf(v_1056)))) or ((v_1057 and v_1038:IsDescendantOf(v_1057)))) or (v_1038:FindFirstChildWhichIsA("ClickDetector", true) ~= nil)) then
            return true
        end
    end
    return false
end
v_84.digMem = (v_84.digMem or {})
v_84.digOpened = (v_84.digOpened or {})
v_84.digTierMem = (v_84.digTierMem or {})
v_84.digScanning = false
local v_1058
v_1058 = function(v_1059)
    local v_1060 = v_1059:FindFirstChild("Chest", true)
    local v_1061 = ((((v_1060 and ((v_1060:GetAttribute("Tier") or v_1060:GetAttribute("ChestTier"))))) or v_1059:GetAttribute("ChestTier")) or v_1059:GetAttribute("Tier"))
    if (not v_1061) then
        local v_1062 = (v_1059:FindFirstChild("DigPrompt", true) or v_1059:FindFirstChildWhichIsA("ProximityPrompt", true))
        v_1061 = (v_1062 and string.match(tostring(v_1062.ActionText), "Tier (%d+)"))
    end
    return tonumber(v_1061)
end
v_84.seedDigSites = function()
    v_84.digMem = (v_84.digMem or {})
    v_84.digOpened = (v_84.digOpened or {})
    v_84.digTierMem = (v_84.digTierMem or {})
    for v_1063, v_1064 in ipairs(v_84.getDigSites()) do
        local v_1065 = (v_1064:FindFirstChild("Ground") or v_112(v_1064))
        local v_1066, v_1067 = pcall(function()
            return ((v_1065 and v_1065.Position) or v_1064:GetPivot().Position)
        end)
        if ((v_1066 and (typeof(v_1067) == "Vector3")) and (v_1067.Magnitude > 5)) then
            local v_1068 = string.format("%d_%d", math.floor((v_1067.X / 3)), math.floor((v_1067.Z / 3)))
            if ((((v_84.isPosOpened(v_1067) or (v_1064:GetAttribute("Opened") == true)) or (v_1064:GetAttribute("Dug") == true)) or (v_1064:GetAttribute("Looted") == true)) or (v_1064:GetAttribute("Claimed") == true)) then
                v_84.digOpened[v_1068] = true
                local v_1069 = v_84.digMem[v_1068]
                if (v_1069 and v_1069.anchor) then
                    pcall(function()
                        v_1069.anchor:Destroy()
                    end)
                end
                v_84.digMem[v_1068] = nil
            elseif (not v_84.digOpened[v_1068]) then
                local v_1070 = (v_84.digMem[v_1068] or { pos = v_1067 })
                v_1070.pos = v_1067
                v_1070.site = v_1064
                local v_1071 = v_1058(v_1064)
                if v_1071 then
                    v_1070.tier = v_1071
                    v_84.digTierMem[string.format("%d_%d", math.floor((v_1067.X / 4)), math.floor((v_1067.Z / 4)))] = v_1071
                end
                v_84.digMem[v_1068] = v_1070
            end
        end
    end
end
v_84.updateDigMem = function()
    local v_1072 = {}
    for v_1073, v_1074 in ipairs(v_84.getDigSites()) do
        local v_1075 = (v_1074:FindFirstChild("Ground") or v_112(v_1074))
        local v_1076, v_1077 = pcall(function()
            return ((v_1075 and v_1075.Position) or v_1074:GetPivot().Position)
        end)
        if ((v_1076 and (typeof(v_1077) == "Vector3")) and (v_1077.Magnitude > 5)) then
            local v_1078 = string.format("%d_%d", math.floor((v_1077.X / 3)), math.floor((v_1077.Z / 3)))
            v_1072[v_1078] = true
            local v_1079 = ((((v_84.isPosOpened(v_1077) or (v_1074:GetAttribute("Opened") == true)) or (v_1074:GetAttribute("Dug") == true)) or (v_1074:GetAttribute("Looted") == true)) or (v_1074:GetAttribute("Claimed") == true))
            if (not v_1079) then
                local v_1080 = false
                for v_1081, v_1082 in ipairs(v_1074:GetDescendants()) do
                    if (v_1082:IsA("ProximityPrompt") and v_1082.Enabled) then
                        v_1080 = true
                        break
                    end
                end
                if v_1080 then
                    v_84.digOpened[v_1078] = nil
                end
            else
                v_84.digOpened[v_1078] = true
            end
            if v_84.digOpened[v_1078] then
                local v_1083 = v_84.digMem[v_1078]
                if (v_1083 and v_1083.anchor) then
                    pcall(function()
                        v_1083.anchor:Destroy()
                    end)
                end
                v_84.digMem[v_1078] = nil
            else
                local v_1084 = v_84.digMem[v_1078]
                if (not v_1084) then
                    v_1084 = { pos = v_1077 }
                    v_84.digMem[v_1078] = v_1084
                else
                    v_1084.pos = v_1077
                end
                v_1084.site = v_1074
                local v_1085 = (v_1058(v_1074) or v_1084.tier)
                if v_1085 then
                    v_1084.tier = v_1085
                    v_84.digTierMem[string.format("%d_%d", math.floor((v_1077.X / 4)), math.floor((v_1077.Z / 4)))] = v_1085
                end
            end
        end
    end
    for v_1086 in pairs(v_84.digOpened) do
        if (not v_1072[v_1086]) then
            v_84.digOpened[v_1086] = nil
        end
    end
    for v_1087, v_1088 in pairs(v_84.digMem) do
        if (not v_1072[v_1087]) then
            v_1088.site = nil
            if v_84.isPosOpened(v_1088.pos) then
                if v_1088.anchor then
                    pcall(function()
                        v_1088.anchor:Destroy()
                    end)
                end
                v_84.digMem[v_1087] = nil
            end
        end
    end
end
do
    v_84.digIdKey = (v_84.digIdKey or {})
    local v_1089
    v_1089 = function(v_1090)
        if ((not ((v_1090 and v_1090:IsA("RemoteEvent")))) or v_84.digRemoteConn) then
            return
        end
        v_84.digRemoteConn = v_1090.OnClientEvent:Connect(function(v_1091, v_1092, v_1093, v_1094)
            if (not v_84.running) then
                return
            end
            if (((v_1091 == "show") and (type(v_1093) == "table")) and (typeof(v_1093.cf) == "CFrame")) then
                local v_1095 = v_1093.cf.Position
                local v_1096 = string.format("%d_%d", math.floor((v_1095.X / 3)), math.floor((v_1095.Z / 3)))
                if (v_1092 ~= nil) then
                    v_84.digIdKey[v_1092] = v_1096
                end
                if v_84.isPosOpened(v_1095) then
                    v_84.digOpened[v_1096] = true
                    return
                end
                v_84.digOpened[v_1096] = nil
                local v_1097 = (v_84.digMem[v_1096] or { pos = v_1095 })
                v_1097.pos = v_1095
                if v_1093.tier then
                    v_1097.tier = (tonumber(v_1093.tier) or v_1097.tier)
                end
                v_84.digMem[v_1096] = v_1097
            elseif (v_1091 == "dig") then
                local v_1098 = ((v_1092 ~= nil) and v_84.digIdKey[v_1092])
                if ((v_1098 and v_84.digMem[v_1098]) and v_1094) then
                    v_84.digMem[v_1098].tier = (tonumber(v_1094) or v_84.digMem[v_1098].tier)
                end
            elseif (v_1091 == "open") then
                local v_1099 = ((v_1092 ~= nil) and v_84.digIdKey[v_1092])
                if v_1099 then
                    v_84.digOpened[v_1099] = true
                    local v_1100 = v_84.digMem[v_1099]
                    if (v_1100 and v_1100.anchor) then
                        pcall(function()
                            v_1100.anchor:Destroy()
                        end)
                    end
                    v_84.digMem[v_1099] = nil
                end
            end
        end)
        table.insert(v_84.connections, v_84.digRemoteConn)
    end
    local v_1101 = v_12:FindFirstChild("DigChest")
    if v_1101 then
        local v_1102 = v_1101:FindFirstChild("DigRemote")
        if v_1102 then
            v_1089(v_1102)
        end
        table.insert(v_84.connections, v_1101.ChildAdded:Connect(function(v_1103)
            if (v_84.running and (v_1103.Name == "DigRemote")) then
                v_1089(v_1103)
            end
        end))
    end
end
v_84.scanDigSites = function()
    if (v_84.digScanning or (not v_84.running)) then
        return
    end
    if (not ((v_96.chestEsp or v_96.autoChest))) then
        return
    end
    v_84.digScanning = true
    pcall(v_84.seedDigSites)
    pcall(v_84.updateDigMem)
    pcall(v_84.scanWorldChests, true)
    v_84.digScanning = false
end
task.spawn(function()
    task.wait(3)
    while v_84.running do
        if (v_96.chestEsp or v_96.autoChest) then
            pcall(v_84.scanDigSites)
            for v_1104 = 1, 40, 1 do
                if ((not v_84.running) or (((not v_96.chestEsp) and (not v_96.autoChest)))) then
                    break
                end
                task.wait(1)
            end
        else
            task.wait(1)
        end
    end
end)
for v_1105, v_1106 in ipairs({ "DigKey_T1", "DigKey_T2", "DigKey_T3" }) do
    table.insert(v_84.connections, v_15:GetAttributeChangedSignal(v_1106):Connect(function()
        if v_84.chestSkipPos then
            table.clear(v_84.chestSkipPos)
        end
    end))
end
table.insert(v_84.connections, v_15:GetAttributeChangedSignal("ChestRewards"):Connect(function()
    local v_1107 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
    if (not v_1107) then
        return
    end
    if ((#v_84.openedChestPos) < 300) then
        table.insert(v_84.openedChestPos, v_1107.Position)
    end
    for v_1108 in pairs(v_982) do
        if v_1108.Parent then
            local v_1109 = v_112(v_1108)
            if (v_1109 and (((v_1109.Position - v_1107.Position)).Magnitude <= 14)) then
                v_84.openedChests[v_1108] = true
                v_933(v_1108)
            end
        end
    end
end))
task.spawn(function()
    if (v_84.running and ((v_96.chestEsp or v_96.autoChest))) then
        pcall(v_84.scanWorldChests, true)
        pcall(v_84.updateDigMem)
    end
end)
local v_1110 = { UpTree = "ดาดฟ้าบนต้นไม้", ["AcaciaTree_Old Main Tree"] = "ต้นไม้บ้าน", TreeWalls = "กำแพงต้นไม้", UpTreeFireBox = "กองไฟ", HunterCamp = "แคมป์นักล่า", SleepSpot = "ที่นอน", CraftTableAnchor = "โต๊ะคราฟต์", TakhianSite = "ศาลตะเคียน" }
local v_1111 = { { folder = "RoastSpots", label = "จุดย่างเนื้อ" }, { folder = "CraftingStations", label = "สถานีคราฟต์" }, { folder = "Outposts", label = "ด่านหน้า" }, { folder = "TeleportZones", label = "จุดวาร์ป" } }
local v_1112 = { ghost = true, boss = true, beast = true, bandit = true }
local v_1113
v_1113 = function()
    local v_1114 = v_15.Character
    local v_1115 = (v_1114 and v_1114:FindFirstChild("HumanoidRootPart"))
    local v_1116 = ((v_1115 and v_1115.Position) or nil)
    local v_1117 = {}
    local v_1118 = math.clamp((v_96.espRange or 350), 50, 4000)
    local v_1119 = 0
    for v_1120, v_1121 in pairs(v_84.esp) do
        if (not v_1120.Parent) then
            v_933(v_1120)
        elseif (v_1121.highlight and v_1121.highlight.Parent) then
            v_1119 += 1
        end
    end
    v_84.hlCount = v_1119
    local v_1122 = (((v_84.hasDrawing == true)) and ((v_96.drawEsp ~= false)))
    local v_1123
    v_1123 = function(v_1124, v_1125)
        local v_1126 = (((v_1125 and v_129(v_1125, v_1124))) or ((v_1124 and v_1124.Position)))
        return ((((v_1116 and v_1126)) and math.floor(((v_1126 - v_1116)).Magnitude)) or 0)
    end
    local v_1127
    v_1127 = function(v_1128, v_1129, v_1130, v_1131, v_1132)
        if ((not v_1129) or v_1117[v_1128]) then
            return
        end
        v_1117[v_1128] = true
        local v_1133 = v_84.esp[v_1128]
        local v_1134 = (v_1133 and ((((v_1122 and (v_1133.draw ~= nil))) or ((((not v_1122) and v_1133.billboard) and v_1133.billboard.Parent)))))
        if ((not v_1134) or (v_1133.kind ~= v_1130)) then
            v_933(v_1128)
            v_1133 = v_944(v_1128, v_1129, v_1130)
            v_84.esp[v_1128] = v_1133
            if ((not v_1122) and v_937[v_1130]) then
                v_926(v_1128, v_1133)
            end
        end
        v_1133.part = v_1129
        v_1133.model = v_1128
        v_1133.title = v_1131
        v_1133.hum = v_1132
        if ((v_1133.waBox and (not v_1133.extents)) and v_1128:IsA("Model")) then
            local v_1135, v_1136 = pcall(function()
                return v_1128:GetExtentsSize()
            end)
            v_1133.extents = (((((v_1135 and (typeof(v_1136) == "Vector3")) and (v_1136.Magnitude > 0.5))) and v_1136) or Vector3.new(3.5, 5.5, 2.5))
        end
        if v_1133.label then
            local v_1137 = (v_892[v_1130] or v_892.animal)
            local v_1138 = v_1123(v_1129, v_1128)
            local v_1139 = ((v_1132 and string.format("<b>%s</b>  <font color=\"%s\">%d hp</font>  <font color=\"#8c8f96\">%d studs</font>", tostring(v_1131), v_1137.text, math.floor(v_1132.Health), v_1138)) or string.format("<b>%s</b>  <font color=\"%s\">%d studs</font>", tostring(v_1131), v_1137.text, v_1138))
            if (v_1133.lastText ~= v_1139) then
                v_1133.lastText = v_1139
                v_1133.label.Text = v_1139
            end
        end
    end
    local v_1140
    v_1140 = function(v_1141)
        for v_1142, v_1143 in ipairs(v_121()) do
            if ((not v_1141) or v_1141[v_1143.kind]) then
                if ((v_1143.kind == "animal") and v_96.hideAnimalEsp) then
                    continue
                end
                for v_1144, v_1145 in ipairs(v_1143.folder:GetChildren()) do
                    local v_1146 = ((v_1145:IsA("Model") and v_1145) or nil)
                    if (v_1146 and (not v_1117[v_1146])) then
                        local v_1147 = v_84.targetPartOf(v_1146)
                        local v_1148 = v_1146:FindFirstChildOfClass("Humanoid")
                        if ((v_1147 and v_1148) and (v_1148.Health > 0)) then
                            local v_1149 = ((v_1146:GetAttribute("MonkName") and (("พระ (" .. (v_1146.Name .. ")")))) or v_1146.Name)
                            v_1127(v_1146, v_1147, v_1143.kind, v_1149, v_1148)
                        end
                    end
                end
            end
        end
        if ((not v_1141) or v_1141.boss) then
            local v_1150 = v_84.CollectionService
            if v_1150 then
                for v_1151, v_1152 in ipairs(v_1150:GetTagged("GiftBoss")) do
                    local v_1153 = ((v_1152:IsA("Model") and v_1152) or v_1152:FindFirstAncestorOfClass("Model"))
                    if (v_1153 and (not v_1117[v_1153])) then
                        local v_1154 = v_84.targetPartOf(v_1153)
                        local v_1155 = v_1153:FindFirstChildOfClass("Humanoid")
                        if ((v_1154 and v_1155) and (v_1155.Health > 0)) then
                            v_1127(v_1153, v_1154, "boss", v_1153.Name, v_1155)
                        end
                    end
                end
            end
            for v_1156, v_1157 in ipairs(workspace:GetChildren()) do
                if ((v_1157:IsA("Model") and (not v_1117[v_1157])) and (v_1157:GetAttribute("KongPhase") ~= nil)) then
                    local v_1158 = v_84.targetPartOf(v_1157)
                    local v_1159 = v_1157:FindFirstChildOfClass("Humanoid")
                    if ((v_1158 and v_1159) and (v_1159.Health > 0)) then
                        v_1127(v_1157, v_1158, "boss", v_1157.Name, v_1159)
                    end
                end
            end
        end
    end
    if v_96.chestEsp then
        pcall(v_84.scanWorldChests, false)
        pcall(v_84.updateDigMem)
        for v_1160, v_1161 in pairs(v_84.digMem) do
            if ((v_1161.site and v_1161.site.Parent) and v_84.isChestAvailable(v_1161.site, true)) then
                local v_1162 = (v_1161.site:FindFirstChild("Ground") or v_112(v_1161.site))
                if v_1162 then
                    v_1127(v_1161.site, v_1162, "chest", ("หีบสมบัติ" .. (((v_1161.tier and ((" Lv." .. v_1161.tier))) or ""))))
                end
            elseif (v_1161.pos and (not v_84.isPosOpened(v_1161.pos))) then
                if (not ((v_1161.anchor and v_1161.anchor.Parent))) then
                    local v_1163 = Instance.new("Part")
                    v_1163.Name = v_105.randomName("dig")
                    v_1163.Size = Vector3.new(1, 1, 1)
                    v_1163.Transparency = 1
                    v_1163.Anchored, v_1163.CanCollide, v_1163.CanQuery, v_1163.CanTouch = true, false, false, false
                    v_1163.Position = v_1161.pos
                    v_1163.Parent = (workspace.CurrentCamera or workspace)
                    v_1161.anchor = v_1163
                end
                v_1127(v_1161.anchor, v_1161.anchor, "chest", ("หีบสมบัติ" .. ((((v_1161.tier and ((" Lv." .. v_1161.tier))) or "")) .. " (ไกล)")))
            end
        end
        for v_1164, v_1165 in ipairs(v_84.getDigSites()) do
            if ((not v_1117[v_1165]) and v_84.isChestAvailable(v_1165, true)) then
                local v_1166 = (v_1165:FindFirstChild("Ground") or v_112(v_1165))
                if v_1166 then
                    local v_1167 = v_1058(v_1165)
                    v_1127(v_1165, v_1166, "chest", ("หีบสมบัติ" .. (((v_1167 and ((" Lv." .. v_1167))) or ""))))
                end
            end
        end
        local v_1168 = workspace:FindFirstChild("BanditDrops")
        if v_1168 then
            for v_1169, v_1170 in ipairs(v_1168:GetChildren()) do
                local v_1171 = v_112(v_1170)
                if (v_1171 and (not v_1117[v_1170])) then
                    v_1127(v_1170, v_1171, "chest", "สมบัติ")
                end
            end
        end
        local v_1172 = workspace:FindFirstChild("DigSites")
        local v_1173 = workspace:FindFirstChild("LocalDigSites")
        for v_1174 in pairs(v_982) do
            if ((not v_1174.Parent) or v_84.openedChests[v_1174]) then
                v_982[v_1174] = nil
            elseif (not v_1117[v_1174]) then
                local v_1175 = ((v_1174:IsA("BasePart") and v_1174:FindFirstAncestorOfClass("Model")) or nil)
                if (not ((v_1175 and ((v_1117[v_1175] or v_982[v_1175]))))) then
                    if v_84.isChestAvailable(v_1174, true) then
                        local v_1176 = v_112(v_1174)
                        if v_1176 then
                            local v_1177 = ((((v_1174.Name == "DigSite") or (v_1174:FindFirstChild("DigPrompt", true) ~= nil)) or (((v_1172 ~= nil) and v_1174:IsDescendantOf(v_1172)))) or (((v_1173 ~= nil) and v_1174:IsDescendantOf(v_1173))))
                            local v_1178 = ((v_1177 and v_1058(v_1174)) or nil)
                            v_1127(v_1174, v_1176, "chest", ((v_1177 and (("หีบสมบัติ" .. (((v_1178 and ((" Lv." .. v_1178))) or ""))))) or v_1174.Name))
                        end
                    end
                end
            end
        end
        local v_1179 = v_84.CollectionService
        if v_1179 then
            for v_1180, v_1181 in ipairs(v_1179:GetTagged("GiftBox")) do
                if (v_1181:IsDescendantOf(workspace) and (not v_1117[v_1181])) then
                    local v_1182 = (v_1181:FindFirstChildOfClass("ProximityPrompt") or v_1181:FindFirstChildWhichIsA("ProximityPrompt", true))
                    if (v_1182 and v_1182.Enabled) then
                        local v_1183 = v_112(v_1181)
                        if v_1183 then
                            v_1127(v_1181, v_1183, "chest", "กล่องของขวัญ")
                        end
                    end
                end
            end
        end
        local v_1184 = workspace:FindFirstChild("CubWildBody")
        if (v_1184 and (not v_1117[v_1184])) then
            local v_1185 = (v_1184:FindFirstChild("CubWildSpot") or v_1184)
            local v_1186 = (v_1185 and ((v_1185:FindFirstChild("CubWildPrompt") or v_1185:FindFirstChildWhichIsA("ProximityPrompt", true))))
            if (v_1186 and v_1186.Enabled) then
                local v_1187 = ((v_1185:IsA("BasePart") and v_1185) or v_112(v_1184))
                if v_1187 then
                    v_1127(v_1184, v_1187, "chest", "ลูกสัตว์ป่า (Cub)")
                end
            end
        end
    end
    if v_96.espOn then
        v_1140(nil)
    else
        if v_96.bossEsp then
            v_1140({ boss = true })
        end
        if v_96.ghostEsp then
            v_1140({ ghost = true })
        end
        if v_96.beastEsp then
            v_1140({ beast = true })
        end
        if v_96.animalEsp then
            v_1140({ animal = true })
        end
    end
    if v_96.monkEsp then
        if (not v_96.espOn) then
            v_1140({ bandit = true })
        end
        for v_1188, v_1189 in ipairs(v_84.collectMonks(true)) do
            if (not v_1117[v_1189.model]) then
                if (v_1189.isQuest or (not v_1189.hum)) then
                    v_1127(v_1189.model, v_1189.part, "bandit", "พระ (เรียนอาคม)")
                else
                    local v_1190 = ((v_1189.model:GetAttribute("MonkName") and (("พระ (" .. (v_1189.model.Name .. ")")))) or (("พระ • " .. v_1189.model.Name)))
                    v_1127(v_1189.model, v_1189.part, "bandit", v_1190, v_1189.hum)
                end
            end
        end
    end
    if v_96.friendEsp then
        for v_1191, v_1192 in ipairs(v_9:GetPlayers()) do
            if ((v_1192 ~= v_15) and v_1192.Character) then
                local v_1193 = v_1192.Character:FindFirstChild("HumanoidRootPart")
                local v_1194 = v_1192.Character:FindFirstChildOfClass("Humanoid")
                if (v_1193 and v_1194) then
                    v_1127(v_1192.Character, v_1193, "friend", v_1192.DisplayName, v_1194)
                end
            end
        end
    end
    if v_96.oreEsp then
        local v_1195 = ((v_96.lowLagMode and 20) or 50)
        local v_1196 = 0
        v_791(function(v_1197)
            if (v_1196 >= v_1195) then
                return
            end
            local v_1198 = v_811(v_1197)
            if v_1198 then
                local v_1199 = ((v_1116 and math.floor(((v_1198.Position - v_1116)).Magnitude)) or 0)
                if (v_1199 <= v_1118) then
                    v_1196 += 1
                    v_1127(v_1197, v_1198, "ore", v_1197.Name)
                end
            end
        end)
    end
    if v_96.treeEsp then
        local v_1200 = workspace:FindFirstChild("Map_Forest")
        if v_1200 then
            v_84.treePartCache = (v_84.treePartCache or setmetatable({}, { __mode = "k" }))
            local v_1201 = v_84.treePartCache
            local v_1202 = ((v_96.lowLagMode and 20) or 50)
            local v_1203 = 0
            for v_1204, v_1205 in ipairs({ "JungleForest", "ForestReplacements" }) do
                if (v_1203 >= v_1202) then
                    break
                end
                local v_1206 = v_1200:FindFirstChild(v_1205)
                if v_1206 then
                    for v_1207, v_1208 in ipairs(v_1206:GetChildren()) do
                        if (v_1203 >= v_1202) then
                            break
                        end
                        if v_1208:IsA("Model") then
                            local v_1209 = v_1201[v_1208]
                            if ((not v_1209) or (not v_1209.Parent)) then
                                v_1209 = (v_1208:FindFirstChild("Trunk_0", true) or v_1208:FindFirstChildWhichIsA("BasePart", true))
                                if v_1209 then
                                    v_1201[v_1208] = v_1209
                                end
                            end
                            if v_1209 then
                                local v_1210 = ((v_1116 and math.floor(((v_1209.Position - v_1116)).Magnitude)) or 0)
                                if (v_1210 <= v_1118) then
                                    v_1203 += 1
                                    v_1127(v_1208, v_1209, "tree", "ต้นไม้")
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    if v_96.homeEsp then
        for v_1211, v_1212 in pairs(v_1110) do
            local v_1213 = workspace:FindFirstChild(v_1211)
            if v_1213 then
                local v_1214 = v_112(v_1213)
                if v_1214 then
                    v_1127(v_1213, v_1214, "home", v_1212)
                end
            end
        end
        for v_1215, v_1216 in ipairs(v_1111) do
            local v_1217 = workspace:FindFirstChild(v_1216.folder)
            if v_1217 then
                for v_1218, v_1219 in ipairs(v_1217:GetChildren()) do
                    local v_1220 = v_112(v_1219)
                    if (v_1220 and (not v_1117[v_1219])) then
                        v_1127(v_1219, v_1220, "home", v_1216.label)
                    end
                end
            end
        end
        local v_1221 = { workspace, workspace:FindFirstChild("Map_Forest") }
        for v_1222, v_1223 in ipairs(v_1221) do
            if v_1223 then
                for v_1224, v_1225 in ipairs(v_1223:GetChildren()) do
                    local v_1226 = string.lower(v_1225.Name)
                    if ((not v_1117[v_1225]) and ((string.find(v_1226, "merchant", 1, true) or string.find(v_1225.Name, "พ่อค้า", 1, true)))) then
                        local v_1227 = v_112(v_1225)
                        if v_1227 then
                            v_1127(v_1225, v_1227, "merchant", "พ่อค้า")
                        end
                    end
                end
            end
        end
    end
    for v_1228 in pairs(v_84.esp) do
        if ((not v_1117[v_1228]) or (not v_1228.Parent)) then
            v_933(v_1228)
        end
    end
end
local v_1229 = {}
local v_1230 = false
local v_1231
v_1231 = function()
    for v_1232, v_1233 in ipairs(v_1229) do
        pcall(function()
            v_1233:Disconnect()
        end)
    end
    v_1229 = {}
end
local v_1234
v_1234 = function()
    if v_1230 then
        return
    end
    v_1230 = true
    pcall(function()
        v_13.Ambient = Color3.fromRGB(215, 215, 215)
        v_13.OutdoorAmbient = Color3.fromRGB(215, 215, 215)
        v_13.Brightness = 4
        v_13.FogEnd = 1000000
        v_13.GlobalShadows = false
        v_13.ExposureCompensation = 0.8
        v_13.EnvironmentDiffuseScale = 1
        v_13.EnvironmentSpecularScale = 1
    end)
    local v_1235 = v_13:FindFirstChildOfClass("Atmosphere")
    if v_1235 then
        pcall(function()
            v_1235.Density = 0
            v_1235.Haze = 0
            v_1235.Glare = 0
        end)
    end
    v_39.enabled = (v_39.enabled or {})
    for v_1236, v_1237 in ipairs(v_13:GetChildren()) do
        if v_1237:IsA("ColorCorrectionEffect") then
            if (v_39.enabled[v_1237] == nil) then
                v_39.enabled[v_1237] = v_1237.Enabled
            end
            pcall(function()
                v_1237.Enabled = false
            end)
        end
    end
    v_1230 = false
end
local v_1238 = false
local v_1239
v_1239 = function()
    if (v_1238 or (not v_96.clockLock)) then
        return
    end
    v_1238 = true
    pcall(function()
        v_13.ClockTime = v_96.clockHour
    end)
    v_1238 = false
end
local v_1240
local v_1241
v_1241 = function()
    v_27(v_39)
    if v_96.fullbright then
        v_1234()
    end
    if v_96.clockLock then
        v_1239()
    end
    if (v_96.fullbright or v_96.clockLock) then
        v_1240()
    else
        v_1231()
    end
end
local v_1242
v_1242 = function(v_1243)
    v_96.fullbright = v_1243
    v_1241()
end
local v_1244
v_1244 = function(v_1245)
    v_96.clockLock = v_1245
    v_1241()
end
v_1240 = function()
    v_1231()
    local v_1246
    v_1246 = function(v_1247, v_1248, v_1249)
        local v_1250, v_1251 = pcall(function()
            return v_1247:GetPropertyChangedSignal(v_1248):Connect(v_1249)
        end)
        if (v_1250 and v_1251) then
            table.insert(v_1229, v_1251)
        end
    end
    local v_1252
    v_1252 = function()
        if v_96.fullbright then
            v_1234()
        end
        v_1239()
    end
    for v_1253, v_1254 in ipairs(v_17) do
        v_1246(v_13, v_1254, v_1252)
    end
    local v_1255 = v_13:FindFirstChildOfClass("Atmosphere")
    if v_1255 then
        v_1246(v_1255, "Density", v_1252)
        v_1246(v_1255, "Haze", v_1252)
        v_1246(v_1255, "Glare", v_1252)
    end
    for v_1256, v_1257 in ipairs(v_13:GetChildren()) do
        if v_1257:IsA("ColorCorrectionEffect") then
            v_1246(v_1257, "Enabled", v_1252)
        end
    end
end
local v_1258 = {}
local v_1259
v_1259 = function(v_1260)
    for v_1261, v_1262 in ipairs(v_1258) do
        pcall(function()
            v_1262:Disconnect()
        end)
    end
    v_1258 = {}
    local v_1263 = v_84.hooks
    local v_1264 = v_1263.hungerOrig
    if (not v_1264) then
        v_1264 = {}
        v_1263.hungerOrig = v_1264
    end
    local v_1265 = (v_70 and v_70:FindFirstChild("Player"))
    local v_1266 = (v_1265 and v_1265:FindFirstChild("HungerConfig"))
    local v_1267, v_1268 = false, nil
    if v_1266 then
        v_1267, v_1268 = pcall(require, v_1266)
    end
    if (not ((v_1267 and (type(v_1268) == "table")))) then
        v_1268 = nil
    end
    local v_1269
    v_1269 = function()
        local v_1270, v_1271 = pcall(function()
            return game:GetService("SoundService")
        end)
        if (v_1270 and v_1271) then
            for v_1272, v_1273 in ipairs({ "HungerGrowl1", "HungerGrowl2" }) do
                local v_1274 = v_1271:FindFirstChild(v_1273)
                if (v_1274 and v_1274:IsA("Sound")) then
                    pcall(function()
                        v_1274:Stop()
                    end)
                end
            end
        end
        local v_1275 = v_15:FindFirstChild("PlayerGui")
        local v_1276 = (v_1275 and v_1275:FindFirstChild("HUD"))
        local v_1277 = (v_1276 and v_1276:FindFirstChild("Container"))
        local v_1278 = ((v_1277 and v_1277:FindFirstChild("Stomach")) and v_1277.Stomach:FindFirstChild("Body"))
        if (not v_1278) then
            return
        end
        local v_1279 = v_1278:FindFirstChild("Level")
        local v_1280 = (v_1279 and v_1279:FindFirstChild("Fill"))
        local v_1281 = v_1278:FindFirstChild("Outline")
        local v_1282 = v_1278:FindFirstChild("Back")
        local v_1283 = v_1278:FindFirstChild("Glow")
        local v_1284 = Color3.fromRGB(112, 196, 112)
        if (v_1280 and v_1280:IsA("ImageLabel")) then
            v_1280.ImageColor3 = v_1284
            v_1280.ImageTransparency = 0
        end
        if (v_1281 and v_1281:IsA("ImageLabel")) then
            v_1281.ImageColor3 = v_1284
            v_1281.ImageTransparency = 0
        end
        if (v_1282 and v_1282:IsA("ImageLabel")) then
            v_1282.ImageColor3 = Color3.fromRGB(30, 33, 40)
        end
        if (v_1283 and v_1283:IsA("GuiObject")) then
            v_1283.Visible = true
        end
        if (v_1279 and v_1279:IsA("GuiObject")) then
            pcall(function()
                game:GetService("TweenService"):Create(v_1279, TweenInfo.new(0.05), { Size = UDim2.fromScale(1, 0.796875) }):Play()
            end)
        end
    end
    local v_1285
    v_1285 = function()
        if (type(getconnections) == "function") then
            pcall(function()
                for v_1286, v_1287 in ipairs(getconnections(v_15:GetAttributeChangedSignal("Hunger"))) do
                    if v_1287.Function then
                        pcall(v_1287.Function)
                    end
                end
            end)
        end
        if v_1260 then
            task.defer(v_1269)
        end
    end
    if (not v_1260) then
        if (v_1263.hungerHooked and v_1268) then
            for v_1288, v_1289 in pairs(v_1264) do
                if ((type(restorefunction) == "function") and (type(v_1289) == "function")) then
                    pcall(restorefunction, v_1289)
                end
                pcall(rawset, v_1268, v_1288, v_1289)
            end
            v_1263.hungerHooked = false
        end
        if v_84.syncNamecallHook then
            pcall(v_84.syncNamecallHook)
        end
        v_1285()
        return
    end
    if (v_1268 and (not v_1263.hungerHooked)) then
        local v_1291 = ((((type(newcclosure) == "function") and newcclosure)) or function(v_1290)
            return v_1290
        end)
        local v_1292 = (tonumber(v_1268.BuffStaminaRegenMult) or 1.2)
        local v_1293 = (tonumber(v_1268.BuffSanityDrainMult) or 0.8)
        local v_1294 = { IsStarving = v_1291(function()
            return false
        end), WellFed = v_1291(function()
            return true
        end), StaminaRegen = v_1291(function()
            return v_1292
        end), StaminaDrain = v_1291(function()
            return 1
        end), SanityDrain = v_1291(function()
            return v_1293
        end) }
        for v_1295, v_1296 in pairs(v_1294) do
            local v_1297 = rawget(v_1268, v_1295)
            if (type(v_1297) == "function") then
                if (v_1264[v_1295] == nil) then
                    v_1264[v_1295] = v_1297
                end
                if (type(hookfunction) == "function") then
                    pcall(hookfunction, v_1297, v_1296)
                end
                pcall(rawset, v_1268, v_1295, v_1296)
            end
        end
        v_1263.hungerHooked = true
    end
    if v_84.syncNamecallHook then
        pcall(v_84.syncNamecallHook)
    end
    table.insert(v_1258, v_15:GetAttributeChangedSignal("Hunger"):Connect(function()
        if v_96.infFood then
            task.defer(v_1269)
        end
    end))
    local v_1298, v_1299 = pcall(function()
        return game:GetService("SoundService")
    end)
    if (v_1298 and v_1299) then
        for v_1300, v_1301 in ipairs({ "HungerGrowl1", "HungerGrowl2" }) do
            local v_1302 = v_1299:FindFirstChild(v_1301)
            if (v_1302 and v_1302:IsA("Sound")) then
                table.insert(v_1258, v_1302.Played:Connect(function()
                    if v_96.infFood then
                        pcall(function()
                            v_1302:Stop()
                        end)
                    end
                end))
            end
        end
    end
    v_1285()
end
local v_1303 = false
local v_1304
v_1304 = function(v_1305)
    local v_1306 = (v_1305:GetAttribute("MaxSanity") or 100)
    local v_1307 = v_1305:GetAttribute("Sanity")
    if ((type(v_1307) ~= "number") or (v_1306 <= 0)) then
        return 0
    end
    local v_1308 = math.clamp((((0.25 - (v_1307 / v_1306))) / 0.25), 0, 1)
    return ((v_1308 * v_1308) * ((3 - (v_1308 * 2))))
end
do
    local v_1309 = (v_70 and v_70:FindFirstChild("Player"))
    local v_1310 = (v_1309 and v_1309:FindFirstChild("SanityModifiers"))
    if v_1310 then
        local v_1311, v_1312 = pcall(require, v_1310)
        if (v_1311 and (type(v_1312) == "table")) then
            v_1312.Intensity = v_1304
            pcall(function()
                v_16.__forestSanityOrig = nil
            end)
        end
    end
end
local v_1313
v_1313 = function(v_1314)
    local v_1315 = v_15:FindFirstChild("PlayerGui")
    local v_1316 = (v_1315 and v_1315:FindFirstChild("SanityOverlay"))
    if v_1316 then
        pcall(function()
            v_1316.Enabled = (not v_1314)
        end)
    end
    local v_1317 = v_13:FindFirstChild("SanityColor")
    if v_1317 then
        pcall(function()
            v_1317.Enabled = (not v_1314)
        end)
    end
end
local v_1318
v_1318 = function(v_1319, v_1320)
    for v_1321, v_1322 in ipairs((v_84.sanityConns or {})) do
        pcall(function()
            v_1322:Disconnect()
        end)
    end
    v_84.sanityConns = {}
    if (not v_1319) then
        v_1313(false)
        if v_1303 then
            local v_1323 = (v_70 and v_70:FindFirstChild("Player"))
            local v_1324 = (v_1323 and v_1323:FindFirstChild("SanityModifiers"))
            if v_1324 then
                local v_1325, v_1326 = pcall(require, v_1324)
                if (v_1325 and (type(v_1326) == "table")) then
                    v_1326.Intensity = v_1304
                end
            end
            v_1303 = false
        end
        return
    end
    local v_1327 = math.clamp((tonumber(v_1320) or 100), 0, 100)
    local v_1328
    v_1328 = function()
        local v_1329 = (v_15:GetAttribute("MaxSanity") or 100)
        local v_1330 = math.clamp(v_1327, 0, v_1329)
        local v_1331 = v_15:GetAttribute("Sanity")
        if ((type(v_1331) ~= "number") or (math.abs((v_1331 - v_1330)) > 0.5)) then
            pcall(function()
                v_15:SetAttribute("Sanity", v_1330)
            end)
        end
    end
    table.insert(v_84.sanityConns, v_15:GetAttributeChangedSignal("Sanity"):Connect(v_1328))
    table.insert(v_84.sanityConns, v_15:GetAttributeChangedSignal("MaxSanity"):Connect(v_1328))
    if (not v_1303) then
        local v_1332 = (v_70 and v_70:FindFirstChild("Player"))
        local v_1333 = (v_1332 and v_1332:FindFirstChild("SanityModifiers"))
        if v_1333 then
            local v_1334, v_1335 = pcall(require, v_1333)
            if (v_1334 and (type(v_1335) == "table")) then
                v_1335.Intensity = function()
                    return 0
                end
                v_1303 = true
            end
        end
    end
    v_1313((v_1327 >= 99))
    v_1328()
end
local v_1336
v_1336 = function()
    if v_84.hooks.drain then
        return true
    end
    local v_1337 = (v_70 and v_70:FindFirstChild("Player"))
    if ((not v_1337) or (type(hookfunction) ~= "function")) then
        return false
    end
    local v_1339 = ((((type(newcclosure) == "function") and newcclosure)) or function(v_1338)
        return v_1338
    end)
    local v_1340 = 0
    for v_1341, v_1342 in ipairs({ "SanityModifiers", "HungerConfig" }) do
        local v_1343 = v_1337:FindFirstChild(v_1342)
        if v_1343 then
            local v_1344, v_1345 = pcall(require, v_1343)
            if (v_1344 and (type(v_1345) == "table")) then
                if (type(v_1345.StaminaDrain) == "function") then
                    local v_1346 = pcall(hookfunction, v_1345.StaminaDrain, v_1339(function()
                        return 0
                    end))
                    if v_1346 then
                        v_84.hooks.drain = true
                        v_1340 += 1
                    end
                end
                if (v_1342 == "SanityModifiers") then
                    if (type(v_1345.StaminaRegen) == "function") then
                        pcall(hookfunction, v_1345.StaminaRegen, v_1339(function()
                            return 1.25
                        end))
                    end
                    if (type(v_1345.SprintSpeed) == "function") then
                        pcall(hookfunction, v_1345.SprintSpeed, v_1339(function()
                            return 1.25
                        end))
                    end
                end
            end
        end
    end
    return (v_1340 > 0)
end
local v_1347
v_1347 = function(v_1348)
    if v_84.charConnections then
        for v_1349, v_1350 in ipairs(v_84.charConnections) do
            pcall(function()
                v_1350:Disconnect()
            end)
        end
    end
    v_84.charConnections = {}
    v_84.char = v_1348
    v_84.hum = v_1348:WaitForChild("Humanoid", 10)
    v_84.hrp = v_1348:WaitForChild("HumanoidRootPart", 10)
    v_423()
    v_297()
    if ((v_84.hum and (v_84.hum.MaxHealth > 0)) and (v_84.hum.MaxHealth <= 1000)) then
        v_84.baseMaxHealth = v_84.hum.MaxHealth
    end
    local v_1351 = v_84.hum
    if (v_1351 and v_96.bypassFall) then
        pcall(function()
            v_1351:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        end)
    end
    if v_1351 then
        local v_1352 = 0
        table.insert(v_84.charConnections, v_1351:GetPropertyChangedSignal("Jump"):Connect(function()
            if ((not v_84.running) or (not v_96.infJump)) then
                return
            end
            if (v_1351.Jump and (v_1351.Health > 0)) then
                local v_1353 = os.clock()
                if ((v_1353 - v_1352) < 0.14) then
                    return
                end
                local v_1354 = v_1351:GetState()
                if (((v_1354 == Enum.HumanoidStateType.Freefall) or (v_1354 == Enum.HumanoidStateType.FallingDown)) or (v_1354 == Enum.HumanoidStateType.Jumping)) then
                    v_1352 = v_1353
                    local v_1355 = (v_84.hrp or v_1348:FindFirstChild("HumanoidRootPart"))
                    pcall(function()
                        v_1351:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
                    end)
                    if v_1355 then
                        local v_1356 = v_1355.AssemblyLinearVelocity
                        v_1355.AssemblyLinearVelocity = Vector3.new(v_1356.X, math.max(v_1356.Y, (v_96.jumpPower or 52)), v_1356.Z)
                    end
                    pcall(function()
                        v_1351:ChangeState(Enum.HumanoidStateType.Jumping)
                    end)
                end
            end
        end))
        table.insert(v_84.charConnections, v_1351.HealthChanged:Connect(function(v_1357)
            local v_1358 = (v_84.baseMaxHealth or 100)
            if (v_1357 <= (v_1358 + 1)) then
                if ((v_498() and v_84.lastRealHp) and (v_1357 < (v_84.lastRealHp - 0.5))) then
                    v_84.farmHitAt = os.clock()
                end
                v_84.lastRealHp = v_1357
            end
        end))
        table.insert(v_84.charConnections, v_1351.Died:Connect(function()
            v_84.lastDeathAt = os.clock()
            v_84.farmHitAt = os.clock()
            v_423()
            local v_1359 = (os.clock() < ((v_84.godGraceUntil or 0)))
            local v_1360 = ((v_96.godMode or v_96.ghostWard) or ((v_96.farmGod and ((v_498() or v_1359)))))
            if (not v_1360) then
                return
            end
            local v_1361 = v_1351.Parent
            if (not v_1361) then
                return
            end
            pcall(function()
                v_1361:SetAttribute("Ragdolled", false)
            end)
            pcall(function()
                v_1351:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
                v_1351:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            end)
            v_99("death · cleared ragdoll state")
        end))
    end
    local v_1362
    v_1362 = function(v_1363)
        if (not v_1363:IsA("Tool")) then
            return
        end
        if (not v_1363:FindFirstChild("GunClient")) then
            return
        end
        table.insert(v_84.charConnections, v_1363.Activated:Connect(function()
            v_84.playerFiring = os.clock()
        end))
    end
    for v_1364, v_1365 in ipairs(v_1348:GetChildren()) do
        v_1362(v_1365)
    end
    table.insert(v_84.charConnections, v_1348.ChildAdded:Connect(v_1362))
    if (v_96.dashNoCooldown and v_88.setDashNoCooldown) then
        task.spawn(function()
            local v_1366 = v_1348:WaitForChild("Movement", 5)
            if v_1366 then
                v_1366:WaitForChild("Dash", 5)
            end
            task.wait(0.15)
            if (((v_84.running and v_96.dashNoCooldown) and (v_15.Character == v_1348)) and v_88.setDashNoCooldown) then
                pcall(v_88.setDashNoCooldown, true)
            end
        end)
    end
end
table.insert(v_84.connections, v_15.CharacterAdded:Connect(v_1347))
if v_15.Character then
    task.spawn(v_1347, v_15.Character)
end
local v_1367 = ((v_70 and v_70:FindFirstChild("Items")) and v_70.Items:FindFirstChild("BandageSelfHeal"))
local v_1368 = (v_72 and v_72:FindFirstChild("SwordBlock"))
local v_1369 = 0
local v_1370 = false
local v_1371
v_1371 = function(v_1372, v_1373)
    if (not v_1372) then
        return
    end
    if v_1373 then
        if (v_84.touchDisabledChar == v_1372) then
            return
        end
        v_84.touchDisabledChar = v_1372
        v_84.touchOriginal = {}
        for v_1374, v_1375 in ipairs(v_1372:GetDescendants()) do
            if (v_1375:IsA("BasePart") and (v_1375.Name ~= "HumanoidRootPart")) then
                v_84.touchOriginal[v_1375] = v_1375.CanTouch
                if v_1375.CanTouch then
                    pcall(function()
                        v_1375.CanTouch = false
                    end)
                end
            end
        end
    elseif v_84.touchOriginal then
        for v_1376, v_1377 in pairs(v_84.touchOriginal) do
            if ((v_1376 and v_1376.Parent) and v_1377) then
                pcall(function()
                    v_1376.CanTouch = true
                end)
            end
        end
        v_84.touchOriginal = nil
        v_84.touchDisabledChar = nil
    end
end
table.insert(v_84.connections, v_10.Stepped:Connect(function()
    if (not v_84.running) then
        return
    end
    local v_1378 = v_15.Character
    local v_1379 = v_84.hum
    local v_1380 = v_84.hrp
    if ((((not v_1378) or (not v_1379)) or (not v_1379.Parent)) or (v_1379.Parent ~= v_1378)) then
        v_1379 = (v_1378 and v_1378:FindFirstChildOfClass("Humanoid"))
    end
    if ((((not v_1378) or (not v_1380)) or (not v_1380.Parent)) or (v_1380.Parent ~= v_1378)) then
        v_1380 = (v_1378 and v_1378:FindFirstChild("HumanoidRootPart"))
    end
    if ((not v_1379) or (not v_1380)) then
        return
    end
    v_84.char, v_84.hum, v_84.hrp = v_1378, v_1379, v_1380
    if (v_84.travelPose and ((os.clock() - ((v_84.poseTick or 0))) > 0.12)) then
        v_84.poseTick = os.clock()
        if (v_84.travelPose == "Sit") then
            if (not v_1379.Sit) then
                pcall(function()
                    v_1379.Sit = true
                end)
            end
        elseif v_293[v_84.travelPose] then
            pcall(function()
                v_1379:ChangeState(v_293[v_84.travelPose])
            end)
        end
    end
    if ((v_96.noclip or v_84.travelNoclip) or v_84.farmNoclipOwned) then
        local v_1381 = os.clock()
        local v_1382 = v_84.noclipParts
        if (((v_84.noclipChar ~= v_1378) or (not v_1382)) or (v_1381 >= ((v_84.noclipRescanAt or 0)))) then
            v_84.noclipChar = v_1378
            v_84.noclipRescanAt = (v_1381 + 0.35)
            local v_1383 = {}
            for v_1384, v_1385 in ipairs(v_1378:GetDescendants()) do
                if v_1385:IsA("BasePart") then
                    v_1383[((#v_1383) + 1)] = v_1385
                end
            end
            v_84.noclipParts = v_1383
            v_1382 = v_1383
        end
        for v_1386, v_1387 in ipairs(v_1382) do
            if v_1387.Parent then
                if (v_84.collideOriginal[v_1387] == nil) then
                    v_84.collideOriginal[v_1387] = v_1387.CanCollide
                end
                if v_1387.CanCollide then
                    v_1387.CanCollide = false
                end
            end
        end
        v_84.noclipActive = true
    elseif v_84.noclipActive then
        v_84.noclipActive = false
        v_84.noclipParts = nil
        v_84.noclipChar = nil
        v_84.noclipRescanAt = 0
        for v_1388, v_1389 in pairs(v_84.collideOriginal) do
            if (v_1389 and v_1388.Parent) then
                pcall(function()
                    v_1388.CanCollide = true
                end)
            end
        end
        v_84.collideOriginal = {}
    end
    local v_1390 = ((v_96.speedBoost and 36) or ((((v_96.walkSpeed > 16) and v_96.walkSpeed) or 16)))
    if (v_1390 > 16) then
        v_84.wasSpeedBoosted = true
        if (v_1379.WalkSpeed ~= v_1390) then
            v_1379.WalkSpeed = v_1390
        end
    elseif v_84.wasSpeedBoosted then
        v_84.wasSpeedBoosted = false
        v_1379.WalkSpeed = 16
    end
    if (v_96.jumpPower > 50) then
        if (v_1379.JumpPower ~= v_96.jumpPower) then
            v_1379.UseJumpPower = true
            v_1379.JumpPower = v_96.jumpPower
        end
    end
    local v_1391 = os.clock()
    local v_1392 = (v_96.godMode or ((v_96.farmGod and ((v_498() or (v_1391 < ((v_84.godGraceUntil or 0))))))))
    if v_1392 then
        v_1371(v_1378, true)
    elseif v_84.touchDisabledChar then
        v_1371(v_1378, false)
    end
    if (((v_96.bypassFall and (v_1379.Health > 0)) and (not v_84.travelPose)) and (not v_1379.Sit)) then
        local v_1393 = v_1379:GetState()
        if (v_1393 == Enum.HumanoidStateType.Freefall) then
            local v_1394 = v_1380.AssemblyLinearVelocity
            if (v_1394.Y < (-34)) then
                local v_1395 = v_84.fallRayParams
                if (not v_1395) then
                    v_1395 = RaycastParams.new()
                    v_1395.FilterType = Enum.RaycastFilterType.Exclude
                    v_84.fallRayParams = v_1395
                end
                if (v_84.fallRayChar ~= v_1378) then
                    v_84.fallRayChar = v_1378
                    v_1395.FilterDescendantsInstances = { v_1378 }
                end
                local v_1396 = workspace:Raycast(v_1380.Position, Vector3.new(0, (-24), 0), v_1395)
                if (v_1396 or (v_1394.Y < (-44))) then
                    v_1380.AssemblyLinearVelocity = Vector3.new(v_1394.X, (-22), v_1394.Z)
                    pcall(function()
                        v_1379:ChangeState(Enum.HumanoidStateType.GettingUp)
                    end)
                end
            end
        end
    end
    if ((v_1391 - ((v_84.stepSlowAt or 0))) >= 0.22) then
        v_84.stepSlowAt = v_1391
        if ((((v_96.autoBandage or v_1392)) and v_1367) and (v_1379.Health > 0)) then
            local v_1397 = math.max((v_1379.MaxHealth or 0), (v_84.baseMaxHealth or 100))
            if ((v_1379.Health < (v_1397 * 0.85)) and ((v_1391 - v_1369) > 1.0)) then
                local v_1398 = (tonumber(v_15:GetAttribute("BandageHealEnd")) or 0)
                if (workspace:GetServerTimeNow() >= v_1398) then
                    v_1369 = v_1391
                    pcall(function()
                        v_1367:FireServer()
                    end)
                end
            end
        end
        if (((v_96.ghostWard or v_1392)) and (v_1379.Health > 0)) then
            local v_1399 = v_1379:GetState()
            if (((v_1378:GetAttribute("Ragdolled") == true) or (v_1399 == Enum.HumanoidStateType.Ragdoll)) or (v_1399 == Enum.HumanoidStateType.FallingDown)) then
                if ((v_1391 - ((v_84.lastRagdollClear or 0))) > 0.12) then
                    v_84.lastRagdollClear = v_1391
                    pcall(function()
                        v_1378:SetAttribute("Ragdolled", false)
                    end)
                    pcall(function()
                        v_1379:ChangeState(Enum.HumanoidStateType.GettingUp)
                    end)
                end
            end
        end
        if v_96.infStamina then
            if (v_15:GetAttribute("PerkStaminaDrainMultiplier") ~= 0) then
                v_15:SetAttribute("PerkStaminaDrainMultiplier", 0)
            end
            if (v_15:GetAttribute("SprintExhausted") ~= false) then
                v_15:SetAttribute("SprintExhausted", false)
            end
            if (v_1380:GetAttribute("CanSprint") ~= true) then
                v_1380:SetAttribute("CanSprint", true)
            end
            if (v_1380:GetAttribute("ForceStopSprint") ~= false) then
                v_1380:SetAttribute("ForceStopSprint", false)
            end
        end
        if v_96.sanityLock then
            local v_1400 = (v_15:GetAttribute("MaxSanity") or 100)
            local v_1401 = math.clamp((v_96.sanityValue or 100), 0, v_1400)
            local v_1402 = v_15:GetAttribute("Sanity")
            if ((type(v_1402) ~= "number") or (math.abs((v_1402 - v_1401)) > 0.5)) then
                v_15:SetAttribute("Sanity", v_1401)
            end
        end
    end
    if (((v_96.fullbright or v_96.clockLock)) and ((v_1391 - ((v_84.lastLight or 0))) >= 3)) then
        v_84.lastLight = v_1391
        if v_96.fullbright then
            v_1234()
        end
        v_1239()
    end
end))
table.insert(v_84.connections, v_10.RenderStepped:Connect(function()
    if ((not v_84.running) or (not v_96.speedBoost)) then
        return
    end
    local v_1403 = (v_84.hum or ((v_15.Character and v_15.Character:FindFirstChildOfClass("Humanoid"))))
    if (((v_1403 and v_1403.Parent) and (v_1403.Health > 0)) and (v_1403.WalkSpeed ~= 36)) then
        v_1403.WalkSpeed = 36
    end
end))
task.spawn(function()
    while v_84.running do
        if v_893() then
            pcall(v_1113)
            local v_1404 = ((v_84.hasDrawing == true) and (v_96.drawEsp ~= false))
            task.wait(((v_1404 and (((v_96.lowLagMode and 0.30) or 0.20))) or (((v_96.lowLagMode and 0.65) or 0.45))))
        else
            if next(v_84.esp) then
                pcall(v_921)
            end
            task.wait(0.8)
        end
    end
end)
table.insert(v_84.connections, v_11.JumpRequest:Connect(function()
    if ((not v_84.running) or (not v_96.infJump)) then
        return
    end
    local v_1405 = v_15.Character
    local v_1406 = (v_84.hum or ((v_1405 and v_1405:FindFirstChildOfClass("Humanoid"))))
    local v_1407 = (v_84.hrp or ((v_1405 and v_1405:FindFirstChild("HumanoidRootPart"))))
    if (v_1406 and (v_1406.Health > 0)) then
        pcall(function()
            v_1406:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
        end)
        if v_1407 then
            local v_1408 = v_1407.AssemblyLinearVelocity
            v_1407.AssemblyLinearVelocity = Vector3.new(v_1408.X, math.max(v_1408.Y, (v_96.jumpPower or 52)), v_1408.Z)
        end
        pcall(function()
            v_1406:ChangeState(Enum.HumanoidStateType.Jumping)
        end)
    end
end))
;(function()
    local v_1409 = (v_70 and v_70:FindFirstChild("Crafting"))
    local v_1410 = (v_1409 and v_1409:FindFirstChild("Remotes"))
    local v_1411 = (v_1410 and v_1410:FindFirstChild("TableCraft"))
    local v_1412 = v_12:FindFirstChild("FireLightingEvent")
    local v_1413 = (v_70 and v_70:FindFirstChild("World"))
    local v_1414 = (v_1413 and v_1413:FindFirstChild("ExitVote"))
    if (v_1414 and v_1414:IsA("RemoteEvent")) then
        table.insert(v_84.connections, v_1414.OnClientEvent:Connect(function(v_1415, v_1416)
            if ((v_1415 == "State") and (type(v_1416) == "table")) then
                v_84.exitVoteState = v_1416
                v_84.exitVoteAt = os.clock()
            end
        end))
    end
    local v_1417 = nil
    do
        local v_1418 = (v_1413 and v_1413:FindFirstChild("WorldConfig"))
        if v_1418 then
            local v_1419, v_1420 = pcall(require, v_1418)
            if (v_1419 and (type(v_1420) == "table")) then
                v_1417 = v_1420
            end
        end
    end
    local v_1421 = nil
    do
        local v_1422 = (v_1409 and v_1409:FindFirstChild("CraftRecipes"))
        if v_1422 then
            local v_1423, v_1424 = pcall(require, v_1422)
            if (v_1423 and (type(v_1424) == "table")) then
                v_1421 = v_1424
            end
        end
    end
    local v_1425
    v_1425 = function(v_1426, v_1427)
        local v_1428 = v_15:GetAttribute(v_1426)
        if (type(v_1428) == "number") then
            return v_1428
        end
        return (v_1427 or 0)
    end
    local v_1429
    v_1429 = function()
        if ((v_1417 and (type(v_1417.Now) == "function")) and v_1413) then
            local v_1430, v_1431 = pcall(v_1417.Now, v_1413)
            if (v_1430 and (type(v_1431) == "number")) then
                return v_1431
            end
        end
        return (v_13.ClockTime or 12)
    end
    local v_1432
    v_1432 = function()
        return ((v_1413 and ((tonumber(v_1413:GetAttribute("WorldDay")) or 0))) or 0)
    end
    local v_1433
    v_1433 = function(v_1434)
        return ((v_1434 >= 6) and (v_1434 < 18))
    end
    local v_1435
    v_1435 = function(v_1436, v_1437)
        if (not v_1436) then
            return nil
        end
        for v_1438, v_1439 in ipairs(v_1436:GetDescendants()) do
            if (v_1439:IsA("ProximityPrompt") and (v_1439.Name == v_1437)) then
                return v_1439
            end
        end
        return nil
    end
    local v_1440
    v_1440 = function(v_1441)
        if (not v_1441) then
            return false
        end
        local v_1442 = pcall(v_84.firePromptZero, v_1441, 1, true)
        return v_1442
    end
    local v_1443
    v_1443 = function()
        return workspace:FindFirstChild("UpTreeFireBox")
    end
    local v_1444
    v_1444 = function()
        local v_1445 = v_1443()
        if (not v_1445) then
            return nil
        end
        return (v_1445:FindFirstChild("FireBox_Wood", true) or v_112(v_1445))
    end
    local v_1446
    v_1446 = function(v_1447)
        local v_1448 = v_1444()
        if (not v_1448) then
            return false
        end
        if (((v_1447.Position - v_1448.Position)).Magnitude > 6) then
            v_84.sitWarpOnce(v_1447, (v_1448.Position + Vector3.new(4, 2.5, 0)), v_1448.Position, 0.25)
        end
        return true
    end
    local v_1449
    v_1449 = function(v_1450, v_1451)
        local v_1452 = v_1443()
        local v_1453 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
        if ((not v_1452) or (not v_1453)) then
            return 0
        end
        v_1446(v_1453)
        local v_1454 = math.clamp((v_1451 or 0.995), 0.05, 0.995)
        local v_1455 = 0
        for v_1456 = 1, ((v_1450 or 12)), 1 do
            local v_1457 = (tonumber(v_1452:GetAttribute("Fuel")) or 0)
            if (v_1457 >= v_1454) then
                break
            end
            if (v_1425("Wood") <= 0) then
                break
            end
            local v_1458 = v_1435(v_1452, "AddWoodPrompt")
            if ((not v_1458) or (not v_1458.Enabled)) then
                local v_1459 = v_1444()
                if v_1459 then
                    v_84.sitWarpOnce(v_1453, (v_1459.Position + Vector3.new(4, 2.5, 0)), v_1459.Position, 0.2)
                end
                v_1458 = v_1435(v_1452, "AddWoodPrompt")
            end
            if (v_1458 and v_1458.Enabled) then
                v_1440(v_1458)
                v_1455 += 1
                task.wait(1.05)
            else
                task.wait(0.25)
            end
        end
        return v_1455
    end
    v_88.fireMinigameGui = function()
        local v_1460 = v_15:FindFirstChild("PlayerGui")
        return ((v_1460 and v_1460:FindFirstChild("FireMinigame")) or nil)
    end
    v_88.fireMinigameActive = function()
        if v_88.fireMinigameGui() then
            return true
        end
        local v_1461 = v_15.Character
        if (v_1461 and (v_1461:GetAttribute("InFireLighting") == true)) then
            return true
        end
        return (v_15:GetAttribute("InFireLighting") == true)
    end
    v_88.fireMinigameHit = function(v_1462)
        if ((not v_1412) or (not v_88.fireMinigameActive())) then
            return false
        end
        local v_1463 = os.clock()
        if ((v_1463 - ((v_84.lastFireHit or 0))) < ((v_1462 or 0.035))) then
            return false
        end
        v_84.lastFireHit = v_1463
        pcall(function()
            v_1412:FireServer("Hit")
        end)
        return true
    end
    v_88.fireMinigameTick = function()
        return v_88.fireMinigameHit(0.03)
    end
    task.spawn(function()
        local v_1464 = 0
        while v_84.running do
            task.wait(0.03)
            if v_88.fireMinigameActive() then
                local v_1465 = os.clock()
                if (v_1464 == 0) then
                    v_1464 = (v_1465 + 6)
                end
                v_88.fireMinigameHit((((v_1465 <= v_1464) and 0.03) or 0.10))
            else
                v_1464 = 0
            end
        end
    end)
    local v_1466
    v_1466 = function()
        local v_1467 = v_1443()
        local v_1468 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
        if (((not v_1467) or (not v_1468)) or (not v_1412)) then
            return false
        end
        if (v_1467:GetAttribute("Lit") == true) then
            return true
        end
        if (((tonumber(v_1467:GetAttribute("Fuel")) or 0)) < 0.995) then
            v_1449(14)
        end
        if (((tonumber(v_1467:GetAttribute("Fuel")) or 0)) < 0.995) then
            return false
        end
        v_1446(v_1468)
        local v_1469 = v_1435(v_1467, "LightFirePrompt")
        if (v_1469 and v_1469.Enabled) then
            v_1440(v_1469)
        end
        local v_1470 = (os.clock() + 1.4)
        local v_1471 = (os.clock() + 12)
        while (os.clock() < v_1471) do
            if (v_1467:GetAttribute("Lit") == true) then
                return true
            end
            if ((not v_88.fireMinigameActive()) and (os.clock() >= v_1470)) then
                v_1470 = (os.clock() + 1.4)
                if (v_1469 and v_1469.Enabled) then
                    v_1440(v_1469)
                end
            end
            task.wait(0.04)
        end
        return (v_1467:GetAttribute("Lit") == true)
    end
    local v_1472
    v_1472 = function()
        local v_1473 = workspace:FindFirstChild("SleepSpot")
        if (v_1473 and v_1473:IsA("BasePart")) then
            return v_1473
        end
        return nil
    end
    local v_1474
    v_1474 = function()
        local v_1475 = workspace:FindFirstChild("UpTree")
        if v_1475 then
            for v_1476, v_1477 in ipairs(v_1475:GetDescendants()) do
                if string.find(v_1477.Name, "TP_Deck", 1, true) then
                    local v_1478, v_1479 = pcall(function()
                        return v_1477:GetPivot()
                    end)
                    if (v_1478 and (v_1479.Position.Magnitude > 0)) then
                        return (v_1479.Position + Vector3.new(0, 6, 0))
                    end
                end
            end
        end
        local v_1480 = v_1472()
        if v_1480 then
            return (v_1480.Position + Vector3.new(0, 4, 0))
        end
        local v_1481 = v_1444()
        if v_1481 then
            return (v_1481.Position + Vector3.new(4, 3, 0))
        end
        return nil
    end
    local v_1482
    v_1482 = function(v_1483)
        if (v_84.retreating or (not v_84.running)) then
            return
        end
        v_84.retreating = true
        v_84.autoTask = "retreat"
        v_84.retreats = (((v_84.retreats or 0)) + 1)
        v_99("retreat ·", (v_1483 or "low hp"))
        task.wait(0.25)
        local v_1484 = (math.clamp((v_96.healResumePct or 80), 20, 100) / 100)
        v_1484 = math.clamp(math.max(v_1484, ((((v_96.lowHpPct or 35)) / 100) + 0.08)), 0.25, 1)
        local v_1485 = false
        pcall(function()
            v_623()
            local v_1486 = v_15.Character
            local v_1487 = (v_1486 and v_1486:FindFirstChildOfClass("Humanoid"))
            local v_1488 = (v_1486 and v_1486:FindFirstChild("HumanoidRootPart"))
            if ((not v_1487) or (not v_1488)) then
                return
            end
            local v_1489 = v_1474()
            if v_1489 then
                v_84.travelNoclip = true
                v_344(v_1488, v_1489, nil, true)
                task.wait(0.4)
                v_84.travelNoclip = false
            end
            local v_1490 = v_1443()
            if (v_1490 and (v_1490:GetAttribute("Lit") ~= true)) then
                v_1466()
            end
            local v_1491 = v_1444()
            if v_1491 then
                v_344(v_1488, (v_1491.Position + Vector3.new(4, 2.5, 0)), v_1491.Position, true)
                v_312("Sit")
                pcall(function()
                    v_1487.Sit = true
                end)
            end
            local v_1492 = v_1472()
            local v_1493 = (v_1492 and v_1492:FindFirstChildWhichIsA("ProximityPrompt", true))
            if (v_1493 and v_1493.Enabled) then
                v_1440(v_1493)
            end
            local v_1494 = math.max(0, (v_1484 - (v_1487.Health / math.max(v_1487.MaxHealth, 1))))
            local v_1495 = (os.clock() + math.clamp(((v_1494 * 110) + 25), 45, 150))
            local v_1496 = 0
            while (v_84.running and (os.clock() < v_1495)) do
                v_1486 = v_15.Character
                v_1487 = (v_1486 and v_1486:FindFirstChildOfClass("Humanoid"))
                v_1488 = (v_1486 and v_1486:FindFirstChild("HumanoidRootPart"))
                if (((not v_1487) or (not v_1488)) or (v_1487.Health <= 0)) then
                    break
                end
                if ((v_1487.Health / math.max(v_1487.MaxHealth, 1)) >= v_1484) then
                    v_1485 = true
                    break
                end
                if ((os.clock() - v_1496) > 3) then
                    v_1496 = os.clock()
                    local v_1497 = v_1443()
                    if v_1497 then
                        local v_1498 = (v_1497:GetAttribute("Lit") == true)
                        local v_1499 = (tonumber(v_1497:GetAttribute("Fuel")) or 0)
                        if (not v_1498) then
                            if ((v_1499 < 0.995) and (v_1425("Wood") > 0)) then
                                v_1449(14)
                            end
                            v_1466()
                        elseif ((v_1499 < 0.2) and (v_1425("Wood") > 0)) then
                            v_1449(4)
                        end
                    end
                    local v_1500 = v_1444()
                    if (v_1500 and (((v_1488.Position - v_1500.Position)).Magnitude > 12)) then
                        v_344(v_1488, (v_1500.Position + Vector3.new(4, 2.5, 0)), v_1500.Position, true)
                        v_312("Sit")
                        pcall(function()
                            v_1487.Sit = true
                        end)
                    end
                end
                task.wait(0.35)
            end
            v_318()
            v_314()
            v_84.travelNoclip = false
        end)
        v_84.retreating = false
        v_84.lastRetreatAt = os.clock()
        v_84.lastRetreatOk = v_1485
        v_99("retreat ·", ((v_1485 and "healed, resuming") or "timeout"))
        if (not v_96.autoLoop) then
            v_84.autoTask = "idle"
        end
    end
    local v_1501
    v_1501 = function(v_1502, v_1503)
        local v_1504 = {}
        if (not v_1502) then
            return v_1504
        end
        for v_1505, v_1506 in ipairs(v_121()) do
            if ((v_1506.kind == "ghost") or (v_1506.kind == "boss")) then
                for v_1507, v_1508 in ipairs(v_1506.folder:GetChildren()) do
                    local v_1509 = v_84.targetPartOf(v_1508)
                    local v_1510 = v_1508:FindFirstChildOfClass("Humanoid")
                    if (((v_1509 and v_1510) and (v_1510.Health > 0)) and (v_1508:GetAttribute("Dissolving") ~= true)) then
                        local v_1511 = ((((v_129(v_1508, v_1509) or v_1509.Position)) - v_1502.Position)).Magnitude
                        if (v_1511 <= v_1503) then
                            table.insert(v_1504, { model = v_1508, part = v_1509, hum = v_1510, dist = v_1511 })
                        end
                    end
                end
            end
        end
        table.sort(v_1504, function(v_1512, v_1513)
            return (v_1512.dist < v_1513.dist)
        end)
        return v_1504
    end
    local v_1514
    v_1514 = function()
        local v_1515 = v_15.Character
        if v_1515 then
            for v_1516, v_1517 in ipairs(v_1515:GetChildren()) do
                if (v_1517:IsA("Tool") and string.find(string.lower(v_1517.Name), "pickaxe", 1, true)) then
                    return true
                end
            end
        end
        local v_1518 = v_15:FindFirstChild("Backpack")
        if v_1518 then
            for v_1519, v_1520 in ipairs(v_1518:GetChildren()) do
                if (v_1520:IsA("Tool") and string.find(string.lower(v_1520.Name), "pickaxe", 1, true)) then
                    return true
                end
            end
        end
        return false
    end
    local v_1521
    v_1521 = function()
        local v_1522 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
        if (not v_1522) then
            return {}
        end
        local v_1523 = {}
        local v_1524 = os.clock()
        local v_1525 = v_84.rockBan
        local v_1526 = math.max((v_96.mineRange or 900), (v_96.digRange or 300))
        v_791(function(v_1527)
            if ((v_1525 and v_1525[v_1527]) and (v_1525[v_1527] > v_1524)) then
                return
            end
            local v_1528, v_1529 = v_811(v_1527, v_1522.Position)
            if ((v_1528 and v_1529) and (v_1529.Y > (-200))) then
                local v_1530 = ((v_1529 - v_1522.Position)).Magnitude
                if (v_1530 <= v_1526) then
                    table.insert(v_1523, { model = v_1527, part = v_1528, pos = v_1529, dist = v_1530 })
                end
            end
        end)
        table.sort(v_1523, function(v_1531, v_1532)
            return (v_1531.dist < v_1532.dist)
        end)
        return v_1523
    end
    local v_1533
    v_1533 = function(v_1534)
        if (not v_1534) then
            return nil
        end
        local v_1535 = os.clock()
        local v_1536 = v_84.rockBan
        local v_1537, v_1538
        v_791(function(v_1539)
            if ((v_1536 and v_1536[v_1539]) and (v_1536[v_1539] > v_1535)) then
                return
            end
            local v_1540, v_1541 = v_811(v_1539, v_1534.Position)
            if ((v_1540 and v_1541) and (v_1541.Y > (-200))) then
                local v_1542 = ((v_1541 - v_1534.Position)).Magnitude
                if ((not v_1538) or (v_1542 < v_1538)) then
                    v_1538 = v_1542
                    v_1537 = { model = v_1539, part = v_1540, pos = v_1541, dist = v_1542 }
                end
            end
        end)
        return v_1537
    end
    local v_1543
    v_1543 = function(v_1544)
        if ((not v_1544) or (not v_1544:IsA("Model"))) then
            return nil
        end
        return (v_1544:FindFirstChild("Trunk_0", true) or v_1544:FindFirstChildWhichIsA("BasePart", true))
    end
    local v_1545
    v_1545 = function(v_1546, v_1547)
        local v_1548 = workspace:FindFirstChild("Map_Forest")
        local v_1549 = (v_1548 and v_1548:FindFirstChild("JungleForest"))
        if ((not v_1549) or (not v_1546)) then
            return nil
        end
        local v_1550, v_1551
        for v_1552, v_1553 in ipairs(v_1549:GetChildren()) do
            local v_1554 = v_1543(v_1553)
            if v_1554 then
                local v_1555 = Vector3.new((v_1554.Position.X - v_1546.Position.X), 0, (v_1554.Position.Z - v_1546.Position.Z)).Magnitude
                if ((v_1555 <= v_1547) and (((not v_1551) or (v_1555 < v_1551)))) then
                    v_1550, v_1551 = { model = v_1553, part = v_1554 }, v_1555
                end
            end
        end
        return v_1550
    end
    local v_1556
    v_1556 = function()
        local v_1557 = v_15.Character
        local v_1558 = (v_1557 and v_1557:FindFirstChildOfClass("Humanoid"))
        local v_1559 = (v_1557 and v_1557:FindFirstChild("HumanoidRootPart"))
        if (((not v_1558) or (not v_1559)) or (v_1558.Health <= 0)) then
            return false
        end
        local v_1560 = v_1557:FindFirstChildOfClass("Tool")
        if v_1560 then
            local v_1561 = string.lower(v_1560.Name)
            if ((v_1561 == "pickaxe") or (v_1561 == "shovel")) then
                v_1560 = v_84.lastCombatTool
            else
                v_84.lastCombatTool = v_1560
            end
        end
        v_84.lastChopAt = os.clock()
        local v_1562 = v_1545(v_1559, (v_96.chopRange or 900))
        if (not v_1562) then
            return false
        end
        local v_1563 = v_1562.part.Position
        local v_1564 = Vector3.new((v_1559.Position.X - v_1563.X), 0, (v_1559.Position.Z - v_1563.Z))
        if (v_1564.Magnitude < 0.1) then
            v_1564 = Vector3.new(1, 0, 0)
        end
        v_1564 = v_1564.Unit
        local v_1565 = Vector3.new((v_1563.X + (v_1564.X * 6)), (v_1563.Y + 2), (v_1563.Z + (v_1564.Z * 6)))
        v_457.equip("wood")
        v_84.travelNoclip = true
        v_319()
        v_344(v_1559, v_1565, Vector3.new(v_1563.X, v_1565.Y, v_1563.Z), true)
        v_312("Sit")
        task.wait(0.25)
        local v_1566 = v_1425("Wood")
        local v_1567 = 0
        local v_1568 = math.clamp((v_96.chopSwings or 10), 2, 24)
        while (((v_1567 < v_1568) and v_84.running) and (not v_84.retreating)) do
            if (not v_1562.model.Parent) then
                break
            end
            if (v_1425("Wood") > v_1566) then
                break
            end
            if v_425({ v_1562.model }) then
                v_1567 += 1
            end
            task.wait(0.30)
        end
        v_318()
        v_314()
        v_84.travelNoclip = false
        v_291.chops = (((v_291.chops or 0)) + 1)
        return true
    end
    local v_1569
    v_1569 = function(v_1570, v_1571)
        local v_1572 = Vector3.new((v_1570.Position.X - v_1571.X), 0, (v_1570.Position.Z - v_1571.Z))
        if (v_1572.Magnitude < 0.1) then
            v_1572 = Vector3.new(1, 0, 0)
        end
        v_1572 = v_1572.Unit
        return Vector3.new((v_1571.X + (v_1572.X * 2.8)), (v_1571.Y + 2.0), (v_1571.Z + (v_1572.Z * 2.8)))
    end
    v_88.defendNearbyGhosts = function(v_1573, v_1574)
        if ((not v_96.ghostDefend) or (not v_1573)) then
            return false
        end
        local v_1575 = v_1501(v_1573, (v_96.ghostDefendRange or 40))
        if ((#v_1575) == 0) then
            return false
        end
        v_84.ghostDefending = true
        local v_1576 = v_1575[1]
        local v_1577 = (v_129(v_1576.model, v_1576.part) or v_1576.part.Position)
        local v_1578 = Vector3.new((v_1573.Position.X - v_1577.X), 0, (v_1573.Position.Z - v_1577.Z))
        if (v_1578.Magnitude < 0.5) then
            v_1578 = Vector3.new(1, 0, 0)
        end
        v_1578 = v_1578.Unit
        local v_1579 = math.clamp((v_96.farmDepth or 5.5), 3.5, 5.6)
        local v_1580 = math.clamp((v_96.farmUnderStand or 1.0), 0.2, 1.5)
        local v_1581 = v_457.equip("boss", true)
        v_84.travelNoclip = true
        v_319()
        v_312("Sit")
        v_84.farmAttackWindow = true
        local v_1582 = 0
        while (((((((v_1582 < 24) and v_84.running) and (not v_84.retreating)) and v_1576.model.Parent) and v_1576.hum) and (v_1576.hum.Health > 0)) and (v_1576.model:GetAttribute("Dissolving") ~= true)) do
            v_1574 = v_15.Character
            v_1573 = (v_1574 and v_1574:FindFirstChild("HumanoidRootPart"))
            if (not v_1573) then
                break
            end
            local v_1583 = (v_129(v_1576.model, v_1576.part) or v_1576.part.Position)
            if (((v_1583 - v_1573.Position)).Magnitude > (((v_96.ghostDefendRange or 40)) + 35)) then
                break
            end
            local v_1584 = Vector3.new((v_1583.X + (v_1578.X * v_1580)), (v_1583.Y - v_1579), (v_1583.Z + (v_1578.Z * v_1580)))
            v_84.farmAttackUntil = (os.clock() + 0.8)
            v_1573.CFrame = v_84.travelTarget(v_1584, v_1583)
            v_1573.AssemblyLinearVelocity = Vector3.zero
            v_1573.AssemblyAngularVelocity = Vector3.zero
            if (v_1581 and v_457.isGun(v_1581)) then
                v_457.gunFireAt(v_1581, (v_1576.model:FindFirstChild("Head") or v_1576.part), v_1576.model)
                local v_1585 = (((v_88.gunIntervalFor and v_88.gunIntervalFor(v_1581))) or math.max(((v_96.bypassKillAura and 0.22) or 0.10), (v_96.gunRate or 0.12)))
                task.wait(v_1585)
            else
                v_393.combo += 1
                local v_1586, v_1587, v_1588, v_1589, v_1590, v_1591, v_1592 = v_394(v_393.combo)
                local v_1593, v_1594 = v_411(v_1588, v_1589, v_1586, v_1590, v_1591, v_1592, false)
                if v_1574 then
                    pcall(function()
                        v_1574:SetAttribute("Attacking", v_1586)
                    end)
                end
                if v_84.recordCombatInput then
                    v_84.recordCombatInput("melee")
                end
                if v_74 then
                    pcall(function()
                        v_74:FireServer(v_1586)
                    end)
                end
                task.wait(math.max(0.05, v_1593))
                if ((v_1576.model.Parent and (v_1576.hum.Health > 0)) and v_1573.Parent) then
                    local v_1595 = (v_129(v_1576.model, v_1576.part) or v_1576.part.Position)
                    local v_1596 = Vector3.new((v_1595.X + (v_1578.X * v_1580)), (v_1595.Y - v_1579), (v_1595.Z + (v_1578.Z * v_1580)))
                    v_1573.CFrame = v_84.travelTarget(v_1596, v_1595)
                    v_1573.AssemblyLinearVelocity = Vector3.zero
                    v_1573.AssemblyAngularVelocity = Vector3.zero
                    if v_73 then
                        pcall(function()
                            v_73:FireServer(v_1586, {})
                        end)
                    end
                    v_291.swings += 1
                end
                if v_1574 then
                    pcall(function()
                        v_1574:SetAttribute("Attacking", nil)
                    end)
                end
                task.wait(math.max(0.06, ((v_96.bypassKillAura and ((v_1594 - v_1593))) or ((((v_1594 - v_1593)) * 0.5)))))
            end
            v_1582 += 1
            v_291.ghostDefends = (((v_291.ghostDefends or 0)) + 1)
        end
        v_84.farmAttackWindow = false
        v_84.farmAttackUntil = 0
        v_84.ghostDefending = false
        return true
    end
    local v_1597
    v_1597 = function()
        v_84.lastMineAt = os.clock()
        if (not v_1514()) then
            if (not v_84.pickWarned) then
                v_84.pickWarned = true
                v_99("auto · no pickaxe in bag — mining skipped")
            end
            return false
        end
        v_84.pickWarned = false
        v_84.rockBan = (v_84.rockBan or setmetatable({}, { __mode = "k" }))
        local v_1598 = v_15.Character
        local v_1599 = (v_1598 and v_1598:FindFirstChildOfClass("Humanoid"))
        local v_1600 = (v_1598 and v_1598:FindFirstChild("HumanoidRootPart"))
        if (((not v_1599) or (not v_1600)) or (v_1599.Health <= 0)) then
            return false
        end
        local v_1601 = v_1598:FindFirstChildOfClass("Tool")
        if v_1601 then
            local v_1602 = string.lower(v_1601.Name)
            if ((v_1602 == "pickaxe") or (v_1602 == "shovel")) then
                v_1601 = v_84.lastCombatTool
            else
                v_84.lastCombatTool = v_1601
            end
        end
        local v_1603 = (v_1521()[1] or v_1533(v_1600))
        if (not v_1603) then
            local v_1604, v_1605, v_1606
            local v_1607 = os.clock()
            v_791(function(v_1608)
                if (v_84.rockBan[v_1608] and (v_84.rockBan[v_1608] > v_1607)) then
                    return
                end
                if v_1608:FindFirstChildWhichIsA("BasePart", true) then
                    return
                end
                local v_1609, v_1610 = pcall(function()
                    return v_1608:GetPivot()
                end)
                if (((v_1609 and v_1610) and (v_1610.Position.Y > (-200))) and (v_1610.Position.Magnitude > 10)) then
                    local v_1611 = ((v_1610.Position - v_1600.Position)).Magnitude
                    if ((v_1611 > 150) and (((not v_1606) or (v_1611 < v_1606)))) then
                        v_1606, v_1605, v_1604 = v_1611, v_1608, v_1610.Position
                    end
                end
            end)
            if (v_1605 and v_1604) then
                pcall(function()
                    v_15:RequestStreamAroundAsync(v_1604)
                end)
                task.wait(0.35)
                local v_1612, v_1613 = v_811(v_1605, v_1600.Position)
                if (v_1612 and v_1613) then
                    v_1603 = { model = v_1605, part = v_1612, pos = v_1613, dist = ((v_1613 - v_1600.Position)).Magnitude }
                else
                    v_84.rockBan[v_1605] = (os.clock() + 120)
                end
            end
        end
        if (((not v_1603) or (not v_1603.model)) or (not v_1603.model.Parent)) then
            return false
        end
        local v_1614, v_1615 = v_811(v_1603.model, v_1600.Position)
        if ((not v_1614) or (not v_1615)) then
            v_84.rockBan[v_1603.model] = (os.clock() + 180)
            return false
        end
        local v_1616 = (v_1425("Iron") + v_1425("MysticIron"))
        local v_1617 = (((#v_1603.model:GetDescendants()) * 10000) + v_1616)
        local v_1618, v_1619 = 0, 0
        v_84.ghostDefending = false
        v_84.travelNoclip = true
        v_319()
        v_312("Sit")
        v_344(v_1600, v_1569(v_1600, v_1615), Vector3.new(v_1615.X, (v_1615.Y + 1.5), v_1615.Z), true)
        task.wait(0.10)
        local v_1620 = (((((v_1601 ~= nil) and (string.find(string.lower(v_1601.Name), "pickaxe", 1, true) ~= nil))) and 0) or os.clock())
        while (((v_1619 < 40) and v_84.running) and (not v_84.retreating)) do
            v_1598 = v_15.Character
            v_1599 = (v_1598 and v_1598:FindFirstChildOfClass("Humanoid"))
            v_1600 = (v_1598 and v_1598:FindFirstChild("HumanoidRootPart"))
            if (((not v_1599) or (not v_1600)) or (v_1599.Health <= 0)) then
                break
            end
            if (not v_1603.model.Parent) then
                break
            end
            local v_1621 = (v_1425("Iron") + v_1425("MysticIron"))
            if (v_1621 > v_1616) then
                break
            end
            local v_1622, v_1623 = v_811(v_1603.model, v_1600.Position)
            if ((not v_1622) or (not v_1623)) then
                v_84.rockBan[v_1603.model] = (os.clock() + 180)
                break
            end
            local v_1624 = (((#v_1603.model:GetDescendants()) * 10000) + v_1621)
            if (v_1624 ~= v_1617) then
                v_1617 = v_1624
                v_1618 = 0
            elseif (v_1618 >= 14) then
                v_84.rockBan[v_1603.model] = (os.clock() + 120)
                break
            end
            local v_1625 = v_88.defendNearbyGhosts(v_1600, v_1598)
            if v_1625 then
                v_1618 = 0
                v_1598 = v_15.Character
                v_1600 = (v_1598 and v_1598:FindFirstChild("HumanoidRootPart"))
                if (v_1600 and v_1603.model.Parent) then
                    v_1622, v_1623 = v_811(v_1603.model, v_1600.Position)
                    if (v_1622 and v_1623) then
                        v_319()
                        v_312("Sit")
                        v_344(v_1600, v_1569(v_1600, v_1623), Vector3.new(v_1623.X, (v_1623.Y + 1.5), v_1623.Z), true)
                    end
                end
                v_385("pickaxe")
                v_1620 = os.clock()
            else
                v_319()
                v_312("Sit")
                local v_1626 = v_1569(v_1600, v_1623)
                local v_1627 = Vector3.new((v_1600.Position.X - v_1623.X), 0, (v_1600.Position.Z - v_1623.Z)).Magnitude
                if ((v_1627 > 4.6) or (math.abs((v_1600.Position.Y - v_1626.Y)) > 3.5)) then
                    v_344(v_1600, v_1626, Vector3.new(v_1623.X, v_1626.Y, v_1623.Z), true)
                else
                    v_1600.CFrame = v_84.travelTarget(v_1626, Vector3.new(v_1623.X, v_1626.Y, v_1623.Z))
                    v_1600.AssemblyLinearVelocity = Vector3.zero
                    v_1600.AssemblyAngularVelocity = Vector3.zero
                end
                local v_1628 = v_1598:FindFirstChildWhichIsA("Tool")
                local v_1629 = (v_1628 and (string.find(string.lower(v_1628.Name), "pickaxe", 1, true) ~= nil))
                local v_1630 = v_385("pickaxe")
                if (v_1630 and (v_1630.Parent == v_1598)) then
                    if (not v_1629) then
                        v_1620 = os.clock()
                    end
                    v_393.combo += 1
                    local v_1631, v_1632, v_1633, v_1634, v_1635, v_1636, v_1637 = v_394(v_393.combo)
                    local v_1638, v_1639 = v_411(v_1633, v_1634, v_1631, v_1635, v_1636, v_1637, false)
                    pcall(function()
                        v_1598:SetAttribute("Attacking", v_1631)
                    end)
                    if v_84.recordCombatInput then
                        v_84.recordCombatInput("melee")
                    end
                    if v_74 then
                        pcall(function()
                            v_74:FireServer(v_1631)
                        end)
                    end
                    task.wait(math.max(0.05, v_1638))
                    if ((v_1598 and v_1598.Parent) and v_1600.Parent) then
                        v_1600.CFrame = v_84.travelTarget(v_1626, Vector3.new(v_1623.X, v_1626.Y, v_1623.Z))
                        v_1600.AssemblyLinearVelocity = Vector3.zero
                        if v_73 then
                            pcall(function()
                                v_73:FireServer(v_1631, {})
                            end)
                        end
                        if ((os.clock() - v_1620) >= 0.52) then
                            pcall(function()
                                v_1630:Activate()
                            end)
                        end
                        v_291.swings += 1
                        v_1618 += 1
                    end
                    pcall(function()
                        if v_1598 then
                            v_1598:SetAttribute("Attacking", nil)
                        end
                    end)
                    task.wait(math.max(0.08, ((v_96.bypassKillAura and ((v_1639 - v_1638))) or ((((v_1639 - v_1638)) * 0.5)))))
                else
                    task.wait(0.25)
                end
                v_1619 += 1
            end
        end
        v_314()
        v_318()
        v_84.travelNoclip = false
        v_365()
        if (v_1601 and v_1601.Parent) then
            local v_1640 = v_15.Character
            local v_1641 = (v_1640 and v_1640:FindFirstChildOfClass("Humanoid"))
            if ((v_1640 and v_1641) and (v_1601.Parent ~= v_1640)) then
                pcall(function()
                    v_1641:EquipTool(v_1601)
                end)
            end
        end
        if (v_1619 > 0) then
            v_291.mines = (((v_291.mines or 0)) + 1)
        end
        return (v_1619 > 0)
    end
    local v_1642
    v_1642 = function()
        local v_1643 = v_15.Character
        local v_1644 = (v_1643 and v_1643:FindFirstChildOfClass("Humanoid"))
        local v_1645 = (v_1643 and v_1643:FindFirstChild("HumanoidRootPart"))
        if (((not v_1644) or (not v_1645)) or (v_1644.Health <= 0)) then
            return false
        end
        local v_1646 = v_1643:FindFirstChildOfClass("Tool")
        if v_1646 then
            local v_1647 = string.lower(v_1646.Name)
            if ((v_1647 == "pickaxe") or (v_1647 == "shovel")) then
                v_1646 = v_84.lastCombatTool
            else
                v_84.lastCombatTool = v_1646
            end
        end
        v_84.lastHuntAt = os.clock()
        local v_1648 = os.clock()
        local v_1649
        for v_1650, v_1651 in ipairs(v_165()) do
            if (v_1651.kind == "animal") then
                local v_1652 = v_84.dryHunt[v_1651.model]
                if (v_1652 and ((v_1648 - v_1652) < 15)) then
                elseif v_1652 then
                    v_84.dryHunt[v_1651.model] = nil
                end
                if (not ((v_84.dryHunt[v_1651.model] and ((v_1648 - v_84.dryHunt[v_1651.model]) < 15)))) then
                    v_1649 = v_1651
                    break
                end
            end
        end
        if (not v_1649) then
            return false
        end
        local v_1653 = (v_129(v_1649.model, v_1649.part) or v_1649.part.Position)
        v_84.travelNoclip = true
        v_319()
        v_344(v_1645, Vector3.new(v_1653.X, (v_1653.Y + 2), v_1653.Z), v_1653, true)
        v_312("Sit")
        task.wait(0.25)
        local v_1654 = v_1649.hum.Health
        local v_1655 = 0
        local v_1656 = false
        do
            local v_1657 = ((v_96.autoEquipWeapon and v_457.find(v_96.weaponAnimal)) or v_1643:FindFirstChildOfClass("Tool"))
            v_1656 = ((v_1657 ~= nil) and v_457.isGun(v_1657))
        end
        while (((v_1655 < 12) and v_84.running) and (not v_84.retreating)) do
            if ((v_1649.hum.Health <= 0) or (not v_1649.model.Parent)) then
                break
            end
            if v_1656 then
                local v_1658 = v_457.equip("animal")
                if v_1658 then
                    v_457.gunFireAt(v_1658, (v_1649.model:FindFirstChild("Head") or v_1649.part), v_1649.model)
                end
                local v_1659 = ((((v_1658 and v_88.gunIntervalFor) and v_88.gunIntervalFor(v_1658))) or math.max(((v_96.bypassKillAura and 0.22) or 0.12), (v_96.gunRate or 0.2)))
                task.wait(v_1659)
            else
                local v_1660 = { v_1649.model }
                for v_1661, v_1662 in ipairs(v_205(9, 8)) do
                    if (((v_1662.kind == "animal") and (v_1662.model ~= v_1649.model)) and ((#v_1660) < 4)) then
                        table.insert(v_1660, v_1662.model)
                    end
                end
                v_457.meleeOrGun("animal", v_1660, v_1649.part)
                local v_1663, v_1664, v_1665 = v_394((v_393.combo + 1))
                task.wait(math.max(0.18, (v_1665 + 0.12)))
            end
            v_1655 += 1
        end
        if ((v_1649.hum.Health > 0) and (v_1649.hum.Health >= v_1654)) then
            v_84.dryHunt[v_1649.model] = os.clock()
        end
        v_318()
        v_314()
        v_84.travelNoclip = false
        v_291.hunts = (((v_291.hunts or 0)) + 1)
        return true
    end
    local v_1666
    v_1666 = function(v_1667)
        if (v_1421 and (type(v_1421.List) == "table")) then
            return v_1421.List[v_1667]
        end
        return nil
    end
    local v_1668
    v_1668 = function(v_1669)
        local v_1670 = v_1666(v_1669)
        if ((not v_1670) or (type(v_1670.Cost) ~= "table")) then
            return false
        end
        for v_1671, v_1672 in pairs(v_1670.Cost) do
            if (v_1425(v_1671) < v_1672) then
                return false
            end
        end
        return true
    end
    local v_1673
    v_1673 = function()
        local v_1674 = workspace:FindFirstChild("CraftTableAnchor")
        local v_1675 = (v_1674 and (((v_1674:IsA("BasePart") and v_1674) or v_1674:FindFirstChildWhichIsA("BasePart", true))))
        if v_1675 then
            v_84.craftAnchorPos = v_1675.Position
        end
        return v_1675
    end
    local v_1676
    v_1676 = function()
        if (((not v_1411) or (type(v_96.craftItem) ~= "string")) or (v_96.craftItem == "")) then
            return false
        end
        local v_1677 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
        if (not v_1677) then
            return false
        end
        if (not v_1668(v_96.craftItem)) then
            return false
        end
        local v_1678 = v_1673()
        if ((not v_1678) and v_84.craftAnchorPos) then
            v_84.sitWarpOnce(v_1677, (v_84.craftAnchorPos + Vector3.new(0, 3, 4)), v_84.craftAnchorPos, 0.12)
            local v_1679 = (os.clock() + 4)
            while (((os.clock() < v_1679) and v_84.running) and (not v_84.retreating)) do
                task.wait(0.25)
                v_1678 = v_1673()
                if v_1678 then
                    break
                end
            end
        end
        if (not v_1678) then
            v_84.lastCraft = os.clock()
            return false
        end
        v_1677 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
        if (not v_1677) then
            return false
        end
        if (((v_1677.Position - v_1678.Position)).Magnitude > 5) then
            v_84.sitWarpOnce(v_1677, (v_1678.Position + Vector3.new(0, 3, 4)), v_1678.Position, 0.35)
        end
        v_84.lastCraft = os.clock()
        local v_1680, v_1681, v_1682 = pcall(function()
            return v_1411:InvokeServer(v_96.craftItem)
        end)
        if v_1680 then
            v_99(string.format("auto · craft %s -> %s %s", v_96.craftItem, tostring(v_1681), tostring((v_1682 or ""))))
            if (v_1681 == true) then
                v_291.crafts = (((v_291.crafts or 0)) + 1)
            end
        end
        task.wait(0.8)
        return (v_1680 and (v_1681 == true))
    end
    local v_1683
    v_1683 = function()
        if (not v_96.autoCampfire) then
            return false
        end
        local v_1684 = v_1443()
        if (not v_1684) then
            return false
        end
        local v_1685 = (v_1684:GetAttribute("Lit") == true)
        local v_1686 = (tonumber(v_1684:GetAttribute("Fuel")) or 0)
        local v_1687 = v_1425("Wood")
        if v_1685 then
            return ((v_1686 < ((v_96.fireFuelMin or 0.3))) and (v_1687 > 0))
        end
        if (v_1686 >= 0.995) then
            return true
        end
        return (v_1687 > 0)
    end
    local v_1688
    v_1688 = function()
        if (not v_1683()) then
            return false
        end
        v_84.campBusy = true
        local v_1693, v_1694 = pcall(function()
            local v_1689 = v_1443()
            if (not v_1689) then
                return false
            end
            local v_1690 = (v_1689:GetAttribute("Lit") == true)
            local v_1691 = (tonumber(v_1689:GetAttribute("Fuel")) or 0)
            local v_1692 = math.clamp((v_96.fireFuelMin or 0.3), 0.1, 0.9)
            if v_1690 then
                if ((v_1691 < v_1692) and (v_1425("Wood") > 0)) then
                    v_1449(10, math.clamp((v_1692 + 0.35), 0.45, 0.99))
                    return true
                end
                return false
            end
            if (v_1691 < 0.995) then
                v_1449(12)
            end
            v_1691 = (tonumber(v_1689:GetAttribute("Fuel")) or 0)
            if (v_1691 < 0.995) then
                return false
            end
            return v_1466()
        end)
        v_84.campBusy = false
        return (v_1693 and (v_1694 == true))
    end
    local v_1695
    v_1695 = function(v_1696)
        if (not v_96.autoCraft) then
            return false
        end
        if ((type(v_96.craftItem) ~= "string") or (v_96.craftItem == "")) then
            return false
        end
        if (not v_1668(v_96.craftItem)) then
            return false
        end
        if ((not workspace:FindFirstChild("CraftTableAnchor")) and (not v_84.craftAnchorPos)) then
            return false
        end
        local v_1697 = v_1425(("CraftItem_" .. v_96.craftItem))
        local v_1698 = math.clamp((v_96.craftKeep or 1), 1, 10)
        if (v_1697 < v_1698) then
            return true
        end
        if ((v_96.craftItem == "Firewood") and (v_1696 >= (15 + ((v_96.woodLow or 8))))) then
            return true
        end
        return false
    end
    local v_1699
    v_1699 = function()
        local v_1700 = v_1429()
        local v_1701 = v_1433(v_1700)
        local v_1702 = v_1425("Wood")
        local v_1703 = os.clock()
        local v_1704 = {}
        if v_1683() then
            v_1704[((#v_1704) + 1)] = { name = "campfire", prio = 0, fn = v_1688 }
        end
        if (v_1695(v_1702) and ((v_1703 - ((v_84.lastCraft or 0))) > 1.5)) then
            v_1704[((#v_1704) + 1)] = { name = "craft", prio = 2, fn = v_1676 }
        end
        local v_1705 = (((((v_96.autoMine and v_1514()) and (((v_1703 - ((v_84.lastMineAt or 0))) > 3.5)))) and 3.5) or 0.5)
        if (v_96.autoHunt and ((v_1703 - ((v_84.lastHuntAt or 0))) > v_1705)) then
            v_1704[((#v_1704) + 1)] = { name = "hunt", prio = ((v_1701 and v_96.dayHunt) or v_96.nightHunt), fn = v_1642 }
        end
        if ((v_96.autoMine and v_1514()) and ((v_1703 - ((v_84.lastMineAt or 0))) > 1.0)) then
            v_1704[((#v_1704) + 1)] = { name = "iron", prio = ((v_1701 and v_96.dayIron) or v_96.nightIron), fn = v_1597 }
        end
        if ((v_96.autoChop and (v_1702 < ((v_96.woodLow or 8)))) and ((v_1703 - ((v_84.lastChopAt or 0))) > 2)) then
            v_1704[((#v_1704) + 1)] = { name = "wood", prio = ((v_1701 and v_96.dayWood) or v_96.nightWood), fn = v_1556 }
        end
        table.sort(v_1704, function(v_1706, v_1707)
            if (v_1706.prio ~= v_1707.prio) then
                return (v_1706.prio < v_1707.prio)
            end
            return (v_1706.name < v_1707.name)
        end)
        return v_1704[1]
    end
    local v_1708 = nil
    local v_1709
    v_1709 = function()
        if (v_1708 and (coroutine.status(v_1708) ~= "dead")) then
            pcall(task.cancel, v_1708)
        end
        v_1708 = nil
        v_84.autoTask = "idle"
        local v_1710 = (v_492 and (coroutine.status(v_492) ~= "dead"))
        local v_1711 = (v_845 and (coroutine.status(v_845) ~= "dead"))
        if ((not v_1710) and (not v_1711)) then
            v_84.travelNoclip = false
            v_318()
            v_314()
            local v_1712 = v_15.Character
            local v_1713 = (v_1712 and v_1712:FindFirstChild("HumanoidRootPart"))
            if v_1713 then
                for v_1714, v_1715 in ipairs(v_1713:GetChildren()) do
                    if (v_1715.Name == "forest_anchor") then
                        pcall(function()
                            v_1715:Destroy()
                        end)
                    end
                end
            end
        end
    end
    local v_1716
    v_1716 = function()
        if (v_1708 and (coroutine.status(v_1708) ~= "dead")) then
            pcall(task.cancel, v_1708)
        end
        v_1708 = task.spawn(function()
            while (v_84.running and v_96.autoLoop) do
                local v_1717 = v_15.Character
                local v_1718 = (v_1717 and v_1717:FindFirstChildOfClass("Humanoid"))
                if ((not v_1718) or (v_1718.Health <= 0)) then
                    v_84.autoTask = "dead"
                    task.wait(1)
                elseif v_84.retreating then
                    v_84.autoTask = "retreat"
                    task.wait(0.4)
                elseif v_621() then
                    v_84.autoTask = ((v_84.emergencyStopped and "emergency") or "safe")
                    task.wait(0.3)
                elseif ((v_498() or ((v_88.gunFarmActive and v_88.gunFarmActive()))) or ((v_96.digOn and (not v_84.needAmmo)))) then
                    v_84.autoTask = "waiting"
                    task.wait(0.5)
                else
                    local v_1719 = v_1699()
                    if v_1719 then
                        v_84.autoTask = v_1719.name
                        local v_1720, v_1721 = pcall(v_1719.fn)
                        if (not v_1720) then
                            v_99(("auto · task error " .. tostring(v_1721)))
                        end
                        task.wait(0.08)
                    else
                        v_84.autoTask = "idle"
                        task.wait(0.5)
                    end
                end
            end
            v_84.autoTask = "idle"
        end)
    end
    local v_1722 = 0
    local v_1723
    v_1723 = function()
        if ((os.clock() - v_1722) < 0.35) then
            return
        end
        local v_1724 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
        if (not v_1724) then
            return
        end
        local v_1725 = v_741(math.clamp((v_96.evadeRange or 60), 10, 300), true)
        if (not v_1725) then
            return
        end
        local v_1726 = v_1725:FindFirstChild("HumanoidRootPart")
        if (not v_1726) then
            return
        end
        local v_1727 = Vector3.new((v_1724.Position.X - v_1726.Position.X), 0, (v_1724.Position.Z - v_1726.Position.Z))
        if (v_1727.Magnitude < 0.5) then
            v_1727 = Vector3.new(1, 0, 0)
        end
        v_1727 = v_1727.Unit
        v_1722 = os.clock()
        local v_1728 = math.clamp((v_96.evadeStep or 30), 8, 120)
        local v_1729 = ((v_1724.Position + (v_1727 * v_1728)) + Vector3.new(0, 2, 0))
        v_84.sitWarpOnce(v_1724, v_1729, Vector3.new((v_1729.X + v_1727.X), v_1729.Y, (v_1729.Z + v_1727.Z)), 0.08)
        v_84.dodges += 1
    end
    local v_1730 = false
    local v_1731 = nil
    local v_1732
    v_1732 = function()
        local v_1733 = (v_70 and v_70:FindFirstChild("Settings"))
        if (not v_1733) then
            return
        end
        v_84.netBeatRemote = v_1733:FindFirstChild("NetBeat")
        v_84.inputTapeRemote = v_1733:FindFirstChild("InputTape")
        v_84.controlStateRemote = v_1733:FindFirstChild("ControlState")
    end
    local v_1734
    v_1734 = function(v_1735, v_1736)
        local v_1737 = (((type(v_1735) == "string") and v_1735) or "")
        local v_1738 = os.clock()
        local v_1739 = ((((((((v_1738 - ((v_84.lastCombatTelemetryAt or 0)))) <= 5.5) or v_96.auraOn) or v_96.autoShoot) or v_96.gunFarm) or v_96.digOn) or v_498())
        local v_1740 = v_84.syntheticClicks
        local v_1741 = (v_1740 and ((#v_1740) > 0))
        if ((not v_1739) and (not v_1741)) then
            return v_1737
        end
        local v_1742 = ((string.find(v_1737, ",M1,", 1, true) ~= nil) or (string.find(v_1737, ",T", 1, true) ~= nil))
        if v_1742 then
            if v_1740 then
                table.clear(v_1740)
            end
            return v_1737
        end
        local v_1743 = ((((v_1736 == "touch")) and "T1") or "M1")
        local v_1744 = ((v_1741 and math.min((#v_1740), 4)) or 1)
        local v_1745 = {}
        if (v_1737 ~= "") then
            v_1745[((#v_1745) + 1)] = v_1737
        end
        for v_1746 = 1, v_1744, 1 do
            local v_1747 = math.random(430, 590)
            local v_1748 = math.random(340, 440)
            local v_1749 = math.random(4, 18)
            local v_1750 = math.random(3, 10)
            v_1745[((#v_1745) + 1)] = string.format("%d,%s,1,%d,%d,;%d,%s,0,%d,%d,;", v_1749, v_1743, v_1747, v_1748, v_1750, v_1743, v_1747, v_1748)
        end
        if v_1740 then
            table.clear(v_1740)
        end
        return table.concat(v_1745)
    end
    local v_1751
    v_1751 = function(v_1752)
        if ((type(hookmetamethod) ~= "function") or (type(getnamecallmethod) ~= "function")) then
            return
        end
        v_1732()
        if (v_1752 and (not v_84.hookedNamecall)) then
            local v_1777 = pcall(function()
                local v_1754 = ((((type(newcclosure) == "function") and newcclosure)) or function(v_1753)
                    return v_1753
                end)
                local v_1755 = (v_84.possessionEvent or (((v_70 and v_70:FindFirstChild("Possession")) and v_70.Possession:FindFirstChild("PossessionEvent"))))
                if v_1755 then
                    v_84.possessionEvent = v_1755
                end
                local v_1756
                v_1731 = v_1754(function(v_1757, ...)
                    if ((type(checkcaller) == "function") and checkcaller()) then
                        return v_1756(v_1757, ...)
                    end
                    if (not v_84.running) then
                        return v_1756(v_1757, ...)
                    end
                    local v_1758 = getnamecallmethod()
                    if ((v_1758 ~= "FireServer") and (v_1758 ~= "InvokeServer")) then
                        return v_1756(v_1757, ...)
                    end
                    local v_1759 = v_84.possessionEvent
                    local v_1760 = v_84.netBeatRemote
                    local v_1761 = v_84.inputTapeRemote
                    local v_1762 = v_84.controlStateRemote
                    local v_1763 = v_4(v_1757, v_1760)
                    local v_1764 = v_4(v_1757, v_1761)
                    local v_1765 = v_4(v_1757, v_1762)
                    local v_1766 = v_4(v_1757, v_1759)
                    local v_1767 = v_4(v_1757, v_75)
                    if (not (((((v_1763 or v_1764) or v_1765) or v_1766) or v_1767))) then
                        return v_1756(v_1757, ...)
                    end
                    v_84.ncTicks = (((v_84.ncTicks or 0)) + 1)
                    if v_1763 then
                        if v_96.blockNetBeat then
                            v_84.blockedNetBeat = (((v_84.blockedNetBeat or 0)) + 1)
                            return
                        end
                        return v_1756(v_1757, ...)
                    end
                    if v_1764 then
                        if v_96.blockInputTape then
                            v_84.blockedInputTape = (((v_84.blockedInputTape or 0)) + 1)
                            return
                        end
                        if (v_96.bypassTelemetry and (v_1758 == "FireServer")) then
                            local v_1768 = table.pack(...)
                            local v_1769 = v_1734(v_1768[1], v_1768[2])
                            return v_1756(v_1757, v_1769, v_1768[2], nil, v_1768[4])
                        end
                        return v_1756(v_1757, ...)
                    end
                    if v_1765 then
                        if v_96.blockControlState then
                            v_84.blockedControlState = (((v_84.blockedControlState or 0)) + 1)
                            return
                        end
                        if (v_96.bypassTelemetry and (v_1758 == "FireServer")) then
                            local v_1770 = os.clock()
                            local v_1771 = ((((((((v_1770 - ((v_84.lastCombatTelemetryAt or 0)))) <= 6.5) or v_96.auraOn) or v_96.autoShoot) or v_96.gunFarm) or v_96.digOn) or v_498())
                            if v_1771 then
                                return v_1756(v_1757, true, true)
                            end
                        end
                        return v_1756(v_1757, ...)
                    end
                    if ((v_1766 and (v_1758 == "FireServer")) and v_96.bypassPossess) then
                        local v_1772 = table.pack(...)
                        if ((v_1772.n >= 1) and (v_1772[1] == "Miss")) then
                            v_1772[1] = "Hit"
                            return v_1756(v_1757, table.unpack(v_1772, 1, v_1772.n))
                        end
                    end
                    if v_1767 then
                        local v_1773 = table.pack(...)
                        if (v_96.silentAim and (v_1773.n >= 2)) then
                            local v_1774 = (v_15.Character and v_15.Character:FindFirstChild("Head"))
                            local v_1775 = v_866()
                            if (v_1774 and v_1775) then
                                local v_1776 = (((v_1775.pos or v_1775.part.Position)) - v_1774.Position)
                                if (v_1776.Magnitude > 0.5) then
                                    v_1773[2] = v_1776.Unit
                                end
                            end
                        end
                        return v_1756(v_1757, table.unpack(v_1773, 1, v_1773.n))
                    end
                    return v_1756(v_1757, ...)
                end)
                v_1756 = hookmetamethod(game, "__namecall", v_1731)
                v_84.oldNamecall = v_1756
                v_84.hookedNamecall = true
            end)
            if (not v_1777) then
                v_84.hookedNamecall = false
            end
        elseif (((not v_1752) and v_84.hookedNamecall) and v_84.oldNamecall) then
            pcall(function()
                hookmetamethod(game, "__namecall", v_84.oldNamecall)
            end)
            v_84.oldNamecall = nil
            v_84.hookedNamecall = false
        end
    end
    v_88.syncNamecallHook = function()
        v_1732()
        local v_1778 = v_15.Character
        local v_1779 = (((v_1778 and (v_1778:GetAttribute("InPossession") == true))) or ((v_15:FindFirstChild("PlayerGui") and (v_15.PlayerGui:FindFirstChild("PossessionMinigame") ~= nil))))
        local v_1780 = ((((v_96.bypassTelemetry == true) or (v_96.blockNetBeat == true)) or (v_96.blockInputTape == true)) or (v_96.blockControlState == true))
        v_1751((v_84.running and ((((v_96.silentAim == true) or v_1780) or (((v_96.bypassPossess == true) and (v_1779 == true)))))))
        if (v_84.inputTapeRemote and (type(getconnections) == "function")) then
            local v_1781, v_1782 = pcall(getconnections, v_84.inputTapeRemote.OnClientEvent)
            if (v_1781 and (type(v_1782) == "table")) then
                for v_1783, v_1784 in ipairs(v_1782) do
                    if v_96.bypassTelemetry then
                        pcall(function()
                            v_1784:Disable()
                        end)
                    else
                        pcall(function()
                            v_1784:Enable()
                        end)
                    end
                end
            end
        end
    end
    v_84.syncNamecallHook = v_88.syncNamecallHook
    local v_1785
    v_1785 = function()
        if v_1730 then
            return
        end
        v_1730 = true
        v_84.hookedNamecall = false
        v_84.hookedToast = false
        local v_1786 = (v_70 and v_70:FindFirstChild("Settings"))
        if v_1786 then
            table.insert(v_84.connections, v_1786.ChildAdded:Connect(function()
                v_1732()
            end))
        end
        v_88.syncNamecallHook()
        if (not v_84.hookedFallFx) then
            local v_1787 = v_12:FindFirstChild("FallDamageFX")
            if (v_1787 and v_1787:IsA("RemoteEvent")) then
                v_84.hookedFallFx = true
                table.insert(v_84.connections, v_1787.OnClientEvent:Connect(function()
                    if (v_84.running and v_96.bypassFall) then
                        pcall(function()
                            v_15:SetAttribute("NoShake", true)
                        end)
                        local v_1788 = v_15:FindFirstChild("PlayerGui")
                        local v_1789 = (v_1788 and v_1788:FindFirstChild("FallDamageFX"))
                        if v_1789 then
                            v_1789.Enabled = false
                        end
                    end
                end))
            end
        end
        if (((type(hookfunction) == "function") and v_69) and (type(v_69.Toast) == "function")) then
            local v_1793 = pcall(function()
                local v_1790 = v_69.Toast
                hookfunction(v_1790, function(v_1791, v_1792)
                    if ((v_84.running and (type(v_1792) == "table")) and v_1792.Title) then
                        v_99("ui ·", v_1792.Title)
                    end
                    return v_1790(v_1791, v_1792)
                end)
                v_84.hookedToast = true
            end)
        end
    end
    ;(function()
        local v_1794 = false
        local v_1795
        v_1795 = function(v_1796)
            if (not v_71) then
                return
            end
            local v_1797 = v_71:FindFirstChild("NoCooldown")
            if (not v_1797) then
                return
            end
            local v_1798, v_1799 = pcall(require, v_1797)
            if ((not v_1798) or (type(v_1799) ~= "table")) then
                return
            end
            if ((v_1796 and (not v_1794)) and (type(hookfunction) == "function")) then
                local v_1801 = ((((type(newcclosure) == "function") and newcclosure)) or function(v_1800)
                    return v_1800
                end)
                if (type(v_1799.Active) == "function") then
                    pcall(hookfunction, v_1799.Active, v_1801(function()
                        if (v_84.running and v_96.noCooldown) then
                            return true
                        end
                        local v_1802 = (tonumber(v_12:GetAttribute("NoCooldownUntil")) or 0)
                        return (workspace:GetServerTimeNow() < v_1802)
                    end))
                end
                if (type(v_1799.CD) == "function") then
                    pcall(hookfunction, v_1799.CD, v_1801(function(v_1803)
                        if (v_84.running and v_96.noCooldown) then
                            return 0
                        end
                        return v_1803
                    end))
                end
                v_1794 = true
            elseif (((not v_1796) and v_1794) and (type(restorefunction) == "function")) then
                if (type(v_1799.Active) == "function") then
                    pcall(restorefunction, v_1799.Active)
                end
                if (type(v_1799.CD) == "function") then
                    pcall(restorefunction, v_1799.CD)
                end
                v_1794 = false
            end
        end
        v_88.setNoCooldown = v_1795
        local v_1804 = {}
        local v_1805, v_1806
        local v_1807
        v_1807 = function()
            if v_1805 then
                pcall(function()
                    v_1805:Disconnect()
                end)
                v_1805 = nil
            end
            if v_1806 then
                pcall(function()
                    v_1806:Disconnect()
                end)
                v_1806 = nil
            end
        end
        local v_1808
        v_1808 = function(v_1809)
            v_1807()
            if (not v_1809) then
                if (type(restorefunction) == "function") then
                    for v_1810, v_1811 in ipairs(v_1804) do
                        pcall(restorefunction, v_1811)
                    end
                end
                v_1804 = {}
                return
            end
            local v_1812 = v_15.Character
            local v_1813 = (v_1812 and v_1812:FindFirstChild("HumanoidRootPart"))
            if (not ((v_1812 and v_1813))) then
                return
            end
            local v_1814 = (((debug and debug.getupvalues)) or getupvalues)
            local v_1815 = (((debug and debug.setupvalue)) or setupvalue)
            local v_1817 = ((((type(newcclosure) == "function") and newcclosure)) or function(v_1816)
                return v_1816
            end)
            local v_1818
            if ((type(filtergc) == "function") and (type(v_1814) == "function")) then
                local v_1819, v_1820 = pcall(filtergc, "function", { Name = "canDash" }, false)
                if (v_1819 and (type(v_1820) == "table")) then
                    for v_1821, v_1822 in ipairs(v_1820) do
                        local v_1823, v_1824 = pcall(v_1814, v_1822)
                        if ((v_1823 and (type(v_1824) == "table")) and (((v_1824[2] == v_1812) or (v_1824[7] == v_1813)))) then
                            v_1818 = v_1822
                            break
                        end
                    end
                end
            end
            if (((not v_1818) and (type(getconnections) == "function")) and (type(v_1814) == "function")) then
                local v_1825, v_1826 = pcall(getconnections, v_11.InputBegan)
                if (v_1825 and (type(v_1826) == "table")) then
                    for v_1827, v_1828 in ipairs(v_1826) do
                        local v_1829 = v_1828.Function
                        if v_1829 then
                            local v_1830, v_1831 = pcall(v_1814, v_1829)
                            if (v_1830 and (type(v_1831) == "table")) then
                                for v_1832, v_1833 in pairs(v_1831) do
                                    if (type(v_1833) == "function") then
                                        local v_1834, v_1835 = pcall(v_1814, v_1833)
                                        if (((v_1834 and (type(v_1835) == "table")) and (((v_1835[9] == v_1812) or (v_1835[2] == v_1813)))) and (type(v_1835[1]) == "function")) then
                                            v_1818 = v_1835[1]
                                            break
                                        end
                                    end
                                end
                            end
                        end
                        if v_1818 then
                            break
                        end
                    end
                end
            end
            if (v_1818 and (type(v_1815) == "function")) then
                pcall(v_1815, v_1818, 1, false)
                pcall(v_1815, v_1818, 3, (-math.huge))
            end
            v_1806 = v_1813.ChildAdded:Connect(function(v_1836)
                if (not ((v_84.running and v_96.dashNoCooldown))) then
                    return
                end
                if ((v_1836.Name == "DashVelocity") or (v_1836.Name == "DashAttachment")) then
                    for v_1837, v_1838 in ipairs(v_1813:GetChildren()) do
                        if ((v_1838 ~= v_1836) and (v_1838.Name == v_1836.Name)) then
                            pcall(function()
                                v_1838:Destroy()
                            end)
                        end
                    end
                end
            end)
            if (v_1818 and (type(hookfunction) == "function")) then
                if (not table.find(v_1804, v_1818)) then
                    local v_1839
                    local v_1843, v_1844 = pcall(hookfunction, v_1818, v_1817(function(...)
                        if (v_84.running and v_96.dashNoCooldown) then
                            local v_1840 = v_15.Character
                            local v_1841 = (v_1840 and v_1840:FindFirstChildOfClass("Humanoid"))
                            local v_1842 = (v_1840 and v_1840:FindFirstChild("HumanoidRootPart"))
                            if (((((not v_1841) or (not v_1842)) or (v_1841.Health <= 0)) or v_1841.Sit) or v_1842.Anchored) then
                                return false
                            end
                            if ((v_1841:GetState() == Enum.HumanoidStateType.Dead) or v_15:GetAttribute("InPartyRoom")) then
                                return false
                            end
                            if v_11:GetFocusedTextBox() then
                                return false
                            end
                            return true
                        end
                        if v_1839 then
                            return v_1839(...)
                        end
                        return true
                    end))
                    if v_1843 then
                        v_1839 = v_1844
                        table.insert(v_1804, v_1818)
                    end
                end
            elseif (v_1818 and (type(v_1815) == "function")) then
                v_1805 = v_10.Heartbeat:Connect(function()
                    if (not ((v_84.running and v_96.dashNoCooldown))) then
                        return
                    end
                    pcall(v_1815, v_1818, 1, false)
                    pcall(v_1815, v_1818, 3, (-math.huge))
                end)
            end
        end
        v_88.setDashNoCooldown = v_1808
        local v_1845 = false
        local v_1846 = {}
        local v_1847
        v_1847 = function(v_1848)
            if (((v_1848 and (not v_1845)) and (type(hookfunction) == "function")) and v_71) then
                local v_1850 = ((((type(newcclosure) == "function") and newcclosure)) or function(v_1849)
                    return v_1849
                end)
                for v_1851, v_1852 in ipairs({ "GunController", "SwordController" }) do
                    local v_1853 = v_71:FindFirstChild(v_1852)
                    if v_1853 then
                        local v_1854, v_1855 = pcall(require, v_1853)
                        if ((v_1854 and (type(v_1855) == "table")) and (type(v_1855._shakeCamera) == "function")) then
                            local v_1856 = v_1855._shakeCamera
                            pcall(hookfunction, v_1856, v_1850(function(v_1857, ...)
                                if (v_84.running and v_96.noCamShake) then
                                    return
                                end
                                return v_1856(v_1857, ...)
                            end))
                        end
                    end
                end
                v_1845 = true
            end
            local v_1858 = (v_72 and v_72:FindFirstChild("CameraShake"))
            if (v_1858 and (type(getconnections) == "function")) then
                if v_1848 then
                    local v_1859, v_1860 = pcall(getconnections, v_1858.OnClientEvent)
                    if (v_1859 and (type(v_1860) == "table")) then
                        for v_1861, v_1862 in ipairs(v_1860) do
                            if pcall(function()
                                v_1862:Disable()
                            end) then
                                table.insert(v_1846, v_1862)
                            end
                        end
                    end
                else
                    for v_1863, v_1864 in ipairs(v_1846) do
                        pcall(function()
                            v_1864:Enable()
                        end)
                    end
                    v_1846 = {}
                end
            end
        end
        v_88.setNoCamShake = v_1847
        local v_1865 = nil
        v_88.applyQuestConfig = function(v_1866)
            if v_1866 then
                if (not v_1865) then
                    v_1865 = { weaponBoss = v_96.weaponBoss, farmGhosts = v_96.farmGhosts, farmBoss = v_96.farmBoss, farmPreta = v_96.farmPreta, farmSaming = v_96.farmSaming, farmBandits = v_96.farmBandits, farmUnder = v_96.farmUnder, farmGod = v_96.farmGod, gunFarm = v_96.gunFarm, autoMine = v_96.autoMine }
                end
                local v_1867 = tostring((v_96.questType or "Khmer (KhmerDagger)"))
                v_96.farmUnder = true
                v_96.farmGod = true
                if string.find(v_1867, "Khmer", 1, true) then
                    v_96.weaponBoss = "KhmerDagger"
                    v_96.farmGhosts = true
                    v_96.farmBoss = true
                    v_96.farmBandits = false
                    v_96.farmSaming = false
                    v_96.gunFarm = false
                    v_96.autoMine = true
                elseif string.find(v_1867, "Yantra", 1, true) then
                    v_96.weaponBoss = "YantraAxe"
                    v_96.farmGhosts = true
                    v_96.farmBoss = true
                    v_96.farmBandits = false
                    v_96.farmSaming = false
                    v_96.gunFarm = false
                    v_96.autoMine = true
                elseif string.find(v_1867, "SoulSky", 1, true) then
                    v_96.weaponBoss = "DaggerAxe"
                    v_96.farmBandits = true
                    v_96.farmBoss = true
                    v_96.farmSaming = true
                    v_96.farmGhosts = false
                    v_96.gunFarm = false
                elseif string.find(v_1867, "Muay", 1, true) then
                    v_96.weaponBoss = "MuayFists"
                    v_96.farmGhosts = true
                    v_96.farmPreta = true
                    v_96.farmBoss = false
                    v_96.farmBandits = false
                    v_96.farmSaming = false
                    v_96.gunFarm = false
                elseif string.find(v_1867, "Kot", 1, true) then
                    v_96.gunFarm = true
                    v_96.farmGhosts = true
                    v_96.farmBoss = false
                    v_96.farmBandits = false
                    v_96.farmSaming = false
                end
                v_513()
                v_731()
            elseif v_1865 then
                for v_1868, v_1869 in pairs(v_1865) do
                    v_96[v_1868] = v_1869
                end
                v_1865 = nil
                v_513()
                v_731()
            end
        end
        v_88.summonShrineBoss = function(v_1870)
            local v_1871 = tostring(((v_1870 or v_96.shrineBoss) or "Pop"))
            local v_1872 = v_12:FindFirstChild("ShrineSummonRemotes")
            local v_1873 = (v_1872 and v_1872:FindFirstChild("Summon"))
            if (not v_1873) then
                return false, "missing remote"
            end
            local v_1874 = workspace:FindFirstChild("TakhianSite")
            local v_1875 = (v_1874 and v_1874:FindFirstChild("SpiritHouse_A"))
            local v_1876 = (v_1875 and v_1875:FindFirstChild("ShrinePromptPart"))
            local v_1877 = (v_1876 and v_1876:FindFirstChild("ShrineSummonPrompt"))
            if ((not v_1877) and v_1874) then
                v_1877 = v_1874:FindFirstChild("ShrineSummonPrompt", true)
            end
            local v_1878 = (v_84.hrp or ((v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))))
            if ((v_1878 and v_1876) and (((v_1876.Position - v_1878.Position)).Magnitude > 14)) then
                v_84.travelNoclip = true
                v_84.sitWarpOnce(v_1878, (v_1876.Position + Vector3.new(0, 3, 5)), v_1876.Position, 0.25)
                v_84.travelNoclip = false
            end
            if (v_1877 and v_1877.Enabled) then
                pcall(v_84.firePromptZero, v_1877, 1, true)
                task.wait(0.18)
            end
            pcall(function()
                v_1873:FireServer(v_1871)
            end)
            return true, v_1871
        end
        local v_1879 = false
        local v_1880 = nil
        local v_1881 = 0
        task.spawn(function()
            while v_84.running do
                task.wait(1.5)
                local v_1882 = (v_70 and v_70:FindFirstChild("World"))
                local v_1883 = (v_1882 and (((v_1882:GetAttribute("BloodMoon") == true) or (v_1882:GetAttribute("ClosedNight") == true))))
                if ((v_96.autoEvent and (not v_621())) and (not v_84.ghostManualOff)) then
                    if (v_1883 and (not v_1879)) then
                        v_1879 = true
                        v_1880 = { farmGhosts = v_96.farmGhosts, farmBoss = v_96.farmBoss, farmUnder = v_96.farmUnder, farmGod = v_96.farmGod }
                        v_96.farmGhosts = true
                        v_96.farmBoss = true
                        v_96.farmUnder = true
                        v_96.farmGod = true
                        v_513()
                        v_731()
                        v_99("event · special night engaged")
                    elseif ((not v_1883) and v_1879) then
                        v_1879 = false
                        if v_1880 then
                            for v_1884, v_1885 in pairs(v_1880) do
                                v_96[v_1884] = v_1885
                            end
                            v_1880 = nil
                        end
                        v_513()
                        v_731()
                        v_99("event · special night ended")
                    end
                elseif v_1879 then
                    v_1879 = false
                    if v_1880 then
                        for v_1886, v_1887 in pairs(v_1880) do
                            v_96[v_1886] = v_1887
                        end
                        v_1880 = nil
                    end
                    v_513()
                    v_731()
                end
                if ((v_96.autoShrine and (not v_621())) and ((os.clock() - v_1881) > 12)) then
                    local v_1888 = workspace:FindFirstChild("Ghosts")
                    local v_1889 = (v_1888 and v_1888:FindFirstChild("Boss"))
                    local v_1890 = false
                    if v_1889 then
                        for v_1891, v_1892 in ipairs(v_1889:GetChildren()) do
                            local v_1893 = v_1892:FindFirstChildOfClass("Humanoid")
                            if (v_1893 and (v_1893.Health > 0)) then
                                v_1890 = true
                                break
                            end
                        end
                    end
                    if (not v_1890) then
                        v_1881 = os.clock()
                        task.spawn(function()
                            v_88.summonShrineBoss((v_96.shrineBoss or "Pop"))
                        end)
                    end
                end
            end
        end)
        local v_1894 = (((v_70 and v_70:FindFirstChild("Player")) and v_70.Player:FindFirstChild("Remotes")) and v_70.Player.Remotes:FindFirstChild("StatUpgrade"))
        task.spawn(function()
            while v_84.running do
                task.wait(1.5)
                if ((v_96.autoStat and v_1894) and (not v_621())) then
                    local v_1895 = (tonumber(v_15:GetAttribute("StatPoints")) or 0)
                    if (v_1895 > 0) then
                        local v_1896 = tostring((v_96.autoStatId or "MaxHealth"))
                        pcall(function()
                            v_1894:FireServer(v_1896, v_1895)
                        end)
                    end
                end
            end
        end)
    end)()
    task.spawn(function()
        while v_84.running do
            task.wait(1.5)
            if ((((((v_96.autoCampfire and (not v_96.autoLoop)) and (not v_84.retreating)) and (not v_84.campBusy)) and (not v_498())) and (not v_96.digOn)) and (not v_621())) then
                local v_1897 = v_15.Character
                local v_1898 = (v_1897 and v_1897:FindFirstChildOfClass("Humanoid"))
                if (v_1898 and (v_1898.Health > 0)) then
                    pcall(v_1688)
                end
            end
        end
    end)
    task.spawn(function()
        local v_1899 = 0
        while v_84.running do
            task.wait(0.3)
            if (not v_621()) then
                local v_1900 = v_15.Character
                local v_1901 = (v_1900 and v_1900:FindFirstChildOfClass("Humanoid"))
                if ((((v_96.lowHpOn and (not v_84.retreating)) and v_1901) and (v_1901.Health > 0)) and (v_1901.MaxHealth > 0)) then
                    local v_1902 = (os.clock() < ((v_84.godGraceUntil or 0)))
                    local v_1903 = (v_96.godMode or ((v_96.farmGod and ((v_498() or v_1902)))))
                    if (not v_1903) then
                        local v_1904 = ((v_1901.Health / v_1901.MaxHealth) * 100)
                        if (v_1904 <= ((v_96.lowHpPct or 35))) then
                            task.spawn(v_1482, string.format("hp %.0f%%", v_1904))
                        end
                    end
                end
                if ((os.clock() - v_1899) > 1.5) then
                    v_1899 = os.clock()
                    if ((v_96.exitOn and (not v_84.exitVoted)) and v_1414) then
                        local v_1905 = v_1432()
                        local v_1906 = (tonumber(v_96.exitDay) or 0)
                        if ((v_1906 > 0) and (v_1905 >= v_1906)) then
                            local v_1907 = v_84.exitVoteState
                            if ((not v_1907) or ((os.clock() - ((v_84.exitVoteAt or 0))) > 4)) then
                                pcall(function()
                                    v_1414:FireServer("Get")
                                end)
                                v_84.exitVoteAt = os.clock()
                            elseif ((v_1907.voted or v_1907.countdown) or v_1907.leaving) then
                                v_84.exitVoted = true
                            elseif ((v_1907.available and (not v_1907.closed)) and ((os.clock() - ((v_84.lastExitVoteSentAt or 0))) > 5)) then
                                v_84.lastExitVoteSentAt = os.clock()
                                pcall(function()
                                    v_1414:FireServer("Vote")
                                end)
                                pcall(function()
                                    v_1414:FireServer("Get")
                                end)
                                v_99(string.format("exit · world day %d hit target %d — vote sent", v_1905, v_1906))
                            end
                        end
                    end
                end
            end
        end
    end)
    task.spawn(function()
        while v_84.running do
            if (not v_96.bossEvade) then
                task.wait(0.25)
                continue
            end
            task.wait(((v_96.lowLagMode and 0.12) or 0.06))
            if ((not v_84.retreating) and (not v_621())) then
                pcall(v_1723)
            end
        end
    end)
    v_88.worldHour = v_1429
    v_88.worldDay = v_1432
    v_88.isDaytime = v_1433
    v_88.attrNum = v_1425
    v_88.hasPickaxe = v_1514
    v_88.startScheduler = v_1716
    v_88.stopScheduler = v_1709
    v_88.syncFarmState = v_731
    v_88.farmBlocked = v_621
    v_88.hardBlocked = v_622
    v_88.stopFarm = v_623
    v_88.craftTask = v_1676
    v_88.chopOnce = v_1556
    v_88.mineOnce = v_1597
    v_88.huntOnce = v_1642
    v_88.doRetreat = v_1482
    v_88.lightFire = v_1466
    v_88.topUpFire = v_1449
    v_88.campfireTask = v_1688
    v_88.installAutoHooks = v_1785
    v_88.reinstallAutoHooks = function()
        v_1730 = false
        v_1785()
    end
    v_88.evadeBoss = v_1723
    v_88.nearestRockAny = v_1533
    v_88.nearestTree = v_1545
    v_88.ghostModelsNear = v_1501
    v_88.firePrompt = v_1440
    v_88.findPromptIn = v_1435
    v_88.EXIT_VOTE = v_1414
end)()
;(function()
    local v_1908 = { ghost = true, boss = true, beast = true, bandit = true }
    local v_1909 = { 0, 0.4, (-0.4), 0.8, (-0.8), 1.2, (-1.2), 1.6, (-1.6), 2.2, (-2.2), math.pi }
    local v_1910 = (v_72 and v_72:FindFirstChild("RagdollImpulse"))
    local v_1911 = false
    local v_1912 = {}
    local v_1913 = 0
    local v_1914
    v_1914 = function(v_1915)
        if (v_1911 == v_1915) then
            return
        end
        if v_1915 then
            if ((type(getconnections) ~= "function") or (not v_1910)) then
                return
            end
            local v_1916, v_1917 = pcall(getconnections, v_1910.OnClientEvent)
            if ((not v_1916) or (type(v_1917) ~= "table")) then
                return
            end
            v_1912 = {}
            for v_1918, v_1919 in ipairs(v_1917) do
                local v_1920 = pcall(function()
                    v_1919:Disable()
                end)
                if (not v_1920) then
                    v_1920 = pcall(function()
                        v_1919.Disable(v_1919)
                    end)
                end
                if v_1920 then
                    table.insert(v_1912, v_1919)
                end
            end
            v_1911 = true
        else
            for v_1921, v_1922 in ipairs(v_1912) do
                local v_1923 = pcall(function()
                    v_1922:Enable()
                end)
                if (not v_1923) then
                    pcall(function()
                        v_1922.Enable(v_1922)
                    end)
                end
            end
            v_1912 = {}
            v_1911 = false
        end
    end
    v_88.setRagdollBlock = v_1914
    local v_1924
    v_1924 = function()
        return (v_96.ghostWard and (not ((v_96.farmUnder and v_498()))))
    end
    local v_1925
    v_1925 = function(v_1926, v_1927)
        local v_1928 = {}
        for v_1929, v_1930 in ipairs(v_121()) do
            if v_1908[v_1930.kind] then
                for v_1931, v_1932 in ipairs(v_1930.folder:GetChildren()) do
                    local v_1933 = v_84.targetPartOf(v_1932)
                    local v_1934 = v_1932:FindFirstChildOfClass("Humanoid")
                    if (((v_1933 and v_1934) and (v_1934.Health > 0)) and (v_1932:GetAttribute("Dissolving") ~= true)) then
                        local v_1935 = (v_129(v_1932, v_1933) or v_1933.Position)
                        local v_1936 = ((v_1935 - v_1926.Position)).Magnitude
                        if (v_1936 <= v_1927) then
                            table.insert(v_1928, { model = v_1932, part = v_1933, hum = v_1934, dist = v_1936, pos = v_1935, kind = v_1930.kind })
                        end
                    end
                end
            end
        end
        return v_1928
    end
    local v_1937
    v_1937 = function(v_1938, v_1939, v_1940)
        local v_1941 = (v_1938.Position.X + (math.cos(v_1939) * v_1940))
        local v_1942 = (v_1938.Position.Z + (math.sin(v_1939) * v_1940))
        local v_1943 = (v_1938.Position.Y + 140)
        local v_1944 = v_328(Vector3.new(v_1941, v_1943, v_1942), v_1943)
        if (not v_1944) then
            return nil
        end
        if (math.abs((v_1944.Y - v_1938.Position.Y)) > 180) then
            return nil
        end
        return Vector3.new(v_1941, (v_1944.Y + 3), v_1942)
    end
    local v_1945
    v_1945 = function()
        local v_1946 = os.clock()
        if ((v_1946 - v_1913) < 0.25) then
            return
        end
        local v_1947 = v_15.Character
        local v_1948 = (v_1947 and v_1947:FindFirstChildOfClass("Humanoid"))
        local v_1949 = (v_84.hrp or ((v_1947 and v_1947:FindFirstChild("HumanoidRootPart"))))
        if ((((not v_1948) or (not v_1949)) or (not v_1949.Parent)) or (v_1948.Health <= 0)) then
            return
        end
        local v_1950 = math.clamp((v_96.wardRadius or 120), 20, 200)
        local v_1951 = math.clamp((v_96.wardStep or 120), 30, 400)
        local v_1952 = v_1925(v_1949, ((v_1950 + v_1951) + 80))
        local v_1953, v_1954
        for v_1955, v_1956 in ipairs(v_1952) do
            if ((not v_1954) or (v_1956.dist < v_1954)) then
                v_1953, v_1954 = v_1956, v_1956.dist
            end
        end
        if ((not v_1953) or (v_1954 > v_1950)) then
            return
        end
        local v_1957, v_1958 = 0, 0
        for v_1959, v_1960 in ipairs(v_1952) do
            if (v_1960.dist <= (v_1950 * 1.6)) then
                local v_1961 = (v_1949.Position.X - v_1960.pos.X)
                local v_1962 = (v_1949.Position.Z - v_1960.pos.Z)
                local v_1963 = math.sqrt(((v_1961 * v_1961) + (v_1962 * v_1962)))
                if (v_1963 < 0.5) then
                    v_1961, v_1962 = (math.random() - 0.5), (math.random() - 0.5)
                    v_1963 = math.max(math.sqrt(((v_1961 * v_1961) + (v_1962 * v_1962))), 0.01)
                end
                local v_1964 = ((((v_1950 * 1.6) - v_1960.dist)) / ((v_1950 * 1.6)))
                v_1957 += ((v_1961 / v_1963) * v_1964)
                v_1958 += ((v_1962 / v_1963) * v_1964)
            end
        end
        local v_1965 = (((((v_1957 == 0) and (v_1958 == 0))) and (((math.random() * math.pi) * 2))) or math.atan2(v_1958, v_1957))
        local v_1966, v_1967
        for v_1968, v_1969 in ipairs(v_1909) do
            local v_1970 = v_1937(v_1949, (v_1965 + v_1969), v_1951)
            if v_1970 then
                local v_1971 = math.huge
                for v_1972, v_1973 in ipairs(v_1952) do
                    local v_1974 = ((v_1973.pos - v_1970)).Magnitude
                    if (v_1974 < v_1971) then
                        v_1971 = v_1974
                    end
                end
                if ((not v_1967) or (v_1971 > v_1967)) then
                    v_1967, v_1966 = v_1971, v_1970
                end
                if (v_1971 >= (v_1950 + 30)) then
                    break
                end
            end
        end
        if (not v_1966) then
            v_1966 = (v_1949.Position + Vector3.new((math.cos(v_1965) * v_1951), 0, (math.sin(v_1965) * v_1951)))
        end
        v_1913 = v_1946
        v_84.sitWarpOnce(v_1949, v_1966, v_1953.pos, 0.08)
        v_291.wards = (((v_291.wards or 0)) + 1)
    end
    task.spawn(function()
        while v_84.running do
            local v_1975 = (((not v_621())) and v_1924())
            local v_1976 = (v_96.godMode or ((v_96.farmGod and ((v_498() or (os.clock() < ((v_84.godGraceUntil or 0))))))))
            if ((((not v_1975) and (not v_1976)) and (not v_1911)) and (not v_1370)) then
                task.wait(0.25)
                continue
            end
            task.wait(0.05)
            local v_1977 = (v_1975 or v_1976)
            if (v_1977 or v_1911) then
                pcall(v_1914, v_1977)
            end
            if ((v_1976 and v_1368) and (not v_84.farmAttackWindow)) then
                local v_1978 = v_84.hrp
                local v_1979 = (v_197() ~= nil)
                local v_1980 = false
                if (v_1978 and v_1979) then
                    for v_1981, v_1982 in ipairs(v_121()) do
                        if v_1908[v_1982.kind] then
                            for v_1983, v_1984 in ipairs(v_1982.folder:GetChildren()) do
                                local v_1985 = v_1984:FindFirstChild("HumanoidRootPart")
                                local v_1986 = v_1984:FindFirstChildOfClass("Humanoid")
                                if (((v_1985 and v_1986) and (v_1986.Health > 0)) and (((v_1985.Position - v_1978.Position)).Magnitude <= 22)) then
                                    v_1980 = true
                                    break
                                end
                            end
                        end
                        if v_1980 then
                            break
                        end
                    end
                end
                if (v_1980 and (not v_1370)) then
                    v_1370 = true
                    pcall(function()
                        v_1368:FireServer(true)
                    end)
                elseif ((not v_1980) and v_1370) then
                    v_1370 = false
                    pcall(function()
                        v_1368:FireServer(false)
                    end)
                end
            elseif (v_1370 and v_1368) then
                v_1370 = false
                pcall(function()
                    v_1368:FireServer(false)
                end)
            end
            if ((v_1975 and (not v_498())) and (not ((v_84.farmAttackWindow and (os.clock() < ((v_84.farmAttackUntil or 0))))))) then
                pcall(v_1945)
            end
        end
        if (v_1370 and v_1368) then
            v_1370 = false
            pcall(function()
                v_1368:FireServer(false)
            end)
        end
        pcall(v_1914, false)
    end)
end)()
local v_1987 = {}
;(function()
    local v_1988 = game:GetService("TeleportService")
    local v_1989 = game:GetService("VirtualInputManager")
    local v_1990 = game:GetService("HttpService")
    local v_1991 = 88776416366388
    local v_1992 = "forest_hub"
    local v_1993
    v_1993 = function()
        if (game.PlaceId == v_1991) then
            return true
        end
        return (((workspace:FindFirstChild("Map_Forest") ~= nil) or (workspace:FindFirstChild("Animals") ~= nil)) or (workspace:FindFirstChild("Ghosts") ~= nil))
    end
    local v_1994
    v_1994 = function()
        return (v_1992 .. ("/" .. (tostring(v_15.UserId) .. "_route.json")))
    end
    local v_1995
    v_1995 = function()
        return (v_1992 .. ("/" .. (tostring(v_15.UserId) .. "_chests.json")))
    end
    local v_1996
    v_1996 = function()
        if (type(makefolder) == "function") then
            pcall(makefolder, v_1992)
        end
    end
    local v_1997
    v_1997 = function(v_1998, v_1999)
        local v_2000 = v_84.window
        if v_2000 then
            pcall(function()
                v_2000:SetFlag(v_1998, v_1999)
            end)
        end
    end
    local v_2001
    v_2001 = function()
        if (type(writefile) ~= "function") then
            return
        end
        v_1996()
        local v_2002 = { account = tostring(v_15.UserId), phase = v_84.routePhase, cycles = v_84.routeCycles, inForest = v_1993(), needAmmo = v_84.needAmmo, at = os.time() }
        local v_2003, v_2004 = pcall(function()
            return v_1990:JSONEncode(v_2002)
        end)
        if (v_2003 and (type(v_2004) == "string")) then
            pcall(writefile, v_1994(), v_2004)
        end
    end
    local v_2005
    v_2005 = function()
        if ((type(readfile) ~= "function") or (type(isfile) ~= "function")) then
            return
        end
        local v_2008 = pcall(function()
            if (not isfile(v_1994())) then
                return
            end
            local v_2006 = readfile(v_1994())
            if ((type(v_2006) ~= "string") or (v_2006 == "")) then
                return
            end
            local v_2007 = v_1990:JSONDecode(v_2006)
            if (type(v_2007) ~= "table") then
                return
            end
            if (type(v_2007.cycles) == "number") then
                v_84.routeCycles = v_2007.cycles
            end
            if (((v_2007.inForest == false) and (type(v_2007.phase) == "string")) and (v_2007.phase ~= "idle")) then
                v_84.routePhase = v_2007.phase
                if ((v_84.routePhase == "lobby") and v_96.routeLoop) then
                    v_84.needAmmo = (v_84.needAmmo or (v_2007.needAmmo == true))
                end
            end
        end)
        if (not v_2008) then
            v_84.routePhase = "idle"
        end
    end
    local v_2009 = (v_1992 .. "/autoload.luau")
    local v_2010
    v_2010 = function()
        if (type(isfile) ~= "function") then
            return false
        end
        local v_2011, v_2012 = pcall(isfile, v_2009)
        return (v_2011 and (v_2012 == true))
    end
    local v_2013
    v_2013 = function(v_2014)
        if ((type(v_2014) ~= "string") or (not string.match(v_2014, "^https?://%S+$"))) then
            return nil
        end
        local v_2015, v_2016 = pcall(function()
            return game:HttpGet(v_2014)
        end)
        if (((((not v_2015) or (type(v_2016) ~= "string")) or (v_2016 == ""))) and (type(v_1990.GetAsync) == "function")) then
            v_2015, v_2016 = pcall(function()
                return v_1990:GetAsync(v_2014)
            end)
        end
        if ((v_2015 and (type(v_2016) == "string")) and ((#v_2016) > 0)) then
            return v_2016
        end
        return nil
    end
    local v_2017
    v_2017 = function(v_2018)
        if (type(writefile) ~= "function") then
            return false, "writefile unavailable"
        end
        local v_2019 = (((type(v_96.hubUrl) == "string") and v_96.hubUrl) or "")
        if (v_2019 == "") then
            if v_2010() then
                return true, "autoload.luau already installed"
            end
            return false, "no hubUrl and no autoload.luau"
        end
        local v_2020 = v_2013(v_2019)
        if (not v_2020) then
            return false, "fetch failed or empty source"
        end
        v_1996()
        local v_2021 = pcall(writefile, v_2009, v_2020)
        if (not v_2021) then
            return false, "write failed"
        end
        if (not v_2018) then
            v_99(("reload · autoload installed (" .. (tostring((#v_2020)) .. " bytes)")))
        end
        return true, "installed"
    end
    local v_2022
    v_2022 = function()
        if (type(queue_on_teleport) ~= "function") then
            return false
        end
        local v_2023 = (((type(v_96.hubUrl) == "string") and v_96.hubUrl) or "")
        local v_2024
        if (v_2023 ~= "") then
            v_2024 = string.format("loadstring(game:HttpGet(%q))()", v_2023)
            if (not v_2010()) then
                task.spawn(function()
                    pcall(v_2017, true)
                end)
            end
        elseif v_2010() then
            v_2024 = ("local ok, src = pcall(function() return readfile(\"" .. (v_2009 .. ("\") end) " .. "if ok and type(src) == \"string\" and src ~= \"\" then local fn = loadstring(src) if fn then pcall(fn) end end")))
        else
            v_99("reload · no hubUrl and no forest_hub/autoload.luau — reload skipped")
            return false
        end
        return (pcall(queue_on_teleport, v_2024))
    end
    local v_2025 = { exit = { "exit", "leave", "lobby", "return", "ออก", "กลับ", "ล็อบบี้", "จบรอบ", "หนี" }, enter = { "enter", "play", "start", "join", "forest", "เข้าป่า", "เริ่ม", "เล่น", "ออกเดินทาง" }, sell = { "sell", "ขาย", "trade", "merchant", "พ่อค้า" }, meat = { "meat", "เนื้อ", "sellmeat", "sell_meat" }, wood = { "wood", "ไม้", "sellwood", "sell_wood" }, iron = { "iron", "เหล็ก", "ore", "selliron", "sell_iron" }, ammo = { "ammo", "shell", "bullet", "กระสุน", "ซื้อกระสุน" }, perk = { "perk", "roll", "สุ่ม", "พร", "shaman", "หมอผี", "ยันต์" }, upgrade = { "upgrade", "อัปเกรด", "ตี", "forge", "smith", "ช่าง", "เสริมแกร่ง" }, spark = { "spark", "flint", "จุดไฟ", "ก่อไฟ", "ignite", "lightfire", "light the fire", "ไฟ" }, grill = { "grill", "roast", "cook", "ย่าง", "ปิ้ง", "เนื้อ" }, eat = { "eat", "food", "กิน", "อาหาร", "berry", "ผลไม้" }, chest = { "chest", "open", "gift", "หีบ", "เปิด", "ขุด", "ของขวัญ", "loot", "treasure" }, possess = { "possess", "seance", "medium", "สิง", "ทรง", "เข้าทรง", "ผี" } }
    local v_2026 = { at = 0, list = {} }
    local v_2027 = { "DigSites", "LocalDigSites", "BanditDrops", "RoastSpots", "CraftingStations", "TreeWalls", "TakhianSite", "HunterCamp", "SleepSpot", "CraftTableAnchor", "UpTreeFireBox", "WanderingMerchant", "TeleportZones", "GhostProps", "UpTree" }
    local v_2028
    v_2028 = function()
        local v_2029 = os.clock()
        if ((v_2029 - v_2026.at) < 0.25) then
            return v_2026.list
        end
        v_2026.at = v_2029
        v_2026.list = {}
        local v_2030 = v_2026.list
        local v_2031 = {}
        local v_2032
        v_2032 = function(v_2033)
            if (not v_2033) then
                return
            end
            for v_2034, v_2035 in ipairs(v_2033:GetDescendants()) do
                if (v_2035:IsA("ProximityPrompt") and (not v_2031[v_2035])) then
                    v_2031[v_2035] = true
                    v_2030[((#v_2030) + 1)] = v_2035
                end
            end
        end
        for v_2036, v_2037 in ipairs(v_2027) do
            v_2032(workspace:FindFirstChild(v_2037))
        end
        for v_2038, v_2039 in ipairs(workspace:GetChildren()) do
            if (v_2039.Name == "DigSite") then
                v_2032(v_2039)
            elseif (((v_2039.Name ~= "Map_Forest") and (v_2039.Name ~= "Animals")) and (v_2039.Name ~= "Ghosts")) then
                local v_2040 = ((v_2039:IsA("ProximityPrompt") and v_2039) or v_2039:FindFirstChildWhichIsA("ProximityPrompt", true))
                if (v_2040 and (not v_2031[v_2040])) then
                    v_2031[v_2040] = true
                    v_2030[((#v_2030) + 1)] = v_2040
                end
            end
        end
        return v_2030
    end
    local v_2041
    v_2041 = function(v_2042)
        local v_2043 = ((v_2042.Parent and v_2042.Parent.Name) or "")
        return string.lower((v_2042.Name .. (" " .. (tostring(v_2042.ObjectText) .. (" " .. (tostring(v_2042.ActionText) .. (" " .. v_2043)))))))
    end
    local v_2044
    v_2044 = function(v_2045, v_2046, v_2047)
        local v_2048, v_2049
        for v_2050, v_2051 in ipairs(v_2028()) do
            if (v_2051.Enabled and v_2051.Parent) then
                local v_2052 = v_2041(v_2051)
                local v_2053 = false
                for v_2054, v_2055 in ipairs(v_2045) do
                    if string.find(v_2052, v_2055, 1, true) then
                        v_2053 = true
                        break
                    end
                end
                if v_2053 then
                    local v_2056 = ((v_2051.Parent:IsA("BasePart") and v_2051.Parent) or v_2051.Parent:FindFirstChildWhichIsA("BasePart", true))
                    local v_2057 = 0
                    if (v_2046 and v_2056) then
                        v_2057 = ((v_2056.Position - v_2046)).Magnitude
                    elseif v_2046 then
                        v_2057 = 1e6
                    end
                    if ((not v_2046) or (v_2057 <= ((v_2047 or 400)))) then
                        if ((not v_2048) or (v_2057 < v_2049)) then
                            v_2048, v_2049 = v_2051, v_2057
                        end
                    end
                end
            end
        end
        return v_2048, v_2049
    end
    local v_2058
    v_2058 = function(v_2059, v_2060)
        if (not v_2059) then
            return nil
        end
        for v_2061, v_2062 in ipairs(v_2059:GetDescendants()) do
            if (v_2062:IsA("ProximityPrompt") and v_2062.Enabled) then
                local v_2063 = v_2041(v_2062)
                for v_2064, v_2065 in ipairs((v_2060 or { "" })) do
                    if string.find(v_2063, v_2065, 1, true) then
                        return v_2062
                    end
                end
            end
        end
        return nil
    end
    local v_2066
    v_2066 = function(v_2067)
        local v_2068 = (v_2067 and v_2067.Parent)
        if (not v_2068) then
            return nil
        end
        if v_2068:IsA("BasePart") then
            return v_2068
        end
        return v_2068:FindFirstChildWhichIsA("BasePart", true)
    end
    local v_2069
    v_2069 = function(v_2070)
        if ((not v_2070) or (not v_2070.Enabled)) then
            return false
        end
        local v_2071 = pcall(v_84.firePromptZero, v_2070, 1, true)
        return v_2071
    end
    local v_2072
    v_2072 = function(v_2073, v_2074, v_2075)
        if (not v_2073) then
            return false
        end
        local v_2076 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
        local v_2077 = v_2066(v_2073)
        if ((v_2076 and v_2077) and (((v_2077.Position - v_2076.Position)).Magnitude > 6)) then
            v_84.travelNoclip = true
            v_84.sitWarpOnce(v_2076, (v_2077.Position + Vector3.new(0, 3, 4)), v_2077.Position, 0.22)
            v_84.travelNoclip = false
        end
        local v_2078 = false
        for v_2079 = 1, math.max(1, (v_2075 or 1)), 1 do
            if v_2073.Enabled then
                v_2078 = (v_2069(v_2073) or v_2078)
                task.wait(0.16)
            end
        end
        if v_2078 then
            v_99(("lobby · prompt " .. (tostring(v_2073.Name) .. (((v_2074 and ((" (" .. (v_2074 .. ")")))) or "")))))
        end
        return v_2078
    end
    local v_2080
    v_2080 = function(v_2081, v_2082)
        v_99(("lobby · blind remote refused (" .. (table.concat((v_2081 or {}), "/") .. ")")))
        return false
    end
    local v_2083
    v_2083 = function(v_2084, v_2085, v_2086)
        local v_2087 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
        if (not v_2087) then
            return false
        end
        local v_2088 = v_2044(v_2084, v_2087.Position, 2500)
        if (not v_2088) then
            v_99(("lobby · no prompt for " .. v_2085))
            return false
        end
        return v_2072(v_2088, v_2085, v_2086)
    end
    v_1987.lobbySell = function()
        local v_2089 = false
        if v_96.sellMeat then
            v_2089 = (v_2083(v_2025.meat, "sell meat", 2) or v_2089)
        end
        if v_96.sellWood then
            v_2089 = (v_2083(v_2025.wood, "sell wood", 2) or v_2089)
        end
        if v_96.sellIron then
            v_2089 = (v_2083(v_2025.iron, "sell iron", 2) or v_2089)
        end
        if (not v_2089) then
            v_2089 = v_2083(v_2025.sell, "sell", 2)
        end
        return v_2089
    end
    v_1987.lobbyBuyAmmo = function()
        local v_2090 = math.clamp((tonumber(v_96.ammoBuyCount) or 2), 1, 20)
        local v_2091 = v_2083(v_2025.ammo, "buy ammo", v_2090)
        if v_2091 then
            v_84.needAmmo = false
            task.wait(0.2)
        end
        return v_2091
    end
    v_1987.lobbyPerks = function()
        if (not v_96.rollPerk) then
            return false
        end
        local v_2092 = math.clamp((tonumber(v_96.perkRolls) or 1), 1, 10)
        local v_2093 = v_2083(v_2025.perk, "perk roll", v_2092)
        if v_2093 then
            task.wait(0.25)
        end
        return v_2093
    end
    v_1987.lobbyUpgrade = function()
        if (not v_96.upgradeWeapon) then
            return false
        end
        local v_2094 = tostring((v_96.upgradeItem or "Machete"))
        local v_2095 = v_457.find(v_2094)
        if v_2095 then
            local v_2096 = v_15.Character
            local v_2097 = (v_2096 and v_2096:FindFirstChildOfClass("Humanoid"))
            if (v_2097 and (v_2095.Parent ~= v_2096)) then
                pcall(function()
                    v_2097:EquipTool(v_2095)
                end)
                task.wait(0.15)
            end
        end
        local v_2098 = v_2083(v_2025.upgrade, ("upgrade " .. v_2094), 1)
        return v_2098
    end
    v_1987.lobbyEnterForest = function()
        local v_2099 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
        local v_2100 = ((v_2099 and v_2044(v_2025.enter, v_2099.Position, 2500)) or nil)
        if v_2100 then
            v_2072(v_2100, "enter forest", 1)
            v_84.routePhase = "forest"
            v_84.routePending = false
            v_84.routeStartedAt = os.clock()
            v_2001()
            return true
        end
        v_2022()
        v_84.routePhase = "forest"
        v_84.routePending = false
        v_84.routeStartedAt = os.clock()
        v_2001()
        local v_2101 = pcall(function()
            v_1988:Teleport(v_1991, v_15)
        end)
        if (not v_2101) then
            pcall(function()
                v_1988:TeleportAsync(v_1991, { v_15 })
            end)
        end
        v_99(("lobby · enter forest teleport=" .. tostring(v_2101)))
        return v_2101
    end
    v_1987.requestLobby = function(v_2102)
        if (v_84.routePhase == "exiting") then
            return false
        end
        v_84.routePhase = "exiting"
        v_84.routePending = true
        v_84.routeReason = (v_2102 or "manual")
        v_2001()
        v_2022()
        if v_88.EXIT_VOTE then
            pcall(function()
                v_88.EXIT_VOTE:FireServer("Vote")
            end)
        end
        local v_2103 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
        local v_2104 = ((v_2103 and v_2044(v_2025.exit, v_2103.Position, 3000)) or nil)
        if v_2104 then
            v_2072(v_2104, "exit to lobby", 1)
        end
        if (((not v_2104)) and (((tonumber(v_96.lobbyPlaceId) or 0)) > 0)) then
            local v_2105 = tonumber(v_96.lobbyPlaceId)
            local v_2106 = pcall(function()
                v_1988:Teleport(v_2105, v_15)
            end)
            if (not v_2106) then
                pcall(function()
                    v_1988:TeleportAsync(v_2105, { v_15 })
                end)
            end
        end
        v_99(("route · leaving forest (" .. (tostring(v_2102) .. ")")))
        return true
    end
    local v_2107
    v_2107 = function()
        v_84.lobbyBusy = true
        pcall(v_1987.lobbySell)
        if v_96.rollPerk then
            pcall(v_1987.lobbyPerks)
        end
        if v_96.upgradeWeapon then
            pcall(v_1987.lobbyUpgrade)
        end
        if (v_96.buyAmmo or v_84.needAmmo) then
            pcall(v_1987.lobbyBuyAmmo)
        end
        v_84.lobbyBusy = false
        if (not v_1993()) then
            v_84.routePhase = "lobby"
            v_2001()
        end
    end
    local v_2108 = {}
    local v_2109
    v_2109 = function(v_2110)
        local v_2111 = ((v_2110 and v_2110.Name) or "Double Barrel")
        local v_2112 = v_2108[v_2111]
        if (v_2112 ~= nil) then
            return (((v_2112 ~= false) and v_2112) or nil)
        end
        local v_2113
        pcall(function()
            local v_2114 = ((v_70 and v_70.Combat) and v_70.Combat:FindFirstChild("GunConfig"))
            if v_2114 then
                local v_2115, v_2116 = pcall(require, v_2114)
                if (v_2115 and (type(v_2116) == "table")) then
                    if (type(v_2116.For) == "function") then
                        v_2113 = v_2116.For(v_2111)
                    end
                    if (((type(v_2113) ~= "table") and (type(v_2116.ToolOverrides) == "table")) and (type(v_2116.ToolOverrides[v_2111]) == "table")) then
                        v_2113 = v_2116.ToolOverrides[v_2111]
                    end
                    if ((type(v_2113) ~= "table") and (type(v_2116[v_2111]) == "table")) then
                        v_2113 = v_2116[v_2111]
                    end
                    if (type(v_2113) ~= "table") then
                        v_2113 = v_2116
                    end
                end
            end
        end)
        v_2108[v_2111] = (v_2113 or false)
        return v_2113
    end
    local v_2117
    v_2117 = function(v_2118)
        local v_2119 = v_2109(v_2118)
        local v_2120 = (((v_2119 and (type(v_2119.Shot) == "table")) and v_2119.Shot) or nil)
        local v_2121 = (v_2120 and tonumber(((v_2120.Range or v_2120.HitRange) or v_2120.MaxRange)))
        if ((not v_2121) or (v_2121 <= 0)) then
            v_2121 = (v_2119 and tonumber(((((v_2119.Range or v_2119.MaxRange) or v_2119.Distance) or v_2119.HitRange) or v_2119.FalloffRange)))
        end
        if (v_2121 and (v_2121 > 0)) then
            return math.clamp(v_2121, 20, 2000)
        end
        return math.clamp((tonumber(v_96.gunRange) or 400), 30, 2000)
    end
    v_1987.gunIntervalFor = function(v_2122)
        local v_2123 = v_2109(v_2122)
        local v_2124 = (((v_2123 and (type(v_2123.Shot) == "table")) and v_2123.Shot) or nil)
        local v_2125 = (tonumber(v_96.gunRate) or 0.12)
        local v_2126 = ((v_2124 and tonumber(v_2124.MinInterval)) or 0)
        local v_2127 = ((v_2123 and tonumber(v_2123.FireCooldown)) or 0)
        if v_96.bypassKillAura then
            v_2126 = math.max(v_2126, v_2127, 0.2)
        end
        return math.max(0.06, v_2125, v_2126)
    end
    v_88.gunIntervalFor = v_1987.gunIntervalFor
    local v_2128
    v_2128 = function(v_2129, v_2130)
        local v_2131 = (v_2129 and (((v_2129:FindFirstChild("Muzzle", true) or v_2129:FindFirstChild("Barrel", true)) or v_2129:FindFirstChild("Handle"))))
        if (v_2131 and v_2131:IsA("BasePart")) then
            return v_2131.Position
        end
        local v_2132 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
        if v_2132 then
            return ((v_2132.Position + (v_2132.CFrame.LookVector * 1.2)) + Vector3.new(0, 0.9, 0))
        end
        return ((v_2130 and v_2130.Position) or nil)
    end
    local v_2133
    v_2133 = function(v_2134, v_2135, v_2136, v_2137)
        if ((not v_2137) or (not v_2136)) then
            return false
        end
        local v_2138 = v_2128(v_2134, v_2137)
        if (not v_2138) then
            return false
        end
        local v_2139 = (((v_129(v_2135, v_2136) or v_2136.Position)) - v_2138)
        if (v_2139.Magnitude < 1) then
            return false
        end
        local v_2140 = RaycastParams.new()
        v_2140.FilterType = Enum.RaycastFilterType.Exclude
        v_2140.FilterDescendantsInstances = { v_15.Character, v_2135 }
        local v_2141 = workspace:Raycast(v_2138, v_2139, v_2140)
        return (v_2141 ~= nil)
    end
    local v_2142
    v_2142 = function(v_2143, v_2144)
        local v_2145 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
        if ((not v_2145) or (not v_2144)) then
            return nil
        end
        local v_2146 = v_2117(v_2143)
        local v_2147 = v_288()
        local v_2148 = (tonumber(v_96.silentFov) or 180)
        if (v_2148 <= 0) then
            v_2148 = 180
        end
        local v_2149 = (not v_498())
        local v_2150, v_2151
        for v_2152, v_2153 in ipairs(v_165()) do
            if (v_494(v_2153.kind, (v_2153.model and v_2153.model.Name)) or ((v_2149 and (v_2153.kind == "animal")))) then
                local v_2154 = ((v_2153.model:FindFirstChild("Head") or v_2153.model:FindFirstChild("KrasueHead")) or v_2153.part)
                local v_2155 = ((v_2153.pos or v_129(v_2153.model, v_2153.part)) or v_2154.Position)
                local v_2156 = ((v_2155 - v_2145.Position)).Magnitude
                if (v_2156 <= v_2146) then
                    local v_2157 = v_2133(v_2143, v_2153.model, v_2154, v_2144)
                    local v_2158 = v_279(v_2155, v_2145.Position, v_2147, v_2148)
                    local v_2159 = ((v_2156 + (((v_2157 and 10000) or 0))) + (((v_2158 and 0) or 4000)))
                    if ((not v_2151) or (v_2159 < v_2151)) then
                        v_2151 = v_2159
                        v_2150 = { entry = v_2153, part = v_2154, pos = v_2155, dist = v_2156, blocked = v_2157 }
                    end
                end
            end
        end
        return v_2150
    end
    v_1987.nearestGunMoveTarget = function(v_2160, v_2161)
        local v_2162 = (not v_498())
        local v_2163 = math.clamp((tonumber(v_96.farmRange) or 1500), 100, 5000)
        local v_2164, v_2165
        for v_2166, v_2167 in ipairs(v_165()) do
            local v_2168 = (((((v_2167.kind == "boss") or (v_2167.kind == "beast"))) and math.max(v_2163, 4500)) or v_2163)
            if ((((v_494(v_2167.kind, (v_2167.model and v_2167.model.Name)) or ((v_2162 and (v_2167.kind == "animal"))))) and (v_2167.dist <= v_2168)) and (((not v_2164) or (v_2167.dist < v_2165)))) then
                v_2164, v_2165 = v_2167, v_2167.dist
            end
        end
        return v_2164
    end
    v_1987.silentAimDirection = function()
        if (not ((v_96.silentAim or v_96.silentOn))) then
            return nil
        end
        local v_2169 = (v_15.Character and v_15.Character:FindFirstChild("Head"))
        if (not v_2169) then
            return nil
        end
        local v_2170 = (v_15.Character and v_15.Character:FindFirstChildWhichIsA("Tool"))
        local v_2171 = v_2142(v_2170, v_2169)
        if (not v_2171) then
            return nil
        end
        local v_2172 = (((v_2171.pos or v_2171.part.Position)) - v_2169.Position)
        if (v_2172.Magnitude < 0.5) then
            return nil
        end
        return v_2172.Unit
    end
    v_1987.gunFarmActive = function()
        return ((v_96.gunFarm and (v_96.gunMode ~= "melee")) and v_1993())
    end
    local v_2173
    v_2173 = function()
        local v_2174 = v_15.Character
        if v_2174 then
            local v_2175 = v_2174:FindFirstChildWhichIsA("Tool")
            if v_457.isGun(v_2175) then
                return v_2175
            end
        end
        local v_2176 = v_15:FindFirstChild("Backpack")
        if v_2176 then
            for v_2177, v_2178 in ipairs(v_2176:GetChildren()) do
                if (v_2178:IsA("Tool") and v_457.isGun(v_2178)) then
                    return v_2178
                end
            end
        end
        for v_2179, v_2180 in ipairs((((v_2174 and v_2174:GetChildren())) or {})) do
            if (v_2180:IsA("Tool") and v_457.isGun(v_2180)) then
                return v_2180
            end
        end
        return nil
    end
    v_1987.findGun = v_2173
    task.spawn(function()
        local v_2181 = 0
        local v_2182 = 0
        local v_2183 = 0
        local v_2184 = 0
        local v_2185 = (v_72 and v_72:FindFirstChild("GunReload"))
        while v_84.running do
            task.wait(0.05)
            if ((not v_1987.gunFarmActive()) and v_84.gunWarpActive) then
                v_84.gunWarpActive = false
                v_84.travelNoclip = false
                v_318()
                v_314()
            end
            if ((v_1987.gunFarmActive() and (not v_621())) and (os.clock() >= v_2181)) then
                local v_2186 = v_15.Character
                local v_2187 = (v_2186 and v_2186:FindFirstChildOfClass("Humanoid"))
                local v_2188 = (v_2186 and v_2186:FindFirstChild("Head"))
                local v_2189 = (v_2186 and v_2186:FindFirstChild("HumanoidRootPart"))
                if (((v_2187 and (v_2187.Health > 0)) and v_2188) and v_2189) then
                    local v_2190 = v_2173()
                    if (v_2190 and v_457.isGun(v_2190)) then
                        if (v_2190.Parent ~= v_2186) then
                            pcall(function()
                                v_2187:EquipTool(v_2190)
                            end)
                            task.wait(0.16)
                        end
                        if (v_2190.Parent == v_2186) then
                            local v_2191 = os.clock()
                            local v_2192 = v_2190:GetAttribute("Mag")
                            local v_2193 = ((type(v_2192) == "number") and (v_2192 <= 0))
                            if v_2193 then
                                local v_2194 = v_15:GetAttribute(v_874)
                                local v_2195 = v_15:GetAttribute(("Carry_" .. v_874))
                                local v_2196 = ((((type(v_2194) == "number") and (v_2194 > 0))) or (((type(v_2195) == "number") and (v_2195 > 0))))
                                if (v_2196 and v_2185) then
                                    if (v_2191 >= v_2183) then
                                        pcall(function()
                                            v_2185:FireServer(v_2190, 1)
                                        end)
                                        v_84.needAmmo = false
                                        v_2183 = (v_2191 + 1.7)
                                        v_2181 = v_2183
                                    else
                                        v_2181 = (v_2191 + 0.12)
                                    end
                                elseif v_2196 then
                                    v_2181 = (v_2191 + 0.35)
                                else
                                    if (not v_84.needAmmo) then
                                        v_84.needAmmo = true
                                        v_99("gun · out of ammo, need lobby restock")
                                    end
                                    if (v_96.routeLoop or v_96.autoReconnect) then
                                        v_1987.requestLobby("ammo")
                                    end
                                    v_2181 = (v_2191 + 0.5)
                                end
                            elseif (not v_879(v_2190)) then
                                if (not v_84.needAmmo) then
                                    v_84.needAmmo = true
                                    v_99("gun · out of ammo, need lobby restock")
                                end
                                if (v_96.routeLoop or v_96.autoReconnect) then
                                    v_1987.requestLobby("ammo")
                                end
                                v_2181 = (v_2191 + 0.5)
                            else
                                v_84.needAmmo = false
                                local v_2197 = v_2142(v_2190, v_2188)
                                if (not v_2197) then
                                    local v_2198 = v_1987.nearestGunMoveTarget(v_2189, v_2190)
                                    if (v_2198 and (v_2191 >= v_2182)) then
                                        v_2182 = (v_2191 + 0.55)
                                        local v_2199 = ((v_2198.pos or v_129(v_2198.model, v_2198.part)) or v_2198.part.Position)
                                        local v_2200 = (v_2189.Position.X - v_2199.X)
                                        local v_2201 = (v_2189.Position.Z - v_2199.Z)
                                        local v_2202 = math.sqrt(((v_2200 * v_2200) + (v_2201 * v_2201)))
                                        if (v_2202 < 0.5) then
                                            v_2200, v_2201, v_2202 = 1, 0, 1
                                        end
                                        local v_2203, v_2204 = (v_2200 / v_2202), (v_2201 / v_2202)
                                        local v_2205 = math.clamp((v_2117(v_2190) * 0.35), 8, 26)
                                        local v_2206 = (v_2199.X + (v_2203 * v_2205))
                                        local v_2207 = (v_2199.Z + (v_2204 * v_2205))
                                        local v_2208 = v_84.farmSafeGroundY(v_2206, v_2207, (math.max(v_2199.Y, v_2189.Position.Y) + 200))
                                        local v_2209 = Vector3.new(v_2206, (((v_2208 or v_2199.Y)) + 2.6), v_2207)
                                        v_84.travelNoclip = true
                                        v_84.gunWarpActive = true
                                        v_2184 += 1
                                        local v_2210 = v_2184
                                        v_344(v_2189, v_2209, v_2199, true)
                                        task.delay(0.30, function()
                                            if (v_2210 == v_2184) then
                                                v_84.travelNoclip = false
                                            end
                                        end)
                                    end
                                    v_2181 = (v_2191 + 0.18)
                                else
                                    local v_2211 = (((v_2197.pos or v_2197.part.Position)) - v_2188.Position)
                                    if (v_2211.Magnitude > 0.5) then
                                        local v_2212 = v_2211.Unit
                                        if (v_96.silentAim or v_96.silentOn) then
                                            local v_2213 = v_1987.silentAimDirection()
                                            if v_2213 then
                                                v_2212 = v_2213
                                            end
                                        end
                                        if v_84.recordCombatInput then
                                            v_84.recordCombatInput("gun")
                                        end
                                        if v_75 then
                                            pcall(function()
                                                v_75:FireServer(v_2190, v_2212, math.random(1, v_80))
                                            end)
                                            v_291.shots += 1
                                        end
                                    end
                                    v_2181 = (v_2191 + v_1987.gunIntervalFor(v_2190))
                                end
                            end
                        else
                            v_2181 = (os.clock() + 0.2)
                        end
                    else
                        v_2181 = (os.clock() + 0.4)
                    end
                end
            end
        end
    end)
    local v_2214 = Enum.KeyCode.F
    local v_2215 = Enum.KeyCode.Q
    local v_2216 = false
    local v_2217 = 0
    local v_2218
    v_2218 = function()
        return (v_11.TouchEnabled and (not v_11.KeyboardEnabled))
    end
    local v_2219
    v_2219 = function(v_2220, v_2221)
        if ((v_2221 == v_2214) and v_1368) then
            pcall(function()
                v_1368:FireServer((v_2220 == true))
            end)
            return
        end
        if v_2218() then
            return
        end
        pcall(function()
            v_1989:SendKeyEvent(v_2220, v_2221, false, game)
        end)
    end
    local v_2222
    v_2222 = function()
        if v_2216 then
            v_2219(false, v_2214)
            v_2216 = false
        end
    end
    local v_2223
    v_2223 = function(v_2224)
        for v_2225, v_2226 in ipairs(v_121()) do
            if (((v_2226.kind == "ghost") or (v_2226.kind == "boss")) or (v_2226.kind == "beast")) then
                for v_2227, v_2228 in ipairs(v_2226.folder:GetChildren()) do
                    local v_2229 = v_84.targetPartOf(v_2228)
                    local v_2230 = v_2228:FindFirstChildOfClass("Humanoid")
                    if (((v_2229 and v_2230) and (v_2230.Health > 0)) and (v_2228:GetAttribute("Dissolving") ~= true)) then
                        local v_2231 = v_548(v_2228)
                        local v_2232 = v_566(v_2228, v_2230, v_2231)
                        if v_2232 then
                            local v_2233 = (v_129(v_2228, v_2229) or v_2229.Position)
                            local v_2234 = ((v_2233 - v_2224.Position)).Magnitude
                            local v_2235 = v_593(v_2231)
                            local v_2236 = v_589(v_2231, v_2226.kind)
                            local v_2237 = ((v_2231 and v_2231.Skill) and v_2231.Skill.Type)
                            local v_2238 = ((v_2235 > 0) and (v_2234 <= (v_2235 + 2)))
                            local v_2239 = (v_2234 <= (v_2236 + 1))
                            local v_2240 = false
                            if (v_2237 == "Charge") then
                                local v_2241 = v_2229.AssemblyLinearVelocity
                                local v_2242 = (v_2224.Position - v_2233)
                                v_2240 = (((v_2241.Magnitude > 22) and (v_2242.Magnitude > 0.5)) and (v_2242.Unit:Dot(v_2241.Unit) > 0.35))
                            end
                            local v_2243 = ((((((v_2237 == "Charge") or (v_2237 == "Ambush")) or (v_2237 == "Explosion")) or (v_2237 == "AoE")) or (v_2237 == "Dash")) or (v_2237 == "Blast"))
                            local v_2244 = (((v_96.dashOnCharge and v_2238) and ((((v_2232 == "skill") or (v_2232 == "ready")) or v_2240))) and v_2243)
                            local v_2245 = ((v_96.ghostBlock and (not v_2244)) and (((((v_2232 == "melee") and v_2239)) or ((((v_2232 == "skill") and v_2238) and (not v_2243))))))
                            if (v_2244 or v_2245) then
                                return v_2228, v_2229, ((v_2244 and "dash") or "block"), v_2233
                            end
                        end
                    end
                end
            end
        end
        return nil
    end
    local v_2246
    v_2246 = function()
        if ((not v_96.ghostBlock) and (not v_96.dashOnCharge)) then
            v_2222()
            return
        end
        if ((not v_1993()) or v_621()) then
            v_2222()
            return
        end
        local v_2247 = os.clock()
        if ((v_2247 - ((v_84.lastKeyPress or 0))) < 0.09) then
            return
        end
        local v_2248 = (v_84.hrp or ((v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))))
        local v_2249 = (v_84.hum or ((v_15.Character and v_15.Character:FindFirstChildOfClass("Humanoid"))))
        if (((not v_2248) or (not v_2249)) or (v_2249.Health <= 0)) then
            v_2222()
            return
        end
        local v_2250, v_2251, v_2252, v_2253 = v_2223(v_2248)
        if ((not v_2250) or (not v_2251)) then
            if (v_2216 and ((v_2247 - ((v_84.lastKeyPress or 0))) > 0.5)) then
                v_2222()
            end
            return
        end
        if ((v_2252 == "dash") and ((v_2247 - v_2217) > 0.55)) then
            v_2217 = v_2247
            v_84.lastKeyPress = v_2247
            v_2222()
            local v_2254 = (v_2248.Position - ((v_2253 or v_2251.Position)))
            v_2254 = Vector3.new(v_2254.X, 0, v_2254.Z)
            if (v_2254.Magnitude < 0.5) then
                v_2254 = Vector3.new((math.random() - 0.5), 0, (math.random() - 0.5))
            end
            v_2254 = v_2254.Unit
            local v_2255 = CFrame.lookAt(v_2248.Position, (v_2248.Position + v_2254))
            pcall(function()
                v_2248.CFrame = v_2255
                v_2249:Move(v_2254, true)
            end)
            if v_2218() then
                pcall(function()
                    v_2248.AssemblyLinearVelocity = ((v_2254 * 65) + Vector3.new(0, 12, 0))
                end)
            else
                v_2219(true, v_2215)
                task.delay(0.07, function()
                    v_2219(false, v_2215)
                end)
            end
            task.delay(0.28, function()
                if (v_2249 and v_2249.Parent) then
                    pcall(function()
                        v_2249:Move(Vector3.zero, false)
                    end)
                end
            end)
            v_291.dodges += 1
            v_99(("defense · dash from " .. v_2250.Name))
        elseif (v_2252 == "block") then
            v_84.lastKeyPress = v_2247
            local v_2256 = (v_2253 or v_2251.Position)
            local v_2257 = CFrame.lookAt(v_2248.Position, Vector3.new(v_2256.X, v_2248.Position.Y, v_2256.Z))
            pcall(function()
                v_2248.CFrame = v_2257
            end)
            if (not v_2216) then
                v_2216 = true
                v_2219(true, v_2214)
                v_99(("defense · block " .. v_2250.Name))
                task.delay(0.42, function()
                    if v_2216 then
                        v_2222()
                    end
                end)
            end
        end
    end
    task.spawn(function()
        while v_84.running do
            task.wait(0.03)
            if (v_96.ghostBlock or v_96.dashOnCharge) then
                pcall(v_2246)
            elseif v_2216 then
                v_2222()
            end
        end
    end)
    local v_2258 = { "Hunger", "Food", "HungerValue", "FoodValue", "Satiety" }
    local v_2259
    v_2259 = function()
        for v_2260, v_2261 in ipairs(v_2258) do
            local v_2262 = v_15:GetAttribute(v_2261)
            if (type(v_2262) == "number") then
                return v_2262
            end
        end
        return nil
    end
    local v_2263
    v_2263 = function()
        if (v_15:GetAttribute("PopGutRefill") ~= nil) then
            return true
        end
        local v_2264 = os.clock()
        if (v_84.popGutCheckAt and ((v_2264 - v_84.popGutCheckAt) < 15)) then
            return (v_84.hasPopGut == true)
        end
        v_84.popGutCheckAt = v_2264
        local v_2265 = false
        pcall(function()
            local v_2266 = ((v_70 and v_70:FindFirstChild("Perks")) and v_70.Perks:FindFirstChild("Request"))
            if (v_2266 and v_2266:IsA("RemoteFunction")) then
                local v_2267 = v_2266:InvokeServer("Get")
                if ((type(v_2267) == "table") and (type(v_2267.Equipped) == "table")) then
                    for v_2268, v_2269 in ipairs(v_2267.Equipped) do
                        if (v_2269 == "PopGut") then
                            v_2265 = true
                            break
                        end
                    end
                end
            end
        end)
        v_84.hasPopGut = v_2265
        return v_2265
    end
    local v_2270
    v_2270 = function(v_2271, v_2272)
        if ((not v_2271) or (not v_2271:IsA("Tool"))) then
            return 0
        end
        if (type(v_2271:GetAttribute("Cooked")) == "string") then
            return 3
        end
        if (type(v_2271:GetAttribute("Burnt")) == "string") then
            return 2
        end
        local v_2273 = string.lower(v_2271.Name)
        if string.find(v_2273, "cooked", 1, true) then
            return 3
        end
        if string.find(v_2273, "burnt", 1, true) then
            return 2
        end
        if (not v_2272) then
            return 0
        end
        if (type(v_2271:GetAttribute("Meat")) == "string") then
            return 1
        end
        for v_2274, v_2275 in ipairs({ "meat", "food", "berry", "เนื้อ", "ผลไม้", "อาหาร", "ผลเบอร์รี่", "content" }) do
            if string.find(v_2273, v_2275, 1, true) then
                return 1
            end
        end
        return 0
    end
    v_1987.eatTask = function()
        if ((v_96.autoGrill and v_1987.roastOwnedActive) and v_1987.roastOwnedActive()) then
            return false
        end
        local v_2276 = v_2259()
        if (v_2276 and (v_2276 > ((tonumber(v_96.eatAt) or 40)))) then
            return false
        end
        local v_2277 = tostring((v_15:GetAttribute("WorldNotice") or ""))
        if string.find(v_2277, "Raw meat", 1, true) then
            v_84.rawNoticeAt = os.clock()
        end
        local v_2278 = ((((not v_84.rawNoticeAt) or ((os.clock() - v_84.rawNoticeAt) > 60))) and v_2263())
        local v_2279 = v_15.Character
        local v_2280 = (v_2279 and v_2279:FindFirstChildOfClass("Humanoid"))
        if (not v_2280) then
            return false
        end
        local v_2281, v_2282 = nil, 0
        local v_2283 = v_2279:FindFirstChildWhichIsA("Tool")
        local v_2284 = v_2270(v_2283, v_2278)
        if (v_2284 > v_2282) then
            v_2281, v_2282 = v_2283, v_2284
        end
        local v_2285 = v_15:FindFirstChild("Backpack")
        if v_2285 then
            for v_2286, v_2287 in ipairs(v_2285:GetChildren()) do
                local v_2288 = v_2270(v_2287, v_2278)
                if (v_2288 > v_2282) then
                    v_2281, v_2282 = v_2287, v_2288
                    if (v_2288 >= 3) then
                        break
                    end
                end
            end
        end
        if v_2281 then
            if (v_2281.Parent ~= v_2279) then
                pcall(function()
                    v_2280:EquipTool(v_2281)
                end)
                task.wait(0.16)
            end
            pcall(function()
                v_2281:Activate()
            end)
            task.wait(0.1)
            pcall(function()
                v_2281:Activate()
            end)
            return true
        end
        local v_2289 = v_2279:FindFirstChild("HumanoidRootPart")
        local v_2290 = v_2044(v_2025.eat, (v_2289 and v_2289.Position), 120)
        if v_2290 then
            return v_2072(v_2290, "eat", 1)
        end
        return false
    end
    do
        local v_2291
        v_2291 = function()
            if v_88.fireMinigameGui then
                return (v_88.fireMinigameGui() ~= nil)
            end
            local v_2292 = v_15:FindFirstChild("PlayerGui")
            return ((v_2292 ~= nil) and (v_2292:FindFirstChild("FireMinigame") ~= nil))
        end
        local v_2293
        v_2293 = function()
            if v_88.fireMinigameTick then
                return v_88.fireMinigameTick()
            end
            return false
        end
        v_1987.sparkTask = function()
            local v_2294 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
            if (not v_2294) then
                return false
            end
            local v_2295 = v_15.Character
            if (v_2291() or ((v_2295 and (v_2295:GetAttribute("InFireLighting") == true)))) then
                return v_2293()
            end
            local v_2296 = v_2044(v_2025.spark, v_2294.Position, 140)
            if (not v_2296) then
                local v_2297 = workspace:FindFirstChild("UpTreeFireBox")
                if v_2297 then
                    v_2296 = v_2058(v_2297, v_2025.spark)
                end
            end
            if (not v_2296) then
                local v_2298 = workspace:FindFirstChild("RoastSpots")
                if v_2298 then
                    local v_2299 = v_2294.Position
                    local v_2300, v_2301
                    for v_2302, v_2303 in ipairs(v_2298:GetChildren()) do
                        if v_2303:IsA("BasePart") then
                            local v_2304 = v_2058(v_2303, v_2025.spark)
                            if (v_2304 and v_2304.Enabled) then
                                local v_2305 = ((v_2303.Position - v_2299)).Magnitude
                                if ((not v_2300) or (v_2305 < v_2301)) then
                                    v_2300, v_2301 = v_2304, v_2305
                                end
                            end
                        end
                    end
                    v_2296 = v_2300
                end
            end
            if (v_2296 and v_2296.Enabled) then
                v_2072(v_2296, "spark", 1)
                task.wait(0.2)
                if v_2291() then
                    v_2293()
                end
                return true
            end
            if v_88.lightFire then
                return v_88.lightFire()
            end
            return false
        end
        v_1987.roastConfigTable = function()
            local v_2306 = (v_70 and v_70:FindFirstChild("Crafting"))
            local v_2307 = (v_2306 and v_2306:FindFirstChild("RoastConfig"))
            if (not v_2307) then
                return nil
            end
            local v_2308, v_2309 = pcall(require, v_2307)
            if (v_2308 and (type(v_2309) == "table")) then
                return v_2309
            end
            return nil
        end
        v_1987.roastActionRemote = function()
            local v_2310 = (v_70 and v_70:FindFirstChild("Crafting"))
            local v_2311 = (v_2310 and v_2310:FindFirstChild("Remotes"))
            return ((v_2311 and v_2311:FindFirstChild("RoastAction")) or nil)
        end
        v_1987.roastSideState = function(v_2312, v_2313)
            if (v_2312 and (type(v_2312.SideState) == "function")) then
                local v_2314, v_2315 = pcall(v_2312.SideState, v_2313)
                if (v_2314 and (v_2315 ~= nil)) then
                    return v_2315
                end
            end
            if (v_2313 > 238) then
                return "Burnt"
            end
            if (v_2313 >= 70) then
                return "Cooked"
            end
            return "Raw"
        end
        v_1987.roastFacingSide = function(v_2316, v_2317, v_2318)
            if (v_2316 and (type(v_2316.FacingSide) == "function")) then
                local v_2319, v_2320 = pcall(v_2316.FacingSide, v_2317)
                if (v_2319 and (type(v_2320) == "number")) then
                    return v_2320
                end
            end
            return ((math.floor(((((tonumber(v_2317) or 0)) / 180) + 0.5)) % v_2318) + 1)
        end
        v_1987.roastSpotsList = function()
            local v_2321 = workspace:FindFirstChild("RoastSpots")
            local v_2322 = {}
            if v_2321 then
                for v_2323, v_2324 in ipairs(v_2321:GetChildren()) do
                    if v_2324:IsA("BasePart") then
                        v_2322[((#v_2322) + 1)] = v_2324
                    end
                end
            end
            return v_2322
        end
        v_1987.roastOwnedActive = function(v_2325)
            local v_2326, v_2327
            local v_2328 = (v_2325 and v_2325.Position)
            local v_2329 = (v_15:GetAttribute("Roasting") == true)
            for v_2330, v_2331 in ipairs(v_1987.roastSpotsList()) do
                if (v_2331:GetAttribute("RoastActive") == true) then
                    local v_2332 = (tonumber(v_2331:GetAttribute("RoastOwner")) or 0)
                    if ((v_2332 == v_15.UserId) or (((v_2332 == 0) and v_2329))) then
                        local v_2333 = ((v_2328 and ((v_2331.Position - v_2328)).Magnitude) or 0)
                        if ((not v_2326) or (v_2333 < v_2327)) then
                            v_2326, v_2327 = v_2331, v_2333
                        end
                    end
                end
            end
            return v_2326, v_2327
        end
        local v_2334
        v_2334 = function(v_2335)
            local v_2336 = (v_2335 and v_2335:FindFirstChild("FireRef"))
            local v_2337 = (((v_2336 and v_2336.Value)) or workspace:FindFirstChild("UpTreeFireBox"))
            return ((v_2337 ~= nil) and (v_2337:GetAttribute("Lit") == true))
        end
        local v_2338
        v_2338 = function(v_2339)
            local v_2340, v_2341 = nil, 0
            for v_2342, v_2343 in ipairs({ "Deer", "Boar", "Eagle", "Peacock", "Rabbit", "Rooster", "Songbird", "Owl" }) do
                local v_2344 = (tonumber(v_15:GetAttribute(("Meat_" .. v_2343))) or 0)
                if (v_2344 > v_2341) then
                    v_2340, v_2341 = v_2343, v_2344
                end
            end
            if ((not v_2340) or (v_2341 <= 0)) then
                return nil, 0
            end
            return v_2340, math.min((v_2339 or 10), v_2341)
        end
        local v_2345
        v_2345 = function(v_2346, v_2347)
            if (not ((v_2346 and v_2347))) then
                return
            end
            if (((v_2346.Position - v_2347.Position)).Magnitude > 4.5) then
                v_84.travelNoclip = true
                v_84.sitWarpOnce(v_2346, (v_2347.Position + Vector3.new(0, 3, 2.5)), v_2347.Position, 0.25)
                v_84.travelNoclip = false
            end
        end
        v_1987.grillTask = function()
            local v_2348 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
            if (not v_2348) then
                return false
            end
            if v_1987.roastOwnedActive(v_2348) then
                return true
            end
            local v_2349 = v_1987.roastConfigTable()
            local v_2350 = (tonumber((v_2349 and v_2349.MaxBatch)) or 10)
            local v_2351, v_2352 = v_2338(v_2350)
            if (not v_2351) then
                return false
            end
            local v_2353 = v_1987.roastActionRemote()
            local v_2354 = v_1987.roastSpotsList()
            local v_2355, v_2356, v_2357
            local v_2358, v_2359, v_2360 = 1e9, 1e9, 1e9
            for v_2361, v_2362 in ipairs(v_2354) do
                if v_2334(v_2362) then
                    local v_2363 = ((v_2362.Position - v_2348.Position)).Magnitude
                    local v_2364 = (v_2362:GetAttribute("Built") == true)
                    local v_2365 = (tonumber(v_2362:GetAttribute("RoastOwner")) or 0)
                    local v_2366 = (v_2362:GetAttribute("RoastActive") == true)
                    if (((v_2364 and (not v_2366)) and (v_2365 == v_15.UserId)) and (v_2363 < v_2358)) then
                        v_2355, v_2358 = v_2362, v_2363
                    elseif (((v_2364 and (not v_2366)) and (v_2365 == 0)) and (v_2363 < v_2359)) then
                        v_2356, v_2359 = v_2362, v_2363
                    elseif ((((not v_2364) and (not v_2366)) and (v_2365 == 0)) and (v_2363 < v_2360)) then
                        v_2357, v_2360 = v_2362, v_2363
                    end
                end
            end
            if v_2355 then
                v_2345(v_2348, v_2355)
                local v_2367 = v_2355:FindFirstChild("RoastMeatPrompt")
                if v_2367 then
                    local v_2368 = v_2367.MaxActivationDistance
                    if (v_2368 < 10) then
                        pcall(function()
                            v_2367.MaxActivationDistance = 12
                        end)
                    end
                    v_2069(v_2367)
                    task.wait(0.25)
                    if (v_2368 ~= v_2367.MaxActivationDistance) then
                        pcall(function()
                            v_2367.MaxActivationDistance = v_2368
                        end)
                    end
                end
                return (v_2355:GetAttribute("RoastActive") == true)
            end
            if ((not v_2356) and v_2357) then
                local v_2369 = (tonumber(v_15:GetAttribute("CraftItem_RoastStand")) or 0)
                if (v_2369 <= 0) then
                    local v_2370 = (tonumber(v_15:GetAttribute("Wood")) or 0)
                    local v_2371 = workspace:FindFirstChild("CraftTableAnchor")
                    local v_2372 = (v_70 and v_70:FindFirstChild("Crafting"))
                    local v_2373 = ((v_2372 and v_2372:FindFirstChild("Remotes")) and v_2372.Remotes:FindFirstChild("TableCraft"))
                    if (((v_2370 >= 3) and v_2371) and v_2373) then
                        local v_2374 = ((v_2371:IsA("BasePart") and v_2371) or v_2371:FindFirstChildWhichIsA("BasePart", true))
                        if v_2374 then
                            if (((v_2348.Position - v_2374.Position)).Magnitude > 5) then
                                v_84.travelNoclip = true
                                v_84.sitWarpOnce(v_2348, (v_2374.Position + Vector3.new(0, 3, 3.5)), v_2374.Position, 0.25)
                                v_84.travelNoclip = false
                            end
                            pcall(function()
                                v_2373:InvokeServer("RoastStand")
                            end)
                            task.wait(0.3)
                            v_2369 = (tonumber(v_15:GetAttribute("CraftItem_RoastStand")) or 0)
                        end
                    end
                end
                if (v_2369 > 0) then
                    v_2348 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
                    if (not v_2348) then
                        return false
                    end
                    v_2345(v_2348, v_2357)
                    local v_2375 = v_2357:FindFirstChild("PlaceStandPrompt")
                    if v_2375 then
                        pcall(v_84.firePromptZero, v_2375, 1, true)
                        task.wait(0.22)
                    end
                    if (v_2357:GetAttribute("Built") == true) then
                        v_2356 = v_2357
                    end
                end
            end
            if (not v_2356) then
                return false
            end
            v_2348 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
            if (not v_2348) then
                return false
            end
            v_2345(v_2348, v_2356)
            if v_2353 then
                pcall(function()
                    v_2353:FireServer("StartWith", { spot = v_2356, species = v_2351, count = v_2352 })
                end)
                task.wait(0.3)
                local v_2376 = v_15:FindFirstChild("PlayerGui")
                local v_2377 = (v_2376 and v_2376:FindFirstChild("RoastPickUI"))
                if v_2377 then
                    pcall(function()
                        v_2377:Destroy()
                    end)
                end
                if (v_2356:GetAttribute("RoastActive") == true) then
                    v_99(string.format("minigame · roast start %s x%d", v_2351, v_2352))
                    return true
                end
            end
            local v_2378 = (v_2356:FindFirstChild("RoastMeatPrompt") or v_2058(v_2356, v_2025.grill))
            if v_2378 then
                local v_2379 = v_2378.MaxActivationDistance
                if (v_2379 < 10) then
                    pcall(function()
                        v_2378.MaxActivationDistance = 12
                    end)
                end
                v_2069(v_2378)
                task.wait(0.25)
                pcall(function()
                    v_2378.MaxActivationDistance = v_2379
                end)
                if (v_2353 and (v_2356:GetAttribute("RoastActive") ~= true)) then
                    pcall(function()
                        v_2353:FireServer("StartWith", { spot = v_2356, species = v_2351, count = v_2352 })
                    end)
                    task.wait(0.25)
                end
                local v_2380 = v_15:FindFirstChild("PlayerGui")
                local v_2381 = (v_2380 and v_2380:FindFirstChild("RoastPickUI"))
                if v_2381 then
                    pcall(function()
                        v_2381:Destroy()
                    end)
                end
                return (v_2356:GetAttribute("RoastActive") == true)
            end
            return false
        end
        local v_2382
        v_2382 = function(v_2383)
            local v_2384 = tonumber(v_2383)
            if ((not v_2384) or (v_2384 <= 0)) then
                return true
            end
            return (((tonumber(v_15:GetAttribute(("DigKey_T" .. tostring(math.floor(v_2384))))) or 0)) > 0)
        end
        local v_2385
        v_2385 = function(v_2386)
            return string.format("%d_%d", math.floor((v_2386.X / 4)), math.floor((v_2386.Z / 4)))
        end
        local v_2387
        v_2387 = function(v_2388)
            local v_2389 = v_84.chestSkipPos
            if ((not v_2389) or (typeof(v_2388) ~= "Vector3")) then
                return false
            end
            local v_2390 = v_2389[v_2385(v_2388)]
            return ((v_2390 ~= nil) and (v_2390 > os.clock()))
        end
        local v_2391
        v_2391 = function(v_2392, v_2393)
            if (typeof(v_2392) ~= "Vector3") then
                return
            end
            v_84.chestSkipPos = (v_84.chestSkipPos or {})
            v_84.chestSkipPos[v_2385(v_2392)] = (os.clock() + ((v_2393 or 45)))
        end
        local v_2394
        v_2394 = function(v_2395, v_2396)
            if (typeof(v_2395) == "Vector3") then
                if (((#v_84.openedChestPos) < 300) and (not v_84.isPosOpened(v_2395))) then
                    table.insert(v_84.openedChestPos, v_2395)
                end
                if v_84.digMem then
                    for v_2397, v_2398 in pairs(v_84.digMem) do
                        if (v_2398.pos and (((v_2398.pos - v_2395)).Magnitude <= 10)) then
                            if v_2398.anchor then
                                pcall(function()
                                    v_2398.anchor:Destroy()
                                end)
                            end
                            v_84.digMem[v_2397] = nil
                            if v_84.digOpened then
                                v_84.digOpened[v_2397] = true
                            end
                        end
                    end
                end
            end
            if v_2396 then
                v_84.openedChests[v_2396] = true
            end
        end
        local v_2399
        v_2399 = function(v_2400)
            pcall(v_84.seedDigSites)
            pcall(v_84.scanWorldChests, false)
            pcall(v_84.updateDigMem)
            v_84.digTierMem = (v_84.digTierMem or {})
            local v_2401, v_2402
            local v_2403 = 0
            local v_2404
            v_2404 = function(v_2405, v_2406, v_2407, v_2408)
                if (typeof(v_2405) ~= "Vector3") then
                    return
                end
                if (v_84.isPosOpened(v_2405) or v_2387(v_2405)) then
                    return
                end
                local v_2409 = (tonumber(v_2407) or v_84.digTierMem[v_2385(v_2405)])
                if (not v_2382(v_2409)) then
                    v_2403 += 1
                    return
                end
                local v_2410 = ((v_2405 - v_2400.Position)).Magnitude
                if ((not v_2402) or (v_2410 < v_2402)) then
                    v_2402 = v_2410
                    v_2401 = { pos = v_2405, obj = v_2406, tier = v_2409, name = (v_2408 or "chest") }
                end
            end
            for v_2411, v_2412 in ipairs(v_84.getDigSites()) do
                if v_84.isChestAvailable(v_2412, true) then
                    local v_2413 = (v_2412:FindFirstChild("Ground") or v_112(v_2412))
                    local v_2414 = (v_2413 and v_2413.Position)
                    if (not v_2414) then
                        local v_2415, v_2416 = pcall(function()
                            return v_2412:GetPivot().Position
                        end)
                        if ((v_2415 and (typeof(v_2416) == "Vector3")) and (v_2416.Magnitude > 5)) then
                            v_2414 = v_2416
                        end
                    end
                    if v_2414 then
                        v_2404(v_2414, v_2412, v_1058(v_2412), v_2412.Name)
                    end
                end
            end
            local v_2417 = workspace:FindFirstChild("BanditDrops")
            if v_2417 then
                for v_2418, v_2419 in ipairs(v_2417:GetChildren()) do
                    if v_84.isChestAvailable(v_2419, true) then
                        local v_2420 = v_112(v_2419)
                        if v_2420 then
                            v_2404(v_2420.Position, v_2419, nil, v_2419.Name)
                        end
                    end
                end
            end
            for v_2421 in pairs(v_982) do
                if v_84.isChestAvailable(v_2421, false) then
                    local v_2422 = v_112(v_2421)
                    if v_2422 then
                        v_2404(v_2422.Position, v_2421, v_1058(v_2421), v_2421.Name)
                    end
                end
            end
            local v_2423 = v_15:GetAttribute("MapChestPos")
            if (typeof(v_2423) == "Vector3") then
                v_2404(v_2423, nil, nil, "MapChest")
            end
            for v_2424, v_2425 in pairs(v_84.digMem) do
                if v_2425.pos then
                    v_2404(v_2425.pos, v_2425.site, v_2425.tier, "DigMem")
                end
            end
            v_84.chestSkippedByKeyCount = v_2403
            return v_2401
        end
        local v_2426
        v_2426 = function(v_2427, v_2428)
            local v_2429
            if (v_2427 and v_2427.Parent) then
                local v_2430 = v_2427:FindFirstChild("Chest", true)
                v_2429 = (((v_2427:FindFirstChild("DigPrompt", true) or ((v_2430 and v_2430:FindFirstChildWhichIsA("ProximityPrompt", true)))) or v_2058(v_2427, v_2025.chest)) or v_2427:FindFirstChildWhichIsA("ProximityPrompt", true))
            end
            if ((not v_2429) and (typeof(v_2428) == "Vector3")) then
                for v_2431, v_2432 in ipairs(v_84.getDigSites()) do
                    local v_2433 = (v_2432:FindFirstChild("Ground") or v_112(v_2432))
                    local v_2434 = (v_2433 and v_2433.Position)
                    if (not v_2434) then
                        local v_2435, v_2436 = pcall(function()
                            return v_2432:GetPivot().Position
                        end)
                        if (v_2435 and (typeof(v_2436) == "Vector3")) then
                            v_2434 = v_2436
                        end
                    end
                    if (v_2434 and (((v_2434 - v_2428)).Magnitude <= 14)) then
                        local v_2437 = v_2432:FindFirstChild("Chest", true)
                        v_2429 = ((v_2432:FindFirstChild("DigPrompt", true) or ((v_2437 and v_2437:FindFirstChildWhichIsA("ProximityPrompt", true)))) or v_2432:FindFirstChildWhichIsA("ProximityPrompt", true))
                        if v_2429 then
                            v_2427 = v_2432
                            break
                        end
                    end
                end
                if (not v_2429) then
                    v_2429 = v_2044({ "digprompt", "dig", "open", "claim", "ขุด", "เปิด" }, v_2428, 32)
                end
            end
            return v_2429, v_2427
        end
        v_1987.chestTask = function()
            local v_2438 = (v_84.hrp or ((v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))))
            if (not v_2438) then
                return false
            end
            local v_2439 = v_2399(v_2438)
            if (not v_2439) then
                if ((((v_84.chestSkippedByKeyCount or 0)) > 0) and (not v_84.chestNoKeyWarned)) then
                    v_84.chestNoKeyWarned = true
                    v_99(("chest · รอหรือข้ามหีบที่ไม่มีกุญแจ (T1=" .. (tostring((v_15:GetAttribute("DigKey_T1") or 0)) .. (", T2=" .. (tostring((v_15:GetAttribute("DigKey_T2") or 0)) .. (", T3=" .. (tostring((v_15:GetAttribute("DigKey_T3") or 0)) .. ")")))))))
                end
                if (not v_84.digScanning) then
                    task.spawn(v_84.scanDigSites)
                end
                return false
            end
            v_84.chestNoKeyWarned = false
            pcall(function()
                v_15:RequestStreamAroundAsync(v_2439.pos, 3)
            end)
            local v_2440 = v_15.Character
            local v_2441 = (v_2440 and v_2440:FindFirstChildOfClass("Tool"))
            if (v_2441 and (string.lower(v_2441.Name) == "shovel")) then
                v_2441 = nil
            end
            v_84.travelNoclip = true
            v_319()
            if (((v_2439.pos - v_2438.Position)).Magnitude > 6) then
                v_84.sitWarpOnce(v_2438, (v_2439.pos + Vector3.new(0, 3.5, 0)), v_2439.pos, 0.25)
                task.wait(0.25)
            end
            local v_2442, v_2443, v_2444 = false, false, false
            local v_2445 = v_15:GetAttribute("ChestRewards")
            local v_2446 = (os.clock() + 35)
            local v_2447 = 0
            local v_2448 = 0
            local v_2449 = 0
            local v_2450 = 0
            while (((((v_84.running and v_96.autoChest) and v_1993()) and (not v_621())) and (not v_84.retreating)) and (os.clock() < v_2446)) do
                v_2438 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
                if (not v_2438) then
                    break
                end
                if ((v_84.isPosOpened(v_2439.pos) or ((v_2443 and (v_15:GetAttribute("ChestRewards") ~= v_2445)))) or ((v_2439.obj and ((((v_2439.obj:GetAttribute("Opened") == true) or (v_2439.obj:GetAttribute("Looted") == true)) or (v_2439.obj:GetAttribute("Claimed") == true)))))) then
                    v_2394(v_2439.pos, v_2439.obj)
                    v_2444 = true
                    break
                end
                local v_2451, v_2452 = v_2426(v_2439.obj, v_2439.pos)
                if v_2452 then
                    v_2439.obj = v_2452
                end
                local v_2453 = (((v_2439.obj and v_1058(v_2439.obj))) or v_2439.tier)
                if v_2453 then
                    v_84.digTierMem = (v_84.digTierMem or {})
                    v_84.digTierMem[v_2385(v_2439.pos)] = tonumber(v_2453)
                    if (not v_2382(v_2453)) then
                        v_2391(v_2439.pos, 60)
                        v_99(("chest · skip Tier " .. (tostring(v_2453) .. " (no key)")))
                        break
                    end
                end
                if ((not v_2451) or (not v_2451.Parent)) then
                    v_2447 += 1
                    if (v_2443 and ((((os.clock() - v_2450) >= 0.8) or (v_2447 >= 6)))) then
                        v_2394(v_2439.pos, v_2439.obj)
                        v_2444 = true
                        v_99(("chest · opened " .. tostring(v_2439.name)))
                        break
                    end
                    if ((v_2447 % 8) == 0) then
                        pcall(function()
                            v_15:RequestStreamAroundAsync(v_2439.pos, 3)
                        end)
                    end
                    if (v_2447 >= 30) then
                        v_2391(v_2439.pos, 18)
                        break
                    end
                    task.wait(0.15)
                    continue
                end
                v_2447 = 0
                local v_2454 = v_2066(v_2451)
                local v_2455 = ((v_2454 and v_2454.Position) or v_2439.pos)
                if (((v_2455 - v_2438.Position)).Magnitude > 7) then
                    v_84.sitWarpOnce(v_2438, (v_2455 + Vector3.new(0, 3.5, 0)), v_2455, 0.18)
                end
                local v_2456 = tostring((v_2451.ActionText or ""))
                local v_2457 = (string.match(v_2456, "Tier (%d+) key") or string.match(v_2456, "Tier (%d+)"))
                if v_2457 then
                    v_84.digTierMem = (v_84.digTierMem or {})
                    v_84.digTierMem[v_2385(v_2439.pos)] = tonumber(v_2457)
                    if (not v_2382(v_2457)) then
                        v_2391(v_2439.pos, 60)
                        v_99(("chest · skip Tier " .. (tostring(v_2457) .. " (no key)")))
                        break
                    end
                end
                if v_2451.Enabled then
                    v_2448 = 0
                    local v_2458 = (tonumber(v_2451.HoldDuration) or 0)
                    local v_2459 = math.max(0.42, (v_2458 + 0.22))
                    if ((os.clock() - v_2449) >= v_2459) then
                        local v_2460 = string.lower((v_2451.Name .. (" " .. v_2456)))
                        local v_2461 = ((string.find(v_2460, "dig", 1, true) ~= nil) or (string.find(v_2456, "ขุด", 1, true) ~= nil))
                        local v_2462 = (((string.find(v_2460, "open", 1, true) ~= nil) or (string.find(v_2460, "claim", 1, true) ~= nil)) or (string.find(v_2456, "เปิด", 1, true) ~= nil))
                        if v_2461 then
                            local v_2463 = v_15.Character
                            local v_2464 = v_15:FindFirstChild("Backpack")
                            local v_2465 = (((v_2463 and v_2463:FindFirstChild("Shovel"))) or ((v_2464 and v_2464:FindFirstChild("Shovel"))))
                            if (not v_2465) then
                                if (not v_84.chestNoShovelWarned) then
                                    v_84.chestNoShovelWarned = true
                                    v_99("chest · ไม่มี Shovel ในตัว/กระเป๋า (ต้องมี Shovel เพื่อขุดดิน)")
                                end
                                v_2391(v_2439.pos, 30)
                                break
                            end
                            v_84.chestNoShovelWarned = false
                            v_385("shovel")
                        end
                        if v_2069(v_2451) then
                            v_2449 = os.clock()
                            v_2442 = true
                            v_291.digs += 1
                            v_2446 = math.max(v_2446, (os.clock() + 18))
                            if v_2462 then
                                v_2443 = true
                                v_2450 = v_2449
                            end
                        end
                        task.wait(0.22)
                        if (v_2443 and (((((not v_2451.Parent) or (not v_2451.Enabled)) or v_84.isPosOpened(v_2439.pos)) or (v_15:GetAttribute("ChestRewards") ~= v_2445)))) then
                            v_2394(v_2439.pos, v_2439.obj)
                            v_2444 = true
                            v_99(("chest · opened " .. tostring(v_2439.name)))
                            break
                        end
                    else
                        task.wait(0.1)
                    end
                else
                    local v_2466 = string.lower(v_2456)
                    local v_2467 = (((string.find(v_2466, "open", 1, true) ~= nil) or (string.find(v_2466, "claim", 1, true) ~= nil)) or (string.find(v_2456, "เปิด", 1, true) ~= nil))
                    if (v_2443 and ((v_2467 or (v_15:GetAttribute("ChestRewards") ~= v_2445)))) then
                        v_2394(v_2439.pos, v_2439.obj)
                        v_2444 = true
                        v_99(("chest · opened " .. tostring(v_2439.name)))
                        break
                    elseif v_2467 then
                        v_2448 += 1
                        if (v_2448 >= 16) then
                            v_2394(v_2439.pos, v_2439.obj)
                            v_2444 = true
                            break
                        end
                    end
                    task.wait(0.15)
                end
            end
            if (((not v_2444) and (not v_84.isPosOpened(v_2439.pos))) and (os.clock() >= v_2446)) then
                v_2391(v_2439.pos, 15)
            end
            v_84.travelNoclip = false
            v_318()
            v_314()
            if (v_2441 and v_2441.Parent) then
                local v_2468 = v_15.Character
                local v_2469 = (v_2468 and v_2468:FindFirstChildOfClass("Humanoid"))
                if ((v_2468 and v_2469) and (v_2441.Parent ~= v_2468)) then
                    pcall(function()
                        v_2469:EquipTool(v_2441)
                    end)
                end
            end
            return (v_2444 or v_2442)
        end
        v_1987.possessionGuiInstance = function()
            local v_2470 = v_15:FindFirstChild("PlayerGui")
            return ((v_2470 and v_2470:FindFirstChild("PossessionMinigame")) or nil)
        end
        v_1987.possessionRemote = function()
            if (v_84.possessionEvent and v_84.possessionEvent.Parent) then
                return v_84.possessionEvent
            end
            local v_2471 = (v_70 and v_70:FindFirstChild("Possession"))
            v_84.possessionEvent = ((v_2471 and v_2471:FindFirstChild("PossessionEvent")) or nil)
            return v_84.possessionEvent
        end
        v_1987.possessionApproachFor = function(v_2472)
            for v_2473, v_2474 in ipairs((((v_2472.Parent and v_2472.Parent:GetChildren())) or {})) do
                if (((v_2474:IsA("Frame") and (v_2474.Name == "Approach")) and (math.abs((v_2474.Position.X.Scale - v_2472.Position.X.Scale)) < 0.03)) and (math.abs((v_2474.Position.Y.Scale - v_2472.Position.Y.Scale)) < 0.03)) then
                    return v_2474
                end
            end
            return nil
        end
        v_1987.possessionHitStep = function(v_2475, v_2476)
            v_84.possessHit = (v_84.possessHit or {})
            local v_2477 = false
            for v_2478, v_2479 in ipairs(v_2475:GetDescendants()) do
                if ((v_2479:IsA("TextButton") and (v_2479.Name == "Spirit")) and (not v_84.possessHit[v_2479])) then
                    v_84.possessHit[v_2479] = true
                    if (type(firesignal) == "function") then
                        pcall(firesignal, v_2479.Activated)
                    end
                    pcall(function()
                        v_2476:FireServer("Hit")
                    end)
                    v_2477 = true
                elseif (v_2479:IsA("TextButton") and (v_2479.Name == "MashButton")) then
                    if (type(firesignal) == "function") then
                        pcall(firesignal, v_2479.Activated)
                    end
                    pcall(function()
                        v_2476:FireServer("Tap")
                    end)
                    v_2477 = true
                end
            end
            for v_2480 in pairs(v_84.possessHit) do
                if (not v_2480.Parent) then
                    v_84.possessHit[v_2480] = nil
                end
            end
            return v_2477
        end
        v_1987.possessTask = function()
            local v_2481 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
            if (not v_2481) then
                return false
            end
            local v_2482 = v_1987.possessionGuiInstance()
            if v_2482 then
                local v_2483 = v_1987.possessionRemote()
                if (not v_2483) then
                    return false
                end
                local v_2484 = v_2482:FindFirstChild("MashButton", true)
                if v_2484 then
                    pcall(function()
                        v_2483:FireServer("Tap")
                    end)
                    return true
                end
                return v_1987.possessionHitStep(v_2482, v_2483)
            end
            v_84.possessHit = nil
            local v_2485 = v_2044(v_2025.possess, v_2481.Position, 140)
            if (v_2485 and v_2485.Enabled) then
                local v_2486 = v_2072(v_2485, "possess", 1)
                task.wait(0.2)
                return v_2486
            end
            return false
        end
        do
            local v_2487 = { "Deer", "Boar", "Eagle", "Peacock", "Owl", "Rabbit", "Rooster", "Songbird" }
            local v_2488 = false
            local v_2489 = false
            local v_2490 = false
            local v_2491 = false
            local v_2492 = 0
            local v_2493 = 0
            local v_2494 = 0
            local v_2495 = 0
            local v_2496
            v_2496 = function(v_2497, v_2498, v_2499)
                if ((not v_2497) or (not v_2497.Enabled)) then
                    return false
                end
                local v_2500 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
                v_84.travelNoclip = true
                v_319()
                v_312("Sit")
                if (v_2500 and v_2499) then
                    v_344(v_2500, (v_2499 + Vector3.new(0, 2.5, 4)), v_2499, true)
                end
                pcall(v_84.firePromptZero, v_2497, 1, true)
                task.wait(0.08)
                if (v_2497.Parent and v_2497.Enabled) then
                    pcall(v_84.firePromptZero, v_2497, 1, true)
                end
                v_314()
                v_318()
                v_84.travelNoclip = false
                return true
            end
            local v_2501
            v_2501 = function()
                local v_2502 = v_15:FindFirstChildOfClass("Backpack")
                local v_2503 = v_15.Character
                for v_2504, v_2505 in ipairs({ true, false }) do
                    local v_2506 = ((v_2505 and "CookedFoodCount_") or "FoodCount_")
                    for v_2507, v_2508 in ipairs(v_2487) do
                        local v_2509 = (tonumber(v_15:GetAttribute((v_2506 .. v_2508))) or 0)
                        if (v_2509 > 0) then
                            return v_2508, v_2505
                        end
                    end
                    for v_2510, v_2511 in ipairs({ v_2502, v_2503 }) do
                        if v_2511 then
                            for v_2512, v_2513 in ipairs(v_2511:GetChildren()) do
                                if v_2513:IsA("Tool") then
                                    local v_2514 = string.lower(v_2513.Name)
                                    local v_2515 = ((string.find(v_2514, "cooked", 1, true) ~= nil) or (string.find(v_2514, "roast", 1, true) ~= nil))
                                    if (v_2515 == v_2505) then
                                        for v_2516, v_2517 in ipairs(v_2487) do
                                            if string.find(v_2514, string.lower(v_2517), 1, true) then
                                                return v_2517, v_2505
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
                return nil, false
            end
            v_1987.cubTask = function()
                if (((not v_96.autoCub) or v_2488) or v_621()) then
                    return false
                end
                v_2488 = true
                local v_2518 = false
                local v_2535, v_2536 = pcall(function()
                    local v_2519 = (v_70 and v_70:FindFirstChild("Cub"))
                    local v_2520 = ((v_15:GetAttribute("CubReady") == true) or (v_15:GetAttribute("CubOwned") == true))
                    if (not v_2520) then
                        return
                    end
                    local v_2521 = os.clock()
                    local v_2522 = (tonumber(v_15:GetAttribute("CubDeadUntil")) or 0)
                    local v_2523 = workspace:GetServerTimeNow()
                    if (v_2522 > v_2523) then
                        return
                    end
                    local v_2524 = (v_15:GetAttribute("CubOut") == true)
                    if ((not v_2524) and ((v_2521 - v_2492) > 4)) then
                        local v_2525 = (v_2519 and v_2519:FindFirstChild("Toggle"))
                        if (v_2525 and v_2525:IsA("RemoteEvent")) then
                            v_2492 = v_2521
                            pcall(function()
                                v_2525:FireServer()
                            end)
                            v_2518 = true
                            task.wait(0.25)
                        end
                    end
                    v_2524 = (v_15:GetAttribute("CubOut") == true)
                    if (not v_2524) then
                        return
                    end
                    local v_2526 = (tonumber(v_15:GetAttribute("CubFull")) or 100)
                    local v_2527 = (tonumber(v_96.cubFeedAt) or 60)
                    if ((v_2526 <= v_2527) and ((v_2521 - v_2493) > 2.5)) then
                        local v_2528 = (v_2519 and v_2519:FindFirstChild("Care"))
                        local v_2529, v_2530 = v_2501()
                        if ((v_2528 and v_2528:IsA("RemoteFunction")) and v_2529) then
                            v_2493 = v_2521
                            local v_2531 = pcall(function()
                                return v_2528:InvokeServer("Feed", v_2529, v_2530, 1)
                            end)
                            if v_2531 then
                                v_2518 = true
                                v_99(("cub · fed " .. (tostring(v_2529) .. (((v_2530 and " (cooked)") or "")))))
                            end
                        end
                    end
                    local v_2532 = workspace:FindFirstChild("CubPets")
                    local v_2533 = (v_2532 and v_2532:FindFirstChild("CubPat"))
                    local v_2534 = (v_2533 and ((v_2533:FindFirstChild("CubPatPrompt") or v_2533:FindFirstChildWhichIsA("ProximityPrompt", true))))
                    if ((v_2534 and v_2534.Enabled) and ((v_2521 - v_2494) > 2)) then
                        v_2494 = v_2521
                        if v_2072(v_2534, "cub_pat", 1) then
                            v_2518 = true
                        end
                    end
                end)
                v_2488 = false
                if (not v_2535) then
                    v_99(("cubTask err: " .. tostring(v_2536)))
                end
                return v_2518
            end
            v_1987.wildCubTask = function()
                if ((((not v_96.autoWildCub) or v_2489) or v_621()) or (not v_1993())) then
                    return false
                end
                v_2489 = true
                local v_2537 = false
                local v_2543, v_2544 = pcall(function()
                    local v_2538 = workspace:FindFirstChild("CubWildBody")
                    if (not v_2538) then
                        return
                    end
                    local v_2539 = (v_2538:FindFirstChild("CubWildSpot") or v_2538)
                    local v_2540 = (v_2539 and ((v_2539:FindFirstChild("CubWildPrompt") or v_2539:FindFirstChildWhichIsA("ProximityPrompt", true))))
                    if ((not v_2540) or (not v_2540.Enabled)) then
                        return
                    end
                    local v_2541 = ((v_2066(v_2540) or ((v_2539:IsA("BasePart") and v_2539))) or v_2538:FindFirstChildWhichIsA("BasePart", true))
                    local v_2542 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
                    if ((not v_2542) or (not v_2541)) then
                        return
                    end
                    if (((v_2541.Position - v_2542.Position)).Magnitude > 8) then
                        v_84.travelNoclip = true
                        v_84.sitWarpOnce(v_2542, (v_2541.Position + Vector3.new(0, 3, 4)), v_2541.Position, 0.25)
                        v_84.travelNoclip = false
                    end
                    if v_2540.Enabled then
                        v_2537 = v_2496(v_2540, (v_2540.HoldDuration or 10), v_2541.Position)
                        if v_2537 then
                            v_99("wildCub · interacted")
                        end
                    end
                end)
                v_2489 = false
                if (not v_2543) then
                    v_99(("wildCubTask err: " .. tostring(v_2544)))
                end
                return v_2537
            end
            v_1987.giftBoxTask = function()
                if (((not v_96.autoGiftBox) or v_2490) or v_621()) then
                    return false
                end
                v_2490 = true
                local v_2545 = false
                local v_2562, v_2563 = pcall(function()
                    local v_2546 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
                    if (not v_2546) then
                        return
                    end
                    local v_2547, v_2548, v_2549 = nil, nil, math.huge
                    local v_2550 = v_84.CollectionService
                    if v_2550 then
                        for v_2551, v_2552 in ipairs(v_2550:GetTagged("GiftBox")) do
                            if v_2552:IsDescendantOf(workspace) then
                                local v_2553 = (v_2552:FindFirstChildOfClass("ProximityPrompt") or v_2552:FindFirstChildWhichIsA("ProximityPrompt", true))
                                if (v_2553 and v_2553.Enabled) then
                                    local v_2554 = ((v_2066(v_2553) or ((v_2552:IsA("BasePart") and v_2552))) or v_2552:FindFirstChildWhichIsA("BasePart", true))
                                    if v_2554 then
                                        local v_2555 = ((v_2554.Position - v_2546.Position)).Magnitude
                                        if (v_2555 < v_2549) then
                                            v_2547, v_2548, v_2549 = v_2553, v_2554, v_2555
                                        end
                                    end
                                end
                            end
                        end
                    end
                    if (not v_2547) then
                        for v_2556, v_2557 in ipairs(workspace:GetChildren()) do
                            local v_2558 = v_2557:FindFirstChildWhichIsA("ProximityPrompt", true)
                            if (v_2558 and v_2558.Enabled) then
                                local v_2559 = string.lower((tostring(v_2558.ActionText) .. (" " .. (tostring(v_2558.ObjectText) .. (" " .. tostring(v_2558.Name))))))
                                if string.find(v_2559, "open gift", 1, true) then
                                    local v_2560 = v_2066(v_2558)
                                    if v_2560 then
                                        local v_2561 = ((v_2560.Position - v_2546.Position)).Magnitude
                                        if (v_2561 < v_2549) then
                                            v_2547, v_2548, v_2549 = v_2558, v_2560, v_2561
                                        end
                                    end
                                end
                            end
                        end
                    end
                    if ((not v_2547) or (not v_2548)) then
                        return
                    end
                    if (v_2549 > 6) then
                        v_84.travelNoclip = true
                        v_84.sitWarpOnce(v_2546, (v_2548.Position + Vector3.new(0, 2.5, 4)), v_2548.Position, 0.2)
                        v_84.travelNoclip = false
                    end
                    if v_2547.Enabled then
                        v_2545 = v_2496(v_2547, math.max((tonumber(v_2547.HoldDuration) or 0), 3.0), v_2548.Position)
                        if v_2545 then
                            v_99("giftBox · opened gift")
                        end
                    end
                end)
                v_2490 = false
                if (not v_2562) then
                    v_99(("giftBoxTask err: " .. tostring(v_2563)))
                end
                return v_2545
            end
            v_1987.muayQuestTask = function()
                if ((((not v_96.autoQuest) or v_2491) or v_621()) or (not v_1993())) then
                    return false
                end
                local v_2564 = tostring((v_96.questType or ""))
                if (not string.find(v_2564, "Muay", 1, true)) then
                    return false
                end
                v_2491 = true
                local v_2565 = false
                local v_2597, v_2598 = pcall(function()
                    local v_2566 = v_15.Character
                    local v_2567 = (v_2566 and v_2566:FindFirstChildOfClass("Humanoid"))
                    local v_2568 = (v_2566 and v_2566:FindFirstChild("HumanoidRootPart"))
                    if ((((not v_2566) or (not v_2567)) or (not v_2568)) or (v_2567.Health <= 0)) then
                        return
                    end
                    local v_2569 = v_15:FindFirstChildOfClass("Backpack")
                    local v_2570 = (v_2566:FindFirstChild("MuayFists") or ((v_2569 and v_2569:FindFirstChild("MuayFists"))))
                    if (not v_2570) then
                        return
                    end
                    local v_2571 = {}
                    local v_2572 = v_15:GetAttribute("MuayQuest")
                    if ((type(v_2572) == "string") and (v_2572 ~= "")) then
                        local v_2573, v_2574 = pcall(function()
                            return game:GetService("HttpService"):JSONDecode(v_2572)
                        end)
                        if (v_2573 and (type(v_2574) == "table")) then
                            v_2571 = v_2574
                        end
                    end
                    local v_2575, v_2576 = 250, 500
                    local v_2577 = (v_70 and v_70:FindFirstChild("Combat"))
                    local v_2578 = (v_2577 and v_2577:FindFirstChild("MuayQuestConfig"))
                    if v_2578 then
                        local v_2579, v_2580 = pcall(require, v_2578)
                        if ((v_2579 and (type(v_2580) == "table")) and (type(v_2580.Skills) == "table")) then
                            local v_2581, v_2582 = 0, 0
                            for v_2583, v_2584 in pairs(v_2580.Skills) do
                                if ((type(v_2584) == "table") and (type(v_2584.Goals) == "table")) then
                                    for v_2585, v_2586 in ipairs(v_2584.Goals) do
                                        if ((v_2586.Id == "tree") and (((tonumber(v_2586.N) or 0)) > v_2581)) then
                                            v_2581 = tonumber(v_2586.N)
                                        end
                                        if ((v_2586.Id == "air") and (((tonumber(v_2586.N) or 0)) > v_2582)) then
                                            v_2582 = tonumber(v_2586.N)
                                        end
                                    end
                                end
                            end
                            if (v_2581 > 0) then
                                v_2575 = v_2581
                            end
                            if (v_2582 > 0) then
                                v_2576 = v_2582
                            end
                        end
                    end
                    local v_2587 = (((tonumber(v_2571.tree) or 0)) >= v_2575)
                    local v_2588 = (((tonumber(v_2571.air) or 0)) >= v_2576)
                    if (v_2587 and v_2588) then
                        return
                    end
                    if (v_2570.Parent ~= v_2566) then
                        pcall(function()
                            v_2567:EquipTool(v_2570)
                        end)
                        task.wait(0.06)
                    end
                    if (not v_2587) then
                        local v_2589 = workspace:FindFirstChild("Map_Forest")
                        local v_2590 = (v_2589 and v_2589:FindFirstChild("JungleForest"))
                        if v_2590 then
                            local v_2591, v_2592 = nil, math.huge
                            for v_2593, v_2594 in ipairs(v_2590:GetChildren()) do
                                if ((v_2594:GetAttribute("BananaTree") == true) or (string.sub(v_2594.Name, 1, 11) == "Banana_Tree")) then
                                    local v_2595 = ((v_2594:IsA("BasePart") and v_2594) or v_2594:FindFirstChildWhichIsA("BasePart", true))
                                    if v_2595 then
                                        local v_2596 = ((v_2595.Position - v_2568.Position)).Magnitude
                                        if (v_2596 < v_2592) then
                                            v_2591, v_2592 = v_2595, v_2596
                                        end
                                    end
                                end
                            end
                            if v_2591 then
                                if (v_2592 > 7) then
                                    v_84.travelNoclip = true
                                    v_84.sitWarpOnce(v_2568, (v_2591.Position + Vector3.new(0, 2, 4)), v_2591.Position, 0.22)
                                    v_84.travelNoclip = false
                                else
                                    v_2568.CFrame = CFrame.lookAt(v_2568.Position, Vector3.new(v_2591.Position.X, v_2568.Position.Y, v_2591.Position.Z))
                                end
                                v_2495 = (((v_2495 % 3)) + 1)
                                pcall(function()
                                    v_2570:Activate()
                                end)
                                if v_84.recordCombatInput then
                                    v_84.recordCombatInput("melee")
                                end
                                if v_74 then
                                    pcall(function()
                                        v_74:FireServer(v_2495)
                                    end)
                                end
                                if v_96.bypassKillAura then
                                    task.wait(0.18)
                                end
                                if v_73 then
                                    pcall(function()
                                        v_73:FireServer(v_2495, {})
                                    end)
                                end
                                v_2565 = true
                                return
                            end
                        end
                    end
                    if (not v_2588) then
                        v_2495 = (((v_2495 % 3)) + 1)
                        pcall(function()
                            v_2570:Activate()
                        end)
                        if v_84.recordCombatInput then
                            v_84.recordCombatInput("melee")
                        end
                        if v_74 then
                            pcall(function()
                                v_74:FireServer(v_2495)
                            end)
                        end
                        v_2565 = true
                    end
                end)
                v_2491 = false
                if (not v_2597) then
                    v_99(("muayQuestTask err: " .. tostring(v_2598)))
                end
                return v_2565
            end
        end
        do
            local v_2599 = v_15:FindFirstChild("PlayerGui")
            if v_2599 then
                table.insert(v_84.connections, v_2599.ChildAdded:Connect(function(v_2600)
                    if (not v_84.running) then
                        return
                    end
                    if ((((v_2600.Name == "PossessionMinigame") and ((v_96.autoPossess or v_96.bypassPossess))) and v_1993()) and (not v_621())) then
                        v_88.syncNamecallHook()
                        if (v_96.bypassPossess and v_2600:IsA("ScreenGui")) then
                            v_2600.Enabled = false
                        end
                        local v_2601 = v_1987.possessionRemote()
                        if v_2601 then
                            pcall(function()
                                v_2601:FireServer("Begin")
                            end)
                            v_1987.possessionHitStep(v_2600, v_2601)
                            if v_96.bypassPossess then
                                pcall(function()
                                    v_2601:FireServer("Hit")
                                end)
                                pcall(function()
                                    v_2601:FireServer("Tap")
                                end)
                            end
                        end
                    elseif (((v_96.autoSpark and v_1993()) and (not v_621())) and v_2291()) then
                        v_2293()
                    end
                end))
            end
            local v_2602 = v_1987.possessionRemote()
            if v_2602 then
                table.insert(v_84.connections, v_2602.OnClientEvent:Connect(function(v_2603)
                    if ((not v_84.running) or (v_2603 ~= "Start")) then
                        return
                    end
                    if (not (((((v_96.autoPossess or v_96.bypassPossess)) and v_1993()) and (not v_621())))) then
                        return
                    end
                    v_88.syncNamecallHook()
                    task.delay(0.15, function()
                        if (not v_84.running) then
                            return
                        end
                        local v_2604 = v_1987.possessionRemote()
                        if v_2604 then
                            pcall(function()
                                v_2604:FireServer("Begin")
                            end)
                        end
                    end)
                end))
            end
        end
        task.spawn(function()
            local v_2605 = 0
            local v_2606 = false
            while v_84.running do
                if (not (((((v_96.autoPossess or v_96.bypassPossess)) and v_1993()) and (not v_621())))) then
                    v_2606 = false
                    if (v_84.hookedNamecall and (not ((((v_96.silentAim or v_96.blockNetBeat) or v_96.blockInputTape) or v_96.blockControlState)))) then
                        v_88.syncNamecallHook()
                    end
                    task.wait(0.2)
                    continue
                end
                local v_2607 = v_15.Character
                local v_2608 = (v_2607 and (v_2607:GetAttribute("InPossession") == true))
                local v_2609 = v_1987.possessionGuiInstance()
                if ((not v_2609) and (not v_2608)) then
                    v_84.possessHit = nil
                    v_2606 = false
                    if (v_84.hookedNamecall and (not ((((v_96.silentAim or v_96.blockNetBeat) or v_96.blockInputTape) or v_96.blockControlState)))) then
                        v_88.syncNamecallHook()
                    end
                    task.wait(0.12)
                    continue
                end
                v_88.syncNamecallHook()
                task.wait(0.03)
                if v_96.bypassPossess then
                    local v_2610 = v_15:FindFirstChild("PlayerGui")
                    if v_2610 then
                        for v_2611, v_2612 in ipairs({ "PossessionMinigame", "PossessionDark", "PossessionFaint" }) do
                            local v_2613 = v_2610:FindFirstChild(v_2612)
                            if ((v_2613 and v_2613:IsA("ScreenGui")) and v_2613.Enabled) then
                                v_2613.Enabled = false
                            end
                        end
                    end
                end
                local v_2614 = v_1987.possessionRemote()
                if (not v_2614) then
                    task.wait(0.08)
                    continue
                end
                if (not v_2606) then
                    v_2606 = true
                    pcall(function()
                        v_2614:FireServer("Begin")
                    end)
                end
                if v_2609 then
                    v_1987.possessionHitStep(v_2609, v_2614)
                end
                if v_96.bypassPossess then
                    if ((os.clock() - v_2605) >= 0.04) then
                        v_2605 = os.clock()
                        pcall(function()
                            v_2614:FireServer("Hit")
                        end)
                        pcall(function()
                            v_2614:FireServer("Tap")
                        end)
                    end
                end
            end
        end)
        task.spawn(function()
            while v_84.running do
                if (not (((v_96.autoSpark and v_1993()) and (not v_621())))) then
                    task.wait(0.2)
                    continue
                end
                if v_2291() then
                    v_2293()
                    task.wait(0.03)
                else
                    task.wait(0.12)
                end
            end
        end)
        task.spawn(function()
            local v_2615, v_2616, v_2617, v_2618, v_2619 = nil, 0, 0, 0, nil
            while v_84.running do
                task.wait(0.12)
                if (not ((((v_84.running and v_96.autoGrill) and v_1993()) and (not v_621())))) then
                    v_2615, v_2619 = nil, nil
                    continue
                end
                local v_2620 = (v_84.hrp or ((v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))))
                if (not v_2620) then
                    continue
                end
                local v_2621 = v_1987.roastActionRemote()
                if (not v_2621) then
                    continue
                end
                local v_2622 = os.clock()
                if (v_2622 < ((v_84.roastTakenUntil or 0))) then
                    continue
                end
                local v_2623 = v_1987.roastOwnedActive(v_2620)
                if (not v_2623) then
                    v_2615, v_2619 = nil, nil
                    continue
                end
                if (v_2623 ~= v_2615) then
                    v_2615, v_2616, v_2619 = v_2623, v_2622, nil
                end
                if ((v_2622 - v_2616) > 45) then
                    if ((v_2622 - v_2617) > 0.5) then
                        v_2617 = v_2622
                        pcall(function()
                            v_2621:FireServer("Leave")
                        end)
                        v_2615, v_2619 = nil, nil
                    end
                    continue
                end
                if ((v_2622 - v_2617) < 0.32) then
                    continue
                end
                local v_2624 = v_1987.roastConfigTable()
                local v_2625 = math.clamp((tonumber((v_2624 and v_2624.Sides)) or 2), 1, 6)
                local v_2626 = math.max(0.55, (((tonumber((v_2624 and v_2624.FlipCooldown)) or 0.4)) + 0.15))
                local v_2627 = (tonumber(v_2623:GetAttribute("RoastAngle")) or 0)
                local v_2628 = v_1987.roastFacingSide(v_2624, v_2627, v_2625)
                if (v_2619 and (v_2619 ~= v_2628)) then
                    v_2619 = nil
                end
                local v_2629, v_2630, v_2631 = {}, false, true
                for v_2632 = 1, v_2625, 1 do
                    local v_2633 = (tonumber(v_2623:GetAttribute(("RoastHeat" .. v_2632))) or 0)
                    v_2629[v_2632] = v_2633
                    local v_2634 = v_1987.roastSideState(v_2624, v_2633)
                    if (v_2634 == "Raw") then
                        v_2630 = true
                        v_2631 = false
                    elseif (v_2634 == "Burnt") then
                        v_2631 = false
                    end
                end
                local v_2635 = v_1987.roastSideState(v_2624, (v_2629[v_2628] or 0))
                if (v_2631 or (not v_2630)) then
                    v_2617 = v_2622
                    v_84.roastTakenUntil = (v_2622 + 1.2)
                    pcall(function()
                        v_2621:FireServer("Take")
                    end)
                    v_99(((v_2631 and "minigame · roast take") or "minigame · roast take (burnt side)"))
                    v_2615, v_2619 = nil, nil
                elseif ((((v_2635 == "Cooked") or (v_2635 == "Burnt"))) and v_2630) then
                    if ((v_2619 ~= v_2628) and ((v_2622 - v_2618) >= v_2626)) then
                        v_2617 = v_2622
                        v_2618 = v_2622
                        v_2619 = v_2628
                        pcall(function()
                            v_2621:FireServer("Flip")
                        end)
                    end
                end
            end
        end)
    end
    local v_2636 = (((((game.CreatorType == Enum.CreatorType.Group) and (game.CreatorId > 0))) and game.CreatorId) or 829542496)
    local v_2637 = 1215286942
    local v_2638
    v_2638 = function(v_2639)
        if ((not v_2639) or (v_2639 == v_15)) then
            return nil
        end
        if ((v_2639.UserId == v_2637) or (((game.CreatorType == Enum.CreatorType.User) and (v_2639.UserId == game.CreatorId)))) then
            return ("creator (" .. (v_2639.Name .. ")"))
        end
        if (v_84.adminRankCache and (v_84.adminRankCache[v_2639.UserId] == true)) then
            return ("group admin (" .. (v_2639.Name .. ")"))
        end
        local v_2640 = v_2639:GetAttribute("RankId")
        if (v_2640 == "Admin") then
            return ("rank.Admin (" .. (v_2639.Name .. ")"))
        end
        local v_2641 = v_2639:GetAttribute("RankOwned")
        if ((type(v_2641) == "string") and string.find(v_2641, "Admin", 1, true)) then
            return ("rankOwned.Admin (" .. (v_2639.Name .. ")"))
        end
        local v_2642 = v_2639:GetAttribute("RankTeamIds")
        if ((type(v_2642) == "string") and string.find(v_2642, "Admin", 1, true)) then
            return ("rankTeam.Admin (" .. (v_2639.Name .. ")"))
        end
        local v_2643 = { "FreecamActive", "FreecamAllowed", "AdminInvisible", "AdminFly", "CubAdmin" }
        local v_2644 = { "AdminGhostBody", "AdminInvisible", "AdminFlying" }
        for v_2645, v_2646 in ipairs(v_2643) do
            if (v_2639:GetAttribute(v_2646) == true) then
                return ("player." .. (v_2646 .. (" (" .. (v_2639.Name .. ")"))))
            end
        end
        local v_2647 = v_2639.Character
        if v_2647 then
            for v_2648, v_2649 in ipairs(v_2644) do
                if (v_2647:GetAttribute(v_2649) == true) then
                    return ("character." .. (v_2649 .. (" (" .. (v_2639.Name .. ")"))))
                end
            end
            local v_2650 = v_2647:FindFirstChildOfClass("Humanoid")
            local v_2651 = v_2647:FindFirstChild("HumanoidRootPart")
            if ((((v_2650 and v_2651) and (v_2650.Health > 0)) and (v_2651.Transparency >= 0.99)) and (v_2651.LocalTransparencyModifier >= 0.99)) then
                return ("invisible player (" .. (v_2639.Name .. ")"))
            end
            if (v_2647:FindFirstChild("Freecam") or v_2647:FindFirstChild("FreecamPart")) then
                return ("character freecam (" .. (v_2639.Name .. ")"))
            end
        end
        return nil
    end
    local v_2652
    v_2652 = function()
        for v_2653, v_2654 in ipairs(v_9:GetPlayers()) do
            local v_2655 = v_2638(v_2654)
            if v_2655 then
                return v_2655
            end
        end
        if (workspace:FindFirstChild("Freecam") or workspace:FindFirstChild("FreecamPart")) then
            return "workspace freecam"
        end
        local v_2656 = workspace.CurrentCamera
        if v_2656 then
            local v_2657 = v_2656.Parent
            if (((((v_2657 and (v_2657 ~= workspace)) and (v_2657 ~= v_15.Character)) and v_2657:IsA("Instance")) and v_2657:IsA("Model")) and string.find(string.lower(v_2657.Name), "free", 1, true)) then
                return ("camera detached (" .. (v_2657.Name .. ")"))
            end
        end
        return nil
    end
    local v_2658
    v_2658 = function(v_2659)
        if ((not v_2659) or (not v_84.running)) then
            return
        end
        local v_2660 = ((v_84.adminFlag == nil) or (os.clock() > ((v_84.adminUntil or 0))))
        v_84.adminFlag = v_2659
        v_84.adminUntil = (os.clock() + 6)
        if v_2660 then
            v_99(("guard · admin signal: " .. tostring(v_2659)))
            v_1987.emergencyStop(v_2659)
        end
        if (v_96.adminKick and (not v_84.adminKicked)) then
            v_84.adminKicked = true
            if v_88.saveAccountConfig then
                pcall(v_88.saveAccountConfig, true)
            end
            local v_2661 = ("⛔ ตรวจพบแอดมินเข้าเซิร์ฟเวอร์ (" .. (tostring(v_2659) .. ")"))
            pcall(function()
                v_15:Kick(v_2661)
            end)
            task.delay(1.2, function()
                pcall(function()
                    v_15:Kick(v_2661)
                end)
            end)
        end
    end
    local v_2662
    v_2662 = function(v_2663)
        if ((not v_2663) or (v_2663 == v_15)) then
            return
        end
        task.spawn(function()
            local v_2664 = v_2663.UserId
            if (v_84.adminRankCache[v_2664] == nil) then
                local v_2665, v_2666 = pcall(function()
                    return v_2663:GetRankInGroup(v_2636)
                end)
                if (v_2665 and (type(v_2666) == "number")) then
                    v_84.adminRankCache[v_2664] = ((v_2666 >= 254))
                else
                    v_84.adminRankCache[v_2664] = false
                end
            end
            if (v_84.running and v_96.adminDetect) then
                local v_2667 = v_2638(v_2663)
                if v_2667 then
                    v_2658(v_2667)
                end
            end
        end)
        table.insert(v_84.connections, v_2663.AttributeChanged:Connect(function()
            if (v_84.running and v_96.adminDetect) then
                local v_2668 = v_2638(v_2663)
                if v_2668 then
                    v_2658(v_2668)
                end
            end
        end))
        local v_2669
        v_2669 = function(v_2670)
            if (not v_2670) then
                return
            end
            table.insert(v_84.connections, v_2670.AttributeChanged:Connect(function()
                if (v_84.running and v_96.adminDetect) then
                    local v_2671 = v_2638(v_2663)
                    if v_2671 then
                        v_2658(v_2671)
                    end
                end
            end))
        end
        if v_2663.Character then
            v_2669(v_2663.Character)
        end
        table.insert(v_84.connections, v_2663.CharacterAdded:Connect(v_2669))
        if (v_84.running and v_96.adminDetect) then
            local v_2672 = v_2638(v_2663)
            if v_2672 then
                v_2658(v_2672)
            end
        end
    end
    local v_2673
    v_2673 = function()
        local v_2674 = (v_84.hrp or ((v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))))
        if (not v_2674) then
            return nil
        end
        local v_2675 = math.clamp((tonumber(v_96.safeRange) or 80), 10, 500)
        for v_2676, v_2677 in ipairs(v_9:GetPlayers()) do
            if (v_2677 ~= v_15) then
                local v_2678 = v_2677.Character
                local v_2679 = (v_2678 and v_2678:FindFirstChild("HumanoidRootPart"))
                if (v_2679 and (((v_2679.Position - v_2674.Position)).Magnitude <= v_2675)) then
                    return v_2677.Name
                end
            end
        end
        return nil
    end
    local v_2680 = { "autoMaster", "autoLoop", "farmAnimals", "farmGhosts", "farmBoss", "farmPop", "farmPreta", "farmSaming", "farmKong", "farmGiftBoss", "farmBandits", "digOn", "autoHunt", "autoMine", "autoChop", "autoCraft", "autoCampfire", "lowHpOn", "bossEvade", "bossDodge", "farmGod", "ghostDefend", "ghostWard", "ghostBlock", "dashOnCharge", "autoShoot", "gunFarm", "autoEat", "autoBandage", "autoSpark", "autoGrill", "autoChest", "autoGiftBox", "autoCub", "autoWildCub", "autoPossess", "routeLoop", "autoEvent", "autoQuest", "autoShrine" }
    v_1987.stopEverything = function(v_2681, v_2682, v_2683)
        if v_84.stoppingAll then
            return
        end
        v_84.stoppingAll = true
        local v_2684 = (v_96.digOn or ((v_845 and (coroutine.status(v_845) ~= "dead"))))
        for v_2685, v_2686 in ipairs(v_2680) do
            v_96[v_2686] = false
            if (not v_2683) then
                v_1997(v_2686, false)
            end
        end
        v_84.ghostFirstActive = false
        v_84.needAmmo = false
        v_84.autoTask = "idle"
        pcall(v_2222)
        pcall(function()
            v_88.stopScheduler()
        end)
        pcall(v_623)
        if v_2684 then
            pcall(v_846)
        end
        pcall(v_318)
        pcall(v_314)
        v_84.travelNoclip = false
        v_84.farmNoclipOwned = false
        v_96.noclip = false
        if (not v_2683) then
            v_1997("noclip", false)
        end
        local v_2687 = v_15.Character
        local v_2688 = (v_2687 and v_2687:FindFirstChild("HumanoidRootPart"))
        if v_2688 then
            for v_2689, v_2690 in ipairs(v_2688:GetChildren()) do
                if (v_2690.Name == "forest_anchor") then
                    pcall(function()
                        v_2690:Destroy()
                    end)
                end
            end
        end
        local v_2691 = false
        if (not v_2682) then
            v_2691 = pcall(v_731)
        end
        v_84.stoppingAll = false
        if (v_2681 and (not v_2682)) then
            v_99(("auto · stop all (" .. (tostring(v_2681) .. ")")))
        end
        return v_2691
    end
    v_1987.emergencyStop = function(v_2692)
        v_84.emergencyStopped = true
        v_1987.stopEverything(nil, true)
        v_84.autoTask = "emergency"
        v_99(("guard · emergency stop (" .. (tostring(v_2692) .. ")")))
    end
    for v_2693, v_2694 in ipairs(v_9:GetPlayers()) do
        v_2662(v_2694)
    end
    table.insert(v_84.connections, v_9.PlayerAdded:Connect(function(v_2695)
        v_2662(v_2695)
    end))
    v_1987.espRoot = function()
        return v_105.gui
    end
    v_1987.loadChestMemory = function()
        if ((type(readfile) ~= "function") or (type(isfile) ~= "function")) then
            return
        end
        pcall(function()
            if (not isfile(v_1995())) then
                return
            end
            local v_2696 = readfile(v_1995())
            if ((type(v_2696) ~= "string") or (v_2696 == "")) then
                return
            end
            local v_2697 = v_1990:JSONDecode(v_2696)
            if (type(v_2697) ~= "table") then
                return
            end
            for v_2698, v_2699 in ipairs(v_2697) do
                if ((type(v_2699) == "table") and (type(v_2699.x) == "number")) then
                    local v_2700 = (v_2699.key or ((tostring(v_2699.x) .. (":" .. tostring(v_2699.z)))))
                    if (not v_84.savedChests[v_2700]) then
                        v_84.savedChests[v_2700] = v_2699
                        local v_2701 = v_84.savedChestList
                        if (not v_2701) then
                            v_2701 = {}
                            v_84.savedChestList = v_2701
                        end
                        if ((#v_2701) < 400) then
                            v_2701[((#v_2701) + 1)] = v_2699
                        end
                    end
                end
            end
        end)
    end
    v_1987.saveChestMemory = function()
        if ((not v_96.chestMemory) or (type(writefile) ~= "function")) then
            return
        end
        local v_2702 = {}
        for v_2703, v_2704 in pairs(v_84.savedChests) do
            v_2702[((#v_2702) + 1)] = v_2704
            if ((#v_2702) >= 400) then
                break
            end
        end
        v_1996()
        local v_2705, v_2706 = pcall(function()
            return v_1990:JSONEncode(v_2702)
        end)
        if (v_2705 and (type(v_2706) == "string")) then
            pcall(writefile, v_1995(), v_2706)
        end
    end
    v_84.saveChestMemory = v_1987.saveChestMemory
    v_1987.loadChestMemory()
    local v_2707 = {}
    local v_2708 = {}
    local v_2709 = v_84.drawingLib
    v_1987.dropTracer = function(v_2710)
        local v_2711 = v_2707[v_2710]
        if v_2711 then
            pcall(function()
                if (type(v_2711.Remove) == "function") then
                    v_2711:Remove()
                elseif (type(v_2711.Destroy) == "function") then
                    v_2711:Destroy()
                end
            end)
            v_2707[v_2710] = nil
        end
    end
    v_1987.ensureTracer = function(v_2712, v_2713)
        if (not v_2709) then
            return nil
        end
        local v_2714 = v_2707[v_2712]
        if v_2714 then
            return v_2714
        end
        local v_2716, v_2717 = pcall(function()
            local v_2715 = v_2709.new("Line")
            v_2715.Color = (v_2713 or Color3.fromRGB(255, 255, 255))
            v_2715.Thickness = 1.4
            v_2715.Transparency = 0.35
            v_2715.Visible = false
            return v_2715
        end)
        if (v_2716 and v_2717) then
            v_2707[v_2712] = v_2717
            return v_2717
        end
        return nil
    end
    v_1987.dropMarker = function(v_2718)
        local v_2719 = v_2708[v_2718]
        if v_2719 then
            for v_2720, v_2721 in pairs(v_2719) do
                pcall(function()
                    if (type(v_2721.Remove) == "function") then
                        v_2721:Remove()
                    elseif (type(v_2721.Destroy) == "function") then
                        v_2721:Destroy()
                    end
                end)
            end
            v_2708[v_2718] = nil
        end
    end
    v_1987.ensureMarker = function(v_2722)
        if (not v_2709) then
            return nil
        end
        local v_2723 = v_2708[v_2722]
        if v_2723 then
            return v_2723
        end
        local v_2726, v_2727 = pcall(function()
            local v_2724 = v_2709.new("Circle")
            v_2724.Thickness = 1.5
            v_2724.Filled = false
            v_2724.Color = Color3.fromRGB(255, 185, 60)
            v_2724.NumSides = 16
            v_2724.Radius = 0
            v_2724.Visible = false
            local v_2725 = v_2709.new("Text")
            v_2725.Size = 13
            v_2725.Center = true
            v_2725.Outline = true
            v_2725.OutlineColor = Color3.new(0, 0, 0)
            v_2725.Color = Color3.fromRGB(255, 230, 160)
            v_2725.Visible = false
            return { circle = v_2724, text = v_2725 }
        end)
        if (v_2726 and v_2727) then
            v_2708[v_2722] = v_2727
            return v_2727
        end
        return nil
    end
    do
        local v_2728 = 0
        local v_2729 = false
        local v_2730 = 0
        local v_2731
        v_2731 = function(v_2732)
            if v_2732.waBox then
                for v_2733, v_2734 in pairs(v_2732.waBox) do
                    if v_2734.Visible then
                        v_2734.Visible = false
                    end
                end
            end
            if v_2732.waHealth then
                for v_2735, v_2736 in pairs(v_2732.waHealth) do
                    if v_2736.Visible then
                        v_2736.Visible = false
                    end
                end
            end
            if v_2732.waSkeleton then
                for v_2737, v_2738 in pairs(v_2732.waSkeleton) do
                    if v_2738.Visible then
                        v_2738.Visible = false
                    end
                end
            end
        end
        local v_2739
        v_2739 = function(v_2740)
            local v_2741 = (v_96.waTracerOrigin or "Bottom")
            if (v_2741 == "Top") then
                return Vector2.new((v_2740.X * 0.5), 2)
            elseif (v_2741 == "Center") then
                return Vector2.new((v_2740.X * 0.5), (v_2740.Y * 0.5))
            elseif (v_2741 == "Mouse") then
                return v_11:GetMouseLocation()
            end
            return Vector2.new((v_2740.X * 0.5), (v_2740.Y - 2))
        end
        local v_2742
        v_2742 = function(v_2743, v_2744, v_2745, v_2746, v_2747, v_2748)
            if (not v_2747) then
                return
            end
            if (not ((v_2745 and v_2746))) then
                if v_2747.Visible then
                    v_2747.Visible = false
                end
                return
            end
            local v_2749, v_2750 = v_2743:WorldToViewportPoint(v_2745.Position)
            local v_2751, v_2752 = v_2743:WorldToViewportPoint(v_2746.Position)
            if (((((((((((not ((v_2750 and v_2752))) or (v_2749.Z <= 0)) or (v_2751.Z <= 0)) or (v_2749.X < (-60))) or (v_2749.X > (v_2744.X + 60))) or (v_2749.Y < (-60))) or (v_2749.Y > (v_2744.Y + 60))) or (v_2751.X < (-60))) or (v_2751.X > (v_2744.X + 60))) or (v_2751.Y < (-60))) or (v_2751.Y > (v_2744.Y + 60))) then
                if v_2747.Visible then
                    v_2747.Visible = false
                end
                return
            end
            v_2747.From = Vector2.new(v_2749.X, v_2749.Y)
            v_2747.To = Vector2.new(v_2751.X, v_2751.Y)
            v_2747.Color = v_2748
            v_2747.Visible = true
        end
        table.insert(v_84.connections, v_10.RenderStepped:Connect(function()
            if (not v_84.running) then
                for v_2753 in pairs(v_2707) do
                    v_1987.dropTracer(v_2753)
                end
                for v_2754 in pairs(v_2708) do
                    v_1987.dropMarker(v_2754)
                end
                for v_2755, v_2756 in pairs(v_84.esp) do
                    if (v_2756.draw and v_2756.draw.Visible) then
                        v_2756.draw.Visible = false
                    end
                    v_2731(v_2756)
                end
                return
            end
            local v_2757 = (next(v_84.esp) ~= nil)
            local v_2758 = (((v_2709 ~= nil) and v_2757) and (((v_96.waBoxEsp or v_96.waHealthEsp) or v_96.waSkeletonEsp)))
            local v_2759 = (((v_84.hasDrawing == true) and (v_96.drawEsp == true)) and v_2757)
            local v_2760 = ((v_2759 or v_2758) or (((v_2709 ~= nil) and ((v_96.tracerOn or v_96.chestEsp)))))
            if (not v_2760) then
                if v_2729 then
                    v_2729 = false
                    for v_2761, v_2762 in pairs(v_84.esp) do
                        if (v_2762.draw and v_2762.draw.Visible) then
                            v_2762.draw.Visible = false
                        end
                        v_2731(v_2762)
                    end
                    if next(v_2707) then
                        for v_2763 in pairs(v_2707) do
                            v_1987.dropTracer(v_2763)
                        end
                    end
                    if next(v_2708) then
                        for v_2764 in pairs(v_2708) do
                            v_1987.dropMarker(v_2764)
                        end
                    end
                end
                return
            end
            local v_2765 = math.clamp((tonumber(v_96.waEspFps) or (((v_96.lowLagMode and 30) or 60))), 10, 144)
            local v_2766 = os.clock()
            if (v_2729 and ((v_2766 - v_2730) < ((1 / v_2765)))) then
                return
            end
            v_2730 = v_2766
            v_2729 = true
            local v_2884, v_2885 = pcall(function()
                local v_2767 = workspace.CurrentCamera
                if (not v_2767) then
                    return
                end
                local v_2768 = v_2767.ViewportSize
                local v_2769 = v_15.Character
                local v_2770 = (v_2769 and v_2769:FindFirstChild("HumanoidRootPart"))
                local v_2771 = ((v_2770 and v_2770.Position) or v_2767.CFrame.Position)
                local v_2772 = v_2739(v_2768)
                local v_2773 = (((v_2709 ~= nil) and v_96.tracerOn) and (v_2770 ~= nil))
                local v_2774 = ((v_2773 and {}) or nil)
                local v_2775 = ((v_96.waRainbow and Color3.fromHSV((((os.clock() * 0.45)) % 1), 1, 1)) or nil)
                local v_2776 = math.clamp((tonumber(v_96.waBoxThickness) or 1), 1, 5)
                local v_2777 = (v_96.waBoxStyle or "Corner")
                for v_2778, v_2779 in pairs(v_84.esp) do
                    local v_2780 = v_2779.draw
                    local v_2781 = v_2779.part
                    local v_2782 = (v_892[v_2779.kind] or v_892.animal)
                    local v_2783 = (((v_2778.Parent ~= nil) and (v_2781 ~= nil)) and (v_2781.Parent ~= nil))
                    if (not v_2783) then
                        if (v_2780 and v_2780.Visible) then
                            v_2780.Visible = false
                        end
                        v_2731(v_2779)
                    else
                        local v_2784 = v_2781.Position
                        local v_2785, v_2786
                        if v_2780 then
                            v_2785, v_2786 = v_2767:WorldToViewportPoint((v_2784 + ((v_2779.offset or Vector3.new(0, 3, 0)))))
                            if (v_2786 and (v_2785.Z > 0)) then
                                v_2780.Position = Vector2.new(v_2785.X, v_2785.Y)
                                if v_2775 then
                                    v_2780.Color = v_2775
                                end
                                if (not v_2780.Visible) then
                                    v_2780.Visible = true
                                end
                                local v_2787 = math.floor(((v_2784 - v_2771)).Magnitude)
                                local v_2788 = v_2779.hum
                                local v_2789 = ((v_2788 and math.floor(v_2788.Health)) or (-1))
                                local v_2790 = (v_2779.title or "")
                                if (((v_2779.lastDist ~= v_2787) or (v_2779.lastHp ~= v_2789)) or (v_2779.lastTitle ~= v_2790)) then
                                    v_2779.lastDist = v_2787
                                    v_2779.lastHp = v_2789
                                    v_2779.lastTitle = v_2790
                                    local v_2791 = tostring(v_2790):gsub("[^%g ]", "")
                                    if (v_2791 == "") then
                                        v_2791 = tostring((v_2779.kind or "ESP")):upper()
                                    end
                                    v_2780.Text = ((((v_2789 >= 0)) and string.format("%s | %d HP | %d studs", v_2791, v_2789, v_2787)) or string.format("%s | %d studs", v_2791, v_2787))
                                end
                            elseif v_2780.Visible then
                                v_2780.Visible = false
                            end
                        end
                        if ((v_2779.waBox or v_2779.waHealth) or v_2779.waSkeleton) then
                            local v_2792, v_2793 = v_2785, v_2786
                            if (v_2792 == nil) then
                                v_2792, v_2793 = v_2767:WorldToViewportPoint(v_2784)
                            end
                            local v_2794 = ((v_2784 - v_2767.CFrame.Position)).Magnitude
                            local v_2795 = math.clamp((tonumber(v_96.espRange) or 350), 50, 4000)
                            if (((not v_2793) or (v_2792.Z <= 0)) or (v_2794 > v_2795)) then
                                v_2731(v_2779)
                            else
                                local v_2796 = (v_2775 or v_2782.fill)
                                local v_2797 = (v_2779.extents or Vector3.new(3.5, 5.5, 2.5))
                                local v_2798 = v_2781.CFrame
                                local v_2799, v_2800 = v_2767:WorldToViewportPoint(((v_2798 * CFrame.new(0, (v_2797.Y * 0.5), 0))).Position)
                                local v_2801, v_2802 = v_2767:WorldToViewportPoint(((v_2798 * CFrame.new(0, ((-v_2797.Y) * 0.5), 0))).Position)
                                if (((not ((v_2800 and v_2802))) or (v_2799.Z <= 0)) or (v_2801.Z <= 0)) then
                                    v_2731(v_2779)
                                else
                                    local v_2803 = math.max(12, (v_2801.Y - v_2799.Y))
                                    local v_2804 = math.max(8, (v_2803 * 0.65))
                                    local v_2805 = Vector2.new((v_2799.X - (v_2804 * 0.5)), v_2799.Y)
                                    local v_2806 = Vector2.new(v_2804, v_2803)
                                    if v_2779.waBox then
                                        local v_2807 = v_2779.waBox
                                        for v_2808, v_2809 in pairs(v_2807) do
                                            v_2809.Visible = false
                                        end
                                        if v_96.waBoxEsp then
                                            if ((v_2777 == "ThreeD") and v_2807.C1) then
                                                local v_2810, v_2811, v_2812 = (v_2797.X * 0.5), (v_2797.Y * 0.5), (v_2797.Z * 0.5)
                                                local v_2813 = v_2767:WorldToViewportPoint(((v_2798 * CFrame.new((-v_2810), v_2811, (-v_2812)))).Position)
                                                local v_2814 = v_2767:WorldToViewportPoint(((v_2798 * CFrame.new(v_2810, v_2811, (-v_2812)))).Position)
                                                local v_2815 = v_2767:WorldToViewportPoint(((v_2798 * CFrame.new((-v_2810), (-v_2811), (-v_2812)))).Position)
                                                local v_2816 = v_2767:WorldToViewportPoint(((v_2798 * CFrame.new(v_2810, (-v_2811), (-v_2812)))).Position)
                                                local v_2817 = v_2767:WorldToViewportPoint(((v_2798 * CFrame.new((-v_2810), v_2811, v_2812))).Position)
                                                local v_2818 = v_2767:WorldToViewportPoint(((v_2798 * CFrame.new(v_2810, v_2811, v_2812))).Position)
                                                local v_2819 = v_2767:WorldToViewportPoint(((v_2798 * CFrame.new((-v_2810), (-v_2811), v_2812))).Position)
                                                local v_2820 = v_2767:WorldToViewportPoint(((v_2798 * CFrame.new(v_2810, (-v_2811), v_2812))).Position)
                                                if ((((((((v_2813.Z > 0) and (v_2814.Z > 0)) and (v_2815.Z > 0)) and (v_2816.Z > 0)) and (v_2817.Z > 0)) and (v_2818.Z > 0)) and (v_2819.Z > 0)) and (v_2820.Z > 0)) then
                                                    local v_2821
                                                    v_2821 = function(v_2822)
                                                        return Vector2.new(v_2822.X, v_2822.Y)
                                                    end
                                                    local v_2823, v_2824, v_2825, v_2826 = v_2821(v_2813), v_2821(v_2814), v_2821(v_2815), v_2821(v_2816)
                                                    local v_2827, v_2828, v_2829, v_2830 = v_2821(v_2817), v_2821(v_2818), v_2821(v_2819), v_2821(v_2820)
                                                    v_2807.TopLeft.From, v_2807.TopLeft.To, v_2807.TopLeft.Visible = v_2823, v_2824, true
                                                    v_2807.TopRight.From, v_2807.TopRight.To, v_2807.TopRight.Visible = v_2824, v_2826, true
                                                    v_2807.BottomLeft.From, v_2807.BottomLeft.To, v_2807.BottomLeft.Visible = v_2825, v_2826, true
                                                    v_2807.BottomRight.From, v_2807.BottomRight.To, v_2807.BottomRight.Visible = v_2823, v_2825, true
                                                    v_2807.Left.From, v_2807.Left.To, v_2807.Left.Visible = v_2827, v_2828, true
                                                    v_2807.Right.From, v_2807.Right.To, v_2807.Right.Visible = v_2828, v_2830, true
                                                    v_2807.Top.From, v_2807.Top.To, v_2807.Top.Visible = v_2829, v_2830, true
                                                    v_2807.Bottom.From, v_2807.Bottom.To, v_2807.Bottom.Visible = v_2827, v_2829, true
                                                    v_2807.C1.From, v_2807.C1.To, v_2807.C1.Visible = v_2823, v_2827, true
                                                    v_2807.C2.From, v_2807.C2.To, v_2807.C2.Visible = v_2824, v_2828, true
                                                    v_2807.C3.From, v_2807.C3.To, v_2807.C3.Visible = v_2825, v_2829, true
                                                    v_2807.C4.From, v_2807.C4.To, v_2807.C4.Visible = v_2826, v_2830, true
                                                end
                                            elseif (v_2777 == "Full") then
                                                v_2807.Left.From, v_2807.Left.To, v_2807.Left.Visible = v_2805, (v_2805 + Vector2.new(0, v_2806.Y)), true
                                                v_2807.Right.From, v_2807.Right.To, v_2807.Right.Visible = (v_2805 + Vector2.new(v_2806.X, 0)), (v_2805 + v_2806), true
                                                v_2807.Top.From, v_2807.Top.To, v_2807.Top.Visible = v_2805, (v_2805 + Vector2.new(v_2806.X, 0)), true
                                                v_2807.Bottom.From, v_2807.Bottom.To, v_2807.Bottom.Visible = (v_2805 + Vector2.new(0, v_2806.Y)), (v_2805 + v_2806), true
                                            elseif ((v_2777 == "Corner") and v_2807.TopLeft) then
                                                local v_2831 = math.max(4, (v_2804 * 0.22))
                                                v_2807.TopLeft.From, v_2807.TopLeft.To, v_2807.TopLeft.Visible = v_2805, (v_2805 + Vector2.new(v_2831, 0)), true
                                                v_2807.TopRight.From, v_2807.TopRight.To, v_2807.TopRight.Visible = (v_2805 + Vector2.new(v_2806.X, 0)), (v_2805 + Vector2.new((v_2806.X - v_2831), 0)), true
                                                v_2807.BottomLeft.From, v_2807.BottomLeft.To, v_2807.BottomLeft.Visible = (v_2805 + Vector2.new(0, v_2806.Y)), (v_2805 + Vector2.new(v_2831, v_2806.Y)), true
                                                v_2807.BottomRight.From, v_2807.BottomRight.To, v_2807.BottomRight.Visible = (v_2805 + v_2806), (v_2805 + Vector2.new((v_2806.X - v_2831), v_2806.Y)), true
                                                v_2807.Left.From, v_2807.Left.To, v_2807.Left.Visible = v_2805, (v_2805 + Vector2.new(0, v_2831)), true
                                                v_2807.Right.From, v_2807.Right.To, v_2807.Right.Visible = (v_2805 + Vector2.new(v_2806.X, 0)), (v_2805 + Vector2.new(v_2806.X, v_2831)), true
                                                v_2807.Top.From, v_2807.Top.To, v_2807.Top.Visible = (v_2805 + Vector2.new(0, v_2806.Y)), (v_2805 + Vector2.new(0, (v_2806.Y - v_2831))), true
                                                v_2807.Bottom.From, v_2807.Bottom.To, v_2807.Bottom.Visible = (v_2805 + v_2806), (v_2805 + Vector2.new(v_2806.X, (v_2806.Y - v_2831))), true
                                            end
                                            for v_2832, v_2833 in pairs(v_2807) do
                                                if v_2833.Visible then
                                                    v_2833.Color = v_2796
                                                    v_2833.Thickness = v_2776
                                                end
                                            end
                                        end
                                    end
                                    if v_2779.waHealth then
                                        local v_2834 = v_2779.waHealth
                                        local v_2835 = v_2779.hum
                                        if (((v_96.waHealthEsp and v_2835) and (v_2835.MaxHealth > 0)) and (v_2835.Health > 0)) then
                                            local v_2836 = math.clamp((v_2835.Health / v_2835.MaxHealth), 0, 1)
                                            local v_2837 = math.max(10, (v_2803 * 0.85))
                                            local v_2838 = 4
                                            local v_2839 = Vector2.new(((v_2805.X - v_2838) - 3), (v_2805.Y + (((v_2803 - v_2837)) * 0.5)))
                                            v_2834.Outline.Size = Vector2.new(v_2838, v_2837)
                                            v_2834.Outline.Position = v_2839
                                            v_2834.Outline.Visible = true
                                            v_2834.Fill.Size = Vector2.new((v_2838 - 2), math.max(1, (v_2837 * v_2836)))
                                            v_2834.Fill.Position = Vector2.new((v_2839.X + 1), (v_2839.Y + (v_2837 * ((1 - v_2836)))))
                                            v_2834.Fill.Color = Color3.fromRGB(math.floor((255 - (255 * v_2836))), math.floor((255 * v_2836)), 0)
                                            v_2834.Fill.Visible = true
                                            v_2834.Text.Text = (tostring(math.floor(v_2835.Health)) .. " HP")
                                            v_2834.Text.Position = Vector2.new((v_2839.X - 40), ((v_2839.Y + (v_2837 * 0.5)) - 6))
                                            v_2834.Text.Visible = (v_2837 >= 20)
                                        else
                                            for v_2840, v_2841 in pairs(v_2834) do
                                                if v_2841.Visible then
                                                    v_2841.Visible = false
                                                end
                                            end
                                        end
                                    end
                                    if v_2779.waSkeleton then
                                        local v_2842 = v_2779.waSkeleton
                                        if (v_96.waSkeletonEsp and v_2778:IsA("Model")) then
                                            local v_2843 = (v_2775 or v_2782.outline)
                                            local v_2844 = v_2778:FindFirstChild("Head")
                                            local v_2845 = (v_2778:FindFirstChild("UpperTorso") or v_2778:FindFirstChild("Torso"))
                                            local v_2846 = (v_2778:FindFirstChild("LowerTorso") or v_2845)
                                            if (((v_2844 and v_2845) and v_2844:IsA("BasePart")) and v_2845:IsA("BasePart")) then
                                                local v_2847 = (v_2778:FindFirstChild("LeftUpperArm") or v_2778:FindFirstChild("Left Arm"))
                                                local v_2848 = (v_2778:FindFirstChild("LeftLowerArm") or v_2847)
                                                local v_2849 = (v_2778:FindFirstChild("RightUpperArm") or v_2778:FindFirstChild("Right Arm"))
                                                local v_2850 = (v_2778:FindFirstChild("RightLowerArm") or v_2849)
                                                local v_2851 = (v_2778:FindFirstChild("LeftUpperLeg") or v_2778:FindFirstChild("Left Leg"))
                                                local v_2852 = (v_2778:FindFirstChild("LeftLowerLeg") or v_2851)
                                                local v_2853 = (v_2778:FindFirstChild("RightUpperLeg") or v_2778:FindFirstChild("Right Leg"))
                                                local v_2854 = (v_2778:FindFirstChild("RightLowerLeg") or v_2853)
                                                v_2742(v_2767, v_2768, v_2844, v_2845, v_2842.Head, v_2843)
                                                v_2742(v_2767, v_2768, v_2845, v_2846, v_2842.UpperSpine, v_2843)
                                                v_2742(v_2767, v_2768, v_2845, v_2847, v_2842.LeftShoulder, v_2843)
                                                v_2742(v_2767, v_2768, v_2847, v_2848, v_2842.LeftUpperArm, v_2843)
                                                v_2742(v_2767, v_2768, v_2848, v_2778:FindFirstChild("LeftHand"), v_2842.LeftLowerArm, v_2843)
                                                v_2742(v_2767, v_2768, v_2845, v_2849, v_2842.RightShoulder, v_2843)
                                                v_2742(v_2767, v_2768, v_2849, v_2850, v_2842.RightUpperArm, v_2843)
                                                v_2742(v_2767, v_2768, v_2850, v_2778:FindFirstChild("RightHand"), v_2842.RightLowerArm, v_2843)
                                                v_2742(v_2767, v_2768, v_2846, v_2851, v_2842.LeftHip, v_2843)
                                                v_2742(v_2767, v_2768, v_2851, v_2852, v_2842.LeftUpperLeg, v_2843)
                                                v_2742(v_2767, v_2768, v_2852, v_2778:FindFirstChild("LeftFoot"), v_2842.LeftLowerLeg, v_2843)
                                                v_2742(v_2767, v_2768, v_2846, v_2853, v_2842.RightHip, v_2843)
                                                v_2742(v_2767, v_2768, v_2853, v_2854, v_2842.RightUpperLeg, v_2843)
                                                v_2742(v_2767, v_2768, v_2854, v_2778:FindFirstChild("RightFoot"), v_2842.RightLowerLeg, v_2843)
                                            else
                                                for v_2855, v_2856 in pairs(v_2842) do
                                                    if v_2856.Visible then
                                                        v_2856.Visible = false
                                                    end
                                                end
                                            end
                                        else
                                            for v_2857, v_2858 in pairs(v_2842) do
                                                if v_2858.Visible then
                                                    v_2858.Visible = false
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                        if (((((v_2773 and (v_2779.kind ~= "friend")) and (v_2779.kind ~= "chest")) and (v_2779.kind ~= "ore")) and (v_2779.kind ~= "tree")) and (v_2779.kind ~= "home")) then
                            local v_2859, v_2860 = v_2785, v_2786
                            if (v_2859 == nil) then
                                v_2859, v_2860 = v_2767:WorldToViewportPoint((v_2784 + Vector3.new(0, 2.4, 0)))
                            end
                            if ((v_2860 and (v_2859.Z > 0)) and v_2782) then
                                v_2774[v_2778] = true
                                local v_2861 = v_1987.ensureTracer(v_2778, (v_2775 or v_2782.fill))
                                if v_2861 then
                                    v_2861.From = v_2772
                                    v_2861.To = Vector2.new(v_2859.X, v_2859.Y)
                                    v_2861.Color = (v_2775 or v_2782.fill)
                                    v_2861.Visible = true
                                end
                            end
                        end
                    end
                end
                if v_2774 then
                    for v_2862 in pairs(v_2707) do
                        if (not v_2774[v_2862]) then
                            v_1987.dropTracer(v_2862)
                        end
                    end
                elseif next(v_2707) then
                    for v_2863 in pairs(v_2707) do
                        v_1987.dropTracer(v_2863)
                    end
                end
                if ((v_2709 and v_96.chestEsp) and v_2770) then
                    local v_2864 = math.clamp((tonumber(v_96.espRange) or 350), 50, 4000)
                    local v_2865 = {}
                    local v_2866 = v_15:GetAttribute("MapChestPos")
                    if ((typeof(v_2866) == "Vector3") and (not v_84.isPosOpened(v_2866))) then
                        local v_2867, v_2868 = v_2767:WorldToViewportPoint((v_2866 + Vector3.new(0, 1.5, 0)))
                        if (v_2868 and (v_2867.Z > 0)) then
                            v_2865.map_chest = true
                            local v_2869 = v_1987.ensureMarker("map_chest")
                            if v_2869 then
                                local v_2870 = ((v_2866 - v_2770.Position)).Magnitude
                                local v_2871 = Vector2.new(v_2867.X, v_2867.Y)
                                v_2869.circle.Center = v_2871
                                v_2869.circle.Radius = math.clamp((1400 / math.max(v_2870, 8)), 6, 40)
                                v_2869.circle.Visible = true
                                v_2869.text.Position = (v_2871 + Vector2.new(0, (-22)))
                                v_2869.text.Text = string.format("สมบัติฝังดิน  %d studs", math.floor(v_2870))
                                v_2869.text.Visible = true
                            end
                        end
                    end
                    if v_96.chestMemory then
                        local v_2872 = (v_84.savedChestList or {})
                        for v_2873, v_2874 in ipairs(v_2872) do
                            local v_2875 = Vector3.new(v_2874.x, v_2874.y, v_2874.z)
                            local v_2876 = ((v_2875 - v_2770.Position)).Magnitude
                            if (v_2876 <= v_2864) then
                                local v_2877, v_2878 = v_2767:WorldToViewportPoint((v_2875 + Vector3.new(0, 1.5, 0)))
                                if (v_2878 and (v_2877.Z > 0)) then
                                    local v_2879 = ("mem_" .. tostring(v_2873))
                                    v_2865[v_2879] = true
                                    local v_2880 = v_1987.ensureMarker(v_2879)
                                    if v_2880 then
                                        local v_2881 = Vector2.new(v_2877.X, v_2877.Y)
                                        v_2880.circle.Center = v_2881
                                        v_2880.circle.Radius = math.clamp((1200 / math.max(v_2876, 8)), 5, 40)
                                        v_2880.circle.Visible = true
                                        v_2880.text.Position = (v_2881 + Vector2.new(0, (-22)))
                                        v_2880.text.Text = string.format("%s  %d studs", tostring(v_2874.name), math.floor(v_2876))
                                        v_2880.text.Visible = true
                                    end
                                end
                            end
                        end
                    end
                    for v_2882 in pairs(v_2708) do
                        if (not v_2865[v_2882]) then
                            v_1987.dropMarker(v_2882)
                        end
                    end
                elseif next(v_2708) then
                    for v_2883 in pairs(v_2708) do
                        v_1987.dropMarker(v_2883)
                    end
                end
            end)
            if (not v_2884) then
                v_2728 += 1
                if ((v_2728 % 60) == 1) then
                    v_99(("ext · render err " .. tostring(v_2885)))
                end
            end
        end))
    end
    task.spawn(function()
        local v_2886 = 0
        local v_2887 = 0
        local v_2888 = 0
        while v_84.running do
            task.wait(0.25)
            local v_2889 = os.clock()
            local v_2890 = v_1993()
            local v_2891 = false
            if v_96.adminDetect then
                if ((v_2889 - v_2887) > 0.45) then
                    v_2887 = v_2889
                    local v_2892 = v_2652()
                    if v_2892 then
                        v_2658(v_2892)
                    elseif (v_84.adminFlag and (v_2889 > ((v_84.adminUntil or 0)))) then
                        v_84.adminFlag = nil
                        v_84.adminUntil = 0
                        v_2891 = true
                    end
                end
            elseif v_84.adminFlag then
                v_84.adminFlag = nil
                v_84.adminUntil = 0
                v_2891 = true
            end
            if v_2891 then
                if v_84.emergencyStopped then
                    v_84.emergencyStopped = false
                    v_99("guard · admin signal cleared")
                end
                pcall(v_731)
                if ((v_96.autoLoop and v_84.running) and v_88.startScheduler) then
                    pcall(v_88.startScheduler)
                end
            end
            local v_2893 = false
            if v_96.safeMode then
                local v_2894 = v_2673()
                if v_2894 then
                    v_84.safeUntil = (v_2889 + 1.5)
                    if (not v_84.safeBlocked) then
                        v_84.safeBlocked = true
                        v_84.safeName = v_2894
                        v_99(("guard · safe mode near " .. v_2894))
                        pcall(v_731)
                    end
                elseif (v_84.safeBlocked and (v_2889 > ((v_84.safeUntil or 0)))) then
                    v_84.safeBlocked = false
                    v_84.safeName = nil
                    v_99("guard · safe mode clear")
                    v_2893 = true
                end
            elseif v_84.safeBlocked then
                v_84.safeBlocked = false
                v_84.safeName = nil
                v_99("guard · safe mode off")
                v_2893 = true
            end
            if v_2893 then
                pcall(v_731)
                if ((v_96.autoLoop and v_84.running) and v_88.startScheduler) then
                    pcall(v_88.startScheduler)
                end
            end
            if (((v_2889 - v_2886) > 1) and (not v_84.lobbyBusy)) then
                v_2886 = v_2889
                if v_2890 then
                    v_84.routePending = false
                    if ((v_84.routePhase == "lobby") or (v_84.routePhase == "exiting")) then
                        v_84.routePhase = "idle"
                        v_2001()
                    end
                    if (v_84.routePhase == "idle") then
                        v_84.routeStartedAt = (v_84.routeStartedAt or v_2889)
                    end
                    if ((((not v_622()) and v_84.needAmmo) and ((v_96.buyAmmo or v_96.autoReconnect))) and ((v_2889 - v_2888) > 4)) then
                        v_2888 = v_2889
                        v_1987.requestLobby("ammo")
                    elseif (((not v_622()) and v_96.routeLoop) and (v_84.routePhase ~= "exiting")) then
                        local v_2895 = math.max(30, (((tonumber(v_96.routeSessionMin) or 25)) * 60))
                        local v_2896 = (v_2889 - ((v_84.routeStartedAt or v_2889)))
                        local v_2897 = false
                        local v_2898 = "session"
                        if (v_2896 >= v_2895) then
                            v_2897 = true
                        elseif (v_96.routeAutoExit and v_88.worldDay) then
                            local v_2899 = v_88.worldDay()
                            local v_2900 = (tonumber(v_96.exitDay) or 0)
                            if ((v_2900 > 0) and (v_2899 >= v_2900)) then
                                v_2897 = true
                                v_2898 = ("day " .. tostring(v_2899))
                            end
                        end
                        if v_2897 then
                            v_84.routeCycles = (((v_84.routeCycles or 0)) + 1)
                            v_1987.requestLobby(v_2898)
                        end
                    end
                else
                    if ((not v_622()) and (((v_96.routeLoop or v_84.needAmmo) or v_84.routePending))) then
                        v_84.routePhase = "lobby"
                        pcall(v_2107)
                        task.wait(0.4)
                        v_1987.lobbyEnterForest()
                    end
                end
            end
        end
    end)
    v_1987.status = function()
        local v_2901 = (v_84.routePhase or "idle")
        if v_84.lobbyBusy then
            v_2901 = (v_2901 .. " (busy)")
        end
        return v_2901
    end
    task.spawn(function()
        local v_2902 = 0
        local v_2903 = 0
        local v_2904 = 0
        local v_2905 = 0
        local v_2906 = 0
        local v_2907 = 0
        local v_2908 = 0
        local v_2909 = 0
        local v_2910 = 0
        local v_2911 = 0
        while v_84.running do
            task.wait(0.4)
            local v_2912 = os.clock()
            if ((v_2912 - v_2902) < 0.6) then
                continue
            end
            v_2902 = v_2912
            local v_2913 = v_621()
            local v_2914 = ((v_84.farmAttackWindow or v_84.lobbyBusy) or v_84.retreating)
            if (((not v_2913) and (not v_2914)) and (not v_1987.gunFarmActive())) then
                if (v_96.autoGiftBox and ((v_2912 - v_2910) > 0.6)) then
                    v_2910 = v_2912
                    pcall(v_1987.giftBoxTask)
                end
                if (v_96.autoCub and ((v_2912 - v_2908) > 1.2)) then
                    v_2908 = v_2912
                    pcall(v_1987.cubTask)
                end
            end
            local v_2915 = v_1993()
            if (not v_2915) then
                continue
            end
            if ((((((v_96.nightGhostFirst and (not v_2913)) and (not v_96.farmGhosts)) and (not v_84.ghostFirstActive)) and (not v_84.ghostManualOff)) and (not v_84.retreating)) and (not v_84.loadingConfig)) then
                local v_2916 = ((v_88.worldHour and v_88.worldHour()) or 12)
                local v_2917 = ((v_2916 >= 18) or (v_2916 < 6))
                if v_2917 then
                    local v_2918 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
                    local v_2919 = 0
                    if v_2918 then
                        for v_2920, v_2921 in ipairs(v_165()) do
                            if ((((v_2921.kind == "ghost") or (v_2921.kind == "boss"))) and (v_2921.dist <= ((tonumber(v_96.ghostFirstRange) or 400)))) then
                                v_2919 += 1
                                if (v_2919 >= 1) then
                                    break
                                end
                            end
                        end
                    end
                    if (v_2919 > 0) then
                        v_84.ghostFirstActive = true
                        v_96.farmGhosts = true
                        pcall(v_513)
                        pcall(v_731)
                        v_99("night · ghost-first engaged")
                    end
                end
            elseif (v_84.ghostFirstActive and (((not v_96.nightGhostFirst) or v_2913))) then
                v_84.ghostFirstActive = false
                if v_96.farmGhosts then
                    v_96.farmGhosts = false
                    pcall(v_513)
                    pcall(v_731)
                end
            elseif v_84.ghostFirstActive then
                local v_2922 = (v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))
                local v_2923 = ((v_88.worldHour and v_88.worldHour()) or 12)
                local v_2924 = ((v_2923 >= 6) and (v_2923 < 18))
                local v_2925 = false
                if v_2922 then
                    for v_2926, v_2927 in ipairs(v_165()) do
                        if ((((v_2927.kind == "ghost") or (v_2927.kind == "boss"))) and (v_2927.dist <= ((tonumber(v_96.ghostFirstRange) or 400)))) then
                            v_2925 = true
                            break
                        end
                    end
                end
                if ((v_2924 or (not v_2925)) or (v_96.farmGhosts ~= true)) then
                    v_84.ghostFirstActive = false
                    if v_96.farmGhosts then
                        v_96.farmGhosts = false
                        pcall(v_513)
                        pcall(v_731)
                    end
                    v_99("night · ghost-first done")
                end
            end
            local v_2928 = (((v_84.farmAttackWindow or v_84.farmHasTarget) or v_84.farmHostileEngaged) or v_84.lobbyBusy)
            if ((v_96.autoEat and (not v_2913)) and ((v_2912 - v_2903) > 1.2)) then
                v_2903 = v_2912
                pcall(v_1987.eatTask)
            end
            if (((not v_2913) and (not v_2928)) and (not v_1987.gunFarmActive())) then
                if (((v_96.autoSpark or v_96.autoCampfire)) and ((v_2912 - v_2904) > 2)) then
                    local v_2929 = workspace:FindFirstChild("UpTreeFireBox")
                    local v_2930 = ((v_2929 and tonumber(v_2929:GetAttribute("Fuel"))) or 0)
                    local v_2931 = (v_2929 and (v_2929:GetAttribute("Lit") == true))
                    if (v_2929 and (((not v_2931) or (v_2930 < 0.35)))) then
                        v_2904 = v_2912
                        if ((v_2930 < 0.35) and v_88.topUpFire) then
                            pcall(function()
                                v_88.topUpFire(3, 0.95)
                            end)
                        end
                        if (v_96.autoSpark and (not v_2931)) then
                            pcall(v_1987.sparkTask)
                        end
                    end
                end
                local v_2932 = (v_96.autoGrill and (v_1987.roastOwnedActive() ~= nil))
                if ((v_96.autoGrill and (not v_2932)) and ((v_2912 - v_2905) > 3)) then
                    v_2905 = v_2912
                    pcall(v_1987.grillTask)
                end
                if (not v_2932) then
                    if (v_96.autoChest and ((v_2912 - v_2906) > 0.25)) then
                        v_2906 = v_2912
                        pcall(v_1987.chestTask)
                    end
                    if (v_96.autoWildCub and ((v_2912 - v_2909) > 1.0)) then
                        v_2909 = v_2912
                        pcall(v_1987.wildCubTask)
                    end
                    if ((v_96.autoQuest and ((v_2912 - v_2911) > 0.22)) and v_1987.muayQuestTask) then
                        v_2911 = v_2912
                        pcall(v_1987.muayQuestTask)
                    end
                    if (v_96.autoPossess and ((v_2912 - v_2907) > 2)) then
                        v_2907 = v_2912
                        pcall(v_1987.possessTask)
                    end
                end
            end
        end
    end)
    v_1987.applyUiScale = function(v_2933)
        local v_2934 = (v_84.window and v_84.window.Instance)
        if (not v_2934) then
            return
        end
        local v_2935 = v_2934
        while (v_2935 and (not v_2935:IsA("ScreenGui"))) do
            v_2935 = v_2935.Parent
        end
        if (not v_2935) then
            return
        end
        local v_2936 = v_2935
        for v_2937, v_2938 in ipairs(v_2935:GetChildren()) do
            if v_2938:IsA("GuiObject") then
                v_2936 = v_2938
                break
            end
        end
        local v_2939 = v_2936:FindFirstChild("ui_scale_marker")
        if (not v_2939) then
            v_2939 = Instance.new("UIScale")
            v_2939.Name = "ui_scale_marker"
            pcall(function()
                v_2939.Parent = v_2936
            end)
        end
        local v_2940 = math.clamp((tonumber(v_2933) or 1), 0.5, 1.6)
        if v_11.TouchEnabled then
            v_2940 = math.min(v_2940, 0.9)
        end
        v_2939.Scale = v_2940
    end
    v_1987.inForest = v_1993
    v_1987.findPrompt = v_2044
    v_1987.findPromptIn = v_2058
    v_1987.goUsePrompt = v_2072
    v_1987.fireNamedRemote = v_2080
    v_1987.hasAutoload = v_2010
    v_1987.installAutoload = v_2017
    v_1987.queueReload = v_2022
    v_1987.lobbyCycle = v_2107
    v_1987.saveRoute = v_2001
    v_1987.loadRoute = v_2005
    v_1987.ghostDefenseTick = v_2246
    v_1987.releaseBlock = v_2222
    v_1987.keyEvent = v_2219
end)()
v_1987.saveRoute = v_1987.saveRoute
if (v_84.routePhase == nil) then
    v_84.routePhase = "idle"
end
pcall(v_1987.loadRoute)
if (v_84.routePhase == "idle") then
    v_84.routePhase = ((v_1987.inForest() and "forest") or "idle")
    v_84.routeStartedAt = os.clock()
end
v_88.gunFarmActive = v_1987.gunFarmActive
do
    local v_2941 = v_15:FindFirstChild("PlayerGui")
    if v_2941 then
        for v_2942, v_2943 in ipairs(v_2941:GetChildren()) do
            if (v_2943:IsA("ScreenGui") and (v_2943.Name == "forest_hub")) then
                pcall(function()
                    v_2943:Destroy()
                end)
            end
        end
    end
end
local v_2944
;(function()
    local v_2945
    v_2945 = function(v_2946)
        if ((type(v_2946) ~= "string") or ((#v_2946) < 50000)) then
            return false
        end
        if (not string.find(v_2946, "return VantixUI", (-256), true)) then
            return false
        end
        local v_2947 = loadstring(v_2946)
        return (type(v_2947) == "function")
    end
    local v_2948
    v_2948 = function(v_2949)
        local v_2950, v_2951 = pcall(function()
            return game:HttpGet(v_2949)
        end)
        if (v_2950 and v_2945(v_2951)) then
            return v_2951
        end
        local v_2952 = (((((typeof(request) == "function") and request)) or (((typeof(http_request) == "function") and http_request))) or ((syn and syn.request)))
        if v_2952 then
            local v_2953, v_2954 = pcall(v_2952, { Url = v_2949, Method = "GET" })
            if ((v_2953 and (type(v_2954) == "table")) and v_2945(v_2954.Body)) then
                return v_2954.Body
            end
        end
        return nil
    end
    local v_2955 = v_2948("https://raw.githubusercontent.com/Snipez-Dev/Vantix/refs/heads/main/VantixUI6")
    pcall(function()
        if v_2945(v_2955) then
            if (typeof(writefile) == "function") then
                writefile("vantixui6_cache.lua", v_2955)
            end
        elseif (((typeof(isfile) == "function") and (typeof(readfile) == "function")) and isfile("vantixui6_cache.lua")) then
            local v_2956 = readfile("vantixui6_cache.lua")
            if v_2945(v_2956) then
                v_2955 = v_2956
            elseif (typeof(delfile) == "function") then
                pcall(delfile, "vantixui6_cache.lua")
            end
        end
    end)
    assert(v_2945(v_2955), "[ThePran] Failed to fetch valid VantixUI6 (delete corrupt vantixui6_cache.lua in workspace and retry)")
    v_2955 = v_2955:gsub("game:HttpGetAsync%(", "game:HttpGet(")
    v_2955 = v_2955:gsub("text%s*=%s*player%.DisplayName", "text=\"\"")
    v_2955 = v_2955:gsub("rnd%(avatarImg,99%)", function(v_2957)
        return (v_2957 .. "\n\t\tdo\n\t\t\tlocal dot = Instance.new(\"Frame\")\n\t\t\tdot.Name = \"OnlineDot\"\n\t\t\tdot.Size = UDim2.new(0, 11, 0, 11)\n\t\t\tdot.AnchorPoint = Vector2.new(0.5, 0.5)\n\t\t\tdot.Position = UDim2.new(0, 8 + 23 + 16, 0.5, 16)\n\t\t\tdot.BackgroundColor3 = Color3.fromRGB(35, 200, 80)\n\t\t\tdot.BorderSizePixel = 0\n\t\t\tdot.ZIndex = 10\n\t\t\tlocal dc = Instance.new(\"UICorner\"); dc.CornerRadius = UDim.new(1, 0); dc.Parent = dot\n\t\t\tlocal ds = Instance.new(\"UIStroke\"); ds.Color = Color3.fromRGB(20, 20, 24); ds.Thickness = 2; ds.Parent = dot\n\t\t\tdot.Parent = profileSection\n\t\tend")
    end)
    v_2955 = v_2955:gsub("size=UDim2%.new%(0,140,0,105%)", "size=UDim2.new(0,240,0,180)")
    v_2955 = v_2955:gsub("pos=UDim2%.new%(0%.5,0,0%.5,%-12%)", "pos=UDim2.new(0.5,0,0.5,-26)")
    v_2955 = v_2955:gsub("Size=UDim2%.fromScale%(0%.8,0%.8%)", "Size=UDim2.fromScale(1,1)")
    v_2955 = v_2955:gsub("font=Enum%.Font%.BuilderSans,%s*size=12,colorKey=\"muted\"", "font=Enum.Font.BuilderSansBold,size=22,colorKey=\"white\"")
    v_2955 = v_2955:gsub("sz=UDim2%.new%(0,260,0,18%),pos=UDim2%.new%(0%.5,0,0%.5,36%)", "sz=UDim2.new(0,420,0,30),pos=UDim2.new(0.5,0,0.5,74)")
    v_2955 = v_2955:gsub("return table%.concat%(tbl, \", \"%)", "return #tbl == #options and \"ทั้งหมด\" or #tbl == 1 and tbl[1] or (\"เลือก \" .. #tbl .. \"/\" .. #options)")
    v_2955 = v_2955:gsub("(if #tbl == 0 then%s+return )\"None\"", "%1\"ไม่ได้เลือก\"")
    local v_2958, v_2959 = loadstring(v_2955)
    assert(v_2958, ("[ThePran] VantixUI6 compile error: " .. tostring(v_2959)))
    local v_2960 = v_2958()
    assert(v_2960, "[ThePran] VantixUI6 returned nil")
    v_2944 = v_2960:CreateWindow({ Title = "The Pran", Theme = "MattVantix", AccentColor = Color3.fromRGB(255, 255, 255), LogoID = 110034487018208, Size = { 760, 480 } })
    v_2944.Instance = v_2944.Gui
    v_84.window = v_2944
    pcall(function()
        local v_2961 = v_2944.Gui
        if v_2961 then
            v_2961.Name = v_105.randomName("ui")
            if (type(gethui) == "function") then
                local v_2962, v_2963 = pcall(gethui)
                if ((v_2962 and (typeof(v_2963) == "Instance")) and (v_2961.Parent ~= v_2963)) then
                    v_2961.Parent = v_2963
                end
            end
        end
    end)
    pcall(function()
        local v_2964 = v_2944.Gui
        local v_2965 = (v_2964 and v_2964:FindFirstChild("Win"))
        if v_2965 then
            local v_2966 = workspace.CurrentCamera
            local v_2967 = (((v_2966 and v_2966.ViewportSize)) or Vector2.new(1280, 720))
            local v_2968 = (v_11.TouchEnabled == true)
            local v_2969 = (((v_2968 and (not v_11.KeyboardEnabled))) or ((v_2968 and (math.min(v_2967.X, v_2967.Y) < 620))))
            local v_2970 = math.min((math.max(280, (v_2967.X - (((v_2969 and 28) or 60)))) / 760), (math.max(200, (v_2967.Y - (((v_2969 and 36) or 64)))) / 480))
            local v_2971 = ((v_2969 and math.clamp(v_2970, 0.44, 0.96)) or math.clamp(v_2970, 0.65, 1.0))
            local v_2972 = (v_2965:FindFirstChild("ui_scale_marker") or Instance.new("UIScale"))
            v_2972.Name = "ui_scale_marker"
            v_2972.Scale = v_2971
            v_2972.Parent = v_2965
        end
    end)
    local v_2973 = {}
    v_2944.SetFlag = function(v_2974, v_2975, v_2976)
        local v_2977 = v_2973[v_2975]
        if v_2977 then
            pcall(v_2977, v_2976)
        end
    end
    local v_2978
    v_2978 = function(v_2979)
        if ((type(v_2979) ~= "string") or (v_2979 == "")) then
            return nil
        end
        return v_2979:gsub("(%l)(%u)", "%1-%2"):lower()
    end
    local v_2980 = v_2944.AddTab
    v_2944.AddTab = function(v_2981, v_2982)
        local v_2983 = (((type(v_2982) == "table") and ((v_2982.Title or "Tab"))) or tostring((v_2982 or "Tab")))
        local v_2984 = (((type(v_2982) == "table") and v_2978(v_2982.Icon)) or nil)
        local v_2985 = v_2980(v_2944, v_2983, v_2984)
        local v_2986 = true
        local v_2987
        v_2987 = function()
            local v_2988 = {}
            v_2988.AddLabel = function(v_2989, v_2990)
                local v_2991 = (((type(v_2990) == "table") and (((v_2990.Title or v_2990.Text) or ""))) or tostring((v_2990 or "")))
                local v_2992 = (((type(v_2990) == "table") and v_2978(v_2990.Icon)) or nil)
                local v_2993 = v_2985:AddLabel(v_2991, v_2992)
                return { SetText = function(v_2994, v_2995)
                    pcall(function()
                        v_2993:Set(tostring((v_2995 or "")))
                    end)
                end, Set = function(v_2996, v_2997)
                    pcall(function()
                        v_2993:Set(tostring((v_2997 or "")))
                    end)
                end }
            end
            v_2988.AddToggle = function(v_2998, v_2999)
                local v_3000 = v_2999.Flag
                local v_3001 = v_2999.Callback
                local v_3002 = false
                local v_3004 = v_2985:AddToggle({ Key = v_3000, Title = (v_2999.Title or ""), Subtitle = v_2999.Subtitle, Icon = v_2978(v_2999.Icon), Default = (v_2999.Default == true), Callback = function(v_3003)
                    if v_3002 then
                        return
                    end
                    if v_3001 then
                        v_3001(v_3003)
                    end
                end })
                if v_3000 then
                    v_2973[v_3000] = function(v_3005)
                        local v_3006 = (v_3005 == true)
                        v_3002 = true
                        pcall(function()
                            v_3004:Set(v_3006)
                        end)
                        v_3002 = false
                        if v_3001 then
                            v_3001(v_3006)
                        end
                    end
                end
                return v_3004
            end
            v_2988.AddSlider = function(v_3007, v_3008)
                local v_3009 = v_3008.Flag
                local v_3010 = v_3008.Callback
                local v_3011 = (tonumber(v_3008.Step) or 1)
                local v_3012 = 1
                if ((v_3011 > 0) and (v_3011 < 1)) then
                    if (v_3011 == 0.5) then
                        v_3012 = 2
                    elseif (v_3011 == 0.1) then
                        v_3012 = 10
                    else
                        v_3012 = 100
                    end
                end
                local v_3013 = math.floor(((((tonumber(v_3008.Min) or 0)) * v_3012) + 0.5))
                local v_3014 = math.floor(((((tonumber(v_3008.Max) or 100)) * v_3012) + 0.5))
                local v_3015 = math.floor((((((tonumber(v_3008.Default) or tonumber(v_3008.Min)) or 0)) * v_3012) + 0.5))
                local v_3016 = (v_3008.Title or "")
                if ((v_3012 == 100) and (not string.find(v_3016, "%%", 1, false))) then
                    v_3016 = (v_3016 .. " (x0.01)")
                elseif (v_3012 == 10) then
                    v_3016 = (v_3016 .. " (x0.1)")
                elseif (v_3012 == 2) then
                    v_3016 = (v_3016 .. " (x0.5)")
                end
                local v_3017 = false
                local v_3020 = v_2985:AddSlider({ Key = v_3009, Title = v_3016, Subtitle = v_3008.Subtitle, Icon = v_2978(v_3008.Icon), Min = v_3013, Max = v_3014, Default = v_3015, Callback = function(v_3018)
                    if v_3017 then
                        return
                    end
                    local v_3019 = (((tonumber(v_3018) or v_3013)) / v_3012)
                    if v_3010 then
                        v_3010(v_3019)
                    end
                end })
                if v_3009 then
                    v_2973[v_3009] = function(v_3021)
                        local v_3022 = math.clamp(math.floor(((((tonumber(v_3021) or 0)) * v_3012) + 0.5)), v_3013, v_3014)
                        v_3017 = true
                        pcall(function()
                            v_3020:Set(v_3022)
                        end)
                        v_3017 = false
                        if v_3010 then
                            v_3010((v_3022 / v_3012))
                        end
                    end
                end
                return v_3020
            end
            v_2988.AddDropdown = function(v_3023, v_3024)
                local v_3025 = v_3024.Flag
                local v_3026 = v_3024.Callback
                local v_3027 = (v_3024.Options or {})
                local v_3028 = 1
                if (type(v_3024.Default) == "number") then
                    v_3028 = v_3024.Default
                elseif (type(v_3024.Default) == "string") then
                    for v_3029, v_3030 in ipairs(v_3027) do
                        if (v_3030 == v_3024.Default) then
                            v_3028 = v_3029
                            break
                        end
                    end
                end
                local v_3031 = false
                local v_3032 = v_2985:AddDropdown({ Title = (v_3024.Title or ""), Subtitle = v_3024.Subtitle, Icon = v_2978(v_3024.Icon), Options = v_3027, Default = v_3028 })
                if (v_3032 and v_3032.Changed) then
                    v_3032.Changed:Connect(function(v_3033)
                        if v_3031 then
                            return
                        end
                        if v_3026 then
                            v_3026(v_3033)
                        end
                    end)
                end
                if v_3025 then
                    v_2973[v_3025] = function(v_3034)
                        v_3031 = true
                        pcall(function()
                            v_3032:Set(v_3034)
                        end)
                        v_3031 = false
                        if v_3026 then
                            v_3026(v_3034)
                        end
                    end
                end
                return v_3032
            end
            v_2988.AddInput = function(v_3035, v_3036)
                local v_3037 = v_3036.Flag
                local v_3038 = v_3036.Callback
                local v_3039 = false
                local v_3041 = v_2985:AddTextBox({ Key = v_3037, Title = (v_3036.Title or ""), Subtitle = v_3036.Subtitle, Icon = v_2978(v_3036.Icon), Placeholder = (v_3036.Placeholder or ""), Default = (v_3036.Default or ""), Callback = function(v_3040)
                    if v_3039 then
                        return
                    end
                    if v_3038 then
                        v_3038(v_3040)
                    end
                end })
                if (v_3041 and v_3041.Changed) then
                    v_3041.Changed:Connect(function(v_3042)
                        if v_3039 then
                            return
                        end
                        if v_3038 then
                            v_3038(v_3042)
                        end
                    end)
                end
                if v_3036.Button then
                    local v_3043 = v_3036.Button
                    v_2985:AddButton({ Title = (((v_3036.Title or "")) .. (" (" .. (((v_3043.Title or "Go")) .. ")"))), Icon = v_2978(v_3043.Icon), ButtonText = (v_3043.Title or "Go"), Callback = function()
                        local v_3044 = ((((v_3041 and v_3041.Get) and v_3041:Get())) or "")
                        if v_3043.Callback then
                            v_3043.Callback(v_3044)
                        end
                    end })
                end
                if v_3037 then
                    v_2973[v_3037] = function(v_3045)
                        local v_3046 = tostring((v_3045 or ""))
                        v_3039 = true
                        pcall(function()
                            v_3041:Set(v_3046)
                        end)
                        v_3039 = false
                        if v_3038 then
                            v_3038(v_3046)
                        end
                    end
                end
                return v_3041
            end
            v_2988.AddButton = function(v_3047, v_3048)
                return v_2985:AddButton({ Title = (v_3048.Title or ""), Subtitle = v_3048.Subtitle, Icon = v_2978(v_3048.Icon), ButtonText = (v_3048.ButtonText or "Run"), Callback = v_3048.Callback })
            end
            return v_2988
        end
        local v_3049 = v_2987()
        v_3049.VTab = v_2985
        v_3049.AddSection = function(v_3050, v_3051)
            if (not v_2986) then
                pcall(function()
                    v_2985:AddSeparator()
                end)
            end
            v_2986 = false
            local v_3052 = (((type(v_3051) == "table") and ((v_3051.Title or ""))) or tostring((v_3051 or "")))
            local v_3053 = (((type(v_3051) == "table") and v_2978(v_3051.Icon)) or nil)
            if (v_3052 ~= "") then
                pcall(function()
                    v_2985:AddLabel(v_3052, v_3053)
                end)
            end
            return v_2987()
        end
        return v_3049
    end
end)()
if (v_1987 and v_1987.applyUiScale) then
    pcall(v_1987.applyUiScale, v_96.uiScale)
end
local v_3054
v_3054 = function(v_3055, v_3056)
    if v_96.safeMode then
        return
    end
    pcall(function()
        if (v_2944 and v_2944.Notify) then
            v_2944:Notify({ Title = "The Pran", Text = tostring((v_3055 or "")), Duration = 2.5 })
        end
    end)
end
;(function()
    local v_3057 = v_2944:AddTab({ Title = "หน้าหลัก", Icon = "home" })
    v_84.ui = (v_84.ui or {})
    local v_3058 = { idle = "ว่าง", campfire = "ก่อกองไฟ", craft = "คราฟต์", hunt = "ล่าสัตว์", iron = "ขุดเหล็ก", wood = "ตัดไม้", waiting = "รอ (ฟาร์ม/ขุดแยกกำลังทำงาน)", retreat = "ถอย", dead = "ตาย", emergency = "หยุดฉุกเฉิน", safe = "หยุด (ผู้เล่นใกล้)", retreating = "กำลังถอย" }
    local v_3059
    v_3059 = function(v_3060)
        return (v_3058[tostring((v_3060 or "idle"))] or tostring((v_3060 or "idle")))
    end
    local v_3061 = nil
    local v_3062 = nil
    do
        local v_3063 = { card = Color3.fromRGB(20, 20, 22), inner = Color3.fromRGB(16, 16, 18), line = Color3.fromRGB(34, 34, 38), text = Color3.fromRGB(255, 255, 255), mute = Color3.fromRGB(130, 130, 140), amber = Color3.fromRGB(245, 158, 11), coral = Color3.fromRGB(224, 83, 83), sea = Color3.fromRGB(59, 130, 246), green = Color3.fromRGB(46, 204, 113), violet = Color3.fromRGB(170, 120, 255) }
        local v_3064
        v_3064 = function(v_3065, v_3066, v_3067)
            local v_3068 = Instance.new(v_3065)
            for v_3069, v_3070 in pairs(v_3066) do
                v_3068[v_3069] = v_3070
            end
            v_3068.Parent = v_3067
            return v_3068
        end
        local v_3071
        v_3071 = function(v_3072, v_3073)
            v_3073.BorderSizePixel = 0
            v_3073.BackgroundColor3 = (v_3073.BackgroundColor3 or v_3063.inner)
            local v_3074 = v_3064("Frame", v_3073, v_3072)
            v_3064("UICorner", { CornerRadius = UDim.new(0, 8) }, v_3074)
            v_3064("UIStroke", { Color = v_3063.line, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, v_3074)
            return v_3074
        end
        local v_3075
        v_3075 = function(v_3076, v_3077, v_3078, v_3079, v_3080, v_3081, v_3082, v_3083)
            return v_3064("TextLabel", { Text = v_3077, TextSize = v_3078, TextColor3 = v_3079, Position = v_3080, Size = v_3081, Font = (v_3082 or Enum.Font.BuilderSans), TextXAlignment = (v_3083 or Enum.TextXAlignment.Left), TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1 }, v_3076)
        end
        local v_3084, v_3085, v_3086 = Enum.Font.BuilderSansBold, Enum.Font.BuilderSansMedium, Enum.TextXAlignment.Right
        local v_3087 = v_3057.VTab
        local v_3088 = (v_3087 and v_3087.Scroll)
        if ((not v_3088) and v_2944.Gui) then
            local v_3089 = v_2944.Gui:FindFirstChild("Tab_หน้าหลัก", true)
            v_3088 = (v_3089 and v_3089:FindFirstChild("Scroll"))
        end
        if v_3088 then
            local v_3090 = v_3088:FindFirstChildOfClass("UIListLayout")
            if v_3090 then
                v_3090.Padding = UDim.new(0, 10)
            end
            local v_3091 = (v_3088.Parent and v_3088.Parent:FindFirstChild("HDiv"))
            if v_3091 then
                v_3091.BackgroundTransparency = 1
            end
            local v_3092 = v_3064("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, LayoutOrder = (-2) }, v_3088)
            v_3062 = v_3075(v_3092, "ภาพรวมการล่า • The Pran", 13, v_3063.mute, UDim2.fromOffset(0, 3), UDim2.new(1, 0, 0, 20), v_3085)
            local v_3093 = v_3071(v_3088, { Size = UDim2.new(1, 0, 0, 262), BackgroundColor3 = v_3063.card, LayoutOrder = (-1) })
            v_3064("UIPadding", { PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14), PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }, v_3093)
            v_3061 = { coins0 = (tonumber((v_15:GetAttribute("GhoulCoins") or v_15:GetAttribute("Coins"))) or 0), seconds = 0, C = v_3063 }
            v_3075(v_3093, "เหรียญผี (Ghoul Coins)", 12, v_3063.mute, UDim2.new(), UDim2.new(0.55, 0, 0, 16))
            v_3061.money = v_3075(v_3093, "0", 28, v_3063.text, UDim2.fromOffset(0, 17), UDim2.new(0.55, 0, 0, 30), v_3084)
            v_3061.rate = v_3075(v_3093, "+0 ระหว่างเปิดสคริป", 11, v_3063.mute, UDim2.fromOffset(0, 47), UDim2.new(0.55, 0, 0, 15))
            v_3075(v_3093, "สถานะ", 12, v_3063.mute, UDim2.new(0.55, 0, 0, 0), UDim2.new(0.45, 0, 0, 16), nil, v_3086)
            v_3061.status = v_3075(v_3093, "— ไม่ได้ใช้งาน", 13, v_3063.mute, UDim2.new(0.55, 0, 0, 20), UDim2.new(0.45, 0, 0, 20), v_3085, v_3086)
            v_3061.sub = v_3075(v_3093, "", 11, v_3063.mute, UDim2.new(0.55, 0, 0, 43), UDim2.new(0.45, 0, 0, 15), nil, v_3086)
            local v_3094
            v_3094 = function(v_3095, v_3096)
                local v_3097 = UDim2.new((((v_3095 - 1)) * 0.25), 0, 0, 70)
                v_3075(v_3093, v_3096, 12, v_3063.mute, v_3097, UDim2.new(0.25, 0, 0, 16))
                return v_3075(v_3093, "-", 15, v_3063.text, (v_3097 + UDim2.fromOffset(0, 18)), UDim2.new(0.25, 0, 0, 20), v_3084)
            end
            v_3061.farms, v_3061.digs = v_3094(1, "ฟาร์ม / ฟัน"), v_3094(2, "ขุดแร่")
            v_3061.dodges, v_3061.time = v_3094(3, "ยิง / หลบผี"), v_3094(4, "เวลาฟาร์ม")
            local v_3098
            v_3098 = function(v_3099, v_3100, v_3101)
                local v_3102 = v_3071(v_3093, { Size = UDim2.new((1 / 3), (-6), 0, 52), Position = UDim2.new((((v_3099 - 1)) / 3), (((v_3099 - 1)) * 3), 0, 118) })
                v_3075(v_3102, v_3100, 11, v_3063.mute, UDim2.fromOffset(12, 8), UDim2.new(1, (-24), 0, 14))
                return v_3075(v_3102, "-", 14, v_3101, UDim2.fromOffset(12, 25), UDim2.new(1, (-24), 0, 20), v_3084)
            end
            v_3061.meat = v_3098(1, "เนื้อในตัว", v_3063.coral)
            v_3061.inv = v_3098(2, "ไม้ / เหล็ก / วิญญาณ", v_3063.text)
            v_3061.weapon = v_3098(3, "อาวุธ", v_3063.amber)
            local v_3103
            v_3103 = function(v_3104, v_3105, v_3106)
                v_3075(v_3093, v_3105, 12, v_3063.mute, UDim2.fromOffset(0, v_3104), UDim2.fromOffset(70, 18))
                local v_3107 = v_3064("Frame", { Size = UDim2.new(1, (-150), 0, 5), Position = UDim2.fromOffset(74, (v_3104 + 7)), BackgroundColor3 = v_3063.line, BorderSizePixel = 0 }, v_3093)
                v_3064("UICorner", { CornerRadius = UDim.new(0, 3) }, v_3107)
                local v_3108 = v_3064("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = v_3106, BorderSizePixel = 0 }, v_3107)
                v_3064("UICorner", { CornerRadius = UDim.new(0, 3) }, v_3108)
                local v_3109 = v_3075(v_3093, "-", 12, v_3063.mute, UDim2.new(1, (-70), 0, v_3104), UDim2.fromOffset(70, 18), nil, v_3086)
                return function(v_3110, v_3111, v_3112)
                    v_3108.Size = UDim2.fromScale(((((v_3111 and (v_3111 > 0))) and math.clamp((v_3110 / v_3111), 0, 1)) or 0), 1)
                    v_3109.Text = v_3112
                end
            end
            v_3061.hp = v_3103(182, "เลือด", v_3063.coral)
            v_3061.sanity = v_3103(206, "สติ", v_3063.violet)
            v_3061.xp = v_3103(230, "เลเวล", v_3063.sea)
        end
    end
    local v_3113 = v_3057:AddSection({ Title = "ออโต้คลิกเดียว", Icon = "target", Color = "Green" })
    local v_3114
    v_3114 = function(v_3115)
        if (v_3061 and v_3061.status) then
            pcall(function()
                v_3061.status.Text = ((v_3115 and "● ออโต้รวม: เปิด") or "— ออโต้รวม: ปิด")
                v_3061.status.TextColor3 = ((v_3115 and v_3061.C.green) or v_3061.C.mute)
            end)
        end
    end
    v_84.ui.autoModeText = v_3114
    local v_3116 = { { "farmAnimals", false }, { "farmGhosts", false }, { "farmBoss", false }, { "farmSaming", false }, { "digOn", false }, { "autoHunt", true }, { "autoMine", true }, { "autoChop", true }, { "autoCraft", true }, { "autoCampfire", true }, { "lowHpOn", true }, { "bossEvade", true }, { "ghostDefend", true }, { "bossDodge", true }, { "farmGod", true }, { "ghostWard", false }, { "autoLoop", true } }
    local v_3117 = { "autoMaster", "autoLoop", "farmAnimals", "farmGhosts", "farmBoss", "farmPop", "farmPreta", "farmSaming", "farmKong", "farmGiftBoss", "farmBandits", "digOn", "autoHunt", "autoMine", "autoChop", "autoCraft", "autoCampfire", "lowHpOn", "bossEvade", "bossDodge", "farmGod", "ghostDefend", "ghostWard", "ghostBlock", "dashOnCharge", "autoShoot", "gunFarm", "autoEat", "autoBandage", "autoSpark", "autoGrill", "autoChest", "autoGiftBox", "autoCub", "autoWildCub", "autoPossess", "routeLoop", "autoEvent", "autoQuest", "autoShrine" }
    local v_3118 = false
    local v_3119
    v_3119 = function(v_3120)
        if v_3118 then
            return
        end
        v_3118 = true
        v_96.autoMaster = false
        if v_1987.stopEverything then
            pcall(v_1987.stopEverything, (v_3120 or "master off"))
        else
            for v_3121, v_3122 in ipairs(v_3117) do
                v_96[v_3122] = false
                pcall(function()
                    v_2944:SetFlag(v_3122, false)
                end)
            end
            pcall(function()
                v_88.stopScheduler()
            end)
            pcall(v_623)
            pcall(v_846)
            pcall(v_318)
            pcall(v_314)
            pcall(v_731)
            v_84.travelNoclip = false
            v_84.autoTask = "idle"
        end
        for v_3123, v_3124 in ipairs(v_3117) do
            v_96[v_3124] = false
            pcall(function()
                v_2944:SetFlag(v_3124, false)
            end)
        end
        v_3118 = false
        v_3114(false)
    end
    local v_3125
    v_3125 = function(v_3126)
        if v_3126 then
            for v_3127, v_3128 in ipairs(v_3116) do
                pcall(function()
                    v_2944:SetFlag(v_3128[1], v_3128[2])
                end)
            end
            v_731()
            if v_96.autoLoop then
                v_88.startScheduler()
            end
            v_3114(true)
        else
            v_3119("master off")
        end
    end
    v_3113:AddToggle({ Title = "ออโต้ทั้งหมด (สวิตช์เดียว)", Default = false, Flag = "autoMaster", Callback = function(v_3129)
        v_96.autoMaster = v_3129
        if ((v_84.loadingConfig or v_3118) or v_84.stoppingAll) then
            return
        end
        v_3125(v_3129)
        v_3054(((v_3129 and "เปิดออโต้ทั้งหมดแล้ว") or "ปิดออโต้ทั้งหมดแล้ว"), ((v_3129 and "Success") or "Info"))
    end })
    v_3113:AddButton({ Title = "หยุดทุกอย่างทันที", ButtonText = "หยุด", Variant = "Outline", Callback = function()
        pcall(v_3119, "stop button")
        v_3114(false)
        v_3054("หยุดทุกอย่างแล้ว", "Info")
    end })
    local v_3130 = v_3057:AddSection({ Title = "ลูปอัตโนมัติ (กลางวัน / กลางคืน)", Icon = "route", Color = "Green" })
    v_3130:AddToggle({ Title = "เปิดลูปอัตโนมัติ", Default = false, Flag = "autoLoop", Callback = function(v_3131)
        v_96.autoLoop = v_3131
        if (v_84.loadingConfig or v_84.stoppingAll) then
            return
        end
        if v_3131 then
            v_88.startScheduler()
        else
            v_88.stopScheduler()
        end
    end })
    v_3130:AddToggle({ Title = "ล่าสัตว์อัตโนมัติ", Default = true, Flag = "autoHunt", Callback = function(v_3132)
        v_96.autoHunt = v_3132
    end })
    v_3130:AddToggle({ Title = "ขุดเหล็กอัตโนมัติ", Default = true, Flag = "autoMine", Callback = function(v_3133)
        v_96.autoMine = v_3133
        if ((v_84.loadingConfig or v_3118) or v_84.stoppingAll) then
            return
        end
        if v_3133 then
            if ((not v_88.hasPickaxe) or (not v_88.hasPickaxe())) then
                v_3054("ต้องมี Pickaxe ในกระเป๋าถึงจะขุดแร่ได้!", "Warning")
            end
            if (not v_96.autoLoop) then
                pcall(function()
                    v_2944:SetFlag("digOn", true)
                end)
            end
        elseif ((not v_96.autoLoop) and v_96.digOn) then
            pcall(function()
                v_2944:SetFlag("digOn", false)
            end)
        end
    end })
    v_3130:AddToggle({ Title = "ตัดไม้อัตโนมัติ", Default = true, Flag = "autoChop", Callback = function(v_3134)
        v_96.autoChop = v_3134
    end })
    v_3130:AddSlider({ Title = "ตัดไม้เมื่อไม้ต่ำกว่า (เพื่อจุดไฟ/คราฟต์)", Min = 1, Max = 40, Step = 1, Suffix = " ไม้", Default = 8, Flag = "woodLow", Callback = function(v_3135)
        v_96.woodLow = v_3135
    end })
    v_3130:AddSlider({ Title = "กลางวัน (06:00-17:59) · ลำดับล่าสัตว์", Min = 1, Max = 3, Step = 1, Default = 2, Flag = "dayHunt", Callback = function(v_3136)
        v_96.dayHunt = v_3136
    end })
    v_3130:AddSlider({ Title = "กลางวัน (06:00-17:59) · ลำดับขุดเหล็ก", Min = 1, Max = 3, Step = 1, Default = 3, Flag = "dayIron", Callback = function(v_3137)
        v_96.dayIron = v_3137
    end })
    v_3130:AddSlider({ Title = "กลางวัน (06:00-17:59) · ลำดับตัดไม้", Min = 1, Max = 3, Step = 1, Default = 1, Flag = "dayWood", Callback = function(v_3138)
        v_96.dayWood = v_3138
    end })
    v_3130:AddSlider({ Title = "กลางคืน (18:00-05:59) · ลำดับล่าสัตว์", Min = 1, Max = 3, Step = 1, Default = 3, Flag = "nightHunt", Callback = function(v_3139)
        v_96.nightHunt = v_3139
    end })
    v_3130:AddSlider({ Title = "กลางคืน (18:00-05:59) · ลำดับขุดเหล็ก", Min = 1, Max = 3, Step = 1, Default = 1, Flag = "nightIron", Callback = function(v_3140)
        v_96.nightIron = v_3140
    end })
    v_3130:AddSlider({ Title = "กลางคืน (18:00-05:59) · ลำดับตัดไม้", Min = 1, Max = 3, Step = 1, Default = 2, Flag = "nightWood", Callback = function(v_3141)
        v_96.nightWood = v_3141
    end })
    v_3130:AddToggle({ Title = "คราฟต์อัตโนมัติ", Default = false, Flag = "autoCraft", Callback = function(v_3142)
        v_96.autoCraft = v_3142
    end })
    v_3130:AddDropdown({ Title = "สูตรที่คราฟต์", Options = { "RoastStand", "Firewood", "TreeWallRepair", "TreeDoor", "GroundFire", "TreeWall", "Compass", "GuardHammer" }, Default = "Firewood", Flag = "craftItem", Callback = function(v_3143)
        v_96.craftItem = v_3143
    end })
    v_3130:AddSlider({ Title = "จำนวนที่เก็บไว้ (คราฟต์)", Min = 1, Max = 10, Step = 1, Default = 1, Flag = "craftKeep", Callback = function(v_3144)
        v_96.craftKeep = v_3144
    end })
    v_3130:AddButton({ Title = "คราฟต์สูตรที่เลือกตอนนี้", ButtonText = "คราฟต์", Icon = "hammer", Callback = function()
        if v_88.craftTask() then
            v_3054("คราฟต์สำเร็จ", "Success")
        else
            v_3054("คราฟต์ไม่สำเร็จ", "Warning")
        end
    end })
    local v_3145 = v_3057:AddSection({ Title = "ออโต้มินิเกม & ช่วยเล่น", Icon = "flame", Color = "Amber" })
    v_3145:AddToggle({ Title = "ก่อกองไฟอัตโนมัติ", Default = false, Flag = "autoCampfire", Callback = function(v_3146)
        v_96.autoCampfire = v_3146
    end })
    v_3145:AddSlider({ Title = "เติมฟืนเมื่อเชื้อเพลิงต่ำกว่า", Min = 0.1, Max = 0.9, Step = 0.05, Default = 0.3, Flag = "fireFuelMin", Callback = function(v_3147)
        v_96.fireFuelMin = v_3147
    end })
    v_3145:AddToggle({ Title = "จุดไฟอัตโนมัติ (มินิเกมไฟ)", Default = false, Flag = "autoSpark", Callback = function(v_3148)
        v_96.autoSpark = v_3148
    end })
    v_3145:AddToggle({ Title = "ย่างเนื้ออัตโนมัติ", Default = false, Flag = "autoGrill", Callback = function(v_3149)
        v_96.autoGrill = v_3149
    end })
    v_3145:AddToggle({ Title = "กินอาหารอัตโนมัติ", Default = false, Flag = "autoEat", Callback = function(v_3150)
        v_96.autoEat = v_3150
    end })
    v_3145:AddSlider({ Title = "กินเมื่อความหิวต่ำกว่า", Min = 10, Max = 80, Step = 5, Suffix = "%", Default = 40, Flag = "eatAt", Callback = function(v_3151)
        v_96.eatAt = v_3151
    end })
    v_3145:AddToggle({ Title = "วาร์ปขุด & เปิดหีบสมบัติอัตโนมัติ (ทั้งแมป)", Default = false, Flag = "autoChest", Callback = function(v_3152)
        v_96.autoChest = v_3152
        if (v_3152 and (not v_84.digScanning)) then
            task.spawn(v_84.scanDigSites)
        elseif (not v_3152) then
            v_84.digScanning = false
        end
    end })
    v_3145:AddToggle({ Title = "เปิดกล่องของขวัญอัตโนมัติ (GiftBox)", Default = false, Flag = "autoGiftBox", Callback = function(v_3153)
        v_96.autoGiftBox = v_3153
    end })
    v_3145:AddToggle({ Title = "ดูแลสัตว์เลี้ยง Cub อัตโนมัติ (เรียก/ป้อน/ลูบ)", Default = false, Flag = "autoCub", Callback = function(v_3154)
        v_96.autoCub = v_3154
    end })
    v_3145:AddSlider({ Title = "ป้อนอาหาร Cub เมื่ออิ่มต่ำกว่า", Min = 10, Max = 95, Step = 5, Suffix = "%", Default = 60, Flag = "cubFeedAt", Callback = function(v_3155)
        v_96.cubFeedAt = v_3155
    end })
    v_3145:AddToggle({ Title = "ลูบ/จับลูกสัตว์ป่าอัตโนมัติ (Wild Cub)", Default = false, Flag = "autoWildCub", Callback = function(v_3156)
        v_96.autoWildCub = v_3156
    end })
    v_3145:AddToggle({ Title = "ทำมินิเกมเข้าทรงผีอัตโนมัติ", Default = true, Flag = "autoPossess", Callback = function(v_3157)
        v_96.autoPossess = v_3157
    end })
    local v_3158 = v_3057:AddSection({ Title = "Event พิเศษ & เควสต์อาวุธ", Icon = "sparkles", Color = "Rose" })
    v_3158:AddToggle({ Title = "Bypass มินิเกมเข้าทรงผี (ชนะทันที + ซ่อนจอดำ)", Default = true, Flag = "bypassPossess", Callback = function(v_3159)
        v_96.bypassPossess = v_3159
    end })
    v_3158:AddToggle({ Title = "ออโต้ Event พิเศษ (Blood Moon / Closed Night)", Default = false, Flag = "autoEvent", Callback = function(v_3160)
        v_96.autoEvent = v_3160
    end })
    v_3158:AddToggle({ Title = "ออโต้ทำเควสต์อาวุธ (Auto Quest)", Default = false, Flag = "autoQuest", Callback = function(v_3161)
        v_96.autoQuest = v_3161
        if ((not v_84.loadingConfig) and v_88.applyQuestConfig) then
            pcall(v_88.applyQuestConfig, v_3161)
        end
    end })
    v_3158:AddDropdown({ Title = "เลือกเควสต์อาวุธ", Options = { "Khmer (KhmerDagger)", "Yantra (YantraAxe)", "SoulSky (DaggerAxe)", "Muay (MuayFists)", "Kot (Gun)" }, Default = "Khmer (KhmerDagger)", Flag = "questType", Callback = function(v_3162)
        v_96.questType = (v_3162 or "Khmer (KhmerDagger)")
        if (((not v_84.loadingConfig) and v_96.autoQuest) and v_88.applyQuestConfig) then
            pcall(v_88.applyQuestConfig, true)
        end
    end })
    local v_3163 = v_3057:AddSection({ Title = "เส้นทางอัตโนมัติ & ล็อบบี้", Icon = "shoppingCart", Color = "Purple" })
    v_3163:AddToggle({ Title = "วนอัตโนมัติ ป่า ↔ ล็อบบี้", Default = false, Flag = "routeLoop", Callback = function(v_3164)
        v_96.routeLoop = v_3164
        if v_84.loadingConfig then
            return
        end
        if v_3164 then
            v_84.routePending = false
            if (v_1987.inForest and v_1987.inForest()) then
                v_84.routeStartedAt = os.clock()
                v_84.routePhase = "forest"
            end
        end
    end })
    v_3163:AddSlider({ Title = "อยู่ฟาร์มต่อรอบ", Min = 5, Max = 180, Step = 5, Suffix = " นาที", Default = 25, Flag = "routeSessionMin", Callback = function(v_3165)
        v_96.routeSessionMin = v_3165
    end })
    v_3163:AddToggle({ Title = "ออกอัตโนมัติเมื่อถึงวันเป้าหมาย", Default = true, Flag = "routeAutoExit", Callback = function(v_3166)
        v_96.routeAutoExit = v_3166
    end })
    v_3163:AddToggle({ Title = "ขายเนื้อ (ล็อบบี้)", Default = true, Flag = "sellMeat", Callback = function(v_3167)
        v_96.sellMeat = v_3167
    end })
    v_3163:AddToggle({ Title = "ขายไม้ / เหล็ก (ล็อบบี้)", Default = false, Flag = "sellWood", Callback = function(v_3168)
        v_96.sellWood = v_3168
        v_96.sellIron = v_3168
    end })
    v_3163:AddToggle({ Title = "ซื้อกระสุนอัตโนมัติ", Default = true, Flag = "buyAmmo", Callback = function(v_3169)
        v_96.buyAmmo = v_3169
    end })
    v_3163:AddToggle({ Title = "สุ่มพรกับหมอผี", Default = false, Flag = "rollPerk", Callback = function(v_3170)
        v_96.rollPerk = v_3170
    end })
    v_3163:AddToggle({ Title = "อัปเกรดอาวุธกับช่าง", Default = false, Flag = "upgradeWeapon", Callback = function(v_3171)
        v_96.upgradeWeapon = v_3171
    end })
    v_3163:AddInput({ Title = "ชื่ออาวุธที่จะอัปเกรด", Placeholder = "Machete", Default = "Machete", Flag = "upgradeItem", Callback = function(v_3172)
        v_96.upgradeItem = tostring((v_3172 or "Machete"))
    end })
    v_3163:AddButton({ Title = "ทำรายการล็อบบี้ทันที", ButtonText = "ทำเลย", Icon = "shoppingCart", Variant = "Outline", Callback = function()
        if v_1987.lobbyCycle then
            task.spawn(function()
                v_1987.lobbyCycle()
            end)
            v_3054("เริ่มทำรายการล็อบบี้", "Info")
        end
    end })
    v_3163:AddButton({ Title = "ไปล็อบบี้ / เข้าป่า", ButtonText = "สลับ", Icon = "logOut", Variant = "Outline", Callback = function()
        if (v_1987.inForest and v_1987.inForest()) then
            if v_1987.requestLobby then
                v_1987.requestLobby("manual")
            end
            v_3054("กำลังไปล็อบบี้", "Info")
        else
            if v_1987.lobbyEnterForest then
                v_1987.lobbyEnterForest()
            end
            v_3054("กำลังเข้าป่า", "Info")
        end
    end })
    task.spawn(function()
        local v_3173
        v_3173 = function(v_3174)
            local v_3175 = tostring(math.floor(math.abs((tonumber(v_3174) or 0))))
            local v_3176
            repeat
                v_3175, v_3176 = v_3175:gsub("^(%d+)(%d%d%d)", "%1,%2")
            until (v_3176 == 0)
            return (((((((tonumber(v_3174) or 0)) < 0) and "-") or "")) .. v_3175)
        end
        local v_3177 = os.clock()
        while v_84.running do
            task.wait(((v_96.lowLagMode and 1.2) or 0.7))
            local v_3178 = os.clock()
            local v_3179 = (v_3178 - v_3177)
            v_3177 = v_3178
            pcall(function()
                if (not v_3061) then
                    return
                end
                local v_3180 = (((((((((v_96.autoMaster or v_96.autoLoop) or v_96.farmAnimals) or v_96.farmGhosts) or v_96.farmBoss) or v_96.farmPop) or v_96.farmPreta) or v_96.farmSaming) or v_96.farmBandits) or v_96.digOn)
                if ((v_3180 and (not v_84.safeBlocked)) and (not v_84.adminFlag)) then
                    v_3061.seconds = (v_3061.seconds + v_3179)
                end
                local v_3181 = v_88.worldHour()
                local v_3182 = v_88.isDaytime(v_3181)
                local v_3183 = (v_70 and v_70:FindFirstChild("World"))
                local v_3184 = ""
                if v_3183 then
                    if (v_3183:GetAttribute("BloodMoon") == true) then
                        v_3184 = " [Blood Moon]"
                    elseif (v_3183:GetAttribute("ClosedNight") == true) then
                        v_3184 = " [Closed Night]"
                    elseif ((type(v_3183:GetAttribute("NightVariant")) == "string") and (v_3183:GetAttribute("NightVariant") ~= "")) then
                        v_3184 = (" [" .. (tostring(v_3183:GetAttribute("NightVariant")) .. "]"))
                    end
                end
                local v_3185 = (v_1987.inForest and v_1987.inForest())
                if v_3062 then
                    v_3062.Text = string.format("ภาพรวมการล่า • The Pran (%s) • วันที่ %s (%s %02d:%02d)%s", ((v_3185 and "ป่า") or "Lobby"), tostring(v_88.worldDay()), ((v_3182 and "กลางวัน") or "กลางคืน"), (math.floor(v_3181) % 24), math.floor((((v_3181 % 1)) * 60)), v_3184)
                end
                local v_3186 = (tonumber((v_15:GetAttribute("GhoulCoins") or v_15:GetAttribute("Coins"))) or 0)
                v_3061.money.Text = v_3173(v_3186)
                v_3061.rate.Text = string.format("+%s ระหว่างเปิดสคริป • Lv.%s • รอด %s วัน", v_3173((v_3186 - v_3061.coins0)), tostring((v_15:GetAttribute("Level") or 1)), tostring((v_15:GetAttribute("SurvivedDays") or "?")))
                local v_3187 = v_3061.C
                if v_84.adminFlag then
                    v_3061.status.Text = ("⛔ พบแอดมิน (" .. (tostring(v_84.adminFlag) .. ")"))
                    v_3061.status.TextColor3 = v_3187.coral
                elseif v_84.safeBlocked then
                    v_3061.status.Text = "⛔ หยุดชั่วคราว (ผู้เล่นใกล้)"
                    v_3061.status.TextColor3 = v_3187.coral
                elseif v_3180 then
                    v_3061.status.Text = ("● " .. v_3059(v_84.autoTask))
                    v_3061.status.TextColor3 = v_3187.green
                elseif v_96.godMode then
                    v_3061.status.Text = "● Godmode กันผีเปิดอยู่"
                    v_3061.status.TextColor3 = v_3187.sea
                else
                    v_3061.status.Text = "— ไม่ได้ใช้งาน"
                    v_3061.status.TextColor3 = v_3187.mute
                end
                local v_3188 = ((v_1987.status and v_1987.status()) or tostring((v_84.routePhase or "idle")))
                v_3061.sub.Text = string.format("เส้นทาง: %s (รอบ %d) • ผ้าพันแผล %d • กุญแจ %d", tostring(v_3188), (tonumber(v_84.routeCycles) or 0), math.floor(v_88.attrNum("Bandage_Count")), math.floor(v_88.attrNum("TreasureKeys")))
                v_3061.farms.Text = string.format("%s / %s", v_3173(v_291.farms), v_3173(v_291.swings))
                v_3061.digs.Text = v_3173(v_291.digs)
                v_3061.dodges.Text = string.format("%s / %s", v_3173(v_291.shots), v_3173((((v_84.dodges or 0)) + ((v_291.wards or 0)))))
                local v_3189 = math.floor((v_3061.seconds / 60))
                v_3061.time.Text = (((v_3189 >= 60) and string.format("%d ชม. %d นาที", math.floor((v_3189 / 60)), (v_3189 % 60))) or ((v_3189 .. " นาที")))
                local v_3190 = math.floor((((v_88.attrNum("RawMeat") + v_88.attrNum("CookedMeat")) + v_88.attrNum("Meat")) + v_88.attrNum("Meat_Count")))
                v_3061.meat.Text = (v_3173(v_3190) .. " ชิ้น")
                v_3061.inv.Text = string.format("%d / %d / %d", math.floor(v_88.attrNum("Wood")), math.floor(v_88.attrNum("Iron")), math.floor(v_88.attrNum("SoulOrbs")))
                local v_3191 = (((v_15.Character and v_15.Character:FindFirstChildOfClass("Tool"))) or (((v_457 and v_457.pick) and v_457.pick())))
                local v_3192 = ((v_3191 and tonumber(v_3191:GetAttribute("EnhanceLevel"))) or 0)
                local v_3193 = ((v_3191 and v_3191.Name) or ((v_96.weaponBoss or "-")))
                v_3061.weapon.Text = (tostring(v_3193) .. ((((v_3192 > 0) and ((" +" .. v_3192))) or "")))
                local v_3194 = (v_84.hum or ((v_15.Character and v_15.Character:FindFirstChildOfClass("Humanoid"))))
                if v_3194 then
                    v_3061.hp(v_3194.Health, v_3194.MaxHealth, string.format("%d/%d", math.floor(v_3194.Health), math.floor(v_3194.MaxHealth)))
                else
                    v_3061.hp(0, 1, "-")
                end
                local v_3195 = v_88.attrNum("Sanity")
                local v_3196 = (tonumber(v_15:GetAttribute("MaxSanity")) or 100)
                v_3061.sanity(v_3195, v_3196, string.format("%d/%d", math.floor(v_3195), math.floor(v_3196)))
                local v_3197 = v_88.attrNum("XP")
                local v_3198 = (tonumber(v_15:GetAttribute("XPToNext")) or 100)
                v_3061.xp(v_3197, v_3198, string.format("%d/%d", math.floor(v_3197), math.floor(v_3198)))
            end)
        end
    end)
    pcall(function()
        v_3057:Select()
    end)
end)()
;(function()
    local v_3199 = v_2944:AddTab({ Title = "ต่อสู้ & กันผี", Icon = "swords" })
    local v_3200 = v_3199:AddSection({ Title = "ป้องกัน & Fall Bypass", Icon = "shield", Color = "Cyan" })
    v_3200:AddToggle({ Title = "Bypass Fall Damage (กันดาเมจตกจากที่สูง)", Default = true, Flag = "bypassFall", Callback = function(v_3201)
        v_96.bypassFall = v_3201
        pcall(function()
            v_15:SetAttribute("NoShake", (v_96.noCamShake or v_3201))
        end)
    end })
    v_3200:AddToggle({ Title = "กันผี + ออโต้พันแผล + กันล้ม (ไม่บัคเลือด)", Default = false, Flag = "godMode", Callback = function(v_3202)
        v_96.godMode = v_3202
    end })
    v_3200:AddToggle({ Title = "กันผีเข้าใกล้ (วาร์ปหนีอัตโนมัติ)", Default = false, Flag = "ghostWard", Callback = function(v_3203)
        v_96.ghostWard = v_3203
    end })
    v_3200:AddSlider({ Title = "รัศมีกันผี", Min = 20, Max = 200, Step = 10, Suffix = " studs", Default = 60, Flag = "wardRadius", Callback = function(v_3204)
        v_96.wardRadius = v_3204
    end })
    v_3200:AddToggle({ Title = "บล็อกอัตโนมัติ (F) เมื่อผีฟัน", Default = true, Flag = "ghostBlock", Callback = function(v_3205)
        v_96.ghostBlock = v_3205
    end })
    v_3200:AddToggle({ Title = "แดชหลบ (Q) เมื่อผีชาร์จ/ระเบิด", Default = true, Flag = "dashOnCharge", Callback = function(v_3206)
        v_96.dashOnCharge = v_3206
    end })
    v_3200:AddToggle({ Title = "ใช้ผ้าพันแผลอัตโนมัติ (Bandage)", Default = false, Flag = "autoBandage", Callback = function(v_3207)
        v_96.autoBandage = v_3207
    end })
    v_3200:AddToggle({ Title = "ลดคูลดาวน์ทั้งหมด (No Cooldown)", Default = false, Flag = "noCooldown", Callback = function(v_3208)
        v_96.noCooldown = v_3208
        if v_88.setNoCooldown then
            pcall(v_88.setNoCooldown, v_3208)
        end
    end })
    v_3200:AddToggle({ Title = "ปิดหน้าจอสั่น (No Camera Shake)", Default = false, Flag = "noCamShake", Callback = function(v_3209)
        v_96.noCamShake = v_3209
        if v_88.setNoCamShake then
            pcall(v_88.setNoCamShake, v_3209)
        end
    end })
    v_3200:AddToggle({ Title = "หลบบอสอัตโนมัติ (ถอยเมื่อบอสใกล้)", Default = false, Flag = "bossEvade", Callback = function(v_3210)
        v_96.bossEvade = v_3210
    end })
    v_3200:AddSlider({ Title = "ระยะตรวจจับบอส (studs)", Min = 10, Max = 300, Step = 5, Suffix = " studs", Default = 60, Flag = "evadeRange", Callback = function(v_3211)
        v_96.evadeRange = v_3211
    end })
    v_3200:AddSlider({ Title = "ระยะถอยห่างบอส (studs)", Min = 10, Max = 120, Step = 5, Suffix = " studs", Default = 30, Flag = "evadeStep", Callback = function(v_3212)
        v_96.evadeStep = v_3212
    end })
    local v_3213 = v_3199:AddSection({ Title = "วงฟันอัตโนมัติ (Kill Aura)", Icon = "target", Color = "Rose" })
    v_3213:AddToggle({ Title = "เปิดวงฟันอัตโนมัติ", Default = false, Flag = "auraOn", Callback = function(v_3214)
        v_96.auraOn = v_3214
    end })
    v_3213:AddSlider({ Title = "ระยะโจมตี", Min = 4, Max = 9, Step = 1, Suffix = " studs", Default = 9, Flag = "auraRange", Callback = function(v_3215)
        v_96.auraRange = v_3215
    end })
    v_3213:AddSlider({ Title = "ช่วงห่างการฟัน", Min = 0.08, Max = 0.6, Step = 0.02, Suffix = "s", Default = 0.16, Flag = "auraInterval", Callback = function(v_3216)
        v_96.auraInterval = v_3216
    end })
    v_3213:AddSlider({ Title = "เป้าหมายสูงสุด", Min = 1, Max = 4, Step = 1, Default = 4, Flag = "auraMax", Callback = function(v_3217)
        v_96.auraMax = v_3217
    end })
    v_3213:AddToggle({ Title = "โจมตีเร็ว", Default = true, Flag = "auraFast", Callback = function(v_3218)
        v_96.auraFast = v_3218
    end })
    local v_3219 = v_3199:AddSection({ Title = "ปืน & Silent Aim", Icon = "crosshair", Color = "Blue" })
    v_3219:AddToggle({ Title = "ฟาร์มด้วยปืนอัตโนมัติ", Default = false, Flag = "gunFarm", Callback = function(v_3220)
        v_96.gunFarm = v_3220
    end })
    v_3219:AddToggle({ Title = "โหมดปืน (ปิด = ใช้มีดฟัน)", Default = true, Flag = "gunModeGun", Callback = function(v_3221)
        v_96.gunMode = ((v_3221 and "gun") or "melee")
    end })
    v_3219:AddToggle({ Title = "Silent Aim (ล็อกเป้า)", Default = false, Flag = "silentAim", Callback = function(v_3222)
        v_96.silentAim = v_3222
        v_96.silentOn = v_3222
        if v_88.syncNamecallHook then
            pcall(v_88.syncNamecallHook)
        end
    end })
    v_3219:AddToggle({ Title = "ยิงอัตโนมัติ", Default = false, Flag = "autoShoot", Callback = function(v_3223)
        v_96.autoShoot = v_3223
    end })
    v_3219:AddSlider({ Title = "ขอบเขตการเล็ง (FOV)", Min = 10, Max = 360, Step = 10, Suffix = "°", Default = 180, Flag = "silentFov", Callback = function(v_3224)
        v_96.silentFov = v_3224
    end })
    v_3219:AddSlider({ Title = "ระยะการเล็งปืน", Min = 30, Max = 800, Step = 20, Suffix = " studs", Default = 400, Flag = "gunRange", Callback = function(v_3225)
        v_96.gunRange = v_3225
    end })
    v_3219:AddToggle({ Title = "ถืออาวุธอัตโนมัติ (ปิด = ถืออาวุธเอง)", Default = false, Flag = "autoEquipWeapon", Callback = function(v_3226)
        v_96.autoEquipWeapon = v_3226
    end })
    v_3219:AddInput({ Title = "อาวุธล่าสัตว์", Placeholder = "Machete / Double Barrel", Default = "Machete", Flag = "weaponAnimal", Callback = function(v_3227)
        v_96.weaponAnimal = (((((type(v_3227) == "string") and (v_3227 ~= ""))) and v_3227) or "Machete")
    end })
    v_3219:AddInput({ Title = "อาวุธบอส / ผี", Placeholder = "Machete / Shotgun", Default = "Machete", Flag = "weaponBoss", Callback = function(v_3228)
        v_96.weaponBoss = (((((type(v_3228) == "string") and (v_3228 ~= ""))) and v_3228) or "Machete")
    end })
end)()
;(function()
    local v_3229 = v_2944:AddTab({ Title = "ฟาร์ม & ขุด", Icon = "wheat" })
    local v_3230 = v_3229:AddSection({ Title = "ฟาร์มอัตโนมัติ", Icon = "route", Color = "Green" })
    v_3230:AddToggle({ Title = "ฟาร์มสัตว์อัตโนมัติ", Default = false, Flag = "farmAnimals", Callback = function(v_3231)
        v_96.farmAnimals = v_3231
        v_731()
    end })
    v_3230:AddToggle({ Title = "ฟาร์มผีอัตโนมัติ", Default = false, Flag = "farmGhosts", Callback = function(v_3232)
        v_96.farmGhosts = v_3232
        if v_3232 then
            v_84.ghostManualOff = false
        else
            v_84.ghostManualOff = true
            v_84.ghostFirstActive = false
            if v_96.nightGhostFirst then
                v_96.nightGhostFirst = false
                pcall(function()
                    v_2944:SetFlag("nightGhostFirst", false)
                end)
            end
        end
        v_513()
        v_731()
    end })
    v_3230:AddToggle({ Title = "ฟาร์มบอสอัตโนมัติ (ทั้งหมด)", Default = false, Flag = "farmBoss", Callback = function(v_3233)
        v_96.farmBoss = v_3233
        v_513()
        v_731()
    end })
    v_3230:AddToggle({ Title = "ฟาร์มบอสปอบ (Pop)", Default = false, Flag = "farmPop", Callback = function(v_3234)
        v_96.farmPop = v_3234
        v_513()
        v_731()
    end })
    v_3230:AddToggle({ Title = "ฟาร์มบอสเปรต (Preta)", Default = false, Flag = "farmPreta", Callback = function(v_3235)
        v_96.farmPreta = v_3235
        v_513()
        v_731()
    end })
    v_3230:AddToggle({ Title = "ฟาร์ม Suea Saming อัตโนมัติ", Default = false, Flag = "farmSaming", Callback = function(v_3236)
        v_96.farmSaming = v_3236
        v_731()
    end })
    v_3230:AddToggle({ Title = "ฟาร์มนายขนมต้ม (Kong) อัตโนมัติ", Default = false, Flag = "farmKong", Callback = function(v_3237)
        v_96.farmKong = v_3237
        v_513()
        v_731()
    end })
    v_3230:AddToggle({ Title = "ฟาร์มบอสกล่องของขวัญ (Gift Boss) อัตโนมัติ", Default = false, Flag = "farmGiftBoss", Callback = function(v_3238)
        v_96.farmGiftBoss = v_3238
        v_513()
        v_731()
    end })
    v_3230:AddToggle({ Title = "ฟาร์มโจร / พระ (Bandits) อัตโนมัติ", Default = false, Flag = "farmBandits", Callback = function(v_3239)
        v_96.farmBandits = v_3239
        v_513()
        v_731()
    end })
    v_3230:AddToggle({ Title = "กลางคืนฆ่าผีก่อนทำงานอื่น", Default = false, Flag = "nightGhostFirst", Callback = function(v_3240)
        v_96.nightGhostFirst = v_3240
        if v_3240 then
            v_84.ghostManualOff = false
        else
            v_84.ghostFirstActive = false
            if v_96.farmGhosts then
                v_96.farmGhosts = false
                pcall(function()
                    v_2944:SetFlag("farmGhosts", false)
                end)
                v_731()
            end
        end
    end })
    v_3230:AddToggle({ Title = "ฟาร์มเร็วพิเศษ (Fast Farm)", Default = true, Flag = "farmFast", Callback = function(v_3241)
        v_96.farmFast = v_3241
    end })
    v_3230:AddToggle({ Title = "ฟาร์มใต้พื้น (ตีขึ้น)", Default = true, Flag = "farmUnder", Callback = function(v_3242)
        v_96.farmUnder = v_3242
    end })
    v_3230:AddSlider({ Title = "ความลึกใต้พื้น (กันผีตี)", Min = 4, Max = 12, Step = 0.5, Suffix = " studs", Default = 8, Flag = "farmDepth", Callback = function(v_3243)
        v_96.farmDepth = v_3243
    end })
    v_3230:AddToggle({ Title = "กันดาเมจระหว่างฟาร์ม (กันชน + กันล้ม + พันแผลอัตโนมัติ)", Default = true, Flag = "farmGod", Callback = function(v_3244)
        v_96.farmGod = v_3244
    end })
    v_3230:AddToggle({ Title = "หลบทักษะบอส", Default = true, Flag = "bossDodge", Callback = function(v_3245)
        v_96.bossDodge = v_3245
    end })
    v_3230:AddSlider({ Title = "รัศมีค้นหาฟาร์ม", Min = 20, Max = 3500, Step = 50, Suffix = " studs", Default = 1500, Flag = "farmRange", Callback = function(v_3246)
        v_96.farmRange = v_3246
    end })
    v_3230:AddSlider({ Title = "ระยะยืนฟาร์ม", Min = 4, Max = 9, Step = 0.2, Suffix = " studs", Default = 8, Flag = "farmStandoff", Callback = function(v_3247)
        v_96.farmStandoff = v_3247
    end })
    local v_3248 = v_3229:AddSection({ Title = "ขุดแร่ & ออกเกม", Icon = "pickaxe", Color = "Amber" })
    v_3248:AddToggle({ Title = "ออโต้ฟาร์มแร่ (ขุดหินหาเหล็กอัตโนมัติ)", Default = false, Flag = "digOn", Callback = function(v_3249)
        v_96.digOn = v_3249
        if v_84.loadingConfig then
            return
        end
        if ((v_3249 and v_88.hasPickaxe) and (not v_88.hasPickaxe())) then
            v_3054("ต้องมี Pickaxe ในกระเป๋าถึงจะขุดแร่ได้!", "Warning")
        end
        if v_3249 then
            v_850()
        else
            v_846()
        end
    end })
    v_3248:AddToggle({ Title = "ป้องกันตัวจากผีขณะขุด (ตีผีใกล้)", Default = true, Flag = "ghostDefend", Callback = function(v_3250)
        v_96.ghostDefend = v_3250
    end })
    v_3248:AddSlider({ Title = "ระยะตีผีขณะขุด (studs)", Min = 5, Max = 100, Step = 5, Suffix = " studs", Default = 40, Flag = "ghostDefendRange", Callback = function(v_3251)
        v_96.ghostDefendRange = v_3251
    end })
    v_3248:AddSlider({ Title = "ระยะการขุด", Min = 20, Max = 900, Step = 20, Suffix = " studs", Default = 300, Flag = "digRange", Callback = function(v_3252)
        v_96.digRange = v_3252
    end })
    v_3248:AddToggle({ Title = "โหวตออกเมื่อถึงวันเป้าหมาย", Default = false, Flag = "exitOn", Callback = function(v_3253)
        v_96.exitOn = v_3253
        if (not v_3253) then
            v_84.exitVoted = false
        end
    end })
    v_3248:AddSlider({ Title = "ออกเมื่อถึงวันโลกที่", Min = 1, Max = 60, Step = 1, Default = 5, Flag = "exitDay", Callback = function(v_3254)
        v_96.exitDay = v_3254
    end })
    local v_3255 = v_3229:AddSection({ Title = "ศาลตะเคียน (อัญเชิญบอส)", Icon = "skull", Color = "Purple" })
    v_3255:AddDropdown({ Title = "เลือกบอสที่จะอัญเชิญ", Options = { "Pop", "Kahuk", "krasue", "Preta", "Suea Saming" }, Default = "Pop", Flag = "shrineBoss", Callback = function(v_3256)
        v_96.shrineBoss = (v_3256 or "Pop")
    end })
    v_3255:AddButton({ Title = "อัญเชิญบอสที่ศาล", ButtonText = "อัญเชิญ", Icon = "skull", Callback = function()
        if v_88.summonShrineBoss then
            task.spawn(function()
                local v_3257, v_3258 = v_88.summonShrineBoss((v_96.shrineBoss or "Pop"))
                v_3054(((v_3257 and (("อัญเชิญ " .. (tostring(v_3258) .. " ที่ศาลแล้ว")))) or (("อัญเชิญไม่สำเร็จ: " .. tostring(v_3258)))), ((v_3257 and "Success") or "Warning"))
            end)
        end
    end })
    v_3255:AddToggle({ Title = "ออโต้อัญเชิญบอสศาลตะเคียน", Default = false, Flag = "autoShrine", Callback = function(v_3259)
        v_96.autoShrine = v_3259
    end })
    local v_3260 = v_3248:AddLabel({ Title = "สถิติ: ฟัน 0 · ฟาร์ม 0 · ขุด 0 · หลบผี 0" })
    task.spawn(function()
        while v_84.running do
            task.wait(1)
            pcall(function()
                v_3260:SetText(string.format("สถิติ: ฟัน %d · ฟาร์ม %d · ขุด %d · ยิง %d · หลบผี %d", v_291.swings, v_291.farms, v_291.digs, v_291.shots, (((v_84.dodges or 0)) + ((v_291.wards or 0)))))
            end)
        end
    end)
end)()
;(function()
    local v_3261 = v_2944:AddTab({ Title = "ผู้เล่น & วาร์ป", Icon = "user" })
    local v_3262 = v_3261:AddSection({ Title = "การเคลื่อนที่ & อยู่รอด", Icon = "heartPulse", Color = "Rose" })
    v_3262:AddToggle({ Title = "วิ่งเร็ว (Speed Boost)", Default = false, Flag = "speedBoost", Callback = function(v_3263)
        v_96.speedBoost = v_3263
        v_96.walkSpeed = ((v_3263 and 36) or 16)
        local v_3264 = (v_84.hum or ((v_15.Character and v_15.Character:FindFirstChildOfClass("Humanoid"))))
        if (v_3264 and v_3264.Parent) then
            v_3264.WalkSpeed = ((v_3263 and 36) or 16)
        end
    end })
    v_3262:AddSlider({ Title = "พลังกระโดด", Min = 50, Max = 300, Step = 5, Default = 50, Flag = "jumpPower", Callback = function(v_3265)
        v_96.jumpPower = v_3265
    end })
    v_3262:AddToggle({ Title = "กระโดดไม่จำกัด", Default = false, Flag = "infJump", Callback = function(v_3266)
        v_96.infJump = v_3266
    end })
    v_3262:AddToggle({ Title = "แดชไม่มีคูลดาวน์ (Q / มือถือ)", Default = false, Flag = "dashNoCooldown", Callback = function(v_3267)
        v_96.dashNoCooldown = v_3267
        if v_88.setDashNoCooldown then
            pcall(v_88.setDashNoCooldown, v_3267)
        end
    end })
    v_3262:AddToggle({ Title = "ทะลุวัตถุ (Noclip)", Default = false, Flag = "noclip", Callback = function(v_3268)
        v_96.noclip = v_3268
    end })
    v_3262:AddToggle({ Title = "พละกำลังไม่จำกัด", Default = false, Flag = "infStamina", Callback = function(v_3269)
        v_96.infStamina = v_3269
        if v_3269 then
            v_1336()
            v_15:SetAttribute("PerkStaminaDrainMultiplier", 0)
        else
            v_15:SetAttribute("PerkStaminaDrainMultiplier", 1)
        end
    end })
    v_3262:AddToggle({ Title = "ไม่หิว", Default = false, Flag = "infFood", Callback = function(v_3270)
        v_96.infFood = v_3270
        v_1259(v_3270)
    end })
    v_3262:AddToggle({ Title = "ล็อกค่าสติ", Default = false, Flag = "sanityLock", Callback = function(v_3271)
        v_96.sanityLock = v_3271
        v_1318(v_3271, v_96.sanityValue)
    end })
    v_3262:AddSlider({ Title = "ค่าสติ", Min = 0, Max = 100, Step = 5, Default = 100, Flag = "sanityValue", Callback = function(v_3272)
        v_96.sanityValue = v_3272
        if v_96.sanityLock then
            v_1318(true, v_3272)
        end
    end })
    v_3262:AddToggle({ Title = "ถอยเมื่อเลือดน้อย", Default = false, Flag = "lowHpOn", Callback = function(v_3273)
        v_96.lowHpOn = v_3273
    end })
    v_3262:AddSlider({ Title = "ถอยเมื่อเลือดถึง", Min = 5, Max = 90, Step = 5, Suffix = "%", Default = 35, Flag = "lowHpPct", Callback = function(v_3274)
        v_96.lowHpPct = v_3274
    end })
    v_3262:AddToggle({ Title = "อัปสเตตัสอัตโนมัติ (Auto Stat)", Default = false, Flag = "autoStat", Callback = function(v_3275)
        v_96.autoStat = v_3275
    end })
    v_3262:AddDropdown({ Title = "ค่าสเตตัสที่จะอัป", Options = { "MaxHealth", "HealthRegen", "MaxStamina", "StaminaRegen", "MaxSanity", "SanityRegen" }, Default = "MaxHealth", Flag = "autoStatId", Callback = function(v_3276)
        v_96.autoStatId = (v_3276 or "MaxHealth")
    end })
    local v_3277 = v_3261:AddSection({ Title = "วาร์ปด่วน", Icon = "mapPin", Color = "Orange" })
    local v_3278 = nil
    local v_3279
    v_3279 = function(v_3280, v_3281)
        local v_3282 = (v_84.hrp or ((v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))))
        if (not v_3282) then
            v_3054("ไม่มีตัวละคร", "Error")
            return
        end
        v_84.travelNoclip = true
        v_84.tpToken = (((v_84.tpToken or 0)) + 1)
        local v_3283 = v_84.tpToken
        v_312("Sit")
        v_319()
        v_344(v_3282, v_3280, nil, true)
        v_291.travels += 1
        task.delay(0.30, function()
            if (v_84.tpToken ~= v_3283) then
                return
            end
            v_84.travelNoclip = false
            v_318()
            v_314()
        end)
        if v_3281 then
            v_3054(("วาร์ปไป " .. tostring(v_3281)), "Success")
        end
    end
    local v_3284
    v_3284 = function()
        return (v_84.hrp or ((v_15.Character and v_15.Character:FindFirstChild("HumanoidRootPart"))))
    end
    local v_3285
    v_3285 = function(v_3286, v_3287, v_3288)
        local v_3289 = Vector3.new((v_3287.Position.X - v_3286.Position.X), 0, (v_3287.Position.Z - v_3286.Position.Z))
        v_3289 = (if (v_3289.Magnitude < 0.5) then Vector3.new(1, 0, 0) else v_3289.Unit)
        return Vector3.new((v_3286.Position.X + (v_3289.X * v_3288)), (v_3286.Position.Y + 3), (v_3286.Position.Z + (v_3289.Z * v_3288)))
    end
    local v_3290
    v_3290 = function(v_3291)
        for v_3292, v_3293 in ipairs(v_165()) do
            if v_3291[v_3293.kind] then
                return v_3293
            end
        end
        return nil
    end
    local v_3294
    v_3294 = function(v_3295)
        pcall(v_84.scanWorldChests, true)
        pcall(v_84.updateDigMem)
        local v_3296, v_3297
        for v_3298, v_3299 in ipairs(v_84.getDigSites()) do
            if v_84.isChestAvailable(v_3299, true) then
                local v_3300 = (v_3299:FindFirstChild("Ground") or v_112(v_3299))
                if v_3300 then
                    local v_3301 = ((v_3300.Position - v_3295.Position)).Magnitude
                    if ((not v_3297) or (v_3301 < v_3297)) then
                        local v_3302 = v_1058(v_3299)
                        v_3297, v_3296 = v_3301, { pos = v_3300.Position, name = ("หีบสมบัติ" .. (((v_3302 and ((" Lv." .. v_3302))) or ""))) }
                    end
                end
            end
        end
        for v_3303, v_3304 in pairs(v_84.digMem) do
            if (v_3304.pos and (not v_84.isPosOpened(v_3304.pos))) then
                local v_3305 = ((v_3304.pos - v_3295.Position)).Magnitude
                if ((not v_3297) or (v_3305 < v_3297)) then
                    v_3297, v_3296 = v_3305, { pos = v_3304.pos, name = ("หีบสมบัติ" .. (((v_3304.tier and ((" Lv." .. v_3304.tier))) or ""))) }
                end
            end
        end
        for v_3306 in pairs(v_982) do
            if v_84.isChestAvailable(v_3306, true) then
                local v_3307 = v_112(v_3306)
                if v_3307 then
                    local v_3308 = ((v_3307.Position - v_3295.Position)).Magnitude
                    if ((not v_3297) or (v_3308 < v_3297)) then
                        v_3297, v_3296 = v_3308, { pos = v_3307.Position, name = v_3306.Name }
                    end
                end
            end
        end
        local v_3309 = workspace:FindFirstChild("BanditDrops")
        if v_3309 then
            for v_3310, v_3311 in ipairs(v_3309:GetChildren()) do
                local v_3312 = v_112(v_3311)
                if v_3312 then
                    local v_3313 = ((v_3312.Position - v_3295.Position)).Magnitude
                    if ((not v_3297) or (v_3313 < v_3297)) then
                        v_3297, v_3296 = v_3313, { pos = v_3312.Position, name = ("สมบัติ (" .. (v_3311.Name .. ")")) }
                    end
                end
            end
        end
        local v_3314 = v_15:GetAttribute("MapChestPos")
        if ((typeof(v_3314) == "Vector3") and (not v_84.isPosOpened(v_3314))) then
            local v_3315 = ((v_3314 - v_3295.Position)).Magnitude
            if ((not v_3297) or (v_3315 < v_3297)) then
                v_3297, v_3296 = v_3315, { pos = v_3314, name = "สมบัติฝังดิน (Map)" }
            end
        end
        return v_3296
    end
    local v_3316
    v_3316 = function()
        for v_3317, v_3318 in ipairs({ workspace, workspace:FindFirstChild("Map_Forest") }) do
            if v_3318 then
                for v_3319, v_3320 in ipairs(v_3318:GetChildren()) do
                    local v_3321 = string.lower(v_3320.Name)
                    if (string.find(v_3321, "merchant", 1, true) or string.find(v_3320.Name, "พ่อค้า", 1, true)) then
                        local v_3322 = (v_112(v_3320) or v_3320:FindFirstChildWhichIsA("BasePart", true))
                        if v_3322 then
                            return v_3322, v_3320.Name
                        end
                    end
                end
            end
        end
        return nil
    end
    local v_3323
    v_3323 = function(v_3324)
        local v_3325 = workspace:FindFirstChild(v_3324)
        return ((v_3325 and v_112(v_3325)) or nil)
    end
    local v_3326
    v_3326 = function(v_3327, v_3328, v_3329)
        local v_3330 = v_3284()
        if ((not v_3330) or (not v_3327)) then
            v_3054("ไม่พบเป้าหมาย", "Warning")
            return
        end
        v_3279(v_3285(v_3327, v_3330, (v_3329 or 5)), v_3328)
    end
    v_3277:AddButton({ Title = "กองไฟ", ButtonText = "ไป", Icon = "flame", Callback = function()
        v_3326(v_3323("UpTreeFireBox"), "กองไฟ", 5)
    end })
    v_3277:AddButton({ Title = "โต๊ะคราฟต์", ButtonText = "ไป", Icon = "hammer", Callback = function()
        local v_3331 = v_3323("CraftTableAnchor")
        if v_3331 then
            v_3279((v_3331.Position + Vector3.new(0, 3, 4)), "โต๊ะคราฟต์")
        else
            v_3054("ไม่พบโต๊ะคราฟต์", "Warning")
        end
    end })
    v_3277:AddButton({ Title = "พ่อค้า", ButtonText = "ไป", Icon = "store", Callback = function()
        local v_3332 = v_3316()
        if v_3332 then
            v_3326(v_3332, "พ่อค้า", 5)
        else
            v_3054("ไม่พบพ่อค้า", "Warning")
        end
    end })
    v_3277:AddButton({ Title = "พระ (Monk)", ButtonText = "ไป", Icon = "sparkles", Callback = function()
        local v_3333 = v_3284()
        if (not v_3333) then
            v_3054("ไม่มีตัวละคร", "Error")
            return
        end
        local v_3334 = v_84.collectMonks(true)
        local v_3335, v_3336, v_3337
        for v_3338, v_3339 in ipairs(v_3334) do
            local v_3340 = (v_129(v_3339.model, v_3339.part) or v_3339.part.Position)
            if v_3340 then
                local v_3341 = ((v_3340 - v_3333.Position)).Magnitude
                if ((not v_3337) or (v_3341 < v_3337)) then
                    v_3337 = v_3341
                    v_3335 = v_3340
                    v_3336 = ((v_3339.isQuest and "พระ (เรียนอาคม)") or (("พระ (" .. (v_3339.model.Name .. ")"))))
                end
            end
        end
        if (not v_3335) then
            v_3054("ยังไม่พบพระในแผนที่ตอนนี้", "Warning")
            return
        end
        local v_3342 = Vector3.new((v_3333.Position.X - v_3335.X), 0, (v_3333.Position.Z - v_3335.Z))
        v_3342 = (if (v_3342.Magnitude < 0.5) then Vector3.new(1, 0, 0) else v_3342.Unit)
        local v_3343 = Vector3.new((v_3335.X + (v_3342.X * 4.5)), (v_3335.Y + 3), (v_3335.Z + (v_3342.Z * 4.5)))
        local v_3344 = v_84.farmSafeGroundY(v_3343.X, v_3343.Z, (v_3335.Y + 60))
        if v_3344 then
            v_3343 = Vector3.new(v_3343.X, math.max((v_3335.Y + 1.5), (v_3344 + 3)), v_3343.Z)
        end
        v_3279(v_3343, v_3336)
    end })
    v_3277:AddButton({ Title = "ศาลตะเคียน (อัญเชิญบอส)", ButtonText = "ไป", Icon = "skull", Callback = function()
        v_3326(v_3323("TakhianSite"), "ศาลตะเคียน", 7)
    end })
    v_3277:AddButton({ Title = "แคมป์นักล่า", ButtonText = "ไป", Icon = "tent", Callback = function()
        v_3326(v_3323("HunterCamp"), "แคมป์นักล่า", 6)
    end })
    v_3277:AddButton({ Title = "ดาดฟ้าบนต้นไม้", ButtonText = "ไป", Icon = "home", Callback = function()
        local v_3345 = workspace:FindFirstChild("UpTree")
        if v_3345 then
            for v_3346, v_3347 in ipairs(v_3345:GetChildren()) do
                if string.find(v_3347.Name, "TP_Deck", 1, true) then
                    local v_3348, v_3349 = pcall(function()
                        return v_3347:GetPivot()
                    end)
                    if (v_3348 and (v_3349.Position.Magnitude > 0)) then
                        v_3279((v_3349.Position + Vector3.new(0, 6, 0)), "ดาดฟ้าบนต้นไม้")
                        return
                    end
                end
            end
        end
        v_3054("ไม่พบดาดฟ้า", "Warning")
    end })
    v_3277:AddButton({ Title = "ผี / บอสใกล้สุด", ButtonText = "ไป", Icon = "ghost", Callback = function()
        local v_3350 = v_3290({ ghost = true, boss = true, beast = true })
        if (not v_3350) then
            v_3054("ไม่พบผีหรือบอส", "Warning")
            return
        end
        v_3279(((((v_3350.pos or v_129(v_3350.model, v_3350.part)) or v_3350.part.Position)) + Vector3.new(0, v_96.farmHeight, 0)), v_3350.model.Name)
    end })
    v_3277:AddButton({ Title = "สัตว์ใกล้สุด", ButtonText = "ไป", Icon = "pawPrint", Callback = function()
        local v_3351 = v_3290({ animal = true })
        if (not v_3351) then
            v_3054("ไม่พบสัตว์", "Warning")
            return
        end
        v_3279(((((v_3351.pos or v_129(v_3351.model, v_3351.part)) or v_3351.part.Position)) + Vector3.new(0, v_96.farmHeight, 0)), v_3351.model.Name)
    end })
    v_3277:AddButton({ Title = "แร่ / หินใกล้สุด", ButtonText = "ไป", Icon = "pickaxe", Callback = function()
        local v_3352 = v_3284()
        local v_3353 = (v_3352 and v_88.nearestRockAny(v_3352))
        if (v_3353 and v_3353.part) then
            v_3279(v_3285(v_3353.part, v_3352, 5), v_3353.model.Name)
        else
            v_3054("ไม่พบหินหรือแร่", "Warning")
        end
    end })
    v_3277:AddButton({ Title = "วาร์ปไปกล่องที่ยังไม่เปิด (อัตโนมัติ)", ButtonText = "ไป", Icon = "package", Callback = function()
        local v_3354 = v_3284()
        local v_3355 = (v_3354 and v_3294(v_3354))
        if (v_3355 and v_3355.pos) then
            v_3279((v_3355.pos + Vector3.new(0, 3.5, 0)), v_3355.name)
        elseif (not v_84.digScanning) then
            task.spawn(v_84.scanDigSites)
            v_3054("กำลังสแกนหากล่องทั้งแมพ รอ ~3 วิแล้วกดอีกครั้ง", "Info")
        else
            v_3054("กำลังสแกนหากล่องทั้งแมพ กรุณารอสักครู่", "Info")
        end
    end })
    v_3277:AddButton({ Title = "แก้ติดพื้น", ButtonText = "แก้", Icon = "arrowDown", Variant = "Outline", Callback = function()
        local v_3356 = v_3284()
        if (not v_3356) then
            return
        end
        v_84.travelNoclip = false
        local v_3357 = v_328(v_3356.Position)
        if v_3357 then
            v_84.sitWarpOnce(v_3356, (v_3357 + Vector3.new(0, 4, 0)), nil, 0.12)
            v_3054("แก้ติดแล้ว", "Success")
        else
            v_3054("ไม่มีพื้นด้านล่าง", "Warning")
        end
    end })
    v_3277:AddButton({ Title = "บันทึกตำแหน่งปัจจุบัน", ButtonText = "บันทึก", Icon = "bookmark", Callback = function()
        local v_3358 = v_3284()
        if v_3358 then
            v_3278 = v_3358.Position
            v_3054("บันทึกตำแหน่งแล้ว", "Success")
        end
    end })
    v_3277:AddButton({ Title = "กลับไปตำแหน่งที่บันทึก", ButtonText = "ไป", Icon = "undo", Variant = "Outline", Callback = function()
        if v_3278 then
            v_3279(v_3278, "ตำแหน่งที่บันทึก")
        else
            v_3054("ยังไม่มีการบันทึก", "Warning")
        end
    end })
    v_3277:AddInput({ Title = "วาร์ปตามพิกัด", Placeholder = "100, 20, -50", Flag = "tpCoords", Button = { Title = "ไป", Icon = "arrowRight", Callback = function(v_3359)
        local v_3360, v_3361, v_3362 = string.match((v_3359 or ""), "^%s*(-?%d+%.?%d*)%s*,%s*(-?%d+%.?%d*)%s*,%s*(-?%d+%.?%d*)")
        if v_3360 then
            v_3279(Vector3.new(tonumber(v_3360), tonumber(v_3361), tonumber(v_3362)), "พิกัด")
        else
            v_3054("รูปแบบพิกัดผิด", "Error")
        end
    end } })
end)()
;(function()
    local v_3363 = v_2944:AddTab({ Title = "ภาพ & ESP", Icon = "eye" })
    local v_3364 = v_3363:AddSection({ Title = "ESP เป้าหมาย & วัตถุ", Icon = "scanEye", Color = "Purple" })
    local v_3365
    v_3365 = function(v_3366)
        return function(v_3367)
            v_96[v_3366] = v_3367
            if (not v_893()) then
                v_921()
            end
        end
    end
    v_3364:AddToggle({ Title = "เปิดออร่าเรืองแสง (Highlight / Chams)", Default = true, Flag = "espHighlight", Callback = function(v_3368)
        v_96.espHighlight = v_3368
        pcall(v_921, false)
    end })
    v_3364:AddToggle({ Title = "กล่อง ESP (WA Box: Corner / Full / 3D)", Default = true, Flag = "waBoxEsp", Callback = function(v_3369)
        v_96.waBoxEsp = v_3369
        pcall(v_921, false)
    end })
    v_3364:AddDropdown({ Title = "รูปแบบกล่อง (WA Box Style)", Options = { "Corner", "Full", "ThreeD" }, Default = "Corner", Flag = "waBoxStyle", Callback = function(v_3370)
        v_96.waBoxStyle = (v_3370 or "Corner")
        pcall(v_921, false)
    end })
    v_3364:AddToggle({ Title = "หลอดเลือดข้างกล่อง (WA Health Bar)", Default = true, Flag = "waHealthEsp", Callback = function(v_3371)
        v_96.waHealthEsp = v_3371
        pcall(v_921, false)
    end })
    v_3364:AddToggle({ Title = "เส้นโครงกระดูก (WA Skeleton ESP)", Default = false, Flag = "waSkeletonEsp", Callback = function(v_3372)
        v_96.waSkeletonEsp = v_3372
        pcall(v_921, false)
    end })
    v_3364:AddDropdown({ Title = "จุดเริ่มเส้น Tracer", Options = { "Bottom", "Top", "Center", "Mouse" }, Default = "Bottom", Flag = "waTracerOrigin", Callback = function(v_3373)
        v_96.waTracerOrigin = (v_3373 or "Bottom")
    end })
    v_3364:AddToggle({ Title = "สีรุ้ง ESP (WA Rainbow)", Default = false, Flag = "waRainbow", Callback = function(v_3374)
        v_96.waRainbow = v_3374
    end })
    v_3364:AddToggle({ Title = "ป้ายชื่อแบบ Drawing.new (อังกฤษ • ไม่กิน UI)", Default = false, Flag = "drawEsp", Callback = function(v_3375)
        v_96.drawEsp = v_3375
        pcall(v_921, false)
    end })
    v_3364:AddToggle({ Title = "ESP เป้าหมายทั้งหมด (ทุกตัว)", Default = false, Flag = "espOn", Callback = v_3365("espOn") })
    v_3364:AddToggle({ Title = "ซ่อนสัตว์ (เมื่อเปิด ESP ทั้งหมด)", Default = false, Flag = "hideAnimalEsp", Callback = function(v_3376)
        v_96.hideAnimalEsp = v_3376
    end })
    v_3364:AddToggle({ Title = "ESP บอสเท่านั้น (Boss / ปอบ / เปรต / นายขนมต้ม / GiftBoss)", Default = false, Flag = "bossEsp", Callback = v_3365("bossEsp") })
    v_3364:AddToggle({ Title = "ESP ผีปกติเท่านั้น", Default = false, Flag = "ghostEsp", Callback = v_3365("ghostEsp") })
    v_3364:AddToggle({ Title = "ESP เสือสมิง / สัตว์ร้าย (Beast)", Default = false, Flag = "beastEsp", Callback = v_3365("beastEsp") })
    v_3364:AddToggle({ Title = "ESP สัตว์เท่านั้น", Default = false, Flag = "animalEsp", Callback = v_3365("animalEsp") })
    v_3364:AddToggle({ Title = "ESP พระ / โจร (Monk / Bandit)", Default = false, Flag = "monkEsp", Callback = v_3365("monkEsp") })
    v_3364:AddToggle({ Title = "ESP หีบสมบัติ / จุดขุด", Default = false, Flag = "chestEsp", Callback = function(v_3377)
        v_96.chestEsp = v_3377
        if (v_3377 and (not v_84.digScanning)) then
            task.spawn(v_84.scanDigSites)
        elseif (not v_893()) then
            v_921(true)
        end
    end })
    v_3364:AddToggle({ Title = "ESP แร่ / หิน", Default = false, Flag = "oreEsp", Callback = v_3365("oreEsp") })
    v_3364:AddToggle({ Title = "ESP ต้นไม้", Default = false, Flag = "treeEsp", Callback = v_3365("treeEsp") })
    v_3364:AddToggle({ Title = "ESP บ้าน • แคมป์ • พ่อค้า • ศาล", Default = false, Flag = "homeEsp", Callback = v_3365("homeEsp") })
    v_3364:AddToggle({ Title = "ESP ผู้เล่นอื่น", Default = false, Flag = "friendEsp", Callback = v_3365("friendEsp") })
    v_3364:AddToggle({ Title = "เส้นชี้เป้า (Tracer)", Default = false, Flag = "tracerOn", Callback = function(v_3378)
        v_96.tracerOn = v_3378
    end })
    v_3364:AddSlider({ Title = "รัศมี ESP วัตถุ", Min = 50, Max = 1200, Step = 50, Suffix = " studs", Default = 350, Flag = "espRange", Callback = function(v_3379)
        v_96.espRange = v_3379
    end })
    v_3364:AddSlider({ Title = "ขนาดป้าย ESP", Min = 0.6, Max = 1.8, Step = 0.1, Suffix = "x", Default = 1, Flag = "espScale", Callback = function(v_3380)
        v_96.espScale = v_3380
        local v_3381 = math.floor((13 * math.clamp((tonumber(v_3380) or 1), 0.5, 2)))
        for v_3382, v_3383 in pairs(v_84.esp) do
            if v_3383.draw then
                pcall(function()
                    v_3383.draw.Size = v_3381
                end)
            end
        end
    end })
    local v_3384 = v_3363:AddSection({ Title = "แสง & เวลา", Icon = "sun", Color = "Yellow" })
    v_3384:AddToggle({ Title = "สว่างเต็มที่ (Fullbright)", Default = false, Flag = "fullbright", Callback = function(v_3385)
        v_1242(v_3385)
    end })
    v_3384:AddToggle({ Title = "ล็อกเวลา", Default = false, Flag = "clockLock", Callback = function(v_3386)
        v_1244(v_3386)
    end })
    v_3384:AddSlider({ Title = "ชั่วโมง", Min = 0, Max = 23, Step = 1, Default = 0, Flag = "clockHour", Callback = function(v_3387)
        v_96.clockHour = v_3387
        v_1239()
    end })
end)()
;(function()
    local v_3388 = v_2944:AddTab({ Title = "ตั้งค่า", Icon = "settings" })
    local v_3389 = v_3388:AddSection({ Title = "ความปลอดภัย & แอดมิน", Icon = "eyeOff", Color = "Orange" })
    v_3389:AddToggle({ Title = "ตรวจจับแอดมิน / ฟรีแคม / ล่องหน", Default = true, Flag = "adminDetect", Callback = function(v_3390)
        v_96.adminDetect = v_3390
    end })
    v_3389:AddToggle({ Title = "เตะตัวเองทันทีเมื่อแอดมินเข้าเซิร์ฟ (Kick)", Default = true, Flag = "adminKick", Callback = function(v_3391)
        v_96.adminKick = v_3391
    end })
    v_3389:AddToggle({ Title = "บายพาส Telemetry (ซ่อน GUI + ปลอม InputTape/ControlState)", Default = true, Flag = "bypassTelemetry", Callback = function(v_3392)
        v_96.bypassTelemetry = v_3392
        if v_88.syncNamecallHook then
            pcall(v_88.syncNamecallHook)
        end
    end })
    v_3389:AddToggle({ Title = "บายพาสกันโปร Kill Aura (ปรับจังหวะตรง SwordConfig/GunConfig)", Default = true, Flag = "bypassKillAura", Callback = function(v_3393)
        v_96.bypassKillAura = v_3393
    end })
    v_3389:AddToggle({ Title = "บล็อก NetBeat อัตโนมัติ (hookmetamethod)", Default = false, Flag = "blockNetBeat", Callback = function(v_3394)
        v_96.blockNetBeat = v_3394
        if v_88.syncNamecallHook then
            pcall(v_88.syncNamecallHook)
        end
    end })
    v_3389:AddToggle({ Title = "บล็อก InputTape (หยุดส่งประวัติปุ่ม/ทัช)", Default = false, Flag = "blockInputTape", Callback = function(v_3395)
        v_96.blockInputTape = v_3395
        if v_88.syncNamecallHook then
            pcall(v_88.syncNamecallHook)
        end
    end })
    v_3389:AddToggle({ Title = "บล็อก ControlState (หยุดส่งสถานะปุ่มควบคุม)", Default = false, Flag = "blockControlState", Callback = function(v_3396)
        v_96.blockControlState = v_3396
        if v_88.syncNamecallHook then
            pcall(v_88.syncNamecallHook)
        end
    end })
    v_3389:AddToggle({ Title = "หยุดฟาร์มเมื่อมีผู้เล่นอื่นใกล้", Default = false, Flag = "safeMode", Callback = function(v_3397)
        v_96.safeMode = v_3397
        if ((not v_3397) and v_84.safeBlocked) then
            v_84.safeBlocked = false
            v_84.safeName = nil
            v_84.safeUntil = 0
            pcall(v_731)
            if ((v_96.autoLoop and v_84.running) and v_88.startScheduler) then
                pcall(v_88.startScheduler)
            end
        end
    end })
    v_3389:AddSlider({ Title = "ระยะตรวจผู้เล่นใกล้", Min = 20, Max = 300, Step = 10, Suffix = " studs", Default = 80, Flag = "safeRange", Callback = function(v_3398)
        v_96.safeRange = v_3398
    end })
    v_3389:AddToggle({ Title = "กลับล็อบบี้อัตโนมัติเมื่อกระสุนหมด", Default = false, Flag = "autoReconnect", Callback = function(v_3399)
        v_96.autoReconnect = v_3399
    end })
    local v_3400 = v_3388:AddSection({ Title = "หน้าจอ & โปรไฟล์", Icon = "save", Color = "Indigo" })
    v_3400:AddSlider({ Title = "ขนาดหน้าจอ UI", Min = 0.55, Max = 1.5, Step = 0.05, Suffix = "x", Default = 1, Flag = "uiScale", Callback = function(v_3401)
        v_96.uiScale = v_3401
        if v_1987.applyUiScale then
            pcall(v_1987.applyUiScale, v_3401)
        end
    end })
    v_3400:AddToggle({ Title = "โหมดลดแลค (แนะนำสำหรับมือถือ / ปิดไฮไลต์)", Default = ((v_11.TouchEnabled and (not v_11.KeyboardEnabled))), Flag = "lowLagMode", Callback = function(v_3402)
        v_96.lowLagMode = v_3402
        if v_3402 then
            pcall(v_929)
            if next(v_84.esp) then
                pcall(v_921)
            end
        end
    end })
    v_3400:AddToggle({ Title = "ซ่อนสตรีม (กันโมเดล ESP หาย)", Default = true, Flag = "streamHide", Callback = function(v_3403)
        v_96.streamHide = v_3403
        if (not v_3403) then
            pcall(v_929)
        end
    end })
    v_3400:AddToggle({ Title = "จำตำแหน่งหีบสมบัติ", Default = false, Flag = "chestMemory", Callback = function(v_3404)
        v_96.chestMemory = v_3404
    end })
    v_3400:AddToggle({ Title = "บันทึกโปรไฟล์อัตโนมัติ", Default = true, Flag = "profileAutoSave", Callback = function(v_3405)
        v_96.profileAutoSave = v_3405
    end })
    v_3400:AddToggle({ Title = "โหลดโปรไฟล์อัตโนมัติเมื่อรัน", Default = true, Flag = "profileAutoLoad", Callback = function(v_3406)
        v_96.profileAutoLoad = v_3406
    end })
    v_3400:AddDropdown({ Title = "ช่องโปรไฟล์", Options = { "main", "slot1", "slot2" }, Default = "main", Flag = "profileSlot", Callback = function(v_3407)
        v_96.profileSlot = (v_3407 or "main")
    end })
    v_3400:AddButton({ Title = "บันทึกโปรไฟล์", ButtonText = "บันทึก", Icon = "save", Callback = function()
        local v_3408 = (v_96.profileSlot or "main")
        local v_3409 = v_88.saveAccountConfig(false, v_3408)
        v_3054(((v_3409 and (("บันทึกช่อง " .. (v_3408 .. " แล้ว")))) or "บันทึกไม่สำเร็จ"), ((v_3409 and "Success") or "Error"))
    end })
    v_3400:AddButton({ Title = "โหลดโปรไฟล์", ButtonText = "โหลด", Icon = "undo", Variant = "Outline", Callback = function()
        local v_3410 = (v_96.profileSlot or "main")
        local v_3411 = v_88.loadAccountConfig(false, v_3410)
        if (v_84.ui and v_84.ui.autoModeText) then
            pcall(function()
                v_84.ui.autoModeText((v_96.autoMaster == true))
            end)
        end
        if v_1987.applyUiScale then
            pcall(v_1987.applyUiScale, v_96.uiScale)
        end
        v_3054(((v_3411 and (("โหลดช่อง " .. (v_3410 .. " แล้ว")))) or "ไม่มีไฟล์ช่องนี้"), ((v_3411 and "Success") or "Warning"))
    end })
end)()
;(function()
    local v_3412 = game:GetService("HttpService")
    local v_3413 = "forest_hub"
    local v_3414
    v_3414 = function(v_3415)
        local v_3416 = ((v_3415 or v_96.profileSlot) or "main")
        if ((type(v_3416) ~= "string") or (v_3416 == "")) then
            v_3416 = "main"
        end
        v_3416 = string.gsub(v_3416, "[^%w_%-]", "_")
        if (v_3416 == "main") then
            return (v_3413 .. ("/" .. (tostring(v_15.UserId) .. ".json")))
        end
        return (v_3413 .. ("/" .. (tostring(v_15.UserId) .. ("_" .. (v_3416 .. ".json")))))
    end
    local v_3417
    v_3417 = function()
        local v_3418 = {}
        for v_3419, v_3420 in pairs(v_96) do
            local v_3421 = type(v_3420)
            if (((v_3421 == "number") or (v_3421 == "string")) or (v_3421 == "boolean")) then
                v_3418[v_3419] = v_3420
            end
        end
        v_3418.__account = tostring(v_15.UserId)
        v_3418.__slot = tostring((v_96.profileSlot or "main"))
        v_3418.__place = game.PlaceId
        v_3418.__savedAt = os.time()
        v_3418.__cfgVer = 5
        return v_3418
    end
    local v_3422
    v_3422 = function(v_3423, v_3424)
        if (type(writefile) ~= "function") then
            return false
        end
        if v_3424 then
            v_96.profileSlot = v_3424
        end
        local v_3425 = v_3414(v_3424)
        local v_3426, v_3427 = pcall(function()
            return v_3412:JSONEncode(v_3417())
        end)
        if ((not v_3426) or (type(v_3427) ~= "string")) then
            return false
        end
        if (type(makefolder) == "function") then
            pcall(makefolder, v_3413)
        end
        local v_3428 = pcall(writefile, v_3425, v_3427)
        if v_3428 then
            v_84.lastConfigSave = os.clock()
            if (not v_3423) then
                v_99(("config · saved " .. v_3425))
            end
        end
        return v_3428
    end
    local v_3429
    v_3429 = function(v_3430, v_3431)
        if ((type(readfile) ~= "function") or (type(isfile) ~= "function")) then
            return false
        end
        if v_3431 then
            v_96.profileSlot = v_3431
        end
        local v_3432 = v_3414(v_3431)
        if (not isfile(v_3432)) then
            return false
        end
        local v_3433, v_3434 = pcall(readfile, v_3432)
        if (((not v_3433) or (type(v_3434) ~= "string")) or (v_3434 == "")) then
            return false
        end
        local v_3435, v_3436 = pcall(function()
            return v_3412:JSONDecode(v_3434)
        end)
        if ((not v_3435) or (type(v_3436) ~= "table")) then
            return false
        end
        local v_3437 = false
        if (((tonumber(v_3436.__cfgVer) or 1)) < 4) then
            v_3436.drawEsp = false
            v_3436.espHighlight = true
            v_3436.espOn = false
            v_3436.bossEsp = false
            v_3436.ghostEsp = false
            v_3436.beastEsp = false
            v_3436.animalEsp = false
            v_3436.monkEsp = false
            v_3436.chestEsp = false
            v_3436.oreEsp = false
            v_3436.treeEsp = false
            v_3436.homeEsp = false
            v_3436.friendEsp = false
            v_3436.waBoxEsp = true
            v_3436.waBoxStyle = "Corner"
            v_3436.waHealthEsp = true
            v_3436.waSkeletonEsp = false
            v_3436.waEspFps = 60
            v_3436.autoPossess = true
            v_3436.bypassPossess = true
            v_3436.blockNetBeat = false
            v_3436.blockInputTape = false
            v_3436.blockControlState = false
            v_3436.farmDepth = 8
            v_3436.farmStandoff = 8
            v_3436.farmUnderStand = 1.0
            v_3436.speedBoost = false
            v_3437 = true
        end
        if (((tonumber(v_3436.__cfgVer) or 1)) < 5) then
            v_3436.bypassTelemetry = true
            v_3436.bypassKillAura = true
            v_3436.adminKick = true
            v_3436.adminDetect = true
            v_3436.blockNetBeat = false
            v_3436.blockInputTape = false
            v_3436.blockControlState = false
            v_3437 = true
        end
        local v_3438 = { autoLoop = true, autoMaster = true, farmAnimals = true, farmGhosts = true, farmBoss = true, farmSaming = true, digOn = true, routeLoop = true, gunFarm = true }
        v_84.loadingConfig = true
        for v_3439, v_3440 in pairs(v_3436) do
            if (((((type(v_3439) == "string") and (string.sub(v_3439, 1, 2) ~= "__")) and (v_96[v_3439] ~= nil)) and (type(v_3440) == type(v_96[v_3439]))) and (not v_3438[v_3439])) then
                v_96[v_3439] = v_3440
                pcall(function()
                    v_2944:SetFlag(v_3439, v_3440)
                end)
            end
        end
        for v_3441 in pairs(v_3438) do
            v_96[v_3441] = false
            pcall(function()
                v_2944:SetFlag(v_3441, false)
            end)
        end
        v_84.loadingConfig = false
        v_84.ghostFirstActive = false
        if v_88.syncNamecallHook then
            pcall(v_88.syncNamecallHook)
        end
        if v_3437 then
            v_3422(true, v_3431)
        end
        if v_96.infFood then
            v_1259(true)
        end
        if v_96.infStamina then
            v_1336()
            pcall(function()
                v_15:SetAttribute("PerkStaminaDrainMultiplier", 0)
            end)
        end
        if v_96.sanityLock then
            v_1318(true, v_96.sanityValue)
        end
        pcall(function()
            v_88.stopScheduler()
        end)
        pcall(v_623)
        if (v_845 and (coroutine.status(v_845) ~= "dead")) then
            pcall(v_846)
        end
        pcall(v_318)
        pcall(v_314)
        v_84.travelNoclip = false
        v_513()
        pcall(v_731)
        if (v_84.ui and v_84.ui.autoModeText) then
            v_84.ui.autoModeText(false)
        end
        if v_1987.applyUiScale then
            pcall(v_1987.applyUiScale, v_96.uiScale)
        end
        if (not v_3430) then
            v_99("config · loaded", v_3432)
        end
        return true
    end
    v_88.saveAccountConfig = v_3422
    v_88.loadAccountConfig = v_3429
    v_88.installAutoHooks()
    v_99(string.format("auto suite armed · hooks namecall=%s toast=%s", tostring(v_84.hookedNamecall), tostring(v_84.hookedToast)))
    if v_96.profileAutoLoad then
        local v_3442, v_3443 = pcall(v_3429, true)
        v_99(("config · account " .. (tostring(v_15.UserId) .. ((((v_3442 and v_3443) and " profile loaded") or " fresh profile")))))
    end
    if (((type(v_96.hubUrl) == "string") and (v_96.hubUrl ~= "")) and v_1987.installAutoload) then
        task.spawn(function()
            pcall(v_1987.installAutoload, true)
        end)
    end
    task.spawn(function()
        local v_3444 = ""
        while v_84.running do
            task.wait(5)
            if (not v_84.running) then
                break
            end
            if v_96.profileAutoSave then
                local v_3445, v_3446 = pcall(function()
                    return v_3412:JSONEncode(v_3417())
                end)
                if ((v_3445 and (type(v_3446) == "string")) and (v_3446 ~= v_3444)) then
                    if v_3422(true) then
                        v_3444 = v_3446
                    end
                end
            end
        end
    end)
end)()
local v_3447 = { window = v_2944, cfg = v_96, state = v_84, stats = v_291, saveAccountConfig = v_88.saveAccountConfig, loadAccountConfig = v_88.loadAccountConfig, startScheduler = v_88.startScheduler, craftTask = v_88.craftTask, chopOnce = v_88.chopOnce, mineOnce = v_88.mineOnce, huntOnce = v_88.huntOnce, doRetreat = v_88.doRetreat, lightFire = v_88.lightFire, topUpFire = v_88.topUpFire, campfireTask = v_88.campfireTask, worldHour = v_88.worldHour, worldDay = v_88.worldDay, isDaytime = v_88.isDaytime, attrNum = v_88.attrNum, hasPickaxe = v_88.hasPickaxe, evadeBoss = v_88.evadeBoss, setDashNoCooldown = v_88.setDashNoCooldown, ui = v_69, hitScan = v_205, blink = v_733, bossNear = v_741, syncFarmNoclip = v_513, diagnoseHit = v_252, fireSwing = v_425, swingProfile = v_394, swing = v_393 }
v_3447.unload = function()
    if (not v_84.running) then
        return
    end
    pcall(v_88.saveAccountConfig, true)
    v_84.running = false
    if v_1987.stopEverything then
        pcall(v_1987.stopEverything, "unload", true, true)
    end
    if v_88.stopScheduler then
        pcall(v_88.stopScheduler)
    end
    v_623()
    v_846()
    v_314()
    if v_1987.keyEvent then
        pcall(v_1987.keyEvent, false, Enum.KeyCode.F)
    end
    if v_1987.releaseBlock then
        pcall(v_1987.releaseBlock)
    end
    if v_1987.saveChestMemory then
        pcall(v_1987.saveChestMemory)
    end
    if v_1987.saveRoute then
        pcall(v_1987.saveRoute)
    end
    v_1259(false)
    pcall(v_1318, false)
    pcall(v_88.setRagdollBlock, false)
    v_921(true)
    v_96.auraOn = false
    v_96.silentOn = false
    v_96.autoShoot = false
    v_96.farmAnimals = false
    v_96.farmGhosts = false
    v_96.farmBoss = false
    v_96.farmPop = false
    v_96.farmPreta = false
    v_96.farmSaming = false
    v_96.farmKong = false
    v_96.farmGiftBoss = false
    v_96.farmBandits = false
    v_96.autoGiftBox = false
    v_96.autoCub = false
    v_96.autoWildCub = false
    v_96.autoEvent = false
    v_96.autoQuest = false
    v_96.autoShrine = false
    v_96.digOn = false
    v_96.espOn = false
    v_96.bossEsp = false
    v_96.ghostEsp = false
    v_96.beastEsp = false
    v_96.animalEsp = false
    v_96.monkEsp = false
    v_96.chestEsp = false
    v_96.oreEsp = false
    v_96.treeEsp = false
    v_96.homeEsp = false
    v_96.infFood = false
    v_96.noclip = false
    v_96.autoLoop = false
    v_96.autoMaster = false
    v_96.autoHunt = false
    v_96.autoMine = false
    v_96.autoChop = false
    v_96.autoCraft = false
    v_96.autoCampfire = false
    v_96.bossDodge = false
    v_96.farmGod = false
    v_96.ghostDefend = false
    v_96.bossEvade = false
    v_96.lowHpOn = false
    v_96.gunFarm = false
    v_96.silentAim = false
    v_96.routeLoop = false
    v_96.ghostBlock = false
    v_96.dashOnCharge = false
    v_96.tracerOn = false
    v_96.friendEsp = false
    v_96.autoEat = false
    v_96.autoBandage = false
    v_96.autoSpark = false
    v_96.autoGrill = false
    v_96.autoChest = false
    v_96.autoPossess = false
    v_84.emergencyStopped = true
    v_84.safeBlocked = false
    v_84.safeName = nil
    v_84.safeUntil = 0
    v_84.adminFlag = nil
    v_84.adminUntil = 0
    v_84.routePhase = "idle"
    v_84.routePending = false
    v_84.ghostFirstActive = false
    v_84.travelNoclip = false
    v_84.needAmmo = false
    v_84.lobbyBusy = false
    if v_1987.saveRoute then
        pcall(v_1987.saveRoute)
    end
    pcall(function()
        if v_84.stealthGui then
            v_84.stealthGui:Destroy()
        end
    end)
    v_84.farmNoclipOwned = false
    v_84.autoTask = "idle"
    pcall(function()
        v_1242(false)
    end)
    pcall(function()
        v_1244(false)
    end)
    if (v_96.godMode or v_96.farmGod) then
        local v_3448 = v_84.hum
        if ((v_3448 and v_84.baseMaxHealth) and (v_3448.MaxHealth > v_84.baseMaxHealth)) then
            pcall(function()
                v_3448.MaxHealth = v_84.baseMaxHealth
                if (v_3448.Health > v_84.baseMaxHealth) then
                    v_3448.Health = v_84.baseMaxHealth
                end
            end)
        end
    end
    v_96.godMode = false
    v_96.ghostWard = false
    v_96.noCooldown = false
    v_96.dashNoCooldown = false
    v_96.noCamShake = false
    v_96.autoStat = false
    if v_88.setNoCooldown then
        pcall(v_88.setNoCooldown, false)
    end
    if v_88.setDashNoCooldown then
        pcall(v_88.setDashNoCooldown, false)
    end
    if v_88.setNoCamShake then
        pcall(v_88.setNoCamShake, false)
    end
    v_1371(v_84.char, false)
    if v_84.char then
        for v_3449, v_3450 in ipairs(v_84.char:GetDescendants()) do
            if v_3450:IsA("BasePart") then
                pcall(function()
                    v_3450.CanCollide = true
                end)
            end
        end
    end
    for v_3451, v_3452 in ipairs(v_84.connections) do
        pcall(function()
            v_3452:Disconnect()
        end)
    end
    v_84.connections = {}
    if v_84.charConnections then
        for v_3453, v_3454 in ipairs(v_84.charConnections) do
            pcall(function()
                v_3454:Disconnect()
            end)
        end
        v_84.charConnections = {}
    end
    v_96.bypassTelemetry = false
    v_96.bypassKillAura = false
    v_96.blockNetBeat = false
    v_96.blockInputTape = false
    v_96.blockControlState = false
    if (v_84.inputTapeRemote and (type(getconnections) == "function")) then
        pcall(function()
            for v_3455, v_3456 in ipairs(getconnections(v_84.inputTapeRemote.OnClientEvent)) do
                pcall(function()
                    v_3456:Enable()
                end)
            end
        end)
    end
    pcall(v_1259, false)
    if ((type(hookmetamethod) == "function") and v_84.oldNamecall) then
        pcall(function()
            hookmetamethod(game, "__namecall", v_84.oldNamecall)
        end)
        v_84.oldNamecall = nil
    end
    if (type(restorefunction) == "function") then
        pcall(function()
            local v_3457 = (v_70 and v_70:FindFirstChild("Player"))
            local v_3458 = (v_3457 and v_3457:FindFirstChild("SanityModifiers"))
            if v_3458 then
                local v_3459, v_3460 = pcall(require, v_3458)
                if ((v_3459 and (type(v_3460) == "table")) and (type(v_3460.StaminaDrain) == "function")) then
                    restorefunction(v_3460.StaminaDrain)
                end
                if ((v_3459 and (type(v_3460) == "table")) and (type(v_3460.StaminaRegen) == "function")) then
                    restorefunction(v_3460.StaminaRegen)
                end
                if ((v_3459 and (type(v_3460) == "table")) and (type(v_3460.SprintSpeed) == "function")) then
                    restorefunction(v_3460.SprintSpeed)
                end
            end
            if (v_69 and v_69.Toast) then
                pcall(restorefunction, v_69.Toast)
            end
        end)
    end
    pcall(v_921, true)
    if v_84.digMem then
        for v_3461, v_3462 in pairs(v_84.digMem) do
            if v_3462.anchor then
                pcall(function()
                    v_3462.anchor:Destroy()
                end)
            end
        end
        table.clear(v_84.digMem)
    end
    pcall(function()
        v_2944:Destroy()
    end)
    v_16.__forestHub = nil
    v_99("unloaded")
end
v_16.__forestHub = v_3447
v_99("armed :: ui up, RightShift toggles · hit 0.16s · boss dodge on · stealth container up")
return function()
    pcall(v_3447.unload)
end
