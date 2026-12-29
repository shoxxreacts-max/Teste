--// Spider-Man (local, executor) - travessia inspirada em Marvel's Spider-Man Remastered.
--// Balanço com física de pêndulo, swing jump, mergulho, web zip, zip to point / point launch,
--// corrida na parede, truques no ar, corrida no chão e FOV de velocidade.
--//
--// A teia vai para ONDE VOCÊ APONTA: cursor do mouse no PC, mira no centro da tela no celular, ou um toque rápido em qualquer ponto.
--//   Ponto alto o bastante = balança nele. Ponto baixo, perto do chão ou o céu = a teia te puxa até lá.
--// PC:  Botão esquerdo ou E (segurar) = lançar a teia no cursor (segurando encadeia teias, alterna as mãos)
--//      Espaço no balanço = swing jump (no topo sobe, embaixo vai para a frente) | depois vira mergulho
--//      Q = zip to point (puxa até o ponto do cursor; segure Q ou aperte Espaço ao chegar = point launch)
--//      X (no ar) = web zip: corrige a trajetória e dá um impulso para onde a câmera olha
--//      C (segurar, no ar) = mergulho | R (no ar) = truque (W/S/A/D escolhem a direção da pirueta); cada acrobacia soma no contador
--//      Caindo: o FOV abre e o corpo inclina mais; queda grande = pouso agachado que levanta no ritmo do chão
--//      Shift = correr (na parede, engatinhar mais rápido) | F = liga/desliga a escalada
--//      Parede: andar reto numa parede alta já agarra; em velocidade acima da padrão (Shift ou embalo) corre pela parede em vez de engatinhar;
--//      chegando numa quina (parede com parede, parede com teto, ou o fim de uma parede) troca de plano sozinho. W sobe, A/D andam para os lados e o corpo gira junto.
--//      Solta no pulo, ao descer até o chão ou quando a parede acaba. Da parede, E / Q / X / C e os botões lançam
--//      teia, zip, web zip e mergulho; toque solto na tela não desgruda
--//      Z = liga/desliga TODAS as mecânicas (desligado, o personagem anda normal; o painel mostra o estado)
--//      End = descarregar
--// Celular: botões na tela; a direção é a da câmera.

local CFG = {
    SwingKey = Enum.KeyCode.E, ZipKey = Enum.KeyCode.Q, AirZipKey = Enum.KeyCode.X,
    DiveKey = Enum.KeyCode.C, TrickKey = Enum.KeyCode.R, WallKey = Enum.KeyCode.F,
    SprintKey = Enum.KeyCode.LeftShift, UnloadKey = Enum.KeyCode.End, TestKey = Enum.KeyCode.T,
    MasterKey = Enum.KeyCode.Z,           -- liga/desliga TODAS as mecânicas (volta a andar normal)

    -- balanço
    SwingReach  = 150,   -- alcance dos raios que procuram edifício
    StartUp     = 62,    -- impulso para cima ao começar o balanço do chão
    StartFwd    = 42,
    MinHeight   = 16,    -- o fundo do arco fica pelo menos isso acima do chão
    MinRope     = 14,
    ReelRate    = 15,     -- a corda encurta enquanto balança (ganha velocidade)
    ReelDown    = 60,    -- o quanto ela pode encurtar por segundo para não bater no chão
    Steer       = 85,    -- direção com o analógico / WASD
    Accel       = 78,    -- empurrão na direção do movimento (energia do balanço)
    MaxSpeed    = 280,
    PullTime    = 0.8,   -- duração do puxão da corda ao prender a teia (animação do filme, 1,3 a 2,3 s); depois entra a pose do balanço
    CatchTime   = 0.45,  -- ao prender a teia a corda "dá" por esse tempo (s), sem tranco; 0 = trava na hora (jeito antigo)
    PassDist    = 10,    -- passou do ponto de fixação por isso: o balanço acaba
    SkyAnchor   = true,  -- sem edifício na frente, prende num ponto alto no ar

    -- mira: a teia vai para onde você aponta (cursor no PC, centro da tela ou toque no celular)
    AimWeb      = false,   -- false = a teia do E vai sempre para CIMA (prédio alto ou céu), não onde a mira está; true = segue a mira
    ClickWeb    = true,  -- botão esquerdo do mouse também lança a teia (segurar = encadear)
    AimRange    = 500,   -- alcance máximo da mira
    SkyDist     = 140,   -- apontando para o céu: a teia prende nesse ponto à frente
    AimMinH     = 34,    -- ponto de fixação precisa estar pelo menos isso acima do chão para balançar
    AimSwingMax = 210,   -- mais longe que isso (ou no céu) a teia puxa em vez de balançar
    PullReel    = 75,    -- o quanto a corda encurta por segundo quando puxa
    PullAccel   = 60,    -- e o empurrão em direção ao ponto

    -- fim do arco (como no Spider-Man Remastered): perto do fim a corda encurta e te puxa para cima
    Drama = 1.0,         -- intensidade das poses: 0 = suaves (originais), 1 = dramáticas, 2 = exageradas
    ReleaseTime = 0.6,   -- fim do balanço: a teia corta, roda a soltura do filme e só depois libera a próxima teia (0 = sem espera)
    EndAngle    = 62,    -- o balanço só corta quando já subiu esse ângulo (graus) do outro lado do ponto: bem alto
    EndReel     = 150,   -- o quanto ela encurta por segundo no fim do arco
    EndMinRope  = 0.45,  -- até que fração do comprimento inicial ela pode chegar
    -- eixo do balanço: o plano do arco fica travado; esterçar gira o plano em volta do ponto de fixação
    PlaneLock   = 5,     -- 0 = desliga (volta ao balanço livre)
    PlanePull   = 2.5,
    PlaneTurn   = 0.9,
    WebTurn = 1.6, WebSmooth = 4,   -- WebSmooth: quão rápido a curva entra e sai (menor = mais suave)
    WebBoost = 55, WebBrake = 60,   -- WASD na teia: o balanço vira para onde você aponta, até WebTurn rad/s, W acelera e S freia (studs/s por segundo)

    -- queda e pouso
    FallFov     = 24,    -- FOV extra quando está caindo rápido
    LandMinFall = 26,    -- queda mínima (studs) para o pouso agachado
    LandSlow    = 0.3,   -- velocidade de andar durante o agachamento do pouso
    ScanBuildings = false, -- varredura do mapa por edifícios (pesada; a mira por clique não precisa dela)
    AcroAll     = true,  -- conta também swing jump e web zip como acrobacias (false = só os truques)

    -- soltar / swing jump
    JumpUpTop   = 125, JumpUpLow = 52,    -- swing jump: altura no topo e embaixo do arco
    JumpFwdTop  = 36, JumpFwdLow = 115,   -- e a velocidade para a frente
    EndUp = 30, EndFwd = 62,             -- fim natural do balanço
    ReleaseFwd  = 0.35,                  -- parte da velocidade que vira altura extra

    -- mergulho / web zip / zip to point
    DiveAccel = 175, DiveFwd = 85, DiveTime = 2.0,
    EdgeHip = 1.57, EdgeSit = 0.8, EdgeCross = 0.785, EdgeSpine = -0.1, EdgeArm = 0.85, EdgeWait = 0.5, EdgeMinNy = 0.7071,   -- pose agachada parado numa superfície de até 45 graus de inclinação (normal.Y >= cos 45)
    ClingClose = 0.5,   -- quanto chega mais perto da parede ao parar (pés encostam)
    ClingFlip = false,                      -- espelha o lado dos braços
    DiveTilt = 0.65, DiveFov = 22,   -- C é liga/desliga: inclina o corpo ~37 graus a mais e abre o FOV enquanto mergulha
    AirZipSpeed = 190, AirZipCd = 0.9,
    ZipSpeed = 290, StructRange = 260,
    LaunchUp = 125, LaunchFwd = 85,       -- point launch
    ZipEndUp = 48, ZipEndFwd = 42,
    SwingDrama = 1.5,   -- exagero do balanço e do encolhido do filme (1 = como medido, 1.5 = bem mais dramático, passa dos limites do R15)
    ZipPre = 0.46, ZipPreAir = 0.44, ZipJumpAt = 0.14, ZipJumpV = 62, ZipWebAt = 0.3,   -- zip no chão: tempo até a teia puxar, quando pula, a força do pulo e quando a teia aparece na mão (antes de puxar)

    -- parede e chão
    ClimbSpeed = 26, WallRunSpeed = 46,   -- engatinhar na parede (devagar) e com Shift (mais rápido)
    ClimbStand = 1.9,                     -- distância do peito até a parede
    RunStand = 3.0,                       -- correndo na parede: distância do quadril (pés encostados nela)
    KeysThroughUI = true,                 -- teclas funcionam mesmo se o jogo "consumiu" a tecla (prompt, atalho); não vale ao digitar no chat
    WallWalk = true,                      -- andar reto numa parede alta já agarra (sem precisar pular)
    WallWalkMinH = 5.5,                   -- a parede precisa passar dessa altura acima do peito (ignora muretas e degraus)
    WallJump = 68,
    ClimbOnStart = true,
    GravRelief = 0.3,    -- fração da gravidade que a teia compensa no balanço (arcos mais longos e rápidos)
    SprintSpeed = 60,
    FovBoost = 34,       -- quanto o FOV abre na velocidade máxima
    Wind        = false, -- vento: rastros nos membros, tremor de câmera e linhas de velocidade (cortado a pedido; true volta)

    -- som da teia (toca a cada lançamento)
    WebSound       = true,
    WebSoundVolume = 0.8,
    WebSoundId     = "",  -- FILL: "rbxassetid://..." de um som que o jogo deixe tocar; vazio = usa o thwip embutido
    WebSoundUrl    = "https://raw.githubusercontent.com/shoxxreacts-max/Teste/main/som-de-teia.mp3",  -- mp3 da teia no GitHub (raw); baixa uma vez para SpiderSounds/som_de_teia.mp3. Trocou o mp3? apague esse arquivo
    WebSoundFile   = "",  -- FILL: arquivo na pasta workspace do executor (ex.: "Spider/vai_teia.mp3"); tem prioridade sobre o embutido

    -- primeira tentativa de teia: falha de propósito ("vai teia!" + mão levantada, nada sai); a segunda funciona
    FirstFail     = true,
    FirstFailTime = 5.0,   -- duração da cena da falha (segundos); as marcações se esticam ou encolhem junto
    VoiceId       = "rbxassetid://70635123928148",   -- a fala "vai teia"
    VoiceUrl      = "https://raw.githubusercontent.com/shoxxreacts-max/Teste/main/vai-teia.mp3",   -- link direto do mp3 (raw do GitHub); baixa uma vez para SpiderSounds/vai_teia.mp3, serve no celular. Trocou o mp3? apague esse arquivo
    VoiceFile     = "",   -- FILL (opcional): arquivo na pasta workspace do executor; tem prioridade sobre o ID se existir
    VoiceVolume   = 1,

    -- animação própria no balanço (opcional): toca no lugar da pose; se o jogo não deixar carregar, volta para a pose
    SwingAnimId = "",     -- FILL: "rbxassetid://..." de uma animação (emote) em loop
}

-- ===== CONFIGURAÇÕES DE SYNC (cole no topo, após o CFG = {...}) =====
local SYNC_ENABLED = true
local SYNC_RATE = 0.05       -- 20Hz (limite seguro de replicação do Roblox)
local SMOOTHING = 12         -- Fator de suavização visual (10-15 é o ponto ideal)

if _G.SPIDER_UNLOAD then pcall(_G.SPIDER_UNLOAD) end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LP = Players.LocalPlayer
local V = Vector3.new

local conns, alive = {}, true
local mode = "none"                    -- none | swing | zip | climb
local climbOn = CFG.ClimbOnStart
local fx = Instance.new("Folder")
fx.Name = "SpiderFX"
fx.Parent = Workspace

-- estado
local anchor, handAtt, webBeam, zipTarget, zipStart, zipEnd
local swingA, swingL, swingL0, swingHeading, swingRight, swingT = V(), 0, 0, V(0, 0, -1), false, 0
local swingPull = false
local swingHeld, qHeld, diveHold, sprintHeld, sprintToggle = false, false, false, false, false
local diveT, diving, airZipCd, airZipT, trickT, trickDir, lastJump, wallCd = 0, false, 0, 0, 0, V(1, 0, 0), 0, 0
local phase, climbMove, climbLost, wallDist, wallNormal = 0, 0, 0, 2.3, V(0, 0, -1)
local statusMsg, anchorKind = "", "-"
local baseWalk, baseFov
local structs = {}
local AIR = { rc = 0, gy = nil, inAir = false, t = 0, peak = 0, prevVy = 0, vy = 0, h = 0, poseT = 0,
    landT = 0, landDur = 1, landK = 0, slowed = false, drop = 0, dropT = 0, dip = 0, dipT = 0 }
local keyInfo = "-"
-- painel de comandos: ações compartilhadas por teclado, controle e botões do celular (preenchido na seção de entrada)
local UI = { mode = "kbm", on = true, act = {}, order = {}, down = {}, tok = {}, heldBy = {}, byKey = {}, byPad = {},
    press = function() end, release = function() end, tap = function() end, refresh = function() end }
local CLM = { up = V(0, 1, 0), vel = Vector3.zero, sign = 1, idle = 0, t0 = 0, grab = 0, why = "-", mom = 0, runK = 0, snap = Vector3.zero, snapT = 0, swT = 0, mant = nil, noC = 0, nsw = 0 }
local ACRO = { combo = 0, total = 0, last = "", pop = 0, hold = 0 }
local function acroAdd(label)
    ACRO.combo = ACRO.combo + (1)
    ACRO.total = ACRO.total + (1)
    ACRO.last = label
    ACRO.pop = 1
    ACRO.hold = 0
end

-- ===== utilidades =====
local function refs()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hrp and hum and hum.Health > 0 then return char, hrp, hum end
end

