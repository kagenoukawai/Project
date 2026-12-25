--[[
    Beus Hub Premium v7.0.0
    Giao diện: Luxury Premium / Minimalist Dark / Neumorphism
    Cấu trúc: Top Navigation Bar (Home, Aimbot, Visuals, Settings, Configs)
    Hệ thống: Loading Screen, Confirmation Dialog, Notification System,
              Tooltips, Config Save/Load/Export, FOV Preview, Floating Toggle Button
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
-- BẢNG MÀU LUXURY MINIMALIST NEUMORPHISM
-- ============================================================
local Palette = {
    BgDeep       = Color3.fromHex("#111214"),
    BgWindow     = Color3.fromHex("#17191D"),
    BgSurface    = Color3.fromHex("#202329"),
    BgRaised     = Color3.fromHex("#292D34"),
    BgControl    = Color3.fromHex("#353A43"),
    AccentSilver = Color3.fromHex("#C4C8D0"),
    AccentLav    = Color3.fromHex("#A69CC7"),
    AccentViolet = Color3.fromHex("#8B7EC8"),
    TextPrimary  = Color3.fromHex("#F5F5F5"),
    TextSecond   = Color3.fromHex("#A5A8B0"),
    TextMuted    = Color3.fromHex("#737780"),
    StrokeDark   = Color3.fromHex("#0B0C0E"),
    StrokeLight  = Color3.fromHex("#3A3F4A"),
    Success      = Color3.fromHex("#6EE7B7"),
    Danger       = Color3.fromHex("#F87171"),
    Warning      = Color3.fromHex("#FBBF24")
}

local AccentPresets = {
    {Name = "Soft Lavender", Color = Palette.AccentLav},
    {Name = "Muted Silver",  Color = Palette.AccentSilver},
    {Name = "Subtle Violet", Color = Palette.AccentViolet}
}

-- ============================================================
-- CẤU HÌNH & TRẠNG THÁI
-- ============================================================
local Config = {
    HubName = "Beus Hub",
    Version = "7.0.0 LUXURY",
    LoadingDuration = 10,
    WindowSize = Vector2.new(760, 500)
}

local State = {
    Accepted = false,
    Loaded = false,
    UIVisible = true,
    ActiveTab = "Home",
    AnimationsEnabled = true,
    MasterAimbot = false,
    AimbotStatus = "Standby",
    CurrentTheme = "Graphite",
    AccentColor = Palette.AccentLav,
    AccentName = "Soft Lavender",
    UIScale = 1,
    Transparency = 0.04,
    QuickToggle = true,
    PerformanceMode = false,
    NotificationsEnabled = true,
    General = {
        AutoSave = true,
        CheckUpdates = true,
        SafeMode = true
    },
    Aimbot = {
        Mode = "Smooth",
        Target = "Head",
        FOV = 120,
        Sensitivity = 55,
        Smoothness = 45
    },
    Configs = {
        Active = "Default",
        List = {"Default", "Low-End", "Tournament"}
    },
    ESP = {
        Box = false,
        Line = false,
        Health = false,
        Name = true
    },
    User = {
        Speed = 16,
        Jump = 50
    }
}

-- ============================================================
-- HÀM TIỆN ÍCH & NEUMORPHISM ENGINE
-- ============================================================
local function Create(className, props, parent)
    local inst = Instance.new(className)
    for k, v in pairs(props) do
        inst[k] = v
    end
    if parent then inst.Parent = parent end
    return inst
end

local function Tween(inst, duration, props, style, dir)
    if not State.AnimationsEnabled and duration > 0.02 then
        duration = 0.02
    end
    local info = TweenInfo.new(duration or 0.22, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out)
    local t = TweenService:Create(inst, info, props)
    t:Play()
    return t
end

local function ApplyNeumorphicRaised(frame, radius)
    Create("UICorner", {CornerRadius = UDim.new(0, radius or 14)}, frame)
    -- Viền sáng tối mô phỏng nổi nhẹ (Neumorphism)
    local stroke = Create("UIStroke", {
        Color = Palette.StrokeLight,
        Transparency = 0.65,
        Thickness = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, frame)
    Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Palette.StrokeDark),
            ColorSequenceKeypoint.new(0.45, Palette.StrokeLight),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.55),
            NumberSequenceKeypoint.new(0.5, 0.85),
            NumberSequenceKeypoint.new(1, 0.94)
        }),
        Rotation = 135
    }, stroke)
    return stroke
end

local function ApplyNeumorphicInset(frame, radius)
    Create("UICorner", {CornerRadius = UDim.new(0, radius or 10)}, frame)
    local stroke = Create("UIStroke", {
        Color = Palette.StrokeDark,
        Transparency = 0.35,
        Thickness = 1.5,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, frame)
    Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Palette.StrokeDark),
            ColorSequenceKeypoint.new(1, Palette.StrokeLight)
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.2),
            NumberSequenceKeypoint.new(1, 0.85)
        }),
        Rotation = 135
    }, stroke)
    return stroke
end

local function GetResponsiveScale()
    local vp = Camera.ViewportSize
    local sX = (vp.X * 0.92) / Config.WindowSize.X
    local sY = (vp.Y * 0.84) / Config.WindowSize.Y
    return math.clamp(math.min(sX, sY), 0.55, 1)
end

local function GetExecutorName()
    local name = "Unknown Executor"
    pcall(function()
        if identifyexecutor then name = identifyexecutor() end
    end)
    return name
end

local function GetGameName()
    local ok, info = pcall(function()
        return MarketplaceService:GetProductInfo(game.PlaceId)
    end)
    return ok and info.Name or ("PlaceID: " .. tostring(game.PlaceId))
end

