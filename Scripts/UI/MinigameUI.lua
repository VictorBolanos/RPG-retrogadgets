-- Minigame drawing (the logic is in Scripts/Core/Minigame.lua).
-- video1: the game full screen (covers the HUD). video3: which buttons to press.
-- Texts are English keys: Tprint translates them (see C1Lang / Lang).

local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local Minigame = require("/Scripts/Core/Minigame.lua")

local D = require("/Scripts/UI/MgDraw.lua")
local TavernUI = require("/Scripts/UI/TavernUI.lua")
local TavernGames = require("/Scripts/Core/TavernGames.lua")
local LootUI = require("/Scripts/UI/LootUI.lua")
local BountyUI = require("/Scripts/UI/BountyUI.lua")
local CraftUI = require("/Scripts/UI/CraftUI.lua")

local video1, video3 = D.video1, D.video3
local gameFont, fontYellow, fontRed, fontGreen = D.gameFont, D.fontYellow, D.fontRed, D.fontGreen
local C = D.C
local Centered, Blink, HintRow = D.Centered, D.Blink, D.HintRow

local MinigameUI = {}

---------------------------------------------------------------------------
-- Fishing
local BAR_X, BAR_Y = 58, 4          -- corner of the bar's water (16 x BAR_H)
local BAR_W = 16
local METER_X = 78                  -- catch bar (6 px wide)

local function DrawFishBar(s, Utils)
    local h = Minigame.BAR_H
    -- Wooden frame and water with dotted waves (ordered dither)
    video1:FillRect(vec2(BAR_X - 2, BAR_Y - 2), vec2(BAR_X + BAR_W + 1, BAR_Y + h + 1), C.wood)
    video1:FillRect(vec2(BAR_X, BAR_Y), vec2(BAR_X + BAR_W - 1, BAR_Y + h - 1), C.water)
    for row = 6, h - 2, 8 do
        local shift = (math.floor(row / 8) % 2) * 2
        for x = shift, BAR_W - 1, 4 do
            video1:SetPixel(vec2(BAR_X + x, BAR_Y + row), C.wave)
        end
    end

    if s.phase == "reel" then
        -- Box: light green with the fish inside, dark if it is outside
        local by = BAR_Y + math.floor(s.boxY + 0.5)
        local bh = Minigame.BOX_H
        video1:FillRect(vec2(BAR_X, by), vec2(BAR_X + BAR_W - 1, by + bh - 1), s.inside and C.feltEdge or C.felt)
        video1:DrawRect(vec2(BAR_X, by), vec2(BAR_X + BAR_W - 1, by + bh - 1), C.green)
        -- Fish (always the same sprite: what it was shows at the end)
        local fy = BAR_Y + math.floor(s.fishY + 0.5)
        local fish = Utils:GetItemData("Fish")
        if BD.sheets.items and fish then
            video1:DrawSprite(vec2(BAR_X + 4, fy), BD.sheets.items, fish.spr[1], fish.spr[2], color.white, color.clear)
        end
    elseif s.phase == "wait" or s.phase == "bite" then
        -- Float on the surface; on a bite it sinks and a "!" pops up
        local cy = BAR_Y + 2 + ((s.phase == "bite" or Blink(1.5)) and 1 or 0)
        video1:FillRect(vec2(BAR_X + 6, cy), vec2(BAR_X + 9, cy + 3), C.red)
        video1:FillRect(vec2(BAR_X + 6, cy + 2), vec2(BAR_X + 9, cy + 3), C.white)
    end

    -- Catch bar: fills from the bottom up (red, yellow, green)
    video1:FillRect(vec2(METER_X - 1, BAR_Y - 2), vec2(METER_X + 6, BAR_Y + h + 1), C.wood)
    video1:FillRect(vec2(METER_X, BAR_Y), vec2(METER_X + 5, BAR_Y + h - 1), C.ink)
    local p = s.phase == "reel" and s.progress or (s.result == "caught" or s.result == "full") and 1 or 0
    local fill = math.floor(p * h + 0.5)
    if fill > 0 then
        local col = p >= 0.66 and C.green or p >= 0.33 and C.yellow or C.red
        video1:FillRect(vec2(METER_X, BAR_Y + h - fill), vec2(METER_X + 5, BAR_Y + h - 1), col)
    end
end

-- Left panel: the rules always in view (13 characters per line)
local function DrawFishRules(Utils)
    Utils:Tprint(video1, vec2(2, 2), fontYellow, nil, nil, nil, "FISHING", nil, 13)
    Utils:Tprint(video1, vec2(2, 13), fontYellow, nil, nil, nil, "Hold Z:", nil, 13)
    Utils:Tprint(video1, vec2(2, 20), gameFont, nil, nil, nil, "box goes up", nil, 13)
    Utils:Tprint(video1, vec2(2, 30), fontYellow, nil, nil, nil, "Let go:", nil, 13)
    Utils:Tprint(video1, vec2(2, 37), gameFont, nil, nil, nil, "box falls", nil, 13)
    Utils:Tprint(video1, vec2(2, 47), fontGreen, nil, nil, nil, "Fish in box", nil, 13)
    Utils:Tprint(video1, vec2(2, 54), fontGreen, nil, nil, nil, "fills bar", nil, 13)
