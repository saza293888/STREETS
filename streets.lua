--// REYFIELD BY HLAL SCRIPT - ABSOLUTE RPG LOOTER V4.3 (GOD MODE VERSION) //--

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "Reyfield Custom By Hlal 👑",
   LoadingTitle = "Hlal System Ultimate",
   LoadingSubtitle = "God Mode & Performance Tools",
   ConfigurationSaving = {
      Enabled = true,
      FolderName = "HlalScripts",
      FileName = "BananaHlal"
   }
})

-- المتغيرات العامة
_G.WalkSpeedValue = 16
_G.JumpPowerValue = 50
_G.CustomLoopKill = false
_G.IsKillLoopRunning = false
_G.GodModeEnabled = false -- متغير الخلود الجديد

_G.HitboxEnabled = false
_G.HitboxSize = 2

local CurrentTarget = nil
local LockedWeaponName = nil
local MinimumDistance = 5 
local SavedOriginalPosition = nil 

local ESP_Enabled = false
local ESP_Cache = {}
local Inventory_Cache = {} 

local NAME_COLOR = "255,255,255" 
local DIST_COLOR = "0,170,255"    

local function HealthColor(hp)
    if hp > 70 then return "0,255,120" 
    elseif hp > 35 then return "255,200,0" 
    else return "255,60,60" end
end

local NormalWeapons = {
    ["pistol"] = true, ["sppistol"] = true, ["sp pistol"] = true,
    ["shotgun"] = true, ["mp5"] = true, ["sniper"] = true,
    ["uzi"] = true, ["ak47"] = true, ["a4"] = true,
    ["m4a4"] = true, ["fists"] = true, ["combatfists"] = true
}

local function IsProtectedByHighlight(player)
    if player and player.Character then
        local highlight = player.Character:FindFirstChildOfClass("Highlight")
        if highlight and highlight.Enabled then return true end
        if player.Character:FindFirstChildOfClass("ForceField") then return true end
        if player:FindFirstChild("Leaderstats") and player.Leaderstats:FindFirstChild("SafeZone") and player.Leaderstats.SafeZone.Value == true then return true end
        if player:FindFirstChild("States") and player.States:FindFirstChild("Protected") and player.States.Protected.Value == true then return true end
    end
    return false
end

local function InstantTPToPosition(vectorTarget)
    local myChar = LocalPlayer.Character
    local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if myHRP and vectorTarget then
        myHRP.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        myHRP.CFrame = CFrame.new(vectorTarget + Vector3.new(0, 1.8, 0))
    end
end