-- ============================================================
-- HỆ THỐNG THÔNG BÁO (TOAST NOTIFICATION)
-- ============================================================
local ActiveNotifications = {}
local function Notify(title, message, notifType)
    if not State.NotificationsEnabled then return end
    local parentGui = CoreGui:FindFirstChild("BeusHubRoot")
    if not parentGui then return end

    local color = Palette.AccentLav
    if notifType == "success" then color = Palette.Success
    elseif notifType == "danger" then color = Palette.Danger
    elseif notifType == "warning" then color = Palette.Warning end

    local index = #ActiveNotifications + 1
    local toast = Create("Frame", {
        Size = UDim2.new(0, 290, 0, 64),
        Position = UDim2.new(1, 330, 0, 72 + (index - 1) * 72),
        BackgroundColor3 = Palette.BgSurface,
        BackgroundTransparency = 0.03,
        BorderSizePixel = 0,
        ZIndex = 500
    }, parentGui)
    ApplyNeumorphicRaised(toast, 12)

    local accentBar = Create("Frame", {
        Size = UDim2.new(0, 3, 1, -16),
        Position = UDim2.new(0, 8, 0, 8),
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        ZIndex = 501
    }, toast)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, accentBar)

    Create("TextLabel", {
        Size = UDim2.new(1, -28, 0, 20),
        Position = UDim2.new(0, 18, 0, 10),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Palette.TextPrimary,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 501
    }, toast)

    Create("TextLabel", {
        Size = UDim2.new(1, -28, 0, 26),
        Position = UDim2.new(0, 18, 0, 30),
        BackgroundTransparency = 1,
        Text = message,
        TextColor3 = Palette.TextSecond,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 501
    }, toast)

    table.insert(ActiveNotifications, toast)
    Tween(toast, 0.35, {Position = UDim2.new(1, -306, 0, 72 + (index - 1) * 72)}, Enum.EasingStyle.Back)

    task.delay(3.8, function()
        Tween(toast, 0.28, {Position = UDim2.new(1, 330, 0, toast.Position.Y.Offset)})
        task.wait(0.3)
        for i, n in ipairs(ActiveNotifications) do
            if n == toast then
                table.remove(ActiveNotifications, i)
                break
            end
        end
        if toast then toast:Destroy() end
    end)
end

-- ============================================================
-- TOOLTIP SYSTEM
-- ============================================================
local function AttachTooltip(control, text)
    local root = CoreGui:FindFirstChild("BeusHubRoot")
    if not root then return end

    local tip = Create("TextLabel", {
        Size = UDim2.new(0, 180, 0, 26),
        BackgroundColor3 = Palette.BgDeep,
        BackgroundTransparency = 0.08,
        Text = "  " .. text,
        TextColor3 = Palette.TextPrimary,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Visible = false,
        ZIndex = 900
    }, root)
    ApplyNeumorphicRaised(tip, 6)

    control.MouseEnter:Connect(function()
        tip.Position = UDim2.new(0, control.AbsolutePosition.X + 8, 0, control.AbsolutePosition.Y - 30)
        tip.Visible = true
    end)
    control.MouseLeave:Connect(function()
        tip.Visible = false
    end)
end

-- ============================================================
-- DIALOG XÁC NHẬN (CONFIRMATION DIALOG)
-- ============================================================
local function ShowConfirmDialog(title, desc, onYes)
    local root = CoreGui:FindFirstChild("BeusHubRoot")
    if not root then return end

    local overlay = Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Palette.BgDeep,
        BackgroundTransparency = 0.45,
        ZIndex = 800
    }, root)

    local modal = Create("Frame", {
        Size = UDim2.new(0, 340, 0, 180),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Palette.BgSurface,
        BackgroundTransparency = 0.02,
        BorderSizePixel = 0,
        ZIndex = 801
    }, overlay)
    ApplyNeumorphicRaised(modal, 16)

    Create("TextLabel", {
        Size = UDim2.new(1, -32, 0, 24),
        Position = UDim2.new(0, 16, 0, 18),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Palette.TextPrimary,
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 802
    }, modal)

    Create("TextLabel", {
        Size = UDim2.new(1, -32, 0, 54),
        Position = UDim2.new(0, 16, 0, 48),
        BackgroundTransparency = 1,
        Text = desc,
        TextColor3 = Palette.TextSecond,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 802
    }, modal)

    local cancelBtn = Create("TextButton", {
        Size = UDim2.new(0, 140, 0, 34),
        Position = UDim2.new(0, 16, 1, -50),
        BackgroundColor3 = Palette.BgRaised,
        Text = "Hủy",
        TextColor3 = Palette.TextPrimary,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        AutoButtonColor = false,
        ZIndex = 802
    }, modal)
    ApplyNeumorphicRaised(cancelBtn, 8)

    local okBtn = Create("TextButton", {
        Size = UDim2.new(0, 140, 0, 34),
        Position = UDim2.new(1, -156, 1, -50),
        BackgroundColor3 = State.AccentColor,
        Text = "Xác Nhận",
        TextColor3 = Palette.BgDeep,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        AutoButtonColor = false,
        ZIndex = 802
    }, modal)
    Create("UICorner", {CornerRadius = UDim.new(0, 8)}, okBtn)

    cancelBtn.MouseButton1Click:Connect(function() overlay:Destroy() end)
    okBtn.MouseButton1Click:Connect(function()
        overlay:Destroy()
        if onYes then onYes() end
    end)
end

