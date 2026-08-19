-- ==========================================
-- 1. KHỞI TẠO SERVICES & CẤU HÌNH
-- ==========================================
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

local CONFIG = {
    MobFolder = Workspace:FindFirstChild("Enemies") or Workspace:FindFirstChild("Mobs") or Workspace,
    SafeDistance = 10,  -- Độ cao lơ lửng trên đầu quái (mét)
    GomRadius = 200,    -- Bán kính gom quái (mét)
}

local isFarming = false
local farmConnection = nil

-- ==========================================
-- 2. TẠO GIAO DIỆN UI (CHỐNG LỖI ẨN / TRÙNG UI)
-- ==========================================
local parentTarget
if gethui then
    parentTarget = gethui()
elseif game:GetService("CoreGui"):FindFirstChild("RobloxGui") then
    parentTarget = game:GetService("CoreGui")
else
    parentTarget = LocalPlayer:WaitForChild("PlayerGui")
end

-- Xóa UI cũ nếu đã tồn tại để tránh kẹt UI
if parentTarget:FindFirstChild("AutoFarmUI") then
    parentTarget["AutoFarmUI"]:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoFarmUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = parentTarget

-- Nút Toggle Bật/Tắt (Đặt ở giữa phía trên màn hình để không bị che)
local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "ToggleButton"
toggleBtn.Size = UDim2.new(0, 140, 0, 45)
toggleBtn.Position = UDim2.new(0.5, -70, 0.08, 0)
toggleBtn.BackgroundColor3 = Color3.fromRGB(231, 76, 60)
toggleBtn.Text = "Auto Farm: OFF"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextSize = 14
toggleBtn.Font = Enum.Font.SourceSansBold
toggleBtn.Parent = screenGui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 8)
uiCorner.Parent = toggleBtn

-- ==========================================
-- 3. LOGIC FARM & GOM QUÁI
-- ==========================================
local function autoAttack()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton1(Vector3.new(0, 0, 0))
    local character = LocalPlayer.Character
    if character then
        local tool = character:FindFirstChildOfClass("Tool")
        if tool then tool:Activate() end
    end
end

local function gomQuai(centerCFrame)
    for _, mob in pairs(CONFIG.MobFolder:GetChildren()) do
        local mobHRP = mob:FindFirstChild("HumanoidRootPart")
        local mobHum = mob:FindFirstChildOfClass("Humanoid")
        if mobHRP and mobHum and mobHum.Health > 0 then
            local dist = (mobHRP.Position - centerCFrame.Position).Magnitude
            if dist <= CONFIG.GomRadius then
                mobHRP.CFrame = centerCFrame
                mobHRP.CanCollide = false
                mobHRP.Velocity = Vector3.zero
            end
        end
    end
end

local function startAutoFarm()
    if farmConnection then farmConnection:Disconnect() end
    
    farmConnection = RunService.Heartbeat:Connect(function()
        if not isFarming then return end
        
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then return end
        
        local targetMob = nil
        local minDistance = math.huge
        
        for _, mob in pairs(CONFIG.MobFolder:GetChildren()) do
            local mHRP = mob:FindFirstChild("HumanoidRootPart")
            local mHum = mob:FindFirstChildOfClass("Humanoid")
            if mHRP and mHum and mHum.Health > 0 then
                local dist = (hrp.Position - mHRP.Position).Magnitude
                if dist < minDistance then
                    minDistance = dist
                    targetMob = mob
                end
            end
        end
        
        if targetMob and targetMob:FindFirstChild("HumanoidRootPart") then
            local targetHRP = targetMob.HumanoidRootPart
            local safeCFrame = targetHRP.CFrame * CFrame.new(0, CONFIG.SafeDistance, 0) * CFrame.Angles(math.rad(-90), 0, 0)
            hrp.CFrame = safeCFrame
            hrp.Velocity = Vector3.zero
            
            gomQuai(targetHRP.CFrame)
            autoAttack()
        end
    end)
end

local function stopAutoFarm()
    isFarming = false
    if farmConnection then
        farmConnection:Disconnect()
        farmConnection = nil
    end
end

-- ==========================================
-- 4. KÍCH HOẠT SỰ KIỆN CLICK
-- ==========================================
toggleBtn.MouseButton1Click:Connect(function()
    isFarming = not isFarming
    
    if isFarming then
        TweenService:Create(toggleBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(46, 204, 113)}):Play()
        toggleBtn.Text = "Auto Farm: ON"
        startAutoFarm()
    else
        TweenService:Create(toggleBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(231, 76, 60)}):Play()
        toggleBtn.Text = "Auto Farm: OFF"
        stopAutoFarm()
    end
end)
