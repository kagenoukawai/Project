--[[
    ╔═══════════════════════════════════════════════════════════════════════╗
    ║                 BEUS HUB  v2.6  —  LIQUID GLASS                       ║
    ║        Fixed Responsive Scaling • Zero Overflow • Centered UI         ║
    ║                  Developer: [<>]                                      ║
    ╚═══════════════════════════════════════════════════════════════════════╝
    
    KEYS:
      Free Key    : BEUS-FREE-0001
      Premium Key : BEUS-PREM-0002
      Blacklist   : 123123
    
    USAGE (Free):
      loadstring(game:HttpGet("URL_SCRIPT_CUA_BAN"))()
    
    USAGE (Premium):
      getgenv().key = "BEUS-PREM-0002"
      getgenv().__BEUS_HUB_SCRIPT_ROUTE = "mainfree"
      loadstring(game:HttpGet("URL_SCRIPT_CUA_BAN"))()
--]]

--===========================================================================
-- [1] CONFIG
--===========================================================================

local Config = {
    brand = {
        name            = "Beus Hub",
        version         = "2.6",
        edition         = "Liquid Glass",
        developer       = "[<>]",
        consoleTitle    = "# Beus Hub Verification in progress",
        consoleSubtitle = "Premium Script | Allowed List 2.6",
    },

    webhook = {
        url      = "https://discord.com/api/webhooks/1585235570475409450/K_OV2Avq6d0p7Ud4v-Lhh2fimP69ZyfIo66l67lAWcvCHWVvpEHN-lp-8pdfh1oo7tsb",
        botName  = "Logs Panel Admin",
        enabled  = true,
    },

    links = {
        getKey  = "https://discord.gg/beushub",
        discord = "https://discord.gg/beushub",
    },

    routes = {
        truev2   = "https://raw.githubusercontent.com/YOUR_USER/YOUR_REPO/main/truev2.lua",
        mainfree = "https://raw.githubusercontent.com/YOUR_USER/YOUR_REPO/main/mainfree.lua",
        pvp      = "https://raw.githubusercontent.com/YOUR_USER/YOUR_REPO/main/pvp.lua",
        aimbot   = "https://raw.githubusercontent.com/YOUR_USER/YOUR_REPO/main/aimbot.lua",
        kaitun   = "https://raw.githubusercontent.com/YOUR_USER/YOUR_REPO/main/kaitun.lua",
    },
    routeOrder   = { "mainfree", "pvp", "kaitun", "truev2", "aimbot" },
    defaultRoute = "mainfree",

    bloxFruits = {
        gameId = 994732206,
        seas = {
            [2753915549] = "Sea 1",
            [4442272183] = "Sea 2",
            [7441598534] = "Sea 3",
        },
    },

    auth = {
        keyFormat     = "^BEUS%-[%u%d][%u%d][%u%d][%u%d]%-[%u%d][%u%d][%u%d][%u%d]$",
        maxUIAttempts = 3,
        sessionCache  = true,
    },

    blacklist = {
        ["123123"] = { reason = "Blacklisted key" },
    },

    keys = {
        ["BEUS-FREE-0001"] = { tier = "Free",    label = "Free Edition",    expires = nil },
        ["BEUS-PREM-0002"] = { tier = "Premium", label = "Premium Edition", expires = nil },
    },

    jsonFile = "BEUS_HUB_FREE_CONFIG.json",

    loading = {
        duration = 5.5,
        fpsLock  = 30,
        fpsMax   = 9999,
    },

    consoleLines = {
        { text = "Initializing secure client...",                    delay = 0.50, type = "muted" },
        { text = "Server Testing...",                                delay = 0.60, type = "muted" },
        { text = "Connected, Waiting for Access...",                 delay = 0.70, type = "info"  },
        { text = "Key System 2.0 is currently being verified...",    delay = 0.80, type = "info"  },
        { text = "Key being checked",                                delay = 0.60, type = "info"  },
        { text = "Server-Side Authentication",                       delay = 0.75, type = "info"  },
        { text = "Success...",                                       delay = 0.45, type = "green" },
    },

    theme = {
        glassDarkTop    = Color3.fromRGB(34, 36, 44),
        glassDarkBottom = Color3.fromRGB(20, 21, 27),
        borderLight     = Color3.fromRGB(255, 255, 255),
        accent          = Color3.fromRGB(10, 132, 255),
        accent2         = Color3.fromRGB(80, 170, 255),
        accentDeep      = Color3.fromRGB(0, 88, 208),
        success         = Color3.fromRGB(48, 209, 88),
        error           = Color3.fromRGB(255, 69, 58),
        warning         = Color3.fromRGB(255, 159, 10),
        discord         = Color3.fromRGB(88, 101, 242),
        textPrimary     = Color3.fromRGB(248, 248, 252),
        textSecondary   = Color3.fromRGB(170, 174, 186),
        textMuted       = Color3.fromRGB(115, 120, 134),
        termBg          = Color3.fromRGB(14, 15, 19),
        termText        = Color3.fromRGB(230, 232, 238),
        termMuted       = Color3.fromRGB(120, 125, 138),
        termGreen       = Color3.fromRGB(80, 250, 123),
        termBlue        = Color3.fromRGB(100, 180, 255),
        termAmber       = Color3.fromRGB(255, 190, 90),
    },

    anim = {
        fast   = 0.14,
        normal = 0.24,
        slow   = 0.38,
    },
}

--===========================================================================
-- [2] SERVICES & HELPERS
--===========================================================================

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui          = game:GetService("CoreGui")
local HttpService      = game:GetService("HttpService")
local LocalPlayer      = Players.LocalPlayer

local function logInfo(msg)
    print("[BEUS HUB | PREMIUM CONSOLE] " .. tostring(msg))
end

local function logWarn(msg)
    warn("[BEUS HUB | PREMIUM CONSOLE] " .. tostring(msg))
end

local function getGuiParent()
    local ok = pcall(function()
        local t = Instance.new("Folder")
        t.Parent = CoreGui
        t:Destroy()
    end)
    return ok and CoreGui or LocalPlayer:WaitForChild("PlayerGui")
end

local function getViewport()
    local cam = workspace.CurrentCamera
    if cam then return cam.ViewportSize end
    return Vector2.new(1280, 720)
end

local function copyClipboard(text)
    pcall(function()
        if setclipboard then setclipboard(text)
        elseif toclipboard then toclipboard(text)
        elseif Clipboard and Clipboard.set then Clipboard.set(text) end
    end)
end