local function newParams()
    local list = { fx }
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then list[#list + 1] = p.Character end
    end
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = list
    return rp
end
local pcache, ptime = nil, 0
local function getParams()
    if not pcache or os.clock() - ptime > 0.5 then pcache = newParams() ptime = os.clock() end
    return pcache
end

local function flat(v)
    local f = V(v.X, 0, v.Z)
    return f.Magnitude > 1e-3 and f.Unit or V(0, 0, -1)
end
local function flatLook() return flat(Workspace.CurrentCamera.CFrame.LookVector) end

local function groundY(hrp)
    local r = Workspace:Raycast(hrp.Position, V(0, -400, 0), getParams())
    return r and r.Position.Y
end

-- no ar: o piso do Humanoid diz Ar OU o estado é queda/pulo (só o piso falha nos primeiros quadros e perto do chão)
local function airborne(hum)
    if hum.FloorMaterial == Enum.Material.Air then return true end
    local st = hum:GetState()
    return st == Enum.HumanoidStateType.Freefall or st == Enum.HumanoidStateType.Jumping
end

local function capSpeed(v, max)
    if v.Magnitude > max then return v.Unit * max end
    return v
end

-- impulso suave: o ganho de velocidade entra ao longo de ~0.1-0.2 s em vez de um tranco de um quadro só
-- (a velocidade no fim da rampa fica igual à do impulso antigo; só some o degrau)
local IMP = { dv = Vector3.zero, t = 0, dur = 0.15 }
local function addImpulse(dv, dur)
    if IMP.t > 0 then dv = dv + IMP.dv * (IMP.t / IMP.dur) end   -- o que ainda faltava do impulso anterior continua valendo
    IMP.dv, IMP.t, IMP.dur = dv, dur, dur
end

-- direção em que você quer ir: câmera, misturada com a velocidade atual quando está rápido
local function headingOf(hrp)
    local look = flatLook()
    local v = hrp.AssemblyLinearVelocity
    local hv = V(v.X, 0, v.Z)
    if hv.Magnitude > 25 then
        local m = (look * 0.55 + hv.Unit * 0.45)
        if m.Magnitude > 1e-3 then return m.Unit end
    end
    return look
end

-- ===== edifícios =====
-- só entram modelos/partes grandes de verdade (altos, com planta de prédio); postes, árvores, cercas, chão e
-- o mapa inteiro ficam de fora. Nomes com "predio/building/torre..." entram direto.
local GOOD = { "predio", "prédio", "edific", "building", "tower", "torre", "skyscraper", "arranha", "apart", "hotel", "mall", "shop", "store", "loja", "office", "escritorio", "escritório", "house", "casa", "hospital", "school", "escola", "church", "igreja", "factory", "fabrica", "fábrica", "warehouse", "galpao", "galpão" }
local BAD = { "tree", "arvore", "árvore", "pole", "poste", "lamp", "light", "fence", "cerca", "sign", "placa", "road", "rua", "street", "bridge", "ponte", "rock", "pedra", "mountain", "montanha", "hill", "terrain", "floor", "chao", "chão", "ground", "baseplate", "water", "agua", "água", "sky", "barrier", "invisible", "border", "limite", "bush", "grass", "car", "carro", "wall", "muro", "parede" }
local function pathName(inst)
    local t, n, a = {}, 0, inst
    while a and a ~= Workspace and n < 8 do
        t[#t + 1] = string.lower(a.Name)
        a = a.Parent
        n = n + (1)
    end
    return table.concat(t, "/")
end
local function hasAny(str, list)
    for _, w in ipairs(list) do
        if string.find(str, w, 1, true) then return true end
    end
    return false
end
local function buildingBox(inst, size)
    local footprint = math.max(size.X, size.Z)
    if size.Y < 18 or footprint < 8 then return false end
    if footprint > 160 or size.Y > 450 then return false end
    local path = pathName(inst)
    if hasAny(path, BAD) and not hasAny(path, GOOD) then return false end
    if hasAny(path, GOOD) then return true end
    return size.Y >= 38 and math.min(size.X, size.Z) >= 12
end
local function inCharacter(inst)
    local m = inst:FindFirstAncestorOfClass("Model")
    return m ~= nil and m:FindFirstChildOfClass("Humanoid") ~= nil
end
local function scanStructs()
    local list, n, skip = {}, 0, {}
    for _, d in ipairs(Workspace:GetDescendants()) do
        n = n + (1)
        if n % 400 == 0 then task.wait() end
        if d.Parent and not d:IsDescendantOf(fx) and not skip[d.Parent] then
            if d:IsA("Model") and not d:FindFirstChildOfClass("Humanoid") then
                local parts = 0
                for _, c in ipairs(d:GetChildren()) do
                    if c:IsA("BasePart") then parts = parts + (1) if parts >= 3 then break end end
                end
                if parts >= 3 and not inCharacter(d) then
                    local okB, cf, size = pcall(d.GetBoundingBox, d)
                    if okB and buildingBox(d, size) then
                        list[#list + 1] = { cf = cf, size = size }
                        skip[d] = true
                        for _, c in ipairs(d:GetDescendants()) do if c:IsA("Model") then skip[c] = true end end
                    end
                end
            elseif d:IsA("BasePart") and not d:IsA("Terrain") and d.CanCollide and d.Transparency < 0.9 then
                if not inCharacter(d) and buildingBox(d, d.Size) then
                    list[#list + 1] = { cf = d.CFrame, size = d.Size }
                end
            end
        end
    end
    structs = list
end
if CFG.ScanBuildings then
    task.spawn(function()
        while alive do
            pcall(scanStructs)
            task.wait(60)
        end
    end)
end

-- um ponto (de um raio) pertence a um edifício?
local function isBuildingHit(r)
    if #structs == 0 then
        -- a lista veio vazia (filtro não casou com o mapa): aceita qualquer coisa grande e sólida
        local p = r.Instance
        return p.CanCollide and p.Size.Y >= 14 and not p:IsA("Terrain")
    end
    for _, e in ipairs(structs) do
        local lp = e.cf:PointToObjectSpace(r.Position)
        local h = e.size / 2 + V(4, 4, 4)
        if math.abs(lp.X) <= h.X and math.abs(lp.Y) <= h.Y and math.abs(lp.Z) <= h.Z then return true end
    end
    return false
end

-- topo do edifício mais próximo (zip to point), com preferência pelo que está à frente da câmera
local function pickStruct(hrp)
    local look = flatLook()
    local best, bestScore
    for _, e in ipairs(structs) do
        local lp = e.cf:PointToObjectSpace(hrp.Position)
        local h = e.size / 2
        local c = V(math.clamp(lp.X, -h.X, h.X), h.Y, math.clamp(lp.Z, -h.Z, h.Z))
        local wp = e.cf:PointToWorldSpace(c)
        local d = wp - hrp.Position
        local fd = V(d.X, 0, d.Z)
        local ahead = fd.Magnitude > 2 and fd.Unit:Dot(look) or 1
        if d.Magnitude <= CFG.StructRange and wp.Y > hrp.Position.Y + 10 and ahead > -0.2 then
            local score = d.Magnitude - ahead * 60
            if not bestScore or score < bestScore then best, bestScore = wp, score end
        end
    end
    return best
end

-- ponto de fixação do balanço: procura um edifício à frente e acima, num leque de ângulos
local function pickSwingAnchor(hrp, heading, right)
    local p = hrp.Position + V(0, 2, 0)
    local rightVec = heading:Cross(Vector3.yAxis)   -- direita da direção
    local best, bestScore
    for _, el in ipairs({ 32, 44, 56, 68 }) do
        for _, yaw in ipairs({ 0, 12, -12, 26, -26 }) do
            local ry = math.rad(yaw)
            local dflat = (CFrame.Angles(0, -ry, 0) * heading)
            local dir = (dflat * math.cos(math.rad(el)) + Vector3.yAxis * math.sin(math.rad(el))).Unit
            local r = Workspace:Raycast(p, dir * CFG.SwingReach, getParams())
            if r and r.Position.Y > hrp.Position.Y + 18 and isBuildingHit(r) then
                local d = r.Position - hrp.Position
                local lateral = d:Dot(rightVec)
                local score = math.abs(d.Magnitude - 62) * 0.6 + math.abs(yaw) * 0.6 + math.abs(el - 52) * 0.5
                if (right and lateral < 0) or ((not right) and lateral > 0) then score = score + (6) end
                if not bestScore or score < bestScore then best, bestScore = r.Position, score end
            end
        end
    end
    if best then return best, "edifício" end
    if CFG.SkyAnchor then
        return hrp.Position + heading * 46 + rightVec * (right and 7 or -7) + V(0, 62, 0), "céu"
    end
end

-- ===== mira: a teia vai para onde você aponta =====
local function aimRay(src)
    local cam = Workspace.CurrentCamera
    if src and src.touch then return cam:ScreenPointToRay(src.x, src.y) end
    if src and src.x then return cam:ViewportPointToRay(src.x, src.y) end
    if UI.mode == "kbm" and UIS.MouseEnabled then
        local m = UIS:GetMouseLocation()
        return cam:ViewportPointToRay(m.X, m.Y)
    end
    local vs = cam.ViewportSize
    return cam:ViewportPointToRay(vs.X / 2, vs.Y / 2)
end

-- ponto onde a mira acerta (qualquer coisa sólida, chão e parede incluídos) ou, no vazio, um ponto no céu
local function aimPoint(hrp, src)
    local ray = aimRay(src)
    local d = ray.Direction.Unit
    local params = getParams()
    local pos, left = ray.Origin, CFG.AimRange
    for _ = 1, 6 do
        local hit = Workspace:Raycast(pos, d * left, params)
        if not hit then break end
        if hit.Instance.Transparency >= 0.95 then
            -- parte invisível (zona, gatilho): atravessa
            left = left - ((hit.Position - pos).Magnitude + 0.1)
            pos = hit.Position + d * 0.1
            if left <= 1 then break end
        else
            return hit.Position, "alvo", hit.Normal
        end
    end
    return hrp.Position + d * CFG.SkyDist, "céu", -d
end

-- ===== teia (visual) =====
local function makeAnchor(point)
    local a = Instance.new("Part")
    a.Size = V(0.2, 0.2, 0.2)
    a.Transparency = 1
    a.Anchored = true
    a.CanCollide = false
    a.CanQuery = false
    a.CanTouch = false
    a.CFrame = CFrame.new(point)
    a.Parent = fx
    return a
end

local function handPart(char, right)
    return char:FindFirstChild(right and "RightHand" or "LeftHand")
        or char:FindFirstChild(right and "Right Arm" or "Left Arm")
        or char:FindFirstChild("HumanoidRootPart")
end

-- ===== som da teia =====
local SND = { last = 0, tried = false, asset = nil, data = "SUQzBAAAAAAAI1RTU0UAAAAPAAADTGF2ZjYwLjE2LjEwMAAAAAAAAAAAAAAA//tYwAAAAAAAAAAAAAAAAAAAAAAASW5mbwAAAA8AAAALAAANgAAqKioqKioqKipAQEBAQEBAQEBVVVVVVVVVVVVqampqampqamqAgICAgICAgICVlZWVlZWVlZWqqqqqqqqqqqrAwMDAwMDAwMDV1dXV1dXV1dXq6urq6urq6ur///////////8AAAAATGF2YzYwLjMxAAAAAAAAAAAAAAAAJATAAAAAAAAADYDGmxwsAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//tYxAAADl39VdQRAAn6mu8/DGAAAHeJVEQpAADyAACY3gABP6EZSN/I385305Gqc5//OQhG/6nPIHFnP6HO8hCMcAABBN5AM56EIQhz//nOc7SdTnIQhCNU5CEb+hCEJOQk4GBizznOBiznzv//5G5CEkb+QhCdTgAghCNnEEAP+IAAAjMAEd3Z21mVTtMwr2VJAkAAAA6Kgkc0ggCJuT4Xi0k8C3JajeQQzSi9smbXnH20PdOWhtbzebMc3Tv87+FdvVU+ftfyv/v1p8Q3n1/4PK2DTBt0hE6R08Kix9FOE2OJj1pcOckvCiKVTqxUcRy59bwQTMOAb2nCJ2LsHEcWeMLcWsWbuId2VE/+Uk9AUNAqcjclUNgKELc4yISj//tYxAyAERyVed3HgBHgkW38ww5QOAFM5pM40sDDwoMkBwy6cwgdmGRWkmYEDAiAoZDcwzHOj2SHZD0Phq/cDOL0ePHkSsOekPes13/eku6a3jET3v6U1nPgLa4QGTwmSLD0iRQheoRJewyPpUkl261I/oe1fF9////wKsi9Y1wGc6xMNaiAAABGTqbbKgqADOUhjCdJlpObL4er2SiZsxXJ68ORqZQSmommWepFMSFp0gcYRJ2kIOLBH/iEbQjBbhNwm8Ig+I0FgmE0BBQIMFiwRGoFlm0AwTabQ1RInFVRO1+iyv7Ksgvu6qP7KC0cbKmGgrFDyAmVZXRVnewAAAAAALTb9TdJlJbcdjFhxA4y+UE7ssYoFLIHdht32JDI//tYxBGBkGjRZYwkcMI2mexxhJpJbcKJiy5ItRM2ctQ2afoxZhRJF3oWFjoTokJpREEPcuh89EItkNczOIMXp9WCaNQGyYqMMpUYWQUliFDGSN9zFPTRYlR1BFrhdg5swqrLzWTLJUxN54+kmC3clZ0UouaAMSAACjsM4yzlHTQDWir82nlTnghJJBKgDcIFHfaMs2dx22uuMGwmHyYGxQjHiemjTSSJE4SfmewtBXogZDB733tJobZxcT++FpZv30Z7i88SjGUvoS/KHtwup9n0kcUysdEz1v2/W/NZw38ut+sk/3bPS2s6brP91l////v+EmynV9HK7yk/O+hgi+X5yqVjAAAAAAAbE1QTm0R2JpvGhRsj6I5ZPRJAsIBJ//tYxA6BkNyzacZgzoHGj614x6HQXqApGs3ZWtd15I41DD1DTc8pMZoE4myRg9EmkhkoSmzL32+dD5loxsbjPOu02Zf3D0CwNnyEoehc/KAqaE5fFXXKIkU6ziG6Haqz7WdVBdBlb6DDKfcXCqHi4fIY4FYJPOXBECGh7RZjE4jEJCvQ2s0R3YDyN1pxk+74BdbZKibs5XGSRpEn6ljTanypCMUJDbB/UGnILUY0Wj2qMSisPKJA1PgoaLjgQExIBtDgosOAVA9rY5Zpqxq0iixYHWuMfckaMidJV11upH319/T+Lknty5V7SJVtcy0iytYiMyAAAAApJQYFc0OVHUNKoJTLuhiaGLx6NkRsNZmYABCGSyadFRDO094Vq5py//tYxBeAjvjnbeSwcMHRFC28ZI4Q9ILdF4G6OjukjrrH7PUp8iEedhqeRyN8KOXYZE+ayAxUgUW6Bweei2+gXWpaLULjx+tu5RsW6n67yPzDZ0u4QKWoPnF0aCOZqvHdFIQAC04UKoAObJR5KyVcbVnetJY610KIiJxIyDJsGlkjTDLYkFFEJQAdjDmPwHbvan1zqZtrFGCgHch5RKjRMCAY0hqzZxrwKZLn1qEYBWNigouSWauHxbFLnUE9EPvYlw8q24+vmnrGhMrizW7+WbfozlYVJBAAAVt5OHJ8aXRb+hc9RyY6y3NTNamo4sFiZETC5EpEUAsNgmD4wHk5oGCqUmiCCJjpVe3JMYdC4Kh4EA6Lw4HEh0XAgZw8WAA1//tYxCcADnCBacYZI4HTmu48ZA8AANUKFGM4ob1PHWOSlxo4TRk/ZXk6jnFJq3cyLORdWzcgrSTTbozZl2hlMQCm5Jp00beDsPhGTyS4NJouOOdsXN12U2wchgjXxpEA7KIA5zA/ihxe+jD+CR9xF3JTJYtJ8H+ZZqV2zTLlo5pp5yg5Fixw8J2hocWcQHUKgdaTywPU5dUa5lb8UrFKvZypJbQrIPa+HXGnhBMS/dXMx2d0USAABSd2SZlhdnZpckEiVFJyeifOScPWIY2rjgWGIUc2UGQ5IU4raNgYjlsQvIOCI69jmlEjyIHM414oh6j2sbMgcXlYAlSy71TN1KKvoO1zR4isHqU7P6yDhIA55EwKILB4gAkKUUvYea8O//tYxDgADeCHa+MgzwHSkm28BJgY3NqHVjQAKalsisjJIiIVGCDkloUm32SRuk2ctXamzfzczN/9znOciYZKYslJK9+lFlQYmVQ8RkhAwcFBIUQF1AgDBl4TMPYfImGChs2FWAUJNpsLpV55/Tz2XORWYUQa+6absNXhA8hY2McMdQHKCM45DFINuIloRBQAG/2IsUlQxPDDmHAESKltRQW5ZxFFVY3DEpyoZEJEUOIiyMugmoqitCiUD5OQDTIoEypbtMStFsII18vIwltqjQ+KCRiARFQWSFSVSReSLPRCCalGzzHwmlrujftdFBWnTcWgXu+5AgfYurYkPK7Q/KjqpmeoBy246/Ysi+pWAfTz0k5Ws7qCEvjQM4YIhKYR//tYxEuADrC7Y8MNMoHIJi28BgwwhPvrYbV3tBnEGCoPASvCcNvn9JKMLwhqT28IqqmGjqYnpQvK8P6SMgu6p9PepfByw/Y0uOxrHMO7UJzwBPKyq2mHvOrJ/cvue+xaENSird6qCsc3lVQwAASVP5SiMVVUiiiNpa+jcC12oAsTjinnlN0RqR7AJx0T1k21iY4fMjyOxK0OhcTE6I/T88MWq/OSkI7mbDpSnBqhGNa0Noako6Gw6PaS1ErB6qV2wKLL0/47voa7VblWzTTYrJD2OA0XPt9NjlrQF3006sqkAApOU3IqjBpSRNIo/2h7pV0+UY5TLyq7ejy8Z37y1JGoPVl7ST3umgKPYASTnn4irDbbIZpftelhIKyaR5Ez//tYxF0ADpzHX+SNMMHVFyu8BJgQeDgfMKUMPAZg0W1IKVDgmcSRTtOGxS/puCbsJBpc69yrRR/P5G02ZFpgY9jRdli01QeHhlZSAABX87ApAIELZhVbBm6BmqhRPNsKqtTL2YMFCtWpCXEICiIiA0CTIiNzRDAfDKocTqhdVJFB+NIpKwbtcj1PVVFG5tZOgTNHQoDoaBFrzyJFbQnmKxExC6zqVPo56KSO63/UHhKhrUXPGoU8RUaZZgFtqbIAL/bVQoqNGZqRRgJurWbYUxryqW1dnuu6tjWmNEoCiMCJZHJBMVJKgKZ43RKDVQ2fM0PlxksFImmjfgMuTTqok+VWlkcrzk9yLgaJYawq4rWdiVAaEpmIXWkVnanypHqf//tYxG0AjqTJUcGkeEHSm6fwNhrQcHVZIRf+d2kgq6MKyulPtf+f8XrEZoRhK/Lseq03EfHLGFUqB8EpgPwklJTw5H5NdgXXXFVQTmWimakpSdHyU9gJaakCwlKLadhK8p0a394SLUSNDwdCQehUBD3NYAmi7qE9h0SiJBZPjAKRBYMrGbMqSPO/0kv///UqTEFNRTMuMTAwqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq//tYxH2DzUTZGACw1MAAADSAAAAEqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq" }
function SND.dec(str)
    local map = {}
    local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    for i = 1, 64 do map[chars:byte(i)] = i - 1 end
    local out, n = {}, 0
    for i = 1, #str - 3, 4 do
        local a, b, c, d = str:byte(i, i + 3)
        local v = map[a] * 262144 + map[b] * 4096 + (map[c] or 0) * 64 + (map[d] or 0)
        n = n + (1)
        out[n] = string.char(math.floor(v / 65536) % 256, math.floor(v / 256) % 256, v % 256)
    end
    local raw = table.concat(out)
    local pad = str:sub(-2) == "==" and 2 or (str:sub(-1) == "=" and 1 or 0)
    return raw:sub(1, #raw - pad)
end
function SND.resolve()
    if SND.tried then return SND.asset end
    SND.tried = true
    pcall(function()
        if CFG.WebSoundId ~= "" then SND.asset, SND.src = CFG.WebSoundId, "ID" return end
        if not (getcustomasset and writefile and isfile) then return end
        if CFG.WebSoundFile ~= "" and isfile(CFG.WebSoundFile) then
            SND.asset, SND.src = getcustomasset(CFG.WebSoundFile), "arquivo"
            return
        end
        if isfile("SpiderSounds/som_de_teia.mp3") then
            SND.asset, SND.src = getcustomasset("SpiderSounds/som_de_teia.mp3"), "GitHub"
            return
        end
        if makefolder and isfolder and not isfolder("SpiderSounds") then makefolder("SpiderSounds") end
        if not isfile("SpiderSounds/thwip.mp3") then writefile("SpiderSounds/thwip.mp3", SND.dec(SND.data)) end
        SND.asset, SND.src = getcustomasset("SpiderSounds/thwip.mp3"), "thwip embutido"
    end)
    return SND.asset
end
function SND.play(char)
    if not CFG.WebSound then return end
    local now = os.clock()
    if now - SND.last < 0.12 then return end   -- web zip lança duas teias de uma vez: um som só
    SND.last = now
    local id = SND.resolve()
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not id or not hrp then return end
    local snd = Instance.new("Sound")
    snd.SoundId = id
    snd.Volume = CFG.WebSoundVolume
    snd.PlaybackSpeed = 0.94 + math.random() * 0.14
    snd.RollOffMaxDistance = 220
    snd.Parent = hrp
    snd.Ended:Connect(function() snd:Destroy() end)
    snd:Play()
    task.delay(15, function() if snd.Parent then snd:Destroy() end end)
end

-- a fala "vai teia": arquivo (CFG.VoiceFile ou SpiderSounds/vai_teia.mp3) tem prioridade sobre o ID
function SND.voiceAsset()
    local id, fromFile
    pcall(function()
        if getcustomasset and isfile then
            for _, f in ipairs({ CFG.VoiceFile, "SpiderSounds/vai_teia.mp3" }) do
                if f ~= "" and isfile(f) then id, fromFile = getcustomasset(f), true return end
            end
        end
    end)
    if id then return id, true end
    if CFG.VoiceId ~= "" then return CFG.VoiceId, false end
    return nil, false
end
function SND.voice(char)
    local id = SND.voiceAsset()
    if not id then return end
    local snd = Instance.new("Sound")
    snd.SoundId = id
    snd.Volume = CFG.VoiceVolume
    snd.Parent = game:GetService("SoundService")   -- som 2D: toca igual em qualquer distância/ângulo
    snd.Ended:Connect(function() snd:Destroy() end)
    snd:Play()
    task.delay(20, function() if snd.Parent then snd:Destroy() end end)
end

-- primeira tentativa de teia: só ela falha. Qualquer tentativa depois (até durante a animação) funciona normal.
local FF = { done = false, on = false, t = 0 }
-- cena (base de 5 s): levanta a mão, estala o pulso três vezes, nada sai, olha o pulso intrigado, balança a cabeça e desanima
-- ws/we = ombro/cotovelo do braço da teia, fs/fe = braço livre, wz/fz = abertura lateral (fz negativo = para dentro),
-- rt/wa = inclinação do corpo/cintura, nk = cabeça (negativo = olhando para baixo), ny = balançar a cabeça, lg = postura das pernas
FF.kf = {
    { t = 0.0,  ws = 0,    wz = 0,    we = 0,    fs = 0,    fz = 0,     fe = 0,    rt = 0,     wa = 0,     nk = 0,     ny = 0, lg = 0 },
    { t = 0.55, ws = 2.45, wz = 0.12, we = 0.22, fs = 0.55, fz = 0.3,   fe = 0.9,  rt = 0.07,  wa = 0,     nk = 0.25,  ny = 0, lg = 1 },
    { t = 2.6,  ws = 2.5,  wz = 0.12, we = 0.22, fs = 0.55, fz = 0.3,   fe = 0.9,  rt = 0.05,  wa = 0,     nk = 0.2,   ny = 0, lg = 1 },
    { t = 3.2,  ws = 1.3,  wz = 0.08, we = 1.15, fs = 1.2,  fz = -0.25, fe = 1.3,  rt = -0.03, wa = -0.12, nk = -0.45, ny = 0, lg = 0.4 },
    { t = 3.7,  ws = 1.3,  wz = 0.08, we = 1.15, fs = 1.2,  fz = -0.25, fe = 1.3,  rt = -0.03, wa = -0.12, nk = -0.45, ny = 1, lg = 0.4 },
    { t = 4.35, ws = 1.3,  wz = 0.08, we = 1.15, fs = 1.2,  fz = -0.25, fe = 1.3,  rt = -0.03, wa = -0.12, nk = -0.4,  ny = 1, lg = 0.3 },
    { t = 5.0,  ws = 0.08, wz = 0.15, we = 0.3,  fs = 0.08, fz = 0.2,   fe = 0.3,  rt = 0,     wa = -0.14, nk = -0.25, ny = 0, lg = 0 },
}
-- estalo do pulso em kk = t0: puxa o antebraço para trás, solta num golpe rápido e volta
function FF.flick(kk, t0)
    if kk < t0 - 0.25 or kk > t0 + 0.4 then return 0 end
    if kk < t0 then
        local u = (kk - (t0 - 0.25)) / 0.25
        return 0.55 * u * u * (3 - 2 * u)
    elseif kk < t0 + 0.1 then
        return 0.55 - 0.72 * ((kk - t0) / 0.1)
    end
    local u = (kk - t0 - 0.1) / 0.3
    return -0.17 * (1 - u * u * (3 - 2 * u))
end
function FF.try()
    if FF.on then FF.on = false end
    if FF.done or not CFG.FirstFail then return false end
    FF.done, FF.on, FF.t = true, true, 0
    keyInfo = "1ª teia falha de propósito; a próxima funciona"
    task.delay(0.3, function() pcall(SND.voice, LP.Character) end)   -- "vai teia!" junto com a mão subindo
    return true
end

-- ao carregar: confere se a fala toca de verdade e avisa no HUD (jogos costumam bloquear IDs de áudio de terceiros)
function SND.fetch(url, path)
    if url == "" or not (writefile and isfile) or isfile(path) then return end
    local ok, data = pcall(function() return game:HttpGet(url) end)
    -- só grava se parece áudio mesmo (mp3 com ou sem ID3, ou ogg), não uma página de erro
    if ok and type(data) == "string" and #data > 800 and (data:sub(1, 3) == "ID3" or data:byte(1) == 255 or data:sub(1, 4) == "OggS") then
        pcall(writefile, path, data)
    end
end
function SND.fetchVoice() SND.fetch(CFG.VoiceUrl, "SpiderSounds/vai_teia.mp3") end
-- carrega o som sem tocar e devolve: carregou?, duração, status do Roblox
function SND.probe(id)
    local snd = Instance.new("Sound")
    snd.SoundId = id
    snd.Volume = 0
    snd.Parent = game:GetService("SoundService")
    local status = "?"
    pcall(function()
        game:GetService("ContentProvider"):PreloadAsync({ snd }, function(_, st) status = tostring(st):gsub("Enum.AssetFetchStatus.", "") end)
    end)
    if not snd.IsLoaded then   -- dá mais um tempo antes de dar por perdido
        local t0 = os.clock()
        while not snd.IsLoaded and os.clock() - t0 < 4 do task.wait(0.1) end
    end
    local loaded, len = snd.IsLoaded and snd.TimeLength > 0, snd.TimeLength
    snd:Destroy()
    return loaded, len, status
end
function SND.voiceCheck()
    pcall(function()
        if makefolder and isfolder and not isfolder("SpiderSounds") then makefolder("SpiderSounds") end
    end)
    task.spawn(function()
        pcall(SND.fetchVoice)
        local id, fromFile = SND.voiceAsset()
        local msg
        if not id then
            msg = "voz: sem ID e sem arquivo"
        else
            local ok, len, status = SND.probe(id)
            if ok then
                msg = string.format("voz: ok (%.1f s, %s)", len, fromFile and "arquivo" or "ID")
            elseif fromFile then
                msg = "voz: arquivo nao tocou (status " .. status .. "); confira se e mp3/ogg valido"
            else
                msg = "voz: ID bloqueado (status " .. status .. "). Hospede o mp3 no GitHub e cole o link em CFG.VoiceUrl"
            end
        end
        FF.voiceMsg = msg
        print("[Spider] " .. msg)
    end)
end
-- o som da teia: baixa o mp3 do GitHub (se houver link) e confere se toca; sem ele usa o thwip embutido
function SND.webCheck()
    if not CFG.WebSound then return end
    task.spawn(function()
        pcall(SND.fetch, CFG.WebSoundUrl, "SpiderSounds/som_de_teia.mp3")
        SND.tried, SND.asset = false, nil   -- se a teia já foi lançada antes do download acabar, escolhe de novo
        local id = SND.resolve()
        local msg
        if not id then
            msg = "teia: sem som (o executor precisa de writefile e getcustomasset)"
        else
            local ok, len, status = SND.probe(id)
            if ok then
                msg = string.format("teia: ok (%.1f s, %s)", len, SND.src or "?")
            else
                msg = "teia: som nao carregou (" .. (SND.src or "?") .. ", status " .. status .. ")"
            end
        end
        FF.webMsg = msg
        print("[Spider] " .. msg)
    end)
end
SND.voiceCheck()
SND.webCheck()

local function makeWeb(char, right, point)
    pcall(SND.play, char)
    local a = makeAnchor(point)
    local a0 = Instance.new("Attachment", a)
    local h = Instance.new("Attachment", handPart(char, right))
    local b = Instance.new("Beam")
    b.Attachment0 = h
    b.Attachment1 = a0
    b.Width0 = 0.14
    b.Width1 = 0.14
    b.FaceCamera = true
    b.LightEmission = 0.35
    b.Color = ColorSequence.new(Color3.new(1, 1, 1))
    b.Parent = a
    return a, h, b
end

local function clearWeb()
    if handAtt then handAtt:Destroy() handAtt = nil end
    if anchor then anchor:Destroy() anchor = nil end
    webBeam = nil
end

-- fim do balanço: a teia é cortada (solta da mão, cai e some), roda a pose de soltura e só depois pode sair outra teia
local REL = { on = false, t = 0, dur = 0.6 }
-- puxão da corda ao prender a teia: air = prendeu no ar (animação do filme); false = saiu do chão (agacha, salta e puxa)
-- Chaves em ângulos do mundo: lean = tronco para a frente, wa = dobra da cintura, nk = pescoço, fa = braço livre (0 baixo, pi/2 frente, pi cima),
-- fe/we = cotovelos livre/da teia, rt/lt = coxas (mundo), rk/lk = joelhos
local DV = { armed = false }   -- mergulho toggle: armado depois de mergulhar no ar
local CLG = { w = 0, e = { t = 0, k = 0 } }   -- e = parado na beirada de uma superfície: agachado olhando para baixo (k = peso da pose)   -- peso da pose parada na parede: afrouxa os limites das juntas R15
local PULL = { air = true }
-- direção do WASD na teia, relativa à câmera. Lê as teclas direto (pendurado, o MoveDirection do jogo pode vir zerado);
-- sem tecla apertada usa o MoveDirection, para celular e controle continuarem funcionando
-- analógico do controle e do celular, lido direto: pendurado, o MoveDirection pode vir zerado. Volta x = direita, z = frente
function PULL.stick()
    if PULL.controls == nil then
        PULL.controls = false
        pcall(function()
            local lp = game:GetService("Players").LocalPlayer
            PULL.controls = require(lp.PlayerScripts:WaitForChild("PlayerModule", 2)):GetControls()
        end)
    end
    local x, z = 0, 0
    if PULL.controls then
        pcall(function()
            local mv = PULL.controls:GetMoveVector()
            x, z = mv.X, -mv.Z
        end)
    end
    if math.abs(x) < 0.15 and math.abs(z) < 0.15 then
        pcall(function()
            for _, i in ipairs(UIS:GetGamepadState(Enum.UserInputType.Gamepad1)) do
                if i.KeyCode == Enum.KeyCode.Thumbstick1 then x, z = i.Position.X, i.Position.Y end
            end
        end)
    end
    if math.abs(x) < 0.15 and math.abs(z) < 0.15 then return 0, 0 end   -- zona morta: analógico parado não puxa
    return x, z
end
function PULL.move(hum)
    local x, z = 0, 0
    if not UIS:GetFocusedTextBox() then
        if UIS:IsKeyDown(Enum.KeyCode.D) then x = x + 1 end
        if UIS:IsKeyDown(Enum.KeyCode.A) then x = x - 1 end
        if UIS:IsKeyDown(Enum.KeyCode.W) then z = z + 1 end
        if UIS:IsKeyDown(Enum.KeyCode.S) then z = z - 1 end
    end
    if x == 0 and z == 0 then x, z = PULL.stick() end
    if x == 0 and z == 0 then return hum.MoveDirection end
    local cf = Workspace.CurrentCamera.CFrame
    local look = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
    local right = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z)
    if right.Magnitude < 1e-3 then return hum.MoveDirection end
    right = right.Unit
    look = look.Magnitude > 1e-3 and look.Unit or Vector3.new(right.Z, 0, -right.X)
    local m = look * z + right * x
    return m.Magnitude > 1e-3 and m.Unit or Vector3.zero
end
-- BALANÇO medido do filme (quadros 2,1 a 3,9 s e 1,25 a 1,75 s), por ângulo do arco th (<0 descendo atrás do ponto, 0 fundo, >0 subindo).
-- Ângulos de coxa (rT/lT) e braço livre (fa) no MUNDO: 0 = para baixo, + = para a frente. lean = tronco à frente, wa = dobra da cintura.
--             th     lean   wa    rT     lT     rK    lK    fa    fz   fe
PULL.swK = { { -1.1,  0.70, -0.15, -0.25, -0.05, -1.3, -0.4, 1.5, 0.35, 0.2 },   -- caindo para a frente, pernas atrás, uma dobrada
             { -0.55, 1.30, -0.10, -1.30, -1.15, -1.5, -0.35, 1.55, 0.45, 0.15 }, -- de bruços, pernas esticadas para trás, um pé para cima
             { 0.0,   1.20, -0.15, -1.30, -1.20, -1.6, -1.3, 1.6, 0.5, 0.15 },    -- fundo do arco: horizontal, joelhos dobrados, pés para cima
             { 0.45,  0.30, -0.20,  0.50,  0.20, -1.3, -1.0, 1.3, 0.45, 0.5 },    -- subindo: corpo vertical, pernas passando por baixo
             { 0.9,  -0.35, -0.45,  1.60,  1.40, -2.3, -2.2, 1.0, 0.7, 1.3 },     -- topo: ENCOLHE (joelhos no peito, corpo para trás)
             { 1.25, -0.30, -0.35,  1.90,  1.50, -0.2, -2.2, 0.6, 0.9, 1.0 } }    -- chute: uma perna esticada para a frente, a outra encolhida
-- exagera cada chave: inclinação, dobra da cintura, coxas, joelhos e braço livre crescem pelo fator SwingDrama
function PULL.boost(c)
    local g = CFG.SwingDrama or 1
    local o = { c[1] }
    o[2] = c[2] * (1 + 0.25 * (g - 1))          -- tronco (pouco: já vai quase deitado)
    o[3] = c[3] * g                              -- dobra da cintura
    o[4] = c[4] * g   o[5] = c[5] * g            -- coxas mais para a frente / mais para trás
    o[6] = c[6] * g   o[7] = c[7] * g            -- joelhos mais dobrados
    o[8] = c[8] + 0.25 * (g - 1)                 -- braço livre mais esticado para a frente/cima
    o[9] = c[9] * g   o[10] = c[10] * g          -- braço livre mais aberto e cotovelo mais dobrado
    return o
end
function PULL.swSample(th)
    local k = PULL.swK
    if th <= k[1][1] then return PULL.boost(k[1]) end
    if th >= k[#k][1] then return PULL.boost(k[#k]) end
    for i = 1, #k - 1 do
        local a, b = k[i], k[i + 1]
        if th <= b[1] then
            local u = (th - a[1]) / (b[1] - a[1]); u = u * u * (3 - 2 * u)
            local o = {}
            for j = 1, 10 do o[j] = a[j] + (b[j] - a[j]) * u end
            return PULL.boost(o)
        end
    end
    return k[#k]
end
-- ENCOLHIDO NO AR (quadros 13,9 a 14,5 s): tronco em pé, coxas no peito, canelas penduradas, braços bem abertos para os lados
-- fator do encolhido: com SwingDrama 1.5 os joelhos chegam no peito e os braços abrem bem acima dos ombros
function PULL.tg() return 1 + 0.35 * ((CFG.SwingDrama or 1) - 1) end
PULL.tuck = { RT = Vector3.new(0.05, 0, 0), WA = Vector3.new(-0.25, 0, 0), NK = Vector3.new(0.25, 0, 0),
    RS = Vector3.new(0.35, 0, 1.75), LS = Vector3.new(0.35, 0, -1.75), RE = Vector3.new(0.6, 0, 0), LE = Vector3.new(0.6, 0, 0),
    RH = Vector3.new(1.5, 0, 0.22), LH = Vector3.new(1.35, 0, -0.22), RK = Vector3.new(-2.0, 0, 0), LK = Vector3.new(-1.8, 0, 0),
    RA = Vector3.new(-0.4, 0, 0), LA = Vector3.new(-0.4, 0, 0) }
local ZP = { go = 0, jumped = true, web = true }   -- zip saindo do chão: pula, sobe, puxa e só então a teia leva
PULL.airK = {
    { u = 0.00, lean = 0.55, wa = -0.55, nk = 0.20, fa = 1.6, fe = 1.7, we = 1.3, rt = 1.4,  rk = -2.3, lt = 1.2,  lk = -2.1 },  -- 1,30 s: encolhido, mão da teia no alto
    { u = 0.20, lean = -0.40, wa = -0.20, nk = 0.50, fa = 0.9, fe = 0.9, we = 1.0, rt = 2.1,  rk = -0.2, lt = 0.9,  lk = -1.5 },  -- 1,50 s: tronco para trás, perna direita chuta alto
    { u = 0.40, lean = -0.55, wa = -0.15, nk = 0.55, fa = 1.4, fe = 0.5, we = 0.7, rt = 2.2,  rk = -0.15, lt = 0.5, lk = -1.1 },  -- 1,70 s: chute no ponto mais alto
    { u = 0.60, lean = 0.05, wa = -0.10, nk = 0.40, fa = 1.6, fe = 0.2, we = 0.4, rt = 1.6,  rk = -0.1, lt = 0.0,  lk = -0.1 },  -- 1,90 s: em pé na vertical, uma perna chuta para a frente
    { u = 0.80, lean = 0.80, wa = -0.10, nk = 0.30, fa = 1.9, fe = 0.2, we = 0.2, rt = 0.4,  rk = -0.7, lt = -0.3, lk = -0.2 },  -- 2,10 s: tomba para a frente, pernas para trás
}
PULL.gndK = {
    { u = 0.00, lean = 0.45, wa = -0.35, nk = 0.40, fa = -0.5, fe = 0.4, we = 0.5, rt = 1.0,  rk = -1.9, lt = 1.0,  lk = -1.9 },  -- agachado, braço livre para trás
    { u = 0.30, lean = 0.20, wa = -0.05, nk = 0.35, fa = 1.2, fe = 0.3, we = 0.15, rt = 0.0, rk = -0.1, lt = -0.2, lk = -0.1 },  -- salto: pernas esticadas, braço livre para a frente
    { u = 0.60, lean = 0.60, wa = -0.15, nk = 0.30, fa = 1.6, fe = 0.3, we = 0.2, rt = -0.2, rk = -1.0, lt = -0.1, lk = -0.9 },  -- subindo: pernas dobradas para trás
    { u = 0.80, lean = 0.90, wa = -0.10, nk = 0.30, fa = 1.8, fe = 0.2, we = 0.2, rt = -0.1, rk = -0.6, lt = -0.3, lk = -0.5 },
}
function PULL.sample(keys, u)
    local a, b = keys[#keys], keys[#keys]
    for i = 1, #keys - 1 do
        if u <= keys[i + 1].u then a, b = keys[i], keys[i + 1] break end
    end
    local x = b.u > a.u and math.clamp((u - a.u) / (b.u - a.u), 0, 1) or 1
    x = x * x * (3 - 2 * x)
    local o = {}
    for k, va in pairs(a) do if k ~= "u" then o[k] = va + (b[k] - va) * x end end
    return o
end
function REL.cut()
    local a, h, b = anchor, handAtt, webBeam
    anchor, handAtt, webBeam = nil, nil, nil
    if not (a and h and b and a.Parent and h.Parent) then
        if h then h:Destroy() end
        if a then a:Destroy() end
        return
    end
    local ok = pcall(function()
        local free = makeAnchor(h.WorldPosition)   -- a ponta solta fica onde a mão estava
        h.Parent = free
        local base = free.CFrame
        task.spawn(function()
            local t0 = os.clock()
            while alive do
                local k = (os.clock() - t0) / 0.4
                if k >= 1 or not b.Parent then break end
                b.Transparency = NumberSequence.new(k)
                free.CFrame = base + V(0, -9 * k * k, 0)
                task.wait()
            end
            a:Destroy()
            free:Destroy()
        end)
    end)
    if not ok then a:Destroy() h:Destroy() end
end

-- ===== impulsos =====
-- ramp > 0: o ganho entra em rampa (sem tranco); sem ramp: troca a velocidade na hora (o jeito antigo)
local function launch(hrp, hum, up, fwdSpeed, dirOverride, ramp)
    local v = hrp.AssemblyLinearVelocity
    local h = V(v.X, 0, v.Z)
    local dir = dirOverride or (h.Magnitude > 4 and h.Unit or flatLook())
    local nv = V(v.X, math.max(v.Y, 0) + up + h.Magnitude * CFG.ReleaseFwd, v.Z) + dir * fwdSpeed
    nv = capSpeed(nv, CFG.MaxSpeed + 40)
    if ramp and ramp > 0 then addImpulse(nv - v, ramp) else hrp.AssemblyLinearVelocity = nv end
    if hum then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Freefall) end) end
end

-- fim natural do balanço: segue o arco com a velocidade que já tem e só soma o empurrão do filme quando você está mesmo subindo.
-- Subindo forte = empurrão cheio; no topo do arco ou já caindo = quase nada (nada de tranco para cima quando a queda começa);
-- a queda que já existe nunca é apagada.
local function endLaunch(hrp, hum)
    local v = hrp.AssemblyLinearVelocity
    local h = V(v.X, 0, v.Z)
    local dir = h.Magnitude > 4 and h.Unit or flatLook()
    local rise = math.clamp((v.Y + 4) / 40, 0, 1)
    rise = rise * rise * (3 - 2 * rise)
    local pace = math.clamp(h.Magnitude / 70, 0.3, 1)
    local up = (CFG.EndUp + h.Magnitude * CFG.ReleaseFwd) * rise
    local fw = CFG.EndFwd * pace * (0.35 + 0.65 * rise)
    addImpulse(V(0, up, 0) + dir * fw, 0.18)
    if hum then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Freefall) end) end
end

-- para os comandos do ar (R, X): também vale preso na teia, no zip, no mergulho ou bem acima do chão
local function inAirNow(hrp, hum)
    if mode == "swing" or mode == "zip" or diving then return true end
    if airborne(hum) then return true end
    local gy = groundY(hrp)
    return gy ~= nil and hrp.Position.Y - gy > 5
end

-- ===== parar / começar =====
local function stopClimb(hop, why)
    local _, hrp, hum = refs()
    if hum then
        hum.PlatformStand = false
        hum.AutoRotate = true
    end
    if mode == "climb" then
        mode = "none"
        wallCd = 0.3
        CLM.why = why or "?"
        CLM.runK, CLM.mom, CLM.snapT, CLM.mant = 0, 0, 0, nil
        -- o corpo estava na parede: volta em pé, de frente para longe dela (no teto, mantém a direção da câmera)
        if hrp then
            local f = V(wallNormal.X, 0, wallNormal.Z)
            if f.Magnitude < 0.3 then f = flatLook() end
            hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + f.Unit)
        end
        if hop and hrp then
            if wallNormal.Y < -0.55 then
                hrp.AssemblyLinearVelocity = Vector3.zero
            else
                hrp.AssemblyLinearVelocity = V(0, 26, 0) - wallNormal * 14
            end
        end
    end
end

local function stopZip()
    if mode == "zip" then
        clearWeb()
        mode = "none"
    end
end

-- mode "end" = fim natural, "jump" = swing jump, "drop" = só soltar (sem impulso)
local function stopSwing(how)
    if mode ~= "swing" then return end
    local _, hrp, hum = refs()
    local u = hrp and (hrp.Position - swingA)
    local launching = how == "end" or how == "jump" or how == "release"
    if launching and hrp then REL.cut() else clearWeb() end
    mode = "none"
    if not hrp then return end
    if how == "end" then
        endLaunch(hrp, hum)
    elseif how == "jump" or how == "release" then
        -- embaixo do arco vai mais para a frente; em cima vai mais para cima
        local hi = math.clamp((u.Unit.Y + 0.85) / 0.85, 0, 1)
        local up = CFG.JumpUpLow + (CFG.JumpUpTop - CFG.JumpUpLow) * hi
        local fw = CFG.JumpFwdLow + (CFG.JumpFwdTop - CFG.JumpFwdLow) * hi
        launch(hrp, hum, up, fw, nil, 0.08)
        diveT = CFG.DiveTime
        if how == "jump" and CFG.AcroAll then acroAdd("Swing jump") end
    end
    -- soltura (pose do filme): dura até o topo do pulo, que é quando a queda começa e a próxima teia pode sair.
    -- Saiu já no topo ou caindo: não há subida para animar, então não tem soltura.
    if launching and CFG.ReleaseTime > 0 then
        local vy = hrp.AssemblyLinearVelocity.Y + (IMP.t > 0 and IMP.dv.Y * (IMP.t / IMP.dur) or 0)
        if vy > 14 then
            REL.on, REL.t = true, 0
            REL.dur = math.clamp(vy / Workspace.Gravity, 0.25, CFG.ReleaseTime)
        end
    end
end

-- a teia puxa até o ponto (zip); alvo = ponto final já com a folga da superfície
local function zipTo(target)
    local char, hrp, hum = refs()
    if not hrp then return end
    -- no ar = sem pulo e sem espera: puxa na hora. Conta como ar o estado de queda/pulo OU estar a mais de 4 studs do chão
    local gy = groundY(hrp)
    PULL.air = hum == nil or airborne(hum) or (gy ~= nil and hrp.Position.Y - gy > 4 + (hum.HipHeight or 2) + 1.5)
    stopSwing("drop")
    stopClimb(false, "zip")
    stopZip()
    zipTarget = target
    zipStart = os.clock()
    ZP.go = zipStart + (PULL.air and CFG.ZipPreAir or CFG.ZipPre)   -- a teia leva junto com o tranco do braço
    ZP.jumped, ZP.web = PULL.air, PULL.air
    zipEnd = ZP.go + math.min((hrp.Position - zipTarget).Magnitude / CFG.ZipSpeed + 1.2, 4)
    swingRight = not swingRight
    if PULL.air then anchor, handAtt, webBeam = makeWeb(char, swingRight, zipTarget) end
    mode = "zip"
    diveT = 0
end

local function zipAim(hrp, p, k, n)
    if (p - hrp.Position).Magnitude < 9 then statusMsg = "alvo muito perto" return end
    statusMsg = ""
    anchorKind = k .. " (zip)"
    local t = p
    if k == "alvo" then
        -- chão/teto: fica em cima; parede: fica um pouco afastado dela
        t = (n.Y > 0.6) and (p + V(0, 3, 0)) or (p + n * 2.4)
    end
    zipTo(t)
end

local function startZip(src)
    local _, hrp = refs()
    if not hrp or (mode == "climb" and src and src.touch) then return end
    if REL.on then keyInfo = "Zip: espere a soltura terminar" return end
    if FF.try() then return end
    local p, k, n = aimPoint(hrp, src)
    zipAim(hrp, p, k, n)
end

-- src = nil (cursor ou centro da tela) ou {x, y, touch}; chain = encadeando: sem ponto bom, procura edifício sozinho
local function startSwing(src, chain)
    local char, hrp, hum = refs()
    -- toque solto na tela não desgruda da parede (pode ser a câmera); tecla, clique e botão sim
    if not hrp or (mode == "climb" and src and src.touch) then return end
    if REL.on then keyInfo = "Teia: espere a soltura terminar" return end
    if not chain and FF.try() then return end
    local heading = headingOf(hrp)
    local mv = PULL.move(hum)   -- segurando WASD: a próxima teia já sai para esse lado (rua acabou, vira na outra)
    if mv.Magnitude > 0.1 and mv:Dot(heading) > -0.7 then
        local h = heading * 0.3 + mv
        if h.Magnitude > 1e-3 then heading = h.Unit end
    end
    local right = not swingRight
    local point, kind
    local pull = false
    if CFG.AimWeb then
        local p, k, n = aimPoint(hrp, src)
        local gy = groundY(hrp) or (hrp.Position.Y - 3)
        if p.Y - gy >= CFG.AimMinH and p.Y - hrp.Position.Y >= 8 then
            point, kind = p, k
            pull = (k == "céu") or (p - hrp.Position).Magnitude > CFG.AimSwingMax
        elseif not chain then
            -- baixo demais para balançar: a teia te puxa até lá
            zipAim(hrp, p, k, n)
            return
        end
    end
    if not point then
        point, kind = pickSwingAnchor(hrp, heading, right)
    end
    if not point then statusMsg = "nenhum ponto para prender a teia" return end
    statusMsg = ""
    anchorKind = pull and (kind .. " (puxa)") or kind
    stopZip()
    stopClimb(false, "teia")
    if mode == "swing" then stopSwing("drop") end
    PULL.turn = 0
    swingRight = right
    local toA = V(point.X - hrp.Position.X, 0, point.Z - hrp.Position.Z)
    swingHeading = toA.Magnitude > 8 and toA.Unit or heading
    swingPull = pull
    swingA = point
    swingL = (hrp.Position - point).Magnitude
    swingL0 = swingL
    swingT = 0
    anchor, handAtt, webBeam = makeWeb(char, right, point)
    mode = "swing"
    diveT = 0
    local v = hrp.AssemblyLinearVelocity
    local air = airborne(hum)
    if pull then
        local u = (point - hrp.Position).Unit
        if air then
            addImpulse(u * 40, 0.25)   -- no ar o puxão entra aos poucos (antes era um tranco de um quadro)
        else
            hrp.AssemblyLinearVelocity = capSpeed(v + u * 80 + V(0, 25, 0), CFG.MaxSpeed)
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.Freefall) end)
        end
    elseif not air then
        hrp.AssemblyLinearVelocity = v + V(0, CFG.StartUp, 0) + swingHeading * CFG.StartFwd
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Freefall) end)
    end
