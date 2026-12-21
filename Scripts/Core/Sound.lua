-- Sound.lua - Controlador de sonido de la consola (comun a todos los cartuchos)
--
-- Canales del AudioChip0:
--   0      musica (PlayLoop), con fundidos al cambiar de pista y la posicion de cada pista
--          guardada: al volver de un combate, la musica del lugar sigue donde iba.
--   1..N   efectos, repartidos entre los canales libres (si no hay ninguno, el mas antiguo).
--
-- Efectos:
--   Sound:Play("hit")   suena ya.
--   Sound:Seq("hit")    a la cola: suenan uno detras de otro (SEQ_GAP s). Para el combate,
--                       donde un turno resuelve varias acciones en el mismo tick.
--   Sound:Jingle("x")   a la cola, y baja la musica mientras suena (victoria, subida de nivel...).
-- Musica: Sound:Update(dt, pista) en cada tick, con el nombre del sample que toca (o nil = silencio).
--   La pista la elige GameController (SelectMusic) con Sound:Track / Sound:ZoneTrack, que leen
--   la tabla "sound" del manifiesto del cartucho (Sound:SetCart).
--
-- Los samples se importan a mano en el juego (tools/build_audio.py los prepara en la carpeta
-- Import). Si falta un sample, o el AudioChip, no suena y ya: nunca da error.
-- Volumen general: Sound:CycleVolume() (Start) entre VOLUME_STEPS; se guarda en FlashMemory0.

local Sound = {}

local MUSIC_CH = 0
local SEQ_GAP = 0.22        -- segundos entre efectos de la cola
local FADE_OUT = 0.6        -- segundos de fundido al cambiar de pista
local FADE_IN = 0.8
local MUSIC_VOL = 55        -- volumen base de la musica (0-100), por debajo de los efectos
local DUCK_VOL = 0.3        -- la musica baja a este factor mientras suena un jingle
local VOLUME_STEPS = {100, 70, 40, 0}

-- Carpetas donde puede estar un sample en el gadget (el juego importa en la raiz;
-- si el usuario los mueve a una carpeta, tambien se encuentran)
local FOLDERS = {"", "Audio/", "Audio/Sfx/", "Audio/Music/", "Sound/", "Sounds/", "Music/"}

-- Efectos de la consola: nombre logico -> sample y volumen (0-100). Bajos a proposito:
-- son simples (tools/make_simple_sfx.py) y no deben tapar la musica.
Sound.sfx = {
    move = {"SfxMove.ogg", 25},
    confirm = {"SfxConfirm.ogg", 30},
    back = {"SfxBack.ogg", 30},
    error = {"SfxError.ogg", 30},
    hit = {"SfxHit.ogg", 45},
    hurt = {"SfxHurt.ogg", 45},
    crit = {"SfxCrit.ogg", 50},
    miss = {"SfxMiss.ogg", 35},
    flee = {"SfxFlee.ogg", 40},
    guard = {"SfxGuard.ogg", 40},
    enemyDie = {"SfxEnemyDie.ogg", 45},
    defeat = {"SfxDefeat.ogg", 50},
    debuff = {"SfxDebuff.ogg", 40},
    eat = {"SfxEat.ogg", 40},
    potion = {"SfxPotion.ogg", 40},
    equip = {"SfxEquip.ogg", 35},
    item = {"SfxItem.ogg", 40},
    levelUp = {"SfxLevelUp.ogg", 50},
    coin = {"SfxCoin.ogg", 35},
    upgrade = {"SfxUpgrade.ogg", 40},
    discover = {"SfxDiscover.ogg", 40},
    door = {"SfxDoor.ogg", 35},
    rest = {"SfxRest.ogg", 45},
    map = {"SfxMap.ogg", 30},
    cartIn = {"SfxCartIn.ogg", 35},
    cartOut = {"SfxCartOut.ogg", 35},
    craft = {"SfxCraft.ogg", 40},
    victory = {"SfxVictory.ogg", 50},
    chapter = {"SfxChapter.ogg", 50},
    start = {"SfxStart.ogg", 45},
    boot = {"SfxBoot.ogg", 100},
    -- Skills: "skill_" .. efecto visual (Utils:SpawnSkillVfx)
    skill_slash = {"SfxSlash.ogg", 45},
    skill_stab = {"SfxStab.ogg", 45},
    skill_smash = {"SfxSmash.ogg", 45},
    skill_fire = {"SfxFire.ogg", 40},
    skill_ice = {"SfxIce.ogg", 40},
    skill_bolt = {"SfxBolt.ogg", 40},
    skill_fog = {"SfxFog.ogg", 35},
    skill_aura = {"SfxAura.ogg", 40},
    skill_heal = {"SfxHeal.ogg", 40}
}

local chip = nil            -- AudioChip0 (nil: sin audio)
local channels = 0
local samples = {}          -- cache nombre -> sample (false = no esta)
local sfxStarted = {}       -- canal -> instante en que empezo su efecto (para robar el mas antiguo)
local lastPlay = {}         -- nombre logico -> instante de la ultima vez (no repetir en el mismo tick)
local queue = {}            -- cola de Seq/Jingle: {name, duck}
local queueTimer = 0
local clock = 0
local duckTimer = 0         -- > 0: musica bajada (jingle)

