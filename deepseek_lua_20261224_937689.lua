--[[
    Beus Hub Premium v4.0.0
    - Fix hoàn toàn lỗi Aimbot giật giật / nhảy loạn (Dùng Delta-Time Lerp + Clamp)
    - Thêm Toggle Ẩn/Hiện UI trong Settings + Nút HUD nổi
    - Làm lại toàn bộ UI/UX theo phong cách macOS Liquid Glass
    - Tối ưu bố cục chống tràn (UIListLayout + Responsive UIScale)
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local MarketplaceService = game:GetService("MarketplaceService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ============================================================
-- CẤU HÌNH & THEME MACOS LIQUID GLASS
-- ============================================================
local Config = {
    HubName = "Beus Hub",
    Version = "4.0.0 Pro",
    LoadingTime = 10,
    BaseSize = Vector2.new(720, 460),
    Themes = {
        Dark = {
            WindowBg = Color3.fromRGB(26, 26, 30),
            SidebarBg = Color3.fromRGB(20, 20, 24),
            CardBg = Color3.fromRGB(38, 38, 42),
            ControlBg = Color3.fromRGB(64, 64, 70),
            Text = Color3.fromRGB(255, 255, 255),
            SubText = Color3.fromRGB(152, 152, 157),
            Accent = Color3.fromRGB(10, 132, 255),
            AccentHover = Color3.fromRGB(30, 150, 255),
            Success = Color3.fromRGB(48, 209, 88),
            Danger = Color3.fromRGB(255, 69, 58),
            Warning = Color3.fromRGB(255, 159, 10),
            Border = Color3.fromRGB(255, 255, 255),
            BorderTrans = 0.80
        },
        Light = {
            WindowBg = Color3.fromRGB(242, 242, 247),
            SidebarBg = Color3.fromRGB(228, 228, 234),
            CardBg = Color3.fromRGB(255, 255, 255),
            ControlBg = Color3.fromRGB(209, 209, 214),
            Text = Color3.fromRGB(28, 28, 30),
            SubText = Color3.fromRGB(99, 99, 102),
            Accent = Color3.fromRGB(0, 122, 255),
            AccentHover = Color3.fromRGB(0, 140, 255),
            Success = Color3.fromRGB(52, 199, 89),
            Danger = Color3.fromRGB(255, 59, 48),
            Warning = Color3.fromRGB(255, 149, 0),
            Border = Color3.fromRGB(0, 0, 0),
            BorderTrans = 0.85
        },
        Midnight = {
            WindowBg = Color3.fromRGB(14, 14, 22),
            SidebarBg = Color3.fromRGB(10, 10, 16),
            CardBg = Color3.fromRGB(22, 22, 34),
            ControlBg = Color3.fromRGB(40, 40, 58),
            Text = Color3.fromRGB(240, 240, 255),
            SubText = Color3.fromRGB(136, 136, 170),
            Accent = Color3.fromRGB(88, 86, 214),
            AccentHover = Color3.fromRGB(110, 108, 240),
            Success = Color3.fromRGB(48, 209, 88),
            Danger = Color3.fromRGB(255, 69, 58),
            Warning = Color3.fromRGB(255, 159, 10),
            Border = Color3.fromRGB(150, 150, 255),
            BorderTrans = 0.78
        }
    }
}

-- ============================================================
-- TRẠNG THÁI HỆ THỐNG
-- ============================================================
local State = {
    Accepted = false,
    Loaded = false,
    UIVisible = true,
    ActiveTab = "Status",
    AimbotOn = false,
    ESPOn = false,
    AntiAFKConn = nil,
    ESPObjects = {},
    Settings = {
        UIScale = 1,
        Theme = "Dark",
        LockFPS = 60,
        POVRadius = 120,
        NearestDist = 250,
        FixLag = false,
        AntiAFK = true,
        HitboxType = "2D",
        ESPColor = Color3.fromRGB(0, 255, 127),
        POVColor = Color3.fromRGB(255, 255, 255),
        HitboxColor = Color3.fromRGB(255, 0, 0),
        ShowUsername = true
    },
    Aimbot = {
        Type = "Normal",
        ShiftLockMode = "Cả 2",
        Rate = 100,
        TeamCheck = true,
        WallCheck = true,
        FriendsCheck = true,
        DeadCheck = true,
        Part = "Head",
        Prediction = true,
        Smoothness = 45,
        Scope = 180
    },
    ESP = {
        POV = false,
        Box = false,
        Line = false,
        Health = false,
        Name = false,
        Skeleton = false,
        Counter = false,
        Alert = false,
        Frame = false,
        Timer = false,
        Distance = false
    },
    User = {
        Speed = 16,
        JumpPower = 50,
        Noclip = false,
        WaterWalk = false,
        Fly = false,
        InfJump = false,
        SuperSpeed = false
    }
}

-- ============================================================
-- UTILS & GLASSMORPHISM
-- ============================================================
local function Create(className, props, parent)
    local inst = Instance.new(className)
    for k, v in pairs(props) do
        inst[k] = v
    end
    if parent then
        inst.Parent = parent
    end
    return inst
end

local function Tween(inst, duration, props, style, dir)
    local info = TweenInfo.new(
        duration or 0.22,
        style or Enum.EasingStyle.Quint,
        dir or Enum.EasingDirection.Out
    )
    local t = TweenService:Create(inst, info, props)
    t:Play()
    return t
end

local function GetTheme()
    return Config.Themes[State.Settings.Theme] or Config.Themes.Dark
end

local function ApplyGlass(frame, radius, theme)
    local t = theme or GetTheme()
    Create("UICorner", {CornerRadius = UDim.new(0, radius or 16)}, frame)
    local stroke = Create("UIStroke", {
        Color = t.Border,
        Transparency = t.BorderTrans,
        Thickness = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, frame)
    Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(160, 160, 175))
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.85),
            NumberSequenceKeypoint.new(0.5, 0.55),
            NumberSequenceKeypoint.new(1, 0.9)
        }),
        Rotation = 45
    }, stroke)
