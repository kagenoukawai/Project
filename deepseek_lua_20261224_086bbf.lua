--[[
    Beus Hub Premium v3.0.0
    Đã fix toàn bộ lỗi tràn UI, chồng chữ, kích thước Mobile/PC
    Hỗ trợ: Toàn bộ game Roblox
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
-- CẤU HÌNH HỆ THỐNG & THEME
-- ============================================================
local Config = {
    HubName = "Beus Hub",
    Version = "3.0.0",
    LoadingTime = 10,
    BaseSize = Vector2.new(680, 450),
    Themes = {
        Dark = {
            WindowBg = Color3.fromRGB(28, 28, 32),
            SidebarBg = Color3.fromRGB(20, 20, 24),
            RowBg = Color3.fromRGB(44, 44, 48),
            ControlBg = Color3.fromRGB(68, 68, 74),
            Text = Color3.fromRGB(255, 255, 255),
            SubText = Color3.fromRGB(152, 152, 157),
            Accent = Color3.fromRGB(10, 132, 255),
            Success = Color3.fromRGB(48, 209, 88),
            Danger = Color3.fromRGB(255, 69, 58),
            Warning = Color3.fromRGB(255, 159, 10),
            Border = Color3.fromRGB(255, 255, 255),
            BorderTrans = 0.82
        },
        Light = {
            WindowBg = Color3.fromRGB(242, 242, 247),
            SidebarBg = Color3.fromRGB(228, 228, 234),
            RowBg = Color3.fromRGB(255, 255, 255),
            ControlBg = Color3.fromRGB(209, 209, 214),
            Text = Color3.fromRGB(28, 28, 30),
            SubText = Color3.fromRGB(99, 99, 102),
            Accent = Color3.fromRGB(0, 122, 255),
            Success = Color3.fromRGB(52, 199, 89),
            Danger = Color3.fromRGB(255, 59, 48),
            Warning = Color3.fromRGB(255, 149, 0),
            Border = Color3.fromRGB(0, 0, 0),
            BorderTrans = 0.85
        },
        Midnight = {
            WindowBg = Color3.fromRGB(14, 14, 20),
            SidebarBg = Color3.fromRGB(10, 10, 15),
            RowBg = Color3.fromRGB(24, 24, 34),
            ControlBg = Color3.fromRGB(42, 42, 56),
            Text = Color3.fromRGB(240, 240, 255),
            SubText = Color3.fromRGB(130, 130, 160),
            Accent = Color3.fromRGB(88, 86, 214),
            Success = Color3.fromRGB(48, 209, 88),
            Danger = Color3.fromRGB(255, 69, 58),
            Warning = Color3.fromRGB(255, 159, 10),
            Border = Color3.fromRGB(140, 140, 255),
            BorderTrans = 0.8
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
-- TRẠNG THÁI HỆ THỐNG (STATE)
-- ============================================================
local State = {
    Accepted = false,
    Loaded = false,
    ActiveTab = "Status",
    AimbotOn = false,
    ESPOn = false,
    AntiAFKConn = nil,
    ESPObjects = {},
    Settings = {
        UIScale = 1,
        Theme = "Dark",
        Font = "Gotham",
        LockFPS = 60,
        POVRadius = 120,
        NearestDist = 250,
        FixLag = false,
        AntiAFK = true,
        HitboxType = "2D",
        ESPColor = Color3.fromRGB(0, 255, 127),
        POVColor = Color3.fromRGB(255, 255, 255),
        HitboxColor = Color3.fromRGB(255, 0, 0),
        ShowUsername = true,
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
        Noclip = false,
        WaterWalk = false,
        Fly = false,
        InfJump = false,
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

local function Tween(inst, duration, props, style)
    local info = TweenInfo.new(
        duration or 0.2,
        style or Enum.EasingStyle.Quint,
        Enum.EasingDirection.Out
    )
    local t = TweenService:Create(inst, info, props)
    t:Play()
    return t
end

local function GetTheme()
    return Config.Themes[State.Settings.Theme] or Config.Themes.Dark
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
        return MarketplaceService:GetProductInfo(game.PlaceId)
    end)
    return ok and info.Name or tostring(game.PlaceId)
end

local function ApplyGlass(frame, radius, theme)
    local t = theme or GetTheme()
    Create("UICorner", {CornerRadius = UDim.new(0, radius or 14)}, frame)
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

-- Tính toán tỉ lệ màn hình tự động (Fix tràn UI Mobile/PC)
local function GetResponsiveScale()
    local vp = Camera.ViewportSize
    local scaleX = (vp.X * 0.92) / Config.BaseSize.X
    local scaleY = (vp.Y * 0.84) / Config.BaseSize.Y
    return math.clamp(math.min(scaleX, scaleY), 0.52, 1)
end

-- ============================================================
-- FIX LAG & ANTI-AFK
-- ============================================================
local function ApplyFixLag(enable)
    if not enable then return end
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.Brightness = 1
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("PostEffect") or v:IsA("Atmosphere") then
                v.Enabled = false
            end
        end
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") then
                v.Enabled = false
            elseif v:IsA("BasePart") and v.Material ~= Enum.Material.Plastic then
                v.Material = Enum.Material.Plastic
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
-- LOGIC AIMBOT CHUẨN (WALLCHECK, PREDICTION, SHIFTLOCK)
-- ============================================================
local function GetTargetPart(char)
    local name = State.Aimbot.Part
    if name == "Head" then
        return char:FindFirstChild("Head")
    elseif name == "Chest" then
        return char:FindFirstChild("UpperTorso")
            or char:FindFirstChild("Torso")
            or char:FindFirstChild("HumanoidRootPart")
    elseif name == "Neck" then
        return char:FindFirstChild("Neck")
            or char:FindFirstChild("Head")
            or char:FindFirstChild("UpperTorso")
            or char:FindFirstChild("Torso")
    end
    return char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
end

local function IsWallBlocked(camPos, targetPart)
    if not State.Aimbot.WallCheck then return false end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LocalPlayer.Character, targetPart.Parent, Camera}
    local dir = targetPart.Position - camPos
    local res = Workspace:Raycast(camPos, dir, params)
    return res ~= nil
end

local function IsShiftLockActive()
    if not UserInputService.MouseBehavior then return false end
    return UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
end

local function GetAimTarget()
    local mode = State.Aimbot.ShiftLockMode
    if mode == "Có Shift Lock" and not IsShiftLockActive() then return nil end
    if mode == "Không Shift Lock" and IsShiftLockActive() then return nil end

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
                if State.Aimbot.TeamCheck and plr.Team ~= nil and plr.Team == LocalPlayer.Team then
                    valid = false
                end
                if State.Aimbot.FriendsCheck and LocalPlayer:IsFriendsWith(plr.UserId) then
                    valid = false
                end
                if State.Aimbot.DeadCheck and hum.Health <= 0 then
                    valid = false
                end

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
                                    if State.Aimbot.Type == "Nearest" then
                                        if dist > State.Settings.NearestDist then
                                            valid = false
                                        else
                                            score = dist
                                        end
                                    elseif State.Aimbot.Type == "POV" then
                                        score = distCenter
                                    elseif State.Aimbot.Type == "Low HP" then
                                        score = hum.Health * 10 + dist * 0.1
                                    end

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

-- Đăng ký Camera Priority + 1 để không bị Camera mặc định của Roblox ghi đè
local function AimStep(dt)
    if not State.Loaded or not State.Accepted or not State.AimbotOn then return end
    local target = GetAimTarget()
    if target then
        local aimPos = target.Position
        if State.Aimbot.Prediction then
            local root = target.Parent and target.Parent:FindFirstChild("HumanoidRootPart")
            if root then
                aimPos += root.AssemblyLinearVelocity * 0.135
            end
        end

        local smoothFactor = math.clamp((100 - State.Aimbot.Smoothness) / 100, 0.02, 1)
        local rateFactor = State.Aimbot.Rate / 100
        local alpha = math.clamp(smoothFactor * rateFactor * (dt * 60), 0.01, 1)

        local desiredCF = CFrame.new(Camera.CFrame.Position, aimPos)
        Camera.CFrame = Camera.CFrame:Lerp(desiredCF, alpha)

        -- Hỗ trợ thêm mouse move nếu executor hỗ trợ và không bật ShiftLock
        if State.Aimbot.ShiftLockMode ~= "Có Shift Lock" and not IsShiftLockActive() then
            pcall(function()
                if mousemoverel then
                    local delta = Camera.CFrame.LookVector - aimPos.Unit
                    mousemoverel(delta.X * 3 * rateFactor, delta.Y * 3 * rateFactor)
                end
            end)
        end
    end
end

-- ============================================================
-- LOGIC ESP (ĐỊNH VỊ)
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

    -- Vẽ vòng POV
    if State.ESP.POV then
        local radius = State.Settings.POVRadius
        local povCircle = Create("Frame", {
            Name = "ESP_POV",
            Size = UDim2.new(0, radius * 2, 0, radius * 2),
            Position = UDim2.new(0.5, -radius, 0.5, -radius),
            BackgroundTransparency = 1,
            ZIndex = 5
        }, layer)
        Create("UICorner", {CornerRadius = UDim.new(1, 0)}, povCircle)
        Create("UIStroke", {
            Color = State.Settings.POVColor,
            Thickness = 1.5,
            Transparency = 0.35
        }, povCircle)
        table.insert(State.ESPObjects, povCircle)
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
                        Create("UIStroke", {
                            Color = State.Settings.ESPColor,
                            Thickness = 1.5
                        }, box)
                        table.insert(State.ESPObjects, box)
                    end

                    if State.ESP.Line then
                        local dx = rootPos.X - center.X
                        local dy = rootPos.Y - center.Y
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
                        local nameTag = Create("TextLabel", {
                            Size = UDim2.new(0, 160, 0, 16),
                            Position = UDim2.new(0, topX + width / 2 - 80, 0, topY - 18),
                            BackgroundTransparency = 1,
                            Text = plr.Name,
                            TextColor3 = State.Settings.ESPColor,
                            TextStrokeTransparency = 0.4,
                            Font = State.Settings.UsernameStyle == "Bold" and Enum.Font.GothamBold or Enum.Font.Gotham,
                            TextSize = 12,
                            ZIndex = 7
                        }, layer)
                        table.insert(State.ESPObjects, nameTag)
                    end

                    if State.ESP.Distance then
                        local distTag = Create("TextLabel", {
                            Size = UDim2.new(0, 80, 0, 14),
                            Position = UDim2.new(0, topX + width / 2 - 40, 0, topY + height + 3),
                            BackgroundTransparency = 1,
                            Text = string.format("[%dm]", math.floor(dist)),
                            TextColor3 = Color3.fromRGB(255, 255, 255),
                            TextStrokeTransparency = 0.5,
                            Font = Enum.Font.Code,
                            TextSize = 11,
                            ZIndex = 7
                        }, layer)
                        table.insert(State.ESPObjects, distTag)
                    end

                    if State.ESP.Counter then
                        local cntTag = Create("TextLabel", {
                            Size = UDim2.new(0, 90, 0, 14),
                            Position = UDim2.new(0, topX + width / 2 - 45, 0, topY - 32),
                            BackgroundTransparency = 1,
                            Text = "HP: " .. math.floor(hum.Health) .. "%",
                            TextColor3 = Color3.fromRGB(255, 255, 255),
                            TextStrokeTransparency = 0.5,
                            Font = Enum.Font.Code,
                            TextSize = 10,
                            ZIndex = 7
                        }, layer)
                        table.insert(State.ESPObjects, cntTag)
                    end

                    if State.ESP.Timer then
                        local tmTag = Create("TextLabel", {
                            Size = UDim2.new(0, 80, 0, 14),
                            Position = UDim2.new(0, topX - 48, 0, topY),
                            BackgroundTransparency = 1,
                            Text = string.format("T:%.1fs", dist / 120),
                            TextColor3 = Color3.fromRGB(255, 220, 60),
                            TextStrokeTransparency = 0.5,
                            Font = Enum.Font.Code,
                            TextSize = 10,
                            ZIndex = 7
                        }, layer)
                        table.insert(State.ESPObjects, tmTag)
                    end

                    if State.ESP.Alert and dist < 120 then
                        local alertTag = Create("TextLabel", {
                            Size = UDim2.new(0, 90, 0, 14),
                            Position = UDim2.new(0, topX + width / 2 - 45, 0, topY - 46),
                            BackgroundTransparency = 1,
                            Text = "! CẢNH BÁO !",
                            TextColor3 = Color3.fromRGB(255, 59, 48),
                            Font = Enum.Font.GothamBold,
                            TextSize = 10,
                            ZIndex = 7
                        }, layer)
                        table.insert(State.ESPObjects, alertTag)
                    end

                    if State.ESP.Skeleton and hum.RigType == Enum.HumanoidRigType.R15 then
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
                                    }, layer)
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
-- USER MODIFIERS (SPEED / JUMP / NOCLIP / FLY)
-- ============================================================
local flyVel, flyGyro = nil

local function UpdateUserModifiers()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then return end

    hum.WalkSpeed = State.User.SuperSpeed and 140 or (State.User.Speed or 16)
    hum.JumpPower = State.User.JumpPower or 50
    hum.UseJumpPower = true

    if State.User.Noclip then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end

    if State.User.WaterWalk then
        hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, math.max(hrp.AssemblyLinearVelocity.Y, 0.2), hrp.AssemblyLinearVelocity.Z)
    end

    if State.User.Fly then
        if not flyVel then
            flyVel = Create("BodyVelocity", {
                P = 10000,
                MaxForce = Vector3.new(1e5, 1e5, 1e5),
                Velocity = Vector3.new(0, 0, 0)
            }, hrp)
            flyGyro = Create("BodyGyro", {
                P = 10000,
                MaxTorque = Vector3.new(1e5, 1e5, 1e5),
                CFrame = hrp.CFrame
            }, hrp)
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

-- Vòng lặp User & FPS Lock
RunService.RenderStepped:Connect(function(dt)
    if not State.Loaded or not State.Accepted then return end
    UpdateUserModifiers()
end)

task.spawn(function()
    while task.wait(0.08) do
        if State.Loaded and State.Accepted then
            UpdateESP()
        end
    end
end)

-- ============================================================
-- XÂY DỰNG GIAO DIỆN ĐÃ FIX LỖI TRÀN / CHỒNG CHỮ
-- ============================================================
local MainUI = nil
local WindowScaleObj = nil
local UIListLayoutRef = nil

local function BuildHubUI()
    local t = GetTheme()
    local screenGui = Create("ScreenGui", {
        Name = "BeusHubMain",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = false -- Fix bị thanh topbar Roblox đè lên
    }, CoreGui)

    local espLayer = Create("ScreenGui", {
        Name = "BeusESPLayer",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true
    }, CoreGui)

    Create("Frame", {
        Name = "Backdrop",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.5,
        ZIndex = 1
    }, screenGui)

    -- Cửa sổ chính có UIScale tự động theo màn hình
    local Window = Create("Frame", {
        Name = "Window",
        Size = UDim2.new(0, Config.BaseSize.X, 0, Config.BaseSize.Y),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = t.WindowBg,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 2
    }, screenGui)
    ApplyGlass(Window, 16, t)

    WindowScaleObj = Create("UIScale", {
        Scale = GetResponsiveScale()
    }, Window)

    -- Thanh tiêu đề macOS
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
        Text = Config.HubName .. " " .. Config.Version,
        TextColor3 = t.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        ZIndex = 4
    }, TitleBar)

    -- Sidebar
    local Sidebar = Create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, 165, 1, -42),
        Position = UDim2.new(0, 0, 0, 42),
        BackgroundColor3 = t.SidebarBg,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        ZIndex = 3
    }, Window)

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
        Text = "Search...",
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
        Size = UDim2.new(1, -12, 1, -12),
        Position = UDim2.new(0, 6, 0, 6),
        BackgroundTransparency = 1,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = t.SubText,
        VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
        ZIndex = 4
    }, ContentContainer)

    -- FIX CHÍNH: Thêm UIListLayout để các dòng không bao giờ đè lên nhau
    local function ResetScrollLayout()
        for _, child in ipairs(Scroll:GetChildren()) do
            if child:IsA("UIListLayout") or child:IsA("UIPadding") then
                child:Destroy()
            end
        end
        Create("UIPadding", {
            PaddingTop = UDim.new(0, 6),
            PaddingBottom = UDim.new(0, 16),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8)
        }, Scroll)
        UIListLayoutRef = Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
            HorizontalAlignment = Enum.HorizontalAlignment.Center
        }, Scroll)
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
    local layoutOrder = 0

    local function NextOrder()
        layoutOrder += 1
        return layoutOrder
    end

    -- Hàm tạo Section tiêu đề
    local function AddSection(title)
        Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 24),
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

    -- Hàm tạo Toggle chuẩn (Không bao giờ chồng chữ)
    local function AddToggle(labelText, defaultVal, callback)
        local row = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = t.RowBg,
            BackgroundTransparency = 0.35,
            LayoutOrder = NextOrder(),
            ZIndex = 5
        }, Scroll)
        Create("UICorner", {CornerRadius = UDim.new(0, 8)}, row)

        Create("TextLabel", {
            Size = UDim2.new(1, -64, 1, 0),
            Position = UDim2.new(0, 10, 0, 0),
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
            Size = UDim2.new(0, 38, 0, 20),
            Position = UDim2.new(1, -46, 0.5, -10),
            BackgroundColor3 = defaultVal and t.Accent or t.ControlBg,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 6
        }, row)
        Create("UICorner", {CornerRadius = UDim.new(1, 0)}, toggle)

        local knob = Create("Frame", {
            Size = UDim2.new(0, 16, 0, 16),
            Position = UDim2.new(0, defaultVal and 20 or 2, 0.5, -8),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            ZIndex = 7
        }, toggle)
        Create("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)

        local isOn = defaultVal
        toggle.MouseButton1Click:Connect(function()
            isOn = not isOn
            Tween(toggle, 0.18, {BackgroundColor3 = isOn and t.Accent or t.ControlBg})
            Tween(knob, 0.18, {Position = UDim2.new(0, isOn and 20 or 2, 0.5, -8)})
            if callback then callback(isOn) end
        end)
    end

    -- Hàm tạo Slider chuẩn (Chia 2 dòng: Tên + Giá trị ở trên, Thanh kéo ở dưới)
    local function AddSlider(labelText, minVal, maxVal, defaultVal, callback)
        local row = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 46),
            BackgroundColor3 = t.RowBg,
            BackgroundTransparency = 0.35,
            LayoutOrder = NextOrder(),
            ZIndex = 5
        }, Scroll)
        Create("UICorner", {CornerRadius = UDim.new(0, 8)}, row)

        Create("TextLabel", {
            Size = UDim2.new(1, -70, 0, 18),
            Position = UDim2.new(0, 10, 0, 4),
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
            Position = UDim2.new(1, -64, 0, 4),
            BackgroundTransparency = 1,
            Text = tostring(defaultVal),
            TextColor3 = t.Accent,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 6
        }, row)

        local bar = Create("Frame", {
            Size = UDim2.new(1, -20, 0, 6),
            Position = UDim2.new(0, 10, 1, -14),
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

    -- Hàm tạo Dropdown chuẩn
    local function AddDropdown(labelText, options, defaultVal, callback)
        local row = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = t.RowBg,
            BackgroundTransparency = 0.35,
            LayoutOrder = NextOrder(),
            ZIndex = 5
        }, Scroll)
        Create("UICorner", {CornerRadius = UDim.new(0, 8)}, row)

        Create("TextLabel", {
            Size = UDim2.new(1, -124, 1, 0),
            Position = UDim2.new(0, 10, 0, 0),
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

    -- Hiển thị nội dung từng Tab
    local function LoadTabContent(tabName)
        for _, child in ipairs(Scroll:GetChildren()) do
            if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
                child:Destroy()
            end
        end
        layoutOrder = 0

        if tabName == "Status" then
            Create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 140),
                BackgroundTransparency = 1,
                LayoutOrder = NextOrder(),
                Text = "Waiting for Release...",
                TextColor3 = t.SubText,
                Font = Enum.Font.GothamBold,
                TextSize = 18,
                ZIndex = 5
            }, Scroll)

        elseif tabName == "Settings" then
            AddSection("CÀI ĐẶT GIAO DIỆN & HIỆU NĂNG")
            AddSlider("Tỉ lệ UI (Scale)", 0.6, 1.3, State.Settings.UIScale, function(v)
                State.Settings.UIScale = v
                if WindowScaleObj then
                    WindowScaleObj.Scale = GetResponsiveScale() * v
                end
            end)
            AddDropdown("Theme", {"Dark", "Light", "Midnight"}, State.Settings.Theme, function(v)
                State.Settings.Theme = v
            end)
            AddDropdown("Font UI", {"Gotham", "GothamBold", "Arial", "SourceSans", "Code"}, State.Settings.Font, function(v)
                State.Settings.Font = v
            end)
            AddSlider("Lock FPS (Mặc định 60)", 30, 240, State.Settings.LockFPS, function(v)
                State.Settings.LockFPS = v
            end)
            AddToggle("Fix Lag (Tối ưu hóa đồ họa)", State.Settings.FixLag, function(v)
                State.Settings.FixLag = v
                ApplyFixLag(v)
            end)
            AddToggle("ANTI-AFK", State.Settings.AntiAFK, function(v)
                State.Settings.AntiAFK = v
                UpdateAntiAFK(v)
            end)

            AddSection("MÀU SẮC & ĐỊNH VỊ")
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
            AddDropdown("Kiểu Hiển Thị Tên", {"Normal", "Bold", "Glow"}, State.Settings.UsernameStyle, function(v)
                State.Settings.UsernameStyle = v
            end)

        elseif tabName == "Aimbot" then
            AddSection("CÀI ĐẶT AIMBOT")
            AddToggle("Turn On Aimbot", State.AimbotOn, function(v)
                State.AimbotOn = v
            end)
            AddDropdown("Aimbot Type", {"Normal", "Nearest", "POV", "Low HP"}, State.Aimbot.Type, function(v)
                State.Aimbot.Type = v
            end)
            AddDropdown("Shift Lock Mode", {"Có Shift Lock", "Không Shift Lock", "Cả 2"}, State.Aimbot.ShiftLockMode, function(v)
                State.Aimbot.ShiftLockMode = v
            end)
            AddSlider("Aimbot Rate %", 1, 100, State.Aimbot.Rate, function(v)
                State.Aimbot.Rate = v
            end)
            AddToggle("Team Check", State.Aimbot.TeamCheck, function(v) State.Aimbot.TeamCheck = v end)
            AddToggle("Wall Check", State.Aimbot.WallCheck, function(v) State.Aimbot.WallCheck = v end)
            AddToggle("Friends Check", State.Aimbot.FriendsCheck, function(v) State.Aimbot.FriendsCheck = v end)
            AddToggle("Check Dead", State.Aimbot.DeadCheck, function(v) State.Aimbot.DeadCheck = v end)
            AddDropdown("Aimbot Part", {"Head", "Chest", "Neck"}, State.Aimbot.Part, function(v)
                State.Aimbot.Part = v
            end)
            AddToggle("Prediction (Dự đoán hướng)", State.Aimbot.Prediction, function(v)
                State.Aimbot.Prediction = v
            end)
            AddSlider("Aimbot Smoothness %", 1, 100, State.Aimbot.Smoothness, function(v)
                State.Aimbot.Smoothness = v
            end)
            AddSlider("Scope (Phạm vi)", 10, 500, State.Aimbot.Scope, function(v)
                State.Aimbot.Scope = v
            end)

        elseif tabName == "ESP" then
            AddSection("CÀI ĐẶT ESP")
            AddToggle("ESP Enabled", State.ESPOn, function(v) State.ESPOn = v end)
            AddToggle("POV (Vòng Phạm Vi)", State.ESP.POV, function(v) State.ESP.POV = v end)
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
            AddSlider("Speed (Max 200)", 16, 200, State.User.Speed, function(v) State.User.Speed = v end)
            AddSlider("High Jump (Max 300)", 50, 300, State.User.JumpPower, function(v) State.User.JumpPower = v end)
            AddToggle("Walking Through Walls (Noclip)", State.User.Noclip, function(v) State.User.Noclip = v end)
            AddToggle("Walking on Water", State.User.WaterWalk, function(v) State.User.WaterWalk = v end)
            AddToggle("Fly (WASD + Space/Ctrl)", State.User.Fly, function(v) State.User.Fly = v end)
            AddToggle("Infinite Jump [Risk]", State.User.InfJump, function(v) State.User.InfJump = v end)
            AddToggle("Super Speed [Risk]", State.User.SuperSpeed, function(v) State.User.SuperSpeed = v end)

        elseif tabName == "Info" then
            AddSection("THÔNG TIN HỆ THỐNG")
            AddDropdown("Game Đang Chơi", {GetGameName()}, GetGameName(), function() end)
            AddDropdown("Executor Đang Dùng", {GetExecutorName()}, GetExecutorName(), function() end)
            AddDropdown("Phiên Bản Hub", {Config.Version}, Config.Version, function() end)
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
                Tween(b, 0.18, {BackgroundTransparency = (name == tab.Name) and 0.15 or 1})
            end
            LoadTabContent(tab.Name)
        end)
    end

    ResetScrollLayout()
    LoadTabContent("Status")

    -- Kéo thả cửa sổ (Hỗ trợ cả chuột và cảm ứng)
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
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)

    -- Nút đóng / thu nhỏ / phóng to
    btnClose.MouseButton1Click:Connect(function()
        screenGui.Enabled = false
        if espLayer then espLayer.Enabled = false end
    end)
    btnMin.MouseButton1Click:Connect(function()
        Window.Visible = not Window.Visible
    end)
    btnMax.MouseButton1Click:Connect(function()
        local maxed = Config.BaseSize.X == 680
        local newSize = maxed and Vector2.new(560, 400) or Vector2.new(680, 450)
        Tween(Window, 0.22, {
            Size = UDim2.new(0, newSize.X, 0, newSize.Y)
        })
    end)

    -- Tự động cập nhật Scale khi xoay màn hình / đổi kích thước
    Camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        if WindowScaleObj then
            WindowScaleObj.Scale = GetResponsiveScale() * State.Settings.UIScale
        end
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
        IgnoreGuiInset = false
    }, CoreGui)

    Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.45,
        ZIndex = 1
    }, gui)

    local dialog = Create("Frame", {
        Size = UDim2.new(0, 350, 0, 210),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = t.WindowBg,
        BackgroundTransparency = 0.03,
        BorderSizePixel = 0,
        ZIndex = 2
    }, gui)
    ApplyGlass(dialog, 16, t)

    local dScale = math.clamp(GetResponsiveScale(), 0.65, 1)
    Create("UIScale", {Scale = dScale}, dialog)

    Create("TextLabel", {
        Size = UDim2.new(1, -32, 0, 28),
        Position = UDim2.new(0, 16, 0, 18),
        BackgroundTransparency = 1,
        Text = Config.HubName,
        TextColor3 = t.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 19,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 3
    }, dialog)

    Create("TextLabel", {
        Size = UDim2.new(1, -32, 0, 20),
        Position = UDim2.new(0, 16, 0, 50),
        BackgroundTransparency = 1,
        Text = "Accept the Hub's Terms",
        TextColor3 = t.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 3
    }, dialog)

    Create("TextLabel", {
        Size = UDim2.new(1, -32, 0, 38),
        Position = UDim2.new(0, 16, 0, 78),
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
        Size = UDim2.new(0, 150, 0, 34),
        Position = UDim2.new(0, 16, 1, -50),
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
        Size = UDim2.new(0, 150, 0, 34),
        Position = UDim2.new(1, -166, 1, -50),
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

    local container = Create("Frame", {
        Size = UDim2.new(0, 360, 0, 140),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        ZIndex = 2
    }, bg)
    Create("UIScale", {Scale = math.clamp(GetResponsiveScale(), 0.65, 1)}, container)

    Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 36),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
        Text = "Loading " .. Config.HubName .. "...",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 20,
        ZIndex = 2
    }, container)

    local barBg = Create("Frame", {
        Size = UDim2.new(1, -40, 0, 5),
        Position = UDim2.new(0, 20, 0, 58),
        BackgroundColor3 = Color3.fromRGB(44, 44, 48),
        ZIndex = 2
    }, container)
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
        Size = UDim2.new(1, 0, 0, 26),
        Position = UDim2.new(0, 0, 0, 80),
        BackgroundTransparency = 1,
        Text = "[ " .. Config.HubName .. " ] Loaded Success...",
        TextColor3 = Color3.fromRGB(48, 209, 88),
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        ZIndex = 3
    }, container)

    task.wait(1.5)
    gui:Destroy()
    if onComplete then onComplete() end