local music = {
    current = nil,          -- sample que suena en el canal de musica
    target = nil,           -- el que deberia sonar
    level = 0,              -- 0-1, fundido actual
    positions = {},         -- sample -> segundo por donde iba (para retomarlo)
    lastVol = -1
}

Sound.level = 100           -- volumen general (VOLUME_STEPS)
Sound.musicLevel = 100      -- volumen de la musica, 0-100 (ajustes de la consola), sobre el general
Sound.muted = false         -- silencio (Switch0); no cambia el volumen guardado

local Call   -- declarada aqui y definida mas abajo (SetMuted y CycleVolume la usan)

-- Volumen efectivo (0-100): 0 si esta muteado
function Sound:Volume()
    return self.muted and 0 or self.level
end

-- Volumen general libre (Slider0), 0-100
function Sound:SetLevel(n)
    n = math.max(0, math.min(100, math.floor(n + 0.5)))
    if n == self.level then return false end
    self.level = n
    music.lastVol = -1
    return true
end

-- Volumen de la musica (ajustes de la consola), 0-100
function Sound:SetMusicLevel(n)
    self.musicLevel = math.max(0, math.min(100, math.floor(n + 0.5)))
    music.lastVol = -1
end

function Sound:SetMuted(m)
    if m == self.muted then return end
    self.muted = m
    music.lastVol = -1
    if m then
        for ch = 1, channels - 1 do Call("Stop", ch) end
    end
end
Sound.cart = nil            -- tabla "sound" del manifiesto del cartucho

local function Chip()
    if chip == nil then
        local ok, c = pcall(function() return gdt.AudioChip0 end)
        chip = (ok and c) or false
        if chip then
            local okN, n = pcall(function() return chip.ChannelsCount end)
            channels = (okN and type(n) == "number") and n or 4
        end
    end
    return chip or nil
end

-- Sample del ROM por su nombre (en la raiz o en una de FOLDERS); nil si no esta
function Sound:Sample(name)
    if not name then return nil end
    local s = samples[name]
    if s ~= nil then return s or nil end
    s = false
    local ok, list = pcall(function() return gdt.ROM.User.AudioSamples end)
    if ok and list then
        -- Con extension ("SfxHit.ogg") y, por si acaso, sin ella ("SfxHit")
        local bare = name:gsub("%.%w+$", "")
        for _, folder in ipairs(FOLDERS) do
            for _, key in ipairs({folder .. name, folder .. bare}) do
                local okS, found = pcall(function() return list[key] end)
                if okS and found then s = found break end
            end
            if s then break end
        end
    end
    samples[name] = s
    return s or nil
end

Call = function(method, ...)
    local c = Chip()
    if not c then return nil end
    local args = {...}
    local ok, res = pcall(function() return c[method](c, table.unpack(args)) end)
    if ok then return res end
    return nil
end

-- Canal de efectos: uno libre o, si no, el que lleva mas tiempo sonando
local function FreeChannel()
    local best, bestTime = nil, math.huge
    for ch = 1, channels - 1 do
        if not Call("IsPlaying", ch) then return ch end
        local t = sfxStarted[ch] or 0
        if t < bestTime then best, bestTime = ch, t end
    end
    return best
end

-- Suena un efecto ya. Devuelve la duracion del sample (o 0)
function Sound:Play(name)
    local entry = self.sfx[name]
    if not entry or self:Volume() <= 0 or not Chip() or channels < 2 then return 0 end
    if lastPlay[name] and clock - lastPlay[name] < 0.05 then return 0 end
    local sample = self:Sample(entry[1])
    if not sample then return 0 end
    local ch = FreeChannel()
    if not ch then return 0 end
    lastPlay[name] = clock
    sfxStarted[ch] = clock
    Call("SetChannelVolume", math.floor(entry[2] * self:Volume() / 100), ch)
    Call("Play", sample, ch)
    local okL, len = pcall(function() return sample.Length end)
    return (okL and type(len) == "number") and len or 0
end

-- A la cola: suena cuando acaben de sonar los de delante (SEQ_GAP entre uno y otro)
function Sound:Seq(name)
    table.insert(queue, {name = name})
end

-- A la cola, bajando la musica mientras suena
function Sound:Jingle(name)
    table.insert(queue, {name = name, duck = true})
end

-- Vacia la cola (al cambiar de cartucho o reiniciar)
function Sound:ClearQueue()
    queue = {}
    queueTimer = 0
end

---------------------------------------------------------------------------
-- MUSICA

-- Tabla "sound" del manifiesto del cartucho (o nil): {music = {title=, battle=, ...,
-- places = {lugar = sample}, backgrounds = {fondo = sample}, default = sample}}
function Sound:SetCart(cartSound)
    self.cart = cartSound
    self:ClearQueue()
end

