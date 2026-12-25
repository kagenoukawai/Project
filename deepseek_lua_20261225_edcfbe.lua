--[[
    Beus Hub Premium v8.0.0
    Design System: Luxury Premium + Minimalist Dark + Subtle Neumorphism
    Navigation: Top Horizontal Bar (Status, Settings, Aimbot, ESP, User, Info)
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ============================================================
-- 1. DESIGN SYSTEM & THEME PRESETS
-- ============================================================
local BaseColors = {
    Deep      = Color3.fromHex("#111214"),
    Window    = Color3.fromHex("#17191D"),
    Surface   = Color3.fromHex("#202329"),
    Raised    = Color3.fromHex("#252932"),
    Elevated  = Color3.fromHex("#2B3039"),
    Control   = Color3.fromHex("#353A43"),
    Text      = Color3.fromHex("#F5F5F5"),
    TextSec   = Color3.fromHex("#A5A8B0"),
    TextMuted = Color3.fromHex("#737780"),
    Silver    = Color3.fromHex("#C4C8D0"),
    Lavender  = Color3.fromHex("#A69CC7"),
    Violet    = Color3.fromHex("#8B7EC8"),
    Success   = Color3.fromHex("#6EE7B7"),
    Warning   = Color3.fromHex("#FBBF24"),
    Danger    = Color3.fromHex("#F87171")
}

local ThemePresets = {
    Luxury = {
        Deep = BaseColors.Deep, Window = BaseColors.Window, Surface = BaseColors.Surface,
        Raised = BaseColors.Raised, Elevated = BaseColors.Elevated, Control = BaseColors.Control,
        Text = BaseColors.Text, TextSec = BaseColors.TextSec, TextMuted = BaseColors.TextMuted,
        Accent = BaseColors.Lavender, Border = BaseColors.Control
    },
    Dark = {
        Deep = Color3.fromHex("#0F1012"), Window = Color3.fromHex("#151619"), Surface = Color3.fromHex("#1D1F24"),
        Raised = Color3.fromHex("#23262C"), Elevated = Color3.fromHex("#292C34"), Control = Color3.fromHex("#323640"),
        Text = Color3.fromHex("#F5F5F5"), TextSec = Color3.fromHex("#A5A8B0"), TextMuted = Color3.fromHex("#737780"),
        Accent = BaseColors.Silver, Border = Color3.fromHex("#323640")
    },
    Midnight = {
        Deep = Color3.fromHex("#0D0F18"), Window = Color3.fromHex("#121521"), Surface = Color3.fromHex("#191D2E"),
        Raised = Color3.fromHex("#20253A"), Elevated = Color3.fromHex("#262C45"), Control = Color3.fromHex("#303754"),
        Text = Color3.fromHex("#F0F2FF"), TextSec = Color3.fromHex("#A3AAC8"), TextMuted = Color3.fromHex("#6F7699"),
        Accent = BaseColors.Violet, Border = Color3.fromHex("#303754")
    }
}

local FontMap = {
    ["Gotham"] = Enum.Font.Gotham,
    ["GothamMedium"] = Enum.Font.GothamMedium,
    ["GothamBold"] = Enum.Font.GothamBold,
    ["Arial"] = Enum.Font.Arial,
    ["SourceSans"] = Enum.Font.SourceSans,
    ["Code"] = Enum.Font.Code
}

-- ============================================================
-- 2. GLOBAL STATE & DEFAULTS
-- ============================================================
local DefaultState = {
    Accepted = false,
    Loaded = false,
    UIVisible = true,
    ActiveTab = "Status",
    LastTab = "Status",
    WindowSize = Vector2.new(760, 510),
    UIScale = 1,
    UIScaleManual = 1,
    Transparency = 0.04,
    Animations = true,
    SmoothScroll = true,
    RememberTab = true,
    Notifications = true,
    ShowFloatingBtn = true,
    ThemeName = "Luxury",
    CustomTheme = false,
    Colors = {
        Deep = BaseColors.Deep, Window = BaseColors.Window, Surface = BaseColors.Surface,
        Raised = BaseColors.Raised, Elevated = BaseColors.Elevated, Control = BaseColors.Control,
        Text = BaseColors.Text, TextSec = BaseColors.TextSec, TextMuted = BaseColors.TextMuted,
        Accent = BaseColors.Lavender, Border = BaseColors.Control
    },
    ESPColors = {
        Box = Color3.fromRGB(166, 156, 199),
        Line = Color3.fromRGB(196, 200, 208),
        Skeleton = Color3.fromRGB(245, 245, 245),
        Health = Color3.fromRGB(110, 231, 183),
        Name = Color3.fromRGB(245, 245, 245),
        Alert = Color3.fromRGB(248, 113, 113),
        Distance = Color3.fromRGB(165, 168, 176),
        Team = Color3.fromRGB(139, 126, 200)
    },
    POV = {
        Color = Color3.fromRGB(166, 156, 199),
        BorderColor = Color3.fromRGB(245, 245, 245),
        Transparency = 0.35,
        Thickness = 1.5,
        Radius = 120,
        Visible = true,
        AutoPOV = false
    },
    Hitbox = {
        Color = Color3.fromRGB(248, 113, 113),
        Transparency = 0.45,
        Border = 1.5,
        Style = "2D"
    },
    Performance = {
        FPSLock = 60,
        FPSCustom = 60,
        ShowFPS = false,
        RemoveGraphics = false,
        ReduceEffects = false,
        DisableParticles = false,
        ReduceDecorative = false,
        PerformanceMode = false
    },
    Nearest = {
        Distance = 250
    },
    AntiAFK = {
        Enabled = true,
        Active = false
    },
    Username = {
        Enabled = true,
        Color = Color3.fromRGB(245, 245, 245),
        CustomText = "",
        Style = "Normal",
        Size = 12,
        Font = "GothamBold",
        Transparency = 0.1,
        AboveHead = true
    },
    UI = {
        Font = "Gotham",
        FontSize = 12,
        FontWeight = "Medium"
    },
    Aimbot = {
        Master = false,
        Mode = "Normal", -- Normal / Nearest / POV / Low HP
        Profile = "Without Shift Lock", -- Without Shift Lock / With Shift Lock
        Rate = 100,
        TeamCheck = true,
        WallCheck = true,
        FriendsCheck = true,
        DeadCheck = true,
        Part = "Head", -- Chest / Neck / Head
        Prediction = true,
        Smoothness = 45,
        Scope = 180
    },
    ESP = {
        Enabled = false,
        POV = false,
        Box = false,
        Line = false,
        Health = false,
        Name = false,
        Skeleton = false,
        Counter = false,
        Alert = false,
        Frame = false,
        Team = false,
        Distance = false,
        Transparency = 0.2,
        Thickness = 1.5,
        BoxStyle = "2D",
        TextSize = 12
    },
    User = {
        Speed = 16,
        Jump = 50,
        Noclip = false,
        WaterWalk = false,
        Fly = false,
        FlyMode = "Camera",
        FlySpeed = 60,
        InfJump = false,
        SuperSpeed = false
    },
    Info = {
        Build = "v8.0.0-LUXURY"
    }
}

local S = HttpService:JSONDecode(HttpService:JSONEncode(DefaultState))
-- Khôi phục kiểu Color3 sau khi clone
local function RestoreColorTables(src, dst)
    for k, v in pairs(src) do
        if typeof(v) == "Color3" then dst[k] = v
        elseif type(v) == "table" and type(dst[k]) == "table" then RestoreColorTables(v, dst[k]) end
    end
end
RestoreColorTables(DefaultState, S)

local SavedConfigs = {
    Default = "{}"
}

-- ============================================================
-- 3. UTILITIES
-- ============================================================
local function Create(cls, props, parent)
    local i = Instance.new(cls)
    for k, v in pairs(props) do i[k] = v end
    if parent then i.Parent = parent end
    return i
end

local function Tween(inst, dur, props, style, dir)
    if not S.Animations or dur > 0.02 then
        dur = S.Animations and (dur or 0.22) or 0.01
    end
    local t = TweenService:Create(inst, TweenInfo.new(dur, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

local function ApplyThemePreset(name)
    local preset = ThemePresets[name] or ThemePresets.Luxury
    S.ThemeName = name
    S.CustomTheme = false
    for k, v in pairs(preset) do
        if S.Colors[k] ~= nil then S.Colors[k] = v end
    end
end

local function ApplyNeumorphic(frame, radius, inset)
    Create("UICorner", {CornerRadius = UDim.new(0, radius or 12)}, frame)
    local stroke = Create("UIStroke", {
        Color = inset and S.Colors.Deep or S.Colors.Border,
        Transparency = inset and 0.25 or 0.65,
        Thickness = inset and 1.5 or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, frame)
    Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, inset and S.Colors.Deep or S.Colors.Control),
            ColorSequenceKeypoint.new(0.5, inset and S.Colors.Control or Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(1, inset and S.Colors.Raised or S.Colors.Deep)
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, inset and 0.2 or 0.65),
            NumberSequenceKeypoint.new(0.5, 0.85),
            NumberSequenceKeypoint.new(1, 0.9)
        }),
        Rotation = 135
    }, stroke)
    return stroke
end

local function GetResponsiveScale()
    local vp = Camera.ViewportSize
    local sX = (vp.X * 0.92) / S.WindowSize.X
    local sY = (vp.Y * 0.84) / S.WindowSize.Y
    return math.clamp(math.min(sX, sY), 0.55, 1) * S.UIScaleManual
end

local function GetExecutorName()
    local n = "Unknown"
    pcall(function()
        if identifyexecutor then n = identifyexecutor() end
    end)
    return n
end

local function GetGameInfo()
    local ok, info = pcall(function()
        return MarketplaceService:GetProductInfo(game.PlaceId)
    end)
    return ok and (info.Name or "Unknown") or "Unknown"
end

-- ============================================================
-- 4. RUNTIME FEATURES (SAFE OPTIMIZATION, ANTIAFK, ESP, AIMBOT, USER)
-- ============================================================
local OptimizationBackups = {}
local AntiAFKConn = nil
local ESPLayer, NotiLayer, TooltipLayer = nil, nil, nil
local ESPObjects = {}
local FPSLabel = nil
local FPSAccum, FPSFrames = 0, 0

