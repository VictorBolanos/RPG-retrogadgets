-- Drawing of the tavern games (Twenty-One, darts and Farkle; the logic is in Scripts/Core/TavernGames.lua).
-- video1: the game full screen. video3: which buttons to press.

local Lang = require("/Scripts/Core/Lang.lua")
local TavernGames = require("/Scripts/Core/TavernGames.lua")
local D = require("/Scripts/UI/MgDraw.lua")

local video1, video3 = D.video1, D.video3
local gameFont, fontYellow, fontRed, fontGreen = D.gameFont, D.fontYellow, D.fontRed, D.fontGreen
local C = D.C

local TavernUI = {}

local function MessageFont(s)
    return s.good == true and fontGreen or s.good == false and fontRed or gameFont
end

-- Bottom row: your gold on the left and the patron's purse on the right
function TavernUI:Purses(Utils, s, player, y)
    Utils:Tprint(video1, vec2(3, y), fontYellow, nil, nil, nil, Lang:F("Gold %s", tostring(player.gold)), nil, 16)
    if s.patron then
        D.Right(Utils, video1, 125, y, gameFont,
            Lang:F("%s: %s", TavernGames.HouseName(s), tostring(TavernGames:Bank(s))))
    end
end

---------------------------------------------------------------------------
-- Twenty-one
local SMALL_W, SMALL_H = 12, 17
local ROW_HOUSE, ROW_YOU = 9, 28

local function DrawHand(hand, y, hideSecond)
    for i, n in ipairs(hand or {}) do
        local hidden = hideSecond and i == 2
        D.DrawCard(4 + (i - 1) * 13, y, not hidden and n or nil, SMALL_W, SMALL_H, 2)
    end
end

local function DrawTwentyOne(s, Utils, player)
    D.Table()
    D.Centered(Utils, video1, 1, fontYellow, "TWENTY-ONE")
    if s.phase == "rules" then
        Utils:Tprint(video1, vec2(3, 11), gameFont, nil, nil, nil,
            "Get closer to 21 than the house. Over 21 loses. The house draws to 17.", nil, 30)
        Utils:Tprint(video1, vec2(3, 45), fontYellow, nil, nil, nil,
            Lang:F("Bet: %s gold. Win pays x2.", tostring(s.bet)), nil, 30)
        TavernUI:Purses(Utils, s, player, 55)
        return
    end
    local hide = s.hidden and s.phase == "play"
    DrawHand(s.dealer, ROW_HOUSE, hide)
    DrawHand(s.hand, ROW_YOU, false)
    -- Totals on the right
    local house = hide and "?" or tostring(TavernGames:Total(s.dealer))
    D.Right(Utils, video1, 125, ROW_HOUSE + 2, gameFont, TavernGames.HouseName(s))
    D.Right(Utils, video1, 125, ROW_HOUSE + 9, fontYellow, house)
    D.Right(Utils, video1, 125, ROW_YOU + 2, gameFont, "You")
    local mine = TavernGames:Total(s.hand)
    D.Right(Utils, video1, 125, ROW_YOU + 9, mine > 21 and fontRed or fontYellow, tostring(mine))
    D.Centered(Utils, video1, 47, MessageFont(s), s.message or "")
    TavernUI:Purses(Utils, s, player, 56)
end

local function HintTwentyOne(s, Utils)
    if s.phase == "rules" or s.phase == "over" then
        D.HintRow(Utils, 1, 4, s.phase == "rules" and "Deal" or "Play again")
        D.HintRow(Utils, 15, 5, "Leave")
    elseif s.phase == "play" then
        D.HintRow(Utils, 1, 6, "Up: one more card")
        D.HintRow(Utils, 15, 4, "Stand", fontYellow)
    else
        D.HintRow(Utils, 1, nil, Lang:F("%s draws...", TavernGames.HouseName(s)))
    end
    D.Footer(Utils, Lang:F("Bet: %s gold", tostring(s.bet or 0)))
end

---------------------------------------------------------------------------
-- Darts
local RING_COLORS = {C.red, C.white, C.felt, C.paper, C.ink}

local function DrawBoard(s)
    local cx, cy = TavernGames.DART_CX, TavernGames.DART_CY
    local rings = TavernGames.DART_RINGS
    video1:FillCircle(vec2(cx, cy), TavernGames.DART_R + 2, C.darkWood)
    for i = #rings, 1, -1 do
        video1:FillCircle(vec2(cx, cy), rings[i].r, RING_COLORS[i] or C.ink)
    end
    -- Darts stuck in: 3x3 yellow cross
    for _, d in ipairs(s.thrown or {}) do
        video1:FillRect(vec2(d.x - 1, d.y), vec2(d.x + 1, d.y), C.yellow)
        video1:FillRect(vec2(d.x, d.y - 1), vec2(d.x, d.y + 1), C.yellow)
    end
    -- Sight: sweeping line (vertical when aiming on X; horizontal plus a dot when aiming on Y)
    if s.phase == "aimX" then
        local x = math.floor((s.aimX or cx) + 0.5)
        video1:DrawLine(vec2(x, cy - 28), vec2(x, cy + 28), C.cream)
    elseif s.phase == "aimY" then
        local x, y = math.floor((s.aimX or cx) + 0.5), math.floor((s.aimY or cy) + 0.5)
        video1:DrawLine(vec2(x - 28 < 64 and 64 or x - 28, y), vec2(x + 28 > 127 and 127 or x + 28, y), C.cream)
        video1:DrawLine(vec2(x, cy - 28), vec2(x, cy + 28), C.gray)
        video1:FillRect(vec2(x - 1, y - 1), vec2(x + 1, y + 1), C.cream)
    end
