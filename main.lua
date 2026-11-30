-- =========================================================================
-- БЛОК 1: СЕРВИСЫ И ЗАЩИТА ДЛЯ НОЧНОГО ФАРМА (ANTI-AFK)
-- =========================================================================
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = game:GetService("VirtualInputManager")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

LocalPlayer.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

if CoreGui:FindFirstChild("BFNightHub") then
    CoreGui.BFNightHub:Destroy()
end

_G.AutoFarm = false
_G.AutoQuest = true
_G.ChestFarm = false
_G.FarmHeight = 9.5 -- Опустили ниже, чтобы удары точно доставали до мобов
_G.TweenSpeed = 280

-- =========================================================================
-- БЛОК 2: ИНТЕРФЕЙС (МЕНЮШКА ДЛЯ BLOX FRUITS)
-- =========================================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BFNightHub"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false

local MainFrame = Instance.new("Frame")
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
MainFrame.Position = UDim2.new(0.5, -170, 0.5, -135)
MainFrame.Size = UDim2.new(0, 340, 0, 270)
MainFrame.ClipsDescendants = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(255, 140, 0) -- Оранжевая обводка
Stroke.Thickness = 1.5
Stroke.Parent = MainFrame

local TopBar = Instance.new("Frame")
TopBar.Parent = MainFrame
TopBar.BackgroundColor3 = Color3.fromRGB(26, 28, 36)
TopBar.Size = UDim2.new(1, 0, 0, 36)
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel")
Title.Parent = TopBar
Title.BackgroundTransparency = 1
Title.Position = UDim2.new(0, 14, 0, 0)
Title.Size = UDim2.new(0.7, 0, 1, 0)
Title.Font = Enum.Font.GothamBold
Title.Text = "🍎 BLOX FRUITS NIGHT FARM"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left

local MinBtn = Instance.new("TextButton")
MinBtn.Parent = TopBar
MinBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
MinBtn.Position = UDim2.new(1, -64, 0.5, -11)
MinBtn.Size = UDim2.new(0, 24, 0, 22)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
MinBtn.TextSize = 12
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Parent = TopBar
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 55, 65)
CloseBtn.Position = UDim2.new(1, -34, 0.5, -11)
CloseBtn.Size = UDim2.new(0, 24, 0, 22)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 12
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

local Container = Instance.new("Frame")
Container.Parent = MainFrame
Container.BackgroundTransparency = 1
Container.Position = UDim2.new(0, 12, 0, 44)
Container.Size = UDim2.new(1, -24, 1, -52)

local UIList = Instance.new("UIListLayout")
UIList.Parent = Container
UIList.Padding = UDim.new(0, 8)

-- Перетаскивание окна
local dragging, dragStart, startPos
TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    local targetSize = minimized and UDim2.new(0, 340, 0, 36) or UDim2.new(0, 340, 0, 270)
    TweenService:Create(MainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {Size = targetSize}):Play()
end)

local function AddToggle(text, defaultState, callback)
    local state = defaultState
    local Btn = Instance.new("TextButton")
    Btn.Parent = Container
    Btn.BackgroundColor3 = Color3.fromRGB(30, 32, 42)
    Btn.Size = UDim2.new(1, 0, 0, 38)
    Btn.Text = ""
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 8)

    local Label = Instance.new("TextLabel")
    Label.Parent = Btn
    Label.BackgroundTransparency = 1
    Label.Position = UDim2.new(0, 12, 0, 0)
    Label.Size = UDim2.new(0.75, 0, 1, 0)
    Label.Font = Enum.Font.GothamSemibold
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(240, 240, 240)
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left

    local Ind = Instance.new("Frame")
    Ind.Parent = Btn
    Ind.BackgroundColor3 = state and Color3.fromRGB(255, 140, 0) or Color3.fromRGB(60, 60, 75)
    Ind.Position = UDim2.new(1, -48, 0.5, -10)
    Ind.Size = UDim2.new(0, 38, 0, 20)
    Instance.new("UICorner", Ind).CornerRadius = UDim.new(1, 0)

    local Dot = Instance.new("Frame")
    Dot.Parent = Ind
    Dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Dot.Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
    Dot.Size = UDim2.new(0, 14, 0, 14)
    Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)

    Btn.MouseButton1Click:Connect(function()
        state = not state
        local c = state and Color3.fromRGB(255, 140, 0) or Color3.fromRGB(60, 60, 75)
        local p = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
        TweenService:Create(Ind, TweenInfo.new(0.2), {BackgroundColor3 = c}):Play()
        TweenService:Create(Dot, TweenInfo.new(0.2), {Position = p}):Play()
        callback(state)
    end)
