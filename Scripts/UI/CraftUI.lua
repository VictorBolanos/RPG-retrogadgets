-- Drawing of the crafting minigames (the logic is in Scripts/Core/Craft.lua).
-- video1: full screen. video3: which buttons to press.
--   Title (y=2), result item (y=11), the game (y=18..45), feedback (y=47) and a bottom row
--   with the step and DEX (y=55). The marks of the steps already played sit at the top right.

local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local Craft = require("/Scripts/Core/Craft.lua")
local D = require("/Scripts/UI/MgDraw.lua")

local video1, video3 = D.video1, D.video3
local gameFont, fontYellow, fontRed, fontGreen = D.gameFont, D.fontYellow, D.fontRed, D.fontGreen
local C = D.C

local CraftUI = {}

local TRACK_X, TRACK_Y = 24, 30          -- forge: iron bar (Craft.TRACK_W x 6)
local FLASK_X, FLASK_TOP = 57, 19        -- alchemy: flask inside (14 x Craft.FLASK_H)
local FLASK_W = 14
local THREAD_X, THREAD_Y = 24, 41        -- sewing: thread (time left), 80 x 3

local RULES = {
    forge = {"Z when the hammer is", "over the glowing mark."},
    alchemy = {"Hold Z to pour, let go", "inside the gold band."},
    sewing = {"Press the arrow shown", "before the thread ends."},
}

local MARK_COLORS = {[0] = C.red, [1] = C.yellow, [2] = C.green}
local FEEDBACK = {[0] = {"Miss!", fontRed}, [1] = {"Good", fontYellow}, [2] = {"Perfect!", fontGreen}}

---------------------------------------------------------------------------
-- Common pieces

local function ResultName(s)
    return (s.recipe.name:gsub(" Recipe", ""))
end

-- Bonus this recipe can earn (the same rule as Craft.lua Finish)
function CraftUI:BonusText(s, Utils)
    local data = Utils:GetItemData(ResultName(s))
    if not data then return "" end
    if data.type == "consumable" then return "Good: +1 unit." end
    if data.type == "weapon" or (data.type == "armor" and data.subType ~= "accesory") then
        return "Perfect: free forge +1."
    end
    return "Perfect: +1 unit."
end

local function DrawItem(s, Utils, x, y)
    local name = ResultName(s)
    local data = Utils:GetItemData(name)
    if data and BD.sheets.items then
        video1:DrawSprite(vec2(x, y - 1), BD.sheets.items, data.spr[1], data.spr[2], color.white, color.clear)
    end
    Utils:Tprint(video1, vec2(x + 10, y), gameFont, nil, nil, nil, Lang:T(name), nil, 20)
end

-- One square per step: played ones in the colour of their score, the rest grey
local function DrawMarks(s)
    for i = 1, Craft.STEPS do
        local x = 104 + (i - 1) * 7
        local points = (s.marks or {})[i]
        video1:FillRect(vec2(x, 10), vec2(x + 4, 14), points and MARK_COLORS[points] or C.gray)
    end
end

local function DrawFrame(s, Utils, player)
    video1:Clear(C.ink)
    D.Panel(0, 0, 127, 63, C.ink)
    D.Centered(Utils, video1, 2, fontYellow, Craft.TITLES[s.kind] or "CRAFTING")
    DrawItem(s, Utils, 4, 11)
    DrawMarks(s)
    local stats = player.stats or {}
    if s.phase ~= "rules" and s.phase ~= "done" then
        Utils:Tprint(video1, vec2(4, 55), fontYellow, nil, nil, nil,
            Lang:F("Step %s/%s", tostring(math.max(1, s.step or 1)), tostring(Craft.STEPS)), nil, 14)
    end
    D.Right(Utils, video1, 123, 55, fontYellow, Lang:F("DEX %s", tostring(stats.dexterity or 0)))
end

local function DrawFeedback(s, Utils)
    if s.phase ~= "feedback" then return end
    local f = FEEDBACK[s.last or 0]
    local text = f[1]
    if s.spilled and (s.last or 0) == 0 then text = "Spilled!" end
    D.Centered(Utils, video1, 47, f[2], text)
end

