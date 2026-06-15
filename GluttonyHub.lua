-- ================================================
--          GLUTTONY HUB - Blox Fruits
--         Tercer Mar | Full Auto | v2.1
--           Personal Use | by jheremi
-- ================================================

-- ================================================
-- SERVICIOS
-- ================================================
local Players         = game:GetService("Players")
local HttpService     = game:GetService("HttpService")
local TweenService    = game:GetService("TweenService")
local RunService      = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local UserInputService= game:GetService("UserInputService")
local Marketplace     = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer  = Players.LocalPlayer
local Mouse        = LocalPlayer:GetMouse()
local Camera       = workspace.CurrentCamera

-- ================================================
-- COLORES
-- ================================================
local C = {
    BG         = Color3.fromRGB(4, 6, 16),
    CARD       = Color3.fromRGB(7, 10, 24),
    HEADER     = Color3.fromRGB(4, 6, 16),
    ACCENT     = Color3.fromRGB(40, 110, 255),
    ACCENT2    = Color3.fromRGB(90, 170, 255),
    ACCENT3    = Color3.fromRGB(120, 80, 255),
    TEXT       = Color3.fromRGB(220, 230, 255),
    SUBTEXT    = Color3.fromRGB(110, 130, 190),
    SUCCESS    = Color3.fromRGB(50, 220, 130),
    ERROR      = Color3.fromRGB(255, 70, 90),
    WARNING    = Color3.fromRGB(255, 185, 50),
    ON         = Color3.fromRGB(40, 120, 255),
    OFF        = Color3.fromRGB(25, 30, 55),
    SECTION    = Color3.fromRGB(20, 40, 90),
}

-- ================================================
-- ESTADO GLOBAL DE FEATURES
-- ================================================
local F = {
    AutoFarm       = false,
    AutoMastery    = false,
    AutoStats      = false,
    BringFruits    = false,
    AutoQuest      = false,
    AutoBoss       = false,

    Fly            = false,
    NoClip         = false,
    ESP            = false,
    AntiAFK        = false,
    ServerHop      = true,
    SpeedHack      = false,
}

-- Stats para auto distribuir
local StatConfig = {
    melee    = 0,
    defense  = 0,
    sword    = 0,
    gun      = 0,
    fruit    = 100, -- % para fruta por defecto
}

-- ================================================
-- UTILIDADES BASE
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
    elseif typeof(syn) == "table" and syn.protect_gui then
        syn.protect_gui(gui)
        gui.Parent = game:GetService("CoreGui")
    else
        pcall(function() gui.Parent = game:GetService("CoreGui") end)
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
            Image = "rbxassetid://266543268",
            ImageColor3 = Color3.fromRGB(255,255,255),
            ImageTransparency = 0.82,
            BackgroundTransparency = 1,
            ZIndex = btn.ZIndex + 5,
            Size = UDim2.new(0,0,0,0),
            Position = UDim2.new(0,nx,0,ny),
        }, btn)
        Tween(c,{Size=UDim2.new(0,sz,0,sz),Position=UDim2.new(0.5,-sz/2,0.5,-sz/2)},0.45,Enum.EasingStyle.Quad)
        Tween(c,{ImageTransparency=1},0.45,Enum.EasingStyle.Linear)
        task.wait(0.46)
        c:Destroy()
    end)
end

-- ================================================
-- SISTEMA DE NOTIFICACIONES
-- ================================================
local notifQueue = {}
local notifRunning = false

