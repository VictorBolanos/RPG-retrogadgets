-- Drawing pieces shared by the minigame screens (MinigameUI, TavernUI, LootUI,
-- BountyUI and FishLogUI): colours, fonts, centred text, help rows on video3,
-- big digits and cards.

local Lang = require("/Scripts/Core/Lang.lua")

local video1 = gdt.VideoChip0
local video3 = gdt.VideoChip2
local rom = gdt.ROM

local D = {}

D.video1, D.video3 = video1, video3
D.gameFont = rom.User.SpriteSheets["Img/Fonts/gameFont.png"]
D.fontYellow = rom.User.SpriteSheets["Img/Fonts/gameFontAlter1.png"]
D.fontRed = rom.User.SpriteSheets["Img/Fonts/gameFontAlter2.png"]
D.fontGreen = rom.User.SpriteSheets["Img/Fonts/gameFontAlter3.png"]
D.guiButtons = rom.User.SpriteSheets["Img/GUI/guiButtons.png"]  -- 12x12: 0 D-pad, 1 A, 4 Z, 5 X, 6 up/down

-- Resurrect 64 colours
D.C = {
    ink = Color(46, 34, 47),        -- #2e222f
    gray = Color(98, 85, 101),      -- #625565
    lightGray = Color(150, 108, 108), -- #966c6c
    white = Color(255, 255, 255),
    red = Color(232, 59, 59),       -- #e83b3b
    darkRed = Color(110, 39, 39),   -- #6e2727
    midRed = Color(179, 56, 49),    -- #b33831
    yellow = Color(249, 194, 43),   -- #f9c22b
    orange = Color(251, 107, 29),   -- #fb6b1d
    felt = Color(22, 90, 76),       -- #165a4c
    feltEdge = Color(35, 144, 99),  -- #239063
    green = Color(30, 188, 115),    -- #1ebc73
    water = Color(11, 94, 101),     -- #0b5e65
    wave = Color(11, 138, 143),     -- #0b8a8f
    wood = Color(158, 69, 57),      -- #9e4539
    darkWood = Color(105, 79, 98),  -- #694f62
    paper = Color(232, 210, 130),   -- #e8d282
    brown = Color(122, 48, 69),     -- #7a3045
    cream = Color(251, 255, 134),   -- #fbff86
}

-- Text centred in 128 px (already translated or an English key). If it does not fit in one
-- line of 32 it wraps, and each line is centred on its own, 7 px below the previous one.
function D.Centered(Utils, chip, y, font, txt)
    local n = 0
    for line in Utils:WrapText(Lang:T(txt), 32):gmatch("[^\n]+") do
        Utils:Tprint(chip, vec2(math.max(0, 64 - #line * 2), y + n * 7), font, nil, nil, nil, line, nil, 32)
        n = n + 1
    end
end

function D.Blink(rate)
    return math.floor(gdt.CPU0.Time * (rate or 2)) % 2 == 0
end

-- Help row on video3 (like the shop's): 12x12 button at (2,y) and text at (16,y+3)
function D.HintRow(Utils, y, button, txt, font)
    if button then
        video3:DrawSprite(vec2(2, y), D.guiButtons, button, 0, color.white, color.clear)
    end
    Utils:Tprint(video3, vec2(button and 16 or 2, y + 3), font or D.gameFont, nil, nil, nil, txt, nil, 24)
end

-- video3 footer (y = 29)
function D.Footer(Utils, txt, font)
    Utils:Tprint(video3, vec2(2, 29), font or D.fontYellow, nil, nil, nil, txt, nil, 24)
end

-- 3x5 digits (drawn at the requested scale)
D.DIGITS = {
    [0] = {"###", "#.#", "#.#", "#.#", "###"},
    [1] = {".#.", "##.", ".#.", ".#.", "###"},
    [2] = {"##.", "..#", ".#.", "#..", "###"},
    [3] = {"##.", "..#", ".#.", "..#", "##."},
    [4] = {"#.#", "#.#", "###", "..#", "..#"},
    [5] = {"###", "#..", "##.", "..#", "##."},
    [6] = {".##", "#..", "###", "#.#", "###"},
    [7] = {"###", "..#", ".#.", ".#.", ".#."},
    [8] = {"###", "#.#", "###", "#.#", "###"},
    [9] = {"###", "#.#", "###", "..#", "##."},
}

function D.DrawDigit(n, x, y, scale, col, chip)
    chip = chip or video1
    local rows = D.DIGITS[n]
    if not rows then return end
    for r = 1, 5 do
        local line = rows[r]
        for c = 1, 3 do
            if string.sub(line, c, c) == "#" then
                local px, py = x + (c - 1) * scale, y + (r - 1) * scale
                chip:FillRect(vec2(px, py), vec2(px + scale - 1, py + scale - 1), col)
            end
        end
    end
end

-- w x h card face up (n, digit at `scale`) or face down (n = nil)
function D.DrawCard(x, y, n, w, h, scale)
    local C = D.C
    local x2, y2 = x + w - 1, y + h - 1
    video1:FillRect(vec2(x, y), vec2(x2, y2), C.ink)
    if n then
        video1:FillRect(vec2(x + 1, y + 1), vec2(x2 - 1, y2 - 1), C.white)
        local dw, dh = 3 * scale, 5 * scale
        D.DrawDigit(n, x + math.floor((w - dw) / 2), y + math.floor((h - dh) / 2), scale, C.red)
        if scale >= 3 then
            -- Small digit in the corners
            D.DrawDigit(n, x + 2, y + 2, 1, C.red)
            D.DrawDigit(n, x2 - 4, y2 - 6, 1, C.red)
        end
    else
        -- Back: dark red with a checkerboard (ordered dither) and a light frame
        video1:FillRect(vec2(x + 1, y + 1), vec2(x2 - 1, y2 - 1), C.darkRed)
        for py = y + 3, y2 - 3 do
            for px = x + 3 + (py - y) % 2, x2 - 3, 2 do
                video1:SetPixel(vec2(px, py), C.midRed)
            end
        end
        video1:DrawRect(vec2(x + 2, y + 2), vec2(x2 - 2, y2 - 2), C.yellow)
    end
end

-- Game table (green with a border)
function D.Table()
    video1:Clear(D.C.felt)
    video1:DrawRect(vec2(0, 0), vec2(127, 63), D.C.feltEdge)
end

-- Wooden panel with a dark background (chests, board, journal)
function D.Panel(x1, y1, x2, y2, inner)
    local C = D.C
    video1:FillRect(vec2(x1, y1), vec2(x2, y2), C.wood)
    video1:FillRect(vec2(x1 + 2, y1 + 2), vec2(x2 - 2, y2 - 2), inner or C.ink)
    video1:DrawRect(vec2(x1, y1), vec2(x2, y2), C.darkWood)
end

-- Right aligned text ending at x
function D.Right(Utils, chip, x, y, font, txt)
    local t = Lang:T(txt)
    Utils:Tprint(chip, vec2(x - #t * 4, y), font, nil, nil, nil, t, nil, 32)
end

return D