end

local function GetResponsiveScale()
    local vp = Camera.ViewportSize
    local sX = (vp.X * 0.90) / Config.BaseSize.X
    local sY = (vp.Y * 0.80) / Config.BaseSize.Y
    return math.clamp(math.min(sX, sY), 0.52, 1)
end

local function GetExecutorName()
    local name = "Unknown"
    pcall(function()
        if identifyexecutor then name = identifyexecutor() end
    end)
    return name
end

local function GetGameName()
    local ok, info = pcall(function()
        return MarketplaceService:GetProductInfo(game.PlaceId)
    end)
    return ok and info.Name or tostring(game.PlaceId)
end

-- ============================================================
-- FIX LAG & ANTI-AFK
-- ============================================================
local function ApplyFixLag(enable)
    if not enable then return end
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("PostEffect") or v:IsA("Atmosphere") then
                v.Enabled = false
            end
        end
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") then
                v.Enabled = false
            end
        end
    end)
end

local function UpdateAntiAFK(enable)
    if State.AntiAFKConn then
        pcall(function() State.AntiAFKConn:Disconnect() end)
        State.AntiAFKConn = nil
    end
    if enable then
        State.AntiAFKConn = LocalPlayer.Idled:Connect(function()
            pcall(function()
                local vu = game:GetService("VirtualUser")
                vu:CaptureController()
                vu:ClickButton2(Vector2.new())
            end)
        end)
    end
end

-- ============================================================
-- FIX AIMBOT GIẬT GIẬT / NHẢY LOẠN
-- Nguyên nhân cũ: Lerp hệ số quá lớn, không phụ thuộc dt, ghi đè Camera
-- Cách fix: Dùng dt chuẩn hóa + Exponential Smoothing + Clamp góc xoay
-- ============================================================
local function GetTargetPart(char)
    local partName = State.Aimbot.Part
    if partName == "Head" then
        return char:FindFirstChild("Head")
    elseif partName == "Chest" then
        return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
    elseif partName == "Neck" then
        return char:FindFirstChild("Neck") or char:FindFirstChild("Head")
    end
    return char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
end

local function IsWallBlocked(camPos, targetPart)
    if not State.Aimbot.WallCheck then return false end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LocalPlayer.Character, targetPart.Parent, Camera}
    local res = Workspace:Raycast(camPos, targetPart.Position - camPos, params)
    return res ~= nil
end

local function GetAimTarget()
    local bestPart, bestScore = nil, math.huge
    local camPos = Camera.CFrame.Position
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local char = plr.Character
            local hum = char:FindFirstChildOfClass("Humanoid")
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hum and hrp and hum.Health > 0 then
                local valid = true
                if State.Aimbot.TeamCheck and plr.Team ~= nil and plr.Team == LocalPlayer.Team then valid = false end
                if State.Aimbot.FriendsCheck and LocalPlayer:IsFriendsWith(plr.UserId) then valid = false end
                if State.Aimbot.DeadCheck and hum.Health <= 0 then valid = false end

                if valid then
                    local part = GetTargetPart(char)
                    if part then
                        local dist = (part.Position - camPos).Magnitude
                        if dist <= State.Aimbot.Scope then
                            local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                            if onScreen then
                                local distCenter = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                                local inPOV = (State.Aimbot.Type ~= "POV") or (distCenter <= State.Settings.POVRadius)

                                if inPOV and not IsWallBlocked(camPos, part) then
                                    local score = dist
                                    if State.Aimbot.Type == "POV" then score = distCenter
                                    elseif State.Aimbot.Type == "Low HP" then score = hum.Health * 10 + dist * 0.1
                                    elseif State.Aimbot.Type == "Nearest" and dist > State.Settings.NearestDist then valid = false end

                                    if valid and score < bestScore then
                                        bestScore = score
                                        bestPart = part
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return bestPart
end

-- Biến lưu mục tiêu hiện tại để giữ mục tiêu ổn định (chống nhảy loạn khi có nhiều mục tiêu)
local lockedTargetPart = nil
local lockedTargetTime = 0
local currentAimPos = nil

local function AimStep(dt)
    if not State.Loaded or not State.Accepted or not State.AimbotOn then
        lockedTargetPart = nil
        currentAimPos = nil
        return
    end

    dt = math.clamp(dt, 0.001, 0.05)
    local now = tick()

    -- Chỉ đổi mục tiêu mỗi 0.25s nếu mục tiêu cũ chết hoặc mất tích
    local target = lockedTargetPart
    local validLock = target and target.Parent and target.Parent:FindFirstChildOfClass("Humanoid") and target.Parent:FindFirstChildOfClass("Humanoid").Health > 0
    if not validLock or (now - lockedTargetTime > 0.25) then
        local newTarget = GetAimTarget()
        if newTarget then
            lockedTargetPart = newTarget
            lockedTargetTime = now
            target = newTarget
        else
            lockedTargetPart = nil
            target = nil
        end
    end

    if target then
        local aimPos = target.Position
        if State.Aimbot.Prediction then
            local root = target.Parent and target.Parent:FindFirstChild("HumanoidRootPart")
            if root then
                -- Giảm hệ số dự đoán để tránh giật
                aimPos += root.AssemblyLinearVelocity * 0.08
            end
        end

        -- Làm mượt vị trí ngắm (Damping) để không nhảy loạn
        if not currentAimPos then
            currentAimPos = aimPos
        else
            currentAimPos = currentAimPos:Lerp(aimPos, math.clamp(dt * 14, 0.05, 0.5))
        end

        -- Tính hệ số mượt chuẩn theo thời gian thực (60fps chuẩn hóa)
        local smooth = State.Aimbot.Smoothness / 100
        local rate = State.Aimbot.Rate / 100
        local baseAlpha = 1 - smooth
        local alpha = 1 - math.exp(-baseAlpha * rate * 18 * dt)

        local camPos = Camera.CFrame.Position
        local desiredDir = (currentAimPos - camPos).Unit

        -- Giới hạn góc xoay tối đa mỗi frame để chống giật/nhảy 180 độ
        local currentLook = Camera.CFrame.LookVector
        local dot = math.clamp(currentLook:Dot(desiredDir), -1, 1)
        local angle = math.acos(dot)

        local maxStepAngle = math.rad(22) * (0.5 + rate)
        local finalDir = desiredDir
        if angle > maxStepAngle then
            local t = maxStepAngle / angle
            finalDir = currentLook:Lerp(desiredDir, t).Unit
        else
            finalDir = currentLook:Lerp(desiredDir, math.clamp(alpha, 0.02, 0.85)).Unit
        end

        Camera.CFrame = CFrame.new(camPos, camPos + finalDir)
    else
        currentAimPos = nil
    end
