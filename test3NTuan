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
    MobFolder = Workspace:FindFirstChild("Enemies") or Workspace:FindFirstChild("Mobs") or Workspace, -- Thư mục chứa quái
    SafeDistance = 10,  -- Độ cao lơ lửng trên đầu quái (mét) để farm an toàn
    GomRadius = 200,    -- Bán kính gom quái xung quanh (mét)
}

local isFarming = false
local farmConnection = nil

-- ==========================================
-- 2. HÀM TỰ ĐỘNG ĐÁNH & GOM QUÁI
-- ==========================================

-- Tự động kích hoạt Vũ khí / Click đánh
local function autoAttack()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton1(Vector3.new(0, 0, 0))
    
    local character = LocalPlayer.Character
    if character then
        local tool = character:FindFirstChildOfClass("Tool")
        if tool then
            tool:Activate()
        end
    end
end

-- Gom tất cả quái xung quanh về điểm chỉ định
local function gomQuai(centerCFrame)
    for _, mob in pairs(CONFIG.MobFolder:GetChildren()) do
        local mobHRP = mob:FindFirstChild("HumanoidRootPart")
        local mobHum = mob:FindFirstChildOfClass("Humanoid")
        
        if mobHRP and mobHum and mobHum.Health > 0 then
            local dist = (mobHRP.Position - centerCFrame.Position).Magnitude
            if dist <= CONFIG.GomRadius then
                -- Gom quái về ngay dưới chân nhân vật, tắt CanCollide để quái không đẩy nhau
                mobHRP.CFrame = centerCFrame
                mobHRP.CanCollide = false
                mobHRP.Velocity = Vector3.zero
            end
        end
    end
end

-- Vòng lặp Farm chính (Heartbeat để mượt và không bị giật)
local function startAutoFarm()
    if farmConnection then farmConnection:Disconnect() end
    
    farmConnection = RunService.Heartbeat:Connect(function()
        if not isFarming then return end
        
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        
        if not hrp or not hum or hum.Health <= 0 then return end
        
        -- Tìm quái sống gần nhất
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
        
        -- Thực hiện Farm & Gom quái
        if targetMob and targetMob:FindFirstChild("HumanoidRootPart") then
            local targetHRP = targetMob.HumanoidRootPart
            
            -- Đặt nhân vật lơ lửng ngay trên đầu quái
            local safeCFrame = targetHRP.CFrame * CFrame.new(0, CONFIG.SafeDistance, 0) * CFrame.Angles(math.rad(-90), 0, 0)
            hrp.CFrame = safeCFrame
            hrp.Velocity = Vector3.zero
            
            -- Gom quái xung quanh về vị trí quái mục tiêu
            gomQuai(targetHRP.CFrame)
            
            -- Tự động đánh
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
-- 3. TẠO GIAO DIỆN UI TOGGLE
-- ==========================================
local parentTarget = (gethui and gethui()) or game:GetService("CoreGui") or LocalPlayer:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoFarmUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = parentTarget

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 140, 0, 45)
toggleBtn.Position = UDim2.new(0.05, 0, 0.4, 0)
toggleBtn.BackgroundColor3 = Color3.fromRGB(231, 76, 60)
toggleBtn.Text = "Auto Farm: OFF"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextSize = 14
toggleBtn.Font = Enum.Font.SourceSansBold
toggleBtn.Parent = screenGui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 8)
uiCorner.Parent = toggleBtn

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
