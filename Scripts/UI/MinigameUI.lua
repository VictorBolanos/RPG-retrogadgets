-- Pintado de los minijuegos (la logica esta en Scripts/Core/Minigame.lua).
-- video1: la partida a pantalla completa (tapa el HUD). video3: que botones pulsar.
-- Los textos son claves inglesas: Tprint los traduce (ver C1Lang / Lang).

local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local Minigame = require("/Scripts/Core/Minigame.lua")

local video1 = gdt.VideoChip0
local video3 = gdt.VideoChip2
local rom = gdt.ROM

local gameFont = rom.User.SpriteSheets["Img/Fonts/gameFont.png"]
local fontYellow = rom.User.SpriteSheets["Img/Fonts/gameFontAlter1.png"]
local fontRed = rom.User.SpriteSheets["Img/Fonts/gameFontAlter2.png"]
local fontGreen = rom.User.SpriteSheets["Img/Fonts/gameFontAlter3.png"]
local guiButtons = rom.User.SpriteSheets["Img/GUI/guiButtons.png"]  -- 12x12: 4 Z, 5 X, 6 arriba/abajo

-- Colores de Resurrect 64
local C = {
    ink = Color(46, 34, 47),        -- #2e222f
    gray = Color(98, 85, 101),      -- #625565
    white = Color(255, 255, 255),
    red = Color(232, 59, 59),       -- #e83b3b
    darkRed = Color(110, 39, 39),   -- #6e2727
    midRed = Color(179, 56, 49),    -- #b33831
    yellow = Color(249, 194, 43),   -- #f9c22b
    felt = Color(22, 90, 76),       -- #165a4c
    feltEdge = Color(35, 144, 99),  -- #239063
    green = Color(30, 188, 115),    -- #1ebc73
    water = Color(11, 94, 101),     -- #0b5e65
    wave = Color(11, 138, 143),     -- #0b8a8f
    wood = Color(158, 69, 57),      -- #9e4539
}

local MinigameUI = {}