local function GetValidTarget()
    local availableTargets = {}
    local myChar = LocalPlayer.Character
    local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")

    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("HumanoidRootPart") and v.Character:FindFirstChild("Humanoid") then
            if v.Character.Humanoid.Health > 0 and not IsProtectedByHighlight(v) then
                if myHRP then
                    local distance = (myHRP.Position - v.Character.HumanoidRootPart.Position).Magnitude
                    if distance >= MinimumDistance then
                        table.insert(availableTargets, v)
                    end
                else
                    table.insert(availableTargets, v)
                end
            end
        end
    end
    if #availableTargets > 0 then
        return availableTargets[math.random(1, #availableTargets)]
    end
    return nil
end

local function AbsoluteWeaponLock()
    local character = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if not character or not character:FindFirstChild("Humanoid") or character.Humanoid.Health <= 0 or not backpack then return end
    
    if not LockedWeaponName then
        local currentTool = character:FindFirstChildOfClass("Tool")
        if currentTool then
            LockedWeaponName = currentTool.Name
        elseif backpack then
            local tools = backpack:GetChildren()
            if #tools > 0 then LockedWeaponName = tools[1].Name end
        end
    end
    
    if LockedWeaponName then
        local currentTool = character:FindFirstChildOfClass("Tool")
        if not currentTool or currentTool.Name ~= LockedWeaponName then
            if currentTool then currentTool.Parent = backpack end
            local correctTool = backpack:FindFirstChild(LockedWeaponName)
            if correctTool then character.Humanoid:EquipTool(correctTool) end
        end
    end
end

-- حلقة الحماية المزدوجة (الخلود + الذخيرة)
RunService.Stepped:Connect(function()
    local char = LocalPlayer.Character
    if not char then return end
    
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and _G.GodModeEnabled then
        hum.Health = hum.MaxHealth
    end
    
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        for _, v in ipairs(tool:GetDescendants()) do
            if v:IsA("IntValue") or v:IsA("NumberValue") then
                local nameLower = string.lower(v.Name)
                if string.find(nameLower, "ammo") or string.find(nameLower, "clip") or string.find(nameLower, "maxammo") then
                    v.Value = 999
                end
            end
        end
    end
end)

local function StartCustomKill()
    if _G.IsKillLoopRunning then return end 
    _G.IsKillLoopRunning = true
    
    while _G.CustomLoopKill do
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChild("Humanoid")
        local myHRP = character and character:FindFirstChild("HumanoidRootPart")
        
        if character and humanoid and humanoid.Health > 0 and myHRP then
            local target = GetValidTarget()
            
            if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                SavedOriginalPosition = myHRP.Position 
                CurrentTarget = target
                local targetHum = target.Character:FindFirstChild("Humanoid")
                local targetHRP = target.Character:FindFirstChild("HumanoidRootPart")
                
                AbsoluteWeaponLock()
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                VirtualInputManager:SendMouseButtonEvent(0, 0, 1, true, game, 0)
                
                local startTime = tick()
                while _G.CustomLoopKill and targetHum and targetHum.Health > 0 and targetHRP and not IsProtectedByHighlight(target) and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character.Humanoid.Health > 0 and (tick() - startTime) < 5 do
                    local targetPos = targetHRP.Position
                    local fixedPosition = targetPos + Vector3.new(0, 4, 3) 
                    local currentHRP = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if currentHRP then
                        currentHRP.AssemblyLinearVelocity = Vector3.new(0,0,0)
                        currentHRP.CFrame = CFrame.new(fixedPosition)
                    end
                    task.wait(0.01)
                end
                VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
                VirtualInputManager:SendMouseButtonEvent(0, 0, 1, false, game, 0)
                CurrentTarget = nil
                InstantTPToPosition(SavedOriginalPosition)
            end
        end
        CurrentTarget = nil
        task.wait(0.1)
    end
    _G.IsKillLoopRunning = false 
end

local function getBestToolName(tool)
    local blacklist = { Handle = true, RightGrip = true, Animation = true, Humanoid = true }
    local best = tool.Name
    if not tonumber(best) and #best > 2 then return best end
    for _, v in ipairs(tool:GetChildren()) do
        if blacklist[v.Name] then continue end
        if v:IsA("StringValue") and v.Value ~= "" and not tonumber(v.Value) then
            return tostring(v.Value)
        end
    end
    return best
end

local function updatePlayerInventoryCache(player)
    if not ESP_Enabled then return end
    local foundSpecial = {}
    local hasSpecialItem = false
    local char = player.Character
    local bp = player:FindFirstChildOfClass("Backpack")

    local function scan(container)
        if not container then return end
        local children = container:GetChildren()
        for i = 1, #children do
            local tool = children[i]
            if tool:IsA("Tool") then
                local rawName = getBestToolName(tool)
                local cleanName = string.lower(string.gsub(rawName, "%s+", "")) 
                if not NormalWeapons[cleanName] then
                    hasSpecialItem = true
                    table.insert(foundSpecial, rawName)
                end
            end
        end
    end

    scan(bp)
    scan(char)
    
    local invText = "Normal Loadout"
    if hasSpecialItem then invText = table.concat(foundSpecial, " | ") end
    Inventory_Cache[player] = { text = invText, hasSpecial = hasSpecialItem }
end

local MainTab = Window:CreateTab("الرئيسية", 4483362458) 
local CombatSection = MainTab:CreateSection("القتال الذكي")

local CustomKillToggle = MainTab:CreateToggle({
   Name = "خيار القتل تلقاءي العادي",
   CurrentValue = _G.CustomLoopKill,
   Flag = "CustomKillToggle",
   Callback = function(Value) 
       _G.CustomLoopKill = Value 
       if _G.CustomLoopKill then
           LockedWeaponName = nil
           task.spawn(StartCustomKill)
       else
           VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
           VirtualInputManager:SendMouseButtonEvent(0, 0, 1, false, game, 0)
           LockedWeaponName = nil
           CurrentTarget = nil
       end
   end,
})

-- زر الخلود الجديد
MainTab:CreateToggle({
   Name = "تفعيل الخلود (God Mode) 🛡️",
   CurrentValue = _G.GodModeEnabled,
   Flag = "GodModeToggle",
   Callback = function(Value) _G.GodModeEnabled = Value end,
})

local HitboxToggle = MainTab:CreateToggle({
   Name = "تفعيل تكبير حجم اللاعبين (Hitbox Expander)",
   CurrentValue = _G.HitboxEnabled,
   Flag = "HitboxToggle",
   Callback = function(Value) _G.HitboxEnabled = Value end,
})

MainTab:CreateSlider({
   Name = "تعديل حجم الـ Hitbox (من 1 إلى 50)",
   Range = {1, 50},
   Increment = 1,
   Suffix = " Size",
   CurrentValue = 2,
   Flag = "HitboxSizeSlider",
   Callback = function(Value) _G.HitboxSize = Value end,
})

local VisualSection = MainTab:CreateSection("الرؤية والـ ESP")

local ESPToggle = MainTab:CreateToggle({
   Name = "تشغيل كاشف اللاعبين والأدوات (ESP Inventory) - مفتاح M",
   CurrentValue = ESP_Enabled,
   Flag = "NewESPToggle",
   Callback = function(Value) 
       ESP_Enabled = Value 
       for _, v in pairs(ESP_Cache) do
           if v and v.gui then v.gui.Enabled = ESP_Enabled end
       end
   end,
})

local MoveTab = Window:CreateTab("الحركة والقفز", 4370345144)

MoveTab:CreateSlider({
   Name = "سرعة المشي والركض الفائقة (Speed)",
   Range = {16, 32}, 
   Increment = 1,
   Suffix = " Speed",
   CurrentValue = 16,
   Flag = "WalkSpeedSlider",
   Callback = function(Value) _G.WalkSpeedValue = Value end
})

MoveTab:CreateSlider({
   Name = "قوة الارتفاع والنط (Jump Power)",
   Range = {50, 300}, 
   Increment = 5,
   Suffix = " Power",
   CurrentValue = 50,
   Flag = "JumpPowerSlider",
   Callback = function(Value) _G.JumpPowerValue = Value end
})

local function IsPlayerKnocked(player)
    local char = player.Character
    if not char then return true end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return true end
    if hum.Health <= 0 or hum.PlatformStand then return true end
    return false
end

local function CreateESP(plr)
    if plr == LocalPlayer or ESP_Cache[plr] then return end
    local gui = Instance.new("BillboardGui")
    gui.Name = "HlalESP_Secure"
    gui.AlwaysOnTop = true
    gui.Size = UDim2.new(0, 240, 0, 65)
    gui.StudsOffset = Vector3.new(0, 3, 0)
    gui.Enabled = ESP_Enabled
    gui.MaxDistance = 1000 

    local text = Instance.new("TextLabel")
    text.Parent = gui
    text.BackgroundTransparency = 1
    text.Size = UDim2.new(1, 0, 1, 0)
    text.Font = Enum.Font.GothamBold
    text.TextSize = 11
    text.TextStrokeTransparency = 0.3
    text.RichText = true
    ESP_Cache[plr] = { gui = gui, text = text }

    local function Setup(char)
        if not char then return end
        local head = char:WaitForChild("Head", 5)
        if head and gui then gui.Parent = head end
    end
    if plr.Character then task.spawn(Setup, plr.Character) end
    plr.CharacterAdded:Connect(function(char) task.spawn(Setup, char) end)
end

local function RemoveESP(plr)
    if ESP_Cache[plr] then
        if ESP_Cache[plr].gui then pcall(function() ESP_Cache[plr].gui:Destroy() end) end
        ESP_Cache[plr] = nil
        Inventory_Cache[plr] = nil
    end
end

for _, p in ipairs(Players:GetPlayers()) do CreateESP(p) end
Players.PlayerAdded:Connect(CreateESP)
Players.PlayerRemoving:Connect(RemoveESP)

RunService.Stepped:Connect(function()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    
    if hum and _G.JumpPowerValue > 50 then
        hum.JumpPower = _G.JumpPowerValue
        hum.UseJumpPower = true
    end
    
    if hrp and hum and _G.WalkSpeedValue > 16 then
        if hum.MoveDirection.Magnitude > 0 then
            local moveDir = Vector3.new(hum.MoveDirection.X, 0, hum.MoveDirection.Z).Unit
            hrp.AssemblyLinearVelocity = Vector3.new(moveDir.X * _G.WalkSpeedValue, hrp.AssemblyLinearVelocity.Y, moveDir.Z * _G.WalkSpeedValue)
        end
    end
end)

-- حلقة تفعيل القتل التلقائي بعد الـ Respawn
task.spawn(function()
    local lastChar = LocalPlayer.Character
    while true do
        local currentChar = LocalPlayer.Character
        if currentChar and currentChar ~= lastChar and currentChar:FindFirstChild("Humanoid") and currentChar.Humanoid.Health > 0 then
            lastChar = currentChar
            CurrentTarget = nil
            task.wait(0.5) 
            if _G.CustomLoopKill and not _G.IsKillLoopRunning then
                task.spawn(StartCustomKill)
            end
        end
        task.wait(0.3)
    end
end)

RunService.RenderStepped:Connect(function()
    if _G.CustomLoopKill and CurrentTarget and CurrentTarget.Character then
        local targetHead = CurrentTarget.Character:FindFirstChild("Head")
        local myChar = LocalPlayer.Character
        if targetHead and myChar and myChar:FindFirstChild("Humanoid") and myChar.Humanoid.Health > 0 then
            local targetCFrame = CFrame.new(Camera.CFrame.Position, targetHead.Position)
            Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, 0.25)
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.6) 
        if ESP_Enabled then
            local allPlrs = Players:GetPlayers()
            for i = 1, #allPlrs do
                local p = allPlrs[i]
                if p ~= LocalPlayer then pcall(updatePlayerInventoryCache, p) end
            end
        end
    end
end)