---------------------------------------------------------------------------
-- Forge: hammer over the bar

local function DrawForge(s)
    local x2 = TRACK_X + Craft.TRACK_W - 1
    video1:FillRect(vec2(TRACK_X - 2, TRACK_Y - 2), vec2(x2 + 2, TRACK_Y + 7), C.darkWood)
    video1:FillRect(vec2(TRACK_X, TRACK_Y), vec2(x2, TRACK_Y + 5), C.darkRed)
    -- Glowing mark: orange zone with the yellow sweet spot in the middle
    local gx1 = TRACK_X + math.floor(s.center - s.goodW / 2 + 0.5)
    local px1 = TRACK_X + math.floor(s.center - s.perfectW / 2 + 0.5)
    video1:FillRect(vec2(gx1, TRACK_Y), vec2(gx1 + s.goodW - 1, TRACK_Y + 5), C.orange)
    video1:FillRect(vec2(px1, TRACK_Y), vec2(px1 + s.perfectW - 1, TRACK_Y + 5), C.yellow)
    -- Anvil under the bar
    video1:FillRect(vec2(48, TRACK_Y + 8), vec2(79, TRACK_Y + 10), C.gray)
    video1:FillRect(vec2(58, TRACK_Y + 11), vec2(69, TRACK_Y + 14), C.gray)
    -- Hammer: handle and head above the bar
    local hx = TRACK_X + math.floor(s.pos + 0.5)
    local down = s.phase == "feedback"
    local top = down and TRACK_Y - 6 or TRACK_Y - 11
    video1:FillRect(vec2(hx - 3, top), vec2(hx + 3, top + 3), C.lightGray)
    video1:FillRect(vec2(hx, top - 4), vec2(hx, top - 1), C.wood)
end

---------------------------------------------------------------------------
-- Alchemy: vertical flask

local function DrawAlchemy(s)
    local x1, x2 = FLASK_X, FLASK_X + FLASK_W - 1
    local bottom = FLASK_TOP + Craft.FLASK_H - 1
    -- Glass
    video1:DrawRect(vec2(x1 - 1, FLASK_TOP - 1), vec2(x2 + 1, bottom + 1), C.lightGray)
    video1:FillRect(vec2(x1, FLASK_TOP), vec2(x2, bottom), C.ink)
    -- Band (level counted from the bottom): marks on both sides of the flask
    local gTop = bottom - math.floor(s.center + s.goodW / 2 + 0.5)
    local pTop = bottom - math.floor(s.center + s.perfectW / 2 + 0.5)
    for _, sx in ipairs({x1 - 5, x2 + 3}) do
        video1:FillRect(vec2(sx, gTop), vec2(sx + 2, gTop + s.goodW - 1), C.orange)
        video1:FillRect(vec2(sx, pTop), vec2(sx + 2, pTop + s.perfectW - 1), C.yellow)
    end
    -- Liquid with a lighter surface line
    local level = math.floor((s.level or 0) + 0.5)
    if level > 0 then
        video1:FillRect(vec2(x1, bottom - level + 1), vec2(x2, bottom), C.green)
        video1:DrawLine(vec2(x1, bottom - level + 1), vec2(x2, bottom - level + 1), C.cream)
    end
    -- Pouring stream from the spout
    if s.pouring and s.phase == "play" then
        video1:FillRect(vec2(x1 + 6, FLASK_TOP - 4), vec2(x1 + 7, bottom - level), C.green)
    end
end

---------------------------------------------------------------------------
-- Sewing: arrow and thread

local function DrawArrow(cx, cy, dir, col)
    local d = Craft.DIRS[dir]
    local dx, dy = d[1], -d[2]      -- screen y grows downwards
    if dx ~= 0 then
        local tail = cx - 6 * dx
        video1:FillRect(vec2(math.min(tail, cx), cy - 2), vec2(math.max(tail, cx), cy + 2), col)
        video1:FillTriangle(vec2(cx + 7 * dx, cy), vec2(cx, cy - 6), vec2(cx, cy + 6), col)
    else
        local tail = cy - 6 * dy
        video1:FillRect(vec2(cx - 2, math.min(tail, cy)), vec2(cx + 2, math.max(tail, cy)), col)
        video1:FillTriangle(vec2(cx, cy + 7 * dy), vec2(cx - 6, cy), vec2(cx + 6, cy), col)
    end
