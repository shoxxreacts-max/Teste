--// Spider-Man (local, executor) - travessia inspirada em Marvel's Spider-Man Remastered.
--// VERSÃO SEM DOPAMINA: mesma física, controles e animações, sem efeitos extras de câmera/som/tela.
--// Balanço com física de pêndulo, swing jump, mergulho, web zip, zip to point / point launch,
--// corrida na parede, truques no ar, corrida no chão e FOV de velocidade.
--//
--// Controles iguais ao Marvel's Spider-Man Remastered no PC:
--//   Shift (segurar) = no chão corre (e sobe correndo pelas paredes); no ar balança, encadeando teias enquanto segurar; soltar = larga a teia
--//   Espaço = pular | no balanço: swing jump (no começo da subida do arco sai "perfeito", mais forte)
--//            no ar: web zip (apertar de novo bem no fim do zip = web zip perfeito) | na parede: pula dela
--//            chegando no ponto do C: point launch
--//   C = zip to point | X = mergulho (liga/desliga) | as acrobacias saem sozinhas ao soltar a teia
--//   Virar: WASD (relativo à câmera) ou só girar a câmera; o balanço e o voo entre teias seguem
--//   Z = liga/desliga todas as mecânicas | End = descarregar
--// Controle (igual ao jogo): R2 balança/corre, A (X no PlayStation) pula/web zip, L2+R2 zip to point, L3 mergulho;
--// analógico ou câmera viram.
--// Celular: segure Teia (no ar balança, no chão corre); o botão de pulo faz o swing jump e o web zip; tocar na tela lança teia ali.

local CFG = {
    -- SKINS (só você vê). Aperte a tecla de novo para voltar ao normal.
    -- shirt/pants: número do ID da roupa (o número no link do catálogo) ou "arquivo.png". acc: IDs de acessórios (máscara).
    -- FILL: troque os 0 pelos IDs das skins
    Skins = {
        { key = Enum.KeyCode.F2, name = "Homem-Aranha clássico", shirt = 0, pants = 0, acc = { 82374306814406, 72766320479607 }, hideAcc = true },
          -- cabeça anterior: headBundle = 101439011550754 (redonda) ou a máscara 81979416586771 em acc
        { key = Enum.KeyCode.F3, name = "Miles Morales",         shirt = 0, pants = 0, acc = { 83104431524068 }, hideAcc = true, headBundle = 29348493314605, headAsset = 121637254627145 },
        { key = Enum.KeyCode.F4, name = "Simbionte (preto)",     shirt = 0, pants = 0, acc = { 120649558849572 }, hideAcc = true },
        { key = Enum.KeyCode.F5, name = "Homem-Aranha 2099",     shirt = 0, pants = 0, acc = { 116097065252790 }, hideAcc = true },
        { key = Enum.KeyCode.F6, name = "Homem-Aranha com garras", shirt = 0, pants = 0, acc = { 90519316625246 }, hideAcc = true },
        { key = Enum.KeyCode.F7, name = "Homem-Aranha de Inverno", shirt = 0, pants = 0, acc = { 96834864121188 }, hideAcc = true },
        { key = Enum.KeyCode.F8, name = "Iron Spider", shirt = 0, pants = 0, acc = { 127119918605774 }, hideAcc = true },
        { key = Enum.KeyCode.F10, name = "Spider-Gwen", shirt = 0, pants = 0, acc = { 132207333112817, 81160585006453 }, hideAcc = true },
        { key = Enum.KeyCode.F1, name = "Venom", shirt = 0, pants = 0, acc = { 109788970921783, 81120016245615 }, hideAcc = true },
        { key = Enum.KeyCode.H,   name = "Andrew Garfield", shirt = 12395538700, pants = 8708253428, acc = { 112892516181618 }, hideAcc = true },
    },
    -- teclas como no Spider-Man Remastered (PC). Espaço (pulo/web zip) vem do próprio pulo do Roblox
    SwingKey = Enum.KeyCode.LeftShift, ZipKey = Enum.KeyCode.C, DiveKey = Enum.KeyCode.X,
    UnloadKey = Enum.KeyCode.End,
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
    TapWeb      = true,  -- celular: toque rápido na tela, no ar, lança teia ali (false = só pelos botões)
    ClickWeb    = false, -- true = botão esquerdo do mouse também lança a teia (no jogo original ele é o ataque)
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
    WebTurn = 2.2, WebSmooth = 4,   -- WebTurn: curva máxima (rad/s); WebSmooth: quão rápido a curva entra e sai (menor = mais suave)
    CamSteer = true,     -- sem apertar nada, o balanço vira sozinho para onde a câmera olha
    CamSteerTurn = 1.4,  -- curva máxima (rad/s) seguindo só a câmera
    AirSteer = 1.3,      -- no ar entre uma teia e outra: quanto dá para virar (rad/s) com WASD ou a câmera (0 desliga)
    WebBoost = 55, WebBrake = 60,   -- WASD na teia: o balanço vira para onde você aponta, até WebTurn rad/s, W acelera e S freia (studs/s por segundo)

    -- sensação: câmera, sons e efeitos que dão peso aos movimentos (Juice = false desliga tudo isso)
    Juice = false,       -- VERSÃO SEM DOPAMINA: sem tranco/tremida/inclinação de câmera, sem sons extras, sem flash, sem fumaça, sem flutuar no topo
    ApexFloat = 0.6, ApexTime = 0.3,     -- no topo do swing jump / point launch / web zip a gravidade cai para 40% por até 0,3 s
    FovKick = 1.0,       -- tranco de FOV nos impulsos (0 desliga)
    CamRoll = 1.0,       -- a câmera inclina nas curvas da teia (0 desliga)
    CamShake = 1.0,      -- tremida curta só nos impactos: pouso forte e impulsos grandes (0 desliga)
    WindSound = true, WindVolume = 0.45, -- vento que cresce com a velocidade
    FxVolume = 0.6,      -- whoosh dos impulsos, baque do pouso e o "ding" do perfeito
    Particles = true,    -- fumacinha onde a teia bate
    FxUrl = "https://raw.githubusercontent.com/shoxxreacts-max/Teste/main/",   -- pasta dos sons no GitHub (raw); sem o arquivo lá, usa o embutido
    FxFiles = { wind = "sfx_vento.mp3", whoosh = "sfx_whoosh.mp3", ding = "sfx_perfeito.mp3", thud = "sfx_pouso.mp3" },
    -- baixa uma vez para SpiderSounds/. Trocou um som no GitHub? apague o arquivo dele em SpiderSounds

    -- pontos de empoleirar (círculos nas beiradas e quinas, como no jogo)
    PerchPoints = true,  -- false = sem círculos (o zip to point volta a ir para onde a mira aponta)
    PerchRange = 200,    -- até que distância procura pontos
    PerchMin = 12,       -- pontos mais perto que isso não contam
    PerchAngle = 20,     -- o círculo marcado precisa estar a até esse ângulo do centro da tela

    -- animações
    ProAnim = true,      -- animações refeitas (rápidas, com molas: sobra, atraso e pernas soltas); false = poses antigas
    LayoutChance = 0.5,  -- chance do swing jump sair no mortal esticado de braços abertos (0 a 1)
    LayoutTwoAir = 1.45, -- se for ficar no ar pelo menos esse tempo (s), dá duas voltas em vez de uma
    GameAnims = false,   -- true = usa as animações gravadas do outro jogo (R6) quando ProAnim estiver desligado
    GameRunSpeed = 45,   -- velocidade (studs/s) em que a corrida gravada roda no ritmo original

    -- queda e pouso
    FallFov     = 24,    -- FOV extra quando está caindo rápido
    LandMinFall = 26,    -- queda mínima (studs) para o pouso agachado
    LandSlow    = 0.3,   -- velocidade de andar durante o agachamento do pouso
    ScanBuildings = false, -- varredura do mapa por edifícios (pesada; a mira por clique não precisa dela)
    AcroAll     = false, -- VERSÃO SEM DOPAMINA: sem contador de acrobacias na tela (true = volta)

    -- soltar / swing jump
    JumpUpTop   = 125, JumpUpLow = 52,    -- swing jump: altura no topo e embaixo do arco
    JumpFwdTop  = 36, JumpFwdLow = 115,   -- e a velocidade para a frente
    EndUp = 30, EndFwd = 62,             -- fim natural do balanço
    ReleaseFwd  = 0.35,                  -- parte da velocidade que vira altura extra

    -- mergulho / web zip / zip to point
    AutoSwingH = 6,      -- segurando Shift no ar: a teia sai sozinha a partir dessa altura do chão
    ChainAfterJump = false, -- true = depois do swing jump, com o Shift ainda segurado, a próxima teia sai sozinha no topo (como no jogo)
    RunSwing = false,    -- true = correndo com Shift e pulando, a teia sai sozinha (como no jogo). false = só sai se apertar Shift no ar
    AirZipMinH = 12,     -- o Espaço no ar só faz web zip acima dessa altura do chão (pulo normal não solta teia)
    PerfectBoost = 1.2,  -- swing jump / web zip no tempo certo: multiplica o impulso
    WebZipWindow = 0.14, -- folga (s) antes e depois do fim do web zip para o próximo sair perfeito
    LaunchWindow = 0.3,  -- point launch: Espaço até esse tempo depois de chegar no ponto ainda vale
    VaultRun = 34,       -- correndo pela parede até o topo: velocidade com que sai correndo no telhado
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
    -- peças sem colisão (gatilhos invisíveis, vidro decorativo, efeitos) não contam como parede
    pcall(function() rp.RespectCanCollide = true end)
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
local SND = { last = 0, tried = false, asset = nil, data = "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" }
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

-- ===== sensação (juice): sons sintetizados, tranco de câmera, flash do perfeito, fumaça da teia =====
SND.fx = { wind = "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D8X7ZAlCLAnDU2MJPIuFlWhMuHBY4Gny6ZNQs45abDywE04ETriLSiK72a1u0mNmLPUKErFCxVRC9L1qgEgFi//zUMTtHIJG4YxIxRxJ6MS4lzNE6MymxyT6+BEVkGjVDchfZMnW6mQsg01kWSP0xZ6a+U8BYTcww1iZGJOK4VmJGJc1KnLVHiaJOL6u2Tr9DHUtjzClccQY/cZewQIsQhn3KCwADfhxS5J13ffrHf/rvN5c6enjPf/+Of/P1n/y1Rv/81LE8B2ZftlqSYaUUFZaDa5AH0fDMrsFTgssImtQGFmIrDCp+VBCzzZeypqYaJYgRw/azdzsqSsbcyjH3MLfaLznIjFAQO4QARoTlKwch8TkBKZGAF5UXlCKIoUscPEMbGJWy2UlHsFq4WImLwMPdhOWrQ5FdDxXVpeYe5aA0LwQkP/zUMTvHcmK1WBhhrUeiDMGBDFMNQ5SpJMEkFnHA8sS2FHF/TzCi+Y6tJHIst7bSsSyjXM1O1Y9+TYB6JlE5FTyHoLGQ+GDryIvFzJo7kB4+PjUpIgVLXAd4bfiRoxsoWHdiqnlh4ZOLJF2hA+TQRtGqFUBWs4PWYdpogidOBYoNIj/81LE7Bx5PtjgYkxQjHuaBpFZ9gmKEYvduIlWSBtVSeFEOV0CB7kMUzEc3lRJndKc2NGH2yMFPaZhEGVAuZmRLKnFLLBQFTAgVJl1A6aPws0xH4CWcfjjK7nWqsFb6C4XfIMUTAQ4ydtxscgUw6XNgiThyc5NSxRtVUl0AhW/ambabP/zUsTwHLFm2CJJhpxlRFsGXopgqZlUNmi8IAxp1Z7LbFA+K84OhqDXp9yK9CEavpQ6ksf5EDaT5cjmVS5h2NNmUCfmUrFGboKy9qplQrUdGswPZGFDVwunmmxsZ9USz9tVVmGj+asHLFp2+uz/yVjuTWmHrHGexZYmrW+1LuFmlZaN//NQxPMcqRbdbUkwAHiZqmtpxhVgw6bhPJ47NLTbDNhSxIcrLqtZ8z21rG741rVrSb1PWeWtcfd6Wkm/rChStWo2MWtBi+n8a8PePnOvHiW9/bOd2xCtWlosKFE8mTE1oV6QRVyzrTIAGB5mZ9EiRGfWmmgoTYKASLVpEAigoCXlAf/zUsT1Nquu1tWZeAEylLoY0xjcxkMKNoGAiBgIU6shpjGM6lATP6GNMYz/+pSylK3ylKWhjFb1KWUpf///UxjdAwExgIz83/////mN5WQCAmMZ1LDATA3WQyE/4XBtTEFNRTMuMTAwVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV//NSxJAa66p54cYQAVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVU=",
    whoosh = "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",
    ding = "SUQzBAAAAAAAI1RTU0UAAAAPAAADTGF2ZjYwLjE2LjEwMAAAAAAAAAAAAAAA//NwwAAAAAAAAAAAAEluZm8AAAAPAAAAHQAAD4IAFBQUHBwcJSUlJS0tLTU1NTU+Pj5GRkZGT09PV1dXV19fX2hoaHBwcHB5eXmBgYGBioqKkpKSkpqamqOjo6Orq6u0tLS8vLy8xMTEzc3NzdXV1d7e3t7m5ubv7+/v9/f3////AAAAAExhdmM2MC4zMQAAAAAAAAAAAAAAACQCtgAAAAAAAA+CnoEA3wAAAAAAAAAAAAAAAAD/81DEABkDApVXQ1ACOpJBwQf9ev8RETiO7u7gYG5gXABQAQDQJYC4AsGs0nPPIyc888wwwxv888888wwwwwwz/8wz0IBFk4wBsAoAVBEEhGIgRA8MMM//zDDDDP//////zz//3QeCIEQPGU8eDww5kOB8OBcAAmthACTAETwCEMD5//NSxBEdozbSX42gA0wny+MUG95SFpEFEpDuohwGMBVABH6wMUCAw4EbZoiBkFCWBgRLYsoipASkZur/XXZSv/+gwNzxoI/MwFgI7/zIGgQrelX///////rYsCdwtMMbf/G6Jj//j+MHlogyRdYxyzX3pfq6ABYgClNKaK8JK8J2EUn/81LEEBvy8smfw5gDzSmlPopEOD0gN8RQJBiJGT2uqgty4Zmx43TVpqZOmpl90EkFugtNTILT/1GQtQ4TXpGTv/////9TJqZl//////rRRFZENLpJr/88i0jzkPZ/57NIN2uRRpJzG0mck5ZlckkiAMgAhAh1ogyYBKHAqYBKCgVABP/zUMQWHxpG3l42mw4saCjAELmtlv/+11LTv3t/lnjrtNnSofDQoyTEx/w8Q8LhEkQuAlq6XieZwYw70ekUM0kaoZ3///8q////dbJUVMkmanDYuoEsTikOEegXoPoAugUc0LpENHhn//kv///WNLIYdGUqMAACYgD//ndbqSt9FVz/81LEDhw68nheB2rQGBkYvRCYDAEoATEcxec7zvMqaZgpopVAIgFEw41UwOCVRRtEzigOntPs/////6KRdAeSAcRx6PPUtb/////dExI4a4oQLbgkHAF3CBvJmBspEwMIAEYJbZ//////TDBoXahVQH/1nzdSVww1svYYCIIpkMmMGP/zUsQTHWryaCgHqtIZgIgUAUwbgClLJfYz5lSxl/mspzAgAkwHwajJkReML0CwSANYUBADTAyARZMTqSP////7OVQEk4ESiHs8mtS1/////9ZgZkME9gOEAGVYaDdQUAAcNhbzzt/////6YY6G0oJAB/+9b5blkPssQBmBABQZzhhZ//NQxBMd2u5gMAeq0IKABxgAAHGDWBisPKK+GqtNFoFaEniNALGCIAuaL5EpESqBgSwqAOVAIjARAwdEpHVL////+zmgC4uAaWREzRNaC0f////+gmXCLitACQeBm2PAHA8PjBYajgN0P/////rFCii1AL//eu3p+KNumYVgRmjSRP/zUsQQHSLuXBAHqtIGC2AGBQETBABGYVHbm+4bsQ+xBAGYBQBRghgvmksaGYioHpgUAJGAEAUYAoEJgJgYsQJtBND////9MuAVAgDSKJ9BOgmY/////92NycHGF9ANqN8BoKCOALB8m0F//////j5JFSAAAv/+sce3rUhacYDAedlC//NQxBEXQu5oWAdq0PkQoIgCEJXJpscudxqxx41gBGBJgIMBur2xiEGRgCAaRYQABhAADfmjt/////qL4KBpPs6//////s54UEBoUiB2yHiCBkv/////+dZH/+8ssaaWv8nKYBYIBnJiAhwMSO5gNgcKXQ7TY5WaaGnRZkkqMgLAAP/zUsQpF6JOXCAHqtCXMI1Z0wXgTR0ARjgOASDAilukkau3////61CJgoDl///////dEvBbkDUwXDwkYJ7J09//+SX//8ca0zEm4ioABgBA0mcUS0YEgA68jBUA9FgAX6ltqrTRl/XKXahKMAYA0wOQfDOkUcMRcDIeAxQ6AAB8wQAJ//NSxEAZIk5UAAeq0NXRFTZH/////UGHD7I///////WZFEGoCA0qExORiIDFY7//+SX//mVaZkj4qdFgAsZCMMus6swAwGFmGEeBkPAJPLPWa0zKoee1cZEAAPAZkQYprtiqmMYAMYHYBZgAgJiADYwCQSmqkodUv////+oM9Mm/////81DEURkKTkwAB6jQ///qOkoEwYHomDknwupLRr//9qr//vKtBH3gWDFADACEeYkSIBgFgQgYAMwpgESYAx86K/jUzpHLTEAIAJgKAPGCuFGa1Sq5img0mBwBEYBwChgKgWmBqCGlYQcuJoJ/////qDcjYb//////6zAphgwDM3Rl//NSxGEZclJIAAeo0AuBvxba///uq8ofdgAXAFMA4GoxZD3zAsAaMAAAYMEnQjgS3z78tgFqib4oAQDQLTASDeMuN5owWggDARAfMAkAEBAcGDEAci2PBbPO3////8XoxG//////9akzAUmBiZAuMmxMTSr//f50kbchYcCABGBKC2b/81DEcRhSTkgAB6jQbShIYLID5gEgKmE4BMho/9JnWlL/NaWiiEIADQCBsYEwg5kjyemHoEaYAYCSIpgPgLGEGAoNACjSKpsz/////x8iot//////6nQNyCAbaCLATAo6dRf/63y3LHfXQEABmBcBIaWxsZg2AKGAMAwYPIJKlcQr//NSxIQY2k5AAAeo0Ny7EoZZyupH0DAFGA4AuYN4URsHNHGOSCANA8CABIwAgQTBcBRRSHNLyKv1f///yiKj///////diDAcVALeUxwK/9bytUUjexi5QAQYHYBhsmk5GEOAOYAoEJglA4JHPDNVaCSxJ+mKIRhgDhgZgCmE4B8cZIr/81LElhhCTjwIB6jQcZJgIBgzgUmAqBaYBALwqD0luOgpnE0Gf////8ef//////7JCugcwGN4wIei/96xs2pbAzTS7RgVAnhFyJMGqDAEgoDWXhdqU1rsotxxgZdQwAwDzAcA4MGsP821oIzGDChMEoDgwGgIDApA5MGUFUOAEHGThv/zUMSrGHpONAAHqNDoJ/X////UVf//////qqWNYBi2Vlk0l1X//HKtSyqGWVBYAEwFQbjTJHpMEcAAhADMEUFYOAGd2XWdX4dcFbRKACMAKCEEUwBhMDKtoyMA4LAwDwLTARABDgWDCOAGKAExiFs87f////zh7//////69Q/gfEb/81LEvhgqTjQAB6jQLkVbq///////Wv/8saWaiLxLJFQDjAECjNIg6wwLgG1AjCQBXEgGW2itrUpcpYZHkKgBAABUwEwSDBUFHNFO28xkArTAhAULOmBWBoYVYHAcAqKWIibM/1f///zn//////7VLHwAb5ggRJ//1/8//9rsKlUEtv/zUsTTGapONAAHpNAFtkAAg6BWKCKGja3+DQSAcAwYkoMA8CUq17qKPt2YCg6EADAoB0wJwBjBYAtMP0P48pKUDOvBcMJwBIwDgRjAIChMKgMUwAwCBAUcoonFu3//b/+cf//r////pU0B1gJQE+ZjZU/533cl9G5X2e3/IdD/6P/8//NQxOIYukosAAek0PGrMQGyBBGFAGjAVDJMHJf4wLwOzAPANMPIA0eAoanJrcogOSPMnwEAHmA0AMYI4E5hnBXHaimQZcwQxhGgjmBSCGYEQPhgOBSA0AEWYQ8uGaDO2v///+k//////V/O80A0sqIFtvJ/TW7+3u92vZ9Ps6upcf/zUsT0H0JuHAAXqOzLKAAEYUrL0aghKDNe9V5RDbKEBZgFAlGMcYyYEwCAEACAQcafcUt4V6S/Hm5pUA0AkwCgKjA/DTNLZwEw8wfzAsAmMA4A4wHQGzBVAxRoHeaG6Cf1/6v//v/6X/////pBtzzn/5Lo/f6/+z+p//7/1qWpMuEH//NQxO0dckogAAek0BQAYrA5DA3BhNK1MYweQKTAPAhMLYEIuI7dJnOSJxVMRkAAgARKoFhYBzGRzjIP9MMIEQwwCQSTAfABBQTokOYRAbCGkKWjdBXq/2//9X//q///9S2S5iBcnlJr/nPdVJf7+z+xXsxL5yu5r5f/+yPluKOOpf/zUsTsG3I+MlQPoOyBAB5gfAKGwcdiYRQDBgGASGEGDSjvBFDhTOyzpIYtSAQCDAMAfMCsFowkhizcd3TMmIM0wSwEgsAqYGoLhhsg1AoCUHcOUlkX20v/2///9X/V//X66pm2ZAKaVX+keorTl/d07fs7fUmtyV0dCv8P//IxWrMn//NSxPQc8m4cAI+jCHyU+PAAmBmBIa/Y2gKDzMAEBswKAbEMn1lWNDBTgrpS6GgCRIDIwQgBTDFB0OkBdQy4QCDB6AYMA4DQgB5MFoJkQgACSjuJpxb9S/r6/9uj0/1///t9/+gpcxBsIzHq1TrdVlfvZvd9Nv9HX1tv+wnVrjjgALz/81DE9h3achgAD5rsHkuWdb1fyAZqTYs8WoG6gGA4FwGDYCYLSMAwIgNBt8JAdDRQwWRc2NSJlwi4N0A2AOhAwgiRAxWi5A5OsKAzhEWAwyACBACgDCkEQDAkDIG1AxgszL+/X/1/7+3/6v9X///+op/X/t//1dXZ7JJ+tQBQwYAD//NSxPMeCnIYAA+a7EAABi8OAIAfOakr2HCDT+XgZAfc3QhswemFwFQGJQG50DDwGHNDIQbeDdB44gMOi0WEOXAwiDwb8JaGBBPgAgJClUDRydgGD4DLApDZxxHgMLjIDGYSAwKDg1WJw/s6BotM3BtiF8g4sg4gCKCEdf8ih41Plwj/81DE8B0iPjI1QbAAodJ8iYNmwGgYBgICgPAgDwKKOAoAQteBul//QZnQQWmboMzjjGgK1GeGPKwzI6h1ETJAZUfX//+/++TZsTpSMjc8TJwvmxdMjh89//v6cqIwZFDQSB4JEQCRcbrhIADcstshC4VMKIWYhT4hT2qtc0jrzOej//NSxPA1Qx5xv4uoAJKWqq00iE1JFGSwNQ7KnQVdKvywc4aWGvwakYlOiV31HuS/xFyp3+o9xL/lus7/+SVMQU1FMy4xMDBVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/81LEkRLg7l5fwTAAVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVQ==",
    thud = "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" }
SND.fxAsset, SND.fovK, SND.shake, SND.roll = {}, 0, 0, 0
function SND.getFx(name)
    if SND.fxAsset[name] ~= nil then return SND.fxAsset[name] or nil end
    SND.fxAsset[name] = false
    pcall(function()
        if not (getcustomasset and writefile and isfile) then return end
        if makefolder and isfolder and not isfolder("SpiderSounds") then makefolder("SpiderSounds") end
        -- o do GitHub tem prioridade; sem ele, o embutido
        local gf = CFG.FxFiles and CFG.FxFiles[name]
        if gf and isfile("SpiderSounds/" .. gf) then SND.fxAsset[name] = getcustomasset("SpiderSounds/" .. gf) return end
        local f = "SpiderSounds/fx_" .. name .. "_v1.mp3"
        if not isfile(f) then writefile(f, SND.dec(SND.fx[name])) end
        SND.fxAsset[name] = getcustomasset(f)
    end)
    return SND.fxAsset[name] or nil
end
-- baixa os sons do GitHub no começo (fora do quadro: o download espera a resposta) e troca o vento se ele já estiver tocando
function SND.fxFetch()
    if not (CFG.Juice and CFG.FxUrl ~= "" and CFG.FxFiles) then return end
    task.spawn(function()
        pcall(function()
            if makefolder and isfolder and not isfolder("SpiderSounds") then makefolder("SpiderSounds") end
        end)
        for name, file in pairs(CFG.FxFiles) do
            pcall(SND.fetch, CFG.FxUrl .. file, "SpiderSounds/" .. file)
            SND.fxAsset[name] = nil
        end
        if SND.wind then
            local id = SND.getFx("wind")
            if id then pcall(function() SND.wind.SoundId = id end) end
        end
    end)
end
function SND.sfx(name, vol, pitch)
    if not CFG.Juice then return end
    pcall(function()
        local id = SND.getFx(name)
        if not id then return end
        local snd = Instance.new("Sound")
        snd.SoundId = id
        snd.Volume = (vol or 1) * CFG.FxVolume
        snd.PlaybackSpeed = (pitch or 1) * (0.95 + math.random() * 0.1)
        snd.Parent = game:GetService("SoundService")
        snd.Ended:Connect(function() snd:Destroy() end)
        snd:Play()
        task.delay(6, function() if snd.Parent then snd:Destroy() end end)
    end)
end
-- tranco: abre o FOV de uma vez e volta sozinho; shake = tremida curta
function SND.kick(fov, shake)
    if not CFG.Juice then return end
    SND.fovK = math.max(SND.fovK, (fov or 0) * CFG.FovKick)
    SND.shake = math.max(SND.shake, (shake or 0) * CFG.CamShake)
end
-- acertou o tempo: "ding" e um brilho dourado rápido na tela
function SND.perfect()
    if not CFG.Juice then return end
    SND.sfx("ding", 0.55, 1)
    pcall(function()
        if not SND.gui then return end
        local f = Instance.new("Frame")
        f.Size = UDim2.fromScale(1, 1)
        f.BackgroundColor3 = Color3.fromRGB(255, 226, 140)
        f.BackgroundTransparency = 0.86
        f.BorderSizePixel = 0
        f.Active = false
        f.ZIndex = 0
        f.Parent = SND.gui
        game:GetService("TweenService"):Create(f, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
        task.delay(0.35, function() f:Destroy() end)
    end)
end
-- fumacinha branca onde a teia bate
function SND.puff(point, size)
    if not (CFG.Juice and CFG.Particles) then return end
    task.spawn(function()
        pcall(function()
            local a = makeAnchor(point)
            local pe = Instance.new("ParticleEmitter")
            pe.Texture = "rbxasset://textures/particles/smoke_main.dds"
            pe.Color = ColorSequence.new(Color3.fromRGB(245, 245, 245))
            pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6 * (size or 1)), NumberSequenceKeypoint.new(1, 2.6 * (size or 1)) })
            pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1) })
            pe.Lifetime = NumberRange.new(0.25, 0.5)
            pe.Speed = NumberRange.new(6, 14)
            pe.Drag = 6
            pe.SpreadAngle = Vector2.new(180, 180)
            pe.Rate = 0
            pe.Enabled = false
            pe.Parent = a
            pe:Emit(10)
            task.wait(0.8)
            a:Destroy()
        end)
    end)