local function tween(obj, props, dur, style, dir)
    local t = TweenService:Create(obj,
        TweenInfo.new(dur or Config.anim.normal,
            style or Enum.EasingStyle.Quad,
            dir or Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

local function makeCorner(px)
    local u = Instance.new("UICorner")
    u.CornerRadius = UDim.new(0, px)
    return u
end

local function makeStroke(color, thick, trans)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thick or 1
    s.Transparency = trans or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    return s
end

local function makeGradient(c1, c2, rot, transSeq)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2)
    g.Rotation = rot or 90
    if transSeq then g.Transparency = transSeq end
    return g
end

local function getExecutorName()
    local ok, name = pcall(function()
        if identifyexecutor then return identifyexecutor() end
        return nil
    end)
    if ok and name and tostring(name) ~= "" then return tostring(name) end
    local known = {
        "Synapse", "ScriptWare", "Krnl", "Fluxus", "Delta", "ArceusX",
        "Hydrogen", "Codex", "Trigon", "Evon", "Solara", "Wave", "Xeno",
    }
    for _, v in ipairs(known) do
        if rawget(_G, v) or (getgenv and getgenv()[v]) then return v end
    end
    if syn then return "Synapse" end
    return "Unknown Executor"
end

local function getRobloxVersion()
    local ok, v = pcall(function()
        if version then return tostring(version()) end
        return tostring(game.PlaceVersion)
    end)
    return ok and v or tostring(game.PlaceVersion)
end

local function setFpsCap(cap)
    local ok1 = pcall(function()
        if setfpscap then setfpscap(cap) end
    end)
    if not ok1 then
        pcall(function()
            if syn and syn.setfpscap then syn.setfpscap(cap) end
        end)
    end
end

local function postDiscordWebhook(fields)
    if not Config.webhook.enabled or not Config.webhook.url or Config.webhook.url == "" then
        return
    end
    task.spawn(function()
        local ok, err = pcall(function()
            local ts = os.date("!%Y-%m-%dT%H:%M:%SZ")
            local payload = {
                username = Config.webhook.botName,
                avatar_url = "https://cdn.discordapp.com/embed/avatars/0.png",
                embeds = {{
                    title = "Beus Hub Execution Log",
                    color = 0x0A84FF,
                    fields = fields,
                    footer = {
                        text = "Beus Hub " .. Config.brand.version .. " • " .. Config.brand.edition,
                    },
                    timestamp = ts,
                }},
            }
            local body = HttpService:JSONEncode(payload)
            local headers = { ["Content-Type"] = "application/json" }

            if request then
                request({ Url = Config.webhook.url, Method = "POST", Headers = headers, Body = body })
            elseif http_request then
                http_request({ Url = Config.webhook.url, Method = "POST", Headers = headers, Body = body })
            elseif syn and syn.request then
                syn.request({ Url = Config.webhook.url, Method = "POST", Headers = headers, Body = body })
            else
                HttpService:PostAsync(Config.webhook.url, body, Enum.HttpContentType.ApplicationJson)
            end
        end)
        if not ok then
            logWarn("Webhook dispatch failed: " .. tostring(err))
        end
    end)
end

local function saveFreeJson(key, route)
    local ok = pcall(function()
        if writefile then
            local data = {
                key = key,
                route = route,
                savedAt = os.date("%Y-%m-%d %H:%M:%S"),
                version = Config.brand.version,
            }
            writefile(Config.jsonFile, HttpService:JSONEncode(data))
        end
    end)
    if ok then logInfo("Free config saved to " .. Config.jsonFile) end
end

local function loadFreeJson()
    local result = nil
    pcall(function()
        if isfile and readfile and isfile(Config.jsonFile) then
            local raw = readfile(Config.jsonFile)
            if raw and raw ~= "" then
                local decoded = HttpService:JSONDecode(raw)
                if type(decoded) == "table" and type(decoded.key) == "string" then
                    result = decoded
                end
            end
        end
    end)
    return result
end

--===========================================================================
-- [3] VECTOR ICONS
--===========================================================================

local Icons = {}

local function bar(parent, p, s, rot, color, radius, trans)
    local f = Instance.new("Frame")
    f.Position = UDim2.fromScale(p[1], p[2])
    f.Size = UDim2.fromScale(s[1], s[2])
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Rotation = rot or 0
    f.BackgroundColor3 = color
    f.BackgroundTransparency = trans or 0
    f.BorderSizePixel = 0
    f.Parent = parent
    if radius then makeCorner(radius).Parent = f end
    return f
end

function Icons.check(px, color)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(0, px, 0, px)
    c.BackgroundTransparency = 1
    bar(c, {0.28, 0.64}, {0.36, 0.14},  45, color, 8)
    bar(c, {0.64, 0.42}, {0.74, 0.14}, -52, color, 8)
    return c
end

function Icons.cross(px, color)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(0, px, 0, px)
    c.BackgroundTransparency = 1
    bar(c, {0.5, 0.5}, {0.78, 0.14},  45, color, 8)
    bar(c, {0.5, 0.5}, {0.78, 0.14}, -45, color, 8)
    return c
end

function Icons.info(px, color)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(0, px, 0, px)
    c.BackgroundTransparency = 1
    local ring = Instance.new("Frame")
    ring.Size = UDim2.new(1, 0, 1, 0)
    ring.BackgroundTransparency = 1
    ring.Parent = c
    makeStroke(color, math.max(1.5, px * 0.10), 0).Parent = ring
    makeCorner(px).Parent = ring
    bar(c, {0.5, 0.26}, {0.14, 0.14}, 0, color, 4)
    bar(c, {0.5, 0.60}, {0.14, 0.38}, 0, color, 4)
    return c
end

function Icons.key(px, color, holeColor)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(0, px, 0, px)
    c.BackgroundTransparency = 1

    local head = Instance.new("Frame")
    head.Size = UDim2.new(0, px * 0.40, 0, px * 0.40)
    head.Position = UDim2.fromScale(0.06, 0.30)
    head.BackgroundColor3 = color
    head.BorderSizePixel = 0
    head.Parent = c
    makeCorner(px * 0.20).Parent = head

    local hole = Instance.new("Frame")
    hole.Size = UDim2.new(0, px * 0.16, 0, px * 0.16)
    hole.Position = UDim2.fromScale(0.18, 0.42)
    hole.BackgroundColor3 = holeColor or Color3.fromRGB(20, 22, 30)
    hole.BorderSizePixel = 0
    hole.Parent = c
    makeCorner(px * 0.08).Parent = hole

    bar(c, {0.62, 0.50}, {0.52, 0.14}, 0, color, 8)
    bar(c, {0.72, 0.64}, {0.11, 0.20}, 0, color, 4)
    bar(c, {0.84, 0.64}, {0.11, 0.20}, 0, color, 4)
    return c
end

function Icons.shield(px, color)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(0, px, 0, px)
    c.BackgroundTransparency = 1

    local body = Instance.new("Frame")
    body.Size = UDim2.new(0, px * 0.78, 0, px * 0.82)
    body.Position = UDim2.fromScale(0.11, 0.09)
    body.BackgroundColor3 = color
    body.BorderSizePixel = 0
    body.Parent = c
    makeCorner(px * 0.18).Parent = body

    local inner = Instance.new("Frame")
    inner.Size = UDim2.new(0, px * 0.54, 0, px * 0.58)
    inner.Position = UDim2.fromScale(0.23, 0.19)
    inner.BackgroundColor3 = Color3.fromRGB(34, 48, 88)
    inner.BorderSizePixel = 0
    inner.Parent = c
    makeCorner(px * 0.12).Parent = inner

    local chk = Icons.check(px * 0.34, color)
    chk.Position = UDim2.fromScale(0.33, 0.33)
    chk.Parent = c
    return c
end

function Icons.arrow(px, color, dir)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(0, px, 0, px)
    c.BackgroundTransparency = 1
    if dir == "left" then
        bar(c, {0.44, 0.36}, {0.42, 0.14}, -34, color, 6)
        bar(c, {0.44, 0.64}, {0.42, 0.14},  34, color, 6)
    else
        bar(c, {0.56, 0.36}, {0.42, 0.14},  34, color, 6)
        bar(c, {0.56, 0.64}, {0.42, 0.14}, -34, color, 6)
    end
    return c
end

function Icons.sparkle(px, color)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(0, px, 0, px)
    c.BackgroundTransparency = 1
    bar(c, {0.5, 0.5}, {0.80, 0.16}, 0, color, 6)
    bar(c, {0.5, 0.5}, {0.16, 0.80}, 0, color, 6)
    bar(c, {0.5, 0.5}, {0.56, 0.13}, 45, color, 6)
    bar(c, {0.5, 0.5}, {0.56, 0.13}, -45, color, 6)
    return c
end

function Icons.terminal(px, color)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(0, px, 0, px)
    c.BackgroundTransparency = 1
    bar(c, {0.28, 0.34}, {0.36, 0.14},  38, color, 5)
    bar(c, {0.28, 0.66}, {0.36, 0.14}, -38, color, 5)
    bar(c, {0.70, 0.70}, {0.44, 0.14}, 0, color, 5)
    return c
end

function Icons.globe(px, color)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(0, px, 0, px)
    c.BackgroundTransparency = 1
    local ring = Instance.new("Frame")
    ring.Size = UDim2.new(1, 0, 1, 0)
    ring.BackgroundTransparency = 1
    ring.Parent = c
    makeStroke(color, math.max(1.5, px * 0.10), 0).Parent = ring
    makeCorner(px).Parent = ring

    local v1 = Instance.new("Frame")
    v1.Size = UDim2.new(0, px * 0.56, 1, 0)
    v1.Position = UDim2.fromScale(0.22, 0)
    v1.BackgroundTransparency = 1
    v1.Parent = c
    makeStroke(color, math.max(1.2, px * 0.08), 0).Parent = v1
    makeCorner(px).Parent = v1

    bar(c, {0.5, 0.5}, {0.82, 0.10}, 0, color, 4)
    bar(c, {0.5, 0.25}, {0.52, 0.09}, 0, color, 4)
    bar(c, {0.5, 0.75}, {0.52, 0.09}, 0, color, 4)
    return c
end

function Icons.discord(px, color)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(0, px, 0, px)
    c.BackgroundTransparency = 1

    local body = Instance.new("Frame")
    body.Size = UDim2.new(0, px * 0.86, 0, px * 0.68)
    body.Position = UDim2.fromScale(0.07, 0.16)
    body.BackgroundColor3 = color
    body.BorderSizePixel = 0
    body.Parent = c
    makeCorner(px * 0.34).Parent = body

    local e1 = Instance.new("Frame")
    e1.Size = UDim2.new(0, px * 0.15, 0, px * 0.15)
    e1.Position = UDim2.fromScale(0.29, 0.40)
    e1.BackgroundColor3 = Color3.fromRGB(58, 68, 190)
    e1.BorderSizePixel = 0
    e1.Parent = c
    makeCorner(px).Parent = e1

    local e2 = Instance.new("Frame")
    e2.Size = UDim2.new(0, px * 0.15, 0, px * 0.15)
    e2.Position = UDim2.fromScale(0.56, 0.40)
    e2.BackgroundColor3 = Color3.fromRGB(58, 68, 190)
    e2.BorderSizePixel = 0
    e2.Parent = c
    makeCorner(px).Parent = e2
    return c
end

function Icons.copy(px, color)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(0, px, 0, px)
    c.BackgroundTransparency = 1

    local back = Instance.new("Frame")
    back.Size = UDim2.new(0, px * 0.54, 0, px * 0.54)
    back.Position = UDim2.fromScale(0.10, 0.10)
    back.BackgroundTransparency = 1
    back.Parent = c
    makeStroke(color, math.max(1.5, px * 0.10), 0.25).Parent = back
    makeCorner(px * 0.12).Parent = back

    local front = Instance.new("Frame")
    front.Size = UDim2.new(0, px * 0.54, 0, px * 0.54)
    front.Position = UDim2.fromScale(0.36, 0.36)
    front.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
    front.BorderSizePixel = 0
    front.Parent = c
    makeStroke(color, math.max(1.5, px * 0.10), 0).Parent = front
    makeCorner(px * 0.12).Parent = front
    return c
end

function Icons.eye(px, color)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(0, px, 0, px)
    c.BackgroundTransparency = 1

    bar(c, {0.32, 0.38}, {0.46, 0.13},  22, color, 6)
    bar(c, {0.32, 0.62}, {0.46, 0.13}, -22, color, 6)
    bar(c, {0.68, 0.38}, {0.46, 0.13}, -22, color, 6)
    bar(c, {0.68, 0.62}, {0.46, 0.13},  22, color, 6)

    local pupil = Instance.new("Frame")
    pupil.Size = UDim2.new(0, px * 0.24, 0, px * 0.24)
    pupil.Position = UDim2.fromScale(0.38, 0.38)
    pupil.BackgroundColor3 = color
    pupil.BorderSizePixel = 0
    pupil.Parent = c
    makeCorner(px).Parent = pupil
    return c
end

--===========================================================================
-- [4] GLASS COMPONENTS
--===========================================================================

local function createGlassPanel(parent, pos, size, radius, topColor, bottomColor, topTrans, bottomTrans)
    local f = Instance.new("Frame")
    f.Position = pos
    f.Size = size
    f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    f.BackgroundTransparency = 0
    f.BorderSizePixel = 0
    f.Parent = parent

    makeCorner(radius or 14).Parent = f
    local grad = makeGradient(
        topColor or Config.theme.glassDarkTop,
        bottomColor or Config.theme.glassDarkBottom,
        90,
        NumberSequence.new({
            NumberSequenceKeypoint.new(0, topTrans or 0.14),
            NumberSequenceKeypoint.new(1, bottomTrans or 0.30),
        })
    )
    grad.Parent = f

    local st = makeStroke(Config.theme.borderLight, 1, 0.78)
    st.Parent = f
    return f, st
end

local function makeLabel(parent, pos, size, text, opt)
    opt = opt or {}
    local l = Instance.new("TextLabel")
    l.Position = pos
    l.Size = size
    l.BackgroundTransparency = 1
    l.Text = text or ""
    l.TextColor3 = opt.color or Config.theme.textPrimary
    l.Font = opt.font or Enum.Font.GothamMedium
    l.TextSize = opt.size or 12
    l.TextXAlignment = opt.align or Enum.TextXAlignment.Left
    l.TextYAlignment = opt.valign or Enum.TextYAlignment.Center
    l.TextWrapped = opt.wrap or false
    l.TextTruncate = opt.truncate or Enum.TextTruncate.AtEnd
    l.Parent = parent
    return l
end

local function createArtisticButton(parent, pos, size, opt)
    opt = opt or {}
    local btn = Instance.new("TextButton")
    btn.Text = ""
    btn.Position = pos
    btn.Size = size
    btn.BackgroundColor3 = opt.colorTop or Config.theme.accent
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Parent = parent
    makeCorner(opt.radius or 12).Parent = btn

    if opt.colorBottom then
        local g = makeGradient(opt.colorTop, opt.colorBottom, 90)
        g.Parent = btn
    end

    local sheen = Instance.new("Frame")
    sheen.Size = UDim2.new(1, -8, 0, 1)
    sheen.Position = UDim2.new(0, 4, 0, 1)
    sheen.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    sheen.BackgroundTransparency = 0.55
    sheen.BorderSizePixel = 0
    sheen.Parent = btn
    makeCorner(1).Parent = sheen

    local st = makeStroke(opt.strokeColor or Color3.fromRGB(255, 255, 255), 1, opt.strokeTrans or 0.55)
    st.Parent = btn

    local label = Instance.new("TextLabel")
    label.Size = opt.labelSize or UDim2.new(1, -24, 1, 0)
    label.Position = opt.labelPos or UDim2.new(0, 12, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = opt.text or "Button"
    label.TextColor3 = opt.textColor or Config.theme.textPrimary
    label.Font = opt.font or Enum.Font.GothamBold
    label.TextSize = opt.textSize or 13
    label.TextXAlignment = opt.align or Enum.TextXAlignment.Center
    label.TextTruncate = Enum.TextTruncate.AtEnd
    label.Parent = btn

    local scale = Instance.new("UIScale")
    scale.Scale = 1
    scale.Parent = btn

    btn.MouseEnter:Connect(function()
        tween(btn, { BackgroundTransparency = 0.08 }, Config.anim.fast):Play()
        tween(scale, { Scale = 1.02 }, Config.anim.fast):Play()
    end)
    btn.MouseLeave:Connect(function()
        tween(btn, { BackgroundTransparency = 0 }, Config.anim.fast):Play()
        tween(scale, { Scale = 1 }, Config.anim.fast):Play()
    end)
    btn.MouseButton1Down:Connect(function()
        tween(scale, { Scale = 0.97 }, 0.07):Play()
    end)
    btn.MouseButton1Up:Connect(function()
        tween(scale, { Scale = 1 }, 0.09):Play()
    end)

    return btn, label
end

local function makeTrafficLights(parent, yPos)
    local list = {}
    local colors = {
        { Color3.fromRGB(255, 95, 86), "Close"    },
        { Color3.fromRGB(255, 189, 46), "Minimize" },
        { Color3.fromRGB(39, 201, 63),  "Maximize" },
    }
    for i, data in ipairs(colors) do
        local b = Instance.new("TextButton")
        b.Name = data[2]
        b.Size = UDim2.new(0, 12, 0, 12)
        b.Position = UDim2.new(0, 16 + (i - 1) * 18, 0, yPos or 14)
        b.BackgroundColor3 = data[1]
        b.Text = ""
        b.BorderSizePixel = 0
        b.AutoButtonColor = false
        b.Parent = parent
        makeCorner(6).Parent = b

        local innerSt = makeStroke(Color3.fromRGB(0, 0, 0), 1, 0.82)
        innerSt.Parent = b

        b.MouseEnter:Connect(function()
            tween(b, { BackgroundTransparency = 0.15 }, 0.1):Play()
        end)
        b.MouseLeave:Connect(function()
            tween(b, { BackgroundTransparency = 0 }, 0.1):Play()
        end)
        list[data[2]] = b
    end
    return list
end

--===========================================================================
-- [5] KEY SYSTEM
--===========================================================================

local KeySystem = {}
KeySystem.__index = KeySystem

function KeySystem.new()
    return setmetatable({
        session = nil,
        uiAttempts = 0,
    }, KeySystem)
end

function KeySystem:_trim(s)
    return (s or ""):gsub("^%s*(.-)%s*$", "%1")
end

function KeySystem:validate(rawKey)
    local key = self:_trim(rawKey)
    if key == "" then
        return { valid = false, code = "EMPTY", reason = "Please enter a license key." }
    end

    if Config.blacklist[key] then
        return { valid = false, code = "NOT_FOUND", reason = "Key does not exist." }
    end

    if not key:match(Config.auth.keyFormat) then
        return { valid = false, code = "FORMAT", reason = "Invalid key format (BEUS-XXXX-XXXX)." }
    end

    local data = Config.keys[key]
    if not data then
        return { valid = false, code = "NOT_FOUND", reason = "Key does not exist." }
    end

    if data.expires and os.time() > data.expires then
        return { valid = false, code = "EXPIRED", reason = "Key has expired." }
    end

    self.session = {
        key = key,
        tier = data.tier,
        label = data.label,
        validatedAt = os.time(),
    }

    if Config.auth.sessionCache then
        getgenv().__BEUS_HUB_SESSION = self.session
    end

    return { valid = true, tier = data.tier, label = data.label }
end

--===========================================================================
-- [6] TOAST NOTIFICATIONS (Responsive Top-Right)
--===========================================================================

local function createToastManager(gui)
    local holder = Instance.new("Frame")
    holder.Name = "ToastHolder"
    holder.AnchorPoint = Vector2.new(1, 0)
    holder.Position = UDim2.new(1, -16, 0, 16)
    holder.Size = UDim2.new(0, 286, 0, 320)
    holder.BackgroundTransparency = 1
    holder.Parent = gui

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.VerticalAlignment = Enum.VerticalAlignment.Top
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = holder

    local function notify(title, message, kind)
        local accent = Config.theme.accent
        if kind == "success" then accent = Config.theme.success
        elseif kind == "error" then accent = Config.theme.error
        elseif kind == "warning" then accent = Config.theme.warning
        elseif kind == "discord" then accent = Config.theme.discord end

        local card = createGlassPanel(holder, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 62), 14,
            Color3.fromRGB(40, 42, 52), Color3.fromRGB(26, 28, 36), 0.10, 0.22)
        card.BackgroundTransparency = 1
        card.Position = UDim2.new(0, 30, 0, 0)

        local circle = Instance.new("Frame")
        circle.Size = UDim2.new(0, 32, 0, 32)
        circle.Position = UDim2.new(0, 12, 0.5, -16)
        circle.BackgroundColor3 = accent
        circle.BackgroundTransparency = 0.12
        circle.BorderSizePixel = 0
        circle.Parent = card
        makeCorner(16).Parent = circle

        local icon
        if kind == "error" then icon = Icons.cross(16, Color3.fromRGB(255, 255, 255))
        elseif kind == "success" then icon = Icons.check(16, Color3.fromRGB(255, 255, 255))
        else icon = Icons.info(16, Color3.fromRGB(255, 255, 255)) end
        icon.Position = UDim2.new(0.5, -8, 0.5, -8)
        icon.Parent = circle

        makeLabel(card, UDim2.new(0, 52, 0, 10), UDim2.new(1, -62, 0, 16), title,
            { size = 12, font = Enum.Font.GothamBold, color = Config.theme.textPrimary })
        makeLabel(card, UDim2.new(0, 52, 0, 28), UDim2.new(1, -62, 0, 24), message,
            { size = 10, font = Enum.Font.GothamMedium, color = Config.theme.textSecondary, wrap = true })

        tween(card, { BackgroundTransparency = 0, Position = UDim2.new(0, 0, 0, 0) }, 0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out):Play()

        task.delay(3.0, function()
            tween(card, { BackgroundTransparency = 1, Position = UDim2.new(0, 30, 0, 0) }, 0.20):Play()
            task.wait(0.22)
            card:Destroy()
        end)
    end

    return notify
end

--===========================================================================
-- [7] CONSOLE UI (Responsive, Centered, Animated >>>)
--===========================================================================

local function showConsoleVerification(onComplete)
    for _, p in ipairs({ CoreGui, LocalPlayer:WaitForChild("PlayerGui") }) do
        local old = p:FindFirstChild("BEUS_Console_v26")
        if old then old:Destroy() end
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "BEUS_Console_v26"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 1000
    gui.Parent = getGuiParent()

    local vp = getViewport()
    local baseW, baseH = 640, 410
    local scale = math.clamp(math.min((vp.X - 28) / baseW, (vp.Y - 28) / baseH), 0.50, 1.05)

    local center = Instance.new("Frame")
    center.AnchorPoint = Vector2.new(0.5, 0.5)
    center.Position = UDim2.new(0.5, 0, 0.5, 0)
    center.Size = UDim2.new(0, baseW, 0, baseH)
    center.BackgroundTransparency = 1
    center.Parent = gui
    local cScale = Instance.new("UIScale")
    cScale.Scale = scale
    cScale.Parent = center

    local win, winStroke = createGlassPanel(center, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), 18,
        Color3.fromRGB(24, 26, 32), Color3.fromRGB(12, 13, 17), 0.06, 0.16)
    win.BackgroundTransparency = 1

    local tb = Instance.new("Frame")
    tb.Size = UDim2.new(1, 0, 0, 38)
    tb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    tb.BackgroundTransparency = 1
    tb.BorderSizePixel = 0
    tb.Parent = win

    makeTrafficLights(tb, 13)
    makeLabel(tb, UDim2.new(0, 80, 0, 0), UDim2.new(1, -160, 1, 0), "Terminal — Beus Hub Verification",
        { size = 11, font = Enum.Font.GothamMedium, color = Config.theme.textSecondary, align = Enum.TextXAlignment.Center })

    local div = Instance.new("Frame")
    div.Size = UDim2.new(1, 0, 0, 1)
    div.Position = UDim2.new(0, 0, 0, 38)
    div.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    div.BackgroundTransparency = 0.88
    div.BorderSizePixel = 0
    div.Parent = win

    makeLabel(win, UDim2.new(0, 22, 0, 50), UDim2.new(1, -44, 0, 20), Config.brand.consoleTitle,
        { size = 14, font = Enum.Font.Code, color = Config.theme.termText })
    makeLabel(win, UDim2.new(0, 22, 0, 70), UDim2.new(1, -44, 0, 16), Config.brand.consoleSubtitle,
        { size = 11, font = Enum.Font.Code, color = Config.theme.termMuted })

    local div2 = Instance.new("Frame")
    div2.Size = UDim2.new(1, -44, 0, 1)
    div2.Position = UDim2.new(0, 22, 0, 94)
    div2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    div2.BackgroundTransparency = 0.90
    div2.BorderSizePixel = 0
    div2.Parent = win

    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, -44, 1, -126)
    holder.Position = UDim2.new(0, 22, 0, 102)
    holder.BackgroundTransparency = 1
    holder.Parent = win

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 5)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = holder

    local pill = createGlassPanel(win, UDim2.new(0, 22, 1, -34), UDim2.new(0, 176, 0, 22), 11,
        Color3.fromRGB(40, 44, 54), Color3.fromRGB(30, 34, 42), 0.10, 0.20)
    local pdot = Instance.new("Frame")
    pdot.Size = UDim2.new(0, 7, 0, 7)
    pdot.Position = UDim2.new(0, 10, 0.5, -3.5)
    pdot.BackgroundColor3 = Config.theme.termGreen
    pdot.BorderSizePixel = 0
    pdot.Parent = pill
    makeCorner(4).Parent = pdot
    makeLabel(pill, UDim2.new(0, 24, 0, 0), UDim2.new(1, -30, 1, 0), "Secure Channel • Active",
        { size = 10, font = Enum.Font.Code, color = Config.theme.termGreen })

    tween(win, { BackgroundTransparency = 0 }, 0.25):Play()
    tween(winStroke, { Transparency = 0.72 }, 0.25):Play()

    task.spawn(function()
        task.wait(0.30)
        for i, lineData in ipairs(Config.consoleLines) do
            local color = Config.theme.termMuted
            if lineData.type == "green" then color = Config.theme.termGreen
            elseif lineData.type == "info" then color = Config.theme.termBlue
            elseif lineData.type == "amber" then color = Config.theme.termAmber
            elseif lineData.type == "error" then color = Config.theme.error end

            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, 0, 0, 20)
            row.BackgroundTransparency = 1
            row.LayoutOrder = i
            row.Parent = holder

            local prompt = Instance.new("TextLabel")
            prompt.Size = UDim2.new(0, 34, 1, 0)
            prompt.Position = UDim2.new(0, -12, 0, 0)
            prompt.BackgroundTransparency = 1
            prompt.Text = ">>>"
            prompt.TextColor3 = Config.theme.termGreen
            prompt.Font = Enum.Font.Code
            prompt.TextSize = 12
            prompt.TextXAlignment = Enum.TextXAlignment.Left
            prompt.TextTransparency = 1
            prompt.Parent = row

            local text = Instance.new("TextLabel")
            text.Size = UDim2.new(1, -26, 1, 0)
            text.Position = UDim2.new(0, 26, 0, 0)
            text.BackgroundTransparency = 1
            text.Text = lineData.text
            text.TextColor3 = color
            text.Font = Enum.Font.Code
            text.TextSize = 13
            text.TextXAlignment = Enum.TextXAlignment.Left
            text.TextTransparency = 1
            text.Parent = row

            tween(prompt, { TextTransparency = 0, Position = UDim2.new(0, 0, 0, 0) }, 0.16):Play()
            task.wait(0.07)
            tween(prompt, { TextTransparency = 0.25 }, 0.10):Play()
            task.wait(0.07)
            tween(prompt, { TextTransparency = 0 }, 0.10):Play()

            tween(text, { TextTransparency = 0, Position = UDim2.new(0, 34, 0, 0) }, 0.16):Play()
            tween(text, { Position = UDim2.new(0, 26, 0, 0) }, 0.16):Play()

            task.wait(lineData.delay)
        end

        task.wait(0.30)
        tween(win, { BackgroundTransparency = 1 }, 0.22):Play()
        tween(winStroke, { Transparency = 1 }, 0.22):Play()
        for _, d in ipairs(win:GetDescendants()) do
            if d:IsA("TextLabel") then
                tween(d, { TextTransparency = 1 }, 0.20):Play()
            elseif d:IsA("Frame") and d.BackgroundTransparency < 1 then
                tween(d, { BackgroundTransparency = 1 }, 0.20):Play()
            end
        end
        task.wait(0.25)
        gui:Destroy()
        if onComplete then onComplete() end
    end)