end

-- ============================================================
-- LOGIC ESP & USER MODIFIERS
-- ============================================================
local function ClearESP()
    for _, obj in ipairs(State.ESPObjects) do
        pcall(function() obj:Destroy() end)
    end
    State.ESPObjects = {}
end

local function UpdateESP()
    ClearESP()
    if not State.ESPOn then return end
    local layer = CoreGui:FindFirstChild("BeusESPLayer")
    if not layer then return end

    local camPos = Camera.CFrame.Position
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    if State.ESP.POV then
        local r = State.Settings.POVRadius
        local circle = Create("Frame", {
            Size = UDim2.new(0, r * 2, 0, r * 2),
            Position = UDim2.new(0.5, -r, 0.5, -r),
            BackgroundTransparency = 1,
            ZIndex = 5
        }, layer)
        Create("UICorner", {CornerRadius = UDim.new(1, 0)}, circle)
        Create("UIStroke", {Color = State.Settings.POVColor, Thickness = 1.5, Transparency = 0.35}, circle)
        table.insert(State.ESPObjects, circle)
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local char = plr.Character
            local hum = char:FindFirstChildOfClass("Humanoid")
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local head = char:FindFirstChild("Head")
            if hum and hrp and head then
                local rootPos, rootOn = Camera:WorldToViewportPoint(hrp.Position)
                local headPos, headOn = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.6, 0))
                local dist = (hrp.Position - camPos).Magnitude

                if (rootOn or headOn) and dist <= 1000 then
                    local height = math.max(math.abs(rootPos.Y - headPos.Y), 24)
                    local width = height * 0.55
                    local topX = rootPos.X - width / 2
                    local topY = headPos.Y

                    if State.ESP.Box then
                        local box = Create("Frame", {
                            Size = UDim2.new(0, width, 0, height),
                            Position = UDim2.new(0, topX, 0, topY),
                            BackgroundTransparency = 1,
                            ZIndex = 6
                        }, layer)
                        Create("UIStroke", {Color = State.Settings.ESPColor, Thickness = 1.5}, box)
                        table.insert(State.ESPObjects, box)
                    end

                    if State.ESP.Line then
                        local dx, dy = rootPos.X - center.X, rootPos.Y - center.Y
                        local line = Create("Frame", {
                            Size = UDim2.new(0, 1, 0, math.sqrt(dx * dx + dy * dy)),
                            Position = UDim2.new(0, center.X, 0, center.Y),
                            AnchorPoint = Vector2.new(0, 0.5),
                            Rotation = math.deg(math.atan2(dy, dx)) + 90,
                            BackgroundColor3 = State.Settings.ESPColor,
                            BorderSizePixel = 0,
                            ZIndex = 6
                        }, layer)
                        table.insert(State.ESPObjects, line)
                    end

                    if State.ESP.Health then
                        local hpBg = Create("Frame", {
                            Size = UDim2.new(0, 4, 0, height),
                            Position = UDim2.new(0, topX - 7, 0, topY),
                            BackgroundColor3 = Color3.fromRGB(30, 30, 30),
                            BorderSizePixel = 0,
                            ZIndex = 6
                        }, layer)
                        local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                        local hpFill = Create("Frame", {
                            Size = UDim2.new(1, 0, ratio, 0),
                            Position = UDim2.new(0, 0, 1 - ratio, 0),
                            BackgroundColor3 = Color3.fromRGB(48, 209, 88):Lerp(Color3.fromRGB(255, 69, 58), 1 - ratio),
                            BorderSizePixel = 0,
                            ZIndex = 7
                        }, hpBg)
                        table.insert(State.ESPObjects, hpBg)
                        table.insert(State.ESPObjects, hpFill)
                    end

                    if State.ESP.Name or State.Settings.ShowUsername then
                        local tag = Create("TextLabel", {
                            Size = UDim2.new(0, 160, 0, 16),
                            Position = UDim2.new(0, topX + width / 2 - 80, 0, topY - 18),
                            BackgroundTransparency = 1,
                            Text = plr.Name,
                            TextColor3 = State.Settings.ESPColor,
                            TextStrokeTransparency = 0.4,
                            Font = Enum.Font.GothamBold,
                            TextSize = 12,
                            ZIndex = 7
                        }, layer)
                        table.insert(State.ESPObjects, tag)
                    end

                    if State.ESP.Distance then
                        local dTag = Create("TextLabel", {
                            Size = UDim2.new(0, 80, 0, 14),
                            Position = UDim2.new(0, topX + width / 2 - 40, 0, topY + height + 3),
                            BackgroundTransparency = 1,
                            Text = string.format("[%dm]", math.floor(dist)),
                            TextColor3 = Color3.fromRGB(255, 255, 255),
                            Font = Enum.Font.Code,
                            TextSize = 11,
                            ZIndex = 7
                        }, layer)
                        table.insert(State.ESPObjects, dTag)
                    end
                end
            end
        end
    end
