--[[
    LucifeusHub Premium VIP - Auto Farm Script for Blox Fruits
    Created by: LucifeusHub Team
    Version: 3.8 VIP Edition
    Features: Auto Farm, Auto Quest, Auto Skill, Auto Race V4, Boss Farm, Raid, Dungeon & More
--]]

-- Services
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

-- Player
local Player = Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")
local Humanoid = Character:WaitForChild("Humanoid")

-- Configuration
getgenv().LucifeusHub = {
    AutoFarm = false,
    AutoQuest = false,
    AutoSell = false,
    AutoNewWorld = false,
    AutoThirdWorld = false,
    AutoBoss = false,
    AutoRaid = false,
    AutoDungeon = false,
    AutoSaber = false,
    AutoPole = false,
    AutoChest = false,
    AutoMaterial = false,
    AutoBuyFragments = false,
    AutoStats = false,
    AutoSkill = false,
    AutoRaceV4 = false,
    Melee = true,
    Defense = false,
    Sword = false,
    Gun = false,
    DemonFruit = false,
    SelectedMonster = "",
    SelectedBoss = "",
    SelectedMaterial = "",
    SelectedChest = "",
    FarmRadius = 50,
    AttackRange = 25,
    HopIfLowPlayer = false,
    MinPlayers = 8,
    Webhook = "",
    WebhookEnabled = false,
    WhiteScreen = false,
    HideName = false,
    AntiAFK = true,
    SkillZ = true,
    SkillX = true,
    SkillC = true,
    SkillV = true,
    SkillF = true,
    SkillDelay = 1
}

-- Lists
local BossList = {"Saber Expert", "The Saw", "Greybeard", "The Gorilla King", "Bobby", "Yeti", "Mob Leader", "Vice Admiral", "Warden", "Chief Warden", "Swan", "Magma Admiral", "Fishman Lord", "Wysper", "Thunder God", "Cyborg", "Stone", "Island Empress", "Kilo Admiral", "Captain Elephant", "Beautiful Pirate", "Cake Queen", "Longma", "Soul Reaper", "rip_indra", "Diablo", "Deandre", "Urban"}
local MaterialList = {"Magma Ore", "Angel Wings", "Fish Tail", "Scrap Metal", "Demonic Wisp", "Dragon Scale", "Gunpowder", "Ectoplasm", "Conjured Cocoa", "Halloween Candy", "Leather", "Radioactive Material", "Vampire Fang", "Mystic Droplet"}
local ChestList = {"Wooden Chest", "Iron Chest", "Golden Chest", "All Chest"}
local IslandsList = {"Jungle", "Pirate Village", "Desert", "Snow Island", "Marine Fortress", "Sky Island 1", "Sky Island 2", "Prison", "Colosseum", "Magma Village", "Underwater City", "Fountain City", "Sky Island 3", "Hot and Cold", "Cursed Ship", "Ice Castle", "Forgotten Island", "Usoap's Island", "Mini Sky Island"}
local SkillsList = {"Z", "X", "C", "V", "F"}

-- Images (Base64 encoded)
local LucifeusLogo = "rbxassetid://115759723040788" -- ID logo mới
local BackgroundImage = "rbxassetid://113667267276337" -- ID background mới

-- Save settings function
function saveSettings()
    local json
    local success, message = pcall(function()
        json = HttpService:JSONEncode(LucifeusHub)
    end)
    if success then
        writefile("LucifeusHub_Settings.json", json)
    end
end

-- Load settings function
function loadSettings()
    if isfile("LucifeusHub_Settings.json") then
        local success, result = pcall(function()
            return HttpService:JSONDecode(readfile("LucifeusHub_Settings.json"))
        end)
        if success then
            for i, v in pairs(result) do
                LucifeusHub[i] = v
            end
        end
    end
end

-- UI Library với hỗ trợ hình ảnh
local LucifeusLib = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
local Window = LucifeusLib.CreateLib("LucifeusHub VIP | Blox Fruits", "DarkTheme")