end

--===========================================================================
-- [8] LOADING UI (5.5s + FPS 30 -> 9999)
--===========================================================================

local function showLoadingScreen(onComplete)
    for _, p in ipairs({ CoreGui, LocalPlayer:WaitForChild("PlayerGui") }) do
        local old = p:FindFirstChild("BEUS_Loading_v26")
        if old then old:Destroy() end
    end

    setFpsCap(Config.loading.fpsLock)
    logInfo("FPS locked to " .. Config.loading.fpsLock .. " during loading.")

    local gui = Instance.new("ScreenGui")
    gui.Name = "BEUS_Loading_v26"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 1001
    gui.Parent = getGuiParent()

    local vp = getViewport()
    local baseW, baseH = 340, 136
    local scale = math.clamp(math.min((vp.X - 28) / baseW, (vp.Y - 28) / baseH), 0.55, 1.05)

    local center = Instance.new("Frame")
    center.AnchorPoint = Vector2.new(0.5, 0.5)
    center.Position = UDim2.new(0.5, 0, 0.5, 0)
    center.Size = UDim2.new(0, baseW, 0, baseH)
    center.BackgroundTransparency = 1
    center.Parent = gui
    local cScale = Instance.new("UIScale")
    cScale.Scale = scale
    cScale.Parent = center

    local panel, pStroke = createGlassPanel(center, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), 18,
        Color3.fromRGB(38, 40, 50), Color3.fromRGB(22, 24, 32), 0.10, 0.22)
    panel.BackgroundTransparency = 1

    local spinWrap = Instance.new("Frame")
    spinWrap.Size = UDim2.new(0, 44, 0, 44)
    spinWrap.Position = UDim2.new(0, 20, 0.5, -22)
    spinWrap.BackgroundTransparency = 1
    spinWrap.Parent = panel

    local ring = Instance.new("Frame")
    ring.Size = UDim2.new(1, 0, 1, 0)
    ring.BackgroundTransparency = 1
    ring.Parent = spinWrap
    makeStroke(Config.theme.accent, 2, 0.72).Parent = ring
    makeCorner(22).Parent = ring

    local arc = Instance.new("Frame")
    arc.Size = UDim2.new(0, 44, 0, 10)
    arc.Position = UDim2.new(0, 0, 0, 0)
    arc.BackgroundColor3 = Config.theme.accent
    arc.BackgroundTransparency = 0.12
    arc.BorderSizePixel = 0
    arc.Parent = spinWrap
    makeCorner(5).Parent = arc

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 8, 0, 8)
    dot.Position = UDim2.new(0.5, -4, 0.5, -4)
    dot.BackgroundColor3 = Config.theme.accent2
    dot.BorderSizePixel = 0
    dot.Parent = spinWrap
    makeCorner(4).Parent = dot

    task.spawn(function()
        while spinWrap.Parent do
            spinWrap.Rotation = (spinWrap.Rotation + 5) % 360
            task.wait(0.016)
        end
    end)

    makeLabel(panel, UDim2.new(0, 80, 0, 22), UDim2.new(1, -96, 0, 20), "Loading Script...",
        { size = 14, font = Enum.Font.GothamBold, color = Config.theme.textPrimary })
    local stageLbl = makeLabel(panel, UDim2.new(0, 80, 0, 44), UDim2.new(1, -96, 0, 16),
        "Preparing environment",
        { size = 10, font = Enum.Font.GothamMedium, color = Config.theme.textSecondary })
    local pctLbl = makeLabel(panel, UDim2.new(0, 80, 0, 62), UDim2.new(1, -96, 0, 14),
        "0%",
        { size = 10, font = Enum.Font.GothamBold, color = Config.theme.accent })

    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(1, -32, 0, 6)
    barBg.Position = UDim2.new(0, 16, 1, -20)
    barBg.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    barBg.BackgroundTransparency = 0.82
    barBg.BorderSizePixel = 0
    barBg.Parent = panel
    makeCorner(3).Parent = barBg

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(0, 0, 1, 0)
    barFill.BackgroundColor3 = Config.theme.accent
    barFill.BorderSizePixel = 0
    barFill.Parent = barBg
    makeCorner(3).Parent = barFill
    makeGradient(Config.theme.accent2, Config.theme.accentDeep, 0).Parent = barFill

    tween(panel, { BackgroundTransparency = 0 }, 0.20):Play()
    tween(pStroke, { Transparency = 0.7 }, 0.20):Play()

    local stages = {
        { 0.00, "Preparing environment" },
        { 0.22, "Verifying license integrity" },
        { 0.48, "Synchronizing route payload" },
        { 0.74, "Finalizing secure session" },
        { 0.92, "Launching script" },
    }

    local duration = Config.loading.duration
    local startTime = tick()

    task.spawn(function()
        local elapsed = 0
        while elapsed < duration do
            task.wait(0.05)
            elapsed = tick() - startTime
            local ratio = math.clamp(elapsed / duration, 0, 1)
            barFill.Size = UDim2.new(ratio, 0, 1, 0)
            pctLbl.Text = string.format("%d%%", math.floor(ratio * 100))
            for i = #stages, 1, -1 do
                if ratio >= stages[i][1] then
                    stageLbl.Text = stages[i][2]
                    break
                end
            end
        end

        barFill.Size = UDim2.new(1, 0, 1, 0)
        pctLbl.Text = "100%"
        stageLbl.Text = "Ready"
        task.wait(0.22)

        setFpsCap(Config.loading.fpsMax)
        logInfo("FPS cap restored to maximum (" .. Config.loading.fpsMax .. ").")

        tween(panel, { BackgroundTransparency = 1 }, 0.20):Play()
        tween(pStroke, { Transparency = 1 }, 0.20):Play()
        for _, d in ipairs(panel:GetDescendants()) do
            if d:IsA("TextLabel") then
                tween(d, { TextTransparency = 1 }, 0.18):Play()
            elseif d:IsA("Frame") and d.BackgroundTransparency < 1 then
                tween(d, { BackgroundTransparency = 1 }, 0.18):Play()
            end
        end
        task.wait(0.24)
        gui:Destroy()
        if onComplete then onComplete() end
    end)
