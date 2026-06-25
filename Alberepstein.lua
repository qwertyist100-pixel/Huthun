-- Tsum Beta ESP Pro | Optimized Version
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

-- Настройки
local ESPConfig = {
    Enabled = false,
    MaxDistance = 500, -- Дистанция прорисовки для экономии FPS
    RarityFilter = "All"
}

-- Кэш объектов для производительности
local ActiveESP = {}

-- Функция создания маркера
local function createMarker(target)
    local Billboard = Instance.new("BillboardGui")
    Billboard.Name = "ESP_Marker"
    Billboard.Size = UDim2.new(0, 100, 0, 50)
    Billboard.StudsOffset = Vector3.new(0, 3, 0)
    Billboard.AlwaysOnTop = true
    Billboard.Parent = target
    
    local Label = Instance.new("TextLabel", Billboard)
    Label.Size = UDim2.new(1, 0, 1, 0)
    Label.BackgroundTransparency = 1
    Label.TextColor3 = Color3.new(1, 1, 1)
    Label.TextScaled = true
    Label.Text = "Item"
    
    return Billboard
end

-- Основная логика обновления (оптимизирована)
local function refreshESP()
    if not ESPConfig.Enabled then 
        -- Прячем всё, если ESP выключен
        for _, data in pairs(ActiveESP) do
            data.Marker.Enabled = false
        end
        return 
    end

    for _, obj in pairs(workspace:GetDescendants()) do
        -- Фильтр: ищем только модели с частями
        if obj:IsA("Model") and obj:FindFirstChildWhichIsA("BasePart") then
            local root = obj:FindFirstChildWhichIsA("BasePart")
            local dist = (LocalPlayer.Character.HumanoidRootPart.Position - root.Position).Magnitude
            
            -- Если предмет близко
            if dist <= ESPConfig.MaxDistance then
                if not ActiveESP[obj] then
                    ActiveESP[obj] = {Marker = createMarker(root)}
                else
                    ActiveESP[obj].Marker.Enabled = true
                end
            elseif ActiveESP[obj] then
                ActiveESP[obj].Marker.Enabled = false
            end
        end
    end
end

-- Меню (базовое)
local ScreenGui = Instance.new("ScreenGui", CoreGui)
local ToggleBtn = Instance.new("TextButton", ScreenGui)
ToggleBtn.Size = UDim2.new(0, 100, 0, 50)
ToggleBtn.Position = UDim2.new(0, 50, 0, 50)
ToggleBtn.Text = "ESP Toggle"
ToggleBtn.MouseButton1Click:Connect(function()
    ESPConfig.Enabled = not ESPConfig.Enabled
    print("ESP Status: " .. tostring(ESPConfig.Enabled))
end)

-- Цикл обновления (работает плавно, не фризит игру)
task.spawn(function()
    while true do
        refreshESP()
        task.wait(1) -- Обновление списка предметов раз в секунду, а не каждый кадр
    end
end)