-- Thêm hình ảnh vào UI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LucifeusHubGUI"
ScreenGui.Parent = CoreGui

local Background = Instance.new("Frame")
Background.Size = UDim2.new(1, 0, 1, 0)
Background.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
Background.Parent = ScreenGui

local BackgroundImageLabel = Instance.new("ImageLabel")
BackgroundImageLabel.Image = BackgroundImage
BackgroundImageLabel.Size = UDim2.new(1, 0, 1, 0)
BackgroundImageLabel.BackgroundTransparency = 1
BackgroundImageLabel.ImageTransparency = 0.9
BackgroundImageLabel.ScaleType = Enum.ScaleType.Crop
BackgroundImageLabel.Parent = Background

local LogoImage = Instance.new("ImageLabel")
LogoImage.Name = "Logo"
LogoImage.Image = LucifeusLogo
LogoImage.Size = UDim2.new(0, 100, 0, 100)
LogoImage.Position = UDim2.new(0, 10, 0, 10)
LogoImage.BackgroundTransparency = 1
LogoImage.Parent = ScreenGui

-- Main Functions
function bringNPC(npc)
    if npc and npc:FindFirstChild("HumanoidRootPart") then
        local success, err = pcall(function()
            HumanoidRootPart.CFrame = npc.HumanoidRootPart.CFrame * CFrame.new(0, 5, 10)
        end)
    end
end

function getClosestNPC()
    local closestNPC = nil
    local shortestDistance = math.huge
    
    for _, npc in ipairs(Workspace.Enemies:GetChildren()) do
        if npc:FindFirstChild("Humanoid") and npc.Humanoid.Health > 0 and npc:FindFirstChild("HumanoidRootPart") then
            local distance = (HumanoidRootPart.Position - npc.HumanoidRootPart.Position).Magnitude
            
            if distance < shortestDistance and distance <= LucifeusHub.FarmRadius then
                shortestDistance = distance
                closestNPC = npc
            end
        end
    end
    
    if not closestNPC then
        for _, npc in ipairs(Workspace.NPCs:GetChildren()) do
            if npc:FindFirstChild("Humanoid") and npc.Humanoid.Health > 0 and npc:FindFirstChild("HumanoidRootPart") then
                local distance = (HumanoidRootPart.Position - npc.HumanoidRootPart.Position).Magnitude
                
                if distance < shortestDistance and distance <= LucifeusHub.FarmRadius then
                    shortestDistance = distance
                    closestNPC = npc
                end
            end
        end
    end
    
    return closestNPC
end

function attackNPC(npc)
    if npc and npc:FindFirstChild("HumanoidRootPart") then
        local distance = (HumanoidRootPart.Position - npc.HumanoidRootPart.Position).Magnitude
        
        if distance <= LucifeusHub.AttackRange then
            -- Giả lập tấn công NPC
            pcall(function()
                game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("AttackNpc", {
                    ["Name"] = npc.Name,
                    ["CFrame"] = npc.HumanoidRootPart.CFrame
                })
            end)
        else
            -- Di chuyển đến NPC
            pcall(function()
                Humanoid:MoveTo(npc.HumanoidRootPart.Position)
            end)
        end
    end
end

function useSkills()
    if not LucifeusHub.AutoSkill then return end
    
    pcall(function()
        if LucifeusHub.SkillZ then
            game:GetService("VirtualInputManager"):SendKeyEvent(true, "Z", false, game)
            task.wait(LucifeusHub.SkillDelay)
            game:GetService("VirtualInputManager"):SendKeyEvent(false, "Z", false, game)
        end
        
        if LucifeusHub.SkillX then
            game:GetService("VirtualInputManager"):SendKeyEvent(true, "X", false, game)
            task.wait(LucifeusHub.SkillDelay)
            game:GetService("VirtualInputManager"):SendKeyEvent(false, "X", false, game)
        end
        
        if LucifeusHub.SkillC then
            game:GetService("VirtualInputManager"):SendKeyEvent(true, "C", false, game)
            task.wait(LucifeusHub.SkillDelay)
            game:GetService("VirtualInputManager"):SendKeyEvent(false, "C", false, game)
        end
        
        if LucifeusHub.SkillV then
            game:GetService("VirtualInputManager"):SendKeyEvent(true, "V", false, game)
            task.wait(LucifeusHub.SkillDelay)
            game:GetService("VirtualInputManager"):SendKeyEvent(false, "V", false, game)
        end
        
        if LucifeusHub.SkillF then
            game:GetService("VirtualInputManager"):SendKeyEvent(true, "F", false, game)
            task.wait(LucifeusHub.SkillDelay)
            game:GetService("VirtualInputManager"):SendKeyEvent(false, "F", false, game)
        end
    end)