end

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
    SND.puff(point, 1)
    -- a teia sai com folga e estica num estalo
    if CFG.Juice then
        local sg = (math.random() < 0.5) and 1 or -1
        b.CurveSize0, b.CurveSize1 = 7 * sg, -4 * sg
        pcall(function()
            game:GetService("TweenService"):Create(b, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { CurveSize0 = 0, CurveSize1 = 0 }):Play()
        end)
    end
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
-- para onde virar: WASD/analógico (relativo à câmera) ou, sem nada apertado, para onde a câmera olha.
-- Devolve a direção (ou nil) e o limite de curva. S puro (para trás) não vira.
function PULL.want(hum, heading)
    local m = PULL.move(hum)
    if m.Magnitude > 0.1 then
        if m:Dot(heading) < -0.85 then return nil end
        return m, CFG.WebTurn
    end
    if not CFG.CamSteer then return nil end
    local lk = Workspace.CurrentCamera.CFrame.LookVector
    local f = V(lk.X, 0, lk.Z)
    if f.Magnitude < 0.2 then return nil end
    f = f.Unit
    -- câmera quase alinhada (menos de ~12 graus) não mexe; olhando para trás também não (é só olhar em volta)
    local c = f:Dot(heading)
    if c > 0.978 or c < -0.5 then return nil end
    return f, CFG.CamSteerTurn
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
    if how == "end" or how == "release" then
        -- soltar o Shift: larga a teia mantendo o embalo (o impulso forte é do Espaço, como no jogo)
        endLaunch(hrp, hum)
    elseif how == "jump" then
        -- embaixo do arco vai mais para a frente; em cima vai mais para cima
        local hi = math.clamp((u.Unit.Y + 0.85) / 0.85, 0, 1)
        local up = CFG.JumpUpLow + (CFG.JumpUpTop - CFG.JumpUpLow) * hi
        local fw = CFG.JumpFwdLow + (CFG.JumpFwdTop - CFG.JumpFwdLow) * hi
        -- tempo certo: já passou do fundo e está subindo do outro lado (20 a 60 graus)
        local past = u.X * swingHeading.X + u.Z * swingHeading.Z
        local arc = math.atan2(past, -u.Y)
        local perfect = arc > 0.35 and arc < 1.05 and hrp.AssemblyLinearVelocity.Y > 0
        if perfect then up, fw = up * CFG.PerfectBoost, fw * CFG.PerfectBoost end
        launch(hrp, hum, up, fw, nil, 0.08)
        diveT = CFG.DiveTime
        PULL.gaFlip = os.clock()   -- dispara a cambalhota do swing jump
        if not CFG.ChainAfterJump then PULL.intent = false end   -- voa solto: a próxima teia é só apertando o Shift de novo
        PULL.anPerfect = perfect
        PULL.apArm, PULL.apUsed = os.clock(), 0
        SND.sfx("whoosh", perfect and 1 or 0.8, perfect and 1.15 or 1)
        SND.kick(perfect and 15 or 9, perfect and 0.3 or 0.12)
        if perfect then SND.perfect() end
        if CFG.AcroAll then acroAdd(perfect and "Swing jump perfeito" or "Swing jump") end
    end
    -- soltura (pose do filme): dura até o topo do pulo, que é quando a queda começa e a próxima teia pode sair.
    -- Saiu já no topo ou caindo: não há subida para animar, então não tem soltura.
    if launching and CFG.ReleaseTime > 0 then
        local vy = hrp.AssemblyLinearVelocity.Y + (IMP.t > 0 and IMP.dv.Y * (IMP.t / IMP.dur) or 0)
        if vy > 14 then
            REL.on, REL.t = true, 0
            if how ~= "jump" then PULL.gaRel = os.clock() SND.sfx("whoosh", 0.45, 1.1) end   -- manobra leve ao soltar
            REL.dur = math.clamp(vy / Workspace.Gravity, 0.25, CFG.ReleaseTime)
        end
    end
end

-- a teia puxa até o ponto (zip); alvo = ponto final já com a folga da superfície
local function zipTo(target)
    local char, hrp, hum = refs()
    if not hrp then return end
    if mode == "perch" and PULL.pch then PULL.pch.exit() end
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
    local pc = PULL.pch
    if CFG.PerchPoints and pc and pc.best and not (src and src.touch) then
        local b = pc.best
        zipTo(b.pos + V(0, pc.standH(), 0))
        ZP.perch = { pos = b.pos, out = b.out }
        anchorKind = "ponto (empoleirar)"
        return
    end
    ZP.perch = nil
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
    -- segurando WASD (ou só olhando com a câmera): a próxima teia já sai para esse lado (rua acabou, vira na outra)
    local mv = PULL.want(hum, heading)
    if mv and mv:Dot(heading) > -0.7 then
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
    FF.on = false   -- a teia saiu: acaba a cena da falha
    if swingHeld then PULL.intent = true end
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
    -- apertou bem no fim do zip anterior: sai perfeito, sem esperar a recarga
    local now = os.clock()
    local perfect = PULL.azEnd ~= nil and math.abs(now - PULL.azEnd) < CFG.WebZipWindow
    if airZipCd > 0 and not perfect then keyInfo = "Espaço: web zip recarregando" return end
    if mode == "climb" then stopClimb(false, "web zip") end
    if not inAirNow(hrp, hum) then keyInfo = "Espaço: não está no ar" return end
    if REL.on then keyInfo = "Espaço: espere a soltura terminar" return end
    if FF.try() then return end
    if mode == "swing" then stopSwing("drop") end
    airZipCd = CFG.AirZipCd
    airZipT = 0.35
    PULL.azEnd = now + airZipT
    PULL.apArm, PULL.apUsed = now, 0.12   -- flutua menos que o swing jump
    SND.sfx("whoosh", 0.6, 1.3)
    SND.kick(perfect and 11 or 6, perfect and 0.15 or 0.05)
    if perfect then SND.perfect() end
    if CFG.AcroAll then acroAdd(perfect and "Web zip perfeito" or "Web zip") end
    local cl = Workspace.CurrentCamera.CFrame.LookVector
    local dir = V(cl.X, math.clamp(cl.Y, -0.15, 0.55), cl.Z).Unit
    local v = hrp.AssemblyLinearVelocity
    -- corrige a trajetória: mantém boa parte da velocidade e soma o impulso na direção da câmera
    local boost = perfect and CFG.PerfectBoost or 1
    hrp.AssemblyLinearVelocity = capSpeed(v * 0.55 + dir * (math.max(v.Magnitude * 0.55, CFG.AirZipSpeed) * boost), CFG.MaxSpeed + 30)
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

-- Shift segurado no ar (como o R2 no jogo): prende a teia sozinho, inclusive depois de pular do chão, do web zip, da parede ou do zip
function PULL.autoSwing(dt, air)
    PULL.autoCd = math.max((PULL.autoCd or 0) - dt, 0)
    if not swingHeld or mode ~= "none" or REL.on or (FF.on and FF.t < 1.5) or AIR.landT > 0 then return end
    if not (PULL.intent or CFG.RunSwing) then return end
    if not air or AIR.t < 0.15 or (AIR.h or 0) < CFG.AutoSwingH or airZipT > 0 or trickT > 0 or PULL.autoCd > 0 then return end
    PULL.autoCd = 0.3
    local low = (AIR.h or 0) < CFG.MinHeight
    startSwing(nil, FF.done)   -- a primeira teia ainda pode ser a cena da falha
    -- saiu de um pulo baixo: a teia puxa para cima, como no jogo (sem isso o arco raspa o chão)
    if mode == "swing" and low then addImpulse(V(0, CFG.StartUp * 0.6, 0) + swingHeading * (CFG.StartFwd * 0.6), 0.22) end
end

-- Espaço / botão de pulo. O Roblox repete o pedido de pulo enquanto a tecla fica segurada, então só conta apertar de novo.
-- celular: o botão de pulo só chega pelo pedido de pulo do Roblox, que se repete segurado (só conta apertar de novo)
function PULL.onJump()
    if UI.mode ~= "touch" then return end   -- teclado e controle vão pelo aperto real da tecla (abaixo)
    local now = os.clock()
    local fresh = now - (PULL.jl or 0) > 0.2
    PULL.jl = now
    if not fresh then return end
    PULL.jumpAct(now)
end
-- o que o pulo faz: swing jump, point launch, pular da parede ou web zip
function PULL.jumpAct(now)
    lastJump = now
    if not alive or not UI.on then return end
    local _, hrp, hum = refs()
    if not hrp then return end
    if mode == "swing" then
        stopSwing("jump")
    elseif mode == "perch" then
        PULL.pch.launch(hrp, hum)
    elseif mode == "climb" then
        if now - CLM.t0 < 0.25 then return end   -- pulo apertado antes de agarrar não conta
        local n = wallNormal
        stopClimb(false, "pulo")
        wallCd = 0.45
        if n then hrp.AssemblyLinearVelocity = n * CFG.WallJump + V(0, 46, 0) end
    elseif mode == "none" then
        if ZP.arrT and now - ZP.arrT < CFG.LaunchWindow then
            -- point launch atrasado: acabou de chegar no ponto
            ZP.arrT = nil
            launch(hrp, hum, CFG.LaunchUp, CFG.LaunchFwd, flatLook(), 0.1)
            diveT = CFG.DiveTime
            PULL.gaLaunch = now
            PULL.apArm, PULL.apUsed = now, 0
            SND.sfx("whoosh", 1, 0.9)
            SND.kick(14, 0.25)
            if CFG.AcroAll then acroAdd("Point launch") end
        elseif airborne(hum) and (AIR.h or 0) > CFG.AirZipMinH then
            UI.tap("airzip")
            airZip()
        end
    end
end

-- ===== pontos de empoleirar (os círculos do jogo) =====
-- Procura beiradas e quinas de prédios na frente da câmera e mostra os círculos. No C (ou L2+R2) o boneco vai até o
-- círculo marcado e fica agachado na beirada, na pose clássica. Dali: Espaço = point launch, Shift = balança,
-- C = vai para o próximo ponto, X = mergulha, andar = pula da beirada.
do
    local PC = { best = nil, list = {}, scanT = 0, marks = {}, pos = nil, out = nil, t0 = 0, moveT = 0 }
    PULL.pch = PC

    -- altura do centro do corpo em pé sobre o ponto
    function PC.standH()
        local _, hrp, hum = refs()
        if not (hrp and hum) then return 3 end
        return hum.HipHeight + hrp.Size.Y / 2 + 0.05
    end

    -- bloco em pé: devolve o eixo local que aponta para cima
    local function boxTop(part)
        local cf, sz = part.CFrame, part.Size
        local axes = { cf.RightVector, cf.UpVector, cf.ZVector }
        local sizes = { sz.X, sz.Y, sz.Z }
        local bi, bd = nil, 0
        for i = 1, 3 do
            local d = axes[i].Y
            if math.abs(d) > math.abs(bd) then bi, bd = i, d end
        end
        if not bi or math.abs(bd) < 0.95 then return nil end
        return bi, (bd > 0) and 1 or -1, axes, sizes
    end

    -- do ponto onde o raio bateu, acha a beirada de cima mais perto (encosta na quina se estiver perto dela)
    local function ledgeFrom(hit, rp)
        local part = hit.Instance
        if not (part and part:IsA("BasePart") and part.CanCollide) or part.Size.Magnitude < 10 then return nil end
        local ui, sg, axes, sizes = boxTop(part)
        if not ui then return nil end
        local a1, a2 = (ui % 3) + 1, ((ui + 1) % 3) + 1
        local half = { sizes[1] / 2, sizes[2] / 2, sizes[3] / 2 }
        if half[a1] < 1.6 or half[a2] < 1.6 then return nil end
        local lp = part.CFrame:PointToObjectSpace(hit.Position)
        local c = { lp.X, lp.Y, lp.Z }
        c[ui] = half[ui] * sg
        local d1 = half[a1] - math.abs(c[a1])
        local d2 = half[a2] - math.abs(c[a2])
        local ea, eo = a1, a2
        if d2 < d1 then ea, eo = a2, a1 end
        local es = (c[ea] >= 0) and 1 or -1
        c[ea] = (half[ea] - 1.0) * es
        local os2 = (c[eo] >= 0) and 1 or -1
        if half[eo] - math.abs(c[eo]) < 5 then c[eo] = (half[eo] - 1.0) * os2
        else c[eo] = math.clamp(c[eo], -half[eo] + 1, half[eo] - 1) end
        local wp = part.CFrame:PointToWorldSpace(V(c[1], c[2], c[3]))
        if (wp - hit.Position).Magnitude > 80 then return nil end   -- beirada longe demais de onde o raio bateu
        local out = axes[ea] * es
        out = V(out.X, 0, out.Z)
        if out.Magnitude < 0.5 then return nil end
        out = out.Unit
        -- confere: chão firme no ponto, espaço livre em cima e um vão do lado de fora (é beirada de verdade)
        local dn = Workspace:Raycast(wp + V(0, 4, 0), V(0, -6, 0), rp)
        if not dn or dn.Normal.Y < 0.8 or math.abs(dn.Position.Y - wp.Y) > 1.2 then return nil end
        wp = dn.Position
        if Workspace:Raycast(wp + V(0, 0.3, 0), V(0, 6, 0), rp) then return nil end
        if Workspace:Raycast(wp + out * 2.2 + V(0, 0.5, 0), V(0, -7, 0), rp) then return nil end
        return wp, out
    end

    function PC.scan()
        local _, hrp = refs()
        PC.list, PC.best = {}, nil
        if not hrp then return end
        local cam = Workspace.CurrentCamera
        local cf = cam.CFrame
        local rp = getParams()
        local range = CFG.PerchRange
        local found = {}
        for iy = -2, 2 do
            for ix = -3, 3 do
                local dir = (cf * CFrame.Angles(math.rad(iy * 6), math.rad(ix * 7), 0)).LookVector
                local r = Workspace:Raycast(cf.Position, dir * (range + 30), rp)
                if r then
                    local wp, out = ledgeFrom(r, rp)
                    if wp then
                        local d = (wp - hrp.Position).Magnitude
                        if d > CFG.PerchMin and d < range then
                            local dup = false
                            for _, f in ipairs(found) do
                                if (f.pos - wp).Magnitude < 7 then dup = true break end
                            end
                            if not dup then
                                local to = (wp - cf.Position).Unit
                                found[#found + 1] = { pos = wp, out = out, ang = math.deg(math.acos(math.clamp(to:Dot(cf.LookVector), -1, 1))), d = d }
                            end
                        end
                    end
                end
            end
        end
        table.sort(found, function(a, b) return a.ang + a.d * 0.02 < b.ang + b.d * 0.02 end)
        for i = 1, math.min(#found, 4) do PC.list[i] = found[i] end
        if PC.list[1] and PC.list[1].ang < CFG.PerchAngle then PC.best = PC.list[1] end
    end

    -- círculo na tela (fica do mesmo tamanho a qualquer distância, como no jogo)
    local function mark(i)
        local m = PC.marks[i]
        if m then return m end
        m = {}
        m.a = makeAnchor(V(0, -5000, 0))
        local bb = Instance.new("BillboardGui")
        bb.AlwaysOnTop = true
        bb.LightInfluence = 0
        bb.Size = UDim2.fromOffset(40, 40)
        bb.Adornee = m.a
        bb.Parent = m.a
        local ring = Instance.new("Frame")
        ring.AnchorPoint = Vector2.new(0.5, 0.5)
        ring.Position = UDim2.fromScale(0.5, 0.5)
        ring.Size = UDim2.fromScale(0.8, 0.8)
        ring.BackgroundTransparency = 1
        ring.Parent = bb
        local rc = Instance.new("UICorner")
        rc.CornerRadius = UDim.new(0.5, 0)
        rc.Parent = ring
        local st = Instance.new("UIStroke")
        st.Color = Color3.new(1, 1, 1)
        st.Thickness = 3
        st.Parent = ring
        local dot = Instance.new("Frame")
        dot.AnchorPoint = Vector2.new(0.5, 0.5)
        dot.Position = UDim2.fromScale(0.5, 0.5)
        dot.Size = UDim2.fromScale(0.32, 0.32)
        dot.BackgroundColor3 = Color3.new(1, 1, 1)
        dot.BorderSizePixel = 0
        dot.Parent = ring
        local dc = Instance.new("UICorner")
        dc.CornerRadius = UDim.new(0.5, 0)
        dc.Parent = dot
        m.bb, m.ring, m.st, m.dot = bb, ring, st, dot
        PC.marks[i] = m
        return m
    end

    function PC.hide()
        for _, m in pairs(PC.marks) do m.bb.Enabled = false end
    end

    function PC.step(dt)
        if not (CFG.PerchPoints and UI.on) or mode == "zip" then PC.best = nil PC.hide() return end
        PC.scanT = PC.scanT - dt
        if PC.scanT <= 0 then
            PC.scanT = 0.1
            PC.scan()
        end
        local t = os.clock()
        for i = 1, 4 do
            local p = PC.list[i]
            -- o ponto onde você já está não aparece
            if p and mode == "perch" and PC.pos and (p.pos - PC.pos).Magnitude < 5 then p = nil end
            if p then
                local m = mark(i)
                m.a.Position = p.pos + V(0, 0.8, 0)
                m.bb.Enabled = true
                local sel = (p == PC.best)
                local pulse = sel and (1 + 0.08 * math.sin(t * 8)) or 1
                local px = math.floor((sel and 44 or 26) * pulse)
                m.bb.Size = UDim2.fromOffset(px, px)
                m.st.Transparency = sel and 0 or 0.45
                m.st.Thickness = sel and 3.5 or 2
                m.dot.Visible = sel
            elseif PC.marks[i] then
                PC.marks[i].bb.Enabled = false
            end
        end
    end

    -- chegou no ponto: fica agachado na beirada, de frente para fora
    function PC.enter(p)
        local _, hrp, hum = refs()
        if not (hrp and hum) then return end
        PC.pos = p.pos + V(0, PC.standH(), 0)
        PC.out = p.out
        PC.t0, PC.moveT = os.clock(), 0
        mode = "perch"
        hum.PlatformStand = true
        hum.AutoRotate = false
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.CFrame = CFrame.lookAt(PC.pos, PC.pos + PC.out)
        diveT, diving = 0, false
        SND.sfx("thud", 0.3, 1.35)
        SND.puff(p.pos, 0.7)
        SND.kick(4, 0.08)
    end

    function PC.exit()
        if mode ~= "perch" then return end
        mode = "none"
        local _, _, hum = refs()
        if hum then
            hum.PlatformStand = false
            hum.AutoRotate = true
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.Freefall) end)
        end
    end

    -- segura o corpo no ponto; andar pula da beirada para onde você aponta
    function PC.hold(hrp, hum, dt)
        hrp.CFrame = CFrame.lookAt(PC.pos, PC.pos + PC.out)
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        local m = hum.MoveDirection
        if m.Magnitude > 0.5 then PC.moveT = PC.moveT + dt else PC.moveT = 0 end
        if PC.moveT > 0.15 and os.clock() - PC.t0 > 0.35 then
            PC.exit()
            hrp.AssemblyLinearVelocity = m.Unit * 30 + V(0, 36, 0)
        end
    end

    -- point launch saindo do ponto (Espaço): para onde a câmera olha
    function PC.launch(hrp, hum)
        PC.exit()
        launch(hrp, hum, CFG.LaunchUp, CFG.LaunchFwd, flatLook(), 0.1)
        diveT = CFG.DiveTime
        PULL.gaLaunch = os.clock()
        PULL.apArm, PULL.apUsed = os.clock(), 0
        SND.sfx("whoosh", 1, 0.9)
        SND.kick(16, 0.3)
        if CFG.AcroAll then acroAdd("Point launch") end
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
    if trickT > 0 then keyInfo = "T: truque em andamento" return end
    if mode == "climb" then keyInfo = "T: na parede" return end
    if not inAirNow(hrp, hum) then keyInfo = "T: não está no ar" return end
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