-- Pista de una situacion (title, battle, boss, shop, gameover...) del cartucho
function Sound:Track(key)
    local m = self.cart and self.cart.music
    return m and m[key] or nil
end

-- Pista de un lugar del mapa o, si no tiene, la del fondo de su fase; si no, la de por defecto
function Sound:ZoneTrack(place, background)
    local m = self.cart and self.cart.music
    if not m then return nil end
    return (place and m.places and m.places[place])
        or (background and m.backgrounds and m.backgrounds[background])
        or m.default
end

local function SetMusicVolume(v)
    v = math.floor(v)
    if v ~= music.lastVol then
        music.lastVol = v
        Call("SetChannelVolume", v, MUSIC_CH)
    end
end

-- Pistas que siempre empiezan desde el principio (las demas siguen por donde iban)
local RESTART = {"title", "battle", "boss", "gameover"}

local function StopMusic()
    if music.current then
        local restart = false
        for _, key in ipairs(RESTART) do
            if Sound:Track(key) == music.current then restart = true end
        end
        local t = not restart and Call("GetPlayTime", MUSIC_CH) or nil
        music.positions[music.current] = type(t) == "number" and t or nil
    end
    Call("Stop", MUSIC_CH)
    music.current = nil
end

local function StartMusic(name)
    local sample = Sound:Sample(name)
    if not sample then
        music.current = nil
        return
    end
    music.level = 0
    SetMusicVolume(0)
    Call("PlayLoop", sample, MUSIC_CH)
    local pos = music.positions[name]
    if pos and pos > 0 then
        Call("SeekPlayTime", pos, MUSIC_CH)
    end
    music.current = name
end

local function UpdateMusic(dt, target)
    -- Un sample que no esta cuenta como silencio
    if target and not Sound:Sample(target) then target = nil end
    music.target = target

    if music.current ~= target then
        -- Fundido de salida de la que suena y, al acabar, la nueva
        if music.current and music.level > 0 then
            music.level = math.max(0, music.level - dt / FADE_OUT)
        else
            StopMusic()
            if target then StartMusic(target) end
        end
    elseif music.current and music.level < 1 then
        music.level = math.min(1, music.level + dt / FADE_IN)
    end

    if music.current then
        local duck = duckTimer > 0 and DUCK_VOL or 1
        SetMusicVolume(MUSIC_VOL * music.level * duck * Sound:Volume() / 100 * Sound.musicLevel / 100)
    end
end

-- Olvida por donde iba cada pista (partida nueva, otro cartucho)
function Sound:ResetMusic()
    music.positions = {}
end

---------------------------------------------------------------------------

-- Cada tick: cola de efectos, bajada por jingle y musica (target: sample o nil)
function Sound:Update(dt, target)
    dt = dt or 0
    clock = clock + dt
    if not Chip() then return end

    if duckTimer > 0 then duckTimer = math.max(0, duckTimer - dt) end
    if queueTimer > 0 then queueTimer = queueTimer - dt end
    while queueTimer <= 0 and #queue > 0 do
        local item = table.remove(queue, 1)
        local len = self:Play(item.name)
        if item.duck and len > 0 then
            duckTimer = math.max(duckTimer, len)
            queueTimer = len   -- lo siguiente de la cola, cuando acabe el jingle
        elseif len > 0 then
            queueTimer = SEQ_GAP
        end
    end

    UpdateMusic(dt, target)
end

-- Volumen general: siguiente paso de VOLUME_STEPS. Devuelve el nuevo (0-100)
function Sound:CycleVolume()
    local nextLevel = VOLUME_STEPS[1]
    for i, v in ipairs(VOLUME_STEPS) do
        if v == self.level then
            nextLevel = VOLUME_STEPS[i % #VOLUME_STEPS + 1]
            break
        end
    end
    self.level = nextLevel
    if nextLevel == 0 then
        for ch = 1, channels - 1 do Call("Stop", ch) end
    end
    music.lastVol = -1
    return nextLevel
end

-- Volumen guardado en la memoria de la consola (junto al idioma)
function Sound:Load(mem)
    if not mem then return end
    local ok, data = pcall(function() return mem:Load() end)
    if ok and type(data) == "table" and type(data.volume) == "number" then
        local v = math.max(0, math.min(100, math.floor(data.volume + 0.5)))
        -- Casi en silencio (un slider mal leido o Start en 0): al encender vuelve a 100.
        -- Para callar la consola esta el interruptor de mute.
        if v < 10 then v = 100 end
        self.level = v
    end
    if ok and type(data) == "table" and type(data.music) == "number" then
        self.musicLevel = math.max(0, math.min(100, math.floor(data.music + 0.5)))
    end
end

function Sound:Save(mem)
    if not mem then return false end
    local ok, data = pcall(function() return mem:Load() end)
    if not ok or type(data) ~= "table" then data = {} end
    data.volume = self.level
    data.music = self.musicLevel
    local okSave, saved = pcall(function() return mem:Save(data) end)
    return okSave and saved ~= false
end

return Sound
