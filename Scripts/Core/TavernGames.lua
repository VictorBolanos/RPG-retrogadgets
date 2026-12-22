-- Tavern games: Twenty-One and darts. Logic only; drawn by Scripts/UI/TavernUI.lua.
-- Opened by a minigame event (see Minigame.lua, which dispatches here by s.game).
--
-- Twenty-one {type = "minigame", game = "twentyone", npc = "nessa", bet = 10, nextEvent = N}
--   Cards from 1 to 9. You get two and the bank two more (one face down). Up = another card,
--   Z = you stand. Over 21 you lose. The bank draws up to 17. Whoever gets closest
--   to 21 without going over wins; tie = you get the bet back. Winning pays the bet (x2).
-- Darts {type = "minigame", game = "darts", npc = "maud", bet = 5, nextEvent = N}
--   Three darts. The sight sweeps side to side: Z fixes it; then it sweeps up and down: Z
--   throws. Dexterity (DEX) slows the sight and steadies the hand. You must beat the
--   rival's score (shown at the start). Winning pays the bet (x2); tie = you get the bet back.
-- The bank is the NPC's gold (Trader:GetGold), as in Higher or Lower.

local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local Sound = require("/Scripts/Core/Sound.lua")
local Trader = require("/Scripts/Core/Trader.lua")

local TavernGames = {}

local function HouseName(s)
    local npc = BD.npcs and BD.npcs[s.npc]
    return Lang:T(npc and npc.name or "The house")
end
TavernGames.HouseName = HouseName

local function HouseGold(s, ctx)
    return Trader:GetGold(ctx.gameState, s.npc)
end

-- Takes the bet at the start of the hand. false (with a message) if some side has no gold
local function PayBet(s, ctx)
    if ctx.player.gold < s.bet then
        Sound:Play("error")
        s.message, s.good = Lang:F("You need %s gold.", tostring(s.bet)), false
        return false
    end
    if HouseGold(s, ctx) < s.bet then
        Sound:Play("error")
        s.message, s.good = Lang:F("%s has no coin left.", HouseName(s)), false
        return false
    end
    ctx.player.gold = ctx.player.gold - s.bet
    return true
end

-- Result of the hand: 1 you win (paid double), 0 tie (bet back), -1 you lose
local function Settle(s, ctx, result, text)
    if result > 0 then
        ctx.player.gold = ctx.player.gold + s.bet * 2
        Trader:SetGold(ctx.gameState, s.npc, HouseGold(s, ctx) - s.bet)
        Sound:Play("coin")
        ctx.Utils:AddLogEntry(ctx.log, ctx.logIcons, 1, 0, Lang:F("You win %s gold!", tostring(s.bet)))
        s.good = true
    elseif result == 0 then
        ctx.player.gold = ctx.player.gold + s.bet
        Sound:Play("miss")
        s.good = nil
    else
        Trader:SetGold(ctx.gameState, s.npc, HouseGold(s, ctx) + s.bet)
        Sound:Play("error")
        ctx.Utils:AddLogEntry(ctx.log, ctx.logIcons, 0, 0, Lang:F("You lose %s gold.", tostring(s.bet)))
        s.good = false
    end
    s.message = text
    s.phase = "over"
end

---------------------------------------------------------------------------
-- Twenty-one
TavernGames.TWENTYONE_MAX_CARDS = 7   -- with 7 cards you stand on your own (no more fit)
local DEALER_STANDS = 17

function TavernGames:Total(hand)
    local t = 0
    for _, c in ipairs(hand or {}) do t = t + c end
    return t
end

local function Card()
    return math.random(1, 9)
end

local function DealHand(s, ctx)
    if not PayBet(s, ctx) then return end
    s.hand = {Card(), Card()}
    s.dealer = {Card(), Card()}
    s.hidden = true
    s.message, s.good = "Up: card. Z: stand.", nil
    s.phase = "play"
    Sound:Play("door")
end

local function Stand(s)
    s.hidden = false
    s.phase = "dealer"
    s.timer = 0.7
    Sound:Play("door")
end

local function ResolveTwentyOne(s, ctx)
    local me, house = TavernGames:Total(s.hand), TavernGames:Total(s.dealer)
    if house > 21 then
        Settle(s, ctx, 1, Lang:F("House busts! +%s", tostring(s.bet)))
    elseif me > house then
        Settle(s, ctx, 1, Lang:F("%s beats %s! +%s", tostring(me), tostring(house), tostring(s.bet)))
    elseif me == house then
        Settle(s, ctx, 0, "Tie. You get your bet back.")
    else
        Settle(s, ctx, -1, Lang:F("House wins with %s.", tostring(house)))
    end
end

local function UpdateTwentyOne(s, ctx)
    if not s.phase then
        s.bet = s.bet or 5
        s.phase = "rules"
    end
    s.timer = (s.timer or 0) - ctx.dt
    local dir = s.pendingDir
    s.pendingDir = nil

    if s.phase == "rules" or s.phase == "over" then
        if ctx.xDown then return true end
        if ctx.zDown then DealHand(s, ctx) end
    elseif s.phase == "play" then
        if ctx.zDown then
            Stand(s)
        elseif dir == 1 then
            table.insert(s.hand, Card())
            Sound:Play("door")
            local total = TavernGames:Total(s.hand)
            if total > 21 then
                s.hidden = false
                Settle(s, ctx, -1, Lang:F("Bust! %s is over 21.", tostring(total)))
            elseif total == 21 or #s.hand >= TavernGames.TWENTYONE_MAX_CARDS then
                Stand(s)
            end
        end
    elseif s.phase == "dealer" then
        if s.timer <= 0 then
            if TavernGames:Total(s.dealer) < DEALER_STANDS and #s.dealer < TavernGames.TWENTYONE_MAX_CARDS then
                table.insert(s.dealer, Card())
                Sound:Play("door")
                s.timer = 0.7
            else
                ResolveTwentyOne(s, ctx)
            end
        end
    end
    return false