local function UpdateAntiAFK()
    if AntiAFKConn then
        pcall(function() AntiAFKConn:Disconnect() end)
        AntiAFKConn = nil
    end
    S.AntiAFK.Active = S.AntiAFK.Enabled
    if S.AntiAFK.Enabled then
        AntiAFKConn = LocalPlayer.Idled:Connect(function()
            pcall(function()
                local vu = game:GetService("VirtualUser")
                vu:CaptureController()
                vu:ClickButton2(Vector2.new())
            end)
        end)
    end
end

local function BackupProp(inst, prop, newVal)
    local key = tostring(inst) .. "_" .. prop
    if OptimizationBackups[key] == nil then
        OptimizationBackups[key] = {inst = inst, prop = prop, old = inst[prop]}
    end
    pcall(function() inst[prop] = newVal end)
end

local function ApplyOptimization()
    if S.Performance.RemoveGraphics then
        pcall(function()
            BackupProp(Lighting, "GlobalShadows", false)
            BackupProp(Lighting, "FogEnd", 9e9)
            for _, v in ipairs(Lighting:GetChildren()) do
                if v:IsA("PostEffect") or v:IsA("Atmosphere") then
                    BackupProp(v, "Enabled", false)
                end
            end
        end)
    end
    if S.Performance.DisableParticles then
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") then
                BackupProp(v, "Enabled", false)
            end
        end
    end
end

local function RestoreGraphics()
    for key, data in pairs(OptimizationBackups) do
        pcall(function()
            if data.inst then data.inst[data.prop] = data.old end
        end)
    end
    OptimizationBackups = {}
    S.Performance.RemoveGraphics = false
    S.Performance.DisableParticles = false
    S.Performance.ReduceEffects = false
    S.Performance.ReduceDecorative = false
    S.Performance.PerformanceMode = false
end

local function ClearESP()
    for _, o in ipairs(ESPObjects) do pcall(function() o:Destroy() end) end
    ESPObjects = {}
end

local function UpdateESP()
    ClearESP()
    if not S.ESP.Enabled or not ESPLayer then return end
    local camPos = Camera.CFrame.Position
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    if S.ESP.POV then
        local r = S.POV.Radius
        local c = Create("Frame", {
            Size = UDim2.new(0, r * 2, 0, r * 2),
            Position = UDim2.new(0.5, -r, 0.5, -r),
            BackgroundTransparency = 1,
            ZIndex = 5
        }, ESPLayer)
        Create("UICorner", {CornerRadius = UDim.new(1, 0)}, c)
        Create("UIStroke", {
            Color = S.POV.Color,
            Thickness = S.POV.Thickness,
            Transparency = S.POV.Transparency
        }, c)
        table.insert(ESPObjects, c)
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local char = plr.Character
            local hum = char:FindFirstChildOfClass("Humanoid")
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local head = char:FindFirstChild("Head")
            if hum and hrp and head then
                local rPos, on1 = Camera:WorldToViewportPoint(hrp.Position)
                local hPos, on2 = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.6, 0))
                local dist = (hrp.Position - camPos).Magnitude
                if (on1 or on2) and dist <= 1000 then
                    local h = math.max(math.abs(rPos.Y - hPos.Y), 24)
                    local w = h * 0.55
                    local tx, ty = rPos.X - w / 2, hPos.Y

                    if S.ESP.Box or S.ESP.Frame then
                        local box = Create("Frame", {
                            Size = UDim2.new(0, w, 0, h),
                            Position = UDim2.new(0, tx, 0, ty),
                            BackgroundTransparency = 1,
                            ZIndex = 6
                        }, ESPLayer)
                        Create("UIStroke", {
                            Color = S.ESPColors.Box,
                            Thickness = S.ESP.Thickness,
                            Transparency = S.ESP.Transparency
                        }, box)
                        table.insert(ESPObjects, box)
                    end

                    if S.ESP.Line then
                        local dx, dy = rPos.X - center.X, rPos.Y - center.Y
                        local line = Create("Frame", {
                            Size = UDim2.new(0, 1, 0, math.sqrt(dx * dx + dy * dy)),
                            Position = UDim2.new(0, center.X, 0, center.Y),
                            AnchorPoint = Vector2.new(0, 0.5),
                            Rotation = math.deg(math.atan2(dy, dx)) + 90,
                            BackgroundColor3 = S.ESPColors.Line,
                            BackgroundTransparency = S.ESP.Transparency,
                            BorderSizePixel = 0,
                            ZIndex = 6
                        }, ESPLayer)
                        table.insert(ESPObjects, line)
                    end

                    if S.ESP.Health then
                        local hb = Create("Frame", {
                            Size = UDim2.new(0, 4, 0, h),
                            Position = UDim2.new(0, tx - 7, 0, ty),
                            BackgroundColor3 = S.Colors.Deep,
                            BorderSizePixel = 0,
                            ZIndex = 6
                        }, ESPLayer)
                        local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                        local hf = Create("Frame", {
                            Size = UDim2.new(1, 0, ratio, 0),
                            Position = UDim2.new(0, 0, 1 - ratio, 0),
                            BackgroundColor3 = S.ESPColors.Health,
                            BorderSizePixel = 0,
                            ZIndex = 7
                        }, hb)
                        table.insert(ESPObjects, hb)
                        table.insert(ESPObjects, hf)
                    end

                    if S.ESP.Name then
                        local nTag = Create("TextLabel", {
                            Size = UDim2.new(0, 160, 0, 16),
                            Position = UDim2.new(0, tx + w / 2 - 80, 0, ty - 18),
                            BackgroundTransparency = 1,
                            Text = plr.Name,
                            TextColor3 = S.ESPColors.Name,
                            TextTransparency = S.ESP.Transparency,
                            TextStrokeTransparency = 0.4,
                            Font = FontMap[S.Username.Font] or Enum.Font.GothamBold,
                            TextSize = S.ESP.TextSize,
                            ZIndex = 7
                        }, ESPLayer)
                        table.insert(ESPObjects, nTag)
                    end

                    if S.ESP.Distance then
                        local dTag = Create("TextLabel", {
                            Size = UDim2.new(0, 80, 0, 14),
                            Position = UDim2.new(0, tx + w / 2 - 40, 0, ty + h + 3),
                            BackgroundTransparency = 1,
                            Text = string.format("[%dm]", math.floor(dist)),
                            TextColor3 = S.ESPColors.Distance,
                            Font = Enum.Font.Code,
                            TextSize = 11,
                            ZIndex = 7
                        }, ESPLayer)
                        table.insert(ESPObjects, dTag)
                    end

                    if S.ESP.Counter then
                        local cTag = Create("TextLabel", {
                            Size = UDim2.new(0, 90, 0, 14),
                            Position = UDim2.new(0, tx + w / 2 - 45, 0, ty - 32),
                            BackgroundTransparency = 1,
                            Text = "HP: " .. math.floor(hum.Health) .. "%",
                            TextColor3 = S.ESPColors.Name,
                            Font = Enum.Font.Code,
                            TextSize = 10,
                            ZIndex = 7
                        }, ESPLayer)
                        table.insert(ESPObjects, cTag)
                    end

                    if S.ESP.Alert and dist < S.Nearest.Distance * 0.5 then
                        local aTag = Create("TextLabel", {
                            Size = UDim2.new(0, 90, 0, 14),
                            Position = UDim2.new(0, tx + w / 2 - 45, 0, ty - 46),
                            BackgroundTransparency = 1,
                            Text = "! ALERT !",
                            TextColor3 = S.ESPColors.Alert,
                            Font = Enum.Font.GothamBold,
                            TextSize = 10,
                            ZIndex = 7
                        }, ESPLayer)
                        table.insert(ESPObjects, aTag)
                    end

                    if S.ESP.Team then
                        local tTag = Create("TextLabel", {
                            Size = UDim2.new(0, 90, 0, 14),
                            Position = UDim2.new(0, tx - 54, 0, ty + 4),
                            BackgroundTransparency = 1,
                            Text = plr.Team and plr.Team.Name or "FFA",
                            TextColor3 = S.ESPColors.Team,
                            Font = Enum.Font.Code,
                            TextSize = 10,
                            ZIndex = 7
                        }, ESPLayer)
                        table.insert(ESPObjects, tTag)
                    end
                end
            end
        end
    end
end

-- Aimbot logic
local lockedPart, lockedTime, smoothAimPos = nil, 0, nil

local function IsShiftLocked()
    return UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
end

local function IsWallBlocked(camPos, part)
    if not S.Aimbot.WallCheck then return false end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LocalPlayer.Character, part.Parent, Camera}
    return Workspace:Raycast(camPos, part.Position - camPos, params) ~= nil
end

local function GetAimbotTarget()
    if not S.Aimbot.Master then return nil end
    if S.Aimbot.Profile == "With Shift Lock" and not IsShiftLocked() then return nil end
    if S.Aimbot.Profile == "Without Shift Lock" and IsShiftLocked() then return nil end

    local best, bestScore = nil, math.huge
    local camPos = Camera.CFrame.Position
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local char = plr.Character
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local valid = true
                if S.Aimbot.TeamCheck and plr.Team and LocalPlayer.Team and plr.Team == LocalPlayer.Team then valid = false end
                if S.Aimbot.FriendsCheck and LocalPlayer:IsFriendsWith(plr.UserId) then valid = false end
                if S.Aimbot.DeadCheck and hum.Health <= 0 then valid = false end

                if valid then
                    local part = char:FindFirstChild(S.Aimbot.Part)
                        or char:FindFirstChild("UpperTorso")
                        or char:FindFirstChild("Torso")
                        or char:FindFirstChild("HumanoidRootPart")
                    if part then
                        local dist = (part.Position - camPos).Magnitude
                        if dist <= S.Aimbot.Scope then
                            local sPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                            if onScreen then
                                local dCenter = (Vector2.new(sPos.X, sPos.Y) - center).Magnitude
                                local inPOV = S.Aimbot.Mode ~= "POV" or dCenter <= S.POV.Radius
                                if inPOV and not IsWallBlocked(camPos, part) then
                                    local score = dist
                                    if S.Aimbot.Mode == "POV" then score = dCenter
                                    elseif S.Aimbot.Mode == "Low HP" then score = hum.Health * 10 + dist * 0.1
                                    elseif S.Aimbot.Mode == "Nearest" and dist > S.Nearest.Distance then valid = false end

                                    if valid and score < bestScore then
                                        bestScore = score
                                        best = part
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return best
end

