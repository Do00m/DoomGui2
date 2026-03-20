-- DoomGui 2.0 (Single Script)

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

-- ================= UI =================
local gui = Instance.new("ScreenGui")
gui.Name = "DoomGui2"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 260, 0, 260)
frame.Position = UDim2.new(0, 20, 0.5, -130)
frame.BackgroundColor3 = Color3.fromRGB(20,20,20)
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.Parent = frame

local function createButton(text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 32)
    btn.Text = text
    btn.BackgroundColor3 = Color3.fromRGB(40,40,40)
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Parent = frame

    btn.MouseButton1Click:Connect(callback)
end

-- ================= STATE =================
local flying = false
local speed = 60
local noclip = false

local bv, bg
local keys = {W=false,A=false,S=false,D=false,Space=false,Shift=false}

local function getChar()
    return player.Character or player.CharacterAdded:Wait()
end

-- ================= FLY =================
local function startFly()
    if flying then return end
    flying = true

    local char = getChar()
    local hrp = char:WaitForChild("HumanoidRootPart")

    bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1e5,1e5,1e5)
    bv.Parent = hrp

    bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(1e5,1e5,1e5)
    bg.Parent = hrp

    RunService.RenderStepped:Connect(function()
        if not flying then return end

        local cam = workspace.CurrentCamera
        local dir = Vector3.zero

        if keys.W then dir += cam.CFrame.LookVector end
        if keys.S then dir -= cam.CFrame.LookVector end
        if keys.A then dir -= cam.CFrame.RightVector end
        if keys.D then dir += cam.CFrame.RightVector end
        if keys.Space then dir += Vector3.yAxis end
        if keys.Shift then dir -= Vector3.yAxis end

        bv.Velocity = (dir.Magnitude > 0 and dir.Unit or dir) * speed
        bg.CFrame = cam.CFrame
    end)
end

local function stopFly()
    flying = false
    if bv then bv:Destroy() end
    if bg then bg:Destroy() end
end

-- ================= INPUT =================
UIS.InputBegan:Connect(function(i,g)
    if g then return end
    if keys[i.KeyCode.Name] ~= nil then
        keys[i.KeyCode.Name] = true
    end
end)

UIS.InputEnded:Connect(function(i)
    if keys[i.KeyCode.Name] ~= nil then
        keys[i.KeyCode.Name] = false
    end
end)

-- ================= SPEED =================
local function setSpeed(val)
    local hum = getChar():FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = val
    end
end

-- ================= NOCLIP =================
RunService.Stepped:Connect(function()
    if noclip then
        for _,v in ipairs(getChar():GetDescendants()) do
            if v:IsA("BasePart") then
                v.CanCollide = false
            end
        end
    end
end)

-- ================= BUTTONS =================
createButton("Fly ON", function()
    startFly()
end)

createButton("Fly OFF", function()
    stopFly()
end)

createButton("Speed 50", function()
    setSpeed(50)
end)

createButton("Speed Reset", function()
    setSpeed(16)
end)

createButton("Noclip ON", function()
    noclip = true
end)

createButton("Noclip OFF", function()
    noclip = false
end)
