-- ================================================
--          GLUTTONY HUB - Blox Fruits
--              Free Version | by You
-- ================================================

local FOLDER = "Gluttony Hub"
local HUB_NAME = "Gluttony Hub"
local VERSION = "v1.0"

-- Servicios
local Players         = game:GetService("Players")
local HttpService     = game:GetService("HttpService")
local TweenService    = game:GetService("TweenService")
local RunService      = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local LocalPlayer     = Players.LocalPlayer
local Mouse           = LocalPlayer:GetMouse()
local Camera          = workspace.CurrentCamera

-- Colores Azul / Negro
local C = {
    BG        = Color3.fromRGB(6, 8, 18),
    CARD      = Color3.fromRGB(8, 12, 28),
    HEADER    = Color3.fromRGB(5, 8, 20),
    ACCENT    = Color3.fromRGB(40, 100, 255),
    ACCENT2   = Color3.fromRGB(80, 160, 255),
    TEXT      = Color3.fromRGB(220, 230, 255),
    SUBTEXT   = Color3.fromRGB(120, 140, 200),
    SUCCESS   = Color3.fromRGB(60, 220, 140),
    ERROR     = Color3.fromRGB(255, 80, 100),
    WARNING   = Color3.fromRGB(255, 190, 60),
    TOGGLE_ON = Color3.fromRGB(40, 120, 255),
    TOGGLE_OFF= Color3.fromRGB(30, 35, 60),
}

-- ================================================
-- UTILIDADES
-- ================================================

local function Tween(obj, props, t, style, dir)
    style = style or Enum.EasingStyle.Quint
    dir   = dir   or Enum.EasingDirection.Out
    TweenService:Create(obj, TweenInfo.new(t, style, dir), props):Play()
end

local function Protect(gui)
    local env = (getgenv and getgenv()) or _G
    if env.HIDEUI then
        gui.Parent = env.HIDEUI
    elseif gethui then
        gui.Parent = gethui()
    elseif syn and syn.protect_gui then
        syn.protect_gui(gui)
        gui.Parent = game:GetService("CoreGui")
    else
        gui.Parent = game:GetService("CoreGui")
    end
end

local function New(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props) do
        if k ~= "Children" and k ~= "Parent" then
            pcall(function() inst[k] = v end)
        end
    end
    if props.Children then
        for _, c in ipairs(props.Children) do
            pcall(function() c.Parent = inst end)
        end
    end
    inst.Parent = props.Parent or parent
    return inst
end

local function CircleRipple(btn, mx, my)
    task.spawn(function()
        btn.ClipsDescendants = true
        local nx = mx - btn.AbsolutePosition.X
        local ny = my - btn.AbsolutePosition.Y
        local sz = math.max(btn.AbsoluteSize.X, btn.AbsoluteSize.Y) * 1.6
        local c = New("ImageLabel", {
            Name = "Ripple",
            Image = "rbxassetid://266543268",
            ImageColor3 = Color3.fromRGB(255, 255, 255),
            ImageTransparency = 0.82,
            BackgroundTransparency = 1,
            ZIndex = btn.ZIndex + 5,
            Size = UDim2.new(0, 0, 0, 0),
            Position = UDim2.new(0, nx, 0, ny),
        }, btn)
        Tween(c, { Size = UDim2.new(0, sz, 0, sz), Position = UDim2.new(0.5, -sz/2, 0.5, -sz/2) }, 0.45, Enum.EasingStyle.Quad)
        Tween(c, { ImageTransparency = 1 }, 0.45, Enum.EasingStyle.Linear)
        task.wait(0.46)
        c:Destroy()
    end)
end

