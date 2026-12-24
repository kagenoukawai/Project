--[[
    Beus Hub Premium v2.0.0
    Nền tảng: Roblox Universal
    Giao diện: macOS Liquid Glass (Dark/Light/Glass)
    Chức năng: Aimbot, ESP, User Modifiers, Settings, Info
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ============================================================
-- CẤU HÌNH HỆ THỐNG (CONFIG)
-- ============================================================
local Config = {
    HubName = "Beus Hub",
    Version = "2.0.0 Pro",
    LoadingTime = 10,
    Themes = {
        Dark = {
            WindowBg = Color3.fromRGB(28, 28, 32),
            SidebarBg = Color3.fromRGB(22, 22, 26),
            CardBg = Color3.fromRGB(44, 44, 48),
            ControlBg = Color3.fromRGB(68, 68, 72),
            Text = Color3.fromRGB(255, 255, 255),
            SubText = Color3.fromRGB(152, 152, 157),
            Accent = Color3.fromRGB(10, 132, 255),
            Success = Color3.fromRGB(48, 209, 88),
            Danger = Color3.fromRGB(255, 69, 58),
            Warning = Color3.fromRGB(255, 159, 10),
            Border = Color3.fromRGB(255, 255, 255),
            BorderTransparency = 0.82
        },
        Light = {
            WindowBg = Color3.fromRGB(242, 242, 247),
            SidebarBg = Color3.fromRGB(229, 229, 234),
            CardBg = Color3.fromRGB(255, 255, 255),
            ControlBg = Color3.fromRGB(209, 209, 214),
            Text = Color3.fromRGB(28, 28, 30),
            SubText = Color3.fromRGB(99, 99, 102),
            Accent = Color3.fromRGB(0, 122, 255),
            Success = Color3.fromRGB(52, 199, 89),
            Danger = Color3.fromRGB(255, 59, 48),
            Warning = Color3.fromRGB(255, 149, 0),
            Border = Color3.fromRGB(0, 0, 0),
            BorderTransparency = 0.85
        },
        Midnight = {
            WindowBg = Color3.fromRGB(14, 14, 20),
            SidebarBg = Color3.fromRGB(10, 10, 15),
            CardBg = Color3.fromRGB(24, 24, 34),
            ControlBg = Color3.fromRGB(40, 40, 54),
            Text = Color3.fromRGB(240, 240, 255),
            SubText = Color3.fromRGB(130, 130, 160),
            Accent = Color3.fromRGB(88, 86, 214),
            Success = Color3.fromRGB(48, 209, 88),
            Danger = Color3.fromRGB(255, 69, 58),
            Warning = Color3.fromRGB(255, 159, 10),
            Border = Color3.fromRGB(140, 140, 255),
            BorderTransparency = 0.8
        }
    },
    Fonts = {
        ["Gotham"] = Enum.Font.Gotham,
        ["GothamBold"] = Enum.Font.GothamBold,
        ["Arial"] = Enum.Font.Arial,
        ["SourceSans"] = Enum.Font.SourceSans,
        ["Code"] = Enum.Font.Code
    }
}

-- ============================================================
-- BIẾN TRẠNG THÁI (STATE)
-- ============================================================
local State = {
    Accepted = false,
    Loaded = false,
    CurrentTheme = "Dark",
    ActiveTab = "Status",
    AimbotOn = false,
    ESPOn = false,
    AntiAFKConnection = nil,
    Connections = {},
    ESPObjects = {},
    Settings = {
        UIScale = 1,
        Theme = "Dark",
        Font = "Gotham",
        ESPColor = Color3.fromRGB(0, 255, 127),
        POVColor = Color3.fromRGB(255, 255, 255),
        HitboxColor = Color3.fromRGB(255, 0, 0),
        HitboxType = "2D",
        LockFPS = 60,
        POVRadius = 120,
        NearestDist = 250,
        FixLag = false,
        AntiAFK = true,
        ShowUsername = true,
        UsernameColor = Color3.fromRGB(255, 255, 255),
        UsernameStyle = "Normal"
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
        Smoothness = 50,
        Scope = 150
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
        WalkThroughWalls = false,
        WalkOnWater = false,
        Fly = false,
        InfiniteJump = false,
        SuperSpeed = false
    }
}

-- ============================================================
-- HÀM TIỆN ÍCH (UTILS)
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
        duration or 0.25,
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

local function GetFont()
    return Config.Fonts[State.Settings.Font] or Enum.Font.Gotham
end

local function GetExecutorName()
    local name = "Unknown"
    pcall(function()
        if identifyexecutor then
            name = identifyexecutor()
        elseif syn and syn.getexecutorname then
            name = syn.getexecutorname()
        end
    end)
    return name
end

local function GetGameName()
    local ok, info = pcall(function()
        return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
    end)
    return ok and info.Name or tostring(game.PlaceId)
end

local function ApplyGlass(frame, radius, theme)
    local t = theme or GetTheme()
    Create("UICorner", {CornerRadius = UDim.new(0, radius or 12)}, frame)
    local stroke = Create("UIStroke", {
        Color = t.Border,
        Transparency = t.BorderTransparency,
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

-- ============================================================
-- CHỨC NĂNG FIX LAG & ANTI-AFK
-- ============================================================
local function ApplyFixLag(enable)
    if enable then
        pcall(function()
            Lighting.GlobalShadows = false
            Lighting.FogEnd = 9e9
            Lighting.Brightness = 0
            for _, v in ipairs(Lighting:GetChildren()) do
                if v:IsA("PostEffect") or v:IsA("Atmosphere") then
                    v.Enabled = false
                end
            end
            for _, v in ipairs(Workspace:GetDescendants()) do
                if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
                    v.Enabled = false
                elseif v:IsA("Decal") or v:IsA("Texture") then
                    v.Transparency = 1
                elseif v:IsA("BasePart") and v.Material ~= Enum.Material.Plastic then
                    v.Material = Enum.Material.Plastic
                end
            end
        end)
    end
end

local function UpdateAntiAFK(enable)
    if State.AntiAFKConnection then
        pcall(function() State.AntiAFKConnection:Disconnect() end)
        State.AntiAFKConnection = nil
    end
    if enable then
        State.AntiAFKConnection = LocalPlayer.Idled:Connect(function()
            pcall(function()
                local vu = game:GetService("VirtualUser")
                vu:CaptureController()
                vu:ClickButton2(Vector2.new())
            end)
        end)
    end
end

-- ============================================================
-- LOGIC AIMBOT
-- ============================================================
local function IsWallBlocked(fromPos, targetPart)
    if not State.Aimbot.WallCheck then return false end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LocalPlayer.Character, Camera}
    local dir = (targetPart.Position - fromPos)
    local result = Workspace:Raycast(fromPos, dir, params)
    if result and result.Instance and not result.Instance:IsDescendantOf(targetPart.Parent) then
        return true
    end
    return false
end

local function GetAimTarget()
    local bestPart = nil
    local bestScore = math.huge
    local camPos = Camera.CFrame.Position
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local char = plr.Character
            local hum = char:FindFirstChildOfClass("Humanoid")
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hum and hrp and hum.Health > 0 then
                local valid = true
                if State.Aimbot.TeamCheck and plr.Team and LocalPlayer.Team and plr.Team == LocalPlayer.Team then
                    valid = false
                end
                if State.Aimbot.FriendsCheck and LocalPlayer:IsFriendsWith(plr.UserId) then
                    valid = false
                end
                if State.Aimbot.DeadCheck and hum.Health <= 0 then
                    valid = false
                end

                if valid then
                    local partName = State.Aimbot.Part
                    local targetPart = char:FindFirstChild(partName)
                        or char:FindFirstChild("UpperTorso")
                        or char:FindFirstChild("Torso")
                        or hrp

                    local dist = (targetPart.Position - camPos).Magnitude
                    if dist <= State.Aimbot.Scope then
                        local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                        if onScreen then
                            local distCenter = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                            local inPOV = State.Aimbot.Type ~= "POV" or distCenter <= State.Settings.POVRadius

                            if inPOV and not IsWallBlocked(camPos, targetPart) then
                                local score = dist
                                if State.Aimbot.Type == "Nearest" then
                                    score = dist
                                elseif State.Aimbot.Type == "POV" then
                                    score = distCenter
                                elseif State.Aimbot.Type == "Low HP" then
                                    score = hum.Health * 10 + dist * 0.1
                                end
                                if score < bestScore and (State.Aimbot.Type ~= "Nearest" or dist <= State.Settings.NearestDist) then
                                    bestScore = score
                                    bestPart = targetPart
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

-- ============================================================
-- LOGIC ESP
-- ============================================================
local function ClearESP()
    for _, obj in pairs(State.ESPObjects) do
        pcall(function() obj:Destroy() end)
    end
    State.ESPObjects = {}
end

local function UpdateESP()
    ClearESP()
    if not State.ESPOn then return end

    local t = GetTheme()
    local camPos = Camera.CFrame.Position
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    -- Vẽ vòng POV nếu bật
    if State.ESP.POV then
        local povFrame = Create("Frame", {
            Name = "ESP_POV",
            Size = UDim2.new(0, State.Settings.POVRadius * 2, 0, State.Settings.POVRadius * 2),
            Position = UDim2.new(0.5, -State.Settings.POVRadius, 0.5, -State.Settings.POVRadius),
            BackgroundTransparency = 1,
            ZIndex = 5
        }, CoreGui:FindFirstChild("BeusESPLayer"))
        local c = Create("UICorner", {CornerRadius = UDim.new(1, 0)}, povFrame)
        Create("UIStroke", {
            Color = State.Settings.POVColor,
            Thickness = 1,
            Transparency = 0.4
        }, povFrame)
        table.insert(State.ESPObjects, povFrame)
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local char = plr.Character
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local head = char:FindFirstChild("Head")
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hrp and head and hum then
                local rootPos, rootOnScreen = Camera:WorldToViewportPoint(hrp.Position)
                local headPos, headOnScreen = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                local dist = (hrp.Position - camPos).Magnitude

                if (rootOnScreen or headOnScreen) and dist <= 1000 then
                    local height = math.abs(rootPos.Y - headPos.Y)
                    local width = height * 0.55
                    local topX = rootPos.X - width / 2
                    local topY = headPos.Y

                    if State.ESP.Box then
                        local box = Create("Frame", {
                            Name = "ESP_Box",
                            Size = UDim2.new(0, width, 0, height),
                            Position = UDim2.new(0, topX, 0, topY),
                            BackgroundTransparency = 1,
                            ZIndex = 6
                        }, CoreGui:FindFirstChild("BeusESPLayer"))
                        Create("UIStroke", {
                            Color = State.Settings.ESPColor,
                            Thickness = 1.5
                        }, box)
                        table.insert(State.ESPObjects, box)
                    end

                    if State.ESP.Line then
                        local line = Create("Frame", {
                            Name = "ESP_Line",
                            Size = UDim2.new(0, 1, 0, (Vector2.new(rootPos.X, rootPos.Y) - center).Magnitude),
                            Position = UDim2.new(0, center.X, 0, center.Y),
                            BackgroundColor3 = State.Settings.ESPColor,
                            BorderSizePixel = 0,
                            ZIndex = 6,
                            AnchorPoint = Vector2.new(0, 0.5),
                            Rotation = math.deg(math.atan2(rootPos.Y - center.Y, rootPos.X - center.X)) + 90
                        }, CoreGui:FindFirstChild("BeusESPLayer"))
                        table.insert(State.ESPObjects, line)
                    end

                    if State.ESP.Health then
                        local hpBg = Create("Frame", {
                            Name = "ESP_HpBg",
                            Size = UDim2.new(0, 3, 0, height),
                            Position = UDim2.new(0, topX - 6, 0, topY),
                            BackgroundColor3 = Color3.fromRGB(30, 30, 30),
                            BorderSizePixel = 0,
                            ZIndex = 6
                        }, CoreGui:FindFirstChild("BeusESPLayer"))
                        local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                        local hpFill = Create("Frame", {
                            Name = "ESP_HpFill",
                            Size = UDim2.new(1, 0, ratio, 0),
                            Position = UDim2.new(0, 0, 1 - ratio, 0),
                            BackgroundColor3 = Color3.fromRGB(48, 209, 88):Lerp(Color3.fromRGB(255, 69, 58), 1 - ratio),
                            BorderSizePixel = 0,
                            ZIndex = 7
                        }, hpBg)
                        table.insert(State.ESPObjects, hpBg)
                    end

                    if State.ESP.Name then
                        local nameTag = Create("TextLabel", {
                            Name = "ESP_Name",
                            Size = UDim2.new(0, 140, 0, 16),
                            Position = UDim2.new(0, topX + width / 2 - 70, 0, topY - 18),
                            BackgroundTransparency = 1,
                            Text = plr.Name,
                            TextColor3 = State.Settings.ESPColor,
                            TextStrokeTransparency = 0.5,
                            Font = Enum.Font.GothamBold,
                            TextSize = 12,
                            ZIndex = 7
                        }, CoreGui:FindFirstChild("BeusESPLayer"))
                        table.insert(State.ESPObjects, nameTag)
                    end

                    if State.ESP.Distance then
                        local distTag = Create("TextLabel", {
                            Name = "ESP_Dist",
                            Size = UDim2.new(0, 80, 0, 14),
                            Position = UDim2.new(0, topX + width / 2 - 40, 0, topY + height + 2),
                            BackgroundTransparency = 1,
                            Text = string.format("[%dm]", math.floor(dist)),
                            TextColor3 = Color3.fromRGB(255, 255, 255),
                            TextStrokeTransparency = 0.5,
                            Font = Enum.Font.Code,
                            TextSize = 11,
                            ZIndex = 7
                        }, CoreGui:FindFirstChild("BeusESPLayer"))
                        table.insert(State.ESPObjects, distTag)
                    end

                    if State.ESP.Counter then
                        local cntTag = Create("TextLabel", {
                            Name = "ESP_Counter",
                            Size = UDim2.new(0, 80, 0, 14),
                            Position = UDim2.new(0, topX + width / 2 - 40, 0, topY - 32),
                            BackgroundTransparency = 1,
                            Text = "HP: " .. math.floor(hum.Health) .. "%",
                            TextColor3 = Color3.fromRGB(255, 255, 255),
                            TextStrokeTransparency = 0.5,
                            Font = Enum.Font.Code,
                            TextSize = 10,
                            ZIndex = 7
                        }, CoreGui:FindFirstChild("BeusESPLayer"))
                        table.insert(State.ESPObjects, cntTag)
                    end

                    if State.ESP.Timer then
                        local tmTag = Create("TextLabel", {
                            Name = "ESP_Timer",
                            Size = UDim2.new(0, 90, 0, 14),
                            Position = UDim2.new(0, topX - 60, 0, topY),
                            BackgroundTransparency = 1,
                            Text = string.format("T: %.1fs", dist / 100),
                            TextColor3 = Color3.fromRGB(255, 255, 0),
                            TextStrokeTransparency = 0.5,
                            Font = Enum.Font.Code,
                            TextSize = 10,
                            ZIndex = 7
                        }, CoreGui:FindFirstChild("BeusESPLayer"))
                        table.insert(State.ESPObjects, tmTag)
                    end

                    if State.ESP.Skeleton and hum.RigType == Enum.HumanoidRigType.R15 then
                        local parts = {"Head", "UpperTorso", "LowerTorso", "RightUpperArm", "RightLowerArm", "LeftUpperArm", "LeftLowerArm", "RightUpperLeg", "RightLowerLeg", "LeftUpperLeg", "LeftLowerLeg"}
                        local links = {
                            {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
                            {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"},
                            {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"},
                            {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"},
                            {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}
                        }
                        for _, pair in ipairs(links) do
                            local p1 = char:FindFirstChild(pair[1])
                            local p2 = char:FindFirstChild(pair[2])
                            if p1 and p2 then
                                local s1, on1 = Camera:WorldToViewportPoint(p1.Position)
                                local s2, on2 = Camera:WorldToViewportPoint(p2.Position)
                                if on1 and on2 then
                                    local v1 = Vector2.new(s1.X, s1.Y)
                                    local v2 = Vector2.new(s2.X, s2.Y)
                                    local diff = v2 - v1
                                    local skel = Create("Frame", {
                                        Size = UDim2.new(0, diff.Magnitude, 0, 2),
                                        Position = UDim2.new(0, v1.X, 0, v1.Y),
                                        AnchorPoint = Vector2.new(0, 0.5),
                                        BackgroundColor3 = State.Settings.ESPColor,
                                        BorderSizePixel = 0,
                                        Rotation = math.deg(math.atan2(diff.Y, diff.X)),
                                        ZIndex = 6
                                    }, CoreGui:FindFirstChild("BeusESPLayer"))
                                    table.insert(State.ESPObjects, skel)
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end

-- ============================================================
-- LOGIC USER MODIFIERS & FLY
-- ============================================================
local flyBodyVel = nil
local flyBodyGyro = nil

local function UpdateUserModifiers()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then return end

    hum.WalkSpeed = State.User.SuperSpeed and 120 or (State.User.Speed or 16)
    hum.JumpPower = State.User.JumpPower or 50

    if State.User.WalkThroughWalls then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end

    if State.User.WalkOnWater and hrp then
        hrp.Velocity = Vector3.new(hrp.Velocity.X, math.max(hrp.Velocity.Y, 0.1), hrp.Velocity.Z)
    end

    if State.User.Fly then
        if not flyBodyVel then
            flyBodyVel = Create("BodyVelocity", {
                P = 10000,
                MaxForce = Vector3.new(1e5, 1e5, 1e5),
                Velocity = Vector3.new(0, 0, 0)
            }, hrp)
            flyBodyGyro = Create("BodyGyro", {
                P = 10000,
                MaxTorque = Vector3.new(1e5, 1e5, 1e5),
                CFrame = hrp.CFrame
            }, hrp)
        end
        local moveDir = Vector3.new()
        local camCF = Camera.CFrame
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir -= Vector3.new(0, 1, 0) end
        flyBodyVel.Velocity = moveDir * 80
        flyBodyGyro.CFrame = camCF
    else
        if flyBodyVel then flyBodyVel:Destroy() flyBodyVel = nil end
        if flyBodyGyro then flyBodyGyro:Destroy() flyBodyGyro = nil end
    end
end

-- ============================================================
-- VÒNG LẶP RENDER CHÍNH (AIMBOT / USER / FPS)
-- ============================================================
local lastFrame = tick()
local fpsAccum = 0

RunService.RenderStepped:Connect(function(dt)
    if not State.Loaded then return end

    -- Giới hạn FPS nếu thiết lập LockFPS
    if State.Settings.LockFPS and State.Settings.LockFPS > 0 then
        local targetDt = 1 / State.Settings.LockFPS
        if dt < targetDt then
            repeat
                RunService.RenderStepped:Wait()
            until tick() - lastFrame >= targetDt
        end
    end
    lastFrame = tick()

    if not State.Accepted then return end

    -- Aimbot Loop
    if State.AimbotOn then
        local target = GetAimTarget()
        if target then
            local aimPos = target.Position
            if State.Aimbot.Prediction and target.Parent:FindFirstChild("HumanoidRootPart") then
                aimPos += target.Parent.HumanoidRootPart.Velocity * 0.14
            end
            local alpha = math.clamp((100 - State.Aimbot.Smoothness) / 100, 0.02, 1) * (State.Aimbot.Rate / 100)
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, aimPos), alpha)
        end
    end

    UpdateUserModifiers()
end)

-- Cập nhật ESP theo chu kỳ 0.1s để tối ưu hiệu năng
task.spawn(function()
    while task.wait(0.1) do
        if State.Loaded and State.Accepted then
            UpdateESP()
        end
    end
end)

-- ============================================================
-- XÂY DỰNG GIAO DIỆN CHÍNH (MACOS LIQUID GLASS)
-- ============================================================
local MainUI = nil

local function BuildHubUI()
    local t = GetTheme()
    local screenGui = Create("ScreenGui", {
        Name = "BeusHubMain",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true
    }, CoreGui)

    local espLayer = Create("ScreenGui", {
        Name = "BeusESPLayer",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true
    }, CoreGui)

    -- Overlay nền mờ
    Create("Frame", {
        Name = "Backdrop",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.55,
        ZIndex = 1
    }, screenGui)

    -- Cửa sổ chính phong cách macOS
    local Window = Create("Frame", {
        Name = "Window",
        Size = UDim2.new(0, 700, 0, 470),
        Position = UDim2.new(0.5, -350, 0.5, -235),
        BackgroundColor3 = t.WindowBg,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 2
    }, screenGui)
    ApplyGlass(Window, 16, t)

    -- Thanh tiêu đề + 3 nút macOS (Red, Yellow, Green)
    local TitleBar = Create("Frame", {
        Name = "TitleBar",
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundTransparency = 1,
        ZIndex = 3
    }, Window)

    local btnClose = Create("TextButton", {
        Size = UDim2.new(0, 12, 0, 12),
        Position = UDim2.new(0, 16, 0.5, -6),
        BackgroundColor3 = t.Danger,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 4
    }, TitleBar)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, btnClose)

    local btnMin = Create("TextButton", {
        Size = UDim2.new(0, 12, 0, 12),
        Position = UDim2.new(0, 34, 0.5, -6),
        BackgroundColor3 = t.Warning,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 4
    }, TitleBar)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, btnMin)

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
        Size = UDim2.new(0, 240, 1, 0),
        Position = UDim2.new(0.5, -120, 0, 0),
        BackgroundTransparency = 1,
        Text = Config.HubName .. " — " .. Config.Version,
        TextColor3 = t.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        ZIndex = 4
    }, TitleBar)

    -- Sidebar bên trái
    local Sidebar = Create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, 165, 1, -42),
        Position = UDim2.new(0, 0, 0, 42),
        BackgroundColor3 = t.SidebarBg,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        ZIndex = 3
    }, Window)

    -- Ô tìm kiếm giả lập theo phong cách ảnh
    local SearchBox = Create("Frame", {
        Size = UDim2.new(1, -20, 0, 28),
        Position = UDim2.new(0, 10, 0, 10),
        BackgroundColor3 = t.ControlBg,
        BackgroundTransparency = 0.35,
        ZIndex = 4
    }, Sidebar)
    Create("UICorner", {CornerRadius = UDim.new(0, 8)}, SearchBox)
    Create("TextLabel", {
        Size = UDim2.new(1, -12, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Text = "🔍 Search...",
        TextColor3 = t.SubText,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5
    }, SearchBox)

    -- Khu vực nội dung bên phải
    local ContentContainer = Create("Frame", {
        Name = "ContentContainer",
        Size = UDim2.new(1, -165, 1, -42),
        Position = UDim2.new(0, 165, 0, 42),
        BackgroundTransparency = 1,
        ZIndex = 3
    }, Window)

    local Scroll = Create("ScrollingFrame", {
        Name = "Scroll",
        Size = UDim2.new(1, -16, 1, -16),
        Position = UDim2.new(0, 8, 0, 8),
        BackgroundTransparency = 1,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = t.SubText,
        ZIndex = 4
    }, ContentContainer)

    -- Danh sách Tab
    local TabsList = {
        {Name = "Status", Icon = "●"},
        {Name = "Settings", Icon = "⚙"},
        {Name = "Aimbot", Icon = "◎"},
        {Name = "ESP", Icon = "◉"},
        {Name = "User", Icon = "◆"},
        {Name = "Info", Icon = "ℹ"}
    }

    local TabButtons = {}

    -- Các hàm tạo control (Toggle, Slider, Dropdown, Section)
    local function AddSection(title)
        local lbl = Create("TextLabel", {
            Size = UDim2.new(1, -16, 0, 24),
            BackgroundTransparency = 1,
            Text = title,
            TextColor3 = t.SubText,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 5
        }, Scroll)
        Create("UIPadding", {PaddingLeft = UDim.new(0, 8)}, lbl)
        return lbl
    end

    local function AddToggle(labelText, defaultVal, callback)
        local row = Create("Frame", {
            Size = UDim2.new(1, -16, 0, 30),
            BackgroundTransparency = 1,
            ZIndex = 5
        }, Scroll)

        Create("TextLabel", {
            Size = UDim2.new(0.75, 0, 1, 0),
            Position = UDim2.new(0, 8, 0, 0),
            BackgroundTransparency = 1,
            Text = labelText,
            TextColor3 = t.Text,
            Font = Enum.Font.Gotham,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 5
        }, row)

        local toggle = Create("TextButton", {
            Size = UDim2.new(0, 40, 0, 22),
            Position = UDim2.new(1, -48, 0.5, -11),
            BackgroundColor3 = defaultVal and t.Accent or t.ControlBg,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 5
        }, row)
        Create("UICorner", {CornerRadius = UDim.new(1, 0)}, toggle)

        local knob = Create("Frame", {
            Size = UDim2.new(0, 18, 0, 18),
            Position = UDim2.new(0, defaultVal and 20 or 2, 0.5, -9),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            ZIndex = 6
        }, toggle)
        Create("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)

        local state = defaultVal
        toggle.MouseButton1Click:Connect(function()
            state = not state
            Tween(toggle, 0.2, {BackgroundColor3 = state and t.Accent or t.ControlBg})
            Tween(knob, 0.2, {Position = UDim2.new(0, state and 20 or 2, 0.5, -9)})
            if callback then callback(state) end
        end)
    end

    local function AddSlider(labelText, minVal, maxVal, defaultVal, callback)
        local row = Create("Frame", {
            Size = UDim2.new(1, -16, 0, 42),
            BackgroundTransparency = 1,
            ZIndex = 5
        }, Scroll)

        Create("TextLabel", {
            Size = UDim2.new(0.6, 0, 0, 16),
            Position = UDim2.new(0, 8, 0, 0),
            BackgroundTransparency = 1,
            Text = labelText,
            TextColor3 = t.Text,
            Font = Enum.Font.Gotham,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 5
        }, row)

        local valLabel = Create("TextLabel", {
            Size = UDim2.new(0, 50, 0, 16),
            Position = UDim2.new(1, -58, 0, 0),
            BackgroundTransparency = 1,
            Text = tostring(defaultVal),
            TextColor3 = t.Accent,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 5
        }, row)

        local bar = Create("Frame", {
            Size = UDim2.new(1, -16, 0, 6),
            Position = UDim2.new(0, 8, 0, 24),
            BackgroundColor3 = t.ControlBg,
            ZIndex = 5
        }, row)
        Create("UICorner", {CornerRadius = UDim.new(1, 0)}, bar)

        local initRatio = (defaultVal - minVal) / math.max(maxVal - minVal, 1)
        local fill = Create("Frame", {
            Size = UDim2.new(initRatio, 0, 1, 0),
            BackgroundColor3 = t.Accent,
            ZIndex = 6
        }, bar)
        Create("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)

        local knob = Create("Frame", {
            Size = UDim2.new(0, 12, 0, 12),
            Position = UDim2.new(initRatio, -6, 0.5, -6),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            ZIndex = 7
        }, bar)
        Create("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)

        local dragging = false
        bar.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end
        end)
        UserInputService.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
        end)
        UserInputService.InputChanged:Connect(function(i)
            if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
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
            Size = UDim2.new(1, -16, 0, 30),
            BackgroundTransparency = 1,
            ZIndex = 5
        }, Scroll)

        Create("TextLabel", {
            Size = UDim2.new(0.55, 0, 1, 0),
            Position = UDim2.new(0, 8, 0, 0),
            BackgroundTransparency = 1,
            Text = labelText,
            TextColor3 = t.Text,
            Font = Enum.Font.Gotham,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 5
        }, row)

        local btn = Create("TextButton", {
            Size = UDim2.new(0, 105, 0, 22),
            Position = UDim2.new(1, -113, 0.5, -11),
            BackgroundColor3 = t.ControlBg,
            Text = defaultVal,
            TextColor3 = t.Text,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            AutoButtonColor = false,
            ZIndex = 5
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

    -- Hiển thị nội dung từng Tab
    local function LoadTabContent(tabName)
        Scroll:ClearAllChildren()

        if tabName == "Status" then
            Create("TextLabel", {
                Size = UDim2.new(1, -16, 0, 90),
                Position = UDim2.new(0, 8, 0, 110),
                BackgroundTransparency = 1,
                Text = "Waiting for Release...",
                TextColor3 = t.SubText,
                Font = Enum.Font.GothamBold,
                TextSize = 20,
                ZIndex = 5
            }, Scroll)

        elseif tabName == "Settings" then
            AddSection("CÀI ĐẶT GIAO DIỆN & HIỆU NĂNG")
            AddSlider("Tỉ lệ UI (Scale)", 0.5, 1.5, 1, function(v)
                State.Settings.UIScale = v
                Window.Size = UDim2.new(0, 700 * v, 0, 470 * v)
            end)
            AddDropdown("Theme", {"Dark", "Light", "Midnight"}, "Dark", function(v)
                State.Settings.Theme = v
            end)
            AddDropdown("Font Chữ UI", {"Gotham", "GothamBold", "Arial", "SourceSans", "Code"}, "Gotham", function(v)
                State.Settings.Font = v
            end)
            AddSlider("Lock FPS (Mặc định 60)", 30, 240, 60, function(v)
                State.Settings.LockFPS = v
            end)
            AddToggle("Fix Lag (Tối ưu hóa đồ họa)", false, function(v)
                State.Settings.FixLag = v
                ApplyFixLag(v)
            end)
            AddToggle("ANTI-AFK", true, function(v)
                State.Settings.AntiAFK = v
                UpdateAntiAFK(v)
            end)

            AddSection("MÀU SẮC & ĐỊNH VỊ")
            AddDropdown("Hitbox Type", {"2D", "3D", "Hộp"}, "2D", function(v)
                State.Settings.HitboxType = v
            end)
            AddSlider("Vòng POV (Max 360)", 10, 360, 120, function(v)
                State.Settings.POVRadius = v
            end)
            AddSlider("Nearest (Số Mét)", 50, 1000, 250, function(v)
                State.Settings.NearestDist = v
            end)
            AddToggle("Hiện Tên Người Dùng", true, function(v)
                State.Settings.ShowUsername = v
            end)
            AddDropdown("Kiểu Hiển Thị Tên", {"Normal", "Bold", "Glow"}, "Normal", function(v)
                State.Settings.UsernameStyle = v
            end)

        elseif tabName == "Aimbot" then
            AddToggle("Turn On Aimbot", false, function(v)
                State.AimbotOn = v
            end)
            AddDropdown("Aimbot Type", {"Normal", "Nearest", "POV", "Low HP"}, "Normal", function(v)
                State.Aimbot.Type = v
            end)
            AddDropdown("Shift Lock Mode", {"Có Shift Lock", "Không Shift Lock", "Cả 2"}, "Cả 2", function(v)
                State.Aimbot.ShiftLockMode = v
            end)
            AddSlider("Aimbot Rate %", 1, 100, 100, function(v)
                State.Aimbot.Rate = v
            end)
            AddToggle("Team Check", true, function(v) State.Aimbot.TeamCheck = v end)
            AddToggle("Wall Check", true, function(v) State.Aimbot.WallCheck = v end)
            AddToggle("Friends Check", true, function(v) State.Aimbot.FriendsCheck = v end)
            AddToggle("Check Dead", true, function(v) State.Aimbot.DeadCheck = v end)
            AddDropdown("Aimbot Type (Bộ phận)", {"Chest", "Neck", "Head"}, "Head", function(v)
                State.Aimbot.Part = v
            end)
            AddToggle("Prediction (Dự đoán hướng)", true, function(v)
                State.Aimbot.Prediction = v
            end)
            AddSlider("Aimbot Smoothness %", 1, 100, 50, function(v)
                State.Aimbot.Smoothness = v
            end)
            AddSlider("Scope (Phạm vi)", 10, 500, 150, function(v)
                State.Aimbot.Scope = v
            end)

        elseif tabName == "ESP" then
            AddToggle("ESP Enabled", false, function(v) State.ESPOn = v end)
            AddToggle("POV", false, function(v) State.ESP.POV = v end)
            AddToggle("ESP Box", false, function(v) State.ESP.Box = v end)
            AddToggle("ESP Line", false, function(v) State.ESP.Line = v end)
            AddToggle("ESP Health", false, function(v) State.ESP.Health = v end)
            AddToggle("ESP Name", false, function(v) State.ESP.Name = v end)
            AddToggle("ESP Skeleton", false, function(v) State.ESP.Skeleton = v end)
            AddToggle("ESP Counter", false, function(v) State.ESP.Counter = v end)
            AddToggle("ESP Alert", false, function(v) State.ESP.Alert = v end)
            AddToggle("ESP Khung", false, function(v) State.ESP.Frame = v end)
            AddToggle("ESP Timer [Minecraft]", false, function(v) State.ESP.Timer = v end)
            AddToggle("ESP Distance", false, function(v) State.ESP.Distance = v end)

        elseif tabName == "User" then
            AddSlider("Speed (Max 200)", 16, 200, 16, function(v) State.User.Speed = v end)
            AddSlider("High Jump (Max 300)", 50, 300, 50, function(v) State.User.JumpPower = v end)
            AddToggle("Walking Through Walls (Noclip)", false, function(v) State.User.WalkThroughWalls = v end)
            AddToggle("Walking on Water", false, function(v) State.User.WalkOnWater = v end)
            AddToggle("Fly (WASD + Space/Ctrl)", false, function(v) State.User.Fly = v end)
            AddToggle("Infinite Jump [Risk]", false, function(v) State.User.InfiniteJump = v end)
            AddToggle("Super Speed [Risk]", false, function(v) State.User.SuperSpeed = v end)

        elseif tabName == "Info" then
            Create("TextLabel", {
                Size = UDim2.new(1, -16, 0, 24),
                Position = UDim2.new(0, 8, 0, 20),
                BackgroundTransparency = 1,
                Text = "Game Đang Chơi: " .. GetGameName(),
                TextColor3 = t.Text,
                Font = Enum.Font.GothamBold,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 5
            }, Scroll)
            Create("TextLabel", {
                Size = UDim2.new(1, -16, 0, 24),
                Position = UDim2.new(0, 8, 0, 54),
                BackgroundTransparency = 1,
                Text = "Executor Đang Dùng: " .. GetExecutorName(),
                TextColor3 = t.Text,
                Font = Enum.Font.GothamBold,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 5
            }, Scroll)
            Create("TextLabel", {
                Size = UDim2.new(1, -16, 0, 24),
                Position = UDim2.new(0, 8, 0, 88),
                BackgroundTransparency = 1,
                Text = "Phiên Bản Hub: " .. Config.Version,
                TextColor3 = t.SubText,
                Font = Enum.Font.Gotham,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 5
            }, Scroll)
        end
    end

    -- Khởi tạo nút cho từng Tab
    for i, tab in ipairs(TabsList) do
        local btn = Create("TextButton", {
            Name = tab.Name,
            Size = UDim2.new(1, -16, 0, 34),
            Position = UDim2.new(0, 8, 0, 48 + (i - 1) * 38),
            BackgroundColor3 = t.Accent,
            BackgroundTransparency = (i == 1) and 0.15 or 1,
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
                Tween(b, 0.2, {BackgroundTransparency = (name == tab.Name) and 0.15 or 1})
            end
            LoadTabContent(tab.Name)
        end)
    end

    LoadTabContent("Status")

    -- Kéo thả cửa sổ
    local dragging, dragStart, startPos
    TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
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
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            Window.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)

    -- Sự kiện nút đóng / thu nhỏ / phóng to
    btnClose.MouseButton1Click:Connect(function()
        screenGui.Enabled = false
        if espLayer then espLayer.Enabled = false end
    end)
    btnMin.MouseButton1Click:Connect(function()
        Window.Visible = not Window.Visible
    end)
    btnMax.MouseButton1Click:Connect(function()
        local maxed = Window.Size.X.Offset > 800
        Tween(Window, 0.25, {
            Size = maxed and UDim2.new(0, 700, 0, 470) or UDim2.new(0, 920, 0, 620),
            Position = UDim2.new(0.5, maxed and -350 or -460, 0.5, maxed and -235 or -310)
        })
    end)

    MainUI = screenGui
    return screenGui
end

-- ============================================================
-- HỘP THOẠI ĐIỀU KHOẢN (TERMS DIALOG)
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
        BackgroundTransparency = 0.45,
        ZIndex = 1
    }, gui)

    local dialog = Create("Frame", {
        Size = UDim2.new(0, 360, 0, 215),
        Position = UDim2.new(0.5, -180, 0.5, -107),
        BackgroundColor3 = t.WindowBg,
        BackgroundTransparency = 0.03,
        BorderSizePixel = 0,
        ZIndex = 2
    }, gui)
    ApplyGlass(dialog, 16, t)

    Create("TextLabel", {
        Size = UDim2.new(1, -32, 0, 28),
        Position = UDim2.new(0, 16, 0, 20),
        BackgroundTransparency = 1,
        Text = Config.HubName,
        TextColor3 = t.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 20,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 3
    }, dialog)

    Create("TextLabel", {
        Size = UDim2.new(1, -32, 0, 20),
        Position = UDim2.new(0, 16, 0, 54),
        BackgroundTransparency = 1,
        Text = "Accept the Hub's Terms",
        TextColor3 = t.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 3
    }, dialog)

    Create("TextLabel", {
        Size = UDim2.new(1, -32, 0, 40),
        Position = UDim2.new(0, 16, 0, 80),
        BackgroundTransparency = 1,
        Text = "We are not responsible for your account.",
        TextColor3 = t.SubText,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 3
    }, dialog)

    local yesBtn = Create("TextButton", {
        Size = UDim2.new(0, 156, 0, 36),
        Position = UDim2.new(0, 16, 1, -52),
        BackgroundColor3 = t.Accent,
        Text = "Yes / Tiếp Tục",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        AutoButtonColor = false,
        ZIndex = 3
    }, dialog)
    Create("UICorner", {CornerRadius = UDim.new(0, 10)}, yesBtn)

    local noBtn = Create("TextButton", {
        Size = UDim2.new(0, 156, 0, 36),
        Position = UDim2.new(1, -172, 1, -52),
        BackgroundColor3 = t.Danger,
        Text = "No / Kick",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 14,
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
-- MÀN HÌNH LOADING (10 GIÂY)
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
        BackgroundColor3 = Color3.fromRGB(12, 12, 14),
        ZIndex = 1
    }, gui)

    Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 36),
        Position = UDim2.new(0, 0, 0.5, -44),
        BackgroundTransparency = 1,
        Text = "Loading " .. Config.HubName .. "...",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 22,
        ZIndex = 2
    }, bg)

    local barBg = Create("Frame", {
        Size = UDim2.new(0, 340, 0, 5),
        Position = UDim2.new(0.5, -170, 0.5, 10),
        BackgroundColor3 = Color3.fromRGB(44, 44, 48),
        ZIndex = 2
    }, bg)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, barBg)

    local barFill = Create("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(10, 132, 255),
        ZIndex = 3
    }, barBg)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, barFill)

    local totalSteps = Config.LoadingTime * 10
    for i = 1, totalSteps do
        barFill.Size = UDim2.new(i / totalSteps, 0, 1, 0)
        task.wait(0.1)
    end

    Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 28),
        Position = UDim2.new(0, 0, 0.5, 36),
        BackgroundTransparency = 1,
        Text = "[ " .. Config.HubName .. " ] Loaded Success...",
        TextColor3 = Color3.fromRGB(48, 209, 88),
        Font = Enum.Font.GothamBold,
        TextSize = 18,
        ZIndex = 3
    }, bg)

    task.wait(1.5)
    gui:Destroy()
    if onComplete then onComplete() end
