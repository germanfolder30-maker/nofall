--// No Fall Damage + No Stumble Script (Optimized)
local player = game.Players.LocalPlayer
local uis = game:GetService("UserInputService")
local runService = game:GetService("RunService")

local enabled = false
local connections = {}
local fallConnection = nil

-- Очистка старых связей
if shared.__noFallDamage then
    for _, conn in ipairs(shared.__noFallDamage) do
        pcall(function() conn:Disconnect() end)
    end
end

-- GUI
local gui = Instance.new("ScreenGui", game.CoreGui)
gui.Name = "NoFallGUI"
gui.ResetOnSpawn = false

local btn = Instance.new("TextButton", gui)
btn.Size = UDim2.new(0, 180, 0, 40)
btn.Position = UDim2.new(0, 20, 0, 520)
btn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
btn.Text = "NO FALL DMG: OFF"
btn.TextColor3 = Color3.new(1, 1, 1)
btn.Font = Enum.Font.SourceSansBold
btn.TextSize = 13
btn.BorderSizePixel = 0
btn.AutoButtonColor = false
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

-- Защита от падения
local function protectFromFall()
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChild("Humanoid")
    if not hum then return end
    
    -- Убираем урон от падения
    hum.FallDamage = 0
    
    -- Убираем анимацию падения (спотыкание)
    hum.PlatformStand = false
    
    -- Если Health упало — восстанавливаем
    local oldHealth = hum.Health
    task.delay(0.1, function()
        if hum and hum.Health < oldHealth then
            hum.Health = oldHealth
        end
    end)
end

-- Основная функция защиты
local function fallProtectionLoop()
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChild("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return end
    
    -- Способ 1: Отключаем урон от падения
    hum.FallDamage = 0
    
    -- Способ 2: Если высота падения большая — замедляем падение
    if root.Velocity.Y < -50 then -- падает быстрее определённой скорости
        root.Velocity = Vector3.new(root.Velocity.X, -30, root.Velocity.Z) -- ограничиваем скорость падения
    end
    
    -- Способ 3: Если коснулся земли после падения — убираем стан
    if hum.FloorMaterial ~= Enum.Material.Air then
        hum.PlatformStand = false
        hum.Sit = false
    end
end

-- Переключение
local function toggle()
    enabled = not enabled
    
    if enabled then
        -- Запускаем постоянную защиту
        fallConnection = runService.RenderStepped:Connect(fallProtectionLoop)
        -- Сразу применяем к текущему персонажу
        protectFromFall()
        btn.Text = "NO FALL DMG: ON"
        btn.BackgroundColor3 = Color3.fromRGB(50, 255, 50)
    else
        -- Останавливаем защиту
        if fallConnection then
            fallConnection:Disconnect()
            fallConnection = nil
        end
        -- Возвращаем стандартный урон от падения
        local currentChar = player.Character
        if currentChar then
            local hum = currentChar:FindFirstChild("Humanoid")
            if hum then
                hum.FallDamage = 100 -- стандартное значение
            end
        end
        btn.Text = "NO FALL DMG: OFF"
        btn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    end
end

-- События
connections[1] = btn.MouseButton1Click:Connect(toggle)

connections[2] = uis.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.F7 then
        toggle()
    end
end)

connections[3] = player.CharacterAdded:Connect(function(newChar)
    newChar:WaitForChild("Humanoid")
    newChar:WaitForChild("HumanoidRootPart")
    if enabled then
        protectFromFall()
        -- Перезапускаем цикл на новом персонаже
        if fallConnection then
            fallConnection:Disconnect()
        end
        fallConnection = runService.RenderStepped:Connect(fallProtectionLoop)
    end
end)

shared.__noFallDamage = connections