local function Centered(Utils, chip, y, font, txt)
    local t = Lang:T(txt)
    Utils:Tprint(chip, vec2(math.max(0, 64 - #t * 2), y), font, nil, nil, nil, t, nil, 32)
end

local function Blink(rate)
    return math.floor(gdt.CPU0.Time * (rate or 2)) % 2 == 0
end

-- Fila de ayuda en video3 (como la de la tienda): boton de 12x12 en (2,y) y texto en (16,y+3)
local function HintRow(Utils, y, button, txt, font)
    if button then
        video3:DrawSprite(vec2(2, y), guiButtons, button, 0, color.white, color.clear)
    end
    Utils:Tprint(video3, vec2(button and 16 or 2, y + 3), font or gameFont, nil, nil, nil, txt, nil, 24)
end

---------------------------------------------------------------------------
-- Pesca
local BAR_X, BAR_Y = 58, 4          -- esquina del agua de la barra (16 x BAR_H)
local BAR_W = 16
local METER_X = 78                  -- barra de captura (6 px de ancho)

local function DrawFishBar(s, Utils)
    local h = Minigame.BAR_H
    -- Marco de madera y agua con olas punteadas (dither ordenado)
    video1:FillRect(vec2(BAR_X - 2, BAR_Y - 2), vec2(BAR_X + BAR_W + 1, BAR_Y + h + 1), C.wood)
    video1:FillRect(vec2(BAR_X, BAR_Y), vec2(BAR_X + BAR_W - 1, BAR_Y + h - 1), C.water)
    for row = 6, h - 2, 8 do
        local shift = (math.floor(row / 8) % 2) * 2
        for x = shift, BAR_W - 1, 4 do
            video1:SetPixel(vec2(BAR_X + x, BAR_Y + row), C.wave)
        end
    end

    if s.phase == "reel" then
        -- Caja: verde claro con el pez dentro, oscura si esta fuera
        local by = BAR_Y + math.floor(s.boxY + 0.5)
        local bh = Minigame.BOX_H
        video1:FillRect(vec2(BAR_X, by), vec2(BAR_X + BAR_W - 1, by + bh - 1), s.inside and C.feltEdge or C.felt)
        video1:DrawRect(vec2(BAR_X, by), vec2(BAR_X + BAR_W - 1, by + bh - 1), C.green)
        -- Pez (siempre el mismo sprite: lo que era se ve al final)
        local fy = BAR_Y + math.floor(s.fishY + 0.5)
        local fish = Utils:GetItemData("Fish")
        if BD.sheets.items and fish then
            video1:DrawSprite(vec2(BAR_X + 4, fy), BD.sheets.items, fish.spr[1], fish.spr[2], color.white, color.clear)
        end
    elseif s.phase == "wait" or s.phase == "bite" then
        -- Corcho en la superficie; con la picada se hunde y salta un "!"
        local cy = BAR_Y + 2 + ((s.phase == "bite" or Blink(1.5)) and 1 or 0)
        video1:FillRect(vec2(BAR_X + 6, cy), vec2(BAR_X + 9, cy + 3), C.red)
        video1:FillRect(vec2(BAR_X + 6, cy + 2), vec2(BAR_X + 9, cy + 3), C.white)
    end

    -- Barra de captura: se llena de abajo arriba (rojo, amarillo, verde)
    video1:FillRect(vec2(METER_X - 1, BAR_Y - 2), vec2(METER_X + 6, BAR_Y + h + 1), C.wood)
    video1:FillRect(vec2(METER_X, BAR_Y), vec2(METER_X + 5, BAR_Y + h - 1), C.ink)
    local p = s.phase == "reel" and s.progress or (s.result == "caught" or s.result == "full") and 1 or 0
    local fill = math.floor(p * h + 0.5)
    if fill > 0 then
        local col = p >= 0.66 and C.green or p >= 0.33 and C.yellow or C.red
        video1:FillRect(vec2(METER_X, BAR_Y + h - fill), vec2(METER_X + 5, BAR_Y + h - 1), col)
    end
end

-- Panel izquierdo: las reglas siempre a la vista (13 caracteres por linea)
local function DrawFishRules(Utils)
    Utils:Tprint(video1, vec2(2, 2), fontYellow, nil, nil, nil, "FISHING", nil, 13)
    Utils:Tprint(video1, vec2(2, 13), fontYellow, nil, nil, nil, "Hold Z:", nil, 13)
    Utils:Tprint(video1, vec2(2, 20), gameFont, nil, nil, nil, "box goes up", nil, 13)
    Utils:Tprint(video1, vec2(2, 30), fontYellow, nil, nil, nil, "Let go:", nil, 13)
    Utils:Tprint(video1, vec2(2, 37), gameFont, nil, nil, nil, "box falls", nil, 13)
    Utils:Tprint(video1, vec2(2, 47), fontGreen, nil, nil, nil, "Fish in box", nil, 13)
    Utils:Tprint(video1, vec2(2, 54), fontGreen, nil, nil, nil, "fills bar", nil, 13)
end

-- Panel derecho (x 87-127, 10 caracteres): que pasa ahora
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
            Utils:Tprint(video1, vec2(x, 29), gameFont, nil, nil, nil, s.resultItem, nil, 10)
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
-- Cartas: Mayor o menor
local CARD_W, CARD_H = 22, 30
local CARD_Y = 11
local LEFT_X, RIGHT_X = 26, 80

-- Cifras de 3x5 (se pintan a x3: 9x15 px)
local DIGITS = {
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

local function DrawDigit(n, x, y, scale, col)
    local rows = DIGITS[n]
    if not rows then return end
    for r = 1, 5 do
        local line = rows[r]
        for c = 1, 3 do
            if string.sub(line, c, c) == "#" then
                local px, py = x + (c - 1) * scale, y + (r - 1) * scale
                video1:FillRect(vec2(px, py), vec2(px + scale - 1, py + scale - 1), col)
            end
        end
    end
end

-- Carta boca arriba (n) o boca abajo (n = nil)
local function DrawCard(x, y, n)
    local x2, y2 = x + CARD_W - 1, y + CARD_H - 1
    video1:FillRect(vec2(x, y), vec2(x2, y2), C.ink)
    if n then
        video1:FillRect(vec2(x + 1, y + 1), vec2(x2 - 1, y2 - 1), C.white)
        DrawDigit(n, x + 7, y + 8, 3, C.red)
        -- Cifra pequena en las esquinas
        DrawDigit(n, x + 2, y + 2, 1, C.red)
        DrawDigit(n, x2 - 4, y2 - 6, 1, C.red)
    else
        -- Dorso: rojo oscuro con un damero (dither ordenado) y marco claro
        video1:FillRect(vec2(x + 1, y + 1), vec2(x2 - 1, y2 - 1), C.darkRed)
        for py = y + 3, y2 - 3 do
            for px = x + 3 + (py - y) % 2, x2 - 3, 2 do
                video1:SetPixel(vec2(px, py), C.midRed)
            end
        end
        video1:DrawRect(vec2(x + 2, y + 2), vec2(x2 - 2, y2 - 2), C.yellow)
    end
end

-- Flecha amarilla de 7 px entre las cartas: arriba (dir 1) o abajo (dir -1)
local function DrawArrow(cx, cy, dir)
    for i = 0, 3 do
        local y = dir > 0 and cy - 2 + i or cy + 2 - i
        video1:FillRect(vec2(cx - i, y), vec2(cx + i, y), C.yellow)
    end
    video1:FillRect(vec2(cx - 1, dir > 0 and cy + 2 or cy - 5), vec2(cx + 1, dir > 0 and cy + 5 or cy - 2), C.yellow)
end

local function DrawTable()
    video1:Clear(C.felt)
    video1:DrawRect(vec2(0, 0), vec2(127, 63), C.feltEdge)
end

local function DrawCardRules(s, Utils)
    Centered(Utils, video1, 2, fontYellow, "HIGHER OR LOWER")
    Utils:Tprint(video1, vec2(3, 11), gameFont, nil, nil, nil,
        "Guess if the next card is HIGHER or LOWER. Each right guess doubles the pot. A miss loses it. Take the pot any time.",
        nil, 30)
    Utils:Tprint(video1, vec2(3, 52), fontYellow, nil, nil, nil,
        Lang:F("Bet: %s gold. Cards 1 to 9.", tostring(s.bet)), nil, 30)
end

local function DrawCardGame(s, Utils, player)
    Centered(Utils, video1, 2, fontYellow, "HIGHER OR LOWER")
    DrawCard(LEFT_X, CARD_Y, s.card)
    local revealed = s.phase == "reveal" and s.next or nil
    DrawCard(RIGHT_X, CARD_Y, revealed)
    -- Entre las cartas: "?" mientras eliges, o la flecha de lo que elegiste
    if s.phase == "reveal" and s.dir then
        DrawArrow(63, 26, s.dir)
    elseif s.phase == "guess" and Blink(2) then
        Utils:Tprint(video1, vec2(62, 23), fontYellow, nil, nil, nil, "?")
    end

    -- Mensaje: verde si va bien, rojo si va mal
    local font = s.good == true and fontGreen or s.good == false and fontRed or gameFont
    Centered(Utils, video1, 45, font, s.message or "")

    -- Pie: bote, aciertos (4 casillas) y tu oro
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
        DrawCardRules(s, Utils)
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
    end
end

return MinigameUI