end

local function DrawDarts(s, Utils, player)
    video1:Clear(C.ink)
    DrawBoard(s)
    Utils:Tprint(video1, vec2(2, 2), fontYellow, nil, nil, nil, "DARTS", nil, 15)
    if s.phase ~= "rules" then
        D.Right(Utils, video1, 62, 2, fontYellow, Lang:F("Gold %s", tostring(player.gold)))
    end
    if s.phase == "rules" then
        Utils:Tprint(video1, vec2(2, 11), gameFont, nil, nil, nil, "Z stops the line, then Z throws. DEX steadies you.", nil, 15)
        Utils:Tprint(video1, vec2(2, 48), fontYellow, nil, nil, nil, Lang:F("Bet: %s", tostring(s.bet)), nil, 15)
        Utils:Tprint(video1, vec2(2, 55), fontYellow, nil, nil, nil, Lang:F("Gold %s", tostring(player.gold)), nil, 15)
        return
    end
    Utils:Tprint(video1, vec2(2, 12), gameFont, nil, nil, nil, TavernGames.HouseName(s), nil, 15)
    Utils:Tprint(video1, vec2(2, 19), fontYellow, nil, nil, nil, tostring(s.rival or 0), nil, 15)
    Utils:Tprint(video1, vec2(2, 28), gameFont, nil, nil, nil, "You", nil, 15)
    Utils:Tprint(video1, vec2(2, 35), fontYellow, nil, nil, nil, tostring(s.score or 0), nil, 15)
    -- Darts left: 1x5 sticks
    for i = 1, (s.left or 0) do
        local x = 2 + (i - 1) * 4
        video1:FillRect(vec2(x, 44), vec2(x, 48), C.cream)
        video1:SetPixel(vec2(x, 43), C.red)
    end
    if s.phase == "over" or s.phase == "done" then
        -- Up to 2 lines of 15 (y=50 and 57), under the darts left
        Utils:Tprint(video1, vec2(2, 50), MessageFont(s), nil, nil, nil, s.message or "", nil, 15)
    elseif s.last then
        Utils:Tprint(video1, vec2(2, 55), gameFont, nil, nil, nil, Lang:F("Last: %s", tostring(s.last)), nil, 15)
    end
end

local function HintDarts(s, Utils)
    if s.phase == "rules" or s.phase == "over" then
        D.HintRow(Utils, 1, 4, s.phase == "rules" and "Play" or "Play again")
        D.HintRow(Utils, 15, 5, "Leave")
    elseif s.phase == "aimX" then
        D.HintRow(Utils, 1, 4, "Stop the line")
    elseif s.phase == "aimY" then
        D.HintRow(Utils, 1, 4, "Throw!", fontYellow)
    else
        D.HintRow(Utils, 1, nil, "...")
    end
    D.Footer(Utils, "Center 50, rings 25-1")
end

---------------------------------------------------------------------------
-- Farkle (dice)
local DIE = 12          -- die size (px)
local DIE_GAP = 4
local DIE_Y = 24
-- Pip offsets inside the die (2x2 pips at 2, 5 or 8)
local PIPS = {
    {{5, 5}},
    {{2, 2}, {8, 8}},
    {{2, 2}, {5, 5}, {8, 8}},
    {{2, 2}, {8, 2}, {2, 8}, {8, 8}},
    {{2, 2}, {8, 2}, {5, 5}, {2, 8}, {8, 8}},
    {{2, 2}, {8, 2}, {2, 5}, {8, 5}, {2, 8}, {8, 8}},
}

-- One die: kept dice cream with a yellow frame, scoring but dropped ones white, dead ones grey
function TavernUI:DrawDie(x, y, face, look)
    local faceCol = look == "score" and C.cream or look == "dead" and C.lightGray or C.white
    local pipCol = look == "dead" and C.ink or C.midRed
    video1:FillRect(vec2(x, y), vec2(x + DIE - 1, y + DIE - 1), C.ink)
    video1:FillRect(vec2(x + 1, y + 1), vec2(x + DIE - 2, y + DIE - 2), faceCol)
    for _, p in ipairs(PIPS[face] or {}) do
        video1:FillRect(vec2(x + p[1], y + p[2]), vec2(x + p[1] + 1, y + p[2] + 1), pipCol)
    end
    if look == "score" then
        video1:DrawRect(vec2(x - 1, y - 1), vec2(x + DIE, y + DIE), C.yellow)
    end