end

local flyVel, flyGyro = nil
local function UpdateUserModifiers()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then return end

    hum.WalkSpeed = State.User.SuperSpeed and 140 or State.User.Speed
    hum.JumpPower = State.User.JumpPower
    hum.UseJumpPower = true

    if State.User.Noclip then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end

    if State.User.Fly then
        if not flyVel then
            flyVel = Create("BodyVelocity", {P = 10000, MaxForce = Vector3.new(1e5, 1e5, 1e5), Velocity = Vector3.new(0, 0, 0)}, hrp)
            flyGyro = Create("BodyGyro", {P = 10000, MaxTorque = Vector3.new(1e5, 1e5, 1e5), CFrame = hrp.CFrame}, hrp)
        end
        local dir = Vector3.new()
        local camCF = Camera.CFrame
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
        flyVel.Velocity = dir * 80
        flyGyro.CFrame = camCF
    else
        if flyVel then flyVel:Destroy() flyVel = nil end
        if flyGyro then flyGyro:Destroy() flyGyro = nil end
    end
end

RunService.RenderStepped:Connect(function()
    if State.Loaded and State.Accepted then
        UpdateUserModifiers()
    end
end)

task.spawn(function()
    while task.wait(0.08) do
        if State.Loaded and State.Accepted then
            UpdateESP()
        end
    end
end)

-- ============================================================
-- LÀM LẠI TOÀN BỘ UI / UX MACOS LIQUID GLASS
-- ============================================================
local MainUI, FloatingBtn, WindowScaleObj = nil, nil, nil

local function ToggleUIVisibility(force)
    if not MainUI then return end
    local target = force ~= nil and force or (not State.UIVisible)
    State.UIVisible = target
    if target then
        MainUI.Enabled = true
        if FloatingBtn then FloatingBtn.Visible = false end
    else
        MainUI.Enabled = false
        if FloatingBtn then FloatingBtn.Visible = true end
    end
end