end

local function airZip()
    local char, hrp, hum = refs()
    if not hrp then return end
    if airZipCd > 0 then keyInfo = "X: ignorado (recarregando)" return end
    if mode == "climb" then stopClimb(false, "web zip") end
    if not inAirNow(hrp, hum) then keyInfo = "X: ignorado (não está no ar)" return end
    if REL.on then keyInfo = "X: espere a soltura terminar" return end
    if FF.try() then return end
    if mode == "swing" then stopSwing("drop") end
    airZipCd = CFG.AirZipCd
    airZipT = 0.35
    if CFG.AcroAll then acroAdd("Web zip") end
    local cl = Workspace.CurrentCamera.CFrame.LookVector
    local dir = V(cl.X, math.clamp(cl.Y, -0.15, 0.55), cl.Z).Unit
    local v = hrp.AssemblyLinearVelocity
    -- corrige a trajetória: mantém boa parte da velocidade e soma o impulso na direção da câmera
    hrp.AssemblyLinearVelocity = capSpeed(v * 0.55 + dir * (math.max(v.Magnitude * 0.55, CFG.AirZipSpeed)), CFG.MaxSpeed + 30)
    -- duas teias curtas, uma de cada lado
    local rt = flatLook():Cross(Vector3.yAxis)
    for _, s in ipairs({ -1, 1 }) do
        local pt = hrp.Position + flatLook() * 38 + rt * (s * 9) + V(0, 14, 0)
        local a = makeAnchor(pt)
        local a0 = Instance.new("Attachment", a)
        local h = Instance.new("Attachment", handPart(char, s > 0))
        local b = Instance.new("Beam")
        b.Attachment0, b.Attachment1 = h, a0
        b.Width0, b.Width1 = 0.12, 0.12
        b.FaceCamera = true
        b.Color = ColorSequence.new(Color3.new(1, 1, 1))
        b.Parent = a
        task.delay(0.3, function() a:Destroy() h:Destroy() end)
    end
end

-- mergulho saindo da parede: empurra para fora e entra em queda de mergulho
local function wallDive()
    local _, hrp = refs()
    if not hrp or mode ~= "climb" then return end
    local n = wallNormal
    stopClimb(false, "mergulho")
    wallCd = 0.45
    hrp.AssemblyLinearVelocity = n * 32 + V(0, 8, 0)
    diveT = CFG.DiveTime
end

local function trick()
    local _, hrp, hum = refs()
    if not hrp then return end
    if trickT > 0 then keyInfo = "R: ignorado (truque em andamento)" return end
    if mode == "climb" then keyInfo = "R: ignorado (na parede)" return end
    if not inAirNow(hrp, hum) then keyInfo = "R: ignorado (não está no ar)" return end
    local m = hum.MoveDirection
    local look, right = flat(Workspace.CurrentCamera.CFrame.LookVector), flat(Workspace.CurrentCamera.CFrame.RightVector)
    local f, s = m:Dot(look), m:Dot(right)
    local label
    if math.abs(s) > math.abs(f) and math.abs(s) > 0.3 then trickDir = V(0, 0, s > 0 and -1 or 1) label = "Giro lateral"      -- roll lateral
    elseif f < -0.3 then trickDir = V(1, 0, 0) label = "Mortal para trás"                                                      -- flip para trás
    else trickDir = V(-1, 0, 0) label = "Mortal para a frente" end                                                             -- flip para a frente
    trickT = 0.75
    acroAdd(label)
end

local function enterClimb(normal)
    local _, hrp, hum = refs()
    if not hrp then return end
    stopSwing("drop")
    stopZip()
    wallNormal = normal
    climbLost, wallDist = 0, CFG.ClimbStand
    local u0 = V(0, 1, 0) - normal * normal.Y
    CLM.up = u0.Magnitude > 1e-3 and u0.Unit or V(0, 1, 0)
    CLM.vel, CLM.idle = Vector3.zero, 0
    CLM.near = nil
    CLM.t0 = os.clock()
    -- quanto mais rápido bateu na parede, mais embalo ele leva para correr nela
    CLM.mom = math.min(hrp.AssemblyLinearVelocity.Magnitude, 70)
    CLM.runK, CLM.snapT, CLM.swT, CLM.mant, CLM.noC = 0, 0, 0, nil, 0
    mode = "climb"
    diveT, diving = 0, false
    hum.PlatformStand = true
    hum.AutoRotate = false
end

-- bateu numa parede correndo/voando: começa a correr nela
local function tryWall(hrp, hum, dir)
    if not climbOn or wallCd > 0 or dir.Magnitude < 0.1 then return end
    local hit = Workspace:Raycast(hrp.Position, dir.Unit * 4.2, getParams())
    if hit and hit.Instance.CanCollide and math.abs(hit.Normal.Y) < 0.5 then
        enterClimb(hit.Normal)
    end
end

-- rotação que leva a normal a na normal b (para a direção do corpo continuar contornando a quina)
local function planeRot(a, b)
    local ax = a:Cross(b)
    if ax.Magnitude < 1e-3 then return CFrame.new() end
    return CFrame.fromAxisAngle(ax.Unit, math.acos(math.clamp(a:Dot(b), -1, 1)))
end

-- troca o plano de escalada: gira a direção do corpo junto com a quina e leva o corpo até a nova superfície
local function doSwitch(hrp, newN, target, fallbackUp)
    local rot = planeRot(wallNormal, newN)
    local u2 = rot:VectorToWorldSpace(CLM.up)
    u2 = u2 - newN * u2:Dot(newN)
    if u2.Magnitude < 1e-3 then u2 = fallbackUp - newN * fallbackUp:Dot(newN) end
    if u2.Magnitude > 1e-3 then CLM.up = u2.Unit end
    CLM.vel = rot:VectorToWorldSpace(CLM.vel)
    wallNormal = newN
    CLM.snap, CLM.snapT, CLM.swT, CLM.idle = target, 0.2, os.clock(), 0
    CLM.near = nil
    CLM.nsw = CLM.nsw + (1)
    climbLost = 0
    hrp.AssemblyLinearVelocity = CLM.vel
end

-- procura a superfície sólida mais próxima ao redor (para reagarrar quando o peito perde a parede)
local function findSurface(hrp, rp, prefer)
    local best, bs
    for i = 0, 16 do
        local d = (i < 16) and V(math.cos(i * math.pi / 8), 0, math.sin(i * math.pi / 8)) or V(0, 1, 0)
        local r = Workspace:Raycast(hrp.Position, d * 6, rp)
        if r and r.Instance.CanCollide and r.Normal.Y < 0.6 and r.Normal:Dot(-d) > 0.45 and r.Instance.Size.Magnitude > 7 then
            local sc = r.Distance - (prefer and d:Dot(prefer) * 1.5 or 0)
            if not bs or sc < bs then best, bs = r, sc end
        end
    end
    return best
end

-- passou da borda de cima da parede: acha o chão logo atrás dela e começa a subir por cima
local function tryMantle(hrp, hum, nrm, rp, relaxed)
    if not relaxed then
        -- vão de janela não conta: se ainda há parede acima, continua escalando
        local above = Workspace:Raycast(hrp.Position + V(0, 6, 0), -nrm * 5, rp)
        if above and above.Normal.Y < 0.6 and above.Normal:Dot(nrm) > 0.5 then return false end
    end
    local y0 = hrp.Position.Y
    local lo, hi = y0 - 5, y0 + 3
    local up = 3.5
    local depths = { 2.3, 3.4 }
    if relaxed then lo, hi, up, depths = y0 - 7, y0 + 4, 5, { 2.3, 3.4, 4.8 } end
    for _, depth in ipairs(depths) do
        local o = hrp.Position - nrm * depth + V(0, up, 0)
        local fl = Workspace:Raycast(o, V(0, -(up + 6), 0), rp)
        if fl and fl.Instance.CanCollide and fl.Normal.Y > 0.5 and fl.Position.Y > lo and fl.Position.Y < hi then
            local face = V(-nrm.X, 0, -nrm.Z)
            face = face.Magnitude > 1e-3 and face.Unit or flatLook()
            local hh = math.max(hum.HipHeight + hrp.Size.Y / 2, 3) + 0.2
            CLM.mant = {
                from = hrp.Position, cf0 = hrp.CFrame, face = face, t = 0,
                to = V(o.X - nrm.X * 0.6, fl.Position.Y + hh, o.Z - nrm.Z * 0.6),
            }
            return true
        end
    end
    return false
end

-- andando reto numa parede alta: agarra sozinho (sem pular)
local function walkWall(hrp, hum, dt)
    if not (CFG.WallWalk and climbOn) or wallCd > 0 then CLM.grab = 0 return end
    local m = hum.MoveDirection
    local d = V(m.X, 0, m.Z)
    if d.Magnitude < 0.3 then CLM.grab = 0 return end
    d = d.Unit
    local rp = getParams()
    local hit = Workspace:Raycast(hrp.Position, d * 3.4, rp)
    local ok = hit and hit.Instance.CanCollide and math.abs(hit.Normal.Y) < 0.35 and -hit.Normal:Dot(d) > 0.6
    if ok then
        -- não escala outros jogadores nem NPCs
        local mdl = hit.Instance:FindFirstAncestorOfClass("Model")
        if mdl and mdl ~= Workspace and mdl:FindFirstChildOfClass("Humanoid") then ok = false end
    end
    if ok then
        -- parede alta: um raio bem acima do peito também precisa bater nela
        local hi = Workspace:Raycast(hrp.Position + V(0, CFG.WallWalkMinH, 0), -hit.Normal * 4, rp)
        ok = hi and hi.Instance.CanCollide and hi.Normal:Dot(hit.Normal) > 0.8
    end
    if ok then
        CLM.grab = CLM.grab + (dt)
        if CLM.grab >= 0.12 then
            CLM.grab = 0
            enterClimb(hit.Normal)
        end
    else
        CLM.grab = 0
    end
end

