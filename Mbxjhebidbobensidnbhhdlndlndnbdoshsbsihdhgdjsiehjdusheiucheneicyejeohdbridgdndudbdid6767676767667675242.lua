-- ============================================
-- 🔥 RB MENU + ESP + ФУНКЦИИ (Вкл/Выкл)
-- Управление: E - открыть/закрыть меню
-- ============================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

-- ===== НАСТРОЙКИ (можно включать/выключать) =====
local Settings = {
    ESP = true,
    Wallhack = true,      -- Видеть сквозь стены
    NameTags = true,      -- Имена над головами
    Tracers = false,      -- Линии к игрокам
    Boxes = true,         -- Рамки вокруг игроков
    Distance = true,      -- Показывать расстояние
    HealthBar = false,    -- Полоска здоровья
}

local MenuOpen = false

-- ===== СОЗДАНИЕ GUI =====
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = LocalPlayer.PlayerGui
ScreenGui.ResetOnSpawn = false

local MenuFrame = Instance.new("Frame")
MenuFrame.Size = UDim2.new(0, 350, 0, 500)
MenuFrame.Position = UDim2.new(0.5, -175, 0.5, -250)
MenuFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
MenuFrame.BackgroundTransparency = 0.08
MenuFrame.BorderSizePixel = 2
MenuFrame.BorderColor3 = Color3.fromRGB(200, 100, 255)
MenuFrame.Active = true
MenuFrame.Draggable = true
MenuFrame.Visible = false
MenuFrame.Parent = ScreenGui

-- Заголовок
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 50)
Title.Position = UDim2.new(0, 0, 0, 0)
Title.BackgroundColor3 = Color3.fromRGB(60, 30, 100)
Title.Text = "🎯 RB MENU v2.0"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = MenuFrame

-- Функция создания кнопки-переключателя
local function CreateToggle(parent, yPos, text, settingKey)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.85, 0, 0, 35)
    btn.Position = UDim2.new(0.075, 0, yPos, 0)
    btn.BackgroundColor3 = Settings[settingKey] and Color3.fromRGB(60, 200, 60) or Color3.fromRGB(200, 60, 60)
    btn.Text = (Settings[settingKey] and "🟢 " or "🔴 ") .. text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextScaled = true
    btn.Font = Enum.Font.Gotham
    btn.Parent = parent
    
    btn.MouseButton1Click:Connect(function()
        Settings[settingKey] = not Settings[settingKey]
        btn.BackgroundColor3 = Settings[settingKey] and Color3.fromRGB(60, 200, 60) or Color3.fromRGB(200, 60, 60)
        btn.Text = (Settings[settingKey] and "🟢 " or "🔴 ") .. text
        UpdateAllESP()
    end)
    
    return btn
end

-- Создаём кнопки
CreateToggle(MenuFrame, 0.14, "ESP (Вкл/Выкл)", "ESP")
CreateToggle(MenuFrame, 0.24, "Wallhack (Сквозь стены)", "Wallhack")
CreateToggle(MenuFrame, 0.34, "NameTags (Имена)", "NameTags")
CreateToggle(MenuFrame, 0.44, "Boxes (Рамки)", "Boxes")
CreateToggle(MenuFrame, 0.54, "Tracers (Линии)", "Tracers")
CreateToggle(MenuFrame, 0.64, "Distance (Расстояние)", "Distance")
CreateToggle(MenuFrame, 0.74, "HealthBar (Здоровье)", "HealthBar")

-- Информация
local InfoLabel = Instance.new("TextLabel")
InfoLabel.Size = UDim2.new(0.9, 0, 0, 25)
InfoLabel.Position = UDim2.new(0.05, 0, 0.86, 0)
InfoLabel.BackgroundTransparency = 1
InfoLabel.Text = "👥 Игроков: 0 | Нажми E"
InfoLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
InfoLabel.TextScaled = true
InfoLabel.Font = Enum.Font.Gotham
InfoLabel.Parent = MenuFrame

-- Кнопка закрытия
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0.3, 0, 0, 35)
CloseBtn.Position = UDim2.new(0.35, 0, 0.92, 0)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
CloseBtn.Text = "✕ ЗАКРЫТЬ"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextScaled = true
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = MenuFrame

CloseBtn.MouseButton1Click:Connect(function()
    MenuOpen = false
    MenuFrame.Visible = false
end)

-- ===== ОПРЕДЕЛЕНИЕ УБИЙЦЫ =====
local function IsKiller(player)
    if player == LocalPlayer then return false end
    
    local nameLower = string.lower(player.Name .. " " .. (player.DisplayName or ""))
    if string.find(nameLower, "killer") or string.find(nameLower, "murder") or 
       string.find(nameLower, "убийц") or string.find(nameLower, "маньяк") then
        return true
    end
    
    if player.Team then
        local teamName = string.lower(player.Team.Name)
        if string.find(teamName, "killer") or string.find(teamName, "murder") or 
           string.find(teamName, "убийц") or string.find(teamName, "зл") then
            return true
        end
    end
    
    if player:FindFirstChild("Killer") or player:FindFirstChild("Murderer") or 
       player:FindFirstChild("IsKiller") then
        return true
    end
    
    local char = player.Character
    if char then
        for _, child in pairs(char:GetChildren()) do
            if child:IsA("Tool") then
                local name = string.lower(child.Name)
                if string.find(name, "knife") or string.find(name, "sword") or 
                   string.find(name, "gun") or string.find(name, "weapon") or
                   string.find(name, "нож") or string.find(name, "меч") then
                    return true
                end
            end
        end
    end
    
    return false