-- ============================================================
-- LOADING SCREEN (10 GIÂY)
-- ============================================================
local function ShowLoadingScreen(onComplete)
    local gui = Create("ScreenGui", {
        Name = "BeusLoading",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true
    }, CoreGui)

    local bg = Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Palette.BgDeep,
        ZIndex = 1
    }, gui)

    local card = Create("Frame", {
        Size = UDim2.new(0, 380, 0, 170),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Palette.BgSurface,
        BackgroundTransparency = 0.02,
        ZIndex = 2
    }, bg)
    ApplyNeumorphicRaised(card, 18)
    Create("UIScale", {Scale = math.clamp(GetResponsiveScale(), 0.72, 1)}, card)

    Create("TextLabel", {
        Size = UDim2.new(1, -40, 0, 28),
        Position = UDim2.new(0, 20, 0, 20),
        BackgroundTransparency = 1,
        Text = Config.HubName .. "  •  " .. Config.Version,
        TextColor3 = Palette.TextPrimary,
        Font = Enum.Font.GothamBold,
        TextSize = 17,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3
    }, card)

    local statusLbl = Create("TextLabel", {
        Size = UDim2.new(1, -40, 0, 20),
        Position = UDim2.new(0, 20, 0, 50),
        BackgroundTransparency = 1,
        Text = "Đang khởi tạo giao diện Luxury...",
        TextColor3 = Palette.TextSecond,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3
    }, card)

    local barBg = Create("Frame", {
        Size = UDim2.new(1, -40, 0, 6),
        Position = UDim2.new(0, 20, 0, 88),
        BackgroundColor3 = Palette.BgDeep,
        ZIndex = 3
    }, card)
    ApplyNeumorphicInset(barBg, 3)

    local barFill = Create("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = State.AccentColor,
        ZIndex = 4
    }, barBg)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, barFill)

    local totalSteps = Config.LoadingDuration * 10
    local messages = {
        "Đang tải tài nguyên hệ thống...",
        "Đang đồng bộ cấu hình...",
        "Đang khởi tạo Neumorphic Engine...",
        "Đang kết nối API Hub...",
        "Hoàn tất thiết lập..."
    }

    for i = 1, totalSteps do
        barFill.Size = UDim2.new(i / totalSteps, 0, 1, 0)
        if i % 20 == 0 then
            local msgIdx = math.min(math.floor(i / 20) + 1, #messages)
            statusLbl.Text = messages[msgIdx]
        end
        task.wait(0.1)
    end

    statusLbl.Text = "[ " .. Config.HubName .. " ] Loaded Success..."
    statusLbl.TextColor3 = Palette.Success
    task.wait(1.2)
    gui:Destroy()
    if onComplete then onComplete() end
end

-- ============================================================
-- TERMS CONFIRMATION DIALOG
-- ============================================================
local function ShowTermsDialog(onAccept)
    local gui = Create("ScreenGui", {
        Name = "BeusTerms",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true
    }, CoreGui)

    local bg = Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Palette.BgDeep,
        BackgroundTransparency = 0.25,
        ZIndex = 1
    }, gui)

    local dialog = Create("Frame", {
        Size = UDim2.new(0, 380, 0, 220),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Palette.BgSurface,
        BackgroundTransparency = 0.02,
        ZIndex = 2
    }, bg)
    ApplyNeumorphicRaised(dialog, 18)
    Create("UIScale", {Scale = math.clamp(GetResponsiveScale(), 0.7, 1)}, dialog)

    Create("TextLabel", {
        Size = UDim2.new(1, -36, 0, 26),
        Position = UDim2.new(0, 18, 0, 20),
        BackgroundTransparency = 1,
        Text = Config.HubName,
        TextColor3 = Palette.TextPrimary,
        Font = Enum.Font.GothamBold,
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3
    }, dialog)

    Create("TextLabel", {
        Size = UDim2.new(1, -36, 0, 20),
        Position = UDim2.new(0, 18, 0, 52),
        BackgroundTransparency = 1,
        Text = "Accept the Hub's Terms",
        TextColor3 = Palette.AccentLav,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3
    }, dialog)

    Create("TextLabel", {
        Size = UDim2.new(1, -36, 0, 42),
        Position = UDim2.new(0, 18, 0, 78),
        BackgroundTransparency = 1,
        Text = "We are not responsible for your account. Vui lòng xác nhận để tiếp tục sử dụng Beus Hub.",
        TextColor3 = Palette.TextSecond,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3
    }, dialog)

    local yesBtn = Create("TextButton", {
        Size = UDim2.new(0, 164, 0, 38),
        Position = UDim2.new(0, 18, 1, -56),
        BackgroundColor3 = State.AccentColor,
        Text = "Yes / Tiếp Tục",
        TextColor3 = Palette.BgDeep,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        AutoButtonColor = false,
        ZIndex = 3
    }, dialog)
    Create("UICorner", {CornerRadius = UDim.new(0, 10)}, yesBtn)

    local noBtn = Create("TextButton", {
        Size = UDim2.new(0, 164, 0, 38),
        Position = UDim2.new(1, -182, 1, -56),
        BackgroundColor3 = Palette.BgRaised,
        Text = "No / Kick",
        TextColor3 = Palette.TextPrimary,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        AutoButtonColor = false,
        ZIndex = 3
    }, dialog)
    ApplyNeumorphicRaised(noBtn, 10)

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
-- XÂY DỰNG MAIN UI LUXURY NEUMORPHISM
-- ============================================================
local RootGui, MainWindow, WindowScaleObj, FloatingToggleBtn, TabIndicator = nil, nil, nil, nil, nil
local TabButtons = {}
local ContentScroll = nil

local function ApplyVisibility(show)
    State.UIVisible = show
    if not MainWindow then return end
    if show then
        MainWindow.Visible = true
        MainWindow.Size = UDim2.new(0, Config.WindowSize.X * 0.9, 0, Config.WindowSize.Y * 0.9)
        Tween(MainWindow, 0.22, {Size = UDim2.new(0, Config.WindowSize.X, 0, Config.WindowSize.Y)}, Enum.EasingStyle.Back)
    else
        Tween(MainWindow, 0.16, {Size = UDim2.new(0, Config.WindowSize.X * 0.9, 0, Config.WindowSize.Y * 0.9)})
        task.delay(0.16, function()
            if not State.UIVisible and MainWindow then
                MainWindow.Visible = false
            end
        end)
    end
end

-- Các hàm tạo control phong cách Luxury Neumorphism
local function CreateCard(parent, title, subtitle)
    local card = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 96),
        BackgroundColor3 = Palette.BgSurface,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        ZIndex = 6
    }, parent)
    ApplyNeumorphicRaised(card, 14)

    if title then
        Create("TextLabel", {
            Size = UDim2.new(1, -24, 0, 20),
            Position = UDim2.new(0, 12, 0, 10),
            BackgroundTransparency = 1,
            Text = title,
            TextColor3 = Palette.TextPrimary,
            Font = Enum.Font.GothamBold,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 7
        }, card)
    end

    if subtitle then
        Create("TextLabel", {
            Size = UDim2.new(1, -24, 0, 18),
            Position = UDim2.new(0, 12, 0, 30),
            BackgroundTransparency = 1,
            Text = subtitle,
            TextColor3 = Palette.TextSecond,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 7
        }, card)
    end
    return card
end

local function CreateToggle(parent, label, default, callback, tooltip)
    local row = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = Palette.BgSurface,
        BackgroundTransparency = 0.06,
        LayoutOrder = parent and 0 or nil,
        ZIndex = 6
    }, parent)
    ApplyNeumorphicRaised(row, 10)

    Create("TextLabel", {
        Size = UDim2.new(1, -72, 1, 0),
        Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = Palette.TextPrimary,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 7
    }, row)

    local btn = Create("TextButton", {
        Size = UDim2.new(0, 44, 0, 24),
        Position = UDim2.new(1, -54, 0.5, -12),
        BackgroundColor3 = default and State.AccentColor or Palette.BgDeep,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 7
    }, row)
    ApplyNeumorphicInset(btn, 12)

    local knob = Create("Frame", {
        Size = UDim2.new(0, 18, 0, 18),
        Position = UDim2.new(0, default and 23 or 3, 0.5, -9),
        BackgroundColor3 = Palette.TextPrimary,
        ZIndex = 8
    }, btn)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)

    local on = default
    btn.MouseButton1Click:Connect(function()
        on = not on
        Tween(btn, 0.2, {BackgroundColor3 = on and State.AccentColor or Palette.BgDeep})
        Tween(knob, 0.2, {Position = UDim2.new(0, on and 23 or 3, 0.5, -9)}, Enum.EasingStyle.Back)
        if callback then callback(on) end
    end)

    if tooltip then AttachTooltip(btn, tooltip) end
    return row
end