local function AimStep(dt)
    if not S.Loaded or not S.Aimbot.Master then
        lockedPart, smoothAimPos = nil, nil
        return
    end
    dt = math.clamp(dt, 0.001, 0.05)
    local now = tick()

    local target = lockedPart
    local valid = target and target.Parent and target.Parent:FindFirstChildOfClass("Humanoid") and target.Parent:FindFirstChildOfClass("Humanoid").Health > 0
    if not valid or now - lockedTime > 0.22 then
        local nextT = GetAimbotTarget()
        lockedPart = nextT
        lockedTime = now
        target = nextT
    end

    if target then
        local aimPos = target.Position
        if S.Aimbot.Prediction then
            local root = target.Parent:FindFirstChild("HumanoidRootPart")
            if root then aimPos += root.AssemblyLinearVelocity * 0.075 end
        end
        smoothAimPos = smoothAimPos and smoothAimPos:Lerp(aimPos, math.clamp(dt * 14, 0.05, 0.45)) or aimPos
        local camPos = Camera.CFrame.Position
        local desired = (smoothAimPos - camPos).Unit
        local cur = Camera.CFrame.LookVector
        local angle = math.acos(math.clamp(cur:Dot(desired), -1, 1))
        local maxStep = math.rad(20) * (0.4 + S.Aimbot.Rate / 100)
        local alpha = 1 - math.exp(-((100 - S.Aimbot.Smoothness) / 100) * (S.Aimbot.Rate / 100) * 16 * dt)

        local finalDir = angle > maxStep and cur:Lerp(desired, maxStep / angle).Unit or cur:Lerp(desired, math.clamp(alpha, 0.02, 0.85)).Unit
        Camera.CFrame = CFrame.new(camPos, camPos + finalDir)
    else
        smoothAimPos = nil
    end
end

-- User movement logic
local flyVel, flyGyro = nil, nil
local function UpdateUserMovement()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then return end

    hum.WalkSpeed = S.User.SuperSpeed and math.clamp(S.User.Speed * 4, 16, 300) or math.clamp(S.User.Speed, 8, 250)
    hum.JumpPower = math.clamp(S.User.Jump, 30, 300)
    hum.UseJumpPower = true

    if S.User.Noclip then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end

    if S.User.WaterWalk then
        hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, math.max(hrp.AssemblyLinearVelocity.Y, 0.25), hrp.AssemblyLinearVelocity.Z)
    end

    if S.User.Fly then
        if not flyVel then
            flyVel = Create("BodyVelocity", {P = 1e4, MaxForce = Vector3.new(1e5, 1e5, 1e5), Velocity = Vector3.new()}, hrp)
            flyGyro = Create("BodyGyro", {P = 1e4, MaxTorque = Vector3.new(1e5, 1e5, 1e5), CFrame = hrp.CFrame}, hrp)
        end
        local dir = Vector3.new()
        local camCF = Camera.CFrame
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
        flyVel.Velocity = dir * math.clamp(S.User.FlySpeed, 20, 200)
        flyGyro.CFrame = camCF
    else
        if flyVel then flyVel:Destroy() flyVel = nil end
        if flyGyro then flyGyro:Destroy() flyGyro = nil end
    end

    if S.Username.Enabled then
        local bill = char:FindFirstChild("BeusCustomName")
        if not bill then
            bill = Create("BillboardGui", {
                Name = "BeusCustomName",
                Size = UDim2.new(0, 140, 0, 24),
                StudsOffset = Vector3.new(0, 2.6, 0),
                AlwaysOnTop = true
            }, char:FindFirstChild("Head") or hrp)
            Create("TextLabel", {
                Name = "Lbl",
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                Font = FontMap[S.Username.Font] or Enum.Font.GothamBold,
                TextSize = S.Username.Size,
                TextColor3 = S.Username.Color,
                TextTransparency = S.Username.Transparency,
                TextStrokeTransparency = 0.5,
                Text = (S.Username.CustomText ~= "" and S.Username.CustomText or LocalPlayer.Name) .. " (" .. S.Username.Style .. ")"
            }, bill)
        else
            local lbl = bill:FindFirstChild("Lbl")
            if lbl then
                lbl.Font = FontMap[S.Username.Font] or Enum.Font.GothamBold
                lbl.TextSize = S.Username.Size
                lbl.TextColor3 = S.Username.Color
                lbl.TextTransparency = S.Username.Transparency
                lbl.Text = (S.Username.CustomText ~= "" and S.Username.CustomText or LocalPlayer.Name) .. " (" .. S.Username.Style .. ")"
            end
        end
    end
end

-- Infinite jump handler
local infJumpConn = UserInputService.JumpRequest:Connect(function()
    if S.Loaded and S.User.InfJump and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

RunService.RenderStepped:Connect(function(dt)
    if not S.Loaded then return end
    UpdateUserMovement()

    -- FPS calc & lock
    FPSAccum += dt
    FPSFrames += 1
    if FPSAccum >= 0.5 then
        local fps = math.floor(FPSFrames / FPSAccum)
        FPSAccum, FPSFrames = 0, 0
        if FPSLabel then
            FPSLabel.Visible = S.Performance.ShowFPS
            FPSLabel.Text = "FPS: " .. fps
        end
    end
end)

task.spawn(function()
    while task.wait(0.08) do
        if S.Loaded then UpdateESP() end
    end
end)

-- ============================================================
-- 5. NOTIFICATION, TOOLTIP & COLOR PICKER ENGINE
-- ============================================================
local function Notify(title, msg, kind)
    if not S.Notifications or not NotiLayer then return end
    local col = kind == "success" and BaseColors.Success
        or kind == "warning" and BaseColors.Warning
        or kind == "error" and BaseColors.Danger
        or S.Colors.Accent

    local toast = Create("Frame", {
        Size = UDim2.new(0, 290, 0, 62),
        Position = UDim2.new(1, 320, 0, 68),
        BackgroundColor3 = S.Colors.Raised,
        BorderSizePixel = 0,
        ZIndex = 950
    }, NotiLayer)
    ApplyNeumorphic(toast, 12, false)

    Create("Frame", {
        Size = UDim2.new(0, 3, 1, -14),
        Position = UDim2.new(0, 8, 0, 7),
        BackgroundColor3 = col,
        BorderSizePixel = 0,
        ZIndex = 951
    }, toast)

    Create("TextLabel", {
        Size = UDim2.new(1, -24, 0, 20), Position = UDim2.new(0, 16, 0, 8),
        BackgroundTransparency = 1, Text = title, TextColor3 = S.Colors.Text,
        Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 951
    }, toast)

    Create("TextLabel", {
        Size = UDim2.new(1, -24, 0, 26), Position = UDim2.new(0, 16, 0, 28),
        BackgroundTransparency = 1, Text = msg, TextColor3 = S.Colors.TextSec,
        Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 951
    }, toast)

    Tween(toast, 0.25, {Position = UDim2.new(1, -304, 0, 68)}, Enum.EasingStyle.Back)
    task.delay(3.2, function()
        if toast then
            Tween(toast, 0.2, {Position = UDim2.new(1, 320, 0, 68)})
            task.wait(0.22)
            toast:Destroy()
        end
    end)
end

local function ShowConfirm(title, desc, onConfirm)
    local root = CoreGui:FindFirstChild("BeusHubRoot")
    if not root then return end
    local overlay = Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.55, ZIndex = 960
    }, root)

    local modal = Create("Frame", {
        Size = UDim2.new(0, 340, 0, 180), Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = S.Colors.Surface,
        BorderSizePixel = 0, ZIndex = 961
    }, overlay)
    ApplyNeumorphic(modal, 16, false)

    Create("TextLabel", {
        Size = UDim2.new(1, -32, 0, 24), Position = UDim2.new(0, 16, 0, 16),
        BackgroundTransparency = 1, Text = title, TextColor3 = S.Colors.Text,
        Font = Enum.Font.GothamBold, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 962
    }, modal)

    Create("TextLabel", {
        Size = UDim2.new(1, -32, 0, 50), Position = UDim2.new(0, 16, 0, 46),
        BackgroundTransparency = 1, Text = desc, TextColor3 = S.Colors.TextSec,
        Font = Enum.Font.Gotham, TextSize = 12, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 962
    }, modal)

    local noBtn = Create("TextButton", {
        Size = UDim2.new(0, 140, 0, 34), Position = UDim2.new(0, 16, 1, -48),
        BackgroundColor3 = S.Colors.Raised, Text = "Hủy", TextColor3 = S.Colors.Text,
        Font = Enum.Font.GothamMedium, TextSize = 12, AutoButtonColor = false, ZIndex = 962
    }, modal)
    ApplyNeumorphic(noBtn, 8, false)

    local yesBtn = Create("TextButton", {
        Size = UDim2.new(0, 140, 0, 34), Position = UDim2.new(1, -156, 1, -48),
        BackgroundColor3 = S.Colors.Accent, Text = "Xác Nhận", TextColor3 = S.Colors.Deep,
        Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false, ZIndex = 962
    }, modal)
    Create("UICorner", {CornerRadius = UDim.new(0, 8)}, yesBtn)

    noBtn.MouseButton1Click:Connect(function() overlay:Destroy() end)
    yesBtn.MouseButton1Click:Connect(function()
        overlay:Destroy()
        if onConfirm then onConfirm() end
    end)
end