local function BuildHubUI()
    local t = GetTheme()
    local screenGui = Create("ScreenGui", {
        Name = "BeusHubMain",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = false
    }, CoreGui)

    Create("ScreenGui", {
        Name = "BeusESPLayer",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true
    }, CoreGui)

    -- Nút nổi HUD để mở lại UI khi đã ẩn
    local floatBtn = Create("TextButton", {
        Name = "BeusFloatingHUD",
        Size = UDim2.new(0, 52, 0, 52),
        Position = UDim2.new(0, 18, 0.5, -26),
        BackgroundColor3 = t.CardBg,
        BackgroundTransparency = 0.08,
        Text = "B",
        TextColor3 = t.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 22,
        AutoButtonColor = false,
        Visible = false,
        ZIndex = 999
    }, screenGui)
    ApplyGlass(floatBtn, 26, t)
    floatBtn.MouseButton1Click:Connect(function()
        ToggleUIVisibility(true)
    end)
    FloatingBtn = floatBtn

    -- Backdrop mờ
    Create("Frame", {
        Name = "Backdrop",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.55,
        ZIndex = 1
    }, screenGui)

    -- Cửa sổ chính
    local Window = Create("Frame", {
        Name = "Window",
        Size = UDim2.new(0, Config.BaseSize.X, 0, Config.BaseSize.Y),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = t.WindowBg,
        BackgroundTransparency = 0.03,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 2
    }, screenGui)
    ApplyGlass(Window, 18, t)

    WindowScaleObj = Create("UIScale", {Scale = GetResponsiveScale()}, Window)

    -- Thanh tiêu đề macOS (Traffic Lights + Title)
    local TitleBar = Create("Frame", {
        Name = "TitleBar",
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundTransparency = 1,
        ZIndex = 3
    }, Window)

    -- Nút đỏ (Ẩn UI)
    local btnClose = Create("TextButton", {
        Size = UDim2.new(0, 12, 0, 12),
        Position = UDim2.new(0, 16, 0.5, -6),
        BackgroundColor3 = t.Danger,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 4
    }, TitleBar)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, btnClose)

    -- Nút vàng (Thu nhỏ xuống HUD)
    local btnMin = Create("TextButton", {
        Size = UDim2.new(0, 12, 0, 12),
        Position = UDim2.new(0, 34, 0.5, -6),
        BackgroundColor3 = t.Warning,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 4
    }, TitleBar)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, btnMin)

    -- Nút xanh (Đổi kích thước)
    local btnMax = Create("TextButton", {
        Size = UDim2.new(0, 12, 0, 12),
        Position = UDim2.new(0, 52, 0.5, -6),
        BackgroundColor3 = t.Success,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 4
    }, TitleBar)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, btnMax)

    Create("TextLabel", {
        Size = UDim2.new(0, 260, 1, 0),
        Position = UDim2.new(0.5, -130, 0, 0),
        BackgroundTransparency = 1,
        Text = Config.HubName .. " • " .. Config.Version,
        TextColor3 = t.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        ZIndex = 4
    }, TitleBar)

    -- Sidebar chuẩn Apple
    local Sidebar = Create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, 172, 1, -44),
        Position = UDim2.new(0, 0, 0, 44),
        BackgroundColor3 = t.SidebarBg,
        BackgroundTransparency = 0.22,
        BorderSizePixel = 0,
        ZIndex = 3
    }, Window)

    local SearchBox = Create("Frame", {
        Size = UDim2.new(1, -20, 0, 30),
        Position = UDim2.new(0, 10, 0, 10),
        BackgroundColor3 = t.ControlBg,
        BackgroundTransparency = 0.35,
        ZIndex = 4
    }, Sidebar)
    Create("UICorner", {CornerRadius = UDim.new(0, 8)}, SearchBox)
    Create("TextLabel", {
        Size = UDim2.new(1, -12, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1,
        Text = "Search...",
        TextColor3 = t.SubText,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5
    }, SearchBox)

    -- Khu vực nội dung chính
    local ContentContainer = Create("Frame", {
        Name = "ContentContainer",
        Size = UDim2.new(1, -172, 1, -44),
        Position = UDim2.new(0, 172, 0, 44),
        BackgroundTransparency = 1,
        ZIndex = 3
    }, Window)

    local Scroll = Create("ScrollingFrame", {
        Name = "Scroll",
        Size = UDim2.new(1, -14, 1, -14),
        Position = UDim2.new(0, 7, 0, 7),
        BackgroundTransparency = 1,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = t.SubText,
        ZIndex = 4
    }, ContentContainer)

    Create("UIPadding", {
        PaddingTop = UDim.new(0, 6),
        PaddingBottom = UDim.new(0, 18),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8)
    }, Scroll)

    Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8),
        HorizontalAlignment = Enum.HorizontalAlignment.Center
    }, Scroll)

    local order = 0
    local function NextOrder() order += 1 return order end

    local function AddSection(title)
        Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 22),
            BackgroundTransparency = 1,
            LayoutOrder = NextOrder(),
            Text = title,
            TextColor3 = t.SubText,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 5
        }, Scroll)
    end

    local function AddToggle(labelText, defaultVal, callback)
        local row = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 36),
            BackgroundColor3 = t.CardBg,
            BackgroundTransparency = 0.25,
            LayoutOrder = NextOrder(),
            ZIndex = 5
        }, Scroll)
        Create("UICorner", {CornerRadius = UDim.new(0, 10)}, row)

        Create("TextLabel", {
            Size = UDim2.new(1, -64, 1, 0),
            Position = UDim2.new(0, 12, 0, 0),
            BackgroundTransparency = 1,
            Text = labelText,
            TextColor3 = t.Text,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6
        }, row)

        local toggle = Create("TextButton", {
            Size = UDim2.new(0, 40, 0, 22),
            Position = UDim2.new(1, -48, 0.5, -11),
            BackgroundColor3 = defaultVal and t.Accent or t.ControlBg,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 6
        }, row)
        Create("UICorner", {CornerRadius = UDim.new(1, 0)}, toggle)

        local knob = Create("Frame", {
            Size = UDim2.new(0, 18, 0, 18),
            Position = UDim2.new(0, defaultVal and 20 or 2, 0.5, -9),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            ZIndex = 7
        }, toggle)
        Create("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)

        local isOn = defaultVal
        toggle.MouseButton1Click:Connect(function()
            isOn = not isOn
            Tween(toggle, 0.18, {BackgroundColor3 = isOn and t.Accent or t.ControlBg})
            Tween(knob, 0.18, {Position = UDim2.new(0, isOn and 20 or 2, 0.5, -9)})
            if callback then callback(isOn) end
        end)
    end

    local function AddSlider(labelText, minVal, maxVal, defaultVal, callback)
        local row = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 46),
            BackgroundColor3 = t.CardBg,
            BackgroundTransparency = 0.25,
            LayoutOrder = NextOrder(),
            ZIndex = 5
        }, Scroll)
        Create("UICorner", {CornerRadius = UDim.new(0, 10)}, row)

        Create("TextLabel", {
            Size = UDim2.new(1, -70, 0, 18),
            Position = UDim2.new(0, 12, 0, 4),
            BackgroundTransparency = 1,
            Text = labelText,
            TextColor3 = t.Text,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6
        }, row)

        local valLabel = Create("TextLabel", {
            Size = UDim2.new(0, 56, 0, 18),
            Position = UDim2.new(1, -66, 0, 4),
            BackgroundTransparency = 1,
            Text = tostring(defaultVal),
            TextColor3 = t.Accent,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 6
        }, row)

        local bar = Create("Frame", {
            Size = UDim2.new(1, -24, 0, 6),
            Position = UDim2.new(0, 12, 1, -13),
            BackgroundColor3 = t.ControlBg,
            ZIndex = 6
        }, row)
        Create("UICorner", {CornerRadius = UDim.new(1, 0)}, bar)

        local initRatio = (defaultVal - minVal) / math.max(maxVal - minVal, 1)
        local fill = Create("Frame", {
            Size = UDim2.new(initRatio, 0, 1, 0),
            BackgroundColor3 = t.Accent,
            ZIndex = 7
        }, bar)
        Create("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)

        local knob = Create("Frame", {
            Size = UDim2.new(0, 12, 0, 12),
            Position = UDim2.new(initRatio, -6, 0.5, -6),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            ZIndex = 8
        }, bar)
        Create("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)

        local dragging = false
        bar.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging = true
            end
        end)
        UserInputService.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
        UserInputService.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local p = math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
                local v = math.floor(minVal + p * (maxVal - minVal))
                valLabel.Text = tostring(v)
                fill.Size = UDim2.new(p, 0, 1, 0)
                knob.Position = UDim2.new(p, -6, 0.5, -6)
                if callback then callback(v) end
            end
        end)
    end

    local function AddDropdown(labelText, options, defaultVal, callback)
        local row = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 36),
            BackgroundColor3 = t.CardBg,
            BackgroundTransparency = 0.25,
            LayoutOrder = NextOrder(),
            ZIndex = 5
        }, Scroll)
        Create("UICorner", {CornerRadius = UDim.new(0, 10)}, row)

        Create("TextLabel", {
            Size = UDim2.new(1, -124, 1, 0),
            Position = UDim2.new(0, 12, 0, 0),
            BackgroundTransparency = 1,
            Text = labelText,
            TextColor3 = t.Text,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6
        }, row)

        local btn = Create("TextButton", {
            Size = UDim2.new(0, 106, 0, 24),
            Position = UDim2.new(1, -114, 0.5, -12),
            BackgroundColor3 = t.ControlBg,
            Text = defaultVal,
            TextColor3 = t.Text,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            TextTruncate = Enum.TextTruncate.AtEnd,
            AutoButtonColor = false,
            ZIndex = 6
        }, row)
        Create("UICorner", {CornerRadius = UDim.new(0, 6)}, btn)

        local idx = 1
        for i, opt in ipairs(options) do
            if opt == defaultVal then idx = i end
        end

        btn.MouseButton1Click:Connect(function()
            idx = idx % #options + 1
            btn.Text = options[idx]
            if callback then callback(options[idx]) end
        end)
    end

    local function LoadTab(tabName)
        for _, child in ipairs(Scroll:GetChildren()) do
            if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
                child:Destroy()
            end
        end
        order = 0

        if tabName == "Status" then
            Create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 120),
                BackgroundTransparency = 1,
                LayoutOrder = NextOrder(),
                Text = "Waiting for Release...",
                TextColor3 = t.SubText,
                Font = Enum.Font.GothamBold,
                TextSize = 18,
                ZIndex = 5
            }, Scroll)

        elseif tabName == "Settings" then
            AddSection("GIAO DIỆN & HIỆU NĂNG")
            AddToggle("Ẩn / Hiện Toàn Bộ UI (Hide UI)", State.UIVisible, function(v)
                ToggleUIVisibility(v)
            end)
            AddSlider("Tỉ lệ UI (Scale)", 0.6, 1.3, State.Settings.UIScale, function(v)
                State.Settings.UIScale = v
                if WindowScaleObj then
                    WindowScaleObj.Scale = GetResponsiveScale() * v
                end
            end)
            AddDropdown("Theme", {"Dark", "Light", "Midnight"}, State.Settings.Theme, function(v)
                State.Settings.Theme = v
            end)
            AddSlider("Lock FPS", 30, 240, State.Settings.LockFPS, function(v)
                State.Settings.LockFPS = v
            end)
            AddToggle("Fix Lag", State.Settings.FixLag, function(v)
                State.Settings.FixLag = v
                ApplyFixLag(v)
            end)
            AddToggle("ANTI-AFK", State.Settings.AntiAFK, function(v)
                State.Settings.AntiAFK = v
                UpdateAntiAFK(v)
            end)

            AddSection("ĐỊNH VỊ & MÀU SẮC")
            AddDropdown("Hitbox Type", {"2D", "3D", "Hộp"}, State.Settings.HitboxType, function(v)
                State.Settings.HitboxType = v
            end)
            AddSlider("Vòng POV (Max 360)", 10, 360, State.Settings.POVRadius, function(v)
                State.Settings.POVRadius = v
            end)
            AddSlider("Nearest (Số Mét)", 50, 1000, State.Settings.NearestDist, function(v)
                State.Settings.NearestDist = v
            end)
            AddToggle("Hiện Tên Người Dùng", State.Settings.ShowUsername, function(v)
                State.Settings.ShowUsername = v
            end)

        elseif tabName == "Aimbot" then
            AddSection("CÀI ĐẶT AIMBOT (ĐÃ FIX GIẬT)")
            AddToggle("Turn On Aimbot", State.AimbotOn, function(v) State.AimbotOn = v end)
            AddDropdown("Aimbot Type", {"Normal", "Nearest", "POV", "Low HP"}, State.Aimbot.Type, function(v) State.Aimbot.Type = v end)
            AddDropdown("Shift Lock Mode", {"Có Shift Lock", "Không Shift Lock", "Cả 2"}, State.Aimbot.ShiftLockMode, function(v) State.Aimbot.ShiftLockMode = v end)
            AddSlider("Aimbot Rate %", 1, 100, State.Aimbot.Rate, function(v) State.Aimbot.Rate = v end)
            AddToggle("Team Check", State.Aimbot.TeamCheck, function(v) State.Aimbot.TeamCheck = v end)
            AddToggle("Wall Check", State.Aimbot.WallCheck, function(v) State.Aimbot.WallCheck = v end)
            AddToggle("Friends Check", State.Aimbot.FriendsCheck, function(v) State.Aimbot.FriendsCheck = v end)
            AddToggle("Check Dead", State.Aimbot.DeadCheck, function(v) State.Aimbot.DeadCheck = v end)
            AddDropdown("Aimbot Part", {"Head", "Chest", "Neck"}, State.Aimbot.Part, function(v) State.Aimbot.Part = v end)
            AddToggle("Prediction", State.Aimbot.Prediction, function(v) State.Aimbot.Prediction = v end)
            AddSlider("Aimbot Smoothness %", 1, 100, State.Aimbot.Smoothness, function(v) State.Aimbot.Smoothness = v end)
            AddSlider("Scope", 10, 500, State.Aimbot.Scope, function(v) State.Aimbot.Scope = v end)

        elseif tabName == "ESP" then
            AddSection("CÀI ĐẶT ESP")
            AddToggle("ESP Enabled", State.ESPOn, function(v) State.ESPOn = v end)
            AddToggle("POV", State.ESP.POV, function(v) State.ESP.POV = v end)
            AddToggle("ESP Box", State.ESP.Box, function(v) State.ESP.Box = v end)
            AddToggle("ESP Line", State.ESP.Line, function(v) State.ESP.Line = v end)
            AddToggle("ESP Health", State.ESP.Health, function(v) State.ESP.Health = v end)
            AddToggle("ESP Name", State.ESP.Name, function(v) State.ESP.Name = v end)
            AddToggle("ESP Skeleton", State.ESP.Skeleton, function(v) State.ESP.Skeleton = v end)
            AddToggle("ESP Counter", State.ESP.Counter, function(v) State.ESP.Counter = v end)
            AddToggle("ESP Alert", State.ESP.Alert, function(v) State.ESP.Alert = v end)
            AddToggle("ESP Khung", State.ESP.Frame, function(v) State.ESP.Frame = v end)
            AddToggle("ESP Timer [Minecraft]", State.ESP.Timer, function(v) State.ESP.Timer = v end)
            AddToggle("ESP Distance", State.ESP.Distance, function(v) State.ESP.Distance = v end)

        elseif tabName == "User" then
            AddSection("DI CHUYỂN & HỖ TRỢ")
            AddSlider("Speed", 16, 200, State.User.Speed, function(v) State.User.Speed = v end)
            AddSlider("High Jump", 50, 300, State.User.JumpPower, function(v) State.User.JumpPower = v end)
            AddToggle("Walking Through Walls", State.User.Noclip, function(v) State.User.Noclip = v end)
            AddToggle("Walking on Water", State.User.WaterWalk, function(v) State.User.WaterWalk = v end)
            AddToggle("Fly", State.User.Fly, function(v) State.User.Fly = v end)
            AddToggle("Infinite Jump [Risk]", State.User.InfJump, function(v) State.User.InfJump = v end)
            AddToggle("Super Speed [Risk]", State.User.SuperSpeed, function(v) State.User.SuperSpeed = v end)

        elseif tabName == "Info" then
            AddSection("THÔNG TIN HỆ THỐNG")
            AddDropdown("Game Đang Chơi", {GetGameName()}, GetGameName(), function() end)
            AddDropdown("Executor Đang Dùng", {GetExecutorName()}, GetExecutorName(), function() end)
            AddDropdown("Phiên Bản Hub", {Config.Version}, Config.Version, function() end)
        end
    end

    local TabsList = {
        {Name = "Status", Icon = "●"},
        {Name = "Settings", Icon = "⚙"},
        {Name = "Aimbot", Icon = "◎"},
        {Name = "ESP", Icon = "◉"},
        {Name = "User", Icon = "◆"},
        {Name = "Info", Icon = "ℹ"}
    }
    local TabButtons = {}

    for i, tab in ipairs(TabsList) do
        local btn = Create("TextButton", {
            Size = UDim2.new(1, -16, 0, 34),
            Position = UDim2.new(0, 8, 0, 48 + (i - 1) * 38),
            BackgroundColor3 = t.Accent,
            BackgroundTransparency = (i == 1) and 0.12 or 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 4
        }, Sidebar)
        Create("UICorner", {CornerRadius = UDim.new(0, 8)}, btn)

        Create("TextLabel", {
            Size = UDim2.new(1, -12, 1, 0),
            Position = UDim2.new(0, 10, 0, 0),
            BackgroundTransparency = 1,
            Text = tab.Icon .. "  " .. tab.Name,
            TextColor3 = t.Text,
            Font = Enum.Font.GothamMedium,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 5
        }, btn)

        TabButtons[tab.Name] = btn

        btn.MouseButton1Click:Connect(function()
            State.ActiveTab = tab.Name
            for name, b in pairs(TabButtons) do
                Tween(b, 0.18, {BackgroundTransparency = (name == tab.Name) and 0.12 or 1})
            end
            LoadTab(tab.Name)
        end)
    end

    LoadTab("Status")

    -- Kéo thả cửa sổ
    local dragging, dragStart, startPos
    TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = Window.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            Window.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)

    -- Nút đỏ = Ẩn UI xuống nút HUD nổi
    btnClose.MouseButton1Click:Connect(function()
        ToggleUIVisibility(false)
    end)
    -- Nút vàng = Thu nhỏ HUD
    btnMin.MouseButton1Click:Connect(function()
        ToggleUIVisibility(false)
    end)
    -- Nút xanh = Đổi kích thước
    btnMax.MouseButton1Click:Connect(function()
        local maxed = Config.BaseSize.X == 720
        local newSize = maxed and Vector2.new(600, 400) or Vector2.new(820, 520)
        Tween(Window, 0.22, {Size = UDim2.new(0, newSize.X, 0, newSize.Y)})
        Config.BaseSize = newSize
    end)

    Camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        if WindowScaleObj then
            WindowScaleObj.Scale = GetResponsiveScale() * State.Settings.UIScale
        end
    end)

    MainUI = screenGui
    return screenGui
