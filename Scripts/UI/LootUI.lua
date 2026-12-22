-- Drawing of the lock (lockpicks) and the loot screen (the logic is in Scripts/Core/Loot.lua).
-- video1: full screen. video3: which buttons to press.

local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local Loot = require("/Scripts/Core/Loot.lua")
local D = require("/Scripts/UI/MgDraw.lua")

local video1, video3 = D.video1, D.video3
local gameFont, fontYellow, fontRed, fontGreen = D.gameFont, D.fontYellow, D.fontRed, D.fontGreen
local C = D.C

local LootUI = {}

local TRACK_X, TRACK_Y = 32, 34   -- slot of the lock (Loot.TRACK_W x 7)

---------------------------------------------------------------------------
-- Lock

-- Pins: a rectangle per pin; the set ones, up and green
local function DrawPins(s)
    local n = s.pins or ((s.level or 1) + 2)
    local w = 8
    local x0 = 64 - math.floor((n * (w + 3) - 3) / 2)
    for i = 1, n do
        local x = x0 + (i - 1) * (w + 3)
        local set = i <= (s.set or 0)
        local top = set and 12 or 16
        video1:FillRect(vec2(x, 11), vec2(x + w - 1, 27), C.darkWood)
        video1:FillRect(vec2(x + 2, top), vec2(x + w - 3, top + 9), set and C.green or (i == (s.set or 0) + 1 and C.yellow or C.gray))
    end
end

local function DrawTrack(s)
    local x2 = TRACK_X + Loot.TRACK_W - 1
    video1:FillRect(vec2(TRACK_X - 2, TRACK_Y - 2), vec2(x2 + 2, TRACK_Y + 8), C.darkWood)
    video1:FillRect(vec2(TRACK_X, TRACK_Y), vec2(x2, TRACK_Y + 6), C.ink)
    if s.phase == "pick" then
        local zx = TRACK_X + s.zoneX
        video1:FillRect(vec2(zx, TRACK_Y), vec2(zx + s.zoneW - 1, TRACK_Y + 6), C.yellow)
        -- Pick: white line with the tip over the slot
        local px = TRACK_X + math.floor(s.pickX + 0.5)
        video1:FillRect(vec2(px, TRACK_Y - 3), vec2(px, TRACK_Y + 9), C.white)
        video1:FillRect(vec2(px - 1, TRACK_Y + 9), vec2(px + 1, TRACK_Y + 10), C.lightGray)
    end
end

local function DrawLock(s, Utils, player)
    video1:Clear(C.ink)
    D.Panel(0, 0, 127, 63, C.brown)
    D.Centered(Utils, video1, 2, fontYellow, s.title or "LOCKPICKING")
    DrawPins(s)
    DrawTrack(s)
    local font = s.good == true and fontGreen or s.good == false and fontRed or gameFont
    if s.phase == "rules" then
        D.Centered(Utils, video1, 46, gameFont, Lang:F("Lock level %s. Pins: %s", tostring(s.level or 1), tostring((s.level or 1) + 2)))
    elseif s.phase == "open" then
        D.Centered(Utils, video1, 46, fontGreen, "Click! It opens.")
    else
        D.Centered(Utils, video1, 46, font, s.message or "")
    end
    local stats = player.stats or {}
    Utils:Tprint(video1, vec2(4, 55), fontYellow, nil, nil, nil, Lang:F("Picks %s", tostring(Loot:Picks(player))), nil, 14)
    D.Right(Utils, video1, 123, 55, fontYellow, Lang:F("DEX %s", tostring(stats.dexterity or 0)))
end

local function HintLock(s, Utils, player)
    if s.phase == "rules" or s.phase == "fail" then
        if Loot:Picks(player) > 0 then
            D.HintRow(Utils, 1, 4, "Start picking")
        else
            D.HintRow(Utils, 1, nil, "No lockpicks!", fontRed)
        end
        D.HintRow(Utils, 15, 5, "Leave it")
    elseif s.phase == "pick" then
        D.HintRow(Utils, 1, 4, "Set the pin")
        D.HintRow(Utils, 15, 5, "Give up")
    else
        D.HintRow(Utils, 1, nil, "...")
    end
    D.Footer(Utils, "Missing breaks a pick.")
end

---------------------------------------------------------------------------
-- Loot

-- Hand drawn 18x14 chest: wood, straps and a golden lock
local function DrawChest(x, y)
    video1:FillRect(vec2(x, y + 4), vec2(x + 17, y + 13), C.wood)
    video1:FillRect(vec2(x + 1, y), vec2(x + 16, y + 4), C.midRed)
    video1:DrawRect(vec2(x, y + 4), vec2(x + 17, y + 13), C.darkWood)
    video1:DrawLine(vec2(x + 1, y), vec2(x + 16, y), C.darkWood)
    video1:FillRect(vec2(x + 4, y), vec2(x + 5, y + 13), C.yellow)
    video1:FillRect(vec2(x + 12, y), vec2(x + 13, y + 13), C.yellow)
    video1:FillRect(vec2(x + 8, y + 5), vec2(x + 9, y + 7), C.cream)
end

local function DrawLoot(s, Utils)
    video1:Clear(C.ink)
    D.Panel(0, 0, 127, 63)
    DrawChest(5, 4)
    Utils:Tprint(video1, vec2(28, 4), fontYellow, nil, nil, nil, s.title or "Treasure!", nil, 24)
    if (s.gold or 0) > 0 then
        Utils:Tprint(video1, vec2(28, 11), fontYellow, nil, nil, nil, Lang:F("%s gold", tostring(s.gold)), nil, 24)
    end
    local items = s.items or {}
    if #items == 0 and (s.gold or 0) == 0 then
        Utils:Tprint(video1, vec2(28, 11), gameFont, nil, nil, nil, "It's empty.", nil, 24)
    end
    -- Two columns of 3 rows of 14 px: 8x8 icon with the amount over its corner (as in the
    -- inventory) and the name in up to 2 lines of 12, centred on the icon
    for i = 1, math.min(#items, Loot.MAX_ROWS) do
        local it = items[i]
        local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
        local x, y = 5 + col * 61, 19 + row * 14
        local data = Utils:GetItemData(it.item)
        if data and BD.sheets.items then
            video1:DrawSprite(vec2(x, y + 3), BD.sheets.items, data.spr[1], data.spr[2], color.white, color.clear)
        end
        if it.qty > 1 then
            Utils:Tprint(video1, vec2(x + (it.qty < 10 and 6 or 2), y + 7), fontYellow, nil, nil, nil, tostring(it.qty))
        end
        local lines = {}
        for line in Utils:WrapText(Lang:T(it.item), 12):gmatch("[^\n]+") do
            if #lines < 2 then table.insert(lines, line) end
        end
        local top = #lines == 1 and y + 4 or y
        for n, line in ipairs(lines) do
            Utils:Tprint(video1, vec2(x + 10, top + (n - 1) * 7), gameFont, nil, nil, nil, line, nil, 12)
        end
    end
end

local function HintLoot(s, Utils)
    D.HintRow(Utils, 1, 4, "Take all", fontYellow)
    local items = s.items or {}
    if #items > 0 then
        D.Footer(Utils, Lang:F("%s items", tostring(#items)), gameFont)
    end
end

function LootUI:Draw(s, Utils, player)
    video3:Clear(color.black)
    if s.game == "loot" then
        DrawLoot(s, Utils)
        HintLoot(s, Utils)
    else
        DrawLock(s, Utils, player)
        HintLock(s, Utils, player)
    end
end

return LootUI