end

function getChest(chestName)
    for _, chest in ipairs(Workspace:GetChildren()) do
        if chest.Name == "Chest" or chest.Name == "Chest1" or chest.Name == "Chest2" or chest.Name == "Chest3" then
            if chestName == "All Chest" or chest.Name:lower():find(chestName:lower()) then
                if chest:FindFirstChild("HumanoidRootPart") then
                    return chest
                end
            end
        end
    end
    return nil
end

function getBoss(bossName)
    for _, boss in ipairs(Workspace:GetChildren()) do
        if boss:FindFirstChild("Humanoid") and boss.Humanoid.Health > 0 and boss:FindFirstChild("HumanoidRootPart") then
            if boss.Name:lower():find(bossName:lower()) then
                return boss
            end
        end
    end
    return nil
end

function getMaterial(materialName)
    for _, material in ipairs(Workspace:GetChildren()) do
        if material.Name == materialName and material:IsA("Part") then
            return material
        end
    end
    return nil
end

function autoFarm()
    while LucifeusHub.AutoFarm and task.wait() do
        if not Character or not HumanoidRootPart or Humanoid.Health <= 0 then
            Character = Player.Character or Player.CharacterAdded:Wait()
            HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")
            Humanoid = Character:WaitForChild("Humanoid")
        end
        
        local closestNPC = getClosestNPC()
        
        if closestNPC then
            bringNPC(closestNPC)
            attackNPC(closestNPC)
            useSkills()
        else
            -- Tìm NPC mới nếu không có NPC nào trong phạm vi
            pcall(function()
                Humanoid:MoveTo(HumanoidRootPart.Position + Vector3.new(math.random(-20, 20), 0, math.random(-20, 20)))
            end)
        end
    end
end

function autoQuest()
    while LucifeusHub.AutoQuest and task.wait(5) do
        -- Tự động nhận quest nếu chưa có
        pcall(function()
            if not game:GetService("Players").LocalPlayer.PlayerGui.Main.Quest.Visible then
                game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("StartQuest", LucifeusHub.SelectedMonster, 1)
            end
        end)
    end
end

function autoSell()
    while LucifeusHub.AutoSell and task.wait(60) do
        -- Tự động bán fruits khi đầy
        pcall(function()
            game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("SellAllFruits")
        end)
    end
end

function autoChest()
    while LucifeusHub.AutoChest and task.wait() do
        local chest = getChest(LucifeusHub.SelectedChest)
        if chest then
            pcall(function()
                HumanoidRootPart.CFrame = chest.HumanoidRootPart.CFrame
                firetouchinterest(HumanoidRootPart, chest, 0)
                firetouchinterest(HumanoidRootPart, chest, 1)
            end)
        end
    end
end

function autoBoss()
    while LucifeusHub.AutoBoss and task.wait() do
        local boss = getBoss(LucifeusHub.SelectedBoss)
        if boss then
            bringNPC(boss)
            attackNPC(boss)
            useSkills()
        end
    end
end

function autoMaterial()
    while LucifeusHub.AutoMaterial and task.wait() do
        local material = getMaterial(LucifeusHub.SelectedMaterial)
        if material then
            pcall(function()
                HumanoidRootPart.CFrame = material.CFrame
            end)
        end
    end
end

