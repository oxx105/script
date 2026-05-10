-- UNIVERSAL: PC + MOBILE (Camera look fixed)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local lp = Players.LocalPlayer

local currentSpeed = 16
local currentJumpPower = 50
local infiniteJumpsEnabled = false

local function getHumanoid()
    local char = lp.Character
    return char and char:FindFirstChild("Humanoid")
end

-- Apply speed & jump power every frame
RunService.Heartbeat:Connect(function()
    local hum = getHumanoid()
    if hum then
        if hum.WalkSpeed ~= currentSpeed then
            hum.WalkSpeed = currentSpeed
        end
        if hum.JumpPower ~= currentJumpPower then
            hum.JumpPower = currentJumpPower
        end
    end
end)

-- Infinite jump function
local function performJump()
    local hum = getHumanoid()
    if not hum then return end
    if infiniteJumpsEnabled then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
        -- Optional velocity boost (helps some games)
        local root = hum.Parent and hum.Parent:FindFirstChild("HumanoidRootPart")
        if root then
            root.Velocity = Vector3.new(root.Velocity.X, hum.JumpPower, root.Velocity.Z)
        end
    end
end

-- PC: Spacebar
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Space and infiniteJumpsEnabled then
        performJump()
    end
end)

-- Mobile: Jump button (does NOT block camera swipes)
UserInputService.JumpRequest:Connect(performJump)

-- MOBILE FALLBACK: Only when tapping the exact jump button area (bottom center)
-- This does NOT interfere with camera swipes anywhere else
if UserInputService.TouchEnabled then
    UserInputService.TouchTap:Connect(function(touch, gameProcessed)
        if gameProcessed then return end
        local screenSize = workspace.CurrentCamera.ViewportSize
        -- Jump button is usually in bottom 150px, centered
        local jumpArea = Rect.new(screenSize.X/2 - 100, screenSize.Y - 150, screenSize.X/2 + 100, screenSize.Y)
        if jumpArea:Contains(touch.Position) and infiniteJumpsEnabled then
            performJump()
        end
    end)
end

-- ========== SLIDER (touch-friendly, doesn't block camera) ==========
local function createSlider(parent, yPos, labelText, minVal, maxVal, defaultValue, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0.9, 0, 0, 50)
    frame.Position = UDim2.new(0.05, 0, yPos, 0)
    frame.BackgroundTransparency = 1
    frame.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.5, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText .. ": " .. tostring(defaultValue)
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.Parent = frame

    local sliderBg = Instance.new("Frame")
    sliderBg.Size = UDim2.new(0.45, 0, 0.3, 0)
    sliderBg.Position = UDim2.new(0.52, 0, 0.35, 0)
    sliderBg.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    sliderBg.BorderSizePixel = 0
    sliderBg.Parent = frame

    local sliderFill = Instance.new("Frame")
    sliderFill.Size = UDim2.new((defaultValue - minVal) / (maxVal - minVal), 0, 1, 0)
    sliderFill.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
    sliderFill.BorderSizePixel = 0
    sliderFill.Parent = sliderBg

    local sliderButton = Instance.new("TextButton")
    sliderButton.Size = UDim2.new(0, 20, 0, 20)
    sliderButton.Position = UDim2.new((defaultValue - minVal) / (maxVal - minVal), -10, 0.5, -10)
    sliderButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    sliderButton.BorderSizePixel = 0
    sliderButton.AutoButtonColor = false
    sliderButton.Text = ""
    sliderButton.Parent = sliderBg

    local function updateSlider(inputPos)
        local relativeX = (inputPos.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X
        local newVal = math.clamp(minVal + (maxVal - minVal) * relativeX, minVal, maxVal)
        callback(math.floor(newVal))
        label.Text = labelText .. ": " .. math.floor(newVal)
        sliderFill.Size = UDim2.new((newVal - minVal) / (maxVal - minVal), 0, 1, 0)
        sliderButton.Position = UDim2.new((newVal - minVal) / (maxVal - minVal), -10, 0.5, -10)
    end

    local dragging = false
    sliderButton.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateSlider(input.Position)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateSlider(input.Position)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- ========== GUI ==========
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SpeedJumpGUI"
screenGui.Parent = lp:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 300, 0, 200)
mainFrame.Position = UDim2.new(0, 20, 0, 100)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
mainFrame.BackgroundTransparency = 0.15
mainFrame.BorderSizePixel = 1
mainFrame.BorderColor3 = Color3.fromRGB(0, 200, 255)
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
title.Text = "SPEED + INF JUMPS"
title.TextColor3 = Color3.fromRGB(0, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = mainFrame

createSlider(mainFrame, 0.24, "WalkSpeed", 16, 120, 16, function(v)
    currentSpeed = v
end)

createSlider(mainFrame, 0.52, "JumpPower", 0, 200, 50, function(v)
    currentJumpPower = v
end)

local toggleFrame = Instance.new("Frame")
toggleFrame.Size = UDim2.new(0.9, 0, 0, 50)
toggleFrame.Position = UDim2.new(0.05, 0, 0.78, 0)
toggleFrame.BackgroundTransparency = 1
toggleFrame.Parent = mainFrame

local toggleLabel = Instance.new("TextLabel")
toggleLabel.Size = UDim2.new(0.6, 0, 1, 0)
toggleLabel.BackgroundTransparency = 1
toggleLabel.Text = "Infinite Jumps:"
toggleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleLabel.TextXAlignment = Enum.TextXAlignment.Left
toggleLabel.Font = Enum.Font.Gotham
toggleLabel.TextSize = 14
toggleLabel.Parent = toggleFrame

local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(0.3, 0, 0.7, 0)
toggleButton.Position = UDim2.new(0.68, 0, 0.15, 0)
toggleButton.BackgroundColor3 = Color3.fromRGB(100, 0, 0)
toggleButton.Text = "OFF"
toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleButton.Font = Enum.Font.GothamBold
toggleButton.TextSize = 16
toggleButton.Parent = toggleFrame

local function toggle()
    infiniteJumpsEnabled = not infiniteJumpsEnabled
    toggleButton.Text = infiniteJumpsEnabled and "ON" or "OFF"
    toggleButton.BackgroundColor3 = infiniteJumpsEnabled and Color3.fromRGB(0, 100, 0) or Color3.fromRGB(100, 0, 0)
end

toggleButton.MouseButton1Click:Connect(toggle)
toggleButton.TouchTap:Connect(toggle)

print("Ready – Camera look works on mobile, infinite jumps should work")