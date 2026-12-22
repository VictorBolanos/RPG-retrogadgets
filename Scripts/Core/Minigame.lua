-- Minijuegos: pesca y cartas (Mayor o menor). Solo la logica; lo pinta Scripts/UI/MinigameUI.lua.
--
-- Los abre un evento {type = "minigame"} (Chapters:HandleMinigame), que deja en
-- gameState.minigame una tabla con game, npc, bet, casts y nextEvent. Mientras existe,
-- GameController llama cada tick a Minigame:Update (y la cruceta va a Minigame:DPad).
-- Cuando Update devuelve true, el minijuego ha terminado: GameController lo cierra y
-- sigue la historia en nextEvent (que debe ser una decision, para que se guarde).
--
-- Pesca  {type = "minigame", game = "fishing", casts = 3, nextEvent = N}
--   Fases: ready (Z lanza) > wait (pica sola) > bite (aviso) > reel (mantener Z) > result.
--   En reel, Z mantenido sube la caja y soltarlo la deja caer; mientras el pez esta dentro
--   de la caja, la barra de captura se llena; fuera, se vacia. Llena = captura, vacia = se va.
--   Cada salida tiene `casts` lanzamientos (3 si no se dice).
-- Cartas {type = "minigame", game = "cards", npc = "pell", bet = 5, nextEvent = N}
--   Sale una carta (1-9). Arriba = la siguiente es mayor, abajo = menor. La apuesta se paga
--   al adivinar la primera vez. Cada acierto dobla el bote (hasta CARD_MAX_WINS); un fallo lo
--   pierde y un empate no cambia nada. Z o X se llevan el bote. La banca es el oro del NPC
--   (Trader:GetGold): sin oro para cubrir el siguiente bote, te llevas el que hay.

local BD = require("/Scripts/Data/BD.lua")
local Lang = require("/Scripts/Core/Lang.lua")
local Sound = require("/Scripts/Core/Sound.lua")
local Trader = require("/Scripts/Core/Trader.lua")

local Minigame = {}

---------------------------------------------------------------------------
-- Pesca
Minigame.BAR_H = 56        -- alto util de la barra de pesca (px)
Minigame.BOX_H = 18        -- alto de la caja verde
Minigame.FISH_H = 8        -- alto del pez (sprite de 8x8)

local BOX_UP = 230         -- aceleracion hacia arriba con Z mantenido (px/s2)
local BOX_DOWN = 170       -- caida al soltar Z
local BOX_MAX_V = 95       -- velocidad maxima de la caja
local FILL = 0.30          -- barra de captura por segundo con el pez dentro
local DRAIN = 0.20         -- y por segundo con el pez fuera
local START_PROGRESS = 0.35

-- Que puede picar: peso (probabilidad), velocidad del pez (px/s) y pausa entre movimientos
-- (segundos, min y max). Durante la pelea siempre se ve un pez: lo que era sale al final.
Minigame.CATCHES = {
    {item = "Old boot", weight = 10, speed = 10, rest = {0.8, 1.6}},
    {item = "Fish", weight = 50, speed = 22, rest = {0.4, 1.2}},
    {item = "Crab shell", weight = 18, speed = 32, rest = {0.2, 0.8}},
    {item = "Eel", weight = 16, speed = 44, rest = {0.1, 0.5}},
    {item = "Sea pearl", weight = 6, speed = 58, rest = {0.0, 0.3}},
}

local function Rand(a, b)
    return a + math.random() * (b - a)
end

local function PickCatch()
    local total = 0
    for _, c in ipairs(Minigame.CATCHES) do total = total + c.weight end
    local roll = math.random() * total
    for _, c in ipairs(Minigame.CATCHES) do
        roll = roll - c.weight
        if roll <= 0 then return c end
    end
    return Minigame.CATCHES[1]
end

local function SetPhase(s, phase, timer)
    s.phase = phase
    s.timer = timer or 0
end

-- Lanza el sedal: espera aleatoria hasta que pica
local function Cast(s)
    s.casts = s.casts - 1
    s.catch = PickCatch()
    s.result = nil
    Sound:Play("map")
    SetPhase(s, "wait", Rand(1.2, 2.8))
end

-- Empieza la pelea: caja abajo, pez en medio, barra a START_PROGRESS
local function StartReel(s)
    s.boxY = Minigame.BAR_H - Minigame.BOX_H
    s.boxV = 0
    s.fishY = (Minigame.BAR_H - Minigame.FISH_H) / 2
    s.fishTarget = s.fishY
    s.fishRest = 0.3
    s.progress = START_PROGRESS
    SetPhase(s, "reel")
end