function autoStats()
    while LucifeusHub.AutoStats and task.wait(1) do
        pcall(function()
            if LucifeusHub.Melee then
                game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("AddPoint", "Melee", 1)
            end
            if LucifeusHub.Defense then
                game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("AddPoint", "Defense", 1)
            end
            if LucifeusHub.Sword then
                game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("AddPoint", "Sword", 1)
            end
            if LucifeusHub.Gun then
                game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("AddPoint", "Gun", 1)
            end
            if LucifeusHub.DemonFruit then
                game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("AddPoint", "Demon Fruit", 1)
            end
        end)
    end
end

function autoRaceV4()
    while LucifeusHub.AutoRaceV4 and task.wait(5) do
        pcall(function()
            -- Tự động thực hiện nhiệm vụ Race V4
            local race = Player.Data.Race.Value
            if race == "Human" or race == "Skypian" or race == "Fishman" or race == "Cyborg" then
                -- Kiểm tra và thực hiện nhiệm vụ nâng cấp Race V4
                game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("Awakener", "Check")
                game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("Awakener", "Awaken")
            end
        end)
    end
end

function hopServer()
    local servers = game:GetService("HttpService"):JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Desc&limit=100"))
    for _, server in ipairs(servers.data) do
        if server.playing < server.maxPlayers and server.id ~= game.JobId then
            TeleportService:TeleportToPlaceInstance(game.PlaceId, server.id, Player)
            break
        end
    end
end

function sendWebhook(message)
    if LucifeusHub.WebhookEnabled and LucifeusHub.Webhook ~= "" then
        pcall(function()
            local data = {
                ["content"] = message,
                ["embeds"] = {{
                    ["title"] = "LucifeusHub Notification",
                    ["description"] = message,
                    ["type"] = "rich",
                    ["color"] = tonumber(0x7269da),
                    ["footer"] = {
                        ["text"] = "LucifeusHub VIP Edition"
                    }
                }}
            }
            
            local request = (syn and syn.request) or (http and http.request) or http_request
            if request then
                request({
                    Url = LucifeusHub.Webhook,
                    Method = "POST",
                    Headers = {
                        ["Content-Type"] = "application/json"
                    },
                    Body = game:GetService("HttpService"):JSONEncode(data)
                })
            end
        end)
    end
end

-- Tạo giao diện
local FarmTab = Window:NewTab("Auto Farm")
local FarmSection = FarmTab:NewSection("Cài đặt Auto Farm")

FarmSection:NewToggle("Bật/Tắt Auto Farm", "Tự động farm quái vật", function(value)
    LucifeusHub.AutoFarm = value
    if value then
        spawn(autoFarm)
        sendWebhook("Auto Farm enabled")
    end
end)

FarmSection:NewToggle("Bật/Tắt Auto Quest", "Tự động nhận quest", function(value)
    LucifeusHub.AutoQuest = value
    if value then
        spawn(autoQuest)
        sendWebhook("Auto Quest enabled")
    end
end)

FarmSection:NewDropdown("Chọn quái vật", "Chọn quái vật để farm", {"Bandit", "Monkey", "Gorilla", "Pirate", "Brute", "Marine", "Snow Bandit", "Snowman", "Chief Petty Officer", "Sky Bandit", "Dark Master", "Prisoner", "Dangerous Prisoner", "Toga Warrior", "Gladiator", "Military Soldier", "Military Spy", "Fishman Warrior", "Fishman Commando", "God's Guard", "Shanda", "Royal Squad", "Royal Soldier", "Galley Pirate", "Galley Captain"}, function(value)
    LucifeusHub.SelectedMonster = value
    saveSettings()
end)

FarmSection:NewSlider("Bán kính farm", "Điều chỉnh bán kính tìm quái", 100, 10, function(value)
    LucifeusHub.FarmRadius = value
    saveSettings()
end)

local BossTab = Window:NewTab("Boss Farm")
local BossSection = BossTab:NewSection("Cài đặt Boss Farm")

BossSection:NewToggle("Bật/Tắt Auto Boss", "Tự động farm boss", function(value)
    LucifeusHub.AutoBoss = value
    if value then
        spawn(autoBoss)
        sendWebhook("Auto Boss enabled")
    end
end)

