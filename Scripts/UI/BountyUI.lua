-- Drawing of the bounty board (the logic is in Scripts/Core/Bounty.lua).
-- video1: cork board with one notice per row (enemy sprite, name, progress and pay).
-- video3: which buttons to press and the message of the last attempt.

local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local Bounty = require("/Scripts/Core/Bounty.lua")
local D = require("/Scripts/UI/MgDraw.lua")

local video1, video3 = D.video1, D.video3
local gameFont, fontYellow, fontRed, fontGreen = D.gameFont, D.fontYellow, D.fontRed, D.fontGreen
local C = D.C

local BountyUI = {}

local ROW_Y, ROW_H = 11, 17

local function DrawNotice(Utils, gameState, b, y, selected)
    local state, n = Bounty:State(gameState, b)
    local paper = state == "done" and C.lightGray or C.paper
    video1:FillRect(vec2(3, y), vec2(124, y + ROW_H - 2), paper)
    if selected then
        video1:DrawRect(vec2(2, y - 1), vec2(125, y + ROW_H - 1), C.yellow)
    end
    -- Red pin
    video1:FillRect(vec2(63, y), vec2(64, y + 1), C.red)
    -- Enemy (16x16, frame 0)
    local e = Bounty:Enemy(b.enemy)
    if e and BD.sheets.enemies then
        video1:DrawSprite(vec2(5, y), BD.sheets.enemies, e.spriteCol or 0, e.spriteRow or 0, color.white, color.clear)
    end
    Utils:Tprint(video1, vec2(23, y + 1), gameFont, nil, nil, nil, b.enemy, nil, 15)
    local progress = Lang:F("%s/%s", tostring(n), tostring(b.count))
    local label = state == "new" and Lang:F("Wanted: %s", tostring(b.count))
        or state == "done" and "Paid" or progress
    Utils:Tprint(video1, vec2(23, y + 8), state == "ready" and fontGreen or gameFont, nil, nil, nil, label, nil, 15)
    D.Right(Utils, video1, 122, y + 1, fontRed, Lang:F("%sg", tostring(b.gold or 0)))
    D.Right(Utils, video1, 122, y + 8, gameFont, Lang:F("%s EXP", tostring(b.exp or 0)))
end

function BountyUI:Draw(s, Utils, player)
    local board = Bounty:Board(s)
    local list = board.list or {}
    local gameState = s.gameStateRef
    video1:Clear(C.ink)
    D.Panel(0, 0, 127, 63, C.wood)
    D.Centered(Utils, video1, 2, fontYellow, board.title or "BOUNTIES")
    for i = 1, math.min(#list, 3) do
        DrawNotice(Utils, gameState or {}, list[i], ROW_Y + (i - 1) * ROW_H, i == (s.index or 1))
    end

    video3:Clear(color.black)
    local b = list[s.index or 1]
    local state = b and gameState and Bounty:State(gameState, b) or "new"
    if state == "new" then
        D.HintRow(Utils, 1, 4, "Take bounty")
    elseif state == "ready" then
        D.HintRow(Utils, 1, 4, "Claim reward", fontYellow)
    else
        D.HintRow(Utils, 1, 6, "Choose a notice")
    end
    D.HintRow(Utils, 15, 5, "Leave")
    if s.message then
        D.Footer(Utils, s.message, s.good == true and fontGreen or s.good == false and fontRed or fontYellow)
    else
        D.Footer(Utils, "Kills count once taken.", gameFont)
    end
end

return BountyUI