local function Land(s, ctx)
    local name = s.catch.item
    if not ctx.Utils:GetItemData(name) then name = "Fish" end
    if ctx.player:addItemToInventory(name, 1) then
        s.result = "caught"
        s.resultItem = name
        Sound:Play("item")
        ctx.Utils:AddLogEntry(ctx.log, ctx.logIcons, 1, 0, Lang:F("You caught: %s!", Lang:T(name)))
    else
        s.result = "full"
        s.resultItem = name
        Sound:Play("error")
        ctx.Utils:AddLogEntry(ctx.log, ctx.logIcons, 0, 0, Lang:F("No room for %s.", Lang:T(name)))
    end
    SetPhase(s, "result")
end

local function Escape(s, ctx)
    s.result = "lost"
    s.resultItem = nil
    Sound:Play("miss")
    ctx.Utils:AddLogEntry(ctx.log, ctx.logIcons, 1, 0, "The fish got away.")
    SetPhase(s, "result")
end

local function UpdateReel(s, ctx)
    local dt = ctx.dt
    local barH, boxH, fishH = Minigame.BAR_H, Minigame.BOX_H, Minigame.FISH_H

    -- Caja: sube con Z mantenido, cae al soltarlo; rebota un poco en los bordes
    s.boxV = s.boxV + (ctx.zHeld and -BOX_UP or BOX_DOWN) * dt
    s.boxV = math.max(-BOX_MAX_V, math.min(BOX_MAX_V, s.boxV))
    s.boxY = s.boxY + s.boxV * dt
    if s.boxY < 0 then
        s.boxY, s.boxV = 0, 0
    elseif s.boxY > barH - boxH then
        s.boxY, s.boxV = barH - boxH, -s.boxV * 0.3
    end

    -- Pez: va hacia su objetivo; al llegar, para un rato y elige otro
    local c = s.catch
    local diff = s.fishTarget - s.fishY
    if math.abs(diff) < 0.5 then
        s.fishRest = s.fishRest - dt
        if s.fishRest <= 0 then
            s.fishTarget = Rand(0, barH - fishH)
            s.fishRest = Rand(c.rest[1], c.rest[2])
        end
    else
        local step = c.speed * dt
        if math.abs(diff) <= step then
            s.fishY = s.fishTarget
        else
            s.fishY = s.fishY + (diff > 0 and step or -step)
        end
    end

    -- Captura: el centro del pez dentro de la caja
    local center = s.fishY + fishH / 2
    s.inside = center >= s.boxY and center <= s.boxY + boxH
    s.progress = s.progress + (s.inside and FILL or -DRAIN) * dt
    if s.progress >= 1 then
        s.progress = 1
        Land(s, ctx)
    elseif s.progress <= 0 then
        s.progress = 0
        Escape(s, ctx)
    end
end

local function UpdateFishing(s, ctx)
    if not s.phase then
        s.casts = s.casts or 3
        SetPhase(s, "ready")
    end
    s.timer = s.timer - ctx.dt

    if s.phase == "ready" or s.phase == "result" then
        if ctx.xDown then return true end
        if ctx.zDown then
            if s.casts > 0 then
                Cast(s)
            elseif s.phase == "result" then
                return true   -- sin lanzamientos: Z tambien sale
            end
        end
    elseif s.phase == "wait" then
        if ctx.xDown then return true end
        if s.timer <= 0 then
            Sound:Play("discover")
            SetPhase(s, "bite", 0.7)
        end
    elseif s.phase == "bite" then
        if s.timer <= 0 then StartReel(s) end
    elseif s.phase == "reel" then
        UpdateReel(s, ctx)
    end
    return false
end

---------------------------------------------------------------------------
-- Cartas: Mayor o menor
Minigame.CARD_MAX = 9         -- cartas del 1 al 9
Minigame.CARD_MAX_WINS = 4    -- con 4 aciertos seguidos te llevas el bote (x16)

local function DrawCard()
    return math.random(1, Minigame.CARD_MAX)
end

-- Nombre del NPC que hace de banca (ya traducido)
function Minigame:HouseName(s)
    local npc = BD.npcs and BD.npcs[s.npc]
    return Lang:T(npc and npc.name or "The house")
end

local function HouseGold(s, ctx)
    return Trader:GetGold(ctx.gameState, s.npc)
end

-- Te llevas el bote: la banca paga lo ganado (bote - apuesta)
local function CashOut(s, ctx, reason)
    local pot = s.pot
    ctx.player.gold = ctx.player.gold + pot
    Trader:SetGold(ctx.gameState, s.npc, HouseGold(s, ctx) - (pot - s.bet))
    Sound:Play("coin")
    if pot > s.bet then
        ctx.Utils:AddLogEntry(ctx.log, ctx.logIcons, 1, 0, Lang:F("You win %s gold!", tostring(pot - s.bet)))
    else
        reason = reason or "You get your bet back."   -- solo empates: recuperas la apuesta
    end
    s.pot = 0
    s.wins = 0
    s.message = reason or Lang:F("You take %s gold!", tostring(pot))
    s.good = true
    s.phase = "over"
