-- Minigames: fishing and cards (Higher or Lower), and the common dispatcher of the others
-- (Scripts/Core/TavernGames.lua: Twenty-One and darts; Loot.lua: lockpicks and loot; Bounty.lua:
-- bounty board). Logic only; drawn by Scripts/UI/MinigameUI.lua.
--
-- Opened by a {type = "minigame"} event (Chapters:HandleMinigame), which leaves in
-- gameState.minigame a table with game, npc, bet, casts and nextEvent. While it exists,
-- GameController calls Minigame:Update each tick (and the D-pad goes to Minigame:DPad).
-- When Update returns true, the minigame is over: GameController closes it and
-- the story goes on at nextEvent (which must be a decision, so it gets saved).
--
-- Fishing  {type = "minigame", game = "fishing", spot = "docks", casts = 3, nextEvent = N}
--   Fases: ready (Z lanza) > wait (pica sola) > bite (aviso) > reel (mantener Z) > result.
--   In reel, holding Z raises the box and releasing it lets it drop; while the fish is inside
--   the box, the catch bar fills; outside, it drains. Full = catch, empty = it gets away.
--   Each outing has `casts` casts (3 if not given).
--   What bites comes from the fishing spot (BD.fishing.spots, by `spot`): its fish and its junk.
--   Each fish has a random size (big ones are rare): the rarer (base speed)
--   and bigger, the faster it moves. Each species' record size goes to the fishing journal
--   (gameState.fishLog) and, with every species of a spot, the flag fish_all_<spot> is set.
-- Cards {type = "minigame", game = "cards", patron = true, bet = 5, nextEvent = N}
--   A card comes out (1-9). Up = the next one is higher, down = lower. The bet is paid
--   on guessing the first time. Each hit doubles the pot (up to CARD_MAX_WINS); a miss
--   loses it and a tie changes nothing. Z or X take the pot. The bank is a random patron's
--   purse (patron = true) or the NPC's gold (npc, Trader:GetGold); see TavernGames:Bank.
--   Without gold to cover the next pot, you take the one there is.

local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local Sound = require("/Scripts/Core/Sound.lua")
local Trader = require("/Scripts/Core/Trader.lua")
local TavernGames = require("/Scripts/Core/TavernGames.lua")
local Loot = require("/Scripts/Core/Loot.lua")
local Bounty = require("/Scripts/Core/Bounty.lua")
local Craft = require("/Scripts/Core/Craft.lua")

local Minigame = {}

-- Games from other modules: each one has Update(s, ctx), DPad(s, event) and WantsZ(s)
local MODULES = {
    twentyone = TavernGames, darts = TavernGames, dice = TavernGames,
    lockpick = Loot, loot = Loot,
    bounty = Bounty,
    craft = Craft,
}

-- true if the game exists (Chapters:HandleMinigame does not open unknown ones)
function Minigame:Knows(game)
    return game == "fishing" or game == "cards" or MODULES[game] ~= nil
end

---------------------------------------------------------------------------
-- Fishing
Minigame.BAR_H = 56        -- usable height of the fishing bar (px)
Minigame.BOX_H = 18        -- height of the green box
Minigame.FISH_H = 8        -- height of the fish (8x8 sprite)

local BOX_UP = 230         -- upward acceleration with Z held (px/s2)
local BOX_DOWN = 170       -- fall when Z is released
local BOX_MAX_V = 95       -- maximum speed of the box
local FILL = 0.30          -- catch bar per second with the fish inside
local DRAIN = 0.20         -- and per second with the fish outside
local START_PROGRESS = 0.35

-- What bites comes from BD.fishing (cartridge data):
--   spots = {{id, name, fish = {"Trout", ...}, junk = {{"Old boot", peso}, ...}}, ...}
--   fish = {Trout = {weight, size = {min, max} (cm), speed (px/s), rest = {min, max} (s)}, ...}
--   junk = {["Old boot"] = {speed, rest}, ...}  (junk and treasure: no size nor journal)
-- During the fight a fish always shows: what it was comes out at the end.
local DEFAULT_CATCH = {item = "Fish", weight = 1, speed = 22, rest = {0.4, 1.2}}

local function Rand(a, b)
    return a + math.random() * (b - a)
end

-- Fishing spot by id (or the first one)
function Minigame:Spot(id)
    local spots = (BD.fishing or {}).spots or {}
    for _, spot in ipairs(spots) do
        if spot.id == id then return spot end
    end
    return spots[1]
end