local function Notify(title, msg, color)
    color = color or C.ACCENT
    -- Notificación simple en pantalla
    local SG = Instance.new("ScreenGui")
    SG.Name = "GH_Notif_" .. tostring(math.random(1e5))
    SG.ZIndexBehavior = Enum.ZIndexBehavior.Global
    SG.ResetOnSpawn = false
    Protect(SG)

    local box = New("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -16, 0, 60),
        Size = UDim2.new(0, 260, 0, 60),
        BackgroundColor3 = C.CARD,
        BackgroundTransparency = 0.1,
        BorderSizePixel = 0,
        ZIndex = 500,
        Parent = SG,
        Children = {
            New("UICorner", { CornerRadius = UDim.new(0, 10) }),
            New("UIStroke", { Color = color, Transparency = 0.3, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
        }
    })

    New("Frame", {
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 4, 1, 0),
        ZIndex = 501,
        Parent = box,
        Children = { New("UICorner", { CornerRadius = UDim.new(0, 4) }) }
    })

    New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 14, 0, 6),
        Size = UDim2.new(1, -18, 0, 20),
        Font = Enum.Font.GothamBold,
        Text = title,
        TextColor3 = color,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 501,
        Parent = box
    })

    New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 14, 0, 26),
        Size = UDim2.new(1, -18, 0, 28),
        Font = Enum.Font.Gotham,
        Text = msg,
        TextColor3 = C.TEXT,
        TextSize = 11,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 501,
        Parent = box
    })

    box.Position = UDim2.new(1, 280, 0, 60)
    Tween(box, { Position = UDim2.new(1, -16, 0, 60) }, 0.4, Enum.EasingStyle.Back)
    task.wait(3.5)
    Tween(box, { Position = UDim2.new(1, 280, 0, 60) }, 0.3, Enum.EasingStyle.Quint)
    task.wait(0.35)
    SG:Destroy()
end

-- ================================================
-- AUTO SERVER HOP (cada 30 minutos a server vacío)
-- ================================================

local ServerHopEnabled = true
local serverHopTimer   = 0
local SERVER_HOP_INTERVAL = 1800 -- 30 minutos en segundos

local function HopToLowPopServer()
    local placeId = game.PlaceId
    local ok, servers = pcall(function()
        return HttpService:JSONDecode(
            game:HttpGet("https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?sortOrder=Asc&limit=100")
        )
    end)
    if not ok or not servers or not servers.data then
        Notify("Server Hop", "No se encontraron servidores.", C.WARNING)
        return
    end

    local best = nil
    local bestCount = math.huge
    for _, s in ipairs(servers.data) do
        if s.playing and s.id ~= game.JobId then
            if s.playing < bestCount then
                bestCount = s.playing
                best = s
            end
        end
    end

    if best then
        Notify("Server Hop", "Moviendo a server con " .. bestCount .. " jugadores...", C.ACCENT)
        task.wait(1.5)
        TeleportService:TeleportToPlaceInstance(placeId, best.id, LocalPlayer)
    else
        Notify("Server Hop", "No hay servidores disponibles.", C.WARNING)
    end
end

-- ================================================
-- ESTADO DE FEATURES
-- ================================================

local Features = {
    AutoFarm  = false,
    Fly       = false,
    ESP       = false,
    NoClip    = false,
    ServerHop = true,
}

-- ================================================
-- LÓGICA DE FEATURES
-- ================================================

-- AUTO FARM
local autoFarmConn
local function StartAutoFarm()
    if autoFarmConn then autoFarmConn:Disconnect() end
    autoFarmConn = RunService.Heartbeat:Connect(function()
        if not Features.AutoFarm then
            autoFarmConn:Disconnect()
            return
        end
        local char = LocalPlayer.Character
        if not char then return end
        -- Busca el enemigo más cercano y ataca
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local closest, dist = nil, 60
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Model") and obj ~= char then
                local hum = obj:FindFirstChildOfClass("Humanoid")
                local r   = obj:FindFirstChild("HumanoidRootPart")
                if hum and r and hum.Health > 0 then
                    -- Filtra jugadores
                    local isPlayer = false
                    for _, p in ipairs(Players:GetPlayers()) do
                        if p.Character == obj then isPlayer = true break end
                    end
                    if not isPlayer then
                        local d = (root.Position - r.Position).Magnitude
                        if d < dist then closest = r dist = d end
                    end
                end
            end
        end
        if closest then
            root.CFrame = CFrame.new(closest.Position + Vector3.new(0, 2, -4), closest.Position)
            -- Click del mouse para atacar
            local tool = char:FindFirstChildOfClass("Tool")
            if tool and tool:FindFirstChild("Handle") then
                local args = { [1] = closest.Position }
                pcall(function()
                    tool:FindFirstChildOfClass("RemoteEvent") and
                    tool:FindFirstChildOfClass("RemoteEvent"):FireServer(unpack(args))
                end)
            end
        end
    end)