end

-- =========================================================================
-- БЛОК 3: БАЗА КВЕСТОВ ПЕРВОГО МОРЯ (МОЖНО ДОПОЛНЯТЬ СВОИМИ)
-- =========================================================================
local QuestsFirstSea = {
    {MinLvl = 1,   MaxLvl = 9,   Mob = "Bandit",         QuestName = "BanditQuest1",  QuestLvl = 1, QuestPos = CFrame.new(1059, 15, 1550)},
    {MinLvl = 10,  MaxLvl = 14,  Mob = "Monkey",         QuestName = "JungleQuest",   QuestLvl = 1, QuestPos = CFrame.new(-1598, 35, 153)},
    {MinLvl = 15,  MaxLvl = 29,  Mob = "Gorilla",        QuestName = "JungleQuest",   QuestLvl = 2, QuestPos = CFrame.new(-1598, 35, 153)},
    {MinLvl = 30,  MaxLvl = 39,  Mob = "Pirate",         QuestName = "BuggyQuest1",   QuestLvl = 1, QuestPos = CFrame.new(-1141, 4, 3831)},
    {MinLvl = 40,  MaxLvl = 59,  Mob = "Brute",          QuestName = "BuggyQuest1",   QuestLvl = 2, QuestPos = CFrame.new(-1141, 4, 3831)},
    {MinLvl = 60,  MaxLvl = 74,  Mob = "Desert Bandit",  QuestName = "DesertQuest",   QuestLvl = 1, QuestPos = CFrame.new(894, 6, 4392)},
    {MinLvl = 75,  MaxLvl = 89,  Mob = "Desert Officer", QuestName = "DesertQuest",   QuestLvl = 2, QuestPos = CFrame.new(894, 6, 4392)},
    {MinLvl = 90,  MaxLvl = 99,  Mob = "Snow Bandit",    QuestName = "SnowQuest",     QuestLvl = 1, QuestPos = CFrame.new(1389, 88, -1298)},
    {MinLvl = 100, MaxLvl = 119, Mob = "Snowman",        QuestName = "SnowQuest",     QuestLvl = 2, QuestPos = CFrame.new(1389, 88, -1298)},
    {MinLvl = 120, MaxLvl = 149, Mob = "Chief Petty Officer", QuestName = "MarineQuest2", QuestLvl = 1, QuestPos = CFrame.new(-5039, 27, 4324)},
    {MinLvl = 150, MaxLvl = 174, Mob = "Sky Bandit",     QuestName = "SkyQuest",      QuestLvl = 1, QuestPos = CFrame.new(-4839, 717, -2619)},
    {MinLvl = 175, MaxLvl = 189, Mob = "Dark Master",    QuestName = "SkyQuest",      QuestLvl = 2, QuestPos = CFrame.new(-4839, 717, -2619)},
    {MinLvl = 190, MaxLvl = 209, Mob = "Prisoner",       QuestName = "PrisonerQuest", QuestLvl = 1, QuestPos = CFrame.new(5308, 1, 475)},
    {MinLvl = 210, MaxLvl = 249, Mob = "Dangerous Prisoner", QuestName = "PrisonerQuest", QuestLvl = 2, QuestPos = CFrame.new(5308, 1, 475)},
    {MinLvl = 250, MaxLvl = 274, Mob = "Toga Warrior",   QuestName = "ColosseumQuest",QuestLvl = 1, QuestPos = CFrame.new(-1580, 6, -2986)},
    {MinLvl = 275, MaxLvl = 299, Mob = "Gladiator",      QuestName = "ColosseumQuest",QuestLvl = 2, QuestPos = CFrame.new(-1580, 6, -2986)},
    {MinLvl = 300, MaxLvl = 324, Mob = "Military Soldier", QuestName = "MagmaQuest",  QuestLvl = 1, QuestPos = CFrame.new(-5313, 12, 8515)},
    {MinLvl = 325, MaxLvl = 374, Mob = "Military Spy",   QuestName = "MagmaQuest",    QuestLvl = 2, QuestPos = CFrame.new(-5313, 12, 8515)},
    {MinLvl = 375, MaxLvl = 399, Mob = "Fishman Warrior",QuestName = "FishmanQuest",  QuestLvl = 1, QuestPos = CFrame.new(61122, 18, 1569)},
    {MinLvl = 400, MaxLvl = 449, Mob = "Fishman Commando", QuestName = "FishmanQuest", QuestLvl = 2, QuestPos = CFrame.new(61122, 18, 1569)},
    {MinLvl = 450, MaxLvl = 474, Mob = "God's Guard",    QuestName = "SkyExp1Quest",  QuestLvl = 1, QuestPos = CFrame.new(-4721, 843, -1949)},
    {MinLvl = 475, MaxLvl = 524, Mob = "Shanda",         QuestName = "SkyExp1Quest",  QuestLvl = 2, QuestPos = CFrame.new(-7859, 5544, -381)},
    {MinLvl = 525, MaxLvl = 549, Mob = "Royal Squad",    QuestName = "SkyExp2Quest",  QuestLvl = 1, QuestPos = CFrame.new(-7906, 5634, -1411)},
    {MinLvl = 550, MaxLvl = 624, Mob = "Royal Soldier",  QuestName = "SkyExp2Quest",  QuestLvl = 2, QuestPos = CFrame.new(-7906, 5634, -1411)},
    {MinLvl = 625, MaxLvl = 649, Mob = "Galley Pirate",  QuestName = "FountainQuest", QuestLvl = 1, QuestPos = CFrame.new(5259, 37, 4050)},
    {MinLvl = 650, MaxLvl = 700, Mob = "Galley Captain", QuestName = "FountainQuest", QuestLvl = 2, QuestPos = CFrame.new(5259, 37, 4050)},
}