end

-- ============================================================
-- LÀM LẠI TERMS DIALOG (MACOS ALERT SHEET)
-- ============================================================
local function ShowTermsDialog(onAccept)
    local t = GetTheme()
    local gui = Create("ScreenGui", {
        Name = "BeusTermsDialog",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true
    }, CoreGui)

    Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.5,
        ZIndex = 1
    }, gui)

    local dialog = Create("Frame", {
        Size = UDim2.new(0, 340, 0, 200),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = t.WindowBg,
        BackgroundTransparency = 0.03,
        BorderSizePixel = 0,
        ZIndex = 2
    }, gui)
    ApplyGlass(dialog, 18, t)
    Create("UIScale", {Scale = math.clamp(GetResponsiveScale(), 0.65, 1)}, dialog)

    Create("TextLabel", {
        Size = UDim2.new(1, -32, 0, 26),
        Position = UDim2.new(0, 16, 0, 22),
        BackgroundTransparency = 1,
        Text = Config.HubName,
        TextColor3 = t.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 19,
        ZIndex = 3
    }, dialog)

    Create("TextLabel", {
        Size = UDim2.new(1, -32, 0, 20),
        Position = UDim2.new(0, 16, 0, 56),
        BackgroundTransparency = 1,
        Text = "Accept the Hub's Terms",
        TextColor3 = t.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3
    }, dialog)

    Create("TextLabel", {
        Size = UDim2.new(1, -32, 0, 36),
        Position = UDim2.new(0, 16, 0, 82),
        BackgroundTransparency = 1,
        Text = "We are not responsible for your account.",
        TextColor3 = t.SubText,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3
    }, dialog)

    local yesBtn = Create("TextButton", {
        Size = UDim2.new(0, 146, 0, 34),
        Position = UDim2.new(0, 16, 1, -48),
        BackgroundColor3 = t.Accent,
        Text = "Yes / Tiếp Tục",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        AutoButtonColor = false,
        ZIndex = 3
    }, dialog)
    Create("UICorner", {CornerRadius = UDim.new(0, 10)}, yesBtn)

    local noBtn = Create("TextButton", {
        Size = UDim2.new(0, 146, 0, 34),
        Position = UDim2.new(1, -162, 1, -48),
        BackgroundColor3 = t.Danger,
        Text = "No / Kick",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        AutoButtonColor = false,
        ZIndex = 3
    }, dialog)
    Create("UICorner", {CornerRadius = UDim.new(0, 10)}, noBtn)

    yesBtn.MouseButton1Click:Connect(function()
        State.Accepted = true
        gui:Destroy()
        if onAccept then onAccept() end
    end)

    noBtn.MouseButton1Click:Connect(function()
        LocalPlayer:Kick("User Does Not Accept Terms")
    end)