-- superfície escalável: peça grande OU continua dos lados (parede de tijolinho / várias peças pequenas)
CLM.solid = function(r, rp)
    if not r or not r.Instance.CanCollide then return false end
    if r.Instance.Size.Magnitude > 7 then return true end
    local n = r.Normal
    local t1 = n:Cross(Vector3.yAxis)
    if t1.Magnitude < 1e-3 then t1 = n:Cross(Vector3.xAxis) end
    t1 = t1.Unit
    local t2 = n:Cross(t1).Unit
    local got = 0
    for _, o in ipairs({ t1 * 1.6, -t1 * 1.6, t2 * 1.6, -t2 * 1.6 }) do
        local q = Workspace:Raycast(r.Position + n + o, -n * 1.8, rp)
        if q and q.Instance.CanCollide and q.Normal:Dot(n) > 0.9 then
            got = got + 1
            if got >= 2 then return true end
        end
    end
    return false
end

-- beiral / sacada / marquise em cima da cabeça: sai pela borda e sobe por cima (sem grudar no teto)
CLM.over = function(hrp, hum, nrm, rp, standD)
    local p0 = hrp.Position
    local lip
    for out = 1, 9 do
        if Workspace:Raycast(p0 + nrm * (out - 1), nrm * 1, rp) then return false end
        if not Workspace:Raycast(p0 + nrm * out, V(0, 10, 0), rp) then lip = out break end
    end
    if not lip then return false end
    local top
    for _, k in ipairs({ 1.2, 2.2, 3.4 }) do
        local o = p0 + nrm * (lip - k) + V(0, 10, 0)
        local r = Workspace:Raycast(o, V(0, -10, 0), rp)
        if r and r.Instance.CanCollide and r.Normal.Y > 0.5 and r.Position.Y > p0.Y then top = r break end
    end
    if not top then return false end
    local ty = top.Position.Y
    -- espaço para o corpo em cima
    if Workspace:Raycast(top.Position + V(0, 0.2, 0), V(0, 4.5, 0), rp) then return false end
    local hh = math.max(hum.HipHeight + hrp.Size.Y / 2, 3) + 0.2
    local A = p0 + nrm * (lip + 0.5)
    -- a parede continua acima do beiral? passa por cima e continua escalando
    local wy = ty + 3.2
    local Aw = V(A.X, wy, A.Z)
    local w = Workspace:Raycast(Aw, -nrm * (lip + 7), rp)
    local keep = w and w.Instance.CanCollide and w.Normal:Dot(nrm) > 0.8 and math.abs(w.Normal.Y) < 0.55
    local B, C
    if keep then
        B = Aw
        C = w.Position + w.Normal * standD
    else
        B = V(A.X, ty + hh + 0.4, A.Z)
        C = V(top.Position.X, ty + hh, top.Position.Z) - nrm * 0.6
    end
    -- o caminho todo precisa estar livre
    local up = B.Y - A.Y
    if up > 0 and Workspace:Raycast(A, V(0, up + 0.5, 0), rp) then return false end
    local bc = C - B
    if bc.Magnitude > 0.05 then
        local r = Workspace:Raycast(B, bc, rp)
        if r and (r.Position - C).Magnitude > 0.4 then return false end
    end
    local face = V(-nrm.X, 0, -nrm.Z)
    face = face.Magnitude > 1e-3 and face.Unit or flatLook()
    local len = (A - p0).Magnitude + (B - A).Magnitude + (C - B).Magnitude
    CLM.mant = {
        from = p0, cf0 = hrp.CFrame, face = face, t = 0, to = C,
        pts = { p0, A, B, C }, len = len, dur = math.clamp(len / 30, 0.38, 0.85),
        keep = keep and w.Normal or nil,
    }
    CLM.nov = (CLM.nov or 0) + 1
    return true
end

