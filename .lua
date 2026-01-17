local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local localPlayer = Players.LocalPlayer

local screenGui = Instance.new("ScreenGui", game.CoreGui)
local button = Instance.new("TextButton", screenGui)
local ui = Instance.new("UICorner", button)

button.Size = UDim2.new(0, 200, 0, 50)
button.Position = UDim2.new(0, 10, 0, 10)
button.Font = Enum.Font.Arcade
button.TextSize = 16
button.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.Text = "Anti-Lock: OFF"
button.Active = true
button.Draggable = true
ui.CornerRadius = UDim.new(0, 5)

local active = false
local rainbowConnection = nil

-- Visualizer Part Setup
local visualizer = Instance.new("Part")
visualizer.Size = Vector3.new(2, 2, 1)
visualizer.Color = Color3.fromRGB(255, 0, 0)
visualizer.Transparency = 0.5
visualizer.CanCollide = false
visualizer.Anchored = true
visualizer.Material = Enum.Material.Neon
visualizer.Parent = workspace
visualizer.Name = "DesyncVisualizer"

local function updateRainbow()
    local t = 0
    return RunService.RenderStepped:Connect(function(dt)
        t = (t + dt) % 5
        button.TextColor3 = Color3.fromHSV(t / 5, 1, 1)
    end)
end

button.MouseEnter:Connect(function()
    if not rainbowConnection then
        rainbowConnection = updateRainbow()
    end
end)

button.MouseLeave:Connect(function()
    if rainbowConnection then
        rainbowConnection:Disconnect()
        rainbowConnection = nil
        button.TextColor3 = Color3.fromRGB(255, 255, 255)
    end
end)

button.MouseButton1Click:Connect(function()
    active = not active
    button.Text = active and "Anti-Lock: ON" or "Anti-Lock: OFF"
    visualizer.Transparency = active and 0.5 or 1
end)

RunService.Heartbeat:Connect(function()
    if localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local hrp = localPlayer.Character.HumanoidRootPart
        
        if active then
            -- Position the visualizer at your feet showing the desync direction
            visualizer.CFrame = hrp.CFrame * CFrame.new(0, -10, 0)
            
            -- Apply Desync
            local oldV = hrp.Velocity
            hrp.Velocity = Vector3.new(0, -1000, 0)
            hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(90), 0)
            
            RunService.RenderStepped:Wait()
            hrp.Velocity = oldV
        else
            visualizer.CFrame = CFrame.new(0, 9999, 0) -- Hide it far away
        end
    end
end)