end

local function DrawSewing(s)
    -- Cloth with the stitches done so far
    video1:FillRect(vec2(20, 18), vec2(107, 38), C.paper)
    video1:DrawRect(vec2(20, 18), vec2(107, 38), C.wood)
    for i, points in ipairs(s.marks or {}) do
        local x = 24 + (i - 1) * 6
        video1:DrawLine(vec2(x, 21), vec2(x + 3, 21), points > 0 and C.brown or C.red)
    end
    if s.phase == "play" or s.phase == "feedback" then
        DrawArrow(64, 29, s.want or 1, s.phase == "feedback" and C.gray or C.midRed)
    end
    -- Thread: time left (green while a fast press is still perfect)
    local w = Craft.TRACK_W
    video1:FillRect(vec2(THREAD_X, THREAD_Y), vec2(THREAD_X + w - 1, THREAD_Y + 2), C.darkWood)
    if s.phase == "play" and (s.window or 0) > 0 then
        local left = math.max(0, s.timer / s.window)
        local fill = math.floor(w * left + 0.5)
        if fill > 0 then
            video1:FillRect(vec2(THREAD_X, THREAD_Y), vec2(THREAD_X + fill - 1, THREAD_Y + 2),
                left >= 0.55 and C.green or C.yellow)
        end
    end
end

local DRAW = {forge = DrawForge, alchemy = DrawAlchemy, sewing = DrawSewing}

---------------------------------------------------------------------------
-- Screens

local function DrawRules(s, Utils)
    local lines = RULES[s.kind] or RULES.forge
    D.Centered(Utils, video1, 22, gameFont, lines[1])
    D.Centered(Utils, video1, 29, gameFont, lines[2])
    D.Centered(Utils, video1, 40, fontGreen, CraftUI:BonusText(s, Utils))
end

local TIER_TEXT = {perfect = {"Perfect work!", fontGreen}, good = {"Good work!", fontYellow}, plain = {"Plain work.", gameFont}}

local function DrawDone(s, Utils)
    if not s.ok then
        D.Centered(Utils, video1, 26, fontRed, s.message or "")
        return
    end
    local t = TIER_TEXT[s.tier] or TIER_TEXT.plain
    D.Centered(Utils, video1, 22, t[2], t[1])
    local name = Lang:T(s.result or ResultName(s))
    if (s.amount or 1) > 1 then
        D.Centered(Utils, video1, 31, gameFont, Lang:F("You made %s x%s", name, tostring(s.amount)))
    else
        D.Centered(Utils, video1, 31, gameFont, Lang:F("You made %s", name))
    end
    if s.temper then
        D.Centered(Utils, video1, 40, fontGreen, Lang:F("Masterwork! +%s", tostring(s.temper)))
    end
end

local function DrawHint(s, Utils)
    if s.phase == "rules" then
        D.HintRow(Utils, 1, 4, "Start")
        D.HintRow(Utils, 15, 5, "Skip (plain)")
    elseif s.phase == "done" then
        D.HintRow(Utils, 1, 4, "Continue")
    elseif s.kind == "sewing" then
        D.HintRow(Utils, 1, 0, "Match the arrow")
        D.HintRow(Utils, 15, 5, "Skip (plain)")
    else
        D.HintRow(Utils, 1, 4, s.kind == "alchemy" and "Hold to pour" or "Strike")
        D.HintRow(Utils, 15, 5, "Skip (plain)")
    end
    if s.phase ~= "done" then
        D.Footer(Utils, "A miss still crafts it.")
    end
end

function CraftUI:Draw(s, Utils, player)
    s.kind = s.kind or Craft:KindOf(s.recipe) or "forge"
    video3:Clear(color.black)
    DrawFrame(s, Utils, player)
    if s.phase == "play" or s.phase == "feedback" then
        DRAW[s.kind](s)
        DrawFeedback(s, Utils)
    elseif s.phase == "done" then
        DrawDone(s, Utils)
    else
        DrawRules(s, Utils)
    end
    DrawHint(s, Utils)
end

return CraftUI