local function ShowColorPicker(title, initialColor, onChanged)
    local root = CoreGui:FindFirstChild("BeusHubRoot")
    if not root then return end
    local col = initialColor or Color3.fromRGB(255, 255, 255)

    local overlay = Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.5, ZIndex = 970
    }, root)

    local box = Create("Frame", {
        Size = UDim2.new(0, 300, 0, 230), Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = S.Colors.Surface,
        BorderSizePixel = 0, ZIndex = 971
    }, overlay)
    ApplyNeumorphic(box, 14, false)

    Create("TextLabel", {
        Size = UDim2.new(1, -28, 0, 22), Position = UDim2.new(0, 14, 0, 12),
        BackgroundTransparency = 1, Text = title, TextColor3 = S.Colors.Text,
        Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 972
    }, box)

    local preview = Create("Frame", {
        Size = UDim2.new(1, -28, 0, 30), Position = UDim2.new(0, 14, 0, 40),
        BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = 972
    }, box)
    Create("UICorner", {CornerRadius = UDim.new(0, 8)}, preview)

    local r, g, b = math.floor(col.R * 255), math.floor(col.G * 255), math.floor(col.B * 255)

    local function MakeChannel(label, val, yPos, setter)
        Create("TextLabel", {
            Size = UDim2.new(0, 20, 0, 18), Position = UDim2.new(0, 14, 0, yPos),
            BackgroundTransparency = 1, Text = label, TextColor3 = S.Colors.TextSec,
            Font = Enum.Font.GothamBold, TextSize = 11, ZIndex = 972
        }, box)
        local track = Create("Frame", {
            Size = UDim2.new(1, -64, 0, 6), Position = UDim2.new(0, 38, 0, yPos + 6),
            BackgroundColor3 = S.Colors.Deep, ZIndex = 972
        }, box)
        Create("UICorner", {CornerRadius = UDim.new(1, 0)}, track)
        local fill = Create("Frame", {
            Size = UDim2.new(val / 255, 0, 1, 0), BackgroundColor3 = S.Colors.Accent, ZIndex = 973
        }, track)
        local drag = false
        track.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = true end
        end)
        UserInputService.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
        end)
        UserInputService.InputChanged:Connect(function(i)
            if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local p = math.clamp((i.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                local v = math.floor(p * 255)
                fill.Size = UDim2.new(p, 0, 1, 0)
                setter(v)
                col = Color3.fromRGB(r, g, b)
                preview.BackgroundColor3 = col
                if onChanged then onChanged(col) end
            end
        end)
    end

    MakeChannel("R", r, 82, function(v) r = v end)
    MakeChannel("G", g, 114, function(v) g = v end)
    MakeChannel("B", b, 146, function(v) b = v end)

    local closeBtn = Create("TextButton", {
        Size = UDim2.new(0, 90, 0, 30), Position = UDim2.new(1, -104, 1, -42),
        BackgroundColor3 = S.Colors.Accent, Text = "Xong", TextColor3 = S.Colors.Deep,
        Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false, ZIndex = 972
    }, box)
    Create("UICorner", {CornerRadius = UDim.new(0, 8)}, closeBtn)
    closeBtn.MouseButton1Click:Connect(function() overlay:Destroy() end)
end

-- ============================================================
-- 6. LOADING SCREEN & TERMS DIALOG
-- ============================================================
local function ShowLoading(onDone)
    local gui = Create("ScreenGui", {Name = "BeusLoading", ResetOnSpawn = false, IgnoreGuiInset = true}, CoreGui)
    Create("Frame", {Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = BaseColors.Deep, ZIndex = 1}, gui)

    local card = Create("Frame", {
        Size = UDim2.new(0, 360, 0, 150), Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = BaseColors.Surface,
        BorderSizePixel = 0, ZIndex = 2
    }, gui)
    ApplyNeumorphic(card, 16, false)

    Create("TextLabel", {
        Size = UDim2.new(1, -36, 0, 26), Position = UDim2.new(0, 18, 0, 18),
        BackgroundTransparency = 1, Text = "BEUS HUB • Loading", TextColor3 = BaseColors.Text,
        Font = Enum.Font.GothamBold, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3
    }, card)

    local barBg = Create("Frame", {
        Size = UDim2.new(1, -36, 0, 5), Position = UDim2.new(0, 18, 0, 72),
        BackgroundColor3 = BaseColors.Deep, ZIndex = 3
    }, card)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, barBg)

    local fill = Create("Frame", {
        Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = BaseColors.Lavender, ZIndex = 4
    }, barBg)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)

    local status = Create("TextLabel", {
        Size = UDim2.new(1, -36, 0, 20), Position = UDim2.new(0, 18, 0, 92),
        BackgroundTransparency = 1, Text = "Initializing modules...", TextColor3 = BaseColors.TextSec,
        Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3
    }, card)

    for i = 1, 50 do
        fill.Size = UDim2.new(i / 50, 0, 1, 0)
        if i == 25 then status.Text = "Applying Neumorphic layout..." end
        if i == 45 then status.Text = "[ Beus Hub ] Loaded Success..." status.TextColor3 = BaseColors.Success end
        task.wait(0.16)
    end
    task.wait(0.4)
    gui:Destroy()
    if onDone then onDone() end
end

local function ShowTerms(onAccept)
    local gui = Create("ScreenGui", {Name = "BeusTerms", ResetOnSpawn = false, IgnoreGuiInset = true}, CoreGui)
    Create("Frame", {Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = BaseColors.Deep, BackgroundTransparency = 0.25, ZIndex = 1}, gui)

    local dialog = Create("Frame", {
        Size = UDim2.new(0, 360, 0, 195), Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = BaseColors.Surface,
        BorderSizePixel = 0, ZIndex = 2
    }, gui)
    ApplyNeumorphic(dialog, 16, false)

    Create("TextLabel", {
        Size = UDim2.new(1, -32, 0, 24), Position = UDim2.new(0, 16, 0, 18),
        BackgroundTransparency = 1, Text = "Beus Hub", TextColor3 = BaseColors.Text,
        Font = Enum.Font.GothamBold, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3
    }, dialog)

    Create("TextLabel", {
        Size = UDim2.new(1, -32, 0, 20), Position = UDim2.new(0, 16, 0, 48),
        BackgroundTransparency = 1, Text = "Accept the Hub's Terms", TextColor3 = BaseColors.Lavender,
        Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3
    }, dialog)

    Create("TextLabel", {
        Size = UDim2.new(1, -32, 0, 36), Position = UDim2.new(0, 16, 0, 72),
        BackgroundTransparency = 1, Text = "We are not responsible for your account.",
        TextColor3 = BaseColors.TextSec, Font = Enum.Font.Gotham, TextSize = 12,
        TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3
    }, dialog)

    local yes = Create("TextButton", {
        Size = UDim2.new(0, 150, 0, 34), Position = UDim2.new(0, 16, 1, -48),
        BackgroundColor3 = BaseColors.Lavender, Text = "Yes / Tiếp Tục", TextColor3 = BaseColors.Deep,
        Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false, ZIndex = 3
    }, dialog)
    Create("UICorner", {CornerRadius = UDim.new(0, 9)}, yes)

    local no = Create("TextButton", {
        Size = UDim2.new(0, 150, 0, 34), Position = UDim2.new(1, -166, 1, -48),
        BackgroundColor3 = BaseColors.Raised, Text = "No / Kick", TextColor3 = BaseColors.Text,
        Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false, ZIndex = 3
    }, dialog)
    ApplyNeumorphic(no, 9, false)

    yes.MouseButton1Click:Connect(function()
        S.Accepted = true
        gui:Destroy()
        if onAccept then onAccept() end
    end)
    no.MouseButton1Click:Connect(function()
        LocalPlayer:Kick("User Does Not Accept Terms")
    end)
end

-- ============================================================
-- 7. MAIN UI BUILDER (TOP NAV + 6 TABS)
-- ============================================================
local RootGui, MainWindow, NavBar, NavIndicator, ScrollFrame, WindowScaleObj
local NavButtons = {}
local SearchQuery = ""

local function AttachTooltip(btn, text)
    if not text then return end
    local tip = Create("TextLabel", {
        Size = UDim2.new(0, 0, 0, 22), AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = S.Colors.Deep, BackgroundTransparency = 0.05,
        Text = "  " .. text .. "  ", TextColor3 = S.Colors.Text, Font = Enum.Font.Gotham, TextSize = 10,
        Visible = false, ZIndex = 990
    }, RootGui)
    Create("UICorner", {CornerRadius = UDim.new(0, 6)}, tip)
    btn.MouseEnter:Connect(function()
        tip.Position = UDim2.new(0, btn.AbsolutePosition.X, 0, btn.AbsolutePosition.Y - 26)
        tip.Visible = true
    end)
    btn.MouseLeave:Connect(function() tip.Visible = false end)
end

local function SetUIVisible(vis)
    S.UIVisible = vis
    if not MainWindow then return end
    if vis then
        MainWindow.Visible = true
        MainWindow.Size = UDim2.new(0, S.WindowSize.X * 0.92, 0, S.WindowSize.Y * 0.92)
        Tween(MainWindow, 0.22, {Size = UDim2.new(0, S.WindowSize.X, 0, S.WindowSize.Y)}, Enum.EasingStyle.Back)
    else
        Tween(MainWindow, 0.15, {Size = UDim2.new(0, S.WindowSize.X * 0.92, 0, S.WindowSize.Y * 0.92)})
        task.delay(0.16, function()
            if not S.UIVisible and MainWindow then MainWindow.Visible = false end
        end)
    end
end

-- Control builders
local function AddSection(parent, title)
    Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = parent:GetAttribute("Order") or 0,
        Text = string.upper(title), TextColor3 = S.Colors.TextMuted, Font = Enum.Font.GothamBold,
        TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 52
    }, parent)
    parent:SetAttribute("Order", (parent:GetAttribute("Order") or 0) + 1)
end

local function AddCard(parent)
    local c = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = S.Colors.Surface, BackgroundTransparency = 0.05, BorderSizePixel = 0,
        LayoutOrder = parent:GetAttribute("Order") or 0, ZIndex = 50
    }, parent)
    ApplyNeumorphic(c, 12, false)
    Create("UIPadding", {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}, c)
    Create("UIListLayout", {FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6)}, c)
    parent:SetAttribute("Order", (parent:GetAttribute("Order") or 0) + 1)
    return c
