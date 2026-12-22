-- Drawing of the tavern games (Twenty-One and darts; the logic is in Scripts/Core/TavernGames.lua).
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

local function Gold(Utils, player, y)
    D.Right(Utils, video1, 125, y, fontYellow, Lang:F("Gold %s", tostring(player.gold)))
end

---------------------------------------------------------------------------
-- Twenty-one
local SMALL_W, SMALL_H = 12, 17
local ROW_HOUSE, ROW_YOU = 10, 32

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
        Gold(Utils, player, 55)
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
    D.Centered(Utils, video1, 52, MessageFont(s), s.message or "")
end

local function HintTwentyOne(s, Utils)
    if s.phase == "rules" or s.phase == "over" then
        D.HintRow(Utils, 1, 4, s.phase == "rules" and "Deal" or "Play again")
        D.HintRow(Utils, 15, 5, "Leave")
    elseif s.phase == "play" then
        D.HintRow(Utils, 1, 6, "Up: one more card")
        D.HintRow(Utils, 15, 4, "Stand", fontYellow)
    else
        D.HintRow(Utils, 1, nil, "The house draws...")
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
        local x = math.floor(s.aimX + 0.5)
        video1:DrawLine(vec2(x, cy - 28), vec2(x, cy + 28), C.cream)
    elseif s.phase == "aimY" then
        local x, y = math.floor(s.aimX + 0.5), math.floor(s.aimY + 0.5)
        video1:DrawLine(vec2(x - 28 < 64 and 64 or x - 28, y), vec2(x + 28 > 127 and 127 or x + 28, y), C.cream)
        video1:DrawLine(vec2(x, cy - 28), vec2(x, cy + 28), C.gray)
        video1:FillRect(vec2(x - 1, y - 1), vec2(x + 1, y + 1), C.cream)
    end
end

local function DrawDarts(s, Utils, player)
    video1:Clear(C.ink)
    DrawBoard(s)
    Utils:Tprint(video1, vec2(2, 2), fontYellow, nil, nil, nil, "DARTS", nil, 15)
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
        Utils:Tprint(video1, vec2(2, 52), MessageFont(s), s.message or "", nil, 15)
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

function TavernUI:Draw(s, Utils, player)
    video3:Clear(color.black)
    if s.game == "twentyone" then
        DrawTwentyOne(s, Utils, player)
        HintTwentyOne(s, Utils)
    else
        DrawDarts(s, Utils, player)
        HintDarts(s, Utils)
    end
end

return TavernUI