end

-- ============================================================
-- THÔNG BÁO CHÀO MỪNG
-- ============================================================
local function ShowWelcomeNotification()
    local t = GetTheme()
    local gui = Create("ScreenGui", {
        Name = "BeusWelcomeNoti",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = false
    }, CoreGui)

    local frame = Create("Frame", {
        Size = UDim2.new(0, 280, 0, 62),
        Position = UDim2.new(1, 320, 1, -86),
        BackgroundColor3 = t.RowBg,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        ZIndex = 10
    }, gui)
    ApplyGlass(frame, 12, t)
    Create("UIScale", {Scale = math.clamp(GetResponsiveScale(), 0.7, 1)}, frame)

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
        Text = "Nhấn RightShift để ẩn/hiện bảng điều khiển",
        TextColor3 = t.SubText,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 11
    }, frame)

    Tween(frame, 0.4, {Position = UDim2.new(1, -296, 1, -86)}, Enum.EasingStyle.Back)
    task.wait(4)
    Tween(frame, 0.3, {Position = UDim2.new(1, 320, 1, -86)})
    task.wait(0.3)
    gui:Destroy()
end

-- ============================================================
-- KHỞI CHẠY HỆ THỐNG
-- ============================================================
local function Bootstrap()
    ShowLoading(function()
        ShowTermsDialog(function()
            BuildHubUI()
            State.Loaded = true
            UpdateAntiAFK(State.Settings.AntiAFK)

            -- Gắn Aimbot vào RenderPriority.Camera + 1 để không bị camera mặc định đè
            RunService:BindToRenderStep("BeusAimbotStep", Enum.RenderPriority.Camera.Value + 1, AimStep)

            ShowWelcomeNotification()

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