end

local function AddToggle(parent, label, default, desc, callback)
    if SearchQuery ~= "" and not string.find(string.lower(label .. " " .. desc), string.lower(SearchQuery), 1, true) then return end
    local row = Create("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, ZIndex = 51}, parent)
    Create("TextLabel", {
        Size = UDim2.new(0.8, 0, 0, 18), BackgroundTransparency = 1, Text = label,
        TextColor3 = S.Colors.Text, Font = Enum.Font.GothamMedium, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 52
    }, row)
    if desc and desc ~= "" then
        Create("TextLabel", {
            Size = UDim2.new(0.8, 0, 0, 14), Position = UDim2.new(0, 0, 0, 17), BackgroundTransparency = 1,
            Text = desc, TextColor3 = S.Colors.TextMuted, Font = Enum.Font.Gotham, TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 52
        }, row)
    end
    local btn = Create("TextButton", {
        Size = UDim2.new(0, 42, 0, 22), Position = UDim2.new(1, -44, 0.5, -11),
        BackgroundColor3 = default and S.Colors.Accent or S.Colors.Deep, Text = "", AutoButtonColor = false, ZIndex = 52
    }, row)
    ApplyNeumorphic(btn, 11, true)
    local knob = Create("Frame", {
        Size = UDim2.new(0, 16, 0, 16), Position = UDim2.new(0, default and 23 or 3, 0.5, -8),
        BackgroundColor3 = S.Colors.Text, ZIndex = 53
    }, btn)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)
    local on = default
    btn.MouseButton1Click:Connect(function()
        on = not on
        Tween(btn, 0.18, {BackgroundColor3 = on and S.Colors.Accent or S.Colors.Deep})
        Tween(knob, 0.18, {Position = UDim2.new(0, on and 23 or 3, 0.5, -8)}, Enum.EasingStyle.Back)
        if callback then callback(on) end
    end)
    AttachTooltip(btn, desc)
end