-- ===== pouso =====
local function startLand(hrp, lk)
    AIR.landK = lk
    AIR.landDur = 0.85 + 0.5 * lk
    AIR.landT = AIR.landDur
    -- poeira saindo do ponto de impacto
    task.spawn(function()
        local gy = groundY(hrp) or (hrp.Position.Y - 3)
        local a = makeAnchor(V(hrp.Position.X, gy + 0.2, hrp.Position.Z))
        local pe = Instance.new("ParticleEmitter")
        pe.Color = ColorSequence.new(Color3.fromRGB(205, 205, 205))
        pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.6 + 1.4 * lk), NumberSequenceKeypoint.new(1, 4.5 + 3 * lk) })
        pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) })
        pe.Lifetime = NumberRange.new(0.45, 0.8)
        pe.Speed = NumberRange.new(14, 26 + 14 * lk)
        pe.Drag = 3
        pe.EmissionDirection = Enum.NormalId.Top
        pe.SpreadAngle = Vector2.new(88, 88)
        pe.Rate = 0
        pe.Enabled = false
        pe.Parent = a
        pe:Emit(math.floor(18 + 26 * lk))
        task.wait(1.2)
        a:Destroy()
    end)
end

-- ===== loop principal =====
local function mainStep(dt)
    local _, hrp, hum = refs()
    if not hrp then
        if mode ~= "none" then clearWeb() mode = "none" end
        return
    end
    if not UI.on then return end   -- Spider desligado: o personagem anda normal, nada daqui roda
    if FF.on then
        FF.t = FF.t + (dt)
        if FF.t >= CFG.FirstFailTime then FF.on = false end
    end
    -- impulso em rampa: soma uma fatia por quadro (zip e parede mandam na velocidade sozinhos, então cancelam o que sobrou)
    if IMP.t > 0 then
        if mode == "zip" or mode == "climb" then
            IMP.t = 0
        else
            local st = math.min(dt, IMP.t)
            hrp.AssemblyLinearVelocity = capSpeed(hrp.AssemblyLinearVelocity + IMP.dv * (st / IMP.dur), CFG.MaxSpeed + 40)
            IMP.t = IMP.t - (st)
        end
    end
    if REL.on then
        REL.t = REL.t + (dt)
        -- acaba no topo do pulo: a queda começou (vy negativo) ou o tempo previsto passou
        if mode ~= "none" or AIR.landT > 0 or REL.t >= REL.dur + 0.5 or (REL.t > 0.15 and hrp.AssemblyLinearVelocity.Y < -6) then
            REL.on = false
            -- soltura terminou: com a tecla da teia ainda segurada, já lança a próxima
            if mode == "none" and AIR.landT <= 0 and swingHeld then startSwing(nil, true) end
        end
    end
    local cam = Workspace.CurrentCamera
    local air = airborne(hum)
    local vel = hrp.AssemblyLinearVelocity
    if airZipCd > 0 then airZipCd = airZipCd - (dt) end
    if airZipT > 0 then airZipT = airZipT - (dt) end
    if trickT > 0 then trickT = trickT - (dt) end
    if wallCd > 0 then wallCd = wallCd - (dt) end
    if mode ~= "swing" and mode ~= "climb" and mode ~= "zip" and not air then diveT, diving = 0, false end

    -- ar: tempo no ar, ponto mais alto, altura até o chão; no toque no chão, decide se é um pouso forte
    if air then
        if not AIR.inAir then AIR.inAir, AIR.t, AIR.peak = true, 0, hrp.Position.Y end
        AIR.t = AIR.t + (dt)
        AIR.peak = math.max(AIR.peak, hrp.Position.Y)
        AIR.rc = AIR.rc + (1)
        if AIR.rc % 2 == 1 or AIR.t < 0.1 then AIR.gy = groundY(hrp) end
        AIR.h = AIR.gy and (hrp.Position.Y - AIR.gy) or 999
        if AIR.landT > 0 then AIR.landT = 0 end
    else
        if AIR.inAir then
            AIR.inAir = false
            local fallH = AIR.peak - hrp.Position.Y
            local impact = -AIR.prevVy
            if AIR.t > 0.25 and mode == "none" and (fallH >= CFG.LandMinFall or impact >= 70) then
                startLand(hrp, math.clamp((math.max(fallH, impact * 0.6) - CFG.LandMinFall) / 110, 0, 1))
            end
        end
        AIR.t, AIR.h, AIR.gy = 0, 0, nil
    end
    if air then AIR.prevVy = vel.Y end
    AIR.vy = vel.Y
    do
        -- pose de ar: segura por um instante para não piscar entre a pose e a animação do jogo
        local hs = V(vel.X, 0, vel.Z).Magnitude
        if air and AIR.t > 0.12 and AIR.h > 4 and (vel.Y < -14 or vel.Y > 26 or hs > 48) then
            AIR.poseT = 0.18
        else
            AIR.poseT = math.max(AIR.poseT - dt, 0)
        end
    end
    if AIR.landT > 0 then AIR.landT = AIR.landT - (dt) end

    -- corrida no chão
    if baseWalk and mode == "none" and not air then
        if sprintHeld or sprintToggle then hum.WalkSpeed = CFG.SprintSpeed
        elseif hum.WalkSpeed == CFG.SprintSpeed then hum.WalkSpeed = baseWalk end
    elseif baseWalk and hum.WalkSpeed == CFG.SprintSpeed and mode ~= "none" then
        hum.WalkSpeed = baseWalk
    end

    -- pouso forte: anda devagar enquanto está agachado
    do
        local slow = AIR.landT > 0 and (1 - AIR.landT / AIR.landDur) < 0.5
        if slow and baseWalk then
            hum.WalkSpeed = baseWalk * CFG.LandSlow
            AIR.slowed = true
        elseif AIR.slowed then
            AIR.slowed = false
            if baseWalk then hum.WalkSpeed = baseWalk end
        end
    end

    -- primeira teia falhando: fica parado no lugar, como no filme (a segunda tentativa libera na hora)
    if FF.on and not air and mode == "none" then
        hum.WalkSpeed = 0
        FF.froze = true
    elseif FF.froze then
        FF.froze = false
        if baseWalk then hum.WalkSpeed = baseWalk end
    end

    -- FOV: abre com a velocidade e abre mais ainda quando está caindo
    if baseFov then
        local fallFov = air and math.clamp((-vel.Y - 28) / 120, 0, 1) * CFG.FallFov or 0
        local diveFov = diving and CFG.DiveFov or 0
        local target = math.min(baseFov + math.clamp((vel.Magnitude - 60) / 200, 0, 1) * CFG.FovBoost + fallFov + diveFov, 118)
        cam.FieldOfView = cam.FieldOfView + ((target - cam.FieldOfView) * math.min(dt * ((fallFov > 0 or diveFov > 0) and 6 or 4), 1))
    end

    if mode == "swing" then
        swingT = swingT + (dt)
        local p0 = hrp.Position
        local p = p0
        local endA = math.rad(CFG.EndAngle)
        -- posição no arco: 0 = embaixo do ponto de fixação, cresce depois que passa, ~1.57 = na altura do ponto
        local past = (p.X - swingA.X) * swingHeading.X + (p.Z - swingA.Z) * swingHeading.Z
        local arc = math.atan2(past, swingA.Y - p.Y)
        if swingPull then
            -- teia que puxa (céu ou ponto distante): a corda encurta rápido e te arrasta até o ponto
            swingL = math.max(swingL - CFG.PullReel * dt, 10)
        else
            local minRope = math.max(CFG.MinRope, swingL0 * 0.7)
            local reel = CFG.ReelRate
            -- subindo do outro lado do ponto: a corda encurta e te puxa para cima, como no Spider-Man Remastered
            local endK = math.clamp(arc / endA, 0, 1)
            if endK > 0 then
                reel = reel + (CFG.EndReel * endK * endK)
                local endMin = math.max(CFG.MinRope, swingL0 * CFG.EndMinRope)
                minRope = minRope + (endMin - minRope) * endK
            end
            swingL = math.max(swingL - reel * dt, minRope)
            local gy = AIR.gy or groundY(hrp)
            if gy then
                local Lmax = swingA.Y - (gy + CFG.MinHeight)
                if Lmax < swingL then swingL = math.max(Lmax, swingL - CFG.ReelDown * dt) end
                if Lmax < 8 then stopSwing("end") return end
            end
        end
        local v = vel + V(0, Workspace.Gravity * CFG.GravRelief * dt, 0)
        -- CURVA (WASD): vale para qualquer teia, inclusive a que puxa. O ponto da teia gira em volta de VOCÊ (e não você
        -- em volta dele, que te jogava de lado para dentro dos prédios). Gira até o balanço alinhar com onde você aponta;
        -- S puro (para trás) não vira, só freia.
        do
            local m = PULL.move(hum)
            local side = V(-swingHeading.Z, 0, swingHeading.X)
            local ang = m.Magnitude > 0.1 and math.atan2(m:Dot(side), m:Dot(swingHeading)) or 0   -- + = direita
            -- velocidade da curva: entra aos poucos, diminui quando está chegando no rumo e sai aos poucos ao soltar
            local want = (math.abs(ang) < 2.6) and math.clamp(ang * 2.5, -CFG.WebTurn, CFG.WebTurn) or 0
            PULL.turn = (PULL.turn or 0) + (want - (PULL.turn or 0)) * (1 - math.exp(-dt * CFG.WebSmooth))
            if math.abs(PULL.turn) > 0.01 then
                local step = PULL.turn * dt
                local rot = CFrame.Angles(0, -step, 0)
                swingHeading = rot:VectorToWorldSpace(swingHeading)
                swingA = p + rot:VectorToWorldSpace(swingA - p)
                if anchor then anchor.Position = swingA end
                v = V(0, v.Y, 0) + rot:VectorToWorldSpace(V(v.X, 0, v.Z))
                keyInfo = PULL.turn > 0 and "Curva: direita" or "Curva: esquerda"
            end
        end
        if swingPull then
            local tw = swingA - p
            if tw.Magnitude < 14 then
                -- chegou: segurando, já lança a próxima teia para onde o cursor aponta
                if swingHeld then
                    startSwing(nil, true)
                    if mode == "swing" and swingT == 0 then return end
                end
                stopSwing("end")
                return
            end
            v = v + tw.Unit * CFG.PullAccel * dt
        end
        if swingPull or CFG.PlaneLock <= 0 then
            local m = PULL.move(hum)
            if m.Magnitude > 0.1 then v = v + m * CFG.Steer * dt end
        else
            -- o eixo do balanço fica travado: o arco acontece num plano que passa pelo ponto de fixação.
            local nP = V(-swingHeading.Z, 0, swingHeading.X)
            local lat = (p.X - swingA.X) * nP.X + (p.Z - swingA.Z) * nP.Z
            v = v - nP * (v:Dot(nP) * math.min(1, dt * CFG.PlaneLock))
            if math.abs(lat) > 0.3 then p = p - nP * (lat * math.min(1, dt * CFG.PlanePull)) end
        end
        local hv = V(v.X, 0, v.Z)
        if hv.Magnitude > 6 then v = v + hv.Unit * CFG.Accel * dt end
        -- W embala no sentido em que já está indo, S freia (sem nunca inverter o balanço)
        local mf = PULL.move(hum)
        local fwd = mf.Magnitude > 0.1 and mf:Dot(swingHeading) or 0
        hv = V(v.X, 0, v.Z)
        if hv.Magnitude > 1 then
            if fwd > 0.3 then
                v = v + hv.Unit * CFG.WebBoost * fwd * dt
            elseif fwd < -0.3 then
                v = v - hv.Unit * math.min(CFG.WebBrake * -fwd * dt, hv.Magnitude)
            end
        end
        v = capSpeed(v, CFG.MaxSpeed)
        -- vínculo da corda: corrige a posição e tira só a componente que afasta do ponto
        -- Nos primeiros instantes depois de prender, a corda "dá" (sai um pouco mais comprida e a velocidade que afasta do ponto
        -- some aos poucos). Sem isso, prender a teia em queda travava a queda num quadro só: um tranco de ~50 studs/s para cima.
        local d = p - swingA
        local dist = d.Magnitude
        if dist > 1e-3 then
            local n = d / dist
            local catchK = (swingPull or CFG.CatchTime <= 0) and 0 or math.clamp(1 - swingT / CFG.CatchTime, 0, 1)
            if dist > swingL then
                if catchK > 0 then swingL = swingL + ((dist - swingL) * 0.5 * catchK) end
                p = p - n * ((dist - swingL) * 0.6)
            end
            if dist >= swingL - 0.8 then
                local vr = v:Dot(n)
                if vr > 0 then v = v - n * (vr * (1 - 0.88 * catchK)) end
            end
        end
        hrp.AssemblyLinearVelocity = v
        local fh = V(v.X, 0, v.Z)
        -- uma única escrita de CFrame por quadro (menos trabalho para a física e para a rede)
        if fh.Magnitude > 8 then
            hrp.CFrame = CFrame.lookAt(p, p + fh)
        elseif (p - p0).Magnitude > 1e-4 then
            hrp.CFrame = hrp.CFrame + (p - p0)
        end
        hrp.AssemblyAngularVelocity = Vector3.zero
        -- bateu numa parede: corre nela
        if fh.Magnitude > 10 then tryWall(hrp, hum, fh) end
        if mode ~= "swing" then return end
        -- no chão por tempo demais: solta
        if not air and swingT > 0.5 then stopSwing("drop") return end
        -- fim do balanço: subiu do outro lado do ponto até o ângulo de corte (ou parou de avançar)
        local past2 = (p.X - swingA.X) * swingHeading.X + (p.Z - swingA.Z) * swingHeading.Z
        local arc2 = math.atan2(past2, swingA.Y - p.Y)
        local along = v.X * swingHeading.X + v.Z * swingHeading.Z
        if arc2 > endA or (past2 > 6 and along < 8) or swingT > 7 then
            -- soltura roda só se está subindo; no topo ou caindo já pode lançar a próxima
            if swingHeld and (CFG.ReleaseTime <= 0 or v.Y < 14) then
                startSwing(nil, true)
                -- engatou a próxima teia no ar (swingT zerou): segue com a velocidade que já tem
                if mode == "swing" and swingT == 0 then return end
            end
            stopSwing("end")
        end

    elseif mode == "zip" then
        local dir = zipTarget - hrp.Position
        local dist = dir.Magnitude
        if not ZP.web and os.clock() >= zipStart + CFG.ZipWebAt then
            ZP.web = true
            anchor, handAtt, webBeam = makeWeb(hrp.Parent, swingRight, zipTarget)
        end
        if os.clock() < ZP.go then
            -- saindo do chão: primeiro pula e sobe no ar (a pose faz o resto); a teia só puxa depois
            if not ZP.jumped and os.clock() - zipStart >= CFG.ZipJumpAt then
                ZP.jumped = true
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
                local pv = hrp.AssemblyLinearVelocity
                hrp.AssemblyLinearVelocity = V(pv.X * 0.3, CFG.ZipJumpV, pv.Z * 0.3)
            end
            if PULL.air then
                -- no ar: fica "pendurado" enquanto o braço prepara e começa o puxão (sem gravidade, sem perder o embalo)
                local pv = hrp.AssemblyLinearVelocity
                hrp.AssemblyLinearVelocity = V(pv.X * 0.92, pv.Y * 0.8 + Workspace.Gravity * dt * 0.9, pv.Z * 0.92)
            end
            if flat(dir).Magnitude > 0.1 then hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flat(dir)) end
            hrp.AssemblyAngularVelocity = Vector3.zero
        elseif dist < 7 or os.clock() > zipEnd then
            local big = qHeld or (os.clock() - lastJump < 0.7)
            hrp.AssemblyLinearVelocity = dir.Unit * 25
            clearWeb()
            mode = "none"
            if big then
                -- point launch: pula do ponto com muito mais força
                launch(hrp, hum, CFG.LaunchUp, CFG.LaunchFwd, flatLook(), 0.1)
                diveT = CFG.DiveTime
            else
                launch(hrp, hum, CFG.ZipEndUp, CFG.ZipEndFwd, flatLook(), 0.12)
            end
        else
            -- a aceleração acompanha o tranco do braço: começa devagar e sobe junto com o puxão
            local t = math.clamp((os.clock() - ZP.go) / 0.3, 0, 1)
            t = t * t * (3 - 2 * t)
            hrp.AssemblyLinearVelocity = dir.Unit * (70 + (CFG.ZipSpeed - 70) * t)
            hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flat(dir))
            hrp.AssemblyAngularVelocity = Vector3.zero
            tryWall(hrp, hum, V(dir.X, 0, dir.Z))
        end

    elseif mode == "climb" then
        local rp = getParams()
        local look = flat(cam.CFrame.LookVector)
        local right = flat(cam.CFrame.RightVector)
        local m = hum.MoveDirection
        local fwd = m:Dot(look)
        local side = m:Dot(right)
        if not climbOn then stopClimb(false, "parede OFF") return end

        -- SUBINDO POR CIMA: passou da borda da parede, o corpo sobe e rola para o telhado
        local M = CLM.mant
        if M then
            M.t = M.t + (dt)
            local k = math.clamp(M.t / 0.34, 0, 1)
            local e = k * k * (3 - 2 * k)
            local p = M.from:Lerp(M.to, e) + V(0, math.sin(k * math.pi) * 1.0, 0)
            local c = M.cf0:Lerp(CFrame.lookAt(M.from, M.from + M.face), e)
            hrp.CFrame = CFrame.new(p) * (c - c.Position)
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            climbMove = 0
            if k >= 1 then
                CLM.mant = nil
                CLM.runK, CLM.mom, CLM.why = 0, 0, "topo"
                mode = "none"
                hum.PlatformStand = false
                hum.AutoRotate = true
                wallCd = 0.45
                hrp.AssemblyLinearVelocity = M.face * 8
            end
            return
        end
        local snapping = CLM.snapT > 0
        if snapping then CLM.snapT = CLM.snapT - (dt) end

        -- estilo: engatinha (devagar) ou corre pela parede (acima da velocidade padrão do jogo)
        local base = baseWalk or 16
        CLM.mom = CLM.mom * (math.exp(-dt * 1.1))
        local run = sprintHeld or sprintToggle or hum.WalkSpeed > base * 1.05 or CLM.mom > base * 1.15
        CLM.runK = CLM.runK + (((run and 1 or 0) - CLM.runK) * (1 - math.exp(-dt * 6)))
        local rk = CLM.runK
        local standD = CFG.ClimbStand + (CFG.RunStand - CFG.ClimbStand) * rk
        -- parado (pose de agarrado): chega mais perto da parede para os pés também encostarem nela
        local ik = (wallNormal.Y > -0.7) and math.clamp((CLM.idle - 0.2) / 0.4, 0, 1) or 0   -- no teto não (normal apontando para baixo)
        standD = standD - CFG.ClingClose * ik * ik * (3 - 2 * ik) * (1 - rk)

        -- vários raios no plano atual (centro, lados, cima, baixo) para não perder a superfície em quinas e desníveis
        local nrm = wallNormal
        local a1 = nrm:Cross(Vector3.yAxis)
        a1 = a1.Magnitude > 1e-3 and a1.Unit or Vector3.xAxis
        local a2 = nrm:Cross(a1).Unit
        local hit, centerHit
        local wallAt = {}
        for idx, off in ipairs({ Vector3.zero, a1 * 1.5, -a1 * 1.5, a2 * 2, -a2 * 2 }) do
            local r = Workspace:Raycast(hrp.Position + off, -nrm * 5, rp)
            if r and r.Normal.Y < 0.6 and r.Normal:Dot(nrm) > 0.5 then
                wallAt[#wallAt + 1] = off
                if not hit then hit = r end
                if idx == 1 then centerHit = true end
            end
        end
        if centerHit then CLM.noC = 0 else CLM.noC = CLM.noC + (dt) end
        if hit then
            climbLost = 0
            wallNormal = wallNormal:Lerp(hit.Normal, 0.35).Unit
            nrm = wallNormal
            wallDist = (hit.Position - hrp.Position):Dot(-nrm)
        elseif not snapping then
            climbLost = climbLost + (dt)
            -- perdeu a parede: procura outra superfície colada (quina, beiral) e reagarra; só solta se não achar
            if climbLost > 0.12 and os.clock() - CLM.swT > 0.5 then
                local r = findSurface(hrp, rp, nil)
                if r then doSwitch(hrp, r.Normal, r.Position + r.Normal * standD, V(0, 1, 0)) return end
            end
            if climbLost > 0.5 then stopClimb(true, "sem parede") return end
        end

        -- referência de movimento no plano: na parede W sobe e A/D andam de lado; no teto segue a câmera
        local upW, tang
        if math.abs(nrm.Y) < 0.55 then
            upW = V(0, 1, 0) - nrm * nrm.Y
            upW = upW.Magnitude > 1e-3 and upW.Unit or V(0, 1, 0)
            tang = (-nrm):Cross(Vector3.yAxis)
            tang = tang.Magnitude > 1e-3 and tang.Unit or Vector3.xAxis
            -- D anda para a direita da tela, A para a esquerda, qualquer que seja o lado da câmera
            local cd = tang:Dot(cam.CFrame.RightVector)
            if math.abs(cd) > 0.25 then CLM.sign = cd > 0 and 1 or -1 end
            tang = tang * CLM.sign
        else
            local f = look - nrm * look:Dot(nrm)
            local r = right - nrm * right:Dot(nrm)
            upW = f.Magnitude > 1e-3 and f.Unit or CLM.up
            tang = r.Magnitude > 1e-3 and r.Unit or upW:Cross(nrm)
        end
        local inp = upW * fwd + tang * side
        local mag = math.min(inp.Magnitude, 1)
        local dirU = mag > 0.05 and inp.Unit or nil

        -- descendo até o chão: solta (fora isso, só desgruda no pulo)
        if dirU and dirU.Y < -0.3 then
            local gy = AIR.gy or groundY(hrp)
            if gy and hrp.Position.Y - gy < 3.4 then stopClimb(false, "chão") return end
        end

        -- passou da borda de cima da parede (o raio do centro não acerta mais): sobe por cima
        if dirU and dirU.Y > 0.25 and not centerHit and not snapping and math.abs(nrm.Y) < 0.55 then
            if tryMantle(hrp, hum, nrm, rp, false) then return end
        end

        -- TROCA DE PLANO: contorna quinas (parede com parede, parede com teto) sem soltar
        if dirU and not snapping and os.clock() - CLM.swT > 0.3 then
            local newN, target
            -- quina interna: outra superfície bem na frente
            local ahead = Workspace:Raycast(hrp.Position, dirU * 3.4, rp)
            if ahead and ahead.Instance.CanCollide and ahead.Normal.Y < 0.6 and ahead.Normal:Dot(nrm) < 0.8
                and ahead.Normal:Dot(-dirU) > 0.4 and ahead.Instance.Size.Magnitude > 7
                -- moldura, friso ou beiral raso: se o caminho está livre um pouco mais afastado, não troca de superfície
                and Workspace:Raycast(hrp.Position + nrm * 2.2, dirU * 3.4, rp) ~= nil then
                newN = ahead.Normal
                target = ahead.Position + newN * standD
            elseif not centerHit then
                -- quina externa: a parede acaba e a superfície continua por trás dela (testa parede fina e grossa)
                for _, dep in ipairs({ 0.35, 1.0 }) do
                    local o = hrp.Position + dirU * 2.6 - nrm * (standD + dep)
                    local back = Workspace:Raycast(o, -dirU * 4.6, rp)
                    if back and back.Instance.CanCollide and back.Normal.Y < 0.6 and back.Normal:Dot(nrm) < 0.8
                        and back.Normal:Dot(dirU) > 0.4 then
                        newN = back.Normal
                        target = back.Position + newN * standD
                        break
                    end
                end
            end
            if newN then
                doSwitch(hrp, newN, target, dirU)
                return
            end
        end

        -- sem contato no peito por tempo demais: não deixa o boneco flutuar (sobe por cima, reagarra ou solta)
        if CLM.noC > 0.3 and not snapping then
            if dirU and dirU.Y > 0.1 and math.abs(nrm.Y) < 0.55 and tryMantle(hrp, hum, nrm, rp, true) then return end
            if os.clock() - CLM.swT > 0.8 then
                local r = findSurface(hrp, rp, dirU)
                if r then doSwitch(hrp, r.Normal, r.Position + r.Normal * standD, upW) return end
            end
            if CLM.noC > 0.9 then stopClimb(true, "sem contato") return end
        end

        local speed = run and CFG.WallRunSpeed or CFG.ClimbSpeed
        if CLM.mom > speed then speed = math.min(CLM.mom, CFG.MaxSpeed) end
        -- na quina só anda para o lado onde ainda há parede (não fica preso nem flutua para fora)
        local can = centerHit
        if dirU and hit and not can then
            for _, o in ipairs(wallAt) do
                if o.Magnitude > 0 and dirU:Dot(o) > 0.1 then can = true break end
            end
        end
        local tv = Vector3.zero
        if dirU and (snapping or (hit and can)) then tv = dirU * (speed * mag) end
        CLM.vel = CLM.vel:Lerp(tv, 1 - math.exp(-dt * 9))
        climbMove = tv.Magnitude > 0 and mag or 0
        -- o passo acompanha a velocidade real: mãos e pés andam no ritmo do movimento
        local spd = CLM.vel.Magnitude
        phase = phase + (dt * (spd * 0.36 * (1 - rk) + (spd > 1 and (6 + spd * 0.17) or 0) * rk))
        -- ressaltos (molduras, frisos): olha a parede onde está e logo à frente e se afasta o bastante para não enganchar
        local near = wallDist
        if dirU and hit then
            for _, k in ipairs({ 0, 1.4, 2.8 }) do
                local o = hrp.Position + dirU * k
                local r = Workspace:Raycast(o, -nrm * (wallDist + 0.5), rp)
                if r and r.Instance.CanCollide and r.Normal:Dot(nrm) > 0.5 then
                    near = math.min(near, math.max((r.Position - o):Dot(-nrm), wallDist - 2.2))
                end
            end
        end
        -- aproxima devagar e afasta na hora, para não ficar quicando entre a moldura e o fundo
        local last = CLM.near or near
        CLM.near = near < last and near or last + (near - last) * math.min(dt * 4, 1)
        local stand = (hit and not snapping) and math.clamp((CLM.near - standD) * 10, -8, 18) or 0
        hrp.AssemblyLinearVelocity = CLM.vel + (-nrm) * stand
        hrp.AssemblyAngularVelocity = Vector3.zero
        -- o corpo gira no plano para a direção em que você anda (a cabeça, ou o rosto correndo, aponta para onde vai)
        if dirU and mag > 0.15 then
            CLM.idle = 0
            CLM.up = CLM.up:Lerp(dirU, 1 - math.exp(-dt * 7))
            if CLM.up.Magnitude < 0.2 then CLM.up = dirU end
        else
            CLM.idle = CLM.idle + (dt)
            -- parado: volta devagar para a cabeça para cima
            if CLM.idle > 0.5 then
                CLM.up = CLM.up:Lerp(upW, 1 - math.exp(-dt * 2.5))
                if CLM.up.Magnitude < 0.2 then CLM.up = upW end
            end
        end
        local u = CLM.up - nrm * CLM.up:Dot(nrm)
        u = u.Magnitude > 1e-3 and u.Unit or upW
        local pos = hrp.Position
        if snapping then pos = pos:Lerp(CLM.snap, 1 - math.exp(-dt * 22)) end
        -- engatinhando: peito na parede. Correndo: pés na parede, cabeça para fora, rosto para onde vai
        local cfCrawl = CFrame.lookAt(pos, pos - nrm, u)
        if rk > 0.02 then
            hrp.CFrame = cfCrawl:Lerp(CFrame.lookAt(pos, pos + u, nrm), rk * rk * (3 - 2 * rk))
        else
            hrp.CFrame = cfCrawl
        end

    else
        -- mergulho (swan dive): ganha velocidade caindo, depois do swing jump ou segurando C
        diving = false
        -- mergulho é liga/desliga: depois de ter mergulhado no ar, ao pousar ele desliga sozinho
        if air then
            if diveHold then DV.armed = true end
        elseif DV.armed then
            diveHold, DV.armed = false, false
        end
        if air and (diveHold or diveT > 0) then
            local gy = groundY(hrp)
            if not (gy and hrp.Position.Y - gy < 14) then
                diving = true
                local v = vel + V(0, -CFG.DiveAccel * dt, 0) + headingOf(hrp) * CFG.DiveFwd * dt
                hrp.AssemblyLinearVelocity = capSpeed(v, CFG.MaxSpeed + 25)
                local fh = V(v.X, 0, v.Z)
                if fh.Magnitude > 8 then hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + fh) end
            end
        end
        if diveT > 0 then diveT = diveT - (dt) end
        -- parado em qualquer superfície entre 45 e 180 graus (chão plano ou rampa de até 45): fica agachado
        local onEdge = false
        if mode == "none" and not air and not diving then
            local fv = V(vel.X, 0, vel.Z)
            if fv.Magnitude < 2.5 and hum.MoveDirection.Magnitude < 0.1 then
                local r0 = Workspace:Raycast(hrp.Position, V(0, -(hum.HipHeight + hrp.Size.Y / 2 + 3), 0), getParams())
                onEdge = r0 ~= nil and r0.Normal.Y >= CFG.EdgeMinNy
            end
        end
        CLG.e.t = onEdge and (CLG.e.t + dt) or 0
        local ekT = onEdge and math.clamp((CLG.e.t - CFG.EdgeWait) / 0.3, 0, 1) or 0
        CLG.e.k = CLG.e.k + (ekT - CLG.e.k) * math.min(dt * 9, 1)
        -- bateu numa parede no ar ou correndo: corre nela
        if air or sprintHeld or sprintToggle then
            local fh = V(vel.X, 0, vel.Z)
            local d = fh.Magnitude > 10 and fh or hum.MoveDirection
            tryWall(hrp, hum, d)
        end
        if mode == "none" and not air then walkWall(hrp, hum, dt) else CLM.grab = 0 end
    end