end

local function DrawDiceRow(s)
    local roll = s.roll or {}
    local n = #roll
    if n == 0 then return end
    local x0 = 64 - math.floor((n * DIE + (n - 1) * DIE_GAP) / 2)
    local t = math.floor(gdt.CPU0.Time * 12)
    for i, face in ipairs(roll) do
        local x = x0 + (i - 1) * (DIE + DIE_GAP)
        if s.rolling then
            -- Tumbling: faces change and the dice jump a little
            local f = (t + i * 3) % 6 + 1
            TavernUI:DrawDie(x, DIE_Y - (t + i) % 2, f, nil)
        else
            local look, y = nil, DIE_Y
            if s.scoring then
                if s.keep and s.keep[i] then
                    look, y = "score", DIE_Y - 2   -- kept: lifted a little
                elseif not s.scoring[i] then
                    look = "dead"
                end
            end
            TavernUI:DrawDie(x, y, face, look)
            -- Your cursor while you choose which dice to keep
            if s.phase == "choose" and s.cursor == i and D.Blink(4) then
                video1:FillRect(vec2(x + 2, DIE_Y + DIE + 1), vec2(x + DIE - 3, DIE_Y + DIE + 2), C.yellow)
            end
        end
    end
end

local function DrawDice(s, Utils, player)
    D.Table()
    D.Centered(Utils, video1, 1, fontYellow, "FARKLE")
    if s.phase == "rules" then
        Utils:Tprint(video1, vec2(3, 10), gameFont, nil, nil, nil,
            "To 1000. 1=100, 5=50, trio=face x100, three 1s=1000, straight=500. Keep scoring dice, roll the rest. No points: turn lost.", nil, 30)
        Utils:Tprint(video1, vec2(3, 46), fontYellow, nil, nil, nil,
            Lang:F("Bet: %s gold. Win pays x2.", tostring(s.bet)), nil, 30)
        TavernUI:Purses(Utils, s, player, 55)
        return
    end
    -- Scores: you on the left, the patron on the right (green = whose turn it is)
    local mineFont = s.turnOf == "you" and fontGreen or gameFont
    local theirFont = s.turnOf == "them" and fontGreen or gameFont
    Utils:Tprint(video1, vec2(3, 8), mineFont, nil, nil, nil, "You", nil, 12)
    Utils:Tprint(video1, vec2(3, 15), fontYellow, nil, nil, nil, tostring(s.mine or 0), nil, 12)
    D.Right(Utils, video1, 125, 8, theirFont, TavernGames.HouseName(s))
    D.Right(Utils, video1, 125, 15, fontYellow, tostring(s.theirs or 0))
    D.Centered(Utils, video1, 11, gameFont, Lang:F("Goal %s", tostring(TavernGames.DICE_TARGET)))
    DrawDiceRow(s)
    D.Centered(Utils, video1, 40, MessageFont(s), s.message or "")
    if s.phase ~= "over" then
        -- While you choose, the turn already counts the dice you keep
        local turn = s.turn or 0
        if s.phase == "choose" then turn = turn + (TavernGames:KeptPoints(s) or 0) end
        D.Centered(Utils, video1, 47, fontYellow, Lang:F("Turn %s", tostring(turn)))
    end
    TavernUI:Purses(Utils, s, player, 56)
end

local function HintDice(s, Utils)
    if s.phase == "rules" or s.phase == "over" then
        D.HintRow(Utils, 1, 4, s.phase == "rules" and "Play" or "Play again")
        D.HintRow(Utils, 15, 5, "Leave")
    elseif s.phase == "start" then
        D.HintRow(Utils, 1, 4, "Roll the dice", fontYellow)
    elseif s.phase == "choose" then
        -- Left/right picks a die, down keeps or drops it, up rolls the rest, Z banks
        local kept = TavernGames:KeptPoints(s)
        D.HintRow(Utils, 1, 0, "Pick, Down: keep")
        D.HintRow(Utils, 15, 6, Lang:F("Up: roll %s", tostring(TavernGames:DiceAfterKeep(s))),
            kept and gameFont or fontRed)
        D.Footer(Utils, Lang:F("Z: bank %s", tostring((s.turn or 0) + (kept or 0))), kept and fontYellow or fontRed)
        return
    else
        D.HintRow(Utils, 1, nil, "...")
    end
    D.Footer(Utils, Lang:F("Bet: %s gold", tostring(s.bet or 0)))
end

function TavernUI:Draw(s, Utils, player)
    video3:Clear(color.black)
    if s.game == "dice" then
        DrawDice(s, Utils, player)
        HintDice(s, Utils)
    elseif s.game == "twentyone" then
        DrawTwentyOne(s, Utils, player)
        HintTwentyOne(s, Utils)
    else
        DrawDarts(s, Utils, player)
        HintDarts(s, Utils)
    end
end

return TavernUI