BossSection:NewDropdown("Chọn Boss", "Chọn boss để farm", BossList, function(value)
    LucifeusHub.SelectedBoss = value
    saveSettings()
end)

local MaterialTab = Window:NewTab("Materials & Chests")
local MaterialSection = MaterialTab:NewSection("Cài đặt Materials & Chests")

MaterialSection:NewToggle("Bật/Tắt Auto Material", "Tự động farm material", function(value)
    LucifeusHub.AutoMaterial = value
    if value then
        spawn(autoMaterial)
        sendWebhook("Auto Material enabled")
    end
end)

MaterialSection:NewDropdown("Chọn Material", "Chọn material để farm", MaterialList, function(value)
    LucifeusHub.SelectedMaterial = value
    saveSettings()
end)

MaterialSection:NewToggle("Bật/Tắt Auto Chest", "Tự động mở chest", function(value)
    LucifeusHub.AutoChest = value
    if value then
        spawn(autoChest)
        sendWebhook("Auto Chest enabled")
    end
end)

MaterialSection:NewDropdown("Chọn Chest", "Chọn loại chest", ChestList, function(value)
    LucifeusHub.SelectedChest = value
    saveSettings()
end)

local StatsTab = Window:NewTab("Auto Stats")
local StatsSection = StatsTab:NewSection("Cài đặt Auto Stats")

StatsSection:NewToggle("Bật/Tắt Auto Stats", "Tự động cộng điểm", function(value)
    LucifeusHub.AutoStats = value
    if value then
        spawn(autoStats)
        sendWebhook("Auto Stats enabled")
    end
end)

StatsSection:NewToggle("Melee", "Tự động cộng điểm Melee", function(value)
    LucifeusHub.Melee = value
    saveSettings()
end)

StatsSection:NewToggle("Defense", "Tự động cộng điểm Defense", function(value)
    LucifeusHub.Defense = value
    saveSettings()
end)

StatsSection:NewToggle("Sword", "Tự động cộng điểm Sword", function(value)
    LucifeusHub.Sword = value
    saveSettings()
end)

StatsSection:NewToggle("Gun", "Tự động cộng điểm Gun", function(value)
    LucifeusHub.Gun = value
    saveSettings()
end)

StatsSection:NewToggle("Demon Fruit", "Tự động cộng điểm Demon Fruit", function(value)
    LucifeusHub.DemonFruit = value
    saveSettings()
end)

local SkillsTab = Window:NewTab("Auto Skills")
local SkillsSection = SkillsTab:NewSection("Cài đặt Auto Skills")

SkillsSection:NewToggle("Bật/Tắt Auto Skill", "Tự động sử dụng skill", function(value)
    LucifeusHub.AutoSkill = value
    saveSettings()
end)

SkillsSection:NewToggle("Skill Z", "Tự động sử dụng skill Z", function(value)
    LucifeusHub.SkillZ = value
    saveSettings()
end)

SkillsSection:NewToggle("Skill X", "Tự động sử dụng skill X", function(value)
    LucifeusHub.SkillX = value
    saveSettings()
end)

SkillsSection:NewToggle("Skill C", "Tự động sử dụng skill C", function(value)
    LucifeusHub.SkillC = value
    saveSettings()
end)

SkillsSection:NewToggle("Skill V", "Tự động sử dụng skill V", function(value)
    LucifeusHub.SkillV = value
    saveSettings()
end)

SkillsSection:NewToggle("Skill F", "Tự động sử dụng skill F", function(value)
    LucifeusHub.SkillF = value
    saveSettings()
end)

SkillsSection:NewSlider("Độ trễ skill", "Điều chỉnh độ trễ giữa các skill", 5, 0.1, function(value)
    LucifeusHub.SkillDelay = value
    saveSettings()
end)

local RaceTab = Window:NewTab("Race V4")
local RaceSection = RaceTab:NewSection("Cài đặt Auto Race V4")

RaceSection:NewToggle("Bật/Tắt Auto Race V4", "Tự động làm nhi