end

table.insert(conns, RunService.Heartbeat:Connect(function(dt)
    if not alive then return end
    local ok, err = pcall(mainStep, dt)
    if not ok then statusMsg = "erro: " .. tostring(err):sub(1, 90) end
end))

-- ===== animações =====
-- Mexem no C0 dos Motor6D (o Animator do jogo mexe em Transform, então os dois somam sem brigar).
-- Cada rotação é aplicada no espaço do pai da junta, igual em R6 e R15: +X levanta o membro para a frente,
-- +Z move o membro para +X (no direito é "abrir", no esquerdo é "fechar").
local JN = {
    -- nome da junta OU nome da peça que ela move (Part1): cobre R15, R6 e rigs com nomes diferentes
    RS = { "RightShoulder", "Right Shoulder", "RightUpperArm", "Right Arm" },
    LS = { "LeftShoulder", "Left Shoulder", "LeftUpperArm", "Left Arm" },
    RE = { "RightElbow", "RightLowerArm" }, LE = { "LeftElbow", "LeftLowerArm" },
    RH = { "RightHip", "Right Hip", "RightUpperLeg", "Right Leg" },
    LH = { "LeftHip", "Left Hip", "LeftUpperLeg", "Left Leg" },
    RK = { "RightKnee", "RightLowerLeg" }, LK = { "LeftKnee", "LeftLowerLeg" },
    WA = { "Waist", "UpperTorso" }, NK = { "Neck", "Head" }, RT = { "Root", "RootJoint", "LowerTorso" },
    -- só existem no R15: pé (tornozelo) e mão (punho)
    RA = { "RightAnkle", "RightFoot" }, LA = { "LeftAnkle", "LeftFoot" },
    RW = { "RightWrist", "RightHand" }, LW = { "LeftWrist", "LeftHand" },
}
local joints = {}
local dbgMotors = ""
local windK = 0
local trails = {}

local function same(a, b)
    return (a.Position - b.Position).Magnitude < 0.002 and a.LookVector:Dot(b.LookVector) > 0.999999 and a.UpVector:Dot(b.UpVector) > 0.999999
end

local function applyJoint(j)
    local o = j.cur
    local R = CFrame.Angles(o.X, o.Y, o.Z)
    local b = j.base
    local rot = b - b.Position
    local off = j.off or Vector3.zero
    local v, cur
    if j.kind == "c0" then
        v = CFrame.new(b.Position + off) * R * rot        -- rotação (e deslocamento) no espaço do pai
        cur = j.m.C0
        if not same(cur, v) then j.m.C0 = v end
    else
        v = rot:Inverse() * CFrame.new(off) * R * rot     -- AnimationConstraint: converte para o espaço da junta
        cur = j.m.Transform
        if not same(cur, v) then j.m.Transform = v end
    end
    j.last = v
end

local function differs(a, b)
    return (a.Position - b.Position).Magnitude > 0.01 or a.LookVector:Dot(b.LookVector) < 0.9999 or a.UpVector:Dot(b.UpVector) < 0.9999
end

local function restoreJoints()
    for _, j in pairs(joints) do
        pcall(function()
            if j.m.Parent then
                if j.kind == "c0" then j.m.C0 = j.base else j.m.Transform = CFrame.new() end
            end
        end)
    end
end

local function clearTrails()
    for _, o in ipairs(trails) do pcall(function() o:Destroy() end) end
    trails = {}
end