end

-- FLY
local flyConn, flyBody
local function StartFly()
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    flyBody = Instance.new("BodyVelocity")
    flyBody.Velocity = Vector3.zero
    flyBody.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    flyBody.Parent = root

    local SPEED = 60
    flyConn = RunService.Heartbeat:Connect(function()
        if not Features.Fly then
            if flyBody then flyBody:Destroy() flyBody = nil end
            flyConn:Disconnect()
            return
        end
        local camCF = Camera.CFrame
        local vel   = Vector3.zero
        if UserInputService.IsKeyDown and UserInputService:IsKeyDown(Enum.KeyCode.W) then vel = vel + camCF.LookVector end
        if UserInputService.IsKeyDown and UserInputService:IsKeyDown(Enum.KeyCode.S) then vel = vel - camCF.LookVector end
        if UserInputService.IsKeyDown and UserInputService:IsKeyDown(Enum.KeyCode.A) then vel = vel - camCF.RightVector end
        if UserInputService.IsKeyDown and UserInputService:IsKeyDown(Enum.KeyCode.D) then vel = vel + camCF.RightVector end
        if UserInputService.IsKeyDown and UserInputService:IsKeyDown(Enum.KeyCode.Space) then vel = vel + Vector3.new(0,1,0) end
        if UserInputService.IsKeyDown and UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then vel = vel - Vector3.new(0,1,0) end
        if flyBody then flyBody.Velocity = vel * SPEED end
    end)
end
local UserInputService = game:GetService("UserInputService")

-- ESP
local espHighlights = {}
local espConn
local function UpdateESP()
    -- Limpiar anteriores
    for _, h in pairs(espHighlights) do pcall(function() h:Destroy() end) end
    espHighlights = {}
    if not Features.ESP then return end

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local h = Instance.new("Highlight")
            h.Adornee = p.Character
            h.FillColor = C.ACCENT
            h.OutlineColor = C.ACCENT2
            h.FillTransparency = 0.5
            h.OutlineTransparency = 0
            h.Parent = p.Character
            table.insert(espHighlights, h)
        end
    end
end

local function StartESP()
    if espConn then espConn:Disconnect() end
    espConn = RunService.Heartbeat:Connect(function()
        if not Features.ESP then
            for _, h in pairs(espHighlights) do pcall(function() h:Destroy() end) end
            espHighlights = {}
            espConn:Disconnect()
            return
        end
        UpdateESP()
    end)
end

-- NOCLIP
local noclipConn
local function StartNoClip()
    if noclipConn then noclipConn:Disconnect() end
    noclipConn = RunService.Stepped:Connect(function()
        if not Features.NoClip then
            noclipConn:Disconnect()
            return
        end
        local char = LocalPlayer.Character
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then
                    p.CanCollide = false
                end
            end
        end
    end)
end

-- SERVER HOP TIMER
task.spawn(function()
    while true do
        task.wait(1)
        if Features.ServerHop then
            serverHopTimer = serverHopTimer + 1
            if serverHopTimer >= SERVER_HOP_INTERVAL then
                serverHopTimer = 0
                Notify("Server Hop", "30 minutos cumplidos. Buscando server vacío...", C.ACCENT)
                task.wait(2)
                HopToLowPopServer()
            end
        end
    end
end)