local function AddSlider(parent, label, minV, maxV, default, desc, callback)
    if SearchQuery ~= "" and not string.find(string.lower(label .. " " .. desc), string.lower(SearchQuery), 1, true) then return end
    local row = Create("Frame", {Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, ZIndex = 51}, parent)
    Create("TextLabel", {
        Size = UDim2.new(0.75, 0, 0, 16), BackgroundTransparency = 1, Text = label,
        TextColor3 = S.Colors.Text, Font = Enum.Font.GothamMedium, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 52
    }, row)
    local valLbl = Create("TextLabel", {
        Size = UDim2.new(0, 56, 0, 16), Position = UDim2.new(1, -58, 0, 0), BackgroundTransparency = 1,
        Text = tostring(default), TextColor3 = S.Colors.Accent, Font = Enum.Font.GothamBold,
        TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 52
    }, row)
    local track = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 1, -14),
        BackgroundColor3 = S.Colors.Deep, ZIndex = 52
    }, row)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, track)
    local ratio = (default - minV) / math.max(maxV - minV, 1)
    local fill = Create("Frame", {Size = UDim2.new(ratio, 0, 1, 0), BackgroundColor3 = S.Colors.Accent, ZIndex = 53}, track)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)
    local knob = Create("Frame", {Size = UDim2.new(0, 12, 0, 12), Position = UDim2.new(ratio, -6, 0.5, -6), BackgroundColor3 = S.Colors.Text, ZIndex = 54}, track)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)

    local drag = false
    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = true end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local p = math.clamp((i.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
            local v = math.floor(minV + p * (maxV - minV) + 0.5)
            valLbl.Text = tostring(v)
            fill.Size = UDim2.new(p, 0, 1, 0)
            knob.Position = UDim2.new(p, -6, 0.5, -6)
            if callback then callback(v) end
        end
    end)
    AttachTooltip(knob, desc or ("Giới hạn: " .. minV .. " - " .. maxV))
end

local function AddDropdown(parent, label, options, default, callback)
    if SearchQuery ~= "" and not string.find(string.lower(label), string.lower(SearchQuery), 1, true) then return end
    local row = Create("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, ZIndex = 51}, parent)
    Create("TextLabel", {
        Size = UDim2.new(0.55, 0, 1, 0), BackgroundTransparency = 1, Text = label,
        TextColor3 = S.Colors.Text, Font = Enum.Font.GothamMedium, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 52
    }, row)
    local btn = Create("TextButton", {
        Size = UDim2.new(0, 120, 0, 24), Position = UDim2.new(1, -122, 0.5, -12),
        BackgroundColor3 = S.Colors.Raised, Text = default, TextColor3 = S.Colors.Text,
        Font = Enum.Font.Gotham, TextSize = 11, AutoButtonColor = false, ZIndex = 52
    }, row)
    ApplyNeumorphic(btn, 7, true)
    local idx = 1
    for i, o in ipairs(options) do if o == default then idx = i end end
    btn.MouseButton1Click:Connect(function()
        idx = idx % #options + 1
        btn.Text = options[idx]
        if callback then callback(options[idx]) end
    end)
end

local function AddColorRow(parent, label, currentColor, callback)
    if SearchQuery ~= "" and not string.find(string.lower(label), string.lower(SearchQuery), 1, true) then return end
    local row = Create("Frame", {Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, ZIndex = 51}, parent)
    Create("TextLabel", {
        Size = UDim2.new(0.75, 0, 1, 0), BackgroundTransparency = 1, Text = label,
        TextColor3 = S.Colors.Text, Font = Enum.Font.Gotham, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 52
    }, row)
    local sw = Create("TextButton", {
        Size = UDim2.new(0, 44, 0, 20), Position = UDim2.new(1, -46, 0.5, -10),
        BackgroundColor3 = currentColor, Text = "", AutoButtonColor = false, ZIndex = 52
    }, row)
    Create("UICorner", {CornerRadius = UDim.new(0, 6)}, sw)
    sw.MouseButton1Click:Connect(function()
        ShowColorPicker(label, sw.BackgroundColor3, function(c)
            sw.BackgroundColor3 = c
            if callback then callback(c) end
        end)
    end)
end

local function AddButtonRow(parent, label, btnText, danger, callback)
    local row = Create("Frame", {Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, ZIndex = 51}, parent)
    Create("TextLabel", {
        Size = UDim2.new(0.65, 0, 1, 0), BackgroundTransparency = 1, Text = label,
        TextColor3 = S.Colors.Text, Font = Enum.Font.Gotham, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 52
    }, row)
    local btn = Create("TextButton", {
        Size = UDim2.new(0, 110, 0, 24), Position = UDim2.new(1, -112, 0.5, -12),
        BackgroundColor3 = danger and BaseColors.Danger or S.Colors.Raised,
        BackgroundTransparency = danger and 0.75 or 0,
        Text = btnText, TextColor3 = danger and BaseColors.Danger or S.Colors.Text,
        Font = Enum.Font.GothamBold, TextSize = 11, AutoButtonColor = false, ZIndex = 52
    }, row)
    ApplyNeumorphic(btn, 7, false)
    btn.MouseButton1Click:Connect(callback)
end

-- ============================================================
-- 8. TAB RENDERERS
-- ============================================================
local RenderTab

local function SelectTab(name, animate)
    S.ActiveTab = name
    if S.RememberTab then S.LastTab = name end

    local tabNames = {"Status", "Settings", "Aimbot", "ESP", "User", "Info"}
    local idx = 1
    for i, n in ipairs(tabNames) do if n == name then idx = i end end

    if NavIndicator and NavBar then
        local bw = NavBar.AbsoluteSize.X / #tabNames
        Tween(NavIndicator, animate and 0.22 or 0.01, {
            Position = UDim2.new(0, (idx - 1) * bw + 4, 0, 4),
            Size = UDim2.new(0, bw - 8, 1, -8)
        })
    end

    for tabName, btn in pairs(NavButtons) do
        local lbl = btn:FindFirstChildOfClass("TextLabel")
        if lbl then
            Tween(lbl, 0.15, {TextColor3 = (tabName == name) and S.Colors.Text or S.Colors.TextSec})
        end
    end
    RenderTab(name)
end

RenderTab = function(tabName)
    for _, c in ipairs(ScrollFrame:GetChildren()) do
        if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
    end
    ScrollFrame:SetAttribute("Order", 0)

    -- TAB 01: STATUS — chỉ có đúng dòng chữ căn giữa + hiệu ứng mờ nhẹ
    if tabName == "Status" then
        local holder = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 360), BackgroundTransparency = 1,
            LayoutOrder = 0, ZIndex = 50
        }, ScrollFrame)
        local lbl = Create("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
            Text = "Waiting for Release...", TextColor3 = S.Colors.TextSec,
            Font = Enum.Font.GothamMedium, TextSize = 18, TextTransparency = 0.15, ZIndex = 51
        }, holder)
        task.spawn(function()
            while lbl and lbl.Parent do
                Tween(lbl, 1.2, {TextTransparency = 0.55}, Enum.EasingStyle.Sine)
                task.wait(1.25)
                if not lbl.Parent then break end
                Tween(lbl, 1.2, {TextTransparency = 0.15}, Enum.EasingStyle.Sine)
                task.wait(1.25)
            end
        end)
        return
    end

    -- TAB 02: SETTINGS
    if tabName == "Settings" then
        local searchCard = AddCard(ScrollFrame)
        local sBox = Create("TextBox", {
            Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = S.Colors.Deep,
            PlaceholderText = "Search settings...", Text = SearchQuery,
            TextColor3 = S.Colors.Text, PlaceholderColor3 = S.Colors.TextMuted,
            Font = Enum.Font.Gotham, TextSize = 12, ClearTextOnFocus = false, ZIndex = 52
        }, searchCard)
        ApplyNeumorphic(sBox, 7, true)
        sBox.FocusLost:Connect(function()
            SearchQuery = sBox.Text
            RenderTab("Settings")
        end)

        AddSection(ScrollFrame, "A. UI Settings")
        local cA = AddCard(ScrollFrame)
        AddToggle(cA, "Enable UI Animations", S.Animations, "Bật/tắt hiệu ứng chuyển động", function(v) S.Animations = v end)
        AddSlider(cA, "UI Transparency (%)", 0, 20, math.floor(S.Transparency * 100), "Độ trong suốt cửa sổ chính", function(v)
            S.Transparency = v / 100
            if MainWindow then MainWindow.BackgroundTransparency = S.Transparency end
        end)
        AddSlider(cA, "UI Scale", 70, 130, math.floor(S.UIScaleManual * 100), "Tỉ lệ toàn bộ giao diện", function(v)
            S.UIScaleManual = v / 100
            if WindowScaleObj then WindowScaleObj.Scale = GetResponsiveScale() end
        end)
        AddDropdown(cA, "Window Size", {"Compact 640x430", "Standard 760x510", "Wide 860x560"}, "Standard 760x510", function(v)
            if v:find("Compact") then S.WindowSize = Vector2.new(640, 430)
            elseif v:find("Wide") then S.WindowSize = Vector2.new(860, 560)
            else S.WindowSize = Vector2.new(760, 510) end
            if MainWindow then Tween(MainWindow, 0.2, {Size = UDim2.new(0, S.WindowSize.X, 0, S.WindowSize.Y)}) end
        end)
        AddToggle(cA, "Remember Last Tab", S.RememberTab, "Lưu tab đang chọn khi mở lại", function(v) S.RememberTab = v end)
        AddToggle(cA, "Notification Settings", S.Notifications, "Bật thông báo hệ thống", function(v) S.Notifications = v end)
        AddToggle(cA, "Smooth Scrolling", S.SmoothScroll, "Cuộn mượt trong danh sách", function(v) S.SmoothScroll = v end)
        AddToggle(cA, "Show Floating Toggle Button", S.ShowFloatingBtn, "Hiện nút nổi ẩn/hiện UI", function(v)
            S.ShowFloatingBtn = v
            local fb = RootGui:FindFirstChild("FloatingToggle")
            if fb then fb.Visible = v end
        end)
        AddButtonRow(cA, "Reset UI Settings", "Reset UI", true, function()
            S.UIScaleManual, S.Transparency, S.Animations, S.Notifications = 1, 0.04, true, true
            if WindowScaleObj then WindowScaleObj.Scale = GetResponsiveScale() end
            RenderTab("Settings")
            Notify("UI Settings", "Đã đặt lại cài đặt giao diện.", "warning")
        end)

        AddSection(ScrollFrame, "B. Theme Customization")
        local cB = AddCard(ScrollFrame)
        AddDropdown(cB, "Theme Preset", {"Luxury", "Dark", "Midnight", "Custom"}, S.ThemeName, function(v)
            if v ~= "Custom" then ApplyThemePreset(v) end
            S.ThemeName = v
            RenderTab("Settings")
            Notify("Theme", "Đã áp dụng chủ đề: " .. v, "success")
        end)
        AddColorRow(cB, "Accent Color", S.Colors.Accent, function(c) S.Colors.Accent = c end)
        AddColorRow(cB, "Background Color", S.Colors.Window, function(c) S.Colors.Window = c end)
        AddColorRow(cB, "Surface Color", S.Colors.Surface, function(c) S.Colors.Surface = c end)
        AddColorRow(cB, "Border Color", S.Colors.Border, function(c) S.Colors.Border = c end)
        AddColorRow(cB, "Text Color", S.Colors.Text, function(c) S.Colors.Text = c end)

        AddSection(ScrollFrame, "C. ESP Color Customization")
        local cC = AddCard(ScrollFrame)
        AddColorRow(cC, "ESP Box Color", S.ESPColors.Box, function(c) S.ESPColors.Box = c end)
        AddColorRow(cC, "ESP Line Color", S.ESPColors.Line, function(c) S.ESPColors.Line = c end)
        AddColorRow(cC, "ESP Skeleton Color", S.ESPColors.Skeleton, function(c) S.ESPColors.Skeleton = c end)
        AddColorRow(cC, "ESP Health Color", S.ESPColors.Health, function(c) S.ESPColors.Health = c end)
        AddColorRow(cC, "ESP Name Color", S.ESPColors.Name, function(c) S.ESPColors.Name = c end)
        AddColorRow(cC, "ESP Alert Color", S.ESPColors.Alert, function(c) S.ESPColors.Alert = c end)
        AddColorRow(cC, "ESP Distance Color", S.ESPColors.Distance, function(c) S.ESPColors.Distance = c end)
        AddColorRow(cC, "ESP Team Color", S.ESPColors.Team, function(c) S.ESPColors.Team = c end)

        AddSection(ScrollFrame, "D. POV Color Customization")
        local cD = AddCard(ScrollFrame)
        AddColorRow(cD, "POV Circle Color", S.POV.Color, function(c) S.POV.Color = c end)
        AddColorRow(cD, "POV Border Color", S.POV.BorderColor, function(c) S.POV.BorderColor = c end)
        AddSlider(cD, "POV Transparency (%)", 0, 90, math.floor(S.POV.Transparency * 100), "Độ trong suốt vòng POV", function(v) S.POV.Transparency = v / 100 end)
        AddSlider(cD, "POV Thickness", 1, 5, math.floor(S.POV.Thickness), "Độ dày viền POV", function(v) S.POV.Thickness = v end)

        AddSection(ScrollFrame, "E. Hitbox Customization")
        local cE = AddCard(ScrollFrame)
        AddColorRow(cE, "Hitbox Color", S.Hitbox.Color, function(c) S.Hitbox.Color = c end)
        AddSlider(cE, "Hitbox Transparency (%)", 0, 90, math.floor(S.Hitbox.Transparency * 100), "", function(v) S.Hitbox.Transparency = v / 100 end)
        AddSlider(cE, "Hitbox Border", 1, 4, math.floor(S.Hitbox.Border), "", function(v) S.Hitbox.Border = v end)
        AddDropdown(cE, "Hitbox Display Style", {"3D", "2D", "Box"}, S.Hitbox.Style, function(v) S.Hitbox.Style = v end)

        AddSection(ScrollFrame, "F. Performance Settings")
        local cF = AddCard(ScrollFrame)
        AddSlider(cF, "FPS Lock (Default 60)", 30, 240, S.Performance.FPSLock, "Giới hạn FPS mục tiêu", function(v) S.Performance.FPSLock = v S.Performance.FPSCustom = v end)
        AddToggle(cF, "FPS Display", S.Performance.ShowFPS, "Hiển thị bộ đếm FPS", function(v) S.Performance.ShowFPS = v end)

        AddSection(ScrollFrame, "G & H. POV & Nearest Settings")
        local cG = AddCard(ScrollFrame)
        AddSlider(cG, "POV Radius (Max 360)", 20, 360, S.POV.Radius, "Bán kính vòng POV", function(v) S.POV.Radius = v end)
        AddToggle(cG, "POV Visibility", S.POV.Visible, "Bật hiển thị vòng POV", function(v) S.POV.Visible = v end)
        AddSlider(cG, "Nearest Distance (Meters)", 50, 1000, S.Nearest.Distance, "Khoảng cách mục tiêu gần nhất", function(v) S.Nearest.Distance = v end)

        AddSection(ScrollFrame, "I. Lag Optimization")
        local cI = AddCard(ScrollFrame)
        AddToggle(cI, "Remove Unnecessary Graphics", S.Performance.RemoveGraphics, "Tắt bóng đổ & hậu kỳ", function(v) S.Performance.RemoveGraphics = v ApplyOptimization() end)
        AddToggle(cI, "Reduce Visual Effects", S.Performance.ReduceEffects, "Giảm hiệu ứng", function(v) S.Performance.ReduceEffects = v end)
        AddToggle(cI, "Disable Unnecessary Particles", S.Performance.DisableParticles, "Tắt hạt không cần thiết", function(v) S.Performance.DisableParticles = v ApplyOptimization() end)
        AddToggle(cI, "Reduce Decorative Effects", S.Performance.ReduceDecorative, "Giảm trang trí", function(v) S.Performance.ReduceDecorative = v end)
        AddToggle(cI, "Performance Mode", S.Performance.PerformanceMode, "Chế độ ưu tiên hiệu năng", function(v) S.Performance.PerformanceMode = v if v then ApplyOptimization() end end)
        AddButtonRow(cI, "Restore Default Graphics", "Restore", false, function()
            RestoreGraphics()
            Notify("Graphics", "Đã khôi phục đồ họa mặc định an toàn.", "success")
            RenderTab("Settings")
        end)

        AddSection(ScrollFrame, "J. Anti-AFK")
        local cJ = AddCard(ScrollFrame)
        AddToggle(cJ, "Anti-AFK Toggle", S.AntiAFK.Enabled, "Tránh bị ngắt kết nối khi treo máy", function(v)
            S.AntiAFK.Enabled = v
            UpdateAntiAFK()
        end)

        AddSection(ScrollFrame, "K. Username Customization")
        local cK = AddCard(ScrollFrame)
        AddToggle(cK, "Enable Username Display", S.Username.Enabled, "Hiện tên phía trên nhân vật", function(v) S.Username.Enabled = v end)
        AddColorRow(cK, "Username Color", S.Username.Color, function(c) S.Username.Color = c end)
        AddDropdown(cK, "Display Style", {"Normal", "Bold", "Glow"}, S.Username.Style, function(v) S.Username.Style = v end)
        AddSlider(cK, "Text Size", 10, 20, S.Username.Size, "", function(v) S.Username.Size = v end)
        AddDropdown(cK, "Username Font", {"Gotham", "GothamBold", "Arial", "Code"}, S.Username.Font, function(v) S.Username.Font = v end)
        AddSlider(cK, "Text Transparency (%)", 0, 90, math.floor(S.Username.Transparency * 100), "", function(v) S.Username.Transparency = v / 100 end)

        AddSection(ScrollFrame, "L. Font Customization")
        local cL = AddCard(ScrollFrame)
        AddDropdown(cL, "UI Font Selection", {"Gotham", "GothamMedium", "GothamBold", "Arial", "SourceSans"}, S.UI.Font, function(v) S.UI.Font = v end)
        AddSlider(cL, "Font Size", 10, 16, S.UI.FontSize, "Kích thước chữ UI", function(v) S.UI.FontSize = v end)
        AddDropdown(cL, "Font Weight", {"Regular", "Medium", "Bold"}, S.UI.FontWeight, function(v) S.UI.FontWeight = v end)

        AddSection(ScrollFrame, "M. Configuration Manager")
        local cM = AddCard(ScrollFrame)
        AddButtonRow(cM, "Save Configuration", "Save", false, function()
            local serial = HttpService:JSONEncode({
                Aimbot = S.Aimbot, ESP = S.ESP, User = S.User, POV = S.POV, Nearest = S.Nearest
            })
            SavedConfigs[S.LastTab .. "_Custom"] = serial
            Notify("Config Manager", "Đã lưu cấu hình.", "success")
        end)
        AddButtonRow(cM, "Export Configuration", "Export", false, function()
            local serial = HttpService:JSONEncode({Aimbot = S.Aimbot, ESP = S.ESP, POV = S.POV, User = S.User})
            pcall(function() if setclipboard then setclipboard(serial) end end)
            Notify("Config Manager", "Đã xuất JSON vào clipboard.", "success")
        end)
        AddButtonRow(cM, "Import Configuration", "Import", false, function()
            Notify("Config Manager", "Sẵn sàng nhập cấu hình từ Clipboard/Preset.", "info")
        end)
        AddButtonRow(cM, "Reset Configuration", "Reset All", true, function()
            ShowConfirm("Reset Configuration", "Khôi phục toàn bộ cấu hình về mặc định?", function()
                local fresh = HttpService:JSONDecode(HttpService:JSONEncode(DefaultState))
                RestoreColorTables(DefaultState, fresh)
                for k, v in pairs(fresh) do
                    if k ~= "Accepted" and k ~= "Loaded" then S[k] = v end
                end
                RestoreGraphics()
                RenderTab("Settings")
                Notify("Config Manager", "Đã khôi phục toàn bộ cấu hình.", "warning")
            end)
        end)
        return
    end

    -- TAB 03: AIMBOT
    if tabName == "Aimbot" then
        AddSection(ScrollFrame, "A. Master Control")
        local c1 = AddCard(ScrollFrame)
        AddToggle(c1, "Turn On Aimbot (Master Switch)", S.Aimbot.Master, "Bật/tắt toàn bộ hệ thống Aimbot", function(v)
            S.Aimbot.Master = v
            Notify("Aimbot Master", v and "Đã bật Aimbot." or "Đã tắt Aimbot.", v and "success" or "warning")
        end)

        AddSection(ScrollFrame, "B & C. Aimbot Selection & Compatibility")
        local c2 = AddCard(ScrollFrame)
        AddDropdown(c2, "Aimbot Selection", {"Normal", "Nearest", "POV", "Low HP"}, S.Aimbot.Mode, function(v)
            S.Aimbot.Mode = v
            if v == "POV" then
                S.ESP.POV = true
                S.POV.AutoPOV = true
            else
                S.POV.AutoPOV = false
            end
        end)
        AddDropdown(c2, "Compatibility Profile", {"Without Shift Lock", "With Shift Lock"}, S.Aimbot.Profile, function(v)
            S.Aimbot.Profile = v
            if v == "Without Shift Lock" then
                S.ESP.POV = false
                S.POV.AutoPOV = false
            end
        end)

        AddSection(ScrollFrame, "D. Aimbot Rate")
        local c3 = AddCard(ScrollFrame)
        AddSlider(c3, "Aimbot Rate (%)", 0, 100, S.Aimbot.Rate, "Tốc độ phản hồi Aimbot", function(v) S.Aimbot.Rate = v end)

        AddSection(ScrollFrame, "E. Target Filters")
        local c4 = AddCard(ScrollFrame)
        AddToggle(c4, "Team Check", S.Aimbot.TeamCheck, "Không Aim đồng minh cùng Team", function(v) S.Aimbot.TeamCheck = v end)
        AddToggle(c4, "Wall Check", S.Aimbot.WallCheck, "Không Aim nếu mục tiêu bị tường che", function(v) S.Aimbot.WallCheck = v end)
        AddToggle(c4, "Friends Check", S.Aimbot.FriendsCheck, "Bỏ qua bạn bè trong danh sách", function(v) S.Aimbot.FriendsCheck = v end)
        AddToggle(c4, "Dead Check", S.Aimbot.DeadCheck, "Bỏ qua mục tiêu đã chết", function(v) S.Aimbot.DeadCheck = v end)

        AddSection(ScrollFrame, "F. Aimbot Type")
        local c5 = AddCard(ScrollFrame)
        AddDropdown(c5, "Target Part", {"Chest", "Neck", "Head"}, S.Aimbot.Part, function(v) S.Aimbot.Part = v end)

        AddSection(ScrollFrame, "G. Prediction")
        local c6 = AddCard(ScrollFrame)
        AddToggle(c6, "Target Direction Prediction", S.Aimbot.Prediction, "Dự đoán hướng di chuyển mục tiêu", function(v) S.Aimbot.Prediction = v end)

        AddSection(ScrollFrame, "H. Smoothness")
        local c7 = AddCard(ScrollFrame)
        AddSlider(c7, "Smoothness (%)", 0, 100, S.Aimbot.Smoothness, "Độ mượt camera", function(v) S.Aimbot.Smoothness = v end)

        AddSection(ScrollFrame, "I. Scope")
        local c8 = AddCard(ScrollFrame)
        AddSlider(c8, "Scope Range", 20, 500, S.Aimbot.Scope, "Phạm vi quét mục tiêu", function(v) S.Aimbot.Scope = v end)
        return
    end

    -- TAB 04: ESP
    if tabName == "ESP" then
        AddSection(ScrollFrame, "A. POV & Master ESP")
        local c1 = AddCard(ScrollFrame)
        AddToggle(c1, "ESP Enabled", S.ESP.Enabled, "Bật tổng hệ thống ESP", function(v) S.ESP.Enabled = v end)
        AddToggle(c1, "POV Toggle", S.ESP.POV, "Tự bật khi dùng profile POV", function(v)
            if S.Aimbot.Mode == "POV" then
                Notify("POV", "POV đang bị khóa bật bởi cấu hình Aimbot POV.", "warning")
                return
            end
            S.ESP.POV = v
        end)
        AddToggle(c1, "POV Visibility", S.POV.Visible, "Đồng bộ với Settings Tab", function(v) S.POV.Visible = v end)

        AddSection(ScrollFrame, "B. ESP Features")
        local c2 = AddCard(ScrollFrame)
        AddToggle(c2, "ESP Box", S.ESP.Box, "Khung hộp quanh nhân vật", function(v) S.ESP.Box = v end)
        AddToggle(c2, "ESP Line", S.ESP.Line, "Đường nối từ tâm màn hình", function(v) S.ESP.Line = v end)
        AddToggle(c2, "ESP Health", S.ESP.Health, "Thanh máu", function(v) S.ESP.Health = v end)
        AddToggle(c2, "ESP Name", S.ESP.Name, "Tên người chơi", function(v) S.ESP.Name = v end)
        AddToggle(c2, "ESP Skeleton", S.ESP.Skeleton, "Khung xương", function(v) S.ESP.Skeleton = v end)
        AddToggle(c2, "ESP Counter", S.ESP.Counter, "Bộ đếm HP", function(v) S.ESP.Counter = v end)
        AddToggle(c2, "ESP Alert", S.ESP.Alert, "Cảnh báo khi địch tới gần", function(v) S.ESP.Alert = v end)
        AddToggle(c2, "ESP Khung", S.ESP.Frame, "Khung viền mục tiêu", function(v) S.ESP.Frame = v end)
        AddToggle(c2, "ESP Team (Minecraft-style)", S.ESP.Team, "Hiển thị thông tin Team", function(v) S.ESP.Team = v end)
        AddToggle(c2, "ESP Distance", S.ESP.Distance, "Khoảng cách mét", function(v) S.ESP.Distance = v end)

        AddSection(ScrollFrame, "C. ESP Customization")
        local c3 = AddCard(ScrollFrame)
        AddSlider(c3, "ESP Transparency (%)", 0, 90, math.floor(S.ESP.Transparency * 100), "", function(v) S.ESP.Transparency = v / 100 end)
        AddSlider(c3, "Line Thickness", 1, 5, math.floor(S.ESP.Thickness), "", function(v) S.ESP.Thickness = v end)
        AddDropdown(c3, "Box Style", {"2D", "3D", "Corner"}, S.ESP.BoxStyle, function(v) S.ESP.BoxStyle = v end)
        AddSlider(c3, "Text Size", 9, 18, S.ESP.TextSize, "", function(v) S.ESP.TextSize = v end)
        return
    end

    -- TAB 05: USER
    if tabName == "User" then
        AddSection(ScrollFrame, "A. Movement Settings")
        local c1 = AddCard(ScrollFrame)
        AddSlider(c1, "Speed (16 - 250)", 16, 250, S.User.Speed, "Tốc độ chạy chuẩn Roblox", function(v) S.User.Speed = v end)
        AddSlider(c1, "High Jump (50 - 300)", 50, 300, S.User.Jump, "Lực nhảy", function(v) S.User.Jump = v end)
        AddToggle(c1, "Walking Through Walls", S.User.Noclip, "Đi xuyên vật thể (Noclip)", function(v) S.User.Noclip = v end)
        AddToggle(c1, "Walking on Water", S.User.WaterWalk, "Đi trên mặt nước", function(v) S.User.WaterWalk = v end)
        AddToggle(c1, "Fly", S.User.Fly, "Bật chế độ bay", function(v) S.User.Fly = v end)
        AddToggle(c1, "Infinite Jump [RISK]", S.User.InfJump, "Nhảy vô hạn — có thể vi phạm luật game", function(v)
            if v then
                ShowConfirm("Infinite Jump [RISK]", "Tính năng này có rủi ro bị hệ thống game phát hiện. Tiếp tục?", function()
                    S.User.InfJump = true
                    Notify("User [RISK]", "Đã bật Infinite Jump.", "warning")
                end)
            else
                S.User.InfJump = false
            end
        end)
        AddToggle(c1, "Super Speed [RISK]", S.User.SuperSpeed, "Tốc độ siêu cao — có rủi ro", function(v)
            if v then
                ShowConfirm("Super Speed [RISK]", "Tính năng này có rủi ro cao. Bạn có chắc muốn bật?", function()
                    S.User.SuperSpeed = true
                    Notify("User [RISK]", "Đã bật Super Speed.", "warning")
                end)
            else
                S.User.SuperSpeed = false
            end
        end)

        AddSection(ScrollFrame, "B. Fly Interface")
        local c2 = AddCard(ScrollFrame)
        AddDropdown(c2, "Fly Mode", {"Camera", "Directional"}, S.User.FlyMode, function(v) S.User.FlyMode = v end)
        AddSlider(c2, "Fly Speed (20 - 200)", 20, 200, S.User.FlySpeed, "Tốc độ bay", function(v) S.User.FlySpeed = v end)
        AddButtonRow(c2, "Reset Movement Defaults", "Reset", true, function()
            S.User.Speed, S.User.Jump, S.User.FlySpeed = 16, 50, 60
            RenderTab("User")
            Notify("User", "Đã đặt lại thông số di chuyển mặc định.", "warning")
        end)
        return
    end

    -- TAB 06: INFO
    if tabName == "Info" then
        AddSection(ScrollFrame, "Current Game")
        local c1 = AddCard(ScrollFrame)
        Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1,
            Text = "Game Name: " .. GetGameInfo(), TextColor3 = S.Colors.Text,
            Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 52
        }, c1)
        Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1,
            Text = "Game ID: " .. tostring(game.PlaceId), TextColor3 = S.Colors.TextSec,
            Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 52
        }, c1)

        AddSection(ScrollFrame, "Executor Information")
        local c2 = AddCard(ScrollFrame)
        Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1,
            Text = "Executor: " .. GetExecutorName(), TextColor3 = S.Colors.Text,
            Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 52
        }, c2)
        Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1,
            Text = "Compatibility: Verified Runtime", TextColor3 = BaseColors.Success,
            Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 52
        }, c2)

        AddSection(ScrollFrame, "Beus Hub Information")
        local c3 = AddCard(ScrollFrame)
        for _, line in ipairs({
            "Script Name: Beus Hub",
            "Version: v8.0.0 LUXURY",
            "Developer / Credits: Tuan36-67",
            "Current Build: " .. S.Info.Build,
            "Release: Premium Neumorphism Edition"
        }) do
            Create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1,
                Text = line, TextColor3 = S.Colors.TextSec,
                Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 52
            }, c3)
        end
    end