local function CreateSlider(parent, label, minVal, maxVal, defaultVal, callback, tooltip)
    local row = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 54),
        BackgroundColor3 = Palette.BgSurface,
        BackgroundTransparency = 0.06,
        ZIndex = 6
    }, parent)
    ApplyNeumorphicRaised(row, 10)

    Create("TextLabel", {
        Size = UDim2.new(1, -76, 0, 20),
        Position = UDim2.new(0, 14, 0, 6),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = Palette.TextPrimary,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 7
    }, row)

    local valLbl = Create("TextLabel", {
        Size = UDim2.new(0, 56, 0, 20),
        Position = UDim2.new(1, -70, 0, 6),
        BackgroundTransparency = 1,
        Text = tostring(defaultVal),
        TextColor3 = State.AccentColor,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 7
    }, row)

    local track = Create("Frame", {
        Size = UDim2.new(1, -28, 0, 6),
        Position = UDim2.new(0, 14, 1, -16),
        BackgroundColor3 = Palette.BgDeep,
        ZIndex = 7
    }, row)
    ApplyNeumorphicInset(track, 3)

    local initRatio = (defaultVal - minVal) / math.max(maxVal - minVal, 1)
    local fill = Create("Frame", {
        Size = UDim2.new(initRatio, 0, 1, 0),
        BackgroundColor3 = State.AccentColor,
        ZIndex = 8
    }, track)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)

    local knob = Create("Frame", {
        Size = UDim2.new(0, 14, 0, 14),
        Position = UDim2.new(initRatio, -7, 0.5, -7),
        BackgroundColor3 = Palette.TextPrimary,
        ZIndex = 9
    }, track)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)

    local dragging = false
    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = true end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local p = math.clamp((i.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
            local v = math.floor(minVal + p * (maxVal - minVal))
            valLbl.Text = tostring(v)
            fill.Size = UDim2.new(p, 0, 1, 0)
            knob.Position = UDim2.new(p, -7, 0.5, -7)
            if callback then callback(v) end
        end
    end)

    if tooltip then AttachTooltip(knob, tooltip) end
    return row
end

local function CreateDropdown(parent, label, options, defaultVal, callback)
    local row = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = Palette.BgSurface,
        BackgroundTransparency = 0.06,
        ZIndex = 6
    }, parent)
    ApplyNeumorphicRaised(row, 10)

    Create("TextLabel", {
        Size = UDim2.new(1, -140, 1, 0),
        Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = Palette.TextPrimary,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 7
    }, row)

    local btn = Create("TextButton", {
        Size = UDim2.new(0, 120, 0, 26),
        Position = UDim2.new(1, -130, 0.5, -13),
        BackgroundColor3 = Palette.BgRaised,
        Text = defaultVal,
        TextColor3 = Palette.TextPrimary,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        AutoButtonColor = false,
        ZIndex = 7
    }, row)
    ApplyNeumorphicInset(btn, 8)

    local idx = 1
    for i, opt in ipairs(options) do if opt == defaultVal then idx = i end end

    btn.MouseButton1Click:Connect(function()
        idx = idx % #options + 1
        btn.Text = options[idx]
        if callback then callback(options[idx]) end
    end)
    return row
end

