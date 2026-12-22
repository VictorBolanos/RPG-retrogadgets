-- Fishing journal (fish encyclopedia): one page per fishing spot (BD.fishing.spots)
-- with its species: sprite, name and record size (gameState.fishLog). What you have not caught
-- shows as "???". Opened from the map: A goes from the map to the quest journal and from there to
-- this one (see HandleMapScreen in GameController).

local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local D = require("/Scripts/UI/MgDraw.lua")

local video1, video3 = D.video1, D.video3
local gameFont, fontYellow, fontGreen = D.gameFont, D.fontYellow, D.fontGreen
local C = D.C

local FishLogUI = {}

function FishLogUI:Pages()
    return (BD.fishing or {}).spots or {}
end

-- Species caught at a spot (and how many it has)
function FishLogUI:Count(gameState, spot)
    local n = 0
    for _, name in ipairs(spot.fish or {}) do
        if (gameState.fishLog or {})[name] then n = n + 1 end
    end
    return n, #(spot.fish or {})
end

function FishLogUI:Draw(gameState, page, Utils)
    local pages = self:Pages()
    local spot = pages[page]
    video1:Clear(C.ink)
    D.Panel(0, 0, 127, 63, C.water)
    if not spot then return end
    D.Centered(Utils, video1, 2, fontYellow, spot.name)
    local fishLog = gameState.fishLog or {}
    for i, name in ipairs(spot.fish or {}) do
        local y = 11 + (i - 1) * 17
        video1:FillRect(vec2(4, y), vec2(123, y + 15), C.ink)
        local size = fishLog[name]
        local data = Utils:GetItemData(name)
        if size and data and BD.sheets.items then
            video1:DrawSprite(vec2(8, y + 4), BD.sheets.items, data.spr[1], data.spr[2], color.white, color.clear)
            Utils:Tprint(video1, vec2(22, y + 2), gameFont, nil, nil, nil, name, nil, 15)
            Utils:Tprint(video1, vec2(22, y + 9), fontGreen, nil, nil, nil, Lang:F("Record: %s cm", tostring(size)), nil, 24)
        else
            -- Not caught: silhouette (box with "?") and hidden name
            video1:DrawRect(vec2(7, y + 3), vec2(16, y + 12), C.gray)
            Utils:Tprint(video1, vec2(10, y + 5), gameFont, nil, nil, nil, "?")
            Utils:Tprint(video1, vec2(22, y + 2), gameFont, nil, nil, nil, "???", nil, 15)
            Utils:Tprint(video1, vec2(22, y + 9), gameFont, nil, nil, nil, "Not caught yet", nil, 24)
        end
    end

    video3:Clear(color.black)
    D.HintRow(Utils, 1, 0, Lang:F("Place %s of %s", tostring(page), tostring(#pages)))
    D.HintRow(Utils, 15, 1, "Back to the map")
    local n, total = self:Count(gameState, spot)
    D.Footer(Utils, Lang:F("Logged: %s of %s", tostring(n), tostring(total)), n == total and fontGreen or fontYellow)
end

return FishLogUI