end

-- ============================================================
-- LÀM LẠI LOADING UI (10 GIÂY)
-- ============================================================
local function ShowLoading(onComplete)
    local gui = Create("ScreenGui", {
        Name = "BeusLoading",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true
    }, CoreGui)

    local bg = Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(10, 10, 14),
        ZIndex = 1
    }, gui)

    local card = Create("Frame", {
        Size = UDim2.new(0, 360, 0, 160),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(24, 24, 30),
        BackgroundTransparency = 0.05,
        ZIndex = 2
    }, bg)
    ApplyGlass(card, 18, Config.Themes.Dark)
    Create("UIScale", {Scale = math.clamp(GetResponsiveScale(), 0.68, 1)}, card)

    Create("TextLabel", {
        Size = UDim2.new(1, -32, 0, 30),
        Position = UDim2.new(0, 16, 0, 18),
        BackgroundTransparency = 1,
        Text = "Loading " .. Config.HubName .. "...",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 18,
        ZIndex = 3
    }, card)

    local barBg = Create("Frame", {
        Size = UDim2.new(1, -32, 0, 6),
        Position = UDim2.new(0, 16, 0, 70),
        BackgroundColor3 = Color3.fromRGB(44, 44, 52),
        ZIndex = 3
    }, card)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, barBg)

    local barFill = Create("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(10, 132, 255),
        ZIndex = 4
    }, barBg)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, barFill)

    local totalSteps = Config.LoadingTime * 10
    for i = 1, totalSteps do
        barFill.Size = UDim2.new(i / totalSteps, 0, 1, 0)
        task.wait(0.1)
    end

    Create("TextLabel", {
        Size = UDim2.new(1, -32, 0, 24),
        Position = UDim2.new(0, 16, 0, 92),
        BackgroundTransparency = 1,
        Text = "[ " .. Config.HubName .. " ] Loaded Success...",
        TextColor3 = Color3.fromRGB(48, 209, 88),
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        ZIndex = 3
    }, card)

    task.wait(1.5)
    gui:Destroy()
    if onComplete then onComplete() end
