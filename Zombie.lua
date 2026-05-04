-- Script: Aim Assist Pro - Apocalipse Zumbi
-- Versão: 1.0
-- Compatível com: Fluxus, KRNL, Synapse X, Script-Ware

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local Settings = {
    Enabled = true,
    FOVRadius = 150,
    Smoothness = 0.15,
    HighlightColor = Color3.fromRGB(255, 50, 100)
}

local CurrentTarget = nil
local ActiveHighlights = {}
local FOVCircle = nil
local ScreenGui = nil
local MainFrame = nil

local function CreateGUI()
    ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "AimAssist"
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    
    MainFrame = Instance.new("Frame")
    MainFrame.Size = UDim2.new(0, 260, 0, 280)
    MainFrame.Position = UDim2.new(0.5, -130, 0.5, -140)
    MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
    MainFrame.BackgroundTransparency = 0.1
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 12)
    Corner.Parent = MainFrame
    
    local Stroke = Instance.new("UIStroke")
    Stroke.Thickness = 1
    Stroke.Color = Color3.fromRGB(0, 255, 255)
    Stroke.Transparency = 0.5
    Stroke.Parent = MainFrame
    
    local TitleBar = Instance.new("Frame")
    TitleBar.Size = UDim2.new(1, 0, 0, 35)
    TitleBar.BackgroundColor3 = Color3.fromRGB(0, 255, 255)
    TitleBar.BackgroundTransparency = 0.85
    TitleBar.Parent = MainFrame
    
    local TitleCorner = Instance.new("UICorner")
    TitleCorner.CornerRadius = UDim.new(0, 12)
    TitleCorner.Parent = TitleBar
    
    local TitleText = Instance.new("TextLabel")
    TitleText.Size = UDim2.new(1, 0, 1, 0)
    TitleText.BackgroundTransparency = 1
    TitleText.Text = "🎯 AIM ASSIST PRO"
    TitleText.TextColor3 = Color3.fromRGB(0, 255, 255)
    TitleText.TextScaled = true
    TitleText.Font = Enum.Font.GothamBold
    TitleText.Parent = TitleBar
    
    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Size = UDim2.new(0.8, 0, 0, 40)
    ToggleBtn.Position = UDim2.new(0.1, 0, 0.15, 0)
    ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
    ToggleBtn.Text = "🟢 ATIVADO"
    ToggleBtn.TextColor3 = Color3.new(1, 1, 1)
    ToggleBtn.TextScaled = true
    ToggleBtn.Parent = MainFrame
    
    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 20)
    BtnCorner.Parent = ToggleBtn
    
    ToggleBtn.MouseButton1Click:Connect(function()
        Settings.Enabled = not Settings.Enabled
        if Settings.Enabled then
            ToggleBtn.Text = "🟢 ATIVADO"
            ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
        else
            ToggleBtn.Text = "🔴 DESATIVADO"
            ToggleBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        end
    end)
    
    local RadiusLabel = Instance.new("TextLabel")
    RadiusLabel.Size = UDim2.new(0.9, 0, 0, 25)
    RadiusLabel.Position = UDim2.new(0.05, 0, 0.35, 0)
    RadiusLabel.BackgroundTransparency = 1
    RadiusLabel.Text = "📏 RAIO: " .. Settings.FOVRadius .. "px"
    RadiusLabel.TextColor3 = Color3.fromRGB(200, 200, 255)
    RadiusLabel.TextXAlignment = Enum.TextXAlignment.Left
    RadiusLabel.Font = Enum.Font.Gotham
    RadiusLabel.TextSize = 12
    RadiusLabel.Parent = MainFrame
    
    local RadiusSlider = Instance.new("Frame")
    RadiusSlider.Size = UDim2.new(0.8, 0, 0, 4)
    RadiusSlider.Position = UDim2.new(0.1, 0, 0.43, 0)
    RadiusSlider.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    RadiusSlider.Parent = MainFrame
    
    local RadiusFill = Instance.new("Frame")
    RadiusFill.Size = UDim2.new(Settings.FOVRadius / 250, 0, 1, 0)
    RadiusFill.BackgroundColor3 = Color3.fromRGB(0, 255, 200)
    RadiusFill.Parent = RadiusSlider
    
    local SliderCorner = Instance.new("UICorner")
    SliderCorner.CornerRadius = UDim.new(1, 0)
    SliderCorner.Parent = RadiusSlider
    RadiusFill.CornerRadius = UDim.new(1, 0)
    
    local SmoothLabel = Instance.new("TextLabel")
    SmoothLabel.Size = UDim2.new(0.9, 0, 0, 25)
    SmoothLabel.Position = UDim2.new(0.05, 0, 0.55, 0)
    SmoothLabel.BackgroundTransparency = 1
    SmoothLabel.Text = "⚡ SUAVIDADE: " .. math.floor(Settings.Smoothness * 100) .. "%"
    SmoothLabel.TextColor3 = Color3.fromRGB(200, 200, 255)
    SmoothLabel.TextXAlignment = Enum.TextXAlignment.Left
    SmoothLabel.Font = Enum.Font.Gotham
    SmoothLabel.TextSize = 12
    SmoothLabel.Parent = MainFrame
    
    local SmoothSlider = Instance.new("Frame")
    SmoothSlider.Size = UDim2.new(0.8, 0, 0, 4)
    SmoothSlider.Position = UDim2.new(0.1, 0, 0.63, 0)
    SmoothSlider.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    SmoothSlider.Parent = MainFrame
    
    local SmoothFill = Instance.new("Frame")
    SmoothFill.Size = UDim2.new(Settings.Smoothness, 0, 1, 0)
    SmoothFill.BackgroundColor3 = Color3.fromRGB(255, 100, 150)
    SmoothFill.Parent = SmoothSlider
    
    local SmoothCorner = Instance.new("UICorner")
    SmoothCorner.CornerRadius = UDim.new(1, 0)
    SmoothCorner.Parent = SmoothSlider
    SmoothFill.CornerRadius = UDim.new(1, 0)
    
    local InfoFrame = Instance.new("Frame")
    InfoFrame.Size = UDim2.new(0.9, 0, 0, 50)
    InfoFrame.Position = UDim2.new(0.05, 0, 0.75, 0)
    InfoFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    InfoFrame.BackgroundTransparency = 0.5
    InfoFrame.Parent = MainFrame
    
    local InfoCorner = Instance.new("UICorner")
    InfoCorner.CornerRadius = UDim.new(0, 8)
    InfoCorner.Parent = InfoFrame
    
    local InfoText = Instance.new("TextLabel")
    InfoText.Size = UDim2.new(1, -10, 1, -5)
    InfoText.Position = UDim2.new(0, 5, 0, 2)
    InfoText.BackgroundTransparency = 1
    InfoText.Text = "🎯 Mira suave na cabeça\n💡 Destaque automático"
    InfoText.TextColor3 = Color3.fromRGB(180, 180, 220)
    InfoText.TextSize = 10
    InfoText.Font = Enum.Font.Gotham
    InfoText.TextXAlignment = Enum.TextXAlignment.Left
    InfoText.Parent = InfoFrame
    
    MainFrame.Parent = ScreenGui
    
    -- Criar círculo FOV
    FOVCircle = Instance.new("Frame")
    FOVCircle.Name = "FOVCircle"
    FOVCircle.Size = UDim2.new(0, Settings.FOVRadius * 2, 0, Settings.FOVRadius * 2)
    FOVCircle.Position = UDim2.new(0.5, -Settings.FOVRadius, 0.5, -Settings.FOVRadius)
    FOVCircle.BackgroundTransparency = 1
    FOVCircle.ZIndex = 999
    
    local CircleImg = Instance.new("ImageLabel")
    CircleImg.Size = UDim2.new(1, 0, 1, 0)
    CircleImg.BackgroundTransparency = 1
    CircleImg.Image = "rbxassetid://266121966"
    CircleImg.ImageColor3 = Color3.fromRGB(0, 255, 255)
    CircleImg.ImageTransparency = 0.6
    CircleImg.Parent = FOVCircle
    
    local CircleStroke = Instance.new("UIStroke")
    CircleStroke.Thickness = 2
    CircleStroke.Color = Color3.fromRGB(0, 255, 255)
    CircleStroke.Transparency = 0.4
    CircleStroke.Parent = CircleImg
    
    FOVCircle.Parent = ScreenGui
    
    -- Sliders interativos
    local draggingRadius = false
    RadiusSlider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            draggingRadius = true
            local x = math.clamp((input.Position.X - RadiusSlider.AbsolutePosition.X) / RadiusSlider.AbsoluteSize.X, 0, 1)
            Settings.FOVRadius = math.floor(x * 250)
            RadiusFill.Size = UDim2.new(x, 0, 1, 0)
            RadiusLabel.Text = "📏 RAIO: " .. Settings.FOVRadius .. "px"
            if FOVCircle then
                FOVCircle.Size = UDim2.new(0, Settings.FOVRadius * 2, 0, Settings.FOVRadius * 2)
                FOVCircle.Position = UDim2.new(0.5, -Settings.FOVRadius, 0.5, -Settings.FOVRadius)
            end
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if draggingRadius and input.UserInputType == Enum.UserInputType.MouseMovement then
            local x = math.clamp((input.Position.X - RadiusSlider.AbsolutePosition.X) / RadiusSlider.AbsoluteSize.X, 0, 1)
            Settings.FOVRadius = math.floor(x * 250)
            RadiusFill.Size = UDim2.new(x, 0, 1, 0)
            RadiusLabel.Text = "📏 RAIO: " .. Settings.FOVRadius .. "px"
            if FOVCircle then
                FOVCircle.Size = UDim2.new(0, Settings.FOVRadius * 2, 0, Settings.FOVRadius * 2)
                FOVCircle.Position = UDim2.new(0.5, -Settings.FOVRadius, 0.5, -Settings.FOVRadius)
            end
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            draggingRadius = false
        end
    end)
    
    local draggingSmooth = false
    SmoothSlider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            draggingSmooth = true
            local x = math.clamp((input.Position.X - SmoothSlider.AbsolutePosition.X) / SmoothSlider.AbsoluteSize.X, 0, 1)
            Settings.Smoothness = x
            SmoothFill.Size = UDim2.new(x, 0, 1, 0)
            SmoothLabel.Text = "⚡ SUAVIDADE: " .. math.floor(x * 100) .. "%"
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if draggingSmooth and input.UserInputType == Enum.UserInputType.MouseMovement then
            local x = math.clamp((input.Position.X - SmoothSlider.AbsolutePosition.X) / SmoothSlider.AbsoluteSize.X, 0, 1)
            Settings.Smoothness = x
            SmoothFill.Size = UDim2.new(x, 0, 1, 0)
            SmoothLabel.Text = "⚡ SUAVIDADE: " .. math.floor(x * 100) .. "%"
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            draggingSmooth = false
        end
    end)