end

-- Right panel (x 87-127, 10 characters): what is happening now
local function DrawFishStatus(s, Utils)
    local x = 88
    if s.phase == "ready" then
        Utils:Tprint(video1, vec2(x, 20), fontYellow, nil, nil, nil, "Press Z", nil, 10)
        Utils:Tprint(video1, vec2(x, 27), gameFont, nil, nil, nil, "to cast", nil, 10)
    elseif s.phase == "wait" then
        Utils:Tprint(video1, vec2(x, 24), gameFont, nil, nil, nil, "Wait...", nil, 10)
    elseif s.phase == "bite" then
        if Blink(6) then
            Utils:Tprint(video1, vec2(x, 24), fontYellow, nil, nil, nil, "BITE!", nil, 10)
        end
    elseif s.phase == "reel" then
        local pct = math.floor(s.progress * 100 + 0.5)
        Utils:Tprint(video1, vec2(x, 16), s.inside and fontGreen or fontRed, nil, nil, nil,
            s.inside and "Reeling!" or "Catch it!", nil, 10)
        Utils:Tprint(video1, vec2(x, 26), fontYellow, nil, nil, nil, tostring(pct) .. "%", nil, 10)
    elseif s.phase == "result" then
        if s.result == "lost" then
            Utils:Tprint(video1, vec2(x, 16), fontRed, nil, nil, nil, "It got away!", nil, 10)
        else
            local data = Utils:GetItemData(s.resultItem)
            if data and BD.sheets.items then
                video1:DrawSprite(vec2(x, 12), BD.sheets.items, data.spr[1], data.spr[2], color.white, color.clear)
            end
            Utils:Tprint(video1, vec2(x, 22), s.result == "full" and fontRed or fontGreen, nil, nil, nil,
                s.result == "full" and "Bag full!" or "Caught!", nil, 10)
            -- The name takes up to 2 lines of 10 (y=29 and 36); below, the size, which
            -- alternates with "Record!" when it beats the journal
            Utils:Tprint(video1, vec2(x, 29), gameFont, nil, nil, nil, s.resultItem, nil, 10)
            if s.resultSize then
                if s.record and Blink(1) then
                    Utils:Tprint(video1, vec2(x, 44), fontGreen, nil, nil, nil, "Record!", nil, 10)
                else
                    Utils:Tprint(video1, vec2(x, 44), fontYellow, nil, nil, nil, tostring(s.resultSize) .. " cm", nil, 10)
                end
            end
        end
    end
    Utils:Tprint(video1, vec2(x, 55), gameFont, nil, nil, nil, Lang:F("Casts: %s", tostring(s.casts or 0)), nil, 10)
end

local function DrawFishHint(s, Utils)
    if s.phase == "ready" then
        HintRow(Utils, 1, 4, "Cast line")
        HintRow(Utils, 15, 5, "Stop fishing")
    elseif s.phase == "wait" then
        HintRow(Utils, 1, nil, "Wait for a bite...")
        HintRow(Utils, 15, 5, "Stop fishing")
    elseif s.phase == "bite" then
        HintRow(Utils, 1, nil, "Bite! Get ready!", fontYellow)
        HintRow(Utils, 15, nil, "Hold Z = box up")
    elseif s.phase == "reel" then
        HintRow(Utils, 1, 4, "Hold = box up")
        HintRow(Utils, 15, nil, "Let go = box down")
        Utils:Tprint(video3, vec2(2, 29), fontGreen, nil, nil, nil, "Keep fish in box!", nil, 24)
        return
    elseif s.phase == "result" then
        if s.casts > 0 then
            HintRow(Utils, 1, 4, "Cast again")
        else
            HintRow(Utils, 1, 4, "Leave")
        end
        HintRow(Utils, 15, 5, "Stop fishing")
    end
    Utils:Tprint(video3, vec2(2, 29), fontYellow, nil, nil, nil,
        s.casts > 0 and Lang:F("Casts left: %s", tostring(s.casts)) or "No casts left", nil, 24)
end

function MinigameUI:DrawFishing(s, Utils)
    video1:Clear(C.ink)
    DrawFishRules(Utils)
    DrawFishBar(s, Utils)
    DrawFishStatus(s, Utils)
    video3:Clear(color.black)
    DrawFishHint(s, Utils)
end

---------------------------------------------------------------------------
-- Cards: Higher or Lower
local CARD_W, CARD_H = 22, 30
local CARD_Y = 11
local LEFT_X, RIGHT_X = 26, 80

local function DrawCard(x, y, n)
    D.DrawCard(x, y, n, CARD_W, CARD_H, 3)
end