end

--===========================================================================
-- [9] EXECUTION BADGE (Bottom-Right)
--===========================================================================

local function showExecutionBadge(route, tier)
    local gui = Instance.new("ScreenGui")
    gui.Name = "BEUS_Badge_v26"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 1002
    gui.Parent = getGuiParent()

    local win, st = createGlassPanel(gui, UDim2.new(1, -20, 1, -20), UDim2.new(0, 310, 0, 80), 16,
        Color3.fromRGB(36, 42, 48), Color3.fromRGB(22, 28, 32), 0.10, 0.22)
    win.AnchorPoint = Vector2.new(1, 1)
    win.BackgroundTransparency = 1
    win.Position = UDim2.new(1, 20, 1, 20)

    local iconBg = Instance.new("Frame")
    iconBg.Size = UDim2.new(0, 36, 0, 36)
    iconBg.Position = UDim2.new(0, 14, 0.5, -18)
    iconBg.BackgroundColor3 = Config.theme.success
    iconBg.BackgroundTransparency = 0.12
    iconBg.BorderSizePixel = 0
    iconBg.Parent = win
    makeCorner(18).Parent = iconBg

    local chk = Icons.check(18, Color3.fromRGB(255, 255, 255))
    chk.Position = UDim2.new(0.5, -9, 0.5, -9)
    chk.Parent = iconBg

    makeLabel(win, UDim2.new(0, 60, 0, 12), UDim2.new(1, -72, 0, 18),
        Config.brand.name .. " Loaded",
        { size = 12, font = Enum.Font.GothamBold, color = Config.theme.textPrimary })
    makeLabel(win, UDim2.new(0, 60, 0, 32), UDim2.new(1, -72, 0, 16),
        "Route: " .. route .. " • Tier: [" .. tier .. "]",
        { size = 10, font = Enum.Font.GothamMedium, color = Config.theme.textSecondary })
    makeLabel(win, UDim2.new(0, 60, 0, 50), UDim2.new(1, -72, 0, 14),
        "Secure session established",
        { size = 9, font = Enum.Font.GothamMedium, color = Config.theme.success })

    tween(win, { BackgroundTransparency = 0, Position = UDim2.new(1, -20, 1, -20) }, 0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out):Play()
    tween(st, { Transparency = 0.65 }, 0.26):Play()

    task.delay(4.2, function()
        tween(win, { BackgroundTransparency = 1, Position = UDim2.new(1, 20, 1, 20) }, 0.22):Play()
        tween(st, { Transparency = 1 }, 0.22):Play()
        for _, d in ipairs(win:GetDescendants()) do
            if d:IsA("TextLabel") then tween(d, { TextTransparency = 1 }, 0.20):Play() end
        end
        task.wait(0.24)
        gui:Destroy()
    end)
