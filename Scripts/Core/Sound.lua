-- Sound.lua - The console's sound controller (common to all cartridges)
--
-- AudioChip0 channels:
--   0      music (PlayLoop), with fades on changing track and each track's position
--          kept: on returning from a fight, the place's music goes on where it was.
--   1..N   effects, spread over the free channels (if none is free, the oldest).
--
-- Effects:
--   Sound:Play("hit")   plays now.
--   Sound:Seq("hit")    to the queue: they play one after another (SEQ_GAP s). For combat,
--                       where a turn resolves several actions in the same tick.
--   Sound:Jingle("x")   to the queue, and lowers the music while it plays (victory, level up...).
-- Music: Sound:Update(dt, track) each tick, with the name of the sample due (or nil = silence).
--   GameController picks the track (SelectMusic) with Sound:Track / Sound:ZoneTrack, which read
--   the "sound" table of the cartridge manifest (Sound:SetCart).
--
-- The samples are imported by hand in the game (tools/build_audio.py prepares them in the
-- Import folder). If a sample, or the AudioChip, is missing, it just does not play: it never errors.
-- Master volume: Sound:CycleVolume() (Start) through VOLUME_STEPS; saved in FlashMemory0.

local Sound = {}

local MUSIC_CH = 0
local SEQ_GAP = 0.22        -- seconds between queued effects
local FADE_OUT = 0.6        -- fade seconds on changing track
local FADE_IN = 0.8
local MUSIC_VOL = 55        -- base music volume (0-100), below the effects
local DUCK_VOL = 0.3        -- the music drops to this factor while a jingle plays
local VOLUME_STEPS = {100, 70, 40, 0}

-- Folders where a sample can be in the gadget (the game imports into the root;
-- if the user moves them into a folder, they are found too)
local FOLDERS = {"", "Audio/", "Audio/Sfx/", "Audio/Music/", "Sound/", "Sounds/", "Music/"}

-- Console effects: logical name -> sample and volume (0-100). Low on purpose:
-- they are simple (tools/make_simple_sfx.py) and must not drown the music.
Sound.sfx = {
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

local chip = nil            -- AudioChip0 (nil: no audio)
local channels = 0
local samples = {}          -- cache name -> sample (false = missing)
local sfxStarted = {}       -- channel -> moment its effect started (to steal the oldest)
local lastPlay = {}         -- logical name -> moment of the last time (do not repeat in the same tick)
local queue = {}            -- Seq/Jingle queue: {name, duck}
local queueTimer = 0
local clock = 0
local duckTimer = 0         -- > 0: music ducked (jingle)

local music = {
    current = nil,          -- sample playing on the music channel
    target = nil,           -- the one that should be playing
    level = 0,              -- 0-1, current fade
    positions = {},         -- sample -> second it was at (to resume it)
    lastVol = -1
}

Sound.level = 100           -- master volume (VOLUME_STEPS)
Sound.musicLevel = 100      -- music volume, 0-100 (console settings), on top of the master
Sound.muted = false         -- silence (Switch0); does not change the saved volume

local Call   -- declared here and defined further down (SetMuted and CycleVolume use it)

-- Effective volume (0-100): 0 if muted
function Sound:Volume()
    return self.muted and 0 or self.level
end

-- Free master volume (Slider0), 0-100
function Sound:SetLevel(n)
    n = math.max(0, math.min(100, math.floor(n + 0.5)))
    if n == self.level then return false end
    self.level = n
    music.lastVol = -1
    return true
end

-- Music volume (console settings), 0-100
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
Sound.cart = nil            -- "sound" table of the cartridge manifest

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

-- ROM sample by its name (in the root or in one of FOLDERS); nil if missing
function Sound:Sample(name)
    if not name then return nil end
    local s = samples[name]
    if s ~= nil then return s or nil end
    s = false
    local ok, list = pcall(function() return gdt.ROM.User.AudioSamples end)
    if ok and list then
        -- With extension ("SfxHit.ogg") and, just in case, without it ("SfxHit")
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

-- Effects channel: a free one or, otherwise, the one that has been playing longest
local function FreeChannel()
    local best, bestTime = nil, math.huge
    for ch = 1, channels - 1 do
        if not Call("IsPlaying", ch) then return ch end
        local t = sfxStarted[ch] or 0
        if t < bestTime then best, bestTime = ch, t end
    end
    return best
end

-- Plays an effect now. Returns the sample's duration (or 0)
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

-- To the queue: plays when the ones ahead have finished (SEQ_GAP between them)
function Sound:Seq(name)
    table.insert(queue, {name = name})
end

-- To the queue, lowering the music while it plays
function Sound:Jingle(name)
    table.insert(queue, {name = name, duck = true})
end

-- Empties the queue (on changing cartridge or restarting)
function Sound:ClearQueue()
    queue = {}
    queueTimer = 0
end

---------------------------------------------------------------------------
-- MUSIC

-- "sound" table of the cartridge manifest (or nil): {music = {title=, battle=, ...,
-- places = {place = sample}, backgrounds = {background = sample}, default = sample}}
function Sound:SetCart(cartSound)
    self.cart = cartSound
    self:ClearQueue()
end

-- Track of a situation (title, battle, boss, shop, gameover...) of the cartridge
function Sound:Track(key)
    local m = self.cart and self.cart.music
    return m and m[key] or nil
end

-- Track of a map place or, if it has none, the one of its phase background; otherwise, the default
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

-- Tracks that always start from the beginning (the others go on where they were)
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
    -- A missing sample counts as silence
    if target and not Sound:Sample(target) then target = nil end
    music.target = target

    if music.current ~= target then
        -- Fade out of the one playing and, when done, the new one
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

-- Forgets where each track was (new game, another cartridge)
function Sound:ResetMusic()
    music.positions = {}
end

---------------------------------------------------------------------------

-- Each tick: effect queue, jingle ducking and music (target: sample or nil)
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
            queueTimer = len   -- the next in the queue, when the jingle ends
        elseif len > 0 then
            queueTimer = SEQ_GAP
        end
    end

    UpdateMusic(dt, target)
end

-- Master volume: next step of VOLUME_STEPS. Returns the new one (0-100)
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

-- Volume saved in the console's memory (next to the language)
function Sound:Load(mem)
    if not mem then return end
    local ok, data = pcall(function() return mem:Load() end)
    if ok and type(data) == "table" and type(data.volume) == "number" then
        local v = math.max(0, math.min(100, math.floor(data.volume + 0.5)))
        -- Almost silent (a misread slider or Start at 0): at power on it goes back to 100.
        -- To silence the console there is the mute switch.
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