-- ================================================
-- UI PRINCIPAL
-- ================================================

local SG = Instance.new("ScreenGui")
SG.Name = "GluttonyHub_" .. tostring(math.random(1e6))
SG.ZIndexBehavior = Enum.ZIndexBehavior.Global
SG.ResetOnSpawn = false
SG.IgnoreGuiInset = true
Protect(SG)

local W, H = 480, 340

-- Fondo oscuro
local Backdrop = New("Frame", {
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BackgroundTransparency = 0.5,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 1, 0),
    ZIndex = 200,
    Parent = SG,
})

-- Tarjeta principal
local Card = New("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.new(0, W * 0.5, 0, H * 0.5),
    BackgroundColor3 = C.BG,
    BackgroundTransparency = 0.05,
    BorderSizePixel = 0,
    ZIndex = 201,
    ClipsDescendants = true,
    Parent = SG,
    Children = {
        New("UICorner", { CornerRadius = UDim.new(0, 14) }),
        New("UIStroke", {
            Color = C.ACCENT,
            Transparency = 0.4,
            Thickness = 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }),
    }
})

-- Brillo de fondo decorativo
New("Frame", {
    BackgroundColor3 = C.ACCENT,
    BackgroundTransparency = 0.90,
    BorderSizePixel = 0,
    Position = UDim2.new(0, -60, 0, -60),
    Size = UDim2.new(0, 220, 0, 220),
    ZIndex = 201,
    Parent = Card,
    Children = { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }
})
New("Frame", {
    BackgroundColor3 = Color3.fromRGB(20, 60, 180),
    BackgroundTransparency = 0.88,
    BorderSizePixel = 0,
    Position = UDim2.new(1, -100, 1, -100),
    Size = UDim2.new(0, 180, 0, 180),
    ZIndex = 201,
    Parent = Card,
    Children = { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }
})

-- Header
local Header = New("Frame", {
    BackgroundColor3 = C.HEADER,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 46),
    ZIndex = 202,
    Parent = Card,
    Children = {
        New("UICorner", { CornerRadius = UDim.new(0, 14) }),
        New("Frame", {
            BackgroundColor3 = C.HEADER,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.new(1, 0, 0.5, 0),
            ZIndex = 202
        }),
        New("UIStroke", {
            Color = C.ACCENT,
            Transparency = 0.6,
            Thickness = 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }),
    }
})

-- Ícono en header
New("ImageLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 14, 0.5, -9),
    Size = UDim2.new(0, 18, 0, 18),
    Image = "rbxassetid://7733992528",
    ImageColor3 = C.ACCENT2,
    ZIndex = 203,
    Parent = Header
})

-- Título
New("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 38, 0.5, -8),
    Size = UDim2.new(0, 200, 0, 16),
    Font = Enum.Font.FredokaOne,
    Text = HUB_NAME,
    TextColor3 = C.TEXT,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 203,
    Parent = Header
})

New("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 38, 0.5, 8),
    Size = UDim2.new(0, 200, 0, 12),
    Font = Enum.Font.Gotham,
    Text = "Blox Fruits • Free • " .. VERSION,
    TextColor3 = C.SUBTEXT,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 203,
    Parent = Header
})

-- Botón cerrar
local CloseBtn = New("ImageButton", {
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -14, 0.5, 0),
    Size = UDim2.new(0, 18, 0, 18),
    Image = "rbxassetid://7072725342",
    ImageColor3 = Color3.fromRGB(180, 80, 80),
    ZIndex = 203,
    Parent = Header
})

-- ================================================
-- ÁREA DE TOGGLES
-- ================================================

local ScrollFrame = New("ScrollingFrame", {
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Position = UDim2.new(0, 0, 0, 50),
    Size = UDim2.new(1, 0, 1, -50),
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.ACCENT,
    ZIndex = 202,
    Parent = Card,
})

