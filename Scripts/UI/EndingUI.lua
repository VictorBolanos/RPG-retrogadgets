-- Ending screen of the last chapter (Chapters:HandleChapterEnd with event.ending): the ending
-- card and the credits roll, full screen on video1, with its help on video3.
-- GameController (HandleEnding) calls Start once and Update every tick. Update returns true
-- when the player presses Z on the last screen (back to the title).
--
-- Card (~7.5 s, Z cuts it short after 2 s): the ending's background dimmed, cinema bars,
-- "THE END" typed, the ending's name and its kind (bad, normal or good) with a flash.
-- Roll: the cartridge's logo, the journey's numbers, the endings found, the cast (NPC
-- sprites from the manifest's endingCast) and "Thanks for playing", which stops in the middle.
-- Holding Z speeds the roll up.

local Lang = require("/Scripts/Core/Lang.lua")
local BD = require("/Scripts/Data/BD.lua")
local D = require("/Scripts/UI/MgDraw.lua")

local EndingUI = {}

local video1, video3 = D.video1, D.video3

local CARD_TIME = 7.5    -- seconds of the card
local CARD_SKIP = 2.0    -- Z cuts the card short from here on
local SPEED = 9          -- roll speed in px per second (x5 holding Z)
local STOP_Y = 28        -- the last line of the roll stops here

-- Colours as {r, g, b} so they can be faded (Scale)
local GOLD_RGB, WHITE_RGB = {249, 194, 43}, {255, 255, 255}
local GOLD = Color(249, 194, 43)
local GRAY = Color(155, 171, 178)
local KINDS = {
    bad = {label = "BAD ENDING", rgb = {234, 79, 54}},
    normal = {label = "NORMAL ENDING", rgb = {199, 220, 208}},
    good = {label = "GOOD ENDING", rgb = {249, 194, 43}},
}

local state = nil

local function Scale(rgb, f)
    return Color(math.floor(rgb[1] * f), math.floor(rgb[2] * f), math.floor(rgb[3] * f))
end

-- Centred text in 128 px with a colour (txt already translated)
local function Centered(Utils, y, txt, col, font)
    Utils:Tprint(video1, vec2(math.max(0, 64 - #txt * 2), y), font or D.gameFont, nil, nil, nil, txt, col, 32)
end

-- Lines of the roll: {h = height in px, draw = function(Utils, y)}
local function BuildRoll(info)
    local lines = {}
    local function add(h, draw) table.insert(lines, {h = h, draw = draw}) end
    local function text(txt, col, h, font)
        local t = Lang:T(txt)
        add(h or 9, function(Utils, y) Centered(Utils, y, t, col or color.white, font) end)
    end
    local function gap(h) add(h, nil) end

    if BD.sheets and BD.sheets.title then
        add(34, function(_, y)
            video1:DrawSprite(vec2(29, y), BD.sheets.title, 0, 0, color.white, color.clear)
        end)
    end
    text(state.title, GOLD, 16)
    text("THE JOURNEY", GOLD, 11, D.fontYellow)
    text(Lang:F("Level %s", info.level or 1), GRAY)
    text(Lang:F("Foes slain: %s", info.kills or 0), GRAY)
    text(Lang:F("Gold: %s", info.gold or 0), GRAY)
    text(Lang:F("Endings found: %s/%s", info.found or 1, info.count or 3), GRAY, 22)
    text("CAST", GOLD, 14, D.fontYellow)
    local npcs = BD.npcs or {}
    for _, entry in ipairs(info.cast or {}) do
        local npc = npcs[entry.npc]
        if npc and BD.sheets and BD.sheets.npcs then
            local name = Lang:T(entry.name or npc.name or "")
            local role = entry.role and Lang:T(entry.role)
            add(21, function(Utils, y)
                local frame = math.floor(gdt.CPU0.Time * 2) % 2
                video1:DrawSprite(vec2(22, y), BD.sheets.npcs, npc.spriteCol + frame, npc.spriteRow, color.white, color.clear)
                Utils:Tprint(video1, vec2(42, y + (role and 2 or 5)), D.gameFont, nil, nil, nil, name, color.white, 21)
                if role then
                    Utils:Tprint(video1, vec2(42, y + 9), D.gameFont, nil, nil, nil, role, GRAY, 21)
                end
            end)
        end
    end
    if info.playerName then
        gap(4)
        text(Lang:F("and %s", Lang:T(info.playerName)), color.white, 30)
    end
    text("Thanks for playing", GOLD, 9, D.fontYellow)

    local total = 0
    for _, line in ipairs(lines) do total = total + line.h end
    return lines, total
end

-- ending = {title, kind}; info = {drawBg(tint), level, kills, gold, found, count, cast, playerName}
function EndingUI:Start(ending, info)
    state = {
        title = Lang:T(ending.title or ""), kind = KINDS[ending.kind] and ending.kind or "normal",
        info = info, t = 0, phase = "card", roll = 0, flash = 0,
    }
    state.lines, state.total = BuildRoll(info)
    video3:Clear(color.black)
end

function EndingUI:Active()
    return state ~= nil
end

function EndingUI:Stop()
    state = nil
end

local function DrawCard(Utils, s)
    local t = s.t
    local fade = math.min(1, t / 0.8)
    if t > CARD_TIME - 0.6 then fade = math.max(0, (CARD_TIME - t) / 0.6) end
    video1:Clear(color.black)
    if s.info.drawBg then
        local d = math.floor(60 * fade)
        s.info.drawBg(Color(d, d, d + 6))
    end

    -- Cinema bars with gold rules
    local bar = 11
    if t < 0.8 then bar = 32 - math.floor(21 * (t / 0.8)) end
    video1:FillRect(vec2(0, 0), vec2(127, bar - 1), color.black)
    video1:FillRect(vec2(0, 64 - bar), vec2(127, 63), color.black)
    local lineC = Scale(GOLD_RGB, fade)
    video1:DrawLine(vec2(0, bar), vec2(127, bar), lineC)
    video1:DrawLine(vec2(0, 63 - bar), vec2(127, 63 - bar), lineC)

    -- "THE END", typed letter by letter, over a rule that opens from the centre
    local theEnd = Lang:T("THE END")
    if t >= 0.6 then
        local half = math.floor(40 * math.min(1, (t - 0.6) / 0.6))
        if half > 0 then video1:DrawLine(vec2(64 - half, 23), vec2(64 + half, 23), lineC) end
        local shown = math.min(#theEnd, math.floor((t - 0.8) / 0.12))
        if shown > 0 then Centered(Utils, 15, theEnd:sub(1, shown), Scale(WHITE_RGB, fade), D.fontYellow) end
    end
    -- The ending's name
    if t >= 2.2 then
        local shown = math.min(#s.title, math.floor((t - 2.2) / 0.06))
        if shown > 0 then Centered(Utils, 28, s.title:sub(1, shown), Scale(WHITE_RGB, fade)) end
    end
    -- Its kind, with a flash when it appears
    if t >= 3.6 then
        local k = KINDS[s.kind]
        local label = Lang:T(k.label)
        local col = Scale(k.rgb, fade)
        if t < 3.75 then col = color.white end
        Centered(Utils, 40, "- " .. label .. " -", col)
    end
end

local function DrawRoll(Utils, s)
    video1:Clear(color.black)
    if s.info.drawBg then s.info.drawBg(Color(26, 24, 34)) end
    local y = 64 - s.roll
    for _, line in ipairs(s.lines) do
        if line.draw and y > -36 and y < 64 then line.draw(Utils, math.floor(y)) end
        y = y + line.h
    end
    -- Soft black edges at the top and bottom
    video1:FillRect(vec2(0, 0), vec2(127, 1), color.black)
    video1:FillRect(vec2(0, 62), vec2(127, 63), color.black)
end

-- zDown: Z pressed this tick; zHeld: Z held. true = back to the title.
function EndingUI:Update(Utils, dt, zDown, zHeld)
    local s = state
    if not s then return false end
    s.t = s.t + dt
    video3:Clear(color.black)

    if s.phase == "card" then
        if s.t > CARD_SKIP and s.t < CARD_TIME - 0.6 and zDown then s.t = CARD_TIME - 0.6 end
        if s.t >= CARD_TIME then
            s.phase = "roll"
            s.roll = 0
        else
            DrawCard(Utils, s)
            if s.t > CARD_SKIP then D.HintRow(Utils, 4, 4, "Skip") end
            return false
        end
    end

    -- Roll: it stops when the last line reaches STOP_Y
    local last = s.lines[#s.lines]
    local stopAt = 64 + s.total - (last and last.h or 0) - STOP_Y
    local finished = s.roll >= stopAt
    if not finished then
        s.roll = math.min(stopAt, s.roll + dt * SPEED * (zHeld and 5 or 1))
    end
    DrawRoll(Utils, s)
    if finished then
        if D.Blink(2) then D.HintRow(Utils, 4, 4, "Title") end
        if zDown then return true end
    else
        D.HintRow(Utils, 4, 4, "Hold: faster")
    end
    return false
end

return EndingUI