end

-- Nueva mano: carta a la vista y la siguiente boca abajo
local function Deal(s)
    s.card = DrawCard()
    s.next = nil
    s.pot = 0
    s.wins = 0
    s.message = "Higher or lower?"
    s.good = nil
    s.phase = "guess"
end

-- dir = 1 mayor, -1 menor
local function Guess(s, ctx, dir)
    if s.pot == 0 then
        -- Primera apuesta de la mano
        if ctx.player.gold < s.bet then
            Sound:Play("error")
            s.message = Lang:F("You need %s gold.", tostring(s.bet))
            s.good = false
            return
        end
        if HouseGold(s, ctx) < s.bet then
            Sound:Play("error")
            s.message = Lang:F("%s has no coin left.", Minigame:HouseName(s))
            s.good = false
            return
        end
        ctx.player.gold = ctx.player.gold - s.bet
        s.pot = s.bet
    end
    s.dir = dir
    s.next = DrawCard()
    s.phase = "reveal"
    s.timer = 1.0
    Sound:Play("door")
end

-- Tras enseñar la carta: acierto, fallo o empate
local function Resolve(s, ctx)
    local a, b = s.card, s.next
    s.card = b
    s.next = nil
    if a == b then
        s.message = "Same card! Guess again."
        s.good = nil
        s.phase = "guess"
        return
    end
    if (b > a) == (s.dir > 0) then
        s.pot = s.pot * 2
        s.wins = s.wins + 1
        Sound:Play("upgrade")
        if s.wins >= Minigame.CARD_MAX_WINS then
            CashOut(s, ctx, Lang:F("Max pot! You take %s gold!", tostring(s.pot)))
        elseif HouseGold(s, ctx) < s.pot * 2 - s.bet then
            CashOut(s, ctx, Lang:F("%s can't cover more. +%s", Minigame:HouseName(s), tostring(s.pot)))
        else
            s.message = Lang:F("Right! Pot: %s", tostring(s.pot))
            s.good = true
            s.phase = "guess"
        end
    else
        Trader:SetGold(ctx.gameState, s.npc, HouseGold(s, ctx) + s.bet)
        Sound:Play("error")
        ctx.Utils:AddLogEntry(ctx.log, ctx.logIcons, 0, 0, Lang:F("You lose %s gold.", tostring(s.bet)))
        s.message = Lang:F("Wrong! You lose %s.", tostring(s.bet))
        s.good = false
        s.pot = 0
        s.wins = 0
        s.phase = "over"
    end
end

local function UpdateCards(s, ctx)
    if not s.phase then
        s.bet = s.bet or 5
        s.pot, s.wins = 0, 0
        s.phase = "rules"
    end
    s.timer = (s.timer or 0) - ctx.dt

    if s.phase == "rules" then
        if ctx.xDown then return true end
        if ctx.zDown then Deal(s) end
    elseif s.phase == "guess" then
        if s.pot > 0 then
            if ctx.zDown or ctx.xDown then CashOut(s, ctx) end
        elseif ctx.xDown then
            return true
        end
        local dir = s.pendingDir
        s.pendingDir = nil
        if dir and s.phase == "guess" then Guess(s, ctx, dir) end
    elseif s.phase == "reveal" then
        if s.timer <= 0 then Resolve(s, ctx) end
    elseif s.phase == "over" then
        if ctx.xDown then return true end
        if ctx.zDown then Deal(s) end
    end
    s.pendingDir = nil
    return false
end

---------------------------------------------------------------------------
-- Entrada comun

-- ctx = {dt, zDown, xDown, zHeld, player, gameState, log, logIcons, Utils}
-- Devuelve true cuando el minijuego termina.
function Minigame:Update(s, ctx)
    -- El tick en que se abre no lee botones (el Z que lo abrio ya es de la decision)
    if not s.started then
        s.started = true
        ctx.zDown, ctx.xDown = false, false
    end
    if s.game == "fishing" then
        return UpdateFishing(s, ctx)
    elseif s.game == "cards" then
        return UpdateCards(s, ctx)
    end
    return true   -- juego desconocido: se cierra y sigue la historia
end

-- Cruceta: en las cartas, arriba = mayor y abajo = menor (se aplica en el siguiente Update)
function Minigame:DPad(s, event)
    if s.game == "cards" and s.phase == "guess" and event.Y ~= 0 then
        s.pendingDir = event.Y > 0 and 1 or -1
    end
end

-- true si el juego espera Z (para el LED de Z)
function Minigame:WantsZ(s)
    if s.game == "fishing" then
        return s.phase == "ready" or s.phase == "reel" or (s.phase == "result" and s.casts > 0)
    end
    return s.phase == "rules" or s.phase == "over" or (s.phase == "guess" and (s.pot or 0) > 0)
end

return Minigame