New("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = ScrollFrame,
})
New("UIPadding", {
    PaddingLeft = UDim.new(0, 14),
    PaddingRight = UDim.new(0, 14),
    PaddingTop = UDim.new(0, 12),
    PaddingBottom = UDim.new(0, 12),
    Parent = ScrollFrame,
})

-- Función para crear sección
local function SectionLabel(txt)
    New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 16),
        Font = Enum.Font.GothamBold,
        Text = "— " .. txt .. " —",
        TextColor3 = C.ACCENT,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 203,
        Parent = ScrollFrame,
    })
end

-- Función para crear toggle
local toggleStates = {}
local function MakeToggle(label, desc, key, callback)
    local row = New("Frame", {
        BackgroundColor3 = C.CARD,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 48),
        ZIndex = 202,
        Parent = ScrollFrame,
        Children = { New("UICorner", { CornerRadius = UDim.new(0, 8) }) }
    })

    New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 8),
        Size = UDim2.new(1, -70, 0, 16),
        Font = Enum.Font.GothamBold,
        Text = label,
        TextColor3 = C.TEXT,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 203,
        Parent = row
    })

    New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 26),
        Size = UDim2.new(1, -70, 0, 14),
        Font = Enum.Font.Gotham,
        Text = desc,
        TextColor3 = C.SUBTEXT,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 203,
        Parent = row
    })

    -- Pill toggle
    local pill = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.new(0, 44, 0, 22),
        BackgroundColor3 = C.TOGGLE_OFF,
        BorderSizePixel = 0,
        ZIndex = 203,
        Parent = row,
        Children = { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }
    })

    local circle = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 12, 0.5, 0),
        Size = UDim2.new(0, 16, 0, 16),
        BackgroundColor3 = Color3.fromRGB(180, 190, 220),
        BorderSizePixel = 0,
        ZIndex = 204,
        Parent = pill,
        Children = { New("UICorner", { CornerRadius = UDim.new(1, 0) }) }
    })

    local state = false
    toggleStates[key] = false

    local btn = New("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        Text = "",
        ZIndex = 205,
        Parent = row
    })

    btn.MouseButton1Click:Connect(function()
        state = not state
        toggleStates[key] = state
        Features[key] = state
        if state then
            Tween(pill, { BackgroundColor3 = C.TOGGLE_ON }, 0.2)
            Tween(circle, { Position = UDim2.new(1, -12, 0.5, 0) }, 0.2)
            Notify(label, "Activado ✓", C.SUCCESS)
        else
            Tween(pill, { BackgroundColor3 = C.TOGGLE_OFF }, 0.2)
            Tween(circle, { Position = UDim2.new(0, 12, 0.5, 0) }, 0.2)
            Notify(label, "Desactivado", C.SUBTEXT)
        end
        if callback then callback(state) end
        CircleRipple(row, Mouse.X, Mouse.Y)
    end)

    return row
end

-- Función para botón de acción
local function MakeActionBtn(label, desc, color, callback)
    local btn = New("TextButton", {
        BackgroundColor3 = color or C.ACCENT,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 40),
        Text = "",
        AutoButtonColor = false,
        ZIndex = 202,
        Parent = ScrollFrame,
        Children = {
            New("UICorner", { CornerRadius = UDim.new(0, 8) }),
            New("UIStroke", { Color = color or C.ACCENT, Transparency = 0.5, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
        }
    })

    New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 6),
        Size = UDim2.new(1, -24, 0, 16),
        Font = Enum.Font.GothamBold,
        Text = label,
        TextColor3 = C.TEXT,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 203,
        Parent = btn
    })

    New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 22),
        Size = UDim2.new(1, -24, 0, 12),
        Font = Enum.Font.Gotham,
        Text = desc,
        TextColor3 = C.SUBTEXT,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 203,
        Parent = btn
    })

    btn.MouseEnter:Connect(function() Tween(btn, { BackgroundTransparency = 0.1 }, 0.12) end)
    btn.MouseLeave:Connect(function() Tween(btn, { BackgroundTransparency = 0.3 }, 0.16) end)
    btn.MouseButton1Click:Connect(function()
        CircleRipple(btn, Mouse.X, Mouse.Y)
        if callback then callback() end
    end)
    return btn
