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

-- Notice colours: dark parchment so the white text reads well
local NOTE = Color(76, 62, 36)       -- #4c3e24
local NOTE_DONE = Color(62, 53, 70)  -- #3e3546
local NOTE_EDGE = Color(171, 148, 122) -- #ab947a

local function DrawNotice(Utils, gameState, player, b, y, selected)
    local state, n = Bounty:State(gameState, b, player)
    video1:FillRect(vec2(3, y), vec2(124, y + ROW_H - 2), state == "done" and NOTE_DONE or NOTE)
    video1:DrawRect(vec2(3, y), vec2(124, y + ROW_H - 2), selected and C.yellow or NOTE_EDGE)
    -- Red pin
    video1:FillRect(vec2(63, y - 1), vec2(64, y), C.red)
    -- Hunt: the enemy (16x16, frame 0). Delivery: the item (8x8), centred in the same box
    if b.item then
        local data = Utils.GetItemData and Utils:GetItemData(b.item)
        if data and data.spr and BD.sheets.items then
            video1:DrawSprite(vec2(9, y + 4), BD.sheets.items, data.spr[1], data.spr[2], color.white, color.clear)
        end
    else
        local e = Bounty:Enemy(b.enemy)
        if e and BD.sheets.enemies then
            local sheet = (e.sheet == 2 and BD.sheets.enemies2) or BD.sheets.enemies
            video1:DrawSprite(vec2(5, y), sheet, e.spriteCol or 0, e.spriteRow or 0, color.white, color.clear)
        end
    end
    -- Name: one line of 20 (it ends at x=102; the reward is right-aligned from x=106)
    Utils:Tprint(video1, vec2(23, y + 2), state == "done" and fontYellow or gameFont, nil, nil, nil, b.item or b.enemy, nil, 20)
    local progress = Lang:F("%s/%s", tostring(n), tostring(b.count))
    local label
    if state == "new" then
        label = Lang:F(b.item and "Bring: %s" or "Wanted: %s", tostring(b.count))
    elseif state == "done" then
        label = "Paid"
    else
        label = progress
    end
    Utils:Tprint(video1, vec2(23, y + 9), state == "ready" and fontGreen or fontYellow, nil, nil, nil, label, nil, 15)
    D.Right(Utils, video1, 122, y + 2, fontYellow, Lang:F("%sg", tostring(b.gold or 0)))
    D.Right(Utils, video1, 122, y + 9, gameFont, Lang:F("%s EXP", tostring(b.exp or 0)))
end

function BountyUI:Draw(s, Utils, player)
    local board = Bounty:Board(s)
    local list = board.list or {}
    local gameState = s.gameStateRef
    video1:Clear(C.ink)
    D.Panel(0, 0, 127, 63, C.wood)
    D.Centered(Utils, video1, 2, fontYellow, board.title or "BOUNTIES")
    for i = 1, math.min(#list, 3) do
        DrawNotice(Utils, gameState or {}, s.playerRef, list[i], ROW_Y + (i - 1) * ROW_H, i == (s.index or 1))
    end

    video3:Clear(color.black)
    local b = list[s.index or 1]
    local state = b and gameState and Bounty:State(gameState, b, s.playerRef) or "new"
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
        D.Footer(Utils, "Kills count once taken.", fontYellow)
    end
end

return BountyUI