end

---------------------------------------------------------------------------
-- Darts
TavernGames.DART_CX, TavernGames.DART_CY = 95, 33   -- centre of the board on video1
TavernGames.DART_R = 26                             -- outer radius
-- Rings from the inside out: radius and points
TavernGames.DART_RINGS = {
    {r = 2, points = 50}, {r = 6, points = 25}, {r = 12, points = 10}, {r = 19, points = 5}, {r = 26, points = 1},
}
TavernGames.DARTS = 3

local function DexOf(ctx)
    local stats = ctx.player.stats or {}
    return stats.dexterity or 0
end

function TavernGames:DartPoints(dx, dy)
    local d = math.sqrt(dx * dx + dy * dy)
    for _, ring in ipairs(self.DART_RINGS) do
        if d <= ring.r + 0.5 then return ring.points end
    end
    return 0
end

-- The rival's throw: three random darts, like a tavern keeper who plays every night
local RIVAL_THROWS = {{50, 6}, {25, 18}, {10, 34}, {5, 26}, {1, 11}, {0, 5}}
local function RivalScore()
    local total = 0
    for _ = 1, TavernGames.DARTS do
        local roll = math.random(1, 100)
        for _, t in ipairs(RIVAL_THROWS) do
            roll = roll - t[2]
            if roll <= 0 then total = total + t[1] break end
        end
    end
    return total
end

local function StartDarts(s, ctx)
    if not PayBet(s, ctx) then return end
    s.rival = RivalScore()
    s.score = 0
    s.thrown = {}
    s.left = TavernGames.DARTS
    s.phase = "aimX"
    s.sweep = math.random() * 6.28
    s.message, s.good = Lang:F("Beat %s points!", tostring(s.rival)), nil
    Sound:Play("map")
end

-- Sight sweep: goes back and forth across the board's diameter. DEX slows it
local function SweepSpeed(ctx)
    return 3.6 / (1 + DexOf(ctx) * 0.05)
end

local function Throw(s, ctx)
    -- Hand shake: up to 5 px with DEX 0, less with more dexterity (minimum 1)
    local wobble = math.max(1, 5 - DexOf(ctx) * 0.2)
    local x = s.aimX + (math.random() * 2 - 1) * wobble
    local y = s.aimY + (math.random() * 2 - 1) * wobble
    local pts = TavernGames:DartPoints(x - TavernGames.DART_CX, y - TavernGames.DART_CY)
    table.insert(s.thrown, {x = math.floor(x + 0.5), y = math.floor(y + 0.5), points = pts})
    s.score = s.score + pts
    s.left = s.left - 1
    s.last = pts
    Sound:Play(pts >= 25 and "upgrade" or pts > 0 and "hit" or "miss")
    if s.left <= 0 then
        s.phase = "done"
        s.timer = 0.9
    else
        s.phase = "aimX"
        s.sweep = math.random() * 6.28
    end
end

local function UpdateDarts(s, ctx)
    if not s.phase then
        s.bet = s.bet or 5
        s.phase = "rules"
    end
    s.timer = (s.timer or 0) - ctx.dt
    local cx, cy, r = TavernGames.DART_CX, TavernGames.DART_CY, TavernGames.DART_R

    if s.phase == "rules" or s.phase == "over" then
        if ctx.xDown then return true end
        if ctx.zDown then StartDarts(s, ctx) end
    elseif s.phase == "aimX" then
        s.sweep = s.sweep + SweepSpeed(ctx) * ctx.dt
        s.aimX = cx + math.sin(s.sweep) * (r + 2)
        s.aimY = cy
        if ctx.zDown then
            s.phase = "aimY"
            s.sweep = math.random() * 6.28
            Sound:Play("map")
        end
    elseif s.phase == "aimY" then
        s.sweep = s.sweep + SweepSpeed(ctx) * ctx.dt
        s.aimY = cy + math.sin(s.sweep) * (r + 2)
        if ctx.zDown then Throw(s, ctx) end
    elseif s.phase == "done" then
        if s.timer <= 0 then
            if s.score > s.rival then
                Settle(s, ctx, 1, Lang:F("%s to %s! +%s", tostring(s.score), tostring(s.rival), tostring(s.bet)))
            elseif s.score == s.rival then
                Settle(s, ctx, 0, "Tie. You get your bet back.")
            else
                Settle(s, ctx, -1, Lang:F("%s to %s. You lose.", tostring(s.score), tostring(s.rival)))
            end
        end
    end
    return false
end

---------------------------------------------------------------------------
-- Entry (Minigame dispatches here)

function TavernGames:Update(s, ctx)
    if s.game == "twentyone" then return UpdateTwentyOne(s, ctx) end
    return UpdateDarts(s, ctx)
end

function TavernGames:DPad(s, event)
    if s.game == "twentyone" and s.phase == "play" and event.Y > 0 then
        s.pendingDir = 1
    end
end

function TavernGames:WantsZ(s)
    return s.phase == "rules" or s.phase == "over" or s.phase == "play"
        or s.phase == "aimX" or s.phase == "aimY"
end

return TavernGames