end

local function GetZombies()
    local zombies = {}
    local function Search(container)
        for _, obj in pairs(container:GetChildren()) do
            if obj:IsA("Model") and obj:FindFirstChild("Humanoid") and obj:FindFirstChild("Head") then
                local hum = obj:FindFirstChild("Humanoid")
                if hum and hum.Health > 0 and not Players:FindFirstChild(obj.Name) then
                    table.insert(zombies, obj)
                end
            end
            Search(obj)
        end
    end
    Search(workspace)
    return zombies
end

local function ClearHighlights()
    for _, hl in pairs(ActiveHighlights) do
        pcall(function() hl:Destroy() end)
    end
    ActiveHighlights = {}
end

local function HighlightZombie(zombie, active)
    if not zombie then return end
    local head = zombie:FindFirstChild("Head")
    if not head then return end
    
    if active then
        if ActiveHighlights[zombie] then return end
        local hl = Instance.new("Highlight")
        hl.Parent = head
        hl.FillColor = Settings.HighlightColor
        hl.FillTransparency = 0.6
        hl.OutlineColor = Color3.new(1, 1, 1)
        hl.OutlineTransparency = 0.3
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        ActiveHighlights[zombie] = hl
    else
        local hl = ActiveHighlights[zombie]
        if hl then
            hl:Destroy()
            ActiveHighlights[zombie] = nil
        end
    end
end

-- Inicializar GUI
CreateGUI()

-- Loop principal
task.spawn(function()
    while true do
        task.wait(0.05)
        
        if not Settings.Enabled then
            ClearHighlights()
            CurrentTarget = nil
        else
            local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
            local closest = nil
            local closestDist = Settings.FOVRadius
            local closestPos = nil
            
            local zombies = GetZombies()
            
            for _, zb in pairs(zombies) do
                local head = zb:FindFirstChild("Head")
                if head then
                    local pos, vis = Camera:WorldToViewportPoint(head.Position)
                    if vis then
                        local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                        if dist < closestDist then
                            closestDist = dist
                            closest = zb
                            closestPos = head.Position
                        end
                    end
                end
            end
            
            for _, zb in pairs(zombies) do
                HighlightZombie(zb, zb == closest)
            end
            
            if closest and closestPos then
                local currentCF = Camera.CFrame
                local targetCF = CFrame.new(currentCF.Position, closestPos)
                local smoothedCF = currentCF:Lerp(targetCF, Settings.Smoothness)
                Camera.CFrame = smoothedCF
            end
        end
    end
end)

print("✅ AIM ASSIST PRO CARREGADO - Apocalipse Zumbi")