end

-- ===== ESP СИСТЕМА =====
local ESPObjects = {}
local Connections = {}

local function CreateESP(player)
    if player == LocalPlayer then return end
    if ESPObjects[player] then 
        ESPObjects[player]:Destroy()
        ESPObjects[player] = nil
    end
    
    local char = player.Character
    if not char then return end
    
    local isKiller = IsKiller(player)
    local color = isKiller and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(0, 255, 0)
    
    -- Highlight (подсветка)
    local highlight = Instance.new("Highlight")
    highlight.Parent = char
    highlight.FillColor = color
    highlight.FillTransparency = Settings.Wallhack and 0.3 or 0.7
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Settings.Wallhack and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
    highlight.Enabled = Settings.ESP
    
    -- Биллборд с именем
    local billboard = Instance.new("BillboardGui")
    billboard.Size = UDim2.new(0, 200, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = char:FindFirstChild("Head") or char
    billboard.Enabled = Settings.NameTags
    
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 1, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = player.Name .. (isKiller and " 🔪" or " 🏃")
    nameLabel.TextColor3 = isKiller and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(50, 255, 50)
    nameLabel.TextScaled = true
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextStrokeTransparency = 0.3
    nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    nameLabel.Parent = billboard
    
    -- Полоска здоровья
    local healthBar = Instance.new("Frame")
    healthBar.Size = UDim2.new(1, 0, 0, 6)
    healthBar.Position = UDim2.new(0, 0, 1, 2)
    healthBar.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
    healthBar.BorderSizePixel = 0
    healthBar.Parent = billboard
    healthBar.Visible = Settings.HealthBar
    
    local healthBg = Instance.new("Frame")
    healthBg.Size = UDim2.new(1, 0, 0, 6)
    healthBg.Position = UDim2.new(0, 0, 1, 2)
    healthBg.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    healthBg.BorderSizePixel = 0
    healthBg.Parent = billboard
    healthBg.Visible = Settings.HealthBar
    healthBg.ZIndex = 0
    healthBar.ZIndex = 1
    
    ESPObjects[player] = {
        Highlight = highlight,
        Billboard = billboard,
        NameLabel = nameLabel,
        HealthBar = healthBar,
        HealthBg = healthBg,
        Color = color,
        IsKiller = isKiller
    }
    
    -- Обновление здоровья
    local conn
    conn = RunService.Heartbeat:Connect(function()
        if not ESPObjects[player] then 
            conn:Disconnect()
            return 
        end
        if Settings.HealthBar and char:FindFirstChild("Humanoid") then
            local hp = char.Humanoid.Health / char.Humanoid.MaxHealth
            healthBar.Size = UDim2.new(hp, 0, 0, 6)
            healthBar.BackgroundColor3 = hp > 0.5 and Color3.fromRGB(0, 200, 0) or 
                                         hp > 0.25 and Color3.fromRGB(200, 200, 0) or 
                                         Color3.fromRGB(200, 0, 0)
            healthBar.Visible = true
            healthBg.Visible = true
        else
            healthBar.Visible = false
            healthBg.Visible = false
        end
    end)
    table.insert(Connections, conn)
end

local function UpdateESPColor(player)
    local data = ESPObjects[player]
    if not data then return end
    
    local isKiller = IsKiller(player)
    local color = isKiller and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(0, 255, 0)
    
    data.Highlight.FillColor = color
    data.Highlight.DepthMode = Settings.Wallhack and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
    data.Highlight.Enabled = Settings.ESP
    data.Billboard.Enabled = Settings.NameTags
    data.HealthBar.Visible = Settings.HealthBar
    data.HealthBg.Visible = Settings.HealthBar
    data.NameLabel.TextColor3 = isKiller and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(50, 255, 50)
    data.NameLabel.Text = player.Name .. (isKiller and " 🔪" or " 🏃")
    data.IsKiller = isKiller
    data.Color = color
end

local function UpdateAllESP()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            if ESPObjects[player] then
                UpdateESPColor(player)
            else
                CreateESP(player)
            end
        end
    end
end

-- Очистка
local function CleanupESP(player)
    if ESPObjects[player] then
        ESPObjects[player].Highlight:Destroy()
        ESPObjects[player].Billboard:Destroy()
        ESPObjects[player] = nil
    end
end

-- События
Players.PlayerRemoving:Connect(CleanupESP)

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        task.wait(0.3)
        CleanupESP(player)
        CreateESP(player)
    end)
    task.wait(0.3)
    CreateESP(player)
end)

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            CleanupESP(player)
            CreateESP(player)
        end
    end
end)

-- Обновление
RunService.Heartbeat:Connect(function()
    UpdateAllESP()
    local count = #Players:GetPlayers() - 1
    InfoLabel.Text = "👥 Игроков: " .. count .. " | Нажми E"
end)

-- Инициализация
task.wait(1)
for _, player in pairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        CreateESP(player)
    end
end

-- ===== УПРАВЛЕНИЕ (E - открыть/закрыть) =====
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.E then
        MenuOpen = not MenuOpen
        MenuFrame.Visible = MenuOpen
    end
end)

-- Уведомление
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "✅ RB MENU v2.0",
    Text = "Нажми E для меню | Зелёный - выживший | Красный - убийца",
    Duration = 4
})

print("✅ RB MENU v2.0 загружен! Нажми E для меню.")