end

-- ============================================================
-- LÀM LẠI THÔNG BÁO WELCOME (APPLE NOTIFICATION)
-- ============================================================
local function ShowWelcomeNotification()
    local t = GetTheme()
    local gui = Create("ScreenGui", {
        Name = "BeusWelcomeNoti",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true
    }, CoreGui)

    local frame = Create("Frame", {
        Size = UDim2.new(0, 280, 0, 64),
        Position = UDim2.new(1, 320, 0, 56),
        BackgroundColor3 = t.CardBg,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        ZIndex = 10
    }, gui)
    ApplyGlass(frame, 14, t)
    Create("UIScale", {Scale = math.clamp(GetResponsiveScale(), 0.72, 1)}, frame)

    Create("TextLabel", {
        Size = UDim2.new(1, -24, 0, 22),
        Position = UDim2.new(0, 12, 0, 10),
        BackgroundTransparency = 1,
        Text = "Chào mừng đến với " .. Config.HubName,
        TextColor3 = t.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 11
    }, frame)

    Create("TextLabel", {
        Size = UDim2.new(1, -24, 0, 18),
        Position = UDim2.new(0, 12, 0, 34),
        BackgroundTransparency = 1,
        Text = "Nhấn RightShift hoặc nút B để ẩn/hiện UI",
        TextColor3 = t.SubText,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 11
    }, frame)

    Tween(frame, 0.4, {Position = UDim2.new(1, -296, 0, 56)}, Enum.EasingStyle.Back)
    task.wait(4)
    Tween(frame, 0.3, {Position = UDim2.new(1, 320, 0, 56)})
    task.wait(0.3)
    gui:Destroy()
end

-- ============================================================
-- KHỞI CHẠY CHÍNH
-- ============================================================
local function Bootstrap()
    ShowLoading(function()
        ShowTermsDialog(function()
            BuildHubUI()
            State.Loaded = true
            UpdateAntiAFK(State.Settings.AntiAFK)

            -- Aimbot chạy ở RenderPriority Camera + 1 (đã sửa chống giật)
            RunService:BindToRenderStep("BeusAimbotStep", Enum.RenderPriority.Camera.Value + 1, AimStep)

            ShowWelcomeNotification()

            UserInputService.InputBegan:Connect(function(input, processed)
                if processed then return end
                if input.KeyCode == Enum.KeyCode.RightShift then
                    ToggleUIVisibility()
                end
            end)
        end)
    end)
end

Bootstrap()