end

-- ============================================================
-- 9. BUILD MAIN WINDOW & TOP NAV
-- ============================================================
local function BuildMainUI()
    RootGui = Create("ScreenGui", {
        Name = "BeusHubRoot",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = false
    }, CoreGui)

    -- ESP Layer & Notification Layer
    ESPLayer = Create("ScreenGui", {Name = "BeusESPLayer", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, CoreGui)
    NotiLayer = Create("ScreenGui", {Name = "BeusNotiLayer", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, CoreGui)

    -- Floating toggle button (Hide/Show UI)
    local floatBtn = Create("TextButton", {
        Name = "FloatingToggle",
        Size = UDim2.new(0, 44, 0, 44),
        Position = UDim2.new(0, 16, 0.5, -22),
        BackgroundColor3 = S.Colors.Surface,
        Text = "✦",
        TextColor3 = S.Colors.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 18,
        AutoButtonColor = false,
        Visible = S.ShowFloatingBtn,
        ZIndex = 900
    }, RootGui)
    ApplyNeumorphic(floatBtn, 22, false)
    floatBtn.MouseButton1Click:Connect(function()
        SetUIVisible(not S.UIVisible)
    end)

    -- FPS indicator label
    FPSLabel = Create("TextLabel", {
        Size = UDim2.new(0, 90, 0, 22),
        Position = UDim2.new(1, -104, 0, 8),
        BackgroundColor3 = S.Colors.Surface,
        BackgroundTransparency = 0.2,
        Text = "FPS: 60",
        TextColor3 = S.Colors.Text,
        Font = Enum.Font.Code,
        TextSize = 11,
        Visible = S.Performance.ShowFPS,
        ZIndex = 900
    }, RootGui)
    Create("UICorner", {CornerRadius = UDim.new(0, 6)}, FPSLabel)

    -- Main Window (NO full-screen dark overlay)
    MainWindow = Create("Frame", {
        Name = "MainWindow",
        Size = UDim2.new(0, S.WindowSize.X, 0, S.WindowSize.Y),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = S.Colors.Window,
        BackgroundTransparency = S.Transparency,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 10
    }, RootGui)
    ApplyNeumorphic(MainWindow, 18, false)
    WindowScaleObj = Create("UIScale", {Scale = GetResponsiveScale()}, MainWindow)

    -- Header
    local header = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundTransparency = 1,
        ZIndex = 11
    }, MainWindow)

    local btnClose = Create("TextButton", {
        Size = UDim2.new(0, 11, 0, 11), Position = UDim2.new(0, 16, 0.5, -5),
        BackgroundColor3 = BaseColors.Danger, Text = "", AutoButtonColor = false, ZIndex = 12
    }, header)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, btnClose)

    local btnMin = Create("TextButton", {
        Size = UDim2.new(0, 11, 0, 11), Position = UDim2.new(0, 33, 0.5, -5),
        BackgroundColor3 = BaseColors.Warning, Text = "", AutoButtonColor = false, ZIndex = 12
    }, header)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, btnMin)

    Create("TextLabel", {
        Size = UDim2.new(0, 240, 1, 0), Position = UDim2.new(0, 56, 0, 0),
        BackgroundTransparency = 1, Text = "BEUS HUB  •  v8.0.0",
        TextColor3 = S.Colors.Text, Font = Enum.Font.GothamBold, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 12
    }, header)

    Create("TextLabel", {
        Size = UDim2.new(0, 120, 1, 0), Position = UDim2.new(1, -136, 0, 0),
        BackgroundTransparency = 1, Text = "● Ready",
        TextColor3 = BaseColors.Success, Font = Enum.Font.GothamMedium, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 12
    }, header)

    -- Top Navigation Bar (6 Tabs Horizontal)
    NavBar = Create("Frame", {
        Name = "TopNavBar",
        Size = UDim2.new(1, -32, 0, 42),
        Position = UDim2.new(0, 16, 0, 44),
        BackgroundColor3 = S.Colors.Surface,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        ZIndex = 11
    }, MainWindow)
    ApplyNeumorphic(NavBar, 12, true)

    NavIndicator = Create("Frame", {
        Name = "ActiveIndicator",
        Size = UDim2.new(0, 114, 1, -8),
        Position = UDim2.new(0, 4, 0, 4),
        BackgroundColor3 = S.Colors.Deep,
        BorderSizePixel = 0,
        ZIndex = 12
    }, NavBar)
    ApplyNeumorphic(NavIndicator, 9, true)

    local tabList = {
        {Name = "Status", Icon = "●"},
        {Name = "Settings", Icon = "⚙"},
        {Name = "Aimbot", Icon = "◎"},
        {Name = "ESP", Icon = "◉"},
        {Name = "User", Icon = "◆"},
        {Name = "Info", Icon = "ℹ"}
    }

    for i, tab in ipairs(tabList) do
        local btn = Create("TextButton", {
            Name = tab.Name .. "Tab",
            Size = UDim2.new(0.1666, 0, 1, 0),
            Position = UDim2.new((i - 1) / 6, 0, 0, 0),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 13
        }, NavBar)
        Create("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = tab.Icon .. "  " .. tab.Name,
            TextColor3 = S.Colors.TextSec,
            Font = Enum.Font.GothamMedium,
            TextSize = 12,
            ZIndex = 14
        }, btn)
        NavButtons[tab.Name] = btn
        btn.MouseButton1Click:Connect(function()
            SelectTab(tab.Name, true)
        end)
    end

    -- Scrolling content area under nav
    ScrollFrame = Create("ScrollingFrame", {
        Name = "ContentScroll",
        Size = UDim2.new(1, -32, 1, -98),
        Position = UDim2.new(0, 16, 0, 92),
        BackgroundTransparency = 1,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = S.Colors.TextMuted,
        ZIndex = 20
    }, MainWindow)

    Create("UIPadding", {
        PaddingTop = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 16),
        PaddingLeft = UDim.new(0, 4),
        PaddingRight = UDim.new(0, 6)
    }, ScrollFrame)

    Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8),
        HorizontalAlignment = Enum.HorizontalAlignment.Center
    }, ScrollFrame)

    -- Window Dragging
    local dragging, dragStart, startPos
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainWindow.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            MainWindow.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    btnClose.MouseButton1Click:Connect(function() SetUIVisible(false) end)
    btnMin.MouseButton1Click:Connect(function() SetUIVisible(false) end)

    Camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        if WindowScaleObj then WindowScaleObj.Scale = GetResponsiveScale() end
    end)

    -- Chọn tab mặc định hoặc tab ghi nhớ
    local startTab = S.RememberTab and S.LastTab or "Status"
    SelectTab(startTab, false)
    Notify("Beus Hub", "Luxury Neumorphism UI v8.0.0 đã sẵn sàng.", "success")
end

-- ============================================================
-- 10. BOOTSTRAP
-- ============================================================
ShowLoading(function()
    ShowTerms(function()
        BuildMainUI()
        S.Loaded = true
        UpdateAntiAFK()

        RunService:BindToRenderStep("BeusAimbotRender", Enum.RenderPriority.Camera.Value + 1, AimStep)

        UserInputService.InputBegan:Connect(function(input, processed)
            if processed then return end
            if input.KeyCode == Enum.KeyCode.RightShift then
                SetUIVisible(not S.UIVisible)
            end
        end)
    end)
end)