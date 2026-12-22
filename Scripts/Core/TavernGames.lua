-- Tavern games: Twenty-One, darts and Farkle (dice). Logic only; drawn by Scripts/UI/TavernUI.lua.
-- Opened by a minigame event (see Minigame.lua, which dispatches here by s.game).
--
-- Twenty-one {type = "minigame", game = "twentyone", patron = true, bet = 10, nextEvent = N}
--   Cards from 1 to 9. You get two and the bank two more (one face down). Up = another card,
--   Z = you stand. Over 21 you lose. The bank draws up to 17. Whoever gets closest
--   to 21 without going over wins; tie = you get the bet back. Winning pays the bet (x2).
-- Darts {type = "minigame", game = "darts", npc = "maud", bet = 5, nextEvent = N}
--   Three darts. The sight sweeps side to side: Z fixes it; then it sweeps up and down: Z
--   throws. Dexterity (DEX) slows the sight and steadies the hand. You must beat the
--   rival's score (shown at the start). Winning pays the bet (x2); tie = you get the bet back.
-- Farkle {type = "minigame", game = "dice", patron = true, bet = 10, nextEvent = N}
--   Five dice. Each roll keeps its scoring dice on its own (1 = 100, 5 = 50, three of a
--   kind = face x 100, three 1s = 1000, 1-2-3-4-5 or 2-3-4-5-6 = 500). Up = roll the rest,
--   Z = bank the turn. A roll that scores nothing loses the turn. All five scored = roll
--   five again. First to 1000 wins the bet (x2).
--
-- The bank: with `patron = true` a random tavern patron sits down with a purse of their own
-- (s.purse); a broke patron leaves and another one takes the seat. Otherwise the bank is the
-- NPC's gold (Trader:GetGold).

local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local Sound = require("/Scripts/Core/Sound.lua")
local Trader = require("/Scripts/Core/Trader.lua")

local TavernGames = {}

-- Patron names (the cartridge can bring its own list in BD.patrons)
TavernGames.PATRONS = {"Gus", "Lia", "Tobin", "Mags", "Wim", "Ottla", "Barnaby", "Jory",
    "Fen", "Hesk", "Rook", "Della", "Abel", "Sorrel", "Quill", "Bess"}
TavernGames.PURSE_MIN, TavernGames.PURSE_MAX = 6, 16   -- purse = bet x random(min, max)