end

-- ================================================
-- SECCIONES Y TOGGLES
-- ================================================

SectionLabel("⚔  COMBATE")

MakeToggle("Auto Farm", "Ataca automáticamente al enemigo más cercano", "AutoFarm", function(on)
    if on then
        StartAutoFarm()
    end
end)

SectionLabel("🌐  MOVIMIENTO")

MakeToggle("Fly", "Vuela libremente con WASD + Space", "Fly", function(on)
    if on then
        StartFly()
    else
        if flyBody then flyBody:Destroy() flyBody = nil end
    end
end)

MakeToggle("NoClip", "Atraviesa paredes y objetos", "NoClip", function(on)
    if on then
        StartNoClip()
    else
        local char = LocalPlayer.Character
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = true end
            end
        end
    end
end)

SectionLabel("👁  VISIÓN")

MakeToggle("ESP", "Resalta jugadores a través de paredes", "ESP", function(on)
    if on then
        StartESP()
    else
        for _, h in pairs(espHighlights) do pcall(function() h:Destroy() end) end
        espHighlights = {}
    end
end)

SectionLabel("🔁  SERVIDOR")

MakeToggle("Auto Server Hop", "Cambia de server cada 30 min al más vacío", "ServerHop", function(on)
    serverHopTimer = 0
end)

MakeActionBtn("Hop Ahora", "Busca el server con menos jugadores y te mueve", C.ACCENT, function()
    Notify("Server Hop", "Buscando servidor vacío...", C.ACCENT)
    task.wait(0.5)
    HopToLowPopServer()
end)

-- Timer visual
local timerLabel = New("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 16),
    Font = Enum.Font.Gotham,
    Text = "Próximo hop en: 30:00",
    TextColor3 = C.SUBTEXT,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Center,
    ZIndex = 203,
    Parent = ScrollFrame,
})

task.spawn(function()
    while true do
        task.wait(1)
        local remaining = SERVER_HOP_INTERVAL - serverHopTimer
        local m = math.floor(remaining / 60)
        local s = remaining % 60
        timerLabel.Text = string.format("Próximo hop en: %02d:%02d", m, s)
    end
end)

-- Ajustar canvas del scroll
task.wait(0.1)
local layout = ScrollFrame:FindFirstChildOfClass("UIListLayout")
if layout then
    ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 24)
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 24)
    end)
end

-- ================================================
-- ANIMACIÓN DE APERTURA
-- ================================================

Tween(Card, {
    Size = UDim2.new(0, W, 0, H),
    BackgroundTransparency = 0.05
}, 0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

-- Cerrar
CloseBtn.MouseEnter:Connect(function() Tween(CloseBtn, { ImageColor3 = Color3.fromRGB(255, 70, 70) }, 0.12) end)
CloseBtn.MouseLeave:Connect(function() Tween(CloseBtn, { ImageColor3 = Color3.fromRGB(180, 80, 80) }, 0.16) end)
CloseBtn.MouseButton1Click:Connect(function()
    Tween(Card, { Size = UDim2.new(0, W * 0.5, 0, H * 0.5), BackgroundTransparency = 1 }, 0.28, Enum.EasingStyle.Quint)
    Tween(Backdrop, { BackgroundTransparency = 1 }, 0.28)
    task.wait(0.32)
    SG:Destroy()
end)

-- Bienvenida
task.wait(0.5)
Notify("Gluttony Hub", "Cargado correctamente en Blox Fruits 🎮", C.SUCCESS)
