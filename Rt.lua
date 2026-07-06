--[[
    BUILDER BASE & SEEDLINGS - РАБОЧАЯ ВЕРСИЯ
    Чёткий скрипт для дюпа и строительства базы
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local Mouse = Player:GetMouse()

-- НАСТРОЙКИ
local Settings = {
    Radius = 10,
    Height = 3,
    DupeCount = 50,
    FastMode = false,
    BaseType = "Circle" -- Circle, Square, Hexagon
}

-- СОСТОЯНИЕ
local Working = {
    Building = false,
    Duping = false,
    MenuOpen = true
}

-- ============ UI ============
local GUI = Instance.new("ScreenGui")
GUI.Name = "BuilderGUI"
GUI.Parent = game.CoreGui
GUI.ResetOnSpawn = false

-- Главное окно
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Parent = GUI
Main.Size = UDim2.new(0, 400, 0, 350)
Main.Position = UDim2.new(0.5, -200, 0.5, -175)
Main.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
Main.BorderSizePixel = 2
Main.BorderColor3 = Color3.fromRGB(100, 100, 255)
Main.Visible = true
Main.Active = true
Main.Draggable = true

-- Кнопка сворачивания (иконка)
local Icon = Instance.new("TextButton")
Icon.Name = "Icon"
Icon.Parent = GUI
Icon.Size = UDim2.new(0, 50, 0, 50)
Icon.Position = UDim2.new(0, 10, 0, 10)
Icon.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
Icon.BorderSizePixel = 2
Icon.BorderColor3 = Color3.fromRGB(100, 100, 255)
Icon.Text = "🌱"
Icon.TextSize = 30
Icon.Visible = false
Icon.Draggable = true

Icon.MouseButton1Click:Connect(function()
    Main.Visible = true
    Icon.Visible = false
    Working.MenuOpen = true
end)

-- Заголовок
local Title = Instance.new("TextLabel")
Title.Parent = Main
Title.Size = UDim2.new(1, -40, 0, 35)
Title.Position = UDim2.new(0, 0, 0, 0)
Title.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
Title.Text = "🌱 BUILDER & SEEDLINGS"
Title.TextColor3 = Color3.fromRGB(255, 200, 50)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16

-- Кнопка свернуть
local Minimize = Instance.new("TextButton")
Minimize.Parent = Main
Minimize.Size = UDim2.new(0, 35, 0, 35)
Minimize.Position = UDim2.new(1, -35, 0, 0)
Minimize.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
Minimize.Text = "─"
Minimize.TextColor3 = Color3.fromRGB(255, 255, 255)
Minimize.Font = Enum.Font.GothamBold
Minimize.TextSize = 20

Minimize.MouseButton1Click:Connect(function()
    Main.Visible = false
    Icon.Visible = true
    Working.MenuOpen = false
end)

-- Кнопки вкладок
local Tabs = {}
local TabFrames = {}

for i, name in ipairs({"СТРОЙКА", "ДЮП", "НАСТРОЙКИ"}) do
    local btn = Instance.new("TextButton")
    btn.Parent = Main
    btn.Size = UDim2.new(0.33, -2, 0, 30)
    btn.Position = UDim2.new((i-1)*0.33, 0, 0, 40)
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    
    local frame = Instance.new("Frame")
    frame.Parent = Main
    frame.Size = UDim2.new(1, -10, 1, -80)
    frame.Position = UDim2.new(0, 5, 0, 75)
    frame.BackgroundTransparency = 1
    frame.Visible = (i == 1)
    
    btn.MouseButton1Click:Connect(function()
        for _, b in ipairs(Tabs) do b.BackgroundColor3 = Color3.fromRGB(45, 45, 55) end
        for _, f in ipairs(TabFrames) do f.Visible = false end
        btn.BackgroundColor3 = Color3.fromRGB(70, 70, 90)
        frame.Visible = true
    end)
    
    table.insert(Tabs, btn)
    table.insert(TabFrames, frame)
end

-- ============ ВКЛАДКА СТРОЙКИ ============
do
    local f = TabFrames[1]
    
    -- Кнопка СТРОИТЬ
    local BuildBtn = Instance.new("TextButton")
    BuildBtn.Parent = f
    BuildBtn.Size = UDim2.new(0.8, 0, 0, 40)
    BuildBtn.Position = UDim2.new(0.1, 0, 0, 10)
    BuildBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 50)
    BuildBtn.Text = "🚀 НАЧАТЬ СТРОИТЬ"
    BuildBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    BuildBtn.Font = Enum.Font.GothamBold
    BuildBtn.TextSize = 16
    
    BuildBtn.MouseButton1Click:Connect(function()
        if not Working.Building then
            StartBuild()
        else
            StopBuild()
        end
    end)
    
    -- Тип базы
    local TypeBtn = Instance.new("TextButton")
    TypeBtn.Parent = f
    TypeBtn.Size = UDim2.new(0.8, 0, 0, 30)
    TypeBtn.Position = UDim2.new(0.1, 0, 0, 60)
    TypeBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    TypeBtn.Text = "Тип: КРУГ"
    TypeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    TypeBtn.Font = Enum.Font.Gotham
    TypeBtn.TextSize = 14
    
    local types = {"КРУГ", "КВАДРАТ", "ШЕСТИУГОЛЬНИК"}
    local typeVals = {"Circle", "Square", "Hexagon"}
    local typeIdx = 1
    
    TypeBtn.MouseButton1Click:Connect(function()
        typeIdx = typeIdx % 3 + 1
        TypeBtn.Text = "Тип: " .. types[typeIdx]
        Settings.BaseType = typeVals[typeIdx]
    end)
    
    -- Радиус
    local RadBtn = Instance.new("TextButton")
    RadBtn.Parent = f
    RadBtn.Size = UDim2.new(0.8, 0, 0, 30)
    RadBtn.Position = UDim2.new(0.1, 0, 0, 100)
    RadBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    RadBtn.Text = "Радиус: 10"
    RadBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    RadBtn.Font = Enum.Font.Gotham
    RadBtn.TextSize = 14
    
    local rads = {5, 10, 15, 20}
    local radIdx = 2
    
    RadBtn.MouseButton1Click:Connect(function()
        radIdx = radIdx % 4 + 1
        RadBtn.Text = "Радиус: " .. rads[radIdx]
        Settings.Radius = rads[radIdx]
    end)
    
    -- Высота
    local HeightBtn = Instance.new("TextButton")
    HeightBtn.Parent = f
    HeightBtn.Size = UDim2.new(0.8, 0, 0, 30)
    HeightBtn.Position = UDim2.new(0.1, 0, 0, 140)
    HeightBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    HeightBtn.Text = "Высота: 3"
    HeightBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    HeightBtn.Font = Enum.Font.Gotham
    HeightBtn.TextSize = 14
    
    local heights = {1, 2, 3, 4, 5}
    local hIdx = 3
    
    HeightBtn.MouseButton1Click:Connect(function()
        hIdx = hIdx % 5 + 1
        HeightBtn.Text = "Высота: " .. heights[hIdx]
        Settings.Height = heights[hIdx]
    end)
end

-- ============ ВКЛАДКА ДЮПА ============
do
    local f = TabFrames[2]
    
    local DupeBtn = Instance.new("TextButton")
    DupeBtn.Parent = f
    DupeBtn.Size = UDim2.new(0.8, 0, 0, 40)
    DupeBtn.Position = UDim2.new(0.1, 0, 0, 10)
    DupeBtn.BackgroundColor3 = Color3.fromRGB(200, 120, 0)
    DupeBtn.Text = "🔄 ДЮПНУТЬ САЖЕНЦЫ"
    DupeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    DupeBtn.Font = Enum.Font.GothamBold
    DupeBtn.TextSize = 16
    
    DupeBtn.MouseButton1Click:Connect(function()
        StartDupe()
    end)
    
    local CountBtn = Instance.new("TextButton")
    CountBtn.Parent = f
    CountBtn.Size = UDim2.new(0.8, 0, 0, 30)
    CountBtn.Position = UDim2.new(0.1, 0, 0, 60)
    CountBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    CountBtn.Text = "Кол-во: 50"
    CountBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    CountBtn.Font = Enum.Font.Gotham
    CountBtn.TextSize = 14
    
    local counts = {10, 25, 50, 100, 200}
    local cIdx = 3
    
    CountBtn.MouseButton1Click:Connect(function()
        cIdx = cIdx % 5 + 1
        CountBtn.Text = "Кол-во: " .. counts[cIdx]
        Settings.DupeCount = counts[cIdx]
    end)
    
    local Info = Instance.new("TextLabel")
    Info.Parent = f
    Info.Size = UDim2.new(0.8, 0, 0, 60)
    Info.Position = UDim2.new(0.1, 0, 0, 110)
    Info.BackgroundTransparency = 1
    Info.Text = "1. Возьми саженец в руки\n2. Нажми кнопку ДЮП\n3. Саженцы появятся в инвентаре"
    Info.TextColor3 = Color3.fromRGB(180, 180, 180)
    Info.Font = Enum.Font.Gotham
    Info.TextSize = 12
    Info.TextXAlignment = Enum.TextXAlignment.Left
    Info.TextYAlignment = Enum.TextYAlignment.Top
end

-- ============ ВКЛАДКА НАСТРОЕК ============
do
    local f = TabFrames[3]
    
    local FastBtn = Instance.new("TextButton")
    FastBtn.Parent = f
    FastBtn.Size = UDim2.new(0.8, 0, 0, 35)
    FastBtn.Position = UDim2.new(0.1, 0, 0, 10)
    FastBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    FastBtn.Text = "⚡ Быстрый режим: ВЫКЛ"
    FastBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    FastBtn.Font = Enum.Font.Gotham
    FastBtn.TextSize = 14
    
    FastBtn.MouseButton1Click:Connect(function()
        Settings.FastMode = not Settings.FastMode
        FastBtn.Text = "⚡ Быстрый режим: " .. (Settings.FastMode and "ВКЛ" or "ВЫКЛ")
        FastBtn.BackgroundColor3 = Settings.FastMode and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(45, 45, 55)
    end)
    
    local Info = Instance.new("TextLabel")
    Info.Parent = f
    Info.Size = UDim2.new(0.8, 0, 0, 100)
    Info.Position = UDim2.new(0.1, 0, 0, 60)
    Info.BackgroundTransparency = 1
    Info.Text = "ГОРЯЧИЕ КЛАВИШИ:\nF8 - меню\nF9 - дюп\nF10 - стройка"
    Info.TextColor3 = Color3.fromRGB(180, 180, 180)
    Info.Font = Enum.Font.Gotham
    Info.TextSize = 12
    Info.TextXAlignment = Enum.TextXAlignment.Left
    Info.TextYAlignment = Enum.TextYAlignment.Top
end

-- ============ ОСНОВНЫЕ ФУНКЦИИ ============

-- Найти саженцы
local function FindSeedling()
    -- Проверяем Backpack
    local bp = Player:FindFirstChild("Backpack")
    if bp then
        for _, item in ipairs(bp:GetChildren()) do
            if item:IsA("Tool") then
                local n = item.Name:lower()
                if n:find("seed") or n:find("саж") or n:find("раст") or n:find("plant") then
                    return item
                end
            end
        end
    end
    
    -- Проверяем руки
    local char = Player.Character
    if char then
        for _, item in ipairs(char:GetChildren()) do
            if item:IsA("Tool") then
                local n = item.Name:lower()
                if n:find("seed") or n:find("саж") or n:find("раст") or n:find("plant") then
                    return item
                end
            end
        end
    end
    
    return nil
end

-- Дюп саженцев
function StartDupe()
    if Working.Duping then
        warn("Уже дюпаем!")
        return
    end
    
    local seedling = FindSeedling()
    if not seedling then
        warn("❌ Возьми саженец в руки!")
        return
    end
    
    Working.Duping = true
    print("🔄 Дюпаем " .. Settings.DupeCount .. " саженцев...")
    
    local bp = Player:FindFirstChild("Backpack")
    if not bp then
        warn("❌ Инвентарь не найден!")
        Working.Duping = false
        return
    end
    
    local count = 0
    for i = 1, Settings.DupeCount do
        if not Working.Duping then break end
        
        local clone = seedling:Clone()
        clone.Parent = bp
        count = count + 1
        
        if i % 25 == 0 then
            task.wait()
        elseif not Settings.FastMode then
            task.wait(0.01)
        end
    end
    
    print("✅ Сдюпано: " .. count .. " саженцев!")
    Working.Duping = false
end

-- Строительство
function StartBuild()
    if Working.Building then
        warn("Уже строим!")
        return
    end
    
    local char = Player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then
        warn("❌ Персонаж не найден!")
        return
    end
    
    Working.Building = true
    print("🏗️ Строим базу...")
    
    local pos = char.HumanoidRootPart.Position
    local placed = 0
    
    if Settings.BaseType == "Circle" then
        placed = BuildCircle(pos)
    elseif Settings.BaseType == "Square" then
        placed = BuildSquare(pos)
    elseif Settings.BaseType == "Hexagon" then
        placed = BuildHexagon(pos)
    end
    
    print("✅ Построено: " .. placed .. " блоков")
    Working.Building = false
end

function StopBuild()
    Working.Building = false
    print("⏹ Остановлено")
end

-- Разместить блок
local function PlaceBlock(pos)
    if not Working.Building then return false end
    
    local bp = Player:FindFirstChild("Backpack")
    if not bp then return false end
    
    -- Ищем саженец в инвентаре
    local item = nil
    for _, child in ipairs(bp:GetChildren()) do
        if child:IsA("Tool") then
            local n = child.Name:lower()
            if n:find("seed") or n:find("саж") or n:find("раст") or n:find("plant") then
                item = child
                break
            end
        end
    end
    
    if not item then
        warn("Саженцы кончились!")
        Working.Building = false
        return false
    end
    
    -- Перемещаем в мир
    item.Parent = Workspace
    
    -- Устанавливаем позицию
    pcall(function()
        if item:IsA("Model") and item.PrimaryPart then
            item:SetPrimaryPartCFrame(CFrame.new(pos))
        else
            item:PivotTo(CFrame.new(pos))
        end
    end)
    
    -- Фиксируем
    for _, part in ipairs(item:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Anchored = true
            part.CanCollide = true
        end
    end
    
    return true
end

-- Круглая база
function BuildCircle(center)
    local r = Settings.Radius
    local h = Settings.Height
    local placed = 0
    
    for y = 0, h - 1 do
        if not Working.Building then break end
        for x = -r, r do
            if not Working.Building then break end
            for z = -r, r do
                if not Working.Building then break end
                if x*x + z*z <= r*r then
                    if PlaceBlock(Vector3.new(center.X + x, center.Y + y, center.Z + z)) then
                        placed = placed + 1
                        if not Settings.FastMode and placed % 3 == 0 then
                            task.wait()
                        end
                    end
                end
            end
        end
    end
    
    return placed
end

-- Квадратная база
function BuildSquare(center)
    local r = Settings.Radius
    local h = Settings.Height
    local placed = 0
    
    for y = 0, h - 1 do
        if not Working.Building then break end
        for x = -r, r do
            if not Working.Building then break end
            for z = -r, r do
                if not Working.Building then break end
                if PlaceBlock(Vector3.new(center.X + x, center.Y + y, center.Z + z)) then
                    placed = placed + 1
                    if not Settings.FastMode and placed % 3 == 0 then
                        task.wait()
                    end
                end
            end
        end
    end
    
    return placed
end

-- Шестиугольная база
function BuildHexagon(center)
    local r = Settings.Radius
    local h = Settings.Height
    local placed = 0
    
    for y = 0, h - 1 do
        if not Working.Building then break end
        for x = -r, r do
            if not Working.Building then break end
            for z = -r, r do
                if not Working.Building then break end
                if math.abs(x) <= r - math.abs(z) / 2 and math.abs(z) <= r then
                    if PlaceBlock(Vector3.new(center.X + x, center.Y + y, center.Z + z)) then
                        placed = placed + 1
                        if not Settings.FastMode and placed % 3 == 0 then
                            task.wait()
                        end
                    end
                end
            end
        end
    end
    
    return placed
end

-- Горячие клавиши
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    
    if input.KeyCode == Enum.KeyCode.F8 then
        if Working.MenuOpen then
            Main.Visible = false
            Icon.Visible = true
            Working.MenuOpen = false
        else
            Main.Visible = true
            Icon.Visible = false
            Working.MenuOpen = true
        end
    elseif input.KeyCode == Enum.KeyCode.F9 then
        StartDupe()
    elseif input.KeyCode == Enum.KeyCode.F10 then
        if Working.Building then
            StopBuild()
        else
            StartBuild()
        end
    end
end)

-- СТАРТ
print("🌱 BUILDER & SEEDLINGS ЗАГРУЖЕН!")
print("Клавиши: F8-меню | F9-дюп | F10-стройка")
print("1. Возьми саженец в руки")
print("2. Нажми F9 для дюпа")
print("3. Нажми F10 для стройки")