-- A new patron sits down: random name (not the one who just left) and purse
function TavernGames:NewPatron(s)
    local list = (BD.patrons and #BD.patrons > 0) and BD.patrons or self.PATRONS
    local name = list[math.random(1, #list)]
    for _ = 1, 4 do
        if name ~= s.patronName or #list < 2 then break end
        name = list[math.random(1, #list)]
    end
    s.patronName = name
    s.purse = (s.bet or 5) * math.random(self.PURSE_MIN, self.PURSE_MAX)
end

-- Name of the bank (already translated): the patron or the NPC
local function HouseName(s)
    if s.patron then
        if not s.patronName then TavernGames:NewPatron(s) end
        return s.patronName
    end
    local npc = BD.npcs and BD.npcs[s.npc]
    return Lang:T(npc and npc.name or "The house")
end
TavernGames.HouseName = HouseName

-- Gold of the bank and its update (Minigame.lua uses them for Higher or Lower too)
function TavernGames:Bank(s, ctx)
    if s.patron then
        if not s.patronName then self:NewPatron(s) end
        return s.purse or 0
    end
    return Trader:GetGold(ctx.gameState, s.npc)
end

function TavernGames:SetBank(s, ctx, value)
    if s.patron then
        s.purse = math.max(0, value)
    else
        Trader:SetGold(ctx.gameState, s.npc, value)
    end
end

local function HouseGold(s, ctx)
    return TavernGames:Bank(s, ctx)
end

-- Before a hand: a broke patron leaves and another one sits down. Returns true if it happened
function TavernGames:CheckPatron(s, ctx, need)
    if not s.patron then return false end
    if s.patronName and (s.purse or 0) >= (need or s.bet or 0) then return false end
    local old = s.patronName
    self:NewPatron(s)
    if old then
        ctx.Utils:AddLogEntry(ctx.log, ctx.logIcons, 1, 0, Lang:F("%s is broke. %s sits down.", old, s.patronName))
    end
    return true
end

-- Takes the bet at the start of the hand. false (with a message) if some side has no gold
local function PayBet(s, ctx)
    TavernGames:CheckPatron(s, ctx)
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
        TavernGames:SetBank(s, ctx, HouseGold(s, ctx) - s.bet)
        Sound:Play("coin")
        ctx.Utils:AddLogEntry(ctx.log, ctx.logIcons, 1, 0, Lang:F("You win %s gold!", tostring(s.bet)))
        s.good = true
    elseif result == 0 then
        ctx.player.gold = ctx.player.gold + s.bet
        Sound:Play("miss")
        s.good = nil
    else
        TavernGames:SetBank(s, ctx, HouseGold(s, ctx) + s.bet)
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
        Settle(s, ctx, 1, Lang:F("%s busts! +%s", HouseName(s), tostring(s.bet)))
    elseif me > house then
        Settle(s, ctx, 1, Lang:F("%s beats %s! +%s", tostring(me), tostring(house), tostring(s.bet)))
    elseif me == house then
        Settle(s, ctx, 0, "Tie. You get your bet back.")
    else
        Settle(s, ctx, -1, Lang:F("%s wins with %s.", HouseName(s), tostring(house)))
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
    -- The UI draws the sight in this same tick: give it a position before the first sweep
    s.aimX, s.aimY = TavernGames.DART_CX + math.sin(s.sweep) * (TavernGames.DART_R + 2), TavernGames.DART_CY
    s.message, s.good = Lang:F("Beat %s points!", tostring(s.rival)), nil
    Sound:Play("map")
end

-- Sight sweep: goes back and forth across the board's diameter. DEX slows it
local function SweepSpeed(ctx)
    return 5.0 / (1 + DexOf(ctx) * 0.05)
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
-- Farkle (dice)
TavernGames.DICE = 5
TavernGames.DICE_TARGET = 1000
local ROLL_TIME = 0.7      -- the dice tumble before they land
local AI_PAUSE = 0.9       -- pause between the patron's rolls

-- Score of a roll. Returns the points and a list of booleans (which dice score)
function TavernGames:ScoreDice(roll)
    local count = {0, 0, 0, 0, 0, 0}
    for _, f in ipairs(roll) do count[f] = count[f] + 1 end
    local scoring = {}
    -- Straight with all five dice
    if #roll == 5 then
        local low = count[1] == 1 and count[2] == 1 and count[3] == 1 and count[4] == 1 and count[5] == 1
        local high = count[2] == 1 and count[3] == 1 and count[4] == 1 and count[5] == 1 and count[6] == 1
        if low or high then
            for i = 1, 5 do scoring[i] = true end
            return 500, scoring
        end
    end
    local points = 0
    local triple = {}
    for f = 1, 6 do
        if count[f] >= 3 then
            points = points + (f == 1 and 1000 or f * 100)
            triple[f] = 3
            count[f] = count[f] - 3
        end
    end
    points = points + count[1] * 100 + count[5] * 50
    for i, f in ipairs(roll) do
        if triple[f] and triple[f] > 0 then
            triple[f] = triple[f] - 1
            scoring[i] = true
        elseif f == 1 or f == 5 then
            scoring[i] = true
        else
            scoring[i] = false
        end
    end
    return points, scoring
end

local function RollDice(s, n)
    s.roll = {}
    for i = 1, n do s.roll[i] = math.random(1, 6) end
    s.scoring, s.keep = nil, nil
    s.timer = ROLL_TIME
    s.rolling = true
    Sound:Play("door")
end

local function StartTurn(s, who)
    s.turnOf = who
    s.turn = 0
    s.left = TavernGames.DICE
    s.roll, s.scoring, s.keep = nil, nil, nil
    if who == "you" then
        s.phase = "start"
        s.message, s.good = "Your turn. Z: roll.", nil
    else
        s.phase = "ai"
        s.timer = AI_PAUSE
        s.message, s.good = Lang:F("%s rolls...", HouseName(s)), nil
    end
end

local function StartDice(s, ctx)
    if not PayBet(s, ctx) then return end
    s.mine, s.theirs = 0, 0
    StartTurn(s, "you")
    Sound:Play("map")
end

local function EndDiceMatch(s, ctx)
    if s.mine >= TavernGames.DICE_TARGET then
        Settle(s, ctx, 1, Lang:F("You reach %s! +%s", tostring(s.mine), tostring(s.bet)))
    else
        Settle(s, ctx, -1, Lang:F("%s reaches %s.", HouseName(s), tostring(s.theirs)))
    end
end

-- The dice landed: score them. Every scoring die starts kept (s.keep); the player may drop
-- some before rolling again. Returns false on a farkle (the turn is lost)
local function LandDice(s)
    s.rolling = false
    local points, scoring = TavernGames:ScoreDice(s.roll)
    s.scoring = scoring
    if points == 0 then
        s.turn = 0
        Sound:Play("error")
        return false
    end
    s.keep, s.cursor = {}, nil
    for i, v in ipairs(scoring) do
        s.keep[i] = v
        if v and not s.cursor then s.cursor = i end
    end
    Sound:Play(points >= 300 and "upgrade" or "hit")
    return true
end

-- Points of the kept dice: nil if the set is not valid (nothing kept, or a kept die that
-- scores nothing on its own), plus how many dice are kept
function TavernGames:KeptPoints(s)
    local faces = {}
    for i, f in ipairs(s.roll or {}) do
        if s.keep and s.keep[i] then table.insert(faces, f) end
    end
    if #faces == 0 then return nil, 0 end
    local points, scoring = TavernGames:ScoreDice(faces)
    for _, v in ipairs(scoring) do
        if not v then return nil, #faces end
    end
    if points <= 0 then return nil, #faces end
    return points, #faces
end

-- Dice left for the next roll if the kept ones are set aside (hot dice: all five again)
function TavernGames:DiceAfterKeep(s)
    local _, kept = TavernGames:KeptPoints(s)
    local left = (s.left or TavernGames.DICE) - kept
    return left <= 0 and TavernGames.DICE or left
end

-- Set the kept dice aside: their points go to the turn. Returns false if the set is not valid
local function TakeKept(s)
    local points = TavernGames:KeptPoints(s)
    if not points then return false end
    s.left = TavernGames:DiceAfterKeep(s)
    s.turn = s.turn + points
    return true
end

-- The patron's mind: bank on a good turn, push when behind
local function PatronBanks(s)
    local total = s.theirs + s.turn
    if total >= TavernGames.DICE_TARGET then return true end
    local need = (s.mine >= 700) and 450 or 300
    if s.left <= 2 then need = need - 100 end
    if s.left == TavernGames.DICE then need = need + 150 end
    return s.turn >= need
end

-- What the patron keeps: every scoring die, unless the roll only has loose 1s and 5s and it
-- will not bank anyway. Then it keeps a single die (a 1 if there is one) and rolls more dice
local function PatronKeep(s)
    local count, n = {0, 0, 0, 0, 0, 0}, 0
    for i, f in ipairs(s.roll) do
        count[f] = count[f] + 1
        if s.keep[i] then n = n + 1 end
    end
    local points = TavernGames:ScoreDice(s.roll)
    local singles = count[1] * 100 + count[5] * 50
    if points ~= singles or n <= 1 or n == #s.roll then return end
    local turn, left = s.turn, s.left
    TakeKept(s)
    local banks = PatronBanks(s)
    s.turn, s.left = turn, left
    if banks then return end
    local best
    for i, f in ipairs(s.roll) do if f == 1 then best = i break end end
    if not best then
        for i, f in ipairs(s.roll) do if f == 5 then best = i break end end
    end
    for i = 1, #s.roll do s.keep[i] = (i == best) end
end

-- Line under the dice while you choose: what the kept dice give, or why you cannot go on
local function ChooseMessage(s)
    local points = TavernGames:KeptPoints(s)
    if points then
        s.message, s.good = Lang:F("Keep %s. Up: roll %s.", tostring(points),
            tostring(TavernGames:DiceAfterKeep(s))), true
    else
        s.message, s.good = "Keep only scoring dice.", false
    end
end

local function UpdateDice(s, ctx)
    if not s.phase then
        s.bet = s.bet or 5
        s.phase = "rules"
    end
    s.timer = (s.timer or 0) - ctx.dt
    local dir = s.pendingDir
    s.pendingDir = nil

    if s.phase == "rules" or s.phase == "over" then
        if ctx.xDown then return true end
        if ctx.zDown then StartDice(s, ctx) end
    elseif s.phase == "start" then
        if ctx.zDown or dir == 1 then
            RollDice(s, s.left)
            s.phase = "rolling"
        end
    elseif s.phase == "rolling" then
        if s.timer <= 0 then
            if LandDice(s) then
                s.phase = "choose"
                ChooseMessage(s)
            else
                s.message, s.good = "Farkle! Turn lost.", false
                s.phase = "pass"
                s.timer = 1.4
            end
        end
    elseif s.phase == "choose" then
        local n = #s.roll
        if dir == 2 or dir == 4 then
            -- Left / right: move between the dice
            s.cursor = ((s.cursor or 1) - 1 + (dir == 4 and 1 or -1)) % n + 1
            Sound:Play("map")
        elseif dir == 3 then
            -- Down: keep or drop the die under the cursor
            local i = s.cursor or 1
            if s.scoring[i] then
                s.keep[i] = not s.keep[i]
                Sound:Play("equip")
            else
                Sound:Play("error")
            end
            ChooseMessage(s)
        elseif (ctx.zDown or dir == 1) and not TavernGames:KeptPoints(s) then
            Sound:Play("error")
            ChooseMessage(s)
        elseif ctx.zDown then
            TakeKept(s)
            s.mine = s.mine + s.turn
            Sound:Play("coin")
            if s.mine >= TavernGames.DICE_TARGET then
                EndDiceMatch(s, ctx)
            else
                s.message, s.good = Lang:F("You bank %s.", tostring(s.turn)), true
                s.phase = "pass"
                s.timer = 1.2
            end
        elseif dir == 1 then
            TakeKept(s)
            RollDice(s, s.left)
            s.phase = "rolling"
        end
    elseif s.phase == "pass" then
        if s.timer <= 0 then StartTurn(s, s.turnOf == "you" and "them" or "you") end
    elseif s.phase == "ai" then
        if s.timer <= 0 then
            if s.rolling then
                if LandDice(s) then
                    PatronKeep(s)
                    TakeKept(s)
                    if PatronBanks(s) then
                        s.theirs = s.theirs + s.turn
                        Sound:Play("coin")
                        if s.theirs >= TavernGames.DICE_TARGET then
                            EndDiceMatch(s, ctx)
                            return false
                        end
                        s.message, s.good = Lang:F("%s banks %s.", HouseName(s), tostring(s.turn)), nil
                        s.phase = "pass"
                        s.timer = 1.4
                    else
                        s.message, s.good = Lang:F("%s rolls again...", HouseName(s)), nil
                        s.timer = AI_PAUSE
                    end
                else
                    s.message, s.good = Lang:F("%s farkles!", HouseName(s)), true
                    s.phase = "pass"
                    s.timer = 1.4
                end
            else
                RollDice(s, s.left)
            end
        end
    end
    return false
end

-- Farkle D-pad: 1 = up, 2 = left, 3 = down, 4 = right (one press per tick)
local function DiceDir(event)
    if event.Y > 0 then return 1 end
    if event.Y < 0 then return 3 end
    if event.X < 0 then return 2 end
    if event.X > 0 then return 4 end
    return nil
end

---------------------------------------------------------------------------
-- Entry (Minigame dispatches here)

function TavernGames:Update(s, ctx)
    if s.game == "twentyone" then return UpdateTwentyOne(s, ctx) end
    if s.game == "dice" then return UpdateDice(s, ctx) end
    return UpdateDarts(s, ctx)
end

function TavernGames:DPad(s, event)
    if s.game == "dice" then
        s.pendingDir = DiceDir(event) or s.pendingDir
    elseif s.game == "twentyone" and s.phase == "play" and event.Y > 0 then
        s.pendingDir = 1
    end
end

function TavernGames:WantsZ(s)
    return s.phase == "rules" or s.phase == "over" or s.phase == "play"
        or s.phase == "aimX" or s.phase == "aimY" or s.phase == "start" or s.phase == "choose"
end

return TavernGames