local function ShowNotif(title, msg, color)
    table.insert(notifQueue, {title=title, msg=msg, color=color or C.ACCENT})
    if notifRunning then return end
    notifRunning = true
    task.spawn(function()
        while #notifQueue > 0 do
            local n = table.remove(notifQueue, 1)
            local SG = Instance.new("ScreenGui")
            SG.Name = "GH_N_"..tostring(math.random(1e5))
            SG.ZIndexBehavior = Enum.ZIndexBehavior.Global
            SG.ResetOnSpawn = false
            Protect(SG)
            local box = New("Frame",{
                AnchorPoint=Vector2.new(1,0),
                Position=UDim2.new(1,280,0,70),
                Size=UDim2.new(0,270,0,64),
                BackgroundColor3=C.CARD,
                BackgroundTransparency=0.05,
                BorderSizePixel=0,
                ZIndex=600,
                Parent=SG,
                Children={
                    New("UICorner",{CornerRadius=UDim.new(0,10)}),
                    New("UIStroke",{Color=n.color,Transparency=0.25,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}),
                }
            })
            New("Frame",{BackgroundColor3=n.color,BorderSizePixel=0,Size=UDim2.new(0,4,1,0),ZIndex=601,Parent=box,Children={New("UICorner",{CornerRadius=UDim.new(0,4)})}})
            New("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,14,0,8),Size=UDim2.new(1,-18,0,18),Font=Enum.Font.GothamBold,Text=n.title,TextColor3=n.color,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=601,Parent=box})
            New("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,14,0,28),Size=UDim2.new(1,-18,0,28),Font=Enum.Font.Gotham,Text=n.msg,TextColor3=C.TEXT,TextSize=11,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=601,Parent=box})
            Tween(box,{Position=UDim2.new(1,-16,0,70)},0.4,Enum.EasingStyle.Back)
            task.wait(3.2)
            Tween(box,{Position=UDim2.new(1,280,0,70)},0.3,Enum.EasingStyle.Quint)
            task.wait(0.35)
            SG:Destroy()
            task.wait(0.2)
        end
        notifRunning = false
    end)
end

-- ================================================
-- HELPERS DE JUEGO
-- ================================================
local function GetChar()
    return LocalPlayer.Character
end

local function GetRoot()
    local c = GetChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function GetHum()
    local c = GetChar()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function TpTo(pos)
    local root = GetRoot()
    if root then
        root.CFrame = CFrame.new(pos)
    end
end

local function IsAlive()
    local hum = GetHum()
    return hum and hum.Health > 0
end

local function IsPlayer(model)
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character == model then return true end
    end
    return false
end

-- Obtener todos los enemigos cercanos
local function GetNearestEnemy(maxDist)
    maxDist = maxDist or 200
    local root = GetRoot()
    if not root then return nil end
    local best, bestDist = nil, maxDist
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj ~= GetChar() and not IsPlayer(obj) then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            local r   = obj:FindFirstChild("HumanoidRootPart")
            if hum and r and hum.Health > 0 then
                local d = (root.Position - r.Position).Magnitude
                if d < bestDist then
                    best = obj
                    bestDist = d
                end
            end
        end
    end
    return best, bestDist
end

-- Obtener frutas en el mapa
local function GetFruitsInMap()
    local fruits = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") or obj:IsA("Model") then
            local name = obj.Name:lower()
            if name:find("fruit") or name:find("fruta") or name:find("devil") then
                table.insert(fruits, obj)
            end
        end
    end
    return fruits
end

-- ================================================
-- LÓGICA DE FEATURES
-- ================================================

-- AUTO FARM (Tercer Mar optimizado)
local autoFarmConn
local farmStatus = "Inactivo"

local function StopAutoFarm()
    if autoFarmConn then autoFarmConn:Disconnect() autoFarmConn = nil end
    farmStatus = "Inactivo"
end

local function StartAutoFarm()
    StopAutoFarm()
    local lastAtk = 0
    autoFarmConn = RunService.Heartbeat:Connect(function()
        if not F.AutoFarm or not IsAlive() then return end
        local enemy, dist = GetNearestEnemy(150)
        if enemy then
            local r = enemy:FindFirstChild("HumanoidRootPart")
            if r then
                farmStatus = "Atacando: " .. enemy.Name
                -- Teleport cerca del enemigo
                local root = GetRoot()
                if root and dist > 8 then
                    root.CFrame = CFrame.new(r.Position + Vector3.new(0, 3, -5), r.Position)
                end
                -- Ataque con herramienta
                local now = tick()
                if now - lastAtk > 0.15 then
                    lastAtk = now
                    local char = GetChar()
                    if char then
                        local tool = char:FindFirstChildOfClass("Tool")
                        if tool then
                            -- Activar tool
                            pcall(function()
                                local remote = ReplicatedStorage:FindFirstChild("Remotes")
                                if remote then
                                    local atk = remote:FindFirstChild("CDmg") or remote:FindFirstChild("Dmg")
                                    if atk then atk:FireServer(r.Position) end
                                end
                            end)
                            -- Click simulado
                            pcall(function()
                                tool:Activate()
                            end)
                        end
                    end
                end
            end
        else
            farmStatus = "Buscando enemigo..."
        end
    end)
end

-- AUTO MASTERY
local masteryConn
local masteryStatus = "Inactivo"

local function StopAutoMastery()
    if masteryConn then masteryConn:Disconnect() masteryConn = nil end
    masteryStatus = "Inactivo"
end

local function StartAutoMastery()
    StopAutoMastery()
    local lastAtk = 0
    masteryConn = RunService.Heartbeat:Connect(function()
        if not F.AutoMastery or not IsAlive() then return end
        local enemy, dist = GetNearestEnemy(100)
        if enemy then
            local r = enemy:FindFirstChild("HumanoidRootPart")
            if r then
                masteryStatus = "Subiendo maestría..."
                local root = GetRoot()
                if root and dist > 6 then
                    root.CFrame = CFrame.new(r.Position + Vector3.new(0,3,-4), r.Position)
                end
                local now = tick()
                if now - lastAtk > 0.3 then
                    lastAtk = now
                    local char = GetChar()
                    if char then
                        pcall(function()
                            for _, tool in ipairs(char:GetChildren()) do
                                if tool:IsA("Tool") then
                                    tool:Activate()
                                end
                            end
                        end)
                    end
                end
            end
        else
            masteryStatus = "Buscando objetivo..."
        end
    end)
end

-- AUTO STATS
local function DoAutoStats()
    pcall(function()
        local statsRemote = ReplicatedStorage:FindFirstChild("Remotes")
        if statsRemote then
            local addStat = statsRemote:FindFirstChild("AddStat") or statsRemote:FindFirstChild("Stat")
            if addStat then
                local char = GetChar()
                if not char then return end
                local hum = GetHum()
                if not hum then return end
                -- Distribuir en fruta principalmente (Tercer Mar)
                addStat:FireServer("fruit")
                ShowNotif("Auto Stats", "Stats distribuidos en Fruta ✓", C.SUCCESS)
            end
        end
    end)
end

-- AUTO QUEST (Tercer Mar)
local questConn
local questStatus = "Inactivo"

-- NPCs de misiones del Tercer Mar con sus posiciones
local QuestNPCs = {
    {name="Arowe",        pos=Vector3.new(-4108, 196, 910)},
    {name="Hungry Man",   pos=Vector3.new(6217, 652, 1263)},
    {name="Sick Man",     pos=Vector3.new(210, 981, 680)},
    {name="Island Empress",pos=Vector3.new(-4500, 206, 3850)},
}

local function StopAutoQuest()
    if questConn then questConn:Disconnect() questConn = nil end
    questStatus = "Inactivo"
end

local function StartAutoQuest()
    StopAutoQuest()
    questConn = task.spawn(function()
        while F.AutoQuest do
            if not IsAlive() then task.wait(1) continue end
            -- Buscar NPC de quest más cercano
            local root = GetRoot()
            if root then
                local bestNPC, bestDist = nil, math.huge
                for _, npc in ipairs(QuestNPCs) do
                    local d = (root.Position - npc.pos).Magnitude
                    if d < bestDist then
                        bestNPC = npc
                        bestDist = d
                    end
                end
                if bestNPC then
                    questStatus = "Yendo a quest: "..bestNPC.name
                    -- Teleportar al NPC
                    TpTo(bestNPC.pos + Vector3.new(0, 3, 5))
                    task.wait(0.8)
                    -- Intentar aceptar la quest via remote
                    pcall(function()
                        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
                        if remotes then
                            local questRemote = remotes:FindFirstChild("StartQuest")
                                or remotes:FindFirstChild("Quest")
                                or remotes:FindFirstChild("AcceptQuest")
                            if questRemote then
                                questRemote:FireServer(bestNPC.name)
                                questStatus = "Quest aceptada: "..bestNPC.name
                            end
                        end
                        -- También buscar el NPC en workspace y hacer click
                        for _, obj in ipairs(workspace:GetDescendants()) do
                            if obj.Name == bestNPC.name or obj.Name:find(bestNPC.name) then
                                local prompt = obj:FindFirstChildOfClass("ProximityPrompt")
                                    or obj:FindFirstChild("ClickDetector", true)
                                if prompt then
                                    if prompt:IsA("ProximityPrompt") then
                                        fireproximityprompt(prompt)
                                    elseif prompt:IsA("ClickDetector") then
                                        fireclickdetector(prompt)
                                    end
                                end
                            end
                        end
                    end)
                    task.wait(1.5)
                    -- Completar la quest farmeando
                    questStatus = "Farmeando para quest..."
                    local farmTime = 0
                    while F.AutoQuest and farmTime < 120 do
                        task.wait(1)
                        farmTime = farmTime + 1
                        if not IsAlive() then break end
                        local enemy = GetNearestEnemy(150)
                        if enemy then
                            local r = enemy:FindFirstChild("HumanoidRootPart")
                            if r then
                                local rt = GetRoot()
                                if rt then
                                    rt.CFrame = CFrame.new(r.Position + Vector3.new(0,3,-5), r.Position)
                                end
                                local char = GetChar()
                                if char then
                                    pcall(function()
                                        for _, tool in ipairs(char:GetChildren()) do
                                            if tool:IsA("Tool") then tool:Activate() end
                                        end
                                    end)
                                end
                            end
                        end
                    end
                    -- Entregar quest
                    questStatus = "Entregando quest..."
                    TpTo(bestNPC.pos + Vector3.new(0, 3, 5))
                    task.wait(0.8)
                    pcall(function()
                        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
                        if remotes then
                            local deliver = remotes:FindFirstChild("FinishQuest")
                                or remotes:FindFirstChild("CompleteQuest")
                            if deliver then deliver:FireServer() end
                        end
                    end)
                    ShowNotif("Auto Quest","Quest completada ✓",C.SUCCESS)
                    task.wait(1)
                end
            end
            task.wait(0.5)
        end
        questStatus = "Inactivo"
    end)
end

-- AUTO BOSS (Tercer Mar)
local bossConn
local bossStatus = "Inactivo"

local Bosses = {
    {name="rip_indra",     pos=Vector3.new(-4108, 196, 910),  respawn=1800},
    {name="Kilo Admiral",  pos=Vector3.new(6217, 652, 1263),  respawn=900},
    {name="Longma",        pos=Vector3.new(210, 981, 680),    respawn=1200},
    {name="Golden Lion",   pos=Vector3.new(-895, 69, -4451),  respawn=1500},
    {name="Cake Queen",    pos=Vector3.new(7085, 56, -1991),  respawn=2400},
}

local function StopAutoBoss()
    if bossConn then task.cancel(bossConn) bossConn = nil end
    bossStatus = "Inactivo"
end

local function StartAutoBoss()
    StopAutoBoss()
    bossConn = task.spawn(function()
        while F.AutoBoss do
            if not IsAlive() then task.wait(1) continue end
            -- Buscar boss en workspace
            local foundBoss = false
            for _, boss in ipairs(Bosses) do
                local bossModel = workspace:FindFirstChild(boss.name)
                    or workspace.Enemies:FindFirstChild(boss.name)
                if bossModel then
                    local bossRoot = bossModel:FindFirstChild("HumanoidRootPart")
                    local bossHum  = bossModel:FindFirstChildOfClass("Humanoid")
                    if bossRoot and bossHum and bossHum.Health > 0 then
                        foundBoss = true
                        bossStatus = "Atacando boss: "..boss.name
                        -- Teleportar al boss
                        local root = GetRoot()
                        if root then
                            root.CFrame = CFrame.new(bossRoot.Position + Vector3.new(0,3,-6), bossRoot.Position)
                        end
                        -- Atacar
                        local char = GetChar()
                        if char then
                            pcall(function()
                                for _, tool in ipairs(char:GetChildren()) do
                                    if tool:IsA("Tool") then tool:Activate() end
                                end
                                local remotes = ReplicatedStorage:FindFirstChild("Remotes")
                                if remotes then
                                    local atk = remotes:FindFirstChild("CDmg") or remotes:FindFirstChild("Dmg")
                                    if atk then atk:FireServer(bossRoot.Position) end
                                end
                            end)
                        end
                        task.wait(0.1)
                        break
                    end
                end
            end
            if not foundBoss then
                bossStatus = "Buscando boss..."
                -- Ir a la posición del primer boss a esperar
                local root = GetRoot()
                if root then
                    TpTo(Bosses[1].pos)
                end
                task.wait(5)
            end
            task.wait(0.05)
        end
        bossStatus = "Inactivo"
    end)
end

-- BRING FRUITS (atraer frutas)
local bringFruitConn
local function StopBringFruits()
    if bringFruitConn then bringFruitConn:Disconnect() bringFruitConn = nil end
end

local function StartBringFruits()
    StopBringFruits()
    bringFruitConn = RunService.Heartbeat:Connect(function()
        if not F.BringFruits then return end
        local root = GetRoot()
        if not root then return end
        local fruits = GetFruitsInMap()
        for _, fruit in ipairs(fruits) do
            pcall(function()
                if fruit:IsA("BasePart") then
                    fruit.CFrame = CFrame.new(root.Position + Vector3.new(math.random(-5,5), 1, math.random(-5,5)))
                elseif fruit:IsA("Model") then
                    local rp = fruit:FindFirstChild("Handle") or fruit.PrimaryPart
                    if rp then
                        fruit:SetPrimaryPartCFrame(CFrame.new(root.Position + Vector3.new(math.random(-5,5),1,math.random(-5,5))))
                    end
                end
            end)
        end
    end)
end

-- FLY
local flyConn, flyBV
local FLY_SPEED = 80

local function StopFly()
    if flyConn then flyConn:Disconnect() flyConn = nil end
    if flyBV then flyBV:Destroy() flyBV = nil end
    local char = GetChar()
    if char then
        local hum = GetHum()
        if hum then hum.PlatformStand = false end
    end
end

local function StartFly()
    StopFly()
    local char = GetChar()
    local root = GetRoot()
    if not char or not root then return end
    local hum = GetHum()
    if hum then hum.PlatformStand = true end
    flyBV = Instance.new("BodyVelocity")
    flyBV.Velocity = Vector3.zero
    flyBV.MaxForce = Vector3.new(1e5,1e5,1e5)
    flyBV.Parent = root
    flyConn = RunService.Heartbeat:Connect(function()
        if not F.Fly then StopFly() return end
        local camCF = Camera.CFrame
        local vel = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then vel = vel + camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then vel = vel - camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then vel = vel - camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then vel = vel + camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vel = vel + Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then vel = vel - Vector3.new(0,1,0) end
        if flyBV then flyBV.Velocity = vel * FLY_SPEED end
    end)
end

-- NOCLIP
local noclipConn
local function StopNoClip()
    if noclipConn then noclipConn:Disconnect() noclipConn = nil end
    local char = GetChar()
    if char then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = true end
        end
    end
end

local function StartNoClip()
    StopNoClip()
    noclipConn = RunService.Stepped:Connect(function()
        if not F.NoClip then StopNoClip() return end
        local char = GetChar()
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end
    end)
end

-- SPEED HACK
local originalSpeed = 16
local function SetSpeed(on)
    local hum = GetHum()
    if not hum then return end
    if on then
        originalSpeed = hum.WalkSpeed
        hum.WalkSpeed = 50
        hum.JumpPower = 80
    else
        hum.WalkSpeed = originalSpeed
        hum.JumpPower = 50
    end
end

-- ESP
local espHighlights = {}
local espConn
local function StopESP()
    if espConn then espConn:Disconnect() espConn = nil end
    for _, h in pairs(espHighlights) do pcall(function() h:Destroy() end) end
    espHighlights = {}
end

local function StartESP()
    StopESP()
    espConn = RunService.Heartbeat:Connect(function()
        if not F.ESP then StopESP() return end
        -- Limpiar highlights de jugadores que salieron
        for p, h in pairs(espHighlights) do
            if not p.Character then
                pcall(function() h:Destroy() end)
                espHighlights[p] = nil
            end
        end
        -- Añadir highlights nuevos
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and not espHighlights[p] then
                local h = Instance.new("Highlight")
                h.Adornee = p.Character
                h.FillColor = C.ACCENT
                h.OutlineColor = C.ACCENT2
                h.FillTransparency = 0.5
                h.OutlineTransparency = 0
                h.Parent = p.Character
                espHighlights[p] = h
            end
        end
    end)
end

-- ANTI AFK
local antiAFKConn
local function StopAntiAFK()
    if antiAFKConn then antiAFKConn:Disconnect() antiAFKConn = nil end
end

local function StartAntiAFK()
    StopAntiAFK()
    local vrs = LocalPlayer:FindFirstChild("PlayerScripts")
    -- Desactivar el kick de AFK de Roblox
    pcall(function()
        local afkModule = LocalPlayer.PlayerScripts:FindFirstChild("AFK")
        if afkModule then afkModule:Destroy() end
    end)
    antiAFKConn = task.spawn(function()
        while F.AntiAFK do
            task.wait(60)
            if F.AntiAFK then
                -- Simular actividad
                local root = GetRoot()
                if root then
                    local orig = root.CFrame
                    root.CFrame = orig * CFrame.new(0,0,0.1)
                    task.wait(0.1)
                    root.CFrame = orig
                end
                -- Resetear idle timer de Roblox
                pcall(function()
                    local idle = LocalPlayer:FindFirstChild("Idle")
                    if idle then idle.Value = 0 end
                end)
            end
        end
    end)
end

-- SERVER HOP
local serverHopTimer = 0
local SERVER_HOP_INTERVAL = 1800

local function HopToLowPopServer()
    local placeId = game.PlaceId
    local ok, servers = pcall(function()
        return HttpService:JSONDecode(
            game:HttpGet("https://games.roblox.com/v1/games/"..placeId.."/servers/Public?sortOrder=Asc&limit=100")
        )
    end)
    if not ok or not servers or not servers.data then
        ShowNotif("Server Hop", "No se encontraron servidores.", C.WARNING)
        return
    end
    local best, bestCount = nil, math.huge
    for _, s in ipairs(servers.data) do
        if s.playing and s.id ~= game.JobId and s.playing < bestCount then
            bestCount = s.playing
            best = s
        end
    end
    if best then
        ShowNotif("Server Hop", "Moviendo a server con "..bestCount.." jugadores...", C.ACCENT)
        task.wait(1.5)
        TeleportService:TeleportToPlaceInstance(placeId, best.id, LocalPlayer)
    else
        ShowNotif("Server Hop", "No hay servidores disponibles.", C.WARNING)
    end
end

task.spawn(function()
    while true do
        task.wait(1)
        if F.ServerHop then
            serverHopTimer = serverHopTimer + 1
            if serverHopTimer >= SERVER_HOP_INTERVAL then
                serverHopTimer = 0
                ShowNotif("Server Hop", "30 minutos. Buscando server vacío...", C.ACCENT)
                task.wait(2)
                HopToLowPopServer()
            end
        end
    end
end)

-- TELEPORTS TERCER MAR
local Locations = {
    ["Hydra Island"]     = Vector3.new(-4108, 195, 910),
    ["Floating Turtle"]  = Vector3.new(6217, 651, 1263),
    ["Great Tree"]       = Vector3.new(210, 980, 680),
    ["Haunted Castle"]   = Vector3.new(-895, 68, -4451),
    ["Sea of Treats"]    = Vector3.new(7085, 55, -1991),
    ["Candy Island"]     = Vector3.new(7720, 54, -2367),
    ["Castle on the Sea"]= Vector3.new(-4500, 205, 3850),
}

-- ================================================
-- UI PRINCIPAL
-- ================================================
local SG = Instance.new("ScreenGui")
SG.Name = "GluttonyHub_"..tostring(math.random(1e6))
SG.ZIndexBehavior = Enum.ZIndexBehavior.Global
SG.ResetOnSpawn = false
SG.IgnoreGuiInset = true
Protect(SG)

local W, H = 500, 420

local Backdrop = New("Frame",{
    BackgroundColor3=Color3.fromRGB(0,0,0),
    BackgroundTransparency=0.45,
    BorderSizePixel=0,
    Size=UDim2.new(1,0,1,0),
    ZIndex=200,
    Parent=SG,
})

local Card = New("Frame",{
    AnchorPoint=Vector2.new(0.5,0.5),
    Position=UDim2.new(0.5,0,0.5,0),
    Size=UDim2.new(0,W*0.4,0,H*0.4),
    BackgroundColor3=C.BG,
    BackgroundTransparency=0.03,
    BorderSizePixel=0,
    ZIndex=201,
    ClipsDescendants=true,
    Parent=SG,
    Children={
        New("UICorner",{CornerRadius=UDim.new(0,16)}),
        New("UIStroke",{Color=C.ACCENT,Transparency=0.35,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}),
    }
})

-- Brillos decorativos
New("Frame",{BackgroundColor3=C.ACCENT,BackgroundTransparency=0.88,BorderSizePixel=0,Position=UDim2.new(0,-70,0,-70),Size=UDim2.new(0,240,0,240),ZIndex=201,Parent=Card,Children={New("UICorner",{CornerRadius=UDim.new(1,0)})}})
New("Frame",{BackgroundColor3=C.ACCENT3,BackgroundTransparency=0.88,BorderSizePixel=0,Position=UDim2.new(1,-110,1,-110),Size=UDim2.new(0,200,0,200),ZIndex=201,Parent=Card,Children={New("UICorner",{CornerRadius=UDim.new(1,0)})}})

-- HEADER
local Header = New("Frame",{
    BackgroundColor3=C.HEADER,
    BorderSizePixel=0,
    Size=UDim2.new(1,0,0,50),
    ZIndex=202,
    Parent=Card,
    Children={
        New("UICorner",{CornerRadius=UDim.new(0,16)}),
        New("Frame",{BackgroundColor3=C.HEADER,BorderSizePixel=0,Position=UDim2.new(0,0,0.5,0),Size=UDim2.new(1,0,0.5,0),ZIndex=202}),
        New("UIStroke",{Color=C.ACCENT,Transparency=0.55,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}),
    }
})

New("ImageLabel",{BackgroundTransparency=1,Position=UDim2.new(0,14,0.5,-10),Size=UDim2.new(0,20,0,20),Image="rbxassetid://7733992528",ImageColor3=C.ACCENT2,ZIndex=203,Parent=Header})
New("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,42,0,8),Size=UDim2.new(0,220,0,18),Font=Enum.Font.FredokaOne,Text="Gluttony Hub",TextColor3=C.TEXT,TextSize=17,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=203,Parent=Header})
New("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,42,0,27),Size=UDim2.new(0,220,0,14),Font=Enum.Font.Gotham,Text="Blox Fruits • Tercer Mar • v2.1",TextColor3=C.SUBTEXT,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=203,Parent=Header})

local CloseBtn = New("ImageButton",{
    BackgroundTransparency=1,AnchorPoint=Vector2.new(1,0.5),
    Position=UDim2.new(1,-14,0.5,0),Size=UDim2.new(0,18,0,18),
    Image="rbxassetid://7072725342",ImageColor3=Color3.fromRGB(180,80,80),ZIndex=203,Parent=Header
})

-- TABS
local tabNames = {"Farm","Movimiento","Visual","Servidor","Teleport"}
local tabButtons = {}
local tabContents = {}
local activeTab = 1

local TabBar = New("Frame",{
    BackgroundColor3=C.HEADER,
    BorderSizePixel=0,
    Position=UDim2.new(0,0,0,50),
    Size=UDim2.new(1,0,0,34),
    ZIndex=202,
    Parent=Card,
    Children={New("UIStroke",{Color=C.ACCENT,Transparency=0.7,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})}
})

local tabW = W / #tabNames
for i, name in ipairs(tabNames) do
    local btn = New("TextButton",{
        BackgroundColor3= i==1 and C.ACCENT or Color3.fromRGB(0,0,0),
        BackgroundTransparency= i==1 and 0.6 or 1,
        BorderSizePixel=0,
        Position=UDim2.new(0,(i-1)*tabW,0,0),
        Size=UDim2.new(0,tabW,1,0),
        Font=Enum.Font.GothamBold,
        Text=name,
        TextColor3= i==1 and C.ACCENT2 or C.SUBTEXT,
        TextSize=10,
        ZIndex=203,
        Parent=TabBar,
        Children={New("UICorner",{CornerRadius=UDim.new(0,4)})}
    })
    tabButtons[i] = btn

    local content = New("ScrollingFrame",{
        BackgroundTransparency=1,
        BorderSizePixel=0,
        Position=UDim2.new(0,0,0,84),
        Size=UDim2.new(1,0,1,-84),
        CanvasSize=UDim2.new(0,0,0,0),
        ScrollBarThickness=3,
        ScrollBarImageColor3=C.ACCENT,
        Visible= i==1,
        ZIndex=202,
        Parent=Card,
    })
    New("UIListLayout",{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder,Parent=content})
    New("UIPadding",{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12),PaddingTop=UDim.new(0,10),PaddingBottom=UDim.new(0,10),Parent=content})
    tabContents[i] = content

    btn.MouseButton1Click:Connect(function()
        activeTab = i
        for j, b in ipairs(tabButtons) do
            Tween(b,{BackgroundTransparency= j==i and 0.6 or 1},0.15)
            b.TextColor3 = j==i and C.ACCENT2 or C.SUBTEXT
            b.BackgroundColor3 = j==i and C.ACCENT or Color3.fromRGB(0,0,0)
            tabContents[j].Visible = j==i
        end
        CircleRipple(btn, Mouse.X, Mouse.Y)
    end)
end

-- Canvas auto
local function UpdateCanvas(frame)
    local layout = frame:FindFirstChildOfClass("UIListLayout")
    if layout then
        frame.CanvasSize = UDim2.new(0,0,0,layout.AbsoluteContentSize.Y+20)
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            frame.CanvasSize = UDim2.new(0,0,0,layout.AbsoluteContentSize.Y+20)
        end)
    end
end

-- ================================================
-- COMPONENTES UI
-- ================================================
local function SectionLabel(parent, txt)
    New("Frame",{
        BackgroundColor3=C.SECTION,
        BackgroundTransparency=0.6,
        BorderSizePixel=0,
        Size=UDim2.new(1,0,0,20),
        ZIndex=203,
        Parent=parent,
        Children={
            New("UICorner",{CornerRadius=UDim.new(0,5)}),
            New("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,0,1,0),Position=UDim2.new(0,10,0,0),Font=Enum.Font.GothamBold,Text=txt,TextColor3=C.ACCENT2,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=204}),
        }
    })
end

local function MakeToggle(parent, label, desc, key, onToggle)
    local row = New("Frame",{
        BackgroundColor3=C.CARD,
        BackgroundTransparency=0.25,
        BorderSizePixel=0,
        Size=UDim2.new(1,0,0,52),
        ZIndex=203,
        Parent=parent,
        Children={New("UICorner",{CornerRadius=UDim.new(0,9)})}
    })

    -- Status dot
    local dot = New("Frame",{
        AnchorPoint=Vector2.new(0,0.5),
        Position=UDim2.new(0,12,0.5,0),
        Size=UDim2.new(0,7,0,7),
        BackgroundColor3=C.OFF,
        BorderSizePixel=0,
        ZIndex=204,
        Parent=row,
        Children={New("UICorner",{CornerRadius=UDim.new(1,0)})}
    })

    New("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,26,0,9),Size=UDim2.new(1,-75,0,16),Font=Enum.Font.GothamBold,Text=label,TextColor3=C.TEXT,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=204,Parent=row})
    New("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,26,0,27),Size=UDim2.new(1,-75,0,18),Font=Enum.Font.Gotham,Text=desc,TextColor3=C.SUBTEXT,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true,ZIndex=204,Parent=row})

    local pill = New("Frame",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-12,0.5,0),Size=UDim2.new(0,46,0,24),BackgroundColor3=C.OFF,BorderSizePixel=0,ZIndex=204,Parent=row,Children={New("UICorner",{CornerRadius=UDim.new(1,0)})}})
    local circle = New("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0,13,0.5,0),Size=UDim2.new(0,18,0,18),BackgroundColor3=Color3.fromRGB(160,180,220),BorderSizePixel=0,ZIndex=205,Parent=pill,Children={New("UICorner",{CornerRadius=UDim.new(1,0)})}})

    local state = false
    local btn = New("TextButton",{BackgroundTransparency=1,Size=UDim2.new(1,0,1,0),Text="",ZIndex=206,Parent=row})

    btn.MouseEnter:Connect(function() Tween(row,{BackgroundTransparency=0.1},0.12) end)
    btn.MouseLeave:Connect(function() Tween(row,{BackgroundTransparency=0.25},0.15) end)

    btn.MouseButton1Click:Connect(function()
        state = not state
        F[key] = state
        if state then
            Tween(pill,{BackgroundColor3=C.ON},0.18)
            Tween(circle,{Position=UDim2.new(1,-13,0.5,0)},0.18)
            Tween(dot,{BackgroundColor3=C.SUCCESS},0.18)
            ShowNotif(label,"Activado ✓",C.SUCCESS)
        else
            Tween(pill,{BackgroundColor3=C.OFF},0.18)
            Tween(circle,{Position=UDim2.new(0,13,0.5,0)},0.18)
            Tween(dot,{BackgroundColor3=C.OFF},0.18)
            ShowNotif(label,"Desactivado",C.SUBTEXT)
        end
        CircleRipple(row, Mouse.X, Mouse.Y)
        if onToggle then onToggle(state) end
    end)
    return row
end

local function MakeButton(parent, label, desc, color, callback)
    local btn = New("TextButton",{
        BackgroundColor3=color or C.ACCENT,
        BackgroundTransparency=0.35,
        BorderSizePixel=0,
        Size=UDim2.new(1,0,0,44),
        Text="",
        AutoButtonColor=false,
        ZIndex=203,
        Parent=parent,
        Children={
            New("UICorner",{CornerRadius=UDim.new(0,9)}),
            New("UIStroke",{Color=color or C.ACCENT,Transparency=0.5,Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}),
        }
    })
    New("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,12,0,7),Size=UDim2.new(1,-24,0,16),Font=Enum.Font.GothamBold,Text=label,TextColor3=C.TEXT,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=204,Parent=btn})
    New("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,12,0,24),Size=UDim2.new(1,-24,0,14),Font=Enum.Font.Gotham,Text=desc,TextColor3=C.SUBTEXT,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=204,Parent=btn})
    btn.MouseEnter:Connect(function() Tween(btn,{BackgroundTransparency=0.1},0.12) end)
    btn.MouseLeave:Connect(function() Tween(btn,{BackgroundTransparency=0.35},0.15) end)
    btn.MouseButton1Click:Connect(function()
        CircleRipple(btn,Mouse.X,Mouse.Y)
        if callback then callback() end
    end)
    return btn
end

local function MakeStatusLabel(parent, initText)
    return New("TextLabel",{
        BackgroundTransparency=1,
        Size=UDim2.new(1,0,0,16),
        Font=Enum.Font.Gotham,
        Text=initText or "",
        TextColor3=C.SUBTEXT,
        TextSize=10,
        TextXAlignment=Enum.TextXAlignment.Center,
        ZIndex=203,
        Parent=parent,
    })
end

-- ================================================
-- TAB 1: FARM
-- ================================================
local t1 = tabContents[1]

SectionLabel(t1,"⚔  AUTO FARM")
MakeToggle(t1,"Auto Farm","Ataca y teleporta al enemigo más cercano","AutoFarm",function(on)
    if on then StartAutoFarm() else StopAutoFarm() end
end)

local farmStatusLabel = MakeStatusLabel(t1,"Estado: Inactivo")
RunService.Heartbeat:Connect(function()
    farmStatusLabel.Text = "Estado: "..farmStatus
end)

SectionLabel(t1,"📈  MAESTRÍA Y STATS")
MakeToggle(t1,"Auto Mastery","Sube maestría de tu arma/fruta actual","AutoMastery",function(on)
    if on then StartAutoMastery() else StopAutoMastery() end
end)

local masteryStatusLabel = MakeStatusLabel(t1,"Estado: Inactivo")
RunService.Heartbeat:Connect(function()
    masteryStatusLabel.Text = "Estado: "..masteryStatus
end)

MakeButton(t1,"Auto Stats","Distribuye puntos de stats en Fruta",C.ACCENT3,function()
    DoAutoStats()
end)

SectionLabel(t1,"📜  QUESTS Y BOSSES")
MakeToggle(t1,"Auto Quest","Acepta, farmea y entrega quests automáticamente","AutoQuest",function(on)
    if on then StartAutoQuest() else StopAutoQuest() end
end)

local questStatusLabel = MakeStatusLabel(t1,"Estado: Inactivo")
RunService.Heartbeat:Connect(function()
    questStatusLabel.Text = "Estado: "..questStatus
end)

MakeToggle(t1,"Auto Boss","Busca y ataca bosses del Tercer Mar","AutoBoss",function(on)
    if on then StartAutoBoss() else StopAutoBoss() end
end)

local bossStatusLabel = MakeStatusLabel(t1,"Estado: Inactivo")
RunService.Heartbeat:Connect(function()
    bossStatusLabel.Text = "Estado: "..bossStatus
end)

SectionLabel(t1,"🍎  FRUTAS")
MakeToggle(t1,"Bring Fruits","Atrae todas las frutas del mapa hacia ti","BringFruits",function(on)
    if on then StartBringFruits() else StopBringFruits() end
end)

UpdateCanvas(t1)

-- ================================================
-- TAB 2: MOVIMIENTO
-- ================================================
local t2 = tabContents[2]

SectionLabel(t2,"✈  VOLAR")
MakeToggle(t2,"Fly","Vuela con WASD + Space/LeftShift","Fly",function(on)
    if on then StartFly() else StopFly() end
end)

SectionLabel(t2,"👻  FÍSICA")
MakeToggle(t2,"NoClip","Atraviesa paredes y objetos","NoClip",function(on)
    if on then StartNoClip() else StopNoClip() end
end)

MakeToggle(t2,"Speed Hack","Aumenta velocidad (WalkSpeed 50)","SpeedHack",function(on)
    SetSpeed(on)
end)

SectionLabel(t2,"⏱  ANTI AFK")
MakeToggle(t2,"Anti AFK","Previene el kick por inactividad","AntiAFK",function(on)
    if on then StartAntiAFK() else StopAntiAFK() end
end)

UpdateCanvas(t2)

-- ================================================
-- TAB 3: VISUAL
-- ================================================
local t3 = tabContents[3]

SectionLabel(t3,"👁  ESP")
MakeToggle(t3,"ESP Jugadores","Resalta jugadores a través de paredes","ESP",function(on)
    if on then StartESP() else StopESP() end
end)

UpdateCanvas(t3)

-- ================================================
-- TAB 4: SERVIDOR
-- ================================================
local t4 = tabContents[4]

SectionLabel(t4,"🔁  AUTO SERVER HOP")
MakeToggle(t4,"Auto Server Hop","Cambia al server más vacío cada 30 min","ServerHop",function(on)
    serverHopTimer = 0
end)

local timerLabel = MakeStatusLabel(t4,"Próximo hop en: 30:00")
task.spawn(function()
    while true do
        task.wait(1)
        local rem = SERVER_HOP_INTERVAL - serverHopTimer
        timerLabel.Text = string.format("Próximo hop en: %02d:%02d", math.floor(rem/60), rem%60)
    end
end)

MakeButton(t4,"Hop Ahora","Salta al servidor con menos jugadores",C.ACCENT,function()
    ShowNotif("Server Hop","Buscando servidor vacío...",C.ACCENT)
    task.wait(0.5)
    HopToLowPopServer()
end)

UpdateCanvas(t4)

-- ================================================
-- TAB 5: TELEPORT
-- ================================================
local t5 = tabContents[5]

SectionLabel(t5,"🗺  TERCER MAR")
for name, pos in pairs(Locations) do
    MakeButton(t5, name, "Teleportar a "..name, C.ACCENT3, function()
        ShowNotif("Teleport","Viajando a "..name.."...",C.ACCENT3)
        task.wait(0.5)
        TpTo(pos)
    end)
end

UpdateCanvas(t5)

-- ================================================
-- ANIMACIÓN APERTURA / CIERRE
-- ================================================
Tween(Card,{Size=UDim2.new(0,W,0,H),BackgroundTransparency=0.03},0.4,Enum.EasingStyle.Back,Enum.EasingDirection.Out)

CloseBtn.MouseEnter:Connect(function() Tween(CloseBtn,{ImageColor3=Color3.fromRGB(255,70,70)},0.12) end)
CloseBtn.MouseLeave:Connect(function() Tween(CloseBtn,{ImageColor3=Color3.fromRGB(180,80,80)},0.16) end)
CloseBtn.MouseButton1Click:Connect(function()
    Tween(Card,{Size=UDim2.new(0,W*0.4,0,H*0.4),BackgroundTransparency=1},0.28,Enum.EasingStyle.Quint)
    Tween(Backdrop,{BackgroundTransparency=1},0.28)
    task.wait(0.32)
    SG:Destroy()
end)

-- TECLA INSERT para ocultar/mostrar
local hidden = false
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.Insert then
        hidden = not hidden
        Card.Visible = not hidden
        Backdrop.Visible = not hidden
    end
end)

-- Bienvenida
task.wait(0.6)
ShowNotif("Gluttony Hub v2.0","Cargado en Blox Fruits - Tercer Mar 🎮",C.SUCCESS)
task.wait(1.2)
ShowNotif("Tip","Presiona INSERT para ocultar/mostrar la UI",C.ACCENT)