-- Picks what bites: a fish of the spot (with a size) or some of its junk
local function PickCatch(spot)
    local data = BD.fishing or {}
    local list = {}
    for _, name in ipairs(spot and spot.fish or {}) do
        local f = (data.fish or {})[name]
        if f then table.insert(list, {item = name, weight = f.weight or 1, fish = f}) end
    end
    for _, j in ipairs(spot and spot.junk or {}) do
        local def = (data.junk or {})[j[1]] or {}
        table.insert(list, {item = j[1], weight = j[2] or 1, speed = def.speed or 12, rest = def.rest or {0.6, 1.4}})
    end
    if #list == 0 then return DEFAULT_CATCH end
    local total = 0
    for _, c in ipairs(list) do total = total + c.weight end
    local roll = math.random() * total
    local pick = list[#list]
    for _, c in ipairs(list) do
        roll = roll - c.weight
        if roll <= 0 then pick = c break end
    end
    local f = pick.fish
    if not f then return pick end
    -- Size: big ones are rare (r squared). The bigger, the faster and the shorter
    local r = math.random() ^ 2
    local size = math.floor(f.size[1] + (f.size[2] - f.size[1]) * r + 0.5)
    local rest = f.rest or {0.4, 1.2}
    return {
        item = pick.item, size = size, isFish = true,
        speed = (f.speed or 22) * (1 + 0.6 * r),
        rest = {rest[1] * (1 - 0.5 * r), rest[2] * (1 - 0.5 * r)},
    }
end

-- Fishing journal: record size of a species (nil if never caught)
function Minigame:Record(gameState, name)
    return (gameState.fishLog or {})[name]
end

local function SetPhase(s, phase, timer)
    s.phase = phase
    s.timer = timer or 0
end

-- Casts the line: random wait until something bites
local function Cast(s)
    s.casts = s.casts - 1
    s.catch = PickCatch(Minigame:Spot(s.spot))
    s.result = nil
    Sound:Play("map")
    SetPhase(s, "wait", Rand(1.2, 2.8))
end

-- The fight starts: box at the bottom, fish in the middle, bar at START_PROGRESS
local function StartReel(s)
    s.boxY = Minigame.BAR_H - Minigame.BOX_H
    s.boxV = 0
    s.fishY = (Minigame.BAR_H - Minigame.FISH_H) / 2
    s.fishTarget = s.fishY
    s.fishRest = 0.3
    s.progress = START_PROGRESS
    SetPhase(s, "reel")
end

-- Notes the size in the journal. Returns true if it is a record. With every species of the spot
-- caught, sets the flag fish_all_<spot> (the fishing quests check it)
local function LogFish(s, ctx)
    local c = s.catch
    local log = ctx.gameState.fishLog or {}
    ctx.gameState.fishLog = log
    local best = log[c.item]
    local record = best == nil or c.size > best
    if record then log[c.item] = c.size end
    local spot = Minigame:Spot(s.spot)
    if spot then
        local all = true
        for _, name in ipairs(spot.fish or {}) do
            if not log[name] then all = false end
        end
        local flag = "fish_all_" .. spot.id
        ctx.gameState.flags = ctx.gameState.flags or {}
        if all and not ctx.gameState.flags[flag] then
            ctx.gameState.flags[flag] = true
            ctx.Utils:AddLogEntry(ctx.log, ctx.logIcons, 3, 0, "Every fish here is in your log!")
            Sound:Seq("upgrade")
        end
    end
    return record, best ~= nil
end

local function Land(s, ctx)
    local name = s.catch.item
    if not ctx.Utils:GetItemData(name) then name = "Fish" end
    s.resultSize, s.record = nil, false
    if s.catch.isFish then
        local record, hadOne = LogFish(s, ctx)
        s.resultSize = s.catch.size
        s.record = record and hadOne
        ctx.Utils:AddLogEntry(ctx.log, ctx.logIcons, 1, 0, Lang:F("%s: %s cm", Lang:T(name), tostring(s.catch.size)))
        if s.record then
            ctx.Utils:AddLogEntry(ctx.log, ctx.logIcons, 3, 0, "New record!")
        elseif not hadOne then
            ctx.Utils:AddLogEntry(ctx.log, ctx.logIcons, 6, 0, "New fish in your log!")
        end
    end
    if ctx.player:addItemToInventory(name, 1) then
        s.result = "caught"
        s.resultItem = name
        Sound:Play("item")
        ctx.Utils:AddLogEntry(ctx.log, ctx.logIcons, 1, 0, Lang:F("You caught: %s!", Lang:T(name)))
    else
        s.result = "full"
        s.resultItem = name
        Sound:Play("error")
        ctx.Utils:AddLogEntry(ctx.log, ctx.logIcons, 0, 0, Lang:F("No room for %s.", Lang:T(name)))
    end
    SetPhase(s, "result")
end

local function Escape(s, ctx)
    s.result = "lost"
    s.resultItem = nil
    Sound:Play("miss")
    ctx.Utils:AddLogEntry(ctx.log, ctx.logIcons, 1, 0, "The fish got away.")
    SetPhase(s, "result")
end

local function UpdateReel(s, ctx)
    local dt = ctx.dt
    local barH, boxH, fishH = Minigame.BAR_H, Minigame.BOX_H, Minigame.FISH_H

    -- Box: rises with Z held, falls when released; bounces a little at the edges
    s.boxV = s.boxV + (ctx.zHeld and -BOX_UP or BOX_DOWN) * dt
    s.boxV = math.max(-BOX_MAX_V, math.min(BOX_MAX_V, s.boxV))
    s.boxY = s.boxY + s.boxV * dt
    if s.boxY < 0 then
        s.boxY, s.boxV = 0, 0
    elseif s.boxY > barH - boxH then
        s.boxY, s.boxV = barH - boxH, -s.boxV * 0.3
    end

    -- Fish: heads to its target; on arrival, stops a while and picks another
    local c = s.catch
    local diff = s.fishTarget - s.fishY
    if math.abs(diff) < 0.5 then
        s.fishRest = s.fishRest - dt
        if s.fishRest <= 0 then
            s.fishTarget = Rand(0, barH - fishH)
            s.fishRest = Rand(c.rest[1], c.rest[2])
        end
    else
        local step = c.speed * dt
        if math.abs(diff) <= step then
            s.fishY = s.fishTarget
        else
            s.fishY = s.fishY + (diff > 0 and step or -step)
        end
    end

    -- Catch: the fish's centre inside the box
    local center = s.fishY + fishH / 2
    s.inside = center >= s.boxY and center <= s.boxY + boxH
    s.progress = s.progress + (s.inside and FILL or -DRAIN) * dt
    if s.progress >= 1 then
        s.progress = 1
        Land(s, ctx)
    elseif s.progress <= 0 then
        s.progress = 0
        Escape(s, ctx)
    end
end

local function UpdateFishing(s, ctx)
    if not s.phase then
        s.casts = s.casts or 3
        SetPhase(s, "ready")
    end
    s.timer = s.timer - ctx.dt

    if s.phase == "ready" or s.phase == "result" then
        if ctx.xDown then return true end
        if ctx.zDown then
            if s.casts > 0 then
                Cast(s)
            elseif s.phase == "result" then
                return true   -- no casts left: Z also exits
            end
        end
    elseif s.phase == "wait" then
        if ctx.xDown then return true end
        if s.timer <= 0 then
            Sound:Play("discover")
            SetPhase(s, "bite", 0.7)
        end
    elseif s.phase == "bite" then
        if s.timer <= 0 then StartReel(s) end
    elseif s.phase == "reel" then
        UpdateReel(s, ctx)
    end
    return false
end

---------------------------------------------------------------------------
-- Cards: Higher or Lower
Minigame.CARD_MAX = 9         -- cards from 1 to 9
Minigame.CARD_MAX_WINS = 4    -- with 4 hits in a row you take the pot (x16)

local function DrawCard()
    return math.random(1, Minigame.CARD_MAX)
end

-- Name of the bank (already translated): a random patron (patron = true) or the NPC
function Minigame:HouseName(s)
    return TavernGames.HouseName(s)
end

local function HouseGold(s, ctx)
    return TavernGames:Bank(s, ctx)
end

-- You take the pot: the bank pays the winnings (pot - bet)
local function CashOut(s, ctx, reason)
    local pot = s.pot
    ctx.player.gold = ctx.player.gold + pot
    TavernGames:SetBank(s, ctx, HouseGold(s, ctx) - (pot - s.bet))
    Sound:Play("coin")
    if pot > s.bet then
        ctx.Utils:AddLogEntry(ctx.log, ctx.logIcons, 1, 0, Lang:F("You win %s gold!", tostring(pot - s.bet)))
    else
        reason = reason or "You get your bet back."   -- only ties: you get the bet back
    end
    s.pot = 0
    s.wins = 0
    s.message = reason or Lang:F("You take %s gold!", tostring(pot))
    s.good = true
    s.phase = "over"
end

-- New hand: card face up and the next face down
local function Deal(s)
    s.card = DrawCard()
    s.next = nil
    s.pot = 0
    s.wins = 0
    s.message = "Higher or lower?"
    s.good = nil
    s.phase = "guess"
end

-- dir = 1 higher, -1 lower
local function Guess(s, ctx, dir)
    if s.pot == 0 then
        -- First bet of the hand (a broke patron leaves and another one sits down)
        TavernGames:CheckPatron(s, ctx)
        if ctx.player.gold < s.bet then
            Sound:Play("error")
            s.message = Lang:F("You need %s gold.", tostring(s.bet))
            s.good = false
            return
        end
        if HouseGold(s, ctx) < s.bet then
            Sound:Play("error")
            s.message = Lang:F("%s has no coin left.", Minigame:HouseName(s))
            s.good = false
            return
        end
        ctx.player.gold = ctx.player.gold - s.bet
        s.pot = s.bet
    end
    s.dir = dir
    s.next = DrawCard()
    s.phase = "reveal"
    s.timer = 1.0
    Sound:Play("door")
end

-- After showing the card: hit, miss or tie
local function Resolve(s, ctx)
    local a, b = s.card, s.next
    s.card = b
    s.next = nil
    if a == b then
        s.message = "Same card! Guess again."
        s.good = nil
        s.phase = "guess"
        return
    end
    if (b > a) == (s.dir > 0) then
        s.pot = s.pot * 2
        s.wins = s.wins + 1
        Sound:Play("upgrade")
        if s.wins >= Minigame.CARD_MAX_WINS then
            CashOut(s, ctx, Lang:F("Max pot! You take %s gold!", tostring(s.pot)))
        elseif HouseGold(s, ctx) < s.pot * 2 - s.bet then
            CashOut(s, ctx, Lang:F("%s can't cover more. +%s", Minigame:HouseName(s), tostring(s.pot)))
        else
            s.message = Lang:F("Right! Pot: %s", tostring(s.pot))
            s.good = true
            s.phase = "guess"
        end
    else
        TavernGames:SetBank(s, ctx, HouseGold(s, ctx) + s.bet)
        Sound:Play("error")
        ctx.Utils:AddLogEntry(ctx.log, ctx.logIcons, 0, 0, Lang:F("You lose %s gold.", tostring(s.bet)))
        s.message = Lang:F("Wrong! You lose %s.", tostring(s.bet))
        s.good = false
        s.pot = 0
        s.wins = 0
        s.phase = "over"
    end
end

local function UpdateCards(s, ctx)
    if not s.phase then
        s.bet = s.bet or 5
        s.pot, s.wins = 0, 0
        s.phase = "rules"
    end
    s.timer = (s.timer or 0) - ctx.dt

    if s.phase == "rules" then
        if ctx.xDown then return true end
        if ctx.zDown then Deal(s) end
    elseif s.phase == "guess" then
        if s.pot > 0 then
            if ctx.zDown or ctx.xDown then CashOut(s, ctx) end
        elseif ctx.xDown then
            return true
        end
        local dir = s.pendingDir
        s.pendingDir = nil
        if dir and s.phase == "guess" then Guess(s, ctx, dir) end
    elseif s.phase == "reveal" then
        if s.timer <= 0 then Resolve(s, ctx) end
    elseif s.phase == "over" then
        if ctx.xDown then return true end
        if ctx.zDown then Deal(s) end
    end
    s.pendingDir = nil
    return false
end

---------------------------------------------------------------------------
-- Common input

-- ctx = {dt, zDown, xDown, zHeld, player, gameState, log, logIcons, Utils}
-- Returns true when the minigame ends.
function Minigame:Update(s, ctx)
    -- The tick it opens reads no buttons (the Z that opened it already belongs to the decision)
    if not s.started then
        s.started = true
        ctx.zDown, ctx.xDown = false, false
    end
    if s.game == "fishing" then
        return UpdateFishing(s, ctx)
    elseif s.game == "cards" then
        return UpdateCards(s, ctx)
    elseif MODULES[s.game] then
        return MODULES[s.game]:Update(s, ctx)
    end
    return true   -- unknown game: it closes and the story goes on
end

-- D-pad: in the cards, up = higher and down = lower (applied in the next Update)
function Minigame:DPad(s, event)
    if s.game == "cards" and s.phase == "guess" and event.Y ~= 0 then
        s.pendingDir = event.Y > 0 and 1 or -1
    elseif MODULES[s.game] then
        MODULES[s.game]:DPad(s, event)
    end
end

-- true if the game waits for Z (for the Z LED)
function Minigame:WantsZ(s)
    if MODULES[s.game] then return MODULES[s.game]:WantsZ(s) end
    if s.game == "fishing" then
        return s.phase == "ready" or s.phase == "reel" or (s.phase == "result" and s.casts > 0)
    end
    return s.phase == "rules" or s.phase == "over" or (s.phase == "guess" and (s.pot or 0) > 0)
end

return Minigame