RunService.Heartbeat:Connect(function()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                if _G.HitboxEnabled then
                    hrp.Size = Vector3.new(_G.HitboxSize, _G.HitboxSize, _G.HitboxSize)
                    hrp.Transparency = 0.7
                    hrp.Color = Color3.fromRGB(255, 0, 0)
                    hrp.Material = Enum.Material.Neon
                    hrp.CanCollide = false
                else
                    hrp.Size = Vector3.new(2, 2, 1)
                    hrp.Transparency = 1
                    hrp.CanCollide = true
                end
            end
        end
    end

    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not ESP_Enabled or not myRoot then return end
    local myPos = myRoot.Position

    for plr, v in pairs(ESP_Cache) do
        local char = plr.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")

        if hum and root and v.text then
            local hp = math.floor(hum.Health)
            local dist = math.floor((myPos - root.Position).Magnitude)
            local cacheData = Inventory_Cache[plr] or { text = "Normal Loadout", hasSpecial = false }
            
            local itemTag = cacheData.hasSpecial and "<font color='rgb(255,140,0)'>[⚠️ SPECIAL] </font>" or ""
            local inventoryDisplay = cacheData.hasSpecial and "\n<font color='rgb(255,215,0)'>🎒: " .. cacheData.text .. "</font>" or "\n<font color='rgb(140,140,140)'>🎒: Standard</font>"
            
            local statusTag = IsPlayerKnocked(plr) and " <font color='rgb(255,0,0)'>[DOWNED]</font>" or ""

            v.text.Text =
                itemTag .. "<font color='rgb("..NAME_COLOR..")'>"..plr.Name.."</font>"..statusTag.."\n"..
                "<font color='rgb("..HealthColor(hp)..")'>♥ "..hp.."</font>  "..
                "<font color='rgb("..DIST_COLOR..")'>"..dist.."m</font>"..
                inventoryDisplay
        end
    end
end)

UIS.InputBegan:Connect(function(input, gp)
   if gp then return end
   if input.KeyCode == Enum.KeyCode.M then
       ESP_Enabled = not ESP_Enabled
       if ESPToggle then ESPToggle:Set(ESP_Enabled) end
   end
end)