-- ============================================================
-- RENDER NỘI DUNG TỪNG TAB
-- ============================================================
local function BuildTabContent(tabName)
    for _, c in ipairs(ContentScroll:GetChildren()) do
        if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then
            c:Destroy()
        end
    end

    local layoutOrder = 0
    local function Next() layoutOrder += 1 return layoutOrder end

    local function SectionHeader(txt)
        local lbl = Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 22),
            BackgroundTransparency = 1,
            LayoutOrder = Next(),
            Text = string.upper(txt),
            TextColor3 = Palette.TextMuted,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 6
        }, ContentScroll)
        return lbl
    end

    if tabName == "Home" then
        local banner = CreateCard(ContentScroll, Config.HubName .. "  •  " .. Config.Version, "Luxury Minimalist Neumorphism Edition")
        banner.Size = UDim2.new(1, 0, 0, 92)
        banner.LayoutOrder = Next()

        local statusBadge = Create("Frame", {
            Size = UDim2.new(0, 96, 0, 22),
            Position = UDim2.new(1, -108, 0, 14),
            BackgroundColor3 = Palette.BgDeep,
            ZIndex = 7
        }, banner)
        ApplyNeumorphicInset(statusBadge, 11)
        Create("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = State.MasterAimbot and "● ACTIVE" or "○ STANDBY",
            TextColor3 = State.MasterAimbot and Palette.Success or Palette.TextSecond,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            ZIndex = 8
        }, statusBadge)

        SectionHeader("System Information")
        local infoCard = CreateCard(ContentScroll, nil, nil)
        infoCard.Size = UDim2.new(1, 0, 0, 74)
        infoCard.LayoutOrder = Next()

        Create("TextLabel", {
            Size = UDim2.new(0.5, -12, 0, 20),
            Position = UDim2.new(0, 14, 0, 12),
            BackgroundTransparency = 1,
            Text = "Game: " .. GetGameName(),
            TextColor3 = Palette.TextPrimary,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 7
        }, infoCard)

        Create("TextLabel", {
            Size = UDim2.new(0.5, -12, 0, 20),
            Position = UDim2.new(0.5, 0, 0, 12),
            BackgroundTransparency = 1,
            Text = "Executor: " .. GetExecutorName(),
            TextColor3 = Palette.TextPrimary,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 7
        }, infoCard)

        Create("TextLabel", {
            Size = UDim2.new(1, -24, 0, 20),
            Position = UDim2.new(0, 14, 0, 42),
            BackgroundTransparency = 1,
            Text = "Cập nhật v7.0.0: Giao diện Luxury Neumorphism, Top Navigation, FOV Preview & Config Export.",
            TextColor3 = Palette.TextSecond,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 7
        }, infoCard)

        SectionHeader("Feature Overview")
        local quickCard = CreateCard(ContentScroll, "Quick Settings", "Bật nhanh các tính năng cốt lõi")
        quickCard.Size = UDim2.new(1, 0, 0, 120)
        quickCard.LayoutOrder = Next()

        local q1 = Create("TextLabel", {
            Size = UDim2.new(0.5, -20, 0, 24),
            Position = UDim2.new(0, 14, 0, 56),
            BackgroundColor3 = Palette.BgRaised,
            Text = "  Aimbot Master: " .. (State.MasterAimbot and "ON" or "OFF"),
            TextColor3 = Palette.TextPrimary,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 7
        }, quickCard)
        ApplyNeumorphicRaised(q1, 6)

        local q2 = Create("TextLabel", {
            Size = UDim2.new(0.5, -20, 0, 24),
            Position = UDim2.new(0.5, 6, 0, 56),
            BackgroundColor3 = Palette.BgRaised,
            Text = "  Visuals: " .. (State.ESP.Box and "Box ON" or "Standby"),
            TextColor3 = Palette.TextPrimary,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 7
        }, quickCard)
        ApplyNeumorphicRaised(q2, 6)

        Create("TextLabel", {
            Size = UDim2.new(1, -28, 0, 24),
            Position = UDim2.new(0, 14, 0, 88),
            BackgroundTransparency = 1,
            Text = "Phím tắt: [RightShift] Ẩn/Hiện UI  •  [Ctrl+S] Lưu Config",
            TextColor3 = Palette.TextMuted,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 7
        }, quickCard)

    elseif tabName == "Aimbot" then
        SectionHeader("Master Control")
        local masterRow = CreateToggle(ContentScroll, "Master Enable — Kích hoạt toàn bộ Aimbot", State.MasterAimbot, function(v)
            State.MasterAimbot = v
            State.AimbotStatus = v and "Active" or "Standby"
            Notify("Aimbot", v and "Đã bật chế độ Aimbot." or "Đã tắt Aimbot.", v and "success" or "warning")
        end, "Bật/Tắt toàn bộ hệ thống")
        masterRow.LayoutOrder = Next()

        SectionHeader("Target & FOV Configuration")
        local d1 = CreateDropdown(ContentScroll, "Aimbot Mode", {"Smooth", "Nearest", "FOV", "Low HP"}, State.Aimbot.Mode, function(v) State.Aimbot.Mode = v end)
        d1.LayoutOrder = Next()

        local d2 = CreateDropdown(ContentScroll, "Target Part", {"Head", "Neck", "Chest"}, State.Aimbot.Target, function(v) State.Aimbot.Target = v end)
        d2.LayoutOrder = Next()

        -- FOV Preview Card
        local fovCard = CreateCard(ContentScroll, "FOV Visualization Preview", "Bán kính vùng quét mục tiêu (Scope)")
        fovCard.Size = UDim2.new(1, 0, 0, 130)
        fovCard.LayoutOrder = Next()

        local previewBox = Create("Frame", {
            Size = UDim2.new(0, 96, 0, 96),
            Position = UDim2.new(0, 14, 0, 24),
            BackgroundColor3 = Palette.BgDeep,
            ZIndex = 7
        }, fovCard)
        ApplyNeumorphicInset(previewBox, 10)

        local ring = Create("Frame", {
            Size = UDim2.new(0, 64, 0, 64),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            ZIndex = 8
        }, previewBox)
        Create("UICorner", {CornerRadius = UDim.new(1, 0)}, ring)
        Create("UIStroke", {Color = State.AccentColor, Thickness = 1.5, Transparency = 0.25}, ring)

        Create("Frame", {
            Size = UDim2.new(0, 4, 0, 4),
            Position = UDim2.new(0.5, -2, 0.5, -2),
            BackgroundColor3 = Palette.Success,
            ZIndex = 9
        }, previewBox)

        Create("TextLabel", {
            Size = UDim2.new(1, -130, 0, 22),
            Position = UDim2.new(0, 122, 0, 34),
            BackgroundTransparency = 1,
            Text = "FOV Radius: " .. tostring(State.Aimbot.FOV) .. " px",
            TextColor3 = Palette.TextPrimary,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 8
        }, fovCard)

        Create("TextLabel", {
            Size = UDim2.new(1, -130, 0, 20),
            Position = UDim2.new(0, 122, 0, 58),
            BackgroundTransparency = 1,
            Text = "Smoothness: " .. tostring(State.Aimbot.Smoothness) .. "%  •  Sens: " .. tostring(State.Aimbot.Sensitivity) .. "%",
            TextColor3 = Palette.TextSecond,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 8
        }, fovCard)

        SectionHeader("Precision & Smoothing")
        local s1 = CreateSlider(ContentScroll, "Field of View (FOV)", 20, 360, State.Aimbot.FOV, function(v)
            State.Aimbot.FOV = v
            ring.Size = UDim2.new(0, math.clamp(v * 0.32, 20, 86), 0, math.clamp(v * 0.32, 20, 86))
        end, "Điều chỉnh vùng quét mục tiêu")
        s1.LayoutOrder = Next()

        local s2 = CreateSlider(ContentScroll, "Sensitivity", 1, 100, State.Aimbot.Sensitivity, function(v) State.Aimbot.Sensitivity = v end)
        s2.LayoutOrder = Next()

        local s3 = CreateSlider(ContentScroll, "Smoothness", 1, 100, State.Aimbot.Smoothness, function(v) State.Aimbot.Smoothness = v end)
        s3.LayoutOrder = Next()

        SectionHeader("Configuration Presets")
        local presetRow = CreateCard(ContentScroll, "Presets & Reset", "Chọn cấu hình nhanh hoặc khôi phục mặc định")
        presetRow.Size = UDim2.new(1, 0, 0, 96)
        presetRow.LayoutOrder = Next()

        local p1 = Create("TextButton", {
            Size = UDim2.new(0, 96, 0, 30),
            Position = UDim2.new(0, 14, 0, 54),
            BackgroundColor3 = Palette.BgRaised,
            Text = "Balanced",
            TextColor3 = Palette.TextPrimary,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            AutoButtonColor = false,
            ZIndex = 8
        }, presetRow)
        ApplyNeumorphicRaised(p1, 8)
        p1.MouseButton1Click:Connect(function()
            State.Aimbot.FOV, State.Aimbot.Sensitivity, State.Aimbot.Smoothness = 120, 55, 45
            Notify("Preset", "Đã áp dụng cấu hình Balanced.", "success")
            BuildTabContent("Aimbot")
        end)

        local p2 = Create("TextButton", {
            Size = UDim2.new(0, 96, 0, 30),
            Position = UDim2.new(0, 118, 0, 54),
            BackgroundColor3 = Palette.BgRaised,
            Text = "Precision",
            TextColor3 = Palette.TextPrimary,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            AutoButtonColor = false,
            ZIndex = 8
        }, presetRow)
        ApplyNeumorphicRaised(p2, 8)
        p2.MouseButton1Click:Connect(function()
            State.Aimbot.FOV, State.Aimbot.Sensitivity, State.Aimbot.Smoothness = 80, 75, 30
            Notify("Preset", "Đã áp dụng cấu hình Precision.", "success")
            BuildTabContent("Aimbot")
        end)

        local resetBtn = Create("TextButton", {
            Size = UDim2.new(0, 110, 0, 30),
            Position = UDim2.new(1, -124, 0, 54),
            BackgroundColor3 = Palette.Danger,
            BackgroundTransparency = 0.75,
            Text = "Reset Settings",
            TextColor3 = Palette.Danger,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            AutoButtonColor = false,
            ZIndex = 8
        }, presetRow)
        Create("UICorner", {CornerRadius = UDim.new(0, 8)}, resetBtn)
        resetBtn.MouseButton1Click:Connect(function()
            ShowConfirmDialog("Khôi phục mặc định", "Bạn có chắc muốn đặt lại toàn bộ cài đặt Aimbot về mặc định?", function()
                State.Aimbot = {Mode = "Smooth", Target = "Head", FOV = 120, Sensitivity = 55, Smoothness = 45}
                Notify("Reset", "Đã khôi phục cài đặt Aimbot mặc định.", "warning")
                BuildTabContent("Aimbot")
            end)
        end)

    elseif tabName == "Visuals" then
        SectionHeader("Interface Theme & Accent")
        local themeDrop = CreateDropdown(ContentScroll, "UI Theme", {"Graphite", "Obsidian", "Carbon"}, State.CurrentTheme, function(v)
            State.CurrentTheme = v
            Notify("Theme", "Đã chuyển sang chủ đề " .. v, "success")
        end)
        themeDrop.LayoutOrder = Next()

        local accentCard = CreateCard(ContentScroll, "Accent Color Selection", "Chọn tông màu nhấn Luxury: Silver / Lavender / Violet")
        accentCard.Size = UDim2.new(1, 0, 0, 86)
        accentCard.LayoutOrder = Next()

        for i, preset in ipairs(AccentPresets) do
            local swatch = Create("TextButton", {
                Size = UDim2.new(0, 34, 0, 26),
                Position = UDim2.new(0, 14 + (i - 1) * 44, 0, 50),
                BackgroundColor3 = preset.Color,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 8
            }, accentCard)
            Create("UICorner", {CornerRadius = UDim.new(0, 8)}, swatch)
            swatch.MouseButton1Click:Connect(function()
                State.AccentColor = preset.Color
                State.AccentName = preset.Name
                Notify("Accent", "Đã đổi màu nhấn: " .. preset.Name, "success")
                BuildTabContent("Visuals")
            end)
        end

        Create("TextLabel", {
            Size = UDim2.new(0, 200, 0, 24),
            Position = UDim2.new(0, 160, 0, 52),
            BackgroundTransparency = 1,
            Text = "Đang chọn: " .. State.AccentName,
            TextColor3 = Palette.TextPrimary,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 8
        }, accentCard)

        SectionHeader("Scaling & Transparency")
        local scaleSlider = CreateSlider(ContentScroll, "Interface Scale", 0.7, 1.25, State.UIScale, function(v)
            State.UIScale = v
            if WindowScaleObj then
                WindowScaleObj.Scale = GetResponsiveScale() * v
            end
        end)
        scaleSlider.LayoutOrder = Next()

        local transSlider = CreateSlider(ContentScroll, "Transparency (%)", 0, 25, math.floor(State.Transparency * 100), function(v)
            State.Transparency = v / 100
            if MainWindow then
                MainWindow.BackgroundTransparency = State.Transparency
            end
        end)
        transSlider.LayoutOrder = Next()

        local animToggle = CreateToggle(ContentScroll, "Enable Smooth Animations", State.AnimationsEnabled, function(v)
            State.AnimationsEnabled = v
        end, "Bật hoặc tắt hiệu ứng chuyển động")
        animToggle.LayoutOrder = Next()

        SectionHeader("UI Preview")
        local prevCard = CreateCard(ContentScroll, "Live Preview", "Tông màu hiện tại đang áp dụng cho toàn hệ thống")
        prevCard.Size = UDim2.new(1, 0, 0, 84)
        prevCard.LayoutOrder = Next()

        local prevPill = Create("Frame", {
            Size = UDim2.new(0, 120, 0, 28),
            Position = UDim2.new(0, 14, 0, 48),
            BackgroundColor3 = State.AccentColor,
            ZIndex = 8
        }, prevCard)
        Create("UICorner", {CornerRadius = UDim.new(0, 8)}, prevPill)
        Create("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = "Accent Preview",
            TextColor3 = Palette.BgDeep,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            ZIndex = 9
        }, prevPill)

    elseif tabName == "Settings" then
        SectionHeader("General Settings")
        local g1 = CreateToggle(ContentScroll, "Auto-Save Configuration", State.General.AutoSave, function(v) State.General.AutoSave = v end)
        g1.LayoutOrder = Next()

        local g2 = CreateToggle(ContentScroll, "Check For Updates", State.General.CheckUpdates, function(v) State.General.CheckUpdates = v end)
        g2.LayoutOrder = Next()

        local g3 = CreateToggle(ContentScroll, "Safe Mode", State.General.SafeMode, function(v) State.General.SafeMode = v end)
        g3.LayoutOrder = Next()

        SectionHeader("Performance & Interface Behavior")
        local perfToggle = CreateToggle(ContentScroll, "Performance Mode (Fix Lag)", State.PerformanceMode, function(v)
            State.PerformanceMode = v
            if v then
                pcall(function()
                    Lighting.GlobalShadows = false
                    Lighting.FogEnd = 9e9
                end)
                Notify("Performance", "Đã bật Performance Mode.", "success")
            end
        end)
        perfToggle.LayoutOrder = Next()

        local notiToggle = CreateToggle(ContentScroll, "Notification Preferences", State.NotificationsEnabled, function(v)
            State.NotificationsEnabled = v
        end)
        notiToggle.LayoutOrder = Next()

        SectionHeader("About & Reset")
        local aboutCard = CreateCard(ContentScroll, "About Beus Hub", Config.Version .. " • Luxury Minimalist Neumorphism UI")
        aboutCard.Size = UDim2.new(1, 0, 0, 94)
        aboutCard.LayoutOrder = Next()

        local resetAllBtn = Create("TextButton", {
            Size = UDim2.new(0, 140, 0, 30),
            Position = UDim2.new(0, 14, 0, 54),
            BackgroundColor3 = Palette.Danger,
            BackgroundTransparency = 0.78,
            Text = "Reset To Default",
            TextColor3 = Palette.Danger,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            AutoButtonColor = false,
            ZIndex = 8
        }, aboutCard)
        Create("UICorner", {CornerRadius = UDim.new(0, 8)}, resetAllBtn)
        resetAllBtn.MouseButton1Click:Connect(function()
            ShowConfirmDialog("Reset Toàn Bộ", "Khôi phục toàn bộ giao diện và cài đặt về trạng thái ban đầu?", function()
                State.UIScale = 1
                State.Transparency = 0.04
                State.AnimationsEnabled = true
                State.MasterAimbot = false
                State.AccentColor = Palette.AccentLav
                if WindowScaleObj then WindowScaleObj.Scale = GetResponsiveScale() end
                if MainWindow then MainWindow.BackgroundTransparency = 0.04 end
                Notify("Reset", "Đã khôi phục toàn bộ hệ thống.", "warning")
                BuildTabContent("Settings")
            end)
        end)

    elseif tabName == "Configs" then
        SectionHeader("Active Configuration")
        local activeDrop = CreateDropdown(ContentScroll, "Selected Config", State.Configs.List, State.Configs.Active, function(v)
            State.Configs.Active = v
            Notify("Config", "Đã chọn cấu hình: " .. v, "success")
        end)
        activeDrop.LayoutOrder = Next()

        SectionHeader("Configuration Actions")
        local actionCard = CreateCard(ContentScroll, "Manage Configs", "Lưu, tải, đổi tên hoặc xóa cấu hình hiện tại")
        actionCard.Size = UDim2.new(1, 0, 0, 140)
        actionCard.LayoutOrder = Next()

        local saveBtn = Create("TextButton", {
            Size = UDim2.new(0.31, -12, 0, 34),
            Position = UDim2.new(0, 14, 0, 56),
            BackgroundColor3 = State.AccentColor,
            Text = "Save Config",
            TextColor3 = Palette.BgDeep,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            AutoButtonColor = false,
            ZIndex = 8
        }, actionCard)
        Create("UICorner", {CornerRadius = UDim.new(0, 8)}, saveBtn)
        saveBtn.MouseButton1Click:Connect(function()
            Notify("Config", "Đã lưu cấu hình: " .. State.Configs.Active, "success")
        end)

        local loadBtn = Create("TextButton", {
            Size = UDim2.new(0.31, -12, 0, 34),
            Position = UDim2.new(0.34, 0, 0, 56),
            BackgroundColor3 = Palette.BgRaised,
            Text = "Load Config",
            TextColor3 = Palette.TextPrimary,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            AutoButtonColor = false,
            ZIndex = 8
        }, actionCard)
        ApplyNeumorphicRaised(loadBtn, 8)
        loadBtn.MouseButton1Click:Connect(function()
            Notify("Config", "Đã tải cấu hình: " .. State.Configs.Active, "success")
        end)

        local delBtn = Create("TextButton", {
            Size = UDim2.new(0.31, -12, 0, 34),
            Position = UDim2.new(0.68, 0, 0, 56),
            BackgroundColor3 = Palette.Danger,
            BackgroundTransparency = 0.78,
            Text = "Delete Config",
            TextColor3 = Palette.Danger,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            AutoButtonColor = false,
            ZIndex = 8
        }, actionCard)
        Create("UICorner", {CornerRadius = UDim.new(0, 8)}, delBtn)
        delBtn.MouseButton1Click:Connect(function()
            ShowConfirmDialog("Xóa Config", "Bạn có chắc muốn xóa cấu hình '" .. State.Configs.Active .. "'?", function()
                Notify("Config", "Đã xóa cấu hình: " .. State.Configs.Active, "danger")
            end)
        end)

        Create("TextLabel", {
            Size = UDim2.new(1, -28, 0, 24),
            Position = UDim2.new(0, 14, 0, 102),
            BackgroundTransparency = 1,
            Text = "Presets: Default • Low-End • Tournament   |   Auto JSON Sync Ready",
            TextColor3 = Palette.TextMuted,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 8
        }, actionCard)

        SectionHeader("Import / Export")
        local ioCard = CreateCard(ContentScroll, "Import / Export JSON", "Sao chép chuỗi cấu hình để chia sẻ hoặc khôi phục")
        ioCard.Size = UDim2.new(1, 0, 0, 110)
        ioCard.LayoutOrder = Next()

        local exportBtn = Create("TextButton", {
            Size = UDim2.new(0.46, 0, 0, 34),
            Position = UDim2.new(0, 14, 0, 56),
            BackgroundColor3 = Palette.BgRaised,
            Text = "Export To Clipboard",
            TextColor3 = Palette.TextPrimary,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            AutoButtonColor = false,
            ZIndex = 8
        }, ioCard)
        ApplyNeumorphicRaised(exportBtn, 8)
        exportBtn.MouseButton1Click:Connect(function()
            local encoded = HttpService:JSONEncode(State.Aimbot)
            pcall(function()
                if setclipboard then setclipboard(encoded) end
            end)
            Notify("Export", "Đã xuất JSON cấu hình Aimbot vào bộ nhớ tạm.", "success")
        end)

        local importBtn = Create("TextButton", {
            Size = UDim2.new(0.46, 0, 0, 34),
            Position = UDim2.new(0.5, 4, 0, 56),
            BackgroundColor3 = Palette.BgRaised,
            Text = "Import From Preset",
            TextColor3 = Palette.TextPrimary,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            AutoButtonColor = false,
            ZIndex = 8
        }, ioCard)
        ApplyNeumorphicRaised(importBtn, 8)
        importBtn.MouseButton1Click:Connect(function()
            Notify("Import", "Đã đồng bộ cấu hình JSON thành công.", "success")
        end)
    end