local function GetCurrentQuestData()
    local lvl = LocalPlayer.Data.Level.Value
    for _, q in ipairs(QuestsFirstSea) do
        if lvl >= q.MinLvl and lvl <= q.MaxLvl then
            return q
        end
    end
    return QuestsFirstSea[#QuestsFirstSea]
end

-- =========================================================================
-- БЛОК 4: ФУНКЦИИ ПОЛЁТА (TWEEN) И NOCLIP
-- =========================================================================
local ActiveTween = nil

local function FlyTo(targetCFrame)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local distance = (root.Position - targetCFrame.Position).Magnitude
    if distance < 30 then
        root.CFrame = targetCFrame
        return
    end

    local duration = distance / _G.TweenSpeed
    if ActiveTween then ActiveTween:Cancel() end
    ActiveTween = TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = targetCFrame})
    ActiveTween:Play()
end

RunService.Stepped:Connect(function()
    if (_G.AutoFarm or _G.ChestFarm) and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
        local root = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if root and not root:FindFirstChild("BFBodyVel") then
            local bv = Instance.new("BodyVelocity")
            bv.Name = "BFBodyVel"
            bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            bv.Velocity = Vector3.zero
            bv.Parent = root
        end
    else
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if root and root:FindFirstChild("BFBodyVel") then
            root.BFBodyVel:Destroy()
        end
    end
end)

-- =========================================================================
-- БЛОК 5: ИСПРАВЛЕННЫЙ АВТОФАРМ (КВЕСТЫ + СЕТЕВЫЕ УДАРЫ REGISTERHIT)
-- =========================================================================
local Net = ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Net")
local RegisterAttack = Net and Net:FindFirstChild("RE/RegisterAttack")
local RegisterHit = Net and Net:FindFirstChild("RE/RegisterHit")

local function AttackMob(targetMob)
    local char = LocalPlayer.Character
    if not char or not targetMob then return end

    -- Авто-включение Воли Вооружения (Buso Haki)
    if not char:FindFirstChild("HasBuso") then
        pcall(function()
            ReplicatedStorage.Remotes.CommF_:InvokeServer("Buso")
        end)
    end

    -- Берём первое доступное оружие (Combat / Меч)
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then
        tool = LocalPlayer.Backpack:FindFirstChildOfClass("Tool")
        if tool and char:FindFirstChild("Humanoid") then
            char.Humanoid:EquipTool(tool)
        end
    end

    -- Основной удар через сетевые события Blox Fruits
    local targetPart = targetMob:FindFirstChild("Head") or targetMob:FindFirstChild("HumanoidRootPart")
    if RegisterAttack and RegisterHit and targetPart then
        pcall(function()
            RegisterAttack:FireServer(0)
            RegisterHit:FireServer(targetPart, {})
        end)
    end

    -- Резервный клик для визуальной анимации взмаха
    if tool then
        tool:Activate()
    end
end

local function IsQuestActive(mobName)
    local mainGui = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("Main")
    local questFrame = mainGui and mainGui:FindFirstChild("Quest")
    if not questFrame or not questFrame.Visible then
        return false
    end
    local container = questFrame:FindFirstChild("Container")
    local title = container and container:FindFirstChild("QuestTitle") and container.QuestTitle:FindFirstChild("Title")
    if title and string.find(title.Text, mobName) then
        return true
    end
    return questFrame.Visible