end

-- ============================================================
-- THÔNG BÁO CHÀO MỪNG (WELCOME NOTI)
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
        Size = UDim2.new(0, 290, 0, 64),
        Position = UDim2.new(1, 320, 1, -90),
        BackgroundColor3 = t.CardBg,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        ZIndex = 10
    }, gui)
    ApplyGlass(frame, 12, t)

    Create("TextLabel", {
        Size = UDim2.new(1, -24, 0, 22),
        Position = UDim2.new(0, 12, 0, 10),
        BackgroundTransparency = 1,
        Text = "Chào mừng đến với " .. Config.HubName,
        TextColor3 = t.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 11
    }, frame)

    Create("TextLabel", {
        Size = UDim2.new(1, -24, 0, 18),
        Position = UDim2.new(0, 12, 0, 34),
        BackgroundTransparency = 1,
        Text = "Nhấn RightShift để ẩn/hiện bảng điều khiển",
        TextColor3 = t.SubText,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 11
    }, frame)

    Tween(frame, 0.4, {Position = UDim2.new(1, -310, 1, -90)}, Enum.EasingStyle.Back)
    task.wait(4)
    Tween(frame, 0.3, {Position = UDim2.new(1, 320, 1, -90)})
    task.wait(0.35)
    gui:Destroy()
end

-- ============================================================
-- KHỞI CHẠY HỆ THỐNG (MAIN BOOTSTRAP)
-- ============================================================
local function Bootstrap()
    -- 1. Chạy Loading 10 giây trước
    ShowLoading(function()
        -- 2. Hiện bảng điều khoản
        ShowTermsDialog(function()
            -- 3. Khởi tạo UI chính & tính năng
            BuildHubUI()
            State.Loaded = true
            UpdateAntiAFK(State.Settings.AntiAFK)

            -- 4. Hiện thông báo chào mừng
            ShowWelcomeNotification()

            -- 5. Phím tắt ẩn/hiện toàn bộ Hub & ESP
            UserInputService.InputBegan:Connect(function(input, processed)
                if processed then return end
                if input.KeyCode == Enum.KeyCode.RightShift then
                    if MainUI then
                        MainUI.Enabled = not MainUI.Enabled
                    end
                    local espLayer = CoreGui:FindFirstChild("BeusESPLayer")
                    if espLayer then
                        espLayer.Enabled = not espLayer.Enabled
                    end
                end
            end)
        end)
    end)
end

Bootstrap()