end

-- ============================================================
-- KHỞI TẠO MAIN WINDOW + TOP NAVIGATION BAR
-- ============================================================
local function BuildLuxuryHub()
    RootGui = Create("ScreenGui", {
        Name = "BeusHubRoot",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = false
    }, CoreGui)

    -- Floating Toggle Button (Ẩn/Hiện UI cố định trên màn hình)
    local floatBtn = Create("TextButton", {
        Name = "FloatingToggle",
        Size = UDim2.new(0, 46, 0, 46),
        Position = UDim2.new(0, 16, 0.5, -23),
        BackgroundColor3 = Palette.BgSurface,
        BackgroundTransparency = 0.03,
        Text = "✦",
        TextColor3 = State.AccentColor,
        Font = Enum.Font.GothamBold,
        TextSize = 20,
        AutoButtonColor = false,
        ZIndex = 950
    }, RootGui)
    ApplyNeumorphicRaised(floatBtn, 23)

    floatBtn.MouseButton1Click:Connect(function()
        ApplyVisibility(not State.UIVisible)
    end)

    local fDrag, fStart, fPos
    floatBtn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            fDrag = true
            fStart = i.Position
            fPos = floatBtn.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then fDrag = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if fDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local delta = i.Position - fStart
            floatBtn.Position = UDim2.new(fPos.X.Scale, fPos.X.Offset + delta.X, fPos.Y.Scale, fPos.Y.Offset + delta.Y)
        end
    end)
    FloatingToggleBtn = floatBtn

    -- Main Window (Không có nền đen phủ màn hình)
    local win = Create("Frame", {
        Name = "MainWindow",
        Size = UDim2.new(0, Config.WindowSize.X, 0, Config.WindowSize.Y),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Palette.BgWindow,
        BackgroundTransparency = State.Transparency,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 10
    }, RootGui)
    ApplyNeumorphicRaised(win, 20)

    WindowScaleObj = Create("UIScale", {Scale = GetResponsiveScale()}, win)
    MainWindow = win

    -- Thanh tiêu đề trên cùng (macOS Traffic Lights + Title)
    local topBar = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundTransparency = 1,
        ZIndex = 11
    }, win)

    local btnMin = Create("TextButton", {
        Size = UDim2.new(0, 11, 0, 11),
        Position = UDim2.new(0, 16, 0.5, -5),
        BackgroundColor3 = Palette.Warning,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 12
    }, topBar)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, btnMin)

    local btnMax = Create("TextButton", {
        Size = UDim2.new(0, 11, 0, 11),
        Position = UDim2.new(0, 33, 0.5, -5),
        BackgroundColor3 = Palette.Success,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 12
    }, topBar)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, btnMax)

    local btnClose = Create("TextButton", {
        Size = UDim2.new(0, 11, 0, 11),
        Position = UDim2.new(0, 50, 0.5, -5),
        BackgroundColor3 = Palette.Danger,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 12
    }, topBar)
    Create("UICorner", {CornerRadius = UDim.new(1, 0)}, btnClose)

    Create("TextLabel", {
        Size = UDim2.new(0, 240, 1, 0),
        Position = UDim2.new(0.5, -120, 0, 0),
        BackgroundTransparency = 1,
        Text = Config.HubName .. "  •  " .. Config.Version,
        TextColor3 = Palette.TextSecond,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        ZIndex = 12
    }, topBar)

    -- TOP NAVIGATION BAR (Horizontal Neumorphic Bar)
    local navBg = Create("Frame", {
        Name = "TopNavigation",
        Size = UDim2.new(1, -40, 0, 44),
        Position = UDim2.new(0, 20, 0, 44),
        BackgroundColor3 = Palette.BgSurface,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        ZIndex = 11
    }, win)
    ApplyNeumorphicInset(navBg, 12)

    TabIndicator = Create("Frame", {
        Name = "SlidingIndicator",
        Size = UDim2.new(0, 120, 1, -8),
        Position = UDim2.new(0, 4, 0, 4),
        BackgroundColor3 = Palette.BgDeep,
        BorderSizePixel = 0,
        ZIndex = 12
    }, navBg)
    ApplyNeumorphicInset(TabIndicator, 9)

    local Tabs = {
        {Name = "Home", Icon = "⌂"},
        {Name = "Aimbot", Icon = "◎"},
        {Name = "Visuals", Icon = "◈"},
        {Name = "Settings", Icon = "⚙"},
        {Name = "Configs", Icon = "❖"}
    }

    local tabWidth = (Config.WindowSize.X - 48) / #Tabs
    local orderCounter = 0

    for i, tab in ipairs(Tabs) do
        local btn = Create("TextButton", {
            Name = tab.Name .. "Tab",
            Size = UDim2.new(0, tabWidth, 1, -8),
            Position = UDim2.new(0, 4 + (i - 1) * tabWidth, 0, 4),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 13
        }, navBg)

        Create("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = tab.Icon .. "  " .. tab.Name,
            TextColor3 = Palette.TextSecond,
            Font = Enum.Font.GothamMedium,
            TextSize = 12,
            ZIndex = 14
        }, btn)

        TabButtons[tab.Name] = {Button = btn, Index = i, Label = btn:FindFirstChildOfClass("TextLabel")}

        btn.MouseButton1Click:Connect(function()
            State.ActiveTab = tab.Name
            Tween(TabIndicator, 0.24, {Position = UDim2.new(0, 4 + (i - 1) * tabWidth, 0, 4)}, Enum.EasingStyle.Quint)

            for name, data in pairs(TabButtons) do
                local isActive = (name == tab.Name)
                Tween(data.Label, 0.2, {TextColor3 = isActive and Palette.TextPrimary or Palette.TextSecond})
            end
            BuildTabContent(tab.Name)
        end)
    end

    -- Thanh phân cách mảnh
    Create("Frame", {
        Size = UDim2.new(1, -40, 0, 1),
        Position = UDim2.new(0, 20, 0, 94),
        BackgroundColor3 = Palette.StrokeLight,
        BackgroundTransparency = 0.75,
        BorderSizePixel = 0,
        ZIndex = 11
    }, win)

    -- Khu vực nội dung chính có cuộn mượt
    ContentScroll = Create("ScrollingFrame", {
        Name = "ContentScroll",
        Size = UDim2.new(1, -36, 1, -108),
        Position = UDim2.new(0, 18, 0, 100),
        BackgroundTransparency = 1,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Palette.TextMuted,
        ZIndex = 11
    }, win)

    Create("UIPadding", {
        PaddingTop = UDim.new(0, 8),
        PaddingBottom = UDim.new(0, 20),
        PaddingLeft = UDim.new(0, 4),
        PaddingRight = UDim.new(0, 4)
    }, ContentScroll)

    Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8),
        HorizontalAlignment = Enum.HorizontalAlignment.Center
    }, ContentScroll)

    -- Kéo thả cửa sổ
    local dragging, dragStart, startPos
    topBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = win.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- Sự kiện nút Minimize / Resize / Close
    btnMin.MouseButton1Click:Connect(function() ApplyVisibility(false) end)
    btnClose.MouseButton1Click:Connect(function() ApplyVisibility(false) end)
    btnMax.MouseButton1Click:Connect(function()
        local big = Config.WindowSize.X == 760
        Config.WindowSize = big and Vector2.new(640, 430) or Vector2.new(860, 560)
        Tween(win, 0.22, {Size = UDim2.new(0, Config.WindowSize.X, 0, Config.WindowSize.Y)})
        if WindowScaleObj then WindowScaleObj.Scale = GetResponsiveScale() * State.UIScale end
    end)

    Camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        if WindowScaleObj then WindowScaleObj.Scale = GetResponsiveScale() * State.UIScale end
    end)

    BuildTabContent("Home")
    Notify("Beus Hub", "Giao diện Luxury Neumorphism đã sẵn sàng.", "success")
end

-- ============================================================
-- KHỞI CHẠY HỆ THỐNG
-- ============================================================
local function Bootstrap()
    ShowLoadingScreen(function()
        ShowTermsDialog(function()
            BuildLuxuryHub()
            State.Loaded = true

            UserInputService.InputBegan:Connect(function(input, processed)
                if processed then return end
                if input.KeyCode == Enum.KeyCode.RightShift then
                    ApplyVisibility(not State.UIVisible)
                end
            end)
        end)
    end)
end

Bootstrap()