-- vão na parede (janela aberta, recuo fundo): se a parede continua logo adiante, segue sem soltar nem subir na janela
CLM.bridge = function(hrp, nrm, dir, rp)
    if not dir or math.abs(nrm.Y) >= 0.55 then return false end
    local ks = (dir.Y > 0.25 or dir.Y < -0.25) and { 3, 5, 7, 9 } or { 2.5, 4, 5.5 }
    for _, k in ipairs(ks) do
        local r = Workspace:Raycast(hrp.Position + dir * k, -nrm * (math.max(wallDist, 1) + 2.5), rp)
        if r and r.Instance.CanCollide and r.Normal:Dot(nrm) > 0.85 then return true end
    end
    return false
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
    CLM.lockF, CLM.pin = nil, nil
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
    local rp = getParams()
    local d = dir.Unit
    for _, h in ipairs({ 0, 1.4, -1.2 }) do
        local hit = Workspace:Raycast(hrp.Position + V(0, h, 0), d * 4.2, rp)
        if hit and math.abs(hit.Normal.Y) < 0.55 and -hit.Normal:Dot(d) > 0.3 and CLM.solid(hit, rp) then
            enterClimb(hit.Normal)
            return
        end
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
    if math.abs(newN.Y) >= 0.55 and math.abs(wallNormal.Y) < 0.55 then CLM.lockF = CLM.up else CLM.lockF = nil end
    CLM.vel = rot:VectorToWorldSpace(CLM.vel)
    wallNormal = newN
    CLM.snap, CLM.snapT, CLM.swT, CLM.idle = target, 0.2, os.clock(), 0
    CLM.near, CLM.pin = nil, nil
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
        if r and r.Normal.Y < 0.6 and r.Normal:Dot(-d) > 0.45 and CLM.solid(r, rp) then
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
    local hit, ok
    -- peito, cabeça e cintura: muro com vão, grade baixa na frente ou janela não impedem de agarrar
    for _, h in ipairs({ 0, 1.6, -1.1 }) do
        hit = Workspace:Raycast(hrp.Position + V(0, h, 0), d * 3.4, rp)
        ok = hit and math.abs(hit.Normal.Y) < 0.45 and -hit.Normal:Dot(d) > 0.6 and CLM.solid(hit, rp)
        if ok then break end
    end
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
    SND.sfx("thud", 0.45 + 0.6 * lk, 1.1 - 0.3 * lk)
    SND.kick(0, 0.2 + 0.7 * lk)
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
            if mode == "none" and AIR.landT <= 0 and swingHeld and (PULL.intent or CFG.RunSwing) then startSwing(nil, true) end
        end
    end
    local cam = Workspace.CurrentCamera
    local air = airborne(hum)
    local vel = hrp.AssemblyLinearVelocity
    -- flutua um instante no topo do pulo (swing jump, point launch, web zip): dá tempo de ver a manobra
    if CFG.Juice and PULL.apArm and mode == "none" and air then
        if os.clock() - PULL.apArm < 1.8 and vel.Y < 16 and vel.Y > -10 and (PULL.apUsed or 0) < CFG.ApexTime then
            PULL.apUsed = (PULL.apUsed or 0) + dt
            vel = vel + V(0, Workspace.Gravity * CFG.ApexFloat * dt, 0)
            hrp.AssemblyLinearVelocity = vel
        end
    elseif mode ~= "none" or (not air and PULL.apArm and os.clock() - PULL.apArm > 0.3) then
        PULL.apArm = nil
    end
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
            PULL.intent = false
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
    PULL.autoSwing(dt, air)

    -- corrida no chão
    if baseWalk and mode == "none" and not air then
        if sprintHeld or sprintToggle then hum.WalkSpeed = CFG.SprintSpeed
        elseif hum.WalkSpeed == CFG.SprintSpeed then hum.WalkSpeed = baseWalk end
    elseif baseWalk and hum.WalkSpeed == CFG.SprintSpeed and mode ~= "none" then
        hum.WalkSpeed = baseWalk
    end

    -- pouso forte: anda devagar enquanto está agachado
    -- (limita a velocidade do corpo em vez de mexer no WalkSpeed, que o jogo pode guardar e deixar o boneco lento para sempre)
    do
        local slow = AIR.landT > 0 and (1 - AIR.landT / AIR.landDur) < 0.5 and not air and mode == "none"
        if slow and baseWalk then
            local v0 = hrp.AssemblyLinearVelocity
            local hv = V(v0.X, 0, v0.Z)
            local lim = baseWalk * CFG.LandSlow
            if hv.Magnitude > lim then
                hv = hv.Unit * lim
                hrp.AssemblyLinearVelocity = V(hv.X, v0.Y, hv.Z)
            end
        end
        if AIR.slowed then
            AIR.slowed = false
            if baseWalk and hum.WalkSpeed < baseWalk * 0.5 then hum.WalkSpeed = baseWalk end
        end
    end

    -- primeira teia falhando: a cena toca parada, mas se o jogador andar ela acaba na hora e ele anda normal.
    -- Não mexe mais no WalkSpeed (zerar ele travava o boneco: o correr do próprio jogo guardava o 0 como velocidade normal)
    if FF.on and not air and mode == "none" then
        if hum.MoveDirection.Magnitude > 0.1 and FF.t > 0.25 then
            FF.on = false
            keyInfo = "cena da 1ª teia cancelada (andou)"
        else
            local v0 = hrp.AssemblyLinearVelocity
            if V(v0.X, 0, v0.Z).Magnitude > 0.5 then hrp.AssemblyLinearVelocity = V(0, v0.Y, 0) end
        end
    end
    -- conserto de versões antigas: se ficou com velocidade 0 por causa da cena, devolve a normal
    if FF.froze then
        FF.froze = false
        if baseWalk and baseWalk > 0 and hum.WalkSpeed == 0 then hum.WalkSpeed = baseWalk end
    end

    -- FOV: abre com a velocidade e abre mais ainda quando está caindo
    if baseFov then
        local fallFov = air and math.clamp((-vel.Y - 28) / 120, 0, 1) * CFG.FallFov or 0
        local diveFov = diving and CFG.DiveFov or 0
        local target = math.min(baseFov + math.clamp((vel.Magnitude - 60) / 200, 0, 1) * CFG.FovBoost + fallFov + diveFov, 118)
        SND.fovBase = SND.fovBase or cam.FieldOfView
        SND.fovBase = SND.fovBase + ((target - SND.fovBase) * math.min(dt * ((fallFov > 0 or diveFov > 0) and 6 or 4), 1))
        SND.fovK = SND.fovK * math.exp(-dt * 4.5)
        cam.FieldOfView = math.min(SND.fovBase + SND.fovK, 120)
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
            local d, lim = PULL.want(hum, swingHeading)
            local side = V(-swingHeading.Z, 0, swingHeading.X)
            local ang = d and math.atan2(d:Dot(side), d:Dot(swingHeading)) or 0   -- + = direita
            -- velocidade da curva: entra aos poucos, diminui quando está chegando no rumo e sai aos poucos ao soltar
            local want = d and math.clamp(ang * 3.2, -(lim or 0), lim or 0) or 0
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
            local perch = ZP.perch
            ZP.perch = nil
            if perch and not big and (hrp.Position - perch.pos).Magnitude < 14 then
                -- chegou no círculo: fica agachado na beirada
                PULL.pch.enter(perch)
            elseif big then
                -- point launch: pula do ponto com muito mais força
                launch(hrp, hum, CFG.LaunchUp, CFG.LaunchFwd, flatLook(), 0.1)
                diveT = CFG.DiveTime
                ZP.arrT = nil
                PULL.gaLaunch = os.clock()
                PULL.apArm, PULL.apUsed = os.clock(), 0
                SND.sfx("whoosh", 1, 0.9)
                SND.kick(16, 0.3)
                SND.perfect()
                if CFG.AcroAll then acroAdd("Point launch") end
            else
                launch(hrp, hum, CFG.ZipEndUp, CFG.ZipEndFwd, flatLook(), 0.12)
                ZP.arrT = os.clock()   -- ainda dá para apertar Espaço por um instante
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
            local k = math.clamp(M.t / (M.dur or 0.34), 0, 1)
            local e = k * k * (3 - 2 * k)
            local p
            if M.pts then
                -- percorre o caminho (borda -> cima -> parede/telhado) na mesma velocidade
                local want, acc = e * M.len, 0
                p = M.pts[#M.pts]
                for i = 2, #M.pts do
                    local a, b = M.pts[i - 1], M.pts[i]
                    local l = (b - a).Magnitude
                    if acc + l >= want then p = a:Lerp(b, l > 1e-4 and (want - acc) / l or 1) break end
                    acc = acc + l
                end
            else
                p = M.from:Lerp(M.to, e) + V(0, math.sin(k * math.pi) * 1.0, 0)
            end
            local c = M.cf0:Lerp(CFrame.lookAt(M.from, M.from + M.face), e)
            hrp.CFrame = CFrame.new(p) * (c - c.Position)
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            climbMove = 0
            if k >= 1 and M.keep then
                -- passou o beiral e a parede continua: segue escalando sem soltar
                CLM.mant = nil
                wallNormal = M.keep
                CLM.vel, CLM.near, CLM.noC, climbLost = Vector3.zero, nil, 0, 0
                CLM.pin = nil
                CLM.swT, CLM.why = os.clock(), "beiral"
                hrp.CFrame = CFrame.lookAt(p, p - M.keep, V(0, 1, 0))
                return
            end
            if k >= 1 then
                CLM.mant = nil
                CLM.runK, CLM.mom, CLM.why = 0, 0, "topo"
                mode = "none"
                hum.PlatformStand = false
                hum.AutoRotate = true
                wallCd = 0.45
                hrp.AssemblyLinearVelocity = M.face * ((sprintHeld or sprintToggle) and CFG.VaultRun or 8)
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
        local dmin
        for idx, off in ipairs({ Vector3.zero, a1 * 1.5, -a1 * 1.5, a2 * 2, -a2 * 2 }) do
            local r = Workspace:Raycast(hrp.Position + off, -nrm * 5, rp)
            if r and r.Instance.CanCollide and r.Normal.Y < 0.6 and r.Normal:Dot(nrm) > 0.5 then
                wallAt[#wallAt + 1] = off
                if not hit then hit = r end
                if idx == 1 then centerHit = true end
                local dd = (r.Position - (hrp.Position + off)):Dot(-nrm)
                if not dmin or dd < dmin then dmin = dd end
            end
        end
        local bridge = false
        if not centerHit and math.abs(nrm.Y) < 0.55 then
            local u0 = (V(0, 1, 0) - nrm * nrm.Y).Unit
            local t0 = (-nrm):Cross(Vector3.yAxis)
            t0 = (t0.Magnitude > 1e-3 and t0.Unit or Vector3.xAxis) * CLM.sign
            local d0 = u0 * fwd + t0 * side
            if d0.Magnitude > 0.05 then bridge = CLM.bridge(hrp, nrm, d0.Unit, rp) end
        end
        if centerHit or bridge then CLM.noC = 0 else CLM.noC = CLM.noC + (dt) end
        if hit or bridge then climbLost = 0 end
        if hit then
            climbLost = 0
            wallNormal = wallNormal:Lerp(hit.Normal, 0.35).Unit
            nrm = wallNormal
            wallDist = dmin or (hit.Position - hrp.Position):Dot(-nrm)
        elseif not snapping and not bridge then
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
            -- acabou de passar da parede para o teto segurando W: continua indo para fora até soltar a tecla
            if CLM.lockF then
                if fwd > 0.3 and math.abs(side) < 0.6 then
                    local lf = CLM.lockF - nrm * CLM.lockF:Dot(nrm)
                    if lf.Magnitude > 1e-3 then upW = lf.Unit end
                else
                    CLM.lockF = nil
                end
            end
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
        if dirU and dirU.Y > 0.25 and not centerHit and not bridge and not snapping and math.abs(nrm.Y) < 0.55 then
            if tryMantle(hrp, hum, nrm, rp, false) then return end
        end

        -- BEIRAL / SACADA em cima: sai pela borda e passa por cima (ou continua subindo a parede acima dele)
        if dirU and dirU.Y > 0.25 and math.abs(nrm.Y) < 0.55 and not snapping and os.clock() - CLM.swT > 0.3 then
            local ov = Workspace:Raycast(hrp.Position, upW * 3.4, rp)
            if ov and ov.Instance.CanCollide and ov.Normal.Y < -0.5 and CLM.over(hrp, hum, nrm, rp, standD) then return end
        end

        -- TROCA DE PLANO: contorna quinas (parede com parede, parede com teto) sem soltar
        if dirU and not snapping and os.clock() - CLM.swT > 0.3 then
            local newN, target
            -- quina interna: outra superfície bem na frente
            local ahead = Workspace:Raycast(hrp.Position, dirU * 3.4, rp)
            if ahead and ahead.Instance.CanCollide and ahead.Normal.Y < 0.6 and ahead.Normal:Dot(nrm) < 0.8
                and ahead.Normal:Dot(-dirU) > 0.4 and CLM.solid(ahead, rp)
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
        local can = centerHit or bridge
        if dirU and hit and not can then
            for _, o in ipairs(wallAt) do
                if o.Magnitude > 0 and dirU:Dot(o) > 0.1 then can = true break end
            end
        end
        local tv = Vector3.zero
        if dirU and (snapping or ((hit or bridge) and can)) then tv = dirU * (speed * mag) end
        -- soltou a tecla: para na hora (sem patinar pela parede)
        CLM.vel = CLM.vel:Lerp(tv, 1 - math.exp(-dt * ((tv.Magnitude > 0) and 12 or 30)))
        -- não entra em parede/teto que está no caminho (enquanto a troca de plano ainda não pode acontecer)
        if CLM.vel.Magnitude > 0.5 then
            local vv = CLM.vel
            local g = Workspace:Raycast(hrp.Position, vv.Unit * (vv.Magnitude * dt + 1.3), rp)
            if g and g.Instance.CanCollide and g.Normal:Dot(nrm) < 0.8 then
                local into = vv:Dot(-g.Normal)
                if into > 0 then CLM.vel = vv + g.Normal * into end
            end
        end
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
        if tv.Magnitude == 0 and CLM.vel.Magnitude < 1.5 and not snapping then CLM.vel = Vector3.zero end
        -- o corpo anda por um ponto controlado pelo script, não pela física: a gravidade não faz ele
        -- escorregar parede abaixo nem patinar de lado (se algo de fora mover o boneco, segue de onde ele está)
        local mv = CLM.vel + (-nrm) * stand
        if not CLM.pin or (hrp.Position - CLM.pin).Magnitude > 3 then CLM.pin = hrp.Position end
        CLM.pin = CLM.pin + mv * dt
        hrp.AssemblyLinearVelocity = mv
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
        local pos = CLM.pin or hrp.Position
        if snapping then pos = pos:Lerp(CLM.snap, 1 - math.exp(-dt * 22)) end
        CLM.pin = pos
        -- engatinhando: peito na parede. Correndo: pés na parede, cabeça para fora, rosto para onde vai
        local cfCrawl = CFrame.lookAt(pos, pos - nrm, u)
        if rk > 0.02 then
            hrp.CFrame = cfCrawl:Lerp(CFrame.lookAt(pos, pos + u, nrm), rk * rk * (3 - 2 * rk))
        else
            hrp.CFrame = cfCrawl
        end

    elseif mode == "perch" then
        PULL.pch.hold(hrp, hum, dt)

    else
        -- no ar entre uma teia e outra: o embalo vira devagar para onde você aponta (WASD ou a câmera)
        if air and CFG.AirSteer > 0 then
            local hv = V(vel.X, 0, vel.Z)
            if hv.Magnitude > 30 then
                local hd = hv.Unit
                local d = PULL.want(hum, hd)
                if d then
                    local sd = V(-hd.Z, 0, hd.X)
                    local ang = math.atan2(d:Dot(sd), d:Dot(hd))
                    local step = math.clamp(ang * 2.5, -CFG.AirSteer, CFG.AirSteer) * dt
                    local nv = CFrame.Angles(0, -step, 0):VectorToWorldSpace(hv)
                    hrp.AssemblyLinearVelocity = V(nv.X, hrp.AssemblyLinearVelocity.Y, nv.Z)
                end
            end
        end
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

-- animações gravadas de outro jogo (R6) com o animdumper e convertidas para as juntas do R15 (ombro, quadril, pescoço e raiz;
-- o R6 não tem cotovelo nem joelho, então esses ficam retos). Cada lista: x, y, z de cada quadro, em radianos.
PULL.ga = {
    run = { fps = 30, n = 15, loop = true,
        RT = { -0.444, -0.199, -0.037, -0.465, -0.086, -0.013, -0.472, 0.06, 0.018, -0.455, 0.196, 0.044, -0.421, 0.293, 0.059, -0.406, 0.313, 0.059, -0.432, 0.238, 0.045, -0.457, 0.144, 0.026, -0.47, 0.016, -0.002, -0.468, -0.123, -0.03, -0.468, -0.123, -0.03, -0.436, -0.26, -0.055, -0.405, -0.32, -0.061, -0.417, -0.282, -0.053, -0.444, -0.196, -0.037 },
        NK = { 0.088, 0.169, -0.016, 0.087, 0.043, -0.004, 0.087, -0.092, 0.009, 0.088, -0.196, 0.019, 0.09, -0.264, 0.025, 0.09, -0.273, 0.026, 0.089, -0.208, 0.02, 0.087, -0.107, 0.01, 0.087, 0.027, -0.002, 0.087, 0.142, -0.013, 0.087, 0.142, -0.013, 0.089, 0.241, -0.023, 0.09, 0.28, -0.027, 0.089, 0.247, -0.024, 0.088, 0.166, -0.016 },
        RS = { -0.239, -0.432, 0.598, 0.05, 0.177, 0.818, 0.795, 0.956, 0.535, 1.932, 0.983, -0.35, 2.283, 0.779, -0.566, 2.372, 0.686, -0.577, 2.281, 0.742, -0.482, 1.69, 0.818, -0.033, 0.659, 0.312, 0.593, 0.117, -0.347, 0.571, 0.117, -0.347, 0.571, -0.185, -0.651, 0.47, -0.262, -0.703, 0.49, -0.305, -0.64, 0.501, -0.233, -0.421, 0.604 },
        LS = { 2.121, -0.791, 0.359, 1.142, -0.68, -0.355, 0.327, 0.09, -0.621, -0.07, 0.542, -0.503, -0.225, 0.687, -0.473, -0.285, 0.69, -0.492, -0.291, 0.551, -0.536, -0.113, 0.173, -0.719, 0.32, -0.613, -0.807, 1.384, -1.057, -0.078, 1.384, -1.057, -0.078, 2.197, -0.855, 0.526, 2.353, -0.701, 0.581, 2.361, -0.699, 0.551, 2.103, -0.794, 0.346 },
        RH = { 0.565, 0.154, -0.075, 0.407, 0.053, -0.026, 0.013, -0.086, -0.023, -0.535, -0.167, -0.144, -1.006, -0.129, -0.284, -1.304, -0.046, -0.322, -1.319, -0.036, -0.247, -1.016, -0.076, -0.143, -0.403, -0.043, -0.012, 0.165, 0.093, 0.006, 0.165, 0.093, 0.006, 0.763, 0.19, -0.138, 1.021, 0.186, -0.236, 0.843, 0.193, -0.172, 0.56, 0.151, -0.074 },
        LH = { -1.232, 0.052, 0.207, -0.736, 0.08, 0.076, -0.09, -0.026, -0.018, 0.472, -0.158, 0.052, 0.914, -0.191, 0.192, 0.982, -0.189, 0.223, 0.674, -0.179, 0.112, 0.479, -0.106, 0.046, 0.252, 0.014, 0.012, -0.232, 0.136, 0.065, -0.232, 0.136, 0.065, -0.827, 0.157, 0.233, -1.226, 0.072, 0.326, -1.347, 0.03, 0.291, -1.223, 0.054, 0.204 },
    },
    jump = { fps = 20, n = 18, loop = false,
        RT = { -0.25, -0.097, -0.012, -0.575, -0.032, -0.009, -0.903, -0.032, -0.009, -2.044, -0.034, -0.008, -2.73, -0.034, -0.008, -3.453, -0.031, -0.008, -4.829, -0.034, -0.009, -6.005, -0.034, -0.01, -6.579, -0.033, -0.008, -6.587, -0.033, -0.008, -6.563, -0.033, -0.008, -6.553, -0.033, -0.008, -6.553, -0.033, -0.008, -6.515, -0.032, -0.005, -6.429, -0.037, -0.003, -6.392, -0.042, -0.003, -6.354, -0.042, 0, -6.289, -0.034, 0.007 },
        NK = { -0.195, 0.09, 0.012, 0.075, 0.046, 0.041, 0.288, 0.05, 0.037, 0.202, 0.052, 0.043, -0.534, 0.037, 0.072, -0.765, 0.026, 0.076, -0.584, 0.034, 0.075, -0.282, 0.04, 0.067, -0.164, 0.041, 0.061, -0.174, 0.041, 0.062, -0.143, 0.041, 0.061, -0.13, 0.041, 0.06, -0.13, 0.041, 0.06, -0.129, 0.036, 0.056, -0.094, 0.023, 0.045, -0.082, 0.016, 0.039, -0.119, 0.008, 0.033, -0.208, 0.019, 0.023 },
        RS = { 0.276, -0.16, 0.493, 1.395, -0.561, 0.032, 1.579, -0.984, -0.706, 1.565, -0.854, -1.062, 1.601, -0.47, -0.858, 1.408, 0.236, -0.42, 0.103, 0.556, 1.153, -0.069, 0.356, 1.394, -0.107, 0.258, 1.498, -0.111, 0.254, 1.52, -0.109, 0.26, 1.509, -0.108, 0.262, 1.503, -0.108, 0.262, 1.503, -0.066, 0.227, 1.445, 0.01, 0.224, 1.347, 0.054, 0.248, 1.346, 0.091, 0.233, 1.379, 0.108, -0.025, 1.323 },
        LS = { 0.299, 0.115, -0.53, 1.399, 0.584, 0, 1.568, 0.963, 0.829, 1.547, 0.789, 1.219, 1.535, 0.399, 1.045, 1.271, -0.305, 0.579, -0.055, -0.496, -1.088, -0.115, -0.258, -1.335, -0.096, -0.159, -1.424, -0.098, -0.157, -1.436, -0.095, -0.163, -1.42, -0.094, -0.166, -1.413, -0.094, -0.166, -1.413, -0.08, -0.135, -1.401, -0.055, -0.017, -1.309, -0.035, 0.015, -1.246, 0.02, 0.004, -1.204, 0.212, -0.212, -1.16 },
        RH = { -0.046, -0.113, 0.017, -0.564, 0.023, -0.074, -0.575, 0.038, -0.051, -0.669, 0.045, -0.01, -0.629, 0.061, -0.048, -0.589, 0.063, -0.064, -0.632, 0.073, -0.067, -0.502, 0.083, -0.072, -0.134, 0.085, -0.108, -0.121, 0.089, -0.116, -0.185, 0.09, -0.112, -0.211, 0.09, -0.11, -0.211, 0.09, -0.11, -0.175, 0.075, -0.092, -0.29, 0.069, -0.058, -0.451, 0.056, -0.033, -0.588, 0.036, -0.005, -0.457, -0.02, 0.058 },
        LH = { 0.036, 0.104, -0.025, -0.665, 0.012, 0.142, -0.654, -0.003, 0.119, -0.649, -0.013, 0.086, -0.649, -0.022, 0.111, -0.615, -0.039, 0.148, -0.565, -0.085, 0.243, -0.474, -0.118, 0.27, -0.16, -0.048, 0.186, -0.167, -0.051, 0.189, -0.201, -0.051, 0.188, -0.214, -0.051, 0.187, -0.214, -0.051, 0.187, -0.238, -0.045, 0.161, -0.106, -0.026, 0.1, -0.022, -0.02, 0.071, 0.057, -0.015, 0.038, 0.031, 0.023, -0.039 },
    },
    swing = { fps = 20, n = 27, loop = false,
        RT = { -0.126, -0.026, 0.147, -0.169, -0.194, 0.101, -0.2, -0.3, 0.135, -0.182, -0.323, 0.169, -0.141, -0.364, 0.242, -0.121, -0.381, 0.277, -0.086, -0.401, 0.34, -0.075, -0.402, 0.361, -0.07, -0.396, 0.374, -0.081, -0.363, 0.367, -0.099, -0.33, 0.344, -0.146, -0.24, 0.272, -0.165, -0.189, 0.231, -0.177, -0.125, 0.18, -0.16, -0.025, 0.097, -0.126, 0.017, 0.058, -0.011, 0.059, -0.001, 0.07, 0.06, -0.019, 0.181, 0.045, -0.027, 0.415, -0.001, -0.019, 0.531, -0.022, -0.009, 0.702, -0.039, -0.006, 0.766, -0.039, -0.014, 0.815, -0.034, -0.026, 0.828, -0.021, -0.052, 0.641, -0.009, -0.057, 0.24, 0.008, -0.056 },
        NK = { 0.815, 0.062, -0.006, 0.245, 0.112, -0.02, 0.139, 0.171, -0.006, 0.14, 0.168, 0.005, 0.139, 0.162, 0.031, 0.138, 0.159, 0.044, 0.13, 0.153, 0.073, 0.123, 0.15, 0.086, 0.114, 0.148, 0.099, 0.09, 0.145, 0.12, 0.073, 0.144, 0.129, 0.03, 0.145, 0.141, 0.005, 0.146, 0.145, -0.031, 0.147, 0.149, -0.109, 0.15, 0.153, -0.16, 0.151, 0.155, -0.273, 0.153, 0.158, -0.335, 0.153, 0.16, -0.411, 0.152, 0.162, -0.556, 0.15, 0.166, -0.622, 0.149, 0.168, -0.712, 0.145, 0.168, -0.742, 0.144, 0.168, -0.761, 0.142, 0.167, -0.743, 0.137, 0.155, -0.637, 0.125, 0.127, -0.493, 0.107, 0.094 },
        RS = { 2.66, -0.033, -0.075, 2.519, -0.219, -0.473, 2.833, -0.38, -0.547, 2.812, -0.39, -0.558, 2.772, -0.407, -0.58, 2.755, -0.414, -0.59, 2.73, -0.421, -0.605, 2.726, -0.42, -0.608, 2.73, -0.416, -0.607, 2.761, -0.396, -0.592, 2.792, -0.377, -0.577, 2.867, -0.326, -0.54, 2.897, -0.297, -0.525, 2.923, -0.257, -0.51, 2.919, -0.182, -0.499, 2.884, -0.139, -0.501, 2.74, -0.052, -0.517, 2.629, -0.005, -0.527, 2.468, 0.053, -0.538, 2.164, 0.158, -0.543, 2.067, 0.197, -0.544, 2.05, 0.236, -0.559, 2.056, 0.257, -0.569, 2.063, 0.278, -0.58, 1.985, 0.327, -0.568, 1.673, 0.334, -0.503, 1.136, 0.245, -0.488 },
        LS = { 2.517, -0.02, -0.064, 2.718, -0.197, 0.319, 3.145, -0.132, 0.491, 3.119, -0.125, 0.481, 3.064, -0.112, 0.46, 3.038, -0.105, 0.45, 2.988, -0.092, 0.432, 2.97, -0.087, 0.425, 2.955, -0.084, 0.42, 2.947, -0.084, 0.416, 2.953, -0.089, 0.418, 2.982, -0.104, 0.43, 2.995, -0.112, 0.438, 3.004, -0.122, 0.448, 2.985, -0.137, 0.466, 2.951, -0.143, 0.474, 2.824, -0.149, 0.484, 2.731, -0.149, 0.486, 2.595, -0.146, 0.487, 2.311, -0.133, 0.488, 2.179, -0.125, 0.491, 2.024, -0.113, 0.502, 1.981, -0.108, 0.506, 1.958, -0.104, 0.51, 1.855, -0.113, 0.497, 1.558, -0.112, 0.469, 1.038, -0.04, 0.519 },
        RH = { 0.238, 0.029, -0.001, -0.476, 0.192, 0.08, -0.846, 0.245, 0.183, -0.896, 0.244, 0.221, -0.995, 0.235, 0.303, -1.038, 0.227, 0.341, -1.11, 0.203, 0.408, -1.131, 0.19, 0.428, -1.145, 0.173, 0.439, -1.136, 0.141, 0.42, -1.111, 0.12, 0.387, -1.023, 0.069, 0.287, -0.971, 0.035, 0.235, -0.907, -0.016, 0.175, -0.827, -0.131, 0.105, -0.809, -0.201, 0.088, -0.689, -0.291, 0.104, -0.494, -0.284, 0.137, -0.076, -0.205, 0.166, 0.949, -0.035, 0.067, 1.382, -0.009, 0.019, 1.814, 0.014, -0.03, 1.889, 0.028, -0.052, 1.906, 0.047, -0.072, 1.78, 0.089, -0.097, 1.508, 0.104, -0.084, 1.131, 0.103, -0.059 },
        LH = { 0.406, 0.027, -0.008, -0.213, 0.194, 0.004, -0.398, 0.277, 0.028, -0.38, 0.28, 0.022, -0.341, 0.276, 0.007, -0.323, 0.271, -0.001, -0.293, 0.252, -0.02, -0.286, 0.242, -0.028, -0.286, 0.23, -0.038, -0.306, 0.21, -0.054, -0.327, 0.196, -0.063, -0.368, 0.155, -0.08, -0.379, 0.127, -0.088, -0.379, 0.086, -0.095, -0.341, 0.012, -0.099, -0.29, -0.023, -0.092, -0.087, -0.066, -0.059, 0.099, -0.07, -0.034, 0.429, -0.056, -0.003, 1.228, -0.015, 0.022, 1.556, -0.009, 0.021, 1.833, -0.006, 0.027, 1.871, -0.002, 0.033, 1.87, 0.005, 0.04, 1.741, 0.014, 0.055, 1.479, 0.009, 0.057, 1.121, 0.001, 0.054 },
    },
    flip = { fps = 20, n = 26, loop = false,
        RT = { 0.257, 0.098, -0.064, 0.935, 0.127, -0.517, 0.97, 0.012, -0.894, 0.831, -0.103, -1.49, 0.438, 0.162, -2.805, 0.27, 0.564, -2.643, -0.66, 1.221, -1.882, -1.933, 1.227, -0.737, -2.343, 0.979, -0.323, -2.792, 0.369, -0.027, -3.011, 0.087, 0.003, -3.092, 0, -0, -3.066, 0, -0, -3.044, 0, -0, -2.98, 0, -0, -2.935, 0, -0, -2.89, 0, -0, -2.677, 0, -0, -2.541, 0, -0, -2.235, 0, -0, -2.1, 0, -0, -1.811, 0, -0, -1.676, 0, -0, -1.505, 0, -0, -1.067, 0, -0, -0.86, 0, -0 },
        NK = { -0.374, 0.133, 0.139, -0.571, 0.086, 0.098, -0.613, 0.067, 0.075, -0.636, 0.045, 0.049, -0.63, 0.003, 0.002, -0.628, 0, -0.001, -0.628, 0, -0.001, -0.588, 0, -0, -0.431, 0, -0, -0.076, 0, -0, 0.101, 0, 0, 0.16, 0, 0, 0.166, 0, 0, 0.171, 0, 0, 0.184, 0, 0, 0.194, 0, 0, 0.203, 0, 0, 0.09, -0, 0, -0.008, 0, -0, -0.228, 0, -0, -0.326, 0, -0, -0.534, 0, -0, -0.632, 0, -0.001, -0.718, 0, -0.001, -0.718, 0, -0.001, -0.718, 0, -0.001 },
        RS = { 2.326, 0.015, -0.5, 2.069, -0.208, -0.491, 1.974, -0.306, -0.494, 1.926, -0.434, -0.497, 1.843, -0.681, -0.403, 1.773, -0.685, -0.084, 1.798, -0.711, 0.614, 1.837, -0.677, 0.947, 1.71, -0.549, 1, 1.464, -0.271, 1.201, 1.348, -0.144, 1.336, 1.31, -0.102, 1.386, 1.322, -0.078, 1.399, 1.332, -0.058, 1.409, 1.358, 0.002, 1.437, 1.375, 0.043, 1.454, 1.391, 0.084, 1.471, 1.402, 0.121, 1.421, 1.4, 0.119, 1.368, 1.398, 0.119, 1.25, 1.399, 0.12, 1.197, 1.401, 0.122, 1.085, 1.403, 0.124, 1.032, 1.393, 0.118, 0.908, 1.326, 0.111, 0.237, 1.334, 0.124, -0.084 },
        LS = { 2.419, -0.118, 0.469, 2.054, 0.179, 0.583, 1.884, 0.271, 0.65, 1.736, 0.365, 0.731, 1.622, 0.621, 0.82, 2.016, 0.883, 0.501, 3.247, 0.918, -0.492, 3.465, 0.768, -0.693, 2.816, 0.693, -0.54, 1.774, 0.276, -0.79, 1.372, 0.136, -1.168, 1.25, 0.113, -1.319, 1.264, 0.095, -1.335, 1.276, 0.08, -1.347, 1.307, 0.035, -1.382, 1.328, 0.004, -1.405, 1.346, -0.027, -1.426, 1.361, -0.054, -1.382, 1.36, -0.053, -1.331, 1.358, -0.053, -1.216, 1.358, -0.053, -1.165, 1.36, -0.055, -1.057, 1.362, -0.057, -1.006, 1.355, -0.054, -0.894, 1.308, -0.047, -0.311, 1.314, -0.056, -0.034 },
        RH = { -0.195, -0.205, 0.145, 0.563, -0.035, 0.047, 0.683, -0.011, 0.012, 0.63, 0.001, -0.001, 0.249, 0.001, -0, 0.224, -0, -0, 0.224, -0, -0, 0.188, -0, 0.004, 0.043, -0.004, 0.022, -0.282, -0.021, 0.06, -0.444, -0.034, 0.076, -0.498, -0.039, 0.081, -0.508, -0.039, 0.081, -0.515, -0.039, 0.081, -0.539, -0.039, 0.081, -0.555, -0.039, 0.081, -0.572, -0.039, 0.081, -0.589, -0.039, 0.081, -0.589, -0.039, 0.081, -0.589, -0.039, 0.081, -0.59, -0.039, 0.081, -0.59, -0.039, 0.081, -0.59, -0.039, 0.081, -0.59, -0.039, 0.081, -0.591, -0.039, 0.081, -0.591, -0.039, 0.081 },
        LH = { 0.3, -0.032, -0.008, 0.883, 0.124, -0.012, 0.963, 0.176, -0.03, 0.9, 0.232, -0.037, 0.572, 0.327, -0.003, 0.551, 0.331, -0, 0.551, 0.331, -0, 0.501, 0.315, 0.007, 0.304, 0.249, 0.024, -0.128, 0.099, 0.015, -0.343, 0.031, -0.012, -0.415, 0.01, -0.025, -0.423, 0.009, -0.025, -0.429, 0.009, -0.025, -0.449, 0.009, -0.025, -0.462, 0.01, -0.025, -0.476, 0.009, -0.025, -0.49, 0.009, -0.025, -0.49, 0.009, -0.025, -0.491, 0.009, -0.025, -0.491, 0.009, -0.025, -0.491, 0.009, -0.025, -0.491, 0.009, -0.025, -0.491, 0.01, -0.025, -0.492, 0.01, -0.025, -0.492, 0.01, -0.025 },
    },
    dive = { fps = 20, n = 25, loop = false,
        RT = { 2.342, 0.375, -2.703, 1.934, 1.029, -2.372, 1.39, 1.285, -1.887, 2.561, 2.149, -3.237, 2.315, 2.474, -3.117, 2.148, 2.763, -3.096, 1.917, 3.142, -3.142, 1.917, 3.142, -3.142, 1.904, 3.142, -3.142, 1.89, 3.142, -3.142, 1.873, 3.142, -3.142, 1.825, 3.142, -3.142, 1.8, 3.142, -3.142, 1.737, 3.142, -3.142, 1.701, 3.142, -3.142, 1.668, 3.142, -3.142, 1.588, 3.142, -3.142, 1.547, 3.142, -3.142, 1.466, 3.142, -3.142, 1.426, 3.142, -3.142, 1.388, 3.142, -3.142, 1.317, 3.142, -3.142, 1.286, 3.142, -3.142, 1.261, 3.142, -3.142, 1.412, 3.143, -3.144 },
        NK = { -0.225, -0.796, -0.491, 0, -0.708, -0.309, 0.124, -0.615, -0.221, 0.35, -0.383, -0.088, 0.446, -0.262, -0.046, 0.527, -0.152, -0.02, 0.643, 0, 0.001, 0.654, 0, 0.001, 0.676, 0, 0.001, 0.687, 0, 0.001, 0.695, 0, 0.001, 0.714, 0, 0.001, 0.721, 0, 0.001, 0.735, 0, 0.001, 0.742, 0, 0.001, 0.748, 0, 0.001, 0.76, 0, 0.001, 0.766, 0, 0.001, 0.777, 0, 0.001, 0.782, 0, 0.001, 0.786, 0, 0.001, 0.796, 0, 0.001, 0.8, 0, 0.001, 0.804, 0, 0.001, 0.755, -0.03, 0.008 },
        RS = { 0.877, 1.089, 0.638, 0.892, 1.171, 1, 0.977, 1.153, 1.084, 1.167, 1.155, 1.281, 1.259, 1.177, 1.381, 1.337, 1.208, 1.471, 1.42, 1.262, 1.576, 1.394, 1.251, 1.541, 1.326, 1.211, 1.454, 1.283, 1.182, 1.401, 1.24, 1.151, 1.349, 1.127, 1.069, 1.219, 1.069, 1.028, 1.156, 0.935, 0.936, 1.012, 0.859, 0.888, 0.932, 0.79, 0.847, 0.86, 0.634, 0.765, 0.701, 0.559, 0.73, 0.625, 0.418, 0.676, 0.485, 0.354, 0.655, 0.423, 0.295, 0.639, 0.365, 0.192, 0.614, 0.268, 0.148, 0.605, 0.227, 0.113, 0.598, 0.195, 0.342, 0.52, -0.05 },
        LS = { 2.626, -0.68, 1.197, 2.643, -0.939, 0.876, 2.412, -1.046, 0.497, 1.795, -1.092, -0.518, 1.595, -1.047, -0.951, 1.494, -1.003, -1.277, 1.408, -0.96, -1.648, 1.377, -0.953, -1.614, 1.297, -0.929, -1.527, 1.248, -0.911, -1.471, 1.2, -0.893, -1.417, 1.075, -0.845, -1.276, 1.013, -0.823, -1.207, 0.871, -0.779, -1.05, 0.793, -0.758, -0.964, 0.722, -0.743, -0.887, 0.566, -0.717, -0.72, 0.493, -0.71, -0.642, 0.358, -0.702, -0.502, 0.298, -0.7, -0.441, 0.244, -0.7, -0.386, 0.149, -0.698, -0.296, 0.109, -0.696, -0.259, 0.077, -0.693, -0.232, 0.014, -0.552, -0.202 },
        RH = { 0.119, 0.615, -0.04, -0.129, 0.488, 0.05, -0.26, 0.41, 0.084, -0.536, 0.23, 0.119, -0.669, 0.14, 0.118, -0.788, 0.063, 0.108, -0.936, -0.039, 0.081, -0.91, -0.039, 0.081, -0.847, -0.039, 0.081, -0.811, -0.039, 0.081, -0.776, -0.039, 0.081, -0.694, -0.039, 0.081, -0.655, -0.039, 0.081, -0.571, -0.039, 0.081, -0.525, -0.039, 0.081, -0.484, -0.039, 0.081, -0.393, -0.039, 0.081, -0.348, -0.039, 0.081, -0.262, -0.039, 0.081, -0.222, -0.039, 0.081, -0.185, -0.039, 0.081, -0.118, -0.039, 0.081, -0.09, -0.039, 0.081, -0.069, -0.039, 0.081, -0.118, -0.073, 0.071 },
        LH = { -0.098, 1.049, 0.01, -0.276, 0.829, 0.08, -0.356, 0.702, 0.092, -0.517, 0.421, 0.078, -0.596, 0.285, 0.055, -0.67, 0.166, 0.027, -0.763, 0.009, -0.025, -0.74, 0.009, -0.025, -0.687, 0.009, -0.025, -0.656, 0.009, -0.025, -0.627, 0.01, -0.025, -0.557, 0.01, -0.025, -0.525, 0.01, -0.025, -0.455, 0.01, -0.025, -0.418, 0.009, -0.025, -0.384, 0.009, -0.025, -0.31, 0.01, -0.025, -0.275, 0.009, -0.025, -0.208, 0.01, -0.025, -0.177, 0.01, -0.025, -0.15, 0.009, -0.025, -0.103, 0.01, -0.025, -0.085, 0.009, -0.025, -0.073, 0.01, -0.025, -0.135, 0.045, -0.021 },
    },
}

-- o R6 não tem cotovelo, joelho, cintura, punho nem tornozelo: o script cria esses movimentos a partir do resto do corpo.
-- kb/kt/kh/kr: joelho (base, encolhe quando a coxa sobe, calcanhar quando a perna vai para trás, perna voltando para a frente)
-- eb/es: cotovelo (base, mais dobrado com o braço para a frente) | tw/cx: cintura (torce contra os braços, curva a coluna)
-- ab/wb: ponta do pé e punho
PULL.gaStyle = {
    run   = { kb = 0.3, kt = 0.5, kh = 1.0, kr = 0.8, eb = 1.25, es = 0.35, tw = 0.22, cx = -0.12, ab = -0.15, wb = 0.1 },
    jump  = { kb = 0.25, kt = 1.5, kh = 0.6, kr = 0, eb = 0.55, es = 0.3, tw = 0.08, cx = -0.15, ab = -0.35, wb = 0.15 },
    swing = { kb = 0.35, kt = 1.4, kh = 0.7, kr = 0, eb = 0.3, es = 0.2, tw = 0.1, cx = -0.12, ab = -0.4, wb = 0.2 },
    flip  = { kb = 0.3, kt = 1.6, kh = 0.6, kr = 0, eb = 0.45, es = 0.25, tw = 0.06, cx = -0.2, ab = -0.45, wb = 0.15 },
    dive  = { kb = 0.25, kt = 0.9, kh = 0.4, kr = 0, eb = 0.25, es = 0.2, tw = 0.05, cx = 0.15, ab = -0.6, wb = 0.1 },
}

-- pega um momento da animação gravada com curva suave entre os quadros (Catmull-Rom) e completa as juntas que o R6 não tem
function PULL.gaPose(c, t, style)
    local f = t * c.fps
    local last = c.n - 1
    if c.loop then f = f % last else f = math.clamp(f, 0, last) end
    local i = math.floor(f)
    local a = f - i
    local function idx(k)
        if c.loop then return k % last end
        return math.clamp(k, 0, last)
    end
    local i0, i1, i2, i3 = idx(i - 1), idx(i), idx(i + 1), idx(i + 2)
    local a2, a3 = a * a, a * a * a
    local function cr(p0, p1, p2, p3)
        return 0.5 * ((2 * p1) + (-p0 + p2) * a + (2 * p0 - 5 * p1 + 4 * p2 - p3) * a2 + (-p0 + 3 * p1 - 3 * p2 + p3) * a3)
    end
    local P, dX = {}, {}
    for _, k in ipairs({ "RT", "NK", "RS", "LS", "RH", "LH" }) do
        local d = c[k]
        local v = {}
        for ax = 1, 3 do
            v[ax] = cr(d[i0 * 3 + ax], d[i1 * 3 + ax], d[i2 * 3 + ax], d[i3 * 3 + ax])
        end
        P[k] = V(v[1], v[2], v[3])
        -- quão rápido o eixo X está mudando (rad/s): diferença central nos dois quadros vizinhos, misturada (sem degrau entre quadros)
        local v1 = (d[i2 * 3 + 1] - d[i0 * 3 + 1]) * 0.5 * c.fps
        local v2 = (d[i3 * 3 + 1] - d[i1 * 3 + 1]) * 0.5 * c.fps
        dX[k] = v1 + (v2 - v1) * a
    end
    local S = style or {}
    local function cl(x) return math.clamp(x, 0, 1) end
    -- joelhos
    for _, sd in ipairs({ "R", "L" }) do
        local hx = P[sd .. "H"].X
        local kn = (S.kb or 0) + (S.kt or 0) * cl((hx - 0.3) / 1.2) + (S.kh or 0) * cl(-hx) + (S.kr or 0) * cl(dX[sd .. "H"] / 6)
        P[sd .. "K"] = V(-kn, 0, 0)
        P[sd .. "A"] = V(S.ab or 0, 0, 0)
    end
    -- cotovelos e punhos
    P.RE = V((S.eb or 0) + (S.es or 0) * cl(P.RS.X / 1.5), 0, 0)
    P.LE = V((S.eb or 0) + (S.es or 0) * cl(P.LS.X / 1.5), 0, 0)
    P.RW = V(S.wb or 0, 0, 0)
    P.LW = V(S.wb or 0, 0, 0)
    -- cintura: o peito fica onde estava e a parte de baixo (com as pernas) compensa, então o corpo não muda de lugar
    local wa = CFrame.Angles(S.cx or 0, (S.tw or 0) * (P.RS.X - P.LS.X) * 0.5, 0)
    local function eu(cf) local x, y, z = cf:ToEulerAnglesXYZ() return V(x, y, z) end
    local function ang(v) return CFrame.Angles(v.X, v.Y, v.Z) end
    P.WA = V(S.cx or 0, (S.tw or 0) * (P.RS.X - P.LS.X) * 0.5, 0)
    P.RT = eu(ang(P.RT) * wa:Inverse())
    P.RH = eu(wa * ang(P.RH))
    P.LH = eu(wa * ang(P.LH))
    -- a raiz dá cambalhota inteira: guarda o giro no jeito mais curto (a junta salta em vez de rodar de volta)
    local r = P.RT
    local function wrap(v) return (v + math.pi) % (2 * math.pi) - math.pi end
    local e1 = V(wrap(r.X), wrap(r.Y), wrap(r.Z))
    local e2 = V(wrap(r.X + math.pi), wrap(math.pi - r.Y), wrap(r.Z + math.pi))
    P.RT = (math.abs(e2.X) + math.abs(e2.Y) + math.abs(e2.Z) < math.abs(e1.X) + math.abs(e1.Y) + math.abs(e1.Z)) and e2 or e1
    return P
end

-- escolhe a animação gravada para o momento (nil = usa as poses próprias do script)
function PULL.gaPick(name, hrp)
    PULL.gaOn = false
    if not CFG.GameAnims or not PULL.ga or (testName and os.clock() < testUntil) then return nil end
    local G = PULL.ga
    local now = os.clock()
    local dt = math.clamp(now - (PULL.gaLast or now), 0, 0.1)
    PULL.gaLast = now
    if not diving then PULL.gaDive = nil end
    if not AIR.inAir or mode ~= "none" then PULL.gaJump = nil end
    if not AIR.inAir and mode ~= "climb" then PULL.gaFlip = nil end
    local P, which
    -- swing (impulso): a cambalhota do swing jump, até ela acabar
    if PULL.gaFlip and mode == "none" and now - PULL.gaFlip < (G.flip.n - 1) / G.flip.fps then
        P, which = PULL.gaPose(G.flip, now - PULL.gaFlip, PULL.gaStyle.flip), "swing"
    elseif name == "swing" and swingA and swingHeading then
        -- se balançar: a animação acompanha o arco, do começo até o corte do outro lado
        local past = (hrp.Position.X - swingA.X) * swingHeading.X + (hrp.Position.Z - swingA.Z) * swingHeading.Z
        local th = math.atan2(past, swingA.Y - hrp.Position.Y)
        if PULL.gaSwA ~= swingA then PULL.gaSwA, PULL.gaTh0 = swingA, th end
        local endA = math.rad(CFG.EndAngle)
        local span = endA - PULL.gaTh0
        local k = span > 0.2 and math.clamp((th - PULL.gaTh0) / span, 0, 1) or math.clamp(swingT / 1.6, 0, 1)
        P, which = PULL.gaPose(G.swing, k * (G.swing.n - 1) / G.swing.fps, PULL.gaStyle.swing), "balanço"
    elseif name == "dive" then
        PULL.gaDive = PULL.gaDive or now
        P, which = PULL.gaPose(G.dive, now - PULL.gaDive, PULL.gaStyle.dive), "mergulho"
    elseif name == "wallrun" then
        PULL.gaRun = (PULL.gaRun or 0) + dt * math.clamp(CLM.vel.Magnitude / CFG.GameRunSpeed, 0.5, 1.6)
        P, which = PULL.gaPose(G.run, PULL.gaRun, PULL.gaStyle.run), "escalar correndo"
    elseif mode == "none" and AIR.inAir and (name == nil or name == "air") then
        -- pulo do chão: começa quando sai do chão logo depois do Espaço e segura o último quadro até pousar
        if not PULL.gaJump and AIR.t < 0.15 and now - lastJump < 0.4 then PULL.gaJump = now - AIR.t end
        if PULL.gaJump then P, which = PULL.gaPose(G.jump, now - PULL.gaJump, PULL.gaStyle.jump), "pular" end
    elseif mode == "none" and not AIR.inAir and name == nil and (sprintHeld or sprintToggle) then
        local v = hrp.AssemblyLinearVelocity
        local hs = V(v.X, 0, v.Z).Magnitude
        if hs > 12 then
            PULL.gaRun = (PULL.gaRun or 0) + dt * math.clamp(hs / CFG.GameRunSpeed, 0.5, 1.6)
            P, which = PULL.gaPose(G.run, PULL.gaRun, PULL.gaStyle.run), "correr"
        end
    end
    if P then PULL.gaOn = true PULL.gaName = which end
    return P
end

-- ===== ANIMAÇÕES PRO =====
-- Todas as animações do corpo, feitas para parecer jogo profissional: rápidas, com antecipação, sobra e pernas soltas.
-- Cada estado gera uma pose-alvo; uma camada de molas por junta leva o corpo até ela (atraso, sobra e chicote).
-- CFG.ProAnim = false volta para as poses antigas. "fail" (cena da primeira teia) e "edge" (sentado) usam as antigas.
do
    local A = { st = {}, last = 0, fx = nil, runPh = 0, swA = nil, swStyle = 1, jump = nil, landStyle = 1, prevLand = 0,
        seenFlip = nil, seenLaunch = nil, wasTrick = false, on = false, snapRT = false, diveT0 = nil, rnd = 0 }
    PULL.an = A
    local TAU = math.pi * 2
    local Z0 = Vector3.zero
    local function sm(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
    local function cl(x, a, b) return math.clamp(x, a or 0, b or 1) end
    -- duas ondas somadas: tremido de vento que não parece repetição
    local function nz(t, f, s) return math.sin(t * f + s) * 0.6 + math.sin(t * f * 1.73 + s * 2.1) * 0.4 end
    -- mistura duas poses (junta ausente vale zero)
    local function mix(P, Q, u)
        local O = {}
        for k, v in pairs(P) do O[k] = v:Lerp(Q[k] or Z0, u) end
        for k, v in pairs(Q) do if not P[k] then O[k] = Z0:Lerp(v, u) end end
        return O
    end
    -- espelha esquerda <-> direita
    local SIDE = { R = "L", L = "R" }
    local function mirror(P)
        local O = {}
        for k, v in pairs(P) do
            local k2 = k
            local s = k:sub(1, 1)
            if #k == 2 and SIDE[s] and k ~= "RT" then k2 = SIDE[s] .. k:sub(2) end
            O[k2] = V(v.X, -v.Y, -v.Z)
        end
        return O
    end
    local function P0(t) local O = {} for k, v in pairs(t) do O[k] = v end return O end

    -- ---------- corrida (chão e parede) ----------
    -- p = fase da passada; amt = intensidade (0 parado, 1 correndo). Braço direito vai à frente com a perna esquerda.
    local function runPose(p, amt)
        local s, c = math.sin(p), math.cos(p)
        local P = {}
        P.RT = V(-0.44 * amt, 0.15 * s * amt, 0)
        P.WA = V(-0.1 * amt, -0.32 * s * amt, 0)
        P.NK = V(0.42 * amt, 0.12 * s * amt, 0)
        P.RS = V((0.45 - 1.35 * s) * amt, 0, 0.2)
        P.LS = V((0.45 + 1.35 * s) * amt, 0, -0.2)
        P.RE = V((1.45 + 0.5 * cl(-s)) * amt, 0, 0)
        P.LE = V((1.45 + 0.5 * cl(s)) * amt, 0, 0)
        P.RW = V(0.15 * amt, 0, 0)  P.LW = V(0.15 * amt, 0, 0)
        -- perna: coxa vai e volta; o joelho dobra muito quando a perna volta para a frente (calcanhar no bumbum)
        -- a coxa sobe bem à frente e volta pouco para trás (o tronco já está inclinado)
        P.RH = V((0.5 + 0.95 * s) * amt, 0, 0.06)
        P.LH = V((0.5 - 0.95 * s) * amt, 0, -0.06)
        P.RK = V(-(0.3 + 2.0 * (cl(c + 0.2, 0, 1.2) / 1.2) ^ 1.4) * amt, 0, 0)
        P.LK = V(-(0.3 + 2.0 * (cl(-c + 0.2, 0, 1.2) / 1.2) ^ 1.4) * amt, 0, 0)
        P.RA = V((-0.5 * cl(-s) + 0.2 * cl(s)) * amt, 0, 0)
        P.LA = V((-0.5 * cl(s) + 0.2 * cl(-s)) * amt, 0, 0)
        AIR.dropT = 0.12 * amt * (1 - math.abs(s))   -- desce um pouco quando as pernas passam por baixo
        return P
    end

    -- ---------- poses de ar ----------
    local RISE = { RT = V(-0.2, 0, 0), WA = V(-0.25, 0, 0), NK = V(0.35, 0, 0),
        RS = V(2.15, 0, 0.7), RE = V(0.95, 0, 0), LS = V(0.55, 0, -1.1), LE = V(0.75, 0, 0),
        RH = V(1.3, 0, 0.15), RK = V(-1.95, 0, 0), LH = V(0.55, 0, -0.12), LK = V(-1.3, 0, 0),
        RA = V(-0.4, 0, 0), LA = V(-0.5, 0, 0), RW = V(0, 0, 0.3), LW = V(0, 0, -0.3) }
    local TUCK = { RT = V(-0.1, 0, 0), WA = V(-0.55, 0, 0), NK = V(-0.25, 0, 0),
        RS = V(1.25, 0, 0.35), RE = V(1.7, 0, 0), LS = V(1.25, 0, -0.35), LE = V(1.7, 0, 0),
        RH = V(2.05, 0, 0.12), RK = V(-2.55, 0, 0), LH = V(2.0, 0, -0.12), LK = V(-2.5, 0, 0),
        RA = V(-0.6, 0, 0), LA = V(-0.6, 0, 0) }
    local CORK = { RT = V(-0.05, 0, 0), WA = V(-0.05, 0, 0), NK = V(0.1, 0, 0),
        RS = V(1.35, 0, -0.55), RE = V(2.2, 0, 0), LS = V(1.35, 0, 0.55), LE = V(2.2, 0, 0),
        RH = V(0.15, 0, -0.18), RK = V(-0.25, 0, 0), LH = V(0.05, 0, 0.18), LK = V(-0.4, 0, 0),
        RA = V(-0.8, 0, 0), LA = V(-0.8, 0, 0) }
    -- mortal esticado do outro jogo: corpo reto, pernas juntas apontando para cima, braços abertos em T
    local LAYOUT = { RT = V(0, 0, 0), WA = V(0.12, 0, 0), NK = V(0.2, 0, 0),
        RS = V(0.12, 0, 1.52), RE = V(0.1, 0, 0), LS = V(0.12, 0, -1.52), LE = V(0.1, 0, 0),
        RW = V(0, 0, 0.2), LW = V(0, 0, -0.2),
        RH = V(0.02, 0, -0.03), RK = V(-0.08, 0, 0), LH = V(0.02, 0, 0.03), LK = V(-0.08, 0, 0),
        RA = V(-0.85, 0, 0), LA = V(-0.85, 0, 0) }
    -- giro do mortal esticado: {fração do tempo, voltas}. Gira rápido encolhido, "flutua" de cabeça para baixo
    -- com os braços abertos, e completa a volta (a versão longa dá duas voltas e flutua duas vezes)
    local LAY1 = { { 0, 0 }, { 0.26, 0.47 }, { 0.66, 0.56 }, { 1, 1 } }
    local LAY2 = { { 0, 0 }, { 0.15, 0.47 }, { 0.38, 0.56 }, { 0.6, 1.47 }, { 0.8, 1.56 }, { 1, 2 } }
    local function curve(K, k)
        for i = 1, #K - 1 do
            if k <= K[i + 1][1] then
                local u = (k - K[i][1]) / (K[i + 1][1] - K[i][1])
                return K[i][2] + (K[i + 1][2] - K[i][2]) * sm(u)
            end
        end
        return K[#K][2]
    end
    -- estrela aérea: braços e pernas abertos em X, girando de lado
    local XSTAR = { RT = V(0, 0, 0), WA = V(0.05, 0, 0), NK = V(0.25, 0, 0),
        RS = V(0.15, 0, 2.35), RE = V(0.1, 0, 0), LS = V(0.15, 0, -2.35), LE = V(0.1, 0, 0),
        RW = V(0, 0, 0.3), LW = V(0, 0, -0.3),
        RH = V(0.05, 0, 0.6), RK = V(-0.12, 0, 0), LH = V(0.05, 0, -0.6), LK = V(-0.12, 0, 0),
        RA = V(-0.75, 0, 0), LA = V(-0.75, 0, 0) }
    local CART = { { 0, 0 }, { 0.3, 0.44 }, { 0.62, 0.56 }, { 1, 1 } }
    -- parafuso de super-herói: deitado na horizontal, um braço esticado à frente e o outro colado no corpo, girando no próprio eixo
    local SUPER = { RT = V(-1.4, 0, 0), WA = V(0.12, 0, 0), NK = V(1.0, 0, 0),
        RS = V(2.95, 0, 0.15), RE = V(0.05, 0, 0), LS = V(-0.35, 0, -0.35), LE = V(0.15, 0, 0),
        RW = V(0, 0, 0.3), LW = V(0, 0, -0.4),
        RH = V(-0.1, 0, 0.04), RK = V(-0.3, 0, 0), LH = V(-0.25, 0, -0.04), LK = V(-0.6, 0, 0),
        RA = V(-0.85, 0, 0), LA = V(-0.85, 0, 0) }
    local ROLL = { { 0, 0 }, { 0.22, 0.08 }, { 0.78, 0.92 }, { 1, 1 } }
    local STAR = { RT = V(0.15, 0, 0), WA = V(0.2, 0, 0), NK = V(0.5, 0, 0),
        RS = V(2.3, 0, 1.35), RE = V(0.15, 0, 0), LS = V(2.3, 0, -1.35), LE = V(0.15, 0, 0),
        RH = V(1.35, 0, 0.35), RK = V(-0.2, 0, 0), LH = V(-0.85, 0, -0.25), LK = V(-0.5, 0, 0),
        RA = V(-0.7, 0, 0), LA = V(-0.7, 0, 0) }

    local function airPose(t)
        local vy, h = AIR.vy, AIR.h or 99
        local f = cl((-vy - 5) / 80)
        local FALL = {
            RT = V(-(0.3 + 0.75 * f), 0, 0), WA = V(0.05 + 0.1 * f, 0, 0), NK = V(0.35 + 0.8 * f, 0, 0),
            RS = V(1.45 + 0.45 * f, 0, 0.85), RE = V(0.95, 0, 0), LS = V(0.6 + 0.55 * f, 0, -1.15), LE = V(0.75, 0, 0),
            RH = V(-0.2 - 0.3 * f, 0, 0.18), RK = V(-0.5 - 0.3 * f, 0, 0),
            LH = V(0.55 - 0.25 * f, 0, -0.15), LK = V(-1.5 + 0.35 * f, 0, 0),
            RA = V(-0.6, 0, 0), LA = V(-0.6, 0, 0), RW = V(0, 0, 0.25), LW = V(0, 0, -0.25) }
        local P = mix(FALL, RISE, sm((vy - 6) / 30))
        -- vento: braços e pernas tremem mais quanto mais rápido cai
        local amp = 0.04 + 0.09 * f
        for _, k in ipairs({ "RS", "LS", "RE", "LE" }) do P[k] = P[k] + V(amp * nz(t, 8, #k + k:byte(1)), 0, amp * 0.6 * nz(t, 6.5, k:byte(2))) end
        for _, k in ipairs({ "RH", "LH", "RK", "LK" }) do P[k] = P[k] + V(amp * nz(t, 10.5, k:byte(1) * 0.7 + k:byte(2)), 0, 0) end
        -- chegando no chão caindo: pernas para a frente e braços abertos para o pouso
        local w = sm((14 - h) / 10) * sm((-vy - 18) / 25)
        if w > 0 then
            local PREP = { RT = V(-0.12, 0, 0), WA = V(-0.15, 0, 0), NK = V(0.25, 0, 0),
                RS = V(1.2, 0, 0.95), RE = V(0.7, 0, 0), LS = V(0.8, 0, -1.1), LE = V(0.6, 0, 0),
                RH = V(0.75, 0, 0.15), RK = V(-1.05, 0, 0), LH = V(0.5, 0, -0.15), LK = V(-0.85, 0, 0),
                RA = V(0.2, 0, 0), LA = V(0.2, 0, 0) }
            P = mix(P, PREP, w)
        end
        return P
    end

    -- ---------- truques e cambalhotas ----------
    -- kind: "front" (para a frente), "back", "side" (estrela de lado), "cork" (parafuso), "star" (abre tudo e fecha)
    local function startFx(kind, dur, sgn, src)
        A.fx = { kind = kind, dur = dur, sgn = sgn or 1, t0 = os.clock(), src = src }
    end
    -- quanto tempo vai ficar no ar: subida (com o impulso que ainda está entrando) + queda até o chão
    local function airTime()
        local _, hrp = refs()
        local vy = hrp and hrp.AssemblyLinearVelocity.Y or 0
        if IMP.t > 0 then vy = vy + IMP.dv.Y * (IMP.t / IMP.dur) end
        local g = math.max(Workspace.Gravity, 1)
        local h = math.max(AIR.h or 20, 0)
        vy = math.max(vy, 0)
        return (vy + math.sqrt(vy * vy + 2 * g * h)) / g
    end
    -- manobra ao soltar a teia: sorteia sem repetir a última e encaixa no tempo de ar.
    -- light = soltou o Shift ou o arco acabou (sem o swing jump): só as manobras mais leves
    local POOL = {
        { kind = "front", dur = 0.62 }, { kind = "cork", dur = 0.66 }, { kind = "side", dur = 0.62 },
        { kind = "star", dur = 0.55 }, { kind = "cartwheel", dur = 0.95 }, { kind = "barrel", dur = 0.85 },
        { kind = "back", dur = 0.7 },
    }
    local LIGHT = { cork = true, star = true, cartwheel = true, barrel = true, back = true }
    local NAMES = { front = "Mortal para a frente", back = "Mortal para trás", side = "Mortal de lado", cork = "Parafuso",
        star = "Estrela", cartwheel = "Estrela aérea", barrel = "Parafuso de super-herói", layout = "Mortal esticado", layout2 = "Mortal esticado duplo" }
    local function pickRelease(perfect, light)
        local air = airTime()
        if air < 0.5 then return end
        local kind, dur
        if not light and math.random() < (CFG.LayoutChance or 0.5) and A.lastKind ~= "layout" then
            if air >= (CFG.LayoutTwoAir or 1.45) then kind, dur = "layout2", math.min(air * 0.85, 2.2)
            else kind, dur = "layout", math.clamp(air * 0.85, 0.7, 1.15) end
            A.lastKind = "layout"
        else
            local list = {}
            for _, m in ipairs(POOL) do
                if m.kind ~= A.lastKind and (not light or LIGHT[m.kind]) then list[#list + 1] = m end
            end
            local m = list[math.random(1, #list)]
            kind, dur = m.kind, math.min(m.dur, math.max(air * 0.85, 0.5))
            A.lastKind = kind
        end
        startFx(kind, dur, (math.random() < 0.5) and 1 or -1, "rel")
        if kind == "front" or kind == "back" or kind == "layout" or kind == "layout2" then A.fx.sgn = 1 end
        -- contador de acrobacias: soltar o Shift conta a manobra; no swing jump ela entra no nome dele
        if CFG.AcroAll then
            if light then acroAdd(NAMES[kind] or kind)
            else ACRO.last = ACRO.last .. " + " .. (NAMES[kind] or kind) end
        end
    end
    local function fxPose(t, base)
        local F = A.fx
        local k = (os.clock() - F.t0) / F.dur
        if k >= 1 then return nil end
        -- a cambalhota acelera no meio e assenta no fim (o corpo fecha antes e abre depois)
        local e = k < 0.5 and (2 * k * k) or (1 - 2 * (1 - k) * (1 - k))
        local w = sm(k / 0.18) * (1 - sm((k - 0.72) / 0.28))
        local P
        if F.kind == "cartwheel" then
            -- encolhe um instante, abre em X e gira de lado, flutuando de cabeça para baixo no meio
            P = mix(mix(base, TUCK, sm(k / 0.06) * (1 - sm((k - 0.08) / 0.1))), XSTAR, sm((k - 0.08) / 0.12))
            P = mix(P, base, sm((k - 0.88) / 0.12))
            P.RS = P.RS + V(0.05 * nz(t, 7, 1), 0, 0.05 * nz(t, 6, 2))
            P.LS = P.LS + V(0.05 * nz(t, 7.5, 3), 0, 0.05 * nz(t, 6.5, 4))
            P.RT = P.RT + V(0, 0, TAU * curve(CART, k) * F.sgn)
        elseif F.kind == "barrel" then
            -- deita como o Super-Homem e gira no próprio eixo (o braço da frente leva o giro)
            P = mix(base, SUPER, sm(k / 0.15) * (1 - sm((k - 0.85) / 0.15)))
            P.RT = P.RT + V(0, TAU * curve(ROLL, k) * F.sgn, 0)
            if F.sgn < 0 then
                -- girando para o outro lado, o braço esticado é o esquerdo
                local ww = sm(k / 0.15) * (1 - sm((k - 0.85) / 0.15))
                P.RS, P.LS = P.RS:Lerp(V(-0.35, 0, 0.35), ww), P.LS:Lerp(V(2.95, 0, -0.15), ww)
            end
        elseif F.kind == "layout" or F.kind == "layout2" then
            local K = (F.kind == "layout2") and LAY2 or LAY1
            local open = K[2][1] * 0.75   -- abre o corpo um pouco antes de chegar de cabeça para baixo
            P = mix(mix(base, TUCK, sm(k / 0.08)), LAYOUT, sm((k - open) / 0.12))
            P = mix(P, base, sm((k - 0.9) / 0.1))
            -- vento nos braços abertos
            local amp = 0.06
            P.RS = P.RS + V(amp * nz(t, 7, 1), 0, amp * nz(t, 5.5, 2))
            P.LS = P.LS + V(amp * nz(t, 7.5, 3), 0, amp * nz(t, 6, 4))
            P.RT = P.RT + V(-TAU * curve(K, k), 0, 0)
        elseif F.kind == "front" or F.kind == "back" or F.kind == "side" then
            P = mix(base, TUCK, w)
            local ax = (F.kind == "side") and V(0, 0, 1) or V(F.kind == "front" and -1 or 1, 0, 0)
            P.RT = P.RT + ax * (TAU * e * F.sgn)
        elseif F.kind == "cork" then
            P = mix(base, CORK, w)
            P.RT = P.RT + V(-0.35 * w, TAU * e * F.sgn, 0)
        else
            -- estrela: abre tudo (0 a 45%) e fecha numa bola (45 a 100%) dando meia volta
            local open = sm(k / 0.2) * (1 - sm((k - 0.4) / 0.15))
            P = mix(mix(base, STAR, open), TUCK, sm((k - 0.45) / 0.2) * (1 - sm((k - 0.85) / 0.15)))
            P.RT = P.RT + V(-math.pi * sm((k - 0.4) / 0.6), 0, 0) * 2
        end
        A.snapRT = true
        CLG.w = 0.6
        return P
    end

    -- ---------- balanço ----------
    -- chaves pelo ângulo do arco th (<0 descendo antes do ponto, 0 no fundo, >0 subindo). Teia na mão DIREITA (espelha se for a esquerda).
    local SWK = {
        { th = -1.15, P = { RT = V(-0.75, 0, 0), WA = V(-0.12, 0, 0), NK = V(0.65, 0, 0),
            LS = V(-0.35, 0, -1.15), LE = V(0.5, 0, 0),
            RH = V(-0.35, 0, 0.1), RK = V(-1.05, 0, 0), LH = V(-0.1, 0, -0.1), LK = V(-0.45, 0, 0), RA = V(-0.6, 0, 0), LA = V(-0.5, 0, 0) } },
        { th = -0.5, P = { RT = V(-0.5, 0, 0), WA = V(-0.05, 0, 0), NK = V(0.55, 0, 0),
            LS = V(0.25, 0, -1.4), LE = V(0.35, 0, 0),
            RH = V(-0.75, 0, 0.1), RK = V(-0.55, 0, 0), LH = V(-0.5, 0, -0.1), LK = V(-1.45, 0, 0), RA = V(-0.8, 0, 0), LA = V(-0.7, 0, 0) } },
        { th = 0.0, P = { RT = V(-0.05, 0, 0), WA = V(-0.2, 0, 0), NK = V(0.25, 0, 0),
            LS = V(1.25, 0, -0.95), LE = V(0.6, 0, 0),
            RH = V(0.75, 0, 0.12), RK = V(-1.75, 0, 0), LH = V(-0.4, 0, -0.12), LK = V(-0.8, 0, 0), RA = V(-0.3, 0, 0), LA = V(-0.7, 0, 0) } },
        { th = 0.5, P = { RT = V(0.45, 0, 0), WA = V(-0.38, 0, 0), NK = V(0.2, 0, 0),
            LS = V(1.95, 0, -0.65), LE = V(0.4, 0, 0),
            RH = V(1.75, 0, 0.15), RK = V(-0.3, 0, 0), LH = V(1.0, 0, -0.15), LK = V(-2.0, 0, 0), RA = V(-0.75, 0, 0), LA = V(-0.4, 0, 0) } },
        { th = 1.0, P = { RT = V(0.8, 0, 0), WA = V(-0.6, 0, 0), NK = V(0.55, 0, 0),
            LS = V(2.5, 0, -0.5), LE = V(0.3, 0, 0),
            RH = V(2.0, 0, 0.18), RK = V(-2.45, 0, 0), LH = V(1.8, 0, -0.18), LK = V(-2.4, 0, 0), RA = V(-0.5, 0, 0), LA = V(-0.5, 0, 0) } },
    }
    -- jeitos de pernas que mudam a cada teia (como o jogo, que nunca repete o mesmo balanço)
    local function legStyle(P, th, style)
        if style == 2 then
            -- bala de canhão: as duas pernas encolhidas juntas
            local u = sm((th + 0.6) / 0.9)
            P.RH = P.RH:Lerp(V(1.6, 0, 0.1), 0.6 * u)  P.LH = P.LH:Lerp(V(1.6, 0, -0.1), 0.6 * u)
            P.RK = P.RK:Lerp(V(-2.4, 0, 0), 0.6 * u)   P.LK = P.LK:Lerp(V(-2.4, 0, 0), 0.6 * u)
        elseif style == 3 then
            -- herói: pernas quase retas e juntas, um joelho levemente dobrado
            P.RK = P.RK:Lerp(V(-0.35, 0, 0), 0.7)  P.LK = P.LK:Lerp(V(-0.75, 0, 0), 0.7)
            P.LH = P.LH:Lerp(P.RH - V(0.25, 0, 0), 0.6)
        end
        return P
    end
    local function swingPose(hrp, aimAt, t)
        local vel = hrp.AssemblyLinearVelocity
        local th, sp
        if mode == "swing" and swingA and swingHeading then
            local past = (hrp.Position.X - swingA.X) * swingHeading.X + (hrp.Position.Z - swingA.Z) * swingHeading.Z
            th = math.atan2(past, swingA.Y - hrp.Position.Y)
            sp = cl(vel.Magnitude / 110)
        else
            th, sp = math.sin(t * 1.6) * 1.15, 0.85
        end
        if A.swA ~= swingA then
            A.swA = swingA
            A.rnd = (A.rnd % 7) + 1
            A.swStyle = (A.rnd % 3) + 1
        end
        local K = SWK
        local P
        if th <= K[1].th then P = P0(K[1].P)
        elseif th >= K[#K].th then P = P0(K[#K].P)
        else
            for i = 1, #K - 1 do
                if th <= K[i + 1].th then
                    P = mix(K[i].P, K[i + 1].P, sm((th - K[i].th) / (K[i + 1].th - K[i].th)))
                    break
                end
            end
        end
        P = legStyle(P, th, A.swStyle)
        -- devagar o balanço é menor: as pernas e o tronco mexem menos
        local amp = 0.6 + 0.4 * sp
        for _, k in ipairs({ "RH", "LH", "RK", "LK", "RT", "WA" }) do P[k] = P[k] * amp end
        -- pegada da teia: o corpo dá um tranco para trás, os joelhos encolhem e o braço puxa
        local ct = swingT or 1
        local catch = (ct < 0.32) and math.sin(math.pi * ct / 0.32) or 0
        P.RT = P.RT + V(0.32 * catch, 0, 0)
        P.RK = P.RK + V(-0.7 * catch, 0, 0)  P.LK = P.LK + V(-0.5 * catch, 0, 0)
        P.RH = P.RH + V(0.35 * catch, 0, 0)
        -- braço da teia aponta para o ponto de fixação (com o tranco o cotovelo dobra e estica)
        local chest = -P.RT.X - P.WA.X
        if aimAt then P.RS = aimArm(hrp, aimAt, chest) else P.RS = V(2.9, 0, 0.25) end
        P.RE = V(0.08 + 0.9 * catch, 0, 0)
        P.RW = V(0, 0, 0.35)  P.LW = V(0, 0, -0.25)
        -- vento no corpo em alta velocidade
        local amp2 = 0.05 * sp
        P.LS = P.LS + V(amp2 * nz(t, 7, 1), 0, amp2 * nz(t, 5, 2))
        P.RH = P.RH + V(amp2 * nz(t, 9, 3), 0, 0)  P.LH = P.LH + V(amp2 * nz(t, 9.5, 4), 0, 0)
        CLG.w = 0.6
        if swingRight == false then P = mirror(P) end
        return P
    end

    -- ---------- web zip no ar (Espaço) ----------
    local function airZipPose(t)
        local k = 1 - cl(airZipT / 0.35)
        local SHOOT = { RT = V(-0.95, 0, 0), WA = V(0.1, 0, 0), NK = V(0.95, 0, 0),
            RS = V(2.35, 0, 0.35), RE = V(0.05, 0, 0), LS = V(2.35, 0, -0.35), LE = V(0.05, 0, 0),
            RW = V(0, 0, 0.5), LW = V(0, 0, -0.5),
            RH = V(-0.45, 0, 0.1), RK = V(-0.3, 0, 0), LH = V(-0.3, 0, -0.1), LK = V(-0.65, 0, 0),
            RA = V(-0.8, 0, 0), LA = V(-0.8, 0, 0) }
        local PULLED = { RT = V(-0.35, 0, 0), WA = V(-0.4, 0, 0), NK = V(0.45, 0, 0),
            RS = V(0.7, 0, 1.0), RE = V(1.35, 0, 0), LS = V(0.7, 0, -1.0), LE = V(1.35, 0, 0),
            RH = V(1.45, 0, 0.15), RK = V(-2.15, 0, 0), LH = V(1.1, 0, -0.15), LK = V(-1.8, 0, 0),
            RA = V(-0.5, 0, 0), LA = V(-0.5, 0, 0) }
        return mix(SHOOT, PULLED, sm((k - 0.35) / 0.5))
    end

    -- ---------- mergulho ----------
    local function divePose(t)
        local now = os.clock()
        A.diveT0 = A.diveT0 or now
        local e = now - A.diveT0
        local spd = 0
        local _, hrp = refs()
        if hrp then spd = hrp.AssemblyLinearVelocity.Magnitude end
        local f = cl((spd - 40) / 120)
        local P = { RT = V(-1.35 - CFG.DiveTilt, 0, 0), WA = V(0.18, 0, 0), NK = V(1.25 + 0.3 * CFG.DiveTilt, 0, 0),
            RS = V(-0.5, 0, 0.5), RE = V(0.15, 0, 0), LS = V(-0.5, 0, -0.5), LE = V(0.15, 0, 0),
            RW = V(0, 0, 0.55), LW = V(0, 0, -0.55),
            RH = V(-0.12, 0, -0.04), RK = V(-0.18, 0, 0), LH = V(-0.22, 0, 0.04), LK = V(-0.4, 0, 0),
            RA = V(-0.85, 0, 0), LA = V(-0.85, 0, 0) }
        -- entrada: encolhe um instante e estica de uma vez
        local inT = 1 - sm(e / 0.22)
        if inT > 0 then P = mix(P, TUCK, 0.55 * inT) end
        -- vento: pernas e braços tremendo
        local amp = 0.04 + 0.08 * f
        P.RH = P.RH + V(amp * nz(t, 12, 1), 0, 0)  P.LH = P.LH + V(amp * nz(t, 12.5, 2), 0, 0)
        P.RS = P.RS + V(amp * nz(t, 8, 3), 0, amp * nz(t, 6, 5))  P.LS = P.LS + V(amp * nz(t, 8.5, 4), 0, amp * nz(t, 6.5, 6))
        return P
    end

    -- ---------- zip to point ----------
    local function zipPose(hrp, aimAt, t)
        local now = os.clock()
        local zt, pre = now - (ZP.go or now), now - (zipStart or now)
        if testName == "zip" or testName == "pull" or testName == "pullg" then
            pre = (t % 1.8)
            zt = pre - (testName == "pullg" and CFG.ZipPre or CFG.ZipPreAir)
        end
        local d = aimAt and (aimAt - hrp.Position) or V(0, 0, -1)
        local hz = math.sqrt(d.X * d.X + d.Z * d.Z)
        local elev = math.atan2(d.Y, math.max(hz, 0.01))
        local fromGround = (testName == "pullg") or (testName ~= "pull" and testName ~= "zip" and not PULL.air)
        local P
        if zt < 0 then
            if fromGround and pre < CFG.ZipJumpAt then
                -- antecipação: agacha fundo, braços para trás
                local u = sm(pre / CFG.ZipJumpAt)
                P = mix({}, { RT = V(-0.4, 0, 0), WA = V(-0.45, 0, 0), NK = V(0.55, 0, 0),
                    RS = V(-0.7, 0, 0.3), RE = V(0.4, 0, 0), LS = V(-0.7, 0, -0.3), LE = V(0.4, 0, 0),
                    RH = V(1.25, 0, 0.18), RK = V(-2.3, 0, 0), LH = V(1.15, 0, -0.18), LK = V(-2.2, 0, 0),
                    RA = V(0.6, 0, 0), LA = V(0.6, 0, 0) }, u)
                local L = 1.3
                AIR.dropT = 2 * L * (1 - math.cos(1.2 * u)) * 0.85
            else
                -- no ar antes do puxão: encolhe e mira a mão no ponto, o outro braço armado para trás
                P = P0(RISE)
                P.LS = V(-0.45, 0, -0.7)  P.LE = V(0.9, 0, 0)
                P.RH, P.RK = V(1.55, 0, 0.2), V(-2.2, 0, 0)
                P.LH, P.LK = V(1.2, 0, -0.2), V(-2.0, 0, 0)
                local chest = -P.RT.X - P.WA.X
                P.RS = aimAt and aimArm(hrp, aimAt, chest) or V(2.6, 0, 0.3)
                P.RE = V(0.5 * (1 - sm((pre - CFG.ZipWebAt) / 0.12)), 0, 0)
            end
        else
            -- puxado: corpo esticado na direção do ponto, braço livre colado para trás, pernas atrás soltas
            local lean = cl(math.pi / 2 - elev, 0.2, 1.65) * 0.92
            local s1 = sm(zt / 0.14)
            P = { RT = V(-lean * s1, 0, 0), WA = V(0.12 * s1, 0, 0), NK = V(cl(0.3 + 0.75 * lean, 0, 1.5) * s1, 0, 0),
                LS = V(-0.45, 0, -0.35), LE = V(0.25, 0, 0), RW = V(0, 0, 0.4), LW = V(0, 0, -0.5),
                RH = V(-0.25 + 0.06 * nz(t, 11, 1), 0, 0.12), RK = V(-0.35, 0, 0),
                LH = V(-0.05 + 0.06 * nz(t, 10, 2), 0, -0.12), LK = V(-1.2, 0, 0),
                RA = V(-0.85, 0, 0), LA = V(-0.7, 0, 0) }
            P = mix(P0(RISE), P, s1)
            P.RS = aimAt and aimArm(hrp, aimAt, -P.RT.X - P.WA.X) or V(2.6, 0, 0.3)
            P.RE = V(0.05, 0, 0)
            -- chegando: encolhe para o point launch
            if aimAt and (aimAt - hrp.Position).Magnitude < 14 then
                local u = sm((14 - (aimAt - hrp.Position).Magnitude) / 8)
                P = mix(P, TUCK, 0.7 * u)
            end
        end
        CLG.w = 0.6
        if swingRight == false then P = mirror(P) end
        return P
    end

    -- ---------- parede ----------
    local function climbPose(t)
        local p = (testName == "climb") and (t * 8) or phase
        local mv = (testName == "climb") and 1 or cl(climbMove)
        local s = math.sin(p)
        -- membro bate rápido na parede e segura (onda "achatada")
        local q = (s >= 0 and 1 or -1) * math.abs(s) ^ 0.55 * mv
        local P = {
            RS = V(2.4 + 0.6 * q, 0, 0.9 + 0.25 * q), LS = V(2.4 - 0.6 * q, 0, -(0.9 - 0.25 * q)),
            RE = V(0.9 - 0.7 * q, 0, 0), LE = V(0.9 + 0.7 * q, 0, 0),
            RH = V(1.2 - 0.55 * q, 0, 0.85 - 0.2 * q), LH = V(1.2 + 0.55 * q, 0, -(0.85 + 0.2 * q)),
            RK = V(-1.65 + 0.5 * q, 0, 0), LK = V(-1.65 - 0.5 * q, 0, 0),
            RA = V(0.3, 0, 0), LA = V(0.3, 0, 0),
            RT = V(0.05, 0, 0.1 * q), WA = V(0.12, -0.24 * q, 0), NK = V(0.65, 0.16 * q, 0),
        }
        -- parado: pose do herói agachado (a medida aprovada), respirando e olhando em volta
        local onWall = wallNormal.Y > -0.7
        local iw = (testName == "cling") and 1 or ((onWall and cl((CLM.idle - 0.2) / 0.4) or 0) * (1 - mv))
        if iw > 0 then
            iw = sm(iw)
            local br = math.sin(t * 1.7) * 0.04
            local look = math.sin(t * 0.55) * 0.35 + math.sin(t * 1.3) * 0.08
            local C = {
                RS = V(1.15, 0, -0.25), LS = V(2.35, 0, -1.5), RE = V(0.05, 0, 0), LE = V(1.6, 0, 0),
                RW = V(0, 0, 0.2), LW = V(0, 0, -0.2), RH = V(1.45, 0, 1.05), LH = V(1.45, 0, -1.05),
                RK = V(-1.15, 0, 0), LK = V(-1.15, 0, 0), RA = V(0.35, 0, 0), LA = V(0.35, 0, 0),
                RT = V(-0.55 + math.pi / 2 + br, 0, 0), WA = V(-0.45, 0.05, 0), NK = V(1.0 + br, look, 0),
            }
            local right = ((swingRight ~= false) ~= (CFG.ClingFlip == true))
            if not right then C = mirror(C) end
            P = mix(P, C, iw)
            CLG.w = iw
        end
        return P
    end

    local function mantlePose()
        local k = cl((CLM.mant and CLM.mant.t or 0) / 0.34)
        local u = sm(k)
        return { RS = V(-0.5 + 0.8 * u, 0, 0.5), LS = V(-0.5 + 0.8 * u, 0, -0.5),
            RE = V(1.0 - 0.8 * u, 0, 0), LE = V(1.0 - 0.8 * u, 0, 0),
            RH = V(2.0 - 1.4 * u, 0, 0.15), LH = V(1.6 - 1.4 * u, 0, -0.15),
            RK = V(-2.45 + 1.9 * u, 0, 0), LK = V(-2.3 + 1.6 * u, 0, 0),
            RT = V(-0.7 + 0.5 * u, 0, 0), WA = V(-0.4 + 0.3 * u, 0, 0), NK = V(0.6, 0, 0),
            RA = V(-0.4, 0, 0), LA = V(-0.4, 0, 0) }
    end

    -- ---------- empoleirado no ponto (pose clássica) ----------
    -- agachado fundo na beirada, joelhos abertos, um antebraço apoiado no joelho e a outra mão na beirada entre os pés,
    -- respirando e olhando em volta. Ao chegar o corpo afunda um pouco e volta (amortece).
    local function perchPose(t, hrp)
        local _, _, hum = refs()
        local L = hum and cl((hum.HipHeight + hrp.Size.Y / 2 - 0.25) / 2, 0.8, 2.2) or 1.3
        local pc = PULL.pch
        local e = os.clock() - ((pc and pc.t0) or 0)
        local br = math.sin(t * 1.6) * 0.035
        local look = math.sin(t * 0.45) * 0.42 + math.sin(t * 1.15) * 0.08
        local P = { RT = V(-0.3 + br, 0, 0), WA = V(-0.5 - br, 0.08, 0), NK = V(0.9, look, 0.05 * math.sin(t * 0.7)),
            RH = V(1.72, 0, 0.55), RK = V(-2.45, 0, 0), LH = V(1.62, 0, -0.62), LK = V(-2.38, 0, 0),
            RA = V(0.75, 0, 0), LA = V(0.7, 0, 0),
            RS = V(0.6, 0, 0.28), RE = V(1.5, 0, 0), RW = V(0, 0, 0.25),
            LS = V(1.1, 0, -0.08), LE = V(0.25, 0, 0), LW = V(0, 0, -0.35) }
        -- quanto o quadril desce para o pé continuar na beirada (coxa e canela no mundo)
        local th = P.RH.X + P.RT.X
        local drop = 2 * L - L * (math.cos(th) + math.cos(th + P.RK.X))
        local dip = (e < 0.3) and math.sin(math.pi * e / 0.3) * 0.35 or 0
        AIR.dropT = math.clamp(drop * 0.92, 0, 1.9 * L) + dip
        CLG.w = 0.8
        return P
    end

    -- ---------- pouso ----------
    local function landPose(hrp)
        local _, _, hum = refs()
        local prog = cl(1 - AIR.landT / AIR.landDur)
        local c = 1
        if prog > 0.42 then c = 1 - sm((prog - 0.42) / 0.58) end
        local lk = AIR.landK
        local L = hum and cl((hum.HipHeight + hrp.Size.Y / 2 - 0.25) / 2, 0.8, 2.2) or 1.3
        local P
        if A.landStyle == 2 then
            -- pouso de herói: joelho no chão, mão no chão, o outro braço aberto atrás, cabeça sobe por último
            local head = sm((prog - 0.3) / 0.4)
            P = { RT = V(-0.45, 0, 0.06), WA = V(-0.55, 0.12, 0), NK = V(-0.15 + 0.7 * head, 0, 0),
                RH = V(0.2, 0, 0.12), RK = V(-2.45, 0, 0), LH = V(1.45, 0, -0.18), LK = V(-1.75, 0, 0),
                RA = V(0.6, 0, 0), LA = V(0.5, 0, 0),
                RS = V(0.95, 0, 0.35), RE = V(0.15, 0, 0), RW = V(0, 0, 0.3),
                LS = V(-0.75, 0, -1.25), LE = V(0.5, 0, 0) }
            AIR.dropT = 2 * L * (1 - math.cos(1.2 * c)) * 0.9
        else
            -- agachado rápido: amortece e já levanta
            local a = (0.75 + 0.5 * lk)
            P = { RH = V(a + 0.12, 0, 0.16), LH = V(a - 0.08, 0, -0.16), RK = V(-2 * a - 0.1, 0, 0), LK = V(-2 * a + 0.1, 0, 0),
                RT = V(-0.22, 0, 0), WA = V(-0.5, 0, 0), NK = V(0.55, 0, 0),
                RS = V(1.0, 0, 0.75), LS = V(0.7, 0, -0.95), RE = V(0.45, 0, 0), LE = V(0.6, 0, 0),
                RA = V(0.7 * a, 0, 0), LA = V(0.7 * a, 0, 0) }
            AIR.dropT = 2 * L * (1 - math.cos(a * c) * math.cos(0.18 * c)) * 0.92
        end
        AIR.dipT = c * (0.2 + 0.4 * lk)
        for k, v in pairs(P) do P[k] = v * c end
        CLG.w = 0.6
        return P
    end

    -- ---------- molas ----------
    -- w = rigidez (rad/s), z = amortecimento (< 1 sobra e volta: pernas mais soltas)
    local SPR = { RT = { 26, 0.85 }, WA = { 20, 0.6 }, NK = { 20, 0.55 },
        RS = { 17, 0.5 }, LS = { 17, 0.5 }, RE = { 19, 0.45 }, LE = { 19, 0.45 }, RW = { 22, 0.4 }, LW = { 22, 0.4 },
        RH = { 14, 0.5 }, LH = { 14, 0.5 }, RK = { 16, 0.5 }, LK = { 16, 0.5 }, RA = { 18, 0.4 }, LA = { 18, 0.4 } }
    local function springs(P, dt, stiff)
        local O = {}
        local keys = {}
        for k in pairs(P) do keys[k] = true end
        for k in pairs(A.st) do keys[k] = true end
        local n = math.max(1, math.ceil(dt * 240))
        local h = dt / n
        for k in pairs(keys) do
            local tgt = P[k] or Z0
            local s = A.st[k]
            if not s then
                local j = joints[k]
                s = { x = (j and j.cur) or Z0, v = Z0 }
                A.st[k] = s
            end
            if k == "RT" then
                -- mesmo giro com 2*pi a mais ou a menos: anda pelo caminho curto
                local function near(a, b) return b + ((a - b + math.pi) % TAU - math.pi) end
                tgt = V(near(tgt.X, s.x.X), near(tgt.Y, s.x.Y), near(tgt.Z, s.x.Z))
            end
            if k == "RT" and A.snapRT then
                s.x, s.v = P[k] or Z0, Z0
            else
                local cfg = SPR[k] or { 18, 0.5 }
                local w = cfg[1] * (stiff or 1)
                local z = cfg[2]
                local x, v = s.x, s.v
                for _ = 1, n do
                    local acc = (tgt - x) * (w * w) - v * (2 * z * w)
                    v = v + acc * h
                    x = x + v * h
                end
                s.x, s.v = x, v
            end
            if P[k] or s.x.Magnitude > 0.002 then O[k] = s.x end
        end
        return O
    end

    local function limits(P)
        local W = CLG.w
        local function lim(keys, lo, hi, ax)
            for _, key in ipairs(keys) do
                local v = P[key]
                if v then
                    if ax == "x" then P[key] = V(math.clamp(v.X, lo, hi), v.Y, v.Z) else P[key] = V(v.X, v.Y, math.clamp(v.Z, lo, hi)) end
                end
            end
        end
        lim({ "RK", "LK" }, -2.7 - 0.6 * W, 0.5 * W, "x")
        lim({ "RE", "LE" }, -0.6 * W, 2.6 + 0.4 * W, "x")
        lim({ "RA", "LA" }, -0.9 - 0.4 * W, 1.0 + 0.4 * W, "x")
        lim({ "RW", "LW" }, -0.8 - 0.7 * W, 0.8 + 0.7 * W, "z")
    end

    -- escolhe e monta a pose. Devolve nil quando é para usar as poses antigas (fail, edge).
    function A.build(name, hrp, aimAt)
        A.on = false
        if not CFG.ProAnim then return nil end
        if name == "fail" or name == "edge" then A.st = {} return nil end
        local now = os.clock()
        local dt = math.clamp(now - (A.last or now), 0, 0.05)
        A.last = now
        local t = now
        CLG.w = 0
        A.snapRT = false
        -- eventos: swing jump, point launch, truque (T)
        if PULL.gaFlip and PULL.gaFlip ~= A.seenFlip then A.seenFlip = PULL.gaFlip pickRelease(PULL.anPerfect, false) end
        if PULL.gaRel and PULL.gaRel ~= A.seenRel then A.seenRel = PULL.gaRel pickRelease(false, true) end
        if PULL.gaLaunch and PULL.gaLaunch ~= A.seenLaunch then A.seenLaunch = PULL.gaLaunch startFx("front", 0.72, 1, "launch") end
        if trickT > 0 and not A.wasTrick then
            local d = trickDir or V(-1, 0, 0)
            if math.abs(d.Z) > 0.5 then startFx("side", 0.75, d.Z > 0 and 1 or -1, "trick")
            elseif d.X > 0 then startFx("back", 0.75, 1, "trick")
            else startFx("front", 0.75, 1, "trick") end
        end
        A.wasTrick = trickT > 0
        if not diving then A.diveT0 = nil end
        if AIR.landT > 0 and AIR.landT > A.prevLand + 0.05 then
            A.landStyle = (AIR.landK > 0.55) and 2 or 1
            A.fx = nil
        end
        A.prevLand = AIR.landT
        if mode ~= "none" and A.fx and A.fx.src ~= "trick" then A.fx = nil end
        if not AIR.inAir and mode == "none" and A.fx and now - A.fx.t0 > 0.15 then A.fx = nil end
        -- pulo do chão: marca a saída para a pose de subida
        if AIR.inAir and mode == "none" and AIR.t < 0.15 and now - lastJump < 0.4 then A.jump = A.jump or now end
        if not AIR.inAir then A.jump = nil end

        local P, stiff = nil, 1
        local test = testName and now < testUntil
        if A.fx and (mode == "none" or A.fx.src == "trick") then
            P = fxPose(t, airPose(t))
            if not P then A.fx = nil end
        end
        if not P then
            if name == "swing" then P = swingPose(hrp, aimAt, t)
            elseif name == "zip" then P = zipPose(hrp, aimAt, t) stiff = 1.5
            elseif name == "climb" then P = climbPose(t)
            elseif name == "wallrun" then
                local spd = (test and 46) or CLM.vel.Magnitude
                A.runPh = A.runPh + dt * TAU * math.max(spd / 15, 1.4)
                P = runPose(A.runPh, test and 1 or cl(climbMove * 1.4))
                stiff = 1.7
            elseif name == "mantle" then P = mantlePose()
            elseif name == "perch" then P = perchPose(t, hrp) stiff = 1.3
            elseif name == "airzip" then P = airZipPose(t)
            elseif name == "dive" then P = divePose(t)
            elseif name == "land" then P = landPose(hrp) stiff = 1.6
            elseif name == "release" or name == "air" or (name == nil and AIR.inAir and mode == "none" and (AIR.h or 0) > 2.5) then
                P = airPose(t)
                -- recém saído do chão: encolhe rápido (o corpo já sobe com as pernas indo para cima)
                if A.jump then
                    local jt = now - A.jump
                    local PUSH = { RT = V(-0.15, 0, 0), WA = V(0.15, 0, 0), NK = V(0.45, 0, 0),
                        RS = V(2.7, 0, 0.45), RE = V(0.3, 0, 0), LS = V(2.4, 0, -0.6), LE = V(0.35, 0, 0),
                        RH = V(-0.1, 0, 0.08), RK = V(-0.15, 0, 0), LH = V(0.15, 0, -0.08), LK = V(-0.5, 0, 0),
                        RA = V(-0.85, 0, 0), LA = V(-0.75, 0, 0) }
                    P = mix(P, RISE, 1 - sm((jt - 0.3) / 0.3))
                    P = mix(P, PUSH, 1 - sm((jt - 0.06) / 0.14))
                    stiff = 1.4
                end
            elseif name == nil and mode == "none" and not AIR.inAir and (sprintHeld or sprintToggle) then
                local v = hrp.AssemblyLinearVelocity
                local hs = V(v.X, 0, v.Z).Magnitude
                if hs > 14 then
                    A.runPh = A.runPh + dt * TAU * math.max(hs / 15, 1.4)
                    P = runPose(A.runPh, cl((hs - 14) / 20))
                    stiff = 1.7
                end
            end
        end
        if not P then A.st = {} return {} end
        limits(P)
        local O = springs(P, dt, stiff)
        limits(O)   -- a sobra da mola também não pode dobrar joelho e cotovelo para o lado errado
        A.on = true
        return O
    end
end
-- ===== FIM ANIMAÇÕES PRO =====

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
    elseif mode == "perch" then name = "perch"
    elseif FF.on and mode == "none" then name = "fail"
    elseif REL.on and mode == "none" and AIR.landT <= 0 then name = "release"
    elseif mode == "swing" and anchor then name, aimAt = "swing", swingA
    elseif mode == "zip" and zipTarget then name, aimAt = "zip", zipTarget
    elseif mode == "climb" then name = CLM.mant and "mantle" or ((CLM.runK > 0.5) and "wallrun" or "climb")
    elseif airZipT > 0 then name = "airzip"
    elseif diving then name = "dive"
    elseif AIR.landT > 0 then name = "land"
    elseif AIR.poseT > 0 and AIR.inAir then name = "air"
    elseif CLG.e.k > 0.03 then name = "edge" end
    poseName = name or (trickT > 0 and "trick" or "-")
    local P = PULL.an.build(name, hrp, aimAt)
    if P then
        poseName = "pro: " .. (name or (next(P) and "corrida/ar" or "-"))
    else
        P = PULL.gaPick(name, hrp)
        if P then poseName = "jogo: " .. PULL.gaName else P = name and buildPose(name, hrp, aimAt) or {} end
    end
    -- o vento sacode braços e pernas em alta velocidade
    if windK > 0.25 then
        local f = 0.07 * windK
        local i = 0
        for key, off in pairs(P) do
            i = i + (1)
            P[key] = off + V(math.sin(t * 38 + i * 1.7) * f, 0, math.cos(t * 43 + i * 2.3) * f)
        end
    end
    -- truque: pirueta no ar (flip ou roll); nas animações pro o truque já vem pronto
    if trickT > 0 and not PULL.an.on then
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
local TEST_SEQ = { "swing", "pull", "pullg", "release", "fail", "zip", "dive", "airzip", "climb", "cling", "edge", "wallrun", "mantle", "trick", "fall", "land" }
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
        elseif tr.IsPlaying and tr.Looped then
            -- segurando ferramenta (lanterna, arma...): em loop e prioridade alta; guarda à parte e sempre devolve
            dbg.mutedHold = dbg.mutedHold or {}
            local w = tr.WeightTarget
            dbg.mutedHold[tr] = { w = w > 0 and w or 1, s = tr.Speed }
        end
    end)
    pcall(function() tr:Stop(0) end)
end

function dbg.unmute()
    local hold = dbg.mutedHold
    dbg.mutedHold = nil
    if hold then
        for tr, info in pairs(hold) do
            pcall(function() if tr.Parent ~= nil and not tr.IsPlaying then tr:Play(0.15, info.w, info.s) end end)
        end
    end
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
    if not active and (dbg.muted or dbg.mutedHold) then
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
                if PULL.an.on or (key == "RT" and (trickT > 0 or (PULL.gaOn and (j.cur - tgt).Magnitude > 1.5))) then j.cur = tgt else j.cur = j.cur:Lerp(tgt, k) end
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
    local gold = ACRO.last:find("perfeito") or ACRO.last:find("Point launch")
    if gold ~= ACRO.gold then
        ACRO.gold = gold
        acroLbl.TextColor3 = gold and Color3.fromRGB(255, 214, 90) or Color3.new(1, 1, 1)
    end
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
-- câmera depois de tudo: inclina nas curvas da teia e treme nos impactos; e o vento que cresce com a velocidade
function SND.camStep(dt)
    local cam = Workspace.CurrentCamera
    local _, hrp = refs()
    if not (CFG.Juice and UI.on) or not hrp then
        if SND.wind then SND.wind.Volume = 0 end
        return
    end
    local v = hrp.AssemblyLinearVelocity
    local rollT = 0
    if mode == "swing" then
        local side = v:Dot(cam.CFrame.RightVector)
        rollT = -(PULL.turn or 0) * 0.11 - math.clamp(side / 160, -1, 1) * 0.05
    elseif mode == "climb" and CLM.runK > 0.5 then
        rollT = -math.clamp(v:Dot(cam.CFrame.RightVector) / 120, -1, 1) * 0.06
    end
    rollT = rollT * CFG.CamRoll
    SND.roll = SND.roll + (rollT - SND.roll) * math.min(dt * 5, 1)
    SND.shake = SND.shake * math.exp(-dt * 8)
    local sk = SND.shake
    local sx, sy = 0, 0
    if sk > 0.003 then
        local t = os.clock()
        sx = (math.sin(t * 61) + math.sin(t * 37.3)) * 0.012 * sk
        sy = (math.sin(t * 53.7) + math.sin(t * 29.1)) * 0.012 * sk
    end
    local cf = cam.CFrame
    -- câmera própria do jogo que não refaz o CFrame todo quadro: tira o giro do quadro anterior antes de pôr o novo
    if SND.camLast and SND.camApplied and (cf.Position - SND.camLast.Position).Magnitude < 1e-4
        and cf.LookVector:Dot(SND.camLast.LookVector) > 0.999999 and cf.UpVector:Dot(SND.camLast.UpVector) > 0.999999 then
        cf = cf * SND.camApplied:Inverse()
    end
    if math.abs(SND.roll) > 1e-4 or sk > 0.003 then
        local ap = CFrame.Angles(sx, sy, SND.roll)
        cam.CFrame = cf * ap
        SND.camApplied, SND.camLast = ap, cam.CFrame
    elseif SND.camApplied then
        cam.CFrame = cf
        SND.camApplied, SND.camLast = nil, nil
    end
    -- vento
    if CFG.WindSound then
        if not SND.wind then
            local id = SND.getFx("wind")
            if id then
                local w = Instance.new("Sound")
                w.SoundId = id
                w.Looped = true
                w.Volume = 0
                w.Parent = game:GetService("SoundService")
                w:Play()
                SND.wind = w
            end
        end
        if SND.wind then
            local k = math.clamp((v.Magnitude - 50) / 170, 0, 1) ^ 1.3
            if mode == "none" and not AIR.inAir then k = k * 0.3 end
            SND.windK = (SND.windK or 0) + (k - (SND.windK or 0)) * math.min(dt * 4, 1)
            SND.wind.Volume = CFG.WindVolume * SND.windK
            SND.wind.PlaybackSpeed = 0.75 + 0.6 * SND.windK
        end
    elseif SND.wind then
        SND.wind.Volume = 0
    end
end
local function renderTick(dt)
    if UI.on then
        local okW, errW = pcall(windStep, dt)
        if not okW then dbg.err = "vento: " .. tostring(errW) end
    end
    local okA, errA = pcall(acroStep, dt)
    if not okA then dbg.err = "acro: " .. tostring(errA) end
    local ok, err = pcall(animStep, dt)
    if not ok then dbg.err = tostring(err) end
    local okP, errP = pcall(PULL.pch.step, dt)
    if not okP then dbg.err = "pontos: " .. tostring(errP) end
    local okC, errC = pcall(SND.camStep, dt)
    if not okC then dbg.err = "câmera: " .. tostring(errC) end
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
    -- Shift / R2: no chão corre, no ar balança (encadeia enquanto segurar), na parede corre por ela; soltar larga a teia
    A.swing = { label = "Balançar / correr", key = CFG.SwingKey, pad = GP.ButtonR2, hold = true,
        down = function()
            swingHeld, sprintHeld = true, true
            -- apertou no ar (ou no ponto) = quer balançar; apertou no chão = só correr (a teia não sai sozinha no pulo)
            PULL.intent = (mode == "perch") or (mode ~= "climb" and mode ~= "zip" and inAir())
            if mode == "perch" then PULL.pch.exit() startSwing() return end
            if mode ~= "climb" and mode ~= "zip" and inAir() then startSwing() end
        end,
        up = function()
            swingHeld, sprintHeld = false, false
            PULL.intent = false
            if mode == "swing" then stopSwing("release") end
        end }
    -- Espaço / A: só para mostrar no painel; quem faz é o pedido de pulo (PULL.onJump)
    A.airzip = { label = "Pular / web zip", showKey = Enum.KeyCode.Space, showPad = GP.ButtonA, down = function() airZip() end, ok = inAir }
    -- no controle é L2 + R2, como no jogo (L2 sozinho só mira); quem trata é a entrada do controle logo abaixo
    A.zip = { label = "Zip to point", key = CFG.ZipKey, showPad = GP.ButtonL2, padText = "L2+R2", hold = true,
        down = function() qHeld = true startZip() end,
        up = function() qHeld = false end }
    A.dive = { label = "Mergulho", key = CFG.DiveKey, pad = GP.ButtonL3,
        down = function()
            if mode == "perch" then
                local _, hrp = refs()
                PULL.pch.exit()
                if hrp then hrp.AssemblyLinearVelocity = flatLook() * 32 + V(0, 14, 0) end
                diveHold, diveT = true, CFG.DiveTime
                return
            end
            diveHold = not diveHold if diveHold then wallDive() end
        end,
        toggle = function() return diveHold end }
    -- só no celular (no PC e no controle correr é segurar Shift / R2)
    A.sprint = { label = "Correr",
        down = function() sprintToggle = not sprintToggle end,
        toggle = function() return sprintToggle end }
    -- a escalada fica sempre ligada, como no jogo; desligar só pelo controle (seta para cima) ou pelo botão do celular
    A.wall = { label = "Parede", pad = GP.DPadUp,
        down = function(src)
            climbOn = not climbOn
            if not climbOn then stopClimb(false, src == "pad" and "controle" or "botão") end
        end,
        toggle = function() return climbOn end }
    A.master = { label = "Spider", key = CFG.MasterKey, pad = GP.DPadDown, down = function() UI.setOn(not UI.on) end,
        toggle = function() return UI.on end }
    A.test = { label = "Testar poses", down = function() runPoseTest() end }
    UI.order = { "swing", "airzip", "zip", "dive", "sprint", "wall", "master" }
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
    if mode == "swing" then stopSwing("drop") elseif mode == "zip" then stopZip() elseif mode == "climb" then stopClimb(false, "desligado")
    elseif mode == "perch" then PULL.pch.exit() end
    PULL.pch.hide()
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
    SND.fovBase, SND.fovK, SND.shake, SND.roll = nil, 0, 0, 0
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

-- controle como no Spider-Man Remastered: L2 segurado mira; com o L2 segurado, R2 vai para o ponto (zip to point).
-- Apertar L2 enquanto o R2 já está segurado (balançando) também vai para o ponto.
PULL.l2 = false
function PULL.padZip()
    if not UI.on then return end
    if UI.down.swing == "pad" then UI.finish("swing") end
    PULL.padZipping = true
    qHeld = true
    UI.press("zip")
    pcall(startZip)
    keyInfo = "controle L2+R2: zip to point"
end
table.insert(conns, UIS.InputBegan:Connect(function(i)
    if not alive then return end
    if i.KeyCode == Enum.KeyCode.ButtonL2 then
        PULL.l2 = true
        if UI.down.swing == "pad" then PULL.padZip() end
    end
end))
table.insert(conns, UIS.InputEnded:Connect(function(i)
    if i.KeyCode == Enum.KeyCode.ButtonL2 then
        PULL.l2 = false
    elseif i.KeyCode == Enum.KeyCode.ButtonR2 and PULL.padZipping then
        PULL.padZipping = false
        qHeld = false
        UI.release("zip")
    end
end))
table.insert(conns, UIS.InputBegan:Connect(function(i, gp)
    if not alive then return end
    local k = i.KeyCode
    local id, src = UI.byKey[k], "key"
    if not id and i.UserInputType.Name:find("Gamepad") then id, src = UI.byPad[k], "pad" end
    -- R2 com o L2 segurado: é o zip to point, não o balanço
    if k == Enum.KeyCode.ButtonR2 and PULL.l2 then
        if not (gp and UIS:GetFocusedTextBox()) then PULL.padZip() end
        return
    end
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
        -- toque rápido na tela só solta teia no ar (no chão era fácil soltar sem querer ao mexer a câmera)
        if tp and alive and UI.on and CFG.TapWeb and (AIR.inAir or mode == "swing") and os.clock() - tp.t < 0.28 and (i.Position - tp.pos).Magnitude < 14 then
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
-- controle conectado ou desconectado no meio do jogo:
-- 1) solta o que estava "segurado" pelo controle (alguns controles mandam o gatilho apertado ao conectar)
-- 2) o Roblox passa o movimento para o controle assim que ele conecta e o teclado para de andar até você
--    soltar e apertar de novo; se você estava no teclado, devolve o movimento para o teclado na hora
function PULL.padChanged(connected)
    for id, src in pairs(UI.down) do
        if src == "pad" then UI.finish(id) end
    end
    if not connected then return end
    task.delay(0.15, function()
        if not alive then return end
        local t = UIS:GetLastInputType()
        if t == Enum.UserInputType.Keyboard or t.Name:find("Mouse") then
            pcall(function()
                PULL.stick()   -- carrega o ControlModule do jogador se ainda não carregou
                local ctl = PULL.controls
                if not ctl then return end
                local mod = ctl:SelectComputerMovementModule()
                if mod then ctl:SwitchToController(mod) end
            end)
            keyInfo = "controle conectado: movimento continua no teclado"
        end
    end)
end
table.insert(conns, UIS.GamepadConnected:Connect(function() PULL.padChanged(true) end))
table.insert(conns, UIS.GamepadDisconnected:Connect(function() PULL.padChanged(false) end))
-- e na primeira vez que o controle é usado de verdade, o próprio Roblox já troca para ele (não precisa fazer nada)
-- teclado e controle: cada aperto do Espaço / A é um pulo (segurar não repete; digitando no chat não conta)
table.insert(conns, UIS.InputBegan:Connect(function(i)
    if i.KeyCode ~= Enum.KeyCode.Space and i.KeyCode ~= Enum.KeyCode.ButtonA then return end
    if UIS:GetFocusedTextBox() then return end
    local ok, err = pcall(PULL.jumpAct, os.clock())
    if not ok then dbg.err = "pulo: " .. tostring(err) end
end))
table.insert(conns, UIS.JumpRequest:Connect(function()
    local ok, err = pcall(PULL.onJump)
    if not ok then dbg.err = "pulo: " .. tostring(err) end
end))
table.insert(conns, LP.CharacterAdded:Connect(function(c)
    clearWeb()
    mode, diving, diveT, REL.on, IMP.t = "none", false, 0, false, 0
    dbg.muted, dbg.mutedHold = nil, nil
    task.spawn(function()
        local h = c:WaitForChild("Humanoid")
        c:WaitForChild("HumanoidRootPart")
        task.wait(0.6)
        if alive then
            baseWalk = (h.WalkSpeed > 0) and h.WalkSpeed or 16
            bindJoints(c)
        end
    end)
end))
do
    local _, _, h = refs()
    baseWalk = (h and h.WalkSpeed > 0) and h.WalkSpeed or 16
    baseFov = Workspace.CurrentCamera.FieldOfView
end

-- ===== botões na tela =====
local gui = Instance.new("ScreenGui")
SND.gui = gui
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
    local PADTXT = { ButtonR2 = "R2", ButtonL2 = "L2", ButtonX = "X", ButtonB = "B", ButtonY = "Y", ButtonA = "A", ButtonL3 = "L3", DPadUp = "Cima", DPadDown = "Baixo" }
    local ROW_H, ROW_W, CAP, GAP = 40, 244, 32, 6

    local function tw(o, t, props, style, dir)
        local tr = TS:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
        tr:Play()
        return tr
    end
    local function keyText(kc)
        if kc == Enum.KeyCode.LeftShift or kc == Enum.KeyCode.RightShift then return "SHIFT" end
        if kc == Enum.KeyCode.Space then return "ESPAÇO" end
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
            local kk, pp = a.key or a.showKey, a.pad or a.showPad
            r.row.Visible = not ((m == "pad" and not pp) or (m ~= "pad" and not kk))
            if m == "pad" then
                local img
                if pp and not a.padText then pcall(function() img = UIS:GetImageForKeyCode(pp) end) end
                r.capW = CAP
                r.cap.Size = UDim2.fromOffset(CAP, CAP)
                r.cr.CornerRadius = UDim.new(0.5, 0)
                if img and img ~= "" then
                    r.img.Image = img
                    r.img.Visible, r.txt.Visible, r.useImg = true, false, true
                else
                    r.img.Visible, r.txt.Visible, r.useImg = false, true, false
                    r.txt.Text = a.padText or (pp and (PADTXT[pp.Name] or pp.Name) or "")
                    if a.padText then
                        r.capW = CAP + 30
                        r.cap.Size = UDim2.fromOffset(r.capW, CAP)
                        r.cr.CornerRadius = UDim.new(0, 9)
                    end
                end
            else
                local t = kk and keyText(kk) or ""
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

-- SKINS: trocam a aparência só na SUA tela
do
    local S = { cur = nil, gen = 0, made = {}, undo = {} }

    local function aviso(txt)
        print("[Spider] " .. txt)
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Skin", Text = txt, Duration = 3 })
        end)
    end

    function S.reset()
        S.gen = S.gen + 1
        S.cur = nil
        for _, f in ipairs(S.undo) do pcall(f) end
        for _, o in ipairs(S.made) do pcall(function() o:Destroy() end) end
        S.undo, S.made = {}, {}
    end

    local function load(id)
        local ok, list = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(id)) end)
        return ok and list and list[1] or nil
    end

    -- número = ID da roupa (ou da imagem); texto = arquivo PNG na pasta workspace do executor
    local function template(v, prop)
        if type(v) == "string" then
            local ok, a = pcall(function() return getcustomasset(v) end)
            return ok and a or nil
        end
        if not v or v == 0 then return nil end
        local o = load(v)
        local t = nil
        if o then
            pcall(function() t = o[prop] end)
            o:Destroy()
        end
        return t or ("rbxassetid://" .. v)
    end

    local function cloth(char, class, prop, value)
        if not value then return end
        local o = char:FindFirstChildOfClass(class)
        if o then
            local old = o[prop]
            S.undo[#S.undo + 1] = function() o[prop] = old end
            o[prop] = value
        else
            o = Instance.new(class)
            o[prop] = value
            o.Parent = char
            S.made[#S.made + 1] = o
        end
    end

    -- no cliente o AddAccessory não cria a solda, então solda na mão pelo nome do Attachment
    local function wear(char, acc)
        local handle = acc:FindFirstChild("Handle")
        if not handle then return false end
        local mine = handle:FindFirstChildOfClass("Attachment")
        local part, other = char:FindFirstChild("Head"), nil
        if mine then
            for _, d in ipairs(char:GetDescendants()) do
                if d:IsA("Attachment") and d.Name == mine.Name and d.Parent:IsA("BasePart") and d.Parent.Parent == char then
                    part, other = d.Parent, d
                    break
                end
            end
        end
        if not part then return false end
        handle.Anchored, handle.CanCollide, handle.Massless = false, false, true
        local w = Instance.new("Weld")
        w.Name = "AccessoryWeld"
        w.Part0, w.Part1 = part, handle
        w.C0 = other and other.CFrame or CFrame.new()
        w.C1 = mine and mine.CFrame or CFrame.new()
        w.Parent = handle
        acc.Parent = char
        S.made[#S.made + 1] = acc
        return true
    end

    -- cabeça vendida como pacote: acha a peça dentro dele (MeshPart nova ou malha da cabeça clássica)
    local function bundleHead(id, asset)
        local ok, info = true, { Items = { { Type = "Asset", Id = asset } } }
        -- sem o ID direto da cabeça, pergunta ao Roblox o que tem no pacote
        if not asset then ok, info = pcall(function() return game:GetService("AssetService"):GetBundleDetailsAsync(id) end) end
        if not ok or not info then
            print("[Spider] pacote " .. id .. ": não abriu (" .. tostring(info) .. ")")
            return nil
        end
        local sobra = nil
        for _, item in ipairs(info.Items or {}) do
            if item.Type == "Asset" then
                local o = load(item.Id)
                if o then
                    local todos = o:GetDescendants()
                    table.insert(todos, 1, o)
                    local classes = ""
                    for _, d in ipairs(todos) do
                        classes = classes .. d.ClassName .. " "
                        -- a cabeça de verdade tem prioridade sobre qualquer outra peça do pacote
                        if d:IsA("MeshPart") and (d.Name == "Head" or d:FindFirstChild("NeckRigAttachment")) then return d end
                        if d:IsA("SpecialMesh") then sobra = d end
                        if d:IsA("MeshPart") and not sobra then sobra = d end
                    end
                    print("[Spider] pacote " .. id .. ", item " .. item.Id .. ": " .. classes:sub(1, 150))
                else
                    print("[Spider] pacote " .. id .. ", item " .. item.Id .. ": não carregou")
                end
            end
        end
        return sobra
    end

    local function hideHead(head)
        local function esconder(o)
            local old = o.Transparency
            S.undo[#S.undo + 1] = function() o.Transparency = old end
            o.Transparency = 1
        end
        esconder(head)
        for _, d in ipairs(head:GetChildren()) do
            if d:IsA("Decal") then esconder(d) end
        end
    end

    -- esconde a sua cabeça e solda a nova no lugar (dentro de um Accessory, para as poses não mexerem nela)
    local function wearHead(char, mesh)
        local head = char:FindFirstChild("Head")
        if not head then return end
        hideHead(head)
        -- cabeça clássica vem só como malha: cria uma peça do tamanho da sua para vestir a malha
        if mesh:IsA("SpecialMesh") then
            local part = Instance.new("Part")
            part.Size = head.Size
            mesh.Parent = part
            mesh = part
        end
        local a0 = head:FindFirstChild("NeckRigAttachment")
        local a1 = mesh:FindFirstChild("NeckRigAttachment")
        for _, d in ipairs(mesh:GetDescendants()) do
            if d:IsA("JointInstance") or d:IsA("WeldConstraint") then d:Destroy() end
        end
        mesh.Name = "Handle"
        mesh.Anchored, mesh.CanCollide, mesh.Massless = false, false, true
        local acc = Instance.new("Accessory")
        acc.Name = "SkinHead"
        mesh.Parent = acc
        local w = Instance.new("Weld")
        w.Name = "AccessoryWeld"
        w.Part0, w.Part1 = head, mesh
        if a0 and a1 then w.C0, w.C1 = a0.CFrame, a1.CFrame end
        w.Parent = mesh
        acc.Parent = char
        S.made[#S.made + 1] = acc
    end

    function S.apply(skin)
        S.reset()
        S.cur = skin
        local gen = S.gen
        task.spawn(function()
            local char = LP.Character
            if not char then return end
            local shirt = template(skin.shirt, "ShirtTemplate")
            local pants = template(skin.pants, "PantsTemplate")
            local accs = {}
            local function pegar(id)
                local o = load(id)
                if o and o:IsA("Accessory") then accs[#accs + 1] = o end
            end
            for _, id in ipairs(skin.acc or {}) do pegar(id) end
            local head = nil
            if skin.headAsset then head = bundleHead(skin.headBundle, skin.headAsset) end
            if not head and skin.headBundle then head = bundleHead(skin.headBundle) end
            if not head and skin.mask then pegar(skin.mask) end
            -- outra skin foi escolhida enquanto carregava
            if gen ~= S.gen or char ~= LP.Character or not alive then return end
            if not shirt and not pants and #accs == 0 and not head then
                S.cur = nil
                aviso(skin.name .. ": sem ID, preencha em CFG.Skins")
                return
            end
            if skin.hideAcc and #accs > 0 then
                for _, a in ipairs(char:GetChildren()) do
                    local h = a:IsA("Accessory") and a:FindFirstChild("Handle")
                    if h then
                        local old = h.Transparency
                        S.undo[#S.undo + 1] = function() h.Transparency = old end
                        h.Transparency = 1
                    end
                end
            end
            cloth(char, "Shirt", "ShirtTemplate", shirt)
            cloth(char, "Pants", "PantsTemplate", pants)
            for _, a in ipairs(accs) do wear(char, a) end
            if head then wearHead(char, head) end
            -- traje com máscara própria: sua cabeça fica escondida para não vazar por dentro dela
            local mine = char:FindFirstChild("Head")
            if skin.hideHead and not head and #accs > 0 and mine then hideHead(mine) end
            if skin.headBundle and not head then print("[Spider] cabeça do pacote não carregou, usando a máscara") end
            aviso(skin.name)
        end)
    end

    -- mesma skin de novo = volta ao normal
    function S.toggle(skin)
        if S.cur == skin then S.reset() aviso("normal") else S.apply(skin) end
    end

    table.insert(conns, UIS.InputBegan:Connect(function(i)
        if not alive or UIS:GetFocusedTextBox() then return end
        for _, skin in ipairs(CFG.Skins) do
            if i.KeyCode == skin.key then S.toggle(skin) return end
        end
    end))

    table.insert(conns, LP.CharacterAdded:Connect(function(c)
        local skin = S.cur
        S.made, S.undo = {}, {}
        if not skin then return end
        c:WaitForChild("Humanoid")
        task.wait(1)
        if alive and S.cur == skin then S.apply(skin) end
    end))

    -- celular não tem F2: um botão passa pelas skins
    if UIS.TouchEnabled then
        local n = 0
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 64, 0, 32)
        b.Position = UDim2.new(1, -74, 0, 60)
        b.BackgroundColor3 = Color3.fromRGB(160, 30, 40)
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.TextSize = 14
        b.Text = "Skin"
        b.Parent = gui
        table.insert(conns, b.Activated:Connect(function()
            n = (n + 1) % (#CFG.Skins + 1)
            if n == 0 then S.reset() aviso("normal") else S.apply(CFG.Skins[n]) end
        end))
    end

    dbg.skinReset = S.reset
end

_G.SPIDER_UNLOAD = function()
    alive = false
    if dbg.skinReset then dbg.skinReset() end
    dbg.hold = false
    stopSwing("drop") stopZip() stopClimb(false) clearWeb()
    if PULL.pch then pcall(PULL.pch.exit) end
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
    if SND.wind then pcall(function() SND.wind:Destroy() end) end
    if PULL.lockKeys and PULL.lockKeysOld then pcall(function() PULL.lockKeys.Value = PULL.lockKeysOld end) end
    pcall(function() gui:Destroy() end)
    pcall(function() fx:Destroy() end)
    _G.SPIDER_UNLOAD = nil
end

task.delay(3, function()
    local txt = dumpChar()
    print("[Spider] " .. txt)
    local n = 0
    for _ in pairs(joints) do n = n + (1) end
    if n == 0 and setclipboard then pcall(setclipboard, txt) print("[Spider] nenhuma junta achada: o relatório do personagem foi copiado para a área de transferência") end
    pcall(function()
        if writefile then
            if makefolder and isfolder and not isfolder("GameDump") then makefolder("GameDump") end
            writefile("GameDump/spider_char.txt", txt)
        end
    end)
end)
pcall(SND.fxFetch)
-- o Shift é o balanço, mas o "Shift Lock" do Roblox usa a mesma tecla e travaria/destravaria a câmera a cada teia.
-- Enquanto o script roda, o Shift Lock passa para o Ctrl; ao descarregar volta para o Shift.
task.spawn(function()
    pcall(function()
        local ps = LP:WaitForChild("PlayerScripts", 5)
        local pm = ps and ps:WaitForChild("PlayerModule", 5)
        local cm = pm and pm:WaitForChild("CameraModule", 5)
        local ml = cm and cm:WaitForChild("MouseLockController", 5)
        local bk = ml and ml:WaitForChild("BoundKeys", 5)
        if alive and bk and bk:IsA("StringValue") and bk.Value:find("Shift") then
            PULL.lockKeys, PULL.lockKeysOld = bk, bk.Value
            bk.Value = "LeftControl,RightControl"
        end
    end)
end)
print("[Spider] pronto: Shift balançar/correr | Espaço pular/web zip/swing jump | C zip to point | X mergulho | WASD/câmera viram | Z liga/desliga tudo | End sair")