-- 7 px yellow arrow between the cards: up (dir 1) or down (dir -1)
local function DrawArrow(cx, cy, dir)
    for i = 0, 3 do
        local y = dir > 0 and cy - 2 + i or cy + 2 - i
        video1:FillRect(vec2(cx - i, y), vec2(cx + i, y), C.yellow)
    end
    video1:FillRect(vec2(cx - 1, dir > 0 and cy + 2 or cy - 5), vec2(cx + 1, dir > 0 and cy + 5 or cy - 2), C.yellow)
end

local DrawTable = D.Table

local function DrawCardRules(s, Utils, player)
    Centered(Utils, video1, 2, fontYellow, "HIGHER OR LOWER")
    Utils:Tprint(video1, vec2(3, 11), gameFont, nil, nil, nil,
        "Guess if the next card is HIGHER or LOWER. Each right guess doubles the pot. A miss loses it. Take the pot any time.",
        nil, 30)
    Utils:Tprint(video1, vec2(3, 48), fontYellow, nil, nil, nil,
        Lang:F("Bet: %s gold. Cards 1 to 9.", tostring(s.bet)), nil, 30)
    TavernUI:Purses(Utils, s, player, 56)
end

local function DrawCardGame(s, Utils, player)
    if s.patron then
        -- Title on the left, the patron and their purse on the right
        Utils:Tprint(video1, vec2(3, 2), fontYellow, nil, nil, nil, "HIGHER OR LOWER", nil, 16)
        D.Right(Utils, video1, 125, 2, gameFont,
            Lang:F("%s: %s", TavernGames.HouseName(s), tostring(TavernGames:Bank(s))))
    else
        Centered(Utils, video1, 2, fontYellow, "HIGHER OR LOWER")
    end
    DrawCard(LEFT_X, CARD_Y, s.card)
    local revealed = s.phase == "reveal" and s.next or nil
    DrawCard(RIGHT_X, CARD_Y, revealed)
    -- Between the cards: "?" while you choose, or the arrow of what you chose
    if s.phase == "reveal" and s.dir then
        DrawArrow(63, 26, s.dir)
    elseif s.phase == "guess" and Blink(2) then
        Utils:Tprint(video1, vec2(62, 23), fontYellow, nil, nil, nil, "?")
    end

    -- Message: green if it goes well, red if it goes badly
    local font = s.good == true and fontGreen or s.good == false and fontRed or gameFont
    Centered(Utils, video1, 45, font, s.message or "")

    -- Footer: pot, hits (4 boxes) and your gold
    Utils:Tprint(video1, vec2(3, 55), fontYellow, nil, nil, nil, Lang:F("Pot %s", tostring(s.pot or 0)), nil, 12)
    for i = 1, Minigame.CARD_MAX_WINS do
        local x = 52 + (i - 1) * 6
        if i <= (s.wins or 0) then
            video1:FillRect(vec2(x, 56), vec2(x + 3, 59), C.yellow)
        else
            video1:DrawRect(vec2(x, 56), vec2(x + 3, 59), C.feltEdge)
        end
    end
    local gold = Lang:F("Gold %s", tostring(player.gold))
    Utils:Tprint(video1, vec2(125 - #gold * 4, 55), fontYellow, nil, nil, nil, gold, nil, 14)
end

local function DrawCardHint(s, Utils)
    if s.phase == "rules" then
        HintRow(Utils, 1, 4, "Deal")
        HintRow(Utils, 15, 5, "Leave")
    elseif s.phase == "guess" then
        HintRow(Utils, 1, 6, "Up: higher")
        Utils:Tprint(video3, vec2(16, 11), gameFont, nil, nil, nil, "Down: lower", nil, 24)
        if (s.pot or 0) > 0 then
            HintRow(Utils, 15, 4, Lang:F("Take %s gold", tostring(s.pot)), fontYellow)
        else
            HintRow(Utils, 15, 5, "Leave")
        end
    elseif s.phase == "reveal" then
        HintRow(Utils, 1, nil, "...")
    elseif s.phase == "over" then
        HintRow(Utils, 1, 4, "Play again")
        HintRow(Utils, 15, 5, "Leave")
    end
    Utils:Tprint(video3, vec2(2, 29), fontYellow, nil, nil, nil, Lang:F("Bet: %s gold", tostring(s.bet or 0)), nil, 24)
end

function MinigameUI:DrawCards(s, Utils, player)
    DrawTable()
    if s.phase == "rules" or not s.phase then
        DrawCardRules(s, Utils, player)
    else
        DrawCardGame(s, Utils, player)
    end
    video3:Clear(color.black)
    DrawCardHint(s, Utils)
end

function MinigameUI:Draw(s, Utils, player)
    if s.game == "fishing" then
        self:DrawFishing(s, Utils)
    elseif s.game == "cards" then
        self:DrawCards(s, Utils, player)
    elseif s.game == "twentyone" or s.game == "darts" or s.game == "dice" then
        TavernUI:Draw(s, Utils, player)
    elseif s.game == "lockpick" or s.game == "loot" then
        LootUI:Draw(s, Utils, player)
    elseif s.game == "bounty" then
        BountyUI:Draw(s, Utils, player)
    elseif s.game == "craft" then
        CraftUI:Draw(s, Utils, player)
    end
end

return MinigameUI