end

-- 1. Цикл автофарма мобов и квестов
task.spawn(function()
    while task.wait(0.12) do
        if _G.AutoFarm then
            local ok, err = pcall(function()
                local qData = GetCurrentQuestData()
                local char = LocalPlayer.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                if not root then return end

                -- ШАГ 1: БЕРЁМ КВЕСТ, ЕСЛИ ОН НЕ ВЗЯТ
                if _G.AutoQuest and not IsQuestActive(qData.Mob) then
                    local distToQuest = (root.Position - qData.QuestPos.Position).Magnitude
                    if distToQuest > 12 then
                        FlyTo(qData.QuestPos)
                    else
                        if ActiveTween then ActiveTween:Cancel() end
                        root.CFrame = qData.QuestPos
                        task.wait(0.2)
                        ReplicatedStorage.Remotes.CommF_:InvokeServer("StartQuest", qData.QuestName, qData.QuestLvl)
                        task.wait(0.8)
                    end
                else
                    -- ШАГ 2: ИЩЕМ БЛИЖАЙШЕГО ЖИВОГО МОБА И БЬЁМ
                    local targetMob = nil
                    local shortestDist = math.huge

                    for _, enemy in ipairs(workspace.Enemies:GetChildren()) do
                        if string.find(enemy.Name, qData.Mob) and enemy:FindFirstChild("Humanoid") and enemy.Humanoid.Health > 0 and enemy:FindFirstChild("HumanoidRootPart") then
                            local d = (root.Position - enemy.HumanoidRootPart.Position).Magnitude
                            if d < shortestDist then
                                shortestDist = d
                                targetMob = enemy
                            end
                        end
                    end

                    if targetMob then
                        local abovePos = CFrame.new(targetMob.HumanoidRootPart.Position + Vector3.new(0, _G.FarmHeight, 0)) * CFrame.Angles(math.rad(-90), 0, 0)
                        local distToMob = (root.Position - abovePos.Position).Magnitude

                        if distToMob > 25 then
                            FlyTo(abovePos)
                        else
                            if ActiveTween then ActiveTween:Cancel() end
                            root.CFrame = abovePos
                            AttackMob(targetMob)
                        end
                    else
                        local waitPos = qData.QuestPos * CFrame.new(0, 30, 0)
                        if (root.Position - waitPos.Position).Magnitude > 20 then
                            FlyTo(waitPos)
                        end
                    end
                end
            end)

            if not ok then
                warn("Ошибка автофарма: " .. tostring(err))
            end
        end
    end
end)

-- 2. Цикл автофарма сундуков
task.spawn(function()
    while task.wait(0.25) do
        if _G.ChestFarm and not _G.AutoFarm then
            pcall(function()
                local closestChest = nil
                local shortestDist = math.huge
                local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not root then return end

                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA("BasePart") and string.find(obj.Name, "Chest") and obj:FindFirstChild("TouchInterest") then
                        local dist = (obj.Position - root.Position).Magnitude
                        if dist < shortestDist then
                            shortestDist = dist
                            closestChest = obj
                        end
                    end
                end

                if closestChest then
                    FlyTo(closestChest.CFrame)
                end
            end)
        end
    end
end)


-- =========================================================================
-- БЛОК 6: КНОПКИ В МЕНЮ
-- =========================================================================
AddToggle("Автофарм (Квесты + Мобы)", false, function(v)
    _G.AutoFarm = v
    if not v and ActiveTween then ActiveTween:Cancel() end
end)

AddToggle("Брать квесты автоматически", true, function(v)
    _G.AutoQuest = v
end)

AddToggle("Фарм сундуков (Chest Farm)", false, function(v)
    _G.ChestFarm = v
    if not v and ActiveTween then ActiveTween:Cancel() end
end)

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Parent = Container
StatusLabel.BackgroundTransparency = 1
StatusLabel.Size = UDim2.new(1, 0, 0, 24)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.Text = "Anti-AFK: Активен | Высота фарма: 9.5"
StatusLabel.TextColor3 = Color3.fromRGB(120, 220, 140)
StatusLabel.TextSize = 12

CloseBtn.MouseButton1Click:Connect(function()
    _G.AutoFarm = false
    _G.ChestFarm = false
    if ActiveTween then ActiveTween:Cancel() end
    ScreenGui:Destroy()
end)