end

--===========================================================================
-- [10] MAIN LIQUID GLASS UI (820x520 Responsive Centered)
--===========================================================================

local function buildLiquidGlassUI(ctx)
    local gameInfo       = ctx.gameInfo
    local activeRoute    = ctx.activeRoute
    local keysys         = ctx.keysys
    local savedConfig    = ctx.savedConfig
    local onAuthenticate = ctx.onAuthenticate

    for _, p in ipairs({ CoreGui, LocalPlayer:WaitForChild("PlayerGui") }) do
        local old = p:FindFirstChild("BEUS_Hub_v26")
        if old then old:Destroy() end
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "BEUS_Hub_v26"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999
    gui.Parent = getGuiParent()

    local notify = createToastManager(gui)

    -- Centered Window Wrapper with UIScale
    local baseW, baseH = 820, 520
    local winWrap = Instance.new("Frame")
    winWrap.Name = "WindowWrapper"
    winWrap.AnchorPoint = Vector2.new(0.5, 0.5)
    winWrap.Position = UDim2.new(0.5, 0, 0.5, 0)
    winWrap.Size = UDim2.new(0, baseW, 0, baseH)
    winWrap.BackgroundTransparency = 1
    winWrap.Parent = gui

    local winScale = Instance.new("UIScale")
    winScale.Scale = 1
    winScale.Parent = winWrap

    local currentScale = 1
    local function updateScale()
        local vp = getViewport()
        local margin = 28
        local s = math.min((vp.X - margin) / baseW, (vp.Y - margin) / baseH)
        s = math.clamp(s, 0.48, 1.08)
        currentScale = s
        winScale.Scale = s
    end
    updateScale()
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)

    -- Shadow
    local shadow = Instance.new("Frame")
    shadow.Size = UDim2.new(1, 8, 1, 12)
    shadow.Position = UDim2.new(0, -4, 0, 6)
    shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    shadow.BackgroundTransparency = 0.58
    shadow.BorderSizePixel = 0
    shadow.Parent = winWrap
    makeCorner(22).Parent = shadow

    -- Window Glass
    local win, winStroke = createGlassPanel(winWrap, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), 18,
        Config.theme.glassDarkTop, Config.theme.glassDarkBottom, 0.12, 0.28)
    win.ClipsDescendants = true

    local sheen = Instance.new("Frame")
    sheen.Size = UDim2.new(1, -24, 0, 1)
    sheen.Position = UDim2.new(0, 12, 0, 1)
    sheen.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    sheen.BackgroundTransparency = 0.72
    sheen.BorderSizePixel = 0
    sheen.Parent = win

    -- Titlebar
    local titleBar = Instance.new("Frame")
    titleBar.Size = UDim2.new(1, 0, 0, 44)
    titleBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    titleBar.BackgroundTransparency = 0.94
    titleBar.BorderSizePixel = 0
    titleBar.Parent = win

    local lights = makeTrafficLights(titleBar, 16)
    makeLabel(titleBar, UDim2.new(0, 80, 0, 0), UDim2.new(1, -160, 1, 0),
        "Beus Hub — Authentication",
        { size = 12, font = Enum.Font.GothamMedium, color = Config.theme.textSecondary, align = Enum.TextXAlignment.Center })

    local tbDiv = Instance.new("Frame")
    tbDiv.Size = UDim2.new(1, 0, 0, 1)
    tbDiv.Position = UDim2.new(0, 0, 1, 0)
    tbDiv.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    tbDiv.BackgroundTransparency = 0.88
    tbDiv.BorderSizePixel = 0
    tbDiv.Parent = titleBar

    -- Body
    local body = Instance.new("Frame")
    body.Size = UDim2.new(1, 0, 1, -44)
    body.Position = UDim2.new(0, 0, 0, 44)
    body.BackgroundTransparency = 1
    body.Parent = win

    --================ SIDEBAR (230 x 476) ================
    local sidebar = Instance.new("Frame")
    sidebar.Size = UDim2.new(0, 230, 1, 0)
    sidebar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    sidebar.BackgroundTransparency = 0.93
    sidebar.BorderSizePixel = 0
    sidebar.Parent = body

    local sbDiv = Instance.new("Frame")
    sbDiv.Size = UDim2.new(0, 1, 1, 0)
    sbDiv.Position = UDim2.new(1, -1, 0, 0)
    sbDiv.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    sbDiv.BackgroundTransparency = 0.88
    sbDiv.BorderSizePixel = 0
    sbDiv.Parent = sidebar

    -- Search pill
    local searchPill = createGlassPanel(sidebar, UDim2.new(0, 14, 0, 14), UDim2.new(1, -28, 0, 32), 10,
        Color3.fromRGB(50, 52, 64), Color3.fromRGB(38, 40, 50), 0.15, 0.25)
    makeLabel(searchPill, UDim2.new(0, 12, 0, 0), UDim2.new(1, -20, 1, 0), "Search",
        { size = 11, color = Config.theme.textMuted })

    -- Brand card
    local brandCard = createGlassPanel(sidebar, UDim2.new(0, 14, 0, 56), UDim2.new(1, -28, 0, 62), 14,
        Color3.fromRGB(48, 56, 86), Color3.fromRGB(34, 40, 64), 0.12, 0.24)
    local avatar = Instance.new("Frame")
    avatar.Size = UDim2.new(0, 36, 0, 36)
    avatar.Position = UDim2.new(0, 10, 0.5, -18)
    avatar.BackgroundColor3 = Config.theme.accent
    avatar.BorderSizePixel = 0
    avatar.Parent = brandCard
    makeCorner(18).Parent = avatar
    makeGradient(Config.theme.accent2, Config.theme.accentDeep, 135).Parent = avatar
    local brandIcon = Icons.shield(20, Color3.fromRGB(255, 255, 255))
    brandIcon.Position = UDim2.new(0.5, -10, 0.5, -10)
    brandIcon.Parent = avatar

    makeLabel(brandCard, UDim2.new(0, 54, 0, 9), UDim2.new(1, -60, 0, 18),
        Config.brand.name,
        { size = 12, font = Enum.Font.GothamBold, color = Config.theme.textPrimary })
    makeLabel(brandCard, UDim2.new(0, 54, 0, 27), UDim2.new(1, -60, 0, 14),
        Config.brand.edition .. " • v" .. Config.brand.version,
        { size = 9, font = Enum.Font.GothamMedium, color = Config.theme.textSecondary })
    makeLabel(brandCard, UDim2.new(0, 54, 0, 42), UDim2.new(1, -60, 0, 12),
        "License Verification",
        { size = 9, font = Enum.Font.GothamMedium, color = Config.theme.accent })

    -- Nav items
    local navItems = {
        { label = "Overview",       icon = "shield",   active = false },
        { label = "Authentication", icon = "key",      active = true  },
        { label = "Routes",         icon = "terminal", active = false },
        { label = "Console",        icon = "globe",    active = false },
    }
    local navY = 132
    for i, item in ipairs(navItems) do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -20, 0, 34)
        row.Position = UDim2.new(0, 10, 0, navY + (i - 1) * 38)
        row.BackgroundColor3 = item.active and Config.theme.accent or Color3.fromRGB(255, 255, 255)
        row.BackgroundTransparency = item.active and 0.78 or 1
        row.BorderSizePixel = 0
        row.Parent = sidebar
        makeCorner(9).Parent = row

        if item.active then
            makeStroke(Config.theme.accent2, 1, 0.55).Parent = row
        end

        local ic
        local icColor = item.active and Config.theme.textPrimary or Config.theme.textSecondary
        if item.icon == "shield" then ic = Icons.shield(15, icColor)
        elseif item.icon == "key" then ic = Icons.key(15, icColor, Color3.fromRGB(30, 32, 40))
        elseif item.icon == "terminal" then ic = Icons.terminal(15, icColor)
        else ic = Icons.globe(15, icColor) end
        ic.Position = UDim2.new(0, 10, 0.5, -7.5)
        ic.Parent = row

        makeLabel(row, UDim2.new(0, 32, 0, 0), UDim2.new(1, -38, 1, 0), item.label,
            { size = 11, font = item.active and Enum.Font.GothamBold or Enum.Font.GothamMedium, color = icColor })
    end

    -- Environment card
    local envCard = createGlassPanel(sidebar, UDim2.new(0, 12, 1, -108), UDim2.new(1, -24, 0, 96), 14,
        Color3.fromRGB(40, 44, 54), Color3.fromRGB(28, 30, 40), 0.14, 0.26)
    local edot = Instance.new("Frame")
    edot.Size = UDim2.new(0, 8, 0, 8)
    edot.Position = UDim2.new(0, 12, 0, 14)
    edot.BackgroundColor3 = Config.theme.success
    edot.BorderSizePixel = 0
    edot.Parent = envCard
    makeCorner(4).Parent = edot
    makeLabel(envCard, UDim2.new(0, 26, 0, 8), UDim2.new(1, -34, 0, 16), "Environment Ready",
        { size = 10, font = Enum.Font.GothamBold, color = Config.theme.textPrimary })
    makeLabel(envCard, UDim2.new(0, 12, 0, 28), UDim2.new(1, -20, 0, 14),
        "Game: " .. gameInfo.name .. " — " .. gameInfo.server,
        { size = 9, font = Enum.Font.GothamMedium, color = Config.theme.textSecondary })
    makeLabel(envCard, UDim2.new(0, 12, 0, 46), UDim2.new(1, -20, 0, 14),
        "Platform: " .. (UserInputService.TouchEnabled and "Mobile" or "Desktop"),
        { size = 9, font = Enum.Font.GothamMedium, color = Config.theme.textMuted })
    makeLabel(envCard, UDim2.new(0, 12, 0, 64), UDim2.new(1, -20, 0, 14),
        "Executor: " .. getExecutorName(),
        { size = 9, font = Enum.Font.GothamMedium, color = Config.theme.textMuted })

    --================ MAIN PANE (590 x 476) ================
    local main = Instance.new("Frame")
    main.Size = UDim2.new(1, -230, 1, 0)
    main.Position = UDim2.new(0, 230, 0, 0)
    main.BackgroundTransparency = 1
    main.Parent = body

    -- Header
    makeLabel(main, UDim2.new(0, 26, 0, 14), UDim2.new(1, -52, 0, 26), "Authentication",
        { size = 21, font = Enum.Font.GothamBold, color = Config.theme.textPrimary })
    makeLabel(main, UDim2.new(0, 26, 0, 42), UDim2.new(1, -52, 0, 18),
        "Enter your license key to unlock the premium script payload.",
        { size = 11, font = Enum.Font.GothamMedium, color = Config.theme.textSecondary })

    -- Key Card: 538 x 126
    local keyCard = createGlassPanel(main, UDim2.new(0, 26, 0, 70), UDim2.new(1, -52, 0, 126), 14,
        Color3.fromRGB(46, 48, 60), Color3.fromRGB(32, 34, 44), 0.10, 0.24)

    makeLabel(keyCard, UDim2.new(0, 14, 0, 9), UDim2.new(1, -28, 0, 14), "LICENSE KEY",
        { size = 9, font = Enum.Font.GothamBold, color = Config.theme.textMuted })

    local inputWrap = Instance.new("Frame")
    inputWrap.Size = UDim2.new(1, -28, 0, 46)
    inputWrap.Position = UDim2.new(0, 14, 0, 26)
    inputWrap.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
    inputWrap.BackgroundTransparency = 0.12
    inputWrap.BorderSizePixel = 0
    inputWrap.Parent = keyCard
    makeCorner(11).Parent = inputWrap
    local inputStroke = makeStroke(Color3.fromRGB(255, 255, 255), 1, 0.78)
    inputStroke.Parent = inputWrap

    local keyIcon = Icons.key(20, Config.theme.accent, Color3.fromRGB(20, 22, 30))
    keyIcon.Position = UDim2.new(0, 12, 0.5, -10)
    keyIcon.Parent = inputWrap

    local input = Instance.new("TextBox")
    input.Size = UDim2.new(1, -116, 1, 0)
    input.Position = UDim2.new(0, 40, 0, 0)
    input.BackgroundTransparency = 1
    input.Text = ""
    input.PlaceholderText = "BEUS-XXXX-XXXX"
    input.PlaceholderColor3 = Config.theme.textMuted
    input.TextColor3 = Config.theme.textPrimary
    input.Font = Enum.Font.GothamMedium
    input.TextSize = 14
    input.TextXAlignment = Enum.TextXAlignment.Left
    input.ClearTextOnFocus = false
    input.Parent = inputWrap

    local eyeBtn = Instance.new("TextButton")
    eyeBtn.Size = UDim2.new(0, 30, 0, 30)
    eyeBtn.Position = UDim2.new(1, -66, 0.5, -15)
    eyeBtn.BackgroundTransparency = 1
    eyeBtn.Text = ""
    eyeBtn.Parent = inputWrap
    local eyeIcon = Icons.eye(17, Config.theme.textSecondary)
    eyeIcon.Position = UDim2.new(0.5, -8.5, 0.5, -8.5)
    eyeIcon.Parent = eyeBtn

    local copyBtn = Instance.new("TextButton")
    copyBtn.Size = UDim2.new(0, 30, 0, 30)
    copyBtn.Position = UDim2.new(1, -34, 0.5, -15)
    copyBtn.BackgroundTransparency = 1
    copyBtn.Text = ""
    copyBtn.Parent = inputWrap
    local copyIcon = Icons.copy(17, Config.theme.textSecondary)
    copyIcon.Position = UDim2.new(0.5, -8.5, 0.5, -8.5)
    copyIcon.Parent = copyBtn

    makeLabel(keyCard, UDim2.new(0, 14, 0, 78), UDim2.new(0.5, -18, 0, 14), "Format: BEUS-XXXX-XXXX",
        { size = 9, font = Enum.Font.GothamMedium, color = Config.theme.textMuted })
    local counter = makeLabel(keyCard, UDim2.new(0.5, 0, 0, 78), UDim2.new(0.5, -14, 0, 14), "0 / 14",
        { size = 9, font = Enum.Font.GothamBold, color = Config.theme.textMuted, align = Enum.TextXAlignment.Right })

    makeLabel(keyCard, UDim2.new(0, 14, 0, 98), UDim2.new(1, -28, 0, 14),
        savedConfig and ("Saved configuration restored from " .. Config.jsonFile) or "",
        { size = 9, font = Enum.Font.GothamMedium, color = Config.theme.success })

    -- Info Row: 263 + 12 + 263 = 538
    local routeCard = createGlassPanel(main, UDim2.new(0, 26, 0, 208), UDim2.new(0, 263, 0, 74), 13,
        Color3.fromRGB(44, 46, 58), Color3.fromRGB(30, 32, 42), 0.12, 0.24)
    local gameCard = createGlassPanel(main, UDim2.new(0, 301, 0, 208), UDim2.new(0, 263, 0, 74), 13,
        Color3.fromRGB(44, 46, 58), Color3.fromRGB(30, 32, 42), 0.12, 0.24)

    makeLabel(routeCard, UDim2.new(0, 12, 0, 7), UDim2.new(1, -24, 0, 12), "SCRIPT ROUTE",
        { size = 8, font = Enum.Font.GothamBold, color = Config.theme.textMuted })

    local routeLabel = makeLabel(routeCard, UDim2.new(0, 40, 0, 23), UDim2.new(1, -80, 0, 24), activeRoute,
        { size = 14, font = Enum.Font.GothamBold, color = Config.theme.textPrimary, align = Enum.TextXAlignment.Center })

    local prevRouteBtn = Instance.new("TextButton")
    prevRouteBtn.Size = UDim2.new(0, 24, 0, 24)
    prevRouteBtn.Position = UDim2.new(0, 10, 0, 24)
    prevRouteBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    prevRouteBtn.BackgroundTransparency = 0.88
    prevRouteBtn.Text = ""
    prevRouteBtn.Parent = routeCard
    makeCorner(7).Parent = prevRouteBtn
    local prevArrow = Icons.arrow(12, Config.theme.textPrimary, "left")
    prevArrow.Position = UDim2.new(0.5, -6, 0.5, -6)
    prevArrow.Parent = prevRouteBtn

    local nextRouteBtn = Instance.new("TextButton")
    nextRouteBtn.Size = UDim2.new(0, 24, 0, 24)
    nextRouteBtn.Position = UDim2.new(1, -34, 0, 24)
    nextRouteBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    nextRouteBtn.BackgroundTransparency = 0.88
    nextRouteBtn.Text = ""
    nextRouteBtn.Parent = routeCard
    makeCorner(7).Parent = nextRouteBtn
    local nextArrow = Icons.arrow(12, Config.theme.textPrimary, "right")
    nextArrow.Position = UDim2.new(0.5, -6, 0.5, -6)
    nextArrow.Parent = nextRouteBtn

    makeLabel(routeCard, UDim2.new(0, 12, 0, 52), UDim2.new(1, -24, 0, 12), "Click arrows to switch route",
        { size = 8, font = Enum.Font.GothamMedium, color = Config.theme.textMuted })

    local routeIndex = 1
    for i, r in ipairs(Config.routeOrder) do
        if r == activeRoute then routeIndex = i; break end
    end

    local function updateRouteDisplay()
        activeRoute = Config.routeOrder[routeIndex]
        routeLabel.Text = activeRoute
        tween(routeLabel, { TextTransparency = 0.4 }, 0.06):Play()
        task.delay(0.06, function()
            tween(routeLabel, { TextTransparency = 0 }, 0.12):Play()
        end)
    end

    prevRouteBtn.MouseButton1Click:Connect(function()
        routeIndex = routeIndex - 1
        if routeIndex < 1 then routeIndex = #Config.routeOrder end
        updateRouteDisplay()
    end)
    nextRouteBtn.MouseButton1Click:Connect(function()
        routeIndex = routeIndex + 1
        if routeIndex > #Config.routeOrder then routeIndex = 1 end
        updateRouteDisplay()
    end)

    -- Game card
    makeLabel(gameCard, UDim2.new(0, 12, 0, 7), UDim2.new(1, -24, 0, 12), "DETECTED GAME",
        { size = 8, font = Enum.Font.GothamBold, color = Config.theme.textMuted })
    local gdot = Instance.new("Frame")
    gdot.Size = UDim2.new(0, 8, 0, 8)
    gdot.Position = UDim2.new(0, 12, 0, 34)
    gdot.BackgroundColor3 = Config.theme.success
    gdot.BorderSizePixel = 0
    gdot.Parent = gameCard
    makeCorner(4).Parent = gdot
    makeLabel(gameCard, UDim2.new(0, 26, 0, 24), UDim2.new(1, -38, 0, 20), gameInfo.name,
        { size = 13, font = Enum.Font.GothamBold, color = Config.theme.textPrimary })
    makeLabel(gameCard, UDim2.new(0, 12, 0, 50), UDim2.new(1, -24, 0, 14), gameInfo.server .. " • Verified",
        { size = 9, font = Enum.Font.GothamMedium, color = Config.theme.success })

    -- Status line
    local statusLbl = makeLabel(main, UDim2.new(0, 26, 0, 290), UDim2.new(1, -52, 0, 18), "",
        { size = 10, font = Enum.Font.GothamMedium, color = Config.theme.textSecondary })

    -- Button Row with UIListLayout: 258 + 130 + 130 + 20 gap = 538
    local btnRow = Instance.new("Frame")
    btnRow.Size = UDim2.new(0, 538, 0, 46)
    btnRow.Position = UDim2.new(0, 26, 0, 320)
    btnRow.BackgroundTransparency = 1
    btnRow.Parent = main

    local btnLayout = Instance.new("UIListLayout")
    btnLayout.FillDirection = Enum.FillDirection.Horizontal
    btnLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
    btnLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    btnLayout.Padding = UDim.new(0, 10)
    btnLayout.SortOrder = Enum.SortOrder.LayoutOrder
    btnLayout.Parent = btnRow

    local primaryBtn, primaryLbl = createArtisticButton(btnRow, UDim2.new(0, 0, 0, 0), UDim2.new(0, 258, 0, 46), {
        text = "Authenticate & Launch",
        font = Enum.Font.GothamBold,
        textSize = 13,
        colorTop = Config.theme.accent,
        colorBottom = Config.theme.accentDeep,
        radius = 12,
        labelPos = UDim2.new(0, 38, 0, 0),
        labelSize = UDim2.new(1, -50, 1, 0),
    })
    primaryBtn.LayoutOrder = 1
    local spark = Icons.sparkle(16, Config.theme.textPrimary)
    spark.Position = UDim2.new(0, 16, 0.5, -8)
    spark.Parent = primaryBtn

    local getKeyBtn = createArtisticButton(btnRow, UDim2.new(0, 0, 0, 0), UDim2.new(0, 130, 0, 46), {
        text = "Get Key",
        font = Enum.Font.GothamBold,
        textSize = 12,
        colorTop = Color3.fromRGB(72, 74, 88),
        colorBottom = Color3.fromRGB(48, 50, 64),
        radius = 12,
    })
    getKeyBtn.LayoutOrder = 2

    local discordBtn = createArtisticButton(btnRow, UDim2.new(0, 0, 0, 0), UDim2.new(0, 130, 0, 46), {
        text = "Discord",
        font = Enum.Font.GothamBold,
        textSize = 12,
        colorTop = Config.theme.discord,
        colorBottom = Color3.fromRGB(58, 68, 190),
        radius = 12,
        labelPos = UDim2.new(0, 28, 0, 0),
        labelSize = UDim2.new(1, -36, 1, 0),
    })
    discordBtn.LayoutOrder = 3
    local dIcon = Icons.discord(16, Config.theme.textPrimary)
    dIcon.Position = UDim2.new(0, 12, 0.5, -8)
    dIcon.Parent = discordBtn

    -- Footer breadcrumb
    makeLabel(main, UDim2.new(1, -220, 1, -22), UDim2.new(0, 194, 0, 14),
        "Beus Hub  >  Authentication  >  v" .. Config.brand.version,
        { size = 9, font = Enum.Font.GothamMedium, color = Config.theme.textMuted, align = Enum.TextXAlignment.Right })

    --================ INPUT LOGIC (FIXED MASKING) ================
    local masked = false
    ctx._realKey = ""

    local function updateCounter()
        local len = #(ctx._realKey or "")
        counter.Text = len .. " / 14"
        if len == 0 then
            counter.TextColor3 = Config.theme.textMuted
        elseif (ctx._realKey or ""):match(Config.auth.keyFormat) then
            counter.TextColor3 = Config.theme.success
        else
            counter.TextColor3 = Config.theme.warning
        end
    end

    local function renderMask()
        if masked then
            input.Text = string.rep("•", #(ctx._realKey or ""))
        else
            input.Text = ctx._realKey or ""
        end
        updateCounter()
    end

    input.Focused:Connect(function()
        if masked then
            masked = false
            renderMask()
        end
        tween(inputStroke, { Color = Config.theme.accent, Transparency = 0.1 }, 0.14):Play()
    end)
    input.FocusLost:Connect(function()
        tween(inputStroke, { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.78 }, 0.14):Play()
    end)

    input:GetPropertyChangedSignal("Text"):Connect(function()
        if masked then return end
        ctx._realKey = input.Text or ""
        updateCounter()
    end)

    eyeBtn.MouseButton1Click:Connect(function()
        masked = not masked
        renderMask()
    end)

    local function tryPaste()
        local ok, clip = pcall(function()
            if getclipboard then return getclipboard() end
            return nil
        end)
        if ok and type(clip) == "string" and clip ~= "" then
            ctx._realKey = clip:gsub("^%s*(.-)%s*$", "%1")
            masked = false
            renderMask()
            notify("Clipboard", "Pasted key from clipboard.", "info")
        end
    end
    copyBtn.MouseButton1Click:Connect(tryPaste)

    -- Prefill from saved JSON or context
    if savedConfig and savedConfig.key then
        ctx._realKey = savedConfig.key
        if savedConfig.route then
            for i, r in ipairs(Config.routeOrder) do
                if r == savedConfig.route then
                    routeIndex = i
                    activeRoute = r
                    routeLabel.Text = r
                    break
                end
            end
        end
        renderMask()
    elseif ctx._prefillKey and ctx._prefillKey ~= "" then
        ctx._realKey = ctx._prefillKey
        renderMask()
    end

    local function shake(el)
        local base = el.Position
        for _ = 1, 3 do
            tween(el, { Position = base + UDim2.new(0, 7, 0, 0) }, 0.05):Play()
            task.wait(0.05)
            tween(el, { Position = base - UDim2.new(0, 7, 0, 0) }, 0.05):Play()
            task.wait(0.05)
        end
        tween(el, { Position = base }, 0.05):Play()
    end

    local submitting = false
    local function doSubmit()
        if submitting then return end
        submitting = true
        primaryLbl.Text = "Authenticating..."
        local rawKey = ctx._realKey or ""
        statusLbl.Text = "Verifying key with server..."
        statusLbl.TextColor3 = Config.theme.textSecondary
        task.wait(0.30)

        local res = keysys:validate(rawKey)
        if res.valid then
            statusLbl.Text = "Key accepted. Preparing " .. activeRoute .. "..."
            statusLbl.TextColor3 = Config.theme.success
            if res.tier == "Free" then
                saveFreeJson(rawKey, activeRoute)
            end
            task.wait(0.40)
            gui:Destroy()
            onAuthenticate(rawKey, res.tier, res.label, activeRoute)
        else
            keysys.uiAttempts = keysys.uiAttempts + 1
            if keysys.uiAttempts > Config.auth.maxUIAttempts then
                logWarn("UI key attempts exceeded. Kicking user.")
                LocalPlayer:Kick(string.format(
                    "[ Error ]\n\nToo many invalid key attempts (%d/%d).\nPlease obtain a valid key from our Discord server.",
                    keysys.uiAttempts, Config.auth.maxUIAttempts))
                return
            end
            local remaining = Config.auth.maxUIAttempts - keysys.uiAttempts
            statusLbl.Text = res.reason .. "  (" .. remaining .. " attempt(s) remaining)"
            statusLbl.TextColor3 = Config.theme.error
            primaryLbl.Text = "Authenticate & Launch"
            submitting = false
            shake(inputWrap)
            notify("Authentication Failed", res.reason, "error")
        end
    end

    primaryBtn.MouseButton1Click:Connect(doSubmit)
    input.FocusLost:Connect(function(enter) if enter then doSubmit() end end)

    getKeyBtn.MouseButton1Click:Connect(function()
        copyClipboard(Config.links.getKey)
        notify("Get Key", "Link copied to clipboard.", "success")
    end)
    discordBtn.MouseButton1Click:Connect(function()
        copyClipboard(Config.links.discord)
        notify("Discord", "Invite link copied to clipboard.", "discord")
    end)

    lights.Close.MouseButton1Click:Connect(function() gui:Destroy() end)

    local minimized = false
    lights.Minimize.MouseButton1Click:Connect(function()
        minimized = not minimized
        if minimized then
            tween(winWrap, { Size = UDim2.new(0, baseW, 0, 44) }, 0.20):Play()
            body.Visible = false
        else
            tween(winWrap, { Size = UDim2.new(0, baseW, 0, baseH) }, 0.20):Play()
            body.Visible = true
        end
    end)

    -- Dragging with scale compensation + clamp
    local dragging, dragStart, startPos = false, nil, nil
    local function startDrag(inputObj)
        if inputObj.UserInputType == Enum.UserInputType.MouseButton1
            or inputObj.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = inputObj.Position
            startPos = winWrap.Position
            inputObj.Changed:Connect(function()
                if inputObj.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end
    titleBar.InputBegan:Connect(startDrag)

    UserInputService.InputChanged:Connect(function(inputObj)
        if not dragging then return end
        if inputObj.UserInputType == Enum.UserInputType.MouseMovement
            or inputObj.UserInputType == Enum.UserInputType.Touch then
            local delta = (inputObj.Position - dragStart) / math.max(currentScale, 0.1)
            local newX = startPos.X.Offset + delta.X
            local newY = startPos.Y.Offset + delta.Y
            local vp = getViewport()
            local maxX = (vp.X / currentScale) * 0.35
            local maxY = (vp.Y / currentScale) * 0.35
            newX = math.clamp(newX, -maxX, maxX)
            newY = math.clamp(newY, -maxY, maxY)
            winWrap.Position = UDim2.new(0.5, newX, 0.5, newY)
        end
    end)

    -- Fade-in
    win.BackgroundTransparency = 1
    winStroke.Transparency = 1
    winWrap.Position = UDim2.new(0.5, 0, 0.5, 16)
    tween(win, { BackgroundTransparency = 0 }, 0.28):Play()
    tween(winStroke, { Transparency = 0.72 }, 0.28):Play()
    tween(winWrap, { Position = UDim2.new(0.5, 0, 0.5, 0) }, 0.30, Enum.EasingStyle.Back, Enum.EasingDirection.Out):Play()

    return gui
end

--===========================================================================
-- [11] WEBHOOK + EXECUTION
--===========================================================================

local function dispatchUserWebhook(key, tier, route, gameInfo)
    local now = os.date("%Y-%m-%d %H:%M:%S")
    local executor = getExecutorName()
    local rbxVer = getRobloxVersion()
    local hubTag = (tier == "Premium") and "[ Premium ]" or "[ Free ]"

    local fields = {
        { name = "Roblox Name",    value = "`" .. LocalPlayer.Name .. "`", inline = true },
        { name = "Key",            value = "`" .. tostring(key) .. "`", inline = true },
        { name = "Route",          value = "`" .. tostring(route) .. "`", inline = true },
        { name = "Time",           value = "`" .. now .. "`", inline = false },
        { name = "Executor",       value = "`" .. executor .. "`", inline = true },
        { name = "Game",           value = "`" .. gameInfo.name .. " — " .. gameInfo.server .. "`", inline = true },
        { name = "Roblox Version", value = "`" .. rbxVer .. "`", inline = false },
        { name = "Beus Hub",       value = "`" .. hubTag .. "`  (v" .. Config.brand.version .. ")", inline = false },
    }

    postDiscordWebhook(fields)
end

local function isPlaceholder(url)
    return not url or url == "" or url:find("YOUR_USER") ~= nil
end

local function executeRouteScript(route, tier)
    local url = Config.routes[route]
    if isPlaceholder(url) then
        logInfo("Demo Mode active for route [" .. route .. "] — configure Config.routes to load live payload.")
        showExecutionBadge(route, tier)
        return true
    end

    logInfo("Executing payload route: " .. route)
    local ok, err = pcall(function()
        loadstring(game:HttpGet(url))()
    end)
    if not ok then
        logWarn("Route load error: " .. tostring(err))
        LocalPlayer:Kick("[ Error ]\n\nFailed to load script payload.\nRoute: " .. route .. "\nDetails: " .. tostring(err))
        return false
    end
    return true
end

local function runVerificationChain(route, tier)
    showConsoleVerification(function()
        showLoadingScreen(function()
            executeRouteScript(route, tier)
        end)
    end)
end

--===========================================================================
-- [12] SEA DETECTION (Multi-layer)
--===========================================================================

local function detectSea(placeId)
    local BF = Config.bloxFruits
    if BF.seas[placeId] then
        return BF.seas[placeId]
    end

    -- Attribute check
    local okAttr, attr = pcall(function()
        return LocalPlayer:GetAttribute("Sea") or game:GetAttribute("Sea")
    end)
    if okAttr and attr then
        return "Sea " .. tostring(attr)
    end

    -- Workspace Map check
    local map = workspace:FindFirstChild("Map")
    if map then
        for _, v in ipairs(map:GetChildren()) do
            local n = v.Name:match("(%d+)")
            if n == "1" or n == "2" or n == "3" then
                return "Sea " .. n
            end
        end
    end
    for _, name in ipairs({"Map1", "Map2", "Map3", "Sea1", "Sea2", "Sea3"}) do
        if workspace:FindFirstChild(name) then
            local n = name:match("(%d+)")
            if n then return "Sea " .. n end
        end
    end

    -- PlayerGui text scan (Blox Fruits shows vX.X.X-Sea2 in UI)
    local okScan = pcall(function()
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        if pg then
            for _, d in ipairs(pg:GetDescendants()) do
                if d:IsA("TextLabel") and type(d.Text) == "string" then
                    local s = d.Text:match("Sea%s*(%d)")
                    if s and (s == "1" or s == "2" or s == "3") then
                        return true, "Sea " .. s
                    end
                end
            end
        end
    end)

    -- Fallback: keep clean text
    return "Main Sea"
end

--===========================================================================
-- [13] ENTRY POINT
--===========================================================================

if not game:IsLoaded() then game.Loaded:Wait() end

local BF      = Config.bloxFruits
local placeId = tonumber(game.PlaceId) or 0
local gameId  = tonumber(game.GameId)  or 0

logInfo(string.format("Diagnostic | Game: %s | PlaceId: %s | GameId: %s",
    tostring(game.Name), tostring(placeId), tostring(gameId)))

local gameInfo = nil
if gameId == BF.gameId then
    gameInfo = { name = "Blox Fruits", server = detectSea(placeId) }
elseif BF.seas[placeId] then
    gameInfo = { name = "Blox Fruits", server = BF.seas[placeId] }
end

if not gameInfo then
    LocalPlayer:Kick(string.format(
        "[ Game Not Supported ]\n\n" ..
        "This hub only supports Blox Fruits (Sea 1 / 2 / 3).\n" ..
        "Detected Game: %s\n" ..
        "PlaceId: %s | GameId: %s",
        tostring(game.Name), tostring(placeId), tostring(gameId)))
    return
end

logInfo("Game verified: " .. gameInfo.name .. " — " .. gameInfo.server)

-- Route check
local configKey = getgenv().key or getgenv().Key or getgenv().__BEUS_HUB_KEY
local isPremiumConfig = (type(configKey) == "string" and configKey ~= "")
local configRoute = getgenv().__BEUS_HUB_SCRIPT_ROUTE
local activeRoute

if configRoute and configRoute ~= "" then
    if not Config.routes[configRoute] then
        LocalPlayer:Kick(string.format(
            "[ Error Configuration ]\n\n" ..
            "Invalid script route: %s\n" ..
            "Available routes: truev2, mainfree, pvp, aimbot, kaitun\n\n" ..
            'Fix: getgenv().__BEUS_HUB_SCRIPT_ROUTE = "mainfree"',
            tostring(configRoute)))
        return
    end
    activeRoute = configRoute
else
    activeRoute = Config.defaultRoute
end

local keysys = KeySystem.new()

-- Premium Config Path
if isPremiumConfig then
    logInfo("Premium configuration detected — validating key...")
    local res = keysys:validate(configKey)
    if not res.valid then
        LocalPlayer:Kick(string.format(
            "[ Key Does Not Exist ]\n\n" ..
            "The key configured in getgenv().key is invalid.\n" ..
            "Reason: %s\n\n" ..
            'Update config: getgenv().key = "BEUS-PREM-0002"',
            tostring(res.reason)))
        return
    end

    logInfo("Authentication succeeded | Tier: " .. res.tier .. " | Route: " .. activeRoute)
    dispatchUserWebhook(configKey, res.tier, activeRoute, gameInfo)
    runVerificationChain(activeRoute, res.tier)
    return
end

-- Free Path (UI + JSON)
logInfo("Free user path active — loading Liquid Glass UI...")
local savedConfig = loadFreeJson()
if savedConfig then
    logInfo("Loaded cached free config from " .. Config.jsonFile)
end

buildLiquidGlassUI({
    gameInfo       = gameInfo,
    activeRoute    = activeRoute,
    keysys         = keysys,
    savedConfig    = savedConfig,
    onAuthenticate = function(validatedKey, tier, tierLabel, chosenRoute)
        logInfo("Authentication succeeded | Tier: " .. tier .. " | Route: " .. chosenRoute)
        dispatchUserWebhook(validatedKey, tier, chosenRoute, gameInfo)
        runVerificationChain(chosenRoute, tier)
    end,
})