local function setupTrails(char)
    clearTrails()
    if not char then return end
    local function mk(part)
        if not part then return end
        local a0 = Instance.new("Attachment", part)
        local a1 = Instance.new("Attachment", part)
        a0.Position, a1.Position = V(0, 0.6, 0), V(0, -0.6, 0)
        local tr = Instance.new("Trail")
        tr.Attachment0, tr.Attachment1 = a0, a1
        tr.Lifetime = 0.3
        tr.MinLength = 0.05
        tr.FaceCamera = true
        tr.LightEmission = 0.7
        tr.Color = ColorSequence.new(Color3.fromRGB(235, 245, 255))
        tr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
        tr.Enabled = false
        tr.Parent = part
        trails[#trails + 1] = tr
        trails[#trails + 1] = a0
        trails[#trails + 1] = a1
    end
    mk(char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm"))
    mk(char:FindFirstChild("LeftHand") or char:FindFirstChild("Left Arm"))
    mk(char:FindFirstChild("RightFoot") or char:FindFirstChild("Right Leg"))
    mk(char:FindFirstChild("LeftFoot") or char:FindFirstChild("Left Leg"))
    mk(char:FindFirstChild("Head"))
end

local bodyModel = nil

local function jointInfo(d)
    local ok, info = pcall(function()
        if d:IsA("Motor6D") or d:IsA("Weld") or d:IsA("ManualWeld") then
            local p0, p1 = d.Part0, d.Part1
            if p0 and p1 and p1:IsA("BasePart") and not (p1.Parent and p1.Parent:IsA("Accessory")) then
                return { m = d, p0 = p0, p1 = p1, kind = "c0", base = d.C0, w = (p0.CFrame * d.C0).Position, strong = d:IsA("Motor6D") }
            end
        elseif d:IsA("AnimationConstraint") then
            local a0, a1 = d.Attachment0, d.Attachment1
            if a0 and a1 and a0.Parent and a1.Parent and a1.Parent:IsA("BasePart") and not (a1.Parent.Parent and a1.Parent.Parent:IsA("Accessory")) then
                local base = a0.CFrame
                pcall(function() base = d.C0 end)
                return { m = d, p0 = a0.Parent, p1 = a1.Parent, kind = "tf", base = base, w = a0.WorldPosition, strong = true }
            end
        end
    end)
    return ok and info or nil
end

-- se o personagem do jogo não tem juntas (corpo visual separado), procura um modelo com juntas colado em você
local function findBodyModel(char, hrp)
    local op = OverlapParams.new()
    op.FilterType = Enum.RaycastFilterType.Exclude
    op.FilterDescendantsInstances = { char, fx }
    local parts = Workspace:GetPartBoundsInRadius(hrp.Position, 7, op)
    local seen, best, bestN = {}, nil, 0
    for i = 1, math.min(#parts, 60) do
        local a = parts[i]:FindFirstAncestorOfClass("Model")
        local hops = 0
        while a and hops < 4 do
            if not seen[a] then
                seen[a] = true
                local n = 0
                for _, d in ipairs(a:GetDescendants()) do
                    if d:IsA("Motor6D") or d:IsA("AnimationConstraint") then n = n + (1) end
                end
                local okS, sz = pcall(a.GetExtentsSize, a)
                if n >= 6 and okS and sz.Y <= 16 and n > bestN then best, bestN = a, n end
            end
            a = a.Parent and a.Parent:IsA("Model") and a.Parent or nil
            hops = hops + (1)
        end
    end
    return best
end

local function geoAssign(items, hrp)
    for _, it in ipairs(items) do it.rel = hrp.CFrame:PointToObjectSpace(it.w) end
    local isP1 = {}
    for _, it in ipairs(items) do isP1[it.p1] = it end
    local side = {}
    for _, it in ipairs(items) do if math.abs(it.rel.X) > 0.3 then side[#side + 1] = it end end
    local first, second = {}, {}
    for _, it in ipairs(side) do
        local par = isP1[it.p0]
        if par and math.abs(par.rel.X) > 0.3 then second[#second + 1] = it else first[#first + 1] = it end
    end
    table.sort(first, function(a, b) return a.rel.Y > b.rel.Y end)
    local out = {}
    local function put(key, it) if it and not joints[key] then out[key] = it end end
    for i, it in ipairs(first) do
        local right = it.rel.X > 0
        if i <= 2 then put(right and "RS" or "LS", it) elseif i <= 4 then put(right and "RH" or "LH", it) end
    end
    for _, it in ipairs(second) do
        for _, key in ipairs({ "RS", "LS", "RH", "LH" }) do
            local par = out[key] or (joints[key] and joints[key].info)
            if par and par.p1 == it.p0 then put(key:sub(1, 1) .. (key:sub(2, 2) == "S" and "E" or "K"), it) end
        end
    end
    local center = {}
    for _, it in ipairs(items) do if math.abs(it.rel.X) <= 0.3 and it.p0 ~= hrp then center[#center + 1] = it end end
    table.sort(center, function(a, b) return a.rel.Y > b.rel.Y end)
    if center[1] then put("NK", center[1]) end
    return out
end

local function bindJoints(char)
    restoreJoints()
    joints = {}
    bodyModel = nil
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local function collect(model)
        local list, hasStrong = {}, false
        for _, d in ipairs(model:GetDescendants()) do
            local info = jointInfo(d)
            if info then list[#list + 1] = info if info.strong then hasStrong = true end end
        end
        if hasStrong then
            local f = {}
            for _, it in ipairs(list) do if it.strong then f[#f + 1] = it end end
            return f
        end
        return list
    end
    local items = collect(char)
    if #items < 4 then
        local m = findBodyModel(char, hrp)
        if m then
            bodyModel = m
            items = collect(m)
        end
    end
    local model = bodyModel or char
    pcall(setupTrails, model)
    -- 1) por nome: da junta ou da peça que ela move
    for key, names in pairs(JN) do
        for _, it in ipairs(items) do
            if table.find(names, it.m.Name) then joints[key] = { m = it.m, base = it.base, cur = Vector3.zero, kind = it.kind, info = it } break end
        end
        if not joints[key] then
            for _, it in ipairs(items) do
                if table.find(names, it.p1.Name) then joints[key] = { m = it.m, base = it.base, cur = Vector3.zero, kind = it.kind, info = it } break end
            end
        end
    end
    -- 2) o que faltou, pela posição das juntas no corpo (braços em cima, pernas embaixo, pescoço no centro)
    local n = 0
    for _ in pairs(joints) do n = n + (1) end
    if n < 8 and #items >= 4 then
        local ok, extra = pcall(geoAssign, items, hrp)
        if ok and extra then
            for key, it in pairs(extra) do
                if not joints[key] then joints[key] = { m = it.m, base = it.base, cur = Vector3.zero, kind = it.kind, info = it } end
            end
        end
    end
    local counts = {}
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("Motor6D") or d:IsA("Weld") or d:IsA("ManualWeld") or d:IsA("AnimationConstraint") then
            counts[d.ClassName] = (counts[d.ClassName] or 0) + 1
        end
    end
    local cs = {}
    for k, v in pairs(counts) do cs[#cs + 1] = k .. ":" .. v end
    local ks = {}
    for key in pairs(joints) do ks[#ks + 1] = key end
    table.sort(ks)
    dbgMotors = (bodyModel and ("corpo=" .. bodyModel.Name .. " ") or "") .. table.concat(cs, " ") .. " [" .. table.concat(ks, " ") .. "]"
end

-- relatório do personagem (vai para o console e, se não achar juntas, para a área de transferência)
local function dumpChar()
    local char = LP.Character
    if not char then return "sem personagem" end
    local L = { "personagem: " .. char:GetFullName() }
    for _, c in ipairs(char:GetChildren()) do L[#L + 1] = "  " .. c.ClassName .. " " .. c.Name end
    local cls = {}
    for _, d in ipairs(char:GetDescendants()) do cls[d.ClassName] = (cls[d.ClassName] or 0) + 1 end
    local cl = {}
    for k, v in pairs(cls) do cl[#cl + 1] = k .. "=" .. v end
    table.sort(cl)
    L[#L + 1] = "classes: " .. table.concat(cl, ", ")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp then
        L[#L + 1] = "hrp size: " .. tostring(hrp.Size)
        local op = OverlapParams.new()
        op.FilterType = Enum.RaycastFilterType.Exclude
        op.FilterDescendantsInstances = { char, fx }
        local seen = {}
        for _, p in ipairs(Workspace:GetPartBoundsInRadius(hrp.Position, 8, op)) do
            local m = p:FindFirstAncestorOfClass("Model")
            if m and not seen[m] and #seen < 12 then seen[m] = true seen[#seen + 1] = m:GetFullName() end
        end
        L[#L + 1] = "modelos perto de você: " .. table.concat(seen, " | ")
    end
    L[#L + 1] = "juntas ligadas: " .. dbgMotors
    return table.concat(L, "\n")
end

-- braço apontando para um ponto do mundo (vale para os dois lados); lean = inclinação do corpo para a frente
local function reach(hrp, worldPos, lean)
    local d = hrp.CFrame:PointToObjectSpace(worldPos)
    if d.Magnitude < 0.1 then return V(2.4, 0, 0.2) end
    local e = math.atan2(d.Y, math.sqrt(d.X * d.X + d.Z * d.Z))
    local yaw = math.atan2(d.X, -d.Z)
    return V(math.pi / 2 + e + (lean or 0), 0, math.clamp(yaw, -1, 1) * 0.5)
end
-- braço apontando exatamente para um ponto do mundo, inclusive acima/atrás (fim do arco); lean = inclinação do tronco
local function aimArm(hrp, worldPos, lean)
    local d = hrp.CFrame:PointToObjectSpace(worldPos)
    if d.Magnitude < 0.1 then return V(2.4, 0, 0.2) end
    local n = d.Unit
    local x = math.atan2(-n.Z, -n.Y)              -- 0 = braço para baixo, pi/2 = para a frente, pi = para cima
    if x < -math.pi / 2 then x = x + (math.pi * 2) end  -- sem salto de volta quando o ponto passa por cima da cabeça
    return V(x + (lean or 0), 0, math.asin(math.clamp(n.X, -0.9, 0.9)))
end
-- posição "para fora" espelhada (direito +Z, esquerdo -Z)
local function out(right, x, z) return V(x, 0, right and z or -z) end

local testName, testUntil = nil, 0
local poseName = "-"

-- puxão saindo do CHÃO: agacha, pula esticado com os braços lá em cima, e no ar junta as pernas em direção
-- à cabeça enquanto os dois braços são puxados para baixo e ficam com o cotovelo em 90 graus: braço de cima
-- (ombro até o cotovelo) na vertical, antebraço na horizontal, um de cada lado: |_ e _|
function PULL.applyGround(P, pu, ls, le, re, rs)
    local function sm(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
    -- linha do tempo (pu = t / PullTime; pulo físico em ~0.17, ápice ~0.55, teia puxa em ~0.77)
    local crouch = sm(pu / 0.17) * (1 - sm((pu - 0.17) / 0.1))      -- agacha antes de saltar
    local up     = sm((pu - 0.15) / 0.2) * (1 - sm((pu - 0.4) / 0.12))  -- subindo: braços lá em cima
    local tuck   = sm((pu - 0.38) / 0.2)                            -- no ar: pernas até a cabeça + braços puxados
    local wgt = 1 - sm((pu - 0.8) / 0.2)
    local K = {}
    local lean = 0.5 * crouch - 0.2 * up + 0.55 * tuck
    K.RT = V(-lean, 0, 0)
    K.WA = V(-0.3 * crouch - 0.1 * up - 0.45 * tuck, 0, 0)
    K.NK = V(0.1 + 0.45 * up - 0.2 * tuck, 0, 0)
    -- braços: atrás/baixo ao agachar -> altos no pulo -> |_ (cotovelo 90) ao encolher
    local function arm(side)
        local x = -0.5 * crouch + 2.7 * up + 0.05 * tuck
        local sh = V(x - 0.0 * (1 - up - tuck), 0, side * (0.2 + 0.15 * up))
        local el = 0.2 + 0.6 * crouch + 1.37 * tuck
        return sh, el
    end
    local shR, elR = arm(1)  local shL, elL = arm(-1)
    K.RS, K.RE, K.LS, K.LE = shR, V(elR, 0, 0), shL, V(elL, 0, 0)
    -- pernas: agachado -> esticadas no pulo -> joelhos até o peito/cabeça
    local hip = 1.1 * crouch + 0.0 * up + 1.7 * tuck
    local kn  = -(0.4 + 1.6 * crouch + 0.1 * up + 0.95 * tuck)
    K.RH = V(hip + lean, 0, 0.1)    K.LH = V(hip - 0.1 + lean, 0, -0.1)
    K.RK = V(math.min(kn, 0), 0, 0) K.LK = V(math.min(kn + 0.1, 0), 0, 0)
    K.RA = V(-0.5 * up - 0.2, 0, 0) K.LA = V(-0.5 * up - 0.2, 0, 0)
    for key, v in pairs(K) do
        P[key] = (P[key] or Vector3.zero):Lerp(v, wgt)
    end
end

-- puxão na corda (tecla Q): é de BAIXO PARA CIMA. O braço da teia começa embaixo, atrás do corpo, com o
-- cotovelo dobrado e o corpo encolhido; num tranco o braço sobe até o ponto mirado esticando o cotovelo,
-- o corpo estica para cima (peito abre, pernas esticam) e depois as pernas ficam para trás. O braço livre
-- desce de contrapeso. No chão começa agachado e as pernas empurram junto com o puxão.
function PULL.apply(P, pu, fromAir, webRight, ls, le, re)
    if pu >= 1 then return end
    if not fromAir then return PULL.applyGround(P, pu, ls, le, re, webRight and "RS" or "LS") end
    local function sm(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
    local rs = webRight and "RS" or "LS"
    local side = webRight and 1 or -1
    local wind = sm(pu / 0.3)
    local yank = sm((pu - 0.3) / 0.3)
    local back = sm((pu - 0.62) / 0.3)
    local wgt = 1 - sm((pu - 0.78) / 0.22)
    local lean = -0.3 * wind + 0.9 * yank   -- no ar: puxa de CIMA para BAIXO, o corpo dobra para a frente
    local K = {}
    K.RT = V(-lean, 0, 0)
    K.WA = V(-0.05 - 0.5 * yank, 0, 0)
    K.NK = V(0.35 + 0.2 * yank, 0, 0)
    -- braço da teia: embaixo/atrás -> sobe até o ponto
    local pulled = V(0.35, 0, side * 0.25)
    K[rs] = (P[rs] or pulled):Lerp(pulled, yank)
    K[re] = V(0.1 + 2.0 * yank, 0, 0)
    -- braço livre: à frente na preparação, desce para trás no tranco
    K[ls] = V(1.2 - 1.8 * yank, 0, -side * (0.4 + 0.2 * yank))
    K[le] = V(0.5 + 0.4 * yank, 0, 0)
    local hr, hl, kr, kl
    if fromAir then
        -- no ar as pernas NÃO dobram: ficam quase retas, soltas, e vão para trás com o puxão
        hr = 0.1 - 0.4 * yank + 0.35 * back   hl = 0.05 - 0.5 * yank + 0.3 * back
        kr = -(0.15 + 0.1 * back)             kl = -(0.2 + 0.1 * back)
    else
        local cr = wind * (1 - yank)
        hr = 0.2 + 1.0 * cr - 0.3 * yank + 0.7 * back   hl = 0.1 + 1.0 * cr - 0.4 * yank + 0.6 * back
        kr = -(0.3 + 1.8 * cr + 1.0 * back) kl = -(0.3 + 1.8 * cr + 0.9 * back)
    end
    K.RH = V(hr + lean, 0, 0.1)   K.LH = V(hl + lean, 0, -0.1)
    K.RK = V(math.min(kr, 0), 0, 0) K.LK = V(math.min(kl, 0), 0, 0)
    K.RA = V(-0.5 * yank - 0.2, 0, 0)  K.LA = V(-0.5 * yank - 0.2, 0, 0)
    for key, v in pairs(K) do
        P[key] = (P[key] or Vector3.zero):Lerp(v, wgt)
    end
end

local function buildPose(name, hrp, aimAt)
    CLG.w = 0
    local t = os.clock()
    local P = {}
    local R = swingRight
    local D = math.clamp(CFG.Drama or 1, 0, 2)
    if name == "swing" then
        -- a pose segue o arco do pêndulo: th < 0 = ainda atrás do ponto (descendo), 0 = no fundo (mais rápido), > 0 = subindo do outro lado
        local vel = hrp.AssemblyLinearVelocity
        local th, sp
        if mode == "swing" and swingA and swingHeading then
            local past = (hrp.Position.X - swingA.X) * swingHeading.X + (hrp.Position.Z - swingA.Z) * swingHeading.Z
            th = math.atan2(past, swingA.Y - hrp.Position.Y)
            sp = math.clamp(vel.Magnitude / 105, 0, 1)
        else
            th, sp = math.sin(t * 1.3), 0.8   -- teste de poses: passa pelo arco inteiro
        end
        local c = PULL.swSample(th)
        CLG.w = math.clamp((CFG.SwingDrama or 1) - 1, 0, 1) * 2   -- dramático: deixa joelho/cotovelo passarem do limite normal do R15
        local fast = math.clamp(sp * 1.5, 0, 1)
        local lean = c[2]
        if lean > 0 then lean = lean * (0.45 + 0.55 * fast) end   -- devagar não deita tanto no fundo do arco
        local wa = c[3]
        local chest = lean - wa
        local sw = math.sin(t * 4.2)
        local rs, ls, re, le, rw, lw = "RS", "LS", "RE", "LE", "RW", "LW"   -- rs/rw = braço e punho da teia
        if not R then rs, ls, re, le, rw, lw = "LS", "RS", "LE", "RE", "LW", "RW" end
        -- braço da teia: estica e aponta para o ponto de fixação, mesmo quando ele fica atrás
        -- puxão da corda logo depois de prender: só o braço da teia puxa (cotovelo dobra e volta) e o corpo cai junto para a frente
        P[rs] = aimArm(hrp, aimAt, chest)
        P[re] = V(0.1, 0, 0)
        -- braço livre, pernas e pés: chaves medidas do filme (ângulos do mundo convertidos para o corpo)
        P[ls] = out(not R, math.min(c[8] + chest + 0.06 * D * sw, math.pi + 0.15), c[9])
        P[le] = V(c[10], 0, 0)
        P[rw] = out(R ~= false, 0, 0.3 + 0.15 * D)
        P[lw] = out(R == false, 0, 0.2)
        local sc = 0.05 * D * sw
        P.RH = V(c[4] + lean + sc, 0, 0.12)   P.LH = V(c[5] + lean - sc, 0, -0.12)
        P.RK = V(c[6] - sc, 0, 0)            P.LK = V(c[7] + sc, 0, 0)
        local pt = math.clamp(-c[4] / 1.2, 0, 1)                -- pernas para trás: pontas esticadas
        local up = math.clamp(c[4] / 1.6, 0, 1)                 -- encolhido: pé para cima
        P.RA = V(-0.7 * pt + 0.3 * up, 0, 0)   P.LA = V(-0.7 * pt + 0.3 * up, 0, 0)
        P.RT = V(-lean, 0, 0)
        P.WA = V(wa, 0, 0)
        P.NK = V(math.clamp(0.8 * chest, -0.5, 1.1), 0, 0)   -- a cabeça segue olhando para a frente
    elseif name == "fail" then
        -- cena da primeira teia: ver FF.kf. Os estalos do pulso (3x) acontecem enquanto a mão está levantada.
        local k = (testName == "fail") and (os.clock() - (FF.testT0 or 0)) or FF.t
        local kk = k * 5 / math.max(CFG.FirstFailTime, 0.5)
        local kf = FF.kf
        local a, b = kf[#kf], kf[#kf]
        for i = 1, #kf - 1 do
            if kk <= kf[i + 1].t then a, b = kf[i], kf[i + 1] break end
        end
        local u = b.t > a.t and math.clamp((kk - a.t) / (b.t - a.t), 0, 1) or 1
        u = u * u * (3 - 2 * u)
        local function L(f) return a[f] + (b[f] - a[f]) * u end
        local armUp = math.clamp(L("ws") / 2.3, 0, 1)
        local fl = (FF.flick(kk, 1.05) + 1.25 * FF.flick(kk, 1.9) + FF.flick(kk, 2.35)) * armUp
        local tremble = math.sin(t * 22) * 0.04 * armUp
        local webRight = not R
        local rs, ls, re, le = "RS", "LS", "RE", "LE"
        if not webRight then rs, ls, re, le = "LS", "RS", "LE", "RE" end
        P[rs] = V(L("ws") + tremble - 0.3 * fl, 0, webRight and L("wz") or -L("wz"))
        P[re] = V(L("we") + fl, 0, 0)
        P[ls] = V(L("fs"), 0, webRight and -L("fz") or L("fz"))
        P[le] = V(L("fe"), 0, 0)
        local lg = L("lg")
        P.RH = V(0.18 * lg, 0, 0.1 * lg)   P.LH = V(-0.12 * lg, 0, -0.1 * lg)
        P.RK = V(-0.3 * lg, 0, 0)          P.LK = V(-0.12 * lg, 0, 0)
        P.RT = V(L("rt") + 0.12 * fl, 0, 0)
        P.WA = V(L("wa"), 0, 0)
        P.NK = V(L("nk"), L("ny") * math.sin(t * 4.5) * 0.3, 0)
    elseif name == "zip" then
        -- puxado até o ponto (filme 10,3 a 11,1 s, visto de baixo): primeiro ENCOLHE em "sapo" (coxas para cima e abertas
        -- para os lados, canelas penduradas, tronco em pé, braço da teia lá no alto e o livre aberto para o lado); depois o
        -- tranco da teia ESTICA o corpo: tronco dobra na direção do ponto (canivete), pernas vão esticadas para trás,
        -- uma ainda dobrada, braço livre também para a frente.
        local rs, ls, rw, lw = "RS", "LS", "RW", "LW"
        if not R then rs, ls, rw, lw = "LS", "RS", "LW", "RW" end
        local g = CFG.SwingDrama or 1
        local d = aimAt and (aimAt - hrp.Position) or V(0, 0, -1)
        local hz = math.sqrt(d.X * d.X + d.Z * d.Z)
        local elev = math.atan2(d.Y, math.max(hz, 0.01))
        local zt
        if testName == "zip" or testName == "pull" or testName == "pullg" then zt = (t % 1.6) - 0.4
        else zt = os.clock() - (ZP.go or 0) end
        local s1 = math.clamp((zt - 0.3) / 0.3, 0, 1)
        s1 = s1 * s1 * (3 - 2 * s1)                                  -- 0 = sapo encolhido, 1 = esticado (canivete)
        local sw = math.sin(t * 9) * 0.06 * g
        -- tronco: em pé no sapo; esticado, deita na direção do ponto e dobra a cintura para a frente
        local lean = (0.15) * (1 - s1) + math.clamp(math.pi / 2 - elev, 0.25, 1.6) * 0.8 * s1
        local wa = -0.2 * (1 - s1) - 0.45 * g * s1
        local chest = lean - wa
        P[rs] = reach(hrp, aimAt, chest)
        P[ls] = out(R == false, (0.35 + chest * 0.3) * (1 - s1) + math.min(math.pi / 2 + elev + chest - 0.4, math.pi + 0.2) * s1,
            (1.55 + 0.15 * g) * (1 - s1) + 0.4 * s1)
        P.RE = V(0.1, 0, 0)  P.LE = V(0.45 * (1 - s1) + 0.2 * s1, 0, 0)
        P[rw] = out(R ~= false, 0, 0.35)   P[lw] = out(R == false, 0, 0.25)
        -- pernas: sapo (coxa alta e aberta, joelho bem dobrado) -> esticadas para trás, uma dobrada
        local th = (1.35 * g) * (1 - s1)
        local ab = 0.75 * g * (1 - s1) + 0.08 * s1
        P.RH = V(th + (-0.15 + sw) * s1 + lean * 0.0, 0, ab)
        P.LH = V(th * 0.9 + (-0.35 - sw) * s1, 0, -ab)
        P.RK = V(-(1.9 * g) * (1 - s1) - 0.15 * s1, 0, 0)
        P.LK = V(-(1.75 * g) * (1 - s1) - 0.8 * g * s1, 0, 0)
        P.RA = V(-0.3 - 0.5 * s1, 0, 0)  P.LA = V(-0.3 - 0.5 * s1, 0, 0)
        P.RT = V(-lean, 0, 0)  P.WA = V(wa, 0, 0)  P.NK = V(math.clamp(0.3 + 0.7 * chest * s1, 0, 1.4), 0, 0)
        CLG.w = math.clamp(g - 1, 0, 1) * 2
        -- puxão da corda do filme (1,3 a 2,3 s) logo ao começar o zip; depois entra a pose do zip
        local re, le = "RE", "LE"
        if not R then re, le = "LE", "RE" end
        local pu
        if testName == "pull" or testName == "pullg" then pu = (t % 1.6) / CFG.PullTime
        elseif mode == "zip" then pu = (os.clock() - zipStart) / CFG.PullTime end
        if pu then PULL.apply(P, pu, (testName == "pull") or (testName ~= "pullg" and PULL.air), R ~= false, ls, le, re) end
    elseif name == "climb" then
        -- engatinhando na parede como o Homem-Aranha: peito colado, braços e joelhos bem abertos,
        -- passada em diagonal (braço direito + perna esquerda juntos). O corpo gira no plano da parede.
        local p = (testName == "climb") and (t * 8) or phase
        local mv = (testName == "climb") and 1 or math.clamp(climbMove, 0, 1)
        local sn = math.sin(p)
        -- braços: um alcança para cima e para fora (cotovelo esticado), o outro puxa (cotovelo dobrado)
        P.RS = V(2.45 + 0.5 * sn * mv, 0, 0.85 + 0.2 * sn * mv)
        P.LS = V(2.45 - 0.5 * sn * mv, 0, -(0.85 - 0.2 * sn * mv))
        P.RE = V(0.85 - 0.55 * sn * mv, 0, 0)
        P.LE = V(0.85 + 0.55 * sn * mv, 0, 0)
        -- pernas: joelhos abertos, a perna levantada é a do lado oposto ao braço que alcança
        P.RH = V(1.15 - 0.4 * sn * mv, 0, 0.8 - 0.15 * sn * mv)
        P.LH = V(1.15 + 0.4 * sn * mv, 0, -(0.8 + 0.15 * sn * mv))
        P.RK = V(-1.6 + 0.35 * sn * mv, 0, 0)
        P.LK = V(-1.6 - 0.35 * sn * mv, 0, 0)
        -- tronco: quadril balança e ombros giram com o passo; a cabeça olha para onde vai
        P.RT = V(0.05, 0, sn * 0.07 * mv)
        P.WA = V(0.1, -sn * 0.18 * mv, 0)
        P.NK = V(0.6, sn * 0.1 * mv, 0)
        -- parado na parede: peito para a parede, as duas pernas dobradas em zigue-zague e a coluna curvada (ver C abaixo)
        local onWall = wallNormal.Y > -0.7   -- não faz a pose agachada no teto
        local iw = (testName == "cling") and 1 or ((onWall and math.clamp((CLM.idle - 0.2) / 0.4, 0, 1) or 0) * (1 - mv))
        if iw > 0 then
            iw = iw * iw * (3 - 2 * iw)
            CLG.w = iw
            local br = math.sin(t * 1.7) * 0.04
            -- agachado do herói, medido do print num modelo 3D do R15 (no chão: tronco 0,55 rad à frente, peito mais 0,45):
            -- braço da teia reto até a superfície na frente do peito, o outro aberto para o lado com o antebraço para cima,
            -- pernas abertas em "sapo" (coxa para o lado e à frente, canela descendo) e a cabeça levantada.
            -- Na parede o "chão" é a parede: o tronco gira +90 graus (RT) e todo o resto fica igual em relação ao corpo.
            local C = {
                RS = V(1.15, 0, -0.25),      LS = V(2.35, 0, -1.5),
                RE = V(0.05, 0, 0),          LE = V(1.6, 0, 0),
                RW = V(0, 0, 0.2),           LW = V(0, 0, -0.2),
                RH = V(1.45, 0, 1.05),       LH = V(1.45, 0, -1.05),
                RK = V(-1.15, 0, 0),         LK = V(-1.15, 0, 0),
                RA = V(0.35, 0, 0),          LA = V(0.35, 0, 0),
                RT = V(-0.55 + math.pi / 2 + br, 0, 0),  WA = V(-0.45, 0.05, 0),  NK = V(1.0, 0, 0),
            }
            local right = ((swingRight ~= false) ~= (CFG.ClingFlip == true))   -- ClingFlip = true espelha o lado
            local single = { RT = true, WA = true, NK = true }
            local swapL = { R = "L", L = "R" }
            for key, v in pairs(C) do
                local k2, v2 = key, v
                if not right then
                    if single[key] then v2 = V(v.X, -v.Y, -v.Z)
                    else k2 = swapL[key:sub(1, 1)] .. key:sub(2) v2 = V(v.X, -v.Y, -v.Z) end
                end
                P[k2] = (P[k2] or Vector3.zero):Lerp(v2, iw)
            end
        end
    elseif name == "mantle" then
        -- subindo por cima da borda: mãos empurrando para baixo, um joelho já no telhado
        local k = math.clamp((CLM.mant and CLM.mant.t or 0) / 0.34, 0, 1)
        P.RS = V(-0.9 + 1.2 * k, 0, 0.45)  P.LS = V(-0.9 + 1.2 * k, 0, -0.45)
        P.RE = V(0.9 - 0.5 * k, 0, 0)      P.LE = V(0.9 - 0.5 * k, 0, 0)
        P.RH = V(1.35 - 0.9 * k, 0, 0.12)  P.LH = V(0.25, 0, -0.12)
        P.RK = V(-1.5 + 1.1 * k, 0, 0)     P.LK = V(-0.5, 0, 0)
        P.RT = V(-0.5 + 0.4 * k, 0, 0)     P.WA = V(-0.15, 0, 0)  P.NK = V(0.3, 0, 0)
    elseif name == "wallrun" then
        -- correndo pela parede: pés na parede, passada larga e braços batendo, corpo inclinado para onde vai
        local p = (testName == "wallrun") and (t * 13) or phase
        local mv = (testName == "wallrun") and 1 or math.clamp(climbMove, 0, 1)
        local sn, cs = math.sin(p) * mv, math.cos(p) * mv
        P.RS = V(0.1 + 1.05 * sn, 0, 0.14)
        P.LS = V(0.1 - 1.05 * sn, 0, -0.14)
        P.RE = V(0.35 + 1.0 * mv + 0.3 * sn, 0, 0)
        P.LE = V(0.35 + 1.0 * mv - 0.3 * sn, 0, 0)
        -- pernas em contratempo com os braços; o joelho dobra quando a perna vem para a frente
        P.RH = V(0.15 - 1.0 * sn, 0, 0.06)
        P.LH = V(0.15 + 1.0 * sn, 0, -0.06)
        P.RK = V(-(0.2 + mv * (0.8 - 0.75 * cs)), 0, 0)
        P.LK = V(-(0.2 + mv * (0.8 + 0.75 * cs)), 0, 0)
        P.RT = V(-0.1 - 0.3 * mv, 0, sn * 0.05)
        P.WA = V(-0.05, -sn * 0.22, 0)
        P.NK = V(0.15 + 0.2 * mv, -sn * 0.08, 0)
    elseif name == "airzip" then
        -- web zip no ar: as duas mãos disparando para a frente
        P.RS = V(1.9, 0, 0.9 + 0.1 * D)  P.LS = V(1.9, 0, -(0.9 + 0.1 * D))
        P.RE = V(0.2, 0, 0)    P.LE = V(0.2, 0, 0)
        P.RW = V(0, 0, 0.4)    P.LW = V(0, 0, -0.4)
        P.RH = V(-0.3 - 0.15 * D, 0, 0.1) P.LH = V(-0.5 - 0.15 * D, 0, -0.1)
        P.RK = V(-0.5 - 0.3 * D, 0, 0)    P.LK = V(-0.7 - 0.3 * D, 0, 0)
        P.RA = V(-0.5, 0, 0)   P.LA = V(-0.5, 0, 0)
        P.RT = V(-0.6, 0, 0)   P.NK = V(0.6, 0, 0)
    elseif name == "release" then
        -- soltura (filme): a teia corta e ele sobe encolhido, corpo inclinado para baixo e joelhos junto da cabeça.
        -- Sem fase "aberta": a pose é a mesma da subida no ar e só a queda (pose "air") a desfaz, aos poucos.
        local sw = math.sin(t * 7) * 0.05
        for key, v in pairs(PULL.tuck) do P[key] = v * PULL.tg() end
        CLG.w = math.clamp((CFG.SwingDrama or 1) - 1, 0, 1) * 2
        P.RS = P.RS + V(sw, 0, 0)  P.LS = P.LS - V(sw, 0, 0)
        P.RW = V(0, 0, 0.3)    P.LW = V(0, 0, -0.3)
    elseif name == "air" then
        -- no ar: subindo fica aberto e recolhido; caindo, o corpo inclina mais quanto mais rápido cai
        -- e perto do chão endireita, abre os braços e estica as pernas para o pouso
        local vy, h = AIR.vy, AIR.h
        local f = math.clamp((-vy - 8) / 95, 0, 1)
        local w = math.clamp((-vy + 6) / 40, 0, 1)
        local near = math.clamp(1 - (h - 6) / 18, 0, 1) * math.clamp((-vy - 20) / 40, 0, 1)
        local lean = (0.22 + 1.18 * f) * (1 - 0.88 * near)
        local armUp = (1.7 + 0.5 * f) * (1 - near) + 1.2 * near
        local armOut = 0.8 + 0.25 * f + 0.25 * near
        -- subindo = a pose encolhida da soltura (nada de abrir do nada); a queda vai desfazendo ela aos poucos (w)
        P.RT = (PULL.tuck.RT * PULL.tg()):Lerp(V(-lean, 0, 0), w)
        P.WA = (PULL.tuck.WA * PULL.tg()):Lerp(V(-0.05 - 0.12 * f, 0, 0), w)
        P.NK = (PULL.tuck.NK * PULL.tg()):Lerp(V(0.2 + 0.95 * f * (1 - near), 0, 0), w)
        P.RS = (PULL.tuck.RS * PULL.tg()):Lerp(V(armUp, 0, armOut), w)
        P.LS = (PULL.tuck.LS * PULL.tg()):Lerp(V(armUp, 0, -armOut), w)
        P.RE = (PULL.tuck.RE * PULL.tg()):Lerp(V(0.3, 0, 0), w)  P.LE = (PULL.tuck.LE * PULL.tg()):Lerp(V(0.3, 0, 0), w)
        P.RW = V(0, 0, 0.3)  P.LW = V(0, 0, -0.3)
        P.RA = (PULL.tuck.RA * PULL.tg()):Lerp(V(-0.55 + 0.85 * near, 0, 0), w)   -- caindo: pé esticado; perto do chão, pé levantado para o pouso
        P.LA = P.RA
        P.RH = (PULL.tuck.RH * PULL.tg()):Lerp(V(-0.15 - 0.3 * f + 0.7 * near, 0, 0.12), w)
        P.LH = (PULL.tuck.LH * PULL.tg()):Lerp(V(-0.3 - 0.3 * f + 0.55 * near, 0, -0.12), w)
        P.RK = (PULL.tuck.RK * PULL.tg()):Lerp(V(-0.25 - 0.35 * f - 0.15 * near, 0, 0), w)
        P.LK = (PULL.tuck.LK * PULL.tg()):Lerp(V(-0.35 - 0.35 * f - 0.2 * near, 0, 0), w)
    elseif name == "land" then
        -- pouso agachado: no toque o corpo desce de uma vez (c = 1), segura e levanta junto com o fim do tempo
        local _, _, hum = refs()
        local prog = math.clamp(1 - AIR.landT / AIR.landDur, 0, 1)
        local c = 1
        if prog > 0.42 then
            local x = (prog - 0.42) / 0.58
            c = 1 - x * x * (3 - 2 * x)
        end
        local lk = AIR.landK
        local a = (0.7 + 0.55 * lk) * c
        local L = hum and math.clamp((hum.HipHeight + hrp.Size.Y / 2 - 0.25) / 2, 0.8, 2.2) or 1.3
        -- a raiz desce o quanto as pernas dobradas encurtam, para o pé continuar no chão
        AIR.dropT = 2 * L * (1 - math.cos(a) * math.cos(0.18 * c)) * 0.92
        AIR.dipT = c * (0.2 + 0.4 * lk)
        P.RH = V(a + 0.12 * c, 0, 0.14)   P.LH = V(a - 0.1 * c, 0, -0.14)
        P.RK = V(-2 * a - 0.1 * c, 0, 0)  P.LK = V(-2 * a + 0.1 * c, 0, 0)
        P.RT = V(-0.18 * c, 0, 0)  P.WA = V(-0.55 * c, 0, 0)  P.NK = V(0.55 * c, 0, 0)
        -- punho direito no chão, braço esquerdo atrás para equilíbrio
        P.RS = V(1.3 * c, 0, 0.25 * c)    P.LS = V(0.3 * c, 0, -0.6 * c)
        P.RE = V(0.2 * c, 0, 0)           P.LE = V(0.45 * c, 0, 0)
        P.RA = V(0.7 * a, 0, 0)           P.LA = V(0.7 * a, 0, 0)   -- agachado: o pé fica plano no chão
    elseif name == "edge" then
        -- parado numa superfície: SENTADO no chão, pernas e braços RETOS (sem dobrar em duas partes). As pernas deitadas para a
        -- frente, cruzadas uma na outra, e o tronco quase reto (EdgeSpine ~ 0): uns 90 a 100 graus entre tronco e pernas. Coluna ~45 graus para a frente (eixo X, não para o lado)
        -- e os dois braços retos, uns 25 graus à frente, cruzando até as mãos se encostarem.
        local k = (testName == "edge") and 1 or CLG.e.k
        local _, _, hum = refs()
        local H = hum and (hum.HipHeight + hrp.Size.Y / 2) or 3
        local a = CFG.EdgeHip * k
        AIR.dropT = math.max(H - CFG.EdgeSit, 0) * k   -- SENTADO: o quadril desce até quase o chão (EdgeSit = altura do centro do corpo sentado)
        local sp = CFG.EdgeSpine
        P.RH = V(a + 0.12 * k, 0, -CFG.EdgeCross * k)  P.LH = V(a - 0.05 * k, 0, CFG.EdgeCross * k)   -- eixo Z: perna direita 45 graus para a esquerda, esquerda 45 para a direita; a direita um pouco mais alta para não ficarem coladas uma na outra
        P.RK = V(-0.05 * k, 0, 0)  P.LK = V(-0.05 * k, 0, 0)
        P.RA = V(0.25 * k, 0, 0)   P.LA = V(0.25 * k, 0, 0)
        P.RT = V(0, 0, 0)   P.WA = V(-sp * k, 0, 0)   P.NK = V((0.4 + 0.4 * sp) * k, 0, 0)
        local ax = (CFG.EdgeArm + sp) * k   -- braço esticado à frente do corpo (EdgeArm = ângulo no mundo, descontando a curva do tronco)
        P.RS = V(ax, 0, -0.3 * k)  P.LS = V(ax, 0, 0.3 * k)
        P.RE = V(0, 0, 0)          P.LE = V(0, 0, 0)
    elseif name == "dive" then
        -- swan dive: corpo na horizontal e arqueado, braços bem abertos à frente, pernas atrás com os pés esticados
        P.RS = V(2.9 + 0.2 * D, 0, 0.6 + 0.25 * D)  P.LS = V(2.9 + 0.2 * D, 0, -(0.6 + 0.25 * D))
        P.RE = V(0.1, 0, 0)    P.LE = V(0.1, 0, 0)
        P.RW = V(0, 0, 0.4)    P.LW = V(0, 0, -0.4)
        P.RH = V(-0.2 - 0.15 * D, 0, 0.1 + 0.1 * D) P.LH = V(-0.3 - 0.15 * D, 0, -(0.1 + 0.1 * D))
        P.RK = V(-0.25 - 0.3 * D, 0, 0)  P.LK = V(-0.35 - 0.35 * D, 0, 0)
        P.RA = V(-0.8, 0, 0)   P.LA = V(-0.8, 0, 0)
        P.RT = V(-1.3 - CFG.DiveTilt, 0, 0)   P.WA = V(0.1 + 0.2 * D, 0, 0)  P.NK = V(1.1 + 0.4 * CFG.DiveTilt, 0, 0)
    end
    -- limites do corpo R15: joelho só dobra para trás, cotovelo só para a frente, tornozelo e punho com folga curta
    local function lim(keys, lo, hi, ax)
        for _, key in ipairs(keys) do
            local v = P[key]
            if v then
                local x, z = v.X, v.Z
                if ax == "x" then x = math.clamp(x, lo, hi) else z = math.clamp(z, lo, hi) end
                P[key] = V(x, v.Y, z)
            end
        end
    end
    local W = CLG.w
    lim({ "RK", "LK" }, -2.7 - 0.6 * W, 0.5 * W, "x")
    lim({ "RE", "LE" }, -0.6 * W, 2.6 + 0.4 * W, "x")
    lim({ "RA", "LA" }, -0.9 - 0.4 * W, 1.0 + 0.4 * W, "x")
    lim({ "RW", "LW" }, -0.8 - 0.7 * W, 0.8 + 0.7 * W, "z")
    return P
end

local function poseFor(hrp)
    local t = os.clock()
    local name, aimAt
    AIR.dropT, AIR.dipT = 0, 0
    if mode ~= "none" or AIR.inAir then CLG.e.k, CLG.e.t = 0, 0 end
    if testName and os.clock() < testUntil then
        name = testName
        local look = flatLook()
        aimAt = hrp.Position + look * 35 + V(0, 45, 0)
        if testName == "trick" then name = nil end
        if testName == "fall" then name = "air" AIR.vy, AIR.h = -85, 60 end
        if testName == "pull" or testName == "pullg" then name = "zip" end
        if testName == "cling" then name = "climb" end
    elseif FF.on and mode == "none" then name = "fail"
    elseif REL.on and mode == "none" and AIR.landT <= 0 then name = "release"
    elseif mode == "swing" and anchor then name, aimAt = "swing", swingA
    elseif mode == "zip" and zipTarget then name, aimAt = "zip", zipTarget
    elseif mode == "climb" then name = CLM.mant and "mantle" or ((CLM.runK > 0.5) and "wallrun" or "climb")
    elseif airZipT > 0 then name = "airzip"
    elseif diving then name = "dive"
    elseif AIR.landT > 0 then name = "land"
    elseif AIR.poseT > 0 and AIR.inAir then name = "air"
    end
    poseName = name or (trickT > 0 and "trick" or "-")
    local P = name and buildPose(name, hrp, aimAt) or {}
    -- o vento sacode braços e pernas em alta velocidade
    if windK > 0.25 then
        local f = 0.07 * windK
        local i = 0
        for key, off in pairs(P) do
            i = i + (1)
            P[key] = off + V(math.sin(t * 38 + i * 1.7) * f, 0, math.cos(t * 43 + i * 2.3) * f)
        end
    end
    -- truque: pirueta no ar (flip ou roll)
    if trickT > 0 then
        local k = 1 - trickT / 0.75
        local e = k * k * (3 - 2 * k)
        local base = (name == "air") and V(-0.2, 0, 0) or (P.RT or Vector3.zero)
        P.RT = base + trickDir * (e * math.pi * 2)
        if not P.RS or name == "air" then
            P.RS = V(1.5, 0, 0.8)  P.LS = V(1.5, 0, -0.8)
            P.RH = V(0.9, 0, 0.1)  P.LH = V(0.9, 0, -0.1)
            P.RK = V(-1.2, 0, 0)   P.LK = V(-1.2, 0, 0)
        end
    end
    return P
end

-- botão/tecla de teste: roda cada pose por 2 s no lugar onde você está, sem precisar balançar
local TEST_SEQ = { "swing", "pull", "pullg", "release", "fail", "zip", "dive", "airzip", "climb", "cling", "wallrun", "mantle", "trick", "fall", "land" }
local function runPoseTest()
    task.spawn(function()
        for _, n in ipairs(TEST_SEQ) do
            if not alive then return end
            local dur = (n == "fail") and (CFG.FirstFailTime + 0.3) or (n == "release" and CFG.ReleaseTime + 0.5) or 2.2
            if n == "release" then REL.testT0 = os.clock() end
            testName, testUntil = n, os.clock() + dur
            if n == "fail" then
                FF.testT0 = os.clock()
                task.delay(0.3, function() pcall(SND.voice, LP.Character) end)
            end
            if n == "land" then
                local _, h = refs()
                if h then startLand(h, 0.8) end
            end
            if n == "trick" then trickDir = V(-1, 0, 0) trickT = 0.75 end
            task.wait(dur + 0.1)
        end
        testName = nil
    end)
end

local dbg = { frame = 0, wasActive = false, err = "", rebind = 0, fight = 0, fightShow = 0, stopped = 0, stoppedShow = 0, hold = false, tick = 0, key = "-" }
-- o Animate do jogo não toca de novo uma animação que foi parada por fora: guardamos a atual e devolvemos depois
function dbg.mute(tr)
    pcall(function()
        local pr = tr.Priority
        if tr.IsPlaying and (pr == Enum.AnimationPriority.Core or pr == Enum.AnimationPriority.Idle or pr == Enum.AnimationPriority.Movement) then
            local now = os.clock()
            -- só o grupo mais recente vale (andar e correr tocam juntos)
            if not dbg.muted or now - dbg.mutedAt > 0.1 then dbg.muted = {} end
            dbg.mutedAt = now
            local w = tr.WeightTarget
            dbg.muted[tr] = { w = w > 0 and w or 1, s = tr.Speed }
        end
    end)
    pcall(function() tr:Stop(0) end)
end

function dbg.unmute()
    local list = dbg.muted
    dbg.muted = nil
    if not list then return end
    for tr, info in pairs(list) do
        pcall(function()
            if not tr.IsPlaying then tr:Play(0.15, info.w, info.s) end
        end)
    end
end

local trickWas = false
local function animStep(dt)
    if not alive then return end
    local char, hrp, hum = refs()
    if not hrp then return end
    dbg.tick = dbg.tick + (dt)
    if dbg.tick > 1.5 then
        dbg.tick = 0
        dbg.fightShow, dbg.fight = dbg.fight, 0
        dbg.stoppedShow, dbg.stopped = dbg.stopped, 0
    end
    dbg.rebind = dbg.rebind + (dt)
    if dbg.rebind > 1.5 then
        dbg.rebind = 0
        local n, dead = 0, false
        for _, j in pairs(joints) do n = n + (1) if not j.m.Parent or not (j.m:IsDescendantOf(char) or (bodyModel and j.m:IsDescendantOf(bodyModel))) then dead = true end end
        if n == 0 or dead then
            dbg.rebind = -3.5   -- sem juntas: tenta de novo só a cada ~5 s (a busca do corpo visual é mais cara)
            bindJoints(char)
        end
    end
    local P = UI.on and poseFor(hrp) or {}
    local active = next(P) ~= nil
    dbg.hold = active
    local animator = dbg.animator
    if not animator or animator.Parent ~= hum then
        animator = hum:FindFirstChildOfClass("Animator")
        if animator and dbg.animator ~= animator then
            -- qualquer animação que o jogo tocar enquanto a pose roda é cortada na hora
            dbg.animator = animator
            local c = animator.AnimationPlayed:Connect(function(tr)
                if dbg.hold and alive then dbg.stopped = dbg.stopped + (1) dbg.mute(tr) end
            end)
            table.insert(conns, c)
        end
    end
    -- animação própria no balanço (CFG.SwingAnimId): toca no lugar da pose; se o jogo não deixar carregar, a pose continua valendo
    do
        local c = dbg.cust
        if not c then c = { id = "", bad = false } dbg.cust = c end
        local want = UI.on and CFG.SwingAnimId ~= "" and animator and mode == "swing" and not testName and not c.bad
        if want then
            if c.id ~= CFG.SwingAnimId then
                if c.track then pcall(function() c.track:Stop(0) end) end
                c.id, c.track, c.t0, c.ready = CFG.SwingAnimId, nil, os.clock(), false
                local ok = pcall(function()
                    local a = Instance.new("Animation")
                    a.AnimationId = CFG.SwingAnimId
                    local tr = animator:LoadAnimation(a)
                    tr.Priority = Enum.AnimationPriority.Action4
                    tr.Looped = true
                    c.track = tr
                end)
                if not ok or not c.track then c.bad = true end
            end
            local tr = c.track
            if tr and not c.bad then
                if not tr.IsPlaying then pcall(function() tr:Play(0.15) end) end
                if tr.Length > 0 then
                    c.ready = true
                elseif os.clock() - c.t0 > 1.5 then
                    c.bad = true
                    pcall(function() tr:Stop(0) end)
                end
                if c.ready then
                    P = {}
                    active = false
                    dbg.hold = false
                end
            end
        elseif c.track and c.track.IsPlaying then
            pcall(function() c.track:Stop(0.2) end)
            c.ready = false
        end
    end
    dbg.frame = dbg.frame + (1)
    if active and animator then
        -- cala as animações do jogo enquanto a pose roda
        for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do dbg.stopped = dbg.stopped + (1) dbg.mute(tr) end
    end
    if not active and dbg.muted then
        dbg.hold = false
        dbg.unmute()
    end
    dbg.wasActive = active
    local k = 1 - math.exp(-dt * (active and 24 or 12))
    AIR.drop = AIR.drop + ((AIR.dropT - AIR.drop) * (1 - math.exp(-dt * 18)))
    if joints.RT then joints.RT.off = (AIR.drop > 0.003) and V(0, -AIR.drop, 0) or nil end
    -- fim da pirueta: 2*pi é igual a 0, então volta a raiz sem rodar de novo
    if trickT > 0 then trickWas = true
    elseif trickWas then
        trickWas = false
        if joints.RT then joints.RT.cur = P.RT or Vector3.zero end
    end
    local resting = (not active) and AIR.drop <= 0.003
    for key, j in pairs(joints) do
        if j.m.Parent then
            if resting and not j.off and j.cur.Magnitude <= 0.002 then
                -- parado e sem pose: restaura uma vez e não faz mais nada com essa junta
                if not j.rest then
                    j.rest = true
                    if j.kind == "c0" then j.m.C0 = j.base else j.m.Transform = CFrame.new() end
                end
            else
                j.rest = false
                -- alguém mexeu na junta depois de mim? (jogo, Animator ou outro script)
                if active and j.last and dbg.frame % 4 == 0 then
                    local now = (j.kind == "c0") and j.m.C0 or j.m.Transform
                    if differs(now, j.last) then dbg.fight = dbg.fight + (1) end
                end
                -- a pirueta gira rápido: sem suavização na raiz enquanto ela roda
                local tgt = P[key] or Vector3.zero
                if key == "RT" and trickT > 0 then j.cur = tgt else j.cur = j.cur:Lerp(tgt, k) end
                if P[key] or j.cur.Magnitude > 0.002 or j.off then
                    applyJoint(j)
                elseif j.kind == "c0" and j.m.C0 ~= j.base then
                    j.m.C0 = j.base
                end
            end
        end
    end
end
local acroLbl, acroSub
local function acroStep(dt)
    if not acroLbl then return end
    if ACRO.combo > 0 then
        if AIR.inAir then ACRO.hold = 0 else ACRO.hold = ACRO.hold + (dt) end
        if ACRO.hold > 2.0 then ACRO.combo = 0 end
    end
    ACRO.pop = math.max(ACRO.pop - dt * 3.5, 0)
    local show = ACRO.combo > 0
    if ACRO.shown ~= show then
        ACRO.shown = show
        acroLbl.Visible = show
        acroSub.Visible = show
    end
    if not show then return end
    local txt = "ACROBACIAS  x" .. ACRO.combo
    if txt ~= ACRO.txt then ACRO.txt = txt acroLbl.Text = txt end
    local sz = 30 + math.floor(18 * ACRO.pop * ACRO.pop)
    if sz ~= ACRO.sz then ACRO.sz = sz acroLbl.TextSize = sz end
    local sub = ACRO.last .. "   |   total: " .. ACRO.total
    if sub ~= ACRO.subTxt then ACRO.subTxt = sub acroSub.Text = sub end
    local tr = math.floor((1 - math.clamp((2.0 - ACRO.hold) / 0.5, 0, 1)) * 20) / 20
    if tr ~= ACRO.tr then
        ACRO.tr = tr
        acroLbl.TextTransparency = tr
        acroLbl.TextStrokeTransparency = 1 - (1 - tr) * 0.75
        acroSub.TextTransparency = tr
        acroSub.TextStrokeTransparency = 1 - (1 - tr) * 0.75
    end
end
local lines, linesFrame, windTick = {}, nil, 0
local function windStep(dt)
    local _, hrp, hum = refs()
    local speed = hrp and hrp.AssemblyLinearVelocity.Magnitude or 0
    local target = CFG.Wind and math.clamp((speed - 65) / 150, 0, 1) or 0
    windK = windK + ((target - windK) * math.min(dt * 5, 1))
    for _, o in ipairs(trails) do
        if o:IsA("Trail") then
            local en = windK > 0.12
            if o.Enabled ~= en then o.Enabled = en end
            if en then o.Lifetime = 0.15 + 0.4 * windK end
        end
    end
    -- tremor de câmera: o vento bate
    if hum then
        AIR.dip = AIR.dip + ((AIR.dipT - AIR.dip) * math.min(dt * 14, 1))
        local off = Vector3.zero
        if windK > 0.2 then
            off = V((math.random() - 0.5) * 0.18 * windK, (math.random() - 0.5) * 0.18 * windK, 0)
        end
        if AIR.dip > 0.005 then off = off + V(0, -AIR.dip, 0) end
        if off.Magnitude > 0 or hum.CameraOffset.Magnitude > 0 then hum.CameraOffset = off end
    end
    -- linhas de velocidade saindo do centro da tela
    if linesFrame then
        windTick = windTick + (1)
        local vis = windK > 0.03
        if linesFrame.Visible ~= vis then linesFrame.Visible = vis end
        if vis and windTick % 2 == 0 then
            local cam = Workspace.CurrentCamera
            local vs = cam.ViewportSize
            local cx, cy = vs.X / 2, vs.Y / 2
            local half = math.sqrt(cx * cx + cy * cy)
            local t = os.clock()
            for _, L in ipairs(lines) do
                local ph = (t * (1.4 + windK * 2.6) + L.off) % 1
                local r = half * (L.r0 + ph * 0.5)
                L.f.Position = UDim2.fromOffset(cx + L.dx * r, cy + L.dy * r)
                L.f.Size = UDim2.fromOffset((30 + 170 * windK) * (0.4 + ph), L.w)
                L.f.BackgroundTransparency = 1 - windK * 0.55 * math.sin(ph * math.pi)
            end
        end
    end
end
local function applyPose()
    for _, j in pairs(joints) do
        if j.m.Parent and (j.cur.Magnitude > 0.002 or j.off) then applyJoint(j) end
    end
end
table.insert(conns, RunService.Heartbeat:Connect(function() if alive then pcall(applyPose) end end))
table.insert(conns, RunService.Stepped:Connect(function() if alive then pcall(applyPose) end end))
local function renderTick(dt)
    if UI.on then
        local okW, errW = pcall(windStep, dt)
        if not okW then dbg.err = "vento: " .. tostring(errW) end
    end
    local okA, errA = pcall(acroStep, dt)
    if not okA then dbg.err = "acro: " .. tostring(errA) end
    local ok, err = pcall(animStep, dt)
    if not ok then dbg.err = tostring(err) end
end
-- prioridade acima de tudo: roda depois dos scripts do jogo e da câmera, então a minha pose é a última a escrever
pcall(function() RunService:UnbindFromRenderStep("SpiderAnim") end)
local okBind = pcall(function() RunService:BindToRenderStep("SpiderAnim", Enum.RenderPriority.Last.Value + 50, renderTick) end)
if not okBind then table.insert(conns, RunService.RenderStepped:Connect(renderTick)) end
task.spawn(function() bindJoints(LP.Character) end)

-- ===== entrada =====

-- as ações são as mesmas para teclado, controle e botões do celular
do
    local A, GP = UI.act, Enum.KeyCode
    local function inAir()
        local _, hrp, hum = refs()
        return (hrp and hum and inAirNow(hrp, hum)) and true or false
    end
    A.swing = { label = "Teia", key = CFG.SwingKey, pad = GP.ButtonR2, hold = true,
        down = function() swingHeld = true startSwing() end,
        up = function() swingHeld = false if mode == "swing" then stopSwing("release") end end }
    A.zip = { label = "Zip ponto", key = CFG.ZipKey, pad = GP.ButtonL2, hold = true,
        down = function() qHeld = true startZip() end,
        up = function() qHeld = false end }
    A.airzip = { label = "Web zip", key = CFG.AirZipKey, pad = GP.ButtonX, down = function() airZip() end, ok = inAir }
    A.dive = { label = "Mergulho", key = CFG.DiveKey, pad = GP.ButtonB,
        down = function() diveHold = not diveHold if diveHold then wallDive() end end,
        toggle = function() return diveHold end }
    A.trick = { label = "Truque", key = CFG.TrickKey, pad = GP.ButtonY, down = function() trick() end, ok = inAir }
    -- correr é liga/desliga em qualquer entrada (Shift, L3 ou botão do celular)
    A.sprint = { label = "Correr", key = CFG.SprintKey, pad = GP.ButtonL3,
        down = function() sprintToggle = not sprintToggle end,
        toggle = function() return sprintToggle end }
    A.wall = { label = "Parede", key = CFG.WallKey, pad = GP.DPadUp,
        down = function(src)
            climbOn = not climbOn
            if not climbOn then stopClimb(false, src == "key" and "F" or (src == "pad" and "controle" or "botão")) end
        end,
        toggle = function() return climbOn end }
    A.master = { label = "Spider", key = CFG.MasterKey, pad = GP.DPadDown, down = function() UI.setOn(not UI.on) end,
        toggle = function() return UI.on end }
    A.test = { label = "Testar poses", key = CFG.TestKey, down = function() runPoseTest() end }
    UI.order = { "swing", "zip", "airzip", "dive", "trick", "sprint", "wall", "master", "test" }
    for id, a in pairs(A) do
        if a.key then UI.byKey[a.key] = id end
        if a.pad then UI.byPad[a.pad] = id end
    end
end

-- liga/desliga todas as mecânicas: desligado, o personagem anda como no jogo original
function UI.setOn(v)
    if v == UI.on then return end
    UI.on = v
    if v then return end
    if mode == "swing" then stopSwing("drop") elseif mode == "zip" then stopZip() elseif mode == "climb" then stopClimb(false, "desligado") end
    clearWeb()
    mode, diving, diveT, trickT, airZipT = "none", false, 0, 0, 0
    swingHeld, qHeld, diveHold, sprintHeld, sprintToggle = false, false, false, false, false
    AIR.landT, AIR.poseT, AIR.inAir, AIR.dropT, AIR.dipT = 0, 0, false, 0, 0
    ACRO.combo = 0
    testName, windK, FF.on, REL.on, IMP.t = nil, 0, false, false, 0
    local _, _, h = refs()
    if h then
        pcall(function() h.CameraOffset = Vector3.zero end)
        if baseWalk then h.WalkSpeed = baseWalk end
    end
    if baseFov then pcall(function() Workspace.CurrentCamera.FieldOfView = baseFov end) end
end
function UI.finish(id)
    local src = UI.down[id]
    if not src then return end
    UI.down[id] = nil
    local a = UI.act[id]
    if a.up then
        local ok, err = pcall(a.up, src)
        if not ok then dbg.err = id .. ": " .. tostring(err) end
    end
    UI.release(id)
end
function UI.begin(id, src)
    local a = UI.act[id]
    if not a then return end
    if not UI.on and id ~= "master" then keyInfo = id .. ": ignorado (Spider desligado)" return end
    if UI.down[id] then
        if a.hold then return end
        UI.release(id)   -- toque repetido rápido: reinicia a animação em vez de ignorar
    end
    UI.down[id] = src
    UI.press(id)
    local ok, err = pcall(a.down, src)
    if not ok then dbg.err = id .. ": " .. tostring(err) end
    if not a.hold then
        local tk = (UI.tok[id] or 0) + 1
        UI.tok[id] = tk
        task.delay(0.13, function() if UI.tok[id] == tk then UI.finish(id) end end)
    end
    if UI.refresh then UI.refresh() end
end

table.insert(conns, UIS.InputBegan:Connect(function(i, gp)
    if not alive then return end
    local k = i.KeyCode
    local id, src = UI.byKey[k], "key"
    if not id and i.UserInputType.Name:find("Gamepad") then id, src = UI.byPad[k], "pad" end
    if not id and k ~= CFG.UnloadKey then return end
    if gp then
        -- o jogo ou a interface consumiu a tecla: só passa se não estiver digitando
        if not (CFG.KeysThroughUI and not UIS:GetFocusedTextBox()) then
            if id then keyInfo = k.Name .. ": bloqueada pelo jogo/UI" end
            return
        end
    end
    if id then
        -- a mira depende do modo (mouse no cursor, controle no centro): já vale na primeira tecla
        local want = src == "pad" and "pad" or "kbm"
        if UI.mode ~= want and UI.setMode then UI.setMode(want) end
        keyInfo = (src == "pad" and ("controle " .. k.Name) or k.Name) .. (gp and ": ok (passou pela UI)" or ": ok")
        UI.begin(id, src)
    elseif k == CFG.UnloadKey then
        if _G.SPIDER_UNLOAD then _G.SPIDER_UNLOAD() end
    end
end))
-- clique esquerdo = teia no cursor (segurar encadeia); toque rápido na tela = teia onde tocou
local clickHeld = false
local taps = {}
table.insert(conns, UIS.InputBegan:Connect(function(i, gp)
    if gp or not alive or not UI.on then return end
    if i.UserInputType == Enum.UserInputType.MouseButton1 and CFG.ClickWeb then
        clickHeld = true
        swingHeld = true
        UI.press("swing")
        startSwing()
    elseif i.UserInputType == Enum.UserInputType.Touch then
        taps[i] = { t = os.clock(), pos = i.Position }
    end
end))
table.insert(conns, UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 and clickHeld then
        clickHeld = false
        swingHeld = false
        if not UI.down.swing then UI.release("swing") end
        if mode == "swing" then stopSwing("release") end
    elseif i.UserInputType == Enum.UserInputType.Touch then
        local tp = taps[i]
        taps[i] = nil
        if tp and alive and UI.on and os.clock() - tp.t < 0.28 and (i.Position - tp.pos).Magnitude < 14 then
            if not UI.down.swing then UI.tap("swing") end
            startSwing({ x = i.Position.X, y = i.Position.Y, touch = true })
        end
    end
end))
table.insert(conns, UIS.InputEnded:Connect(function(i)
    -- botão do celular solto
    local d = UI.heldBy[i]
    if d then UI.heldBy[i] = nil UI.finish(d) return end
    local k = i.KeyCode
    local id, src = UI.byKey[k], "key"
    if not id and i.UserInputType.Name:find("Gamepad") then id, src = UI.byPad[k], "pad" end
    if id and UI.act[id].hold and UI.down[id] == src then UI.finish(id) end
end))
-- perdeu o foco da janela com algo segurado: solta tudo
table.insert(conns, UIS.WindowFocusReleased:Connect(function()
    for id in pairs(UI.down) do UI.finish(id) end
end))
table.insert(conns, UIS.JumpRequest:Connect(function()
    lastJump = os.clock()
    if mode == "swing" then
        stopSwing("jump")
    elseif mode == "climb" then
        if os.clock() - CLM.t0 < 0.25 then return end   -- pulo apertado antes de agarrar não conta
        local _, hrp = refs()
        local n = wallNormal
        stopClimb(false, "pulo")
        wallCd = 0.45
        if hrp and n then
            hrp.AssemblyLinearVelocity = n * CFG.WallJump + V(0, 46, 0)
        end
    end
end))
table.insert(conns, LP.CharacterAdded:Connect(function(c)
    clearWeb()
    mode, diving, diveT, REL.on, IMP.t = "none", false, 0, false, 0
    dbg.muted = nil
    task.spawn(function()
        local h = c:WaitForChild("Humanoid")
        c:WaitForChild("HumanoidRootPart")
        task.wait(0.6)
        if alive then
            baseWalk = h.WalkSpeed
            bindJoints(c)
        end
    end)
end))
do
    local _, _, h = refs()
    baseWalk = h and h.WalkSpeed or 16
    baseFov = Workspace.CurrentCamera.FieldOfView
end

-- ===== botões na tela =====
local gui = Instance.new("ScreenGui")
gui.Name = "SpiderGui"
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
local okParent = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not okParent or not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end

gui.IgnoreGuiInset = true
linesFrame = Instance.new("Frame")
linesFrame.Size = UDim2.fromScale(1, 1)
linesFrame.BackgroundTransparency = 1
linesFrame.Active = false
linesFrame.ZIndex = 0
linesFrame.Visible = false
linesFrame.Parent = gui
for i = 1, 16 do
    local ang = math.random() * math.pi * 2
    local f = Instance.new("Frame")
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.BackgroundColor3 = Color3.fromRGB(235, 245, 255)
    f.BorderSizePixel = 0
    f.Rotation = math.deg(ang)
    f.Active = false
    f.ZIndex = 0
    f.Parent = linesFrame
    lines[#lines + 1] = { f = f, dx = math.cos(ang), dy = math.sin(ang), off = math.random(), r0 = 0.32 + math.random() * 0.3, w = math.random(1, 3) }
end

-- ===== painel de comandos (estilo "prompt": nome + tecla) =====
-- teclado: nome + tecla verde | controle: o botão do controle no lugar da tecla | celular: botões maiores, um toque, sem tecla
do
    local aimDot = Instance.new("Frame")
    aimDot.Size = UDim2.fromOffset(8, 8)
    aimDot.AnchorPoint = Vector2.new(0.5, 0.5)
    aimDot.Position = UDim2.fromScale(0.5, 0.5)
    aimDot.BackgroundColor3 = Color3.new(1, 1, 1)
    aimDot.BackgroundTransparency = 0.35
    aimDot.BorderSizePixel = 0
    aimDot.Active = false
    aimDot.Visible = false
    Instance.new("UICorner", aimDot).CornerRadius = UDim.new(1, 0)
    aimDot.Parent = gui
    local TS = game:GetService("TweenService")
    local GREEN, GREEN_DIM = Color3.fromRGB(88, 250, 140), Color3.fromRGB(44, 82, 60)
    local FLASH, INK = Color3.fromRGB(228, 255, 238), Color3.fromRGB(10, 22, 15)
    local PILL, LABEL = Color3.fromRGB(10, 14, 12), Color3.fromRGB(232, 238, 233)
    local PADBG = Color3.fromRGB(24, 30, 27)
    local PADTXT = { ButtonR2 = "R2", ButtonL2 = "L2", ButtonX = "X", ButtonB = "B", ButtonY = "Y", ButtonL3 = "L3", DPadUp = "↑" }
    local ROW_H, ROW_W, CAP, GAP = 40, 244, 32, 6

    local function tw(o, t, props, style, dir)
        local tr = TS:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
        tr:Play()
        return tr
    end
    local function keyText(kc)
        if kc == Enum.KeyCode.LeftShift or kc == Enum.KeyCode.RightShift then return "SHIFT" end
        return kc.Name:upper()
    end
    local function corner(parent, r) local c = Instance.new("UICorner") c.CornerRadius = r c.Parent = parent return c end

    local pcRows, touchRows, byId = {}, {}, {}

    -- ---------- teclado / controle ----------
    local pcPanel = Instance.new("Frame")
    pcPanel.AnchorPoint = Vector2.new(1, 1)
    pcPanel.Position = UDim2.new(1, -28, 1, -28)
    pcPanel.BackgroundTransparency = 1
    pcPanel.Active = false
    pcPanel.Parent = gui
    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, GAP)
    lay.HorizontalAlignment = Enum.HorizontalAlignment.Right
    lay.VerticalAlignment = Enum.VerticalAlignment.Bottom
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Parent = pcPanel
    -- cantoneiras brancas no canto, como no exemplo
    local brackets = Instance.new("Frame")
    brackets.AnchorPoint = Vector2.new(1, 1)
    brackets.Position = UDim2.new(1, -18, 1, -18)
    brackets.Size = UDim2.fromOffset(20, 20)
    brackets.BackgroundTransparency = 1
    brackets.Active = false
    brackets.Parent = gui
    for _, d in ipairs({ { UDim2.fromOffset(20, 2), UDim2.new(0, 0, 1, -2) }, { UDim2.fromOffset(2, 20), UDim2.new(1, -2, 0, 0) } }) do
        local b = Instance.new("Frame")
        b.Size, b.Position = d[1], d[2]
        b.BackgroundColor3 = Color3.new(1, 1, 1)
        b.BackgroundTransparency = 0.25
        b.BorderSizePixel = 0
        b.Parent = brackets
    end

    local function addCap(parent, size, pos, radius)
        local cap = Instance.new("Frame")
        cap.AnchorPoint = Vector2.new(1, 0.5)
        cap.Position = pos
        cap.Size = size
        cap.BackgroundColor3 = GREEN
        cap.BorderSizePixel = 0
        local cr = corner(cap, radius)
        local st = Instance.new("UIStroke")
        st.Color = Color3.fromRGB(190, 255, 215)
        st.Transparency = 0.4
        st.Thickness = 1
        st.Parent = cap
        local sc = Instance.new("UIScale")
        sc.Parent = cap
        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.fromScale(1, 1)
        txt.BackgroundTransparency = 1
        txt.Font = Enum.Font.GothamBold
        txt.TextSize = 17
        txt.TextColor3 = INK
        txt.Text = ""
        txt.Active = false
        txt.Parent = cap
        local img = Instance.new("ImageLabel")
        img.AnchorPoint = Vector2.new(0.5, 0.5)
        img.Position = UDim2.fromScale(0.5, 0.5)
        img.Size = UDim2.new(1, -6, 1, -6)
        img.BackgroundTransparency = 1
        img.Visible = false
        img.Active = false
        img.Parent = cap
        cap.Parent = parent
        return cap, cr, sc, txt, img
    end

    local order = 0
    for _, id in ipairs(UI.order) do
        local a = UI.act[id]
        order = order + (1)
        local row = Instance.new("Frame")
        row.Size = UDim2.fromOffset(ROW_W, ROW_H)
        row.BackgroundColor3 = PILL
        row.BackgroundTransparency = 0.45
        row.BorderSizePixel = 0
        row.LayoutOrder = order
        row.Active = false
        corner(row, UDim.new(0, 8))
        row.Parent = pcPanel
        local label = Instance.new("TextLabel")
        label.Position = UDim2.fromOffset(12, 0)
        label.Size = UDim2.new(1, -(CAP + 28), 1, 0)
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.RobotoMono
        label.TextSize = 15
        label.TextColor3 = LABEL
        label.TextXAlignment = Enum.TextXAlignment.Right
        label.Text = a.label
        label.Active = false
        label.Parent = row
        local cap, cr, sc, txt, img = addCap(row, UDim2.fromOffset(CAP, CAP), UDim2.new(1, -6, 0.5, 0), UDim.new(0, 7))
        local r = { id = id, a = a, kind = "pc", row = row, label = label, cap = cap, cr = cr, scale = sc, txt = txt, img = img,
            panel = pcPanel, capW = CAP, pressed = false, state = -1, useImg = false }
        pcRows[#pcRows + 1] = r
        byId[id] = byId[id] or {}
        table.insert(byId[id], r)
    end
    pcPanel.Size = UDim2.fromOffset(ROW_W, #pcRows * ROW_H + (#pcRows - 1) * GAP)

    -- ---------- celular ----------
    local touchPanel = Instance.new("Frame")
    touchPanel.AnchorPoint = Vector2.new(1, 1)
    touchPanel.BackgroundTransparency = 1
    touchPanel.Active = false
    touchPanel.Visible = false
    touchPanel.Parent = gui
    for idx, id in ipairs(UI.order) do
        local a = UI.act[id]
        local row = Instance.new("Frame")
        row.AnchorPoint = Vector2.new(1, 1)
        row.BackgroundColor3 = PILL
        row.BackgroundTransparency = 0.35
        row.BorderSizePixel = 0
        row.Active = false
        corner(row, UDim.new(0.5, 0))
        local rowScale = Instance.new("UIScale")
        rowScale.Parent = row
        row.Parent = touchPanel
        local label = Instance.new("TextLabel")
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.RobotoMono
        label.TextColor3 = LABEL
        label.TextXAlignment = Enum.TextXAlignment.Right
        label.Text = a.label
        label.Active = false
        label.Parent = row
        local cap, cr, sc, txt, img = addCap(row, UDim2.fromOffset(40, 40), UDim2.new(1, -5, 0.5, 0), UDim.new(0.5, 0))
        -- só um botão para tocar: um anel no meio, sem letra de tecla
        local ring = Instance.new("Frame")
        ring.AnchorPoint = Vector2.new(0.5, 0.5)
        ring.Position = UDim2.fromScale(0.5, 0.5)
        ring.Size = UDim2.fromScale(0.5, 0.5)
        ring.BackgroundTransparency = 1
        ring.Active = false
        corner(ring, UDim.new(0.5, 0))
        local rs = Instance.new("UIStroke")
        rs.Color = INK
        rs.Thickness = 3
        rs.Parent = ring
        ring.Parent = cap
        local hit = Instance.new("TextButton")
        hit.Size = UDim2.fromScale(1, 1)
        hit.BackgroundTransparency = 1
        hit.Text = ""
        hit.ZIndex = 10
        hit.Parent = row
        hit.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
                UI.heldBy[i] = id
                UI.begin(id, "touch")
            end
        end)
        hit.InputEnded:Connect(function(i)
            local d = UI.heldBy[i]
            if d then UI.heldBy[i] = nil UI.finish(d) end
        end)
        local r = { id = id, a = a, kind = "touch", idx = idx, row = row, label = label, cap = cap, cr = cr, scale = sc, txt = txt, img = img,
            ring = rs, rowScale = rowScale, panel = touchPanel, capW = 40, pressed = false, state = -1, useImg = false }
        touchRows[#touchRows + 1] = r
        byId[id] = byId[id] or {}
        table.insert(byId[id], r)
    end
    local function layoutTouch()
        local vh = Workspace.CurrentCamera.ViewportSize.Y
        local bottom = math.max(120, vh * 0.3)
        local nr = math.ceil(#touchRows / 2)
        local H = math.clamp(math.floor((vh - bottom - 20 - (nr - 1) * GAP) / nr), 30, 58)
        local W = math.floor(H * 3.5)
        touchPanel.Position = UDim2.new(1, -12, 1, -bottom)
        touchPanel.Size = UDim2.fromOffset(2 * W + GAP, nr * H + (nr - 1) * GAP)
        for _, r in ipairs(touchRows) do
            local col, rw = math.floor((r.idx - 1) / nr), (r.idx - 1) % nr
            r.row.Size = UDim2.fromOffset(W, H)
            r.row.Position = UDim2.new(1, -col * (W + GAP), 1, -rw * (H + GAP))
            r.capW = H - 8
            r.cap.Size = UDim2.fromOffset(H - 8, H - 8)
            r.label.Position = UDim2.fromOffset(12, 0)
            r.label.Size = UDim2.new(1, -(H + 4), 1, 0)
            r.label.TextSize = math.clamp(math.floor(H * 0.3), 11, 17)
        end
    end
    layoutTouch()
    table.insert(conns, Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(layoutTouch))

    -- ---------- estado visual ----------
    local function refreshRow(r, force)
        if r.pressed and not force then return end
        local a = r.a
        local on = a.toggle and a.toggle() or false
        local avail = true
        if r.id ~= "master" and not UI.on then avail = false
        elseif a.ok then avail = a.ok() and true or false end
        local st = (a.toggle and (on and 2 or 1) or 0) * 2 + (avail and 0 or 1)
        if st == r.state and not force then return end
        r.state = st
        local base = (a.toggle and not on) and GREEN_DIM or GREEN
        if r.useImg then base = PADBG end
        tw(r.cap, 0.16, { BackgroundColor3 = base, BackgroundTransparency = avail and 0 or 0.55 })
        tw(r.txt, 0.16, { TextColor3 = (a.toggle and not on) and Color3.fromRGB(190, 225, 205) or INK, TextTransparency = avail and 0 or 0.4 })
        tw(r.label, 0.16, { TextTransparency = avail and 0 or 0.5 })
        r.label.Text = a.toggle and (a.label .. "  " .. (on and "ON" or "OFF")) or a.label
        if r.ring then r.ring.Color = (a.toggle and not on) and Color3.fromRGB(150, 190, 168) or INK end
    end

    local function applyMode(m)
        -- conteúdo da "tecla" no teclado e no controle
        for _, r in ipairs(pcRows) do
            local a = r.a
            r.row.Visible = not (m == "pad" and not a.pad)
            if m == "pad" then
                local img
                if a.pad then pcall(function() img = UIS:GetImageForKeyCode(a.pad) end) end
                r.capW = CAP
                r.cap.Size = UDim2.fromOffset(CAP, CAP)
                r.cr.CornerRadius = UDim.new(0.5, 0)
                if img and img ~= "" then
                    r.img.Image = img
                    r.img.Visible, r.txt.Visible, r.useImg = true, false, true
                else
                    r.img.Visible, r.txt.Visible, r.useImg = false, true, false
                    r.txt.Text = a.pad and (PADTXT[a.pad.Name] or a.pad.Name) or ""
                end
            else
                local t = a.key and keyText(a.key) or ""
                r.capW = CAP + math.max(#t - 1, 0) * 9
                r.cap.Size = UDim2.fromOffset(r.capW, CAP)
                r.cr.CornerRadius = UDim.new(0, 7)
                r.img.Visible, r.txt.Visible, r.useImg = false, true, false
                r.txt.Text = t
            end
            r.label.Size = UDim2.new(1, -(r.capW + 28), 1, 0)
            r.state = -1
        end
        for _, r in ipairs(touchRows) do r.state = -1 end
    end

    local function ripple(r)
        if not r.panel.Visible or not r.row.Visible then return end
        local cap = r.cap
        local rp = Instance.new("Frame")
        rp.AnchorPoint = Vector2.new(0.5, 0.5)
        rp.BackgroundTransparency = 1
        rp.Position = UDim2.new(cap.Position.X.Scale, cap.Position.X.Offset - cap.Size.X.Offset / 2, cap.Position.Y.Scale, cap.Position.Y.Offset)
        rp.Size = cap.Size
        rp.ZIndex = 6
        rp.Active = false
        corner(rp, r.cr.CornerRadius)
        local st = Instance.new("UIStroke")
        st.Color = GREEN
        st.Thickness = 2.5
        st.Parent = rp
        rp.Parent = r.row
        tw(rp, 0.42, { Size = UDim2.fromOffset(cap.Size.X.Offset * 2.1, cap.Size.Y.Offset * 2.1) })
        tw(st, 0.42, { Transparency = 1 })
        task.delay(0.45, function() rp:Destroy() end)
    end

    -- animação do clique: a tecla afunda e brilha, solta uma onda e volta com um quique
    function UI.press(id)
        for _, r in ipairs(byId[id] or {}) do
            if not r.pressed then
                r.pressed = true
                tw(r.scale, 0.06, { Scale = 0.8 })
                tw(r.cap, 0.06, { BackgroundColor3 = FLASH, BackgroundTransparency = 0 })
                tw(r.label, 0.06, { TextColor3 = GREEN })
                if r.rowScale then tw(r.rowScale, 0.06, { Scale = 0.96 }) end
                ripple(r)
            end
        end
    end
    function UI.release(id)
        for _, r in ipairs(byId[id] or {}) do
            if r.pressed then
                r.pressed = false
                tw(r.scale, 0.26, { Scale = 1 }, Enum.EasingStyle.Back)
                tw(r.label, 0.22, { TextColor3 = LABEL })
                if r.rowScale then tw(r.rowScale, 0.26, { Scale = 1 }, Enum.EasingStyle.Back) end
                refreshRow(r, true)
            end
        end
    end
    function UI.tap(id)
        UI.press(id)
        task.delay(0.12, function() UI.release(id) end)
    end

    function UI.setMode(m)
        UI.mode = m
        pcPanel.Visible = m ~= "touch"
        brackets.Visible = m ~= "touch"
        touchPanel.Visible = m == "touch"
        aimDot.Visible = m ~= "kbm"
        applyMode(m)
    end
    function UI.refresh()
        for _, r in ipairs(UI.mode == "touch" and touchRows or pcRows) do refreshRow(r) end
    end

    local function modeOf(t)
        if t == Enum.UserInputType.Touch then return "touch" end
        if t == Enum.UserInputType.Keyboard or t.Name:find("Mouse") then return "kbm" end
        if t.Name:find("Gamepad") then return "pad" end
        return nil
    end
    local first = modeOf(UIS:GetLastInputType())
    if not first then
        first = (UIS.TouchEnabled and not UIS.KeyboardEnabled) and "touch" or ((UIS.GamepadEnabled and not UIS.KeyboardEnabled) and "pad" or "kbm")
    end
    UI.setMode(first)
    table.insert(conns, UIS.LastInputTypeChanged:Connect(function(t)
        local m = modeOf(t)
        if m and m ~= UI.mode then UI.setMode(m) end
    end))
    task.spawn(function()
        while alive do
            pcall(UI.refresh)
            for obj, d in pairs(UI.heldBy) do
                local s = obj.UserInputState
                if s == Enum.UserInputState.End or s == Enum.UserInputState.Cancel then
                    UI.heldBy[obj] = nil
                    UI.finish(d)
                end
            end
            task.wait(0.15)
        end
    end)
end
function ST_UPDATE() UI.refresh() end

local hud = Instance.new("TextLabel")
hud.Size = UDim2.fromOffset(400, 128)
hud.Position = UDim2.fromOffset(8, 8)
hud.BackgroundTransparency = 0.5
hud.BackgroundColor3 = Color3.new(0, 0, 0)
hud.TextColor3 = Color3.new(1, 1, 1)
hud.TextXAlignment = Enum.TextXAlignment.Left
hud.TextYAlignment = Enum.TextYAlignment.Top
hud.Font = Enum.Font.Code
hud.TextSize = 12
hud.TextWrapped = true
hud.Parent = gui

acroLbl = Instance.new("TextLabel")
acroLbl.AnchorPoint = Vector2.new(0.5, 0)
acroLbl.Position = UDim2.new(0.5, 0, 0, 56)
acroLbl.Size = UDim2.fromOffset(480, 54)
acroLbl.BackgroundTransparency = 1
acroLbl.Font = Enum.Font.GothamBlack
acroLbl.TextSize = 30
acroLbl.TextColor3 = Color3.new(1, 1, 1)
acroLbl.TextStrokeColor3 = Color3.fromRGB(190, 20, 30)
acroLbl.Visible = false
acroLbl.Active = false
acroLbl.Parent = gui
acroSub = Instance.new("TextLabel")
acroSub.AnchorPoint = Vector2.new(0.5, 0)
acroSub.Position = UDim2.new(0.5, 0, 0, 108)
acroSub.Size = UDim2.fromOffset(480, 26)
acroSub.BackgroundTransparency = 1
acroSub.Font = Enum.Font.GothamBold
acroSub.TextSize = 16
acroSub.TextColor3 = Color3.fromRGB(235, 235, 235)
acroSub.TextStrokeColor3 = Color3.new(0, 0, 0)
acroSub.Visible = false
acroSub.Active = false
acroSub.Parent = gui
task.spawn(function()
    while alive do
        local n = 0
        for _ in pairs(joints) do n = n + (1) end
        local _, hrp, hum = refs()
        local spd = hrp and math.floor(hrp.AssemblyLinearVelocity.Magnitude) or 0
        hud.Text = string.format("modo: %s%s | pose: %s | vel: %d | edifícios: %d\nâncora: %s | juntas: %d/11 | rig: %s\nsobrescrito: %d | faixas cortadas: %d | soltou da parede: %s | trocas: %d | tecla: %s | piso/estado: %s\n%s%s%s",
            mode, diving and "+dive" or "", poseName, spd, #structs, anchorKind, n,
            hum and (tostring(hum.RigType):gsub("Enum.HumanoidRigType.", "")) or "?",
            dbg.fightShow, dbg.stoppedShow, CLM.why, CLM.nsw, keyInfo, hum and (hum.FloorMaterial.Name .. "/" .. hum:GetState().Name) or "?",
            dbgMotors,
            (statusMsg ~= "" and ("\n" .. statusMsg) or "") .. (FF.voiceMsg and ("\n" .. FF.voiceMsg) or "") .. (FF.webMsg and ("\n" .. FF.webMsg) or ""),
            dbg.err ~= "" and ("\nanim: " .. dbg.err:sub(1, 90)) or "")
        task.wait(0.3)
    end
end)

-- ===== SYNC MULTIPLAYER FLUIDO (via atributos de tabela nativos) =====
-- Cole este bloco LOGO ANTES do _G.SPIDER_UNLOAD = function()
if SYNC_ENABLED then
    local RunService = game:GetService("RunService")
    local syncProxies = {}
    local lastSync = 0

    -- Captura o estado mínimo necessário
    local function captureSyncState()
        local char, hrp, hum = refs()
        if not hrp then return nil end
        return {
            cframe = {hrp.CFrame:GetComponents()},
            vel = {hrp.AssemblyLinearVelocity.X, hrp.AssemblyLinearVelocity.Y, hrp.AssemblyLinearVelocity.Z},
            mode = mode,
            diving = diving,
            anchorPos = anchor and {anchor.Position.X, anchor.Position.Y, anchor.Position.Z} or nil
        }
    end

    -- Cria o proxy visual
    local function createSyncProxy(player)
        local char = player.Character
        if not char then return nil end
        local proxyChar = char:Clone()
        proxyChar.Name = player.Name .. "_SyncProxy"
        proxyChar.Archivable = false
        
        for _, desc in pairs(proxyChar:GetDescendants()) do
            if desc:IsA("Script") or desc:IsA("LocalScript") or desc:IsA("Animator") then
                desc:Destroy()
            elseif desc:IsA("BasePart") then
                desc.CanCollide = false
                desc.Transparency = 0.6
            end
        end
        proxyChar.Parent = workspace
        
        local hrp = proxyChar:FindFirstChild("HumanoidRootPart")
        if not hrp then
            proxyChar:Destroy()
            return nil
        end
        
        local webAnchor = Instance.new("Part")
        webAnchor.Size = Vector3.new(0.25, 0.25, 0.25)
        webAnchor.Transparency = 0.4
        webAnchor.Anchored = true
        webAnchor.CanCollide = false
        webAnchor.Material = Enum.Material.Neon
        webAnchor.Color = Color3.fromRGB(240, 240, 240)
        webAnchor.Parent = fx
        
        return { 
            model = proxyChar, 
            root = hrp, 
            webAnchor = webAnchor, 
            player = player, 
            lastUpdate = os.clock() 
        }
    end

    -- Remove o proxy
    local function removeSyncProxy(userId)
        local proxy = syncProxies[userId]
        if proxy then
            if proxy.model then proxy.model:Destroy() end
            if proxy.webAnchor then proxy.webAnchor:Destroy() end
            syncProxies[userId] = nil
        end
    end

    -- 1. LOOP DE REDE (20Hz): Envia e recebe dados brutos
    task.spawn(function()
        while alive and SYNC_ENABLED do
            local now = os.clock()
            if now - lastSync >= SYNC_RATE then
                lastSync = now

                -- Envia meu estado (tabela nativa, sem JSON)
                local state = captureSyncState()
                if state then
                    local char = LP.Character
                    if char then
                        char:SetAttribute("SpiderSync", state)
                    end
                end

                -- Recebe estados dos outros
                local activeIds = {}
                for _, player in pairs(Players:GetPlayers()) do
                    if player ~= LP and player.Character then
                        local state = player.Character:GetAttribute("SpiderSync")
                        if state and type(state) == "table" then
                            local userId = player.UserId
                            activeIds[userId] = true
                            
                            if not syncProxies[userId] then
                                syncProxies[userId] = createSyncProxy(player)
                            end
                            
                            if syncProxies[userId] then
                                -- Define os alvos para o loop visual interpolar
                                local p = syncProxies[userId]
                                p.targetCFrame = CFrame.new(unpack(state.cframe))
                                p.targetVel = Vector3.new(unpack(state.vel))
                                p.targetAnchor = state.anchorPos and Vector3.new(unpack(state.anchorPos)) or nil
                                p.lastUpdate = now
                            end
                        end
                    end
                end

                -- Limpeza de proxies inativos
                for userId, proxy in pairs(syncProxies) do
                    if not activeIds[userId] or (now - proxy.lastUpdate > 4.0) then
                        removeSyncProxy(userId)
                    end
                end
            end
            task.wait(0.01)
        end
    end)

    -- 2. LOOP VISUAL (60+ FPS): Interpolação suave independente de frame rate
    local visualConn = RunService.Heartbeat:Connect(function(dt)
        for userId, proxy in pairs(syncProxies) do
            if proxy.targetCFrame and proxy.root then
                -- Fator de suavização baseado no delta time (evita jitter em FPS variados)
                local alpha = 1 - math.exp(-SMOOTHING * dt)
                
                -- Interpola a posição/rotação suavemente
                proxy.root.CFrame = proxy.root.CFrame:Lerp(proxy.targetCFrame, alpha)
                
                -- Interpola a velocidade para evitar trancos físicos
                if proxy.targetVel then
                    proxy.root.AssemblyLinearVelocity = proxy.root.AssemblyLinearVelocity:Lerp(proxy.targetVel, alpha)
                end
                
                -- Interpola a âncora da teia (um pouco mais rápida para não atrasar o visual)
                if proxy.targetAnchor and proxy.webAnchor then
                    proxy.webAnchor.Position = proxy.webAnchor.Position:Lerp(proxy.targetAnchor, alpha * 1.5)
                end
            end
        end
    end)
    table.insert(conns, visualConn)

    -- Limpa ao sair
    table.insert(conns, Players.PlayerRemoving:Connect(function(player)
        removeSyncProxy(player.UserId)
    end))

    -- Limpa meu atributo ao descarregar
    local originalUnload = _G.SPIDER_UNLOAD
    _G.SPIDER_UNLOAD = function()
        if LP.Character then
            LP.Character:SetAttribute("SpiderSync", nil)
        end
        if originalUnload then originalUnload() end
    end

    print("[Spider] Sync module online (FLUIDO via atributos de tabela nativos)")
end

-- ===== UNLOAD E FINALIZAÇÃO =====
_G.SPIDER_UNLOAD = function()
    alive = false
    dbg.hold = false
    stopSwing("drop") stopZip() stopClimb(false) clearWeb()
    restoreJoints()
    dbg.unmute()
    clearTrails()
    local _, _, h = refs()
    if h then pcall(function() h.CameraOffset = Vector3.zero end) end
    if h and baseWalk then h.WalkSpeed = baseWalk end
    if baseFov then pcall(function() Workspace.CurrentCamera.FieldOfView = baseFov end) end
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    pcall(function() RunService:UnbindFromRenderStep("SpiderAnim") end)
    if dbg.cust and dbg.cust.track then pcall(function() dbg.cust.track:Stop(0) end) end
    pcall(function() gui:Destroy() end)
    pcall(function() fx:Destroy() end)
    _G.SPIDER_UNLOAD = nil
end

task.delay(3, function()
    local txt = dumpChar()
    print("[Spider] " .. txt)
    local n = 0
    for _ in pairs(joints) do n = n + (1) end
    if n == 0 and setclipboard then 
        pcall(setclipboard, txt) 
        print("[Spider] nenhuma junta achada: o relatório do personagem foi copiado para a área de transferência") 
    end
    pcall(function()
        if writefile then
            if makefolder and isfolder and not isfolder("GameDump") then makefolder("GameDump") end
            writefile("GameDump/spider_char.txt", txt)
        end
    end)
end)

print("[Spider] pronto: E teia | Q zip to point | X web zip | C mergulho | R truque | Shift correr (liga/desliga) | F parede | Z liga/desliga tudo | End sair")

-- teste de comunicação
task.spawn(function()
    task.wait(3)
    local HttpService = game:GetService("HttpService")
    local ok, err = pcall(function()
        local response = HttpService:GetAsync("http://localhost:3000/status")
        print("[TESTE] servidor respondeu: " .. response)
    end)
    if not ok then
        print("[TESTE] erro: " .. tostring(err))
    end
end)
